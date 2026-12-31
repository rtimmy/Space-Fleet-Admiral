class_name Freight
extends RefCounted
## Supply routes and convoys. The player gives a cargo transport a route once; it then runs
## back and forth until told otherwise. Supplies go out from Sol or from any world
## grown enough to support others, and materials come back the same way.
##
## Like all orders these go by courier, so what headquarters wants (Ship.ordered_duty)
## and what a ship is doing (Ship.duty) can differ for a while.

## A colony can store this many cargo transports' worth of supplies.
const MAX_STORED_LOADS := 3.0
## Plan for enough cargo transports that supplies arrive a little faster than they run out.
const SAFETY := 0.85
## A ship this far (or less) from orbit, as a share of the crossing, is worth waiting
## for, or worth turning back to join a convoy.
const CLOSE_BY := 0.5


# ---------- Choosing a route ----------

## Can ships load supplies here, as far as headquarters knows?
func can_supply(sim: Simulation, star_id: int) -> bool:
	if star_id == 0:
		return true
	var colony := _known_colony(sim, star_id)
	return colony != null and colony.last_known(sim.now).stage >= Colony.Stage.COLONY


## A route between two systems, whichever way round they are given. Null if there is
## no colony to serve, or neither end can provide supplies.
func plan(sim: Simulation, a: int, b: int) -> Duty:
	if a == b or sim.find_route(a, b).is_empty():
		return null
	for star_id: int in [a, b]:
		if star_id != 0 and _known_colony(sim, star_id) == null:
			return null
	if can_supply(sim, a) and can_supply(sim, b):
		# Materials should flow toward home.
		return Duty.new(a, b) if sim.hops[a] <= sim.hops[b] else Duty.new(b, a)
	if can_supply(sim, a):
		return Duty.new(a, b)
	return Duty.new(b, a) if can_supply(sim, b) else null


## Where a cargo transport could start a route to a system. The first is the natural choice:
## where the cargo transport is now, if that works.
func starts(sim: Simulation, ship: Ship, dest: int) -> Array[int]:
	var result: Array[int] = []
	var options: Array[int] = [sim.last_known(ship).state.next_star()]
	if ship.ordered_duty:
		options.append(ship.ordered_duty.from)
	options.append(0)
	for colony in sim.economy.known_colonies(sim.now):
		if can_supply(sim, colony.star.id):
			options.append(colony.star.id)
	for star_id in options:
		if not result.has(star_id) and plan(sim, star_id, dest) != null:
			result.append(star_id)
	return result


# ---------- Orders ----------

func assign(sim: Simulation, ship: Ship, start: int, dest: int) -> void:
	var duty := plan(sim, start, dest)
	if ship.role != "cargo" or ship.laid_up or duty == null or duty.is_same_route(ship.ordered_duty):
		return
	_leave_convoy(sim, ship)
	sim.depots.release(sim, ship)
	sim.send_duty(ship, duty, "%s to run supplies on the route %s" % [ship.name, route_name(sim, duty)])


## Takes a cargo transport off its route and sends it somewhere: the envoy's cargo transport, bound for
## a border system with no colony to supply.
func send_direct(sim: Simulation, ship: Ship, dest: int) -> void:
	_leave_convoy(sim, ship)
	ship.ordered_duty = null
	sim.send_move(ship, dest)


## Takes a cargo transport off its route and brings it home.
func end_route(sim: Simulation, ship: Ship) -> void:
	if ship.ordered_duty == null:
		return
	_leave_convoy(sim, ship)
	ship.ordered_duty = null
	sim.send_move(ship, 0)


func can_escort(sim: Simulation, frigate: Ship, cargo_transport: Ship) -> bool:
	return (frigate.role == "frigate" and Convoys.known(sim, frigate).is_empty() and not frigate.laid_up and not frigate.gone and frigate.ordered_leader < 0 and cargo_transport.ordered_duty != null
			and (frigate.ordered_duty == null or frigate.ordered_duty.is_same_route(cargo_transport.ordered_duty)))


