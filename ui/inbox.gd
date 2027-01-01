class_name Inbox
extends PanelContainer
## Everything that waits for the Admiral, under the mandates at the right of the map. The bar says how
## much there is, and opens into a list, most pressing first, with the Chief of Staff at its head. A decision opens in place, with its choices.
## A new one opens the inbox by itself. Once the Admiral has looked, the bar turns small and gray until
## there is something new. Urgent things keep it red.

## A line was clicked: go to a ship, colony, officer, mandate, decision or screen.
signal picked(target: Variant)
## Something pressing is new. Each kind is that of an Attention.Item.
signal noticed(kinds: Array[String])
signal opened

const COLORS: Array[Color] = [ConsoleTheme.HOSTILE, ConsoleTheme.STALE, ConsoleTheme.INK, ConsoleTheme.DIM]
## Narrow enough to leave Sol in view, even with large text.
const LIST_WIDTH := 306.0
const EDGE := 10.0
## Kept clear at the bottom of the map, for the zoom buttons.
const CLEAR_BELOW := 56.0
const LOUD_SIZE := 17
const QUIET_SIZE := 13
const PULSES := 3
const PULSE_SECONDS := 0.5

var decisions := DecisionCards.new()
var _header := Button.new()
var _chief := ChiefStrip.new()
var _sim: Simulation
var _scroll := ScrollContainer.new()
# A row for each thing: a heading that few have, the line itself and the decision's card.
var _lines := VBoxContainer.new()
# Those rows, below what the Chief of Staff says of the other answers.
var _list := VBoxContainer.new()
var _items: Array[Attention.Item] = []
var _open := false
# Whether a new decision opened it, rather than the player.
var _by_itself := false
# The target whose card is open, or null.
var _expanded: Variant = null
var _now := 0.0
# Which target of each kind of line comes next.
var _next := {}
# What was pressing last time, to notice anything new. Null before the first look.
var _seen: Variant = null
var _look := []
# What was on the list when the Admiral last had it open.
var _read := {}
var _pulse: Tween


func _init() -> void:
	set_anchors_preset(PRESET_TOP_RIGHT)
	grow_horizontal = GROW_DIRECTION_BEGIN
	offset_left = -EDGE
	offset_right = -EDGE
	visible = false
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	add_child(rows)
	_header.theme_type_variation = "Alert"
	_header.pressed.connect(toggle)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_lines.size_flags_horizontal = SIZE_EXPAND_FILL
	_lines.add_theme_constant_override("separation", 0)
	_list.size_flags_horizontal = SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	_list.minimum_size_changed.connect(_fit)
	_list.add_child(_chief._others)
	_list.add_child(_lines)
	_scroll.add_child(_list)
	_chief.other_side_shown.connect(func(is_shown: bool) -> void:
		if is_shown:
			_scroll.scroll_vertical = 0
		elif _expanded != null:
			_scroll_to(_expanded))
	rows.add_child(_header)
	_chief.custom_minimum_size.x = LIST_WIDTH
	_chief.visible = false
	_chief.minimum_size_changed.connect(_fit)
	rows.add_child(_chief)
	rows.add_child(_scroll)
	# Cards wait here until the list has a place for them.
	decisions.visible = false
	rows.add_child(decisions)


func _ready() -> void:
	if get_parent_control():
		get_parent_control().resized.connect(_fit)
	_fit()


## Moves it below what is above it.
func sit_at(top: float) -> void:
	if offset_top == top:
		return
	offset_top = top
	offset_bottom = top
	_fit()


func clear() -> void:
	decisions.clear()
	_sim = null
	_items.clear()
	_next.clear()
	_seen = null
	_read.clear()
	_expanded = null
	_open = false
	_by_itself = false
	_show_lines()


func is_open() -> bool:
	return _open


func toggle() -> void:
	if _items.is_empty():
		return
	_set_open(not _open)


func close() -> void:
	if _open:
		_set_open(false)


func _set_open(to: bool, by_itself := false) -> void:
	_open = to
	_by_itself = by_itself
	if not to:
		_expanded = null
	_show_lines()
	if to:
		opened.emit()


