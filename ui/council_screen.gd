class_name CouncilScreen
extends ColorRect
## The council chamber: the latest review on the left, the council on the right. Opens
## at the start of a campaign and after every review.

signal brief_requested(member: Councillor)
## The Admiral retires in favor of this officer.
signal successor_picked(officer: Officer)
signal closed
## The Admiral asks the council for an armistice with a rival.
signal armistice_requested(rival: Rival)
## The Admiral proposes an envoy to a rival, with the council's agreement or without it.
signal envoy_requested(rival: Rival)
signal retake_leave_requested(occupation: Retaking.Occupation)
## The Admiral's advice on a world taken from a rival.
signal open_war_requested(rival: Rival)
signal terms_advised(offer: OpenWar.Offer, term: OpenWar.Term)
## The Admiral says whether to take the peace a rival offers.
signal peace_advised(offer: Overtures.Offer, advice: Overtures.Advice)
signal advice_given(world: Landings.World, advice: Landings.Advice)

const GRADE_COLORS: Array[Color] = [
	ConsoleTheme.SURVEYED, ConsoleTheme.SURVEYED, ConsoleTheme.INK, ConsoleTheme.STALE, ConsoleTheme.HOSTILE,
]
const FACTION_COLORS: Array[Color] = [Color("ff8a5c"), Color("7fb2ff"), Color("ffd75e")]
const FACE := 52
const EMBLEM := 48
const BAND_COLORS: Array[Color] = [
	ConsoleTheme.HOSTILE, ConsoleTheme.STALE, ConsoleTheme.INK, ConsoleTheme.SURVEYED, ConsoleTheme.SURVEYED,
]

var _room := CouncilRoom.new()
var _emblem := Emblem.new(EMBLEM)
var _title := _label("", "Title")
var _state := _label("", "Note")
var _report := VBoxContainer.new()
var _members := VBoxContainer.new()
var _close := Button.new()


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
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
	top.add_theme_constant_override("separation", 12)
	rows.add_child(top)
	top.add_child(_emblem)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	titles.add_theme_constant_override("separation", 2)
	titles.add_child(_title)
	titles.add_child(_state)
	top.add_child(titles)
	_close.name = "Close"
	_close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_close.theme_type_variation = "Primary"
	_close.pressed.connect(close)
	top.add_child(_close)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	rows.add_child(columns)
	_report.custom_minimum_size.x = 400
	_report.add_theme_constant_override("separation", 5)
	columns.add_child(_report)
	var council := VBoxContainer.new()
	council.custom_minimum_size.x = 560
	columns.add_child(council)
	_members.add_theme_constant_override("separation", 5)
	council.add_child(_members)


