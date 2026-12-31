class_name BuildPlan
extends Control
## The build and sustainment plan: one row per ship, grouped by role. A solid bar is
## construction, an arrow is the ship in service, and a dashed outline is a build the
## Admiral has planned but not ordered. Planned builds can be dragged to another day, or
## removed with a right-click. Diamonds mark readiness commitments falling due.

## A plan was moved or removed.
signal changed

const LEFT := 165.0
const RIGHT := 14.0
const TOP := 8.0
const BOTTOM := 28.0
const ROW := 26.0
const BAR := 15.0
const YEARS_BACK := 2
const YEARS_AHEAD := 3
## Planned builds move in steps of this many days.
const SNAP := 10
const BUILD_COLOR := Color("3a6f9f")
const SERVICE_FILL := Color("12263b")

var _sim: Simulation
## Each row: {kind: "header" | "ship" | "order" | "plan", role, name, and ship, order or plan}.
var _rows: Array[Dictionary] = []
var _start := 0.0
var _end := 1.0
var _gaps := {}
var _dragging: Economy.Plan
var _grab := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = " "


func show_plan(sim: Simulation) -> void:
	if sim != _sim:
		_dragging = null
	_sim = sim
	var economy := sim.economy
	var year := economy.this_year().year
	_start = maxf(0.0, (year - 1 - YEARS_BACK) * Economy.YEAR)
	_end = (year + YEARS_AHEAD) * Economy.YEAR
	_gaps = economy.plan_gaps(sim, YEARS_AHEAD)
	_rows.clear()
	for role in FleetChart.ROLES:
		_rows.append({"kind": "header", "role": role, "name": FleetChart.ROLE_NAMES[role]})
		var ships := sim.ships.filter(func(s: Ship) -> bool:
			return s.role == role and not (s.gone and s.gone_day < _start))
		ships.sort_custom(func(a: Ship, b: Ship) -> bool: return a.ready_day < b.ready_day)
		for ship: Ship in ships:
			_rows.append({"kind": "ship", "role": role, "name": ship.name, "ship": ship})
		for order in economy.building():
			if order.role == role:
				_rows.append({"kind": "order", "role": role, "name": order.ship_name, "order": order})
		for plan in economy.plans:
			if plan.role == role:
				_rows.append({"kind": "plan", "role": role, "name": "Planned", "plan": plan})
	custom_minimum_size.y = TOP + _rows.size() * ROW + BOTTOM
	queue_redraw()


func _x(day: float) -> float:
	return LEFT + clampf((day - _start) / (_end - _start), 0.0, 1.0) * (size.x - LEFT - RIGHT)


func _day_at(x: float) -> float:
	return _start + (x - LEFT) / (size.x - LEFT - RIGHT) * (_end - _start)


func _row_at(y: float) -> int:
	return floori((y - TOP) / ROW)