## Puts a cargo transport under a frigate's protection, or with null sends it on alone.
func set_escort(sim: Simulation, cargo_transport: Ship, frigate: Ship) -> void:
	var duty := cargo_transport.ordered_duty
	if duty == null or duty.escort == (frigate.id if frigate else -1):
		return
	if frigate and not can_escort(sim, frigate, cargo_transport):
		return
	_leave_convoy(sim, cargo_transport)
	if frigate == null:
		sim.send_duty(cargo_transport, duty.with_escort(-1), "%s to go on without an escort" % cargo_transport.name)
		return
	sim.send_duty(cargo_transport, duty.with_escort(frigate.id),
			"%s to travel in convoy with %s" % [cargo_transport.name, frigate.name])
	var convoy := frigate.ordered_duty.convoy.duplicate() if frigate.ordered_duty else PackedInt32Array()
	convoy.append(cargo_transport.id)
	sim.send_duty(frigate, duty.with_convoy(convoy),
			"%s to escort %s" % [frigate.name, ship_names(sim, convoy)])


## A frigate is wanted elsewhere: its cargo transports go on alone.
func release_convoy(sim: Simulation, frigate: Ship) -> void:
	if frigate.ordered_duty == null:
		return
	for id in frigate.ordered_duty.convoy:
		var cargo_transport := sim.ships[id]
		sim.send_duty(cargo_transport, cargo_transport.ordered_duty.with_escort(-1),
				"%s to go on without an escort" % cargo_transport.name)
	frigate.ordered_duty = null


func _leave_convoy(sim: Simulation, cargo_transport: Ship) -> void:
	if cargo_transport.ordered_duty == null or cargo_transport.ordered_duty.escort < 0:
		return
	var frigate := sim.ships[cargo_transport.ordered_duty.escort]
	var convoy := frigate.ordered_duty.convoy.duplicate()
	convoy.remove_at(convoy.find(cargo_transport.id))
	if convoy.is_empty():
		sim.send_duty(frigate, null, "%s to end its escort and hold at its next stop" % frigate.name)
	else:
		sim.send_duty(frigate, frigate.ordered_duty.with_convoy(convoy),
				"%s to escort %s" % [frigate.name, ship_names(sim, convoy)])


# ---------- What the ships do ----------

## A courier has reached a ship with a new duty.
func duty_received(sim: Simulation, ship: Ship, duty: Duty, t: float) -> void:
	var before := ship.duty
	ship.duty = duty
	if duty == null:
		return
	if ship.role == "frigate":
		if not duty.is_same_route(before):
			sim.replan(ship, t, duty.from)
		return
	if not duty.is_same_route(before):
		# Take supplies it already carries straight to the colony, unless it has to meet an escort.
		var direct := ship.has_supplies and ship.cargo <= 0.0 and duty.escort < 0
		sim.replan(ship, t, duty.to if direct else duty.from)
		return
	var state := ship.track.state_at(t)
	if state.is_jumping() or state.star != duty.from:
		return
	if state.kind == Leg.Kind.STAY:
		if duty.escort < 0:
			sim.replan(ship, t, duty.to)
	elif duty.escort >= 0 and state.heading == 1.0 and state.f <= CLOSE_BY:
		sim.replan(ship, t, duty.from)


