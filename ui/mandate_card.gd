class_name MandateCard
extends RosterCard
## One mandate: what is wanted, how it is going and when it is judged. Clicking it
## goes to the system it is about, if there is one.

const OUTCOME_COLORS := {
	Mandate.State.MET: ConsoleTheme.SURVEYED, Mandate.State.FAILED: ConsoleTheme.HOSTILE,
}

## The Admiral refused the order.
signal refused(mandate: Mandate)

## Whether the card offers to refuse an order that can be refused.
var offers_refusal := false
var mandate: Mandate
var _gauge := Gauge.new()
var _icon := MandateIcon.new()
var _refuse := Button.new()
# Pressed once: the next press refuses it.
var _sure := false


func _init() -> void:
	super()
	_name.theme_type_variation = "Category"
	_age.visible = false
	_note.visible = false
	_kind.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_gauge.custom_minimum_size.y = 6
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.add_child(_gauge)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 10)
	sides.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sides)
	sides.add_child(_icon)
	_rows.reparent(sides, false)
	_refuse.name = "Refuse"
	_refuse.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_refuse.visible = false
	_refuse.pressed.connect(_press_refuse)
	_rows.add_child(_refuse)


func show_mandate(sim: Simulation, shown: Mandate) -> void:
	if mandate != shown:
		_sure = false
	mandate = shown
	var open := mandate.state == Mandate.State.OPEN
	_name.text = mandate.type_name().to_upper()
	_icon.heading = mandate.type_name()
	_icon.tint = Color.TRANSPARENT if open else OUTCOME_COLORS[mandate.state]
	_status.text = CouncilVoice.ask(sim, mandate) if open else mandate.describe(sim)
	_note.text = mandate.needs_text() if open else ""
	_note.visible = _note.text != ""
	_kind.text = mandate.progress_text(sim)
	if open:
		_kind.text += " · end of Year %d" % mandate.deadline_year
		_kind.remove_theme_color_override("font_color")
	else:
		_kind.add_theme_color_override("font_color", OUTCOME_COLORS[mandate.state])
	_gauge.visible = open and mandate.is_counted()
	if _gauge.visible:
		_gauge.parts = mandate.steps()
		_gauge.show_value(mandate.progress(sim))
	_show_refusal(sim)
	var has_place := mandate.star >= 0
	focus_mode = Control.FOCUS_ALL if has_place else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if has_place else Control.CURSOR_ARROW
	tooltip_text = "Click to see it on the map" if has_place else ""


# How the council would vote is on the button before it is pressed for good.
func _show_refusal(sim: Simulation) -> void:
	_refuse.visible = offers_refusal and Refusals.is_open_to(sim, mandate)
	if not _refuse.visible:
		return
	var refusals := sim.government.refusals
	var bar := refusals.bar(sim, mandate)
	_refuse.disabled = bar != ""
	if bar:
		_sure = false
		_refuse.text = "Refuse the order"
		_refuse.tooltip_text = bar
		return
	var votes := refusals.votes(sim, mandate)
	var yes := votes.count(true)
	var backed := Refusals.is_backed(votes)
	var tally := "%s, %d to %d" % ["backed" if backed else "not backed", maxi(yes, votes.size() - yes), mini(yes, votes.size() - yes)]
	_refuse.text = ("Press again to refuse (%s)" if _sure else "Refuse the order (%s)") % tally
	_refuse.tooltip_text = refusal_tip(sim, mandate, votes)


static func refusal_tip(sim: Simulation, about: Mandate, votes: Array[bool]) -> String:
	var backed := Refusals.is_backed(votes)
	var hawkish := about.sponsor() == Councillor.Faction.HAWKS
	var lines: Array[String] = ["The council stands behind you and withdraws the order. It doesn't count." if backed
			else "The council votes against you. The mandate fails now and costs %d Confidence." % roundi(sim.weariness.refusal_confidence(sim, about))]
	lines.append("The %s think %s of you and the %s a little better. The state moves toward %s." % [
			"Hawks" if hawkish else "Doves", "less" if backed else "much less", "Doves" if hawkish else "Hawks",
			"Diplomacy" if hawkish else "Force"])
	lines.append("You can refuse one order a year, within %d days of getting it (until Day %d)." % [
			roundi(Refusals.DAYS), floori(about.issued + Refusals.DAYS)])
	if sim.weariness.refusal_lean(sim, about) < 0.0:
		lines.append("Sol is tired of war, so fewer councillors will stand behind you.")
	for i in votes.size():
		var member := sim.government.councillors[i]
		lines.append("%s, %s: %s" % [member.name, Councillor.FACTION_NAMES[member.faction], "for you" if votes[i] else "against you"])
	return "\n".join(lines)


func _press_refuse() -> void:
	if _sure:
		_sure = false
		refused.emit(mandate)
	else:
		_sure = true
		_refuse.text = _refuse.text.replace("Refuse the order", "Press again to refuse")


func _restyle() -> void:
	theme_type_variation = "CardHover" if _hovered and mandate and mandate.star >= 0 else "Card"
