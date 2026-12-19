class_name ReadinessScreen
extends ColorRect
## The quarterly readiness report. A draft can be changed before the Admiral approves it
## and briefs the council: any rating can be reported differently and any problem left
## out. An approved report is shown as it was briefed.

signal approved
signal closed

const RATING_COLORS: Array[Color] = [
	ConsoleTheme.STALE, ConsoleTheme.SURVEYED, ConsoleTheme.SURVEYED, ConsoleTheme.STALE, ConsoleTheme.HOSTILE,
	ConsoleTheme.DIM,
]

var report: Readiness.Report

var _title := _label("", "Title")
var _approve := Button.new()
var _close := Button.new()
var _body := VBoxContainer.new()
var _scroll := ScrollContainer.new()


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
	rows.add_theme_constant_override("separation", 12)
	frame.add_child(rows)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	rows.add_child(top)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_approve.name = "Approve"
	_approve.text = "Approve and brief the council"
	_approve.theme_type_variation = "Primary"
	_approve.pressed.connect(func() -> void: approved.emit())
	top.add_child(_approve)
	_close.name = "Close"
	_close.pressed.connect(close)
	top.add_child(_close)

	_scroll.custom_minimum_size = Vector2(980, 600)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rows.add_child(_scroll)
	# Room for the scroll bar beside the rating menus.
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_right", 16)
	_scroll.add_child(margin)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 5)
	margin.add_child(_body)


func open(sim: Simulation, shown: Readiness.Report) -> void:
	report = shown
	show_report(sim)
	_scroll.scroll_vertical = 0
	visible = true
	(_approve if _approve.visible else _close).grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func show_report(sim: Simulation) -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	var draft := not report.approved
	_title.text = "READINESS REPORT · %s" % report.title().to_upper()
	_approve.visible = draft
	_close.text = "Later" if draft else "Close"
	_close.tooltip_text = "The clock stays stopped until you approve the report" if draft else ""
	if draft:
		_body.add_child(_label(("Your staff drafted this from what headquarters knows on Day %d, reporting the worse "
				+ "of their rating and the commander's. You can report any ship differently or leave a problem out. "
				+ "Nobody can tell at the briefing, but news that contradicts the report will come out, and the "
				+ "council counts it at the annual review.")
				% report.day, "Value"))
	else:
		_body.add_child(_label("Briefed to the council. Drafted on Day %d." % report.day, "Value"))

	_body.add_child(_heading("FORCE ELEMENTS"))
	_body.add_child(_column_headings(draft))
	var in_squadron := {}
	for entry in report.entries:
		if entry.is_squadron():
			for id in entry.members:
				in_squadron[id] = true
		_body.add_child(_entry_row(sim, entry, draft, in_squadron.has(entry.ship) and not entry.is_squadron()))

	var changes := report.entries.filter(func(e: Readiness.Entry) -> bool: return e.change != 0)
	if not changes.is_empty():
		_body.add_child(_heading("COMMANDERS' CHANGES TO THEIR OWN RATINGS"))
		for entry: Readiness.Entry in changes:
			var captain := sim.roster.officers[entry.captain_id]
			_body.add_child(_label("%s, %s: %s to %s. “%s”" % [captain.titled_name(),
					entry.name if entry.is_squadron() else sim.ships[entry.ship].name,
					"lowered" if entry.change > 0 else "raised", Readiness.rating_name(entry.captain.overall()),
					entry.reason], "Value"))

	_body.add_child(_heading("PROBLEMS"))
	if report.issues.is_empty():
		_body.add_child(_label("None that headquarters knows of.", "Note"))
	for issue in report.issues:
		_body.add_child(_issue_row(sim, issue, draft))

	if not report.commitments.is_empty():
		_body.add_child(_heading("COMMITMENTS"))
		for commitment in report.commitments:
			_body.add_child(_commitment_row(commitment))

	_body.add_child(_heading("SUPPORT"))
	for line in report.support:
		_body.add_child(_label(line, "Value"))

	_body.add_child(_heading("LOSSES AND DAMAGE"))
	if report.losses.is_empty():
		_body.add_child(_label("No ship was lost or damaged this quarter, as far as headquarters has heard.", "Note"))
	for line in report.losses:
		_body.add_child(_label(line, "Value"))
	if report.crew_killed:
		_body.add_child(_label("Crew killed this quarter: %d." % report.crew_killed, "Value"))


