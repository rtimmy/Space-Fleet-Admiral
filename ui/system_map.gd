class_name SystemMap
extends MapView
## One star system: planets and belts on their orbits, the jump limit, and ships
## crossing between the two. Shows only what headquarters has been told.
##
## The jump limit is a sphere. Ships don't cross the plane of the planets to reach it: they
## climb steeply out of the plane, leaning a little toward the star they are heading for.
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
## Ships heading the same way are spread over this many places side by side.
const SHIP_PLACES := 7
## The view can't look straight down on the system, where a climbing ship seems to stand still.
const LOWEST_PITCH := 0.5
## Outline of the jump limit: rings at these heights, in radians from the plane, and rings
## through the poles.
const LIMIT_HEIGHTS: Array[float] = [-0.7, 0.7]
const LIMIT_POLE_RINGS := 3
## Space between the lines of a list of ships, in pixels.
const ROW := 20.0
const BELT_ROCKS := 220

const ORBIT := Color(0.47, 0.67, 0.86, 0.30)
const LIMIT := Color(0.56, 0.76, 0.93, 0.75)
const HEIGHT_LINE := Color(0.47, 0.67, 0.86, 0.35)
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
	_min_pitch = LOWEST_PITCH
	# Low enough over the planets that ships are seen to climb away from them.
	_pitch = 1.15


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
	_inner_au = minf(_limit_au(), star.habitable_au) * 0.6
	_outer_au = maxf(_limit_au(), star.habitable_au) * 2.5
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


# Headquarters knows which world ships make for.
func _is_port_known() -> bool:
	return star.survey_known or star.outpost_known


# The jump limit as far as headquarters knows: until a survey, it can only go by the star's type.
func _limit_au() -> float:
	return star.jump_limit_au if _is_port_known() else SystemGenerator.usual_limit(star.type)


# Where ships orbit. Before a survey this is just some place in the habitable zone.
func _port_place() -> Vector3:
	return _body_place(star.main_body) if _is_port_known() else _on_circle(star.id * 2.4, _spread(star.habitable_au))


func _port_size() -> float:
	return _body_size(star.main_body) if _is_port_known() else 0.0


# Direction to a neighboring star, matching the sector map.
func _gate_angle(star_id: int) -> float:
	if star_id < 0 or star_id == star.id:
		return 0.0
	var other := sim.stars[star_id]
	return atan2(other.y - star.y, other.x - star.x)


# Where a ship away from orbit is: on its way up from the main world to the jump limit, on
# the side facing the star it is heading to or came from.
func _ship_place(state: TrackState, slot: int) -> Vector3:
	return _port_place().lerp(_limit_place(_ship_angle(state), slot), state.f)


func _ship_angle(state: TrackState) -> float:
	var from := state.gate_from if state.gate_from >= 0 else state.gate_to
	var to := state.gate_to if state.gate_to >= 0 else state.gate_from
	return lerp_angle(_gate_angle(from), _gate_angle(to), state.progress)


# Where ships from the main world reach the jump limit, heading for a star in a given direction.
# It is almost straight above the main world, so no path passes through the star or the planets.
func _limit_place(angle: float, slot: int) -> Vector3:
	var port := _port_place()
	var out := port.length()
	var radius := _spread(_limit_au())
	var height := sqrt(maxf(0.0, radius * radius - out * out))
	var lean := minf(minf(height * 0.45, out * 0.6), maxf(0.0, radius - out) * 0.5)
	var step := minf(height * 0.1, out * 0.13)
	var side := (posmod(slot, SHIP_PLACES) - floori(SHIP_PLACES / 2.0)) * step
	var above := port + _on_circle(angle, lean) + _on_circle(angle + PI / 2.0, side)
	above = above.limit_length(lerpf(out, radius, 0.6))
	return Vector3(above.x, above.y, sqrt(radius * radius - above.length_squared()))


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
	for body in bodies:
		if body.home_people > 0.0 or star.outpost_known and body == star.main_body:
			var box := Vector2.ONE * (_body_size(body) + 7.0)
			draw_rect(Rect2(body_position(body) - box, box * 2.0), ConsoleTheme.FRIENDLY, false, 1.2, true)
	_draw_ships()
	_draw_blockade()
	_draw_contacts()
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
	var radius := _spread(_limit_au())
	# The edge of a sphere seen from close by is a little wider than the sphere.
	var edge := radius * _camera_distance / sqrt(_camera_distance ** 2 - radius ** 2) * _zoom * zoom_scale
	var middle := _flat(Vector3.ZERO)
	draw_circle(middle, edge, Color(LIMIT, 0.035), true, -1.0, true)
	draw_arc(middle, edge, 0.0, TAU, 144, Color(LIMIT, 0.6), 1.3, true)
	_draw_limit_ring(Vector3.ZERO, Vector3.RIGHT * radius, Vector3.UP * radius, 0.4)
	for height in LIMIT_HEIGHTS:
		var across := cos(height) * radius
		_draw_limit_ring(Vector3(0, 0, sin(height) * radius), Vector3.RIGHT * across, Vector3.UP * across, 0.16)
	for i in LIMIT_POLE_RINGS:
		_draw_limit_ring(Vector3.ZERO, _on_circle(i * PI / LIMIT_POLE_RINGS, radius), Vector3(0, 0, radius), 0.16)
	var corner := middle + Vector2.from_angle(PI * 1.25) * edge
	_label("jump limit", corner, Vector2(-_text_width("jump limit", 11) - 8.0, 0), LIMIT, 11)