func show_items(sim: Simulation) -> void:
	var fresh := decisions.show_decisions(sim)
	_items = Attention.gather(sim)
	_sim = sim
	_now = sim.now
	if _expanded != null and _item_about(_expanded) == null:
		_expanded = null
		# It opened for a decision that has been made.
		if _by_itself:
			_open = false
	var pressing := _items.filter(func(item: Attention.Item) -> bool:
		return item.urgency != Attention.Urgency.NOTE and fresh.has(item.targets[0]))
	if not pressing.is_empty() and _expanded == null:
		_expanded = pressing[0].targets[0]
		if _open:
			_show_lines()
		else:
			_set_open(true, true)
		_scroll_to(_expanded)
	else:
		_show_lines()
	_notice_new()


## Opens a decision and flashes it, so the eye finds it.
func point_to(target: Variant) -> void:
	var card := decisions.card_for(target)
	if card == null or _item_about(target) == null:
		return
	if _open and is_same(_expanded, target):
		return
	_expanded = target
	if _open:
		_show_lines()
	else:
		_set_open(true)
	if not is_inside_tree():
		return
	_scroll_to(target)
	var tween := card.create_tween().set_loops(3)
	tween.tween_property(card, "modulate", Color(1.9, 1.9, 1.9), 0.15)
	tween.tween_property(card, "modulate", Color.WHITE, 0.25)


func _item_about(target: Variant) -> Attention.Item:
	for item in _items:
		if is_same(item.targets[0], target):
			return item
	return null


# The cards are laid out a frame or two after they change.
func _scroll_to(target: Variant) -> void:
	for i in 3:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	var card := decisions.card_for(target)
	if card == null or not card.is_visible_in_tree():
		return
	# With its line, which is its heading. A card too tall to fit shows its start.
	var row: Control = card.get_parent().get_parent()
	if row.size.y > _scroll.size.y:
		_scroll.scroll_vertical = roundi(_lines.position.y + row.position.y)
	else:
		_scroll.ensure_control_visible(row)


# Catches the eye for a moment when something pressing is new, and then keeps still. Idle ships
# come and go too often for that.
func _notice_new() -> void:
	var pressing := {}
	for item in _items:
		if item.urgency < Attention.Urgency.LATER:
			pressing.merge(_keys(item))
	var kinds: Array[String] = []
	if _seen != null:
		for key: Array in pressing:
			if not _seen.has(key):
				kinds.append(key[0])
	_seen = pressing
	if kinds.is_empty() or not is_inside_tree():
		return
	noticed.emit(kinds)
	if _pulse:
		_pulse.kill()
	_header.modulate = Color.WHITE
	_pulse = create_tween().set_loops(PULSES).set_trans(Tween.TRANS_SINE)
	_pulse.tween_property(_header, "modulate", Color(2.0, 2.0, 2.0), PULSE_SECONDS / 2.0)
	_pulse.tween_property(_header, "modulate", Color.WHITE, PULSE_SECONDS / 2.0)


# What tells the things on a line apart from others, however the list changes.
static func _keys(item: Attention.Item) -> Dictionary:
	var keys := {}
	for target: Variant in item.targets:
		keys[[item.kind, target.get_instance_id() if target is Object else target]] = true
	return keys


# Whether everything that needs the Admiral has been looked at and none of it is urgent. Things that are
# gone are forgotten, so that they count as new if they come back.
func _is_quiet(matters: Array[Attention.Item]) -> bool:
	var listed := {}
	for item in matters:
		listed.merge(_keys(item))
	if _open and not _by_itself:
		_read = listed
	for key: Array in _read.keys():
		if not listed.has(key):
			_read.erase(key)
	return matters.is_empty() or matters[0].urgency != Attention.Urgency.URGENT and _read.size() == listed.size()


