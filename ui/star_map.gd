class_name StarMap
extends MapView
## The sector map: a tilted 2.5D star field drawn in vector lines. It only reads
## the simulation. Ships and raiders appear where headquarters last heard they were.

signal star_picked(star_id: int)
## Right-clicked: the selected ship is to go there.
signal star_ordered(star_id: int)
## Double-clicked, or zoomed all the way into.
signal star_opened(star_id: int)

const CLICK_RADIUS := 16.0
## Every star is named when zoomed in past this point.
const NAMES_ZOOM := 45.0
const NAME_SIZE := 14
## Between a star's name and the outermost ring around the star, in pixels.
const NAME_GAP := 6.0
## Keeps names readable over lanes, rings and other stars.
const NAME_EDGE := Color(ConsoleTheme.BACKGROUND, 0.9)
## Zooming in past this point on a star opens its system.
const OPEN_ZOOM := 600.0
const OPEN_RADIUS := 60.0
## Space kept around the outermost stars when the whole map is shown, in pixels.
const MARGIN := Vector2(70.0, 50.0)

## In the order of Couriers.Kind.
const COURIER_NAMES: Array[String] = ["Order", "Answer", "Word of arrival"]

const LANE := Color(0.31, 0.89, 1.0, 0.07)
## Lanes between stars the fleet can hold without overstretching.
const LANE_IN_REACH := Color(0.31, 0.89, 1.0, 0.24)
const SUPPLY_ROUTE := Color(0.55, 0.85, 0.6)
## How bright a star is before it has been surveyed.
const UNSURVEYED_STRENGTH := 0.4
## Ships nobody has identified yet.
const UNIDENTIFIED := Color(0.8, 0.8, 0.75)
## Rival ships headquarters has heard of fade from the map over this many days.
const CONTACT_FADE_DAYS := 180
## A courier travels a little to the right of the lane, so that orders and answers don't meet head on.
const COURIER_ASIDE := 5.0
const COURIER_SIZE := 5.0
const GRID := Color(0.35, 0.59, 0.82, 0.13)
const SPOKE := Color(0.35, 0.59, 0.82, 0.07)
const GRID_TEXT := Color(0.43, 0.59, 0.75, 0.5)
## With more ships than this in orbit at Sol, only the selected one is named.
const MAX_NAMED_AT_SOL := 5

## Ships at a star spread out when zoomed in past this point.
const SPREAD_ZOOM := 60.0
const SLOT_GAPS: Array[float] = [0.0, 0.785, 0.393, 1.178]

## Finding a ship zooms in at least this far.
const FOCUS_ZOOM := 240.0
const FOCUS_SECONDS := 0.45

## Selected star id, or -1.
var selected_star := -1:
	set(value):
		selected_star = value
		queue_redraw()
## Where the selected cargo transport's new route would start, or -1.
var route_start := -1
## Shows how often frigates have been at each system lately, as raiders and rivals know it.
var show_coverage := false:
	set(value):
		show_coverage = value
		queue_redraw()

var _glide: Tween
# Names still to be drawn, once every star is: [star, where it is, how far out its rings go].
var _names: Array[Array] = []
# Stars, raiders and rivals' ships that names had better not cover, and our ships, whose markers are
# drawn over the names.
var _markers: Array[Rect2] = []
var _ship_markers: Array[Rect2] = []


func _init() -> void:
	_min_zoom = 4.0
	_max_zoom = 660.0
	_camera_distance = 80.0


## Screen position of a star, within this control.
func star_position(star: StarSystem) -> Vector2:
	return _point(star.x, star.y, star.z)


## Centers the map and zooms it so that every star just fits.
func fit() -> void:
	_fit()


func _fit() -> void:
	_stop_gliding()
	_pan = Vector2.ZERO
	super()
	if sim:
		_pan = -(_star_area().get_center() - size / 2.0)
	_remember_whole()
	queue_redraw()


# A glide that has only just begun still shows the whole map, but is on its way elsewhere.
func _shows_whole() -> bool:
	return super() and not (_glide and _glide.is_valid())


