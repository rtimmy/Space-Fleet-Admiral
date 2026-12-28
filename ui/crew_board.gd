class_name CrewBoard
extends VBoxContainer
## The officers ashore and this year's recruits, the ships they command and The Academy, side by
## side. Officers are dragged between them.

## An officer was dropped on a ship, a course or ashore.
signal dropped(officer: Officer, target: Variant)
signal promoted(officer: Officer)
signal opened(officer: Officer)

const HINT := "Drag an officer to a ship, a course or ashore. Officers away with their ships can't be moved."
const ROLES := {"frigate": "FRIGATES", "survey": "SURVEY SHIPS", "colony": "COLONY SHIPS"}
const SLOT_WIDTH := 200.0
const SIDE_WIDTH := 262.0
## Holding an officer this near the top or bottom of a list scrolls it, at this many pixels a second.
const EDGE := 36.0
const SCROLL_SPEED := 500.0

var _hint := BudgetScreen._label(HINT, "Note")
var _scrolls: Array[ScrollContainer] = []
var _ashore := VBoxContainer.new()
var _ships := VBoxContainer.new()
var _academy := VBoxContainer.new()
var _places := BudgetScreen._heading("THE ACADEMY")


func _init() -> void:
	add_theme_constant_override("separation", 6)
	_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_hint)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	add_child(columns)
	for pair: Array in [[_ashore, BudgetScreen._heading("ASHORE")], [_ships, BudgetScreen._heading("ASSIGNED")], [_academy, _places]]:
		var column := VBoxContainer.new()
		if pair[0] == _ships:
			column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			column.custom_minimum_size.x = SIDE_WIDTH
		column.add_child(pair[1])
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var list: VBoxContainer = pair[0]
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.size_flags_vertical = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 8)
		scroll.add_child(list)
		column.add_child(scroll)
		_scrolls.append(scroll)
		columns.add_child(column)


