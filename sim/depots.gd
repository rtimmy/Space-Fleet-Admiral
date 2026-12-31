class_name Depots
extends RefCounted
## Fuel depots: stores of deuterium in systems where nobody refines any. A cargo transport takes the parts out
## from Sol, and once the depot is open, cargo transports given that work keep it filled from what Sol can spare.
##
## Headquarters hears of everything there by courier, so what it knows to be in store is a little old.

const COST := 6.0
const BUILD_DAYS := 180
const UPKEEP := 0.5
## What one holds, in a frigate's crossings: four full tanks.
const CAPACITY := 48.0
## The least a cargo transport sets out with: one full tank. The most is Fuel.CARGO_TRANSPORT_LOAD.
const LEAST_LOAD := 12.0
## The staff warn when a depot holds less than this.
const LOW := 12.0
## What a raider clan takes at a time, and the days before the same clan comes back for more.
const RAID_TAKE := 24.0
const RAID_GAP := 60
## How long a depot is out of use once a rival's warships have wrecked it.
const WRECKED_DAYS := 90
## Changes in store remembered, so that late news shows what it held then.
const REMEMBERED := 60


class Depot:
	var star := 0
	var ready_day := 0
	## Wrecked by warships: out of use from the first day until the second.
	var closed_from := -1.0
	var closed_until := -1.0
	## In store after each change, as (day, amount).
	var levels: Array[Vector2] = []

	func is_open(day: float) -> bool:
		return day >= ready_day and not (day >= closed_from and day < closed_until)

	func fuel() -> float:
		return levels.back().y if not levels.is_empty() else 0.0

	func set_fuel(day: float, amount: float) -> void:
		levels.append(Vector2(day, amount))
		if levels.size() > REMEMBERED:
			levels.pop_front()

	## Headquarters has heard that it is open.
	func is_known(sim: Simulation) -> bool:
		return is_open(sim.now - sim.courier_delay(star, 0.0))

	## Headquarters has heard that it was wrecked, and not that it is mended.
	func is_known_wrecked(sim: Simulation) -> bool:
		var day := sim.now - sim.courier_delay(star, 0.0)
		return day >= closed_from and day < closed_until

	## In store as headquarters last heard.
	func known_fuel(sim: Simulation) -> float:
		var day := sim.now - sim.courier_delay(star, 0.0)
		for i in range(levels.size() - 1, -1, -1):
			if levels[i].x <= day:
				return levels[i].y
		return 0.0


## Every depot, open or being built.
var list: Array[Depot] = []


# Like every part of the game, it can be made for a game saved before there were depots.
func _init(_sim: Simulation = null) -> void:
	pass


## The depot in a system, open or being built, or null.
func at(star: int) -> Depot:
	for depot in list:
		if depot.star == star:
			return depot
	return null


## An open depot that ships can refuel at, or null. Warships that blockade the system cut it off.
func open_at(sim: Simulation, star: int, day: float) -> Depot:
	var depot := at(star)
	return depot if depot and depot.is_open(day) and sim.rivals.blockades.at(star) == null else null


## The same as far as headquarters has heard.
func known_open(sim: Simulation, star: int) -> Depot:
	var depot := at(star)
	return depot if depot and depot.is_known(sim) and sim.rivals.blockades.known_at(star) == null else null


func upkeep(sim: Simulation) -> float:
	return UPKEEP * list.filter(func(d: Depot) -> bool: return d.is_known(sim)).size()


# ---------- Building one ----------

## The cargo transport taking the parts for a depot to a system, or null.
func builder(sim: Simulation, star: int) -> Ship:
	for ship in sim.ships:
		if ship.depot_run == star and not ship.gone:
			return ship
	return null


## Raiders help themselves. Returns what they took, in a frigate's crossings.
func raid(depot: Depot, day: int) -> float:
	var taken := minf(depot.fuel(), RAID_TAKE)
	depot.set_fuel(day, depot.fuel() - taken)
	return taken


