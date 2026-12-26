class_name SpaceSky
extends ColorRect
## Dark nebulae and faint stars behind the maps. They turn with the camera, but are too far away to
## pan or zoom. tools/paint_sky.gd paints the nebulae.

## The eye's distance from the view, as a share of the view's height.
const FOCAL := 0.8
## Units of the interface between scanlines.
const LINE_STEP := 3.0

var _look := Vector2(INF, INF)
# How the painting is turned for this sector.
var _hung := Basis.IDENTITY


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var sky := ShaderMaterial.new()
	sky.shader = preload("space_sky.gdshader")
	sky.set_shader_parameter("nebulae", preload("../art/sky/nebulae.png"))
	sky.set_shader_parameter("ground", ConsoleTheme.BACKGROUND)
	material = sky
	resized.connect(_measure)


func _ready() -> void:
	_measure()


## Turns a direction seen by the camera into one on the map: the reverse of MapView._to_camera().
static func camera_basis(yaw: float, pitch: float) -> Basis:
	return Basis(
			Vector3(cos(yaw), -sin(yaw), 0.0),
			Vector3(sin(yaw) * cos(pitch), cos(yaw) * cos(pitch), sin(pitch)),
			Vector3(-sin(yaw) * sin(pitch), -cos(yaw) * sin(pitch), cos(pitch)))


## Gives a sector a sky of its own, by turning the painting some way that its seed decides.
func hang(seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_hung = Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU))
	_look = Vector2(INF, INF)


## Turns the sky to face the way a map's camera does.
func look(yaw: float, pitch: float) -> void:
	if _look == Vector2(yaw, pitch):
		return
	_look = Vector2(yaw, pitch)
	material.set_shader_parameter("to_painting", _hung * camera_basis(yaw, pitch))


# Stars and scanlines are sized in screen pixels, to stay sharp when the interface is scaled.
func _measure() -> void:
	if not is_inside_tree():
		return
	var pixels := get_viewport().get_final_transform().get_scale().y
	if pixels <= 0.0:
		pixels = 1.0
	material.set_shader_parameter("view", size * pixels)
	material.set_shader_parameter("focal", maxf(1.0, size.y * FOCAL * pixels))
	material.set_shader_parameter("line_step", maxf(2.0, roundf(LINE_STEP * pixels)))
