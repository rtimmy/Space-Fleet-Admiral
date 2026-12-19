class_name MandatesPanel
extends PanelContainer
## What the council wants and how much it trusts the Admiral. Always in view, over
## a corner of the map.

signal star_picked(star_id: int)
signal council_requested
signal battles_requested
signal readiness_requested
signal budget_requested

var _list := VBoxContainer.new()
var _cards: Array[MandateCard] = []
var _confidence := Label.new()
var _bar := ProgressBar.new()
var _battles := Button.new()
var _readiness := Button.new()


func _init() -> void:
	theme_type_variation = "Overlay"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	add_child(rows)
	var top := HBoxContainer.new()
	rows.add_child(top)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 4)
	top.add_child(titles)
	_confidence.theme_type_variation = "Value"
	titles.add_child(_confidence)
	_bar.custom_minimum_size.y = 8
	_bar.show_percentage = false
	titles.add_child(_bar)
	var button := Button.new()
	button.name = "Council"
	button.text = "Council"
	button.tooltip_text = "Meet the council and see the latest review"
	button.pressed.connect(council_requested.emit)
	top.add_child(button)
	_battles.name = "Battles"
	_battles.text = "Battles"
	_battles.tooltip_text = "Read battle reports and watch the battles"
	_battles.pressed.connect(battles_requested.emit)
	top.add_child(_battles)
	_readiness.name = "Readiness"
	_readiness.text = "Readiness"
	_readiness.tooltip_text = "Read the latest quarterly readiness report"
	_readiness.pressed.connect(readiness_requested.emit)
	top.add_child(_readiness)
	var budget := Button.new()
	budget.name = "Budget"
	budget.text = "Budget"
	budget.tooltip_text = "Where the fleet's money comes from and goes, this year and ahead"
	budget.pressed.connect(budget_requested.emit)
	top.add_child(budget)
	_list.add_theme_constant_override("separation", 5)
	rows.add_child(_list)


func show_mandates(sim: Simulation) -> void:
	var government := sim.government
	_confidence.text = "Confidence %d%s" % [
			roundi(government.confidence),
			" · relieved" if government.ending else " · on probation" if government.on_probation() else ""]
	_bar.value = government.confidence
	_battles.visible = not sim.combat.battles.is_empty()
	_readiness.visible = not sim.readiness.reports.is_empty()
	_readiness.theme_type_variation = "Primary" if sim.readiness.draft() else ""
	_bar.modulate = confidence_color(government.confidence)
	while _cards.size() < government.mandates.size():
		var card := MandateCard.new()
		card.picked.connect(_pick.bind(card))
		_list.add_child(card)
		_cards.append(card)
	for i in _cards.size():
		_cards[i].visible = i < government.mandates.size()
		if _cards[i].visible:
			_cards[i].show_mandate(sim, government.mandates[i])
	# Shrink again when there are fewer.
	reset_size.call_deferred()


func _pick(card: MandateCard) -> void:
	if card.mandate.star >= 0:
		star_picked.emit(card.mandate.star)


static func confidence_color(confidence: float) -> Color:
	if confidence < Government.PROBATION:
		return ConsoleTheme.HOSTILE
	return ConsoleTheme.STALE if confidence < 40.0 else Color.WHITE
