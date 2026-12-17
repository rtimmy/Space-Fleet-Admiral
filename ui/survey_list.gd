class_name SurveyList
extends VBoxContainer
## Every system headquarters has survey results for, to help choose where to settle.

signal star_picked(star_id: int)
signal sort_changed

enum Sort { BEST, NEAREST, NEWEST }

const SORT_NAMES: Array[String] = ["Best first", "Nearest first", "Newest first"]

var _cards := {}
var _count := Label.new()
var _sort := OptionButton.new()
var _rows := VBoxContainer.new()


func _init() -> void:
	add_theme_constant_override("separation", 8)
	_count.theme_type_variation = "Value"
	_count.size_flags_horizontal = SIZE_EXPAND_FILL
	for sort_name in SORT_NAMES:
		_sort.add_item(sort_name)
	_sort.item_selected.connect(func(_index: int) -> void: sort_changed.emit())
	var top := HBoxContainer.new()
	top.add_child(_count)
	top.add_child(_sort)
	add_child(top)
	add_child(_legend())
	_rows.add_theme_constant_override("separation", 6)
	add_child(_rows)


## Empties the list for a new sector.
func clear() -> void:
	for card: SurveyCard in _cards.values():
		_rows.remove_child(card)
		card.queue_free()
	_cards.clear()


func show_surveys(sim: Simulation, selected_star: int) -> void:
	var stars := surveyed(sim)
	_count.text = "%d of %d surveyed" % [stars.size(), sim.stars.size() - 1]
	_order(sim, stars)
	for i in stars.size():
		var star := stars[i]
		if not _cards.has(star.id):
			var added := SurveyCard.new()
			added.picked.connect(star_picked.emit.bind(star.id))
			_rows.add_child(added)
			_cards[star.id] = added
		var card: SurveyCard = _cards[star.id]
		if card.get_index() != i:
			_rows.move_child(card, i)
		card.selected = star.id == selected_star
		card.show_star(sim, star)


static func surveyed(sim: Simulation) -> Array[StarSystem]:
	return sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.survey_known)


func _order(sim: Simulation, stars: Array[StarSystem]) -> void:
	var key := func(star: StarSystem) -> Array:
		match _sort.selected:
			Sort.NEAREST:
				return [sim.hops[star.id], -SurveyCard.worth(star), star.id]
			Sort.NEWEST:
				return [-star.survey_known_day, 0, star.id]
		# A world out of reach is costly to hold, so it counts for half.
		var reach := 0.5 if sim.economy.hub_jumps[star.id] > Economy.REACH else 1.0
		return [-SurveyCard.worth(star) * reach, sim.hops[star.id], star.id]
	stars.sort_custom(func(a: StarSystem, b: StarSystem) -> bool: return key.call(a) < key.call(b))


static func _legend() -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 0)
	for mark: SystemMarks.Mark in SystemMarks.NAMES:
		var entry := HBoxContainer.new()
		var icon := SystemMarks.new()
		icon.marks = [mark] as Array[SystemMarks.Mark]
		var label := Label.new()
		label.theme_type_variation = "Note"
		label.text = SystemMarks.NAMES[mark]
		entry.add_child(icon)
		entry.add_child(label)
		flow.add_child(entry)
	return flow