# A ship in a squadron is set in under the squadron's own line.
func _entry_row(sim: Simulation, entry: Readiness.Entry, draft: bool, indented: bool) -> Control:
	var ship := sim.ships[entry.ship]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var name_label := _label(entry.name if entry.is_squadron() else ("    " if indented else "") + ship.name, "ShipName")
	name_label.custom_minimum_size.x = 210
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(name_label)
	var role := _label("%d frigates" % entry.members.size() if entry.is_squadron() else ship.role.capitalize(), "Note")
	role.custom_minimum_size.x = 80
	if entry.is_squadron():
		var leader := sim.roster.captain_of(ship)
		role.tooltip_text = ("Led by %s. Rated from its ships: in each area, the best rating two-thirds of them "
				+ "meet, and no more than one step better than the worst.") % (
				leader.titled_name() if leader else "a first officer")
		if leader == null or leader.rank < Readiness.LEADER_RANK:
			role.tooltip_text += " Without a Captain or above in the lead, no better than C2 in personnel."
		role.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(role)

	var staff := entry.staff_overall()
	var rating := _label("%s %s" % [Readiness.rating_name(staff), Readiness.RATING_NAMES[staff]], "Value")
	rating.custom_minimum_size.x = 210
	rating.autowrap_mode = TextServer.AUTOWRAP_OFF
	rating.add_theme_color_override("font_color", RATING_COLORS[staff])
	rating.tooltip_text = "Your staff's rating, from what headquarters knows"
	rating.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(rating)
	var detail := entry.staff.text() if not entry.staff.in_yard else ""
	if entry.staff_overall() == Readiness.UNKNOWN:
		detail = "Not heard from in %d days" % entry.age
	elif entry.is_stale():
		detail += "  · %d days old" % entry.age
	var areas := _label(detail, "Note")
	areas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	areas.custom_minimum_size.x = 140
	areas.tooltip_text = "Personnel, supply, equipment and training, from 1 (ready) to 4 (not ready)"
	areas.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(areas)

	var own := _label(Readiness.rating_name(entry.captain.overall()) if entry.captain else "None", "Note")
	own.custom_minimum_size.x = 150
	if entry.captain:
		own.add_theme_color_override("font_color", RATING_COLORS[entry.captain.overall()])
		own.tooltip_text = "How %s's commander rates it: %s" % [
				"the squadron" if entry.is_squadron() else "the ship", entry.captain.text()]
	else:
		own.tooltip_text = "No commander has rated it"
	own.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(own)

	if draft:
		var pick := OptionButton.new()
		pick.custom_minimum_size.x = 120
		pick.tooltip_text = "What you tell the council"
		for value in range(1, Readiness.IN_YARD + 1):
			pick.add_item("Report %s" % Readiness.rating_name(value), value)
		if staff == Readiness.UNKNOWN:
			pick.add_item("Report C?", Readiness.UNKNOWN)
		pick.select(pick.get_item_index(entry.reported))
		pick.item_selected.connect(func(index: int) -> void: entry.reported = pick.get_item_id(index))
		row.add_child(pick)
	else:
		var told := _label("Reported %s" % Readiness.rating_name(entry.reported), "Note")
		told.custom_minimum_size.x = 120
		if entry.reported != staff:
			told.add_theme_color_override("font_color", ConsoleTheme.STALE)
		row.add_child(told)
	return row


# Headings over the force element columns; the widths match _entry_row.
func _column_headings(draft: bool) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var columns := [["Element", 210, ""], ["Type", 80, ""],
			["Staff's rating", 210, "Your staff's rating, from what headquarters knows"],
			["By area", 140, "Personnel, supply, equipment and training, from 1 (ready) to 4 (not ready)"],
			["Commander's rating", 150, "How the ship's captain, or the squadron's leader, rates it"],
			["Your report" if draft else "Reported", 120, "What you tell the council"]]
	for column in columns:
		var heading := _label(column[0], "Note")
		heading.custom_minimum_size.x = column[1]
		heading.autowrap_mode = TextServer.AUTOWRAP_OFF
		heading.add_theme_color_override("font_color", ConsoleTheme.CHROME)
		if column[0] == "By area":
			heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if column[2] != "":
			heading.tooltip_text = column[2]
			heading.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(heading)
	return row