func open(sim: Simulation) -> void:
	show_council(sim)
	visible = true
	_close.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func show_council(sim: Simulation) -> void:
	var government := sim.government
	_room.show_government(government)
	_emblem.show_government(government.regime())
	_state.text = "Council of " + government.government_name()
	var review: Review = null if government.reviews.is_empty() else government.reviews.back()
	for list: Control in [_report, _members]:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
	if government.ending:
		_title.text = "THE END OF YOUR COMMAND"
	elif review:
		_title.text = "REVIEW OF YEAR %d" % review.year
	else:
		_title.text = "FIRST BRIEFING"
	_close.text = "Read the epilogue" if sim.is_over() else "Back to work"

	if government.ending:
		_report.add_child(_label(government.ending, "Value"))
	if review:
		_show_review(sim, review)
		var election := _latest_election(sim, review)
		if election:
			_report.add_child(_heading("ELECTION RESULT"))
			_report.add_child(_label(election.text.left(1).to_upper() + election.text.substr(1), "Value"))
	else:
		_report.add_child(_label(CouncilVoice.briefing(government), "Value"))
	_show_confidence(government)
	if sim.term_over:
		var left := government.mandates.filter(func(m: Mandate) -> bool: return m.state == Mandate.State.OPEN)
		if not left.is_empty():
			_report.add_child(_heading("LEFT TO WHOEVER COMES NEXT"))
			for mandate: Mandate in left:
				_report.add_child(_label(mandate.describe(sim), "Value"))
	elif sim.term_years:
		_report.add_child(_label("Your term ends with the review of Year %d." % sim.term_years, "Note"))
	if not sim.is_over():
		_show_retirement(sim)
	if not sim.is_over():
		_report.add_child(_heading("YOUR MANDATES"))
		for mandate in government.mandates:
			var card := MandateCard.new()
			_report.add_child(card)
			card.show_mandate(sim, mandate)
			card.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.focus_mode = Control.FOCUS_NONE
		var closing := CouncilVoice.closing(government.alignment)
		if closing and not government.mandates.is_empty():
			_report.add_child(_label(closing, "Note"))
		_show_occupations(sim)
		_show_taken(sim)
		_show_offers(sim)
		_show_overtures(sim)
		if sim.rivals and not sim.rivals.list.is_empty():
			_report.add_child(_heading("RULES OF ENGAGEMENT"))
			for rival in sim.rivals.list:
				var line := _label("Toward %s: %s%s. %s" % [rival.name, Rival.RULES_NAMES[rival.rules],
						_war_text(sim, rival) if rival.at_war else _treaty_text(sim, rival),
						Rival.RULES_TIPS[rival.rules]] + (" " + Overtures.MOOD_TEXT[sim.overtures.mood(sim, rival)] if rival.at_war and sim.overtures and not (rival.offering and sim.overtures.offer_from(rival).heard >= 0.0) else ""), "Value")
				line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				_report.add_child(line)
				if sim.war and sim.war.can_request_armistice(sim, rival, sim.now):
					var ask := Button.new()
					ask.text = "Request an armistice"
					ask.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
					ask.tooltip_text = ("Ask the council to approve an armistice with %s: the fighting stops, and claims, colonies "
							+ "and trade stay as they are. Hawks dislike it, the more so if the fleet is winning; Doves welcome it. "
							+ "The council votes in %d days on your staff's war estimate, which you can shade.") % [
							rival.name, War.VOTE_DAYS]
					ask.pressed.connect(func() -> void: armistice_requested.emit(rival))
					_report.add_child(ask)
				if sim.open_war and sim.open_war.can_ask(sim, rival, sim.now):
					var further := Button.new()
					further.name = "AskOpenWar"
					further.text = "Ask for open war"
					further.theme_type_variation = "Danger"
					further.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
					further.tooltip_text = ("The fleet could attack the home of %s and win the war there. %s would come for our colonies in earnest, with no "
							+ "ultimatum first. Everyone on the council is warier of this than of the war itself, and it moves the state toward Force. "
							+ "The council votes in %d days on your staff's war estimate, which you can shade.") % [
							rival.name, Rivals._capitalized(rival.name), War.VOTE_DAYS] + sim.weariness.note(sim)
					further.pressed.connect(func() -> void: open_war_requested.emit(rival))
					_report.add_child(further)
				_show_envoy(sim, rival)

	for i in government.councillors.size():
		var vote := review.votes[i] if review and i < review.votes.size() else -1
		_members.add_child(_member_row(sim, government.councillors[i], vote))
	if not sim.is_over():
		_show_opinion(sim)


