class_name TitleScreen
extends ColorRect
## The first screen, and the menu during a game: go on, start another, save, load, change the settings
## or quit. A new game is set up in the council chamber of the state the player means to serve.

signal resumed
signal continue_requested(info: SaveGame.Info)
signal begin_requested
signal save_requested
signal load_requested
signal quit_requested
## The console should take the colors of a state with this alignment.
signal alignment_shown(alignment: float)
signal face_picked(face: ConsoleTheme.Face)
## In percent.
signal text_size_picked(percent: int)
signal keys_changed

enum Page { FRONT, NEW_GAME, SETTINGS }

## The terms a game can have, in years. 0 is no end.
const TERMS: Array[int] = [10, 20, 0]
## Seeds picked at random stay short enough to note down.
const MOST_SEED := 99999
const LARGEST_SEED := 4294967295
const ERA_MOODS := {
	"Early": "The oldest news and the loneliest captains.",
	"Middle": "Months between a question and its answer.",
	"Late": "Quick couriers and the widest sky.",
}
const FADE_SECONDS := 0.6
const PANEL_WIDTH := 640.0
## In percent of the usual size.
const TEXT_SIZES: Array[int] = [100, 125, 150]
## How much of the screen's width is left of the turning sector.
const SECTOR_FROM := 0.5

## What the next game will be.
var era_name := "Middle"
var regime := Government.Regime.REPUBLIC
var term := 20
var seed_value := 1977
## The Chief of Staff shows the player the first steps. Until they have been through them once, this is
## the usual choice.
var guided := true:
	set(value):
		guided = value
		_guide.set_pressed_no_signal(value)

var page := Page.FRONT
# A game is under way behind this screen, with this alignment, seed and era.
var _playing := false
var _alignment := 0.0
var _game_seed := 0
var _game_era := ""

var _sky := SpaceSky.new()
var _painting := TitlePainting.new()
# The chamber, and the one before it while they change places.
var _rooms: Array[CouncilRoom] = [CouncilRoom.new(), CouncilRoom.new()]
var _fade: Tween
var _shade := TextureRect.new()
var _sector := SectorPreview.new()
var _caption := _label("", "Note")
var _pages: Array[Control] = []
var _entries := VBoxContainer.new()
var _last := _label("", "Note")
var _buttons := {}
var _regimes: Array[Button] = []
var _eras: Array[Button] = []
var _terms: Array[Button] = []
var _office := _label("", "SystemName")
var _perk := _label("", "Value")
var _constraint := _label("", "Note")
var _era_note := _label("", "Note")
var _term_note := _label("", "Note")
var _seed := LineEdit.new()
var _guide := CheckBox.new()
var _sound: SoundControls
var _keys := KeyControls.new()
var _sizes: Array[Button] = []
var _size_note := _label("", "Note")
var _newest: SaveGame.Info


func _init(sounds: Sounds, face: ConsoleTheme.Face) -> void:
	color = ConsoleTheme.BACKGROUND
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_sky)
	add_child(_painting)
	for room in _rooms:
		room.modulate.a = 0.0
		add_child(room)
	# Dark behind the words, clear behind the sector.
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.35, 0.75])
	gradient.colors = PackedColorArray([Color(ConsoleTheme.BACKGROUND, 0.92), Color(ConsoleTheme.BACKGROUND, 0.6), Color(ConsoleTheme.BACKGROUND, 0.0)])
	var shade := GradientTexture2D.new()
	shade.gradient = gradient
	_shade.texture = shade
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	_sector.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sector.anchor_left = SECTOR_FROM
	add_child(_sector)
	_caption.anchor_left = SECTOR_FROM
	_caption.anchor_right = 1.0
	_caption.anchor_top = 1.0
	_caption.anchor_bottom = 1.0
	_caption.offset_top = -44.0
	_caption.offset_bottom = -20.0
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_caption)
	_sound = SoundControls.new(sounds)
	for made: Control in [_make_front(), _make_new_game(), _make_settings(face)]:
		var holder := VBoxContainer.new()
		holder.alignment = BoxContainer.ALIGNMENT_CENTER
		holder.mouse_filter = MOUSE_FILTER_IGNORE
		holder.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		holder.offset_left = 64.0
		holder.offset_right = 64.0 + PANEL_WIDTH
		holder.add_child(made)
		add_child(holder)
		_pages.append(holder)


## Opens the front page. With a game under way, that game can be gone on with or saved.
func open(playing: bool, alignment := 0.0, game_seed := 0, game_era := "") -> void:
	_playing = playing
	_alignment = alignment
	_game_seed = game_seed
	_game_era = game_era
	# The next one each time.
	_painting.hang(_painting.shown + 1)
	_painting.tint(alignment)
	visible = true
	show_page(Page.FRONT)


