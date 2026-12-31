class_name MapView
extends Control
## Shared by the map screens: a tilted camera that rotates, pans and zooms, plus
## the console's drawing helpers. Maps override the functions marked "Override".

const DRAG_THRESHOLD := 5.0
const WHEEL_STEP := 1.18
## A ring closes in on a ship this many times, from this far out, to show where it is.
const FLASHES := 3
const FLASH_SECONDS := 0.6
const FLASH_RADIUS := 46.0
## How far a label may be moved from its place to keep it from being cut off, in pixels.
const MOST_NUDGE := 40.0

const SHIP_LETTERS := {"survey": "S", "frigate": "F", "cargo": "T", "colony": "C", "envoy": "E", "transport": "M", "tanker": "K"}

var sim: Simulation:
	set(value):
		sim = value
		queue_redraw()
var selected_ship := 0:
	set(value):
		selected_ship = value
		queue_redraw()
## Debug view: also show where everything really is.
var show_truth := false:
	set(value):
		show_truth = value
		queue_redraw()

## Used while one map opens into another: shrinks the map and moves its center.
var zoom_scale := 1.0
var center_shift := Vector2.ZERO

var _min_zoom := 1.0
var _max_zoom := 100.0
## How far the camera is from the center, in map units. Sets the perspective.
var _camera_distance := 80.0
var _yaw := -0.5
var _pitch := 0.95
## How flat the view may be turned: 0 looks straight down.
var _min_pitch := 0.0
## Pixels per map unit.
var _zoom := 1.0
var _pan := Vector2.ZERO
# The zoom and pan that last showed the whole map.
var _whole_zoom := 0.0
var _whole_pan := Vector2.ZERO
var _dragging := false
## Set while a screen that changes the interface's scale covers the map, so that the view comes back
## as it was.
var held := false
var _drag_pans := false
var _drag_distance := 0.0
# Where the right button went down, or INF once the mouse has moved off or it has come up.
var _right_from := Vector2.INF
# The ship or star being pointed out, or -1, and how far its ring has closed in, from 0 to 1.
var _flashed_ship := -1
var _flashed_star := -1
var _flash := 0.0
var _flash_tween: Tween
# Screen areas already holding text in the current drawing.
var _label_areas: Array[Rect2] = []


func _ready() -> void:
	clip_contents = true
	resized.connect(_keep_view)
	_fit()


## Zooms while keeping the given point still. Uses the middle if none is given.
func zoom_by(factor: float, anchor := size / 2.0) -> void:
	var before := _zoom
	_zoom = clampf(_zoom * factor, _min_zoom, _max_zoom)
	var offset := anchor - size / 2.0
	_pan = offset + (_pan - offset) * (_zoom / before)
	queue_redraw()


## Draws the eye to a ship or a star for a moment.
func point_out(target: Object) -> void:
	if _flash_tween:
		_flash_tween.kill()
	_flashed_ship = target.id if target is Ship else -1
	_flashed_star = target.id if target is StarSystem else -1
	_flash_tween = create_tween().set_loops(FLASHES)
	_flash_tween.tween_method(func(amount: float) -> void:
		_flash = amount
		queue_redraw(), 0.0, 1.0, FLASH_SECONDS)
	_flash_tween.finished.connect(func() -> void:
		_flashed_ship = -1
		_flashed_star = -1
		queue_redraw())


## How the map is turned, zoomed and moved, for a saved game.
func camera() -> Array:
	return [_yaw, _pitch, _zoom, _pan]


## Goes back to what camera() gave, if it makes sense: it comes from a file.
func set_camera(to: Variant) -> void:
	if not (to is Array and to.size() == 4 and to[0] is float and to[1] is float and to[2] is float and to[3] is Vector2):
		return
	if not (is_finite(to[0]) and is_finite(to[1]) and is_finite(to[2]) and to[3].is_finite()):
		return
	_yaw = to[0]
	_pitch = clampf(to[1], 0.0, 1.35)
	_zoom = clampf(to[2], _min_zoom, _max_zoom)
	_pan = to[3].limit_length(size.length() * maxf(1.0, _zoom / _min_zoom))
	queue_redraw()