func _fitted_zoom() -> float:
	if sim == null:
		return 20.0
	_zoom = 20.0
	var room := (size - MARGIN * 2.0).max(Vector2(100.0, 100.0)) / _star_area().size
	return 20.0 * minf(room.x, room.y)


# The part of the screen the stars cover.
func _star_area() -> Rect2:
	var area := Rect2(star_position(sim.stars[0]), Vector2.ZERO)
	for star in sim.stars:
		area = area.expand(star_position(star))
	return area


## Centers a star if it is out of view.
func show_star(id: int) -> void:
	var at := star_position(sim.stars[id])
	_stop_gliding()
	if not Rect2(Vector2.ZERO, size).grow(-40.0).has_point(at):
		_pan += size / 2.0 - at
		queue_redraw()


## Glides to where a ship was last reported, zooming in if the map is zoomed out.
func focus_ship(ship: Ship) -> void:
	var state := sim.last_known(ship).state
	var place := _star_place(state.next_star())
	if state.is_jumping():
		place = _star_place(state.from_star).lerp(_star_place(state.to_star), state.progress)
	_glide_to(place)


## Glides to a star, zooming in if the map is zoomed out.
func focus_star(id: int) -> void:
	_glide_to(_star_place(id))


## Puts a star in the middle, as close as the wheel gets before it opens the system. Leaves the
## map alone if it is already that close.
func close_in_on(id: int) -> void:
	_stop_gliding()
	if _zoom < OPEN_ZOOM:
		_zoom = OPEN_ZOOM
		_pan += size / 2.0 - star_position(sim.stars[id])
		queue_redraw()


func _glide_to(place: Vector3) -> void:
	_stop_gliding()
	_glide = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	_glide.tween_method(_glide_step.bind(place, _flat(place), _zoom, maxf(_zoom, FOCUS_ZOOM)), 0.0, 1.0, FOCUS_SECONDS)


# Moves a place from where it was on screen to the middle as the zoom changes.
func _glide_step(amount: float, place: Vector3, start: Vector2, from_zoom: float, to_zoom: float) -> void:
	_zoom = from_zoom * pow(to_zoom / from_zoom, amount)
	_pan += start.lerp(size / 2.0, amount) - _flat(place)
	queue_redraw()


func _stop_gliding() -> void:
	if _glide:
		_glide.kill()
		_glide = null


# The player's own hand on the map always wins.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_stop_gliding()
	super(event)


func _clicked(point: Vector2) -> void:
	star_picked.emit(_star_at(point, CLICK_RADIUS))


func _double_clicked(point: Vector2) -> void:
	var star := _star_at(point, CLICK_RADIUS)
	if star >= 0:
		star_opened.emit(star)


func _right_clicked(point: Vector2) -> void:
	var star := _star_at(point, CLICK_RADIUS)
	if star >= 0:
		star_ordered.emit(star)


func _wheel_turned(factor: float, point: Vector2) -> void:
	if factor > 1.0 and _zoom >= OPEN_ZOOM:
		var star := _star_at(point, OPEN_RADIUS)
		if star >= 0:
			star_opened.emit(star)
			return
	zoom_by(factor, point)


func _star_at(point: Vector2, radius: float) -> int:
	var best := -1
	var best_distance := radius
	for star in sim.stars:
		var distance := star_position(star).distance_to(point)
		if distance < best_distance:
			best_distance = distance
			best = star.id
	return best


func _star_place(id: int) -> Vector3:
	var star := sim.stars[id]
	return Vector3(star.x, star.y, star.z)


# Where a ship is drawn. Ships inside a system sit around their star, farther out
# near the jump limit. The distance is in pixels, and grows much more slowly than the space between
# stars, so they spread out as the map zooms in but never reach the next star. After the first four,
# ships go into the gaps between them, so that 16 have places of their own.
func _ship_at(state: TrackState, slot: int) -> Vector2:
	if state.is_jumping():
		return _flat(_star_place(state.from_star).lerp(_star_place(state.to_star), state.progress))
	var distance := (20.0 + state.f * 10.0) * clampf(sqrt(_zoom / SPREAD_ZOOM), 1.0, 3.0)
	return star_position(sim.stars[state.star]) + Vector2.from_angle(slot * 1.57 + 0.6 + SLOT_GAPS[(slot / 4) % 4]) * distance


