class_name RegimeLine
extends Control
## Where the state stood after each review, across the five regimes: Force below, Diplomacy above.
## Shown only once the game has ended, as the alignment is hidden until then.

const NAMES_WIDTH := 120.0
const YEARS_HEIGHT := 18.0
const EDGE := 8.0
const DOT := 4.0

var _points: Array = []


func _init() -> void:
	custom_minimum_size = Vector2(400, 170)


## Points are [day, alignment], oldest first.
func show_points(points: Array) -> void:
	_points = points
	queue_redraw()


func _place(point: Array) -> Vector2:
	var first: float = _points[0][0]
	var span := maxf(Economy.YEAR, _points[-1][0] - first)
	return Vector2(lerpf(NAMES_WIDTH + EDGE, size.x - EDGE, (point[0] - first) / span), _height(point[1]))


func _height(alignment: float) -> float:
	return remap(alignment, 100.0, -100.0, EDGE, size.y - YEARS_HEIGHT - EDGE)


func _nearest(x: float) -> int:
	var best := 0
	for i in _points.size():
		if absf(_place(_points[i]).x - x) < absf(_place(_points[best]).x - x):
			best = i
	return best


static func _year_text(day: float) -> String:
	return "Start" if day == 0.0 else "After Year %d" % roundi(day / Economy.YEAR)


static func _regime_of(alignment: float) -> int:
	for i in range(Government.REGIME_FLOORS.size() - 1, 0, -1):
		if alignment >= Government.REGIME_FLOORS[i]:
			return i
	return 0


func _get_tooltip(at: Vector2) -> String:
	if _points.is_empty():
		return ""
	var point: Array = _points[_nearest(at.x)]
	return "%s: %s, %+d (from −100, Force, to +100, Diplomacy)" % [_year_text(point[0]),
			Government.REGIME_NAMES[_regime_of(point[1])], roundi(point[1])]


func _draw() -> void:
	var font := get_theme_default_font()
	var small := 12
	for i in Government.REGIME_FLOORS.size():
		var floor_y := _height(Government.REGIME_FLOORS[i])
		var top_y := _height(Government.REGIME_FLOORS[i + 1] if i + 1 < Government.REGIME_FLOORS.size() else 100.0)
		if i > 0:
			draw_line(Vector2(NAMES_WIDTH, floor_y), Vector2(size.x, floor_y), ConsoleTheme.LINE, 1.0)
		draw_string(font, Vector2(0.0, (floor_y + top_y) / 2.0 + 4.0), Government.REGIME_NAMES[i], HORIZONTAL_ALIGNMENT_LEFT,
				NAMES_WIDTH, small, ConsoleTheme.DIM)
	if _points.is_empty():
		return
	var line := PackedVector2Array()
	for point: Array in _points:
		line.append(_place(point))
	if line.size() > 1:
		draw_polyline(line, ConsoleTheme.FRIENDLY, 2.0, true)
	for at: Vector2 in [line[0], line[-1]]:
		draw_circle(at, DOT, ConsoleTheme.FRIENDLY)
	var base := size.y - 4.0
	draw_string(font, Vector2(NAMES_WIDTH, base), _year_text(_points[0][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, small, ConsoleTheme.DIM)
	if line.size() > 1:
		draw_string(font, Vector2(NAMES_WIDTH, base), _year_text(_points[-1][0]), HORIZONTAL_ALIGNMENT_RIGHT, size.x - NAMES_WIDTH,
				small, ConsoleTheme.DIM)
