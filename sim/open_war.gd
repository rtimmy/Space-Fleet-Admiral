class_name OpenWar
extends RefCounted
## The second step of a war. A vote for war starts a limited one, over the colonies between the two
## states. In open war the rival comes for our colonies and the fleet may attack its home. Either
## side can go that far, and either can be beaten: then the war ends on the winner's terms.

enum Term { NONE, COLONY, REPARATIONS, LIMIT }
const TERM_NAMES: Array[String] = ["", "a colony", "yearly payments", "a limit on its warships"]

# How it starts. The council can take this step once a war has gone on this long.
const AFTER := 180.0
## What the Hawks count as a reason, in the past year.
const SUNK_REASON := 2
## Everyone is warier than of the war itself, and the Industrialists more so with this much to lose.
const LEAN := -0.4
const TRADE_LEAN := -0.3
const MUCH_TO_LOSE := 5
const FEELINGS := {Councillor.Faction.HAWKS: 3.0, Councillor.Faction.DOVES: -5.0}
## The chance each quarter that a rival no weaker than the fleet starts it.
const RIVAL_STARTS := {Rival.Intention.HOSTILE: 0.1, Rival.Intention.EXPANSIONIST: 0.05}
const STARTED_FEELINGS := {Councillor.Faction.DOVES: -1.0}

# The rival's campaign: what it keeps at home once its home was attacked in the past year, how much
# each frigate on guard puts it off, in jumps, and how much faster it builds.
const HOME_SHARE := 0.5
const GUARD_JUMPS := 1.5
const BUILD := 1.5
## It waits this long between one blockade and the next.
const REST_DAYS := 180.0

# Its home: warships that fight at once besides the yard defenses, how long before beaten ones come
# out again, and how long holding it takes to break the rival.
const DEFENDERS := 4
const REFIT_DAYS := 30
const BREAK_DAYS := 120
const HOME_TRUST := -5.0

const YEARLY_FEELINGS := {Councillor.Faction.INDUSTRIALISTS: -2.0}

# Victory.
const CHOICE_DAYS := 30.0
const WON_CONFIDENCE := 6.0
const WON_REVIEW := 10.0
const WON_FEELINGS := {Councillor.Faction.HAWKS: 4.0, Councillor.Faction.INDUSTRIALISTS: 3.0, Councillor.Faction.DOVES: 2.0}
const PAYMENT := 4.0
const PAYMENT_YEARS := 5
const LIMIT_SHIPS := 3
const LIMIT_YEARS := 10
## A beaten rival, or one that got what it wanted, keeps to itself this long.
const QUIET_YEARS := 5

# Defeat: this many colonies lost, or fewer frigates than this share of its warships.
const COLONIES_LOST := 2
const FLEET_SHARE := 0.5
## How much more the council leans toward peace then, and how long before it is asked again.
const BEATEN_LEAN := 0.6
const ASK_GAP := 180.0
const LOST_CONFIDENCE := 8.0
const LOST_REVIEW := -10.0
const LOST_FEELINGS := {Councillor.Faction.HAWKS: -6.0, Councillor.Faction.DOVES: 2.0}


## A fleet at a rival's home.
class Siege:
	extends RefCounted
	var rival: Rival
	## Days in a row a frigate has held orbit with the defenders beaten.
	var held := 0
	var last_day := -1
	var fought := -INF
	## The yard defenses are destroyed, for as long as the fleet stays.
	var silenced := false
	## The defenders were beaten the last time they fought.
	var beaten := false


## A rival that asks for terms, and what the council chooses.
class Offer:
	extends RefCounted
	var rival: Rival
	var made := 0.0
	## When headquarters heard, and when the council chooses; -1 before that.
	var heard := -1.0
	var deadline := -1.0
	var advice := Term.NONE
	var chosen := Term.NONE
	var star := -1
	## The war ended some other way first.
	var lapsed := false

	func is_open() -> bool:
		return heard >= 0.0 and chosen == Term.NONE and not lapsed


## A war that went this far, for the record.
class Record:
	extends RefCounted
	var rival: Rival
	var began := 0.0
	var by_rival := false
	var ended := -1.0
	var won := false
	var lost := false


