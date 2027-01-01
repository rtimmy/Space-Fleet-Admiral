class_name StandingOrders
extends RefCounted
## Routine the Admiral leaves to the staff. They only do what an officer is owed: a captain who asks for
## repairs gets them, and one whose tour is over is relieved. First commands, promotions, courses and medals
## stay with the Admiral, and so does anything the staff would have to weigh. They go by known news, and
## their orders travel by courier like any others.

enum Repairs { ASK, GRANT }
## AT_SOL changes officers on ships that are at Sol anyway. CALL_HOME also fetches the others.
enum Tours { ASK, AT_SOL, CALL_HOME }

const CALLED: Array[String] = ["frigate", "survey"]


## A ship called home to change its commanding officer, and what it goes back to.
class Errand:
	var ship := -1
	## Who is to be relieved.
	var officer := -1
	var order: CourierOrder
	var explores := false
	var patrol: Array[int] = []
	var star := -1


var repairs := Repairs.ASK
var tours := Tours.ASK
## The staff may also take the only frigate from its post.
var empties_posts := false
var errands: Array[Errand] = []


func run_day(sim: Simulation) -> void:
	if repairs == Repairs.GRANT:
		for ship in sim.ships:
			if ship.request_known and sim.can_send_home(ship) and why_not_repair(sim, ship) == "":
				sim.add_log(sim.now, "By your standing orders, the staff grant %s's request to come home." % ship.name, "cmd")
				sim.send_home(ship)
	if tours != Tours.ASK:
		for officer in sim.roster.serving():
			if officer.is_overdue(sim.now) and why_not_relieve(sim, officer) == "":
				_relieve(sim, officer)
	# Ships already called home go back to work even if the order has been withdrawn since.
	for errand in errands.duplicate():
		_follow(sim, errand)


## Why the staff leave a captain's request to the Admiral, or "".
func why_not_repair(sim: Simulation, ship: Ship) -> String:
	var busy := _operation(sim, ship)
	return busy if busy else _post_left_empty(sim, ship)


## Why the staff leave it to the Admiral to relieve an officer whose tour is over, or "".
func why_not_relieve(sim: Simulation, officer: Officer) -> String:
	var ship := sim.ships[officer.ship]
	if ship.ordered_leader >= 0 or Combat.known_squadron(sim, ship).size() > 1 or not Combat.incoming(sim, ship).is_empty():
		return "it sails with others"
	if Roster.is_open(sim, ship):
		return "" if successor(sim, ship) else "nobody ashore suits it"
	if tours != Tours.CALL_HOME:
		return "it isn't free at Sol"
	if errands.any(func(e: Errand) -> bool: return e.ship == ship.id):
		return ""
	var busy := _operation(sim, ship)
	if busy:
		return busy
	if (ship.role not in CALLED or ship.gone or ship.laid_up or ship.damage_known or ship.request_known or ship.stranded
			or ship.ordered_hunting or ship.ordered_investigation >= 0 or ship.ordered_join != null or ship.unconfirmed_orders() > 0
			or ship.ordered_star == 0 or sim.diplomacy.carrier(sim) == ship):
		return "it is busy"
	var state := sim.last_known(ship).state
	if not ship.ordered_exploring and ship.ordered_patrol.is_empty() and not (state.kind == Leg.Kind.STAY and state.f == 0.0 and state.star > 0):
		return "it is busy"
	if sim.rivals.blockades.known_at(state.star):
		return "it faces a blockade"
	# One officer ashore can't take over two ships.
	var suited := sim.roster.idle().filter(func(o: Officer) -> bool: return o.fit(ship.role, true) >= Officer.Fit.FAIR)
	if suited.size() <= errands.size():
		return "nobody ashore suits it"
	if sim.estimate(ship, 0) == null or not sim.diplomacy.order_warnings(sim, ship, 0).is_empty():
		return "the way home isn't clear"
	return _post_left_empty(sim, ship)


## The staff go by the list: whoever has waited longest of those who suit the ship at least fairly. Nobody
## is passed over, but the Admiral may know of someone better.
func successor(sim: Simulation, ship: Ship) -> Officer:
	var next: Officer
	for officer in sim.roster.idle():
		if officer.fit(ship.role, true) >= Officer.Fit.FAIR and (next == null or officer.idle_since < next.idle_since):
			next = officer
	return next


# Work that others count on, and that only the Admiral can call off.
static func _operation(sim: Simulation, ship: Ship) -> String:
	var head := sim.ships[ship.ordered_leader] if ship.ordered_leader >= 0 else ship
	if ship.ordered_duty or not Convoys.known(sim, ship).is_empty():
		return "others sail under its guard"
	return "it is to take a system" if head.ordered_retaking >= 0 else ""


# A frigate isn't taken from where it is the only one, unless the Admiral said so.
func _post_left_empty(sim: Simulation, ship: Ship) -> String:
	if empties_posts or ship.role != "frigate":
		return ""
	if Combat.known_squadron(sim, ship).any(func(s: Ship) -> bool: return s != ship and not s.damage_known and not s.request_known):
		return ""
	var posts: Array[int] = ship.ordered_patrol.duplicate()
	if posts.is_empty() and not ship.ordered_hunting:
		posts.append(ship.ordered_star if ship.ordered_star >= 0 else sim.last_known(ship).state.next_star())
	for star in posts:
		if star > 0 and not Mandate.is_guarded(sim, star, ship):
			return "%s would have no frigate" % sim.stars[star].short_name()
	return ""


func _relieve(sim: Simulation, officer: Officer) -> void:
	var ship := sim.ships[officer.ship]
	if Roster.is_open(sim, ship):
		var next := successor(sim, ship)
		sim.roster.assign(sim, next, ship)
		sim.send_report(sim.now, "By your standing orders, %s has taken over %s from %s, whose tour was over." % [
				next.titled_name(), ship.name, officer.titled_name()], "rep", true, Alerts.Kind.OFFICER)
		return
	if errands.any(func(e: Errand) -> bool: return e.ship == ship.id):
		return
	var errand := Errand.new()
	errand.ship = ship.id
	errand.officer = officer.id
	errand.explores = ship.ordered_exploring
	errand.patrol = ship.ordered_patrol.duplicate()
	errand.star = sim.last_known(ship).state.star
	sim.add_log(sim.now, "By your standing orders, the staff call %s home: %s's tour is over." % [ship.name, officer.titled_name()], "cmd")
	sim.order_ship(ship, 0)
	errand.order = ship.orders.back()
	errands.append(errand)


# Once the ship is home and has changed officers it goes back to what it did. Any other order, damage or
# loss ends the errand.
func _follow(sim: Simulation, errand: Errand) -> void:
	var ship := sim.ships[errand.ship]
	if ship.gone or ship.laid_up or ship.damage_known or Simulation._latest_move(ship) != errand.order:
		errands.erase(errand)
		return
	if not Roster.is_open(sim, ship):
		return
	errands.erase(errand)
	# With nobody left to take over, it waits at Sol for the Admiral.
	if ship.captain == errand.officer or ship.captain < 0:
		return
	if errand.explores:
		sim.set_exploring(ship, true)
	elif not errand.patrol.is_empty():
		sim.set_patrol(ship, errand.patrol)
	elif sim.estimate(ship, errand.star) != null and sim.diplomacy.order_warnings(sim, ship, errand.star).is_empty():
		sim.order_ship(ship, errand.star)
