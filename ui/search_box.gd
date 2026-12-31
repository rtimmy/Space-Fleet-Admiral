class_name SearchBox
extends ColorRect
## Finds any ship, officer, colony or star by name, and goes to it.

## A ship, officer, colony or star was chosen.
signal picked(target: Variant)

## How many matches are listed.
const MOST := 9


## Something that can be found.
class Match:
	var target: Object
	var name: String
	## What it is, and what is known of it.
	var about: String
	## How well it fits what was typed: the lowest comes first.
	var fit := 0


var _sim: Simulation
var _edit := LineEdit.new()
var _rows := VBoxContainer.new()
var _note := Label.new()
var _found: Array[Match] = []
var _at := 0


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.6)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			close())
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_CENTER_TOP)
	frame.grow_horizontal = GROW_DIRECTION_BOTH
	frame.offset_top = 120
	frame.custom_minimum_size.x = 520
	add_child(frame)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	frame.add_child(column)
	_edit.placeholder_text = "Find a ship, officer, colony or star"
	_edit.text_changed.connect(_search)
	_edit.text_submitted.connect(func(_text: String) -> void: _pick(_at))
	_edit.gui_input.connect(_steer)
	# Another screen that opens takes the focus, and the search gives way to it.
	_edit.focus_exited.connect(close)
	column.add_child(_edit)
	_rows.add_theme_constant_override("separation", 0)
	column.add_child(_rows)
	_note.theme_type_variation = "Note"
	column.add_child(_note)


func open(sim: Simulation) -> void:
	_sim = sim
	visible = true
	_edit.text = ""
	_search("")
	_edit.grab_focus()


func close() -> void:
	if visible:
		visible = false
		_edit.release_focus()


## Everything whose name has all the words typed, the closest first. It only knows what
## headquarters knows.
static func find(sim: Simulation, typed: String) -> Array[Match]:
	var words := typed.to_lower().split(" ", false)
	var found: Array[Match] = []
	if words.is_empty():
		return found
	for ship in sim.ships:
		if not ship.gone:
			_try(found, words, ship, ship.name, "%s · %s" % [Ship.type_name(ship.role, true), ShipCard.brief(sim, ship)])
	for officer in sim.roster.serving():
		_try(found, words, officer, officer.name, "%s · %s" % [Officer.RANK_NAMES[officer.rank], OfficerCard.brief(sim, officer)])
	var settled := {}
	for colony in sim.economy.known_colonies(sim.now):
		settled[colony.star] = true
		_try(found, words, colony, colony.name, "Colony at %s" % colony.star.name, colony.star.full_name())
	for star in sim.stars:
		# A colony leads to its star as well.
		if not settled.has(star):
			_try(found, words, star, star.full_name(), "Star" if star.id == 0 else "Star · %.1f ly from Sol" % star.distance_to(sim.stars[0]))
	var order := {}
	for i in found.size():
		order[found[i]] = i
	found.sort_custom(func(a: Match, b: Match) -> bool: return [a.fit, order[a]] < [b.fit, order[b]])
	return found


static func _try(found: Array[Match], words: PackedStringArray, target: Object, its_name: String, about: String, also := "") -> void:
	var text := (its_name + " " + also).to_lower()
	var fit := 0
	for word in words:
		var at := text.find(word)
		if at < 0:
			return
		if at > 0 and not (" " + word) in text and not ("“" + word) in text:
			fit = 2
		elif at > 0:
			fit = maxi(fit, 1)
	# Words out of order, such as a surname first, still count as the start of a name.
	if text.begins_with(" ".join(words)):
		fit = 0
	var result := Match.new()
	result.target = target
	result.name = its_name
	result.about = about
	result.fit = fit
	found.append(result)


func _search(typed: String) -> void:
	_found = find(_sim, typed)
	_at = 0
	var hidden := _found.size() - MOST
	_note.text = "Up and down to choose · Enter to go there · Esc to close"
	if typed.strip_edges() and _found.is_empty():
		_note.text = "Nothing headquarters knows of has that name."
	elif hidden > 0:
		_note.text = "%d more. Type more of the name to narrow it down." % hidden
	_show_rows()


func _show_rows() -> void:
	while _rows.get_child_count() < MOST:
		var button := Button.new()
		button.theme_type_variation = "NameRow"
		button.toggle_mode = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.focus_mode = FOCUS_NONE
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.pressed.connect(_pick.bind(_rows.get_child_count()))
		_rows.add_child(button)
	for i in MOST:
		var row: Button = _rows.get_child(i)
		row.visible = i < _found.size()
		if row.visible:
			row.text = "%s  ·  %s" % [_found[i].name, _found[i].about]
			row.set_pressed_no_signal(i == _at)


# The arrows choose a match while the cursor stays in the box.
func _steer(event: InputEvent) -> void:
	var step := int(event.is_action_pressed("ui_down", true)) - int(event.is_action_pressed("ui_up", true))
	if step:
		var count := mini(_found.size(), MOST)
		_at = posmod(_at + step, count) if count else 0
		_show_rows()
	elif event.is_action_pressed("ui_cancel"):
		close()
	elif not event.is_action_pressed("ui_focus_next") and not event.is_action_pressed("ui_focus_prev"):
		return
	_edit.accept_event()


func _pick(index: int) -> void:
	if index < _found.size():
		var target := _found[index].target
		close()
		picked.emit(target)
