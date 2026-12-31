class_name GroupCard
extends RosterCard
## Frigates that sail together, as last reported: who leads, who is with them and what they gain
## by it, with the ways to change the group and to order it as one.

## A ship of the group was clicked.
signal ship_picked(ship: Ship)
## Show the lead ship's own card, which has the rest of its orders.
signal orders_requested(ship: Ship)
## Something was ordered or reorganized.
signal changed

var _sim: Simulation
var _head: Ship
var _star := -1
var _members := VBoxContainer.new()
var _member_rows := {}
var _titles := {}
var _bonus := VBoxContainer.new()
var _send := Button.new()
var _home := Button.new()
var _more := Button.new()
var _add := Button.new()
var _disband := Button.new()
var _add_box := VBoxContainer.new()
var _where := OptionButton.new()
var _joiners := VBoxContainer.new()
var _joiner_rows := {}
var _nobody := Label.new()
# The squadrons a ship can be added to, as (group, squadron); a squadron of -1 is a new one.
var _places: Array[Vector2i] = []
var _place_names := ""
var _adding := false
var _asks_disband := false


func _init() -> void:
	super()
	_rows.add_theme_constant_override("separation", 4)
	_members.add_theme_constant_override("separation", 4)
	_bonus.add_theme_constant_override("separation", 2)
	_nobody.theme_type_variation = "Note"
	_nobody.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_where.fit_to_longest_item = false
	_where.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_where.tooltip_text = "Which squadron the ship joins"
	_send.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_send.pressed.connect(func() -> void:
		_sim.order_ship(_head, _star)
		changed.emit())
	_home.text = "Call home"
	_home.tooltip_text = "Order the whole group back to Sol"
	_home.pressed.connect(func() -> void:
		_sim.order_ship(_head, 0)
		changed.emit())
	_more.text = "More orders"
	_more.tooltip_text = "Hunting, patrols and how they fight, on the lead ship's card. They hold for the whole group."
	_more.pressed.connect(func() -> void: orders_requested.emit(_head))
	_add.toggle_mode = true
	_add.text = "Add a ship"
	_add.toggled.connect(func(on: bool) -> void:
		_adding = on
		changed.emit()
		if on:
			_reveal(_add_box))
	_disband.pressed.connect(_press_disband)
	for box: Control in [_members, _bonus, _add_box]:
		box.mouse_filter = Control.MOUSE_FILTER_PASS
	_add_box.add_child(_where)
	_add_box.add_child(_joiners)
	_add_box.add_child(_nobody)
	var first := HBoxContainer.new()
	var second := HBoxContainer.new()
	for button: Button in [_home, _more, _add, _disband]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(first if button in [_home, _more] else second).add_child(button)
	# The list of ships to add opens right under its button.
	for row: Control in [_members, _bonus, second, _add_box, _send, first]:
		_rows.add_child(row)


func show_group(sim: Simulation, head: Ship, selected_ship: Ship, star: int) -> void:
	_sim = sim
	_head = head
	_star = star
	var members := Combat.known_squadron(sim, head)
	var leaving := Combat.departing(sim, head)
	var coming := Combat.incoming(sim, head)
	leaving.assign(leaving.filter(func(s: Ship) -> bool: return s not in coming))
	var top := Combat.organize(sim, members, head)
	selected = selected_ship in members
	_name.text = (top.whole().name() if members.size() > 1 else head.name + ", forming up" if not coming.is_empty()
			else head.name + ", breaking up")
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kind.visible = false
	_status.text = "%d frigate%s · %s" % [members.size(), "" if members.size() == 1 else "s", ShipCard.brief(sim, head)]
	_age.visible = sim.last_known(head).time < sim.now - 0.5
	_age.text = "Last report: %d days old" % roundi(sim.now - sim.last_known(head).time)
	_note.text = pending_orders(sim, head)
	_note.visible = _note.text != ""
	_note.add_theme_color_override("font_color", ConsoleTheme.STALE)
	_show_members(top, leaving, coming, selected_ship)
	_show_bonus(top)
	_show_buttons(members)
	_show_joiners()


## The orders to the whole group that the lead ship hasn't confirmed yet, or "".
static func pending_orders(sim: Simulation, head: Ship) -> String:
	var lines: Array[String] = []
	for order in head.orders:
		if not order.acknowledged:
			lines.append("Orders on the way: %s. %s." % [_what(sim, order), _progress(sim, order)])
	return "\n".join(lines)


