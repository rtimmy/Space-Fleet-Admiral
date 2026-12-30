class_name MandateIcon
extends Control
## A small line drawing for each heading a mandate can have, in the console's own color, or in the
## color of the outcome once the mandate is settled. Decisions that aren't about a rival have one too;
## the rest show the rival's emblem.

const SIDE := 28.0
const STROKE := 1.6

## What each heading looks like. The drawings fit within 11 of the center.
static var DRAWINGS := {
	"Exploration": _compass, "Living space": _ringed_planet, "Stability": _scales, "Resources": _cogwheel,
	"Expansion": _arrows, "Security": _shield, "Prestige": _medal, "Deterrence": _flag, "Intelligence": _eye,
	"Diplomacy": _speech, "Readiness": _tick, "Training": _target, "Basing": _anchor,
	"Lost colonies": _ringed_planet, "Conquest": _landing, "Fuel": _drop,
}
static var DECISIONS := {"Uprising": _flame, "Petition": _document, "Statement": _microphone, "Election": _ballot_box}

var heading := "":
	set(value):
		if value != heading:
			heading = value
			queue_redraw()
## Clear for the console's color.
var tint := Color.TRANSPARENT:
	set(value):
		if value != tint:
			tint = value
			queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE)
	size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw() -> void:
	var drawing: Variant = DRAWINGS.get(heading, DECISIONS.get(heading))
	if drawing:
		draw_set_transform(size / 2.0)
		drawing.call(self, ConsoleTheme.chrome if tint == Color.TRANSPARENT else tint)


static func _line(on: CanvasItem, color: Color, points: Array, closed := false) -> void:
	var packed := PackedVector2Array(points)
	if closed:
		packed.append(points[0])
	on.draw_polyline(packed, color, STROKE, true)


static func _ring(on: CanvasItem, color: Color, at: Vector2, radius: float, from := 0.0, to := TAU) -> void:
	on.draw_arc(at, radius, from, to, 32, color, STROKE, true)


static func _dot(on: CanvasItem, color: Color, at: Vector2, radius: float) -> void:
	on.draw_circle(at, radius, color, true, -1.0, true)


# Part of a tilted ellipse.
static func _orbit(on: CanvasItem, color: Color, from: float, to: float) -> void:
	var points := []
	for i in 25:
		var angle := lerpf(from, to, i / 24.0)
		points.append(Vector2(cos(angle) * 11.5, sin(angle) * 3.6).rotated(-0.35))
	_line(on, color, points)


static func _compass(on: CanvasItem, color: Color) -> void:
	_ring(on, color, Vector2.ZERO, 10.0)
	on.draw_colored_polygon(PackedVector2Array([Vector2(5, -5), Vector2(2, 2), Vector2(-2, -2)]), color)
	_line(on, color, [Vector2(-2, -2), Vector2(-5, 5), Vector2(2, 2)])


static func _ringed_planet(on: CanvasItem, color: Color) -> void:
	_dot(on, color, Vector2.ZERO, 6.0)
	# The far side of the ring is hidden by the planet, and the near side stands clear of it.
	_orbit(on, color, PI, PI * 1.32)
	_orbit(on, color, PI * 1.68, TAU)
	on.draw_set_transform(on.size / 2.0 + Vector2(0, 0.8))
	_orbit(on, ConsoleTheme.panel, 0.25, PI - 0.25)
	on.draw_set_transform(on.size / 2.0)
	_orbit(on, color, 0.0, PI)


static func _scales(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(0, -10), Vector2(0, 9)])
	_line(on, color, [Vector2(-5, 9.5), Vector2(5, 9.5)])
	_line(on, color, [Vector2(-8, -7), Vector2(8, -7)])
	for side: float in [-7.0, 7.0]:
		_line(on, color, [Vector2(side - 3.5, 2), Vector2(side, -7), Vector2(side + 3.5, 2)])
		_ring(on, color, Vector2(side, 2), 3.5, 0.0, PI)


static func _cogwheel(on: CanvasItem, color: Color) -> void:
	var points := []
	for tooth in 8:
		for corner: Array in [[-0.29, 7.4], [-0.17, 10.6], [0.17, 10.6], [0.29, 7.4]]:
			points.append(Vector2.from_angle(tooth * TAU / 8.0 + corner[0]) * corner[1])
	_line(on, color, points, true)
	_ring(on, color, Vector2.ZERO, 3.2)


static func _arrows(on: CanvasItem, color: Color) -> void:
	_dot(on, color, Vector2.ZERO, 2.2)
	for i in 4:
		var turn := PI / 4.0 + i * PI / 2.0
		_line(on, color, [Vector2(4.5, 0).rotated(turn), Vector2(11, 0).rotated(turn)])
		_line(on, color, [Vector2(7.5, -3.5).rotated(turn), Vector2(11, 0).rotated(turn), Vector2(7.5, 3.5).rotated(turn)])


static func _shield(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(0, -10.5), Vector2(8.5, -7), Vector2(8.5, 0), Vector2(5.5, 6), Vector2(0, 10.5),
			Vector2(-5.5, 6), Vector2(-8.5, 0), Vector2(-8.5, -7)], true)
	on.draw_colored_polygon(PackedVector2Array([Vector2(0, -7), Vector2(0, 7), Vector2(-3.5, 4), Vector2(-5.5, -0.5),
			Vector2(-5.5, -5)]), color)