func _draw() -> void:
	if _sim == null:
		return
	var font := get_theme_font("font", "Label")
	var names := get_theme_font("font", "NameEntry")
	# The sizes the personnel report uses.
	var name_size := get_theme_font_size("font_size", "NameEntry")
	var text_size := get_theme_font_size("font_size", "Value")
	var bottom := TOP + _rows.size() * ROW
	# Years and quarters.
	var day := ceilf(_start / 91.25) * 91.25
	while day <= _end + 1.0:
		var year_start := is_equal_approx(fmod(day, Economy.YEAR), 0.0) or fmod(day, Economy.YEAR) > Economy.YEAR - 1.0
		draw_line(Vector2(_x(day), TOP), Vector2(_x(day), bottom),
				ConsoleTheme.LINE if year_start else Color(ConsoleTheme.LINE, 0.35))
		day += 91.25
	var year := floori(_start / Economy.YEAR) + 1
	while (year - 1) * Economy.YEAR < _end:
		var mid := ((year - 1) + 0.5) * Economy.YEAR
		draw_string(font, Vector2(_x(mid) - 30, size.y - 8), "Year %d" % year, HORIZONTAL_ALIGNMENT_CENTER, 60, text_size,
				ConsoleTheme.INK if year == _sim.economy.this_year().year else ConsoleTheme.DIM)
		year += 1

	for i in _rows.size():
		var row := _rows[i]
		var cy := TOP + i * ROW + ROW / 2.0
		if row.kind == "header":
			draw_string(font, Vector2(4, cy + 5), row.name, HORIZONTAL_ALIGNMENT_LEFT, LEFT - 8, name_size, ConsoleTheme.CHROME)
			draw_line(Vector2(LEFT, cy + ROW / 2.0 - 1), Vector2(size.x - RIGHT, cy + ROW / 2.0 - 1), Color(ConsoleTheme.LINE, 0.6))
			continue
		var color: Color = MoneyBar.COLORS[row.role]
		draw_string(names, Vector2(12, cy + 5), row.name, HORIZONTAL_ALIGNMENT_RIGHT, LEFT - 20, name_size,
				ConsoleTheme.DIM if row.kind == "plan" else ConsoleTheme.INK)
		match row.kind:
			"ship":
				var ship: Ship = row.ship
				if ship.ordered_day >= 0.0:
					_bar(ship.ordered_day, ship.ready_day, cy, BUILD_COLOR, false)
				var until := ship.gone_day if ship.gone else _end
				_arrow(ship.ready_day, until, cy, Color(color, 0.45) if ship.laid_up else color, false, not ship.gone)
				if ship.laid_up:
					draw_string(font, Vector2(_x(_sim.now) + 6, cy + 5), "laid up", HORIZONTAL_ALIGNMENT_LEFT, -1, text_size, ConsoleTheme.DIM)
			"order":
				var order: Economy.Construction = row.order
				_bar(order.ready_day - order.days, order.ready_day, cy, BUILD_COLOR, false)
				_arrow(order.ready_day, _end, cy, color, false, true)
			"plan":
				var plan: Economy.Plan = row.plan
				var short: float = _gaps.get(plan, 0.0)
				var edge := ConsoleTheme.HOSTILE if short > 0.0 else ConsoleTheme.CHROME
				var ready := plan.day + float(_sim.economy.build_days(plan.role))
				_bar(plan.day, ready, cy, edge, true)
				_arrow(ready, _end, cy, color, true, true)

	# Commitments falling due.
	for commitment in _sim.readiness.commitments:
		if commitment.state != Readiness.Kept.OPEN:
			continue
		var index := _commitment_row(commitment)
		if index >= 0:
			var c := Vector2(_x(commitment.due), TOP + index * ROW + ROW / 2.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(6, 0), c + Vector2(0, 6), c + Vector2(-6, 0)]),
					ConsoleTheme.STALE)

	var now_x := _x(_sim.now)
	draw_dashed_line(Vector2(now_x, TOP), Vector2(now_x, bottom), ConsoleTheme.CHROME, 1.0, 4.0)


func _bar(from: float, to: float, cy: float, color: Color, dashed: bool) -> void:
	var rect := Rect2(_x(from), cy - BAR / 2.0, maxf(2.0, _x(to) - _x(from)), BAR)
	if dashed:
		_dashed_rect(rect, color)
	else:
		draw_rect(rect, color)


# A ship in service: a band ending in a point, or cut off square when it runs past the end.
func _arrow(from: float, to: float, cy: float, color: Color, dashed: bool, open_end: bool) -> void:
	var a := _x(from) + 1.0
	var b := _x(to)
	if b - a < 3.0:
		return
	var tip := minf(8.0, b - a) if open_end else 0.0
	var h := BAR / 2.0
	var points := PackedVector2Array([Vector2(a, cy - h), Vector2(b - tip, cy - h), Vector2(b, cy),
			Vector2(b - tip, cy + h), Vector2(a, cy + h)])
	if not dashed:
		draw_colored_polygon(points, SERVICE_FILL)
	points.append(points[0])
	if dashed:
		for i in points.size() - 1:
			draw_dashed_line(points[i], points[i + 1], color, 1.0, 4.0)
	else:
		draw_polyline(points, color, 1.5)