var sieges: Array[Siege] = []
var offers: Array[Offer] = []
var records: Array[Record] = []
## The day of the last vote on giving in, by rival id, and those the council has given in to.
var _asked := {}
var _yielding := {}
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 103 + 59)


func record(rival: Rival) -> Record:
	for i in range(records.size() - 1, -1, -1):
		if records[i].rival == rival and records[i].ended < 0.0:
			return records[i]
	return null


## A rival's request for terms that hasn't been settled, or null.
func offer_from(rival: Rival) -> Offer:
	for offer in offers:
		if offer.rival == rival and offer.chosen == Term.NONE and not offer.lapsed:
			return offer
	return null


func siege_of(rival: Rival) -> Siege:
	for siege in sieges:
		if siege.rival == rival:
			return siege
	return null


## Neither side has given in, so the fighting goes on.
func is_fought(sim: Simulation, rival: Rival) -> bool:
	return rival.open_war and Landings.is_open(sim, rival) and offer_from(rival) == null and not _yielding.has(rival.id)


# ---------- How it starts ----------

func can_ask(sim: Simulation, rival: Rival, day: float) -> bool:
	if not rival.at_war or rival.open_war or sim.government.ending or day - rival.war_day < AFTER or Landings.is_barred(sim, rival):
		return false
	if sim.war.pending_armistice(rival):
		return false
	var last := sim.war.last_open_motion(rival)
	return last == null or not last.is_open() and day - last.raised >= War.MOTION_GAP


## The Admiral asks the council for open war.
func ask(sim: Simulation, rival: Rival) -> War.Motion:
	if not can_ask(sim, rival, sim.now):
		return null
	return sim.war.raise(sim, rival, "because this war can't be won at the border", sim.now, true, true)


func _consider(sim: Simulation, rival: Rival, day: int) -> void:
	if not can_ask(sim, rival, day) or sim.government.seats(Councillor.Faction.HAWKS) == 0:
		return
	var since := maxf(day - Economy.YEAR, rival.war_day)
	var reason := ""
	if _colonies_lost(sim, rival, since) > 0:
		reason = "after it took one of our colonies"
	elif rival.blockaded_heard > since:
		reason = "after its warships blockaded one of our colonies"
	elif rival.envoy_killed_heard > since:
		reason = "after its warships killed the council's envoy"
	elif sim.combat.frigates_lost_to(rival.id, since, day) >= SUNK_REASON:
		reason = "after its warships destroyed %d of our frigates in a year" % sim.combat.frigates_lost_to(rival.id, since, day)
	if reason:
		sim.war.raise(sim, rival, reason, day, false, true)


# A rival that thinks itself strong enough may not wait for the council.
func _rival_considers(sim: Simulation, rival: Rival, day: int) -> void:
	var chance: float = RIVAL_STARTS.get(rival.intention, 0.0)
	if rival.open_war or not Landings.is_open(sim, rival) or chance <= 0.0 or rival.warships < maxi(1, Mandate.frigates(sim)):
		return
	if _rng.next() >= chance:
		return
	_begin(sim, rival, day, true)
	var border := Diplomacy.border_system(sim, rival)
	sim.send_report(day + sim.courier_delay(maxi(border, 0), 0.0), ("OPEN WAR: %s will no longer settle for the border. Its warships are coming for "
			+ "our colonies. The council sets the rules of engagement to War. %s") % [rival.name, Rival.RULES_TIPS[Rival.Rules.WAR]],
			"hos", true).then(_heard_started.bind(sim, rival))


func _begin(sim: Simulation, rival: Rival, day: float, by_rival: bool) -> void:
	rival.open_war = true
	rival.open_day = day
	var entry := Record.new()
	entry.rival = rival
	entry.began = day
	entry.by_rival = by_rival
	records.append(entry)
	_asked.erase(rival.id)
	Chronicle.note(sim, Chronicle.Kind.WAR, ("%s turned the war into open war." if by_rival
			else "The council voted for open war with %s.") % rival.name)