## Unloads and loads a cargo transport, then sends it on unless it has to wait for its convoy.
func cargo_transport_arrived(sim: Simulation, ship: Ship, star_id: int, day: float) -> void:
	var colony := sim.economy.colony_at(star_id)
	if ship.aid_star >= 0:
		if star_id == ship.aid_star:
			sim.lost_colonies.aid_arrived(sim, ship, day)
			sim.replan(ship, day, 0)
			return
		ship.aid_star = -1
	if star_id == 0:
		sim.economy.receive_materials(sim, ship, day)
		sim.depots.unload(sim, ship, day)
		ship.has_supplies = true
		sim.corvettes.unload(ship)
		sim.corvettes.load_route(sim, ship)
	elif sim.rivals and sim.rivals.blockades.at(star_id):
		# Warships cut the colony off: nothing goes down and nothing comes up.
		if colony:
			sim.send_report(day + sim.courier_delay(star_id, 0.0), "The blockade of %s turned %s back on Day %d." % [
					colony.name, ship.name, roundi(day)], "hos", false)
	elif ship.duty and star_id == ship.duty.from:
		colony.stock += ship.cargo
		ship.cargo = 0.0
		colony.iridium += ship.iridium_cargo
		ship.iridium_cargo = 0.0
		ship.has_supplies = true
	elif colony:
		if ship.has_supplies:
			ship.has_supplies = false
			var load_size := sim.economy.full_supplies()
			colony.supplies = minf(colony.supplies + load_size, load_size * MAX_STORED_LOADS)
			colony.supply_warning_sent = false
		# A colony in revolt lets supplies in but nothing out.
		var loaded := 0.0 if sim.uprisings.at(star_id) else minf(colony.stock, sim.economy.cargo_transport_capacity() - ship.cargo)
		colony.stock -= loaded
		ship.cargo += loaded
		if sim.uprisings.at(star_id) == null:
			ship.iridium_cargo += colony.iridium
			colony.iridium = 0.0
		ship.cargo_from = colony.name
	if ship.duty and ship.duty.escort < 0:
		sim.replan(ship, day, ship.duty.other_end(star_id))


## Once a day, moves the convoys that are ready. Ships of a convoy leave on the same
## day and travel at the same speed, so they stay together.
func run_convoys(sim: Simulation, day: int) -> void:
	for frigate in sim.ships:
		if frigate.role != "frigate" or frigate.duty == null or not frigate.alive or frigate.damaged:
			continue
		var route := frigate.duty
		if not _is_in_orbit(frigate, route.from, day):
			continue
		var ready: Array[Ship] = []
		var late := false
		for id in route.convoy:
			var cargo_transport := sim.ships[id]
			if not route.is_same_route(cargo_transport.duty) or cargo_transport.duty.escort != frigate.id:
				continue
			if _is_in_orbit(cargo_transport, route.from, day):
				ready.append(cargo_transport)
			elif (cargo_transport.arrival_pending and cargo_transport.arrival_star == route.from
					and cargo_transport.arrival_time <= day + sim.crossing_days(route.from) * CLOSE_BY + 1.0):
				late = true
		# Anyone farther away joins when the convoy is next here.
		if ready.is_empty() or late:
			continue
		ready.append(frigate)
		# They leave Sol all together or not at all.
		if route.from == 0 and sim.fuel and not sim.fuel.convoy_leaves(sim, frigate, ready, day, route.to):
			continue
		for ship in ready:
			sim.replan(ship, day, route.to, 0.0, ready, true)
	_note_arrivals(sim, day)
	for ship in sim.ships:
		if (ship.alive and not ship.damaged and ship.duty and (ship.role == "frigate" or ship.duty.escort >= 0)
				and _is_in_orbit(ship, ship.duty.to, day)):
			sim.replan(ship, day, ship.duty.from, 0.0, _convoy_at(sim, ship, ship.duty.to, day))


# The ships of a convoy that are in orbit together, as they refuel together.
func _convoy_at(sim: Simulation, ship: Ship, star_id: int, day: int) -> Array[Ship]:
	var escort := ship.id if ship.role == "frigate" else ship.duty.escort
	return sim.ships.filter(func(s: Ship) -> bool:
		return (s.alive and s.duty != null and (s.id == escort or s.duty.escort == escort) and not s.damaged
				and _is_in_orbit(s, star_id, day)))


# Convoys that came in at their colony since yesterday, unless a blockade turned them back.
func _note_arrivals(sim: Simulation, day: int) -> void:
	for frigate in sim.ships:
		if frigate.role != "frigate" or frigate.duty == null or not frigate.alive or not _has_come_in(frigate, frigate.duty.to, day):
			continue
		var star := frigate.duty.to
		var with: Array[Ship] = []
		for id in frigate.duty.convoy:
			var ship := sim.ships[id]
			if ship.duty and ship.duty.escort == frigate.id and _has_come_in(ship, star, day):
				with.append(ship)
		if not with.is_empty() and sim.rivals.blockades.at(star) == null:
			sim.records.note_convoy(sim, frigate, with, star, day, day + sim.courier_delay(star, 0.0))


