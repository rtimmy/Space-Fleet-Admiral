class_name ShipCard
extends RosterCard
## One ship in the fleet list, as last reported.

## Lay the ship up, or return it to service.
signal service_toggled

var _service := Button.new()


func _init() -> void:
	super()
	_service.pressed.connect(service_toggled.emit)
	_rows.add_child(_service)


func show_ship(sim: Simulation, ship: Ship) -> void:
	visible = not ship.gone
	if ship.gone:
		return
	_name.text = ship.name
	_kind.text = "colony ship" if ship.role == "colony" else ship.role
	modulate.a = 0.6 if ship.laid_up and not selected else 1.0
	_show_service(sim, ship)
	_age.visible = not ship.laid_up
	_note.visible = false
	if ship.laid_up:
		_status.text = "Laid up at Sol"
		return
	var known := sim.last_known(ship)
	_status.text = _describe(sim, known.state)
	_age.text = "Last report: %d days old" % roundi(sim.now - known.time)
	if ship.unconfirmed_orders() > 0:
		_note.text = "Orders in transit or unconfirmed: %d" % ship.unconfirmed_orders()
		_note.visible = true
	elif ship.role == "freighter":
		_note.text = "No route. Send it to a colony."
		if ship.ordered_star > 0:
			_note.text = "Supplying %s" % sim.stars[ship.ordered_star].short_name()
		_note.visible = true


func _show_service(sim: Simulation, ship: Ship) -> void:
	_service.visible = selected and (ship.laid_up or sim.economy.can_lay_up(sim, ship))
	if ship.laid_up:
		_service.text = "Return to service · cost %d" % roundi(Economy.REACTIVATION_COST)
		_service.disabled = not sim.economy.can_reactivate(ship)
	else:
		_service.text = "Lay up"
		_service.tooltip_text = "Saves %d a year in upkeep. Returning to service costs %d." % [
				Economy.SHIP_TYPES[ship.role].upkeep, roundi(Economy.REACTIVATION_COST)]
		_service.disabled = false


static func _describe(sim: Simulation, state: TrackState) -> String:
	if state.is_jumping():
		return "Jumping %s → %s" % [sim.stars[state.from_star].full_name(), sim.stars[state.to_star].full_name()]
	var place := sim.stars[state.star].full_name()
	if state.kind == Leg.Kind.CROSS:
		return ("Outbound to jump limit, %s" if state.heading == 1.0 else "Inbound to orbit, %s") % place
	return ("Holding at jump limit, %s" if state.f >= 1.0 else "In orbit, %s") % place
