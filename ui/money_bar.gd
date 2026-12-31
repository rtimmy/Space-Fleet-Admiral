class_name MoneyBar
extends Control
## One bar the length of everything the fleet has to spend this year, in the order of the
## pots it comes from: O&M (upkeep by kind, repairs, ships brought back, what is left of
## it), then Personnel, then Procurement and savings (ships ordered, planned builds, what is
## left to build with). Upkeep still unpaid is shaded red at the end of the upkeep.

signal pressed

## Each kind of upkeep, and each kind of spending, keeps its colour in every budget chart.
const COLORS := {
	"frigate": Color("338ced"), "freighter": Color("e76624"), "survey": Color("00a888"),
	"colony": Color("d28e05"), "holding": Color("e24d8b"), "envoy": Color("9887ef"),
	"transport": Color("8a8f1f"), "tanker": Color("b0673f"), "depot": Color("4fa3a0"), "corvette": Color("a3b8d9"),
	"ships": Color("5b7fa3"), "repairs": Color("3f5f80"), "other": Color("2f4a66"),
	"left": Color("0f2236"), "planned": Color("1c3a5a"), "unpaid": ConsoleTheme.HOSTILE,
	"personnel": Color("8a6fc4"), "agents": Color("2f8f9d"), "om_left": Color("16293b"),
}
const NAMES := {
	"frigate": "Upkeep: frigates", "freighter": "Upkeep: freighters", "survey": "Upkeep: survey ships",
	"colony": "Upkeep: colony ships", "holding": "Upkeep: colonies held", "envoy": "Upkeep: envoy ships",
	"transport": "Upkeep: troop transports", "tanker": "Upkeep: tankers", "depot": "Upkeep: fuel depots", "corvette": "Upkeep: corvettes",
	"ships": "New ships ordered",
	"repairs": "Repairs and torpedoes", "other": "Ships brought back into service",
	"left": "Left to build with", "planned": "Planned builds later this year", "unpaid": "Upkeep still unpaid",
	"personnel": "Personnel", "agents": "Intelligence", "om_left": "O&M left for repairs and torpedoes",
}
const GAP := 2.0

## [kind, amount], in order along the bar.
var segments: Array = []
var _total := 0.0
var _unpaid := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Godot asks _get_tooltip only when there is some tooltip.
	tooltip_text = " "


## Shows a year's money. left is what remains now, unpaid the shortfall, and planned
## what planned builds later this year would take out of what is left.
func show_year(year: Economy.Year, left: float, unpaid: float, planned := 0.0, om_left := 0.0) -> void:
	segments.clear()
	for kind in Economy.UPKEEP_KINDS:
		segments.append([kind, year.upkeep.get(kind, 0.0)])
	segments.append(["repairs", year.repairs])
	segments.append(["other", year.other])
	segments.append(["om_left", om_left])
	segments.append(["personnel", year.personnel])
	segments.append(["ships", year.total_ships() + year.shipyards + year.depots + year.corvettes])
	segments.append(["agents", year.intelligence])
	segments.append(["planned", minf(planned, left)])
	segments.append(["left", left - minf(planned, left)])
	segments = segments.filter(func(s: Array) -> bool: return s[1] > 0.005)
	_unpaid = unpaid
	_total = 0.0
	for segment in segments:
		_total += segment[1]
	queue_redraw()


func _draw() -> void:
	if _total <= 0.0:
		return
	var width := size.x - GAP * (segments.size() - 1)
	var x := 0.0
	for segment in segments:
		var w: float = maxf(1.0, width * segment[1] / _total)
		var rect := Rect2(x, 0.0, w, size.y)
		draw_rect(rect, COLORS[segment[0]])
		if segment[0] == "left" or segment[0] == "om_left":
			draw_rect(rect.grow(-0.5), ConsoleTheme.LINE, false, 1.0)
		elif segment[0] == "planned":
			draw_rect(rect.grow(-0.5), ConsoleTheme.CHROME, false, 1.0)
		x += w + GAP
	if _unpaid > 0.0:
		var start := _upkeep_end() - width * _unpaid / _total
		draw_rect(Rect2(start, 0.0, _upkeep_end() - start, size.y), Color(ConsoleTheme.HOSTILE, 0.75))


# Where the upkeep segments end.
func _upkeep_end() -> float:
	var width := size.x - GAP * (segments.size() - 1)
	var x := 0.0
	for segment in segments:
		if not segment[0] in Economy.UPKEEP_KINDS:
			break
		x += maxf(1.0, width * segment[1] / _total) + GAP
	return x - GAP


func _get_tooltip(at: Vector2) -> String:
	var segment := segment_at(at.x)
	if segment.is_empty():
		return ""
	var width := size.x - GAP * (segments.size() - 1)
	if _unpaid > 0.0 and at.x <= _upkeep_end() and at.x >= _upkeep_end() - width * _unpaid / _total:
		return "Upkeep still unpaid: %.1f. Lay up ships or ask the council to cover it." % _unpaid
	return "%s: %.1f (%d%% of %.1f)" % [NAMES[segment[0]], segment[1], roundi(segment[1] / _total * 100.0), _total]


## The segment under a point along the bar, or [].
func segment_at(x: float) -> Array:
	if _total <= 0.0:
		return []
	var width := size.x - GAP * (segments.size() - 1)
	var start := 0.0
	for segment in segments:
		var w: float = maxf(1.0, width * segment[1] / _total)
		if x < start + w + GAP:
			return segment
		start += w + GAP
	return segments.back()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit()