# ---------- Drawing ----------

func _draw() -> void:
	if sim == null:
		return
	_label_areas.clear()
	_draw_grid()
	for a in sim.stars:
		for b in sim.lanes[a.id]:
			if b > a.id:
				var in_reach := maxi(sim.economy.hub_jumps[a.id], sim.economy.hub_jumps[b]) <= Economy.REACH
				draw_line(star_position(a), star_position(sim.stars[b]), LANE_IN_REACH if in_reach else LANE, 1.0, true)
	_draw_supply_routes()
	for ship in sim.ships:
		_draw_patrol(ship)
		_draw_planned_route(ship)
	_draw_order_preview()
	# Ships', raiders' and rivals' labels are placed before star names, which keep clear of them, and
	# the selected ship's before the rest. The markers come last, over everything, with the selected ship's on top.
	var ships := sim.ships.filter(func(s: Ship) -> bool:
		return not s.gone and not s.laid_up and s.id != selected_ship)
	var chosen := sim.ships.filter(func(s: Ship) -> bool:
		return not s.gone and not s.laid_up and s.id == selected_ship)
	var crowded := (chosen + ships).filter(_is_docked_at_sol).size() > MAX_NAMED_AT_SOL
	for ship: Ship in chosen + ships:
		# Up close there is room to name them all.
		var named := _zoom >= FOCUS_ZOOM or ship.role != "cargo" and not (crowded and _is_docked_at_sol(ship))
		_draw_ship(ship, named or ship.id == selected_ship)
	ships.append_array(chosen)
	_draw_couriers()
	_draw_stars()
	if show_coverage and sim.watch:
		_draw_coverage()
	for raider in sim.raiders:
		if raider.is_known():
			_draw_raider(raider)
	if sim.rivals:
		for rival in sim.rivals.list:
			for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
				if detachment.is_known() and sim.now - detachment.known_day < CONTACT_FADE_DAYS:
					_draw_rival_contact(detachment)
	_draw_names()
	for ship: Ship in ships:
		_draw_ship(ship, false)
	if show_truth:
		_draw_truth()


# Rings every 5 light-years out to the sector's edge, every 10 in the larger sectors.
func _draw_grid() -> void:
	var edge := ceilf(maxf(20.0, sim.era.sector_radius))
	var step := 5 if edge <= 25.0 else 10
	for radius: int in range(step, int(edge) + 1, step):
		_draw_ring(Vector3.ZERO, radius, GRID, false)
		_text("%d ly" % radius, _point(radius, 0.0, 0.0) + Vector2(4, -3), GRID_TEXT, 10)
	for i in 12:
		var angle := i / 12.0 * TAU
		draw_line(_flat(Vector3.ZERO), _point(cos(angle) * (edge + 1.0), sin(angle) * (edge + 1.0), 0.0), SPOKE, 1.0, true)


# Each supply route once, beside the lanes it uses: solid when all its cargo transports
# travel in convoy, dotted when some go alone.
func _draw_supply_routes() -> void:
	var escorted := {}
	for ship in sim.ships:
		if ship.role == "cargo" and ship.ordered_duty:
			var key := Vector2i(ship.ordered_duty.from, ship.ordered_duty.to)
			escorted[key] = escorted.get(key, true) and ship.ordered_duty.escort >= 0
	var selected := sim.ships[selected_ship].ordered_duty
	for key: Vector2i in escorted:
		var chosen := selected != null and key == Vector2i(selected.from, selected.to)
		var color := Color(SUPPLY_ROUTE, 0.95 if chosen else 0.5)
		var route := sim.find_route(key.x, key.y)
		for i in range(1, route.size()):
			var a := _flat(_star_place(route[i - 1]))
			var b := _flat(_star_place(route[i]))
			if escorted[key]:
				draw_line(a, b, color, 2.0, true)
			else:
				draw_dashed_line(a, b, color, 2.0, 3.0, true, true)


