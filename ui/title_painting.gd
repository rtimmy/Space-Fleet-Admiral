class_name TitlePainting
extends ColorRect
## A dim painting of an admiral before the high command, behind the title screen's nebulae and sector.

## Each painting, where its left edge lies and how tall it is, in heights of the screen, and how
## strongly it shows. The admiral stands clear of the menu, and the command they face is still in view.
const PAINTINGS: Array[Array] = [
	[preload("../art/title/high_command.jpg"), 0.24, 0.94, 0.4],
	[preload("../art/title/tribunal.jpg"), 0.14, 0.96, 0.66],
	[preload("../art/title/inquiry.jpg"), 0.3, 0.96, 0.6],
	[preload("../art/title/great_seal.jpg"), 0.3, 0.96, 0.6],
]

var shown := randi() % PAINTINGS.size()


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var paint := ShaderMaterial.new()
	paint.shader = preload("title_painting.gdshader")
	material = paint
	resized.connect(_measure)
	hang(shown)


func _ready() -> void:
	_measure()


func hang(which: int) -> void:
	shown = posmod(which, PAINTINGS.size())
	var painting: Texture2D = PAINTINGS[shown][0]
	material.set_shader_parameter("painting", painting)
	material.set_shader_parameter("painting_aspect", painting.get_size().aspect())
	material.set_shader_parameter("shift", PAINTINGS[shown][1])
	material.set_shader_parameter("tall", PAINTINGS[shown][2])
	material.set_shader_parameter("strength", PAINTINGS[shown][3])


## Gives it the tones that suit the state's alignment.
func tint(alignment: float) -> void:
	CouncilRoom.tint(material, alignment)


func _measure() -> void:
	if not is_inside_tree() or size.y <= 0.0:
		return
	var pixels := get_viewport().get_final_transform().get_scale().y
	material.set_shader_parameter("aspect", size.aspect())
	material.set_shader_parameter("line_step", maxf(2.0, roundf(SpaceSky.LINE_STEP * (pixels if pixels > 0.0 else 1.0))))
