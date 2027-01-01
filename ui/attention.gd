class_name Attention
extends RefCounted
## What is waiting for the Admiral, as far as headquarters knows, most pressing first.

## Notes need nothing from the Admiral. They only say what is under way.
enum Urgency { URGENT, SOON, LATER, NOTE }

## The target of the offer to call up the reserve, which is made afresh each time.
const RESERVE := "reserve"

## Mandates and commitments are listed once they are due within this many days.
const MANDATE_DAYS := 180.0
const COMMITMENT_DAYS := 90.0


## One line. Clicking it goes to its targets in turn.
class Item:
	var urgency: Urgency
	## What sort of thing it is, which stays the same as the list changes.
	var kind: String
	var text: String
	## The day it is due, or INF.
	var due := INF
	## Ships, colonies, officers, mandates or decisions, or the name of a screen.
	var targets: Array = []

	## The days left stay together when the line wraps.
	func line(now: float) -> String:
		return text if due == INF else "%s\u00a0·\u00a0%d\u00a0d" % [text, maxi(0, ceili(due - now))]


static func gather(sim: Simulation) -> Array[Item]:
	var items: Array[Item] = []
	_decisions(sim, items)
	_colonies(sim, items)
	_ships(sim, items)
	_fuel(sim, items)
	_depots(sim, items)
	_duties(sim, items)
	# Sorting isn't stable, so ties keep the order they were found in.
	var order := {}
	for i in items.size():
		order[items[i]] = i
	items.sort_custom(func(a: Item, b: Item) -> bool:
		return [a.urgency, a.due, order[a]] < [b.urgency, b.due, order[b]])
	return items


static func _add(items: Array[Item], urgency: Urgency, kind: String, text: String, targets: Array, due := INF) -> void:
	var item := Item.new()
	item.urgency = urgency
	item.kind = kind
	item.text = text
	item.targets = targets
	item.due = due
	items.append(item)


static func _rival(rival: Rival) -> String:
	return rival.name.trim_prefix("the ")


# Choices only the Admiral can make.
static func _decisions(sim: Simulation, items: Array[Item]) -> void:
	if sim.rivals:
		for ultimatum in sim.rivals.open_ultimatums():
			_add(items, Urgency.URGENT, "ultimatum", "Ultimatum from " + _rival(ultimatum.rival), [ultimatum], ultimatum.deadline)
		for incident in sim.rivals.open_incidents():
			_add(items, Urgency.URGENT, "incident", "Incident with " + _rival(incident.rival), [incident], incident.deadline)
	if sim.demands:
		for demand in sim.demands.waiting(sim):
			if Demands.known_camp(sim, demand):
				_add(items, Urgency.SOON, "camp", "Raiders are camped at " + demand.colony.name, [demand])
			else:
				_add(items, Urgency.URGENT, "demand", "Raiders make demands of " + demand.colony.name, [demand], demand.deadline)
	if sim.credibility:
		for crossing in sim.credibility.open_crossings():
			_add(items, Urgency.URGENT, "crossing", "Red line crossed by " + _rival(crossing.rival), [crossing], crossing.deadline)
	if sim.war:
		for motion in sim.war.open_motions():
			_add(items, Urgency.URGENT, "motion", ("Armistice vote: " if motion.armistice else "War vote: ") + _rival(motion.rival),
					[motion], motion.deadline)
		for truce in sim.war.armistices:
			if truce.is_pending():
				_add(items, Urgency.SOON, "truce", "Send a frigate with the armistice for " + _rival(truce.rival), [truce], truce.deadline)
	if sim.diplomacy:
		for treaty in sim.diplomacy.treaties:
			if not treaty.in_force:
				continue
			if not treaty.heard_as(Diplomacy.Heard.NEW).is_empty():
				_add(items, Urgency.SOON, "breach", "Treaty watch: %s seen breaking it" % _rival(treaty.rival), [treaty])
			elif not treaty.heard_as(Diplomacy.Heard.PENDING).is_empty():
				_add(items, Urgency.NOTE, "reported", "The council will hear what %s did" % _rival(treaty.rival), [treaty])
		var envoy := sim.diplomacy.active_envoy()
		if envoy and envoy.stage == Diplomacy.Stage.WAITING:
			_add(items, Urgency.SOON, "envoy", "The envoy %s waits for a ship" % envoy.name, [envoy])
		elif envoy:
			_add(items, Urgency.NOTE, "mission", "%s's mission to %s" % [envoy.name, _rival(envoy.rival)], [envoy])
	if sim.uprisings:
		for uprising in sim.uprisings.known(sim):
			_add(items, Urgency.URGENT if uprising.choice == Uprisings.Choice.NONE else Urgency.SOON, "uprising",
					"Uprising at " + uprising.colony.name, [uprising])
	if sim.independence:
		for declaration in sim.independence.open():
			_add(items, Urgency.URGENT, "declaration", "Recognize " + _rival(declaration.state) + "?", [declaration], declaration.deadline)
	if sim.separatism:
		for petition in sim.separatism.waiting(sim):
			_add(items, Urgency.URGENT, "petition", "Petition from " + petition.colony.name, [petition], petition.deadline)
		for petition in sim.separatism.promises(sim):
			_add(items, Urgency.SOON, "promise", "You promised %s %s" % [petition.colony.name,
					Separatism.PROMISES[petition.demand]], [petition.colony], petition.due)
	if sim.opinion:
		for statement in sim.opinion.open_statements():
			_add(items, Urgency.SOON, "statement", "The public waits for a statement", [statement], statement.deadline)
		if sim.opinion.campaign:
			_add(items, Urgency.NOTE, "campaign", "Election campaign", [sim.opinion.campaign], sim.opinion.campaign.deadline)
	if sim.reserve and sim.reserve.offer(sim):
		_add(items, Urgency.LATER, "reserve", "The council offers old frigates from the reserve", [RESERVE])
	if sim.awards:
		var names: Array[String] = []
		for one in sim.awards.open:
			names.append(sim.roster.officers[one.officer].name)
		for one in sim.awards.ships:
			names.append(sim.ships[one.ship].name)
		if not names.is_empty():
			_add(items, Urgency.SOON, "awards", "The staff recommend %s" % (names[0] + " for a decoration" if names.size() == 1
					else "%d decorations" % names.size()), ["awards"])
	if sim.economy.shortfall > 0.0:
		_add(items, Urgency.URGENT, "shortfall", "Upkeep is %.1f more than you can pay" % sim.economy.shortfall, ["budget"])
	if sim.readiness and sim.readiness.draft():
		_add(items, Urgency.SOON, "readiness", "Approve the readiness report", ["readiness"])


