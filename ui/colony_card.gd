class_name ColonyCard
extends RosterCard
## One colony in the list, as last reported.

const OUT_OF_REACH := "Out of reach: costly to hold."


func _init() -> void:
	super()
	tooltip_text = "Double-click to find it on the map"


func show_colony(sim: Simulation, colony: Colony) -> void:
	var known := colony.last_known(sim.now)
	_name.text = colony.name
	_kind.text = Colony.STAGE_NAMES[known.stage].to_lower()
	var line := "%s people · yields %.1f a year" % [Colony.people_text(known.population), known.output]
	if not selected:
		_show_compact(true, line, "%d d" % roundi(sim.now - known.day), trouble(sim, colony))
		return
	_show_compact(false)
	_status.text = line
	_age.text = "Last report: %d days old" % roundi(sim.now - known.day)
	var problem := trouble(sim, colony)
	if colony.body.iridium:
		_status.text += "\nMines iridium: %.1f waiting for a freighter" % known.iridium
	_note.text = supply(sim, colony) + "\n" + guard(sim, colony.star.id) + ("\n" + problem if problem else "")


## What is wrong at a colony, as far as headquarters knows, or "".
static func trouble(sim: Simulation, colony: Colony) -> String:
	var known := colony.last_known(sim.now)
	var blockade := sim.rivals.blockades.known_at(colony.star.id) if sim.rivals else null
	if blockade:
		return "Blockaded by %s: falls on Day %d." % [blockade.rival.name, roundi(blockade.falls)]
	if sim.uprisings and sim.uprisings.known_at(sim, colony.star.id):
		return "In revolt: nothing leaves its port."
	if known.stage < Colony.Stage.COLONY:
		if known.supplies <= 0.0:
			return "Out of supplies."
		if known.supplies < sim.economy.full_supplies() * 0.25:
			return "Supplies are running low."
	if known.slowdown:
		return "Shipping half of what it should."
	if known.unrest >= 25.0:
		return "Unrest is high."
	if sim.economy.is_overstretched(colony):
		return OUT_OF_REACH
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
