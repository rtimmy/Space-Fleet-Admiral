class_name SystemMap
extends MapView
## One star system: planets and belts on their orbits, the jump limit, and ships
## crossing between the two. Shows only what headquarters has been told.
##
## Map units: 1 is the outermost orbit. Orbits are spaced on a log scale, because
## real distances would squash the inner planets into the star.

signal body_picked(body: SystemBody)
## The player zoomed out past the edge of the system.
signal left

const CLICK_RADIUS := 12.0
const GATE_RADIUS := 1.13
const INNER_RADIUS := 0.14
## Planets with very short years are slowed down so they don't blur at high speed.
const SHORTEST_DRAWN_YEAR := 120.0
## Angle between ships heading the same way, in radians.
const SHIP_SPACING := 0.15
const BELT_ROCKS := 220

const ORBIT := Color(0.47, 0.67, 0.86, 0.30)
const LIMIT := Color(0.56, 0.76, 0.93, 0.75)
const HABITABLE := Color(0.45, 0.75, 0.85, 0.07)
const QUIET_TEXT := Color(0.43, 0.59, 0.75, 0.8)
const KIND_COLORS := {
	SystemBody.Kind.ROCKY: Color("b8a48c"), SystemBody.Kind.ICE: Color("cfe3ee"),
	SystemBody.Kind.GAS_GIANT: Color("d9b98a"), SystemBody.Kind.ICE_GIANT: Color("8fa6e0"),
	SystemBody.Kind.BELT: Color("9aa7b5"),
}
const LIVABLE_COLOR := Color("7fb6e8")
const KIND_SIZES := {
	SystemBody.Kind.ROCKY: 6.5, SystemBody.Kind.ICE: 4.5, SystemBody.Kind.GAS_GIANT: 16.0,
	SystemBody.Kind.ICE_GIANT: 11.0, SystemBody.Kind.BELT: 0.0,
}

## Steps in the outline of a planet's sunlit side.
const LIT_STEPS := 16

var star: StarSystem
var selected_body: SystemBody:
	set(value):
		selected_body = value
		queue_redraw()

var _inner_au := 0.1
var _outer_au := 10.0


func _init() -> void:
	_camera_distance = 4.5


func open(p_star: StarSystem) -> void:
	star = p_star
	selected_body = null
	_pan = Vector2.ZERO
	_fit()


func _fitted_zoom() -> float:
	var fitted := minf(size.x, size.y * 1.45) / 2.75
	_min_zoom = fitted * 0.7
	_max_zoom = maxf(fitted * 6.0, 1.0)
	return fitted


func _wheel_turned(factor: float, point: Vector2) -> void:
	if factor < 1.0 and _zoom <= _min_zoom * 1.001:
		left.emit()
	else:
		zoom_by(factor, point)


func _clicked(point: Vector2) -> void:
	body_picked.emit(_body_at(point))


func _body_at(point: Vector2) -> SystemBody:
	var best: SystemBody
	var best_distance := CLICK_RADIUS
	for body in star.known_bodies():
		if not body.is_belt():
			var distance := maxf(0.0, body_position(body).distance_to(point) - _body_size(body))
			if distance < best_distance:
				best = body
				best_distance = distance
	if best == null:
		for body in star.known_bodies():
			if body.is_belt():
				for spot in _ring_points(Vector3.ZERO, _spread(body.orbit_au)):
					if spot.distance_to(point) < CLICK_RADIUS:
						return body
	return best


# ---------- Where things are ----------

## Screen position of a planet.
func body_position(body: SystemBody) -> Vector2:
	return _flat(_body_place(body))


# Distance from the star on the map for a real distance.
func _spread(au: float) -> float:
	var share := log(au / _inner_au) / log(_outer_au / _inner_au)
	return maxf(0.06, INNER_RADIUS + (1.0 - INNER_RADIUS) * share)


# Fits the scale to what is known, so nothing hints at planets not yet surveyed.
func _set_scale() -> void:
	_inner_au = minf(star.jump_limit_au, star.habitable_au) * 0.6
	_outer_au = maxf(star.jump_limit_au, star.habitable_au) * 2.5
	for body in star.known_bodies():
		_inner_au = minf(_inner_au, body.orbit_au)
		_outer_au = maxf(_outer_au, body.orbit_au)


func _on_circle(angle: float, radius: float) -> Vector3:
	return Vector3(cos(angle) * radius, sin(angle) * radius, 0.0)


func _body_place(body: SystemBody) -> Vector3:
	var year := maxf(body.year_days, SHORTEST_DRAWN_YEAR)
	return _on_circle(body.phase + TAU * sim.now / year, _spread(body.orbit_au))


func _body_size(body: SystemBody) -> float:
	var zoomed := sqrt(_zoom / _fitted_zoom()) * zoom_scale
	return KIND_SIZES[body.kind] * clampf(sqrt(body.radius), 0.8, 1.25) * zoomed if body.radius < 2.0 \
			else KIND_SIZES[body.kind] * zoomed


# Direction to a neighboring star, matching the sector map.
func _gate_angle(star_id: int) -> float:
	if star_id < 0 or star_id == star.id:
		return 0.0
	var other := sim.stars[star_id]
	return atan2(other.y - star.y, other.x - star.x)


