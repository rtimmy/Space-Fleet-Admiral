class_name GroupPicker
extends PanelContainer
## Puts a new group together: first the lead ship, then those that sail with it. Every frigate
## is listed, and those that can't join now say why.

signal confirmed(lead: Ship, others: Array[Ship])
signal cancelled

var lead: Ship
var others: Array[Ship] = []

var _step := Label.new()
var _lead_row := GroupRow.new()
var _free := VBoxContainer.new()
var _outlook := Label.new()
var _create := Button.new()
var _cancel := Button.new()
var _blocked_title := Label.new()
var _blocked := VBoxContainer.new()
var _only := Label.new()
var _free_rows := {}
var _blocked_rows := {}
var _sim: Simulation


func _init() -> void:
	theme_type_variation = "CardSelected"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	var title := Label.new()
	title.theme_type_variation = "Heading"
	title.text = "NEW GROUP"
	_step.theme_type_variation = "Value"
	_outlook.theme_type_variation = "Note"
	_blocked_title.theme_type_variation = "Heading"
	_blocked_title.text = "CAN'T JOIN NOW"
	_only.theme_type_variation = "Note"
	_only.text = "A ship must be at Sol with no orders on the way. Only frigates sail in groups; cargo transports are given an escort instead."
	for label: Label in [_step, _outlook, _only]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lead_row.add_button("Change", func() -> void:
		choose_lead(null))
	_create.theme_type_variation = "Primary"
	_create.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_create.pressed.connect(func() -> void: confirmed.emit(lead, others))
	_cancel.text = "Cancel"
	_cancel.pressed.connect(cancelled.emit)
	for row: Control in [title, _step, _lead_row, _free, _outlook, _create, _cancel, _blocked_title, _blocked, _only]:
		rows.add_child(row)
	add_child(rows)


func clear() -> void:
	lead = null
	others.clear()
	for rows: Dictionary in [_free_rows, _blocked_rows]:
		for row: GroupRow in rows.values():
			row.get_parent().remove_child(row)
			row.queue_free()
		rows.clear()


func choose_lead(ship: Ship) -> void:
	lead = ship
	others.erase(ship)
	show_choices(_sim)


func toggle(ship: Ship) -> void:
	if ship in others:
		others.erase(ship)
	elif others.size() < Combat.SQUADRON_MAX - 1:
		others.append(ship)
	show_choices(_sim)


func show_choices(sim: Simulation) -> void:
	_sim = sim
	var free: Array[Ship] = []
	var blocked: Array[Ship] = []
	for ship in sim.ships:
		if ship.role == "frigate" and not ship.gone:
			if why_not(sim, ship) == "":
				free.append(ship)
			else:
				blocked.append(ship)
	# Time may have passed since they were chosen.
	if lead and lead not in free:
		lead = null
	others.assign(others.filter(func(s: Ship) -> bool: return s in free))
	free.sort_custom(func(a: Ship, b: Ship) -> bool: return [-_rank(sim, a), a.id] < [-_rank(sim, b), b.id])

	if free.size() < 2:
		_step.text = "It takes two frigates free at Sol, and there %s." % ("is only one" if free.size() == 1 else "are none")
	elif lead == null:
		_step.text = "1. Pick the lead ship. Its commanding officer leads: a Captain or above earns a bonus with %d or more ships." % Combat.SQUADRON_SIZE
	else:
		_step.text = "2. Add the ships that sail with it."
	_lead_row.visible = lead != null
	if lead:
		_lead_row.show_row(lead, "Lead ship · " + GroupRow.commander(sim, lead))
	for ship in free:
		if not _free_rows.has(ship):
			var row := GroupRow.new()
			row.add_button("Lead", choose_lead.bind(ship))
			row.add_button("Add", toggle.bind(ship))
			row.button("Add").toggle_mode = true
			row.picked.connect(func() -> void:
				if lead == null and not row.button("Lead").disabled:
					choose_lead(ship)
				elif lead != null and not row.button("Add").disabled:
					toggle(ship))
			_free_rows[ship] = row
			_free.add_child(row)
	_drop(_free_rows, free)
	var full := others.size() >= Combat.SQUADRON_MAX - 1
	for i in free.size():
		var ship := free[i]
		var row: GroupRow = _free_rows[ship]
		var added := ship in others
		_free.move_child(row, i)
		row.visible = ship != lead
		row.show_row(ship, GroupRow.at_sol(sim, ship))
		row._name.tooltip_text = ""
		row.show_button("Lead", lead == null, "", free.size() > 1)
		row.show_button("Add", lead != null, "A squadron holds %d. Add more once it is formed." % Combat.SQUADRON_MAX
				if full and not added else "", added or not full)
		row.button("Add").text = "Added" if added else "Add"
		row.button("Add").set_pressed_no_signal(added)
	_outlook.visible = lead != null and not others.is_empty()
	_create.visible = free.size() > 1
	_create.disabled = lead == null or others.is_empty()
	_create.text = "Create group"
	if _outlook.visible:
		var count := others.size() + 1
		var bonus := GroupCard.bonus(sim, lead, count, count)
		_outlook.text = bonus[0]
		_outlook.add_theme_color_override("font_color", ConsoleTheme.FRIENDLY if bonus[1] else ConsoleTheme.STALE)
		_create.text = "Create %s's %s (%d ships)" % [lead.name,
				Combat.LEVEL_NAMES[Combat.Level.SQUADRON if count >= Combat.SQUADRON_SIZE else Combat.Level.SECTION], count]

	for ship in blocked:
		if not _blocked_rows.has(ship):
			_blocked_rows[ship] = GroupRow.new()
			_blocked.add_child(_blocked_rows[ship])
	_drop(_blocked_rows, blocked)
	for ship in blocked:
		_blocked_rows[ship].show_row(ship, "%s · %s" % [GroupRow.commander(sim, ship), why_not(sim, ship)])
		_blocked_rows[ship]._name.tooltip_text = ""
	_blocked_title.visible = not blocked.is_empty()


static func _drop(rows: Dictionary, kept: Array[Ship]) -> void:
	for ship: Ship in rows.keys():
		if ship not in kept:
			rows[ship].get_parent().remove_child(rows[ship])
			rows[ship].queue_free()
			rows.erase(ship)


static func _rank(sim: Simulation, ship: Ship) -> int:
	var captain := sim.roster.captain_of(ship)
	return captain.rank if captain else -1


## Why a frigate can't be put in a new group now, or "" if it can.
static func why_not(sim: Simulation, ship: Ship) -> String:
	if ship.laid_up:
		return "Laid up: return it to service first"
	var members := Combat.known_squadron(sim, ship)
	if ship.ordered_leader >= 0:
		return "Already sails with " + members[0].name
	if members.size() > 1:
		return "Already leads " + Combat.formation(sim, ship, true).whole().name()
	return not_ready(sim, ship)


## Why a frigate can't be reorganized now, or "" if it can.
static func not_ready(sim: Simulation, ship: Ship) -> String:
	if sim.economy.can_lay_up(sim, ship):
		return ""
	if Roster.is_at_sol(sim, ship) and ship.unconfirmed_orders() > 0:
		return "Has just been sent orders"
	return ShipCard.brief(sim, ship)
