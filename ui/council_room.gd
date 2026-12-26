class_name CouncilRoom
extends TextureRect
## The painting of the council chamber behind a screen: the room depends on the kind of
## government, and its tones shift with the state's alignment.

## The tones of the painting at full Force, in the center and at full Diplomacy.
const TONES: Dictionary[String, Array] = {
	"shadow": [Color(0.045, 0.012, 0.018), Color(0.012, 0.035, 0.065), Color(0.025, 0.055, 0.085)],
	"middle": [Color(0.50, 0.15, 0.17), Color(0.20, 0.42, 0.60), Color(0.30, 0.52, 0.67)],
	"light": [Color(0.94, 0.72, 0.63), Color(0.72, 0.86, 0.96), Color(0.84, 0.93, 0.98)],
}
## By Government.Regime.
const PAINTINGS: Array[Texture2D] = [
	preload("res://art/rooms/martial_hegemony.jpg"), preload("res://art/rooms/expansionist_state.jpg"),
	preload("res://art/rooms/republic.jpg"), preload("res://art/rooms/commonwealth.jpg"),
	preload("res://art/rooms/concord.jpg"),
]
const SHADER := preload("res://ui/chamber_room.gdshader")


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	material = paint


func show_government(government: Government) -> void:
	texture = PAINTINGS[government.regime()]
	tint(material, government.alignment)


## Gives a painting's shader, or a portrait's, the tones that suit the state's alignment.
static func tint(painting: ShaderMaterial, alignment: float) -> void:
	for tone in TONES:
		var colors: Array[Color] = []
		colors.assign(TONES[tone])
		painting.set_shader_parameter(tone, ConsoleTheme.shifted(colors, alignment))