# Where a ship away from orbit is: between the main world and the jump limit, on
# the side facing the star it is heading to or came from.
func _ship_place(state: TrackState, slot: int) -> Vector3:
	var angle := lerp_angle(_gate_angle(state.gate_from), _gate_angle(state.gate_to), state.progress) + slot * SHIP_SPACING
	var limit := _on_circle(angle, _spread(star.jump_limit_au))
	return _body_place(star.main_body).lerp(limit, state.f)


# ---------- Drawing ----------

func _draw() -> void:
	if sim == null or star == null:
		return
	_set_scale()
	_label_areas.clear()
	_draw_habitable_zone()
	_draw_gates()
	var bodies := star.known_bodies()
	for body in bodies:
		if body.is_belt():
			_draw_belt(body)
		else:
			var color := Color(ORBIT, 0.75) if body == selected_body else ORBIT
			_draw_ring(Vector3.ZERO, _spread(body.orbit_au), color, true)
	_draw_jump_limit()
	_draw_star_and_planets(bodies)
	if star.outpost_known:
		var box := Vector2.ONE * (_body_size(star.main_body) + 7.0)
		draw_rect(Rect2(body_position(star.main_body) - box, box * 2.0), ConsoleTheme.FRIENDLY, false, 1.2, true)
	_draw_ships()
	for raider in sim.raiders:
		if raider.is_known() and raider.known_star == star.id:
			var age := roundi(sim.now - raider.known_day)
			var fade := maxf(0.35, 1.0 - age / 200.0)
			var at := _flat(_ship_place(raider.track.state_at(raider.known_day), 2))
			_diamond(at, 8.0, Color(ConsoleTheme.HOSTILE, fade))
			_label("RAIDER · %dd old" % age, at + Vector2(12, 4), Color("ff8080"), 11)
	if show_truth:
		_draw_truth()


func _draw_habitable_zone() -> void:
	var inner := _ring_points(Vector3.ZERO, _spread(star.habitable_au * 0.8))
	var outer := _ring_points(Vector3.ZERO, _spread(star.habitable_au * 1.5))
	for i in 144:
		draw_primitive(PackedVector2Array([inner[i], outer[i], outer[i + 1], inner[i + 1]]),
				PackedColorArray([HABITABLE, HABITABLE, HABITABLE, HABITABLE]), PackedVector2Array())
	_ring_label("habitable zone", _spread(star.habitable_au * 1.5), -PI * 0.25, Color(LIVABLE_COLOR, 0.6))


func _draw_jump_limit() -> void:
	var radius := _spread(star.jump_limit_au)
	_draw_ring(Vector3.ZERO, radius, LIMIT, false, 1.4)
	_ring_label("jump limit", radius, PI * 1.25, LIMIT)


# Names a ring. The label stays at the same screen angle however the map is turned.
func _ring_label(text: String, radius: float, screen_angle: float, color: Color) -> void:
	var at := _flat(_on_circle(screen_angle - _yaw, radius))
	var on_left := cos(screen_angle) < 0.0
	_label(text, at + Vector2(-_text_width(text, 11) - 6 if on_left else 6.0, 12), color, 11)


# Neighboring stars within jump range, in the directions they lie.
func _draw_gates() -> void:
	for id in sim.lanes[star.id]:
		var angle := _gate_angle(id)
		var at := _flat(_on_circle(angle, GATE_RADIUS))
		draw_line(_flat(_on_circle(angle, GATE_RADIUS - 0.06)), at, QUIET_TEXT, 1.5, true)
		var label := "to " + sim.stars[id].short_name()
		var on_left := at.x < _flat(Vector3.ZERO).x
		_label(label, at + Vector2(-_text_width(label, 10) - 5 if on_left else 5.0, 3), QUIET_TEXT, 10)


func _draw_belt(belt: SystemBody) -> void:
	var rng := SimRng.new(star.id * 977 + sim.seed_value)
	var color: Color = KIND_COLORS[SystemBody.Kind.BELT]
	var turn := TAU * sim.now / maxf(belt.year_days, SHORTEST_DRAWN_YEAR)
	var middle := _spread(belt.orbit_au)
	for i in BELT_ROCKS:
		var angle := rng.next() * TAU + turn
		var at := _flat(_on_circle(angle, middle + (rng.next() + rng.next() - 1.0) * 0.035))
		var bright := 0.25 + rng.next() * 0.5
		draw_rect(Rect2(at, Vector2.ONE * 1.6), Color(color, 1.0 if belt == selected_body else bright))
	if belt == selected_body:
		_draw_ring(Vector3.ZERO, middle, Color(1, 1, 1, 0.35), false)


# Farthest first, so nearer ones are drawn over them.
func _draw_star_and_planets(bodies: Array[SystemBody]) -> void:
	var planets := bodies.filter(func(b: SystemBody) -> bool: return not b.is_belt())
	planets.sort_custom(func(a: SystemBody, b: SystemBody) -> bool:
		return _to_camera(_body_place(a)).z < _to_camera(_body_place(b)).z)
	var star_drawn := false
	for body: SystemBody in planets:
		if not star_drawn and _to_camera(_body_place(body)).z > 0.0:
			_draw_star_glow(star.type, _flat(Vector3.ZERO), _star_size())
			star_drawn = true
		_draw_planet(body)
	if not star_drawn:
		_draw_star_glow(star.type, _flat(Vector3.ZERO), _star_size())