## Warships burn what is in store and wreck the place. Returns what headquarters will hear of it.
func wreck(depot: Depot, day: int) -> String:
	var lost := depot.fuel()
	depot.set_fuel(day, 0.0)
	depot.closed_from = day
	depot.closed_until = day + WRECKED_DAYS
	return "wrecked the fuel depot%s. No ship can refuel there until Day %d" % [
			" and burned fuel for %d crossings" % roundi(lost) if lost >= 0.5 else "", day + WRECKED_DAYS]


## Whether a system is a place for a depot at all.
func fits(sim: Simulation, star: StarSystem) -> bool:
	return (star.id != 0 and star.survey_known and star.rival < 0 and not sim.rivals.bars_claim(sim, star.id, true) and at(star.id) == null
			and not Fuel.refines(sim, star.id) and sim.hops[star.id] < Simulation.UNREACHABLE)


## Why one can't be ordered now, or "".
func problem(sim: Simulation) -> String:
	if sim.economy.shortfall > 0.0:
		return "upkeep is unpaid"
	if sim.economy.funds < COST:
		return "%.1f left to build with" % sim.economy.funds
	return "" if sim.fuel.carrier(sim) else "no cargo transport without a route at Sol"


## Pays for a depot and sends a cargo transport with the parts.
func order(sim: Simulation, star: StarSystem) -> void:
	if not fits(sim, star) or builder(sim, star.id) or problem(sim) != "":
		return
	var ship := sim.fuel.carrier(sim)
	sim.economy.funds -= COST
	sim.economy.this_year().depots += COST
	ship.depot_run = star.id
	sim.freight.send_direct(sim, ship, star.id)
	sim.add_log(sim.now, "%s takes the parts for a fuel depot to %s." % [ship.name, star.full_name()], "cmd")


## A cargo transport has reached orbit with the parts for a depot. Returns whether it came to build one there.
func arrived(sim: Simulation, ship: Ship, star_id: int, t: float) -> bool:
	if star_id == 0 or ship.depot_run != star_id:
		return false
	var star := sim.stars[star_id]
	var delay := sim.courier_delay(star_id, 0.0)
	if star.rival >= 0 or sim.rivals.bars_claim(sim, star_id) or sim.rivals.blockades.at(star_id):
		# It brings the parts home, where they are worth what they cost.
		sim.send_report(t + delay, "%s can't build a depot at %s: a rival has got there first. It brings the parts home (dated Day %d)." % [
				ship.name, star.full_name(), roundi(t)], "hos", true, Alerts.Kind.SHIP).then(sim.fuel._heard_delivered.bind(ship, star_id))
	else:
		sim.rivals.drop_claim(star)
		ship.depot_run = -1
		var depot := Depot.new()
		depot.star = star_id
		depot.ready_day = ceili(t) + BUILD_DAYS
		list.append(depot)
		var report := sim.send_report(t + delay, "%s has unloaded the parts for a fuel depot at %s. It opens about Day %d." % [
				ship.name, star.full_name(), depot.ready_day], "rep", true, Alerts.Kind.STATION)
		report.then(sim.fuel._heard_delivered.bind(ship, star_id))
		report.then(sim.rivals.heard_claim_dropped.bind(star))
	sim.replan(ship, t, 0)
	return true


## A cargo transport at Sol gives back fuel it has left and parts it couldn't use.
func unload(sim: Simulation, ship: Ship, t: float) -> void:
	var left := Fuel.carried(ship, t)
	if left > 0.0:
		sim.fuel.deuterium += left
		sim.fuel._deuterium_used.append(Vector2(t, -left))
		Fuel._set_carried(ship, t, 0.0)
	if ship.depot_run >= 0:
		ship.depot_run = -1
		sim.economy.funds += COST
		sim.economy.this_year().depots -= COST


## A cargo transport gets other work for good.
func release(sim: Simulation, ship: Ship) -> void:
	ship.hauls = false
	take_off(sim, ship)


