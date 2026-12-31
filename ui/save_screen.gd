class_name SaveScreen
extends ColorRect
## The saved games, newest first: save this one, or open, overwrite or delete another.

signal closed
## Save under a name, in place of an old save if a path is given.
signal save_requested(its_name: String, path: String)
signal load_requested(info: SaveGame.Info)

const MONTHS: Array[String] = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var _title := Label.new()
var _close := Button.new()
var _new_row := HBoxContainer.new()
var _name := LineEdit.new()
var _save := Button.new()
var _note := Label.new()
var _scroll := ScrollContainer.new()
var _list := VBoxContainer.new()
var _saves: Array[SaveGame.Info] = []
var _saving := false
# Asks before a save is overwritten or deleted.
var _confirm: ConfirmPanel


func _init(confirm: ConfirmPanel) -> void:
	_confirm = confirm
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var rows := VBoxContainer.new()
	rows.custom_minimum_size.x = 820
	rows.add_theme_constant_override("separation", 10)
	frame.add_child(rows)

	var top := HBoxContainer.new()
	rows.add_child(top)
	_title.theme_type_variation = "Title"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_close.name = "Close"
	_close.text = "Close"
	_close.pressed.connect(close)
	top.add_child(_close)

	_new_row.add_theme_constant_override("separation", 8)
	rows.add_child(_new_row)
	var label := Label.new()
	label.theme_type_variation = "Dim"
	label.text = "Name"
	_new_row.add_child(label)
	_name.name = "SaveName"
	_name.max_length = SaveGame.MOST_NAME
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.text_submitted.connect(func(_text: String) -> void: _save_as())
	_name.text_changed.connect(func(text: String) -> void: _save.disabled = text.strip_edges() == "")
	_new_row.add_child(_name)
	_save.name = "SaveNew"
	_save.text = "Save this game"
	_save.theme_type_variation = "Primary"
	_save.pressed.connect(_save_as)
	_new_row.add_child(_save)

	_note.theme_type_variation = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_note)
	_scroll.custom_minimum_size.y = 460
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	rows.add_child(_scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_right", 12)
	_scroll.add_child(margin)
	_list.add_theme_constant_override("separation", 6)
	margin.add_child(_list)


## Opens the list to save the game, with a name to start from, or to load one.
func open(saving: bool, suggested := "") -> void:
	_saving = saving
	_title.text = "SAVE THIS GAME" if saving else "LOAD A GAME"
	_new_row.visible = saving
	_name.text = suggested
	_save.disabled = suggested == ""
	_scroll.scroll_vertical = 0
	show_saves()
	visible = true
	if saving:
		_name.grab_focus()
		_name.select_all()
	else:
		_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


## Says what went wrong, or how saving works if nothing did.
func show_note(error := "") -> void:
	_note.text = error if error else "%s makes a quick save and %s goes back to it. The game also saves itself at the start of each year, and keeps the last %d." % [
			KeyBindings.label(KeyBindings.Action.SAVE), KeyBindings.label(KeyBindings.Action.LOAD), SaveGame.AUTOSAVES]
	_note.add_theme_color_override("font_color", ConsoleTheme.HOSTILE if error else ConsoleTheme.DIM)


func show_saves() -> void:
	show_note()
	_saves = SaveGame.list()
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for info in _saves:
		_list.add_child(_row(info))
	if _saves.is_empty():
		var none := Label.new()
		none.theme_type_variation = "Dim"
		none.text = "No saved games yet."
		_list.add_child(none)


func _row(info: SaveGame.Info) -> Control:
	var card := PanelContainer.new()
	card.theme_type_variation = "Card"
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)
	var about := VBoxContainer.new()
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.add_theme_constant_override("separation", 2)
	row.add_child(about)
	about.add_child(_text(info.name, "ShipName"))
	if info.error:
		var problem := _text(info.error, "Value")
		problem.add_theme_color_override("font_color", ConsoleTheme.HOSTILE)
		about.add_child(problem)
	else:
		about.add_child(_text("%s · %s era · %s · seed %d" % [date(info.day), info.era, info.regime, info.seed_value], "Value"))
	var when := _text(when_saved(info.saved), "Note")
	when.size_flags_horizontal = Control.SIZE_SHRINK_END
	when.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	when.clip_text = false
	when.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	row.add_child(when)
	# A quick save or an autosave would soon be written over in its turn.
	if _saving and info.error == "" and info.kind == SaveGame.Kind.NAMED:
		row.add_child(_button("Overwrite", "", "Save this game in its place", _ask_overwrite.bind(info)))
	if not _saving and info.error == "":
		row.add_child(_button("Load", "Primary", "Go on from here", load_requested.emit.bind(info)))
	row.add_child(_button("Delete", "", "Delete this save", func() -> void:
		_confirm.ask("Delete “%s”, %s? It can't be brought back." % [info.name, date(info.day)] if info.error == ""
				else "Delete “%s”? It can't be brought back." % info.name, "Delete", _delete.bind(info))))
	return card


static func _text(text: String, variation: String) -> Label:
	var label := Label.new()
	label.theme_type_variation = variation
	label.text = text
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


static func _button(text: String, variation: String, tip: String, pressed: Callable) -> Button:
	var button := Button.new()
	button.name = text
	button.text = text
	button.theme_type_variation = variation
	button.tooltip_text = tip
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(pressed)
	return button


func _save_as() -> void:
	var its_name := _name.text.strip_edges()
	if its_name == "":
		return
	for info in _saves:
		if info.kind == SaveGame.Kind.NAMED and info.name == its_name:
			_ask_overwrite(info)
			return
	save_requested.emit(its_name, "")


# It keeps its name, unless the player has typed another.
func _ask_overwrite(info: SaveGame.Info) -> void:
	_confirm.ask("Overwrite “%s”%s with this game?" % [info.name, ", " + date(info.day) + "," if info.error == "" else ""],
			"Overwrite", func() -> void: save_requested.emit(info.name, info.path))


func _delete(info: SaveGame.Info) -> void:
	var error := SaveGame.delete(info.path)
	show_saves()
	if error:
		show_note(error)


## For example "Year 5 · Day 1500".
static func date(day: float) -> String:
	return "Year %d · Day %d" % [int(day / Economy.YEAR) + 1, int(day)]


## In local time, for example "24 Dec 2026, 14:05".
static func when_saved(seconds: float) -> String:
	var there := Time.get_datetime_dict_from_unix_time(int(seconds) + int(Time.get_time_zone_from_system().bias) * 60)
	return "%d %s %d, %02d:%02d" % [there.day, MONTHS[there.month - 1], there.year, there.hour, there.minute]
