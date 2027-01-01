class_name TourCard
extends PanelContainer
## The Chief of Staff at the lower left of the map, in place of the hint there, showing a new Admiral the
## first steps and explaining what comes up for the first time. See FirstSteps and FirstTimes.

## The button was pressed: point out what the lesson is about.
signal shown(lesson: FirstSteps.Lesson)
## The steps are done, or the player has read what was explained.
signal finished(lesson: FirstSteps.Lesson)
## The player has had enough of it all.
signal ended

const FACE := 56
const WIDTH := 520.0
const LEAST_WIDTH := 240.0
const EDGE := 10.0
## Kept clear at the right, for the zoom buttons.
const CLEAR_RIGHT := 106.0

var _lesson: FirstSteps.Lesson
var _face := Portrait.new(FACE)
var _heading := Label.new()
var _words := Label.new()
var _action := Button.new()
var _understood := Button.new()
var _leave := Button.new()


func _init() -> void:
	theme_type_variation = "Speech"
	visible = false
	set_anchors_preset(PRESET_BOTTOM_LEFT)
	grow_vertical = GROW_DIRECTION_BEGIN
	offset_left = EDGE
	offset_top = -EDGE
	offset_bottom = -EDGE
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 10)
	add_child(columns)
	_face.size_flags_vertical = SIZE_SHRINK_BEGIN
	columns.add_child(_face)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 4)
	columns.add_child(rows)
	_heading.theme_type_variation = "Note"
	_words.theme_type_variation = "Value"
	for label: Label in [_heading, _words]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rows.add_child(label)
	var foot := HFlowContainer.new()
	foot.add_theme_constant_override("h_separation", 8)
	foot.add_theme_constant_override("v_separation", 4)
	rows.add_child(foot)
	_action.theme_type_variation = "Primary"
	_action.pressed.connect(func() -> void:
		if _lesson.is_last:
			finished.emit(_lesson)
		else:
			shown.emit(_lesson))
	foot.add_child(_action)
	_understood.text = "Understood"
	_understood.pressed.connect(func() -> void: finished.emit(_lesson))
	foot.add_child(_understood)
	_leave.text = "I know the way"
	_leave.tooltip_text = "No more first steps or explanations in this game"
	_leave.pressed.connect(ended.emit)
	foot.add_child(_leave)
	_words.minimum_size_changed.connect(_shrink)
	foot.minimum_size_changed.connect(_shrink)


func show_lesson(sim: Simulation, lesson: FirstSteps.Lesson) -> void:
	_lesson = lesson
	_face.texture = load(Portrait.FOLDER + Portrait.chief_face(sim) + ".jpg")
	var is_step := _lesson.topic < 0
	_heading.text = "%s · %s" % [ChiefOfStaff.name_of(sim), "%d of %d: %s" % [_lesson.part + 1, FirstSteps.PART_NAMES.size(),
			FirstSteps.PART_NAMES[_lesson.part]] if is_step else FirstTimes.NAMES[_lesson.topic]]
	_words.text = _lesson.text
	_action.text = _lesson.action
	_action.visible = _lesson.action != ""
	_understood.visible = not is_step
	_leave.visible = not _lesson.is_last


## Out of sight and out of the mouse's way, but still laid out, so that it is known when there is room again.
func step_aside(aside: bool) -> void:
	modulate.a = 0.0 if aside else 1.0
	mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED if aside else MOUSE_BEHAVIOR_INHERITED
	focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED if aside else FOCUS_BEHAVIOR_INHERITED


## Keeps it inside a map this wide.
func fit(room: float) -> void:
	custom_minimum_size.x = clampf(room - CLEAR_RIGHT - EDGE, LEAST_WIDTH, WIDTH)
	_shrink()


func _shrink() -> void:
	reset_size.call_deferred()
