class_name FirstSteps
extends RefCounted
## What the Chief of Staff tells a new Admiral: to survey, settle and supply a first colony.
##
## The lesson is worked out again each time from what headquarters knows, and nothing about it is kept. So
## it skips what the player has already done, and goes back if, say, the colony ship is lost.

enum Part { SURVEY, SETTLE, SUPPLY }

const PART_NAMES: Array[String] = ["Survey", "Settle", "Supply"]


class Lesson:
	extends RefCounted
	var part := Part.SURVEY
	var text := ""
	## What the button says, or "" when there is nothing to do but wait.
	var action := ""
	## What the button selects and points out: a ship and where it could go, or a kind of ship to build.
	var ship: Ship
	var star: StarSystem
	var build := ""
	## The colony is supplied, and the button ends the steps.
	var is_last := false
	## For what is explained once (a FirstTimes.Topic): what the button goes to, as Main.go_to takes it.
	var topic := -1
	var target: Variant


static func lesson(sim: Simulation) -> Lesson:
	var colonies := sim.economy.known_colonies(sim.now)
	if not colonies.is_empty():
		return _supply(sim, colonies)
	for ship in _serving(sim, "colony"):
		# One that was turned away waits there for new orders.
		if ship.ordered_star > 0 and ShipList.status(sim, ship) != ShipList.Status.IDLE:
			return _landing(sim, ship)
	var ships := _serving(sim, "colony")
	var worlds := Attention.worlds_to_settle(sim).filter(func(s: StarSystem) -> bool:
		return ships.is_empty() or sim.diplomacy == null or sim.diplomacy.order_warnings(sim, ships[0], s.id).is_empty())
	return _survey(sim) if worlds.is_empty() else _settle(sim, worlds)


static func _survey(sim: Simulation) -> Lesson:
	var made := Lesson.new()
	var ships := _serving(sim, "survey")
	if ships.is_empty():
		return _build(sim, made, "survey", "We have no survey ship left, and we can't settle what we haven't seen.")
	var busy := ships.filter(func(s: Ship) -> bool: return ShipList.status(sim, s) != ShipList.Status.IDLE)
	var idle := ships.filter(func(s: Ship) -> bool: return ShipList.status(sim, s) == ShipList.Status.IDLE)
	if not idle.is_empty():
		made.ship = idle[0]
		made.star = _nearest_unseen(sim, made.ship)
		if made.star:
			made.action = "Show me" if busy.is_empty() else "Send %s too" % made.ship.name
	var people := _people_found(sim)
	if busy.is_empty():
		if people:
			made.text = people + "Send %s on to the next star." % made.ship.name
		elif sim.stars.any(func(s: StarSystem) -> bool: return s.id != 0 and s.survey_known):
			made.text = "Nothing there that people could settle. It happens more often than not. Send %s on to the next star." % made.ship.name
		else:
			made.text = ("Welcome, Admiral. I am your Chief of Staff. Our people need a second world, and nobody has looked at these stars yet. "
					+ "Select %s and right-click a star near Sol to send it there. Drag turns the map, and the wheel zooms.") % made.ship.name
		return made
	var due := INF
	for ship: Ship in busy:
		var trip := Couriers.awaited_trip(sim, ship)
		if trip and trip.word_due > sim.now:
			due = minf(due, trip.word_due)
	made.text = people + "%s under way. No news travels faster than a ship, so " % _are(busy)
	made.text += "word is due about Day %d. " % roundi(due) if due < INF else "we have to wait for word. "
	made.text += "Press %s to let the days run. The clock stops when something needs you." % KeyBindings.label(KeyBindings.Action.MEDIUM)
	return made


static func _settle(sim: Simulation, worlds: Array[StarSystem]) -> Lesson:
	var made := Lesson.new()
	made.part = Part.SETTLE
	var ships := _serving(sim, "colony")
	if ships.is_empty():
		return _build(sim, made, "colony", "We have a world to settle, and no colony ship to settle it with.")
	made.ship = ships[0]
	# A good world before a marginal one, and then the nearest.
	made.star = worlds[0]
	for star in worlds:
		var better := int(star.world == "good") - int(made.star.world == "good")
		if better > 0 or better == 0 and sim.hops[star.id] < sim.hops[made.star.id]:
			made.star = star
	made.text = ("%s has a %s world. %s carries the first settlers and can land only once, so a colony ship always goes by the order form, at the lower right. "
			+ "Read what it says, then send the ship.") % [made.star.short_name(), made.star.world, made.ship.name]
	if made.star.world != "good":
		made.text += " Or keep surveying, and hope for a better one."
	made.action = "Show me"
	return made


