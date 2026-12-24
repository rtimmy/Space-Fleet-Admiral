class_name ColonyList
extends GroupedList
## The colonies, as last reported.

enum Group { TROUBLE, STAGE, NONE }
enum Sort { NEAREST, PEOPLE, UNREST, YIELD, LOYALTY }


func _init() -> void:
	super("colonies", ["By condition", "By stage", "No groups"],
			["Nearest Sol", "Most people", "Most unrest", "Highest yield", "Least loyal"])


## Shows the colonies headquarters knows of, and returns how many there are.
func show_colonies(sim: Simulation, selected_star: int, make: Callable) -> int:
	var entries: Array[Entry] = []
	for colony in sim.economy.colonies:
		if not colony.is_known(sim.now):
			continue
		if not _cards.has(colony):
			_add_card(colony, make.call(colony))
		var card: ColonyCard = _cards[colony]
		card.selected = colony.star.id == selected_star
		card.show_colony(sim, colony)
		entries.append(_entry(colony, card, _group_of(sim, colony), _order_of(sim, colony)))
	_arrange(entries)
	return entries.size()


func _group_of(sim: Simulation, colony: Colony) -> Array:
	match _group.selected:
		Group.TROUBLE:
			return [0, "In trouble"] if ColonyCard.trouble(sim, colony) else [1, "Doing well"]
		Group.STAGE:
			var stage := colony.last_known(sim.now).stage
			return [-stage, Colony.STAGE_NAMES[stage] + "s"]
	return [0, ""]


func _order_of(sim: Simulation, colony: Colony) -> Array:
	var known := colony.last_known(sim.now)
	var near := distance(sim, colony.star.id) + [colony.star.id]
	match _sort.selected:
		Sort.PEOPLE:
			return [-known.population] + near
		Sort.UNREST:
			return [-known.unrest] + near
		Sort.YIELD:
			return [-known.output] + near
		Sort.LOYALTY:
			return [known.loyalty] + near
	return near
