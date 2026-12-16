class_name Economy
extends RefCounted
## The civilian economy: what the home world needs, what the colonies send, and
## the budget the fleet gets as a result. The player never manages this directly.
##
## Materials and money are in abstract units. The numbers here are starting points
## for playtesting.

enum Condition { CRISIS, SHORTAGES, STRAINED, STABLE, THRIVING }

const CONDITION_NAMES: Array[String] = ["Crisis", "Shortages", "Strained", "Stable", "Thriving"]
## Home is in this condition when its worst-met need is at least this well met.
const CONDITION_LEVELS: Array[float] = [0.0, 0.6, 0.8, 0.95, 1.15]
const BUDGET_SHARE: Array[float] = [0.65, 0.8, 1.0, 1.0, 1.2]
const YEAR := 365

## Cost to build, yearly upkeep and days to build.
const SHIP_TYPES := {
	"survey": {"cost": 3.0, "upkeep": 1.0, "days": 60},
	"freighter": {"cost": 4.0, "upkeep": 1.0, "days": 90},
	"frigate": {"cost": 6.0, "upkeep": 2.0, "days": 120},
	"colony": {"cost": 8.0, "upkeep": 1.0, "days": 150},
}
const SHIP_NAMES := {
	"survey": ["Sandpiper", "Heron", "Petrel", "Swift", "Plover", "Tern"],
	"freighter": ["Ceres", "Vesta", "Pallas", "Hestia", "Iris", "Flora", "Hygiea", "Davida"],
	"frigate": ["Steadfast", "Vigilant", "Dauntless", "Intrepid", "Valiant", "Constant"],
	"colony": ["Perseverance", "New Dawn", "Far Harbor", "Prospect", "Endeavour", "Good Hope"],
}
const REACTIVATION_COST := 1.0
const MINIMUM_BUDGET := 6.0

## Per era: yearly budget, yearly growth of home's needs, millions more people who
## want to settle each year, days of supplies a
## freighter brings, and how much a freighter carries.
const ERA_NUMBERS := {
	"Early": {"budget": 14.0, "growth": 0.03, "settlers": 0.3, "supplies": 1100.0, "cargo": 12.0},
	"Middle": {"budget": 15.0, "growth": 0.05, "settlers": 0.4, "supplies": 600.0, "cargo": 9.0},
	"Late": {"budget": 18.0, "growth": 0.07, "settlers": 0.5, "supplies": 200.0, "cargo": 5.0},
}
## Materials the home system produces itself, and what it needs in year 1.
const HOME_PRODUCTION := 23.0
const HOME_NEEDS := 20.0
## Room for settlers, in millions, that home has itself.
const HOME_ROOM := 5.0
## Home has room to spare for the first years, giving time to found colonies.
const ROOM_GRACE_YEARS := 2.5

## By colony stage.
const STAGE_OUTPUT: Array[float] = [0.25, 0.6, 1.0, 1.5]
const STAGE_REVENUE: Array[float] = [0.0, 1.5, 4.0, 9.0]
## Share of a world's capacity that is open to settlers.
const STAGE_ROOM: Array[float] = [0.0, 0.1, 0.5, 1.0]
## How well a colony gets by without supply ships.
const STAGE_SELF_RELIANCE: Array[float] = [0.0, 0.4, 1.0, 1.0]
const TIER_VALUE := {"common": 1.0, "strategic": 1.5, "exotic": 2.5}
const WORLD_GROWTH := {"good": 1.0, "marginal": 0.65, "none": 0.5}
const GROWTH_PER_YEAR := 0.75

## Jumps from a hub (home or a Colony-stage world) before a holding is overstretched.
const REACH := 3
const RAID_CHANCE := 0.12
## How badly a colony must need a freighter (0 to 1) before an idle one is sent.
const WORTH_A_TRIP := 0.2


class Construction:
	var role: String
	var ship_name: String
	var ready_day: int


