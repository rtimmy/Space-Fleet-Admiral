class_name StandingMenu
extends Button
## A button that opens the fleet's standing orders. They belong to the game, and are saved with it.

signal changed

const REPAIRS: Array[Array] = [
	["Ask me", "Each request waits in the inbox."],
	["Grant it", "The ship goes to the nearest yard, and back to its post once repaired."],
]
const TOURS: Array[Array] = [
	["Ask me", "You choose who takes over, and when."],
	["Change at Sol", "Only on ships that are at Sol without orders."],
	["Call it home too", "Frigates and survey ships come to Sol, change officers and go back to what they were doing."],
]

var _sim: Simulation
var _panel := PopupPanel.new()
var _repairs: Array[Button] = []
var _tours: Array[Button] = []
var _posts := CheckBox.new()


func _init() -> void:
	name = "StandingOrders"
	text = "Standing orders"
	tooltip_text = "Routine your staff may see to without asking"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	_panel.add_child(rows)
	add_child(_panel)
	_add_choice(rows, "When a captain asks to come home for repairs", REPAIRS, _repairs, func(to: int) -> void:
		_sim.standing.repairs = to as StandingOrders.Repairs)
	_add_choice(rows, "When an officer's tour is over", TOURS, _tours, func(to: int) -> void:
		_sim.standing.tours = to as StandingOrders.Tours)
	_add_note(rows, "The staff give the ship to whoever has waited longest and suits it at least fairly. You may know of someone better.")
	_posts.name = "EmptiesPosts"
	_posts.text = "Even if that leaves a post without a frigate"
	_posts.tooltip_text = "Otherwise they leave it to you when the ship is the only frigate at its post or on its patrol."
	_posts.toggled.connect(func(on: bool) -> void:
		_sim.standing.empties_posts = on
		changed.emit())
	rows.add_child(_posts)
	_add_note(rows, "Ships on escort, or sent to take a system, are always left to you.")
	pressed.connect(_open)


func show_sim(sim: Simulation) -> void:
	_sim = sim
	_show_choices()


func _show_choices() -> void:
	for i in _repairs.size():
		_repairs[i].set_pressed_no_signal(i == _sim.standing.repairs)
	for i in _tours.size():
		_tours[i].set_pressed_no_signal(i == _sim.standing.tours)
	_posts.set_pressed_no_signal(_sim.standing.empties_posts)
	_posts.disabled = _sim.standing.repairs == StandingOrders.Repairs.ASK and _sim.standing.tours != StandingOrders.Tours.CALL_HOME


func _add_choice(rows: Control, heading: String, choices: Array[Array], buttons: Array[Button], choose: Callable) -> void:
	var label := Label.new()
	label.theme_type_variation = "Value"
	label.text = heading
	rows.add_child(label)
	var row := HBoxContainer.new()
	rows.add_child(row)
	var group := ButtonGroup.new()
	for i in choices.size():
		var button := Button.new()
		button.theme_type_variation = "Tab"
		button.toggle_mode = true
		button.button_group = group
		button.text = choices[i][0]
		button.tooltip_text = choices[i][1]
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.pressed.connect(func() -> void:
			choose.call(i)
			_show_choices()
			changed.emit())
		row.add_child(button)
		buttons.append(button)


static func _add_note(rows: Control, words: String) -> void:
	var note := Label.new()
	note.theme_type_variation = "Note"
	note.text = words
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 380
	rows.add_child(note)


func _open() -> void:
	_panel.reset_size()
	_panel.popup(Rect2i(Vector2i(get_screen_position() + Vector2(0, size.y + 4)), Vector2i.ZERO))