# A patrol as a dotted loop through its systems; the selected frigate's plan in white.
func _draw_patrol(ship: Ship) -> void:
	if ship.gone or ship.laid_up or ship.role != "frigate":
		return
	var chosen := ship.id == selected_ship
	if chosen and not ship.patrol_draft.is_empty():
		_draw_loop(ship.patrol_draft, Color(1, 1, 1, 0.7))
	if not ship.ordered_patrol.is_empty():
		_draw_loop(ship.ordered_patrol, Color(ConsoleTheme.FRIENDLY, 0.8 if chosen else 0.3))


func _draw_loop(systems: Array[int], color: Color) -> void:
	for i in systems.size():
		var a := _flat(_star_place(systems[i]))
		if systems.size() > 1:
			var b := _flat(_star_place(systems[(i + 1) % systems.size()]))
			if systems.size() > 2 or i == 0:
				draw_dashed_line(a, b, color, 1.4, 2.5, true, true)
		_circle(a, 19.0, color, 1.2)


# A ring around each watched system that fills as frigates are there more of the time.
func _draw_coverage() -> void:
	for star in sim.stars:
		var level := sim.watch.level(star.id)
		var at := _flat(_star_place(star.id))
		if level < 0.02 or not Rect2(Vector2.ZERO, size).has_point(at):
			continue
		_circle(at, 24.0, Color(ConsoleTheme.FRIENDLY, 0.15), 3.0)
		draw_arc(at, 24.0, -PI / 2.0, -PI / 2.0 + TAU * level, 32, Color(ConsoleTheme.FRIENDLY, 0.85), 3.0, true)
		if _zoom > NAMES_ZOOM or star.id == selected_star:
			_text("%d%%" % roundi(level * 100.0), at + Vector2(-10, 38), Color(ConsoleTheme.FRIENDLY, 0.9), 10)


func _draw_planned_route(ship: Ship) -> void:
	if ship.gone or ship.laid_up or ship.ordered_star < 0:
		return
	var state := sim.last_known(ship).state
	if state.kind == Leg.Kind.STAY and state.star == ship.ordered_star:
		return
	var color := Color(ConsoleTheme.FRIENDLY, 0.75 if ship.id == selected_ship else 0.35)
	var last := _ship_at(state, ship.id)
	for id in sim.ship_route(ship, state.next_star(), ship.ordered_star):
		var next := _flat(_star_place(id))
		draw_dashed_line(last, next, color, 1.2, 5.0, true, true)
		last = next


# The couriers under way, by headquarters' timetable. Orders are solid and what is expected back is hollow.
# The selected ship's are larger, with the lanes they travel and the day they arrive.
func _draw_couriers() -> void:
	# Those go last, over any others on the same lane.
	var couriers := Couriers.under_way(sim)
	couriers = (couriers.filter(func(c: Couriers.Courier) -> bool: return c.ship.id != selected_ship)
			+ couriers.filter(func(c: Couriers.Courier) -> bool: return c.ship.id == selected_ship))
	for courier in couriers:
		var route := sim.find_route(0, courier.star)
		if route.size() < 2:
			continue
		if not courier.is_outbound():
			route.reverse()
		var chosen := courier.ship.id == selected_ship
		var color := Color.WHITE if chosen else Color(ConsoleTheme.FRIENDLY, 0.8)
		var along := courier.progress(sim.now) * (route.size() - 1)
		var leg := mini(int(along), route.size() - 2)
		var from := _flat(_star_place(route[leg]))
		var to := _flat(_star_place(route[leg + 1]))
		var ahead := (to - from).normalized()
		var at := from.lerp(to, along - leg) + ahead.orthogonal() * -COURIER_ASIDE
		if chosen:
			for i in range(1, route.size()):
				draw_line(_flat(_star_place(route[i - 1])), _flat(_star_place(route[i])), Color(1, 1, 1, 0.22), 1.5, true)
		_draw_dart(at, ahead, COURIER_SIZE * (1.5 if chosen else 1.0), color, courier.is_outbound())
		if chosen and Rect2(Vector2.ZERO, size).has_point(at):
			_label("%s · Day %d" % [COURIER_NAMES[courier.kind], roundi(courier.due)], at, Vector2(10, -8), Color.WHITE, 11)


