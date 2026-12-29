class_name Fuel
extends RefCounted
## Deuterium for the engines that take ships between orbit and the jump limit. Each full crossing
## burns one from a ship's tank, whatever the star. A ship jumping on through a system doesn't cross
## it, so any trip costs at most two: out, and in again. Two are therefore enough to reach fuel from
## anywhere, and commanding officers keep that much in reserve.
##
## What a ship has left follows from its track since it last filled up, so headquarters can know it as
## of the last report.

## Crossings a full tank lasts, by the ship's role.
const TANKS := {"survey": 24, "envoy": 16, "frigate": 12, "freighter": 12, "transport": 8, "colony": 8}
## How much each burns in a crossing, next to a frigate. It matters only when fuel changes hands.
const BURNS := {"survey": 0.5, "envoy": 0.5, "frigate": 1.0, "freighter": 1.5, "transport": 2.0, "colony": 2.0}
## Out of a system and into the next.
const RESERVE := 2.0
## What a freighter sent with fuel can hand over, in a frigate's crossings.
const FREIGHTER_LOAD := 36.0
const EPS := 1e-3
## Fillings remembered for each ship, so that late reports still show what it had then.
const REMEMBERED := 20


## How a ship could make a trip.
class Course:
	## It hasn't the fuel to go.
	var stuck := false
	## Where it has to refuel first, or -1.
	var via := -1
	## Crossings it burns on the way there, not counting a stop for fuel.
	var need := 0.0
	## Crossings left on arrival.
	var left := 0.0


# Like every part of the game, it can be made for a game saved before there was fuel.
func _init(_sim: Simulation = null) -> void:
	pass


# ---------- The tank ----------

static func tank(ship: Ship) -> float:
	return TANKS[ship.role]


## Crossings left in a ship's tank at a moment, which may be in the past or in its plans.
static func left(ship: Ship, t: float) -> float:
	var filled := ship.fuel_days.size() - 1
	while filled >= 0 and ship.fuel_days[filled] > t + EPS:
		filled -= 1
	if filled < 0:
		return tank(ship)
	return maxf(0.0, ship.fuel_levels[filled] - _burnt(ship.track, ship.fuel_days[filled], t))


static func _burnt(track: Track, from: float, to: float) -> float:
	var total := 0.0
	var last := track.leg_index_at(to)
	for i in range(last, -1, -1):
		var leg := track.legs[i]
		var end := to if i == last else track.legs[i + 1].t0
		if end <= from:
			break
		if leg.kind == Leg.Kind.CROSS:
			total += absf(leg.f_at(end) - leg.f_at(maxf(leg.t0, from)))
	return total


## The same as headquarters last heard.
static func known_left(sim: Simulation, ship: Ship) -> float:
	return left(ship, sim.last_known(ship).time)


static func _set_left(ship: Ship, t: float, level: float) -> void:
	ship.fuel_days.append(t)
	ship.fuel_levels.append(level)
	if ship.fuel_days.size() > REMEMBERED:
		ship.fuel_days.remove_at(0)
		ship.fuel_levels.remove_at(0)


## In orbit without the fuel to reach another system, as far as headquarters knows.
static func known_dry(sim: Simulation, ship: Ship) -> bool:
	var state := sim.last_known(ship).state
	return (sim.fuel != null and not ship.gone and not ship.laid_up and _is_in_orbit(state) and known_left(sim, ship) < RESERVE - EPS
			and not is_known_source(sim, state.star))


static func _is_in_orbit(state: TrackState) -> bool:
	return state.kind == Leg.Kind.STAY and state.f <= 0.0


# ---------- Where there is fuel ----------

static func has_giant(star: StarSystem) -> bool:
	return star.bodies.any(func(b: SystemBody) -> bool:
		return b.kind == SystemBody.Kind.GAS_GIANT or b.kind == SystemBody.Kind.ICE_GIANT)


## Ships can fill up at Sol and at any colony in a system with a giant, unless warships cut it off or
## it is in revolt.
static func is_source(sim: Simulation, star: int) -> bool:
	if star == 0:
		return true
	return (has_giant(sim.stars[star]) and sim.economy.colony_at(star) != null and sim.rivals.blockades.at(star) == null
			and sim.uprisings.at(star) == null)