static func _what(sim: Simulation, order: CourierOrder) -> String:
	if order.is_stance:
		return "how to fight"
	if order.is_join:
		return "join " + sim.ships[order.join].name
	if order.is_hunt:
		return "hunt raiders" if order.hunt else "stop hunting"
	if order.is_patrol:
		return "patrol " + SystemPanel.patrol_names(sim, order.patrol)
	if order.is_repair:
		return "go %s for repairs" % sim.yard_name(order.dest)
	if order.is_carry_on:
		return "carry on"
	if order.is_duty:
		return "escort cargo transports" if order.duty else "end the escort"
	if order.is_retake:
		return "retake " + sim.stars[order.dest].short_name()
	if order.is_investigate:
		return "investigate " + sim.stars[order.dest].short_name()
	return "go to " + sim.stars[order.dest].short_name() if order.dest >= 0 else "new orders"


static func _progress(sim: Simulation, order: CourierOrder) -> String:
	if sim.now < order.delivered:
		return "The courier arrives about Day %d" % roundi(order.delivered)
	return "Waiting for the ship to confirm"


func _show_members(top: Combat.Unit, leaving: Array[Ship], coming: Array[Ship], selected_ship: Ship) -> void:
	var shown: Array[Ship] = []
	var titled: Array[String] = []
	var place := 0
	var squadrons: Array[Combat.Unit] = []
	for group in Combat.groups_of(top):
		squadrons.append_array(group.parts)
	var can_lead := Combat.can_change_lead(_sim, _head)
	for unit in squadrons:
		if squadrons.size() > 1:
			# Several squadrons: each under its own heading.
			var title := "%s (%d)" % [unit.name(), unit.ships.size()]
			titled.append(title)
			_members.move_child(_title(title), place)
			place += 1
		for ship in unit.ships:
			shown.append(ship)
			_members.move_child(_show_member(ship, ship == selected_ship, can_lead), place)
			place += 1
	for ship in leaving:
		shown.append(ship)
		var row := _row(ship)
		row.show_row(ship, "Leaving the group. %s." % _progress(_sim, Combat.leaving_order(_sim, ship, _head)),
				ship == selected_ship, true)
		row.show_button("Lead", false)
		row.show_button("Remove", false)
		_members.move_child(row, place)
		place += 1
	for ship in coming:
		shown.append(ship)
		var row := _row(ship)
		row.show_row(ship, "%s · %s" % [GroupRow.commander(_sim, ship), ShipCard.joining(_sim, ship)], ship == selected_ship, true)
		row.show_button("Lead", false)
		row.show_button("Remove", true, "Call it off: %s holds where it is or is bound" % ship.name, not ship.damage_known)
		_members.move_child(row, place)
		place += 1
	GroupPicker._drop(_member_rows, shown)
	for title: String in _titles.keys():
		if title not in titled:
			_members.remove_child(_titles[title])
			_titles[title].queue_free()
			_titles.erase(title)


func _show_member(ship: Ship, is_selected: bool, can_lead: bool) -> GroupRow:
	var row := _row(ship)
	var with_lead := Combat.known_together(_sim, ship, _head)
	var parts: Array[String] = []
	if ship == _head:
		parts.append("Lead ship")
	parts.append(GroupRow.commander(_sim, ship))
	if not with_lead:
		var state := _sim.last_known(ship).state
		var place := _sim.stars[state.next_star()].short_name()
		parts.append("apart, %s %s, %s" % ["bound for" if state.kind != Leg.Kind.STAY else "at", place,
				"away for repairs" if ship.damage_known else "will rejoin"])
	parts.append_array(ShipCard.alerts(ship).filter(func(a: String) -> bool: return a != "No commanding officer"))
	if is_selected and ship != _head:
		parts.append("orders sent to it alone take it out of the group")
	row.show_row(ship, " · ".join(parts), is_selected, not with_lead)
	row.show_button("Lead", ship != _head and can_lead, "Make %s the lead ship" % ship.name)
	var can_leave := Combat.can_take_out(_sim, ship)
	var tip := "Take %s out of the group" % ship.name
	if not can_leave:
		tip = "It takes no orders until it has been repaired"
	elif not _sim.economy.can_lay_up(_sim, ship):
		tip += ". A courier has to reach it."
	row.show_button("Remove", ship != _head, tip, can_leave)
	return row


