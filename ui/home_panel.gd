class_name HomePanel
extends VBoxContainer
## How the home world is doing, and what the fleet has to spend.

signal build_requested(role: String)
signal council_asked
## The line about ships under construction was clicked.
signal yard_pressed
## The budget bar was clicked.
signal budget_requested

const BUILD_ORDER: Array[String] = ["survey", "cargo", "frigate", "colony", "envoy", "transport", "tanker"]
const BUILD_NAMES := {
	"survey": "Survey ship", "cargo": "Cargo transport", "frigate": "Frigate", "colony": "Colony ship",
	"envoy": "Envoy ship", "transport": "Troop transport", "tanker": "Tanker",
}
const CONDITION_COLORS: Array[Color] = [
	Color("ff4d4d"), Color("ff8a5c"), Color("ffb347"), Color("cfe6ff"), Color("6dffa0"),
]
const MOODS: Array[String] = [
	"Riots. The government may fall.", "Rationing and protests.", "Prices rise and the news turns anxious.",
	"Needs are met.", "Growth, confidence and full reserves.",
]

@onready var _condition: Label = %Condition
@onready var _trend: Label = %Trend
@onready var _reason: Label = %Reason
@onready var _upkeep: ProgressBar = %UpkeepBar
@onready var _budget: Label = %BudgetNote
@onready var _council: Button = %AskCouncil
@onready var _build: MenuButton = %Build
@onready var _yard: Button = %Yard
var _money := MoneyBar.new()
## What upkeep takes of the O&M money, this year and next.
var _now := Gauge.new()
var _next := Gauge.new()
var _now_share := Label.new()
var _next_share := Label.new()
var _shares := GridContainer.new()


func _ready() -> void:
	_council.pressed.connect(council_asked.emit)
	_yard.pressed.connect(yard_pressed.emit)
	# The money bar takes the place of the plain upkeep bar.
	_money.custom_minimum_size.y = 12
	_money.pressed.connect(budget_requested.emit)
	_upkeep.add_sibling(_money)
	_upkeep.visible = false
	_shares.columns = 3
	_shares.add_theme_constant_override("h_separation", 8)
	_shares.add_theme_constant_override("v_separation", 2)
	_money.add_sibling(_shares)
	for row: Array in [["Upkeep", _now, _now_share], ["Next year", _next, _next_share]]:
		var title := Label.new()
		title.text = row[0]
		title.theme_type_variation = "Note"
		var share: Label = row[2]
		share.theme_type_variation = "Note"
		share.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var bar: Gauge = row[1]
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for part: Control in [title, bar, share]:
			part.mouse_filter = Control.MOUSE_FILTER_STOP
			_shares.add_child(part)
	for role in BUILD_ORDER:
		_build.get_popup().add_item("")
	_build.get_popup().index_pressed.connect(
			func(index: int) -> void: build_requested.emit(BUILD_ORDER[index]))


## Draws the eye to the button that builds ships.
func point_out_building() -> void:
	if is_inside_tree():
		var pulse := _build.create_tween().set_loops(3)
		pulse.tween_property(_build, "modulate", Color(1.9, 1.9, 1.9), 0.15)
		pulse.tween_property(_build, "modulate", Color.WHITE, 0.25)


func show_home(sim: Simulation) -> void:
	var economy := sim.economy
	_condition.text = Economy.CONDITION_NAMES[economy.condition]
	_condition.add_theme_color_override("font_color", CONDITION_COLORS[economy.condition])
	_condition.tooltip_text = MOODS[economy.condition]
	var ahead := economy.condition_ahead(sim.now)
	_trend.visible = ahead != economy.condition
	_trend.text = "%s toward %s" % [
			"improving" if ahead > economy.condition else "slipping", Economy.CONDITION_NAMES[ahead]]
	_trend.add_theme_color_override("font_color", CONDITION_COLORS[ahead])
	_reason.text = economy.condition_reason(sim.now)
	_show_budget(sim, economy)
	_show_yard(sim, economy)


func _show_budget(sim: Simulation, economy: Economy) -> void:
	var share := economy.upkeep / (economy.budget * economy.split[Economy.Priority.OM] / 100.0)
	var planned := 0.0
	for amount: float in economy.planned_this_year().values():
		planned += amount
	_money.show_year(economy.this_year(), economy.funds, economy.shortfall, planned, economy.om_funds)
	_council.visible = economy.shortfall > 0.0
	var ahead := economy.projection(sim, 1)[0]
	var next := ahead.total_upkeep() / maxf(ahead.budget * ahead.split[Economy.Priority.OM] / 100.0, 0.01)
	_show_shares(share, next)
	if economy.shortfall > 0.0:
		_budget.text = ("Upkeep is %.1f more than the fleet can pay. Lay up ships at Sol, or ask the council "
				+ "to cover it from next year's budget, which costs %d Confidence.") % [
						economy.shortfall, Government.BAILOUT_COST]
		return
	_budget.text = "%.1f left for repairs · %.1f to build with" % [economy.om_funds, economy.funds]
	_budget.tooltip_text = "Click the bar for the full budget"


# Both bars run to the same length, so that the line at all of the money falls in the same place.
func _show_shares(share: float, next: float) -> void:
	var longest := maxf(1.25, maxf(share, next))
	for row: Array in [[_now, _now_share, share, "Upkeep takes %d%% of this year's O&M money."],
			[_next, _next_share, next, "Next year, under your request, upkeep would take about %d%% of the O&M money."]]:
		var bar: Gauge = row[0]
		var percent := roundi(row[2] * 100.0)
		var color := ConsoleTheme.HOSTILE if percent > 100 else ConsoleTheme.STALE if percent > 80 else ConsoleTheme.CHROME
		bar.fill = color
		bar.limits.assign([1.0 / longest])
		bar.show_value(row[2] / longest)
		row[1].text = "%d%%" % percent
		row[1].add_theme_color_override("font_color", ConsoleTheme.DIM if percent <= 80 else color)
		var tip: String = row[3] % percent + " The line marks all of it: past that, the fleet can't pay its way."
		bar.tooltip_text = tip
		row[1].tooltip_text = tip


func _show_yard(sim: Simulation, economy: Economy) -> void:
	var any := false
	var menu := _build.get_popup()
	for i in BUILD_ORDER.size():
		var role: String = BUILD_ORDER[i]
		menu.set_item_text(i, "%s · cost %s · %d days" % [BUILD_NAMES[role], String.num(economy.cost(role), 1),
				economy.build_days(role)])
		menu.set_item_disabled(i, not economy.can_build(BUILD_ORDER[i]))
		any = any or economy.can_build(BUILD_ORDER[i])
	_build.disabled = not any
	var orders := economy.building()
	_yard.visible = not orders.is_empty()
	if not orders.is_empty():
		_yard.text = "%d building · %s%s in %s" % [orders.size(),
				"" if orders.size() == 1 else "next: ", orders[0].ship_name, orders[0].time_left(sim.now)]
