class_name SystemPanel
extends VBoxContainer
## Details for the selected star, and the order form for the selected ship.

signal order_requested
signal view_requested
signal body_picked(body: SystemBody)

const TYPE_NAMES := {
	"M": "Red dwarf", "K": "Orange dwarf", "G": "Yellow dwarf", "F": "Yellow-white", "A": "White", "D": "White dwarf",
}

const KIND_NAMES := {
	SystemBody.Kind.ROCKY: "Rocky", SystemBody.Kind.ICE: "Icy", SystemBody.Kind.GAS_GIANT: "Gas giant",
	SystemBody.Kind.ICE_GIANT: "Ice giant", SystemBody.Kind.BELT: "Asteroid belt",
}

var _listed: Array[SystemBody] = []

@onready var _prompt: Label = %Prompt
@onready var _details: Control = %Details
@onready var _name: Label = %SystemName
@onready var _claim: Label = %ClaimNote
@onready var _facts: GridContainer = %Facts
@onready var _colony_box: Control = %ColonyBox
@onready var _colony_name: Label = %ColonyName
@onready var _colony_facts: GridContainer = %ColonyFacts
@onready var _open: Button = %OpenSystem
@onready var _worlds: VBoxContainer = %Worlds
@onready var _body_box: Control = %BodyBox
@onready var _body_name: Label = %BodyName
@onready var _body_facts: GridContainer = %BodyFacts
@onready var _order_note: Label = %OrderNote
@onready var _estimate_box: Control = %EstimateBox
@onready var _estimate: GridContainer = %Estimate
@onready var _send: Button = %SendButton


func _ready() -> void:
	_send.pressed.connect(order_requested.emit)
	_open.pressed.connect(view_requested.emit)


func show_system(sim: Simulation, star_id: int, ship: Ship, in_system: bool, body: SystemBody) -> void:
	_prompt.visible = star_id < 0
	_details.visible = star_id >= 0
	if star_id < 0:
		return
	var star := sim.stars[star_id]
	_name.text = star.short_name()
	_claim.visible = star.claim != "" and star.id != 0
	_claim.text = "%s · Rush-era claim name" % star.name

	var from_sol := sqrt(star.x * star.x + star.y * star.y + star.z * star.z)
	var facts: Array[Array] = [
		["Star", "%s (%s)" % [TYPE_NAMES[star.type], star.type]],
		["From Sol", "%.1f ly · %s" % [from_sol, _jumps(sim.hops[star.id])]],
		["Planets", str(star.planets) if star.survey_known else "Unknown — survey needed"],
	]
	if star.survey_known:
		facts.append(["Best world", star.world])
		facts.append(["Resources", star.resources])
		if star.find:
			facts.append(["Found", star.find])
	var colony := sim.economy.colony_at(star.id)
	if colony and not colony.is_known(sim.now):
		colony = null
	if colony == null:
		facts.append(["Status", _status(star)])
	if star.id != 0:
		facts.append(["Reach", _reach(sim, star)])
	_fill(_facts, facts, "Dim", "Value", false)
	_show_colony(sim, colony)
	_open.visible = not in_system
	_list_worlds(star.known_bodies() if in_system else ([] as Array[SystemBody]), body)
	_show_body(body)
	_show_order_form(sim, star, ship, body)


func _show_colony(sim: Simulation, colony: Colony) -> void:
	_colony_box.visible = colony != null
	if colony == null:
		return
	var known := colony.last_known(sim.now)
	_colony_name.text = colony.name
	var facts: Array[Array] = [
		["Stage", Colony.STAGE_NAMES[known.stage]],
		["People", ColonyCard.people(known.population)],
	]
	if known.stage < Colony.Stage.COLONY:
		var ends := roundi(known.day + known.supplies)
		facts.append(["Supplies", "Until about Day %d" % ends if known.supplies > 0.0 else "None"])
	else:
		facts.append(["Supplies", "Supports itself"])
	facts.append(["Yields", "%.1f a year" % known.output])
	facts.append(["Waiting", "%.1f to ship home" % known.stock])
	facts.append(["Mood", "Calm" if known.unrest < 10.0 else "Restless" if known.unrest < 25.0 else "Angry"])
	facts.append(["News", "%d days old" % roundi(sim.now - known.day)])
	_fill(_colony_facts, facts, "Dim", "Value", false)


static func _reach(sim: Simulation, star: StarSystem) -> String:
	var jumps := sim.economy.hub_jumps[star.id]
	if jumps >= Simulation.UNREACHABLE:
		return "No route"
	if jumps == 0:
		return "A hub for nearby worlds"
	return "%s, %s from a hub" % ["In reach" if jumps <= Economy.REACH else "Out of reach", _jumps(jumps)]


