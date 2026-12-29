class_name Ribbon
extends Button
## One streamer on a ship's flag, with its name underneath. Campaigns have a stripe down the
## middle; the others have one, two or three stars for bronze, silver and gold, so that color is
## never the only sign.

const WIDTH := 104.0
const CLOTH := Vector2(22, 58)
const NOTCH := 8.0
const COLORS: Array[Color] = [ConsoleTheme.CHROME, Color("c98550"), Color("c3cfdb"), ConsoleTheme.RICH]

var streamer: Streamers.Streamer

var _label := BudgetScreen._label("", "Note")


func _init(shown: Streamers.Streamer = null) -> void:
	streamer = shown
	theme_type_variation = "Link"
	toggle_mode = true
	custom_minimum_size = Vector2(WIDTH, CLOTH.y + 56.0)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.offset_top = CLOTH.y + 8.0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.max_lines_visible = 3
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	if streamer:
		_label.text = streamer.name if streamer.grade == Streamers.Grade.NONE else "%s, %s" % [streamer.name,
				Streamers.GRADE_NAMES[streamer.grade].to_lower()]
		tooltip_text = streamer.title()


func _draw() -> void:
	if streamer == null:
		return
	var color := COLORS[streamer.grade]
	var left := (size.x - CLOTH.x) / 2.0
	var top := 4.0
	var right := left + CLOTH.x
	var bottom := top + CLOTH.y
	var middle := size.x / 2.0
	var cloth := PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, bottom),
			Vector2(middle, bottom - NOTCH), Vector2(left, bottom)])
	# In two halves, as the notch makes the whole shape hollow.
	for half: Array in [[left, middle], [right, middle]]:
		draw_colored_polygon(PackedVector2Array([Vector2(half[0], top), Vector2(half[1], top),
				Vector2(half[1], bottom - NOTCH), Vector2(half[0], bottom)]), Color(color, 0.45 if button_pressed or is_hovered() else 0.22))
	cloth.append(cloth[0])
	draw_polyline(cloth, ConsoleTheme.FRIENDLY if button_pressed or has_focus() else color, 1.5, true)
	if streamer.grade == Streamers.Grade.NONE:
		draw_line(Vector2(middle, top + 1.0), Vector2(middle, bottom - NOTCH), color, 4.0)
	for i in streamer.grade:
		_draw_star(Vector2(middle, top + 12.0 + i * 14.0), 5.5, color)


func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(center + Vector2.UP.rotated(i * PI / 5.0) * (radius if i % 2 == 0 else radius * 0.42))
	draw_colored_polygon(points, color)
