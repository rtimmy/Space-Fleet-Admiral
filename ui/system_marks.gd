class_name SystemMarks
extends Control
## Small icons for what is worth having in a system. The map and the survey list
## draw the same ones, always from what headquarters knows.

enum Mark { GOOD_WORLD, MARGINAL_WORLD, EXOTIC, STRATEGIC, COLONY, FUEL, IRIDIUM }

const NAMES := {
	Mark.GOOD_WORLD: "good world", Mark.MARGINAL_WORLD: "marginal world",
	Mark.EXOTIC: "exotic resources", Mark.STRATEGIC: "strategic resources", Mark.COLONY: "colony",
	Mark.FUEL: "ships refuel here", Mark.IRIDIUM: "belt rich in iridium",
}
const RADIUS := 4.5
const SPACING := 14.0

var marks: Array[Mark] = []:
	set(value):
		if value == marks:
			return
		marks = value
		custom_minimum_size = Vector2(marks.size() * SPACING, 14.0)
		queue_redraw()


static func of(star: StarSystem) -> Array[Mark]:
	var result: Array[Mark] = []
	if star.survey_known:
		match star.world:
			"good":
				result.append(Mark.GOOD_WORLD)
			"marginal":
				result.append(Mark.MARGINAL_WORLD)
		match star.resources:
			"exotic":
				result.append(Mark.EXOTIC)
			"strategic":
				result.append(Mark.STRATEGIC)
		if star.rich_belt():
			result.append(Mark.IRIDIUM)
	if star.outpost_known:
		result.append(Mark.COLONY)
	return result


## Filled shapes are the best kind, outlines the second best.
static func draw_mark(canvas: CanvasItem, mark: Mark, at: Vector2) -> void:
	match mark:
		Mark.GOOD_WORLD:
			canvas.draw_circle(at, RADIUS, ConsoleTheme.SURVEYED, true, -1.0, true)
		Mark.MARGINAL_WORLD:
			canvas.draw_arc(at, RADIUS - 0.5, 0.0, TAU, 24, ConsoleTheme.SURVEYED, 1.4, true)
		Mark.EXOTIC, Mark.STRATEGIC:
			var points := PackedVector2Array([
				at + Vector2(0.0, -RADIUS - 0.5), at + Vector2(RADIUS + 0.5, RADIUS - 0.5),
				at + Vector2(-RADIUS - 0.5, RADIUS - 0.5),
			])
			if mark == Mark.EXOTIC:
				canvas.draw_colored_polygon(points, ConsoleTheme.RICH)
			points.append(points[0])
			canvas.draw_polyline(points, ConsoleTheme.RICH, 1.4, true)
		Mark.FUEL:
			# A drop.
			canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(0.0, -RADIUS - 1.5), at + Vector2(3.6, 0.8), at + Vector2(2.6, 3.6),
					at + Vector2(0.0, 4.8), at + Vector2(-2.6, 3.6), at + Vector2(-3.6, 0.8)]), ConsoleTheme.FRIENDLY)
		Mark.IRIDIUM:
			# A hexagon.
			var corners := PackedVector2Array()
			for i in 7:
				corners.append(at + Vector2.from_angle(i * TAU / 6.0) * (RADIUS + 0.3))
			canvas.draw_polyline(corners, ConsoleTheme.CHROME, 1.6, true)
			canvas.draw_circle(at, 1.6, ConsoleTheme.CHROME, true, -1.0, true)
		Mark.COLONY:
			canvas.draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), ConsoleTheme.FRIENDLY, false, 1.4, true)


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size_flags_vertical = SIZE_SHRINK_CENTER


func _draw() -> void:
	for i in marks.size():
		draw_mark(self, marks[i], Vector2((i + 0.5) * SPACING, size.y / 2.0))