# One button per planet or belt. Only rebuilt when the list changes, so a refresh
# can't swallow a click.
func _list_worlds(bodies: Array[SystemBody], selected: SystemBody) -> void:
	if bodies != _listed:
		_listed = bodies.duplicate()
		for child in _worlds.get_children():
			_worlds.remove_child(child)
			child.queue_free()
		for body in bodies:
			var button := Button.new()
			button.theme_type_variation = "Row"
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.toggle_mode = true
			button.text = body.label if body.is_belt() else "%s · %s" % [body.label, KIND_NAMES[body.kind].to_lower()]
			if body.world != "none":
				button.text += " · %s world" % body.world
			if body.resources != "common":
				button.text += " · " + body.resources
			button.pressed.connect(body_picked.emit.bind(body))
			_worlds.add_child(button)
	for i in bodies.size():
		var button: Button = _worlds.get_child(i)
		button.set_pressed_no_signal(bodies[i] == selected)


func _show_body(body: SystemBody) -> void:
	_body_box.visible = body != null
	if body == null:
		return
	_body_name.text = body.name
	var facts: Array[Array] = [
		["Type", KIND_NAMES[body.kind]],
		["Orbit", "%s AU · %s" % [_short_number(body.orbit_au), _year(body.year_days)]],
	]
	if not body.is_belt():
		facts.append(["Size", "%.1f × Earth" % body.radius])
		facts.append(["Livable", {"none": "No", "marginal": "Marginal", "good": "Good"}[body.world]])
		if body.moons:
			facts.append(["Moons", str(body.moons)])
	facts.append(["Resources", "%s · output %d of 10" % [body.resources.capitalize(), body.output]])
	facts.append(["Room for", _people(body)])
	_fill(_body_facts, facts, "Dim", "Value", false)


static func _people(body: SystemBody) -> String:
	if body.capacity <= 0.0:
		return "Home world, already full"
	if body.capacity >= 1.0:
		return "%s million settlers" % _short_number(body.capacity)
	var thousands := roundi(body.capacity * 1000.0)
	return "%d,000 %s" % [thousands, "settlers" if body.world != "none" else "in sealed habitats"]


static func _year(days: float) -> String:
	return "%d-day year" % roundi(days) if days < 700.0 else "%s-year orbit" % _short_number(days / 365.25)


static func _short_number(value: float) -> String:
	if value >= 10.0:
		return str(roundi(value))
	return "%.1f" % value if value >= 1.0 else "%.2f" % value


func _show_order_form(sim: Simulation, star: StarSystem, ship: Ship, body: SystemBody) -> void:
	var plan: Simulation.Estimate = null if ship.gone or ship.laid_up else sim.estimate(ship, star.id)
	_estimate_box.visible = plan != null
	_send.visible = not ship.gone
	_send.disabled = plan == null
	_send.text = "Send %s to %s" % [ship.name, star.short_name()]
	if ship.role == "colony" and body != null and star.id != 0:
		_send.text = "Settle %s" % body.name
	if ship.laid_up:
		_order_note.text = "%s is laid up. Return it to service to give orders." % ship.name
		return
	if ship.gone:
		_order_note.text = "Select a ship in the fleet list to give orders."
		return
	if plan == null:
		_order_note.text = "No jump route from this ship's last known position."
		return
	_order_note.text = "Orders for %s (%s), planned from its last reported position:" % [ship.name, ship.role]
	if ship.role == "freighter" and star.id != 0:
		_order_note.text = "%s will carry supplies out and materials home until told otherwise." % ship.name
	elif ship.role == "colony" and body == null and star.id != 0:
		_order_note.text = "%s will settle the most livable world. To choose one, pick it in the system view." % ship.name
	var rows: Array[Array] = [
		["Courier to ship", "~%d d" % plan.courier_days],
		["Out to jump limit", "%d d" % roundi(plan.out_days)],
		["%s × %d d" % [_jumps(plan.jumps), Simulation.JUMP_DAYS], "%d d" % (plan.jumps * Simulation.JUMP_DAYS)],
		["In to orbit", "%d d" % roundi(plan.in_days)],
		["Arrival about", "Day %d" % roundi(plan.arrival_day)],
		["Report reaches HQ", "+%d d" % plan.report_days],
	]
	_fill(_estimate, rows, "Data", "Data", true)


static func _status(star: StarSystem) -> String:
	if star.id == 0:
		return "Headquarters"
	return "Surveyed" if star.survey_known else "Unsurveyed"


static func _jumps(count: int) -> String:
	return "%d jump%s" % [count, "" if count == 1 else "s"]


# Shows rows of label and value in a two-column grid, reusing the grid's labels.
static func _fill(grid: GridContainer, rows: Array[Array], label_style: String, value_style: String,
		align_right: bool) -> void:
	while grid.get_child_count() < rows.size() * 2:
		var label := Label.new()
		if grid.get_child_count() % 2 == 1:
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.theme_type_variation = value_style
			if align_right:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		else:
			label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			label.theme_type_variation = label_style
		grid.add_child(label)
	for i in grid.get_child_count():
		var label: Label = grid.get_child(i)
		label.visible = i < rows.size() * 2
		if label.visible:
			label.text = rows[floori(i / 2.0)][i % 2]