func _draw_dart(at: Vector2, ahead: Vector2, its_size: float, color: Color, solid: bool) -> void:
	var side := ahead.orthogonal() * its_size * 0.7
	var tip := at + ahead * its_size
	var back := at - ahead * its_size
	var points := PackedVector2Array([tip, back + side, back + ahead * its_size * 0.6, back - side])
	if solid and absf(ahead.length() - 1.0) < 0.01:
		draw_colored_polygon(points, color)
	points.append(tip)
	draw_polyline(points, color, 1.2, true)


func _draw_order_preview() -> void:
	var ship := sim.ships[selected_ship]
	if selected_star < 0 or ship.gone or ship.laid_up:
		return
	var start := sim.last_known(ship).state.next_star()
	if ship.role == "cargo":
		if route_start < 0:
			return
		start = route_start
	var route := sim.ship_route(ship, start, selected_star)
	if sim.fuel and ship.role != "cargo":
		var stop := Fuel.forecast(sim, ship, selected_star).via
		if stop >= 0:
			route = sim.ship_route(ship, start, stop) + sim.ship_route(ship, stop, selected_star).slice(1)
	for i in range(1, route.size()):
		draw_line(_flat(_star_place(route[i - 1])), _flat(_star_place(route[i])), Color(1, 1, 1, 0.35), 3.0, true)


# Farthest stars first, so nearer ones are drawn over them.
func _draw_stars() -> void:
	var projected: Array[Vector3] = []
	for star in sim.stars:
		projected.append(_project(_star_place(star.id)))
	var order := range(sim.stars.size())
	order.sort_custom(func(a: int, b: int) -> bool: return projected[a].z < projected[b].z)
	_names.clear()
	for id: int in order:
		_draw_star(sim.stars[id], Vector2(projected[id].x, projected[id].y), projected[id].z)


# Those that matter most choose their places first. In a crowd the rest go without, until the map is
# zoomed in or the star is picked.
func _draw_names() -> void:
	_find_markers()
	var rank := func(star: StarSystem) -> int:
		return 0 if star.id == selected_star else 1 if star.id == 0 else 2 if star.outpost_known else 3 if star.survey_known else 4
	_names.sort_custom(func(a: Array, b: Array) -> bool:
		var first: int = rank.call(a[0])
		var second: int = rank.call(b[0])
		return first < second or first == second and a[0].id < b[0].id)
	for entry in _names:
		var star: StarSystem = entry[0]
		var text := star.short_name()
		var area := _name_area(entry[1], entry[2], Vector2(_text_width(text, NAME_SIZE), NAME_SIZE + ConsoleTheme.map_extra + 3),
				rank.call(star) <= 2)
		if not area.has_area():
			continue
		_label_areas.append(area)
		var at := area.position + Vector2(0, NAME_SIZE + ConsoleTheme.map_extra)
		draw_string_outline(ConsoleTheme.mono, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE + ConsoleTheme.map_extra, 5, NAME_EDGE)
		_text(text, at, ConsoleTheme.CHROME if star.id == 0 else Color(ConsoleTheme.INK, 1.0 if star.survey_known or star.id == selected_star else 0.8), NAME_SIZE)


func _find_markers() -> void:
	_markers.clear()
	_ship_markers.clear()
	var add := func(at: Vector2, radius: float, to := _markers) -> void:
		if Rect2(Vector2.ZERO, size).has_point(at):
			to.append(Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2.0))
	for star in sim.stars:
		add.call(star_position(star), 12.0 if star.survey_known else 4.0)
	for ship in sim.ships:
		if not ship.gone and not ship.laid_up:
			add.call(_ship_at(sim.last_known(ship).state, ship.id), 9.0, _ship_markers)
	for raider in sim.raiders:
		if raider.is_known():
			add.call(_raider_at(raider), 8.0)
	if sim.rivals:
		for rival in sim.rivals.list:
			for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
				if detachment.is_known() and sim.now - detachment.known_day < CONTACT_FADE_DAYS:
					add.call(_contact_at(detachment), 8.0)


