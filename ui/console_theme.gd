class_name ConsoleTheme
extends RefCounted
## Colors, fonts and the Godot theme for the tactical console. Built in code so that its chrome
## (frames, headings and banners) can shift with the regime. The constants below never shift: they
## are for maps, charts, contacts and warnings.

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
## Valuable resources.
const RICH := Color("ffd75e")

## Color and size for each spectral class.
const STAR_COLORS := {
	"M": Color("ff8f66"), "K": Color("ffc27a"), "G": Color("ffe7a3"),
	"F": Color("f6f2d8"), "A": Color("e6f0ff"), "D": Color("bcd6ff"),
}
const STAR_SIZES := {"M": 2.2, "K": 2.8, "G": 3.3, "F": 3.7, "A": 4.2, "D": 1.7}

const PLEX_MONO: FontFile = preload("res://fonts/IBMPlexMono-Regular.ttf")
const PLEX_MONO_BOLD: FontFile = preload("res://fonts/IBMPlexMono-SemiBold.ttf")
const PLEX_SANS: FontFile = preload("res://fonts/IBMPlexSans.ttf")
const VT323: FontFile = preload("res://fonts/VT323-Regular.ttf")
const ELECTROLIZE: FontFile = preload("res://fonts/Electrolize-Regular.ttf")
const WORKBENCH: FontFile = preload("res://fonts/Workbench.ttf")

## The typefaces the player can choose from. The choice is saved by number, so add new ones at the end.
enum Face { PLEX, VT323, ELECTROLIZE, MIXED, WORKBENCH_VT323, ELECTROLIZE_WORKBENCH, WORKBENCH_TITLES }

const FACE_NAMES: Array[String] = ["IBM Plex", "VT323", "Electrolize", "Electrolize + VT323",
		"Workbench + VT323", "Electrolize + Workbench",
		"Workbench titles"]
## VT323 is drawn small for its size, so it is enlarged by this much to match the others.
const VT323_SCALE := 1.25
## Workbench is cut by fine scanlines, which need a little more room.
const WORKBENCH_SCALE := 1.1
## Blocky letters are hard to read at the maps' small sizes, so labels there grow by this.
const BLOCKY_MAP_EXTRA := 3
## Its scanlines only show well when large, so titles and the date in it grow by this.
const WORKBENCH_TITLE_EXTRA := 5
## Names in VT323 stand beside Electrolize, whose letters are wider, so they grow by this.
const VT323_NAME_EXTRA := 2

## For running text and headings.
static var sans: Font = PLEX_SANS
static var sans_bold: Font = _heavier(PLEX_SANS, Face.PLEX)
## For figures that line up in columns, and labels on the maps.
static var mono: Font = PLEX_MONO
static var mono_bold: Font = PLEX_MONO_BOLD
## For titles, and for the date and the grade.
static var title: Font = sans_bold
static var clock: Font = mono
## For the names of ships, people, worlds and states, and the kinds of mandate.
static var named: Font = sans_bold
## Added to the size of titles and the date.
static var title_extra := 0
## Added to the size of names.
static var name_extra := 0
## Added to the size of every map label.
static var map_extra := 0

## The chrome's colors at full Force, in the center and at full Diplomacy.
const CHROME_COLORS: Array[Color] = [Color("dba898"), CHROME, Color("dcebf5")]
const LINE_COLORS: Array[Color] = [Color("6e2230"), LINE, Color("41627f")]
const PANEL_COLORS: Array[Color] = [Color("12080c"), PANEL, Color("0e1c2a")]
const LOG_COLORS: Array[Color] = [Color("0c0508"), LOG_BACKGROUND, Color("08121c")]
const HEADER_COLORS: Array[Color] = [Color("350a12"), Color("0a1828"), Color("17304a")]
const FIELD_COLORS: Array[Color] = [Color("210d13"), Color("0c1c2c"), Color("13283c")]

## The chrome's colors now.
static var chrome := CHROME
static var line := LINE
static var panel := PANEL
static var log_panel := LOG_BACKGROUND
static var header := HEADER_COLORS[1]
static var field := FIELD_COLORS[1]

## The state's alignment that the chrome suits now.
static var shown_alignment := 0.0

static var _glow: GradientTexture2D


