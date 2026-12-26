class_name PersonnelTimeline
extends Control
## Who commands what, and until when: one row per officer, or one per ship. A solid bar is a
## course, an outlined one a command. A dashed outline runs on from a command to the end of the
## tour, which a diamond marks.

enum Mode { OFFICERS, SHIPS }

const LEFT := 205.0
const RIGHT := 14.0
const TOP := 8.0
const BOTTOM := 28.0
const ROW := 28.0
const BAR := 20.0
const YEARS_BACK := 2
const YEARS_AHEAD := 3
const COURSE_COLOR := Color("8a6fc4")
const TOUR := float(Roster.TOUR_YEARS * Economy.YEAR)

## Each row: {name, officer or ship, bars}. Each bar: {from, to, tour, color, text, tip, kind},
## where tour is the day the tour ends, or -1 when that is past mattering.
var rows: Array[Dictionary] = []

var _mode: Mode
var _sim: Simulation
var _start := 0.0
var _end := 1.0


func _init(mode := Mode.OFFICERS) -> void:
	_mode = mode
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = " "


func show_roster(sim: Simulation) -> void:
	_sim = sim
	var year := sim.economy.this_year().year
	_start = maxf(0.0, (year - 1 - YEARS_BACK) * Economy.YEAR)
	_end = (year + YEARS_AHEAD) * Economy.YEAR
	rows.clear()
	if _mode == Mode.OFFICERS:
		for officer in PersonnelScreen.in_order(sim):
			rows.append(_officer_row(officer))
	else:
		for ship in sim.ships:
			if Roster.needs_captain(ship):
				rows.append(_ship_row(ship))
	custom_minimum_size.y = TOP + rows.size() * ROW + BOTTOM
	queue_redraw()


func _officer_row(officer: Officer) -> Dictionary:
	var bars: Array[Dictionary] = []
	var free_from := officer.joined
	for posting in officer.postings(_sim.now):
		_add_wait(bars, free_from, posting.from)
		free_from = posting.to
		bars.append(_bar_of(officer, posting, _sim.ships[posting.ship].name if posting.ship >= 0 else "Course"))
	if officer.status == Officer.Status.IDLE:
		_add_wait(bars, officer.idle_since, _sim.now)
	return {"name": "%s %s" % [Officer.RANK_SHORT[officer.rank], officer.name], "officer": officer, "bars": bars}


func _ship_row(ship: Ship) -> Dictionary:
	var bars: Array[Dictionary] = []
	for officer in _sim.roster.officers:
		for posting in officer.postings(_sim.now):
			if posting.status == Officer.Status.COMMAND and posting.ship == ship.id:
				bars.append(_bar_of(officer, posting, officer.name))
	return {"name": ship.name, "ship": ship, "bars": bars}


func _add_wait(bars: Array[Dictionary], from: float, to: float) -> void:
	if to - from >= 1.0:
		bars.append({"kind": "wait", "from": from, "to": to, "tour": -1.0, "color": ConsoleTheme.DIM, "text": "",
				"tip": "Waiting at Sol, Day %d to Day %d" % [from, to]})


func _bar_of(officer: Officer, posting: Officer.Posting, text: String) -> Dictionary:
	if posting.status == Officer.Status.TRAINING:
		var ahead := posting.to > _sim.now
		return {"kind": "course", "from": posting.from, "to": posting.to, "tour": -1.0, "color": COURSE_COLOR,
				"text": "back Day %d" % posting.to if ahead else "",
				"tip": "Course in %s, Day %d to Day %d%s" % [Officer.SKILL_NAMES[posting.studied].to_lower(), posting.from,
						posting.to, "\nBack in %d days" % ceili(posting.to - _sim.now) if ahead else ""]}
	var ship := _sim.ships[posting.ship]
	var current := officer.status == Officer.Status.COMMAND and officer.ship == ship.id and posting.from == officer.took_command
	var tip := "%s commanding %s, " % [officer.name, ship.name]
	if current:
		tip += "%s (%s)\nA %d-year tour ends on Day %d" % ["since Day %d" % posting.from if posting.from >= 0.0 else "since before Day 1",
				Officer.span(_sim.now - posting.from), Roster.TOUR_YEARS, posting.from + TOUR]
	else:
		tip += "Day %d to Day %d (%s)" % [posting.from, posting.to, Officer.span(posting.to - posting.from)]
	return {"kind": "command", "from": posting.from, "to": posting.to, "tour": posting.from + TOUR if current and officer.rank < Officer.Rank.COMMODORE else -1.0,
			"color": MoneyBar.COLORS[ship.role], "text": text, "tip": tip}


