class_name Retaking
extends RefCounted
## Winning back a colony a rival took by force. Its settlers live under occupation, with a few of
## the rival's warships in orbit. Frigates sent to retake it fight the garrison, then hold the system
## until the colony is safe; the rival tries once to take it back. The council should agree first,
## but the Admiral may go without its leave and answer for it afterward.

## By the colony's stage when it fell: the warships left to guard it, and the days to hold it at least.
const GARRISON: Array[int] = [1, 1, 2]
const HOLD_DAYS: Array[int] = [30, 60, 90]
## It is never safe before the rival has had time to answer, and this many days more.
const ANSWER_DAYS := 10
## A garrison mends its ships after this many quiet days.
const MEND_DAYS := 90

## Leave to attack: a vote after this many days, good for this long, and asked for again no sooner.
const VOTE_DAYS := 30
const LEAVE_DAYS := 365.0
const ASK_GAP := 365.0
const LEAN := {
	Councillor.Faction.HAWKS: 0.8, Councillor.Faction.DOVES: -0.6, Councillor.Faction.INDUSTRIALISTS: 0.0,
}
## How much more the Industrialists want it back for each stage, and the staff's outlook, a friend
## of the Admiral and the Admiral's standing count.
const STAGE_LEAN := 0.25
const OUTLOOK_SHARE := 0.5
const TRUSTED := 0.3
const CONFIDENCE_LEAN := 0.3
const LEAVE_DOVES := -3.0
## At a review in the first two years, the chance that the Hawks demand it back, by regime.
const DEMANDED: Array[float] = [1.0, 0.75, 0.5, 0.3, 0.15]
const DEMAND_DAYS := 730.0
## Days on the spot, and to gather the frigates, that the mandate allows for.
const DEMAND_SLACK := 180.0

## What comes back: the share of its people, less so much for each year, and its loyalty.
const PEOPLE := 0.8
const PEOPLE_YEAR := 0.1
const PEOPLE_LEAST := 0.4
const FREED_LOYALTY := 60.0
const LOYALTY_YEAR := 10.0
const LOYALTY_LEAST := 30.0
const FREED_SUPPLIES := 60.0
const FREED_UNREST := 20.0

const FREED_CONFIDENCE := 6.0
const FREED_REVIEW := 10.0
const FREED_HAWKS := 6.0
const FREED_TRADE: Array[float] = [2.0, 4.0, 6.0]
const BEATEN_CONFIDENCE := 3.0
const BEATEN_REVIEW := -4.0
const BEATEN_FEELINGS := {Councillor.Faction.HAWKS: -2.0, Councillor.Faction.DOVES: -3.0}
const UNUSED_CONFIDENCE := 3.0
const UNUSED_REVIEW := -4.0
const UNUSED_FEELINGS := {
	Councillor.Faction.HAWKS: -5.0, Councillor.Faction.DOVES: 1.0, Councillor.Faction.INDUSTRIALISTS: -1.0,
}
## Attacking without leave. Confidence and review points are multiplied by the regime's share: a
## Hegemony shrugs, a Concord is appalled.
const DEFIED_CONFIDENCE := 8.0
const DEFIED_REVIEW := -8.0
const DEFIED_FEELINGS := {
	Councillor.Faction.HAWKS: 2.0, Councillor.Faction.DOVES: -8.0, Councillor.Faction.INDUSTRIALISTS: -2.0,
}
const DEFIED_SHARE: Array[float] = [0.4, 0.7, 1.0, 1.25, 1.5]

## The rival doesn't demand the colony again for this long.
const SPARED_DAYS := 730.0
## An attack this long after the last one is judged afresh.
const CAMPAIGN_DAYS := 365.0

enum Counter { NONE, COMING, SENT, DONE }