## If a cargo transport is still at Sol, what it had loaded comes off again.
func take_off(sim: Simulation, ship: Ship) -> void:
	if Fuel._is_at_sol(ship, sim.now) and ship.corvette_run >= 0:
		sim.corvettes.unload(ship)
		ship.has_supplies = true
		ship.refuel_for = -1
	if Fuel._is_at_sol(ship, sim.now) and (ship.fuel_run >= 0 or ship.depot_run >= 0):
		unload(sim, ship, sim.now)
		ship.fuel_run = -1
		ship.refuel_for = -1


# ---------- Keeping them filled ----------

## Whether a cargo transport can be given the work of filling depots, or let go from it.
func can_haul(sim: Simulation, ship: Ship) -> bool:
	return (ship.role == "cargo" and not ship.gone and not ship.laid_up and (ship.hauls or not list.is_empty()
			and ship.ordered_duty == null and sim.economy.can_lay_up(sim, ship) and ship.aid_star < 0 and ship.fuel_run < 0
			and ship.depot_run < 0 and ship.corvette_run < 0 and sim.diplomacy.carrier(sim) != ship))


## Gives a cargo transport at Sol that work. Told to stop while away, it finishes its trip first.
func set_hauling(sim: Simulation, ship: Ship, on: bool) -> void:
	if ship.hauls == on or not can_haul(sim, ship):
		return
	if on:
		ship.hauls = true
	else:
		release(sim, ship)
	sim.add_log(sim.now, "%s will %s." % [ship.name, "keep the fuel depots filled" if on else "take no more fuel to the depots"], "cmd")


## Cargo transports that keep the depots filled.
func haulers(sim: Simulation) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool: return s.hauls and not s.gone and not s.laid_up)


# In store as far as headquarters knows, with what is on its way.
func _expected(sim: Simulation, depot: Depot) -> float:
	var total := depot.known_fuel(sim)
	for ship in sim.ships:
		if ship.fuel_run == depot.star and not ship.gone:
			total += Fuel.carried(ship, sim.now)
	return total


# A cargo transport waiting at Sol for this work takes a load to the depot that has least, if it has room.
func _send_out(sim: Simulation, ship: Ship, day: int) -> void:
	var emptiest: Depot
	var least := CAPACITY - LEAST_LOAD
	for depot in list:
		if known_open(sim, depot.star) and _expected(sim, depot) < least:
			emptiest = depot
			least = _expected(sim, depot)
	if emptiest == null:
		return
	var amount := minf(minf(Fuel.CARGO_TRANSPORT_LOAD, CAPACITY - least), sim.fuel.spare(sim, 0))
	if amount < LEAST_LOAD:
		return
	sim.fuel.load_up(ship, day, amount)
	ship.fuel_run = emptiest.star
	ship.ordered_star = emptiest.star
	sim.replan(ship, day, emptiest.star)


func run_day(sim: Simulation, day: int) -> void:
	for depot: Depot in list.duplicate():
		var star := sim.stars[depot.star]
		var delay := sim.courier_delay(star.id, 0.0)
		if star.rival >= 0:
			list.erase(depot)
			sim.send_report(day + delay, "The fuel depot at %s is lost to %s (dated Day %d)." % [star.full_name(),
					sim.rivals.by_id(star.rival).name, day], "hos", true)
		elif depot.ready_day == day:
			sim.send_report(day + delay, "The fuel depot at %s is open, and empty until cargo transports fill it. (Dated Day %d.)" % [
					star.full_name(), day], "rep", true, Alerts.Kind.COLONY)
		elif depot.closed_until == day:
			sim.send_report(day + delay, "The fuel depot at %s is mended and open again, and empty until cargo transports fill it. (Dated Day %d.)" % [
					star.full_name(), day], "rep", false)
	for ship in sim.ships:
		if (ship.hauls and ship.alive and not ship.laid_up and ship.fuel_run < 0 and ship.depot_run < 0 and ship.corvette_run < 0 and ship.aid_star < 0
				and ship.ordered_duty == null and sim.economy.can_lay_up(sim, ship) and sim.diplomacy.carrier(sim) != ship):
			_send_out(sim, ship, day)
