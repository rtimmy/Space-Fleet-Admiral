class_name FleetChart
extends Control
## The fleet over the years, by role: money spent on new ships each year as stacked bars,
## or ships in service as stacked areas with the council's frigate goal. Past years and
## this one come from the ledger; the years ahead count ships on order as in service.

enum Mode { PURCHASES, FLEET }

const ROLES: Array[String] = ["frigate", "cargo", "survey", "colony", "envoy", "transport", "tanker"]
const ROLE_NAMES := {"frigate": "Frigates", "cargo": "Cargo transports", "survey": "Survey ships", "colony": "Colony ships",
		"envoy": "Envoy ships", "transport": "Troop transports", "tanker": "Tankers"}
const LEFT := 40.0
const RIGHT := 12.0
const TOP := 22.0
const BOTTOM := 24.0
const PROJECTED_ALPHA := 0.55

var mode := Mode.PURCHASES
var _years: Array[Economy.Year] = []
var _now := 0
## The frigates an open council mandate asks for, or 0.
var _goal := 0


func _init(chart_mode := Mode.PURCHASES) -> void:
	mode = chart_mode
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = " "
	custom_minimum_size.y = 170 if mode == Mode.PURCHASES else 220


func show_years(sim: Simulation, back: int, ahead: int) -> void:
	var economy := sim.economy
	_years.clear()
	_years.assign(economy.ledger.slice(maxi(0, economy.ledger.size() - 1 - back)))
	_now = _years.size() - 1
	_years.append_array(economy.projection(sim, ahead))
	_goal = 0
	for mandate in sim.government.mandates:
		if mandate.kind == Mandate.Kind.FRIGATES and mandate.state == Mandate.State.OPEN:
			_goal = maxi(_goal, mandate.goal)
	_live = economy.fleet_by_role(sim, false)
	_planned = economy.planned_this_year()
	queue_redraw()


# Money planned for new ships later this year, by role.
var _planned := {}


# This year's fleet so far, since the ledger fills it in only when the year ends.
var _live := {}


## The council's frigate goal the chart draws, or 0 when no frigate mandate is open.
func goal() -> int:
	return _goal


func _value(index: int, role: String) -> float:
	var year := _years[index]
	if mode == Mode.PURCHASES:
		return year.ships.get(role, 0.0)
	if index == _now:
		return _live.get(role, 0)
	return year.fleet.get(role, 0)


func _total(index: int) -> float:
	var total := 0.0
	for role in ROLES:
		total += _value(index, role)
	return total


func _top_value() -> float:
	var most := float(_goal) if mode == Mode.FLEET else 0.0
	for i in _years.size():
		most = maxf(most, _total(i))
	var step := _step(most)
	return maxf(step, ceilf((most + 0.01) / step) * step)


static func _step(most: float) -> float:
	return 2.0 if most <= 8.0 else 5.0 if most <= 25.0 else 10.0


func _x(index: float) -> float:
	# Bars need half a slot of room at each end.
	var slot := (size.x - LEFT - RIGHT) / _years.size()
	return LEFT + slot * (index + 0.5)


func _y(value: float) -> float:
	return TOP + (1.0 - value / _top_value()) * (size.y - TOP - BOTTOM)


func _draw() -> void:
	if _years.is_empty():
		return
	var font := get_theme_font("font", "Label")
	var font_size := 12
	var top := _top_value()
	var step := _step(top)
	var value := 0.0
	while value <= top + 0.01:
		draw_line(Vector2(LEFT, _y(value)), Vector2(size.x - RIGHT, _y(value)),
				ConsoleTheme.LINE if value == 0.0 else Color(ConsoleTheme.LINE, 0.5))
		draw_string(font, Vector2(0, _y(value) + 4), "%d" % value, HORIZONTAL_ALIGNMENT_RIGHT, LEFT - 8, font_size, ConsoleTheme.DIM)
		value += step
	for i in _years.size():
		draw_string(font, Vector2(_x(i) - 30, size.y - 6), "Year %d" % _years[i].year, HORIZONTAL_ALIGNMENT_CENTER, 60,
				font_size, ConsoleTheme.INK if i == _now else ConsoleTheme.DIM)
	if mode == Mode.PURCHASES:
		_draw_bars()
	else:
		_draw_areas(font, font_size)

	# Bars for this year are actual; the areas turn to projection at this year.
	var now_x := (_x(_now) + _x(_now + 1)) / 2.0 if mode == Mode.PURCHASES else _x(_now)
	draw_dashed_line(Vector2(now_x, TOP - 14), Vector2(now_x, size.y - BOTTOM), ConsoleTheme.CHROME, 1.0, 4.0)
	draw_string(font, Vector2(now_x - 206, TOP - 4), "Actual", HORIZONTAL_ALIGNMENT_RIGHT, 200, font_size, ConsoleTheme.CHROME)
	draw_string(font, Vector2(now_x + 6, TOP - 4), "Under current orders", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size,
			ConsoleTheme.CHROME)