# Proposing an envoy: the council's vote is certain, so it is shown before the Admiral commits.
func _show_envoy(sim: Simulation, rival: Rival) -> void:
	if sim.diplomacy == null or not sim.diplomacy.can_propose(sim, rival):
		return
	var cast := Diplomacy.envoy_votes(sim, rival)
	var agrees := Diplomacy.council_agrees(sim, rival)
	var yes := cast.count(true)
	var ask := Button.new()
	ask.name = "EnvoyButton"
	ask.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	ask.text = ("Send an envoy (council agrees, %d to %d)" if agrees else "Send an envoy in secret (council against, %d to %d)") % (
			[yes, cast.size() - yes] if agrees else [cast.size() - yes, yes])
	if not agrees and Refusals.is_backed(cast):
		ask.text = "Send an envoy in secret (the state allows no talks)"
	if agrees:
		ask.tooltip_text = ("The council names an envoy to open talks. It is your idea, not a mandate: if they come back with nothing, "
				+ "your next review loses %d points. You can send one to each rival once a year.") % absi(roundi(Diplomacy.NOTHING_POINTS))
	else:
		ask.theme_type_variation = "Danger"
		ask.tooltip_text = ("The council finds out when talks begin. That costs you %s Confidence and angers the Hawks. A treaty then holds "
				+ "only if the council votes for it. If it doesn't, %s trusts you less.") % [String.num(
				Diplomacy.QUIET_CONFIDENCE * RegimeRules.QUIET_ENVOY[sim.government.regime()], 1), rival.name]
	ask.pressed.connect(func() -> void: envoy_requested.emit(rival))
	_report.add_child(ask)


# Colonies rivals took by force, and leave to win them back.
func _show_occupations(sim: Simulation) -> void:
	if sim.retaking == null or sim.retaking.active().is_empty():
		return
	_report.add_child(_heading("OCCUPIED COLONIES"))
	for occupation in sim.retaking.active():
		var line := _label("%s, held by %s. Leave to retake it: %s." % [occupation.name(), occupation.rival.name,
				_lower_first(sim.retaking.leave_text(sim, occupation))], "Value")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_report.add_child(line)
		if sim.retaking.can_ask(sim, occupation):
			var ask := Button.new()
			ask.name = "AskRetake"
			ask.text = "Ask for leave to retake it"
			ask.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			ask.tooltip_text = ("The council votes in %d days. Hawks are for it, Doves against, and Industrialists for it the more, "
					+ "the bigger the colony was. Leave lasts a year, for this system only, and is not a war. "
					+ "Leave you don't use counts against you.") % Retaking.VOTE_DAYS
			ask.pressed.connect(func() -> void: retake_leave_requested.emit(occupation))
			_report.add_child(ask)


# Worlds taken from a rival still at war, and what to do with them in the peace.
func _show_taken(sim: Simulation) -> void:
	var worlds: Array[Landings.World] = []
	for rival in sim.rivals.list if sim.landings else ([] as Array[Rival]):
		worlds.append_array(sim.landings.held(rival))
	if worlds.is_empty():
		return
	_report.add_child(_heading("WORLDS TAKEN IN WAR"))
	for world in worlds:
		var cast := Landings.votes(sim, world)
		var keep := Landings.would_keep(sim, world)
		var line := _label("%s, taken from %s. %s, %d votes to %d." % [world.colony.name, world.rival.name,
				("The council has told its envoy to %s" if world.decided != Landings.Advice.NONE else "In a peace the council would %s") % (
				"keep it" if (world.decided == Landings.Advice.KEEP if world.decided != Landings.Advice.NONE else keep) else "give it back"),
				maxi(cast.x, cast.y), mini(cast.x, cast.y)], "Value")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_report.add_child(line)
		if world.decided != Landings.Advice.NONE:
			continue
		var row := HBoxContainer.new()
		for advice: Landings.Advice in [Landings.Advice.KEEP, Landings.Advice.GIVE_BACK]:
			var button := Button.new()
			var keeps := advice == Landings.Advice.KEEP
			button.name = "AdviseKeep" if keeps else "AdviseGiveBack"
			button.text = "Advise keeping it" if keeps else "Advise giving it back"
			button.disabled = world.advice == advice
			button.tooltip_text = ("Your advice counts as %s. " % ("two votes" if Landings.advice_votes(sim) == 2 else "one vote")) + (
					("%s signs only if the war has gone well for us, and stays hostile. The Doves like it even less.") % Rivals._capitalized(world.rival.name)
					if keeps else ("%s is half as likely again to make peace or an armistice, and trusts you more. The state moves toward "
					+ "Diplomacy, the Doves approve and the Hawks are furious.") % Rivals._capitalized(world.rival.name))
			button.pressed.connect(func() -> void: advice_given.emit(world, advice))
			row.add_child(button)
		_report.add_child(row)


