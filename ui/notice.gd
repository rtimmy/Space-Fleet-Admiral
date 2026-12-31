class_name Notice
extends PanelContainer
## A line that comes up over the screen for a moment, such as "Quick save made".

const SECONDS := 2.5
const ERROR_SECONDS := 7.0
## Clear of the bar of matters for the player's decision.
const ABOVE_BOTTOM := 256.0

var _text := Label.new()
var _fade: Tween


func _init() -> void:
	theme_type_variation = "Overlay"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_top = -ABOVE_BOTTOM
	offset_bottom = -ABOVE_BOTTOM
	add_child(_text)


## Moves up by as much as the bar below does.
func lift(by: float) -> void:
	offset_top = -ABOVE_BOTTOM - by
	offset_bottom = offset_top


func tell(text: String, is_error := false) -> void:
	_text.text = text
	_text.add_theme_color_override("font_color", ConsoleTheme.HOSTILE if is_error else ConsoleTheme.INK)
	visible = true
	modulate.a = 1.0
	reset_size()
	if _fade:
		_fade.kill()
	if not is_inside_tree():
		return
	_fade = create_tween()
	_fade.tween_interval(ERROR_SECONDS if is_error else SECONDS)
	_fade.tween_property(self, "modulate:a", 0.0, 0.4)
	_fade.tween_callback(hide)