func show_page(to: Page) -> void:
	page = to
	_sector.raids = to != Page.NEW_GAME
	for i in _pages.size():
		_pages[i].visible = i == to
	match to:
		Page.FRONT:
			_show_front()
		Page.NEW_GAME:
			roll_seed()
			_show_choices()
			_buttons.begin.grab_focus()
		Page.SETTINGS:
			_sound.show_levels()
			_pages[to].find_child("Faces", true, false).grab_focus()
	if to != Page.NEW_GAME:
		_show_room(-1)
		alignment_shown.emit(_alignment)


## Esc: a page back, and from the front page to the game if there is one.
func back() -> void:
	if page != Page.FRONT:
		show_page(Page.FRONT)
	elif _playing:
		visible = false
		resumed.emit()


## Takes a key for the settings, if they are waiting for one.
func take_key(key: Key) -> bool:
	return visible and _keys.take(key)


## What has to fit on the screen: the page that is open.
func frame() -> Control:
	return _pages[page]


## Shows the text size the player wants, and how much of it this window has room for.
func show_text_room(wanted: float, given: float) -> void:
	for i in TEXT_SIZES.size():
		_sizes[i].set_pressed_no_signal(TEXT_SIZES[i] == roundi(wanted * 100.0))
	_size_note.text = ("Everything grows with it. Large screens grow only as far as they fit." if is_equal_approx(wanted, given)
			else "This window has room for %d%%. Make it larger to see more of the difference." % roundi(given * 100.0))


## Picks another sector at random.
func roll_seed() -> void:
	set_seed(randi_range(1, MOST_SEED))


func set_seed(to: int) -> void:
	seed_value = clampi(to, 1, LARGEST_SEED)
	_seed.text = str(seed_value)
	if visible:
		_show_sector()


# ---------- The front page ----------

func _make_front() -> Control:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	for line: String in ["SPACE FLEET", "ADMIRAL"]:
		var name_line := _label(line, "Masthead")
		name_line.autowrap_mode = TextServer.AUTOWRAP_OFF
		rows.add_child(name_line)
	var pitch := _label("You are not the emperor.", "Pitch")
	rows.add_child(pitch)
	rows.add_child(_gap(34))
	_entries.add_theme_constant_override("separation", 4)
	_entries.custom_minimum_size.x = 340
	_entries.size_flags_horizontal = SIZE_SHRINK_BEGIN
	rows.add_child(_entries)
	for entry: Array in [["resume", "Return to the game", back], ["continue", "Continue", func() -> void: continue_requested.emit(_newest)],
			["new", "New game", show_page.bind(Page.NEW_GAME)], ["save", "Save", save_requested.emit],
			["load", "Load", load_requested.emit], ["settings", "Settings", show_page.bind(Page.SETTINGS)],
			["quit", "Quit", quit_requested.emit]]:
		var button := Button.new()
		button.name = entry[0].capitalize()
		button.text = entry[1]
		button.theme_type_variation = "MenuEntry"
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(entry[2])
		_entries.add_child(button)
		_buttons[entry[0]] = button
	rows.add_child(_gap(20))
	rows.add_child(_last)
	return rows


func _show_front() -> void:
	var saves := SaveGame.list()
	var good := saves.filter(func(info: SaveGame.Info) -> bool: return info.error == "")
	_newest = good[0] if not good.is_empty() else null
	_buttons.resume.visible = _playing
	_buttons.save.visible = _playing
	_buttons["continue"].visible = not _playing and _newest != null
	_buttons.load.disabled = saves.is_empty()
	if _playing:
		_last.text = "This game: %s era, seed %d" % [_game_era, _game_seed]
	elif _newest:
		_last.text = "Last saved: “%s” · %s · %s" % [_newest.name, SaveScreen.date(_newest.day), _newest.regime]
	else:
		_last.text = ""
	_show_sector()
	for button: Button in _entries.get_children():
		if button.visible:
			button.grab_focus()
			break


# ---------- A new game ----------