func _process(delta: float) -> void:
	if not is_visible_in_tree() or not get_viewport().gui_is_dragging():
		return
	for scroll in _scrolls:
		var at := scroll.get_local_mouse_position()
		if at.x < 0.0 or at.x > scroll.size.x:
			continue
		if at.y > -EDGE and at.y < EDGE:
			scroll.scroll_vertical -= ceili(SCROLL_SPEED * delta)
		elif at.y > scroll.size.y - EDGE and at.y < scroll.size.y + EDGE:
			scroll.scroll_vertical += ceili(SCROLL_SPEED * delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_show_hint(HINT, true)


func _show_hint(text: String, allowed: bool) -> void:
	_hint.text = text
	_hint.add_theme_color_override("font_color", ConsoleTheme.STALE if not allowed else ConsoleTheme.DIM if text == HINT else ConsoleTheme.FRIENDLY)


func show_crews(sim: Simulation) -> void:
	for list: VBoxContainer in [_ashore, _ships, _academy]:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
	_show_ashore(sim)
	_show_ships(sim)
	_show_academy(sim)


func _show_ashore(sim: Simulation) -> void:
	var roster := sim.roster
	var box := _box(sim, null, "Ashore")
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ashore.add_child(box)
	box.body.add_child(BudgetScreen._heading("WAITING AT SOL"))
	var waiting := PersonnelScreen.in_order(sim).filter(func(o: Officer) -> bool: return o.status == Officer.Status.IDLE)
	for officer: Officer in waiting:
		box.body.add_child(_chip(sim, officer, "%s%s" % ["Restless · " if officer.restless else "",
				"Came ashore today" if sim.now - officer.idle_since < 1.0 else "Waiting for " + Officer.span(sim.now - officer.idle_since)],
				ConsoleTheme.STALE if officer.restless else ConsoleTheme.DIM))
	if waiting.is_empty():
		box.body.add_child(BudgetScreen._label("Nobody", "Note"))
	var full := roster.serving().size() >= roster.capacity(sim)
	box.body.add_child(BudgetScreen._heading("RECRUITS · " + ("NO ROOM FOR MORE" if full else "YOU CAN TAKE %d" % roster.recruits_left)))
	for candidate in roster.candidates:
		var chip := _chip(sim, candidate, "")
		if chip.bar:
			chip.modulate.a = 0.5
		box.body.add_child(chip)
	if roster.candidates.is_empty():
		box.body.add_child(BudgetScreen._label("None left this year", "Note"))


func _show_ships(sim: Simulation) -> void:
	for role: String in ROLES:
		var its_ships := sim.ships.filter(func(s: Ship) -> bool: return s.role == role and Roster.needs_captain(s))
		var vacant := its_ships.filter(func(s: Ship) -> bool: return s.captain < 0).size()
		_ships.add_child(BudgetScreen._heading("%s · %d%s" % [ROLES[role], its_ships.size(), ", %d VACANT" % vacant if vacant else ""]))
		if its_ships.is_empty():
			_ships.add_child(BudgetScreen._label("None", "Note"))
			continue
		# Those that can change hands lead, vacant ones first.
		var key := func(ship: Ship) -> Array:
			return [0 if Roster.can_crew(sim, ship) else 1, 0 if ship.captain < 0 else 1, ship.id]
		its_ships.sort_custom(func(a: Ship, b: Ship) -> bool: return key.call(a) < key.call(b))
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", 8)
		row.add_theme_constant_override("v_separation", 8)
		_ships.add_child(row)
		for ship: Ship in its_ships:
			row.add_child(_slot(sim, ship))


func _slot(sim: Simulation, ship: Ship) -> DropBox:
	var box := _box(sim, ship, "Ship%d" % ship.id)
	box.custom_minimum_size.x = SLOT_WIDTH
	var title := BudgetScreen._label(ship.name, "ShipName")
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	box.body.add_child(title)
	var doing := BudgetScreen._label(ShipCard.brief(sim, ship), "Note")
	doing.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	doing.tooltip_text = doing.text
	doing.mouse_filter = Control.MOUSE_FILTER_PASS
	box.body.add_child(doing)
	box.line = doing
	var captain := sim.roster.captain_of(ship)
	var open := Roster.can_crew(sim, ship)
	if captain:
		var over := captain.is_overdue(sim.now)
		# Names need the width, so the rank goes below.
		var notes: Array[String] = [Officer.RANK_SHORT[captain.rank]]
		if over:
			notes.append("Tour over")
		if not open:
			notes.append("DEPLOYED")
		var chip := _chip(sim, captain, " · ".join(notes), ConsoleTheme.STALE if over else ConsoleTheme.DIM, false)
		if not open:
			chip.modulate.a = 0.5
		box.body.add_child(chip)
	else:
		var empty := BudgetScreen._label("VACANT" if open else "VACANT · AWAY", "Value")
		empty.add_theme_color_override("font_color", ConsoleTheme.HOSTILE)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty.custom_minimum_size.y = OfficerChip.FACE + 12
		box.body.add_child(empty)
	return box


func _show_academy(sim: Simulation) -> void:
	_places.text = "THE ACADEMY · %d OF %d PLACES TAKEN" % [sim.roster.students(), sim.roster.course_places_now(sim)]
	for skill: Officer.Skill in Officer.Skill.values():
		var box := _box(sim, skill, "Course%d" % skill)
		box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.custom_minimum_size.y = 74
		_academy.add_child(box)
		box.line = BudgetScreen._heading(Officer.SKILL_NAMES[skill].to_upper())
		box.body.add_child(box.line)
		if skill not in PostingMoves.COURSES:
			box.body.add_child(BudgetScreen._label("Not open yet", "Note"))
			box.self_modulate.a = 0.5
			box.body.modulate.a = 0.6
			continue
		for officer in PersonnelScreen.in_order(sim):
			if officer.status == Officer.Status.TRAINING and officer.studying == skill:
				box.body.add_child(_chip(sim, officer, "Back Day %d, in %d days" % [officer.back_from_course, ceili(officer.back_from_course - sim.now)]))


func _box(sim: Simulation, target: Variant, its_name: String) -> DropBox:
	var box := DropBox.new(sim, target)
	box.name = its_name
	box.dropped.connect(func(officer: Officer) -> void: dropped.emit(officer, target))
	box.hinted.connect(_show_hint)
	return box


func _chip(sim: Simulation, officer: Officer, note: String, note_color := ConsoleTheme.DIM, with_rank := true) -> OfficerChip:
	var chip := OfficerChip.new(sim, officer, note, note_color, with_rank)
	chip.promote_pressed.connect(promoted.emit.bind(officer))
	chip.opened.connect(opened.emit.bind(officer))
	return chip