func _heard_started(sim: Simulation, rival: Rival) -> void:
	if not rival.open_war:
		return
	_set_rules(rival)
	sim.government.factions_feel(STARTED_FEELINGS)
	sim.news.post(sim, "open_war", rival)


static func _set_rules(rival: Rival) -> void:
	rival.rules = Rival.Rules.WAR
	rival.rules_day = roundi(maxf(rival.rules_day, rival.open_day))


## The council voted for open war.
func voted(sim: Simulation, motion: War.Motion, day: float) -> void:
	var rival := motion.rival
	if not rival.at_war or rival.open_war:
		return
	_begin(sim, rival, day, false)
	_set_rules(rival)
	var gov := sim.government
	gov.drift.shift(RegimeDrift.OPEN_WAR, day, "chose open war with %s" % rival.name)
	if motion.requested:
		gov.conduct.add(RegimeDrift.OPEN_WAR, day, "asked for open war with %s" % rival.name, Conduct.wants_talks(sim, rival))
	gov.factions_feel(FEELINGS)
	sim.news.post(sim, "open_war", rival)


## How much further a councillor leans against open war than against the war itself.
static func lean(sim: Simulation, member: Councillor) -> float:
	return LEAN + (TRADE_LEAN if member.faction == Councillor.Faction.INDUSTRIALISTS and sim.economy.colonies.size() >= MUCH_TO_LOSE else 0.0)


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	for rival in sim.rivals.list:
		if rival.open_war and not rival.at_war:
			_close(rival, day)
	var in_year := day % Economy.YEAR
	if day > 0 and (in_year == 0 or Readiness.QUARTER_DAYS.has(in_year)):
		for rival in sim.rivals.list:
			_consider(sim, rival, day)
			_rival_considers(sim, rival, day)
			_consider_giving_in(sim, rival, day)
	for rival in sim.rivals.list:
		if rival.open_war:
			_besiege(sim, rival, day)
			if day > rival.open_day and (day - roundi(rival.open_day)) % Economy.YEAR == 0:
				sim.government.factions_feel(YEARLY_FEELINGS)
	for offer in offers:
		if offer.is_open() and day >= offer.deadline:
			choose(sim, offer)


# The war ended, in whatever way.
func _close(rival: Rival, day: float) -> void:
	var entry := record(rival)
	if entry:
		entry.ended = day
	rival.open_war = false
	if rival.rules == Rival.Rules.WAR:
		rival.rules = Rival.Rules.DEFEND
	var offer := offer_from(rival)
	if offer:
		offer.lapsed = true
	_yielding.erase(rival.id)
	sieges = sieges.filter(func(s: Siege) -> bool: return s.rival != rival)


# ---------- The rival's campaign ----------

## The colony a rival goes for next, or -1: the easiest to reach and least guarded, and a big one
## only when there is nothing smaller. Ones that supply the fleet with fuel count as nearer. Never Sol.
func next_target(sim: Simulation, rival: Rival, ships: int) -> int:
	var best := -1
	var least := INF
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if (star == 0 or colony.stage >= Colony.Stage.CORE_WORLD or _is_target(sim, star)
				or sim.watch.frigates(star) >= ships or not sim.rivals._can_sail(sim, rival, star)):
			continue
		var effort := Rivals._distance(sim, rival, star) + GUARD_JUMPS * sim.watch.frigates(star) + (100.0 if colony.stage >= Colony.Stage.COLONY else 0.0)
		if effort < least:
			least = effort
			best = star
	return best


# Another rival may be on its way there already.
static func _is_target(sim: Simulation, star: int) -> bool:
	return sim.rivals.blockades.at(star) != null or sim.rivals.blockades.list.any(func(b: Blockades.Blockade) -> bool:
		return b.star == star and b.is_active())


static func _is_resting(sim: Simulation, rival: Rival, day: int) -> bool:
	return sim.rivals.blockades.list.any(func(b: Blockades.Blockade) -> bool:
		return b.rival == rival and b.ended >= 0.0 and day - b.ended < REST_DAYS)


