class_name SystemPanel
extends VBoxContainer
## Details for the selected star, and the order form for the selected ship.

signal order_requested

const TYPE_NAMES := {
	"M": "Red dwarf", "K": "Orange dwarf", "G": "Yellow dwarf", "F": "Yellow-white", "A": "White", "D": "White dwarf",
}

@onready var _prompt: Label = %Prompt
@onready var _details: Control = %Details
@onready var _name: Label = %SystemName
@onready var _claim: Label = %ClaimNote
@onready var _facts: GridContainer = %Facts
@onready var _order_note: Label = %OrderNote
@onready var _estimate_box: Control = %EstimateBox
@onready var _estimate: GridContainer = %Estimate
@onready var _send: Button = %SendButton


func _ready() -> void:
	_send.pressed.connect(order_requested.emit)


func show_system(sim: Simulation, star_id: int, ship: Ship) -> void:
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
	facts.append(["Status", _status(star)])
	_fill(_facts, facts, "Dim", "Value", false)
	_show_order_form(sim, star, ship)


func _show_order_form(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	var plan: Simulation.Estimate = null if ship.gone else sim.estimate(ship, star.id)
	_estimate_box.visible = plan != null
	_send.visible = not ship.gone
	_send.disabled = plan == null
	_send.text = "Send %s to %s" % [ship.name, star.short_name()]
	if ship.gone:
		_order_note.text = "Select a ship in the fleet list to give orders."
		return
	if plan == null:
		_order_note.text = "No jump route from this ship's last known position."
		return
	_order_note.text = "Orders for %s (%s), planned from its last reported position:" % [ship.name, ship.role]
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
	if star.outpost_known:
		return "Outpost"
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
