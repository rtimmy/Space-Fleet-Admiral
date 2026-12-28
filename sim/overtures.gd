class_name Overtures
extends RefCounted
## Rivals tire of a war too. Each loses resolve as its war with us drags on and its warships and
## worlds are lost, and finds it again when it wins. One that has had enough offers peace, and the
## council votes on it: the Admiral can advise, but it is no order to be refused.

enum Mood { FIRM, TIRING, BREAKING }

const MOOD_TEXT: Array[String] = ["Your staff think it is holding firm.", "Your staff think it is tiring of the war.",
	"Your staff think it is close to asking for peace."]

## Resolve lost: a year of war and of open war, each warship sunk and world lost, and a month with
## its yards closed. A colony taken from us and a frigate destroyed give some back, and so does a
## year without war.
const LIMITED := 8.0
const OPEN := 12.0
const WARSHIP := 6.0
const WORLD := 15.0
const YARDS := 5.0
const COLONY := -8.0
const FRIGATE := -2.0
const REST := 15.0
## The end of a war, however it comes, gives back this share of what it lost.
const RELIEF := 0.5

## From here it starts no new blockades in a limited war, and builds this much of the usual.
const TIRES := 40.0
const BUILD := 0.75
## Where it has had enough, by Rival.Intention. The staff take it for the least of these.
const BREAKS: Array[float] = [60.0, 50.0, 50.0, 70.0]
const CLOSE := 10.0
## It never offers in the first year, or with a lead of this many frigates, a world counting as two.
const AFTER := 365.0
const WINNING := -2
## With this lead on our side, payments come with it.
const LOSING := 2
const PAYMENT_YEARS := 3

const VOTE_DAYS := 30.0
const LEAN := 0.3
const PAYMENT_LEAN := 0.3
const ACCEPTED_FEELINGS := {Councillor.Faction.HAWKS: -2.0, Councillor.Faction.DOVES: 4.0}
const REFUSED_FEELINGS := {Councillor.Faction.HAWKS: 2.0, Councillor.Faction.DOVES: -5.0}
const REFUSED_WEARINESS := 5.0
## Turned down, it finds new heart, and doesn't ask again for a while.
const HEARTENED := 20.0
const GAP := 365.0
const QUIET_YEARS := 2

enum Advice { NONE, ACCEPT, REFUSE }


class Offer:
	extends RefCounted
	var rival: Rival
	var made := 0.0
	var pays := false
	## When headquarters heard, and when the council votes; -1 before that.
	var heard := -1.0
	var deadline := -1.0
	var advice := Advice.NONE
	var settled := -1.0
	var accepted := false
	## The war ended some other way first.
	var lapsed := false

	func is_open() -> bool:
		return heard >= 0.0 and settled < 0.0 and not lapsed


var offers: Array[Offer] = []
## Resolve lost, by rival id.
var lost := {}
# What was counted last, by rival id: warships it lost, our frigates it destroyed, worlds we hold
# and colonies it took.
var _seen := {}
# The rivals at war when last counted, by id.
var _fighting := {}
var _last := 0


func _init(sim: Simulation = null) -> void:
	if sim:
		_last = floori(sim.now)


func offer_from(rival: Rival) -> Offer:
	for offer in offers:
		if offer.rival == rival and offer.settled < 0.0 and not offer.lapsed:
			return offer
	return null


func is_tiring(rival: Rival) -> bool:
	return rival.at_war and lost.get(rival.id, 0.0) >= TIRES


## The resolve it can lose before it offers peace. One that turned hostile over a world it lost goes
## by what it was before.
static func breaks_at(sim: Simulation, rival: Rival) -> float:
	for world in sim.landings.held(rival):
		return BREAKS[world.intention]
	return BREAKS[rival.intention]


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	if sim.government.ending or day <= _last:
		return
	# A game saved before this was kept starts counting now.
	if day - _last > Weariness.MOST_DAYS:
		_last = day - 1
	var part := float(day - _last) / Economy.YEAR
	_last = day
	for rival in sim.rivals.list:
		_count(sim, rival, day, part)
		if _is_ready(sim, rival, day):
			_make(sim, rival, day)
	for offer in offers:
		if offer.settled >= 0.0 or offer.lapsed:
			continue
		if not offer.rival.at_war:
			offer.lapsed = true
			offer.rival.offering = false
		elif offer.is_open() and day >= offer.deadline:
			vote(sim, offer)