static func _medal(on: CanvasItem, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(Vector2(0, 0.8) + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (11.0 if i % 2 == 0 else 4.6))
	on.draw_colored_polygon(points, color)


static func _flag(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(-7, -10.5), Vector2(-7, 10.5)])
	on.draw_colored_polygon(PackedVector2Array([Vector2(-6.5, -9.5), Vector2(9, -9.5), Vector2(5, -4), Vector2(9, 1.5),
			Vector2(-6.5, 1.5)]), color)


static func _eye(on: CanvasItem, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var lid := []
		for i in 17:
			var across := lerpf(-1.0, 1.0, i / 16.0)
			lid.append(Vector2(across * 11.0, side * 6.8 * (1.0 - across * across)))
		_line(on, color, lid)
	_dot(on, color, Vector2.ZERO, 3.4)


# Two speech bubbles, one answering the other.
static func _speech(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(-10.5, -10), Vector2(4, -10), Vector2(4, -2), Vector2(-5, -2), Vector2(-8, 1.5),
			Vector2(-8, -2), Vector2(-10.5, -2)], true)
	on.draw_colored_polygon(PackedVector2Array([Vector2(-3.5, 0.8), Vector2(11, 0.8), Vector2(11, 8), Vector2(8.5, 8),
			Vector2(8.5, 11.5), Vector2(5, 8), Vector2(-3.5, 8)]), color)


static func _tick(on: CanvasItem, color: Color) -> void:
	_ring(on, color, Vector2.ZERO, 10.0)
	on.draw_polyline(PackedVector2Array([Vector2(-4.8, 0.3), Vector2(-1.3, 4), Vector2(5, -3.8)]), color, 2.4, true)


static func _target(on: CanvasItem, color: Color) -> void:
	_ring(on, color, Vector2.ZERO, 8.0)
	_dot(on, color, Vector2.ZERO, 2.4)
	for i in 4:
		_line(on, color, [Vector2(5, 0).rotated(i * PI / 2.0), Vector2(11.5, 0).rotated(i * PI / 2.0)])


static func _anchor(on: CanvasItem, color: Color) -> void:
	_ring(on, color, Vector2(0, -8), 2.5)
	_line(on, color, [Vector2(0, -5.5), Vector2(0, 10)])
	_line(on, color, [Vector2(-5, -2), Vector2(5, -2)])
	_ring(on, color, Vector2(0, 1), 9.0, 0.12, PI - 0.12)
	for side: float in [-1.0, 1.0]:
		_line(on, color, [Vector2(side * 11, 4.5), Vector2(side * 9, 1), Vector2(side * 5.8, 3.8)])


# An arrow coming down on a world.
static func _landing(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(0, -11), Vector2(0, -0.5)])
	_line(on, color, [Vector2(-4, -4.5), Vector2(0, -0.5), Vector2(4, -4.5)])
	_ring(on, color, Vector2(0, 16), 13.0, PI + 0.6, TAU - 0.6)


static func _flame(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(1, -11), Vector2(2, -6.5), Vector2(6, -2.5), Vector2(8, 2), Vector2(7, 6.5), Vector2(3.5, 9.8),
			Vector2(-3.5, 9.8), Vector2(-7, 6.5), Vector2(-8, 2), Vector2(-6, -3), Vector2(-3.5, -0.5), Vector2(-2.5, -6)], true)
	on.draw_colored_polygon(PackedVector2Array([Vector2(0.5, -1.5), Vector2(3.8, 3), Vector2(3.4, 6), Vector2(0, 8),
			Vector2(-3.4, 6), Vector2(-3.6, 3.4)]), color)


# The drop that marks fuel on the map.
static func _drop(on: CanvasItem, color: Color) -> void:
	var points := [Vector2(0, -11)]
	for i in 17:
		points.append(Vector2(0, 3) + Vector2.from_angle(lerpf(-0.45, PI + 0.45, i / 16.0)) * 7.4)
	_line(on, color, points, true)
	_dot(on, color, Vector2(0, 4), 3.0)


# A page of writing with a seal at the foot.
static func _document(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(-7.5, -10.5), Vector2(3.5, -10.5), Vector2(7.5, -6.5), Vector2(7.5, 10.5), Vector2(-7.5, 10.5)], true)
	for y: float in [-5.0, -1.0]:
		_line(on, color, [Vector2(-4, y), Vector2(4, y)])
	_dot(on, color, Vector2(2.8, 5.2), 2.7)


static func _microphone(on: CanvasItem, color: Color) -> void:
	_dot(on, color, Vector2(0, -7), 3.8)
	on.draw_rect(Rect2(-3.8, -7, 7.6, 6), color)
	_dot(on, color, Vector2(0, -1), 3.8)
	_ring(on, color, Vector2(0, -1), 7.2, 0.0, PI)
	_line(on, color, [Vector2(0, 6.2), Vector2(0, 10)])
	_line(on, color, [Vector2(-4.5, 10.3), Vector2(4.5, 10.3)])


# A vote going into the slot of a box.
static func _ballot_box(on: CanvasItem, color: Color) -> void:
	_line(on, color, [Vector2(-9.5, 1), Vector2(9.5, 1), Vector2(9.5, 10.5), Vector2(-9.5, 10.5)], true)
	on.draw_colored_polygon(PackedVector2Array([Vector2(-4.5, -10.5), Vector2(4.5, -10.5), Vector2(4.5, -1.2), Vector2(-4.5, -1.2)]), color)
	_line(on, color, [Vector2(-4, 5), Vector2(4, 5)])
