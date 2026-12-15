class_name ColonyCard
extends RosterCard
## One colony in the list, as last reported.


func show_colony(sim: Simulation, colony: Colony) -> void:
	var known := colony.last_known(sim.now)
	_name.text = colony.name
	_kind.text = Colony.STAGE_NAMES[known.stage].to_lower()
	_status.text = "%s people · yields %.1f a year" % [people(known.population), known.output]
	_age.text = "Last report: %d days old" % roundi(sim.now - known.day)
	_note.text = trouble(sim, colony)
	_note.visible = _note.text != ""


## What is wrong at a colony, as far as headquarters knows, or "".
static func trouble(sim: Simulation, colony: Colony) -> String:
	var known := colony.last_known(sim.now)
	if known.stage < Colony.Stage.COLONY:
		if known.supplies <= 0.0:
			return "Out of supplies. Needs a freighter."
		if known.supplies < sim.economy.full_supplies() * 0.25:
			return "Supplies are running low."
	if known.unrest >= 25.0:
		return "Unrest is high."
	if sim.economy.is_overstretched(colony):
		return "Out of reach: costly to hold."
	return ""


static func people(count: float) -> String:
	if count >= 1e6:
		return "%.1f million" % (count / 1e6)
	if count >= 10000.0:
		return "%d,000" % roundi(count / 1000.0)
	return str(roundi(count / 10.0) * 10)
