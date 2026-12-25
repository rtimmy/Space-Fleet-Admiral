class_name GroupedList
extends VBoxContainer
## A list of cards the player can group and sort. Clicking a group's heading folds it.
## The choices are kept between sessions.

## The grouping, the sorting or a fold changed: redraw.
signal changed



## One card, and where it belongs.
class Entry:
	var key: Object
	var card: RosterCard
	## Groups are shown in the order of their rank, then their title.
	var rank := 0
	var title := ""
	## Compared item by item with the other entries in the group.
	var order: Array = []


var _bar := HBoxContainer.new()
var _group := OptionButton.new()
var _sort := OptionButton.new()
var _rows := VBoxContainer.new()
var _cards := {}
var _headers := {}
var _folded := {}
var _setting: String


func _init(setting: String, groups: Array[String], sorts: Array[String]) -> void:
	_setting = setting
	add_theme_constant_override("separation", 8)
	_rows.add_theme_constant_override("separation", 6)
	_fill(_group, groups, "group", "How the list is grouped")
	_fill(_sort, sorts, "sort", "How each group is sorted")
	add_child(_bar)
	add_child(_rows)


func _fill(menu: OptionButton, names: Array[String], what: String, tip: String) -> void:
	for choice in names:
		menu.add_item(choice)
	menu.tooltip_text = tip
	menu.fit_to_longest_item = false
	menu.add_theme_font_size_override("font_size", 12)
	menu.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	menu.size_flags_horizontal = SIZE_EXPAND_FILL
	menu.item_selected.connect(func(index: int) -> void:
		var file := ConfigFile.new()
		file.load(settings_path())
		file.set_value(_setting, what, index)
		file.save(settings_path())
		changed.emit())
	_bar.add_child(menu)


## Where the choices are kept. Tests and scripts neither read nor change the player's.
static func settings_path() -> String:
	return "user://lists.cfg" if SaveGame.folder.begins_with("user://") else SaveGame.folder.path_join("lists.cfg")


## Restores the choices of the last session.
func load_choices() -> void:
	var file := ConfigFile.new()
	if file.load(settings_path()) != OK:
		return
	for pair: Array in [[_group, "group"], [_sort, "sort"]]:
		var index := int(file.get_value(_setting, pair[1], 0))
		if index >= 0 and index < pair[0].item_count:
			pair[0].select(index)


func choose(group: int, sort: int) -> void:
	_group.select(group)
	_sort.select(sort)


## The card shown for something, or null.
func card_of(key: Object) -> RosterCard:
	return _cards.get(key)


## Empties the list for a new sector.
func clear() -> void:
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_cards.clear()
	_headers.clear()
	_folded.clear()


## Opens the group a card is in, if it is folded.
func unfold(key: Object) -> void:
	var card := card_of(key)
	if card and not card.visible:
		_folded.erase(card.get_meta("group", ""))
		changed.emit()


## Brings a card into view once the list has settled: one card opens as another closes.
func reveal(key: Object) -> void:
	unfold(key)
	if not is_inside_tree():
		return
	await get_tree().process_frame
	await get_tree().process_frame
	var card := card_of(key)
	if card and card.is_visible_in_tree():
		(find_parent("Scroll") as ScrollContainer).ensure_control_visible(card)


## Titles of the groups shown, in order, with the names of what is in each.
func contents() -> Array:
	var result := []
	for child in _rows.get_children():
		if child is Button and child.visible:
			result.append([child.get_meta("title"), []])
		elif child is RosterCard:
			if result.is_empty():
				result.append(["", []])
			result.back()[1].append(child.title())
	return result


func _entry(key: Object, card: RosterCard, group: Array, order: Array) -> Entry:
	var entry := Entry.new()
	entry.key = key
	entry.card = card
	entry.rank = group[0]
	entry.title = group[1]
	entry.order = order
	return entry


func _add_card(key: Object, card: RosterCard) -> void:
	_cards[key] = card
	_rows.add_child(card)


# Puts the cards in order under their groups' headings, and drops the cards of anything gone.
func _arrange(entries: Array[Entry]) -> void:
	var counts := {}
	var kept := {}
	for entry in entries:
		counts[entry.title] = counts.get(entry.title, 0) + 1
		kept[entry.key] = true
	for key: Object in _cards.keys():
		if not kept.has(key):
			_rows.remove_child(_cards[key])
			_cards[key].queue_free()
			_cards.erase(key)
	entries.sort_custom(func(a: Entry, b: Entry) -> bool:
		return [a.rank, a.title] + a.order < [b.rank, b.title] + b.order)
	var place := 0
	var last := ""
	for entry in entries:
		if entry.title != last:
			last = entry.title
			var header := _header(entry.title)
			header.text = "%s  %s (%d)" % ["+" if _folded.has(last) else "–", last, counts[last]]
			_put(header, place)
			place += 1
		entry.card.set_meta("group", entry.title)
		entry.card.visible = not _folded.has(entry.title)
		_put(entry.card, place)
		place += 1
	for title: String in _headers.keys():
		if not counts.has(title):
			_rows.remove_child(_headers[title])
			_headers[title].queue_free()
			_headers.erase(title)


func _put(child: Control, place: int) -> void:
	if child.get_index() != place:
		_rows.move_child(child, place)


func _header(title: String) -> Button:
	if not _headers.has(title):
		var header := Button.new()
		header.theme_type_variation = "GroupHeader"
		header.alignment = HORIZONTAL_ALIGNMENT_LEFT
		header.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		header.tooltip_text = "Fold or open this group"
		header.set_meta("title", title)
		header.pressed.connect(func() -> void:
			if not _folded.erase(title):
				_folded[title] = true
			changed.emit())
		_headers[title] = header
		_rows.add_child(header)
	return _headers[title]


## Sorting key for how far a system is from Sol: jumps, then light-years.
static func distance(sim: Simulation, star: int) -> Array:
	return [sim.hops[star], sim.stars[star].distance_to(sim.stars[0])]
