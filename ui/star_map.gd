class_name StarMap
extends Control
## The sector map: a tilted 2.5D star field drawn in vector lines. It only reads
## the simulation. Ships and raiders appear where headquarters last heard they were.

signal star_picked(star_id: int)

const CLICK_RADIUS := 16.0
const DRAG_THRESHOLD := 5.0
const MIN_ZOOM := 4.0
const MAX_ZOOM := 80.0
const CAMERA_DISTANCE := 80.0

const LANE := Color(0.31, 0.89, 1.0, 0.10)
const GRID := Color(0.35, 0.59, 0.82, 0.13)
const SPOKE := Color(0.35, 0.59, 0.82, 0.07)
const GRID_TEXT := Color(0.43, 0.59, 0.75, 0.5)
const DROP_LINE := Color(0.47, 0.67, 0.86, 0.28)

## Color and size for each spectral class.
const STAR_LOOK := {
	"M": [Color("ff8f66"), 2.2], "K": [Color("ffc27a"), 2.8], "G": [Color("ffe7a3"), 3.3],
	"F": [Color("f6f2d8"), 3.7], "A": [Color("e6f0ff"), 4.2], "D": [Color("bcd6ff"), 1.7],
}

var sim: Simulation:
	set(value):
		sim = value
		queue_redraw()
## Selected star id, or -1.
var selected_star := -1:
	set(value):
		selected_star = value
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

var _yaw := -0.5
var _pitch := 0.95
var _zoom := 14.0
var _pan := Vector2.ZERO
var _dragging := false
var _drag_pans := false
var _drag_distance := 0.0
var _glow: Texture2D


func _ready() -> void:
	clip_contents = true
	_glow = _make_glow()
	resized.connect(_fit)
	_fit()


func zoom_by(factor: float) -> void:
	_zoom = clampf(_zoom * factor, MIN_ZOOM, MAX_ZOOM)
	queue_redraw()


## Screen position of a star, within this control.
func star_position(star: StarSystem) -> Vector2:
	return _point(star.x, star.y, star.z)


func _fit() -> void:
	_zoom = clampf(minf(size.x, size.y * 1.5) / 40.0, MIN_ZOOM, MAX_ZOOM)
	queue_redraw()


# ---------- Input ----------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
				if event.pressed:
					_dragging = true
					_drag_distance = 0.0
					_drag_pans = event.shift_pressed or event.button_index == MOUSE_BUTTON_RIGHT
				elif _dragging:
					_dragging = false
					if _drag_distance < DRAG_THRESHOLD and event.button_index == MOUSE_BUTTON_LEFT:
						star_picked.emit(_star_at(event.position))
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					zoom_by(1.13)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					zoom_by(1.0 / 1.13)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_drag_distance += absf(event.relative.x) + absf(event.relative.y)
		if _drag_pans:
			_pan += event.relative
		else:
			_yaw += event.relative.x * 0.006
			_pitch = clampf(_pitch + event.relative.y * 0.004, 0.0, 1.35)
		queue_redraw()
		accept_event()


func _star_at(point: Vector2) -> int:
	var best := -1
	var best_distance := CLICK_RADIUS
	for star in sim.stars:
		var distance := star_position(star).distance_to(point)
		if distance < best_distance:
			best_distance = distance
			best = star.id
	return best


# ---------- Projection ----------

# Screen x and y, plus a scale that is larger for nearer points.
func _project(p: Vector3) -> Vector3:
	var x := p.x * cos(_yaw) - p.y * sin(_yaw)
	var y := p.x * sin(_yaw) + p.y * cos(_yaw)
	var depth := -y * sin(_pitch) + p.z * cos(_pitch)
	var nearness := CAMERA_DISTANCE / (CAMERA_DISTANCE - depth)
	return Vector3(
			size.x / 2.0 + _pan.x + x * _zoom * nearness,
			size.y / 2.0 + _pan.y - (y * cos(_pitch) + p.z * sin(_pitch)) * _zoom * nearness,
			nearness)