func _row(ship: Ship) -> GroupRow:
	if not _member_rows.has(ship):
		var row := GroupRow.new()
		row.picked.connect(ship_picked.emit.bind(ship))
		row.add_button("Lead", func() -> void:
			_sim.combat.change_lead(_sim, ship)
			changed.emit())
		row.add_button("Remove", func() -> void:
			if ship.ordered_join:
				_sim.combat.stop_joining(_sim, ship)
			else:
				_sim.combat.take_out(_sim, ship)
			changed.emit())
		_member_rows[ship] = row
		_members.add_child(row)
	return _member_rows[ship]


func _title(title: String) -> Label:
	if not _titles.has(title):
		var label := Label.new()
		label.theme_type_variation = "Value"
		label.text = title
		_titles[title] = label
		_members.add_child(label)
	return _titles[title]


## What a squadron gains by sailing together, or why it gains nothing: the text, and whether it
## gains. count is how many ships it has, and together how many of them are with its lead ship.
static func bonus(sim: Simulation, lead: Ship, count: int, together: int) -> Array:
	var captain := sim.roster.captain_of(lead)
	var low := captain == null or captain.rank < Combat.SQUADRON_RANK
	var needs := Officer.RANK_NAMES[Combat.SQUADRON_RANK]
	if count < Combat.SQUADRON_SIZE:
		return ["No bonus yet: that takes %d frigates%s." % [Combat.SQUADRON_SIZE,
				" and a %s or above on %s" % [needs, lead.name] if low else ""], false]
	if captain == null:
		return ["No bonus: %s has no commanding officer. It needs a %s or above." % [lead.name, needs], false]
	if low:
		return ["No bonus: %s of %s is a %s. It takes a %s or above." % [captain.name, lead.name,
				Officer.RANK_NAMES[captain.rank], needs], false]
	if together < Combat.SQUADRON_SIZE:
		return ["No bonus while apart: only %d of %d are with %s, and it takes %d." % [together, count, lead.name,
				Combat.SQUADRON_SIZE], false]
	return ["Bonus in battle: " + _gain(Battle.SQUADRON_DRILL), true]


## The day a ship's squadron earns its drill bonus with it: when it has been there long enough itself,
## and so have enough of the others.
static func drill_day(ships: Array[Ship], ship: Ship = null) -> int:
	var days: Array = ships.map(func(s: Ship) -> float: return Combat.drilled_from(s, true))
	days.sort()
	var day: float = days[mini(Combat.SQUADRON_SIZE, days.size()) - 1]
	return ceili(maxf(day, Combat.drilled_from(ship, true)) if ship else day)


static func _gain(drill: int) -> String:
	return "+%d%% to hit, +%d%% torpedoes stopped" % [roundi(drill * Battle.HIT_PER_SKILL * 100),
			roundi(drill * Battle.STOP_PER_SKILL * 100)]


## The lines about what the group gains, each as bonus() gives it.
static func bonuses(sim: Simulation, top: Combat.Unit) -> Array[Array]:
	var result: Array[Array] = []
	for group in Combat.groups_of(top):
		var full := false
		if group.level == Combat.Level.GROUP:
			var present: Array[Ship] = []
			present.assign(top.ships.filter(func(s: Ship) -> bool: return Combat.known_together(sim, s, group.lead())))
			full = Combat.drill(sim, group.lead(), present, true) == Battle.GROUP_DRILL
			if full:
				result.append(["%s · bonus in battle: %s" % [group.name(), _gain(Battle.GROUP_DRILL)], true])
			elif not Combat.well_led(sim, group):
				result.append(["%s · no group bonus: a %s must command %s." % [group.name(),
						Officer.RANK_NAMES[Combat.GROUP_RANK], group.lead().name], false])
			else:
				result.append(["%s · no group bonus while its squadrons are short or apart." % group.name(), false])
		for unit in group.parts:
			var lead := unit.lead()
			var beside := unit.ships.filter(func(s: Ship) -> bool: return Combat.known_together(sim, s, lead)).size()
			var line := bonus(sim, lead, unit.ships.size(), beside)
			var fresh := unit.ships.filter(func(s: Ship) -> bool: return Combat.drilled_from(s, true) > sim.now)
			if line[1] and not fresh.is_empty():
				if unit.ships.size() - fresh.size() < Combat.SQUADRON_SIZE:
					line = ["No bonus until Day %d: ships that join away from Sol need %d days together first." % [
							drill_day(unit.ships), roundi(Combat.FIELD_DRILL_DAYS)], false]
				else:
					line[0] += ". Not yet for " + ", ".join(fresh.map(func(s: Ship) -> String:
						return "%s (Day %d)" % [s.name, ceili(Combat.drilled_from(s, true))]))
			if full and line[1] and fresh.is_empty():
				continue
			if top.tier == 2 or group.parts.size() > 1:
				line[0] = "%s · %s" % [unit.name(), line[0].left(1).to_lower() + line[0].substr(1)]
			result.append(line)
	return result