const TERM_BUTTONS: Array[String] = ["", "Advise a colony", "Advise payments", "Advise a limit"]


# A beaten rival asks for terms, and the council chooses one.
func _show_offers(sim: Simulation) -> void:
	for offer in sim.open_war.offers if sim.open_war else ([] as Array[OpenWar.Offer]):
		if not offer.is_open():
			continue
		_report.add_child(_heading("TERMS FOR %s" % offer.rival.name.trim_prefix("the ").to_upper()))
		var cast := sim.open_war.votes(sim, offer)
		var line := _label("%s asks for an end to the war. The council chooses on Day %d. Now it would ask for %s, with %d of %d votes." % [
				Rivals._capitalized(offer.rival.name), roundi(offer.deadline), OpenWar.TERM_NAMES[sim.open_war.leading(sim, offer)],
				cast[sim.open_war.leading(sim, offer)], cast[1] + cast[2] + cast[3]], "Value")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_report.add_child(line)
		var world := sim.open_war.prize(sim, offer.rival)
		var row := HBoxContainer.new()
		for term: OpenWar.Term in [OpenWar.Term.COLONY, OpenWar.Term.REPARATIONS, OpenWar.Term.LIMIT]:
			if term == OpenWar.Term.COLONY and world == null:
				continue
			var button := Button.new()
			button.name = "Advise%s" % (OpenWar.Term.keys()[term] as String).capitalize()
			button.text = TERM_BUTTONS[term]
			button.disabled = offer.advice == term
			button.tooltip_text = "Your advice counts as %s. " % ("two votes" if Landings.advice_votes(sim) == 2 else "one vote")
			match term:
				OpenWar.Term.COLONY:
					button.tooltip_text += "%s becomes ours, with about %s people who never asked for it. It moves the state toward Force. Hawks want this." % [
							sim.stars[world.star].full_name(), Colony.people_text(world.people)]
				OpenWar.Term.REPARATIONS:
					button.tooltip_text += "It adds %d to each budget for %d years, unless we go to war again. Industrialists want this." % [
							roundi(OpenWar.PAYMENT), OpenWar.PAYMENT_YEARS]
				_:
					button.tooltip_text += "It keeps no more than %d warships for %d years. Doves want this." % [OpenWar.LIMIT_SHIPS, OpenWar.LIMIT_YEARS]
			button.pressed.connect(func() -> void: terms_advised.emit(offer, term))
			row.add_child(button)
		_report.add_child(row)


