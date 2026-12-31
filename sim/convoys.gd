class_name Convoys
extends RefCounted
## Transports and tankers that sail with frigates. They follow the lead ship: its orders move them all, and they
## go home with it when it is beaten. A landing then takes one order, given to the lead ship.

## The unarmed ships that sail this way.
const ROLES: Array[String] = ["transport", "tanker"]
## Transports and tankers each frigate can cover.
const PER_FRIGATE := 2


## The lead ship a transport sails with, or null.
static func lead(sim: Simulation, ship: Ship) -> Ship:
	if ship.escort < 0:
		return null
	var head := sim.ships[ship.escort]
	while head.leader >= 0:
		head = sim.ships[head.leader]
	return head


## The same as far as headquarters knows.
static func known_lead(sim: Simulation, ship: Ship) -> Ship:
	if ship.ordered_escort < 0:
		return null
	var head := sim.ships[ship.ordered_escort]
	while head.ordered_leader >= 0:
		head = sim.ships[head.ordered_leader]
	return null if head.gone else head


## The transports that sail with a lead ship.
static func transports(sim: Simulation, head: Ship) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool: return s.escort >= 0 and s.alive and lead(sim, s) == head)


## The same as far as headquarters knows.
static func known(sim: Simulation, head: Ship) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.ordered_escort >= 0 and not s.gone and known_lead(sim, s) == head)


## How many more transports a lead ship's formation can cover, counting those on their way to it.
static func room(sim: Simulation, head: Ship) -> int:
	return (PER_FRIGATE * Combat.known_squadron(sim, head).size() - known(sim, head).size()
			- Combat.incoming(sim, head).filter(func(s: Ship) -> bool: return s.role in ROLES).size())


## Whether a ship can take transports under its protection. One that hunts, patrols or runs a supply
## route has other work.
static func can_lead(sim: Simulation, head: Ship) -> bool:
	return (Combat.can_be_joined(sim, head) and head.ordered_duty == null and not head.ordered_hunting
			and head.ordered_patrol.is_empty())


## With both at Sol a transport joins at once.
static func can_join(sim: Simulation, ship: Ship, head: Ship) -> bool:
	return (ship.role in ROLES and can_lead(sim, head) and known_lead(sim, ship) != head and room(sim, head) > 0
			and sim.economy.can_lay_up(sim, ship) and sim.economy.can_lay_up(sim, head))


static func join(sim: Simulation, ship: Ship, head: Ship) -> void:
	if not can_join(sim, ship, head):
		return
	ship.escort = head.id
	ship.ordered_escort = head.id
	ship.station = -1
	ship.ordered_star = -1
	ship.retaking = -1
	ship.ordered_retaking = -1
	sim.add_log(sim.now, "%s sails in convoy with %s." % [ship.name, head.name], "cmd")


## Takes a transport out of its convoy: at once at Sol, and elsewhere by a courier telling it to hold
## where it is or is bound.
static func leave(sim: Simulation, ship: Ship) -> void:
	var head := known_lead(sim, ship)
	if head == null:
		return
	if sim.economy.can_lay_up(sim, ship):
		ship.escort = -1
		ship.ordered_escort = -1
		sim.add_log(sim.now, "%s leaves its convoy." % ship.name, "cmd")
	else:
		sim.order_ship(ship, head.ordered_star if head.ordered_star >= 0 else sim.last_known(ship).state.next_star())


## The transports beside a lead ship that move when it does. When it goes for repairs, troops on the
## ground stay to hold the world.
static func moving(sim: Simulation, head: Ship, t: float) -> Array[Ship]:
	return transports(sim, head).filter(func(s: Ship) -> bool:
		return (not s.laid_up and Combat._together(head.track.state_at(t), s.track.state_at(t))
				and not (head.damaged and is_ashore(sim, s, t))))


## Its troops are on the ground at a world that is ours.
static func is_ashore(sim: Simulation, ship: Ship, t: float) -> bool:
	var star := ship.track.state_at(t).star
	return ship.role == "transport" and star > 0 and Uprisings._in_orbit(ship, star, t) and sim.landings._is_ashore(sim, star)


# A transport that was separated from its lead ship goes after it.
static func catch_up(sim: Simulation, ship: Ship, day: int) -> void:
	var head := lead(sim, ship)
	if not head.alive or head.laid_up:
		ship.escort = -1
		return
	var state := ship.track.state_at(day)
	if ship.arrival_pending or state.kind != Leg.Kind.STAY or head.damaged or Combat._together(head.track.state_at(day), state):
		return
	var last: Leg = head.track.legs.back()
	if last.star != state.star or absf(last.f0 - state.f) > 1e-6:
		sim.replan(ship, day, last.star, last.f0)


## After a battle that destroyed every frigate of a convoy, its transports scatter. Raiders have no use
## for them, but few get away from warships. Troops on the ground stay there.
static func scatter(sim: Simulation, battle: Battle, day: int) -> void:
	var groups := {}
	for ship in sim.ships:
		if ship.escort < 0 or not ship.alive:
			continue
		var head := lead(sim, ship)
		if head.alive or not battle.ours().any(func(u: Battle.Unit) -> bool: return u.ship == head.id):
			continue
		if not groups.has(head.id):
			groups[head.id] = [] as Array[Ship]
		groups[head.id].append(ship)
	for id: int in groups:
		var lost: Array[Ship] = []
		var home: Array[Ship] = []
		var holding: Array[Ship] = []
		var delay := sim.report_delay(sim.ships[id].track.state_at(day))
		for ship: Ship in groups[id]:
			ship.escort = -1
			if is_ashore(sim, ship, day):
				ship.station = battle.star.id
				holding.append(ship)
			elif battle.rival == null or sim.landings._rng.next() < Diplomacy.CARGO_TRANSPORT_ESCAPE:
				ship.station = -1
				ship.retaking = -1
				sim.replan(ship, day, 0)
				home.append(ship)
			else:
				ship.alive = false
				ship.arrival_pending = false
				lost.append(ship)
		var text := "CONVOY BROKEN: the ships covered at %s have no frigate left, as of Day %d." % [battle.star.full_name(), day]
		sim.records.note_all(ServiceRecords.Kind.LOST, lost, battle.star.id, day, day + delay, false,
				"when its convoy was broken")
		if not lost.is_empty():
			text += " Lost with all aboard: %s." % Combat.names(lost)
		if not home.is_empty():
			text += " On the way home: %s." % Combat.names(home)
		if not holding.is_empty():
			text += " Still holding the ground: the troops of %s." % Combat.names(holding)
		sim.send_report(day + delay, text, "hos", true).then(sim.landings.heard_scattered.bind(sim, id, lost, home, holding, battle.star.id))


## The world whose troops an order to a ship would take off again, or null. The ship is a transport or
## the lead ship of a convoy.
static func lifts_troops(sim: Simulation, ship: Ship, dest: int) -> Colony:
	var with: Array[Ship] = known(sim, ship) if ship.role == "frigate" else ([ship] as Array[Ship])
	for one in with:
		if one.role != "transport":
			continue
		var state := sim.last_known(one).state
		var colony := sim.economy.colony_at(state.star) if state.kind == Leg.Kind.STAY and state.f <= 0.0 else null
		if colony and state.star != dest and colony.occupied > -INF and sim.now - colony.occupied < 2.0 * Economy.YEAR:
			return colony
	return null