## Each quarter of an open war a rival sends warships to cut off a colony, with no ultimatum first.
func campaign(sim: Simulation, rival: Rival, day: int) -> bool:
	if not is_fought(sim, rival) or not rival.shadow.is_home(day) or _is_resting(sim, rival, day):
		return false
	var share := HOME_SHARE if day - rival.home_attacked <= Economy.YEAR else Blockades.HOME_SHARE
	var going := mini(Blockades.MOST_SHIPS, rival.free_warships() - ceili(rival.warships * share * rival.trait_of("home_guard")))
	if going < Blockades.LEAST_SHIPS:
		return false
	var star := next_target(sim, rival, going)
	if star < 0:
		return false
	sim.rivals.blockades.launch(sim, rival, sim.economy.colony_at(star), going, day)
	return true


# ---------- Its home ----------

## The rival whose home a system is, if headquarters may order an attack on it.
func home_of(sim: Simulation, star: int) -> Rival:
	for rival in sim.rivals.list:
		if rival.home == star and rival.rules == Rival.Rules.WAR and Landings.is_open(sim, rival):
			return rival
	return null


static func is_home(sim: Simulation, star: int) -> bool:
	return sim.rivals != null and sim.rivals.list.any(func(r: Rival) -> bool: return r.home == star)


func can_order(sim: Simulation, ship: Ship, star: int) -> bool:
	return (home_of(sim, star) != null and ship.role == "frigate" and not ship.gone and not ship.laid_up and not ship.damage_known)


## Warships at a rival's home, able to defend it.
static func at_home(rival: Rival, day: int) -> int:
	return maxi(0, rival.free_warships() - (0 if rival.shadow.is_home(day) else rival.shadow.hulls.size()))


## Whether the fleet holds a rival's home, so that its yards build nothing.
func yards_closed(rival: Rival) -> bool:
	var siege := siege_of(rival)
	return siege != null and siege.held > 0


func _besiege(sim: Simulation, rival: Rival, day: int) -> void:
	var siege := siege_of(rival)
	if not is_fought(sim, rival):
		sieges.erase(siege)
		return
	if rival.warships <= 0:
		_sue(sim, rival, day, "It has no warships left.")
		return
	var fit := sim.rivals._frigates_in(sim, rival.home, day)
	if not fit.any(func(s: Ship) -> bool: return Combat._head(sim, s).retaking == rival.home):
		sieges.erase(siege)
		return
	if siege == null:
		siege = Siege.new()
		siege.rival = rival
		sieges.append(siege)
	var ships := at_home(rival, day)
	var wait := REFIT_DAYS if siege.beaten else Rivals.REGROUP_DAYS
	if (ships > 0 or not siege.silenced) and day - siege.fought >= wait:
		_storm(sim, siege, fit, ships, day)
		return
	if not siege.beaten or not fit.any(func(s: Ship) -> bool: return Uprisings._in_orbit(s, rival.home, day)):
		siege.held = 0
		return
	siege.held += 1
	rival.closed_days += 1
	if siege.held == 1:
		sim.send_report(day + sim.courier_delay(rival.home, 0.0), ("YARDS CLOSED: a frigate holds the orbit of %s, the home of %s, which can't build warships while "
				+ "it stays. Your staff expect %s to ask for terms after %d days of this.") % [sim.stars[rival.home].full_name(), rival.name, rival.name, BREAK_DAYS], "rep", true)
	if siege.held >= BREAK_DAYS:
		_sue(sim, rival, day, "Its yards have stood idle for %d days." % siege.held)