## A soft white disc, tinted to each star's color when drawn.
static func glow() -> Texture2D:
	if _glow == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
		gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
		_glow = GradientTexture2D.new()
		_glow.gradient = gradient
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 128
		_glow.height = 128
	return _glow


## Shifts the chrome to suit the state's place between Force (-100) and Diplomacy (100). Build the
## theme again afterward.
static func use_alignment(alignment: float) -> void:
	shown_alignment = alignment
	chrome = shifted(CHROME_COLORS, alignment)
	line = shifted(LINE_COLORS, alignment)
	panel = shifted(PANEL_COLORS, alignment)
	log_panel = shifted(LOG_COLORS, alignment)
	header = shifted(HEADER_COLORS, alignment)
	field = shifted(FIELD_COLORS, alignment)


## The color at this alignment, given those at full Force, in the center and at full Diplomacy.
static func shifted(colors: Array[Color], alignment: float) -> Color:
	return colors[1].lerp(colors[0 if alignment < 0.0 else 2], minf(absf(alignment) / 100.0, 1.0))


## Changes the typeface. Build the theme again afterward.
static func use_face(face: Face) -> void:
	map_extra = 0 if face in [Face.PLEX, Face.ELECTROLIZE] else BLOCKY_MAP_EXTRA
	mono = PLEX_MONO
	mono_bold = PLEX_MONO_BOLD
	match face:
		Face.PLEX:
			sans = PLEX_SANS
		Face.VT323:
			sans = _enlarged(VT323, VT323_SCALE)
			mono = sans
			mono_bold = _heavier(sans, face)
		Face.ELECTROLIZE:
			# Its figures differ in width, so columns of them stay in Plex Mono.
			sans = _with_fallback(ELECTROLIZE)
		Face.MIXED:
			# Text in Electrolize, and instrument readouts in VT323.
			sans = _with_fallback(ELECTROLIZE)
			mono = _enlarged(VT323, VT323_SCALE)
			mono_bold = _heavier(mono, face)
		Face.WORKBENCH_VT323:
			sans = _enlarged(WORKBENCH, WORKBENCH_SCALE)
			mono = _enlarged(VT323, VT323_SCALE)
			mono_bold = _heavier(mono, face)
		Face.ELECTROLIZE_WORKBENCH:
			sans = _with_fallback(ELECTROLIZE)
			mono = _enlarged(WORKBENCH, WORKBENCH_SCALE)
			mono_bold = _heavier(mono, face)
		Face.WORKBENCH_TITLES:
			# As MIXED, with Workbench where it is large enough to show its scanlines.
			sans = _with_fallback(ELECTROLIZE)
			mono = _enlarged(VT323, VT323_SCALE)
			mono_bold = _heavier(mono, face)
	sans_bold = _heavier(sans, face)
	var titles := face == Face.WORKBENCH_TITLES
	title = _with_fallback(WORKBENCH) if titles else sans_bold
	clock = title if titles else mono
	title_extra = WORKBENCH_TITLE_EXTRA if titles else 0
	named = mono_bold if titles else sans_bold
	name_extra = VT323_NAME_EXTRA if titles else 0


static func _heavier(font: Font, face: Face) -> Font:
	var heavier := FontVariation.new()
	heavier.base_font = font
	if face == Face.PLEX:
		heavier.variation_opentype = {"wght": 600}
	else:
		# These come in one weight only.
		heavier.variation_embolden = 0.4
	return heavier


# Arrows and other marks a font lacks come from Plex.
static func _with_fallback(font: FontFile) -> FontFile:
	var copy: FontFile = font.duplicate()
	copy.fallbacks = [PLEX_SANS]
	return copy


# The same font, drawn larger at every size. A font file says how many of its units make up
# its size, so a lower number there makes everything larger, spacing included.
static func _enlarged(font: FontFile, scale: float) -> FontFile:
	var data := font.data
	for i in data[4] * 256 + data[5]:
		var entry := 12 + i * 16
		if data.slice(entry, entry + 4).get_string_from_ascii() == "head":
			var at := (data[entry + 8] << 24) + (data[entry + 9] << 16) + (data[entry + 10] << 8) + data[entry + 11] + 18
			var units := roundi((data[at] * 256 + data[at + 1]) / scale)
			data[at] = units >> 8
			data[at + 1] = units & 255
	# A new font rather than a copy, which would keep the sizes already worked out.
	var larger := FontFile.new()
	larger.data = data
	larger.antialiasing = font.antialiasing
	larger.hinting = font.hinting
	larger.subpixel_positioning = font.subpixel_positioning
	larger.fallbacks = [PLEX_SANS]
	return larger