# Where a star's name goes: outside its rings, to the right if there is room, or else on another side
# or at a corner. Covering another name is worst. If every place is taken, one that has to be shown
# moves down until it is clear, and any other gets no area.
func _name_area(at: Vector2, reach: float, its_size: Vector2, needed := true) -> Rect2:
	var out := reach + NAME_GAP
	var view := Rect2(Vector2.ZERO, size)
	var best := Rect2()
	var least := INF
	for corner: Vector2 in [Vector2(out, -its_size.y / 2.0), Vector2(-out - its_size.x, -its_size.y / 2.0),
			Vector2(-its_size.x / 2.0, out), Vector2(-its_size.x / 2.0, -out - its_size.y),
			Vector2(out, -out) * 0.7 - Vector2(0, its_size.y), Vector2(out, out) * 0.7,
			Vector2(-out, -out) * 0.7 - its_size, Vector2(-out, out) * 0.7 - Vector2(its_size.x, 0)]:
		var area := Rect2(at + corner, its_size)
		var cost := 0.0 if view.encloses(area) else 5.0
		for other in _label_areas:
			if other.intersects(area):
				cost += 10.0
		for marker in _markers:
			if marker.intersects(area):
				cost += 1.0
		for marker in _ship_markers:
			if marker.intersects(area):
				cost += 3.0
		if cost < least:
			least = cost
			best = area
		if cost == 0.0:
			break
	if least < 10.0:
		return best
	return _free_area(at, best) if needed else Rect2()


func _draw_star(star: StarSystem, at: Vector2, nearness: float) -> void:
	# Unsurveyed systems are faint. Surveyed ones have a ring: green if there is
	# something useful there, gray if not.
	var disc: float = ConsoleTheme.STAR_SIZES[star.type] * nearness * _star_scale()
	_draw_star_glow(star.type, at, disc, 1.0 if star.survey_known else UNSURVEYED_STRENGTH)

	# How far out the star and what is drawn around it go.
	var reach := maxf(disc, _draw_rival_mark(star, at))
	if sim.credibility and sim.credibility.line_at(star.id):
		reach = maxf(reach, 14.0)
		_circle(at, 14.0, Color(ConsoleTheme.HOSTILE, 0.9), 2.0)
	var blockade := sim.rivals.blockades.known_at(star.id) if sim.rivals else null
	if blockade:
		reach = maxf(reach, 20.0)
		for i in 4:
			draw_arc(at, 19.0, i * TAU / 4.0 + 0.2, (i + 1) * TAU / 4.0 - 0.2, 12, Rivals.color(blockade.rival), 3.0, true)
		_label("Blockaded: falls Day %d" % roundi(blockade.falls), at, Vector2(10, -24), ConsoleTheme.HOSTILE, 11)
	var occupation := sim.retaking.at(star.id) if sim.retaking else null
	if occupation:
		reach = maxf(reach, 9.0)
		draw_rect(Rect2(at - Vector2(9, 9), Vector2(18, 18)), Rivals.color(occupation.rival), false, 2.0, true)
		_label("Hold until Day %d" % roundi(occupation.known_safe) if occupation.known_safe >= 0.0 else "Occupied", at,
				Vector2(10, -24), ConsoleTheme.STALE if occupation.known_safe >= 0.0 else ConsoleTheme.HOSTILE, 11)
	if star.outpost_known:
		reach = maxf(reach, 9.0)
		var colony := sim.economy.colony_at(star.id)
		var trouble := colony != null and ColonyCard.trouble(sim, colony) != ""
		draw_rect(Rect2(at - Vector2(9, 9), Vector2(18, 18)),
				ConsoleTheme.STALE if trouble else ConsoleTheme.FRIENDLY, false, 1.2, true)
	if star.survey_known and star.id != 0:
		reach = maxf(reach, 12.0)
		if SurveyCard.worth(star) > 0.0:
			_circle(at, 12.0, Color(ConsoleTheme.SURVEYED, 0.9), 1.6)
		else:
			_circle(at, 12.0, Color(ConsoleTheme.DIM, 0.8), 1.2)
		_draw_marks(star, at + Vector2(0, 21))
	if star.id == selected_star:
		reach = maxf(reach, 16.0)
		_circle(at, 16.0, Color.WHITE, 1.5)
	if star.id == _flashed_star:
		_draw_flash(at, 18.0)
	if not Rect2(Vector2.ZERO, size).has_point(at):
		return
	if star.id == 0 or star.id == selected_star or star.short_name() != star.name or star.survey_known or _zoom > NAMES_ZOOM:
		_names.append([star, at, reach])


