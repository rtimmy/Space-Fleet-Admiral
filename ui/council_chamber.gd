class_name CouncilChamber
extends Control
## The council's seats in a half circle. Color and letter show the faction, and after
## a review the grade each member gave is written under their seat.

const FACTION_COLORS: Array[Color] = [Color("ff8a5c"), Color("7fb2ff"), Color("ffd75e")]
const SEAT_RADIUS := 17.0

var councillors: Array[Councillor] = []
## Each member's grade, or empty when there is nothing to show.
var votes: Array[int] = []


func _init() -> void:
	custom_minimum_size = Vector2(0, 176)


func show_council(members: Array[Councillor], grades: Array[int]) -> void:
	votes = grades
	councillors = members
	queue_redraw()


func _seat(index: int) -> Vector2:
	var angle := PI - PI * (index + 0.5) / councillors.size()
	return Vector2(size.x / 2.0, size.y - 34.0) + Vector2(cos(angle) * 190.0, -sin(angle) * 112.0)


func _draw() -> void:
	var floor_center := Vector2(size.x / 2.0, size.y - 34.0)
	for ring: float in [0.5, 1.24]:
		var arc := PackedVector2Array()
		for i in 49:
			var angle := PI * i / 48.0
			arc.append(floor_center + Vector2(cos(angle) * 190.0, -sin(angle) * 112.0) * ring)
		draw_polyline(arc, ConsoleTheme.LINE, 1.0, true)
	# Where the commander stands.
	draw_circle(floor_center, 4.0, ConsoleTheme.FRIENDLY, true, -1.0, true)
	for i in councillors.size():
		var at := _seat(i)
		var color := FACTION_COLORS[councillors[i].faction]
		draw_circle(at, SEAT_RADIUS, Color(color, 0.2), true, -1.0, true)
		draw_circle(at, SEAT_RADIUS, color, false, 1.5, true)
		_write(Councillor.FACTION_NAMES[councillors[i].faction][0], at + Vector2(0, 5), color, 14)
		if i < votes.size():
			_write(Review.GRADES[votes[i]], at + Vector2(0, SEAT_RADIUS + 15.0), ConsoleTheme.INK, 13)


func _write(text: String, at: Vector2, color: Color, font_size: int) -> void:
	draw_string(ConsoleTheme.MONO_BOLD, at - Vector2(20, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 40, font_size, color)


func _get_tooltip(at: Vector2) -> String:
	for i in councillors.size():
		if _seat(i).distance_to(at) <= SEAT_RADIUS:
			return "%s, %s" % [councillors[i].name, Councillor.FACTION_NAMES[councillors[i].faction]]
	return ""
