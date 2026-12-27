class_name EpilogueScreen
extends ColorRect
## What the player leaves behind, once the term is over or the office has been abolished.

signal closed
signal play_on_requested
## Back to the council's last review.
signal review_requested

## Parts shown on the left; the rest go on the right.
const LEFT: Array[String] = ["The state", "What made it so", "What you never knew", "After"]
const COLUMN := 470.0

var _room := CouncilRoom.new()
var _emblem := Emblem.new(CouncilScreen.EMBLEM)
var _title := CouncilScreen._label("", "Title")
var _opening := CouncilScreen._label("", "Value")
var _left := VBoxContainer.new()
var _right := VBoxContainer.new()
var _line := RegimeLine.new()
var _play_on := Button.new()
var _close := Button.new()


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	add_child(_room)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 12)
	frame.add_child(rows)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	rows.add_child(top)
	top.add_child(_emblem)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(_title)
	titles.add_child(_opening)
	top.add_child(titles)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 28)
	rows.add_child(columns)
	for column: VBoxContainer in [_left, _right]:
		column.custom_minimum_size.x = COLUMN
		column.add_theme_constant_override("separation", 4)
		columns.add_child(column)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	rows.add_child(buttons)
	var review := Button.new()
	review.name = "LastReview"
	review.text = "The last review"
	review.pressed.connect(func() -> void: review_requested.emit())
	buttons.add_child(review)
	_play_on.text = "Play on"
	_play_on.tooltip_text = "Go on with this game, with no end. The council gives you new mandates."
	_play_on.pressed.connect(func() -> void: play_on_requested.emit())
	buttons.add_child(_play_on)
	_close.text = "Look at the sector"
	_close.theme_type_variation = "Primary"
	_close.pressed.connect(close)
	buttons.add_child(_close)


func open(sim: Simulation) -> void:
	show_epilogue(sim)
	visible = true
	_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func show_epilogue(sim: Simulation) -> void:
	var epilogue := sim.epilogue()
	_room.show_government(sim.government)
	_emblem.show_government(sim.government.regime())
	_title.text = Epilogue.HEADINGS[epilogue.heading].to_upper()
	_opening.text = epilogue.opening
	_play_on.visible = sim.government.ending == ""
	if _line.get_parent():
		_line.get_parent().remove_child(_line)
	for column: Control in [_left, _right]:
		for child in column.get_children():
			column.remove_child(child)
			child.queue_free()
	for part in epilogue.parts:
		var column := _left if part.title in LEFT else _right
		column.add_child(CouncilScreen._heading(part.title.to_upper()))
		for line in part.lines:
			column.add_child(CouncilScreen._label(line, "Value"))
		if part.title == "The state":
			_line.show_points(sim.chronicle.alignments)
			column.add_child(_line)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_line) and _line.get_parent() == null:
		_line.free()