func _draw_bars() -> void:
	var width := minf(36.0, (size.x - LEFT - RIGHT) / _years.size() * 0.6)
	for i in _years.size():
		var below := 0.0
		for role in ROLES:
			var amount := _value(i, role)
			if amount <= 0.0:
				continue
			var rect := Rect2(_x(i) - width / 2.0, _y(below + amount) + 1.0, width, _y(below) - _y(below + amount) - 2.0)
			draw_rect(rect, MoneyBar.COLORS[role] if not _years[i].projected else Color(MoneyBar.COLORS[role], PROJECTED_ALPHA))
			below += amount
		if i == _now:
			for role in ROLES:
				var amount: float = _planned.get(role, 0.0)
				if amount <= 0.0:
					continue
				var rect := Rect2(_x(i) - width / 2.0, _y(below + amount) + 1.0, width, _y(below) - _y(below + amount) - 2.0)
				draw_rect(rect, Color(MoneyBar.COLORS[role], PROJECTED_ALPHA))
				draw_rect(rect.grow(-0.5), ConsoleTheme.CHROME, false, 1.0)
				below += amount


func _draw_areas(font: Font, font_size: int) -> void:
	var below: Array[float] = []
	below.resize(_years.size())
	below.fill(0.0)
	for role in ROLES:
		var above: Array[float] = []
		for i in _years.size():
			above.append(below[i] + _value(i, role))
		for i in _years.size() - 1:
			var color: Color = MoneyBar.COLORS[role]
			if i >= _now:
				color = Color(color, PROJECTED_ALPHA)
			_band(i, below[i], below[i + 1], above[i], above[i + 1], color)
		below = above
	if _goal > 0:
		_draw_goal(font, font_size)


# The goal counts frigates only, and frigates are the bottom layer: a bracket at this
# year runs from the top of that layer up to the line, so the stack above can't be read
# as meeting it.
func _draw_goal(font: Font, font_size: int) -> void:
	var y := _y(_goal)
	draw_dashed_line(Vector2(LEFT, y), Vector2(size.x - RIGHT, y), ConsoleTheme.INK, 1.0, 3.0)
	var frigates := int(_value(_now, "frigate"))
	var x := _x(_now) - 20.0
	var top := _y(frigates)
	if frigates != _goal:
		# Ink, not amber: it crosses the cargo transport and colony ship layers.
		draw_line(Vector2(x, top), Vector2(x, y), ConsoleTheme.INK, 2.0)
		for end in [top, y]:
			draw_line(Vector2(x - 4, end), Vector2(x + 4, end), ConsoleTheme.INK, 2.0)
	var text := "Council goal: %d frigate%s · %d in service, %s" % [_goal, "" if _goal == 1 else "s", frigates,
			goal_status(_goal, frigates)]
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	# Above the line, on a backing so the layers under it don't hide it.
	var at := Vector2(LEFT + 6, y - 6)
	draw_rect(Rect2(at.x - 4, at.y - font_size, width + 8, font_size + 5), Color(ConsoleTheme.PANEL, 0.85))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ConsoleTheme.INK)


## How far the fleet is from the council's frigate goal, in words.
static func goal_status(wanted: int, in_service: int) -> String:
	if in_service >= wanted:
		return "goal met"
	return "%d short" % (wanted - in_service)


func _band(i: int, low_a: float, low_b: float, high_a: float, high_b: float, color: Color) -> void:
	var points := PackedVector2Array()
	for p in [Vector2(_x(i), _y(high_a)), Vector2(_x(i + 1), _y(high_b)),
			Vector2(_x(i + 1), _y(low_b)), Vector2(_x(i), _y(low_a))]:
		if points.is_empty() or not points[points.size() - 1].is_equal_approx(p):
			points.append(p)
	if points.size() > 1 and points[0].is_equal_approx(points[points.size() - 1]):
		points.remove_at(points.size() - 1)
	if points.size() >= 3:
		draw_colored_polygon(points, color)


func _get_tooltip(at: Vector2) -> String:
	if _years.is_empty():
		return ""
	var slot := (size.x - LEFT - RIGHT) / _years.size()
	var index := clampi(floori((at.x - LEFT) / slot), 0, _years.size() - 1)
	var year := _years[index]
	var when := " (under current orders and plans)" if year.projected else " (so far)" if index == _now else ""
	var lines: Array[String] = ["Year %d%s" % [year.year, when]]
	if mode == Mode.PURCHASES:
		if year.projected and _total(index) <= 0.0:
			lines.append("No ships planned")
		else:
			lines.append("%s on new ships: %.1f" % ["Planned" if year.projected else "Spent", _total(index)])
			for role in ROLES:
				if _value(index, role) > 0.0:
					lines.append("  %s %.1f" % [ROLE_NAMES[role], _value(index, role)])
		if index == _now:
			for role in ROLES:
				if _planned.get(role, 0.0) > 0.0:
					lines.append("  Planned later this year: %s %.1f" % [ROLE_NAMES[role].to_lower(), _planned[role]])
	else:
		lines.append("Ships in service: %d" % _total(index))
		for role in ROLES:
			lines.append("  %s %d" % [ROLE_NAMES[role], _value(index, role)])
		if _goal > 0:
			lines.append("The council wants %d frigate%s: %s" % [_goal, "" if _goal == 1 else "s",
					goal_status(_goal, int(_value(index, "frigate")))])
	return "\n".join(lines)