## A colony a rival took by force and holds.
class Occupation:
	extends RefCounted
	var rival: Rival
	var star := -1
	var colony: Colony
	var stage := Colony.Stage.OUTPOST
	## When headquarters heard that it fell.
	var began := 0.0
	## The warships left there; none once they are beaten.
	var garrison: Rival.Detachment
	## What headquarters last knew of them, and when.
	var known_ships := 0
	var known_day := 0.0
	## The council's vote on leave to attack: the day it is due, or -1; when it was last asked; and
	## the day leave runs out, or -1.
	var vote_day := -1.0
	var asked := -INF
	var leave_until := -1.0
	var leave_used := false
	## The latest attack on it, as the council will judge it.
	var act: Conduct.Act
	var mandate: Mandate
	var demanded := false
	## The attack under way: when it was last pressed, and what has been judged of it.
	var attacked := -INF
	var beaten := false
	var held_days := 0
	## Of those, days with a regiment on the ground, which count twice; and the day troops alone
	## must give it up, or -1.
	var troop_days := 0
	var troops_until := -1.0
	var hold := 0
	## The day headquarters expects the colony to be safe, or -1.
	var known_safe := -1.0
	var counter := Counter.NONE
	var counter_from := 0.0
	var freed := -1.0
	var freed_heard := -1.0

	func is_active() -> bool:
		return freed_heard < 0.0

	func name() -> String:
		return colony.name


## Every colony taken by force, newest last.
var list: Array[Occupation] = []
## Systems a rival may not demand again before a day.
var _spared := {}
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 79 + 47)


## The occupation of a system, or null.
func at(star: int) -> Occupation:
	for occupation in list:
		if occupation.star == star and occupation.is_active():
			return occupation
	return null


func active() -> Array[Occupation]:
	return list.filter(func(o: Occupation) -> bool: return o.is_active())


func is_spared(star: int, day: float) -> bool:
	return day < _spared.get(star, -INF)


## A colony has fallen, as headquarters hears: some of the warships that took it stay.
func seized(sim: Simulation, rival: Rival, colony: Colony, day: float) -> Occupation:
	var occupation := Occupation.new()
	occupation.rival = rival
	occupation.star = colony.star.id
	occupation.colony = colony
	occupation.stage = colony.stage
	occupation.began = day
	occupation.hold = maxi(HOLD_DAYS[mini(colony.stage, HOLD_DAYS.size() - 1)],
			_answer_days(sim, occupation))
	list.append(occupation)
	var shadow := rival.shadow
	var state := shadow.track.state_at(day)
	var there: bool = not state.is_jumping() and state.star == colony.star.id and not shadow.hulls.is_empty()
	var hulls: Array[float] = []
	var posted := mini(GARRISON[mini(colony.stage, GARRISON.size() - 1)], shadow.hulls.size() if there else rival.free_warships())
	for i in posted:
		hulls.append(shadow.hulls.pop_back() if there else Battle.FRIGATE_HULL)
	if there:
		_send_home_empty(rival, day)
	_post(occupation, hulls, day)
	occupation.known_ships = posted
	occupation.known_day = day
	return occupation


# The warships at home again, or none left on this trip.
static func _send_home_empty(rival: Rival, day: float) -> void:
	var shadow := rival.shadow
	shadow.count = shadow.hulls.size()
	if shadow.hulls.is_empty():
		shadow.track.legs.assign([Leg.stay(rival.home, 1.0, day, Leg.FOREVER)])
		shadow.home_by = day


func _post(occupation: Occupation, hulls: Array[float], day: float) -> void:
	occupation.garrison = post(occupation.rival, occupation.star, hulls, day)


## Warships of a rival that stay at a system to guard it.
static func post(rival: Rival, star: int, hulls: Array[float], day: float) -> Rival.Detachment:
	var garrison := Rival.Detachment.new()
	garrison.rival = rival
	garrison.kind = Rival.Kind.WARSHIPS
	garrison.mission = Rival.Mission.BLOCKADE
	garrison.count = hulls.size()
	garrison.hulls = hulls
	garrison.track.legs.append(Leg.stay(star, 1.0, day, Leg.FOREVER))
	garrison.target = star
	garrison.home_by = Leg.FOREVER
	garrison.identified = true
	rival.garrisoned += hulls.size()
	return garrison