func _show_bonus(top: Combat.Unit) -> void:
	var lines := bonuses(_sim, top) if top.ships.size() > 1 else ([] as Array[Array])
	while _bonus.get_child_count() < lines.size():
		var label := Label.new()
		label.theme_type_variation = "Note"
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_bonus.add_child(label)
	for i in _bonus.get_child_count():
		var label: Label = _bonus.get_child(i)
		label.visible = i < lines.size()
		if label.visible:
			label.text = lines[i][0]
			label.add_theme_color_override("font_color", ConsoleTheme.FRIENDLY if lines[i][1] else ConsoleTheme.STALE)
	_bonus.visible = not lines.is_empty()


func _show_buttons(members: Array[Ship]) -> void:
	var here := _sim.last_known(_head).state
	var at_sol := here.kind == Leg.Kind.STAY and here.star == 0 and here.f == 0.0
	var ready := _sim.economy.can_lay_up(_sim, _head)
	var together := members.size() > 1
	_send.visible = together
	_send.disabled = true
	_send.theme_type_variation = "Primary"
	_send.tooltip_text = ""
	if _head.damage_known:
		_send.text = "Under repair: takes no orders"
	elif _star < 0:
		_send.text = "Pick a system to send them to"
		_send.tooltip_text = "Click a system on the map. One order moves the whole group."
	elif _head.ordered_star == _star:
		_send.text = "Already sent to " + _sim.stars[_star].short_name()
	elif _sim.estimate(_head, _star) == null:
		_send.text = "No route to " + _sim.stars[_star].short_name()
	elif Fuel.forecast(_sim, _head, _star).stuck and not Fuel.forecast(_sim, _head, _star).waits:
		_send.text = "Too little fuel to go"
		_send.tooltip_text = "Select a ship in the Fleet tab to have a cargo transport bring some."
	else:
		var risks := _sim.diplomacy.order_warnings(_sim, _head, _star) if _sim.diplomacy else ([] as Array[String])
		if _head.captain < 0:
			risks.append("%s has no commanding officer." % _head.name)
		if _head.request_known:
			risks.append("%s has asked to come home for repairs. This refuses the request." % _head.name)
		_send.disabled = false
		_send.text = "%s to %s" % ["Send" if risks.is_empty() else "Send anyway", _sim.stars[_star].short_name()]
		_send.theme_type_variation = "Primary" if risks.is_empty() else "Danger"
		_send.tooltip_text = "\n".join(risks) if not risks.is_empty() else "One order, carried to %s, moves the whole group." % _head.name
		if Fuel.forecast(_sim, _head, _star).waits:
			_send.tooltip_text += "\nThere isn't enough fuel at Sol now. They will wait there, and leave when there is."
		var stop := Fuel.forecast(_sim, _head, _star).via
		if stop >= 0:
			_send.tooltip_text += "\nThey will refuel at %s first." % _sim.stars[stop].short_name()
	_home.visible = together and not at_sol and _head.ordered_star != 0 and not _head.damage_known
	_more.visible = together
	var open := Combat.can_be_joined(_sim, _head)
	var forming := together or not Combat.incoming(_sim, _head).is_empty()
	_adding = _adding and open and forming
	_add.visible = forming
	_add.disabled = not open
	_add.set_pressed_no_signal(_adding)
	_add.text = "Done adding" if _adding else "Add a ship"
	_add.tooltip_text = ("Ships at Sol join at once" if ready else "A courier sends the ship to join %s" % _head.name) if open else "%s can't be joined while it is going for repairs" % _head.name
	var can_go := members.filter(func(s: Ship) -> bool: return Combat.can_take_out(_sim, s))
	_asks_disband = _asks_disband and not can_go.is_empty() and not ready
	_disband.visible = together
	_disband.disabled = can_go.is_empty()
	_disband.text = "Really disband" if _asks_disband else "Disband"
	_disband.theme_type_variation = "Danger" if _asks_disband else ""
	_disband.tooltip_text = ("Every ship sails on its own again" if ready
			else "Couriers tell each ship to go on by itself")


