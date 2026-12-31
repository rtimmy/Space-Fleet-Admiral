class_name ColonyCard
extends RosterCard
## One colony in the list, as last reported.

## The player tells the colony what to do about raiders' demands.
signal raid_orders_picked(standing: Demands.Standing)

const OUT_OF_REACH := "Out of reach: costly to hold."

var _raid_orders := OptionButton.new()


func _init() -> void:
	super()
	tooltip_text = "Double-click to find it on the map"
	for its_name in Demands.STANDING_NAMES:
		_raid_orders.add_item("Raiders' demands: " + its_name.to_lower())
	_raid_orders.tooltip_text = ("What the colony does when raiders want something. The order goes by courier. "
			+ "Paying takes effect on the spot; after a refusal they still leave you time to send help.")
	_raid_orders.fit_to_longest_item = false
	_raid_orders.item_selected.connect(func(index: int) -> void: raid_orders_picked.emit(index as Demands.Standing))
	_rows.add_child(_raid_orders)


func show_colony(sim: Simulation, colony: Colony) -> void:
	var known := colony.last_known(sim.now)
	_name.text = colony.name
	_kind.text = Colony.STAGE_NAMES[known.stage].to_lower()
	var line := "%s people · yields %.1f a year" % [Colony.people_text(known.population), known.output]
	if not selected:
		_show_compact(true, line, "%d d" % roundi(sim.now - known.day), trouble(sim, colony))
		return
	_show_compact(false)
	_raid_orders.visible = sim.demands != null
	_raid_orders.select(colony.raid_orders_new)
	_status.text = line
	_age.text = "Last report: %d days old" % roundi(sim.now - known.day)
	var problem := trouble(sim, colony)
	if Fuel.mines(colony):
		_status.text += "\nMines iridium: %.1f waiting for a cargo transport" % known.iridium
	_note.text = supply(sim, colony) + "\n" + guard(sim, colony.star.id) + ("\n" + problem if problem else "")


## What is wrong at a colony, as far as headquarters knows, or "".
static func trouble(sim: Simulation, colony: Colony) -> String:
	var known := colony.last_known(sim.now)
	var blockade := sim.rivals.blockades.known_at(colony.star.id) if sim.rivals else null
	if blockade:
		return "Blockaded by %s: falls on Day %d." % [blockade.rival.name, roundi(blockade.falls)]
	if sim.uprisings and sim.uprisings.known_at(sim, colony.star.id):
		return "In revolt: nothing leaves its port."
	var demand := sim.demands.known_at(sim, colony.star.id) if sim.demands else null
	if demand:
		return ("Raiders are camped here: nothing gets through." if Demands.known_camp(sim, demand)
				else "Raiders come back about Day %d for %s." % [roundi(demand.returns), demand.goods_text()])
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


## Which cargo transports serve a colony, and whether they are enough.
static func supply(sim: Simulation, colony: Colony) -> String:
	var ships := sim.freight.cargo_transports_serving(sim, colony.star.id)
	if ships.is_empty():
		return "No cargo transport assigned"
	var names: Array = ships.map(func(s: Ship) -> String: return s.name)
	var want := sim.freight.cargo_transports_wanted(sim, colony)
	return "Supplied by %s%s" % [", ".join(names), " · needs %d cargo transports" % want if want > ships.size() else ""]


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
	var corvettes := sim.corvettes.known_at(sim, star_id) if sim.corvettes else ([] as Array[Corvettes.Corvette])
	if not corvettes.is_empty():
		var hurt := corvettes.filter(func(c: Corvettes.Corvette) -> bool: return c.known_hull < Corvettes.FULL_HULL * Corvettes.LEAST_HULL).size()
		here.append("%d corvette%s%s" % [corvettes.size(), "" if corvettes.size() == 1 else "s", " (%d too damaged to fight)" % hurt if hurt else ""])
	if not here.is_empty():
		return "Guarded by " + ", ".join(here)
	if sim.corvettes and not sim.corvettes.coming(sim, star_id).is_empty():
		coming.append("Corvettes")
	if not coming.is_empty():
		return "%s on the way to guard it" % ", ".join(coming)
	return "No frigate on guard"
