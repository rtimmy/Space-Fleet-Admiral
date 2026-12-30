class_name AwardsScreen
extends ColorRect
## The staff's recommendations for medals. For each the Admiral gives the medal recommended, a
## greater or a lesser one, or none.

signal changed
signal record_requested(officer: Officer)

const FACE := 76
const WIDTH := 820.0

var _close := Button.new()
var _all := Button.new()
var _rows := VBoxContainer.new()
var _none := BudgetScreen._label("Nothing is waiting for your decision.", "Note")
var _sim: Simulation


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	frame.add_child(page)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	page.add_child(top)
	var title := BudgetScreen._label("RECOMMENDATIONS FOR DECORATION", "Title")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	_all.text = "Approve all as recommended"
	_all.pressed.connect(func() -> void:
		for one in _sim.awards.open.duplicate():
			_sim.awards.give(_sim, one, one.medal)
		_decided())
	top.add_child(_all)
	_close.name = "Close"
	_close.text = "Close"
	_close.pressed.connect(close)
	top.add_child(_close)
	var about := BudgetScreen._label("A medal goes on the officer's record and changes how they feel about you and how others regard "
			+ "them. It means less the more often it is given. Anything left undecided lapses after a year.", "Note")
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(about)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(WIDTH, 480)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	_rows.add_theme_constant_override("separation", 10)
	body.add_child(_rows)
	body.add_child(_none)


func open(sim: Simulation) -> void:
	_sim = sim
	_show()
	visible = true
	_close.grab_focus()


func close() -> void:
	visible = false


func _decided() -> void:
	_show()
	changed.emit()
	if _sim.awards.open.is_empty():
		close()


func _show() -> void:
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	for one in _sim.awards.open:
		_rows.add_child(_row(one))
	_none.visible = _sim.awards.open.is_empty()
	_all.visible = _sim.awards.open.size() > 1


func _row(one: Awards.Recommendation) -> Control:
	var officer := _sim.roster.officers[one.officer]
	var card := PanelContainer.new()
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 14)
	card.add_child(sides)
	var face := Portrait.new(FACE)
	face.show_person(_sim, officer)
	sides.add_child(face)
	var lines := VBoxContainer.new()
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sides.add_child(lines)
	var its_name := LinkButton.new()
	its_name.underline = LinkButton.UNDERLINE_MODE_ON_HOVER
	its_name.theme_type_variation = "NameEntry"
	its_name.text = officer.titled_name()
	its_name.tooltip_text = "Opens the service record"
	its_name.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	its_name.pressed.connect(record_requested.emit.bind(officer))
	lines.add_child(its_name)
	_add(lines, about(officer), "Note")
	_add(lines, one.citation, "Value")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	lines.add_child(row)
	var bar := MedalBar.new()
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(bar)
	var pick := OptionButton.new()
	for medal in one.choices:
		pick.add_item(Awards.NAMES[medal] + (" (recommended)" if medal == one.medal else ""))
	row.add_child(pick)
	var give := Button.new()
	give.name = "Give"
	give.theme_type_variation = "Primary"
	row.add_child(give)
	var decline := Button.new()
	decline.name = "Decline"
	decline.text = "Decline"
	row.add_child(decline)
	var means := _add(lines, "", "Note")
	var choose := func(index: int) -> void:
		var medal := one.choices[index]
		bar.show_medal(medal)
		give.text = "Approve" if medal == one.medal else "Give this instead"
		means.text = meaning(_sim, one, medal)
	pick.item_selected.connect(choose)
	pick.select(one.choices.find(one.medal))
	choose.call(pick.selected)
	give.pressed.connect(func() -> void:
		_sim.awards.give(_sim, one, one.choices[pick.selected])
		_decided())
	decline.pressed.connect(func() -> void:
		_sim.awards.decline(_sim, one)
		_decided())
	return card


## Who the officer is, as far as the player knows.
static func about(officer: Officer) -> String:
	if officer.killed:
		return "Killed in action · reputation: " + Awards.reputation_name(officer).to_lower()
	var parts: Array[String] = [Councillor.BAND_NAMES[officer.band()], "reputation: " + Awards.reputation_name(officer).to_lower()]
	for i in mini(officer.traits_known, officer.traits.size()):
		parts.append(Officer.TRAIT_NAMES[officer.traits[i]])
	return " · ".join(parts)


## What giving it would mean, from what the player knows of everyone's traits.
static func meaning(sim: Simulation, one: Awards.Recommendation, medal: Awards.Medal) -> String:
	var officer := sim.roster.officers[one.officer]
	var lately := sim.awards.given_lately(medal, sim.now)
	var parts: Array[String] = ["None given in the past %d years: worth the most." % Awards.RECENT_YEARS if lately == 0
			else "%d given in the past %d years: worth %d%% of what it could be." % [lately, Awards.RECENT_YEARS,
			roundi(sim.awards.worth(medal, sim.now) * 100.0)]]
	if officer.killed:
		parts.append("It would go on their record.")
	else:
		for i in mini(officer.traits_known, officer.traits.size()):
			match officer.traits[i]:
				Officer.Trait.AMBITIOUS:
					parts.append("Ambitious: means more to them" + (", and they would expect a promotion."
							if medal > Awards.Medal.COMMENDATION and officer.rank < Officer.Rank.COMMODORE else "."))
				Officer.Trait.GLORY_SEEKER:
					parts.append("Glory-seeker: means a great deal to them, and fame makes them hold on longer in battle.")
				Officer.Trait.HUMANITARIAN:
					parts.append("Humanitarian: medals mean little to them.")
	if medal > one.medal:
		parts.append("More than the staff think was earned: By-the-book officers will think less of you.")
	return " ".join(parts)


static func _add(to: Container, text: String, variation: String) -> Label:
	var label := BudgetScreen._label(text, variation)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	to.add_child(label)
	return label
