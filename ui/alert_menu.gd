class_name AlertMenu
extends Button
## A button that opens the choice of what stops the clock.

var _levels: AlertLevels
var _panel := PopupPanel.new()
# For each kind, a button for each level.
var _choices: Array[Array] = []
var _every_report := CheckBox.new()


func _init(levels: AlertLevels) -> void:
	_levels = levels
	name = "Alerts"
	text = "Alerts"
	tooltip_text = "Which news stops the clock, and which is only shown or logged. Kept between sessions."
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	_panel.add_child(rows)
	add_child(_panel)
	var note := Label.new()
	note.theme_type_variation = "Note"
	note.text = "Notify shows the news over the map while the clock runs on."
	rows.add_child(note)
	var grid := GridContainer.new()
	grid.columns = 1 + AlertLevels.LEVEL_NAMES.size()
	grid.add_theme_constant_override("h_separation", 6)
	rows.add_child(grid)
	for kind in AlertLevels.KINDS.size():
		var label := Label.new()
		label.theme_type_variation = "Value"
		label.text = AlertLevels.KINDS[kind][0]
		label.tooltip_text = AlertLevels.KINDS[kind][1]
		label.mouse_filter = MOUSE_FILTER_STOP
		label.size_flags_horizontal = SIZE_EXPAND_FILL
		grid.add_child(label)
		var group := ButtonGroup.new()
		var buttons: Array[Button] = []
		for level in AlertLevels.LEVEL_NAMES.size():
			var button := Button.new()
			button.theme_type_variation = "Tab"
			button.toggle_mode = true
			button.button_group = group
			button.text = AlertLevels.LEVEL_NAMES[level]
			button.custom_minimum_size.x = 70
			button.pressed.connect(_levels.set_level.bind(kind, level))
			grid.add_child(button)
			buttons.append(button)
		_choices.append(buttons)
	_every_report.name = "EveryReport"
	_every_report.text = "Every readiness report waits for me"
	_every_report.tooltip_text = ("Otherwise the staff file a quarterly report with nothing new in it as they drafted it, "
			+ "so you can't change a rating. The annual report always waits.")
	_every_report.toggled.connect(_levels.set_every_report)
	rows.add_child(_every_report)
	var foot := HBoxContainer.new()
	rows.add_child(foot)
	var defaults := Button.new()
	defaults.name = "Defaults"
	defaults.text = "Back to the defaults"
	defaults.pressed.connect(_levels.reset)
	foot.add_child(defaults)
	var everything := Button.new()
	everything.name = "Everything"
	everything.text = "Stop for everything"
	everything.pressed.connect(_levels.set_all.bind(AlertLevels.Level.STOP))
	foot.add_child(everything)
	_levels.changed.connect(_show_levels)
	_panel.popup_hide.connect(_levels.save_choices)
	pressed.connect(_open)
	_show_levels()


func _open() -> void:
	_panel.reset_size()
	var at := get_screen_position() + Vector2(0, size.y + 4)
	_panel.popup(Rect2i(Vector2i(at), Vector2i.ZERO))


func _show_levels() -> void:
	_every_report.set_pressed_no_signal(_levels.every_report)
	for kind in _choices.size():
		for level in _choices[kind].size():
			_choices[kind][level].set_pressed_no_signal(level == _levels.level(kind))