func _count(sim: Simulation, rival: Rival, day: int, part: float) -> void:
	var now: Array[int] = [rival.losses, sim.combat.frigates_lost_to(rival.id, -INF, day), sim.landings.held(rival).size(),
			sim.rivals.blockades.list.filter(func(b: Blockades.Blockade) -> bool:
				return b.rival == rival and b.outcome == Blockades.Outcome.SEIZED).size()]
	var before: Array = _seen.get(rival.id, now)
	_seen[rival.id] = now
	var change := -REST * part
	if rival.at_war:
		change = (OPEN if rival.open_war else LIMITED) * part
		change += WARSHIP * (now[0] - before[0]) + FRIGATE * (now[1] - before[1]) + WORLD * (now[2] - before[2]) + COLONY * (now[3] - before[3])
		if _is_shut_in(sim, rival):
			change += YARDS * part * Economy.YEAR / 30.0
	elif _fighting.has(rival.id):
		change -= RELIEF * lost.get(rival.id, 0.0)
	if rival.at_war:
		_fighting[rival.id] = true
	else:
		_fighting.erase(rival.id)
	lost[rival.id] = clampf(lost.get(rival.id, 0.0) + change, 0.0, 100.0)


static func _is_shut_in(sim: Simulation, rival: Rival) -> bool:
	var siege := sim.open_war.siege_of(rival)
	return siege != null and siege.held > 0


func _is_ready(sim: Simulation, rival: Rival, day: int) -> bool:
	if not rival.at_war or lost[rival.id] < breaks_at(sim, rival) or day - rival.war_day < AFTER:
		return false
	# With a fleet over its home it is asked for terms, not peace.
	if Landings.is_barred(sim, rival) or sim.war.pending_armistice(rival) or _is_shut_in(sim, rival):
		return false
	if rival.open_war and not sim.open_war.is_fought(sim, rival):
		return false
	if Diplomacy.war_edge(sim, rival, day) <= WINNING:
		return false
	return not offers.any(func(o: Offer) -> bool: return o.rival == rival and o.settled >= 0.0 and day - o.settled < GAP)


func _make(sim: Simulation, rival: Rival, day: int) -> void:
	var offer := Offer.new()
	offer.rival = rival
	offer.made = day
	offer.pays = Diplomacy.war_edge(sim, rival, day) >= LOSING
	offers.append(offer)
	rival.offering = true
	sim.rivals.cease_fire(sim, rival, day)
	sim.send_report(day + sim.courier_delay(rival.home, 0.0), ("PEACE OFFER: %s has had enough of the war. It offers peace, with each side keeping what it "
			+ "holds%s. The shooting stops while the council thinks it over. It votes in %d days: see the Council screen.") % [rival.name,
			", and %d a year for %d years" % [roundi(OpenWar.PAYMENT), PAYMENT_YEARS] if offer.pays else "", roundi(VOTE_DAYS)],
			"rep", true).then(_heard_offer.bind(offer, sim))


func _heard_offer(offer: Offer, sim: Simulation) -> void:
	if offer.lapsed or not offer.rival.at_war:
		return
	offer.heard = sim.now
	offer.deadline = sim.now + VOTE_DAYS
	sim.news.post(sim, "peace_offer", offer.rival)


# ---------- The council ----------

func advise(sim: Simulation, offer: Offer, advice: Advice) -> void:
	if not offer.is_open() or offer.advice == advice:
		return
	offer.advice = advice
	sim.add_log(sim.now, "You advise the council to %s the peace %s offers." % [
			"accept" if advice == Advice.ACCEPT else "turn down", offer.rival.name], "cmd")


static func lean(sim: Simulation, offer: Offer, member: Councillor) -> float:
	return sim.war.peace_lean(sim, offer.rival, member, sim.now) + LEAN + (PAYMENT_LEAN if offer.pays else 0.0)


## The votes for and against as things stand, with the Admiral's advice.
static func votes(sim: Simulation, offer: Offer) -> Vector2i:
	var result := Vector2i.ZERO
	for member in sim.government.councillors:
		if lean(sim, offer, member) > 0.0:
			result.x += 1
		else:
			result.y += 1
	match offer.advice:
		Advice.ACCEPT:
			result.x += Landings.advice_votes(sim)
		Advice.REFUSE:
			result.y += Landings.advice_votes(sim)
	return result


## Whether the council would accept. A tie goes as the Admiral advised.
static func would_accept(sim: Simulation, offer: Offer) -> bool:
	var cast := votes(sim, offer)
	return cast.x > cast.y or cast.x == cast.y and offer.advice == Advice.ACCEPT


func vote(sim: Simulation, offer: Offer) -> void:
	if not offer.is_open():
		return
	var cast := votes(sim, offer)
	offer.accepted = would_accept(sim, offer)
	offer.settled = sim.now
	offer.rival.offering = false
	var tally := "%d votes to %d" % [maxi(cast.x, cast.y), mini(cast.x, cast.y)]
	if offer.accepted:
		_accept(sim, offer, tally)
	else:
		_turn_down(sim, offer, tally)