func _show_lines() -> void:
	var matters := _items.filter(func(i: Attention.Item) -> bool: return i.urgency != Attention.Urgency.NOTE)
	var urgent := matters.filter(func(i: Attention.Item) -> bool: return i.urgency == Attention.Urgency.URGENT).size()
	visible = not _items.is_empty()
	if not visible:
		_open = false
		_by_itself = false
		_read.clear()
	var quiet := _is_quiet(matters)
	var count := matters.size()
	_header.text = "%d matter%s %s" % [count, "" if count == 1 else "s", "· %d urgent" % urgent if urgent
			else "pending" if quiet else "for your decision"] if count else "%d under way" % _items.size()
	show_key()
	if visible:
		_color_by(_items[0].urgency, quiet)
	_scroll.visible = _open
	_chief.visible = _open
	if _open:
		_chief.show_advice(_sim, _expanded, decisions.advice_for(_expanded) if _expanded != null else null,
				decisions.spoken_for(_expanded) if _expanded != null else {}, urgent, count)
	while _lines.get_child_count() < _items.size() and _open:
		_lines.add_child(_new_row(_lines.get_child_count()))
	for i in _lines.get_child_count():
		var row: Control = _lines.get_child(i)
		row.visible = _open and i < _items.size()
		if row.visible:
			_show_row(row, i, i == matters.size())
	_fit()


func show_key() -> void:
	_header.tooltip_text = "%s (%s)" % ["Fold this list" if _open else "Show these matters", KeyBindings.label(KeyBindings.Action.INBOX)]


func _show_row(row: Control, index: int, first_note: bool) -> void:
	var item := _items[index]
	var card := decisions.card_for(item.targets[0])
	var is_expanded := card != null and is_same(_expanded, item.targets[0])
	row.get_child(0).visible = first_note
	var line: Button = row.get_child(1)
	line.text = "– " + str(card.get_meta("heading")) if is_expanded else ("+ " if card else "") + item.line(_now)
	line.add_theme_color_override("font_color", COLORS[item.urgency])
	line.tooltip_text = "Go to the next one" if item.targets.size() > 1 else "Go to it" if card == null else "Fold it" if is_expanded else "Open it"
	var holder: Control = row.get_child(2)
	holder.visible = is_expanded
	# Rows are used again for other things, so what they held goes back.
	for held in holder.get_children():
		if held != card:
			held.reparent(decisions, false)
	if card and card.get_parent() != holder:
		card.get_parent().remove_child(card)
		holder.add_child(card)


# The bar takes the color of the most pressing thing on it, or gray once it has been looked at.
func _color_by(urgency: Attention.Urgency, quiet: bool) -> void:
	var look := [urgency, quiet, ConsoleTheme.panel, ConsoleTheme.title_extra]
	if look == _look:
		return
	_look = look
	var box := ConsoleTheme._box(ConsoleTheme.panel, ConsoleTheme.line if quiet else COLORS[urgency], 4, 8, 1 if quiet else 4)
	box.set_border_width_all(1 if quiet or urgency >= Attention.Urgency.LATER else 2)
	add_theme_stylebox_override("panel", box)
	_header.add_theme_color_override("font_color", ConsoleTheme.DIM if quiet else COLORS[urgency])
	_header.add_theme_font_size_override("font_size", (QUIET_SIZE if quiet else LOUD_SIZE) + ConsoleTheme.title_extra)


func _new_row(index: int) -> Control:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	var heading := Label.new()
	heading.theme_type_variation = "Category"
	heading.text = "UNDER WAY"
	row.add_child(heading)
	var line := Button.new()
	line.theme_type_variation = "Row"
	line.alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.pressed.connect(_pick.bind(index))
	row.add_child(line)
	row.add_child(VBoxContainer.new())
	return row


# A decision opens or folds. Each click on a line about several things goes to the next of them.
func _pick(index: int) -> void:
	var item := _items[index]
	if decisions.card_for(item.targets[0]):
		_by_itself = false
		var folds := is_same(_expanded, item.targets[0])
		_expanded = null if folds else item.targets[0]
		_show_lines()
		if folds:
			return
		_scroll_to(_expanded)
		if item.targets[0] is String:
			return
	var turn: int = _next.get(item.kind, 0) if item.targets.size() > 1 else 0
	_next[item.kind] = turn + 1
	picked.emit(item.targets[turn % item.targets.size()])


# As tall as the list needs, up to the room there is on the map.
func _fit() -> void:
	var tall := _list.get_combined_minimum_size().y
	if is_inside_tree() and get_parent_control():
		var rest := get_combined_minimum_size().y - (_scroll.custom_minimum_size.y if _scroll.visible else 0.0)
		tall = minf(tall, maxf(0.0, get_parent_control().size.y - offset_top - CLEAR_BELOW - rest))
	_scroll.custom_minimum_size = Vector2(LIST_WIDTH, tall)
	reset_size.call_deferred()
