class_name SurveyCard
extends RosterCard
## One surveyed system in the list.

var _marks := SystemMarks.new()


func _init() -> void:
	super()
	_name.theme_type_variation = "SystemEntry"
	_age.visible = false
	_note.visible = false
	var title := _name.get_parent()
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_child(gap)
	title.add_child(_marks)


func show_star(sim: Simulation, star: StarSystem) -> void:
	_name.text = star.short_name()
	var jumps := sim.hops[star.id]
	_kind.text = "no route" if jumps >= Simulation.UNREACHABLE else "%d jump%s" % [jumps, "" if jumps == 1 else "s"]
	_marks.marks = SystemMarks.of(star)
	modulate.a = 1.0 if selected or worth(star) > 0.0 else 0.6
	_status.text = " · ".join(_describe(sim, star))
	tooltip_text = ("Found: %s\n" % star.find if star.find else "") + "Double-click to find it on the map"


static func _describe(sim: Simulation, star: StarSystem) -> Array[String]:
	var parts: Array[String] = []
	var names := SystemMarks.of(star).filter(
			func(m: SystemMarks.Mark) -> bool: return m != SystemMarks.Mark.COLONY).map(
			func(m: SystemMarks.Mark) -> String: return SystemMarks.NAMES[m])
	parts.assign(names)
	if parts.is_empty():
		parts.append("no planets" if star.bodies.is_empty() else "barren, common resources")
	parts[0] = parts[0].capitalize() if not " " in parts[0] else parts[0][0].to_upper() + parts[0].substr(1)
	if star.outpost_known:
		parts.append("settled")
		return parts
	for ship in sim.ships:
		if ship.role == "colony" and not ship.gone and ship.ordered_star == star.id:
			parts.append("%s on its way" % ship.name)
			break
	if sim.economy.hub_jumps[star.id] > Economy.REACH:
		parts.append("out of reach")
	return parts


## How much a system is worth a colony ship. Already settled ones rank below any
## with something left to claim.
static func worth(star: StarSystem) -> float:
	if star.outpost_known:
		return 0.5
	return ({"good": 4.0, "marginal": 2.0, "none": 0.0}[star.world]
			+ {"exotic": 3.0, "strategic": 1.5, "common": 0.0}[star.resources] + (2.0 if star.rich_belt() else 0.0))
