class_name GroupList
extends VBoxContainer
## The groups tab: every formation of frigates as a card, and a way to put new ones together.
## Players call any of them a group; the cards use the proper names, from section to fleet.

signal ship_picked(ship: Ship)
## Show a ship's own card.
signal orders_requested(ship: Ship)
## Something was ordered or reorganized: redraw.
signal changed

const ABOUT := ("Frigates in a group sail and fight as one: a single order moves them all, and %d or more under "
		+ "a Captain or above fight better.\n\nTo make one, have two or more frigates at Sol with no orders on the way. "
		+ "Elsewhere, choose which ship a frigate joins on its own card.")
const SIZES := ("By size: 2 frigates are a section, %d to %d a squadron. %d squadrons under one lead ship "
		+ "are a full group, and %d full groups a fleet.")

var _about := Label.new()
var _have := Label.new()
var _create := Button.new()
var _picker := GroupPicker.new()
var _list := VBoxContainer.new()
var _sizes := Label.new()
var _cards := {}
var _sim: Simulation


func _init() -> void:
	add_theme_constant_override("separation", 8)
	_about.theme_type_variation = "Value"
	_about.text = ABOUT % Combat.SQUADRON_SIZE
	_have.theme_type_variation = "Note"
	_sizes.theme_type_variation = "Note"
	_sizes.text = SIZES % [Combat.SQUADRON_SIZE, Combat.SQUADRON_MAX, Combat.GROUP_SIZE, Combat.FLEET_SIZE]
	for label: Label in [_about, _have, _sizes]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_create.text = "+ Create group"
	_create.theme_type_variation = "Primary"
	_create.pressed.connect(func() -> void:
		_picker.clear()
		_picker.visible = true
		changed.emit())
	_picker.visible = false
	_picker.cancelled.connect(func() -> void:
		_picker.visible = false
		changed.emit())
	_picker.confirmed.connect(_form)
	_list.add_theme_constant_override("separation", 6)
	for row: Control in [_about, _have, _create, _picker, _list, _sizes]:
		add_child(row)


## Empties the list for a new sector.
func clear() -> void:
	_picker.visible = false
	_picker.clear()
	for card: GroupCard in _cards.values():
		_list.remove_child(card)
		card.queue_free()
	_cards.clear()


## Lead ships of every formation headquarters knows of, and of those still forming or breaking up.
static func heads(sim: Simulation) -> Array[Ship]:
	var result: Array[Ship] = []
	for ship in sim.ships:
		if ship.role == "frigate" and not ship.gone and ship.ordered_leader < 0 and (
				Combat.known_squadron(sim, ship).size() > 1 or not Combat.departing(sim, ship).is_empty()
				or not Combat.incoming(sim, ship).is_empty()):
			result.append(ship)
	return result


## Shows the groups, and returns how many there are.
func show_groups(sim: Simulation, selected_ship: Ship, star: int) -> int:
	_sim = sim
	var leads := heads(sim)
	for head: Ship in _cards.keys():
		if head not in leads:
			_list.remove_child(_cards[head])
			_cards[head].queue_free()
			_cards.erase(head)
	for i in leads.size():
		var head := leads[i]
		if not _cards.has(head):
			var card := GroupCard.new()
			card.picked.connect(ship_picked.emit.bind(head))
			card.ship_picked.connect(ship_picked.emit)
			card.orders_requested.connect(orders_requested.emit)
			card.changed.connect(changed.emit)
			_cards[head] = card
			_list.add_child(card)
		_list.move_child(_cards[head], i)
		_cards[head].show_group(sim, head, selected_ship, star)
	_about.visible = leads.is_empty() and not _picker.visible
	_have.visible = not _picker.visible
	var frigates := sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate" and not s.gone)
	var free := frigates.filter(func(s: Ship) -> bool: return GroupPicker.why_not(sim, s) == "").size()
	_have.text = "You have %d frigate%s, %d free to group now." % [frigates.size(), "" if frigates.size() == 1 else "s", free]
	if frigates.size() < 2:
		_have.text += " Build another at the yard."
	_create.visible = not _picker.visible
	if _picker.visible:
		_picker.show_choices(sim)
	return leads.size()


func card_of(head: Ship) -> GroupCard:
	return _cards.get(head)


# The other ships join the lead ship one by one, as they would from their own cards.
func _form(lead: Ship, others: Array[Ship]) -> void:
	for ship in others:
		_sim.combat.join(_sim, ship, lead)
	_picker.visible = false
	_picker.clear()
	ship_picked.emit(lead)
	var scroll := find_parent("Scroll") as ScrollContainer
	if scroll:
		scroll.scroll_vertical = 0
