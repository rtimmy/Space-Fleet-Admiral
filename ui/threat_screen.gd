class_name ThreatScreen
extends ColorRect
## The Director of Fleet Intelligence's yearly threat assessment. While it is a draft the
## Admiral can raise or lower each rival's threat level by one step; it goes to the council
## with the fourth-quarter readiness report.

signal closed

const LEVEL_COLORS: Array[Color] = [ConsoleTheme.SURVEYED, ConsoleTheme.INK, ConsoleTheme.STALE, ConsoleTheme.HOSTILE,
		ConsoleTheme.HOSTILE]
const EMBLEM := 64
const SHADE_TIP := ("Raise or lower the level the council sees by one step. The Director's own rating stays on "
		+ "record.\nRaised: found out at the next review half the time if the rival climbs no higher than the "
		+ "Director's level predicts. Industrialists count it twice.\nLowered: found out whenever the rival climbs "
		+ "past what you sent. Hawks count it twice.")

var assessment: Intel.Assessment

var _room := CouncilRoom.new()
var _title := ReadinessScreen._label("", "Title")
var _close := Button.new()
var _body := VBoxContainer.new()
var _scroll := ScrollContainer.new()
var _sim: Simulation


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_room)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 12)
	frame.add_child(rows)
	var top := HBoxContainer.new()
	rows.add_child(top)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_close.name = "Close"
	_close.pressed.connect(close)
	top.add_child(_close)
	_scroll.custom_minimum_size = Vector2(900, 600)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rows.add_child(_scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_right", 16)
	_scroll.add_child(margin)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	margin.add_child(_body)


func open(sim: Simulation, shown: Intel.Assessment) -> void:
	assessment = shown
	show_assessment(sim)
	_scroll.scroll_vertical = 0
	visible = true
	_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func show_assessment(sim: Simulation) -> void:
	_sim = sim
	_room.show_government(sim.government)
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	var draft := not assessment.approved
	_title.text = "THREAT ASSESSMENT · YEAR %d" % (assessment.year + 1)
	_close.text = "Back to the readiness report" if draft else "Close"
	if draft:
		_body.add_child(ReadinessScreen._label(("Drafted by %s, Director of Fleet Intelligence, from what headquarters "
				+ "had heard by Day %d. It goes to the council when you approve the fourth-quarter readiness report. "
				+ "Before then you can raise or lower each rival's threat level by one step. If what the rival does "
				+ "next year contradicts the level you sent, the council may find out at the review.")
				% [sim.intel.director, assessment.day], "Value"))
	else:
		_body.add_child(ReadinessScreen._label("Drafted by %s, Director of Fleet Intelligence, on Day %d, and sent to the council with the readiness report."
				% [sim.intel.director, assessment.day], "Value"))
	for estimate in assessment.estimates:
		_body.add_child(_rival_card(estimate, draft))
	_body.add_child(ReadinessScreen._heading("THE DIRECTOR RECOMMENDS"))
	_body.add_child(ReadinessScreen._label(assessment.recommendation, "Value"))


func _rival_card(estimate: Intel.Estimate, draft: bool) -> Control:
	var card := PanelContainer.new()
	card.theme_type_variation = "Card"
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 14)
	card.add_child(sides)
	sides.add_child(Emblem.of_rival(estimate.rival, EMBLEM))
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 4)
	sides.add_child(rows)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	rows.add_child(top)
	var name := ReadinessScreen._label(estimate.rival.name.trim_prefix("the ").to_upper(), "Category")
	name.add_theme_color_override("font_color", Rivals.color(estimate.rival))
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name)
	name.autowrap_mode = TextServer.AUTOWRAP_OFF
	var threat := ReadinessScreen._label("Threat:", "Note")
	threat.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(threat)
	var level := ReadinessScreen._label(Intel.LEVEL_NAMES[estimate.level], "Value")
	level.autowrap_mode = TextServer.AUTOWRAP_OFF
	level.add_theme_color_override("font_color", LEVEL_COLORS[estimate.level])
	var steps := Pips.new(Intel.LEVEL_NAMES.size(), Vector2(16, 9))
	steps.show_count(estimate.level + 1, LEVEL_COLORS[estimate.level])
	top.add_child(steps)
	level.custom_minimum_size.x = 96
	top.add_child(level)
	if draft:
		for change: int in [-1, 1]:
			var button := Button.new()
			button.text = "▼" if change < 0 else "▲"
			button.tooltip_text = SHADE_TIP
			var limit := estimate.director_level + change
			button.disabled = (estimate.level == limit or limit < Intel.Level.LOW or limit > Intel.Level.CRITICAL)
			button.pressed.connect(func() -> void:
				_sim.intel.shade(estimate, change)
				show_assessment(_sim))
			top.add_child(button)
	if estimate.shaded() != 0:
		var note := ReadinessScreen._label("The Director rated it %s. %s" % [Intel.LEVEL_NAMES[estimate.director_level],
				"The council found out at the review." if estimate.found_out else
				"You %s it." % ("raised" if estimate.shaded() > 0 else "lowered")], "Note")
		note.add_theme_color_override("font_color", ConsoleTheme.HOSTILE if estimate.found_out else ConsoleTheme.STALE)
		rows.add_child(note)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 3)
	rows.add_child(grid)
	var facts: Array[Array] = [
		["Fleet", estimate.fleet_text(), false, _fleet(estimate)],
		["Our frigates", "%d in service now" % Mandate.frigates(_sim), false, _ours(estimate)],
		["Intention", estimate.intention_text()],
		["Trust in us", estimate.trust_text(), false, _scale(estimate.trust_band, Rival.TRUST_WORDS.size())],
		["Our resolve", estimate.resolve_text(), false, _scale(estimate.resolve_band, Credibility.WORDS.size())],
		["Values", estimate.values_text()],
	]
	if estimate.effort > Intel.Effort.NONE:
		facts.push_front(["Agents", "A %s intelligence effort last year" % Intel.EFFORT_NAMES[estimate.effort].to_lower()])
	for i in estimate.activity.size():
		facts.append(["This year" if i == 0 else "", estimate.activity[i]])
	facts.append(["Next year", estimate.forecast()])
	if estimate.record != "":
		facts.append(["Track record", estimate.record])
	# Gaps in what headquarters can see, dimmed.
	for i in estimate.gaps.size():
		facts.append(["Gaps" if i == 0 else "", estimate.gaps[i], true])
	for fact in facts:
		var key := ReadinessScreen._label(fact[0], "Note")
		key.custom_minimum_size.x = 110
		key.autowrap_mode = TextServer.AUTOWRAP_OFF
		grid.add_child(key)
		var words := _sureness(fact[1])
		var value := ReadinessScreen._label(words[0], "Value")
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if fact.size() > 2 and fact[2]:
			value.add_theme_color_override("font_color", ConsoleTheme.DIM)
		if fact.size() < 4 and words[1] < 0:
			value.custom_minimum_size.x = 600
			grid.add_child(value)
			continue
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		line.custom_minimum_size.x = 600
		if fact.size() > 3:
			line.add_child(fact[3])
		line.add_child(value)
		if words[1] >= 0:
			value.size_flags_horizontal = Control.SIZE_FILL
			value.custom_minimum_size.x = 230 if fact.size() < 4 else maxf(170.0, 230.0 - (fact[3] as Control).custom_minimum_size.x - 10.0)
			line.tooltip_text = "The staff have %s confidence in this" % Intel.SURE_NAMES[words[1]]
			var sure := ReadinessScreen._label("Confidence", "Note")
			sure.autowrap_mode = TextServer.AUTOWRAP_OFF
			line.add_child(sure)
			var dots := Pips.new(Intel.SURE_NAMES.size(), Vector2(7, 7))
			dots.name = "Sure"
			dots.show_count(words[1] + 1)
			line.add_child(dots)
		grid.add_child(line)
	return card