func _x(day: float) -> float:
	return LEFT + clampf((day - _start) / (_end - _start), 0.0, 1.0) * (size.x - LEFT - RIGHT)


func _draw() -> void:
	if _sim == null:
		return
	var font := get_theme_font("font", "Label")
	var names := get_theme_font("font", "NameEntry")
	# The sizes the Officers tab uses for names and for the rest.
	var name_size := get_theme_font_size("font_size", "NameEntry")
	var text_size := get_theme_font_size("font_size", "Value")
	var bottom := TOP + rows.size() * ROW
	# Years and quarters.
	var first := roundi(_start / Economy.YEAR)
	var last := roundi(_end / Economy.YEAR)
	for quarter in (last - first) * 4 + 1:
		var x := _x((first + quarter / 4.0) * Economy.YEAR)
		draw_line(Vector2(x, TOP), Vector2(x, bottom),
				ConsoleTheme.LINE if quarter % 4 == 0 else Color(ConsoleTheme.LINE, 0.35))
	for year in range(first, last):
		draw_string(font, Vector2(_x((year + 0.5) * Economy.YEAR) - 30, bottom + 18), "Year %d" % (year + 1),
				HORIZONTAL_ALIGNMENT_CENTER, 60, text_size,
				ConsoleTheme.INK if year + 1 == _sim.economy.this_year().year else ConsoleTheme.DIM)
	for i in rows.size():
		var cy := TOP + (i + 0.5) * ROW
		draw_string(names, Vector2(4, cy + 5), rows[i].name, HORIZONTAL_ALIGNMENT_LEFT, LEFT - 12, name_size, ConsoleTheme.INK)
		for bar: Dictionary in rows[i].bars:
			_draw_bar(font, text_size, bar, cy)
		if rows[i].has("ship") and rows[i].ship.captain < 0:
			draw_string(font, Vector2(_x(_sim.now) + 6, cy + 5), "no captain", HORIZONTAL_ALIGNMENT_LEFT, -1, text_size, ConsoleTheme.HOSTILE)
	draw_dashed_line(Vector2(_x(_sim.now), TOP), Vector2(_x(_sim.now), bottom), ConsoleTheme.CHROME, 1.0, 4.0)


func _draw_bar(font: Font, text_size: int, bar: Dictionary, cy: float) -> void:
	var a := _x(bar.from)
	var b := _x(bar.to)
	if bar.to > _start:
		if bar.kind == "wait":
			draw_line(Vector2(a, cy), Vector2(b, cy), bar.color, 2.0)
		else:
			var rect := Rect2(a, cy - BAR / 2.0, maxf(2.0, b - a - 1.0), BAR)
			draw_rect(rect, bar.color if bar.kind == "course" else BuildPlan.SERVICE_FILL)
			if bar.kind == "command":
				draw_rect(rect, bar.color, false, 1.5)
	var tour: float = bar.tour
	if tour >= _start:
		var t := _x(tour)
		if tour > bar.to:
			for y: float in [cy - BAR / 2.0, cy + BAR / 2.0]:
				draw_dashed_line(Vector2(b, y), Vector2(t, y), bar.color, 1.0, 4.0)
		var c := Vector2(t, cy)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(6, 0), c + Vector2(0, 6), c + Vector2(-6, 0)]),
				ConsoleTheme.STALE)
	# A name goes inside its bar, or else after it if the tour runs on. A return date goes after it.
	if bar.kind == "course" and bar.text:
		draw_string(font, Vector2(b + 6, cy + 5), bar.text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size, ConsoleTheme.INK)
	elif bar.kind == "command" and bar.to > _start:
		var names := get_theme_font("font", "NameEntry")
		var name_size := get_theme_font_size("font_size", "NameEntry") - 1
		var width := names.get_string_size(bar.text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size).x + 10.0
		var at := a if width <= b - a else b
		if at == a or tour > bar.to and width <= _x(tour) - b - 8.0:
			draw_string(names, Vector2(at + 6, cy + 5), bar.text, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size, ConsoleTheme.INK)


func _get_tooltip(at: Vector2) -> String:
	var index := floori((at.y - TOP) / ROW)
	if _sim == null or index < 0 or index >= rows.size():
		return ""
	for bar: Dictionary in rows[index].bars:
		if at.x >= _x(bar.from) - 2.0 and at.x <= maxf(_x(bar.to), _x(bar.tour) if bar.tour >= 0.0 else 0.0) + 6.0:
			return bar.tip
	return ""
