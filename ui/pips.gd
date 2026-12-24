class_name Pips
extends Control
## A row of small squares for a count or a step on a scale: filled for what is certain,
## outlined in the same color for what may be, and dark for the rest.

const GAP := 2.0

var count := 5
var lit := 0
## Outlined up to here, or 0.
var maybe := 0
var color := ConsoleTheme.CHROME
var cell := Vector2(9, 9)


func _init(p_count := 5, p_cell := Vector2(9, 9)) -> void:
	count = p_count
	cell = p_cell
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resize()


func show_count(p_lit: int, p_color := ConsoleTheme.CHROME, p_maybe := 0) -> void:
	lit = p_lit
	maybe = p_maybe
	color = p_color
	_resize()
	queue_redraw()


func _resize() -> void:
	custom_minimum_size = Vector2(maxf(0.0, count * (cell.x + GAP) - GAP), cell.y)


func _draw() -> void:
	draw_row(self, Vector2(0.0, (size.y - cell.y) / 2.0), count, lit, color, cell, maybe)


static func draw_row(canvas: CanvasItem, at: Vector2, p_count: int, p_lit: int, p_color: Color, p_cell: Vector2, p_maybe := 0) -> void:
	for i in p_count:
		var rect := Rect2(at + Vector2(i * (p_cell.x + GAP), 0.0), p_cell)
		canvas.draw_rect(rect, p_color if i < p_lit else ConsoleTheme.FIELD_COLORS[1])
		if i >= p_lit:
			canvas.draw_rect(rect.grow(-0.5), p_color if i < p_maybe else ConsoleTheme.LINE, false, 1.0)
