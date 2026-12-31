class_name PersonnelScreen
extends ColorRect
## The personnel screen: a board where officers are dragged between the bench, ships and The
## Academy. Below it are every officer, what they are doing and what they need for promotion, and
## timelines of who commands what and who is on a course until when.

signal closed
## An officer's name was clicked.
signal officer_picked(officer: Officer)
## An officer was dropped on a Ship, an Officer.Skill to study or null for ashore.
signal moved(officer: Officer, target: Variant)
signal promoted(officer: Officer)

## The room kept around the screen, and the height of the tabs below the board.
const MARGIN := 14
const PAGE_HEIGHT := 190
## The window this is laid out for, about a maximized one at 1080p. In a larger one everything grows
## to match.
const LAID_OUT_FOR := Vector2(1920, 1000)
## Larger text may leave it no less than this.
const LEAST_ROOM := Vector2(1280, 800)

const COLUMNS: Array[String] = ["OFFICER", "STATUS", "TIME IN POST", "TRAINING", "COURSES", "FOR PROMOTION"]

var _title := BudgetScreen._label("PERSONNEL", "Title")
var _summary := BudgetScreen._label("", "Value")
var _board := CrewBoard.new()
var _tabs := TabBar.new()
var _pages: Array[Control] = []
var _table := GridContainer.new()
var _officers := PersonnelTimeline.new(PersonnelTimeline.Mode.OFFICERS)
var _ships := PersonnelTimeline.new(PersonnelTimeline.Mode.SHIPS)
var _legend := HFlowContainer.new()
var _close := Button.new()


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	add_child(frame)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	frame.add_child(rows)
	var top := HBoxContainer.new()
	rows.add_child(top)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_close.name = "Close"
	_close.text = "Close"
	_close.pressed.connect(close)
	top.add_child(_close)
	rows.add_child(_summary)
	_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board.dropped.connect(moved.emit)
	_board.promoted.connect(promoted.emit)
	_board.opened.connect(officer_picked.emit)
	rows.add_child(_board)
	for its_name: String in ["Officers", "Officer timeline", "Ship timeline"]:
		_tabs.add_tab(its_name)
	_tabs.tab_changed.connect(_show_tab)
	rows.add_child(_tabs)
	_table.columns = COLUMNS.size()
	_table.add_theme_constant_override("h_separation", 22)
	_table.add_theme_constant_override("v_separation", 10)
	for page: Control in [_table, _officers, _ships]:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size.y = PAGE_HEIGHT
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(page)
		rows.add_child(scroll)
		_pages.append(scroll)
	_legend.add_theme_constant_override("h_separation", 16)
	for role: String in Officer.ROLE_SKILLS:
		_legend.add_child(BudgetScreen._swatch(MoneyBar.COLORS[role], "Commands a %s" % ("frigate" if role == "frigate" else role + " ship")))
	_legend.add_child(BudgetScreen._swatch(PersonnelTimeline.COURSE_COLOR, "On a course"))
	_legend.add_child(BudgetScreen._swatch(ConsoleTheme.DIM, "Waiting at Sol", true))
	_legend.add_child(BudgetScreen._swatch(ConsoleTheme.STALE, "End of a %d-year tour" % Roster.TOUR_YEARS))
	rows.add_child(_legend)
	_show_tab(0)


## How much larger to show everything in a window this size.
static func zoom_for(window: Vector2) -> float:
	return maxf(1.0, minf(window.x / LAID_OUT_FOR.x, window.y / LAID_OUT_FOR.y))


func open(sim: Simulation) -> void:
	show_personnel(sim)
	visible = true
	_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func _show_tab(tab: int) -> void:
	for i in _pages.size():
		_pages[i].visible = i == tab
	# It keeps its place, so that the report stays the same size.
	_legend.modulate.a = 1.0 if tab > 0 else 0.0


