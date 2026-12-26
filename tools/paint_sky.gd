extends SceneTree
## Paints art/sky/nebulae.png, the sky behind the maps:
##   godot --path . -s tools/paint_sky.gd
## Another SEED places other nebulae. It is done in tiles, because the whole sky is too much work
## for one frame.

const SEED := 7
const COUNT := 22
const SIZE := Vector2i(2048, 1024)
const TILE := 256
## Blue, teal, deep blue, slate and moss: well away from the violet, pink, orange, yellow and rose
## that mark rivals on the map (Rivals.COLORS).
const COLORS: Array[Color] = [
	Color(0.20, 0.42, 0.85), Color(0.14, 0.54, 0.62), Color(0.20, 0.30, 0.80), Color(0.40, 0.49, 0.60), Color(0.27, 0.46, 0.32),
]


func _initialize() -> void:
	_paint.call_deferred()


func _paint() -> void:
	OS.low_processor_usage_mode = false
	var view := SubViewport.new()
	view.size = Vector2i(TILE, TILE)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var rect := ColorRect.new()
	rect.size = view.size
	var paint := ShaderMaterial.new()
	paint.shader = load("res://tools/paint_sky.gdshader")
	paint.set_shader_parameter("share", Vector2(TILE, TILE) / Vector2(SIZE))
	_place_nebulae(paint)
	rect.material = paint
	view.add_child(rect)
	root.add_child(view)
	var whole := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGB8)
	for y in SIZE.y / TILE:
		for x in SIZE.x / TILE:
			paint.set_shader_parameter("tile", Vector2(x, y))
			view.render_target_update_mode = SubViewport.UPDATE_ONCE
			await process_frame
			await RenderingServer.frame_post_draw
			var part := view.get_texture().get_image()
			part.convert(Image.FORMAT_RGB8)
			whole.blit_rect(part, Rect2i(0, 0, TILE, TILE), Vector2i(x, y) * TILE)
	whole.save_png("res://art/sky/nebulae.png")
	quit()


# A few large nebulae and many small ones, kept from piling up on each other.
func _place_nebulae(paint: ShaderMaterial) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var places: Array[Vector4] = []
	var stretches: Array[Vector4] = []
	var colors: Array[Vector4] = []
	while places.size() < COUNT:
		var radius := lerpf(0.09, 0.50, pow(1.0 - places.size() / float(COUNT), 2.0)) * rng.randf_range(0.85, 1.15)
		var at := _direction(rng)
		if places.any(func(p: Vector4) -> bool: return at.angle_to(Vector3(p.x, p.y, p.z)) < (p.w + radius) * 0.75):
			continue
		places.append(Vector4(at.x, at.y, at.z, radius))
		var along := at.cross(_direction(rng)).normalized()
		stretches.append(Vector4(along.x, along.y, along.z, rng.randf_range(1.0, 2.6)))
		var color := COLORS[rng.randi() % COLORS.size()].lerp(COLORS[rng.randi() % COLORS.size()], rng.randf() * 0.5)
		color = color * rng.randf_range(0.6, 1.0)
		colors.append(Vector4(color.r, color.g, color.b, rng.randi() % 3))
	paint.set_shader_parameter("places", places)
	paint.set_shader_parameter("stretches", stretches)
	paint.set_shader_parameter("colors", colors)


static func _direction(rng: RandomNumberGenerator) -> Vector3:
	var height := rng.randf_range(-1.0, 1.0)
	var turn := rng.randf() * TAU
	return Vector3(cos(turn) * sqrt(1.0 - height * height), sin(turn) * sqrt(1.0 - height * height), height)
