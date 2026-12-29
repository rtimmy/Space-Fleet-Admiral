class_name FuelCard
extends PanelContainer
## What Sol has of both fuels, who waits for them, and who goes first.

## The player moves a kind of traffic one place up the line.
signal moved_up(traffic: Fuel.Traffic)

var _stocks := Label.new()
var _waiting := Label.new()
var _toggle := Button.new()
var _line := VBoxContainer.new()
var _rows: Array[Label] = []
var _ups: Array[Button] = []
var _order: Array[int] = []


func _init() -> void:
	theme_type_variation = "Card"
	var name_label := Label.new()
	name_label.text = "Fuel at Sol"
	name_label.theme_type_variation = "ShipName"
	_stocks.theme_type_variation = "Value"
	_waiting.theme_type_variation = "Note"
	_waiting.add_theme_color_override("font_color", ConsoleTheme.STALE)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	var title := HBoxContainer.new()
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_child(name_label)
	_toggle.toggle_mode = true
	_toggle.text = "Priority"
	_toggle.tooltip_text = "Who goes first when there isn't enough"
	_toggle.toggled.connect(func(on: bool) -> void: _line.visible = on)
	title.add_child(_toggle)
	rows.add_child(title)
	for row: Label in [_stocks, _waiting]:
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rows.add_child(row)
	_line.visible = false
	_line.tooltip_text = "When stocks run low, each place further down the line leaves more in store for those ahead."
	for i in Fuel.TRAFFIC_NAMES.size():
		var row := HBoxContainer.new()
		var label := Label.new()
		label.theme_type_variation = "Value"
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var up := Button.new()
		up.text = "Up"
		up.pressed.connect(func() -> void: moved_up.emit(_order[i]))
		row.add_child(label)
		row.add_child(up)
		_rows.append(label)
		_ups.append(up)
		_line.add_child(row)
	rows.add_child(_line)
	add_child(rows)


func show_fuel(sim: Simulation) -> void:
	var fuel := sim.fuel
	var full: float = Fuel.SOL_DEUTERIUM[sim.era.name] * Fuel.STORED_YEARS
	_stocks.text = "Deuterium %d of %d%s\nIridium %d%s" % [roundi(fuel.deuterium), roundi(full), _lasts(sim, false),
			roundi(fuel.iridium), _lasts(sim, true)]
	_stocks.tooltip_text = ("Counted in what a frigate burns: a crossing between orbit and the jump limit takes 1 deuterium, a jump 1 iridium.\n"
			+ "Sol makes %d deuterium and %d iridium a year. Ships leaving Sol draw iridium for the trip there and back.") % [
			roundi(Fuel.SOL_DEUTERIUM[sim.era.name]), roundi(Fuel.SOL_IRIDIUM[sim.era.name])]
	_stocks.mouse_filter = Control.MOUSE_FILTER_STOP
	_waiting.text = waiting_text(sim)
	_waiting.visible = _waiting.text != ""
	_order = fuel.line.duplicate()
	for i in _order.size():
		_rows[i].text = "%d. %s" % [i + 1, Fuel.TRAFFIC_NAMES[_order[i]]]
		_ups[i].disabled = i == 0


static func _lasts(sim: Simulation, of_iridium: bool) -> String:
	var years := sim.fuel.years_left(sim, of_iridium)
	return " · lasts %s" % duration(years) if years < 10.0 else ""


static func duration(years: float) -> String:
	var months := maxi(1, ceili(years * 12.0))
	return "%.1f years" % years if years >= 1.5 else "%d month%s" % [months, "" if months == 1 else "s"]


## For example "Waiting for iridium: Juno, Wren", or "".
static func waiting_text(sim: Simulation) -> String:
	var lines: Array[String] = []
	var ships := sim.fuel.waiting(sim)
	for what: String in ["iridium", "deuterium"]:
		var short := ships.filter(func(s: Ship) -> bool: return sim.fuel.lacks(sim, s) == what)
		if not short.is_empty():
			lines.append("Waiting for %s: %s" % [what, ", ".join(short.map(func(s: Ship) -> String: return s.name))])
	return "\n".join(lines)