# The garrison is beaten: whatever is left of it goes home.
static func _relieve(occupation: Occupation, posted: int) -> void:
	occupation.rival.garrisoned = maxi(0, occupation.rival.garrisoned - posted)
	occupation.garrison.hulls.clear()
	occupation.garrison.count = 0


# ---------- Leave to attack ----------

## A treaty, a ceasefire or an armistice forbids it, whatever the council said.
static func is_barred(sim: Simulation, occupation: Occupation) -> bool:
	var rival := occupation.rival
	if sim.diplomacy and (sim.diplomacy.treaty_with(rival) or sim.diplomacy.ceasefire_with(rival)):
		return true
	return sim.war != null and sim.war.armistice_with(rival) != null


## Whether the council agrees to an attack: in a war, by a mandate, or by a vote.
static func has_leave(occupation: Occupation, day: float) -> bool:
	return (occupation.rival.at_war or day <= occupation.leave_until
			or occupation.mandate != null and occupation.mandate.state == Mandate.State.OPEN)


func can_ask(sim: Simulation, occupation: Occupation) -> bool:
	return (occupation.is_active() and occupation.freed < 0.0 and occupation.vote_day < 0.0 and sim.government.ending == ""
			and not has_leave(occupation, sim.now) and not is_barred(sim, occupation) and sim.now >= occupation.asked + ASK_GAP)


func ask(sim: Simulation, occupation: Occupation) -> void:
	if not can_ask(sim, occupation):
		return
	occupation.asked = sim.now
	occupation.vote_day = ceilf(sim.now) + VOTE_DAYS
	sim.add_log(sim.now, "You ask the council for leave to retake %s from %s. Your staff's outlook: %s. It votes on Day %d." % [
			occupation.name(), occupation.rival.name,
			War.OUTLOOK_NAMES[outlook(sim, occupation)].to_lower(), roundi(occupation.vote_day)], "cmd")


## What the staff think of the chances: our frigates against the garrison, or the warships that may
## come to take the colony back if there are more of those.
static func outlook(sim: Simulation, occupation: Occupation) -> War.Outlook:
	var odds := Mandate.frigates(sim) / float(maxi(occupation.known_ships, Blockades.MOST_SHIPS))
	for each in range(War.Outlook.CAN_WIN, War.Outlook.CANNOT_WIN, -1):
		if odds >= War.ODDS_FOR[each]:
			return each as War.Outlook
	return War.Outlook.CANNOT_WIN


## How a councillor leans: above zero votes for it.
func lean(sim: Simulation, occupation: Occupation, member: Councillor) -> float:
	var result: float = LEAN[member.faction]
	if member.faction == Councillor.Faction.INDUSTRIALISTS:
		result += STAGE_LEAN * occupation.stage
	result += War.OUTLOOK_WEIGHT[outlook(sim, occupation)] * OUTLOOK_SHARE
	result += (sim.government.confidence - 50.0) / 50.0 * CONFIDENCE_LEAN
	result += sim.opinion.war_lean(sim)
	return result + (TRUSTED if Government.backs_request(member) else 0.0)