static func _landing(sim: Simulation, ship: Ship) -> Lesson:
	var made := Lesson.new()
	made.part = Part.SETTLE
	var trip := Couriers.awaited_trip(sim, ship)
	made.text = "%s is bound for %s. " % [ship.name, sim.stars[ship.ordered_star].short_name()]
	if trip:
		made.text += ("We should hear of the landing about Day %d. " if sim.now < trip.word_due else "We should have heard of the landing about Day %d. ") % roundi(trip.word_due)
	made.text += ("What you see of it is always old news. A hollow dart on the map is word we expect, by our timetable. "
			+ "If it never comes, something went wrong out there.")
	return made


static func _supply(sim: Simulation, colonies: Array[Colony]) -> Lesson:
	var made := Lesson.new()
	made.part = Part.SUPPLY
	for colony in colonies:
		if not sim.freight.cargo_transports_serving(sim, colony.star.id).is_empty():
			made.is_last = true
			made.action = "Thank you"
			made.text = ("%s will be fed. Keep a frigate near it, for raiders will find it. "
					+ "What needs your decision goes to the inbox, and I will be there. When something new comes up, I will explain it.") % colony.name
			return made
	var colony := colonies[0]
	made.star = colony.star
	var known := colony.last_known(sim.now)
	var plight := "%s is founded, with supplies until about Day %d." % [colony.name, roundi(known.day + known.supplies)]
	if known.day + known.supplies <= sim.now:
		plight = "%s must be out of supplies by now." % colony.name
	var ships := _serving(sim, "cargo")
	if ships.is_empty():
		return _build(sim, made, "cargo", plight + " We have no cargo transport to send.")
	made.ship = ships[0]
	made.text = (plight + " It can't feed itself yet. Select %s, pick the colony's star and press “Run supplies”. "
			+ "It then goes back and forth until you change its route.") % made.ship.name
	made.action = "Show me"
	return made


# Who already lives where the survey ships have been, or "".
static func _people_found(sim: Simulation) -> String:
	if sim.lost_colonies == null or sim.lost_colonies.known().is_empty():
		return ""
	return ("People already live at %s. They came in the Rush, long ago, and were cut off. Our settlers won't land among them, so we need another world. "
			% sim.stars[sim.lost_colonies.known()[-1].star].short_name())


# Turns a lesson into one about a ship that has to be built first.
static func _build(sim: Simulation, made: Lesson, role: String, why: String) -> Lesson:
	made.text = why
	for order in sim.economy.building():
		if order.role == role:
			made.text += " %s is being built, and will be ready in %s." % [order.ship_name, order.time_left(sim.now)]
			return made
	if sim.economy.can_build(role):
		made.build = role
		made.action = "Show me"
		made.text += " Have one built: “Build a ship…” is at the left, and it takes %d days." % sim.economy.build_days(role)
	else:
		made.text += " There is no money for one now. The next budget comes with the new year."
	return made


static func _serving(sim: Simulation, role: String) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool: return s.role == role and not s.gone and not s.laid_up)


# The star a survey ship would reach soonest, out of those nobody has seen, claimed or been shot at in.
static func _nearest_unseen(sim: Simulation, ship: Ship) -> StarSystem:
	var best: StarSystem
	var soonest := INF
	for star in sim.stars:
		if (star.id == 0 or star.survey_known or star.rival >= 0 or star.rival_claim_known >= 0
				or sim.ships.any(func(s: Ship) -> bool: return s.role == "survey" and not s.gone and s.ordered_star == star.id)
				or sim.raiders.any(func(r: Raider) -> bool: return r.is_known() and r.known_star == star.id)):
			continue
		var plan := sim.estimate(ship, star.id)
		if plan and plan.arrival_day < soonest:
			soonest = plan.arrival_day
			best = star
	return best


static func _are(ships: Array) -> String:
	return "%s is" % ships[0].name if ships.size() == 1 else "%s are" % " and ".join(ships.map(func(s: Ship) -> String: return s.name)) if ships.size() == 2 else "Our survey ships are"