func _fit() -> void:
	_zoom = clampf(_fitted_zoom(), _min_zoom, _max_zoom)
	_remember_whole()
	queue_redraw()


func _remember_whole() -> void:
	_whole_zoom = _zoom
	_whole_pan = _pan


# The map changes size when a side panel does. It goes on showing the whole map if it was, and
# otherwise keeps the same place in the middle at the same zoom.
func _keep_view() -> void:
	if held:
		return
	if _shows_whole():
		_fit()
		return
	var zoom := _zoom
	# This also sets how far the system map may zoom.
	_fitted_zoom()
	_zoom = clampf(zoom, _min_zoom, _max_zoom)
	queue_redraw()


func _shows_whole() -> bool:
	return is_equal_approx(_zoom, _whole_zoom) and _pan.is_equal_approx(_whole_pan)


# ---------- Override ----------

# The zoom that shows the whole map.
func _fitted_zoom() -> float:
	return 1.0


func _clicked(_point: Vector2) -> void:
	pass


func _double_clicked(_point: Vector2) -> void:
	pass


func _right_clicked(_point: Vector2) -> void:
	pass


func _wheel_turned(factor: float, point: Vector2) -> void:
	zoom_by(factor, point)


# ---------- Input ----------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				_mouse_button(event)
			MOUSE_BUTTON_RIGHT:
				_right_button(event)
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					_wheel_turned(WHEEL_STEP, event.position)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					_wheel_turned(1.0 / WHEEL_STEP, event.position)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_drag_distance += absf(event.relative.x) + absf(event.relative.y)
		if _drag_pans:
			_pan += event.relative
		else:
			_yaw += event.relative.x * 0.006
			_pitch = clampf(_pitch + event.relative.y * 0.004, _min_pitch, 1.35)
		queue_redraw()
		accept_event()


func _mouse_button(event: InputEventMouseButton) -> void:
	if event.pressed and event.double_click:
		_dragging = false
		_double_clicked(event.position)
	elif event.pressed:
		_dragging = true
		_drag_distance = 0.0
		_drag_pans = event.shift_pressed
	elif _dragging:
		_dragging = false
		if _drag_distance < DRAG_THRESHOLD:
			_clicked(event.position)


# It gives orders, so it counts only if the mouse stays where it was, and not in the middle of a drag.
func _right_button(event: InputEventMouseButton) -> void:
	if event.pressed:
		_right_from = Vector2.INF if _dragging else event.position
		return
	if not _dragging and _right_from.is_finite() and _right_from.distance_to(event.position) < DRAG_THRESHOLD:
		_right_clicked(event.position)
	_right_from = Vector2.INF


# ---------- Projection ----------

# A point turned to face the camera: x is right, y is up and z is toward the viewer.
func _to_camera(p: Vector3) -> Vector3:
	var x := p.x * cos(_yaw) - p.y * sin(_yaw)
	var y := p.x * sin(_yaw) + p.y * cos(_yaw)
	return Vector3(x, y * cos(_pitch) + p.z * sin(_pitch), -y * sin(_pitch) + p.z * cos(_pitch))


# Screen x and y, plus a scale that is larger for nearer points.
func _project(p: Vector3) -> Vector3:
	var view := _to_camera(p)
	var nearness := _camera_distance / (_camera_distance - view.z)
	var pixels := _zoom * zoom_scale * nearness
	return Vector3(
			size.x / 2.0 + _pan.x + center_shift.x + view.x * pixels,
			size.y / 2.0 + _pan.y + center_shift.y - view.y * pixels,
			nearness)


func _flat(p: Vector3) -> Vector2:
	var q := _project(p)
	return Vector2(q.x, q.y)


func _point(x: float, y: float, z: float) -> Vector2:
	return _flat(Vector3(x, y, z))


# ---------- Drawing helpers ----------

