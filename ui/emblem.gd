class_name Emblem
extends TextureRect
## A rival state's emblem, in the color it has on the map. It goes with the rival's name only,
## and says nothing about its hidden intention or values.

const FOLDER := "res://art/emblems/"


func _init(rival: Rival, side: int) -> void:
	texture = load(path_for(rival.tag))
	self_modulate = Rivals.color(rival)
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	custom_minimum_size = Vector2(side, side)
	size_flags_vertical = SIZE_SHRINK_BEGIN
	mouse_filter = MOUSE_FILTER_IGNORE


static func path_for(tag: String) -> String:
	return FOLDER + tag.to_lower() + ".png"