## The same as far as headquarters has heard. Commanding officers go by this too.
static func is_known_source(sim: Simulation, star: int) -> bool:
	if star == 0:
		return true
	var colony := sim.economy.colony_at(star)
	return (colony != null and colony.is_known(sim.now) and has_giant(sim.stars[star])
			and sim.rivals.blockades.known_at(star) == null and sim.uprisings.known_at(sim, star) == null)


# The place to refuel that makes the trip shortest.
static func _best_stop(sim: Simulation, here: int, in_orbit: bool, dest: int) -> int:
	var from_here := sim.count_hops([here])
	var from_dest := sim.count_hops([dest])
	var best := 0
	var least := INF
	var stops: Array[int] = [0]
	for colony in sim.economy.colonies:
		if is_known_source(sim, colony.star.id):
			stops.append(colony.star.id)
	for star in stops:
		# If there were any fuel here, it would have some.
		if star == here and in_orbit:
			continue
		var hops := float(from_here[star] + from_dest[star])
		if hops < least:
			least = hops
			best = star
	return best


# ---------- Planning a trip ----------

# Crossings from a point in one system to orbit in another, or to its jump limit with stop_at 1.
static func _cost(here: int, f: float, dest: int, stop_at: float) -> float:
	return absf(f - stop_at) if here == dest else 1.0 - f + 1.0 - stop_at


# levels is what each ship going has left, the lead ship first. Those that can't make the trip at all
# don't hold the others back.
static func _choose(sim: Simulation, levels: Array[float], here: int, f: float, dest: int, stop_at: float, presses_on: bool) -> Course:
	var course := Course.new()
	course.need = _cost(here, f, dest, stop_at)
	course.left = levels[0] - course.need
	if course.need <= EPS:
		return course
	if course.left < -EPS:
		course.stuck = true
		return course
	var least := INF
	for level in levels:
		if level >= course.need - EPS:
			least = minf(least, level)
	var keep := 0.0 if stop_at <= 0.0 and is_known_source(sim, dest) else RESERVE - stop_at
	if presses_on or least - course.need >= keep - EPS:
		return course
	var stop := _best_stop(sim, here, f <= 0.0, dest)
	if levels[0] < _cost(here, f, stop, 0.0) - EPS:
		# Too late to go for fuel. It can still go into orbit where it is.
		course.stuck = here != dest
		return course
	course.via = stop
	return course


## How a ship and those with it would go from where they are to a system.
static func plot(sim: Simulation, ship: Ship, company: Array[Ship], t: float, dest: int, stop_at: float) -> Course:
	var state := ship.track.state_at(t)
	var levels: Array[float] = [left(ship, t)]
	for other in company:
		if other != ship:
			levels.append(left(other, t))
	return _choose(sim, levels, state.next_star(), state.next_f(), dest, stop_at, ship.presses_on or ship.damaged)


## The same as far as headquarters can tell, for the order form. On arrival by way of fuel, left counts
## from a full tank.
static func forecast(sim: Simulation, ship: Ship, dest: int, presses_on := false) -> Course:
	var state := sim.last_known(ship).state
	var levels: Array[float] = [known_left(sim, ship)]
	if ship.ordered_leader < 0 and ship.role == "frigate":
		for other in Combat.known_squadron(sim, ship) + Convoys.known(sim, ship):
			if other != ship and Combat.known_together(sim, other, ship):
				levels.append(known_left(sim, other))
	var course := _choose(sim, levels, state.next_star(), state.next_f(), dest, 0.0, presses_on)
	if is_known_source(sim, dest):
		course.left = tank(ship)
	elif course.via >= 0:
		course.left = tank(ship) - RESERVE
	return course


## Whether a ship has the fuel for what is left of a trip from a moment on.
static func can_follow(ship: Ship, t: float, need: float) -> bool:
	return left(ship, t) >= need - EPS


## The ship makes the same stops as its lead ship.
static func copy_plan(from: Ship, to: Ship) -> void:
	to.refuel_for = from.refuel_for
	to.refuel_stop_at = from.refuel_stop_at
	to.refuel_told = true