static func _colonies(sim: Simulation, items: Array[Item]) -> void:
	for colony in sim.economy.known_colonies(sim.now):
		var blockade := sim.rivals.blockades.known_at(colony.star.id) if sim.rivals else null
		if blockade:
			_add(items, Urgency.URGENT, "blockade", "Blockade at %s" % colony.name, [colony], blockade.falls)
			continue
		if sim.uprisings and sim.uprisings.known_at(sim, colony.star.id):
			continue
		# Being out of reach is a lasting cost, not something to see to.
		var problem := ColonyCard.trouble(sim, colony)
		if problem and problem != ColonyCard.OUT_OF_REACH:
			_add(items, Urgency.SOON, "colony", "%s: %s" % [colony.name,
					problem.left(1).to_lower() + problem.substr(1).trim_suffix(".")], [colony])


# Ships of a kind share a line, so that a big fleet doesn't drown out the rest.
static func _ships(sim: Simulation, items: Array[Item]) -> void:
	var asking: Array[Ship] = []
	var idle := idle_ships(sim)
	var without: Array[Ship] = []
	for ship in sim.ships:
		if ship.gone or ship.laid_up:
			continue
		if ship.request_known:
			asking.append(ship)
		if ship.captain < 0 and Roster.is_open(sim, ship):
			without.append(ship)
	var why := (sim.standing.why_not_repair(sim, asking[0]) if asking.size() == 1 and sim.standing.repairs == StandingOrders.Repairs.GRANT
			else "")
	_add_ships(items, Urgency.URGENT, "asking", asking, "%s asks to come home for repairs" + (" (%s)" % why if why else ""),
			"%d ships ask to come home for repairs")
	_add_ships(items, Urgency.LATER, "idle", idle, "%s waits for orders", "%d ships wait for orders")
	_add_ships(items, Urgency.LATER, "captain", without, "%s has no commanding officer", "%d ships at Sol have no commanding officer")


# Ships that can't leave Sol, and stocks that are running out while something can still be done.
static func _fuel(sim: Simulation, items: Array[Item]) -> void:
	if sim.fuel == null:
		return
	for what: String in ["iridium", "deuterium"]:
		var short: Array[Ship] = sim.fuel.waiting(sim).filter(func(s: Ship) -> bool: return sim.fuel.lacks(sim, s) == what)
		if not short.is_empty():
			_add_ships(items, Urgency.SOON, what, short, "%s waits at Sol for " + what, "%d ships wait at Sol for " + what)
			continue
		var years := sim.fuel.years_left(sim, what == "iridium")
		if years < Fuel.LOW_YEARS:
			_add(items, Urgency.SOON, what, "Sol runs out of %s in about %s: %s" % [what, Fuel.duration(years),
					Fuel.remedy(sim, what == "iridium")], ["fuel"])


# A depot that is running out while no cargo transport sees to it.
static func _depots(sim: Simulation, items: Array[Item]) -> void:
	if sim.depots == null or not sim.depots.haulers(sim).is_empty():
		return
	for depot in sim.depots.list:
		if depot.is_known(sim) and depot.known_fuel(sim) < Depots.LOW:
			_add(items, Urgency.SOON, "depot", "The depot at %s is %s, and no cargo transport fills it" % [sim.stars[depot.star].short_name(),
					"empty" if depot.known_fuel(sim) < 1.0 else "nearly empty"], [sim.stars[depot.star]])