# A ring on the jump limit, brighter on the side toward the viewer.
func _draw_limit_ring(center: Vector3, a: Vector3, b: Vector3, strength: float) -> void:
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var radius := _spread(_limit_au())
	for i in 97:
		var angle := i / 96.0 * TAU
		var place := center + a * cos(angle) + b * sin(angle)
		points.append(_flat(place))
		colors.append(Color(LIMIT, strength * lerpf(0.25, 1.0, 0.5 + 0.5 * _to_camera(place).z / radius)))
	draw_polyline_colors(points, colors, 1.0, true)


# Names a ring. The label stays at the same screen angle however the map is turned.
func _ring_label(text: String, radius: float, screen_angle: float, color: Color) -> void:
	var at := _flat(_on_circle(screen_angle - _yaw, radius))
	var on_left := cos(screen_angle) < 0.0
	_label(text, at, Vector2(-_text_width(text, 11) - 6 if on_left else 6.0, 12), color, 11)


# Neighboring stars within jump range, in the directions they lie.
func _draw_gates() -> void:
	for id in sim.lanes[star.id]:
		var angle := _gate_angle(id)
		var at := _flat(_on_circle(angle, GATE_RADIUS))
		draw_line(_flat(_on_circle(angle, GATE_RADIUS - 0.06)), at, QUIET_TEXT, 1.5, true)
		var label := "to " + sim.stars[id].short_name()
		var on_left := at.x < _flat(Vector3.ZERO).x
		_label(label, at, Vector2(-_text_width(label, 10) - 5 if on_left else 5.0, 3), QUIET_TEXT, 10)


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
	_label(body.label, at, Vector2(-_text_width(body.label, 11) / 2.0, radius + 16.0), name_color, 11)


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
	var here := sim.ships.filter(func(s: Ship) -> bool:
		if s.gone or s.laid_up:
			return false
		var last := sim.last_known(s).state
		return not last.is_jumping() and last.star == star.id)
	# Those in orbit first, so the names of the others keep clear of their list.
	var in_orbit := func(s: Ship) -> bool: return sim.last_known(s).state.f <= 0.0
	var away := here.filter(func(s: Ship) -> bool: return not in_orbit.call(s))
	var docked := 0
	for ship: Ship in here.filter(in_orbit) + away:
		var known := sim.last_known(ship)
		var state := known.state
		var place := _ship_place(state, ship.id)
		var at := _flat(place)
		if state.f <= 0.0:
			# Ships in orbit are listed beside the planet, so they don't pile up.
			at += Vector2(_port_size() + 24.0, -14.0 + docked * ROW)
			docked += 1
		else:
			_draw_height(place, at)
			if state.kind == Leg.Kind.CROSS:
				_draw_path(state, ship.id, at)
		var age := roundi(sim.now - known.time)
		_draw_ship_marker(ship, at, maxf(0.45, 1.0 - age / 250.0))
		var label := ship.name + (" · %dd old" % age if age else "")
		if state.f <= 0.0:
			# The list is already spaced out; moving a name would put it beside another ship.
			_text(label, at + Vector2(12, 4), Color("9feeff"), 11)
			_label_areas.append(Rect2(at - Vector2(9, 10), Vector2(21 + _text_width(label, 11), ROW)))
		else:
			# The name goes on the side the ship leans to, so ships side by side don't share one.
			var on_left := _flat(_limit_place(_ship_angle(state), ship.id)).x < _flat(_port_place()).x
			_label(label, at, Vector2(-12.0 - _text_width(label, 11) if on_left else 12.0, 4), Color("9feeff"), 11)
			_label_areas.append(Rect2(at - Vector2(9, 9), Vector2(18, 18)))


# A line down to the plane of the planets shows how far a ship has climbed.
func _draw_height(place: Vector3, at: Vector2) -> void:
	var base := _flat(Vector3(place.x, place.y, 0.0))
	draw_line(at, base, HEIGHT_LINE, 1.0, true)
	draw_circle(base, 1.8, HEIGHT_LINE, true, -1.0, true)


# The whole way between the main world and the jump limit: solid behind the ship, dashed ahead,
# with a dot where it meets the limit.
func _draw_path(state: TrackState, slot: int, at: Vector2) -> void:
	var port := _flat(_port_place())
	var limit := _flat(_limit_place(_ship_angle(state), slot))
	var outbound := state.heading == 1.0
	draw_line(at, port if outbound else limit, Color(ConsoleTheme.FRIENDLY, 0.25), 1.2, true)
	draw_dashed_line(at, limit if outbound else port, Color(ConsoleTheme.FRIENDLY, 0.7), 1.2, 5.0, true, true)
	draw_circle(limit, 3.0, Color(ConsoleTheme.FRIENDLY, 0.8), true, -1.0, true)


