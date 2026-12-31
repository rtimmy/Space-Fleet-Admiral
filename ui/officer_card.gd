class_name OfficerCard
extends RosterCard
## One officer in the list, or a candidate who could be recruited.

signal recruit_pressed
signal training_picked(skill: Officer.Skill)
signal promote_pressed
## Relieve a captain of command, or let an idle officer go.
signal removal_pressed
## Open the officer's service record.
signal record_pressed

const BAND_COLORS: Array[Color] = [
	ConsoleTheme.HOSTILE, ConsoleTheme.STALE, ConsoleTheme.INK, ConsoleTheme.SURVEYED, ConsoleTheme.SURVEYED,
]

const FIND_TIP := "\nDouble-click to find them on the map"

const FACE := 44
const FACE_SELECTED := 76

var _face := Portrait.new(FACE)
var _band := Label.new()
var _strip := SkillStrip.new()
var _medals := MedalBar.new()
var _recruit := Button.new()
var _train := MenuButton.new()
var _train_bar := Label.new()
var _promote := Button.new()
var _remove := Button.new()
var _record := Button.new()


func _init() -> void:
	super()
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 10)
	sides.mouse_filter = Control.MOUSE_FILTER_IGNORE
	remove_child(_rows)
	add_child(sides)
	sides.add_child(_face)
	sides.add_child(_rows)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.theme_type_variation = "SystemEntry"
	_age.theme_type_variation = "Note"
	_kind.clip_text = true
	_band.theme_type_variation = "Note"
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name.get_parent().add_child(_band)
	_rows.add_child(_strip)
	_rows.move_child(_strip, 1)
	_rows.add_child(_medals)
	_rows.move_child(_medals, 2)
	_recruit.text = "Recruit"
	_recruit.pressed.connect(recruit_pressed.emit)
	_train.flat = false
	_train.text = "Send on a course…"
	for skill in PostingMoves.COURSES:
		_train.get_popup().add_item("")
	_train.get_popup().index_pressed.connect(func(index: int) -> void: training_picked.emit(PostingMoves.COURSES[index]))
	_promote.pressed.connect(promote_pressed.emit)
	_remove.pressed.connect(removal_pressed.emit)
	_record.text = "Service record"
	_record.tooltip_text = "Their commands, courses, battles and surveys"
	_record.pressed.connect(record_pressed.emit)
	for button: Button in [_recruit, _train, _promote, _remove, _record]:
		_rows.add_child(button)
	_train_bar.theme_type_variation = "Note"
	_train_bar.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_train_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_train_bar.visible = false
	_train.add_sibling(_train_bar)


func show_candidate(sim: Simulation, officer: Officer) -> void:
	_face.show_person(sim, officer)
	_show_person(officer)
	_kind.text = "age %d" % officer.age
	tooltip_text = _skills_text(officer)
	_strip.full = false
	_medals.visible = false
	_status.visible = false
	_band.visible = false
	_note.visible = false
	for button: Button in [_train, _promote, _remove, _record]:
		button.visible = false
	_train_bar.visible = false
	_recruit.visible = true
	_recruit.disabled = not sim.roster.can_recruit(sim)


func show_officer(sim: Simulation, officer: Officer) -> void:
	_face.show_person(sim, officer)
	_face.resize_to(FACE_SELECTED if selected else FACE)
	_show_person(officer)
	_kind.text = Officer.RANK_SHORT[officer.rank]
	_strip.full = selected
	_medals.show_awards(officer)
	_medals.visible = selected and not officer.awards.is_empty()
	_band.visible = true
	_band.text = Councillor.BAND_NAMES[officer.band()]
	_band.add_theme_color_override("font_color", BAND_COLORS[officer.band()])
	_note.text = _whereabouts(sim, officer)
	_note.add_theme_color_override("font_color",
			ConsoleTheme.STALE if officer.restless or officer.is_overdue(sim.now) else ConsoleTheme.FRIENDLY)
	tooltip_text = "%s, age %d, %d year%s in command" % [
			Officer.RANK_NAMES[officer.rank], officer.age, officer.years_in_command, "" if officer.years_in_command == 1 else "s"]
	tooltip_text += ", joined on Day %d" % roundi(officer.joined) if officer.joined > 0.0 else ", here since before you took command"
	if officer.battles:
		tooltip_text += ", %d battle%s" % [officer.battles, "" if officer.battles == 1 else "s"]
	if not officer.awards.is_empty():
		tooltip_text += "\nReputation: %s. %s" % [Awards.reputation_name(officer).to_lower(), Awards.list_text(officer)]
	if officer.status == Officer.Status.COMMAND and officer.rank < Officer.Rank.COMMODORE:
		tooltip_text += "\nTheir tour on this ship %s on Day %d" % [
				"ended" if officer.is_overdue(sim.now) else "ends", ceili(officer.tour_end())]
	var skills := "\n" + _skills_text(officer)
	if not selected:
		# There isn't room for the usual relationship beside the rank, so only others are shown.
		_band.visible = _band.text != Councillor.BAND_NAMES[2]
		tooltip_text += "\nRelationship: " + _band.text
		tooltip_text += skills + FIND_TIP
		_show_compact(true, _doing(sim, officer), "", "Restless" if officer.restless else "Tour over" if officer.is_overdue(sim.now) else "")
		_strip.visible = true
		return
	tooltip_text += skills
	_show_compact(false)
	if officer.status == Officer.Status.COMMAND:
		var role := sim.ships[officer.ship].role
		var skill := officer.next_skill(role)
		if skill >= 0:
			_note.text += "\n%s %d in %d days of command" % [Officer.SKILL_NAMES[skill], officer.skills[skill] + 1,
					officer.learning_left(role)]
	tooltip_text += FIND_TIP
	_status.visible = false
	_show_actions(sim, officer)