func _star_size() -> float:
	return (6.0 + ConsoleTheme.STAR_SIZES[star.type] * 1.6) * sqrt(_zoom / _fitted_zoom()) * zoom_scale


func _draw_planet(body: SystemBody) -> void:
	var place := _body_place(body)
	var at := _flat(place)
	var radius := _body_size(body)
	var color: Color = LIVABLE_COLOR if body.world != "none" else KIND_COLORS[body.kind]
	draw_circle(at, radius + 1.0, ConsoleTheme.BACKGROUND, true, -1.0, true)
	draw_circle(at, radius, Color(color, 0.12), true, -1.0, true)
	# Drawn as ready-made triangles: Godot can fail to cut up a crescent by itself while the
	# view opens and the planet is only a pixel or so across.
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _lit_triangles(),
			_lit_side(at, radius, -_to_camera(place).normalized()), PackedColorArray([Color(color, 0.45)]))
	_circle(at, radius, color, 1.2)
	for i in body.moons:
		var angle := i * 2.4 + sim.now * 0.05 / (i + 1)
		var orbit := radius + 5.0 + i * 3.0
		draw_circle(at + Vector2(cos(angle), sin(angle) * 0.6) * orbit, 1.2, Color(color, 0.8), true, -1.0, true)
	if body == selected_body:
		_circle(at, radius + 5.0, Color.WHITE, 1.5)
	var name_color := ConsoleTheme.INK if body.world != "none" or body == selected_body else Color(ConsoleTheme.INK, 0.7)
	_label(body.label, at + Vector2(-_text_width(body.label, 11) / 2.0, radius + 16.0), name_color, 11)


# The sunlit part of a sphere: points along its edge from pole to pole, each followed by the
# point across from it where the shadow begins. "light" points to the star, in camera
# directions: x right, y up, z toward the viewer.
func _lit_side(at: Vector2, radius: float, light: Vector3) -> PackedVector2Array:
	var toward := Vector2(light.x, -light.y)
	toward = toward.normalized() if toward.length() > 0.001 else Vector2.RIGHT
	var across := toward.orthogonal()
	var points := PackedVector2Array()
	for i in LIT_STEPS + 1:
		var angle := lerpf(-PI / 2.0, PI / 2.0, float(i) / LIT_STEPS)
		points.append(at + (across * sin(angle) + toward * cos(angle)) * radius)
		points.append(at + (across * sin(angle) - toward * cos(angle) * clampf(light.z, -0.95, 0.95)) * radius)
	return points


# How the points of _lit_side join up: two triangles for each step.
static func _lit_triangles() -> PackedInt32Array:
	var corners := PackedInt32Array()
	for i in LIT_STEPS:
		var first := i * 2
		corners.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2])
	return corners


func _draw_ships() -> void:
	var docked := 0
	for ship in sim.ships:
		if ship.gone or ship.laid_up:
			continue
		var known := sim.last_known(ship)
		var state := known.state
		if state.is_jumping() or state.star != star.id:
			continue
		var at := _flat(_ship_place(state, ship.id))
		if state.f <= 0.0:
			# Ships in orbit are listed beside the planet, so they don't pile up.
			at += Vector2(_body_size(star.main_body) + 24.0, -14.0 + docked * 20.0)
			docked += 1
		elif state.kind == Leg.Kind.CROSS:
			var end := _body_place(star.main_body)
			if state.heading == 1.0:
				end = _on_circle(_gate_angle(state.gate_to) + ship.id * SHIP_SPACING, _spread(star.jump_limit_au))
			draw_dashed_line(at, _flat(end), Color(ConsoleTheme.FRIENDLY, 0.6), 1.2, 5.0, true, true)
		var age := roundi(sim.now - known.time)
		_draw_ship_marker(ship, at, maxf(0.45, 1.0 - age / 250.0))
		var label := ship.name + (" · %dd old" % age if age else "")
		if state.f <= 0.0:
			# The list is already spaced out; moving a name would put it beside another ship.
			_text(label, at + Vector2(12, 4), Color("9feeff"), 11)
		else:
			_label(label, at + Vector2(12, 4), Color("9feeff"), 11)


func _draw_truth() -> void:
	var color := Color(1, 1, 1, 0.67)
	for ship in sim.ships:
		var state := ship.track.state_at(sim.now)
		if ship.alive and not state.is_jumping() and state.star == star.id:
			var at := _flat(_ship_place(state, ship.id))
			_circle(at, 5.0, color, 1.0)
			_text(ship.name + " (true)", at + Vector2(8, -6), color, 10)
	for raider in sim.raiders:
		var state := raider.track.state_at(sim.now)
		if not state.is_jumping() and state.star == star.id:
			_diamond(_flat(_ship_place(state, 2)), 5.0, color)