func _accept(sim: Simulation, offer: Offer, tally: String) -> void:
	var rival := offer.rival
	var gov := sim.government
	var peace := Diplomacy.Treaty.new()
	peace.rival = rival
	peace.peace = true
	for world in sim.landings.held(rival):
		if world.decided == Landings.Advice.KEEP or world.decided == Landings.Advice.NONE and Landings.would_keep(sim, world):
			peace.kept.append(world.star)
	var settled := sim.landings.settle(sim, peace)
	rival.at_war = false
	rival.war_ended = sim.now
	rival.rules = Rival.Rules.DEFEND
	rival.rules_day = roundi(sim.now)
	rival.content_until = maxf(rival.content_until, sim.now + QUIET_YEARS * Economy.YEAR)
	rival.set_step(mini(rival.step, Rival.Step.CLAIMS), roundi(sim.now))
	if offer.pays:
		rival.pays_until = maxf(rival.pays_until, sim.now + PAYMENT_YEARS * Economy.YEAR)
	sim.rivals.recall_warships(sim, rival, roundi(sim.now))
	sim.diplomacy.call_off(sim, rival)
	sim.open_war._close(rival, sim.now)
	gov.drift.shift(RegimeDrift.PEACE, sim.now, "made peace with %s" % rival.name)
	if offer.advice == Advice.ACCEPT:
		gov.conduct.add(RegimeDrift.PEACE, sim.now, "spoke for peace with %s" % rival.name)
	gov.factions_feel(ACCEPTED_FEELINGS)
	sim.news.post(sim, "peace", rival)
	Chronicle.note(sim, Chronicle.Kind.WAR, "%s offered peace, and the council took it." % Rivals._capitalized(rival.name))
	sim.send_report(sim.now, "PEACE: the council accepts the peace %s offered, %s%s. Each side keeps what it holds%s.%s" % [rival.name, tally,
			", against your advice" if offer.advice == Advice.REFUSE else "",
			", and it pays %d a year for %d years" % [roundi(OpenWar.PAYMENT), PAYMENT_YEARS] if offer.pays else "", settled], "rep", true)


func _turn_down(sim: Simulation, offer: Offer, tally: String) -> void:
	var rival := offer.rival
	var gov := sim.government
	lost[rival.id] = maxf(0.0, lost[rival.id] - HEARTENED)
	if offer.advice == Advice.REFUSE:
		gov.drift.shift(RegimeDrift.TURNED_DOWN, sim.now, "turned down peace with %s" % rival.name)
		gov.conduct.add(RegimeDrift.TURNED_DOWN, sim.now, "spoke against peace with %s" % rival.name)
	gov.factions_feel(REFUSED_FEELINGS)
	sim.weariness.peace_refused()
	sim.news.post(sim, "peace_refused", rival)
	Chronicle.note(sim, Chronicle.Kind.WAR, "%s offered peace, and the council turned it down." % Rivals._capitalized(rival.name))
	sim.send_report(sim.now, "COUNCIL: the peace %s offered is turned down, %s%s. The war goes on, and it won't ask again for a year." % [rival.name, tally,
			", against your advice" if offer.advice == Advice.ACCEPT else ""], "hos", true)


# ---------- What the staff think ----------

## How a rival bears up in a war. The staff go by what Sol has heard, and by its real state once
## they have agents there.
func mood(sim: Simulation, rival: Rival) -> Mood:
	var close := BREAKS.min() as float
	var value: float
	if sim.intel.effort_on(rival) != Intel.Effort.NONE:
		value = lost.get(rival.id, 0.0)
		close = breaks_at(sim, rival) - CLOSE
	else:
		value = _guess(sim, rival)
	return Mood.BREAKING if value >= close else Mood.TIRING if value >= TIRES else Mood.FIRM


func _guess(sim: Simulation, rival: Rival) -> float:
	var day := sim.now
	var result := LIMITED * (day - rival.war_day) / Economy.YEAR
	if Weariness.is_open(rival):
		result += (OPEN - LIMITED) * (day - rival.open_day) / Economy.YEAR
	result += WARSHIP * sim.war.sunk_heard(rival, rival.war_day, day) + FRIGATE * sim.combat.frigates_lost_to(rival.id, rival.war_day, day)
	result += WORLD * sim.landings.held(rival).size() + COLONY * sim.rivals.blockades.list.filter(func(b: Blockades.Blockade) -> bool:
		return b.rival == rival and b.outcome == Blockades.Outcome.SEIZED and b.ended_heard >= rival.war_day).size()
	return result - HEARTENED * offers.filter(func(o: Offer) -> bool:
		return o.rival == rival and o.settled >= rival.war_day and not o.accepted).size()


## Whether a rival was about to ask for peace, for the epilogue.
func was_close(sim: Simulation, rival: Rival) -> bool:
	return rival.at_war and offer_from(rival) == null and lost.get(rival.id, 0.0) >= breaks_at(sim, rival) - CLOSE