func _vote(sim: Simulation, occupation: Occupation, day: int) -> void:
	occupation.vote_day = -1.0
	if is_barred(sim, occupation) or has_leave(occupation, day):
		return
	var members := sim.government.councillors
	var yes := members.filter(func(m: Councillor) -> bool: return lean(sim, occupation, m) > 0.0).size()
	var no := members.size() - yes
	if yes > no:
		occupation.leave_until = day + LEAVE_DAYS
		occupation.leave_used = false
		sim.government.factions_feel({Councillor.Faction.DOVES: LEAVE_DOVES})
	sim.send_report(day, "COUNCIL: the vote on retaking %s %s, %d votes to %d.%s" % [occupation.name(),
			"passes" if yes > no else "fails", maxi(yes, no), mini(yes, no),
			" You have leave to attack %s there until Day %d. It is not a war." % [occupation.rival.name, roundi(occupation.leave_until)]
			if yes > no else " You may ask again in a year."], "cmd", true)


# At a review the Hawks may demand it back. Under a Hegemony they always do.
func _demand(sim: Simulation, occupation: Occupation, day: int) -> void:
	var gov := sim.government
	if (occupation.demanded or occupation.freed >= 0.0 or gov.ending or day - occupation.began > DEMAND_DAYS
			or gov.seats(Councillor.Faction.HAWKS) == 0 or is_barred(sim, occupation)):
		return
	if gov.refusals.rests(Mandate.Kind.RETAKE, day):
		return
	if _rng.next() >= DEMANDED[gov.regime()]:
		return
	occupation.demanded = true
	occupation.vote_day = -1.0
	occupation.mandate = gov.add_mandate(sim, Mandate.Kind.RETAKE, occupation.star, occupation.rival.id,
			"The Hawks want %s back, and answer" % occupation.name(), occupation.hold + DEMAND_SLACK)


# ---------- As time passes ----------

func run_day(sim: Simulation, day: int) -> void:
	for occupation in active():
		if occupation.freed >= 0.0:
			_call_off(sim, occupation, day)
			continue
		if is_barred(sim, occupation):
			_stop(sim, occupation, day)
			continue
		if occupation.vote_day >= 0.0 and day >= occupation.vote_day:
			_vote(sim, occupation, day)
		if day % Economy.YEAR == 0:
			_demand(sim, occupation, day)
		if occupation.leave_until >= 0.0 and day > occupation.leave_until:
			_lapse(sim, occupation, day)
		_mend(occupation, day)
		_counterattack(sim, occupation, day)
		var here := _frigates_at(sim, occupation, day)
		if here.is_empty():
			# Troops keep what has been won for a while, but win nothing more.
			if occupation.held_days > 0 and day >= occupation.troops_until:
				_let_go(sim, occupation, day, "The frigates have left %s, and %s holds it again.")
			continue
		if occupation.garrison.hulls.is_empty():
			occupation.held_days += 1
			if not Landings.regiments(sim, occupation.star, day).is_empty():
				occupation.troop_days += 1
			if (occupation.held_days >= occupation.hold or occupation.held_days + occupation.troop_days >= occupation.hold
					and occupation.held_days >= _answer_days(sim, occupation)):
				_free(sim, occupation, day)
		elif day - occupation.garrison.fought >= Rivals.REGROUP_DAYS:
			_attack(sim, occupation, day)


# Frigates sent to retake it, and any others there with them; in a war, all that are there.
func _frigates_at(sim: Simulation, occupation: Occupation, day: int) -> Array[Ship]:
	var here: Array[Ship] = sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up and sim.economy.system_of(s, day) == occupation.star)
	if occupation.rival.at_war or here.any(func(s: Ship) -> bool: return Combat._head(sim, s).retaking == occupation.star):
		return here
	return []


## Whether the council lets frigates into a system to retake it.
func is_allowed(sim: Simulation, star: int) -> bool:
	var occupation := at(star)
	return occupation != null and not is_barred(sim, occupation) and has_leave(occupation, sim.now)


## Whether a frigate is in a rival's system to retake it, which the council judges for itself.
func covers(sim: Simulation, ship: Ship, star: int, day: float) -> bool:
	var occupation := at(star)
	return (occupation != null and not is_barred(sim, occupation)
			and (Combat._head(sim, ship).retaking == star or has_leave(occupation, day)))


