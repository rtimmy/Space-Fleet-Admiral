class_name SurveyList
extends GroupedList
## Every system headquarters has survey results for, to help choose where to settle.

signal star_picked(star_id: int)

enum Group { HABITABILITY, REACH, NONE }
enum Sort { BEST, NEAREST, NEWEST }

var _count := Label.new()


func _init() -> void:
	super("surveys", ["By habitability", "By reach", "No groups"], ["Best first", "Nearest Sol", "Newest first"])
	_count.theme_type_variation = "Value"
	add_child(_count)
	move_child(_count, 0)
	add_child(_legend())
	move_child(_rows, -1)


func show_surveys(sim: Simulation, selected_star: int) -> void:
	var stars := surveyed(sim)
	_count.text = "%d of %d surveyed" % [stars.size(), sim.stars.size() - 1]
	var entries: Array[Entry] = []
	for star in stars:
		if not _cards.has(star):
			var added := SurveyCard.new()
			added.picked.connect(star_picked.emit.bind(star.id))
			_add_card(star, added)
		var card: SurveyCard = _cards[star]
		card.selected = star.id == selected_star
		card.show_star(sim, star)
		entries.append(_entry(star, card, _group_of(sim, star), _order_of(sim, star)))
	_arrange(entries)


static func surveyed(sim: Simulation) -> Array[StarSystem]:
	return sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.survey_known)


func _group_of(sim: Simulation, star: StarSystem) -> Array:
	match _group.selected:
		Group.HABITABILITY:
			if star.outpost_known:
				return [3, "Already settled"]
			return {"good": [0, "Good worlds"], "marginal": [1, "Marginal worlds"]}.get(star.world, [2, "Barren: mining only"])
		Group.REACH:
			if sim.hops[star.id] >= Simulation.UNREACHABLE:
				return [2, "No route"]
			return [1, "Out of reach"] if sim.economy.hub_jumps[star.id] > Economy.REACH else [0, "In reach"]
	return [0, ""]


func _order_of(sim: Simulation, star: StarSystem) -> Array:
	var near := distance(sim, star.id) + [star.id]
	match _sort.selected:
		Sort.NEAREST:
			return near
		Sort.NEWEST:
			return [-star.survey_known_day] + near
	# A world out of reach is costly to hold, so it counts for half.
	var reach := 0.5 if sim.economy.hub_jumps[star.id] > Economy.REACH else 1.0
	return [-SurveyCard.worth(star) * reach] + near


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
