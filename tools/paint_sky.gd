extends SceneTree
## Paints art/sky/milky_way.png, the galaxy behind the maps:
##   godot --path . -s tools/paint_sky.gd
## It is done in tiles, because the whole sky is too much work for one frame.

const SIZE := Vector2i(2048, 1024)
const TILE := 256


func _initialize() -> void:
	_paint.call_deferred()


func _paint() -> void:
	OS.low_processor_usage_mode = false
	var view := SubViewport.new()
	view.size = Vector2i(TILE, TILE)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var rect := ColorRect.new()
	rect.size = view.size
	var m := ShaderMaterial.new()
	m.shader = load("res://tools/paint_sky.gdshader")
	m.set_shader_parameter("share", Vector2(TILE, TILE) / Vector2(SIZE))
	rect.material = m
	view.add_child(rect)
	root.add_child(view)
	var whole := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGB8)
	for y in SIZE.y / TILE:
		for x in SIZE.x / TILE:
			m.set_shader_parameter("tile", Vector2(x, y))
			view.render_target_update_mode = SubViewport.UPDATE_ONCE
			await process_frame
			await RenderingServer.frame_post_draw
			var part := view.get_texture().get_image()
			part.convert(Image.FORMAT_RGB8)
			whole.blit_rect(part, Rect2i(0, 0, TILE, TILE), Vector2i(x, y) * TILE)
	whole.save_png("res://art/sky/milky_way.png")
	quit()
