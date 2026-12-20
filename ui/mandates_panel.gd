class_name MandatesPanel
extends PanelContainer
## What the council wants and how much it trusts the Admiral. Always in view, over
## a corner of the map.

signal star_picked(star_id: int)
signal council_requested
signal battles_requested
signal readiness_requested
signal budget_requested
## The Admiral decided what to do about an incident.
signal incident_decided(incident: Rivals.Incident, choice: Rivals.Choice)

var _incidents := VBoxContainer.new()
var _shown_incidents := ""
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
	_incidents.add_theme_constant_override("separation", 5)
	rows.add_child(_incidents)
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
	_show_incidents(sim)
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


# A card for each incident waiting for the Admiral's decision, with the choices.
func _show_incidents(sim: Simulation) -> void:
	var open: Array[Rivals.Incident] = sim.rivals.open_incidents() if sim.rivals else []
	var key := ",".join(open.map(func(i: Rivals.Incident) -> String: return str(i.get_instance_id())))
	if key == _shown_incidents:
		for i in open.size():
			_incidents.get_child(i).get_child(0).get_child(1).text = _days_left(sim, open[i])
		return
	_shown_incidents = key
	for child in _incidents.get_children():
		_incidents.remove_child(child)
		child.queue_free()
	for incident in open:
		var card := PanelContainer.new()
		card.theme_type_variation = "Card"
		var rows := VBoxContainer.new()
		rows.add_theme_constant_override("separation", 4)
		card.add_child(rows)
		var title := Label.new()
		title.theme_type_variation = "Heading"
		title.text = "INCIDENT WITH %s" % incident.rival.name.trim_prefix("the ").to_upper()
		title.add_theme_color_override("font_color", ConsoleTheme.HOSTILE)
		rows.add_child(title)
		var left := Label.new()
		left.theme_type_variation = "Note"
		left.text = _days_left(sim, incident)
		rows.add_child(left)
		var text := Label.new()
		text.theme_type_variation = "Value"
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.custom_minimum_size.x = 280
		text.text = incident.text()
		rows.add_child(text)
		var buttons := GridContainer.new()
		buttons.columns = 2
		rows.add_child(buttons)
		for choice: Rivals.Choice in [Rivals.Choice.STAND_BY, Rivals.Choice.REPRIMAND, Rivals.Choice.RELIEVE,
				Rivals.Choice.COVER_UP]:
			var button := Button.new()
			button.text = Rivals.CHOICE_NAMES[choice]
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.tooltip_text = CHOICE_TIPS[choice]
			button.pressed.connect(func() -> void: incident_decided.emit(incident, choice))
			buttons.add_child(button)
		_incidents.add_child(card)


const CHOICE_TIPS := {
	Rivals.Choice.STAND_BY: "Hawks approve, Doves don't. The captain is grateful, and the rival holds a grudge.",
	Rivals.Choice.REPRIMAND: "Doves approve, Hawks don't. The rival may step back. A proud captain may resign.",
	Rivals.Choice.RELIEVE: ("Doves approve more, Hawks mind more. The captain goes ashore when the ship reaches Sol. "
			+ "The rival is likelier to step back. A proud captain may resign."),
	Rivals.Choice.COVER_UP: ("Nothing happens now. Even odds the rival's own account comes out: then everyone thinks "
			+ "worse of you, and Doves count it twice at the review."),
}


static func _days_left(sim: Simulation, incident: Rivals.Incident) -> String:
	var days := maxi(0, ceili(incident.deadline - sim.now))
	return "Decide within %d day%s, or the fleet takes silence as standing by the captain" % [days, "" if days == 1 else "s"]


func _pick(card: MandateCard) -> void:
	if card.mandate.star >= 0:
		star_picked.emit(card.mandate.star)


static func confidence_color(confidence: float) -> Color:
	if confidence < Government.PROBATION:
		return ConsoleTheme.HOSTILE
	return ConsoleTheme.STALE if confidence < 40.0 else Color.WHITE
