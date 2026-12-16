class_name ColonyCard
extends RosterCard
## One colony in the list, as last reported.


func show_colony(sim: Simulation, colony: Colony) -> void:
	var known := colony.last_known(sim.now)
	_name.text = colony.name
	_kind.text = Colony.STAGE_NAMES[known.stage].to_lower()
	_status.text = "%s people · yields %.1f a year" % [people(known.population), known.output]
	_age.text = "Last report: %d days old" % roundi(sim.now - known.day)
	var problem := trouble(sim, colony)
	_note.text = supply(sim, colony) + "\n" + guard(sim, colony.star.id) + ("\n" + problem if problem else "")


## What is wrong at a colony, as far as headquarters knows, or "".
static func trouble(sim: Simulation, colony: Colony) -> String:
	var known := colony.last_known(sim.now)
	if known.stage < Colony.Stage.COLONY:
		if known.supplies <= 0.0:
			return "Out of supplies."
		if known.supplies < sim.economy.full_supplies() * 0.25:
			return "Supplies are running low."
	if known.unrest >= 25.0:
		return "Unrest is high."
	if sim.economy.is_overstretched(colony):
		return "Out of reach: costly to hold."
	return ""


## Which freighters serve a colony, and whether they are enough.
static func supply(sim: Simulation, colony: Colony) -> String:
	var ships := sim.freight.freighters_serving(sim, colony.star.id)
	if ships.is_empty():
		return "No freighter assigned"
	var names: Array = ships.map(func(s: Ship) -> String: return s.name)
	var want := sim.freight.freighters_wanted(sim, colony)
	return "Supplied by %s%s" % [", ".join(names), " · needs %d freighters" % want if want > ships.size() else ""]


## Which frigates are protecting a system, as far as headquarters knows. Escorts
## come and go with their convoys, so they don't count.
static func guard(sim: Simulation, star_id: int) -> String:
	var here: Array[String] = []
	var coming: Array[String] = []
	for ship in sim.ships:
		if ship.role != "frigate" or ship.laid_up or ship.ordered_duty:
			continue
		var state := sim.last_known(ship).state
		if ship.ordered_star >= 0 and ship.ordered_star != star_id:
			continue
		if not state.is_jumping() and state.star == star_id:
			here.append(ship.name)
		elif ship.ordered_star == star_id:
			coming.append(ship.name)
	if not here.is_empty():
		return "Guarded by " + ", ".join(here)
	if not coming.is_empty():
		return "%s on the way to guard it" % ", ".join(coming)
	return "No frigate on guard"


static func people(count: float) -> String:
	if count >= 1e6:
		return "%.1f million" % (count / 1e6)
	if count >= 10000.0:
		return "%d,000" % roundi(count / 1000.0)
	return str(roundi(count / 10.0) * 10)
