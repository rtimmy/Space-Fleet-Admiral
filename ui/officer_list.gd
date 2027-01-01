class_name OfficerList
extends GroupedList
## The fleet's officers and this year's candidates.

signal auto_assign_requested
signal report_requested
signal record_requested(officer: Officer)
## An officer's card was clicked.
signal clicked(officer: Officer)
signal recruited(candidate: Officer)
signal training_picked(officer: Officer, skill: Officer.Skill)
signal promoted(officer: Officer)
signal removed(officer: Officer)

enum Group { STATUS, LOCATION, RANK, NONE }
enum Sort { SERVICE, SKILL, UNHAPPIEST, NAME }

const STATUS_TITLES := {Officer.Status.IDLE: [0, "Waiting at Sol"], Officer.Status.TRAINING: [1, "On a course"],
		Officer.Status.COMMAND: [2, "In command"]}

var _count := Label.new()
var _auto := Button.new()
var _report := Button.new()
var _applying := Label.new()
var _candidates := VBoxContainer.new()
var _candidate_cards := {}
var _selected: Officer


func _init() -> void:
	super("officers", ["By status", "By location", "By rank", "No groups"],
			["Service", "Most skilled", "Unhappiest", "By name"])
	_count.theme_type_variation = "Value"
	_count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_auto.text = "Auto-assign"
	_auto.tooltip_text = "Gives every ship at Sol without a commanding officer the best officer who is waiting"
	_auto.pressed.connect(auto_assign_requested.emit)
	_report.text = "Manage personnel"
	_report.tooltip_text = "Drag officers to ships and courses, and see everyone's status, tour and promotion"
	_report.pressed.connect(report_requested.emit)
	_applying.theme_type_variation = "Heading"
	_applying.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_candidates.add_theme_constant_override("separation", 6)
	for row: Control in [_count, _report, _auto, _applying, _candidates]:
		add_child(row)
	move_child(_count, 0)
	move_child(_report, 1)
	move_child(_auto, 2)


func clear() -> void:
	super()
	_drop_candidates([])
	_selected = null


## Where on the screen this year's candidates start.
func candidates_top() -> float:
	return _applying.global_position.y


func show_officers(sim: Simulation) -> void:
	var roster := sim.roster
	var serving := roster.serving()
	var empty := sim.ships.filter(func(s: Ship) -> bool:
		return Roster.needs_captain(s) and s.captain < 0).size()
	_count.text = "%d officers, room for %d." % [serving.size(), roster.capacity(sim)]
	if empty:
		_count.text += " %d ship%s no commanding officer." % [empty, " has" if empty == 1 else "s have"]
	_auto.disabled = roster.idle().is_empty() or not sim.ships.any(func(s: Ship) -> bool:
		return s.captain < 0 and Roster.is_open(sim, s))
	_applying.text = "CANDIDATES · YOU CAN TAKE %d MORE THIS YEAR" % roster.recruits_left
	if serving.size() >= roster.capacity(sim):
		_applying.text = "CANDIDATES · THE FLEET HAS NO ROOM FOR MORE"
	var entries: Array[Entry] = []
	for officer in serving:
		if not _cards.has(officer):
			_add_card(officer, _new_card(officer))
		var card: OfficerCard = _cards[officer]
		card.selected = officer == _selected
		card.show_officer(sim, officer)
		entries.append(_entry(officer, card, _group_of(sim, officer), _order_of(officer)))
	_arrange(entries)
	_drop_candidates(roster.candidates)
	for candidate in roster.candidates:
		if not _candidate_cards.has(candidate):
			_candidate_cards[candidate] = _new_card(candidate)
			_candidates.add_child(_candidate_cards[candidate])
		_candidate_cards[candidate].show_candidate(sim, candidate)


func _group_of(sim: Simulation, officer: Officer) -> Array:
	match _group.selected:
		Group.STATUS:
			return STATUS_TITLES[officer.status]
		Group.LOCATION:
			if officer.status != Officer.Status.COMMAND:
				return [0, sim.stars[0].short_name()]
			var state := sim.last_known(sim.ships[officer.ship]).state
			if state.is_jumping():
				return [Simulation.UNREACHABLE + 1, "Between systems"]
			return [sim.hops[state.star], sim.stars[state.star].short_name()]
		Group.RANK:
			return [-officer.rank, Officer.RANK_NAMES[officer.rank] + "s"]
	return [0, ""]


func _order_of(officer: Officer) -> Array:
	match _sort.selected:
		Sort.SKILL:
			return [-officer.skills.max(), -officer.skills.reduce(func(sum: int, skill: int) -> int: return sum + skill, 0), officer.id]
		Sort.UNHAPPIEST:
			return [officer.relationship, officer.id]
		Sort.NAME:
			return [officer.name, officer.id]
	return [officer.joined, -officer.years_in_command, officer.id]


func _drop_candidates(shown: Array) -> void:
	for officer: Officer in _candidate_cards.keys():
		if not shown.has(officer):
			_candidates.remove_child(_candidate_cards[officer])
			_candidate_cards[officer].queue_free()
			_candidate_cards.erase(officer)


func _new_card(officer: Officer) -> OfficerCard:
	var card := OfficerCard.new()
	card.picked.connect(func() -> void:
		clicked.emit(officer)
		pick(officer))
	card.recruit_pressed.connect(recruited.emit.bind(officer))
	card.training_picked.connect(func(skill: Officer.Skill) -> void: training_picked.emit(officer, skill))
	card.promote_pressed.connect(promoted.emit.bind(officer))
	card.removal_pressed.connect(removed.emit.bind(officer))
	card.record_pressed.connect(record_requested.emit.bind(officer))
	return card


## Opens an officer's card.
func pick(officer: Officer) -> void:
	_selected = officer
	changed.emit()
	reveal(officer)
