class_name RosterCard
extends PanelContainer
## A clickable card in the left-hand list.

signal picked

var selected := false:
	set(value):
		selected = value
		_restyle()

var _hovered := false
var _rows := VBoxContainer.new()
var _name := Label.new()
var _kind := Label.new()
var _status := Label.new()
var _age := Label.new()
var _note := Label.new()


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var title := HBoxContainer.new()
	title.add_child(_name)
	title.add_child(_kind)
	_rows.add_theme_constant_override("separation", 2)
	for row: Control in [title, _status, _age, _note]:
		_rows.add_child(row)
	add_child(_rows)
	_name.theme_type_variation = "ShipName"
	_kind.theme_type_variation = "Note"
	_status.theme_type_variation = "Value"
	_age.theme_type_variation = "Age"
	_note.theme_type_variation = "Note"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ignore_mouse(_rows)
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	focus_entered.connect(_set_hovered.bind(true))
	focus_exited.connect(_set_hovered.bind(false))
	_restyle()


func title() -> String:
	return _name.text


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


static func _ignore_mouse(node: Control) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)