# Scrolls to a part of the card once it has been laid out.
func _reveal(part: Control) -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	await get_tree().process_frame
	var scroll := find_parent("Scroll") as ScrollContainer
	if scroll and part.is_visible_in_tree():
		scroll.ensure_control_visible(part)


# Away from Sol it takes long to put a group together again, so it takes a second press.
func _press_disband() -> void:
	if not _asks_disband and not _sim.economy.can_lay_up(_sim, _head):
		_asks_disband = true
	else:
		_asks_disband = false
		for ship in Combat.known_squadron(_sim, _head):
			_sim.combat.take_out(_sim, ship)
	changed.emit()


# The frigates that could join, and why the rest can't.
func _show_joiners() -> void:
	_add_box.visible = _adding
	if not _adding:
		return
	var listed: Array[Ship] = []
	var ways := {}
	for ship in _sim.ships:
		if ship.role != "frigate" or ship.gone or ship == _head or ship.ordered_leader == _head.id \
				or ship.ordered_join and ship.ordered_join.join == _head.id:
			continue
		listed.append(ship)
		ways[ship] = _sim.combat.options(_sim, ship).filter(func(o: Combat.Option) -> bool:
			return o.head == _head and o.move in [Combat.Move.JOIN, Combat.Move.MERGE, Combat.Move.FOLLOW])
	listed.sort_custom(func(a: Ship, b: Ship) -> bool:
		return [ways[a].is_empty(), a.id] < [ways[b].is_empty(), b.id])
	_show_places(ways)
	for i in listed.size():
		var ship := listed[i]
		if not _joiner_rows.has(ship):
			var fresh := GroupRow.new()
			fresh.picked.connect(ship_picked.emit.bind(ship))
			fresh.add_button("Add", _add_ship.bind(ship))
			_joiner_rows[ship] = fresh
			_joiners.add_child(fresh)
		var row: GroupRow = _joiner_rows[ship]
		_joiners.move_child(row, i)
		var why := ""
		if ways[ship].is_empty():
			why = GroupPicker.why_not(_sim, ship)
			if why == "":
				why = "No room left"
		var brings := Combat.known_squadron(_sim, ship).size() if ship.ordered_leader < 0 else 1
		if why == "" and ways[ship][0].move == Combat.Move.FOLLOW:
			row.show_row(ship, "%s · %s · would join %s" % [GroupRow.commander(_sim, ship), ShipCard.brief(_sim, ship),
					ways[ship][0].label.get_slice(", ", 1)])
		elif why == "":
			row.show_row(ship, GroupRow.at_sol(_sim, ship) + (" · brings %d ships" % brings if brings > 1 else ""))
		else:
			row.show_row(ship, "%s · %s" % [GroupRow.commander(_sim, ship), why])
		row.show_button("Add", why == "", "They come as they are, under %s" % _head.name if brings > 1 else "")
	GroupPicker._drop(_joiner_rows, listed)
	_nobody.text = "You have no other frigates." if listed.is_empty() else "A frigate on its own can join from anywhere. It takes a courier, and the trip."


# With more than one squadron to choose from, a menu says which one gets the ship.
func _show_places(ways: Dictionary) -> void:
	var places: Array[Vector2i] = []
	var names: Array[String] = []
	var top := Combat.formation(_sim, _head, true)
	for options: Array in ways.values():
		if options.is_empty() or options[0].move != Combat.Move.JOIN:
			continue
		for option: Combat.Option in options:
			places.append(Vector2i(option.group_no, option.squadron_no))
			names.append("In a new squadron")
			for group in Combat.groups_of(top):
				for unit in group.parts:
					if unit.group_no == option.group_no and unit.squadron_no == option.squadron_no:
						names[-1] = "In " + unit.name()
		break
	_where.visible = places.size() > 1
	var listed := "\n".join(names)
	if listed == _place_names and places == _places or _where.get_popup().visible:
		return
	_place_names = listed
	_places = places
	_where.clear()
	for name in names:
		_where.add_item(name)


func _add_ship(ship: Ship) -> void:
	var ways := _sim.combat.options(_sim, ship).filter(func(o: Combat.Option) -> bool: return o.head == _head)
	if ways.is_empty():
		return
	var chosen: Combat.Option = ways[0]
	if _where.selected >= 0 and _where.selected < _places.size():
		for way: Combat.Option in ways:
			if way.move == Combat.Move.JOIN and Vector2i(way.group_no, way.squadron_no) == _places[_where.selected]:
				chosen = way
	_sim.combat.reorganize(_sim, ship, chosen)
	changed.emit()
