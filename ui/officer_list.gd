class_name OfficerList
extends VBoxContainer
## The fleet's officers, those waiting first, and this year's candidates.

signal auto_assign_requested
signal recruited(candidate: Officer)
signal training_picked(officer: Officer, skill: Officer.Skill)
signal promoted(officer: Officer)
signal removed(officer: Officer)
## Something was selected: redraw.
signal changed

var _count := Label.new()
var _auto := Button.new()
var _officers := VBoxContainer.new()
var _applying := Label.new()
var _candidates := VBoxContainer.new()
var _cards := {}
var _selected: Officer


func _init() -> void:
	add_theme_constant_override("separation", 8)
	_count.theme_type_variation = "Value"
	_count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_auto.text = "Auto-assign"
	_auto.tooltip_text = "Gives every ship at Sol without a captain the best officer who is waiting"
	_auto.pressed.connect(auto_assign_requested.emit)
	_applying.theme_type_variation = "Heading"
	_applying.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for list: VBoxContainer in [_officers, _candidates]:
		list.add_theme_constant_override("separation", 8)
	for row: Control in [_count, _auto, _officers, _applying, _candidates]:
		add_child(row)


func clear() -> void:
	for officer: Officer in _cards:
		_cards[officer].queue_free()
	_cards.clear()
	_selected = null


func show_officers(sim: Simulation) -> void:
	var roster := sim.roster
	var serving := roster.serving()
	var empty := sim.ships.filter(func(s: Ship) -> bool:
		return Roster.needs_captain(s) and s.captain < 0).size()
	_count.text = "%d officers, room for %d." % [serving.size(), roster.capacity(sim)]
	if empty:
		_count.text += " %d ship%s no captain." % [empty, " has" if empty == 1 else "s have"]
	_auto.disabled = roster.idle().is_empty() or not sim.ships.any(func(s: Ship) -> bool:
		return s.captain < 0 and Roster.is_open(sim, s))
	var order := {Officer.Status.IDLE: 0, Officer.Status.TRAINING: 1, Officer.Status.COMMAND: 2}
	serving.sort_custom(func(a: Officer, b: Officer) -> bool:
		return [order[a.status], a.id] < [order[b.status], b.id])
	_applying.text = "CANDIDATES · YOU CAN TAKE %d MORE THIS YEAR" % roster.recruits_left
	if serving.size() >= roster.capacity(sim):
		_applying.text = "CANDIDATES · THE FLEET HAS NO ROOM FOR MORE"
	_drop_others(serving + roster.candidates)
	for i in serving.size():
		var card := _card(serving[i], _officers, i)
		card.selected = serving[i] == _selected
		card.show_officer(sim, serving[i])
	for i in roster.candidates.size():
		_card(roster.candidates[i], _candidates, i).show_candidate(sim, roster.candidates[i])


func _drop_others(shown: Array[Officer]) -> void:
	for officer: Officer in _cards.keys():
		if not shown.has(officer):
			_cards[officer].queue_free()
			_cards.erase(officer)


func _card(officer: Officer, list: VBoxContainer, place: int) -> OfficerCard:
	var card: OfficerCard = _cards.get(officer)
	if card == null:
		card = OfficerCard.new()
		card.picked.connect(_pick.bind(officer))
		card.recruit_pressed.connect(recruited.emit.bind(officer))
		card.training_picked.connect(func(skill: Officer.Skill) -> void: training_picked.emit(officer, skill))
		card.promote_pressed.connect(promoted.emit.bind(officer))
		card.removal_pressed.connect(removed.emit.bind(officer))
		_cards[officer] = card
		list.add_child(card)
	elif card.get_parent() != list:
		card.reparent(list)
	if card.get_index() != place:
		list.move_child(card, place)
	return card


func _pick(officer: Officer) -> void:
	_selected = officer
	changed.emit()