# The fleet fights what is at home, and the yard defenses until they are destroyed.
func _storm(sim: Simulation, siege: Siege, fit: Array[Ship], ships: int, day: int) -> void:
	var rival := siege.rival
	var out := mini(DEFENDERS, ships)
	var yard := 0 if siege.silenced else 1
	var guard := Rival.Detachment.new()
	guard.rival = rival
	guard.kind = Rival.Kind.WARSHIPS
	guard.count = out + yard
	guard.hulls.assign(range(out + yard).map(func(_i: int) -> float: return Battle.FRIGATE_HULL))
	guard.track.legs.append(Leg.stay(rival.home, 1.0, day, Leg.FOREVER))
	guard.target = rival.home
	guard.home_by = day
	guard.identified = true
	var had := rival.warships
	var losses := rival.losses
	var year := rival.year_losses
	var battle := sim.rivals.fight(sim, guard, fit, day, Battle.Cause.THEY_FIRED, true)
	sim.records.note_campaign("Siege of " + sim.stars[rival.home].short_name(), fit, rival.home, day,
			day + sim.courier_delay(rival.home, 0.0))
	var sunk := battle.raiders_met() - battle.raiders_left()
	# The yard defenses aren't warships, and are the last to go. A fleet that wins knocks them out.
	siege.silenced = siege.silenced or sunk > out or battle.is_won()
	sunk = mini(sunk, out)
	rival.warships = had - sunk
	rival.losses = losses + sunk
	rival.year_losses = year + sunk
	siege.fought = day
	siege.beaten = battle.is_won()
	if not siege.beaten:
		siege.held = 0
	if sim.credibility:
		sim.credibility.clashed(sim, rival, battle.is_won(), day)
	var first := rival.home_attacked < rival.open_day
	rival.home_attacked = day
	sim.send_report(day + sim.courier_delay(rival.home, 0.0), "HOME ATTACKED: the fleet fought %d warship%s of %s%s at its home, %s, and %s." % [
			out, "" if out == 1 else "s", rival.name, " and the yard defenses" if yard else "", sim.stars[rival.home].full_name(),
			"beat them" if siege.beaten else "was beaten off"], "rep" if siege.beaten else "hos", false).then(
			_heard_attack.bind(sim, rival, first, not siege.beaten))


func _heard_attack(sim: Simulation, rival: Rival, first: bool, failed: bool) -> void:
	if not failed and rival.open_war:
		sim.weariness.home_beaten(rival)
	if not first:
		return
	var gov := sim.government
	gov.drift.shift(RegimeDrift.HOME_ATTACKED, sim.now, "attacked a home of %s" % rival.name)
	gov.conduct.add(RegimeDrift.HOME_ATTACKED, sim.now, "attacked the home of %s" % rival.name, Conduct.wants_talks(sim, rival), failed)
	Chronicle.note(sim, Chronicle.Kind.WAR, "The fleet attacked the home of %s." % rival.name)
	for other in sim.rivals.list:
		if other != rival:
			other.change_trust(HOME_TRUST, sim.now)


# ---------- Victory ----------

func _sue(sim: Simulation, rival: Rival, day: int, why: String) -> void:
	var offer := Offer.new()
	offer.rival = rival
	offer.made = day
	offers.append(offer)
	sim.rivals.cease_fire(sim, rival, day)
	sim.send_report(day + sim.courier_delay(rival.home, 0.0), ("TERMS: %s asks for an end to the war. %s The council chooses what to ask of it in %d days: "
			+ "see the Council screen.") % [rival.name, why, roundi(CHOICE_DAYS)], "rep", true).then(_heard_offer.bind(offer, sim))


func _heard_offer(offer: Offer, sim: Simulation) -> void:
	offer.heard = sim.now
	offer.deadline = sim.now + CHOICE_DAYS


## The colony a beaten rival would hand over, or null: the nearest it still has.
func prize(sim: Simulation, rival: Rival) -> Landings.World:
	var best: Landings.World
	for world in sim.landings.list:
		if (world.rival == rival and not world.over and world.taken < 0.0 and sim.hops[world.star] < Simulation.UNREACHABLE
				and (best == null or sim.hops[world.star] < sim.hops[best.star])):
			best = world
	return best


func advise(sim: Simulation, offer: Offer, advice: Term) -> void:
	if not offer.is_open() or offer.advice == advice or advice == Term.COLONY and prize(sim, offer.rival) == null:
		return
	offer.advice = advice
	sim.add_log(sim.now, "You advise the council to ask %s for %s." % [offer.rival.name, TERM_NAMES[advice]], "cmd")


