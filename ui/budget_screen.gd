class_name BudgetScreen
extends ColorRect
## Where the fleet's money comes from and goes: this year's money as one bar, with the
## figures beside it, and budget against upkeep over the years before and ahead.

signal closed

const YEARS_BACK := 3
const YEARS_AHEAD := 3
## The fleet tab looks further back: the council cares about the long view.
const FLEET_YEARS_BACK := 6

var _title := _label("", "Title")
var _bar := MoneyBar.new()
var _legend := HFlowContainer.new()
var _figures := GridContainer.new()
var _chart := BudgetChart.new()
var _chart_legend := HFlowContainer.new()
var _note := _label("", "Note")
var _close := Button.new()
var _tabs := TabBar.new()
var _money_tab := VBoxContainer.new()
var _fleet_tab := VBoxContainer.new()
var _purchases := FleetChart.new(FleetChart.Mode.PURCHASES)
var _fleet := FleetChart.new(FleetChart.Mode.FLEET)
var _goal_swatch: Control
var _plan_tab := VBoxContainer.new()
var _plan := BuildPlan.new()
var _plan_menu := MenuButton.new()
var _sim: Simulation


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var rows := VBoxContainer.new()
	rows.custom_minimum_size.x = 900
	rows.add_theme_constant_override("separation", 10)
	frame.add_child(rows)

	var top := HBoxContainer.new()
	rows.add_child(top)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_close.name = "Close"
	_close.text = "Close"
	_close.pressed.connect(close)
	top.add_child(_close)

	rows.add_child(_heading("THIS YEAR"))
	_bar.custom_minimum_size.y = 30
	rows.add_child(_bar)
	_legend.add_theme_constant_override("h_separation", 16)
	rows.add_child(_legend)
	_figures.columns = 4
	_figures.add_theme_constant_override("h_separation", 24)
	_figures.add_theme_constant_override("v_separation", 3)
	rows.add_child(_figures)

	_tabs.add_tab("Budget and upkeep")
	_tabs.add_tab("Purchases and ships in service")
	_tabs.add_tab("Build plan")
	_tabs.tab_changed.connect(_show_tab)
	rows.add_child(_tabs)

	_money_tab.add_theme_constant_override("separation", 10)
	rows.add_child(_money_tab)
	_money_tab.add_child(_chart)
	_chart_legend.add_theme_constant_override("h_separation", 16)
	for kind in Economy.UPKEEP_KINDS:
		_chart_legend.add_child(_swatch(MoneyBar.COLORS[kind], _short_name(kind)))
	_chart_legend.add_child(_swatch(ConsoleTheme.INK, "Budget", true))
	_chart_legend.add_child(_swatch(Color(ConsoleTheme.HOSTILE, 0.7), "Upkeep over the budget"))
	_money_tab.add_child(_chart_legend)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_money_tab.add_child(_note)

	_fleet_tab.add_theme_constant_override("separation", 6)
	rows.add_child(_fleet_tab)
	_fleet_tab.add_child(_heading("SPENT ON NEW SHIPS"))
	_fleet_tab.add_child(_purchases)
	_fleet_tab.add_child(_heading("SHIPS IN SERVICE"))
	_fleet_tab.add_child(_fleet)
	var fleet_legend := HFlowContainer.new()
	fleet_legend.add_theme_constant_override("h_separation", 16)
	for role in FleetChart.ROLES:
		fleet_legend.add_child(_swatch(MoneyBar.COLORS[role], FleetChart.ROLE_NAMES[role]))
	_goal_swatch = _swatch(ConsoleTheme.INK, "Council's frigate goal", true)
	fleet_legend.add_child(_goal_swatch)
	_fleet_tab.add_child(fleet_legend)
	var fleet_note := _label("Laid-up ships are not in service. Years ahead count ships being built as in service; "
			+ "ships you have yet to order don't show until you order them.", "Note")
	fleet_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fleet_tab.add_child(fleet_note)

	_plan_tab.add_theme_constant_override("separation", 6)
	rows.add_child(_plan_tab)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 12)
	_plan_tab.add_child(tools)
	_plan_menu.text = "Plan a build…"
	_plan_menu.flat = false
	for role in FleetChart.ROLES:
		var type: Dictionary = Economy.SHIP_TYPES[role]
		_plan_menu.get_popup().add_item("%s · cost %d · %d days · upkeep %d" % [
				HomePanel.BUILD_NAMES[role], type.cost, type.days, type.upkeep])
	_plan_menu.get_popup().index_pressed.connect(_add_plan)
	tools.add_child(_plan_menu)
	var hint := _label("A planned build is ordered on its day, or when there is money. It starts at the next quarter: "
			+ "drag it to another day, or right-click to remove it.", "Note")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools.add_child(hint)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 400
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_plan_tab.add_child(scroll)
	_plan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_plan.changed.connect(func() -> void: show_budget(_sim))
	scroll.add_child(_plan)
	var plan_legend := HFlowContainer.new()
	plan_legend.add_theme_constant_override("h_separation", 16)
	plan_legend.add_child(_swatch(BuildPlan.BUILD_COLOR, "Construction"))
	plan_legend.add_child(_swatch(BuildPlan.SERVICE_FILL, "In service (outlined in the ship type's colour)"))
	plan_legend.add_child(_swatch(ConsoleTheme.CHROME, "Planned, not ordered (dashed)", true))
	plan_legend.add_child(_swatch(ConsoleTheme.HOSTILE, "Planned, money short (dashed)", true))
	plan_legend.add_child(_swatch(ConsoleTheme.STALE, "Commitment due"))
	_plan_tab.add_child(plan_legend)
	_show_tab(0)