func _issue_row(sim: Simulation, issue: Readiness.Issue, draft: bool) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var pick: OptionButton
	var include: CheckBox
	if draft:
		include = CheckBox.new()
		include.button_pressed = not issue.left_out
		include.tooltip_text = "Untick to leave it out of the report"
		include.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(include)
		if issue.commitment == null:
			pick = OptionButton.new()
			pick.tooltip_text = ("Promise the council a fix by a report day. Delivered on time it counts for you at "
					+ "the annual review; missed, it counts against you.")
			pick.add_item("No commitment", 0)
			for day in Readiness.due_choices(report, issue):
				pick.add_item("Fix by Day %d" % day, day)
			pick.select(pick.get_item_index(issue.due))
			pick.disabled = issue.left_out
			pick.item_selected.connect(func(index: int) -> void: issue.due = pick.get_item_id(index))
		include.toggled.connect(func(on: bool) -> void:
			issue.left_out = not on
			if pick:
				pick.disabled = not on
				if not on:
					issue.due = 0
					pick.select(0))
	var lines := VBoxContainer.new()
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 1)
	row.add_child(lines)
	var text := _label(issue.text + (" (left out)" if issue.left_out and not draft else ""), "Value")
	if issue.left_out and not draft:
		text.add_theme_color_override("font_color", ConsoleTheme.STALE)
	lines.add_child(text)
	lines.add_child(_label(issue.cause, "Note"))
	if issue.commitment:
		lines.add_child(_label("Committed: %s By Day %d." % [issue.commitment.fix, issue.commitment.due], "Note"))
	elif issue.fix and (draft or issue.due == 0):
		var estimate := "Staff's fix: %s About %d days until headquarters hears it is done" % [issue.fix, issue.estimate]
		if issue.cost > 0.0:
			estimate += ", costing %.1f" % issue.cost
		lines.add_child(_label(estimate + ".", "Note"))
	if issue.grant:
		var answer := _label("The council %s %.1f, %s, on Day %d." % ["granted" if issue.grant.granted else "refused",
				issue.grant.amount, issue.grant.tally(), roundi(issue.grant.day)], "Note")
		answer.add_theme_color_override("font_color",
				ConsoleTheme.SURVEYED if issue.grant.granted else ConsoleTheme.HOSTILE)
		lines.add_child(answer)
	elif draft and issue.cost > 0.0:
		var ask := CheckBox.new()
		ask.text = "Ask the council for %.1f" % issue.cost
		ask.button_pressed = issue.ask
		ask.disabled = issue.left_out
		ask.tooltip_text = _vote_forecast(sim, issue)
		ask.toggled.connect(func(on: bool) -> void: issue.ask = on)
		lines.add_child(ask)
		include.toggled.connect(func(on: bool) -> void:
			ask.disabled = not on
			if not on:
				ask.button_pressed = false)
	if pick:
		pick.custom_minimum_size.x = 170
		pick.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(pick)
	return row


# How the council would vote at the briefing, seat by seat.
func _vote_forecast(sim: Simulation, issue: Readiness.Issue) -> String:
	var votes := sim.readiness.votes(sim, issue)
	var yes := votes.count(true)
	var lines: Array[String] = ["The council votes at the briefing. Money granted comes out of next year's budget; "
			+ "a refusal costs nothing.",
			"As things stand: %d for, %d against, so it would be %s." % [
			yes, votes.size() - yes, "granted" if yes * 2 > votes.size() else "refused"]]
	for i in votes.size():
		var member := sim.government.councillors[i]
		lines.append("%s (%s, %s): %s" % [member.name, Councillor.FACTION_NAMES[member.faction],
				Councillor.BAND_NAMES[member.band()], "for" if votes[i] else "against"])
	return "\n".join(lines)


func _commitment_row(commitment: Readiness.Commitment) -> Control:
	var state := ""
	var color := ConsoleTheme.INK
	match commitment.state:
		Readiness.Kept.OPEN:
			state = "Due Day %d" % commitment.due
		Readiness.Kept.MET:
			state = "Met on Day %d" % roundi(commitment.settled)
			color = ConsoleTheme.SURVEYED
		Readiness.Kept.MISSED:
			state = "Missed: %s" % commitment.why
			color = ConsoleTheme.HOSTILE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var fix := _label(commitment.fix, "Value")
	fix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(fix)
	var status := _label(state, "Note")
	status.custom_minimum_size.x = 260
	status.add_theme_color_override("font_color", color)
	row.add_child(status)
	return row


static func _heading(text: String) -> Label:
	var label := _label(text, "Heading")
	label.custom_minimum_size.y = 24
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return label


static func _label(text: String, variation: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label
