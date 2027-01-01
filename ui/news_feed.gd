class_name NewsFeed
extends VBoxContainer
## News that comes up over the map for a moment, newest at the bottom. What stopped the clock is outlined,
## and stays until the clock runs again.

## A line was clicked: go to what it is about.
signal picked(entry: Simulation.LogEntry)

const SECONDS := 7.0
const FADE_SECONDS := 0.5
const MOST := 4
const MOST_LETTERS := 150
const WIDTH := 326.0
const LEAST_WIDTH := 200.0
## Room above for the way back to the sector map.
const AT := Vector2(10, 56)

## While the clock stands still, what stopped it stays.
var running := false

## How far down the lines may go. Older ones are hidden while there is no room for them.
var lowest := INF

# The seconds each line has left.
var _left := {}


func _init() -> void:
	position = AT
	custom_minimum_size.x = WIDTH
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4)


## Moves the lines below the strip of mandates, and narrows them to what is free beside the inbox.
func fit(room: float, top := AT.y, bottom := INF) -> void:
	lowest = bottom
	position.y = maxf(AT.y, top)
	custom_minimum_size.x = clampf(room - AT.x * 3.0, LEAST_WIDTH, WIDTH)
	size.x = custom_minimum_size.x


func post(entry: Simulation.LogEntry, text: String, stopped: bool) -> void:
	var line := Button.new()
	line.alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.focus_mode = FOCUS_NONE
	line.text = text if text.length() <= MOST_LETTERS else text.left(MOST_LETTERS).strip_edges() + "…"
	line.tooltip_text = "The clock stopped for this. Click to go to it." if stopped else "Click to go to it"
	line.add_theme_font_size_override("font_size", 13)
	if entry.type == "hos":
		line.add_theme_color_override("font_color", ConsoleTheme.STALE)
	if stopped:
		line.theme_type_variation = "Primary"
	line.set_meta("stopped", stopped)
	line.pressed.connect(func() -> void:
		_drop(line)
		picked.emit(entry))
	add_child(line)
	_left[line] = SECONDS
	while _left.size() > MOST:
		_drop(_left.keys()[0])


func clear() -> void:
	for line: Button in _left.keys():
		_drop(line)


func _make_room() -> void:
	var left := lowest - position.y
	for i in range(get_child_count() - 1, -1, -1):
		var line: Button = get_child(i)
		left -= line.get_combined_minimum_size().y + 4.0
		line.visible = left >= 0.0


func _process(delta: float) -> void:
	_make_room()
	for line: Button in _left.keys():
		if line.get_meta("stopped") and not running:
			continue
		_left[line] -= delta
		line.modulate.a = clampf(_left[line] / FADE_SECONDS, 0.0, 1.0)
		if _left[line] <= 0.0:
			_drop(line)


func _drop(line: Button) -> void:
	_left.erase(line)
	remove_child(line)
	line.queue_free()
