class_name Gauge
extends Control
## A thin bar for one figure, from 0 to 1. It can fill from the left or from the middle, be cut
## into equal parts, mark where the figure stood before, and pick out a stretch that matters.

const HEIGHT := 10.0
const GAP := 2.0
const NOTCH := 2.0

var value := 0.0
## Where the fill starts: 0 for an amount, 0.5 for a figure that leans one way or the other.
var from := 0.0
var fill := ConsoleTheme.CHROME
## Where the figure stood before, or -1.
var before := -1.0
## How many equal parts, such as years.
var parts := 1
## A stretch picked out along the bar, from here to the end, or -1.
var stretch := -1.0
var stretch_color := ConsoleTheme.FRIENDLY
## Limits marked along the bar.
var limits: Array[float] = []


func _init() -> void:
	custom_minimum_size.y = HEIGHT
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS


func show_value(share: float) -> void:
	value = clampf(share, 0.0, 1.0)
	queue_redraw()


## The filled stretch, as shares of the bar.
func filled() -> Vector2:
	return Vector2(minf(from, value), maxf(from, value))


func _draw() -> void:
	var part := 1.0 / parts
	for i in parts:
		var start := i * part * size.x + (GAP * 0.5 if i > 0 else 0.0)
		var end := (i + 1) * part * size.x - (GAP * 0.5 if i < parts - 1 else 0.0)
		draw_rect(Rect2(start, 0.0, end - start, size.y), ConsoleTheme.FIELD_COLORS[1])
		var span := filled() * size.x
		var left := maxf(start, span.x)
		var right := minf(end, span.y)
		if right > left:
			draw_rect(Rect2(left, 0.0, right - left, size.y), fill)
		draw_rect(Rect2(start, 0.0, end - start, size.y).grow(-0.5), ConsoleTheme.LINE, false, 1.0)
	if stretch >= 0.0:
		draw_rect(Rect2(stretch * size.x, 0.0, (1.0 - stretch) * size.x, size.y).grow(-0.5), stretch_color, false, 1.0)
	for limit in limits:
		draw_rect(Rect2(limit * size.x - 1.5, 0.0, 3.0, size.y), ConsoleTheme.BACKGROUND)
		draw_rect(Rect2(limit * size.x - 0.5, 0.0, 1.0, size.y), ConsoleTheme.INK)
	if from > 0.0:
		draw_rect(Rect2(from * size.x - 0.5, 0.0, 1.0, size.y), ConsoleTheme.DIM)
	if before >= 0.0:
		# Dark edges keep the mark visible over the fill and the empty bar alike.
		var at := clampf(before * size.x, NOTCH, size.x - NOTCH)
		draw_rect(Rect2(at - NOTCH, 0.0, NOTCH * 2.0, size.y), ConsoleTheme.BACKGROUND)
		draw_rect(Rect2(at - NOTCH * 0.5, 0.0, NOTCH, size.y), ConsoleTheme.INK)
