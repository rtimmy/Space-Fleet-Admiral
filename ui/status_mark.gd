class_name StatusMark
extends Control
## A small mark for something a colony needs: filled when it is there, a ring when it isn't.

enum State { NONE, PRESENT, PARTLY, WANTED, MISSING }

const RADIUS := 4.5
const COLORS := {
	State.PRESENT: ConsoleTheme.SURVEYED, State.PARTLY: ConsoleTheme.STALE,
	State.WANTED: ConsoleTheme.STALE, State.MISSING: ConsoleTheme.HOSTILE,
}

var state := State.NONE:
	set(value):
		state = value
		visible = state != State.NONE
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(12, 12)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if state == State.NONE:
		return
	var at := size / 2.0
	if state in [State.PRESENT, State.PARTLY]:
		draw_circle(at, RADIUS, COLORS[state], true, -1.0, true)
	else:
		draw_arc(at, RADIUS - 0.5, 0.0, TAU, 24, COLORS[state], 1.6, true)