func open(sim: Simulation) -> void:
	show_budget(sim)
	visible = true
	_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func show_budget(sim: Simulation) -> void:
	_sim = sim
	var economy := sim.economy
	var year := economy.this_year()
	_title.text = "FLEET BUDGET · YEAR %d" % year.year
	for i in FleetChart.ROLES.size():
		var role: String = FleetChart.ROLES[i]
		_plan_menu.get_popup().set_item_text(i, "%s · cost %s · %d days · upkeep %d" % [HomePanel.BUILD_NAMES[role],
				String.num(economy.cost(role), 1), economy.build_days(role), Economy.SHIP_TYPES[role].upkeep])
	var planned := 0.0
	for amount: float in economy.planned_this_year().values():
		planned += amount
	_bar.show_year(year, economy.funds, economy.shortfall, planned, economy.om_funds)

	for child in _legend.get_children():
		_legend.remove_child(child)
		child.queue_free()
	for segment in _bar.segments:
		_legend.add_child(_swatch(MoneyBar.COLORS[segment[0]], MoneyBar.NAMES[segment[0]]))
	if economy.shortfall > 0.0:
		_legend.add_child(_swatch(MoneyBar.COLORS["unpaid"], MoneyBar.NAMES["unpaid"]))

	for child in _figures.get_children():
		_figures.remove_child(child)
		child.queue_free()
	var came_in: Array = [["Budget from the council", year.budget]]
	if year.repaid > 0.005:
		came_in.append(["  after repaying last year's advance", -year.repaid])
	if not year.asked.is_empty() and year.asked != year.split:
		came_in.append(["  you asked: O&M %d%%, Personnel %d%%, Procurement %d%%" % [
				year.asked[0], year.asked[1], year.asked[2]], 0.0])
	came_in.append(["Savings carried over", year.carried])
	if year.lapsed > 0.005:
		came_in.append(["  savings over the limit, given back", -year.lapsed])
	if year.supplement > 0.005:
		came_in.append(["Threat supplement", year.supplement])
	if year.grants > 0.005:
		came_in.append(["Granted for readiness fixes", year.grants])
	if year.covered > 0.005:
		came_in.append(["Shortfall covered by the council", year.covered])
	var went_out: Array = [["O&M %d%%: upkeep" % year.split[0], year.total_upkeep()],
			["  repairs and torpedoes", year.repairs]]
	if year.other > 0.005:
		went_out.append(["  ships brought back into service", year.other])
	went_out.append(["  O&M left", economy.om_funds])
	went_out.append(["Personnel %d%%" % year.split[1], year.personnel])
	went_out.append(["Procurement %d%%: new ships" % year.split[2], year.total_ships()])
	if year.shipyards > 0.005:
		went_out.append(["  forward shipyards (from the building funds)", year.shipyards])
	if year.corvettes > 0.005:
		went_out.append(["  corvettes (from the building funds)", year.corvettes])
	if year.depots > 0.005:
		went_out.append(["  fuel depots (from the building funds)", year.depots])
	if year.intelligence > 0.005:
		went_out.append(["  intelligence (from the building funds)", year.intelligence])
	went_out.append(["Left to build with", economy.funds])
	if economy.shortfall > 0.0:
		went_out.insert(1, ["  of which still unpaid", economy.shortfall])
	for i in maxi(came_in.size(), went_out.size()):
		for column: Array in [came_in, went_out]:
			if i < column.size():
				var name := _label(column[i][0], "Note" if column[i][0].begins_with("  ") else "Value")
				_figures.add_child(name)
				var amount := _label("" if column[i][0].begins_with("  you asked") else "%.1f" % column[i][1], "Value")
				amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				amount.custom_minimum_size.x = 60
				if column[i][0] == "Left to build with":
					amount.add_theme_color_override("font_color", ConsoleTheme.FRIENDLY)
					name.add_theme_color_override("font_color", ConsoleTheme.FRIENDLY)
				elif column[i][0] == "  of which still unpaid":
					amount.add_theme_color_override("font_color", ConsoleTheme.HOSTILE)
					name.add_theme_color_override("font_color", ConsoleTheme.HOSTILE)
				_figures.add_child(amount)
			else:
				_figures.add_child(Control.new())
				_figures.add_child(Control.new())

	_chart.show_years(economy, sim, YEARS_BACK, YEARS_AHEAD)
	_purchases.show_years(sim, FLEET_YEARS_BACK, YEARS_AHEAD)
	_fleet.show_years(sim, FLEET_YEARS_BACK, YEARS_AHEAD)
	# The goal line is drawn only while a frigate mandate is open.
	_goal_swatch.visible = _fleet.goal() > 0
	_plan.show_plan(sim)
	var next := economy.projection(sim, 1)[0]
	_note.text = ("Projected years count the ships being built as in service and colonies paying what they "
			+ "pay now, and assume home keeps heading toward %s. Next year: budget about %.1f, upkeep about "
			+ "%.1f (%d%%).") % [Economy.CONDITION_NAMES[economy.condition_ahead(sim.now)], next.budget,
			next.total_upkeep(), roundi(next.total_upkeep() / maxf(next.budget, 0.01) * 100.0)]


func _show_tab(tab: int) -> void:
	_money_tab.visible = tab == 0
	_fleet_tab.visible = tab == 1
	_plan_tab.visible = tab == 2


# A new plan starts at the beginning of the next quarter.
func _add_plan(index: int) -> void:
	var quarter := Economy.YEAR / 4.0
	_sim.economy.plan_build(_sim, FleetChart.ROLES[index], ceilf((_sim.now + 1.0) / quarter) * quarter)
	show_budget(_sim)


static func _short_name(kind: String) -> String:
	var text: String = MoneyBar.NAMES[kind].trim_prefix("Upkeep: ")
	return text.left(1).to_upper() + text.substr(1)


static func _swatch(color: Color, text: String, line := false) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var box := ColorRect.new()
	box.color = color
	box.custom_minimum_size = Vector2(12, 2 if line else 12)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(box)
	row.add_child(_label(text, "Note"))
	return row


static func _heading(text: String) -> Label:
	var label := _label(text, "Heading")
	label.custom_minimum_size.y = 22
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return label


static func _label(text: String, variation: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	return label