var condition := Condition.STABLE
var colonies: Array[Colony] = []
var construction: Array[Construction] = []

## This year's budget and upkeep, and what is left to build with.
var budget := 0.0
var upkeep := 0.0
var funds := 0.0
## Upkeep the budget couldn't cover. The player has to choose how to deal with it.
var shortfall := 0.0
## Advance from the council, taken out of next year's budget.
var owed := 0.0

## Freighters to lay up as they get home.
var freighters_to_lay_up := 0

## Jumps from each star to the nearest hub.
var hub_jumps: PackedInt64Array

var _numbers: Dictionary
var _rng: SimRng
## Day and amount of each delivery to the home world.
var _deliveries: Array[Vector2] = []
# When news of the last robbery reaches headquarters.
var _last_raid_news := INF
var _last_raid_colony := ""
var _ships_named := {}


func _init(sim: Simulation) -> void:
	_numbers = ERA_NUMBERS[sim.era.name]
	_rng = SimRng.new(sim.seed_value * 13 + 5)
	hub_jumps = sim.hops
	budget = _numbers.budget
	upkeep = total_upkeep(sim)
	funds = budget - upkeep


# ---------- What home needs ----------

func materials_needed(day: float) -> float:
	return HOME_NEEDS * (1.0 + _numbers.growth) ** (day / YEAR)


## Materials per year reaching home from the colonies, averaged over two years
## because freighters arrive in lumps.
func materials_delivered(day: float) -> float:
	var total := 0.0
	for delivery in _deliveries:
		if delivery.x > day - YEAR * 2:
			total += delivery.y
	return total / 2.0


## 1 means the need is exactly met.
func materials_ratio(day: float) -> float:
	return (HOME_PRODUCTION + materials_delivered(day)) / materials_needed(day)


func room_ratio(day: float) -> float:
	var room := HOME_ROOM
	for colony in known_colonies(day):
		room += colony.body.capacity * STAGE_ROOM[colony.last_known(day).stage]
	return room / (HOME_ROOM + _numbers.settlers * maxf(0.0, day / YEAR - ROOM_GRACE_YEARS))


## The condition home is heading toward.
func condition_ahead(day: float) -> Condition:
	var worst := minf(materials_ratio(day), room_ratio(day))
	for level in range(Condition.THRIVING, Condition.CRISIS, -1):
		if worst >= CONDITION_LEVELS[level]:
			return level as Condition
	return Condition.CRISIS


## The main reason for home's condition, in a few words.
func condition_reason(day: float) -> String:
	var materials := materials_ratio(day)
	var room := room_ratio(day)
	if minf(materials, room) >= CONDITION_LEVELS[Condition.STABLE]:
		return "Needs are met."
	if room < materials:
		return "Overcrowding: settlers are waiting for livable worlds."
	if day >= _last_raid_news and day - _last_raid_news < YEAR:
		return "Materials are short; raiders took a shipment from %s." % _last_raid_colony
	return "Materials are short: home gets %d%% of what it needs." % floori(materials * 100.0)


# ---------- The fleet budget ----------

func total_upkeep(sim: Simulation) -> float:
	var total := 0.0
	for ship in sim.ships:
		if ship.alive and not ship.laid_up:
			total += SHIP_TYPES[ship.role].upkeep
	for colony in known_colonies(sim.now):
		total += holding_upkeep(colony)
	return total


## Upkeep once everything now being built is in service.
func upkeep_ahead(sim: Simulation) -> float:
	var total := total_upkeep(sim)
	for order in construction:
		total += SHIP_TYPES[order.role].upkeep
	return total


## What it costs the fleet to hold a colony. Rises with distance from a hub, and
## steeply once it is out of reach.
func holding_upkeep(colony: Colony) -> float:
	if colony.is_hub():
		return 0.5
	var jumps := hub_jumps[colony.star.id]
	return 0.5 + 0.25 * jumps + 0.75 * maxi(0, jumps - REACH)