## What to add to a ship's answer to its orders, if fuel changes how it carries them out.
func note_on_orders(sim: Simulation, ship: Ship, t: float, dest := -1) -> String:
	if ship.refuel_for >= 0 and ship.arrival_pending:
		ship.refuel_told = true
		return " It will refuel at %s first." % sim.stars[ship.arrival_star].full_name()
	var state := ship.track.state_at(t)
	if ship.refuel_for >= 0 and _is_in_orbit(state):
		return " It has too little fuel to leave %s." % sim.stars[state.star].full_name()
	if dest >= 0 and ship.arrival_pending and ship.arrival_star != dest:
		return " It has too little fuel to change course, and goes on to %s." % sim.stars[ship.arrival_star].full_name()
	return ""


# ---------- What happens as time passes ----------

## A ship has reached orbit: it fills up if it can, with those beside it.
func fill_up(sim: Simulation, ship: Ship, t: float) -> void:
	var star := ship.track.state_at(t).star
	if not is_source(sim, star):
		return
	for one: Ship in [ship] + Combat.beside(sim, ship, t):
		if left(one, t) < tank(one) - EPS:
			_set_left(one, t, tank(one))


## A ship that stopped only for fuel, or brings some, goes on. Returns false if it came for something else.
func goes_on(sim: Simulation, ship: Ship, star: int, t: float) -> bool:
	if ship.fuel_run >= 0 and ship.refuel_for < 0:
		var bound := ship.fuel_run
		ship.fuel_run = -1
		if star == bound:
			_deliver(sim, ship, star, t)
			return true
	if ship.refuel_for < 0:
		return false
	_resume(sim, ship, t)
	return true


# It carries on with what it was doing before it needed fuel. A ship that sails with another leaves that to it.
func _resume(sim: Simulation, ship: Ship, t: float) -> void:
	var dest := ship.refuel_for
	var stop_at := ship.refuel_stop_at
	ship.refuel_for = -1
	var head := sim.ships[ship.leader] if ship.leader >= 0 else Convoys.lead(sim, ship)
	if head and head.alive and Combat._together(head.track.state_at(t), ship.track.state_at(t)):
		return
	if ship.exploring and not ship.damaged:
		var star := sim.stars[ship.track.state_at(t).star]
		var report := sim.send_report(t + sim.courier_delay(star.id, 0.0), "%s has refueled at %s." % [ship.name, star.full_name()], "rep", false)
		report.text += sim._explore_next(ship, t)
		sim._add_plan(report, ship)
		return
	sim.replan(ship, t, dest, stop_at)


func run_day(sim: Simulation, day: int) -> void:
	var dry := {}
	for ship in sim.ships:
		if not ship.alive or ship.laid_up:
			continue
		if ship.fuel_days.is_empty():
			# From a game saved before there was fuel.
			_set_left(ship, day, tank(ship))
		var state := ship.track.state_at(day)
		if not _is_in_orbit(state):
			_tell_of_stop(sim, ship, state, day)
			continue
		# A colony may have been founded, or its blockade broken, since the ship arrived.
		if left(ship, day) < tank(ship) - EPS and is_source(sim, state.star):
			_set_left(ship, day, tank(ship))
		if left(ship, day) < RESERVE - EPS and not _is_given_some(sim, ship, state.star, day):
			if not ship.stranded:
				ship.stranded = true
				dry.get_or_add(state.star, []).append(ship)
			continue
		ship.stranded = false
		if ship.refuel_for >= 0 and not ship.arrival_pending:
			_resume(sim, ship, day)
	for star: int in dry:
		var one: bool = dry[star].size() == 1
		sim.send_report(day + sim.courier_delay(star, 0.0), ("OUT OF FUEL: %s %s too little fuel to leave %s (dated Day %d). "
				+ "Any ship with some to spare can help, or a freighter can bring it from Sol.") % [Combat.names(dry[star]),
				"has" if one else "have", sim.stars[star].full_name(), day], "hos", true)