func _flat(p: Vector3) -> Vector2:
	var q := _project(p)
	return Vector2(q.x, q.y)


func _point(x: float, y: float, z: float) -> Vector2:
	return _flat(Vector3(x, y, z))


func _star_place(id: int) -> Vector3:
	var star := sim.stars[id]
	return Vector3(star.x, star.y, star.z)


# Ships inside a system sit beside their star, farther out near the jump limit.
func _ship_place(state: TrackState, slot: int) -> Vector3:
	if state.is_jumping():
		return _star_place(state.from_star).lerp(_star_place(state.to_star), state.progress)
	var angle := slot * 1.57 + 0.6
	var offset := 0.7 + state.f * 1.1
	return _star_place(state.star) + Vector3(cos(angle) * offset, sin(angle) * offset, 0.0)


# ---------- Drawing ----------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), ConsoleTheme.BACKGROUND)
	if sim == null:
		return
	_draw_grid()
	for a in sim.stars:
		for b in sim.lanes[a.id]:
			if b > a.id:
				draw_line(star_position(a), star_position(sim.stars[b]), LANE, 1.0, true)
	for ship in sim.ships:
		_draw_planned_route(ship)
	_draw_order_preview()
	_draw_stars()
	for raider in sim.raiders:
		if raider.is_known():
			_draw_raider(raider)
	for ship in sim.ships:
		if not ship.gone:
			_draw_ship(ship)
	if show_truth:
		_draw_truth()


func _draw_grid() -> void:
	for radius: int in [5, 10, 15, 20]:
		_draw_ring(Vector3.ZERO, radius, GRID, false)
		_text("%d ly" % radius, _point(radius, 0.0, 0.0) + Vector2(4, -3), GRID_TEXT, 10)
	for i in 12:
		var angle := i / 12.0 * TAU
		draw_line(_flat(Vector3.ZERO), _point(cos(angle) * 21.0, sin(angle) * 21.0, 0.0), SPOKE, 1.0, true)


func _draw_planned_route(ship: Ship) -> void:
	if ship.gone or ship.ordered_star < 0:
		return
	var state := sim.last_known(ship).state
	if state.kind == Leg.Kind.STAY and state.star == ship.ordered_star:
		return
	var color := Color(ConsoleTheme.FRIENDLY, 0.75 if ship.id == selected_ship else 0.35)
	var last := _flat(_ship_place(state, ship.id))
	for id in sim.find_route(state.next_star(), ship.ordered_star):
		var next := _flat(_star_place(id))
		draw_dashed_line(last, next, color, 1.2, 5.0, true, true)
		last = next


func _draw_order_preview() -> void:
	var ship := sim.ships[selected_ship]
	if selected_star < 0 or ship.gone:
		return
	var route := sim.find_route(sim.last_known(ship).state.next_star(), selected_star)
	for i in range(1, route.size()):
		draw_line(_flat(_star_place(route[i - 1])), _flat(_star_place(route[i])), Color(1, 1, 1, 0.35), 3.0, true)


# Farthest stars first, so nearer ones are drawn over them.
func _draw_stars() -> void:
	var projected: Array[Vector3] = []
	for star in sim.stars:
		projected.append(_project(_star_place(star.id)))
	var order := range(sim.stars.size())
	order.sort_custom(func(a: int, b: int) -> bool: return projected[a].z < projected[b].z)
	for id: int in order:
		_draw_star(sim.stars[id], Vector2(projected[id].x, projected[id].y), projected[id].z)