func _dashed_rect(rect: Rect2, color: Color) -> void:
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y), rect.position]
	for i in 4:
		draw_dashed_line(corners[i], corners[i + 1], color, 1.5, 4.0)


# The row a commitment belongs on: its ship's, or the frigates' heading.
func _commitment_row(commitment: Readiness.Commitment) -> int:
	for i in _rows.size():
		var row := _rows[i]
		if commitment.ship >= 0 and row.kind == "ship" and row.ship.id == commitment.ship:
			return i
		if commitment.ship < 0 and row.kind == "header" and row.role == "frigate":
			return i
	return -1


func _plan_at(at: Vector2) -> Economy.Plan:
	var index := _row_at(at.y)
	if index < 0 or index >= _rows.size() or _rows[index].kind != "plan":
		return null
	var plan: Economy.Plan = _rows[index].plan
	var ready := plan.day + float(_sim.economy.build_days(plan.role))
	return plan if at.x >= _x(plan.day) - 4.0 and at.x <= _x(ready) + 4.0 else null


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
			_dragging = _plan_at(button.position)
			if _dragging:
				_grab = _day_at(button.position.x) - _dragging.day
				accept_event()
		elif not button.pressed and button.button_index == MOUSE_BUTTON_LEFT and _dragging:
			_dragging = null
			changed.emit()
			accept_event()
		elif button.pressed and button.button_index == MOUSE_BUTTON_RIGHT:
			var plan := _plan_at(button.position)
			if plan:
				_sim.economy.cancel_plan(plan)
				changed.emit()
				accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var day := roundf((_day_at(event.position.x) - _grab) / SNAP) * SNAP
		_sim.economy.move_plan(_sim, _dragging, clampf(day, _sim.now, _end - 1.0))
		_gaps = _sim.economy.plan_gaps(_sim, YEARS_AHEAD)
		queue_redraw()
		accept_event()


func _get_tooltip(at: Vector2) -> String:
	var index := _row_at(at.y)
	if _sim == null or index < 0 or index >= _rows.size():
		return ""
	var row := _rows[index]
	var day := _day_at(at.x)
	for commitment in _sim.readiness.commitments:
		if commitment.state == Readiness.Kept.OPEN and _commitment_row(commitment) == index \
				and absf(_x(commitment.due) - at.x) < 8.0:
			return "Commitment due Day %d: %s" % [commitment.due, commitment.fix]
	var type: Dictionary = Economy.SHIP_TYPES[row.role]
	match row.kind:
		"header":
			return "%s: cost %s, %d days to build, upkeep %d a year" % [row.name, String.num(_sim.economy.cost(row.role), 1),
					_sim.economy.build_days(row.role), type.upkeep]
		"ship":
			var ship: Ship = row.ship
			var text := ship.name
			if ship.ordered_day >= 0.0:
				text += "\nBuilt Day %d to Day %d" % [ship.ordered_day, ship.ready_day]
			if ship.gone:
				text += "\nLost or used up: news reached headquarters on Day %d" % ship.gone_day
			elif ship.laid_up:
				text += "\nLaid up at Sol: no upkeep"
			else:
				text += "\nIn service, upkeep %d a year" % type.upkeep
			return text
		"order":
			var order: Economy.Construction = row.order
			return "%s, being built: ready Day %d\nUpkeep %d a year from the first new year it is in service" % [
					order.ship_name, order.ready_day, type.upkeep]
		"plan":
			var plan: Economy.Plan = row.plan
			var text := "Planned %s: ordered Day %d (Year %d), ready Day %d. Costs %d, then upkeep %d a year." % [
					Ship.type_name(row.role), plan.day, floori(plan.day / float(Economy.YEAR)) + 1, plan.day + type.days, type.cost, type.upkeep]
			var short: float = _gaps.get(plan, 0.0)
			if short > 0.0:
				text += "\nThe staff expect to be %.1f short on that day: it would wait for money." % short
			elif not _gaps.has(plan):
				text += "\nToo far ahead for the staff to say whether there will be money."
			return text + "\nDrag to move it; right-click to remove it."
	return ""