# Headquarters hears why a ship isn't where it was sent.
func _tell_of_stop(sim: Simulation, ship: Ship, state: TrackState, day: int) -> void:
	if ship.refuel_told or ship.refuel_for < 0 or state.kind == Leg.Kind.STAY:
		return
	ship.refuel_told = true
	if ship.leader >= 0 or ship.escort >= 0 or ship.role == "freighter" and ship.duty and ship.duty.escort >= 0:
		return
	sim.send_report(day + sim.report_delay(state), "%s is low on fuel and will refuel at %s%s (dated Day %d)." % [ship.name,
			sim.stars[ship.arrival_star].full_name(),
			" before going on to " + sim.stars[ship.refuel_for].full_name() if ship.refuel_for != ship.arrival_star else "", day], "rep", false)


# A ship that can't leave gets enough to reach the nearest fuel from others in orbit that have more than they need.
func _is_given_some(sim: Simulation, ship: Ship, star: int, day: int) -> bool:
	var wanted: float = (RESERVE - left(ship, day)) * BURNS[ship.role]
	var givers: Array[Ship] = []
	var spare := 0.0
	for other in sim.ships:
		if other == ship or not other.alive or other.laid_up:
			continue
		var state := other.track.state_at(day)
		if _is_in_orbit(state) and state.star == star and left(other, day) > RESERVE + EPS:
			givers.append(other)
			spare += (left(other, day) - RESERVE) * BURNS[other.role]
	if spare < wanted - EPS:
		return false
	# Each gives the same share of what it can spare.
	var share := wanted / spare
	for other in givers:
		_set_left(other, day, left(other, day) - (left(other, day) - RESERVE) * share)
	_set_left(ship, day, RESERVE)
	return true


# ---------- Bringing fuel to a ship ----------

## A freighter at Sol that could take fuel to a stranded ship, or null.
func carrier(sim: Simulation) -> Ship:
	for ship in sim.ships:
		if (ship.role == "freighter" and sim.economy.can_lay_up(sim, ship) and ship.aid_star < 0 and ship.fuel_run < 0
				and sim.diplomacy.carrier(sim) != ship):
			return ship
	return null


## A freighter that is on its way to a system with fuel, or null.
func incoming(sim: Simulation, star: int) -> Ship:
	for ship in sim.ships:
		if ship.fuel_run == star and not ship.gone:
			return ship
	return null


func send_fuel(sim: Simulation, ship: Ship) -> void:
	var star := sim.last_known(ship).state.star
	var freighter := carrier(sim)
	if freighter == null or not known_dry(sim, ship) or incoming(sim, star):
		return
	freighter.fuel_run = star
	sim.freight.send_direct(sim, freighter, star)


func _deliver(sim: Simulation, freighter: Ship, star: int, t: float) -> void:
	var load_left := FREIGHTER_LOAD
	var helped: Array[Ship] = []
	var here := sim.ships.filter(func(s: Ship) -> bool:
		return s != freighter and s.alive and not s.laid_up and s.track.state_at(t).star == star and _is_in_orbit(s.track.state_at(t)))
	here.sort_custom(func(a: Ship, b: Ship) -> bool:
		return [left(a, t), a.id] < [left(b, t), b.id])
	for ship: Ship in here:
		var given := minf(load_left, (tank(ship) - left(ship, t)) * BURNS[ship.role])
		if given > EPS:
			_set_left(ship, t, left(ship, t) + given / BURNS[ship.role])
			load_left -= given
			helped.append(ship)
	var place := sim.stars[star].full_name()
	var text := "%s refueled %s at %s on Day %d and is on its way home." % [freighter.name, Combat.names(helped), place, roundi(t)]
	if helped.is_empty():
		text = "%s found nobody in need of fuel at %s on Day %d and is on its way home." % [freighter.name, place, roundi(t)]
	sim.send_report(t + sim.courier_delay(star, 0.0), text, "rep", true).then(_heard_delivered.bind(freighter, star))
	sim.replan(freighter, t, 0)


func _heard_delivered(freighter: Ship, star: int) -> void:
	if freighter.ordered_star == star:
		freighter.ordered_star = 0