## Officers waiting come first, then those on courses, then those in command. In each group the
## one who has waited longest, is back soonest or has commanded longest leads.
static func in_order(sim: Simulation) -> Array[Officer]:
	var all := sim.roster.serving()
	var key := func(officer: Officer) -> Array:
		match officer.status:
			Officer.Status.IDLE:
				return [0, officer.idle_since, officer.id]
			Officer.Status.TRAINING:
				return [1, officer.back_from_course, officer.id]
		return [2, officer.took_command, officer.id]
	all.sort_custom(func(a: Officer, b: Officer) -> bool: return key.call(a) < key.call(b))
	return all


func show_personnel(sim: Simulation) -> void:
	var roster := sim.roster
	var all := in_order(sim)
	var count := func(status: Officer.Status) -> int:
		return all.filter(func(o: Officer) -> bool: return o.status == status).size()
	var studying: int = count.call(Officer.Status.TRAINING)
	_summary.text = "%d officers, room for %d · %d in command · %d on a course, places for %d · %d waiting at Sol" % [
			all.size(), roster.capacity(sim), count.call(Officer.Status.COMMAND), studying,
			Roster.course_places(roster._personnel_share(sim)), count.call(Officer.Status.IDLE)]
	for child in _table.get_children():
		_table.remove_child(child)
		child.queue_free()
	for column in COLUMNS:
		_table.add_child(BudgetScreen._heading(column))
	for officer in all:
		_add_officer(sim, officer)
	_board.show_crews(sim)
	_officers.show_roster(sim)
	_ships.show_roster(sim)


func _add_officer(sim: Simulation, officer: Officer) -> void:
	var who := LinkButton.new()
	who.underline = LinkButton.UNDERLINE_MODE_ON_HOVER
	who.theme_type_variation = "NameEntry"
	who.text = officer.titled_name()
	who.tooltip_text = "Opens their card in the Officers list"
	who.pressed.connect(officer_picked.emit.bind(officer))
	_table.add_child(who)
	var status := "Waiting at Sol"
	var since := officer.idle_since
	var ink := ConsoleTheme.STALE if officer.restless else ConsoleTheme.INK
	var training := 0
	var better := ""
	match officer.status:
		Officer.Status.TRAINING:
			status = "Course in %s, back Day %d" % [Officer.SKILL_NAMES[officer.studying].to_lower(), officer.back_from_course]
			since = officer.back_from_course - Roster.COURSE_DAYS
			ink = PersonnelTimeline.COURSE_COLOR.lightened(0.3)
		Officer.Status.COMMAND:
			status = "Commands %s" % sim.ships[officer.ship].name
			since = officer.took_command
			training = Readiness.rate(sim, sim.ships[officer.ship], true).areas[Readiness.Area.TRAINING]
			if training > 1:
				better = " · T%d in %d days" % [training - 1, officer.learning_left(sim.ships[officer.ship].role)]
	if officer.restless:
		status += ", restless"
	_cell(status, ink)
	var days := sim.now - since
	var over := officer.is_overdue(sim.now)
	var time := _cell(Officer.span(days), ConsoleTheme.STALE if over else ConsoleTheme.INK)
	if over:
		time.tooltip_text = "Past the end of a %d-year tour: they worry about promotion, and think less of you every %d days" % [
				Roster.TOUR_YEARS, Roster.OVERDUE_DAYS]
		time.mouse_filter = Control.MOUSE_FILTER_STOP
	var level := _cell("T%d%s" % [training, better] if training else "–", ReadinessScreen.RATING_COLORS[training] if training else ConsoleTheme.DIM)
	level.tooltip_text = "Set by the commanding officer's main skill for the ship. Commanding officers learn in command, beginners fastest; a course is faster still."
	level.mouse_filter = Control.MOUSE_FILTER_STOP
	var courses := _cell("%d of %d" % [officer.courses, Officer.MAX_COURSES], ConsoleTheme.INK)
	courses.tooltip_text = "Courses at their present rank"
	courses.mouse_filter = Control.MOUSE_FILTER_STOP
	var bar := sim.roster.promotion_bar(sim, officer)
	_cell(bar if bar else "Ready for promotion", ConsoleTheme.DIM if bar else ConsoleTheme.SURVEYED)


func _cell(text: String, ink: Color) -> Label:
	var label := BudgetScreen._label(text, "Value")
	label.add_theme_color_override("font_color", ink)
	_table.add_child(label)
	return label
