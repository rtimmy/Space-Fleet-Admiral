class_name Emblem
extends TextureRect
## The emblem of a rival state or of the Admiral's own government. A rival's has the color it has
## on the map; it goes with the rival's name only, and says nothing about its hidden intention or
## values. The government's changes with the regime.

const FOLDER := "res://art/emblems/"


func _init(side: int) -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	custom_minimum_size = Vector2(side, side)
	size_flags_vertical = SIZE_SHRINK_BEGIN
	mouse_filter = MOUSE_FILTER_IGNORE


static func of_rival(rival: Rival, side: int) -> Emblem:
	var emblem := Emblem.new(side)
	# States that broke away from Sol share one emblem.
	emblem.texture = load(path_for("free" if rival.founded > -INF else rival.tag))
	emblem.self_modulate = Rivals.color(rival)
	return emblem


func show_government(regime: Government.Regime) -> void:
	texture = load(path_for(Government.REGIME_NAMES[regime].replace(" ", "_")))
	self_modulate = ConsoleTheme.INK


static func path_for(tag: String) -> String:
	return FOLDER + tag.to_lower() + ".png"