# A rival that has had enough of the war offers peace, and the council votes on it.
func _show_overtures(sim: Simulation) -> void:
	for offer in sim.overtures.offers if sim.overtures else ([] as Array[Overtures.Offer]):
		if not offer.is_open():
			continue
		_report.add_child(_heading("PEACE OFFER: %s" % offer.rival.name.trim_prefix("the ").to_upper()))
		var cast := Overtures.votes(sim, offer)
		var line := _label("%s offers peace, with each side keeping what it holds%s. The council votes on Day %d. Now it would %s it, %d votes to %d." % [
				Rivals._capitalized(offer.rival.name), " and %d a year for %d years" % [roundi(OpenWar.PAYMENT), Overtures.PAYMENT_YEARS] if offer.pays else "",
				roundi(offer.deadline), "accept" if Overtures.would_accept(sim, offer) else "turn down", maxi(cast.x, cast.y), mini(cast.x, cast.y)], "Value")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_report.add_child(line)
		var row := HBoxContainer.new()
		var weight := "Your advice counts as %s. " % ("two votes" if Landings.advice_votes(sim) == 2 else "one vote")
		for advice: Overtures.Advice in [Overtures.Advice.ACCEPT, Overtures.Advice.REFUSE]:
			var accepts := advice == Overtures.Advice.ACCEPT
			var button := Button.new()
			button.name = "AdvisePeace" if accepts else "AdviseWar"
			button.text = "Advise accepting it" if accepts else "Advise turning it down"
			button.disabled = offer.advice == advice
			button.tooltip_text = weight + (("The war ends and the state moves toward Diplomacy. The Doves approve, the Hawks don't. "
					+ "Worlds we took from it are kept or given back as the council votes, and colonies it took stay with it.") if accepts
					else ("The war goes on, and the state moves toward Force. It finds new heart and won't ask again for a year. The Doves are "
					+ "angry, the Hawks approve, and Sol grows wearier. Beating it at home in open war would win better terms."))
			button.pressed.connect(func() -> void: peace_advised.emit(offer, advice))
			row.add_child(button)
		_report.add_child(row)


static func _lower_first(text: String) -> String:
	return text.left(1).to_lower() + text.substr(1)


# The election held at the end of the year reviewed, if there was one.
static func _latest_election(sim: Simulation, review: Review) -> Opinion.Election:
	if review == null or sim.opinion.elections.is_empty() or sim.opinion.elections[-1].year != review.year:
		return null
	return sim.opinion.elections[-1]


func _show_review(sim: Simulation, review: Review) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var grade := _label(Review.GRADES[review.grade], "Clock")
	grade.autowrap_mode = TextServer.AUTOWRAP_OFF
	grade.add_theme_font_size_override("font_size", 46)
	grade.add_theme_color_override("font_color", GRADE_COLORS[review.grade])
	row.add_child(grade)
	var text := "Confidence %d → %d" % [roundi(review.confidence_before), roundi(review.confidence_after)]
	if review.verdict + review.remark and sim.government.ending == "":
		text += "\n" + review.verdict + review.remark
	var summary := _label(text, "Value")
	summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(summary)
	_report.add_child(row)

	for mandate in review.settled:
		var met := mandate.state == Mandate.State.MET
		var line := _label("%s  %s" % ["✓ Met" if met else "✗ Refused" if mandate.refused else "✗ Failed", mandate.describe(sim)], "Value")
		line.add_theme_color_override("font_color", MandateCard.OUTCOME_COLORS[mandate.state])
		_report.add_child(line)
	if review.settled.is_empty():
		_report.add_child(_label("No mandate came due. The council judged the fleet's routine work.", "Value"))
	for note in review.notes:
		_report.add_child(_label(note, "Note"))


func _show_confidence(government: Government) -> void:
	var text := "CONFIDENCE %d" % roundi(government.confidence)
	if government.on_probation() and government.ending == "":
		text += " · ON PROBATION"
	_report.add_child(_heading(text))
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = 8
	bar.show_percentage = false
	bar.value = government.confidence
	bar.modulate = MandatesPanel.confidence_color(government.confidence, government.probation_line())
	_report.add_child(bar)
	var service := "%s %s of %s, in office since Year %d." % [government.title(), government.admiral,
			government.government_name(), government.admiral_since]
	if government.removals and government.ending == "":
		service += " The council has removed %d before. After %d removals it abolishes the office." % [
				government.removals, Government.MAX_REMOVALS]
	_report.add_child(_label(service, "Note"))
	var regime := government.regime()
	var terms := RegimeRules.PERKS[regime]
	if RegimeRules.CONSTRAINTS[regime] != "":
		terms += " " + RegimeRules.CONSTRAINTS[regime]
	_report.add_child(_label("Under %s: %s" % [government.government_name(), terms], "Note"))