func is_overstretched(colony: Colony) -> bool:
	return hub_jumps[colony.star.id] > REACH


func can_build(role: String) -> bool:
	return shortfall <= 0.0 and funds >= SHIP_TYPES[role].cost


func build(sim: Simulation, role: String) -> void:
	if not can_build(role):
		return
	funds -= SHIP_TYPES[role].cost
	var order := Construction.new()
	order.role = role
	order.ship_name = _next_name(role)
	order.ready_day = ceili(sim.now) + int(SHIP_TYPES[role].days)
	construction.append(order)
	sim.add_log(sim.now, "Construction of %s (%s) has begun at Sol. Ready on Day %d."
			% [order.ship_name, role, order.ready_day], "cmd")


## Ships can be laid up only at home, where the order takes effect at once.
func can_lay_up(sim: Simulation, ship: Ship) -> bool:
	var state := ship.track.state_at(sim.now)
	return (ship.alive and not ship.laid_up and state.kind == Leg.Kind.STAY
			and state.star == 0 and state.f == 0.0 and ship.unconfirmed_orders() == 0)


func lay_up(sim: Simulation, ship: Ship) -> void:
	if not can_lay_up(sim, ship):
		return
	ship.laid_up = true
	ship.route_star = -1
	shortfall = maxf(0.0, shortfall - SHIP_TYPES[ship.role].upkeep)
	sim.add_log(sim.now, "%s is laid up at Sol and costs nothing to keep." % ship.name, "cmd")


func can_reactivate(ship: Ship) -> bool:
	return ship.laid_up and shortfall <= 0.0 and funds >= REACTIVATION_COST


func reactivate(sim: Simulation, ship: Ship) -> void:
	if not can_reactivate(ship):
		return
	funds -= REACTIVATION_COST
	ship.laid_up = false
	sim.add_log(sim.now, "%s is back in service." % ship.name, "cmd")


func ask_council(sim: Simulation) -> void:
	owed += shortfall
	sim.add_log(sim.now, "The council covers the shortfall of %.1f. It comes out of next year's budget."
			% shortfall, "cmd")
	shortfall = 0.0


func _next_name(role: String) -> String:
	var names: Array = SHIP_NAMES[role]
	var count: int = _ships_named.get(role, 0)
	_ships_named[role] = count + 1
	var round_number := floori(float(count) / names.size()) + 1
	return names[count % names.size()] + ("" if round_number == 1 else " %d" % round_number)


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	for colony in colonies:
		_run_colony(sim, colony, day)
	_finish_construction(sim, day)
	_dispatch_freighters(sim, day)
	_rob_freighters(sim, day)
	if day % 30 == 0:
		_direct_raiders(sim, day)
	if day % YEAR == 0:
		_start_year(sim, day)


func _run_colony(sim: Simulation, colony: Colony, day: int) -> void:
	var supplied := colony.supplies > 0.0
	colony.supplies = maxf(0.0, colony.supplies - 1.0)
	var support := 1.0 if supplied else STAGE_SELF_RELIANCE[colony.stage]
	var far := is_overstretched(colony)

	if support > 0.0:
		var rate: float = (GROWTH_PER_YEAR * WORLD_GROWTH[colony.body.world] * support
				* (0.5 if far else 1.0) * (1.0 - colony.unrest / 100.0))
		var full := colony.population / (colony.body.capacity * 1e6)
		colony.population += colony.population * rate * maxf(0.0, 1.0 - full) / YEAR
	else:
		colony.population = maxf(50.0, colony.population * (1.0 - 0.5 / YEAR))

	var unrest_goal := (40.0 if far else 0.0) + 50.0 * (1.0 - support)
	colony.unrest = move_toward(colony.unrest, unrest_goal, 30.0 / YEAR)

	colony.output = (colony.body.output * TIER_VALUE[colony.body.resources] * STAGE_OUTPUT[colony.stage]
			* support * (1.0 - colony.unrest / 150.0))
	colony.stock += colony.output / YEAR

	if (colony.stage < Colony.Stage.CORE_WORLD
			and colony.population >= Colony.STAGE_POPULATION[colony.stage + 1]):
		colony.stage = (colony.stage + 1) as Colony.Stage
		_report(sim, colony, day, "%s has grown into a %s." % [
				colony.name, Colony.STAGE_NAMES[colony.stage].to_lower()], "rep")
		if colony.stage == Colony.Stage.COLONY:
			_update_hubs(sim)
	_send_warnings(sim, colony, day)
	if day % 10 == 0:
		colony.record(day)


