class_name FreightCard
extends PanelContainer
## Whether the fleet has enough cargo transports, and which still need a route.

var _count := Label.new()
var _status := Label.new()


func _init() -> void:
	theme_type_variation = "Card"
	var name_label := Label.new()
	name_label.text = "Supply runs"
	name_label.theme_type_variation = "ShipName"
	_count.theme_type_variation = "Value"
	_status.theme_type_variation = "Note"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	for row: Label in [name_label, _count, _status]:
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rows.add_child(row)
	add_child(rows)


func show_freight(sim: Simulation) -> void:
	var cargo_transports := sim.freight.in_service(sim)
	var want := sim.freight.total_wanted(sim)
	var waiting := cargo_transports.filter(func(s: Ship) -> bool: return s.ordered_duty == null).size()
	_count.text = "%d cargo transport%s · " % [cargo_transports.size(), "" if cargo_transports.size() == 1 else "s"] + (
			"colonies need about %d" % want if want else "no colonies to supply yet")
	_count.add_theme_color_override("font_color",
			ConsoleTheme.STALE if cargo_transports.size() < want else ConsoleTheme.INK)
	var unserved: Array[String] = []
	for colony in sim.economy.known_colonies(sim.now):
		if sim.freight.cargo_transports_serving(sim, colony.star.id).is_empty():
			unserved.append(colony.name)
	var lines: Array[String] = []
	if waiting and want:
		lines.append("%d without a route" % waiting)
	if not unserved.is_empty():
		lines.append("No cargo transport serves " + ", ".join(unserved))
	_status.text = "\n".join(lines)
	_status.visible = not lines.is_empty()
