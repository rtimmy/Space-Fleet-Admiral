class_name ShipList
extends GroupedList
## The fleet, as last reported. Only the selected ship's card shows its orders.

## Open the list of ships lost.
signal memorial_requested

enum Group { STATUS, LOCATION, ROLE, FORMATION, NONE }
enum Sort { NEAREST, DAMAGED, OLDEST_REPORT, NAME }
## What a ship is doing, those that want the Admiral's attention first.
enum Status { ASKING, IDLE, UNDER_WAY, MISSION, ON_STATION, REPAIR, LAID_UP }

const STATUS_NAMES: Array[String] = [
	"Asking for repairs", "Waiting for orders", "Under way", "On a mission", "On station", "In for repairs", "Laid up",
]
const ROLES: Array[String] = ["frigate", "survey", "cargo", "colony", "envoy", "transport", "tanker"]
const ROLE_TITLES: Array[String] = ["Frigates", "Survey ships", "Cargo transports", "Colony ships", "Envoy ships", "Troop transports", "Tankers"]

var _memorial := Button.new()


func _init() -> void:
	super("ships", ["By status", "By location", "By class", "By formation", "No groups"],
			["Nearest Sol", "Most damaged", "Oldest report", "By name"])
	_memorial.text = "Fleet memorial"
	_memorial.tooltip_text = "Ships lost in service, with their records and streamers"
	_memorial.pressed.connect(memorial_requested.emit)
	_memorial.visible = false
	add_child(_memorial)


## Shows the fleet. make builds the card for a ship that has none yet.
func show_ships(sim: Simulation, selected_ship: int, make: Callable) -> void:
	var entries: Array[Entry] = []
	for ship in sim.ships:
		if ship.gone:
			continue
		if not _cards.has(ship):
			_add_card(ship, make.call(ship))
		var card: ShipCard = _cards[ship]
		card.selected = ship.id == selected_ship
		card.show_ship(sim, ship)
		entries.append(_entry(ship, card, _group_of(sim, ship), _order_of(sim, ship)))
	_arrange(entries)
	_memorial.visible = sim.records != null and not sim.records.lost(sim).is_empty()


func _group_of(sim: Simulation, ship: Ship) -> Array:
	match _group.selected:
		Group.STATUS:
			var doing := status(sim, ship)
			return [doing, STATUS_NAMES[doing]]
		Group.LOCATION:
			var state := sim.last_known(ship).state
			if state.is_jumping():
				return [Simulation.UNREACHABLE + 1, "Between systems"]
			return [sim.hops[state.star], sim.stars[state.star].short_name()]
		Group.ROLE:
			var role := ROLES.find(ship.role)
			return [role, ROLE_TITLES[role]]
		Group.FORMATION:
			var head := head_of(sim, ship)
			var members := Combat.known_squadron(sim, head) if head.role == "frigate" else ([] as Array[Ship])
			if members.size() == 1 and not Convoys.known(sim, head).is_empty():
				return [0, "With " + head.name]
			if members.size() < 2:
				return [1, "Sailing alone"]
			var whole := Combat.organize(sim, members, members[0]).whole()
			return [0, whole.name() if whole.is_formal() else "With " + members[0].name]
	return [0, ""]


func _order_of(sim: Simulation, ship: Ship) -> Array:
	var near := distance(sim, sim.last_known(ship).state.next_star()) + [ship.id]
	match _sort.selected:
		Sort.DAMAGED:
			return [ship.known_hull - int(ship.known_drive_hit) - int(ship.known_pdc_hit)] + near
		Sort.OLDEST_REPORT:
			return [sim.now if ship.laid_up else sim.last_known(ship).time] + near
		Sort.NAME:
			return [ship.name, ship.id]
	return near


## The ship whose orders a ship follows, as far as headquarters knows: its own, unless it sails with another.
static func head_of(sim: Simulation, ship: Ship) -> Ship:
	var covered_by := Convoys.known_lead(sim, ship)
	return covered_by if covered_by else sim.ships[ship.ordered_leader] if ship.ordered_leader >= 0 else ship


## What a ship is doing, as far as headquarters knows.
static func status(sim: Simulation, ship: Ship) -> Status:
	if ship.laid_up:
		return Status.LAID_UP
	if ship.request_known:
		return Status.ASKING
	if ship.damage_known or ship.known_needs_repair() and Roster.is_at_sol(sim, ship):
		return Status.REPAIR
	var head := head_of(sim, ship)
	if mission(sim, head) != "":
		return Status.MISSION
	var state := sim.last_known(ship).state
	if state.kind != Leg.Kind.STAY or head.ordered_star >= 0 and state.star != head.ordered_star:
		return Status.UNDER_WAY
	if ship.role == "survey" and state.star != 0 and not sim.stars[state.star].survey_known:
		return Status.MISSION
	return Status.ON_STATION if ship.role == "frigate" and state.star != 0 else Status.IDLE


## The standing work a ship has been given, or "".
static func mission(sim: Simulation, ship: Ship) -> String:
	if sim.diplomacy and sim.diplomacy.carrier(sim) == ship:
		return "Carrying the envoy"
	if ship.depot_run >= 0:
		return "Building a depot at " + sim.stars[ship.depot_run].short_name()
	if ship.corvette_run >= 0:
		return "Moving corvettes, " + sim.stars[ship.corvette_run].short_name()
	if ship.fuel_run >= 0:
		return "Taking fuel to " + sim.stars[ship.fuel_run].short_name()
	if ship.hauls:
		return "Filling depots"
	if ship.ordered_duty:
		return "Escorting" if ship.role == "frigate" else "On its route"
	if ship.ordered_exploring:
		return "Exploring"
	if ship.ordered_hunting:
		return "Hunting"
	if ship.ordered_retaking >= 0:
		if ship.role == "transport":
			return "Landing at " + sim.stars[ship.ordered_retaking].short_name()
		if sim.landings.at(ship.ordered_retaking) or OpenWar.is_home(sim, ship.ordered_retaking):
			return "Attacking " + sim.stars[ship.ordered_retaking].short_name()
		return "Retaking " + sim.stars[ship.ordered_retaking].short_name()
	if ship.ordered_investigation >= 0:
		var state := sim.last_known(ship).state
		# Until it is there it is under way like any other.
		return "Investigating" if state.kind == Leg.Kind.STAY and state.star == ship.ordered_investigation else ""
	if ship.ordered_join:
		return "Joining " + sim.ships[ship.ordered_join.join].name
	return "" if ship.ordered_patrol.is_empty() else "Patrolling"
