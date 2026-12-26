class_name MandateCard
extends RosterCard
## One mandate: what is wanted, how it is going and when it is judged. Clicking it
## goes to the system it is about, if there is one.

const OUTCOME_COLORS := {
	Mandate.State.MET: ConsoleTheme.SURVEYED, Mandate.State.FAILED: ConsoleTheme.HOSTILE,
}

var mandate: Mandate
var _gauge := Gauge.new()
var _icon := MandateIcon.new()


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


func show_mandate(sim: Simulation, shown: Mandate) -> void:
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
	var has_place := mandate.star >= 0
	focus_mode = Control.FOCUS_ALL if has_place else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if has_place else Control.CURSOR_ARROW
	tooltip_text = "Click to see it on the map" if has_place else ""


func _restyle() -> void:
	theme_type_variation = "CardHover" if _hovered and mandate and mandate.star >= 0 else "Card"
