class_name AreaChips
extends Control
## A ship's readiness by area: one square each for personnel, supply, equipment and training,
## always in the same place, with the rating on it. An area that doesn't apply is left blank.

const CHIP := Vector2(24, 18)
const GAP := 3.0
const FONT_SIZE := 11
## From 1 (ready) to 4 (not ready).
const COLORS: Array[Color] = [Color("2f9e63"), Color("256b4a"), Color("c98a2b"), Color("d23c3c")]

var _areas := PackedInt32Array()


func _init() -> void:
	custom_minimum_size = Vector2(Readiness.AREA_NAMES.size() * (CHIP.x + GAP), CHIP.y)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_STOP


func show_rating(rating: Readiness.Rating) -> void:
	_areas = rating.areas.duplicate()
	var parts: Array[String] = []
	for area in _areas.size():
		if _areas[area] > 0:
			parts.append("%s: %d, %s" % [Readiness.AREA_NAMES[area], _areas[area], Readiness.RATING_NAMES[_areas[area]].to_lower()])
	tooltip_text = "\n".join(parts)
	queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	for area in _areas.size():
		if _areas[area] <= 0:
			continue
		var rect := Rect2(Vector2(area * (CHIP.x + GAP), (size.y - CHIP.y) / 2.0), CHIP)
		draw_rect(rect, COLORS[_areas[area] - 1])
		draw_string(font, rect.position + Vector2(0.0, 13.0), "%s%d" % [Readiness.AREA_NAMES[area].left(1), _areas[area]],
				HORIZONTAL_ALIGNMENT_CENTER, CHIP.x, FONT_SIZE, Color.WHITE)