func _draw_star(star: StarSystem, at: Vector2, nearness: float) -> void:
	# A drop line to the reference plane shows height; dashed means below it.
	var base := _point(star.x, star.y, 0.0)
	if star.z >= 0.0:
		draw_line(at, base, DROP_LINE, 1.0, true)
	elif at.distance_to(base) > 1.0:
		draw_dashed_line(at, base, Color(DROP_LINE, 0.2), 1.0, 2.5, true, true)
	draw_set_transform(base, 0.0, Vector2(1.0, 0.5))
	draw_arc(Vector2.ZERO, 3.0, 0.0, TAU, 16, Color(DROP_LINE, 0.35), 1.0, true)
	draw_set_transform(Vector2.ZERO)

	var color: Color = STAR_LOOK[star.type][0]
	var radius: float = STAR_LOOK[star.type][1] * nearness * (_zoom / 14.0)
	var glow := Vector2.ONE * radius * 4.0
	draw_texture_rect(_glow, Rect2(at - glow, glow * 2.0), false, color)
	draw_circle(at, maxf(1.2, radius * 0.45), Color.WHITE, true, -1.0, true)

	if star.outpost_known:
		draw_rect(Rect2(at - Vector2(9, 9), Vector2(18, 18)), ConsoleTheme.FRIENDLY, false, 1.2, true)
	if star.survey_known and star.id != 0:
		_circle(at, 12.0, Color(ConsoleTheme.SURVEYED, 0.7), 1.2)
	if star.id == selected_star:
		_circle(at, 16.0, Color.WHITE, 1.5)
	if star.id == 0 or star.id == selected_star or star.claim or star.survey_known or _zoom > 34.0:
		_text(star.short_name(), at + Vector2(10, -8),
				ConsoleTheme.CHROME if star.id == 0 else Color(ConsoleTheme.INK, 0.8), 11)


func _draw_raider(raider: Raider) -> void:
	var star := sim.stars[raider.known_star]
	var age := roundi(sim.now - raider.known_day)
	var fade := maxf(0.35, 1.0 - age / 200.0)
	var reach := sim.raider_reach(raider)
	if reach > 0.0:
		_draw_ring(_star_place(star.id), reach, Color(ConsoleTheme.HOSTILE, 0.35 * fade), true)
	var at := _point(star.x + 0.6, star.y - 0.6, star.z)
	_diamond(at, 8.0, Color(ConsoleTheme.HOSTILE, fade))
	_text("RAIDER · %dd old" % age, at + Vector2(11, 18), Color("ff8080"), 11)


func _draw_ship(ship: Ship) -> void:
	var known := sim.last_known(ship)
	var age := roundi(sim.now - known.time)
	var fade := maxf(0.45, 1.0 - age / 250.0)
	var at := _flat(_ship_place(known.state, ship.id))
	draw_circle(at, 8.0, Color(ConsoleTheme.FRIENDLY, 0.12 * fade), true, -1.0, true)
	_circle(at, 8.0, Color(ConsoleTheme.FRIENDLY, fade), 2.2 if ship.id == selected_ship else 1.4)
	var letter := ship.role[0].to_upper()
	var width := ConsoleTheme.MONO.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	_text(letter, at + Vector2(-width / 2.0, 4), Color(ConsoleTheme.FRIENDLY, fade), 10)
	_text(ship.name + (" · %dd old" % age if age else ""), at + Vector2(11, 12), Color("9feeff"), 11)


func _draw_truth() -> void:
	var color := Color(1, 1, 1, 0.67)
	for ship in sim.ships:
		if ship.alive:
			var at := _flat(_ship_place(ship.track.state_at(sim.now), ship.id))
			_circle(at, 5.0, color, 1.0)
			_text(ship.name + " (true)", at + Vector2(8, -6), color, 10)
	for raider in sim.raiders:
		_diamond(_flat(_ship_place(raider.track.state_at(sim.now), 5)), 5.0, color)


func _draw_ring(center: Vector3, radius: float, color: Color, dashed: bool) -> void:
	var points := PackedVector2Array()
	for i in 145:
		var angle := i / 144.0 * TAU
		points.append(_flat(center + Vector3(cos(angle) * radius, sin(angle) * radius, 0.0)))
	if dashed:
		for i in range(0, 144, 2):
			draw_line(points[i], points[i + 1], color, 1.0, true)
	else:
		draw_polyline(points, color, 1.0, true)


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
	draw_string(ConsoleTheme.MONO, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


# A soft white disc, tinted to each star's color when drawn.
static func _make_glow() -> Texture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 128
	texture.height = 128
	return texture
