class_name ShipCard
extends RosterCard
## One ship in the fleet list, as last reported.

## Lay the ship up, return it to service, or end its supply route.
signal service_toggled
## A frigate was chosen to escort this freighter, or null for none.
signal escort_picked(frigate: Ship)
## Start or stop exploring without orders.
signal explore_toggled
## The ship's name was clicked: show where it is.
signal find_pressed

var _service := Button.new()
var _escort := OptionButton.new()
var _explore := Button.new()
# The frigates listed, after "No escort".
var _frigates: Array[Ship] = []
var _listed := ""


func _init() -> void:
	super()
	mouse_exited.connect(func() -> void: _name.self_modulate = Color.WHITE)
	_service.pressed.connect(service_toggled.emit)
	_escort.fit_to_longest_item = false
	_escort.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_escort.item_selected.connect(func(index: int) -> void:
		escort_picked.emit(_frigates[index - 1] if index else null))
	_rows.add_child(_escort)
	_explore.pressed.connect(explore_toggled.emit)
	_rows.add_child(_explore)
	_rows.add_child(_service)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var on_name := _name.get_global_rect().has_point(event.global_position)
		_name.self_modulate = Color(1.6, 1.3, 1.3) if on_name else Color.WHITE
		if on_name and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			find_pressed.emit()
	super(event)


func _get_tooltip(at: Vector2) -> String:
	return "Show %s on the map" % _name.text if _name.get_global_rect().has_point(get_global_transform() * at) else ""


func show_ship(sim: Simulation, ship: Ship) -> void:
	visible = not ship.gone
	if not visible:
		return
	_name.text = ship.name
	_kind.text = "colony ship" if ship.role == "colony" else ship.role
	modulate.a = 0.6 if ship.laid_up and not selected else 1.0
	_show_service(sim, ship)
	_show_escort(sim, ship)
	_explore.visible = selected and ship.role == "survey" and not ship.laid_up
	_explore.text = "Stop exploring" if ship.ordered_exploring else "Auto-explore"
	_explore.tooltip_text = ("It finishes its current survey, then waits there for orders." if ship.ordered_exploring
			else "The captain surveys one system after another, nearest first, and comes home when none are left.")
	_age.visible = not ship.laid_up
	_note.visible = false
	if ship.laid_up:
		_status.text = "Laid up at Sol"
		return
	var known := sim.last_known(ship)
	_status.text = _describe(sim, known.state)
	_age.text = "Last report: %d days old" % roundi(sim.now - known.time)
	var notes: Array[String] = []
	if ship.ordered_duty:
		notes.append(_describe_duty(sim, ship))
	elif ship.ordered_exploring:
		notes.append("Exploring on its own")
	elif ship.role == "freighter":
		notes.append("No route")
	if ship.unconfirmed_orders() > 0:
		notes.append("Orders in transit or unconfirmed: %d" % ship.unconfirmed_orders())
	_note.text = "\n".join(notes)
	_note.visible = not notes.is_empty()


func _show_service(sim: Simulation, ship: Ship) -> void:
	var on_route := ship.role == "freighter" and ship.ordered_duty != null
	_service.visible = selected and (ship.laid_up or on_route or sim.economy.can_lay_up(sim, ship))
	_service.disabled = false
	_service.tooltip_text = ""
	if on_route:
		_service.text = "End route, return to Sol"
	elif ship.laid_up:
		_service.text = "Return to service · cost %d" % roundi(Economy.REACTIVATION_COST)
		_service.disabled = not sim.economy.can_reactivate(ship)
	else:
		_service.text = "Lay up"
		_service.tooltip_text = "Saves %d a year in upkeep. Returning to service costs %d." % [
				Economy.SHIP_TYPES[ship.role].upkeep, roundi(Economy.REACTIVATION_COST)]


# The list is only rebuilt when it changes, so a refresh can't disturb an open menu.
func _show_escort(sim: Simulation, ship: Ship) -> void:
	_escort.visible = selected and ship.role == "freighter" and ship.ordered_duty != null
	if not _escort.visible:
		return
	var frigates := sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate" and not s.laid_up)
	var labels: Array[String] = ["No escort"]
	for frigate: Ship in frigates:
		labels.append("Escort: %s · %s" % [frigate.name, _whereabouts(sim, frigate)])
	var chosen := 0
	for i in frigates.size():
		if frigates[i].id == ship.ordered_duty.escort:
			chosen = i + 1
	var listed := "\n".join(labels)
	if listed != _listed and not _escort.get_popup().visible:
		_listed = listed
		_frigates.assign(frigates)
		_escort.clear()
		for label in labels:
			_escort.add_item(label)
	for i in _frigates.size():
		_escort.set_item_disabled(i + 1, not sim.freight.can_escort(_frigates[i], ship))
	if not _escort.get_popup().visible and chosen < _escort.item_count:
		_escort.select(chosen)


static func _whereabouts(sim: Simulation, frigate: Ship) -> String:
	if frigate.ordered_duty:
		return "in convoy"
	if frigate.ordered_star >= 0:
		var there := sim.last_known(frigate).state
		if there.is_jumping() or there.star != frigate.ordered_star:
			return "bound for " + sim.stars[frigate.ordered_star].short_name()
	return "at " + sim.stars[sim.last_known(frigate).state.next_star()].short_name()


static func _describe_duty(sim: Simulation, ship: Ship) -> String:
	var duty := ship.ordered_duty
	var route := sim.freight.route_name(sim, duty)
	if ship.role == "frigate":
		return "Escorts %s · %s" % [sim.freight.ship_names(sim, duty.convoy), route]
	if duty.escort < 0:
		return "Route: " + route
	return "Route: %s · with %s" % [route, sim.ships[duty.escort].name]


static func _describe(sim: Simulation, state: TrackState) -> String:
	if state.is_jumping():
		return "Jumping %s → %s" % [sim.stars[state.from_star].full_name(), sim.stars[state.to_star].full_name()]
	var place := sim.stars[state.star].full_name()
	if state.kind == Leg.Kind.CROSS:
		return ("Outbound to jump limit, %s" if state.heading == 1.0 else "Inbound to orbit, %s") % place
	return ("Holding at jump limit, %s" if state.f >= 1.0 else "In orbit, %s") % place