func _send_warnings(sim: Simulation, colony: Colony, day: int) -> void:
	if (not colony.supply_warning_sent and colony.stage < Colony.Stage.COLONY
			and colony.supplies < _numbers.supplies * 0.25):
		colony.supply_warning_sent = true
		_report(sim, colony, day, "%s is running low on supplies." % colony.name, "hos")
	if colony.unrest >= 25.0 and not colony.unrest_warning_sent:
		colony.unrest_warning_sent = true
		_report(sim, colony, day, "Unrest at %s: %s." % [colony.name,
				"it is too far from any hub to govern well" if is_overstretched(colony)
				else "people feel abandoned without supplies"], "hos")
	elif colony.unrest < 10.0:
		colony.unrest_warning_sent = false


func _report(sim: Simulation, colony: Colony, day: float, text: String, type: String) -> void:
	sim.send_report(day + sim.courier_delay(colony.star.id, 0.0), "%s (Dated Day %d.)" % [text, roundi(day)], type, true)


func _finish_construction(sim: Simulation, day: int) -> void:
	for order: Construction in construction.duplicate():
		if order.ready_day <= day:
			construction.erase(order)
			var ship := Ship.new(sim.ships.size(), order.ship_name, order.role)
			sim.ships.append(ship)
			sim.send_report(day, "%s (%s) is complete and waiting at Sol." % [order.ship_name, order.role], "rep", true)


# Once a year: home's condition moves one step, and the fleet gets a new budget.
func _start_year(sim: Simulation, day: int) -> void:
	var before := condition
	condition = (condition + signi(condition_ahead(day) - condition)) as Condition
	_deliveries = _deliveries.filter(func(d: Vector2) -> bool: return d.x > day - YEAR * 2)

	# A shortfall nobody dealt with is settled by the council.
	owed += shortfall
	shortfall = 0.0
	budget = _numbers.budget * BUDGET_SHARE[condition]
	for colony in known_colonies(day):
		var known := colony.last_known(day)
		budget += STAGE_REVENUE[known.stage] * (1.0 - known.unrest / 100.0)
	budget = maxf(MINIMUM_BUDGET, budget - owed)
	owed = 0.0
	upkeep = total_upkeep(sim)
	# The council lets the fleet save up to one year's budget.
	funds = minf(funds + budget - upkeep, budget)
	if funds < 0.0:
		shortfall = -funds
		funds = 0.0

	var text := "Year %d begins. Home is %s" % [floori(float(day) / YEAR) + 1, _describe_change(before)]
	text += ". %s Upkeep takes %d%% of this year's budget." % [condition_reason(day), roundi(upkeep / budget * 100.0)]
	if shortfall > 0.0:
		text += " The fleet is %.1f short: lay up ships or ask the council." % shortfall
	if freighters_in_service(sim) < freighters_needed(sim):
		text += " The colonies need about %d freighters and the fleet has %d." % [
				freighters_needed(sim), freighters_in_service(sim)]
	sim.send_report(day, text, "hos" if condition < before or shortfall > 0.0 else "rep", true)


func _describe_change(before: Condition) -> String:
	var now_name := CONDITION_NAMES[condition]
	if condition == before:
		return "still " + now_name if condition != Condition.STABLE else now_name
	return "%s, %s from %s" % [now_name, "up" if condition > before else "down", CONDITION_NAMES[before]]


# ---------- Colonies and freighters ----------

