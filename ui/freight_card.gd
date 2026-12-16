class_name FreightCard
extends PanelContainer
## The freighters as one group. They choose their own trips, so the only question
## for the player is whether there are enough of them.

signal lay_up_pressed
signal return_pressed

var _count := Label.new()
var _status := Label.new()
var _lay_up := Button.new()
var _return := Button.new()


func _init() -> void:
	theme_type_variation = "Card"
	var name_label := Label.new()
	name_label.text = "Freighters"
	name_label.theme_type_variation = "ShipName"
	_count.theme_type_variation = "Value"
	_count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.theme_type_variation = "Note"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lay_up.text = "Lay up one"
	_lay_up.pressed.connect(lay_up_pressed.emit)
	_return.text = "Return one to service · cost %d" % roundi(Economy.REACTIVATION_COST)
	_return.pressed.connect(return_pressed.emit)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	for row: Control in [name_label, _count, _status, _lay_up, _return]:
		rows.add_child(row)
	add_child(rows)


func show_freight(sim: Simulation) -> void:
	var economy := sim.economy
	var have := economy.freighters_in_service(sim)
	var need := economy.freighters_needed(sim)
	var idle := economy.idle_freighters(sim, sim.now).size()
	var stored := economy.laid_up_freighters(sim)
	_count.text = "%d in service · " % have + (
			"colonies need about %d" % need if need else "no colonies to supply yet")
	_count.add_theme_color_override("font_color", ConsoleTheme.STALE if have < need else ConsoleTheme.INK)
	var parts: Array[String] = []
	if have > idle:
		parts.append("%d carrying cargo" % (have - idle))
	if idle:
		parts.append("%d idle at Sol" % idle)
	if not stored.is_empty():
		parts.append("%d laid up" % stored.size())
	if economy.freighters_to_lay_up:
		parts.append("%d to lay up on return" % economy.freighters_to_lay_up)
	_status.text = " · ".join(parts)
	_status.visible = not parts.is_empty()
	have -= economy.freighters_to_lay_up
	_lay_up.visible = have > 0 and (have > need and need > 0 or economy.shortfall > 0.0)
	_return.visible = not stored.is_empty() and have < need
	_return.disabled = stored.is_empty() or not economy.can_reactivate(stored[0])
