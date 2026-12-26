class_name GroupRow
extends HBoxContainer
## A frigate in a group, or one that could join it: its name, a line about it, and small buttons.

## The ship's name was clicked.
signal picked

var _name := Button.new()
var _note := Label.new()
var _buttons := {}


func _init() -> void:
	add_theme_constant_override("separation", 4)
	var text := VBoxContainer.new()
	text.add_theme_constant_override("separation", 0)
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	_name.theme_type_variation = "NameLink"
	_name.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_name.pressed.connect(picked.emit)
	_note.theme_type_variation = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(_name)
	text.add_child(_note)
	add_child(text)


## Adds a small button, shown until show_button() hides it.
func add_button(what: String, on_press: Callable) -> void:
	var button := Button.new()
	button.text = what
	button.add_theme_font_size_override("font_size", 11)
	button.size_flags_vertical = SIZE_SHRINK_CENTER
	button.pressed.connect(on_press)
	_buttons[what] = button
	add_child(button)


func button(what: String) -> Button:
	return _buttons[what]


func show_button(what: String, shown: bool, tip := "", enabled := true) -> void:
	_buttons[what].visible = shown
	_buttons[what].disabled = not enabled
	_buttons[what].tooltip_text = tip


func show_row(ship: Ship, note: String, selected := false, warns := false) -> void:
	_name.text = ship.name + (" · selected" if selected else "")
	_name.tooltip_text = "Select %s" % ship.name
	_note.text = note
	_note.add_theme_color_override("font_color", ConsoleTheme.STALE if warns else ConsoleTheme.DIM)


func note() -> String:
	return _note.text


## A ship that is free to join: its captain, that it is at Sol, and any damage.
static func at_sol(sim: Simulation, ship: Ship) -> String:
	var parts: Array[String] = [commander(sim, ship), sim.stars[0].short_name()]
	parts.append_array(ShipCard.alerts(ship).filter(func(a: String) -> bool: return a != "No commanding officer"))
	return " · ".join(parts)


## For example "Capt. Ito", or "No CO".
static func commander(sim: Simulation, ship: Ship) -> String:
	var captain := sim.roster.captain_of(ship)
	return "%s %s" % [Officer.RANK_SHORT[captain.rank], captain.name] if captain else "No CO"
