class_name DropBox
extends PanelContainer
## Somewhere on the personnel screen that officers can be dropped: a ship, a course or ashore.
## While one is dragged it shows whether it can take them.

const FIT_COLORS: Array[Color] = [ConsoleTheme.HOSTILE, ConsoleTheme.STALE, ConsoleTheme.INK, ConsoleTheme.SURVEYED]

signal dropped(officer: Officer)
## An officer is held over it: what dropping them would do, or why they can't be.
signal hinted(text: String, allowed: bool)

## A Ship, an Officer.Skill or null for ashore.
var target: Variant
var body := VBoxContainer.new()
## A line that says how well the officer being dragged suits this, or null.
var line: Label

var _sim: Simulation
var _dragged: Officer
var _line_text := ""


func _init(sim: Simulation, its_target: Variant) -> void:
	_sim = sim
	target = its_target
	body.add_theme_constant_override("separation", 5)
	body.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(body)
	_restyle(ConsoleTheme.LINE)


func _restyle(edge: Color, fill := Color(ConsoleTheme.FIELD_COLORS[1], 0.45), width := 1) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(width)
	box.set_corner_radius_all(4)
	# The contents stay put as the border changes.
	box.set_content_margin_all(7)
	add_theme_stylebox_override("panel", box)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		var held: Variant = get_viewport().gui_get_drag_data()
		if not held is Officer:
			return
		_dragged = held
		if PostingMoves.bar(_sim, _dragged, target) == "":
			_restyle(ConsoleTheme.SURVEYED, Color(ConsoleTheme.SURVEYED, 0.08))
			_show_suits()
		else:
			modulate.a = 0.45
	elif what == NOTIFICATION_DRAG_END and _dragged:
		_dragged = null
		modulate.a = 1.0
		_restyle(ConsoleTheme.LINE)
		if _line_text:
			line.text = _line_text
			line.remove_theme_color_override("font_color")
			_line_text = ""
	elif what == NOTIFICATION_MOUSE_EXIT and _dragged and modulate.a == 1.0:
		_restyle(ConsoleTheme.SURVEYED, Color(ConsoleTheme.SURVEYED, 0.08))


func _show_suits() -> void:
	if line == null:
		return
	_line_text = line.text
	if target is Ship:
		var fit := _dragged.fit((target as Ship).role, true)
		line.text = "%s fit" % Officer.FIT_NAMES[fit]
		line.add_theme_color_override("font_color", FIT_COLORS[fit])
	else:
		line.text += "  %d → %d" % [_dragged.skills[target], _dragged.skills[target] + 1]


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	if not data is Officer:
		return false
	var bar := PostingMoves.bar(_sim, data, target)
	hinted.emit(bar if bar else what_it_does(_sim, data, target), bar == "")
	if bar == "":
		_restyle(ConsoleTheme.FRIENDLY, Color(ConsoleTheme.FRIENDLY, 0.16), 2)
	return bar == ""


func _drop_data(_at: Vector2, data: Variant) -> void:
	dropped.emit(data)


## What dropping an officer on a target does, in one line.
static func what_it_does(sim: Simulation, officer: Officer, its_target: Variant) -> String:
	var recruited := "Recruit %s and " % officer.name if sim.roster.candidates.has(officer) else ""
	var text: String
	if its_target is Ship:
		var ship: Ship = its_target
		text = "%s command of %s to %s · %s fit" % ["give" if recruited else "Give", ship.name, "them" if recruited else officer.name,
				Officer.FIT_NAMES[officer.fit(ship.role, true)].to_lower()]
		var before := sim.roster.captain_of(ship)
		if before:
			text += " · %s goes ashore" % before.name
	elif its_target == null:
		return "Recruit %s, to wait at Sol" % officer.name if recruited else "Put %s ashore at Sol" % officer.name
	else:
		var level := officer.skills[its_target]
		text = "%s %s on a course: %s %d → %d in %d days" % ["send" if recruited else "Send", "them" if recruited else officer.name,
				Officer.SKILL_NAMES[its_target], level, level + 1, Roster.COURSE_DAYS]
	return recruited + text
