class_name ShipCard
extends PanelContainer
## One ship in the fleet list, as last reported.

signal picked

var selected := false:
	set(value):
		selected = value
		_restyle()

var _hovered := false
var _name := Label.new()
var _role := Label.new()
var _status := Label.new()
var _age := Label.new()
var _orders := Label.new()


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var title := HBoxContainer.new()
	title.add_child(_name)
	title.add_child(_role)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	for row: Control in [title, _status, _age, _orders]:
		rows.add_child(row)
	add_child(rows)
	_name.theme_type_variation = "ShipName"
	_role.theme_type_variation = "Note"
	_status.theme_type_variation = "Value"
	_age.theme_type_variation = "Age"
	_orders.theme_type_variation = "Note"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_orders.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ignore_mouse(rows)
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	focus_entered.connect(_set_hovered.bind(true))
	focus_exited.connect(_set_hovered.bind(false))
	_restyle()


func show_ship(sim: Simulation, ship: Ship) -> void:
	_name.text = ship.name
	_role.text = "colony ship" if ship.role == "colony" else ship.role
	modulate.a = 0.55 if ship.gone else 1.0
	_age.visible = not ship.gone
	_orders.visible = not ship.gone and ship.unconfirmed_orders() > 0
	if ship.gone:
		_status.text = "Became the outpost at %s" % sim.stars[ship.arrival_star].full_name()
		return
	var known := sim.last_known(ship)
	_status.text = _describe(sim, known.state)
	_age.text = "Last report: %d days old" % roundi(sim.now - known.time)
	_orders.text = "Orders in transit or unconfirmed: %d" % ship.unconfirmed_orders()


func _gui_input(event: InputEvent) -> void:
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if clicked or event.is_action_pressed("ui_accept"):
		picked.emit()
		accept_event()


func _set_hovered(value: bool) -> void:
	_hovered = value
	_restyle()


func _restyle() -> void:
	theme_type_variation = "CardSelected" if selected else ("CardHover" if _hovered else "Card")


static func _describe(sim: Simulation, state: TrackState) -> String:
	if state.is_jumping():
		return "Jumping %s → %s" % [sim.stars[state.from_star].full_name(), sim.stars[state.to_star].full_name()]
	var place := sim.stars[state.star].full_name()
	if state.kind == Leg.Kind.CROSS:
		return ("Outbound to jump limit, %s" if state.heading == 1.0 else "Inbound to orbit, %s") % place
	return ("Holding at jump limit, %s" if state.f >= 1.0 else "In orbit, %s") % place


static func _ignore_mouse(node: Control) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)
