class_name TourCard
extends PanelContainer
## The Chief of Staff at the lower left of the map, in place of the hint there, showing a new Admiral the
## first steps. See FirstSteps.

## The button was pressed: point out what the lesson is about.
signal shown(lesson: FirstSteps.Lesson)
## The tour is over, or the player has had enough of it.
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
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	rows.add_child(foot)
	_action.theme_type_variation = "Primary"
	_action.pressed.connect(func() -> void:
		if _lesson.is_last:
			ended.emit()
		else:
			shown.emit(_lesson))
	foot.add_child(_action)
	_leave.text = "I know the way"
	_leave.tooltip_text = "End the tour"
	_leave.pressed.connect(ended.emit)
	foot.add_child(_leave)
	_words.minimum_size_changed.connect(_shrink)


func show_lesson(sim: Simulation) -> void:
	_lesson = FirstSteps.lesson(sim)
	_face.texture = load(Portrait.FOLDER + Portrait.chief_face(sim) + ".jpg")
	_heading.text = "%s · %d of %d: %s" % [ChiefOfStaff.name_of(sim), _lesson.part + 1,
			FirstSteps.PART_NAMES.size(), FirstSteps.PART_NAMES[_lesson.part]]
	_words.text = _lesson.text
	_action.text = _lesson.action
	_action.visible = _lesson.action != ""
	_leave.visible = not _lesson.is_last


## Keeps it inside a map this wide.
func fit(room: float) -> void:
	custom_minimum_size.x = clampf(room - CLEAR_RIGHT - EDGE, LEAST_WIDTH, WIDTH)
	_shrink()


func _shrink() -> void:
	reset_size.call_deferred()