# Below the councillors: what the last poll said, or what the state says it did.
func _show_opinion(sim: Simulation) -> void:
	var opinion := sim.opinion
	var shown := opinion.published(sim)
	_members.add_child(_heading("THE PUBLIC"))
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 24)
	_members.add_child(pair)
	var support := Gauge.new()
	support.name = "Support"
	support.show_value(shown / 100.0)
	var warning := MandatesPanel.confidence_color(shown, 20.0)
	support.fill = ConsoleTheme.CHROME if warning == Color.WHITE else warning
	if Opinion.is_official(sim):
		pair.add_child(_gauge(support, "Support for the fleet", "%d%%, says the state" % roundi(shown),
				"The state's own figure. It publishes no other."))
		_show_weariness(sim, null)
		return
	support.before = opinion.last_poll[0] / 100.0
	# Three bars leave less room for their names.
	var weary := sim.weariness.value >= 1.0
	var off := "The white mark is the poll before. Polls can be off by %d, and both figures drift back toward 50." % roundi(Opinion.POLL_ERROR)
	pair.add_child(_gauge(support, "Support" if weary else "Support for the fleet", "%d · %s" % [roundi(shown), Opinion.word(Opinion.SUPPORT_WORDS, shown)],
			("Support: %d on the latest poll, %d on the one before. New councillors like an Admiral the public supports, and where "
			+ "there are elections the budget follows support by up to 6%%.\n") % [roundi(shown), roundi(opinion.last_poll[0])] + off))
	var appetite := Gauge.new()
	appetite.name = "Appetite"
	appetite.from = 0.5
	appetite.show_value(opinion.poll[1] / 100.0)
	appetite.before = opinion.last_poll[1] / 100.0
	appetite.fill = FACTION_COLORS[Councillor.Faction.HAWKS if opinion.poll[1] >= 50.0 else Councillor.Faction.DOVES]
	pair.add_child(_gauge(appetite, "Appetite" if weary else "Appetite for a fight", "%d · %s" % [roundi(opinion.poll[1]), Opinion.word(Opinion.APPETITE_WORDS, opinion.poll[1])],
			("Appetite for a fight: %d on the latest poll, %d on the one before. Left of the middle the public wants peace, right of it "
			+ "a fight. It sways votes on war and peace, and elections.\n") % [roundi(opinion.poll[1]), roundi(opinion.last_poll[1])] + off))
	_show_weariness(sim, pair)
	var share := opinion.budget_share(sim) * 100.0
	if absf(share) >= 0.5:
		_members.add_child(_label("On this poll, Sol would pay the fleet %d%% %s next year." % [roundi(absf(share)), "more" if share > 0.0 else "less"], "Note"))
	if not Opinion.holds_elections(sim):
		_members.add_child(_label("There are no elections.", "Note"))
		return
	var term := Opinion.ELECTION_YEARS * Economy.YEAR
	var days := ceili(Opinion.next_election(sim) * Economy.YEAR - sim.now)
	_members.add_child(_heading("NEXT ELECTION: %d DAY%s, AT THE END OF YEAR %d" % [days, "" if days == 1 else "S", Opinion.next_election(sim)]))
	var wait := Gauge.new()
	wait.name = "Election"
	wait.parts = Opinion.ELECTION_YEARS
	wait.stretch = 1.0 - Opinion.CAMPAIGN_DAYS / float(term)
	wait.show_value(1.0 - days / float(term))
	wait.tooltip_text = "Each part is a year. The outlined end is the campaign, the last %d days before the voters choose." % Opinion.CAMPAIGN_DAYS
	_members.add_child(wait)
	# Too far off for the polls to say much.
	if days <= Economy.YEAR:
		_members.add_child(_label(opinion.forecast(sim), "Value"))