## Colonies headquarters has heard about.
func known_colonies(now: float) -> Array[Colony]:
	return colonies.filter(func(c: Colony) -> bool: return c.is_known(now))


func colony_at(star_id: int) -> Colony:
	for colony in colonies:
		if colony.star.id == star_id:
			return colony
	return null


func found_colony(sim: Simulation, star: StarSystem, body: SystemBody, day: float) -> void:
	star.main_body = body
	colonies.append(Colony.new(star, body, day, _numbers.supplies, sim.courier_delay(star.id, 0.0)))
	_update_hubs(sim)


func freighter_capacity() -> float:
	return _numbers.cargo


func full_supplies() -> float:
	return _numbers.supplies


## Unloads and reloads a freighter. At a colony it then heads home; at home it waits
## to be dispatched again.
func freighter_arrived(sim: Simulation, ship: Ship, star_id: int, day: float) -> void:
	if star_id == 0:
		if ship.cargo > 0.0:
			_deliveries.append(Vector2(day, ship.cargo))
			sim.send_report(day, "%s delivered %.1f materials from %s." % [
					ship.name, ship.cargo, ship.cargo_from], "cmd", false)
		ship.cargo = 0.0
		ship.has_supplies = true
		ship.route_star = -1
		ship.ordered_star = -1
		return
	var colony := colony_at(star_id)
	if ship.has_supplies:
		ship.has_supplies = false
		colony.supplies = _numbers.supplies
		colony.supply_warning_sent = false
	var loaded := minf(colony.stock, freighter_capacity() - ship.cargo)
	colony.stock -= loaded
	ship.cargo += loaded
	ship.cargo_from = colony.name
	sim.replan(ship, day, 0)


# Sends each idle freighter to the colony that needs one most, going by the latest
# news. If nothing is worth a trip yet, it waits.
func _dispatch_freighters(sim: Simulation, day: int) -> void:
	var known := known_colonies(day)
	for ship in idle_freighters(sim, day):
		if freighters_to_lay_up > 0:
			freighters_to_lay_up -= 1
			lay_up(sim, ship)
			continue
		var best: Colony
		var best_need := WORTH_A_TRIP
		for colony in known:
			var need := _freight_need(sim, colony, day)
			if need > best_need:
				best = colony
				best_need = need
		if best == null:
			return
		ship.route_star = best.star.id
		ship.ordered_star = best.star.id
		best.freighter_due = day + _trip_days(sim, best)
		sim.replan(ship, day, best.star.id)


# How much a colony will need a freighter by the time one gets there. Running out
# of supplies counts for more than a full load of materials.
func _freight_need(sim: Simulation, colony: Colony, day: float) -> float:
	var known := colony.last_known(day)
	var arrival := day + _trip_days(sim, colony)
	var supplies := known.supplies - (arrival - known.day)
	var stock := known.stock + known.output * (arrival - known.day) / YEAR
	if colony.freighter_due > known.day:
		# One is on its way, or got there too recently for the news to have arrived.
		supplies = full_supplies() - (arrival - colony.freighter_due)
		stock -= freighter_capacity()
	var need := clampf(stock / freighter_capacity(), 0.0, 1.0)
	if known.stage < Colony.Stage.COLONY:
		need = maxf(need, 1.5 * clampf(1.0 - supplies / full_supplies(), 0.0, 1.0))
	return need


func _trip_days(sim: Simulation, colony: Colony) -> float:
	return sim.crossing_days(0) + sim.hops[colony.star.id] * Simulation.JUMP_DAYS + sim.crossing_days(colony.star.id)


## Roughly how many freighters the known colonies can keep busy.
func freighters_needed(sim: Simulation) -> int:
	var total := 0.0
	for colony in known_colonies(sim.now):
		var known := colony.last_known(sim.now)
		var round_trip := _trip_days(sim, colony) * 2.0
		var share := known.output * round_trip / YEAR / freighter_capacity()
		if known.stage < Colony.Stage.COLONY:
			# Aim to arrive with a good part of the supplies still left.
			share = maxf(share, round_trip / (full_supplies() * 0.6))
		total += share
	return ceili(total)