## The votes for each term, with the Admiral's advice.
func votes(sim: Simulation, offer: Offer) -> Array[int]:
	var result: Array[int] = [0, 0, 0, 0]
	var colony := prize(sim, offer.rival) != null
	for member in sim.government.councillors:
		match member.faction:
			Councillor.Faction.HAWKS:
				result[Term.COLONY if colony else Term.LIMIT] += 1
			Councillor.Faction.INDUSTRIALISTS:
				result[Term.REPARATIONS] += 1
			_:
				result[Term.LIMIT] += 1
	if offer.advice != Term.NONE:
		result[offer.advice] += Landings.advice_votes(sim)
	return result


## What the council would choose now. A tie goes as the Admiral advised.
func leading(sim: Simulation, offer: Offer) -> Term:
	var cast := votes(sim, offer)
	var best := Term.LIMIT
	for term: Term in [Term.REPARATIONS, Term.COLONY]:
		if cast[term] > cast[best]:
			best = term
	return offer.advice if offer.advice != Term.NONE and cast[offer.advice] == cast[best] else best


## The council chooses, and the war is over.
func choose(sim: Simulation, offer: Offer) -> void:
	if not offer.is_open():
		return
	var rival := offer.rival
	var cast := votes(sim, offer)
	offer.chosen = leading(sim, offer)
	var text := ""
	match offer.chosen:
		Term.COLONY:
			var world := prize(sim, rival)
			offer.star = world.star
			world.taken = sim.now
			var colony := sim.landings.join(sim, world, 1.0)
			world.settled = true
			sim.government.drift.shift(RegimeDrift.SIGNED_OVER, sim.now, "took a colony in the peace with %s" % rival.name)
			Chronicle.note(sim, Chronicle.Kind.COLONY, "%s handed %s over to Sol." % [Rivals._capitalized(rival.name), colony.name], colony.name)
			text = "%s is ours now, though its people never asked for it" % colony.name
		Term.REPARATIONS:
			rival.pays_until = sim.now + PAYMENT_YEARS * Economy.YEAR
			text = "it pays %d a year for %d years" % [roundi(PAYMENT), PAYMENT_YEARS]
		_:
			rival.limit_until = sim.now + LIMIT_YEARS * Economy.YEAR
			rival.warships = mini(rival.warships, maxi(LIMIT_SHIPS, rival.garrisoned))
			text = "it keeps no more than %d warships for %d years" % [LIMIT_SHIPS, LIMIT_YEARS]
	var entry := record(rival)
	if entry:
		entry.won = true
	var gov := sim.government
	gov.confidence = minf(100.0, gov.confidence + WON_CONFIDENCE)
	gov.factions_feel(WON_FEELINGS)
	gov.add_rival_note("Won the war with %s" % rival.name, WON_REVIEW)
	sim.news.post(sim, "war_won", rival)
	Chronicle.note(sim, Chronicle.Kind.WAR, "The war with %s was won." % rival.name)
	var settled := _end(sim, rival)
	sim.send_report(sim.now, "VICTORY: the council votes to ask %s for %s, with %d of %d votes, and it agrees: %s.%s The war is over." % [rival.name,
			TERM_NAMES[offer.chosen], cast[offer.chosen], cast[1] + cast[2] + cast[3], text, settled], "rep", true)


## What rivals pay this year, as far as they still do.
func payments(sim: Simulation, day: float) -> float:
	var total := 0.0
	for rival in sim.rivals.list if sim.rivals else ([] as Array[Rival]):
		if day < rival.pays_until and not rival.at_war:
			total += PAYMENT
	return total


# ---------- Defeat ----------

func _colonies_lost(sim: Simulation, rival: Rival, since: float) -> int:
	return sim.rivals.blockades.list.filter(func(b: Blockades.Blockade) -> bool:
		return b.rival == rival and b.outcome == Blockades.Outcome.SEIZED and b.ended_heard >= since).size()


## Whether a rival has the better of an open war, so that the Doves would give in.
func is_beaten(sim: Simulation, rival: Rival) -> bool:
	return is_fought(sim, rival) and (_colonies_lost(sim, rival, rival.open_day) >= COLONIES_LOST
			or Mandate.frigates(sim) < rival.warships * FLEET_SHARE)


