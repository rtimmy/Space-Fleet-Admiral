class_name ReadinessScreen
extends ColorRect
## The quarterly readiness report. A draft can be changed before the Admiral approves it
## and briefs the council: any rating can be reported differently and any problem left
## out. Only what needs a look is listed, until the player asks for every ship. An approved
## report is shown as it was briefed. It lies over the council's room, where
## the briefing takes place.

signal approved
signal closed
signal threats_requested

const RATING_COLORS: Array[Color] = [
	ConsoleTheme.STALE, ConsoleTheme.SURVEYED, ConsoleTheme.SURVEYED, ConsoleTheme.STALE, ConsoleTheme.HOSTILE,
	ConsoleTheme.DIM,
]

var report: Readiness.Report

var _room := CouncilRoom.new()
var _title := _label("", "Title")
var _approve := Button.new()
var _close := Button.new()
var _body := VBoxContainer.new()
var _scroll := ScrollContainer.new()
## The annual readiness request, on a fourth-quarter report. Rebuilt alone as the dials
## move, so the report keeps its place.
var _request := VBoxContainer.new()
var _sim: Simulation
# Every ship is listed, not only the exceptions.
var _shows_all := false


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
	_request.add_theme_constant_override("separation", 5)


func open(sim: Simulation, shown: Readiness.Report) -> void:
	report = shown
	_shows_all = false
	show_report(sim)
	_scroll.scroll_vertical = 0
	visible = true
	(_approve if _approve.visible else _close).grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func show_report(sim: Simulation) -> void:
	_sim = sim
	_room.show_government(sim.government)
	if _request.get_parent():
		_body.remove_child(_request)
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	var draft := not report.approved
	_title.text = "READINESS REPORT · %s" % report.title().to_upper()
	_approve.visible = draft
	_close.text = "Later" if draft else "Close"
	_close.tooltip_text = "The clock stays stopped until you approve the report" if draft else ""
	if draft:
		var fresh := report.count_new()
		_body.add_child(_label("%s. %s since the last report." % [report.summary(),
				"Nothing new" if fresh == 0 else "1 thing is new" if fresh == 1 else "%d things are new" % fresh], "ShipName"))
		_body.add_child(_label(("Drafted from what headquarters knows on Day %d, at the worse of the staff's rating and the "
				+ "commanding officer's. You can change a rating or leave a problem out, but the council will hold it "
				+ "against you if news shows the report was wrong.") % report.day, "Note"))
	else:
		_body.add_child(_label(report.summary() + ".", "ShipName"))
		_body.add_child(_label("%s Drafted on Day %d." % ["Filed by your staff, with nothing new in it." if report.filed
				else "Briefed to the council.", report.day], "Note"))

	_show_entries(sim, draft)

	var changes := report.entries.filter(func(e: Readiness.Entry) -> bool: return e.change != 0)
	if not changes.is_empty():
		_body.add_child(_heading("COMMANDING OFFICERS' CHANGES TO THEIR OWN RATINGS"))
		for entry: Readiness.Entry in changes:
			var captain := sim.roster.officers[entry.captain_id]
			_body.add_child(_label("%s, %s: %s to %s. “%s”" % [captain.titled_name(),
					entry.name if entry.is_formation() else sim.ships[entry.ship].name,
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

	if draft and sim.diplomacy:
		for treaty in sim.diplomacy.treaties:
			var pending := treaty.heard_as(Diplomacy.Heard.PENDING)
			if pending.is_empty():
				continue
			_body.add_child(_heading("TREATY VIOLATIONS · %s" % treaty.rival.name.trim_prefix("the ").to_upper()))
			var lines: Array[String] = []
			for sighting in pending:
				lines.append(sighting.line(sim))
			_body.add_child(_label("You report that %s broke the treaty. The council decides on this report whether to protest, suspend the treaty or let it go.\n%s"
					% [treaty.rival.name, "\n".join(lines)], "Value"))

	if report.quarter == 4 and draft and sim.intel and sim.intel.draft():
		_body.add_child(_heading("THREAT ASSESSMENT · YEAR %d" % (report.year + 1)))
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		var text := _label("%s, Director of Fleet Intelligence, has drafted the threat assessment. It goes to the council with this report."
				% sim.intel.director, "Value")
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(text)
		var open := Button.new()
		open.text = "Read and shade it"
		open.pressed.connect(threats_requested.emit)
		line.add_child(open)
		_body.add_child(line)

	if report.quarter == 4 and (draft or report.answer):
		_body.add_child(_heading("ANNUAL READINESS REQUEST · YEAR %d" % (report.year + 1)))
		_body.add_child(_request)
		_show_request()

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


func _show_entries(sim: Simulation, draft: bool) -> void:
	var exceptions := report.entries.filter(func(e: Readiness.Entry) -> bool: return e.is_exception())
	var top := HBoxContainer.new()
	var heading := _heading("FORCE ELEMENTS" if _shows_all else "FORCE ELEMENTS THAT NEED A LOOK")
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	if exceptions.size() < report.entries.size():
		var toggle := Button.new()
		toggle.name = "ShowAll"
		toggle.text = "Show only what needs a look" if _shows_all else "Show all %d" % report.entries.size()
		toggle.pressed.connect(func() -> void:
			_shows_all = not _shows_all
			show_report(sim))
		top.add_child(toggle)
	_body.add_child(top)
	var listed := report.entries if _shows_all else exceptions
	if listed.is_empty():
		_body.add_child(_label("Nothing is below C2, and every commanding officer agrees with your staff.", "Note"))
		return
	_body.add_child(_column_headings(draft))
	for entry: Readiness.Entry in listed:
		_body.add_child(_entry_row(sim, entry, draft))


# Ships and squadrons in a formation are set in under the formation's own line, if all are listed.
func _entry_row(sim: Simulation, entry: Readiness.Entry, draft: bool) -> Control:
	var ship := sim.ships[entry.ship]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var name_label := _label("    ".repeat(entry.depth if _shows_all else 0) + (entry.name if entry.is_formation() else ship.name),
			"ShipName")
	name_label.custom_minimum_size.x = 210
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(name_label)
	var role := _label("%d frigates" % entry.members.size() if entry.is_formation() else Ship.type_name(ship.role, true), "Note")
	role.custom_minimum_size.x = 100
	if entry.is_formation():
		var leader := sim.roster.captain_of(ship)
		var squadron := entry.level == Combat.Level.SQUADRON
		role.tooltip_text = ("A %s led by %s. Rated from its %s: in each area, the best rating two-thirds of "
				+ "them meet, and no more than one step better than the worst.") % [
				Combat.LEVEL_NAMES[entry.level], leader.titled_name() if leader else "a first officer",
				"ships" if squadron else "squadrons" if entry.level == Combat.Level.GROUP else "groups"]
		var rank := Readiness.LEADER_RANK if squadron else Combat.GROUP_RANK
		if leader == null or leader.rank < rank:
			role.tooltip_text += " Without a %s or above in the lead, no better than C2 in personnel." % (
					Officer.RANK_NAMES[rank])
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
	var detail := ""
	if not entry.staff.in_yard and staff != Readiness.UNKNOWN:
		var chips := AreaChips.new()
		chips.show_rating(entry.staff)
		row.add_child(chips)
	if entry.staff_overall() == Readiness.UNKNOWN:
		detail = "Not heard from in %d days" % entry.age
	elif entry.is_stale():
		detail = "%d days old" % entry.age
	if entry.is_new and draft:
		detail = "New" if detail == "" else "New · " + detail
	var areas := _label(detail, "Note")
	areas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	areas.custom_minimum_size.x = 100 if row.get_child(-1) is AreaChips else 220
	areas.tooltip_text = "Personnel, supply, equipment and training, from 1 (ready) to 4 (not ready)"
	areas.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(areas)

	var own := _label(Readiness.rating_name(entry.captain.overall()) if entry.captain else "None", "Note")
	own.custom_minimum_size.x = 150
	if entry.captain:
		own.add_theme_color_override("font_color", RATING_COLORS[entry.captain.overall()])
		own.tooltip_text = "How %s's commanding officer rates it: %s" % [
				"the " + Combat.LEVEL_NAMES[entry.level] if entry.is_formation() else "the ship", entry.captain.text()]
	else:
		own.tooltip_text = "No commanding officer has rated it"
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
			["By area", 220, "Personnel, supply, equipment and training, from 1 (ready) to 4 (not ready)"],
			["CO's rating", 150, "How the ship's commanding officer, or the formation's leader, rates it"],
			["Your report" if draft else "Reported", 120, "What you tell the council"]]
	for column in columns:
		var heading := _label(column[0], "Note")
		heading.custom_minimum_size.x = column[1]
		heading.autowrap_mode = TextServer.AUTOWRAP_OFF
		heading.add_theme_color_override("font_color", ConsoleTheme.chrome)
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
	var text := _label(("New: " if issue.is_new and draft else "") + issue.text + (" (left out)" if issue.left_out and not draft else ""), "Value")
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


# ---------- The annual readiness request ----------

func _show_request() -> void:
	for child in _request.get_children():
		_request.remove_child(child)
		child.queue_free()
	var sim := _sim
	var economy := sim.economy
	var government := sim.government
	var draft := not report.approved
	if draft and economy.request[Economy.Priority.OM] < government.om_floor(sim):
		# Last year's share may no longer cover upkeep. The rest comes out of the others.
		economy.set_request(Economy.Priority.OM, government.om_floor(sim), government.om_floor(sim))
	var answer: Government.Answer = government.forecast_answer(sim, report.day) if draft else report.answer
	var floor := answer.floor
	if draft:
		_request.add_child(_label(("Ask the council how to split Year %d's budget of %.1f. It answers when you "
				+ "brief this report, and last year's split stands until then. The council pulls your request "
				+ "toward its own split, halfway at Confidence 50; a raise that this year's reports back is "
				+ "pulled back half as far. O&M can't go below %d%%: upkeep takes %d%%, and one step more pays for "
				+ "repairs and torpedoes.") % [report.year + 1, economy.budget, floor,
				roundi(economy.upkeep / economy.budget * 100.0)], "Value"))
		var threats := _sim.intel.draft() if _sim.intel else null
		if threats:
			var extra := Intel.supplement_for(threats, economy.budget, _sim.government.confidence)
			var pull := Intel.SPLIT_PULL * threats.highest()
			var doubted := _sim.government.confidence < Intel.FULL_SUPPLEMENT_CONFIDENCE and extra > 0.0
			_request.add_child(_label(("The threat assessment as it stands adds %.1f to the budget, split the same way%s. "
					+ "The council's own split moves %d points from Personnel toward O&M and Procurement for the "
					+ "highest threat, %s.") % [extra, ", only half as much as it would, because Confidence is below %d"
					% Intel.FULL_SUPPLEMENT_CONFIDENCE if doubted else "", roundi(pull),
					Intel.LEVEL_NAMES[threats.highest()]], "Note"))
	else:
		_request.add_child(_label("The council answered when you briefed this report, with Confidence at %d." % [
				roundi(report.answer.confidence)], "Value"))

	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 4)
	_request.add_child(grid)
	var headings := ["Priority", "Pays for", "Your request", "Amount", "Council's split",
			"Forecast" if draft else "Enacted", "This year's reports"]
	var tips := ["", "", "Steps of 5%. A raise in one share comes out of Procurement first, then Personnel, then O&M.",
			"Your request's share of the budget", "The seats' average: Loyal and Devoted councillors take your request "
			+ "as their own", "What the council would enact if you briefed now" if draft else "What the council enacted",
			"Problems in this year's approved reports that back a raise. Misreporting found out voids them."]
	for i in headings.size():
		var heading := _cell(headings[i], "Note")
		heading.tooltip_text = tips[i]
		heading.mouse_filter = Control.MOUSE_FILTER_PASS
		grid.add_child(heading)
	var backing := sim.readiness.problems_backing(report.day - Economy.YEAR, report.day)
	var last := economy.split
	for p in Economy.PRIORITY_NAMES.size():
		grid.add_child(_cell(Economy.PRIORITY_NAMES[p], "Value"))
		var aim := _label(Economy.PRIORITY_AIMS[p], "Note")
		aim.custom_minimum_size.x = 250
		grid.add_child(aim)
		grid.add_child(_dial(p, answer.asked[p], floor, draft))
		grid.add_child(_cell("%.1f" % (economy.budget * answer.asked[p] / 100.0), "Value"))
		grid.add_child(_cell("%d%%" % roundi(answer.preference[p]), "Value"))
		var enacted := _cell("%d%%" % answer.enacted[p], "Value")
		if answer.is_cut(p):
			enacted.text += " · cut"
			enacted.add_theme_color_override("font_color", ConsoleTheme.HOSTILE)
			enacted.tooltip_text = ("The council would set it 10 points or more below your request, and so share "
					+ "the blame for failures the cut explains at the next review.")
			enacted.mouse_filter = Control.MOUSE_FILTER_PASS
		elif answer.enacted[p] != answer.asked[p]:
			enacted.add_theme_color_override("font_color", ConsoleTheme.STALE)
		grid.add_child(enacted)
		var evidence := "%d problem%s" % [backing[p], "" if backing[p] == 1 else "s"] if backing[p] else "None"
		if backing[p] and not answer.evidence[p]:
			evidence += ", not believed"
		elif answer.asked[p] > last[p] and answer.evidence[p]:
			evidence += ": backs the raise"
		grid.add_child(_cell(evidence, "Note"))

	var personnel := answer.enacted[Economy.Priority.PERSONNEL]
	var effects := "Personnel at %d%%: %d recruit%s a year, %d course place%s" % [personnel,
			_sim.roster.recruits(personnel), "" if _sim.roster.recruits(personnel) == 1 else "s",
			Roster.course_places(personnel), "" if Roster.course_places(personnel) == 1 else "s"]
	if personnel >= Roster.GENEROUS_SHARE:
		effects += "; recruits start a point better in their specialty and officers ashore wait a quarter longer"
	_request.add_child(_label(effects + ".", "Note"))

	_request.add_child(_label("Seat by seat:", "Note"))
	for i in government.councillors.size():
		var member := government.councillors[i]
		var wants := "backs your request" if answer.backers[i] else "wants %s" % _split_text(
				Government.faction_split(member.faction))
		_request.add_child(_label("    %s (%s, %s): %s" % [member.name, Councillor.FACTION_NAMES[member.faction],
				Councillor.BAND_NAMES[member.band()], wants], "Note"))
	if sim.intel and (draft and not sim.rivals.list.is_empty() or answer.agents > Intel.Effort.NONE):
		_show_agents(answer, draft)


# Money for agents: how much, and which rival it goes to.
func _show_agents(answer: Government.Answer, draft: bool) -> void:
	_request.add_child(_heading("INTELLIGENCE"))
	if not draft:
		_request.add_child(_label("%s effort against %s: %.1f, out of the money to build with." % [
				Intel.EFFORT_NAMES[answer.agents], answer.agents_target.name, answer.agents_cost], "Value"))
		return
	var intel := _sim.intel
	var budget := _sim.economy.budget
	_request.add_child(_label("Agents can learn more about one rival next year: its values, what it wants, the size of its "
			+ "fleet, whether it courts our colonies and whether it is bluffing when it demands one. Ships and outposts near its space still count its fleet "
			+ "better. You choose this, not the council, and it comes out of the money to build with.", "Note"))
	var row := HBoxContainer.new()
	row.name = "Agents"
	row.add_theme_constant_override("separation", 8)
	_request.add_child(row)
	var rival := intel.asked_rival(_sim)
	var group := ButtonGroup.new()
	for effort: Intel.Effort in Intel.Effort.values():
		var button := Button.new()
		button.text = Intel.EFFORT_NAMES[effort]
		if effort > Intel.Effort.NONE:
			button.text += " · %.1f" % Intel.effort_cost(effort, budget)
			button.tooltip_text = "%s%% of the budget" % String.num(Intel.EFFORT_SHARE[effort] * 100.0, 1)
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = effort == intel.asked_effort
		button.pressed.connect(func() -> void:
			var chosen := intel.asked_rival(_sim)
			intel.ask_agents(effort, chosen if chosen else _worst_rival())
			_show_request())
		row.add_child(button)
	if intel.asked_effort == Intel.Effort.NONE or rival == null:
		return
	row.add_child(_cell("against", "Note"))
	var pick := OptionButton.new()
	for other in _sim.rivals.list:
		pick.add_item(other.name.trim_prefix("the "))
		if other == rival:
			pick.select(pick.item_count - 1)
	pick.item_selected.connect(func(index: int) -> void:
		intel.ask_agents(intel.asked_effort, _sim.rivals.list[index])
		_show_request())
	row.add_child(pick)
	var feelings := Intel.effort_feelings(_sim, intel.asked_effort, rival)
	_request.add_child(_label("Hawks will approve and Industrialists would rather have ships. %s" % (
			"Doves approve, since the council is dealing with this rival." if feelings[Councillor.Faction.DOVES] > 0.0
			else "Doves have no view: the council has no talks or treaty with this rival."), "Note"))


# The rival rated the greatest threat, as a first choice.
func _worst_rival() -> Rival:
	var assessment := _sim.intel.latest()
	var worst: Intel.Estimate
	if assessment:
		for estimate in assessment.estimates:
			if worst == null or estimate.level > worst.level:
				worst = estimate
	return worst.rival if worst else _sim.rivals.list[0]


func _dial(priority: int, share: int, floor: int, draft: bool) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	if draft:
		var down := Button.new()
		down.text = "−"
		down.custom_minimum_size.x = 28
		down.disabled = share <= (floor if priority == Economy.Priority.OM else 0)
		if down.disabled and priority == Economy.Priority.OM:
			down.tooltip_text = "O&M can't go below %d%%, which upkeep needs." % floor
		down.pressed.connect(func() -> void: _set_share(priority, share - Economy.SPLIT_STEP))
		row.add_child(down)
	var value := _label("%d%%" % share, "Value")
	value.custom_minimum_size.x = 44
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(value)
	if draft:
		var up := Button.new()
		up.text = "+"
		up.custom_minimum_size.x = 28
		up.disabled = share >= (100 if priority == Economy.Priority.OM else 100 - floor)
		if up.disabled and floor > 0:
			up.tooltip_text = "O&M needs %d%% for upkeep, so there is no more to give." % floor
		up.pressed.connect(func() -> void: _set_share(priority, share + Economy.SPLIT_STEP))
		row.add_child(up)
	return row


func _set_share(priority: int, share: int) -> void:
	_sim.economy.set_request(priority as Economy.Priority, share, _sim.government.om_floor(_sim))
	_show_request()


static func _split_text(shares: Array) -> String:
	var parts: Array[String] = []
	for p in shares.size():
		parts.append("%s %d%%" % [Economy.PRIORITY_NAMES[p], roundi(shares[p])])
	return ", ".join(parts)


# A label in the request's table: one line, never wrapped.
static func _cell(text: String, variation: String) -> Label:
	var label := _label(text, variation)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	return label