## Freighters in service, whether running or idle.
func freighters_in_service(sim: Simulation) -> int:
	return sim.ships.filter(func(s: Ship) -> bool: return s.role == "freighter" and not s.laid_up).size()


func idle_freighters(sim: Simulation, day: float) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return (s.role == "freighter" and not s.laid_up and s.route_star < 0
				and s.track.state_at(day).kind == Leg.Kind.STAY))


## Lays up an idle freighter now, or else the next one to get home.
func lay_up_freighter(sim: Simulation) -> void:
	if freighters_in_service(sim) <= freighters_to_lay_up:
		return
	var idle := idle_freighters(sim, sim.now)
	if not idle.is_empty():
		lay_up(sim, idle[0])
		return
	freighters_to_lay_up += 1
	sim.add_log(sim.now, "The next freighter to reach Sol will be laid up.", "cmd")


func laid_up_freighters(sim: Simulation) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool: return s.role == "freighter" and s.laid_up)


func _update_hubs(sim: Simulation) -> void:
	var hubs: Array[int] = [0]
	for colony in colonies:
		if colony.is_hub():
			hubs.append(colony.star.id)
	hub_jumps = sim.count_hops(hubs)


# ---------- Raiders ----------

func _is_guarded(sim: Simulation, star_id: int, day: float) -> bool:
	for ship in sim.ships:
		if ship.role == "frigate" and ship.alive and not ship.laid_up:
			var state := ship.track.state_at(day)
			if not state.is_jumping() and state.star == star_id:
				return true
	return false


# Raiders take the load of any freighter they catch between the jump limit and
# orbit, unless a frigate is in the system.
func _rob_freighters(sim: Simulation, day: int) -> void:
	for raider in sim.raiders:
		var place := raider.track.state_at(day)
		if place.is_jumping() or place.star == 0:
			continue
		for ship in sim.ships:
			if ship.role != "freighter" or (ship.cargo <= 0.0 and not ship.has_supplies):
				continue
			var state := ship.track.state_at(day)
			if state.is_jumping() or state.star != place.star or state.f <= 0.0 or _is_guarded(sim, place.star, day):
				continue
			var colony := colony_at(ship.route_star)
			_last_raid_news = day + sim.report_delay(state)
			_last_raid_colony = colony.name if colony else sim.stars[place.star].short_name()
			var report := sim.send_report(day + sim.report_delay(state),
					"RAID: raiders took %s from %s at %s on Day %d. No frigate was on station."
					% ["the supplies" if ship.has_supplies else "%.1f materials" % ship.cargo, ship.name,
					sim.stars[place.star].full_name(), day], "hos", true)
			report.effect = Simulation.Effect.RAIDER_SIGHTED
			report.raider = raider
			report.star = place.star
			report.day = day
			ship.cargo = 0.0
			ship.has_supplies = false


# Raiders are drawn to unguarded colonies, and leave when a frigate turns up.
func _direct_raiders(sim: Simulation, day: int) -> void:
	for raider in sim.raiders:
		if raider.track.legs.back().t0 < day + 100:
			sim.extend_raider(raider, day + Simulation.RAIDER_PLAN_DAYS, _rng)
		var place := raider.track.state_at(day)
		var roll := _rng.next()
		if place.is_jumping():
			continue
		var targets: Array[int] = []
		for colony in colonies:
			if colony.star.id != place.star and not _is_guarded(sim, colony.star.id, day):
				targets.append(colony.star.id)
		if _is_guarded(sim, place.star, day):
			sim.send_raider(raider, day, -1, _rng)
		elif not targets.is_empty() and colony_at(place.star) == null and roll < RAID_CHANCE:
			sim.send_raider(raider, day, targets[_rng.index(targets.size())], _rng)