func _consider_giving_in(sim: Simulation, rival: Rival, day: int) -> void:
	if sim.government.ending or not is_beaten(sim, rival) or day - _asked.get(rival.id, -INF) < ASK_GAP:
		return
	_asked[rival.id] = day
	var yes := 0
	for member in sim.government.councillors:
		yes += int(sim.war.peace_lean(sim, rival, member, day) + BEATEN_LEAN > 0.0)
	var no := sim.government.councillors.size() - yes
	var passed := yes > no
	var border := Diplomacy.border_system(sim, rival)
	var over := day + 2.0 * sim.courier_delay(maxi(border, 0), 0.0)
	sim.send_report(day, "COUNCIL: the Doves say the war with %s is lost, and move to end it on its terms. The motion %s, %d votes to %d.%s" % [rival.name,
			"passes" if passed else "fails", maxi(yes, no), mini(yes, no),
			" Its answer should be here about Day %d." % roundi(over) if passed else ""], "hos", true)
	if passed:
		_yielding[rival.id] = day
		sim.rivals.cease_fire(sim, rival, day)
		sim.send_report(over, "%s has answered the council." % Rivals._capitalized(rival.name), "cmd", false).then(_heard_defeat.bind(sim, rival))


func _heard_defeat(sim: Simulation, rival: Rival) -> void:
	if not _yielding.has(rival.id) or not rival.open_war:
		return
	var gov := sim.government
	var text := " It keeps what it took." if _colonies_lost(sim, rival, rival.open_day) else ""
	if _colonies_lost(sim, rival, rival.open_day) == 0 and sim.landings.held(rival).is_empty():
		var wanted := next_target(sim, rival, 1000)
		text = ""
		if wanted >= 0:
			var stage := sim.economy.colony_at(wanted).stage
			var colony := sim.rivals.cede(sim, rival, wanted)
			text = " It takes %s." % colony.name
			gov.factions_feel({Councillor.Faction.INDUSTRIALISTS: Rivals.HAND_OVER_TRADE[stage]})
	var entry := record(rival)
	if entry:
		entry.lost = true
	gov.lose_confidence(sim, LOST_CONFIDENCE)
	gov.factions_feel(LOST_FEELINGS)
	gov.add_rival_note("Lost the war with %s" % rival.name, LOST_REVIEW)
	sim.news.post(sim, "war_lost", rival)
	Chronicle.note(sim, Chronicle.Kind.WAR, "The war with %s was lost." % rival.name)
	# Worlds taken from it go back, whatever the council would like.
	for world in sim.landings.held(rival):
		world.decided = Landings.Advice.GIVE_BACK
	text += _end(sim, rival)
	sim.send_report(sim.now, "DEFEAT: the war with %s ends on its terms.%s" % [rival.name, text], "hos", true)


# The war is over on one side's terms: no treaty, but a rival with no wish to start again soon.
func _end(sim: Simulation, rival: Rival) -> String:
	var day := roundi(sim.now)
	var won := record(rival) != null and record(rival).won
	var peace := Diplomacy.Treaty.new()
	peace.rival = rival
	peace.peace = true
	for world in sim.landings.held(rival):
		if won and (world.decided == Landings.Advice.KEEP or world.decided == Landings.Advice.NONE and Landings.would_keep(sim, world)):
			peace.kept.append(world.star)
	var settled := sim.landings.settle(sim, peace)
	rival.at_war = false
	rival.war_ended = sim.now
	rival.rules = Rival.Rules.DEFEND
	rival.rules_day = day
	rival.content_until = maxf(rival.content_until, sim.now + QUIET_YEARS * Economy.YEAR)
	rival.set_step(mini(rival.step, Rival.Step.CLAIMS), day)
	sim.rivals.recall_warships(sim, rival, day)
	sim.diplomacy.call_off(sim, rival)
	sim.government.drift.shift(RegimeDrift.PEACE, sim.now, "made peace with %s" % rival.name)
	_close(rival, sim.now)
	return settled


# ---------- What the screens say ----------

func text(sim: Simulation, rival: Rival) -> String:
	var siege := siege_of(rival)
	if siege and siege.beaten and sim.now >= siege.fought + sim.courier_delay(rival.home, 0.0):
		return "Hold orbit until it asks for terms"
	return "Beat its warships, then hold orbit %d days" % BREAK_DAYS