func _attack(sim: Simulation, occupation: Occupation, day: int) -> void:
	var fit := sim.rivals._frigates_in(sim, occupation.star, day)
	if fit.is_empty():
		return
	var rival := occupation.rival
	if day - occupation.attacked > CAMPAIGN_DAYS:
		_begin(sim, occupation, day)
	occupation.attacked = day
	var posted := occupation.garrison.hulls.size()
	var battle := sim.rivals.fight(sim, occupation.garrison, fit, day, Battle.Cause.THEY_FIRED, true)
	if sim.credibility:
		sim.credibility.clashed(sim, rival, battle.is_won(), day)
	var heard := day + sim.courier_delay(occupation.star, 0.0)
	if battle.is_won() or occupation.garrison.hulls.is_empty():
		_relieve(occupation, posted)
		occupation.held_days = 0
		if occupation.counter == Counter.NONE:
			occupation.counter = Counter.COMING
			occupation.counter_from = day + _news_to_rival(sim, occupation)
		sim.send_report(heard, "The way to %s is open. Frigates must hold the system until about Day %d to free it." % [
				occupation.name(), day + occupation.hold], "rep", true).then(
				_heard_open.bind(occupation, day, float(day + occupation.hold)))
		return
	rival.garrisoned -= posted - occupation.garrison.hulls.size()
	var left := occupation.garrison.hulls.size()
	sim.send_report(heard, "ATTACK FAILED: %s still holds %s, with %d warship%s." % [rival.name, occupation.name(), left,
			"" if left == 1 else "s"], "hos", false).then(_heard_failed.bind(sim, occupation, day, left, not occupation.beaten))
	occupation.beaten = true


# The first shots of an attack: whether the council agreed is settled now, and heard with the news.
func _begin(sim: Simulation, occupation: Occupation, day: int) -> void:
	var rival := occupation.rival
	occupation.beaten = false
	occupation.leave_used = true
	occupation.act = null
	rival.stirred += Rivals.FIRED_ON * rival.trait_of("grudge")
	if rival.at_war:
		return
	rival.change_trust(Rival.TRUST_FIRED, day)
	var allowed := has_leave(occupation, day)
	occupation.act = sim.government.conduct.add(RegimeDrift.RETAKING if allowed else RegimeDrift.RETAKING_DEFIED,
			day + sim.courier_delay(occupation.star, 0.0), "attacked %s to win back %s%s" % [
			rival.name, occupation.name(), "" if allowed else " without leave"], Conduct.wants_talks(sim, rival))
	if allowed:
		sim.government.drift.shift(RegimeDrift.RETAKING, day, "fought to win back a colony")
		return
	sim.government.drift.shift(RegimeDrift.RETAKING_DEFIED, day, "attacked a rival against the council's will")
	sim.send_report(day + sim.courier_delay(occupation.star, 0.0),
			"WITHOUT LEAVE: the council learns that you attacked %s at %s without asking it." % [rival.name, occupation.name()],
			"hos", true).then(_heard_defied.bind(sim, occupation))


# A garrison left alone long enough is as good as new.
static func _mend(occupation: Occupation, day: int) -> void:
	if day - occupation.garrison.fought == MEND_DAYS:
		occupation.garrison.hulls.fill(Battle.FRIGATE_HULL)


func _let_go(sim: Simulation, occupation: Occupation, day: int, why: String) -> void:
	occupation.held_days = 0
	occupation.troop_days = 0
	sim.send_report(day + sim.courier_delay(occupation.star, 0.0), why % [occupation.name(), occupation.rival.name],
			"hos", true).then(_heard_lost_hold.bind(occupation, day, occupation.garrison.hulls.size()))