func _make_new_game() -> Control:
	var frame := PanelContainer.new()
	frame.theme_type_variation = "Overlay"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	frame.add_child(rows)
	rows.add_child(_label("A NEW COMMAND", "Title"))

	rows.add_child(_heading("THE STATE YOU SERVE"))
	var states := HBoxContainer.new()
	states.add_theme_constant_override("separation", 6)
	rows.add_child(states)
	var group := ButtonGroup.new()
	for i in Government.REGIME_NAMES.size():
		var button := _choice(Government.REGIME_NAMES[i].replace(" ", "\n"), group, _pick_regime.bind(i))
		button.icon = load(Emblem.path_for(Government.REGIME_NAMES[i].replace(" ", "_")))
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 58)
		button.custom_minimum_size.y = 112
		states.add_child(button)
		_regimes.append(button)
	rows.add_child(_office)
	rows.add_child(_perk)
	rows.add_child(_constraint)
	# Room for the longest, so nothing below moves as the player looks around.
	_perk.custom_minimum_size.y = 20
	_constraint.custom_minimum_size.y = 64

	rows.add_child(_heading("ERA"))
	var eras := HBoxContainer.new()
	eras.add_theme_constant_override("separation", 6)
	rows.add_child(eras)
	group = ButtonGroup.new()
	for its_name in Era.NAMES:
		var button := _choice(its_name, group, _pick_era.bind(its_name))
		eras.add_child(button)
		_eras.append(button)
	_era_note.custom_minimum_size.y = 36
	rows.add_child(_era_note)

	rows.add_child(_heading("TERM"))
	var terms := HBoxContainer.new()
	terms.add_theme_constant_override("separation", 6)
	rows.add_child(terms)
	group = ButtonGroup.new()
	for years in TERMS:
		var button := _choice("%d years" % years if years else "No end", group, _pick_term.bind(years))
		terms.add_child(button)
		_terms.append(button)
	rows.add_child(_term_note)

	rows.add_child(_heading("SECTOR"))
	var sector := HBoxContainer.new()
	sector.add_theme_constant_override("separation", 6)
	rows.add_child(sector)
	var seed_label := _label("Seed", "Dim")
	seed_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	seed_label.size_flags_vertical = SIZE_SHRINK_CENTER
	sector.add_child(seed_label)
	_seed.name = "Seed"
	_seed.max_length = str(LARGEST_SEED).length()
	_seed.custom_minimum_size.x = 130
	_seed.text_changed.connect(func(text: String) -> void:
		# What isn't a seed yet leaves the last one standing.
		if text.is_valid_int() and int(text) >= 1:
			seed_value = mini(int(text), LARGEST_SEED)
			_show_sector())
	_seed.focus_exited.connect(func() -> void: _seed.text = str(seed_value))
	_seed.text_submitted.connect(func(_text: String) -> void: _buttons.begin.grab_focus())
	sector.add_child(_seed)
	var another := Button.new()
	another.name = "Another"
	another.text = "Another sector"
	another.pressed.connect(roll_seed)
	sector.add_child(another)
	var between := Control.new()
	between.size_flags_horizontal = SIZE_EXPAND_FILL
	sector.add_child(between)
	sector.add_child(_guide)
	rows.add_child(_label("The seed decides the stars, rivals, officers and council. Accidents and battles turn out differently every time.", "Note"))

	_guide.name = "Guide"
	_guide.text = "Show me the first steps"
	_guide.tooltip_text = "Your Chief of Staff shows you how to survey, settle and supply a first colony, and explains mandates, officers and reviews when they first come up. You can stop at any time."
	_guide.button_pressed = true
	_guide.toggled.connect(func(on: bool) -> void: guided = on)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	rows.add_child(_gap(4))
	rows.add_child(foot)
	foot.add_child(_back_button())
	var begin := Button.new()
	begin.name = "Begin"
	begin.theme_type_variation = "Primary"
	begin.size_flags_horizontal = SIZE_EXPAND_FILL
	begin.custom_minimum_size.y = 40
	begin.pressed.connect(begin_requested.emit)
	foot.add_child(begin)
	_buttons.begin = begin
	return frame


func _pick_regime(to: int) -> void:
	regime = to as Government.Regime
	_show_choices()


func _pick_era(to: String) -> void:
	era_name = to
	_show_choices()


func _pick_term(to: int) -> void:
	term = to
	_show_choices()


func _show_choices() -> void:
	for i in _regimes.size():
		_regimes[i].set_pressed_no_signal(i == regime)
	for i in _eras.size():
		_eras[i].set_pressed_no_signal(Era.NAMES[i] == era_name)
	for i in _terms.size():
		_terms[i].set_pressed_no_signal(TERMS[i] == term)
	var office := RegimeDrift.title(regime)
	_office.text = "%s of %s" % [office, RegimeDrift.government_name(regime)]
	_perk.text = RegimeRules.PERKS[regime]
	_constraint.text = RegimeRules.CONSTRAINTS[regime]
	var era := Era.by_name(era_name)
	_era_note.text = "%s A courier takes %d days to cross a system and a ship %d. Ships jump up to %s light-years." % [
			ERA_MOODS[era_name], roundi(era.courier_days), roundi(era.cross_days), str(era.jump_range).trim_suffix(".0")]
	_term_note.text = ("The game ends with the review of Year %d, and an epilogue tells what you leave behind. You can still play on." % term
			if term else "You serve until you retire or the council has had enough of you.")
	_buttons.begin.text = "Take command as %s" % office
	alignment_shown.emit(Government.REGIME_ALIGNMENTS[regime])
	_show_room(regime)
	_show_sector()


