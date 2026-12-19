class_name BudgetChart
extends Control
## Upkeep stacked by kind for each year, with the budget as a line on the same scale.
## Past years and this one come from the ledger; the years ahead are projected and drawn
## fainter, with the budget dashed. Upkeep above the budget is shaded red: savings have
## to pay for it, or there is a shortfall.

const LEFT := 40.0
const RIGHT := 12.0
const TOP := 22.0
const BOTTOM := 24.0
const PROJECTED_ALPHA := 0.55

var _years: Array[Economy.Year] = []
## Index of this year in _years.
var _now := 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = " "
	custom_minimum_size.y = 260


## Shows up to back years before this one and ahead after it.
func show_years(economy: Economy, sim: Simulation, back: int, ahead: int) -> void:
	_years.clear()
	_years.assign(economy.ledger.slice(maxi(0, economy.ledger.size() - 1 - back)))
	_now = _years.size() - 1
	_years.append_array(economy.projection(sim, ahead))
	queue_redraw()


func _top_value() -> float:
	var most := 1.0
	for year in _years:
		most = maxf(most, maxf(year.budget, year.total_upkeep()))
	return ceilf(most / 5.0 + 0.2) * 5.0


func _x(index: float) -> float:
	var steps := maxi(1, _years.size() - 1)
	return LEFT + index / steps * (size.x - LEFT - RIGHT)


func _y(value: float) -> float:
	return TOP + (1.0 - value / _top_value()) * (size.y - TOP - BOTTOM)


func _draw() -> void:
	if _years.is_empty():
		return
	var font := get_theme_font("font", "Label")
	var font_size := 12
	var top := _top_value()
	var step := 5.0 if top <= 30.0 else 10.0
	var value := 0.0
	while value <= top + 0.01:
		draw_line(Vector2(LEFT, _y(value)), Vector2(size.x - RIGHT, _y(value)), ConsoleTheme.LINE if value == 0.0 else Color(ConsoleTheme.LINE, 0.5))
		draw_string(font, Vector2(0, _y(value) + 4), "%d" % value, HORIZONTAL_ALIGNMENT_RIGHT, LEFT - 8, font_size, ConsoleTheme.DIM)
		value += step
	for i in _years.size():
		draw_string(font, Vector2(_x(i) - 30, size.y - 6), "Year %d" % _years[i].year, HORIZONTAL_ALIGNMENT_CENTER, 60, font_size,
				ConsoleTheme.INK if i == _now else ConsoleTheme.DIM)

	# Upkeep, stacked, one band of each kind between each pair of years.
	var below: Array[float] = []
	below.resize(_years.size())
	below.fill(0.0)
	for kind in Economy.UPKEEP_KINDS:
		var above: Array[float] = []
		for i in _years.size():
			above.append(below[i] + _years[i].upkeep.get(kind, 0.0))
		for i in _years.size() - 1:
			var color: Color = MoneyBar.COLORS[kind]
			if i >= _now:
				color = Color(color, PROJECTED_ALPHA)
			_band(i, below[i], below[i + 1], above[i], above[i + 1], color)
		below = above
	if _years.size() == 1:
		var h := 0.0
		for kind in Economy.UPKEEP_KINDS:
			var v: float = _years[0].upkeep.get(kind, 0.0)
			draw_rect(Rect2(_x(0) - 10, _y(h + v), 20, _y(h) - _y(h + v)), MoneyBar.COLORS[kind])
			h += v

	# Upkeep above the budget.
	for i in _years.size() - 1:
		var a := below[i] - _years[i].budget
		var b := below[i + 1] - _years[i + 1].budget
		if a > 0.0 or b > 0.0:
			_over(i, a, b)

	# The budget.
	for i in _years.size() - 1:
		var from := Vector2(_x(i), _y(_years[i].budget))
		var to := Vector2(_x(i + 1), _y(_years[i + 1].budget))
		if i >= _now:
			draw_dashed_line(from, to, ConsoleTheme.INK, 2.0, 6.0)
		else:
			draw_line(from, to, ConsoleTheme.INK, 2.0, true)
	draw_string(font, Vector2(_x(0) + 4, _y(_years[0].budget) - 8), "Budget", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ConsoleTheme.INK)

	# Now.
	var now_x := _x(_now)
	draw_dashed_line(Vector2(now_x, TOP - 14), Vector2(now_x, size.y - BOTTOM), ConsoleTheme.CHROME, 1.0, 4.0)
	draw_string(font, Vector2(now_x - 206, TOP - 4), "This year and before", HORIZONTAL_ALIGNMENT_RIGHT, 200, font_size, ConsoleTheme.CHROME)
	if _now < _years.size() - 1:
		draw_string(font, Vector2(now_x + 6, TOP - 4), "Projected", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ConsoleTheme.CHROME)


# A band from year i to i + 1, between two heights at each end.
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


# Shades where upkeep is above the budget between year i and i + 1. a and b are how far
# above it is at each end.
func _over(i: int, a: float, b: float) -> void:
	var start := 0.0
	var finish := 1.0
	if a <= 0.0:
		start = a / (a - b)
	elif b <= 0.0:
		finish = a / (a - b)
	var points := PackedVector2Array()
	for t in [start, finish]:
		var budget_at: float = lerpf(_years[i].budget, _years[i + 1].budget, t)
		var over: float = maxf(0.0, lerpf(a, b, t))
		points.append(Vector2(lerpf(_x(i), _x(i + 1), t), _y(budget_at + over)))
	for t in [finish, start]:
		var budget_at: float = lerpf(_years[i].budget, _years[i + 1].budget, t)
		points.append(Vector2(lerpf(_x(i), _x(i + 1), t), _y(budget_at)))
	var unique := PackedVector2Array()
	for p in points:
		if unique.is_empty() or not unique[unique.size() - 1].is_equal_approx(p):
			unique.append(p)
	if unique.size() >= 3:
		draw_colored_polygon(unique, Color(ConsoleTheme.HOSTILE, 0.7))


func _get_tooltip(at: Vector2) -> String:
	if _years.is_empty():
		return ""
	var steps := maxi(1, _years.size() - 1)
	var index := clampi(roundi((at.x - LEFT) / (size.x - LEFT - RIGHT) * steps), 0, _years.size() - 1)
	var year := _years[index]
	var upkeep := year.total_upkeep()
	var lines: Array[String] = ["Year %d%s" % [year.year, " (projected)" if year.projected else " (this year)" if index == _now else ""]]
	lines.append("Budget %.1f%s" % [year.budget, " after repaying %.1f" % year.repaid if year.repaid > 0.005 else ""])
	lines.append("Upkeep %.1f, %d%% of the budget" % [upkeep, roundi(upkeep / maxf(year.budget, 0.01) * 100.0)])
	for kind in Economy.UPKEEP_KINDS:
		if year.upkeep.get(kind, 0.0) > 0.005:
			lines.append("  %s %.1f" % [BudgetScreen._short_name(kind), year.upkeep[kind]])
	if upkeep > year.budget:
		lines.append("Upkeep is %.1f over the budget: savings must cover it, or the fleet is short." % (upkeep - year.budget))
	else:
		lines.append("%.1f of the budget left after upkeep" % (year.budget - upkeep))
	return "\n".join(lines)
