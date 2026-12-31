class_name AttentionPanel
extends PanelContainer
## A bar over the bottom of the map saying how many matters await the Admiral. It opens upward into a
## list of them, and is gone when there is nothing to do. Once the Admiral has looked at the list the
## bar turns small and gray, until there is something new on it. Urgent things keep it red.

## A line was clicked: go to a ship, colony, officer, mandate, decision or screen.
signal picked(target: Variant)
## Something pressing is new. Each kind is that of an Attention.Item.
signal noticed(kinds: Array[String])

const COLORS: Array[Color] = [ConsoleTheme.HOSTILE, ConsoleTheme.STALE, ConsoleTheme.INK]
## The list scrolls once it is taller than this.
const MOST_HEIGHT := 240.0
const LIST_WIDTH := 380.0
## The least room below for the map's hint.
const BOTTOM := 54.0
const LOUD_SIZE := 17
const QUIET_SIZE := 13
const PULSES := 3
const PULSE_SECONDS := 0.5

var _header := Button.new()
var _scroll := ScrollContainer.new()
var _lines := VBoxContainer.new()
var _items: Array[Attention.Item] = []
var _open := false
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
	set_anchors_preset(PRESET_CENTER_BOTTOM)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BEGIN
	offset_top = -BOTTOM
	offset_bottom = -BOTTOM
	visible = false
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	add_child(rows)
	_header.theme_type_variation = "Alert"
	_header.pressed.connect(func() -> void:
		_open = not _open
		_show_lines())
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lines.size_flags_horizontal = SIZE_EXPAND_FILL
	_lines.add_theme_constant_override("separation", 0)
	_lines.minimum_size_changed.connect(_fit)
	_scroll.add_child(_lines)
	rows.add_child(_scroll)
	rows.add_child(_header)


## Moves the bar up by this much, when the hint below it takes more lines.
func lift(by: float) -> void:
	offset_top = -BOTTOM - by
	offset_bottom = offset_top


func clear() -> void:
	_next.clear()
	_seen = null
	_read.clear()
	_open = false


func show_items(sim: Simulation) -> void:
	_items = Attention.gather(sim)
	_now = sim.now
	_show_lines()
	_notice_new()


# Catches the eye for a moment when something pressing is new, and then keeps still. Idle ships
# come and go too often for that.
func _notice_new() -> void:
	var pressing := {}
	for item in _items:
		if item.urgency != Attention.Urgency.LATER:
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
	modulate = Color.WHITE
	_pulse = create_tween().set_loops(PULSES).set_trans(Tween.TRANS_SINE)
	_pulse.tween_property(self, "modulate", Color(2.0, 2.0, 2.0), PULSE_SECONDS / 2.0)
	_pulse.tween_property(self, "modulate", Color.WHITE, PULSE_SECONDS / 2.0)


# What tells the things on a line apart from others, however the list changes.
static func _keys(item: Attention.Item) -> Dictionary:
	var keys := {}
	for target: Variant in item.targets:
		keys[[item.kind, target.get_instance_id() if target is Object else target]] = true
	return keys


# Whether everything on the list has been looked at and none of it is urgent. Things that are gone
# are forgotten, so that they count as new if they come back.
func _is_quiet() -> bool:
	var listed := {}
	for item in _items:
		listed.merge(_keys(item))
	if _open:
		_read = listed
	for key: Array in _read.keys():
		if not listed.has(key):
			_read.erase(key)
	return _items[0].urgency != Attention.Urgency.URGENT and _read.size() == listed.size()


func _show_lines() -> void:
	var urgent := _items.filter(func(i: Attention.Item) -> bool: return i.urgency == Attention.Urgency.URGENT).size()
	var count := _items.size()
	visible = count > 0
	if count == 0:
		_open = false
		_read.clear()
		return
	var quiet := _is_quiet()
	_header.text = "%d matter%s %s" % [count, "" if count == 1 else "s", "pending" if quiet else "for your decision"]
	if urgent:
		_header.text += " · %d urgent" % urgent
	_header.tooltip_text = "Fold this list" if _open else "Show these matters"
	_color_by(_items[0].urgency, quiet)
	_scroll.visible = _open
	if not _scroll.visible:
		return
	while _lines.get_child_count() < count:
		_lines.add_child(_new_line(_lines.get_child_count()))
	for i in _lines.get_child_count():
		var line: Button = _lines.get_child(i)
		line.visible = i < count
		if line.visible:
			line.text = _items[i].line(_now)
			line.add_theme_color_override("font_color", COLORS[_items[i].urgency])
			line.tooltip_text = "Go to the next one" if _items[i].targets.size() > 1 else "Go to it"
	_fit()


# The bar takes the color of the most pressing thing on it, or gray once it has been looked at.
func _color_by(urgency: Attention.Urgency, quiet: bool) -> void:
	var look := [urgency, quiet, ConsoleTheme.panel, ConsoleTheme.title_extra]
	if look == _look:
		return
	_look = look
	var box := ConsoleTheme._box(ConsoleTheme.panel, ConsoleTheme.line if quiet else COLORS[urgency], 4, 8, 1 if quiet else 4)
	box.set_border_width_all(1 if quiet or urgency == Attention.Urgency.LATER else 2)
	add_theme_stylebox_override("panel", box)
	_header.add_theme_color_override("font_color", ConsoleTheme.DIM if quiet else COLORS[urgency])
	_header.add_theme_font_size_override("font_size", (QUIET_SIZE if quiet else LOUD_SIZE) + ConsoleTheme.title_extra)


func _new_line(index: int) -> Button:
	var line := Button.new()
	line.theme_type_variation = "Row"
	line.alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.pressed.connect(_pick.bind(index))
	return line


# Each click on a line about several things goes to the next of them.
func _pick(index: int) -> void:
	var item := _items[index]
	var turn: int = _next.get(item.kind, 0) if item.targets.size() > 1 else 0
	_next[item.kind] = turn + 1
	picked.emit(item.targets[turn % item.targets.size()])


func _fit() -> void:
	_scroll.custom_minimum_size = Vector2(LIST_WIDTH, minf(_lines.get_combined_minimum_size().y, MOST_HEIGHT))
