class_name AttentionPanel
extends VBoxContainer
## One line saying how many things need the Admiral, which opens into a list of them.

## A line was clicked: go to a ship, colony, officer, mandate, decision or screen.
signal picked(target: Variant)

const COLORS: Array[Color] = [ConsoleTheme.HOSTILE, ConsoleTheme.STALE, ConsoleTheme.INK]
## The list scrolls once it is taller than this.
const MOST_HEIGHT := 190.0

var _header := Button.new()
var _scroll := ScrollContainer.new()
var _lines := VBoxContainer.new()
var _items: Array[Attention.Item] = []
var _open := false
var _now := 0.0
# Which target of each kind of line comes next.
var _next := {}


func _init() -> void:
	add_theme_constant_override("separation", 4)
	_header.theme_type_variation = "GroupHeader"
	_header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_header.pressed.connect(func() -> void:
		_open = not _open
		_show_lines())
	add_child(_header)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lines.size_flags_horizontal = SIZE_EXPAND_FILL
	_lines.add_theme_constant_override("separation", 0)
	_lines.minimum_size_changed.connect(_fit)
	_scroll.add_child(_lines)
	add_child(_scroll)


func clear() -> void:
	_next.clear()


func show_items(sim: Simulation) -> void:
	_items = Attention.gather(sim)
	_now = sim.now
	_show_lines()


func _show_lines() -> void:
	var urgent := _items.filter(func(i: Attention.Item) -> bool: return i.urgency == Attention.Urgency.URGENT).size()
	var count := _items.size()
	_header.text = "Nothing needs you"
	if count:
		_header.text = "%s  %d thing%s you" % ["–" if _open else "+", count, " needs" if count == 1 else "s need"]
		if urgent:
			_header.text += " · %d urgent" % urgent
	_header.disabled = count == 0
	_header.tooltip_text = "" if count == 0 else "Fold this list" if _open else "Show what needs you"
	var color := ConsoleTheme.HOSTILE if urgent else ConsoleTheme.CHROME
	_header.add_theme_color_override("font_color", color)
	_scroll.visible = _open and count > 0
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
	_scroll.custom_minimum_size.y = minf(_lines.get_combined_minimum_size().y, MOST_HEIGHT)