func _has_come_in(ship: Ship, star_id: int, day: int) -> bool:
	return _is_in_orbit(ship, star_id, day) and ship.track.legs.back().t0 > day - 1.0


func _is_in_orbit(ship: Ship, star_id: int, day: float) -> bool:
	var state := ship.track.state_at(day)
	return state.kind == Leg.Kind.STAY and state.star == star_id and state.f <= 0.0


# ---------- What headquarters knows ----------

## Days to go one way along a route.
func trip_days(sim: Simulation, a: int, b: int) -> float:
	return (sim.crossing_days(a) + (sim.find_route(a, b).size() - 1) * Simulation.JUMP_DAYS
			+ sim.crossing_days(b))


## Roughly how many cargo transports keep a colony supplied and its materials moving, if
## they load at a given system.
func cargo_transports_needed(sim: Simulation, colony: Colony, from: int) -> int:
	var round_trip := trip_days(sim, from, colony.star.id) * 2.0
	var need := (_materials_through(sim, colony, []) * round_trip / Economy.YEAR
			/ sim.economy.cargo_transport_capacity())
	if colony.last_known(sim.now).stage < Colony.Stage.COLONY:
		need = maxf(need, round_trip / (sim.economy.full_supplies() * SAFETY))
	# A little over a whole number isn't worth another ship.
	return maxi(1, ceili(need - 0.1))


## The same, loading where its present cargo transports do, or at Sol.
func cargo_transports_wanted(sim: Simulation, colony: Colony) -> int:
	var serving := cargo_transports_serving(sim, colony.star.id)
	return cargo_transports_needed(sim, colony, serving[0].ordered_duty.from if not serving.is_empty() else 0)


func total_wanted(sim: Simulation) -> int:
	var total := 0
	for colony in sim.economy.known_colonies(sim.now):
		total += cargo_transports_wanted(sim, colony)
	return total


# Materials a year leaving a colony: its own and what others send through it.
func _materials_through(sim: Simulation, colony: Colony, counted: Array[int]) -> float:
	counted.append(colony.star.id)
	var total := colony.last_known(sim.now).output
	for ship in sim.ships:
		var duty := ship.ordered_duty
		if duty and ship.role == "cargo" and duty.from == colony.star.id and not counted.has(duty.to):
			total += _materials_through(sim, sim.economy.colony_at(duty.to), counted)
	return total


## Cargo transports ordered to serve a system.
func cargo_transports_serving(sim: Simulation, star_id: int) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "cargo" and s.ordered_duty != null and s.ordered_duty.to == star_id)


## Cargo transports in service, with or without a route.
func in_service(sim: Simulation) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool: return s.role == "cargo" and not s.laid_up)


## The latest raider reported at any system on a route within the last half year, or null.
func raider_on_route(sim: Simulation, duty: Duty) -> Raider:
	var route := sim.find_route(duty.from, duty.to)
	var latest: Raider
	for raider in sim.raiders:
		if (raider.is_known() and route.has(raider.known_star) and sim.now - raider.known_day < 180.0
				and (latest == null or raider.known_day > latest.known_day)):
			latest = raider
	return latest


func route_name(sim: Simulation, duty: Duty) -> String:
	return "%s ↔ %s" % [sim.stars[duty.from].short_name(), sim.stars[duty.to].short_name()]


func ship_names(sim: Simulation, ids: PackedInt32Array) -> String:
	return ", ".join(Array(ids).map(func(id: int) -> String: return sim.ships[id].name))


func _known_colony(sim: Simulation, star_id: int) -> Colony:
	var colony := sim.economy.colony_at(star_id)
	return colony if colony and colony.is_known(sim.now) else null