# ---------- Settings ----------

func _make_settings(face: ConsoleTheme.Face) -> Control:
	var frame := PanelContainer.new()
	frame.theme_type_variation = "Overlay"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	frame.add_child(rows)
	rows.add_child(_label("SETTINGS", "Title"))
	rows.add_child(_heading("TYPEFACE"))
	var faces := OptionButton.new()
	faces.name = "Faces"
	for face_name in ConsoleTheme.FACE_NAMES:
		faces.add_item(face_name)
	faces.select(face)
	faces.size_flags_horizontal = SIZE_SHRINK_BEGIN
	faces.item_selected.connect(func(index: int) -> void: face_picked.emit(index as ConsoleTheme.Face))
	rows.add_child(faces)
	rows.add_child(_heading("TEXT SIZE"))
	var sizes := HBoxContainer.new()
	sizes.add_theme_constant_override("separation", 6)
	rows.add_child(sizes)
	var group := ButtonGroup.new()
	for percent in TEXT_SIZES:
		var button := _choice("%d%%" % percent, group, text_size_picked.emit.bind(percent))
		sizes.add_child(button)
		_sizes.append(button)
	rows.add_child(_size_note)
	rows.add_child(_heading("KEYS"))
	_keys.changed.connect(keys_changed.emit)
	rows.add_child(_keys)
	rows.add_child(_heading("SOUND"))
	rows.add_child(_sound)
	rows.add_child(_label("Kept between games. What stops the clock is under Alerts, at the top of the main screen.", "Note"))
	rows.add_child(_gap(4))
	rows.add_child(_back_button())
	return frame


# ---------- Behind it all ----------

# The next game's sector while one is being set up, otherwise the one being played.
func _show_sector() -> void:
	var of_game := _playing and page != Page.NEW_GAME
	_sector.show_sector(_game_seed if of_game else seed_value, _game_era if of_game else era_name)
	_sky.hang(_game_seed if of_game else seed_value)
	_sky.look(_sector._yaw, _sector._pitch)
	var era := Era.by_name(era_name)
	_caption.text = "%d stars within %d light-years of Sol" % [era.star_count, roundi(era.sector_radius)] if page == Page.NEW_GAME else ""


func _process(_delta: float) -> void:
	if visible:
		_sky.look(_sector._yaw, _sector._pitch)


# Fades to a regime's chamber, or to open space with -1.
func _show_room(to: int) -> void:
	var texture: Texture2D = CouncilRoom.PAINTINGS[to] if to >= 0 else null
	if to >= 0 and _rooms[1].texture == texture and _rooms[1].modulate.a > 0.0:
		return
	if _fade:
		_fade.kill()
	# The one in front becomes the one behind.
	_rooms.reverse()
	move_child(_rooms[1], _shade.get_index() - 1)
	if to >= 0:
		_rooms[1].texture = texture
		CouncilRoom.tint(_rooms[1].material, Government.REGIME_ALIGNMENTS[to])
	_rooms[1].modulate.a = 0.0
	if not is_inside_tree():
		return
	_fade = create_tween().set_parallel()
	if to >= 0:
		_fade.tween_property(_rooms[1], "modulate:a", 1.0, FADE_SECONDS)
		_fade.chain().tween_property(_rooms[0], "modulate:a", 0.0, 0.0)
	else:
		_fade.tween_property(_rooms[0], "modulate:a", 0.0, FADE_SECONDS)


func _back_button() -> Button:
	var button := Button.new()
	button.name = "Back"
	button.text = "Back"
	button.custom_minimum_size = Vector2(90, 40)
	button.size_flags_horizontal = SIZE_SHRINK_BEGIN
	button.pressed.connect(back)
	return button


static func _choice(text: String, group: ButtonGroup, pressed: Callable) -> Button:
	var button := Button.new()
	button.theme_type_variation = "Tab"
	button.toggle_mode = true
	button.button_group = group
	button.text = text
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(80, 32)
	button.pressed.connect(pressed)
	return button


static func _heading(text: String) -> Label:
	var label := _label(text, "Heading")
	label.custom_minimum_size.y = 24
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return label


static func _label(text: String, variation: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


static func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = MOUSE_FILTER_IGNORE
	return gap
