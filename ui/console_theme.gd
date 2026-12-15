class_name ConsoleTheme
extends RefCounted
## Colors, fonts and the Godot theme for the tactical console. Built in code so
## the chrome can later shift with the regime. Contact colors must never shift.

const BACKGROUND := Color("050b14")
const PANEL := Color("08131f")
const LOG_BACKGROUND := Color("040a12")
const LINE := Color("1c3550")
const INK := Color("cfe6ff")
const DIM := Color("6f8db0")
const CHROME := Color("8fc3ec")

const FRIENDLY := Color("4fe3ff")
const HOSTILE := Color("ff4d4d")
const SURVEYED := Color("6dffa0")
const STALE := Color("ffb347")

const MONO: FontFile = preload("res://fonts/IBMPlexMono-Regular.ttf")
const MONO_BOLD: FontFile = preload("res://fonts/IBMPlexMono-SemiBold.ttf")
const SANS: FontFile = preload("res://fonts/IBMPlexSans.ttf")


static func sans_bold() -> Font:
	var font := FontVariation.new()
	font.base_font = SANS
	font.variation_opentype = {"wght": 600}
	return font


static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font = SANS
	theme.default_font_size = 14

	theme.set_color("font_color", "Label", INK)
	theme.set_color("default_color", "RichTextLabel", INK)
	_label(theme, "Heading", CHROME, 12, sans_bold())
	_label(theme, "Title", CHROME, 15, sans_bold())
	_label(theme, "SystemName", INK, 16, sans_bold())
	_label(theme, "Note", DIM, 12, SANS)
	_label(theme, "Dim", DIM, 13, SANS)
	_label(theme, "Value", INK, 13, SANS)
	_label(theme, "Clock", Color.WHITE, 16, MONO)
	_label(theme, "Data", INK, 13, MONO)
	_label(theme, "DataBold", INK, 13, MONO_BOLD)
	_label(theme, "ShipName", FRIENDLY, 14, sans_bold())
	_label(theme, "Age", STALE, 12, MONO)

	var normal := _box(Color("0c1c2c"), LINE, 4, 10, 5)
	var hover := _box(Color("0c1c2c"), CHROME, 4, 10, 5)
	var pressed := _box(Color("123049"), FRIENDLY, 4, 10, 5)
	var focus := _box(Color.TRANSPARENT, FRIENDLY, 4, 10, 5)
	focus.draw_center = false
	for type: String in ["Button", "OptionButton"]:
		theme.set_stylebox("normal", type, normal)
		theme.set_stylebox("hover", type, hover)
		theme.set_stylebox("pressed", type, pressed)
		theme.set_stylebox("hover_pressed", type, pressed)
		theme.set_stylebox("disabled", type, _box(PANEL, LINE, 4, 10, 5))
		theme.set_stylebox("focus", type, focus)
		theme.set_color("font_color", type, INK)
		theme.set_color("font_pressed_color", type, Color.WHITE)
		theme.set_color("font_disabled_color", type, Color(INK, 0.4))
	theme.set_type_variation("Primary", "Button")
	theme.set_stylebox("normal", "Primary", _box(Color("0c1c2c"), FRIENDLY, 4, 10, 5))
	theme.set_stylebox("hover", "Primary", pressed)
	var plain := StyleBoxEmpty.new()
	plain.content_margin_left = 4
	plain.content_margin_right = 4
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		theme.set_stylebox(state, "CheckBox", plain)
	for color: String in ["font_color", "font_pressed_color"]:
		theme.set_color(color, "CheckBox", DIM)
	for color: String in ["font_hover_color", "font_hover_pressed_color"]:
		theme.set_color(color, "CheckBox", INK)
	theme.set_icon("unchecked", "CheckBox", _check_icon(false))
	theme.set_icon("checked", "CheckBox", _check_icon(true))
	theme.set_stylebox("focus", "CheckBox", focus)
	theme.set_stylebox("normal", "LineEdit", normal)
	theme.set_stylebox("focus", "LineEdit", focus)
	theme.set_color("font_color", "LineEdit", INK)
	theme.set_stylebox("panel", "PopupMenu", _box(Color("0c1c2c"), LINE, 4, 6, 6))

	theme.set_stylebox("panel", "PanelContainer", _box(PANEL, LINE, 0, 10, 10))
	_panel(theme, "HeaderPanel", _box(Color("0a1828"), LINE, 0, 12, 8))
	_panel(theme, "LogPanel", _box(LOG_BACKGROUND, LINE, 0, 12, 6))
	_panel(theme, "Card", _box(Color.TRANSPARENT, LINE, 6, 8, 8))
	_panel(theme, "CardHover", _box(Color.TRANSPARENT, CHROME, 6, 8, 8))
	_panel(theme, "CardSelected", _box(Color(FRIENDLY, 0.07), FRIENDLY, 6, 8, 8))
	return theme


static func _check_icon(checked: bool) -> Texture2D:
	var mark := '<rect x="5" y="5" width="8" height="8" rx="1" fill="#4fe3ff"/>' if checked else ""
	var image := Image.new()
	image.load_svg_from_string(('<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18">'
			+ '<rect x="2" y="2" width="14" height="14" rx="2" fill="#0c1c2c" stroke="#%s" stroke-width="1.5"/>%s</svg>')
			% ["4fe3ff" if checked else "6f8db0", mark])
	return ImageTexture.create_from_image(image)


static func _label(theme: Theme, variation: String, color: Color, size: int, font: Font) -> void:
	theme.set_type_variation(variation, "Label")
	theme.set_color("font_color", variation, color)
	theme.set_font_size("font_size", variation, size)
	theme.set_font("font", variation, font)


static func _panel(theme: Theme, variation: String, box: StyleBox) -> void:
	theme.set_type_variation(variation, "PanelContainer")
	theme.set_stylebox("panel", variation, box)


static func _box(fill: Color, border: Color, radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = pad_x
	box.content_margin_right = pad_x
	box.content_margin_top = pad_y
	box.content_margin_bottom = pad_y
	return box