## What an officer is best at and is doing.
static func brief(sim: Simulation, officer: Officer) -> String:
	var best: int = officer.skills.max()
	var doing := _doing(sim, officer)
	return "%s %d · %s" % [Officer.SKILL_NAMES[officer.skills.find(best)], best, doing.left(1).to_lower() + doing.substr(1)]


static func _doing(sim: Simulation, officer: Officer) -> String:
	match officer.status:
		Officer.Status.COMMAND:
			return "Commands " + sim.ships[officer.ship].name
		Officer.Status.TRAINING:
			return "On a course to Day %d" % officer.back_from_course
	return "Idle for %d days" % roundi(sim.now - officer.idle_since)


static func _skills_text(officer: Officer) -> String:
	var skills: Array[String] = []
	for i in officer.skills.size():
		skills.append("%s %d" % [Officer.SKILL_NAMES[i], officer.skills[i]])
	return ", ".join(skills) + "\nSkills run from 1 (red) to %d (green)." % Officer.MAX_SKILL


func _show_person(officer: Officer) -> void:
	_name.text = officer.name
	_strip.show_skills(officer)
	var traits: Array[String] = []
	for i in officer.traits_known:
		traits.append(Officer.TRAIT_NAMES[officer.traits[i]])
	var hidden := officer.traits.size() > officer.traits_known
	_age.text = ", ".join(traits) + (" · more to learn" if hidden else "")


static func _whereabouts(sim: Simulation, officer: Officer) -> String:
	match officer.status:
		Officer.Status.COMMAND:
			var ship := sim.ships[officer.ship]
			return "Commands %s · %s fit%s" % [ship.name, Officer.FIT_NAMES[officer.fit(ship.role, true)].to_lower(),
					" · tour over" if officer.is_overdue(sim.now) else ""]
		Officer.Status.TRAINING:
			return "Studying %s until Day %d" % [
					Officer.SKILL_NAMES[officer.studying].to_lower(), officer.back_from_course]
	var waited := roundi(sim.now - officer.idle_since)
	return "Waiting at Sol for %d days%s" % [waited, " · restless" if officer.restless else ""]


func _show_actions(sim: Simulation, officer: Officer) -> void:
	_recruit.visible = false
	_record.visible = selected
	var idle := officer.status == Officer.Status.IDLE
	_train.visible = selected and idle
	var course_bar := sim.roster.training_bar(sim, officer)
	_train.disabled = course_bar != ""
	_train_bar.visible = _train.visible and _train.disabled
	_train_bar.text = course_bar
	_train.tooltip_text = ("The Personnel share of the budget pays for one course place per 10%. You ask for next year's split in the fourth-quarter report."
			if officer.can_train() and _train.disabled else course_bar if _train.disabled
			else "Takes %d days at Sol and raises the skill by 1. Called back early, they learn nothing." % Roster.COURSE_DAYS)
	var menu := _train.get_popup()
	for i in PostingMoves.COURSES.size():
		var level := officer.skills[PostingMoves.COURSES[i]]
		menu.set_item_text(i, "%s  %d → %d" % [Officer.SKILL_NAMES[PostingMoves.COURSES[i]], level, level + 1]
				if level < Officer.MAX_SKILL else Officer.SKILL_NAMES[PostingMoves.COURSES[i]] + "  at its best")
		menu.set_item_disabled(i, level >= Officer.MAX_SKILL)
	var bar := sim.roster.promotion_bar(sim, officer)
	_promote.visible = selected and officer.rank < Officer.Rank.COMMODORE
	if _promote.visible:
		_promote.text = "Promote to " + Officer.RANK_NAMES[officer.rank + 1]
	_promote.disabled = bar != ""
	_promote.tooltip_text = bar if bar else "They will think better of you. Others who qualify and have served longer won't, unless this officer is better regarded."
	var can_relieve := (officer.status == Officer.Status.COMMAND and Roster.is_open(sim, sim.ships[officer.ship]))
	_remove.visible = selected and (idle or can_relieve)
	var served := officer.has_served_tour(sim.now)
	_remove.text = "Discharge" if idle else "End their tour" if served else "Relieve of command"
	_remove.tooltip_text = ("Frees a place in the fleet. The other officers will notice." if idle
			else "Puts them ashore at Sol after a full tour. Nobody will mind." if served
			else "Puts them ashore at Sol. They will resent it, and the others will notice.")
