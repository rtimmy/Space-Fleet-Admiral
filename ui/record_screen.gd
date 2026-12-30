class_name RecordScreen
extends ColorRect
## The service record of one ship or one officer: a summary, the ship's commanding officers or the
## officer's commands and courses, and what they have done, newest first. A ship's also shows its
## flag with its streamers. Names lead from one record to another. The fleet memorial, which lists
## the ships that were lost, is a page here too.

signal closed

const COLUMNS := 4
const MEMORIAL_COLUMNS: Array[String] = ["SHIP", "IN SERVICE", "LOST", "LAST COMMANDING OFFICER", "STREAMERS"]

var _title := BudgetScreen._label("", "Title")
var _summary := BudgetScreen._label("", "Value")
var _began := BudgetScreen._label("", "Note")
var _flag := VBoxContainer.new()
var _emblem := Emblem.new(72)
var _ribbons := HFlowContainer.new()
var _story := BudgetScreen._label("", "Value")
var _goals := BudgetScreen._label("", "Note")
var _medals_heading := BudgetScreen._heading("DECORATIONS")
var _medals := GridContainer.new()
var _posts_heading := BudgetScreen._heading("")
var _posts := GridContainer.new()
var _deeds_heading := BudgetScreen._heading("SERVICE")
var _deeds := GridContainer.new()
var _memorial := GridContainer.new()
var _none := BudgetScreen._label("Nothing yet.", "Note")
var _scroll := ScrollContainer.new()
var _back := Button.new()
var _close := Button.new()
var _sim: Simulation
# The ships and officers whose records were opened, the one shown last. The game itself stands for
# the memorial.
var _trail: Array[Object] = []


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	frame.add_child(rows)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	rows.add_child(top)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_back.text = "Back"
	_back.pressed.connect(_go_back)
	top.add_child(_back)
	_close.name = "Close"
	_close.text = "Close"
	_close.pressed.connect(close)
	top.add_child(_close)
	for label: Label in [_summary, _began]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rows.add_child(label)
	_scroll.custom_minimum_size = Vector2(860, 480)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rows.add_child(_scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	_scroll.add_child(body)
	_medals.columns = 4
	_posts.columns = 3
	_deeds.columns = COLUMNS
	_memorial.columns = MEMORIAL_COLUMNS.size()
	_flag.add_theme_constant_override("separation", 6)
	_flag.add_child(BudgetScreen._heading("THE SHIP'S FLAG"))
	var colors := HBoxContainer.new()
	colors.add_theme_constant_override("separation", 14)
	_ribbons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colors.add_child(_emblem)
	colors.add_child(_ribbons)
	_flag.add_child(colors)
	for label: Label in [_story, _goals]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_flag.add_child(label)
	for grid: GridContainer in [_medals, _posts, _deeds, _memorial]:
		grid.add_theme_constant_override("h_separation", 22)
		grid.add_theme_constant_override("v_separation", 6)
	for part: Control in [_flag, _medals_heading, _medals, _posts_heading, _posts, _deeds_heading, _deeds, _none, _memorial]:
		body.add_child(part)


## Shows the record of a Ship or an Officer, or the memorial if given the game.
func open(sim: Simulation, whose: Object) -> void:
	_sim = sim
	_trail.assign([whose])
	_show()
	visible = true
	_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func _follow(whose: Object) -> void:
	_trail.append(whose)
	_show()


func _go_back() -> void:
	_trail.pop_back()
	_show()


func _show() -> void:
	_back.visible = _trail.size() > 1
	for grid: Container in [_medals, _posts, _deeds, _memorial, _ribbons]:
		for child in grid.get_children():
			grid.remove_child(child)
			child.queue_free()
	var began := _sim.records.began
	_began.text = "Anything before Day %d is not on record." % roundi(began)
	_began.visible = began > 0.0
	_scroll.scroll_vertical = 0
	var remembering: bool = _trail.back() == _sim
	_memorial.visible = remembering
	_deeds_heading.visible = not remembering
	_medals_heading.visible = false
	if remembering:
		_flag.visible = false
		_posts_heading.visible = false
		_none.visible = false
		_show_memorial()
		return
	var ship := _trail.back() as Ship
	_flag.visible = ship != null
	var entries: Array[ServiceRecords.Entry] = []
	if ship:
		entries = ServiceRecords.told(_sim, _sim.records.of_ship(_sim, ship))
		_show_ship(ship, entries)
	else:
		var officer := _trail.back() as Officer
		entries = ServiceRecords.told(_sim, _sim.records.of_officer(_sim, officer))
		_show_officer(officer, entries)
	for deed in deeds(entries):
		_add_text(_deeds, deed.when, ConsoleTheme.DIM)
		if ship:
			_add_name(_deeds, _sim.roster.officers[deed.entry.officer] if deed.entry.officer >= 0 else null)
		else:
			_add_name(_deeds, _sim.ships[deed.entry.ship])
		_add_text(_deeds, deed.what, ConsoleTheme.INK if deed.entry.success else ConsoleTheme.STALE)
		_add_text(_deeds, _sim.stars[deed.entry.star].short_name(), ConsoleTheme.DIM)
	_none.visible = _deeds.get_child_count() == 0


func _show_ship(ship: Ship, entries: Array[ServiceRecords.Entry]) -> void:
	_title.text = "%s · %s" % [ship.name.to_upper(), "colony ship" if ship.role == "colony" else ship.role]
	var line := "In service since Day %d" % roundi(ship.ready_day) if ship.ordered_day >= 0.0 else "In service since before Day 1"
	if ship.gone:
		line += ", until Day %d" % roundi(entries.back().day if not entries.is_empty() else ship.gone_day)
	line += " · reputation: " + Awards.SHIP_REPUTATIONS[Awards.ship_reputation(_sim, ship)].to_lower()
	_summary.text = "%s\n%s" % [line, totals(entries)]
	_show_flag(ship)
	_medals_heading.visible = not ship.citations.is_empty()
	for i in range(ship.citations.size() - 1, -1, -1):
		_add_medal(MedalBar.UNIT, Awards.CITATION, ship.citations[i].day, ship.citations[i].text)
	var commands := ServiceRecords.commands_of(_sim, ship)
	_posts_heading.text = "COMMANDING OFFICERS"
	_posts_heading.visible = not commands.is_empty()
	commands.reverse()
	for command: Array in commands:
		_add_name(_posts, command[0])
		_add_posting(command[0], command[1])


func _show_flag(ship: Ship) -> void:
	_emblem.show_government(_sim.government.regime())
	var group := ButtonGroup.new()
	group.allow_unpress = true
	var goals: Array[String] = []
	var flown := 0
	for streamer in Streamers.progress(_sim, ship):
		if not streamer.earned.is_empty():
			var ribbon := Ribbon.new(streamer)
			ribbon.button_group = group
			ribbon.toggled.connect(func(on: bool) -> void: _story.text = story(_sim, streamer) if on else _hint(1))
			_ribbons.add_child(ribbon)
			flown += 1
		if streamer.next() > 0 and not ship.gone:
			goals.append("%s %s (%d of %d)" % [Streamers.GRADE_NAMES[streamer.grade + 1].to_lower(), streamer.name,
					streamer.done, streamer.next()])
	_story.text = _hint(flown)
	_goals.text = "Working toward: %s." % ", ".join(goals)
	_goals.visible = not goals.is_empty()


static func _hint(flown: int) -> String:
	return "Click a streamer to see how it was earned." if flown else "No streamers yet."


## How a streamer was earned, a line for each grade.
static func story(sim: Simulation, streamer: Streamers.Streamer) -> String:
	var lines: Array[String] = [streamer.title()]
	if streamer.kind != Streamers.Kind.CAMPAIGN:
		lines[0] += ": %s" % Streamers.tally(streamer.kind, streamer.done)
	for i in streamer.earned.size():
		var entry := streamer.earned[i]
		var under := "under " + sim.roster.officers[entry.officer].titled_name() if entry.officer >= 0 else "with no officer in command"
		var at := sim.stars[entry.star].short_name()
		if streamer.kind == Streamers.Kind.CAMPAIGN:
			lines.append("First took part at %s on Day %d, %s" % [at, roundi(entry.day), under])
		else:
			lines.append("%s for %s: %s, Day %d, %s" % [Streamers.GRADE_NAMES[i + 1],
					Streamers.tally(streamer.kind, Streamers.MILESTONES[streamer.kind][i]), at, roundi(entry.day), under])
	return "\n".join(lines)


func _show_memorial() -> void:
	var gone := _sim.records.lost(_sim)
	_title.text = "FLEET MEMORIAL"
	_summary.text = "%d ship%s lost in service. Their records and streamers are kept." % [gone.size(), "" if gone.size() == 1 else "s"]
	for column in MEMORIAL_COLUMNS:
		_memorial.add_child(BudgetScreen._heading(column))
	for ship in gone:
		var ends := _sim.records.of_ship(_sim, ship).filter(func(e: ServiceRecords.Entry) -> bool: return e.kind == ServiceRecords.Kind.LOST)
		var end: ServiceRecords.Entry = ends.back() if not ends.is_empty() else null
		_add_name(_memorial, ship)
		var last := end.day if end else ship.gone_day
		_add_text(_memorial, "%s to %d" % ["Day %d" % roundi(ship.ready_day) if ship.ordered_day >= 0.0 else "Before Day 1", roundi(last)],
				ConsoleTheme.INK)
		_add_text(_memorial, "%s, %s" % [end.detail, _sim.stars[end.star].short_name()] if end else "not on record", ConsoleTheme.STALE)
		_add_name(_memorial, _sim.roster.officers[end.officer] if end and end.officer >= 0 else null)
		var flown := Streamers.of_ship(_sim, ship).size()
		_add_text(_memorial, (str(flown) if flown else "–") + (", cited" if not ship.citations.is_empty() else ""), ConsoleTheme.INK)


func _show_officer(officer: Officer, entries: Array[ServiceRecords.Entry]) -> void:
	_title.text = officer.titled_name().to_upper()
	var line := "Joined on Day %d" % roundi(officer.joined) if officer.joined > 0.0 else "In the fleet since before Day 1"
	if officer.killed:
		line += " · killed in action"
	elif officer.status == Officer.Status.GONE:
		line += " · has left the fleet"
	if not officer.awards.is_empty():
		line += " · reputation: " + Awards.reputation_name(officer).to_lower()
	_summary.text = "%s\n%s" % [line, totals(entries)]
	_medals_heading.visible = not officer.awards.is_empty()
	for i in range(officer.awards.size() - 1, -1, -1):
		var award := officer.awards[i]
		_add_medal(award.medal, Awards.NAMES[award.medal], award.day, award.citation)
	var postings := officer.postings(_sim.now)
	_posts_heading.text = "COMMANDS AND COURSES"
	_posts_heading.visible = not postings.is_empty()
	postings.reverse()
	for posting in postings:
		if posting.ship >= 0:
			_add_name(_posts, _sim.ships[posting.ship])
		else:
			_add_text(_posts, "Course in " + Officer.SKILL_NAMES[posting.studied].to_lower(), ConsoleTheme.INK)
		_add_posting(officer, posting)


func _add_medal(ribbon: int, its_name: String, day: float, text: String) -> void:
	var bar := MedalBar.new()
	bar.show_medal(ribbon)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_medals.add_child(bar)
	_add_text(_medals, its_name, ConsoleTheme.INK)
	_add_text(_medals, "Day %d" % roundi(day), ConsoleTheme.DIM)
	var citation := BudgetScreen._label(text, "Note")
	citation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	citation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_medals.add_child(citation)


func _add_posting(officer: Officer, posting: Officer.Posting) -> void:
	var from := "Day %d" % roundi(posting.from) if posting.from >= 0.0 else "Before Day 1"
	var current := officer.status == posting.status and (posting.from == officer.took_command
			if posting.status == Officer.Status.COMMAND else posting.to == officer.back_from_course)
	if current and posting.status == Officer.Status.COMMAND:
		_add_text(_posts, from + " to now", ConsoleTheme.INK)
	else:
		_add_text(_posts, "%s to Day %d" % [from, roundi(posting.to)], ConsoleTheme.DIM)
	_add_text(_posts, Officer.span(posting.to - posting.from), ConsoleTheme.DIM)


# ---------- What the entries say ----------

## For example "5 battles, 4 won · 3 surveys".
static func totals(entries: Array[ServiceRecords.Entry]) -> String:
	var parts: Array[String] = []
	var fought := ServiceRecords.count(entries, ServiceRecords.Kind.BATTLE)
	if fought:
		parts.append("%d battle%s, %d won" % [fought, "" if fought == 1 else "s",
				ServiceRecords.count(entries, ServiceRecords.Kind.BATTLE, true)])
	for kind: Array in [[ServiceRecords.Kind.SURVEY, "system%s surveyed", true], [ServiceRecords.Kind.LANDING, "landing%s", true],
			[ServiceRecords.Kind.CONVOY, "convoy%s brought in", true], [ServiceRecords.Kind.MISSION, "envoy mission%s", false],
			[ServiceRecords.Kind.LOST, "ship%s lost", false]]:
		var number := ServiceRecords.count(entries, kind[0], kind[2])
		if number:
			parts.append(("%d " + kind[1]) % [number, "" if number == 1 else "s"])
	return " · ".join(parts) if not parts.is_empty() else "No battles, surveys, landings or convoys yet"


## What to list, newest first: {when, what, entry}. Convoys to one place in a row share a line.
static func deeds(entries: Array[ServiceRecords.Entry]) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var runs := {}
	for entry in entries:
		# A campaign is on the flag, and what the ship did in it has an entry of its own.
		if entry.kind == ServiceRecords.Kind.CAMPAIGN:
			continue
		if entry.kind == ServiceRecords.Kind.CONVOY:
			var key := [entry.star, entry.ship, entry.officer]
			if runs.has(key):
				var run: Dictionary = runs[key]
				run.trips += 1
				run.last = entry.day
				run.when = "Day %d to %d" % [roundi(run.entry.day), roundi(entry.day)]
				run.what = "%d convoys brought in" % run.trips
				continue
			runs[key] = {"when": "Day %d" % roundi(entry.day), "what": "Convoy brought in, with %s" % entry.detail,
					"entry": entry, "trips": 1, "last": entry.day}
			found.append(runs[key])
		else:
			found.append({"when": "Day %d" % roundi(entry.day), "what": describe(entry), "entry": entry, "last": entry.day})
	for i in found.size():
		found[i].place = i
	found.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.last > b.last if a.last != b.last else a.place > b.place)
	return found