# How tired Sol is of war, once it is at all. Where the state publishes no figure, the staff's word for it.
func _show_weariness(sim: Simulation, pair: Control) -> void:
	var tired := sim.weariness
	if tired.value < 1.0:
		return
	var because := tired.because()
	if pair:
		var bar := Gauge.new()
		bar.name = "Weariness"
		bar.show_value(tired.value / 100.0)
		bar.limits.assign([Weariness.STARTS[1] / 100.0, Weariness.STARTS[2] / 100.0])
		if tired.stage != Weariness.Stage.RESTED:
			bar.fill = ConsoleTheme.HOSTILE
		pair.add_child(_gauge(bar, "Weariness", "%d · %s" % [roundi(tired.value), Weariness.STAGE_NAMES[tired.stage].to_lower()],
				("How tired Sol is of war%s. It grows while a war lasts and wears off slowly in peace. It lowers support and the appetite "
				+ "for a fight. Sol is tired from %d and exhausted from %d.\n") % [": " + because if because else "",
				roundi(Weariness.STARTS[1]), roundi(Weariness.STARTS[2])] + tired.effect(sim)))
	if tired.stage != Weariness.Stage.RESTED:
		_members.add_child(_label("%s: %s. %s" % ["Tired of war" if tired.stage == Weariness.Stage.TIRED else "Worn out by war",
				because, tired.effect(sim)] if pair else "Your staff say people are %s. %s" % [
				"tired of war" if tired.stage == Weariness.Stage.TIRED else "worn out by war", tired.effect(sim)], "Note"))


# A figure's name and value over its bar.
static func _gauge(bar: Gauge, title: String, reading: String, tip: String) -> Control:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.tooltip_text = tip
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top)
	var name_label := _label(title, "Note")
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_label)
	var value_label := _label(reading, "Value")
	value_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(value_label)
	box.add_child(bar)
	return box


func _show_retirement(sim: Simulation) -> void:
	var button := MenuButton.new()
	button.name = "Retire"
	button.flat = false
	button.text = "Retire and name a successor…"
	var bar := sim.government.retirement_bar(sim)
	button.disabled = bar != ""
	button.tooltip_text = bar if bar else ("You carry on as the officer you choose, with Confidence at %d. "
			+ "The other officers start out one band cooler.") % Government.NOMINEE_CONFIDENCE
	var nominees := sim.government.nominees(sim)
	for officer in nominees:
		button.get_popup().add_item("%s · %s" % [officer.titled_name(), Councillor.BAND_NAMES[officer.band()]])
	button.get_popup().index_pressed.connect(func(index: int) -> void: successor_picked.emit(nominees[index]))
	_report.add_child(button)