## Ships waiting for orders. Those that sail with another follow its orders, an envoy ship waits
## for an envoy, a cargo transport for a colony that needs it, and a colony ship for a world to settle.
static func idle_ships(sim: Simulation) -> Array[Ship]:
	var short_of_freight := sim.freight.total_wanted(sim) > sim.freight.in_service(sim).filter(
			func(s: Ship) -> bool: return s.ordered_duty != null).size()
	var can_settle := has_world_to_settle(sim)
	return sim.ships.filter(func(s: Ship) -> bool:
		return (not s.gone and s.ordered_leader < 0 and s.role not in ["envoy", "transport", "tanker"] and (s.role != "cargo" or short_of_freight)
				and (s.role != "colony" or can_settle)
				and ShipList.status(sim, s) == ShipList.Status.IDLE))


## True if headquarters knows of a livable world that is free, and that no colony ship is bound for.
## Barren systems don't count: mining one is a choice, not something that waits to be done.
static func has_world_to_settle(sim: Simulation) -> bool:
	return not worlds_to_settle(sim).is_empty()


## Livable worlds where settlers would land, as far as headquarters knows: nobody lives there or claims them.
static func worlds_to_settle(sim: Simulation) -> Array[StarSystem]:
	var bound := {}
	for ship in sim.ships:
		if ship.role == "colony" and not ship.gone:
			bound[ship.ordered_star] = true
	return sim.stars.filter(func(s: StarSystem) -> bool:
		return (s.id != 0 and s.survey_known and s.world != "none" and not s.outpost_known and s.rival < 0
				and s.rival_claim_known < 0 and not bound.has(s.id)
				and (sim.lost_colonies == null or sim.lost_colonies.known_at(s.id) == null)))


static func _add_ships(items: Array[Item], urgency: Urgency, kind: String, ships: Array[Ship], one: String, many: String) -> void:
	if not ships.is_empty():
		_add(items, urgency, kind, one % ships[0].name if ships.size() == 1 else many % ships.size(), ships)


# What the council and the officers expect.
static func _duties(sim: Simulation, items: Array[Item]) -> void:
	for mandate in sim.government.mandates:
		var due := _mandate_due(sim, mandate)
		if due - sim.now <= MANDATE_DAYS:
			_add(items, Urgency.SOON, "mandate", mandate.describe(sim), [mandate], due)
	if sim.readiness:
		for commitment in sim.readiness.commitments:
			if commitment.state == Readiness.Kept.OPEN and commitment.due - sim.now <= COMMITMENT_DAYS:
				_add(items, Urgency.SOON, "commitment", "You promised: " + commitment.fix.trim_suffix("."),
						[sim.ships[commitment.ship]] if commitment.ship >= 0 else ["readiness"], commitment.due)
	var restless := sim.roster.idle().filter(func(o: Officer) -> bool: return o.restless)
	if not restless.is_empty():
		_add(items, Urgency.SOON, "restless", "%s is restless without a command" % restless[0].name if restless.size() == 1
				else "%d officers are restless without a command" % restless.size(), restless)
	# Once the ship is called home there is nothing more to do until it arrives.
	var overdue := sim.roster.serving().filter(func(o: Officer) -> bool:
		return o.is_overdue(sim.now) and not Roster.is_coming_home(sim, sim.ships[o.ship]))
	if not overdue.is_empty():
		_add(items, Urgency.SOON, "tour", _tour_over(sim, overdue[0]) if overdue.size() == 1
				else "%d commanding officers are past the end of their tours" % overdue.size(), overdue)


# With the reason if the staff would have seen to it but leave it to the Admiral.
static func _tour_over(sim: Simulation, officer: Officer) -> String:
	var why := sim.standing.why_not_relieve(sim, officer) if sim.standing.tours != StandingOrders.Tours.ASK else ""
	return "%s's tour is over: %s" % [officer.name, "the staff leave %s to you, as %s" % [sim.ships[officer.ship].name, why] if why
			else "time for a new commanding officer"]


# When a mandate must be met, or INF if there is nothing left to do for it.
static func _mandate_due(sim: Simulation, mandate: Mandate) -> float:
	if mandate.state != Mandate.State.OPEN or mandate.kind == Mandate.Kind.SAFE_SHIPPING \
			or mandate.progress(sim) >= 1.0:
		return INF
	if mandate.kind == Mandate.Kind.FLEET_REVIEW:
		return mandate.due_day if Mandate.frigates_at_sol(sim) < mandate.goal else INF
	if mandate.kind == Mandate.Kind.RED_LINE:
		return INF if mandate.drawn else mandate.due_day
	return float(mandate.deadline_year * Economy.YEAR) if mandate.deadline_year else INF
