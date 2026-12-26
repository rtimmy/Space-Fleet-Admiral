class_name TourMark
extends HBoxContainer
## A line on a ship's card when its captain is due to rotate out. The diamond is the one that marks
## the end of a tour in the personnel report: an outline in the last months, and solid once it is over.

const SIZE := 6.0

var _diamond := Control.new()
var _label := Label.new()
var _over := false


func _init() -> void:
	visible = false
	add_theme_constant_override("separation", 6)
	_diamond.custom_minimum_size = Vector2(SIZE * 2.0, SIZE * 2.0)
	_diamond.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_diamond.draw.connect(_draw_diamond)
	add_child(_diamond)
	_label.theme_type_variation = "Value"
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_label)


func show_tour(sim: Simulation, ship: Ship) -> void:
	var captain := sim.roster.captain_of(ship)
	visible = captain != null and captain.is_due_to_rotate(sim.now)
	if not visible:
		return
	_over = captain.is_overdue(sim.now)
	if _over:
		_label.text = "Tour over: change captain " + ("now" if Roster.is_open(sim, ship) else "at Sol")
	else:
		var days := ceili(captain.tour_end() - sim.now)
		_label.text = "Captain's tour ends in %d day%s" % [days, "" if days == 1 else "s"]
	_label.add_theme_color_override("font_color", ConsoleTheme.STALE if _over else ConsoleTheme.DIM)
	_diamond.queue_redraw()


func _draw_diamond() -> void:
	var points := PackedVector2Array([Vector2(SIZE, 0), Vector2(SIZE * 2.0, SIZE), Vector2(SIZE, SIZE * 2.0), Vector2(0, SIZE)])
	if _over:
		_diamond.draw_colored_polygon(points, ConsoleTheme.STALE)
	else:
		points.append(points[0])
		_diamond.draw_polyline(points, ConsoleTheme.STALE, 1.5)