# The colony mark is left out: settled stars already have a square around them.
func _draw_marks(star: StarSystem, at: Vector2) -> void:
	var marks := SystemMarks.of(star)
	marks.erase(SystemMarks.Mark.COLONY)
	if sim.fuel and Fuel.is_known_source(sim, star.id):
		marks.append(SystemMarks.Mark.FUEL)
	if marks.is_empty():
		return
	# Names keep clear of the icons.
	var area := Vector2(marks.size() * SystemMarks.SPACING, 12.0)
	_label_areas.append(Rect2(at - area / 2.0, area))
	for i in marks.size():
		SystemMarks.draw_mark(self, marks[i], at + Vector2((i - (marks.size() - 1) / 2.0) * SystemMarks.SPACING, 0))


# Stars grow much more slowly than the space between them.
func _star_scale() -> float:
	return clampf(sqrt(_zoom / 25.0), 0.8, 4.5)


func _raider_at(raider: Raider) -> Vector2:
	return star_position(sim.stars[raider.known_star]) + Vector2(23, 13)


func _contact_at(detachment: Rival.Detachment) -> Vector2:
	return star_position(sim.stars[detachment.known_star]) + Vector2(23, -15 if detachment.kind == Rival.Kind.SCOUT else -27)


func _draw_raider(raider: Raider) -> void:
	var star := sim.stars[raider.known_star]
	var age := roundi(sim.now - raider.known_day)
	var fade := maxf(0.35, 1.0 - age / 200.0)
	var reach := sim.raider_reach(raider)
	if reach > 0.0:
		_draw_ring(_star_place(star.id), reach, Color(ConsoleTheme.HOSTILE, 0.35 * fade), true)
	var at := _raider_at(raider)
	_diamond(at, 8.0, Color(ConsoleTheme.HOSTILE, fade))
	_label(_raider_text(raider), at, Vector2(11, 18), Color("ff8080"), 11)