static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font = sans
	theme.default_font_size = 14

	theme.set_color("font_color", "Label", INK)
	theme.set_color("default_color", "RichTextLabel", INK)
	_label(theme, "Heading", chrome, 12, sans_bold)
	_label(theme, "Title", chrome, 15 + title_extra, title)
	_label(theme, "Masthead", INK, 68 + title_extra * 2, title)
	_label(theme, "Pitch", chrome, 18, sans)
	_label(theme, "Condition", INK, 16, sans_bold)
	_label(theme, "SystemName", INK, 16 + name_extra, named)
	_label(theme, "Category", chrome, 12 + name_extra, named)
	_label(theme, "Note", DIM, 12, sans)
	_label(theme, "Dim", DIM, 13, sans)
	_label(theme, "Value", INK, 13, sans)
	_label(theme, "Clock", Color.WHITE, 16 + title_extra, clock)
	_label(theme, "Data", INK, 13, mono)
	_label(theme, "DataBold", INK, 13, mono_bold)
	_label(theme, "ShipName", FRIENDLY, 14 + name_extra, named)
	_label(theme, "SystemEntry", INK, 14 + name_extra, named)
	_label(theme, "Age", STALE, 12, mono)

	var normal := _box(field, line, 4, 10, 5)
	var hover := _box(field, chrome, 4, 10, 5)
	var pressed := _box(Color("123049"), FRIENDLY, 4, 10, 5)
	var focus := _box(Color.TRANSPARENT, FRIENDLY, 4, 10, 5)
	focus.draw_center = false
	for type: String in ["Button", "OptionButton", "MenuButton"]:
		theme.set_stylebox("normal", type, normal)
		theme.set_stylebox("hover", type, hover)
		theme.set_stylebox("pressed", type, pressed)
		theme.set_stylebox("hover_pressed", type, pressed)
		theme.set_stylebox("disabled", type, _box(panel, line, 4, 10, 5))
		theme.set_stylebox("focus", type, focus)
		theme.set_color("font_color", type, INK)
		theme.set_color("font_pressed_color", type, Color.WHITE)
		theme.set_color("font_disabled_color", type, Color(INK, 0.4))
	theme.set_type_variation("Primary", "Button")
	theme.set_stylebox("normal", "Primary", _box(field, FRIENDLY, 4, 10, 5))
	theme.set_stylebox("hover", "Primary", pressed)
	theme.set_type_variation("Danger", "Button")
	theme.set_stylebox("normal", "Danger", _box(Color("2a1014"), HOSTILE, 4, 10, 5))
	theme.set_stylebox("hover", "Danger", _box(Color("421820"), HOSTILE, 4, 10, 5))
	theme.set_type_variation("Link", "Button")
	for state: String in ["normal", "hover", "pressed"]:
		theme.set_stylebox(state, "Link", StyleBoxEmpty.new())
	theme.set_color("font_color", "Link", chrome)
	theme.set_color("font_hover_color", "Link", FRIENDLY)
	theme.set_font_size("font_size", "Link", 12)
	# Names that can be clicked, and rows that begin with one.
	theme.set_type_variation("NameLink", "Link")
	theme.set_type_variation("NameRow", "Row")
	theme.set_type_variation("NamePicker", "OptionButton")
	theme.set_type_variation("NameEntry", "LinkButton")
	theme.set_color("font_color", "NameEntry", INK)
	for type: String in ["NameLink", "NameRow", "NamePicker", "NameEntry"]:
		theme.set_font("font", type, named if name_extra else sans)
	theme.set_font_size("font_size", "NameLink", 12 + name_extra)
	theme.set_font_size("font_size", "NameRow", 13 + name_extra)
	theme.set_font_size("font_size", "NamePicker", 14 + name_extra)
	theme.set_font_size("font_size", "NameEntry", 14 + name_extra)
	theme.set_type_variation("GroupHeader", "Button")
	for state: String in ["normal", "hover", "pressed"]:
		theme.set_stylebox(state, "GroupHeader", _box(field, field, 3, 6, 2))
	theme.set_color("font_color", "GroupHeader", chrome)
	theme.set_color("font_hover_color", "GroupHeader", FRIENDLY)
	theme.set_font_size("font_size", "GroupHeader", 12)
	theme.set_type_variation("Alert", "Button")
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		theme.set_stylebox(state, "Alert", _box(Color.TRANSPARENT, Color.TRANSPARENT, 3, 10, 2))
	theme.set_color("font_hover_color", "Alert", Color.WHITE)
	theme.set_font("font", "Alert", title)
	theme.set_font_size("font_size", "Alert", 17 + title_extra)
	# The title screen's list: plain words that light up.
	theme.set_type_variation("MenuEntry", "Button")
	theme.set_font_size("font_size", "MenuEntry", 20)
	theme.set_stylebox("normal", "MenuEntry", _box(Color.TRANSPARENT, Color.TRANSPARENT, 3, 14, 7))
	theme.set_stylebox("disabled", "MenuEntry", _box(Color.TRANSPARENT, Color.TRANSPARENT, 3, 14, 7))
	theme.set_stylebox("hover", "MenuEntry", _box(Color(FRIENDLY, 0.08), Color.TRANSPARENT, 3, 14, 7))
	theme.set_stylebox("focus", "MenuEntry", _box(Color(FRIENDLY, 0.08), Color(FRIENDLY, 0.5), 3, 14, 7))
	theme.set_color("font_hover_color", "MenuEntry", FRIENDLY)
	theme.set_color("font_focus_color", "MenuEntry", FRIENDLY)
	theme.set_type_variation("Tab", "Button")
	theme.set_font_size("font_size", "Tab", 13)
	theme.set_stylebox("normal", "Tab", _box(field, line, 4, 4, 5))
	theme.set_stylebox("hover", "Tab", _box(field, chrome, 4, 4, 5))
	for state: String in ["pressed", "hover_pressed"]:
		theme.set_stylebox(state, "Tab", _box(Color("123049"), FRIENDLY, 4, 4, 5))
	theme.set_type_variation("Row", "Button")
	theme.set_font_size("font_size", "Row", 13)
	theme.set_stylebox("normal", "Row", _box(Color.TRANSPARENT, Color.TRANSPARENT, 3, 6, 1))
	theme.set_stylebox("hover", "Row", _box(Color.TRANSPARENT, line, 3, 6, 1))
	for state: String in ["pressed", "hover_pressed"]:
		theme.set_stylebox(state, "Row", _box(Color("123049"), line, 3, 6, 1))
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
	theme.set_stylebox("background", "ProgressBar", _box(field, line, 3, 0, 0))
	theme.set_stylebox("fill", "ProgressBar", _box(CHROME, CHROME, 3, 0, 0))
	theme.set_stylebox("panel", "PopupPanel", _box(field, line, 4, 12, 10))
	theme.set_stylebox("slider", "HSlider", _box(panel, line, 3, 0, 3))
	for state: String in ["grabber_area", "grabber_area_highlight"]:
		theme.set_stylebox(state, "HSlider", _box(CHROME, CHROME, 3, 0, 3))
	theme.set_stylebox("panel", "TooltipPanel", _box(field, line, 4, 8, 5))
	theme.set_color("font_color", "TooltipLabel", INK)
	theme.set_stylebox("hover", "PopupMenu", _box(Color("123049"), Color("123049"), 3, 4, 2))
	theme.set_color("font_color", "PopupMenu", INK)
	theme.set_color("font_disabled_color", "PopupMenu", Color(INK, 0.4))
	theme.set_stylebox("panel", "PopupMenu", _box(field, line, 4, 6, 6))

	theme.set_stylebox("panel", "PanelContainer", _box(panel, line, 0, 10, 10))
	_panel(theme, "HeaderPanel", _box(header, line, 0, 12, 8))
	_panel(theme, "LogPanel", _box(log_panel, line, 0, 12, 6))
	_panel(theme, "Overlay", _box(Color(panel, 0.9), line, 6, 10, 8))
	_panel(theme, "Speech", _box(Color(panel, 0.97), line, 6, 10, 8))
	_panel(theme, "Card", _box(Color.TRANSPARENT, line, 6, 8, 8))
	_panel(theme, "CardHover", _box(Color.TRANSPARENT, chrome, 6, 8, 8))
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