# Warships cutting off the colony here are drawn at it, on the far side from our own ships.
func _draw_blockade() -> void:
	var blockade := sim.rivals.blockades.known_at(star.id) if sim.rivals else null
	if blockade == null:
		return
	var port := _flat(_port_place())
	var radius := _port_size() + 14.0
	var color := Rivals.color(blockade.rival)
	for i in 4:
		draw_arc(port, radius, i * TAU / 4.0 + 0.2, (i + 1) * TAU / 4.0 - 0.2, 12, color, 3.0, true)
	var warships := blockade.rival.shadow
	var count := blockade.warships
	var day := roundi(blockade.begins)
	if warships.known_star == star.id and warships.known_day >= day:
		count = maxi(1, warships.known_count)
		day = warships.known_day
	var at := port - Vector2(radius + 14.0, 0)
	_diamond(at, 8.0, color)
	_label_areas.append(Rect2(at - Vector2(9, 9), Vector2(18, 18)))
	var text := "%d %s WARSHIP%s · %dd old" % [count, blockade.rival.tag, "" if count == 1 else "S", roundi(sim.now - day)]
	_label(text, at, Vector2(-12.0 - _text_width(text, 11), -2), color, 11)
	text = "Blockading: falls Day %d" % roundi(blockade.falls)
	_label(text, at, Vector2(-12.0 - _text_width(text, 11), 13), ConsoleTheme.HOSTILE, 11)


## What headquarters has heard of raiders and rivals' ships here, newest first: each has the text,
## color, size and day of the sighting. Warships known to blockade the colony are drawn at it instead.
func contacts() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for raider in sim.raiders:
		if raider.is_known() and raider.known_star == star.id:
			var fade := maxf(0.35, 1.0 - (sim.now - raider.known_day) / 200.0)
			result.append({"text": _raider_text(raider), "color": Color(ConsoleTheme.HOSTILE, fade), "size": 8.0,
					"day": raider.known_day})
	if sim.rivals:
		var blockade := sim.rivals.blockades.known_at(star.id)
		for rival in sim.rivals.list:
			for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
				var age := roundi(sim.now - detachment.known_day)
				if detachment.known_star != star.id or age >= StarMap.CONTACT_FADE_DAYS:
					continue
				if blockade and blockade.rival == rival and detachment == rival.shadow:
					continue
				# Ships nobody has identified all look the same.
				var known := detachment.known_identified
				var color := Rivals.color(rival) if known else StarMap.UNIDENTIFIED
				result.append({"text": "%s · %dd old" % [detachment.label().to_upper(), age],
						"color": Color(color, maxf(0.35, 1.0 - age / float(StarMap.CONTACT_FADE_DAYS))),
						"size": 6.0 if known and detachment.kind == Rival.Kind.SCOUT else 8.0, "day": detachment.known_day})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.day > b.day)
	return result


# A report says only that ships were in the system, not where. So they are listed together beside
# the jump limit, in the widest gap between the ways out, where they don't seem to be heading anywhere.
func _draw_contacts() -> void:
	var seen := contacts()
	if seen.is_empty():
		return
	var heading := "Reported in this system:"
	var width := _text_width(heading, 10)
	for contact in seen:
		width = maxf(width, 24.0 + _text_width(contact.text, 11))
	var thing := _flat(_on_circle(_quiet_angle(), _spread(_limit_au())))
	var on_left := thing.x < _flat(Vector3.ZERO).x
	var area := _free_area(thing, Rect2(thing + Vector2(-width - 14.0 if on_left else 14.0, -10.0),
			Vector2(width, (seen.size() + 1) * ROW)))
	_label_areas.append(area)
	_text(heading, area.position + Vector2(0, 13), QUIET_TEXT, 10)
	for i in seen.size():
		var at := area.position + Vector2(9.0, (i + 1.5) * ROW)
		_diamond(at, seen[i].size, seen[i].color)
		_text(seen[i].text, at + Vector2(14, 4), seen[i].color, 11)


# The middle of the widest gap between the directions of neighboring stars.
func _quiet_angle() -> float:
	var angles: Array[float] = []
	for id in sim.lanes[star.id]:
		angles.append(fposmod(_gate_angle(id), TAU))
	if angles.is_empty():
		return 0.0
	angles.sort()
	angles.append(angles[0] + TAU)
	var best := 0
	for i in angles.size() - 1:
		if angles[i + 1] - angles[i] > angles[best + 1] - angles[best]:
			best = i
	return (angles[best] + angles[best + 1]) / 2.0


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
	if sim.rivals:
		for rival in sim.rivals.list:
			for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
				var state := detachment.track.state_at(sim.now)
				if not state.is_jumping() and state.star == star.id and not detachment.is_home(sim.now):
					_diamond(_flat(_ship_place(state, 3)), 4.0, Color(Rivals.color(rival), 0.8))
