class_name Reserve
extends RefCounted
## Two old frigates in storage at Sol, which the council lends the Admiral in a crisis for a year.
## They keep their own crews and hulls, and the council pays their upkeep.

## Saved games hold this by number.
enum Price { CONFIDENCE, BUDGET }

const NAMES: Array[String] = ["Veteran", "Stalwart"]
## Days before they are ready, how long they stay, and how long before they can be called again.
const READY_DAYS := 30.0
const STAY_DAYS := 365.0
const GAP := 1095.0
## Days before they are due back that the Admiral is reminded.
const NOTICE_DAYS := 90.0
## What the Admiral pays, one or the other.
const CONFIDENCE_COST := 5.0
const BUDGET_COST := 4.0
## How the factions feel about it. The Doves don't mind if a colony is already suffering.
const HAWKS := 3.0
const DOVES := -3.0


## Trouble at a colony that the council would send them for.
class Crisis:
	extends RefCounted
	var star := -1
	## For example "3 raider ships made demands of Farrow".
	var what := ""
	var by_raiders := true
	## A colony is already being robbed or starved.
	var is_grave := false

	## How the factions take calling the frigates up for it.
	func feelings() -> Dictionary:
		return {Councillor.Faction.HAWKS: HAWKS} if is_grave else {Councillor.Faction.HAWKS: HAWKS, Councillor.Faction.DOVES: DOVES}


## The frigates' ids, once they have first been called.
var ships: Array[int] = []
## The day they were last called, the day they are ready, and the day they are due back.
var called := -INF
var ready_day := INF
var until := INF
## They were called and haven't all gone back yet.
var is_out := false
var _reminded := false


func _init(_sim: Simulation = null) -> void:
	pass


# ---------- What headquarters knows ----------

## The trouble that counts as a crisis, worst first, as far as headquarters knows.
static func crises(sim: Simulation) -> Array[Crisis]:
	var grave: Array[Crisis] = []
	var others: Array[Crisis] = []
	for colony in sim.economy.known_colonies(sim.now):
		var crisis := _crisis_at(sim, colony)
		if crisis:
			(grave if crisis.is_grave else others).append(crisis)
	return grave + others


static func _crisis_at(sim: Simulation, colony: Colony) -> Crisis:
	var star := colony.star.id
	var crisis := Crisis.new()
	crisis.star = star
	var blockade := sim.rivals.blockades.known_at(star) if sim.rivals else null
	if blockade and blockade.is_active():
		crisis.what = "%s is blockading %s" % [blockade.rival.name, colony.name]
		crisis.by_raiders = false
		crisis.is_grave = true
		return crisis
	var guard := known_guard(sim, star)
	var demand := sim.demands.known_at(sim, star)
	if demand and demand.count > guard:
		crisis.is_grave = Demands.known_camp(sim, demand)
		if crisis.is_grave:
			crisis.what = "%s are camped at %s" % [demand.who(), colony.name]
			return crisis
		if demand.answer != Demands.Answer.PAY:
			crisis.what = "%s made demands of %s" % [demand.who(), colony.name]
			return crisis
	for raider in sim.raiders:
		if (raider.is_known() and raider.known_star == star and raider.known_count > guard
				and sim.now - raider.known_heard <= SIGHTING_DAYS):
			crisis.what = "%d raider ship%s seen at %s" % [raider.known_count, " was" if raider.known_count == 1 else "s were", colony.name]
			return crisis
	return null


## Raiders count as being at a colony for this long after the news of them.
const SIGHTING_DAYS := 60.0


## The guard headquarters believes to be in a system, in frigates.
static func known_guard(sim: Simulation, star: int) -> float:
	return sim.ships.filter(func(s: Ship) -> bool:
		if s.role != "frigate" or s.gone or s.laid_up or s.damage_known:
			return false
		var state := sim.last_known(s).state
		return not state.is_jumping() and state.star == star).size() + sim.corvettes.known_guard(sim, star).size() * Corvettes.WORTH


## How many of the two are left.
func left(sim: Simulation) -> int:
	return NAMES.size() - ships.filter(func(id: int) -> bool: return not sim.ships[id].alive).size()


## Whether they could be called now, if there were a crisis.
func is_ready_to_call(sim: Simulation) -> bool:
	return (not is_out and sim.now - called >= GAP and not sim.is_over()
			and ships.filter(func(id: int) -> bool: return sim.ships[id].gone).size() < NAMES.size())


## The crisis the council would lend them for, or null.
func offer(sim: Simulation) -> Crisis:
	if not is_ready_to_call(sim):
		return null
	var known := crises(sim)
	return null if known.is_empty() else known[0]


## Whether the Admiral can pay this way: not with the last of the council's Confidence.
static func can_pay(sim: Simulation, price: Price) -> bool:
	return price == Price.BUDGET or sim.government.confidence > CONFIDENCE_COST