# The words of an estimate, and how sure the staff are of it, or -1.
static func _sureness(text: String) -> Array:
	for i in Intel.SURE_NAMES.size():
		var ending := " · %s confidence" % Intel.SURE_NAMES[i]
		if text.ends_with(ending):
			return [text.trim_suffix(ending), i]
	return [text, -1]


static func _scale(band: int, steps: int) -> Pips:
	var pips := Pips.new(steps, Vector2(16, 9))
	pips.show_count(band + 1)
	return pips


# Its warships and our frigates are drawn at the same size, one square each, so they can be compared.
func _cell(estimate: Intel.Estimate) -> Vector2:
	var most := maxi(1, maxi(estimate.fleet_high, Mandate.frigates(_sim)))
	return Vector2(clampf(260.0 / most - Pips.GAP, 2.0, 12.0), 11.0)


func _fleet(estimate: Intel.Estimate) -> Pips:
	var pips := Pips.new(estimate.fleet_high, _cell(estimate))
	pips.name = "Fleet"
	pips.show_count(estimate.fleet_low, Rivals.color(estimate.rival), estimate.fleet_high)
	return pips


func _ours(estimate: Intel.Estimate) -> Pips:
	var ours := Mandate.frigates(_sim)
	var pips := Pips.new(ours, _cell(estimate))
	pips.name = "Ours"
	pips.show_count(ours, ConsoleTheme.FRIENDLY)
	return pips
