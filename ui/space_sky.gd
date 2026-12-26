class_name SpaceSky
extends ColorRect
## The Milky Way behind the maps. It turns with the camera, but is too far away to pan or zoom.

## The eye's distance from the view, as a share of the view's height.
const FOCAL := 0.8
## The view the galaxy is hung for, which is how the sector map opens.
const HUNG_YAW := -0.5
const HUNG_PITCH := 0.95
## Where its bright center is in that view, and which way the band runs from there.
const CENTER := Vector3(-0.42, -0.20, -1.0)
const ALONG := Vector3(0.88, 0.47, 0.0)
## Units of the interface between scanlines.
const LINE_STEP := 3.0

var _look := Vector2(INF, INF)
var _galaxy: Basis


func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var sky := ShaderMaterial.new()
	sky.shader = preload("space_sky.gdshader")
	sky.set_shader_parameter("milky_way", preload("../art/sky/milky_way.png"))
	sky.set_shader_parameter("ground", ConsoleTheme.BACKGROUND)
	material = sky
	var x := CENTER.normalized()
	var z := x.cross(ALONG).normalized()
	# The galaxy's axes as columns, turned from the camera's view into the map's.
	_galaxy = camera_basis(HUNG_YAW, HUNG_PITCH) * Basis(x, z.cross(x), z)
	resized.connect(_measure)


func _ready() -> void:
	_measure()


## Turns a direction seen by the camera into one on the map: the reverse of MapView._to_camera().
static func camera_basis(yaw: float, pitch: float) -> Basis:
	return Basis(
			Vector3(cos(yaw), -sin(yaw), 0.0),
			Vector3(sin(yaw) * cos(pitch), cos(yaw) * cos(pitch), sin(pitch)),
			Vector3(-sin(yaw) * sin(pitch), -cos(yaw) * sin(pitch), cos(pitch)))


## Turns the sky to face the way a map's camera does.
func look(yaw: float, pitch: float) -> void:
	if _look == Vector2(yaw, pitch):
		return
	_look = Vector2(yaw, pitch)
	material.set_shader_parameter("to_galaxy", _galaxy.transposed() * camera_basis(yaw, pitch))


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
