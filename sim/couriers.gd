class_name Couriers
extends RefCounted
## The couriers headquarters can place on the map: those it sent with orders, and those it expects back.
## It goes by its own timetable, not by what has really happened. So a ship that was lost still seems to
## answer until the day its answer is due, and news that nobody expects isn't here at all.

enum Kind { ORDER, ANSWER, ARRIVAL }


class Courier:
	var ship: Ship
	var kind: Kind
	## Where it goes, or comes from.
	var star: int
	## The days it sets out and arrives.
	var leaves: float
	var due: float

	## From 0 when it sets out to 1 when it arrives.
	func progress(now: float) -> float:
		return clampf((now - leaves) / maxf(due - leaves, 1e-6), 0.0, 1.0)

	## An order travels away from Sol, and the others come to it.
	func is_outbound() -> bool:
		return kind == Kind.ORDER


## Every courier under way, as far as headquarters can tell.
static func under_way(sim: Simulation) -> Array[Courier]:
	var found: Array[Courier] = []
	for ship in sim.ships:
		found.append_array(of_ship(sim, ship))
	return found


static func of_ship(sim: Simulation, ship: Ship) -> Array[Courier]:
	var found: Array[Courier] = []
	if ship.gone or ship.laid_up:
		return found
	for order in ship.orders:
		if order.acknowledged or order.bound_for <= 0:
			continue
		if sim.now < order.delivered:
			found.append(_make(ship, Kind.ORDER, order.bound_for, order.sent, order.delivered))
		elif sim.now < order.answer_due():
			found.append(_make(ship, Kind.ANSWER, order.bound_for, order.delivered, order.answer_due()))
	var trip := awaited_trip(sim, ship)
	if trip and trip.dest > 0 and sim.now >= trip.arrives and sim.now < trip.word_due:
		found.append(_make(ship, Kind.ARRIVAL, trip.dest, trip.arrives, trip.word_due))
	return found


## The order whose end headquarters waits to hear of, or null.
static func awaited_trip(sim: Simulation, ship: Ship) -> CourierOrder:
	var order := Simulation._latest_move(ship)
	if order == null or order.arrives < 0.0 or ship.gone or ship.damage_known or ship.ordered_star != order.dest:
		return null
	var state := sim.last_known(ship).state
	return null if state.kind == Leg.Kind.STAY and state.star == order.dest and state.f == 0.0 else order


static func _make(ship: Ship, kind: Kind, star: int, leaves: float, due: float) -> Courier:
	var courier := Courier.new()
	courier.ship = ship
	courier.kind = kind
	courier.star = star
	courier.leaves = leaves
	courier.due = due
	return courier