# The vote is the grade they gave at the latest review, or -1.
func _member_row(sim: Simulation, member: Councillor, vote: int) -> Control:
	var card := PanelContainer.new()
	card.theme_type_variation = "Card"
	card.tooltip_text = "%s %s" % [Councillor.FACTION_AIMS[member.faction], Councillor.TRAIT_EFFECTS[member.character]]
	var row := HBoxContainer.new()
	card.add_child(row)
	row.add_theme_constant_override("separation", 10)
	var face := Portrait.new(FACE)
	face.show_person(sim, member)
	row.add_child(face)
	var lines := VBoxContainer.new()
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 1)
	row.add_child(lines)
	var top := HBoxContainer.new()
	lines.add_child(top)
	var who := _label(member.name, "SystemEntry")
	who.autowrap_mode = TextServer.AUTOWRAP_OFF
	who.add_theme_color_override("font_color", FACTION_COLORS[member.faction])
	top.add_child(who)
	var kind := _label("%s · %s" % [
			Councillor.FACTION_NAMES[member.faction], Councillor.TRAIT_NAMES[member.character]], "Note")
	kind.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(kind)
	var band := _label(Councillor.BAND_NAMES[member.band()], "Note")
	band.autowrap_mode = TextServer.AUTOWRAP_OFF
	band.add_theme_color_override("font_color", BAND_COLORS[member.band()])
	var liking := Pips.new(Councillor.BAND_NAMES.size(), Vector2(10, 7))
	liking.name = "Liking"
	liking.show_count(member.band() + 1, BAND_COLORS[member.band()])
	# The word first, so that the pips line up down the panel.
	top.add_child(band)
	top.add_child(liking)
	var under := HBoxContainer.new()
	lines.add_child(under)
	var wants := _label("Wants: " + member.project.describe(sim) if member.project
			else "Has no request of their own", "Note")
	wants.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	under.add_child(wants)
	var election := _latest_election(sim, null if sim.government.reviews.is_empty() else sim.government.reviews.back())
	if election and election.member == member:
		# Whoever held the seat before cast its vote.
		var fresh := _label("Newly elected", "Note")
		fresh.autowrap_mode = TextServer.AUTOWRAP_OFF
		fresh.add_theme_color_override("font_color", ConsoleTheme.FRIENDLY)
		under.add_child(fresh)
	elif vote >= 0:
		var points := Conduct.points(sim.government.reviews.back().conduct, member.faction)
		var cast := _label("Voted" if roundi(points) == 0 else "Conduct %s · Voted" % Conduct.signed(points), "Note")
		cast.name = "Cast"
		cast.autowrap_mode = TextServer.AUTOWRAP_OFF
		under.add_child(cast)
		var voted := _label(Review.GRADES[vote], "DataBold")
		voted.name = "Voted"
		voted.autowrap_mode = TextServer.AUTOWRAP_OFF
		var badge := StyleBoxFlat.new()
		badge.bg_color = GRADE_COLORS[vote]
		badge.set_corner_radius_all(3)
		badge.content_margin_left = 7
		badge.content_margin_right = 7
		voted.add_theme_stylebox_override("normal", badge)
		voted.add_theme_color_override("font_color", ConsoleTheme.BACKGROUND)
		under.add_child(voted)
	var brief := Button.new()
	brief.text = "Brief"
	brief.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brief.disabled = not sim.government.can_brief(sim)
	brief.tooltip_text = ("You have already briefed a councillor this year" if brief.disabled
			else "Win some goodwill. You can brief one councillor a year.")
	brief.pressed.connect(func() -> void: brief_requested.emit(member))
	row.add_child(brief)
	for child: Control in [row, lines, top, who, kind, band, under, wants]:
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card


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


static func _war_text(sim: Simulation, rival: Rival) -> String:
	var text := ", at war since Day %d" % rival.war_day
	if rival.rules == Rival.Rules.WAR:
		text += " and in open war since Day %d" % rival.open_day
	var pending := sim.war.pending_armistice(rival) if sim.war else null
	if pending:
		return text + "; the council has approved an armistice, waiting for a frigate to carry it to the border"
	if rival.offering and sim.overtures.offer_from(rival) and sim.overtures.offer_from(rival).heard >= 0.0:
		text += ", in a ceasefire while the council weighs its offer of peace"
	elif sim.diplomacy and sim.diplomacy.ceasefire_with(rival) and not rival.offering:
		text += ", in a ceasefire while peace talks go on"
	else:
		var envoy := sim.diplomacy.active_envoy() if sim.diplomacy else null
		if envoy and envoy.peace and envoy.rival == rival:
			text += "; the council is suing for peace"
	return text


static func _treaty_text(sim: Simulation, rival: Rival) -> String:
	var treaty := sim.diplomacy.treaty_with(rival) if sim.diplomacy else null
	if treaty == null or treaty.heard < 0.0:
		var armistice := sim.war.armistice_with(rival) if sim.war else null
		if armistice and armistice.heard >= 0.0:
			return ", under the armistice of Day %d" % roundi(armistice.heard)
		return ""
	return ", under the treaty of Day %d (%s)" % [roundi(treaty.heard), "; ".join(treaty.terms(sim))]