# A system a rival holds has a diamond in its color, with its tag; one it has claimed, as far
# as headquarters has heard, has a dashed diamond. Returns how far out the marks go, or 0.
func _draw_rival_mark(star: StarSystem, at: Vector2) -> float:
	if sim.rivals == null:
		return 0.0
	var reach := 0.0
	var holder := sim.rivals.by_id(star.rival)
	var claimant := sim.rivals.by_id(star.rival_claim_known)
	if holder:
		var color := Rivals.color(holder)
		var corners := PackedVector2Array([at + Vector2(0, -14), at + Vector2(14, 0), at + Vector2(0, 14),
				at + Vector2(-14, 0), at + Vector2(0, -14)])
		draw_polyline(corners, Color(color, 0.85), 1.4, true)
		if star.id == holder.home:
			_label(holder.tag, at, Vector2(-12 - _text_width(holder.tag, 10), 16), color, 10)
		return 14.0
	# A system the fleet has promised to keep its frigates out of gets a faint ring.
	for rival in sim.rivals.list:
		if rival.pullback_until > sim.now and rival.reach[star.id] <= Rivals.NEAR and star.id != 0:
			reach = 19.0
			draw_arc(at, 19.0, 0.0, TAU, 24, Color(Rivals.color(rival), 0.55), 1.0, true)
	# A claim the council recognizes gets a solid ring in the rival's color; a system the rival
	# recognizes as ours, one in ours.
	if sim.diplomacy:
		var theirs := sim.diplomacy.recognized_theirs(star.id)
		if theirs and theirs.heard >= 0.0:
			reach = 21.0
			draw_arc(at, 21.0, 0.0, TAU, 28, Color(Rivals.color(theirs.rival), 0.7), 1.2, true)
		var ours := sim.diplomacy.recognized_ours(star.id)
		if ours and ours.heard >= 0.0:
			reach = 21.0
			draw_arc(at, 21.0, 0.0, TAU, 28, Color(ConsoleTheme.FRIENDLY, 0.6), 1.2, true)
	# A system a treaty demilitarized gets a dashed ring in the rival's color.
	var treaty := sim.diplomacy.demilitarized(star.id) if sim.diplomacy else null
	if treaty and treaty.heard >= 0.0:
		reach = 21.0
		var ring := Color(Rivals.color(treaty.rival), 0.7)
		for i in 12:
			draw_arc(at, 21.0, i * TAU / 12.0, (i + 0.55) * TAU / 12.0, 4, ring, 1.2, true)
	if claimant:
		reach = maxf(reach, 14.0)
		var color := Color(Rivals.color(claimant), 0.8)
		var corners: Array[Vector2] = [at + Vector2(0, -14), at + Vector2(14, 0), at + Vector2(0, 14), at + Vector2(-14, 0)]
		for i in corners.size():
			draw_dashed_line(corners[i], corners[(i + 1) % corners.size()], color, 1.2, 3.0, true, true)
	return reach


func _draw_rival_contact(detachment: Rival.Detachment) -> void:
	var age := roundi(sim.now - detachment.known_day)
	var fade := maxf(0.35, 1.0 - age / float(CONTACT_FADE_DAYS))
	var color := Rivals.color(detachment.rival) if detachment.known_identified else UNIDENTIFIED
	var at := _contact_at(detachment)
	_diamond(at, 6.0 if detachment.kind == Rival.Kind.SCOUT else 8.0, Color(color, fade))
	_label("%s · %dd old" % [detachment.label().to_upper(), age], at, Vector2(11, 4), Color(color, fade), 11)


func _is_docked_at_sol(ship: Ship) -> bool:
	var state := sim.last_known(ship).state
	return state.star == 0 and state.f <= 0.0 and not state.is_jumping()


func _draw_ship(ship: Ship, named: bool) -> void:
	var known := sim.last_known(ship)
	var age := roundi(sim.now - known.time)
	var fade := maxf(0.45, 1.0 - age / 250.0)
	var at := _ship_at(known.state, ship.id)
	_draw_ship_marker(ship, at, fade)
	if not named or not Rect2(Vector2.ZERO, size).has_point(at):
		return
	# The name goes on the side away from the star.
	var text := ship.name + (" · %dd old" % age if age else "")
	var on_left := not known.state.is_jumping() and at.x < star_position(sim.stars[known.state.star]).x
	_label(text, at, Vector2(-12.0 - _text_width(text, 11) if on_left else 12.0, 4), Color("9feeff"), 11)


func _draw_truth() -> void:
	var color := Color(1, 1, 1, 0.67)
	for ship in sim.ships:
		if ship.alive:
			var at := _ship_at(ship.track.state_at(sim.now), ship.id)
			_circle(at, 5.0, color, 1.0)
			_text(ship.name + " (true)", at + Vector2(8, -6), color, 10)
	for raider in sim.raiders:
		if raider.destroyed:
			continue
		_diamond(_ship_at(raider.track.state_at(sim.now), 5), 5.0, color)
	if sim.rivals:
		for rival in sim.rivals.list:
			for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
				if not detachment.is_home(sim.now):
					var at := _ship_at(detachment.track.state_at(sim.now), 6)
					_diamond(at, 4.0, Color(Rivals.color(rival), 0.8))
					_text("%s, %s (true)" % [detachment.what(), Rival.MISSION_NAMES[detachment.mission]
							if detachment.kind == Rival.Kind.WARSHIPS else "probing"], at + Vector2(8, -6), color, 10)
