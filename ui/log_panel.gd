class_name LogPanel
extends PanelContainer
## The message log, newest first. Buttons narrow it to one subject, and clicking an entry
## goes to what it is about.

## An entry or a name in it was clicked: go to a ship, star or battle, or a screen.
signal picked(target: Variant)

enum Topic { ALL, BATTLES, RIVALS, COUNCIL, COLONIES, FLEET, NEWS }

const TOPIC_NAMES: Array[String] = ["All", "Battles", "Rivals", "Council", "Colonies", "Fleet", "News"]
const TOPIC_TIPS: Array[String] = [
	"Every entry",
	"Battles, raids, blockades and enemies sighted",
	"Rival states: claims, treaties, envoys, ultimatums and war",
	"Mandates, reviews, votes, money and reports to the council",
	"Outposts and colonies, their supplies and their shipyards",
	"Your ships: orders, arrivals, building and repairs",
	"Headlines from the capital. They take the government's side, or argue with it; your reports don't",
]
## An entry can be about several of these. What is about none of them is about the fleet.
const WORDS := {
	Topic.BATTLES: "^(BATTLE|CONTACT|RAID|ATTACK|HARASSED|IDENTIFIED|ALARM|INCIDENT|BLOCKADE|COLONY LOST)|raider|blockade|warned off|faced down",
	Topic.RIVALS: "^(CLAIM|INTEL|INCURSION|PROTEST|EXPOSED)|treaty|armistice|red line|ultimatum|ceasefire|envoy(?! ship)|threat assessment",
	Topic.COUNCIL: "council|mandate|commit|readiness|threat assessment|hawks|doves|budget|upkeep|^ALARM|^THE STATE|^ELECTION|^CAMPAIGN|^RUMORS|^STATEMENT|^Under |^Review of|becomes Admiral",
	Topic.COLONIES: "^(LOST COLONY|PACT|JOINED|OCCUPIED|TAKEN|PETITION|SLOWDOWN|UPRISING|REFUSED|WARNING|INDEPENDENCE)|INTEL: agents|recognize|uprising|charter|the port|its port|^You (promise|grant|refuse) |working slowly|half of what it should|back to normal|you promised|and thanks you|colony(?! ship|\\))|colonies|outpost|settlers|supplies|shipyard|materials",
}
const COLORS := {"cmd": "6f8db0", "rep": "cfe6ff", "hos": "ff4d4d", "news": "c9b8e0"}
## How many entries are shown at once.
const MOST_LINES := 300


## An entry made ready to show.
class Line:
	var text: String
	var topics := {}
	## The battle's report had been watched, so the entry gives its result.
	var seen: bool


var topic := Topic.ALL
var _buttons: Array[Button] = []
var _text := RichTextLabel.new()
var _sim: Simulation
var _lines := {}
# The newest entry when the filter was chosen.
var _newest: Simulation.LogEntry
var _names: RegEx
var _named := {}
var _fleet := Vector3i.ZERO
var _patterns := {}


func _init() -> void:
	for key: Topic in WORDS:
		_patterns[key] = RegEx.create_from_string("(?i)" + WORDS[key])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	var grid := GridContainer.new()
	grid.columns = 2
	row.add_child(grid)
	var group := ButtonGroup.new()
	for i in TOPIC_NAMES.size():
		var button := Button.new()
		button.theme_type_variation = "Tab"
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = i == topic
		button.custom_minimum_size.x = 104
		button.text = TOPIC_NAMES[i]
		button.tooltip_text = TOPIC_TIPS[i]
		button.pressed.connect(choose.bind(i))
		grid.add_child(button)
		_buttons.append(button)
	_text.bbcode_enabled = true
	_text.selection_enabled = true
	_text.meta_underlined = false
	_text.size_flags_horizontal = SIZE_EXPAND_FILL
	_text.meta_clicked.connect(_pick)
	row.add_child(_text)


func clear() -> void:
	_lines.clear()
	_newest = null
	_fleet = Vector3i.ZERO
	topic = Topic.ALL
	_buttons[topic].button_pressed = true


func choose(to: Topic) -> void:
	topic = to
	_buttons[to].button_pressed = true
	_newest = _sim.log_entries[0] if _sim and not _sim.log_entries.is_empty() else null
	show_log(_sim)
	_text.get_v_scroll_bar().value = 0


func show_log(sim: Simulation) -> void:
	_sim = sim
	if sim == null:
		return
	_learn_names()
	var shown := PackedStringArray()
	var hidden := 0
	var is_new := topic != Topic.ALL
	var kept := {}
	for entry in sim.log_entries:
		var line := _line(entry)
		kept[entry] = line
		is_new = is_new and entry != _newest
		if topic != Topic.ALL and not line.topics.has(topic):
			hidden += int(is_new and not line.topics.has(Topic.NEWS))
		elif shown.size() < MOST_LINES:
			shown.append(line.text)
	# Forget the entries the log has dropped.
	_lines = kept
	_buttons[Topic.ALL].text = "All · %d new" % hidden if hidden else "All"
	if shown.is_empty():
		shown.append("[color=#%s]Nothing about this yet.[/color]" % COLORS.cmd)
	# Whoever has scrolled down to read keeps their place as news comes in above.
	var bar := _text.get_v_scroll_bar()
	var below := bar.max_value - bar.value if bar.value > 0.0 else -1.0
	_text.text = "\n".join(shown)
	if below >= 0.0:
		bar.max_value = _text.get_content_height()
		bar.value = bar.max_value - below