func _ring_points(center: Vector3, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 145:
		var angle := i / 144.0 * TAU
		points.append(_flat(center + Vector3(cos(angle) * radius, sin(angle) * radius, 0.0)))
	return points


func _draw_ring(center: Vector3, radius: float, color: Color, dashed: bool, width := 1.0) -> void:
	var points := _ring_points(center, radius)
	if dashed:
		for i in range(0, 144, 2):
			draw_line(points[i], points[i + 1], color, width, true)
	else:
		draw_polyline(points, color, width, true)


func _draw_ship_marker(ship: Ship, at: Vector2, fade: float) -> void:
	draw_circle(at, 8.0, Color(ConsoleTheme.FRIENDLY, 0.12 * fade), true, -1.0, true)
	_circle(at, 8.0, Color(ConsoleTheme.FRIENDLY, fade), 2.2 if ship.id == selected_ship else 1.4)
	if ship.id == _flashed_ship:
		_draw_flash(at, 10.0)
	var letter: String = SHIP_LETTERS[ship.role]
	_text(letter, at + Vector2(-_text_width(letter, 10) / 2.0, 4), Color(ConsoleTheme.FRIENDLY, fade), 10)


func _draw_flash(at: Vector2, radius: float) -> void:
	_circle(at, lerpf(FLASH_RADIUS, radius, ease(_flash, 0.5)), Color(ConsoleTheme.FRIENDLY, 0.3 + 0.7 * _flash), 2.5)


func _draw_star_glow(type: String, at: Vector2, radius: float, strength := 1.0) -> void:
	var glow := Vector2.ONE * radius * 4.0
	draw_texture_rect(ConsoleTheme.glow(), Rect2(at - glow, glow * 2.0), false,
			Color(ConsoleTheme.STAR_COLORS[type], strength))
	draw_circle(at, maxf(1.2, radius * 0.45), Color(1, 1, 1, strength), true, -1.0, true)


func _circle(at: Vector2, radius: float, color: Color, width: float) -> void:
	draw_arc(at, radius, 0.0, TAU, 40, color, width, true)


func _diamond(at: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array([
		at + Vector2(0, -radius), at + Vector2(radius, 0), at + Vector2(0, radius), at + Vector2(-radius, 0),
	])
	draw_colored_polygon(points, Color(color, color.a * 0.13))
	points.append(points[0])
	draw_polyline(points, color, 1.5, true)


func _text(text: String, at: Vector2, color: Color, font_size: int) -> void:
	draw_string(ConsoleTheme.mono, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size + ConsoleTheme.map_extra, color)


# Names the thing at a point on screen, with the text starting at an offset from it. Moves the
# text down if it would cover an earlier label. Clear _label_areas before each drawing.
func _label(text: String, thing: Vector2, offset: Vector2, color: Color, font_size: int) -> void:
	var height := font_size + ConsoleTheme.map_extra
	var area := _free_area(thing, Rect2(thing + offset - Vector2(0, height),
			Vector2(_text_width(text, font_size), height + 3)))
	if not area.intersects(Rect2(Vector2.ZERO, size)):
		return
	_label_areas.append(area)
	_text(text, area.position + Vector2(0, height), color, font_size)


# Where there is room for something belonging to a point on screen. While the point is in view, the
# area is moved a little to keep it from being cut off at the sides; otherwise it scrolls off too.
func _free_area(thing: Vector2, area: Rect2) -> Rect2:
	if Rect2(Vector2.ZERO, size).has_point(thing):
		var whole := clampf(area.position.x, 4.0, maxf(4.0, size.x - area.size.x - 4.0))
		area.position.x = move_toward(area.position.x, whole, MOST_NUDGE)
	for attempt in 8:
		var blocked := _label_areas.filter(func(other: Rect2) -> bool: return other.intersects(area))
		if blocked.is_empty():
			break
		area.position.y = blocked.map(func(other: Rect2) -> float: return other.end.y).max() + 0.5
	return area


# How a band of raiders is named on the maps, as headquarters last heard of it.
func _raider_text(raider: Raider) -> String:
	var count := "RAIDER" if raider.known_count <= 1 else "%d RAIDERS" % raider.known_count
	return "%s%s · %dd old" % [count, " · DAMAGED" if raider.known_damaged else "", roundi(sim.now - raider.known_day)]


func _text_width(text: String, font_size: int) -> float:
	return ConsoleTheme.mono.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size + ConsoleTheme.map_extra).x