## Open mandates that have nothing to do with a crisis, and so would get another year.
static func can_wait(sim: Simulation) -> Array[Mandate]:
	var known := crises(sim)
	var raiders := known.any(func(c: Crisis) -> bool: return c.by_raiders)
	return sim.government.mandates.filter(func(m: Mandate) -> bool:
		return (m.state == Mandate.State.OPEN and m.deadline_year > 0 and m.due_day < 0.0
				and (sim.term_years == 0 or m.deadline_year < sim.term_years)
				and not (raiders and m.kind in [Mandate.Kind.DESTROY_CLAN, Mandate.Kind.SAFE_SHIPPING])
				and not known.any(func(c: Crisis) -> bool: return c.star == m.star)))


# ---------- What the Admiral does ----------

func call_up(sim: Simulation, price: Price) -> void:
	var crisis := offer(sim)
	if crisis == null or not can_pay(sim, price):
		return
	called = sim.now
	ready_day = ceilf(sim.now + READY_DAYS)
	until = ready_day + STAY_DAYS
	is_out = true
	_reminded = false
	var waiting := can_wait(sim)
	for mandate in waiting:
		mandate.deadline_year += 1
	sim.government.factions_feel(crisis.feelings())
	var text := "%s. The council calls up the reserve, for %s: ready at Sol on Day %d." % [crisis.what.left(1).to_upper() + crisis.what.substr(1),
			"%d Confidence" % roundi(CONFIDENCE_COST) if price == Price.CONFIDENCE else "%d of next year's budget" % roundi(BUDGET_COST),
			roundi(ready_day)]
	if not waiting.is_empty():
		text += " %d mandate%s get%s another year." % [waiting.size(), "" if waiting.size() == 1 else "s", "s" if waiting.size() == 1 else ""]
	sim.add_log(sim.now, text, "cmd")
	if price == Price.BUDGET:
		sim.economy.owed += BUDGET_COST
	else:
		sim.government.lose_confidence(sim, CONFIDENCE_COST)


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	if not is_out:
		return
	if day == roundi(ready_day):
		_commission(sim, day)
	elif day > ready_day:
		if not _reminded and day >= until - NOTICE_DAYS:
			_reminded = true
			var out := _serving(sim)
			if not out.is_empty():
				sim.send_report(day, "The council wants %s back in storage from Day %d. Any ships that sail under them come home too." % [
						Combat.names(out), roundi(until)], "rep", true, Alerts.Kind.SHIP)
		if day >= until:
			_take_back(sim, day)


# Those still in service, as far as headquarters knows.
func _serving(sim: Simulation) -> Array[Ship]:
	var result: Array[Ship] = []
	for id in ships:
		if not sim.ships[id].gone and not sim.ships[id].laid_up:
			result.append(sim.ships[id])
	return result


func _commission(sim: Simulation, day: int) -> void:
	if ships.is_empty():
		for its_name in NAMES:
			var ship := Ship.new(sim.ships.size(), its_name, "frigate")
			ship.reserve = true
			ship.ready_day = day
			sim.ships.append(ship)
			ships.append(ship.id)
	var ready: Array[Ship] = []
	for id in ships:
		var ship := sim.ships[id]
		if not ship.alive:
			continue
		ship.laid_up = false
		ship.hull = ship.full_hull()
		ship.salvos = Ship.FULL_SALVOS
		ship.drive_hit = false
		ship.pdc_hit = false
		ship.system_work = 0.0
		ship.learn()
		ready.append(ship)
	sim.send_report(day, "%s %s ready at Sol, on loan until Day %d. They are old: their hulls take %d%% of what a new frigate's does." % [
			Combat.names(ready), "is" if ready.size() == 1 else "are", roundi(until), roundi(Ship.RESERVE_HULL * 100.0)], "rep", true, Alerts.Kind.SHIP)


# The council wants them back. They are ordered home, however often they are sent elsewhere, and
# go into storage once they are free at Sol.
func _take_back(sim: Simulation, day: int) -> void:
	var out := _serving(sim)
	if out.is_empty():
		is_out = false
		return
	for ship in out:
		if not ship.alive or ship.damage_known:
			continue
		if sim.economy.can_lay_up(sim, ship) and not ship.damaged:
			_store(sim, ship, day)
		elif not _is_coming_home(sim, ship):
			sim.order_ship(ship, 0)
	if _serving(sim).is_empty():
		is_out = false


static func _is_coming_home(sim: Simulation, ship: Ship) -> bool:
	if ship.ordered_leader >= 0 or ship.ordered_hunting or ship.ordered_duty or not ship.ordered_patrol.is_empty():
		return false
	var state := sim.last_known(ship).state
	return ship.ordered_star == 0 or ship.ordered_star < 0 and not state.is_jumping() and state.star == 0


func _store(sim: Simulation, ship: Ship, day: int) -> void:
	sim.depots.release(sim, ship)
	ship.laid_up = true
	sim.combat.stand_down(sim, ship)
	sim.roster.stored(ship, day)
	sim.add_log(day, "%s goes back into storage at Sol." % ship.name, "rep")
