class_name BuildingCard
extends PanelContainer
## A ship under construction at Sol, and whether someone will be there to command it.

var _name := Label.new()
var _kind := Label.new()
var _progress := ProgressBar.new()
var _ready_on := Label.new()
var _captain := Label.new()


func _init() -> void:
	theme_type_variation = "Card"
	_name.theme_type_variation = "ShipName"
	_kind.theme_type_variation = "Note"
	_ready_on.theme_type_variation = "Value"
	_captain.theme_type_variation = "Note"
	_captain.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_progress.show_percentage = false
	_progress.custom_minimum_size.y = 8
	var title := HBoxContainer.new()
	title.add_child(_name)
	title.add_child(_kind)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	for row: Control in [title, _progress, _ready_on, _captain]:
		rows.add_child(row)
	add_child(rows)


## The captain is whoever Roster.captains_for_new_ships() has found, or null.
func show_order(sim: Simulation, order: Economy.Construction, captain: Officer) -> void:
	_name.text = order.ship_name
	_kind.text = "%s · building" % ("colony ship" if order.role == "colony" else order.role)
	_progress.value = order.progress(sim.now) * 100.0
	_ready_on.text = "Ready in %s · Day %d" % [order.time_left(sim.now), order.ready_day]
	_captain.visible = order.role != "freighter"
	_captain.add_theme_color_override("font_color", ConsoleTheme.INK if captain else ConsoleTheme.HOSTILE)
	if captain:
		_captain.text = "Captain available: %s, %s fit" % [
				captain.name, Officer.FIT_NAMES[captain.fit(order.role, true)].to_lower()]
		if captain.status == Officer.Status.TRAINING:
			_captain.text += ", back from a course on Day %d" % captain.back_from_course
	else:
		_captain.text = "No captain available."
		if sim.roster.can_recruit(sim):
			_captain.text += " You can still recruit one."