# Finds the names of stars and ships, longest first so that a short one doesn't hide a longer.
# A ship that is gone is no longer a link.
func _learn_names() -> void:
	var fleet := Vector3i(_sim.ships.size(), _sim.ships.filter(func(s: Ship) -> bool: return s.gone).size(),
			_sim.stars.filter(func(s: StarSystem) -> bool: return s.settled_name != "").size())
	if fleet == _fleet:
		return
	_fleet = fleet
	_lines.clear()
	_named.clear()
	for star in _sim.stars:
		for its_name: String in [star.full_name(), star.name, star.short_name()]:
			_named[its_name] = "star:%d" % star.id
	for ship in _sim.ships:
		_named[ship.name] = "ship:%d" % ship.id
	var names := _named.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	_names = RegEx.create_from_string("(?<!\\w)(%s)(?!\\w)" % "|".join(names.map(func(n: String) -> String:
		return "\\Q%s\\E" % n)))


func _line(entry: Simulation.LogEntry) -> Line:
	var seen := entry.battle == null or entry.battle.seen
	var line: Line = _lines.get(entry)
	if line and line.seen == seen:
		return line
	line = Line.new()
	line.seen = seen
	var text := unspoiled(entry)
	var found := _names.search_all(text)
	line.topics = _topics(text, found)
	var body := ""
	var at := 0
	for name_found in found:
		body += _escape(text.substr(at, name_found.get_start() - at))
		at = name_found.get_end()
		var link: String = _named[name_found.get_string()]
		var called := _escape(name_found.get_string())
		body += called if _is_gone(link) else "[url=%s][u]%s[/u][/url]" % [link, called]
	body += _escape(text.substr(at))
	line.text = "[color=#8fc3ec]Day %d[/color]  [color=#%s]%s[/color]" % [
			roundi(entry.time), COLORS[entry.type if seen else "rep"], body]
	var target := _target(entry, text, found, line.topics)
	if target:
		line.text = "[url=%s]%s[/url]" % [target, line.text]
	return line


## What an entry says. A battle's result isn't given away before the player has had a chance to watch it.
static func unspoiled(entry: Simulation.LogEntry) -> String:
	return entry.text if entry.battle == null or entry.battle.seen else "BATTLE: a report has come in from %s." % entry.battle.star.full_name()


## Goes to what an entry is about, as clicking it does.
func open_entry(entry: Simulation.LogEntry) -> void:
	var text := unspoiled(entry)
	var found := _names.search_all(text)
	var target := _target(entry, text, found, _topics(text, found))
	if target:
		_pick(target)


static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


func _is_gone(link: String) -> bool:
	return link.begins_with("ship:") and _sim.ships[link.get_slice(":", 1).to_int()].gone


func _topics(text: String, found: Array[RegExMatch]) -> Dictionary:
	if text.begins_with("NEWS:"):
		return {Topic.NEWS: true}
	var topics := {}
	for key: Topic in _patterns:
		if _patterns[key].search(text):
			topics[key] = true
	if _sim.rivals:
		for rival in _sim.rivals.list:
			if text.contains(rival.name.trim_prefix("the ")):
				topics[Topic.RIVALS] = true
	# News that a ship only passes on isn't about the ship.
	if topics.is_empty() or found.any(func(m: RegExMatch) -> bool:
			return _named[m.get_string()].begins_with("ship:") and not text.left(m.get_start()).ends_with("sighted by ")):
		topics[Topic.FLEET] = true
	return topics


# Where clicking an entry goes, apart from the names in it, or "".
func _target(entry: Simulation.LogEntry, text: String, found: Array[RegExMatch], topics: Dictionary) -> String:
	if entry.battle:
		return "battle:%d" % entry.battle.get_instance_id()
	if text.begins_with("READINESS:"):
		return "readiness"
	if text.begins_with("INTEL:"):
		return "threats"
	if text.begins_with("Personnel:") or text.contains("Commander ") or text.begins_with("Captain "):
		return "officers"
	var links := found.map(func(m: RegExMatch) -> String: return _named[m.get_string()])
	for link: String in links:
		if link.begins_with("star:") and link != "star:0":
			return link
	for link: String in links:
		if link.begins_with("ship:") and not _is_gone(link):
			return link
	return "council" if topics.has(Topic.COUNCIL) else links[0] if links.has("star:0") and links.size() == 1 else ""


func _pick(link: Variant) -> void:
	var kind := str(link).get_slice(":", 0)
	var id := str(link).get_slice(":", 1).to_int()
	match kind:
		"star":
			picked.emit(_sim.stars[id])
		"ship":
			picked.emit(_sim.ships[id])
		"battle":
			picked.emit(instance_from_id(id))
		_:
			picked.emit(kind)