# A treaty, ceasefire or armistice came first: the attack is off, and so is the council's leave.
func _stop(sim: Simulation, occupation: Occupation, day: int) -> void:
	for ship in sim.ships:
		if ship.retaking == occupation.star:
			ship.retaking = -1
	occupation.held_days = 0
	occupation.known_safe = -1.0
	occupation.leave_until = -1.0
	occupation.vote_day = -1.0
	_call_off(sim, occupation, day)
	if occupation.mandate and occupation.mandate.state == Mandate.State.OPEN:
		sim.government.withdraw(sim, occupation.mandate, "The council has come to terms with %s." % occupation.rival.name)
	occupation.mandate = null


func _lapse(sim: Simulation, occupation: Occupation, day: int) -> void:
	occupation.leave_until = -1.0
	if occupation.leave_used:
		return
	var gov := sim.government
	gov.factions_feel(UNUSED_FEELINGS)
	gov.add_rival_note("Asked for leave to retake %s and never tried" % occupation.name(), UNUSED_REVIEW)
	sim.send_report(day, "COUNCIL: your leave to retake %s has run out, and no frigate fought for it." % occupation.name(), "hos", true)
	gov.lose_confidence(sim, UNUSED_CONFIDENCE)


# ---------- The counterattack ----------

## Whether a rival's warships are out to take a colony back.
func is_countering(rival: Rival) -> bool:
	return list.any(func(o: Occupation) -> bool: return o.rival == rival and o.counter == Counter.SENT)


static func _news_to_rival(sim: Simulation, occupation: Occupation) -> float:
	return news_days(sim, occupation.star, occupation.rival)


## Days for news from a system to reach a rival's home.
static func news_days(sim: Simulation, star: int, rival: Rival) -> float:
	return maxi(0, sim.find_route(star, rival.home).size() - 1) * Simulation.JUMP_DAYS + sim.era.courier_days


# Days before the rival has had time to answer.
static func _answer_days(sim: Simulation, occupation: Occupation) -> int:
	return ceili(_news_to_rival(sim, occupation) + _jumps_from(sim, occupation) * Simulation.JUMP_DAYS) + ANSWER_DAYS


static func _jumps_from(sim: Simulation, occupation: Occupation) -> int:
	return maxi(0, sim.find_route(occupation.star, occupation.rival.home).size() - 1)


func _counterattack(sim: Simulation, occupation: Occupation, day: int) -> void:
	var rival := occupation.rival
	var shadow := rival.shadow
	if occupation.counter == Counter.SENT:
		if shadow.is_home(day) or shadow.mission != Rival.Mission.COUNTERATTACK or shadow.target != occupation.star:
			occupation.counter = Counter.DONE
		return
	if occupation.counter != Counter.COMING or day < occupation.counter_from:
		return
	var stay := maxf(occupation.hold, Landings.HOLD_ALONE + 10.0
			if not Landings.regiments(sim, occupation.star, day).is_empty() else 0.0)
	occupation.counter = strike_back(sim, rival, occupation.star, stay, day)


## A rival sends up to three warships to take a world back: SENT, still COMING while it waits for
## them to be free, or DONE if it has none to send.
static func strike_back(sim: Simulation, rival: Rival, star: int, stay: float, day: int) -> Counter:
	var shadow := rival.shadow
	if sim.rivals.blockades.of(rival) or sim.retaking.is_countering(rival) or sim.landings.is_countering(rival):
		return Counter.COMING
	if not shadow.is_home(day):
		sim.rivals._recall(sim, shadow, day)
		return Counter.COMING
	var going := mini(Blockades.MOST_SHIPS, rival.free_warships()
			- ceili(rival.warships * Blockades.HOME_SHARE * rival.trait_of("home_guard")))
	if going < 1 or not Rivals.in_range(rival, star) or sim.find_route(rival.home, star).size() < 2:
		return Counter.DONE
	shadow.mission = Rival.Mission.COUNTERATTACK
	shadow.count = going
	shadow.hulls.assign(range(going).map(func(_i: int) -> float: return Battle.FRIGATE_HULL))
	shadow.stopped.clear()
	shadow.raided = false
	shadow.answering = -1
	sim.rivals._dispatch(sim, shadow, day, star, stay)
	return Counter.SENT