static func describe(entry: ServiceRecords.Entry) -> String:
	match entry.kind:
		ServiceRecords.Kind.BATTLE:
			return "%s against %s%s" % ["Won" if entry.success else "Beaten", entry.detail,
					", at one of our colonies" if entry.at_colony else ""]
		ServiceRecords.Kind.SURVEY:
			return "System surveyed" if entry.success else "Survey failed, ship damaged"
		ServiceRecords.Kind.LANDING:
			return "Troops landed and held" if entry.success else "Troops thrown back"
		ServiceRecords.Kind.MISSION:
			return "Brought back a treaty with %s" % entry.detail if entry.success else "Carried an envoy to %s, without a treaty" % entry.detail
		ServiceRecords.Kind.LOST:
			return "Lost " + entry.detail
		ServiceRecords.Kind.SETTLED:
			return "Founded an outpost" + ("" if entry.success else ", in a hard landing")
	return ""


# ---------- Cells ----------

func _add_text(grid: GridContainer, text: String, ink: Color) -> void:
	var label := BudgetScreen._label(text, "Value")
	label.add_theme_color_override("font_color", ink)
	grid.add_child(label)


# A name that opens its own record, or nobody.
func _add_name(grid: GridContainer, whose: Object) -> void:
	if whose == null:
		_add_text(grid, "–", ConsoleTheme.DIM)
		return
	var link := LinkButton.new()
	link.underline = LinkButton.UNDERLINE_MODE_ON_HOVER
	link.theme_type_variation = "NameEntry"
	link.text = whose.titled_name() if whose is Officer else whose.name
	link.tooltip_text = "Opens the service record"
	link.pressed.connect(_follow.bind(whose))
	grid.add_child(link)
