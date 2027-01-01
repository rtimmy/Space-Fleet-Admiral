class_name PatrolPlan
extends VBoxContainer
## Plans a frigate's patrol on the order form, system by system, and sends it. While a plan is open the form
## is about nothing else.

## The selected system was added to the plan.
signal stop_added
signal stop_dropped(star: int)
## Send the patrol, or stop the one the frigate is on if nothing is planned.
signal sent
signal cleared

var _heading := Label.new()
var _stops := HFlowContainer.new()
var _add := Button.new()
## What the plan would break, and whose tour is over.
var breaks := ""
var tours := ""
var _send := Button.new()
var _clear := Button.new()
# The systems the buttons stand for.
var _listed: Array[int] = []


func _init() -> void:
	name = "PatrolPlan"
	_heading.theme_type_variation = "Category"
	_heading.text = "PATROL PLAN"
	add_child(_heading)
	add_child(_stops)
	_add.name = "PatrolAdd"
	_add.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_add.pressed.connect(stop_added.emit)
	add_child(_add)
	var row := HBoxContainer.new()
	add_child(row)
	_send.name = "PatrolSend"
	_send.size_flags_horizontal = SIZE_EXPAND_FILL
	_send.pressed.connect(sent.emit)
	row.add_child(_send)
	_clear.text = "Clear"
	_clear.tooltip_text = "Forget this plan"
	_clear.pressed.connect(cleared.emit)
	row.add_child(_clear)


## Whether a patrol is being planned for the ship.
static func is_open(sim: Simulation, ship: Ship) -> bool:
	return not ship.patrol_draft.is_empty() and sim.can_patrol(ship)


## `star` is null while none is picked.
func show_plan(sim: Simulation, ship: Ship, star: StarSystem) -> void:
	var draft := ship.patrol_draft
	var patrols := not ship.ordered_patrol.is_empty()
	visible = sim.can_patrol(ship) and (star != null or not draft.is_empty() or patrols)
	if not visible:
		return
	_heading.visible = not draft.is_empty()
	_stops.visible = not draft.is_empty()
	_clear.visible = not draft.is_empty()
	_show_stops(sim, draft)
	_add.visible = star != null and star.id not in draft
	if _add.visible:
		_add.disabled = draft.size() >= Simulation.PATROL_MAX
		_add.text = ("A patrol covers at most %d systems" % Simulation.PATROL_MAX if _add.disabled
				else "Plan a patrol with %s" % star.short_name() if draft.is_empty() else "Add %s" % star.short_name())
		_add.tooltip_text = ("A patrol covers %d to %d systems, in a new random order each circuit, %d to %d days at each. "
				+ "Raiders and rivals learn how often it is at each, but not when.") % [Simulation.PATROL_MIN, Simulation.PATROL_MAX,
				roundi(Simulation.PATROL_STAY[0]), roundi(Simulation.PATROL_STAY[1])]
	breaks = ""
	tours = ""
	_send.visible = not draft.is_empty() or patrols
	_send.disabled = false
	_send.theme_type_variation = ""
	if draft.is_empty():
		_send.text = "Stop patrolling"
		_send.tooltip_text = "It goes into orbit at its next stop and waits for orders."
	elif draft.size() < Simulation.PATROL_MIN:
		_send.disabled = true
		_send.text = "Pick at least %d systems" % Simulation.PATROL_MIN
		_send.tooltip_text = ""
	else:
		_show_send(sim, ship, draft)


func _show_send(sim: Simulation, ship: Ship, draft: Array[int]) -> void:
	var alone := ship.captain < 0
	_send.text = "Patrol without a CO" if alone else "Patrol %d systems" % draft.size()
	_send.theme_type_variation = "Danger" if alone else "Primary"
	_send.tooltip_text = "Sends %s to patrol %s." % [ship.name, SystemPanel.patrol_names(sim, draft)]
	ShipCard._warn_of_tours(sim, ship, _send, "Patrol")
	# What it would break, each thing once.
	var broken: Array[String] = []
	for stop in draft:
		for line in sim.diplomacy.order_warnings(sim, ship, stop):
			if line not in broken:
				broken.append(line)
	breaks = "\n".join(broken)
	if not broken.is_empty():
		_send.text = "Patrol anyway"
		_send.theme_type_variation = "Danger"
	if not alone:
		var over: Array[String] = []
		for one in Roster.overdue_to_leave(sim, ship):
			over.append("%s's tour on %s is over, and this sends them out again." % [sim.roster.captain_of(one).titled_name(), one.name])
		tours = "\n".join(over)


func _show_stops(sim: Simulation, draft: Array[int]) -> void:
	if draft == _listed:
		return
	_listed = draft.duplicate()
	for old in _stops.get_children():
		_stops.remove_child(old)
		old.queue_free()
	for id in draft:
		var stop := Button.new()
		stop.theme_type_variation = "Tab"
		stop.text = sim.stars[id].short_name() + " ×"
		stop.tooltip_text = "Take %s off the patrol" % sim.stars[id].short_name()
		stop.pressed.connect(stop_dropped.emit.bind(id))
		_stops.add_child(stop)


func clear() -> void:
	_listed = []
	for old in _stops.get_children():
		_stops.remove_child(old)
		old.queue_free()