## Its warships are back at the colony: they fight whoever holds it, and if nobody can, stay.
func on_station(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	var occupation := at(star)
	if occupation == null or occupation.freed >= 0.0 or not occupation.garrison.hulls.is_empty():
		return
	var fit := sim.rivals._frigates_in(sim, star, day)
	if fit.is_empty():
		var troops := Landings.regiments(sim, star, day)
		if not troops.is_empty():
			if occupation.troops_until < 0.0:
				occupation.troops_until = day + Landings.HOLD_ALONE
				Landings.tell_alone(sim, star, occupation.rival, day)
			if day < occupation.troops_until:
				return
		var hulls: Array[float] = detachment.hulls.duplicate()
		detachment.hulls.clear()
		_send_home_empty(detachment.rival, day)
		_post(occupation, hulls, day)
		occupation.counter = Counter.DONE
		_let_go(sim, occupation, day, "COUNTERATTACK: %s is lost again. The warships of %s are back in force.")
		return
	if day - detachment.fought < Rivals.REGROUP_DAYS:
		return
	var battle := sim.rivals.fight(sim, detachment, fit, day, Battle.Cause.THEY_FIRED, true)
	if sim.credibility:
		sim.credibility.clashed(sim, detachment.rival, battle.is_won(), day)


# The colony is safe, or the fighting is over: warships on their way turn back.
func _call_off(sim: Simulation, occupation: Occupation, day: int) -> void:
	if occupation.counter == Counter.SENT and occupation.rival.shadow.mission == Rival.Mission.COUNTERATTACK:
		sim.rivals._recall(sim, occupation.rival.shadow, day)
	if occupation.counter != Counter.NONE:
		occupation.counter = Counter.DONE


# ---------- The colony comes back ----------

func _free(sim: Simulation, occupation: Occupation, day: int) -> void:
	occupation.freed = day
	sim.records.note_all(ServiceRecords.Kind.LANDING, Landings.regiments(sim, occupation.star, day), occupation.star, day,
			day + sim.courier_delay(occupation.star, 0.0))
	var here := ServiceRecords.present(sim, occupation.star, day)
	var heard := day + sim.courier_delay(occupation.star, 0.0)
	sim.records.note_war(occupation.rival, here, occupation.star, day, heard)
	sim.records.note_campaign("Liberation of " + occupation.name(), here, occupation.star, day, heard)
	var years := floorf(maxf(0.0, day - occupation.began) / Economy.YEAR)
	var colony := occupation.colony
	colony.population *= maxf(PEOPLE_LEAST, PEOPLE - PEOPLE_YEAR * years)
	colony.stage = Colony.Stage.OUTPOST
	for stage in range(occupation.stage, 0, -1):
		if colony.population >= Colony.STAGE_POPULATION[stage]:
			colony.stage = stage as Colony.Stage
			break
	colony.loyalty = maxf(LOYALTY_LEAST, FREED_LOYALTY - LOYALTY_YEAR * years)
	colony.supplies = FREED_SUPPLIES
	colony.unrest = FREED_UNREST
	colony.stock = 0.0
	colony.output = 0.0
	colony.slowdown = false
	colony.slowed = -INF
	colony.turned_down = 0
	colony.petitioned = -INF
	colony.attacked = -INF
	colony.complaints.clear()
	colony.supply_warning_sent = false
	colony.unrest_warning_sent = false
	colony.record(day)
	sim.send_report(day + sim.courier_delay(occupation.star, 0.0),
			"COLONY FREED: %s is ours again since Day %d, with %s people. It has supplies for %d days, so send a cargo transport." % [
			colony.name, day, Colony.people_text(colony.population), roundi(FREED_SUPPLIES)], "rep", true).then(
			_heard_freed.bind(sim, occupation))


func _heard_freed(sim: Simulation, occupation: Occupation) -> void:
	var day := sim.now
	var star := sim.stars[occupation.star]
	var rival := occupation.rival
	var gov := sim.government
	occupation.freed_heard = day
	occupation.known_safe = -1.0
	star.rival = -1
	rival.systems.erase(star.id)
	rival.reach = sim.count_hops(rival.systems)
	sim.economy.reclaim_colony(sim, occupation.colony)
	_spared[star.id] = day + SPARED_DAYS
	rival.set_step(mini(rival.step, Rival.Step.CLAIMS), roundi(day))
	for ship in sim.ships:
		if ship.retaking == star.id:
			ship.retaking = -1
		if ship.ordered_retaking == star.id:
			ship.ordered_retaking = -1
	gov.confidence = minf(100.0, gov.confidence + FREED_CONFIDENCE)
	gov.factions_feel({Councillor.Faction.HAWKS: FREED_HAWKS,
			Councillor.Faction.INDUSTRIALISTS: FREED_TRADE[mini(occupation.stage, FREED_TRADE.size() - 1)]})
	gov.add_rival_note("Took %s back from %s" % [occupation.name(), rival.name], FREED_REVIEW)
	sim.news.post(sim, "retaken", rival, star.id)
	Chronicle.note(sim, Chronicle.Kind.COLONY, "The fleet took %s back from %s." % [occupation.name(), rival.name], occupation.name())


# ---------- What headquarters hears ----------

func _heard_open(occupation: Occupation, day: int, safe: float) -> void:
	occupation.known_ships = 0
	occupation.known_day = day
	occupation.known_safe = safe


func _heard_failed(sim: Simulation, occupation: Occupation, day: int, left: int, first: bool) -> void:
	occupation.known_ships = left
	occupation.known_day = day
	if occupation.act:
		occupation.act.failed = true
	if not first:
		return
	var gov := sim.government
	gov.factions_feel(BEATEN_FEELINGS)
	gov.add_rival_note("Failed to take %s back from %s" % [occupation.name(), occupation.rival.name], BEATEN_REVIEW)
	gov.lose_confidence(sim, BEATEN_CONFIDENCE)


func _heard_lost_hold(occupation: Occupation, day: int, left: int) -> void:
	occupation.known_safe = -1.0
	occupation.known_ships = left
	occupation.known_day = day


func _heard_defied(sim: Simulation, occupation: Occupation) -> void:
	var gov := sim.government
	var share := DEFIED_SHARE[gov.regime()]
	gov.factions_feel(DEFIED_FEELINGS)
	gov.add_rival_note("Attacked %s at %s without the council's leave" % [occupation.rival.name, occupation.name()], DEFIED_REVIEW * share)
	gov.lose_confidence(sim, DEFIED_CONFIDENCE * share)


# ---------- What the screens say ----------

## Whether headquarters may order a ship to retake a system.
func can_order(sim: Simulation, ship: Ship, star: int) -> bool:
	var occupation := at(star)
	return (occupation != null and occupation.freed_heard < 0.0 and not is_barred(sim, occupation) and ship.role == "frigate"
			and not ship.gone and not ship.laid_up and not ship.damage_known)


func leave_text(sim: Simulation, occupation: Occupation) -> String:
	if is_barred(sim, occupation):
		return "Barred by the terms agreed with %s" % occupation.rival.name
	if occupation.rival.at_war:
		return "Yes: we are at war"
	if occupation.mandate and occupation.mandate.state == Mandate.State.OPEN:
		return "Yes: the council has ordered it"
	if sim.now <= occupation.leave_until:
		return "Yes, until Day %d" % roundi(occupation.leave_until)
	if occupation.vote_day >= 0.0:
		return "The council votes on Day %d" % roundi(occupation.vote_day)
	return "No"
