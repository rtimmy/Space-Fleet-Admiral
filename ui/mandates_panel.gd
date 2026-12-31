class_name MandatesPanel
extends PanelContainer
## What the council wants and how much it trusts the Admiral. Always in view, over
## a corner of the map.

signal star_picked(star_id: int)
signal council_requested
signal battles_requested
signal readiness_requested
signal budget_requested
signal threats_requested
## The Admiral decided what to do about an incident.
signal incident_decided(incident: Rivals.Incident, choice: Rivals.Choice)
## The Admiral answered an ultimatum.
## The Admiral refused to carry out an order.
signal mandate_refused(mandate: Mandate)
## The Admiral picks how to deal with an uprising.
signal uprising_ordered(uprising: Uprisings.Uprising, choice: Uprisings.Choice)
## The Admiral tells the council that an uprising is a small dispute.
signal uprising_played_down(uprising: Uprisings.Uprising)
## The Admiral tells the council about it after all.
signal uprising_owned_up(uprising: Uprisings.Uprising)
## The Admiral speaks to the public about something that went wrong, or keeps silent.
signal statement_made(statement: Opinion.Statement, answer: Opinion.Answer)
## The Admiral recognizes a colony that broke away, or refuses to.
signal declaration_answered(declaration: Independence.Declaration, recognize: bool)
## The Admiral agrees to or refuses what a colony asks for.
signal reserve_called(price: Reserve.Price)
signal demand_answered(demand: Demands.Demand, answer: Demands.Answer)
signal petition_answered(petition: Separatism.Petition, agree: bool)
signal ultimatum_answered(ultimatum: Rivals.Ultimatum, given: Rivals.Answer)
## The Admiral shaded a war estimate, entered or withdrew a dissent, or sent it to the vote.
signal war_shaded(motion: War.Motion, change: int)
signal war_dissent(motion: War.Motion, dissent: bool)
signal war_sent(motion: War.Motion)
## The Admiral asks the council for war on a rival that crossed a red line.
signal war_requested(crossing: Credibility.Crossing)
## The Admiral entered a dissent against the envoy's mission.
signal envoy_dissent
## The Admiral reports what the fleet saw of a rival's breaches, or sets it aside.
signal breach_reported(treaty: Diplomacy.Treaty)
signal breach_set_aside(treaty: Diplomacy.Treaty)

const EMBLEM := 64
static var UPRISING_CHOICES := {
	Uprisings.Choice.PROMISE: ["Promise it", "Give it what it asked for. It gives back the port once supplies arrive, or a frigate has stood guard for 60 days. Other colonies learn that this works, and may petition at once."],
	Uprisings.Choice.CHARTER: ["Offer a charter", "An envoy ship or a frigate carries the offer from Sol, and talks take 30 days. The more loyal the colony, the likelier it accepts; an envoy ship helps. It then governs itself and sends home half of what it makes, for good. The Hawks object."],
	Uprisings.Choice.PRESSURE: ["Close the port", "Frigates in orbit let nothing through. After 60 days it gives in or hardens: the more loyal it is, and the more frigates, the likelier it gives in. Its grievance remains."],
	Uprisings.Choice.FORCE: ["Use force", "The first frigate there whose commanding officer will fire takes the port. It ends at once, and about one person in seven dies. Its loyalty collapses, every other colony's falls by 12, the Doves turn on you and the state moves toward Force."],
	Uprisings.Choice.LET_GO: ["Let it go", "The colony leaves and becomes a state of its own, which you recognize. It costs half the Confidence and review points of losing it against your will: %d and %d. The Hawks object, and it starts out trusting you more." % [
			roundi(Independence.CONFIDENCE * Independence.LET_GO), roundi(Independence.REVIEW * Independence.LET_GO)]],
}
const RECOGNIZE_TIP := "It becomes a neighbor that trusts you more, and an envoy can offer it a treaty. The Doves approve, the Hawks object, and the state moves toward Diplomacy."
const NOT_RECOGNIZE_TIP := "It trusts you less. If you closed its port or used force there, it turns hostile. The Hawks approve, the Doves object, and the state moves toward Force."
static var DEFEND_TIP := "The Hawks approve and the Doves object, and voters grow readier for a fight. If the public supports the fleet, at 50 or more, support rises by %d. If not, it sounds like an excuse and support falls by %d." % [
		roundi(Opinion.DEFEND_SUPPORT), roundi(Opinion.DEFEND_SUPPORT)]
const PLAY_DOWN_TIP := "Tell the council it is a small dispute. It gives no mandate and the news media report nothing, so you have time to settle it. But people talk: first come rumors, then the council finds out. A frigate sent there makes talk likelier, and force or losing the colony gives it away at once. Being found out counts as a misreport, and the public thinks less of you."
static var OWN_UP_TIP := "Tell the council before it finds out. It costs %d Confidence for telling it late, but isn't a misreport. The council gives its mandate and the news media report it." % roundi(Uprisings.LATE_CONFIDENCE)
const PETITION_TIPS: Array[String] = [
	"A promise: supplies must reach it within a year of your answer. Kept, its loyalty rises by 15. Broken, it falls by 20.",
	"A promise: a frigate must stand guard there for 60 days within a year of your answer. Kept, its loyalty rises by 15. Broken, it falls by 20. Keeping one there after that helps more.",
	"It sends home 30% less from now on, and its loyalty rises by 15. The Industrialists think less of you.",
	"It speaks in the council from now on, and its loyalty rises by 15. The Hawks think less of you.",
]
const PETITION_REFUSE_TIP := "Its loyalty falls by 10, and it may work slowly. Leaving it unanswered costs 15."
## Kept clear at the bottom of the map, for the zoom buttons and the bar saying what needs the Admiral.
const CLEAR_BELOW := 106.0

# The cards scroll when there are too many to fit above the zoom buttons.
var _scroll := ScrollContainer.new()
var _content := VBoxContainer.new()
var _incidents := VBoxContainer.new()
var _shown_incidents := ""
var _list := VBoxContainer.new()
# What the cards in _incidents are about, in the same order.
var _waiting: Array = []
# Only the top row is shown.
var _folded := false
var _fold := Button.new()
var _cards: Array[MandateCard] = []
var _confidence := Label.new()
var _bar := ProgressBar.new()
var _battles := Button.new()
var _readiness := Button.new()


func _init() -> void:
	theme_type_variation = "Overlay"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	add_child(rows)
	var top := HBoxContainer.new()
	rows.add_child(top)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 4)
	top.add_child(titles)
	_confidence.theme_type_variation = "Value"
	titles.add_child(_confidence)
	_bar.custom_minimum_size.y = 8
	_bar.show_percentage = false
	titles.add_child(_bar)
	var button := Button.new()
	button.name = "Council"
	button.text = "Council"
	button.tooltip_text = "Meet the council and see the latest review"
	button.pressed.connect(council_requested.emit)
	top.add_child(button)
	_battles.name = "Battles"
	_battles.text = "Battles"
	_battles.tooltip_text = "Read battle reports and watch the battles"
	_battles.pressed.connect(battles_requested.emit)
	top.add_child(_battles)
	_readiness.name = "Readiness"
	_readiness.text = "Readiness"
	_readiness.tooltip_text = "Read the latest quarterly readiness report"
	_readiness.pressed.connect(readiness_requested.emit)
	top.add_child(_readiness)
	var budget := Button.new()
	budget.name = "Budget"
	budget.text = "Budget"
	budget.tooltip_text = "Where the fleet's money comes from and goes, this year and ahead"
	budget.pressed.connect(budget_requested.emit)
	top.add_child(budget)
	var threats := Button.new()
	threats.name = "Threats"
	threats.text = "Threats"
	threats.tooltip_text = "Read the Director of Fleet Intelligence's yearly threat assessment"
	threats.pressed.connect(threats_requested.emit)
	top.add_child(threats)
	_fold.name = "Fold"
	_fold.pressed.connect(toggle_fold)
	top.add_child(_fold)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	rows.add_child(_scroll)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 6)
	_content.minimum_size_changed.connect(_fit)
	_scroll.add_child(_content)
	_incidents.add_theme_constant_override("separation", 5)
	_content.add_child(_incidents)
	_list.add_theme_constant_override("separation", 5)
	_content.add_child(_list)


func _ready() -> void:
	get_parent_control().resized.connect(_fit)
	_fit()


# Makes the cards as tall as they need, up to the room there is on the map.
func _fit() -> void:
	if not is_inside_tree():
		return
	var room := get_parent_control().size.y - position.y - CLEAR_BELOW - (get_combined_minimum_size().y - _scroll.custom_minimum_size.y)
	_scroll.custom_minimum_size.y = minf(_content.get_combined_minimum_size().y, maxf(room, 0.0))
	reset_size.call_deferred()


func show_mandates(sim: Simulation) -> void:
	var government := sim.government
	_confidence.text = "Confidence %d%s" % [
			roundi(government.confidence),
			" · relieved" if government.ending else " · term over" if sim.term_over else " · on probation" if government.on_probation() else ""]
	_bar.value = government.confidence
	_battles.visible = not sim.combat.battles.is_empty()
	_readiness.visible = not sim.readiness.reports.is_empty()
	_readiness.theme_type_variation = "Primary" if sim.readiness.draft() else ""
	_bar.modulate = confidence_color(government.confidence, government.probation_line())
	_show_incidents(sim)
	while _cards.size() < government.mandates.size():
		var card := MandateCard.new()
		card.offers_refusal = true
		card.picked.connect(_pick.bind(card))
		card.refused.connect(mandate_refused.emit)
		_list.add_child(card)
		_cards.append(card)
	for i in _cards.size():
		_cards[i].visible = i < government.mandates.size()
		if _cards[i].visible:
			_cards[i].show_mandate(sim, government.mandates[i])
	show_fold()


## Forgets the last game. Its decisions can look the same as this one's.
func clear() -> void:
	_shown_incidents = ""
	_waiting = []
	for card in _incidents.get_children() + _list.get_children():
		card.get_parent().remove_child(card)
		card.queue_free()
	_cards.clear()


## Folds the cards away to see the map behind them, or shows them again.
func toggle_fold() -> void:
	_folded = not _folded
	show_fold()


func show_fold() -> void:
	_scroll.visible = not _folded
	var count := _waiting.size() + _cards.filter(func(c: MandateCard) -> bool: return c.visible).size()
	_fold.text = "+ %d" % count if _folded else "–"
	_fold.tooltip_text = "%s (%s). A new decision opens it by itself." % [
			"Show the mandates and decisions" if _folded else "Fold the mandates and decisions away", KeyBindings.label(KeyBindings.Action.FOLD)]
	# Shrink again when there are fewer.
	reset_size.call_deferred()


## Flashes the card of a mandate or a decision, so the eye finds it.
func point_to(item: Object) -> void:
	if _folded:
		toggle_fold()
	var card: Control
	if item is Mandate:
		for shown in _cards:
			if shown.visible and shown.mandate == item:
				card = shown
	elif _waiting.has(item):
		card = _incidents.get_child(_waiting.find(item))
	if card == null or not is_inside_tree():
		return
	_scroll_to(card)
	var tween := card.create_tween().set_loops(3)
	tween.tween_property(card, "modulate", Color(1.9, 1.9, 1.9), 0.15)
	tween.tween_property(card, "modulate", Color.WHITE, 0.25)


# Scrolls to a decision's card, if it is still waiting.
func _reveal(item: Object) -> void:
	if _waiting.has(item):
		_scroll_to(_incidents.get_child(_waiting.find(item)))


# The cards are laid out a frame or two after they change.
func _scroll_to(card: Control) -> void:
	for i in 2:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if is_instance_valid(card) and card.is_inside_tree():
		_scroll.ensure_control_visible(card)


# A card for each ultimatum and incident waiting for the Admiral, with the choices.
func _show_incidents(sim: Simulation) -> void:
	var motions: Array[War.Motion] = sim.war.open_motions() if sim.war else []
	var ultimatums: Array[Rivals.Ultimatum] = sim.rivals.open_ultimatums() if sim.rivals else []
	var open: Array[Rivals.Incident] = sim.rivals.open_incidents() if sim.rivals else []
	var envoy: Diplomacy.Envoy = sim.diplomacy.active_envoy() if sim.diplomacy else null
	var envoys: Array = [envoy] if envoy else []
	var watched: Array = sim.diplomacy.treaties.filter(func(t: Diplomacy.Treaty) -> bool:
		return t.in_force and not (t.heard_as(Diplomacy.Heard.NEW) + t.heard_as(Diplomacy.Heard.PENDING)).is_empty()) \
			if sim.diplomacy else []
	var truces: Array = sim.war.armistices.filter(func(a: War.Armistice) -> bool: return a.is_pending()) if sim.war else []
	var crossed: Array = sim.credibility.open_crossings() if sim.credibility else []
	var demands: Array = sim.demands.waiting(sim) if sim.demands else []
	var crisis: Array = [sim.reserve.offer(sim)] if sim.reserve else []
	crisis = crisis.filter(func(c: Reserve.Crisis) -> bool: return c != null)
	var petitions: Array = sim.separatism.waiting(sim) if sim.separatism else []
	var uprisings: Array = sim.uprisings.known(sim) if sim.uprisings else []
	var declared: Array = sim.independence.open() if sim.independence else []
	var statements: Array = sim.opinion.open_statements() if sim.opinion else []
	var campaigns: Array = [sim.opinion.campaign] if sim.opinion and sim.opinion.campaign else []
	var waiting: Array = watched + envoys + truces + motions + crossed + declared + uprisings + demands + crisis + petitions + ultimatums + open + statements + campaigns
	var key := ",".join(waiting.map(func(it: Object) -> String:
		if it is Diplomacy.Envoy:
			return "%d-%s-%d" % [it.get_instance_id(), it.news, int(it.dissent)]
		if it is Diplomacy.Treaty:
			return "%d-%d-%d" % [it.get_instance_id(), it.heard_as(Diplomacy.Heard.NEW).size(),
					it.heard_as(Diplomacy.Heard.PENDING).size()]
		if it is Uprisings.Uprising:
			return "%d-%d-%d-%d-%d" % [it.get_instance_id(), it.choice, it.news, int(Uprisings.can_play_down(it)),
					roundi(sim.uprisings.talk_chance(sim, it) * 100.0) if Uprisings.can_own_up(it) else -1]
		if it is Demands.Demand:
			return "%d-%d-%d-%s" % [it.get_instance_id(), int(Demands.known_camp(sim, it)), _percent(sim.demands.bluff_chance(sim, it)),
					ColonyCard.guard(sim, it.star)]
		if it is Reserve.Crisis:
			# Made afresh each time, so it goes by what it says.
			return "%s-%d-%d-%d" % [it.what, sim.reserve.left(sim), Reserve.can_wait(sim).size(),
					int(Reserve.can_pay(sim, Reserve.Price.CONFIDENCE))]
		if it is Credibility.Crossing:
			return "%d-%d" % [it.get_instance_id(), int(sim.war.can_ask_for_war(sim, it.rival))]
		if it is Opinion.Campaign:
			return "%d-%s" % [it.get_instance_id(), sim.opinion.forecast(sim)]
		if it is Opinion.Statement:
			return "%d-%d" % [it.get_instance_id(), roundi(sim.opinion.blame_cost(sim))]
		return str(it.get_instance_id()) + ("-%d-%d" % [it.outlook, int(it.dissent)] if it is War.Motion else "")))
	if key == _shown_incidents:
		for i in waiting.size():
			var card := _incidents.get_child(i)
			(card.get_meta("due") as Label).text = _days_left(sim, waiting[i])
			if card.has_meta("gauge"):
				(card.get_meta("gauge") as Gauge).show_value(_gone(sim, waiting[i]))
		return
	_shown_incidents = key
	var fresh_items := waiting.filter(func(item: Object) -> bool: return not _waiting.any(func(old: Object) -> bool:
		return old == item or old is Reserve.Crisis and item is Reserve.Crisis))
	if not fresh_items.is_empty():
		_folded = false
		_reveal.call_deferred(fresh_items[0])
	_waiting = waiting
	for child in _incidents.get_children():
		_incidents.remove_child(child)
		child.queue_free()
	for treaty: Diplomacy.Treaty in watched:
		var fresh := treaty.heard_as(Diplomacy.Heard.NEW)
		var pending := treaty.heard_as(Diplomacy.Heard.PENDING)
		var lines: Array[String] = []
		for sighting in fresh + pending:
			lines.append(("• " if sighting.state == Diplomacy.Heard.NEW else "• Reported: ") + sighting.line(sim))
		var body := "What the fleet has seen of %s breaking the treaty:\n%s" % [treaty.rival.name, "\n".join(lines)]
		if not pending.is_empty():
			body += "\nThe council hears your report with the next quarterly report."
		var choices: Array = []
		if not fresh.is_empty():
			choices.append(["Report it to the council", BREACH_REPORT_TIP % Diplomacy.evidence(fresh + pending),
					breach_reported.emit.bind(treaty)])
			choices.append(["Set it aside", BREACH_ASIDE_TIP, breach_set_aside.emit.bind(treaty)])
		_add_card(treaty.rival, "TREATY WATCH: %s" % treaty.rival.name.trim_prefix("the ").to_upper(),
				_days_left(sim, treaty), body, choices)
	if envoy:
		var choices: Array = []
		if envoy.stage == Diplomacy.Stage.WAITING and not envoy.dissent and not envoy.requested:
			choices.append(["Enter a dissent", ENVOY_DISSENT_TIP, envoy_dissent.emit])
		var body := "%s, to %s at %s%s. Rules: %s.\n%s%s" % [envoy.title(), envoy.rival.name,
				" to sue for peace" if envoy.peace else "",
				sim.stars[envoy.border].full_name(), envoy.rules_text(sim),
				"" if envoy.stage == Diplomacy.Stage.WAITING else envoy.news,
				"\nYou have entered a dissent." if envoy.dissent
				else "\nThe council doesn't know." if envoy.quiet and not envoy.found_out else ""]
		_add_card(envoy.rival, "%s %s" % ["PEACE ENVOY TO" if envoy.peace else "ENVOY TO", envoy.rival.name.trim_prefix("the ").to_upper()],
				_days_left(sim, envoy), body, choices,
				ConsoleTheme.FRIENDLY)
	for truce: War.Armistice in truces:
		_add_card(truce.rival, "FLAG OF TRUCE: %s" % truce.rival.name.trim_prefix("the ").to_upper(), _days_left(sim, truce),
				"The council approved an armistice with %s. Send any frigate to a system next to its space to carry the request under a flag of truce; %s answers when it gets there." % [
				truce.rival.name, truce.rival.name], [], ConsoleTheme.FRIENDLY)
	for motion in motions:
		var choices: Array = []
		if motion.outlook < mini(War.Outlook.CAN_WIN, motion.staff_outlook + 1):
			choices.append(["Rosier ▲", ARMISTICE_ROSIER_TIP if motion.armistice else ROSIER_TIP,
					func() -> void: war_shaded.emit(motion, 1)])
		if motion.outlook > maxi(War.Outlook.CANNOT_WIN, motion.staff_outlook - 1):
			choices.append(["Grimmer ▼", ARMISTICE_GRIMMER_TIP if motion.armistice else GRIMMER_TIP,
					func() -> void: war_shaded.emit(motion, -1)])
		if motion.armistice or motion.requested:
			pass
		elif motion.dissent:
			choices.append(["Withdraw dissent", "Take your dissent off the record before the vote.",
					func() -> void: war_dissent.emit(motion, false)])
		else:
			choices.append(["Enter a dissent", DISSENT_TIP, func() -> void: war_dissent.emit(motion, true)])
		choices.append(["Send it now", "The council votes at once on the estimate as it stands.",
				func() -> void: war_sent.emit(motion)])
		_add_card(motion.rival, "%s: %s" % ["ARMISTICE REQUEST" if motion.armistice else "OPEN WAR MOTION" if motion.open else "WAR MOTION",
				motion.rival.name.trim_prefix("the ").to_upper()], _days_left(sim, motion),
				motion.text(), choices, ConsoleTheme.FRIENDLY if motion.armistice else ConsoleTheme.HOSTILE)
	for crossing: Credibility.Crossing in crossed:
		var choices: Array = []
		if sim.war.can_ask_for_war(sim, crossing.rival):
			choices.append(["Ask the council for war", ASK_WAR_TIP + sim.weariness.note(sim), func() -> void: war_requested.emit(crossing)])
		_add_card(crossing.rival, "RED LINE CROSSED: %s" % crossing.rival.name.trim_prefix("the ").to_upper(), _days_left(sim, crossing),
				("%s struck at %s, behind your red line. Answer by fighting its warships anywhere, or by asking the "
				+ "council for war. Answered: +%d credibility with it, and the Hawks approve. Unanswered: %d with it, "
				+ "half that with every other rival, and the Hawks and the council think less of you.") % [
				_capitalized(crossing.rival.name), sim.stars[crossing.star].full_name(), roundi(Credibility.LINE_HELD),
				roundi(Credibility.LINE_FAILED)], choices)
	for uprising: Uprisings.Uprising in uprisings:
		var choices: Array = []
		for choice: Uprisings.Choice in UPRISING_CHOICES:
			if choice != uprising.choice and (choice != Uprisings.Choice.PROMISE or Uprisings.can_promise(uprising)):
				choices.append([UPRISING_CHOICES[choice][0], UPRISING_CHOICES[choice][1],
						func() -> void: uprising_ordered.emit(uprising, choice)])
		if Uprisings.can_play_down(uprising):
			choices.append(["Play it down", PLAY_DOWN_TIP, func() -> void: uprising_played_down.emit(uprising)])
		if Uprisings.can_own_up(uprising):
			choices.append(["Tell the council", OWN_UP_TIP, func() -> void: uprising_owned_up.emit(uprising)])
		_add_card(null, "UPRISING AT %s" % uprising.colony.name.to_upper(), _days_left(sim, uprising),
				"Its people hold the port, and want %s. When last heard from they were %s. %s" % [
				Uprisings.demand_text(uprising), {"Devoted": "devoted to Sol", "Loyal": "loyal to Sol", "Wavering": "wavering",
				"Disloyal": "disloyal to Sol"}[Separatism.word(uprising.colony.last_known(sim.now).loyalty)],
				Uprisings.orders_text(uprising)] + _leaving_note(sim, uprising), choices, ConsoleTheme.HOSTILE, _secret_note(sim, uprising), "Uprising")
		if Uprisings.can_own_up(uprising):
			_add_wait(sim, uprising, ConsoleTheme.STALE)
			var odds := Gauge.new()
			odds.name = "Odds"
			odds.fill = ConsoleTheme.STALE
			odds.show_value(sim.uprisings.talk_chance(sim, uprising))
			odds.tooltip_text = "The chance each month, out of 100%"
			var alert := _incidents.get_child(-1).find_child("Warning", true, false)
			alert.add_sibling(odds)
	for declaration: Independence.Declaration in declared:
		_add_card(declaration.state, "INDEPENDENCE: %s" % declaration.state.name.trim_prefix("the ").to_upper(), _days_left(sim, declaration),
				"%s was a colony of Sol. It asks you to recognize %s." % [
				sim.stars[declaration.star].short_name(), declaration.state.name], [
				["Recognize it", RECOGNIZE_TIP, func() -> void: declaration_answered.emit(declaration, true)],
				["Refuse", NOT_RECOGNIZE_TIP, func() -> void: declaration_answered.emit(declaration, false)],
			])
	for demand: Demands.Demand in demands:
		_add_demand(sim, demand)
	for trouble: Reserve.Crisis in crisis:
		_add_reserve(sim, trouble)
	for petition: Separatism.Petition in petitions:
		_add_card(null, "PETITION FROM %s" % petition.colony.name.to_upper(), _days_left(sim, petition),
				petition.text() + (" It is already working slowly. Turned down again, it may rise." if petition.colony.last_known(sim.now).slowdown else ""), [
				["Promise it" if petition.is_promise() else "Agree", PETITION_TIPS[petition.demand],
						func() -> void: petition_answered.emit(petition, true)],
				["Refuse", PETITION_REFUSE_TIP, func() -> void: petition_answered.emit(petition, false)],
			], ConsoleTheme.FRIENDLY, "", "Petition")
	for ultimatum in ultimatums:
		_add_card(ultimatum.rival, "ULTIMATUM FROM %s" % ultimatum.rival.name.trim_prefix("the ").to_upper(), _days_left(sim, ultimatum),
				ultimatum.text(sim) + THREAT_NOTES[ultimatum.known_threat()] + _outlook_note(sim, ultimatum), [
					["Give in", _give_in_tip(sim, ultimatum), func() -> void:
						ultimatum_answered.emit(ultimatum, Rivals.Answer.GIVE_IN)],
					["Refuse", _refuse_tip(ultimatum), func() -> void: ultimatum_answered.emit(ultimatum, Rivals.Answer.REFUSE)],
				])
	for incident in open:
		var choices: Array = []
		for choice: Rivals.Choice in [Rivals.Choice.STAND_BY, Rivals.Choice.REPRIMAND, Rivals.Choice.RELIEVE,
				Rivals.Choice.COVER_UP]:
			choices.append([Rivals.CHOICE_NAMES[choice], CHOICE_TIPS[choice],
					func() -> void: incident_decided.emit(incident, choice)])
		_add_card(incident.rival, "INCIDENT WITH %s" % incident.rival.name.trim_prefix("the ").to_upper(), _days_left(sim, incident),
				incident.text(), choices)
	for statement: Opinion.Statement in statements:
		_add_card(null, "A WORD TO THE PUBLIC", _days_left(sim, statement),
				"%s. Journalists ask what you have to say." % _capitalized(statement.what), [
				["Take responsibility", "Support rises by about %d, the Doves approve and voters grow less keen on a fight, but it costs %d Confidence." % [
						roundi(Opinion.BLAME_SUPPORT), roundi(sim.opinion.blame_cost(sim))],
						func() -> void: statement_made.emit(statement, Opinion.Answer.BLAME)],
				["Defend the fleet", DEFEND_TIP, func() -> void: statement_made.emit(statement, Opinion.Answer.DEFEND)],
				["Say nothing", "Nothing changes.", func() -> void: statement_made.emit(statement, Opinion.Answer.SILENCE)],
			], ConsoleTheme.FRIENDLY, "", "Statement")
	for campaign: Opinion.Campaign in campaigns:
		_add_card(null, "ELECTION CAMPAIGN", _days_left(sim, campaign),
				sim.opinion.forecast(sim) + " One council seat is at stake.", [], ConsoleTheme.FRIENDLY, "", "Election")
		_add_wait(sim, campaign, ConsoleTheme.FRIENDLY)


# How likely an uprising the council doesn't know of is to come out.
static func _secret_note(sim: Simulation, uprising: Uprisings.Uprising) -> String:
	if not Uprisings.can_own_up(uprising):
		return ""
	var chance := roundi(sim.uprisings.talk_chance(sim, uprising) * 100.0)
	return "RUMORS ARE SPREADING: %d%% chance each month that the council learns the truth" % chance if uprising.rumored \
			else "KEPT FROM THE COUNCIL: %d%% chance each month that people talk" % chance


# What headquarters has heard about a colony in revolt leaving, and who is courting it.
static func _leaving_note(sim: Simulation, uprising: Uprisings.Uprising) -> String:
	var text := ""
	if uprising.warning_heard:
		text = " It says it will declare independence after about Day %d. A frigate in orbit would hold it back." % roundi(
				uprising.warned + Independence.NOTICE_DAYS)
	if Uprisings.can_play_down(uprising):
		text += " The council hears of it on Day %d." % ceili(uprising.heard + Uprisings.BRIEF_DAYS)
	var suitor := sim.independence.known_suitor(sim, uprising.colony)
	return text + (" %s is courting it." % _capitalized(suitor.name) if suitor else "")


# The emblem of the rival it is about, or else an icon, stands beside the heading. A warning stands out below the text.
func _add_card(rival: Rival, heading: String, due: String, body: String, choices: Array,
		color := ConsoleTheme.HOSTILE, warning := "", icon := "") -> void:
	var card := PanelContainer.new()
	card.theme_type_variation = "Card"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	card.add_child(rows)
	var title := Label.new()
	title.theme_type_variation = "Category"
	title.text = heading
	title.add_theme_color_override("font_color", color)
	var left := Label.new()
	left.theme_type_variation = "Note"
	left.text = due
	card.set_meta("due", left)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	rows.add_child(top)
	if rival:
		top.add_child(Emblem.of_rival(rival, EMBLEM))
	elif icon:
		var picture := MandateIcon.new()
		picture.heading = icon
		picture.tint = color
		top.add_child(picture)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(titles)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titles.add_child(title)
	titles.add_child(left)
	var text := Label.new()
	text.theme_type_variation = "Value"
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 280
	text.text = body
	rows.add_child(text)
	if warning:
		var alert := Label.new()
		alert.name = "Warning"
		alert.theme_type_variation = "Value"
		alert.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		alert.custom_minimum_size.x = 280
		alert.text = warning
		alert.add_theme_color_override("font_color", ConsoleTheme.STALE)
		rows.add_child(alert)
	var buttons := GridContainer.new()
	buttons.columns = 2
	rows.add_child(buttons)
	for choice: Array in choices:
		var button := Button.new()
		button.text = choice[0]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.tooltip_text = choice[1]
		button.pressed.connect(choice[2])
		buttons.add_child(button)
	_incidents.add_child(card)


const CHOICE_TIPS := {
	Rivals.Choice.STAND_BY: "Hawks approve, Doves don't. The officer is grateful, and the rival holds a grudge.",
	Rivals.Choice.REPRIMAND: "Doves approve, Hawks don't. The rival may step back. A proud officer may resign.",
	Rivals.Choice.RELIEVE: ("Doves approve more, Hawks mind more. The officer goes ashore when the ship reaches Sol. "
			+ "The rival is likelier to step back. A proud officer may resign."),
	Rivals.Choice.COVER_UP: ("Nothing happens now. Even odds the rival's own account comes out: then everyone thinks "
			+ "worse of you, and Doves count it twice at the review."),
}
const ANSWER_TIPS := {
	Rivals.Demand.HAND_OVER: ("The colony and its routes are gone at once. %s; Hawks are furious, Doves relieved, and Industrialists angrier the "
			+ "bigger the colony. The rival stays content for four years."),
	Rivals.Demand.PULL_BACK: ("Frigates have 60 days to leave every system within 2 jumps of its space, and must stay "
			+ "out for a year. Costs 4 Confidence and 5 points at the review. If it finds a frigate there, the deal is off."),
	Rivals.Demand.DISMANTLE: ("The shipyard is gone at once, with any ship being built there, and none may be built there "
			+ "for four years. The colony stays yours. Costs 6 Confidence and 7 points at the review; Hawks are angry, "
			+ "Doves relieved. The rival stays content for four years."),
}
const BREACH_REPORT_TIP := ("Put these sightings in the next quarterly report. The council will protest, suspend the "
		+ "treaty or let it go. The evidence weighs %.1f: a high-confidence sighting counts 1, a moderate one half, a low one "
		+ "a fifth. Doves defend their treaty, and if the sightings were wrong it may come out.")
const BREACH_ASIDE_TIP := "Keep these sightings to yourself. The treaty goes on binding the fleet."
const ENVOY_DISSENT_TIP := ("Put on record that you advise against this mission or its rules. The Doves think less "
		+ "of you at once. If the envoy is attacked or killed, the review counts it half.")
const ROSIER_TIP := ("Send the council an outlook one step better than your staff's. Councillors lean toward war "
		+ "on a better outlook. If the war goes badly, the council may find out at the review: Doves count it twice.")
const GRIMMER_TIP := ("Send the council an outlook one step worse than your staff's. Councillors lean away from war "
		+ "on a worse outlook. If the war goes well, the council may find out at the review: Hawks count it twice.")
const ARMISTICE_ROSIER_TIP := ("Send the council an outlook one step better than your staff's. Councillors lean "
		+ "against an armistice on a better outlook. If it is signed and the war later resumes and goes badly, the "
		+ "council may find out at the review: Doves count it twice.")
const ARMISTICE_GRIMMER_TIP := ("Send the council an outlook one step worse than your staff's. Councillors lean "
		+ "toward an armistice on a worse outlook. If the fleet was ahead when it was signed, the council may find "
		+ "out at the review: Hawks count it twice.")
const DISSENT_TIP := ("Put on record that you advise against this war. Councillors who trust you lean against it. "
		+ "The Hawks think less of you when the vote is held. If the council votes for war and it goes badly, "
		+ "frigates lost to this rival count half at the review.")
const ASK_WAR_TIP := ("The staff draft a war estimate and the council votes in 30 days. Asking answers the red "
		+ "line, whichever way the vote goes.")
const REFUSE_TIP := ("Hawks approve, Doves don't. For two years it goes looking for a fight every quarter, with one "
		+ "more warship. Silence counts as refusing.")

## By what agents say of the threat, if anything.
const REFUSE_COLONY_TIPS := {
	Rivals.Threat.UNDECIDED: (" It may be bluffing, or it may blockade the colony and take it if frigates don't "
			+ "drive it away in time. Frigates on guard there, or a red line it believes in, may keep it from trying."),
	Rivals.Threat.MEANT: (" It isn't bluffing: it will blockade the colony if it can, and take it if frigates don't "
			+ "drive it away in time. Frigates on guard there, or a red line it believes in, may keep it from trying."),
	Rivals.Threat.BLUFF: " It is bluffing: it won't blockade the colony over this refusal.",
}
const THREAT_NOTES := {
	Rivals.Threat.UNDECIDED: "",
	Rivals.Threat.MEANT: " Your agents say it means to take the colony.",
	Rivals.Threat.BLUFF: " Your agents say it is bluffing.",
}


func _add_reserve(sim: Simulation, crisis: Reserve.Crisis) -> void:
	var waiting := Reserve.can_wait(sim).size()
	var count := sim.reserve.left(sim)
	var body := "%s. The council would lend you %s from storage, ready at Sol in %d days and yours for a year. It pays the upkeep." % [
			_capitalized(crisis.what), "two old frigates" if count == 2 else "an old frigate", roundi(Reserve.READY_DAYS)]
	if waiting:
		body += " %d mandate%s would get another year." % [waiting, "" if waiting == 1 else "s"]
	var note := "They have %d%% of a new frigate's hull. They can be called once in three years, and one that is lost isn't replaced. The Hawks approve%s." % [
			roundi(Ship.RESERVE_HULL * 100.0), "" if crisis.is_grave else ", and the Doves don't"]
	var choices := []
	if Reserve.can_pay(sim, Reserve.Price.CONFIDENCE):
		choices.append(["For %d Confidence" % roundi(Reserve.CONFIDENCE_COST), note,
				func() -> void: reserve_called.emit(Reserve.Price.CONFIDENCE)])
	choices.append(["For %d of next year's budget" % roundi(Reserve.BUDGET_COST), note,
			func() -> void: reserve_called.emit(Reserve.Price.BUDGET)])
	_add_card(null, "CALL UP THE RESERVE", _days_left(sim, crisis), body, choices, ConsoleTheme.FRIENDLY, "", "Petition")


func _add_demand(sim: Simulation, demand: Demands.Demand) -> void:
	var colony := demand.colony
	var pay := ["Pay", "They take %s, and this clan leaves the system alone for a year. The Hawks think less of you, and each payment makes demands higher everywhere for two years."
			% demand.goods_text(), func() -> void: demand_answered.emit(demand, Demands.Answer.PAY)]
	var guard := ColonyCard.guard(sim, demand.star) + "."
	if Demands.known_camp(sim, demand):
		_add_card(null, "RAIDERS CAMPED AT %s" % colony.name.to_upper(), _days_left(sim, demand),
				"%s have settled in. Nothing gets through, and they go on taking what the colony makes. They would still leave for %s, or if as many frigates came. %s"
				% [_capitalized(demand.who()), demand.goods_text(), guard], [pay], ConsoleTheme.HOSTILE, "", "Uprising")
		return
	var chance := _percent(sim.demands.bluff_chance(sim, demand))
	_add_card(null, "RAIDERS AT %s" % colony.name.to_upper(), _days_left(sim, demand),
			"%s want %s. They will be back about Day %d. If as many frigates are on guard there by then, they won't try anything. %s" % [
			_capitalized(demand.who()), demand.goods_text(), roundi(demand.returns), guard], [
			pay,
			["Refuse", "Without enough of a guard they take half of what the colony has, and it makes half as much for 90 days. Then they leave.",
					func() -> void: demand_answered.emit(demand, Demands.Answer.REFUSE)],
			["Bluff (%d%%)" % chance, "Say that the fleet is coming. They believe it more the more frigates they have seen there lately. If they don't, they take three quarters of what the colony has.",
					func() -> void: demand_answered.emit(demand, Demands.Answer.BLUFF)],
		], ConsoleTheme.HOSTILE, "", "Uprising")


# To the nearest five.
static func _percent(chance: float) -> int:
	return roundi(chance * 20.0) * 5


# What the staff think of the fleet's chances, which decides what handing a colony over costs.
static func _outlook_note(sim: Simulation, ultimatum: Rivals.Ultimatum) -> String:
	if ultimatum.demand != Rivals.Demand.HAND_OVER or sim.war == null:
		return ""
	return " Your staff's view of a war: %s." % War.OUTLOOK_NAMES[
			sim.war.staff_outlook(sim, ultimatum.rival, sim.now)].to_lower()


static func _refuse_tip(ultimatum: Rivals.Ultimatum) -> String:
	return REFUSE_TIP + (REFUSE_COLONY_TIPS[ultimatum.known_threat()] if ultimatum.demand == Rivals.Demand.HAND_OVER else "")


static func _give_in_tip(sim: Simulation, ultimatum: Rivals.Ultimatum) -> String:
	var tip: String = ANSWER_TIPS[ultimatum.demand]
	if ultimatum.demand != Rivals.Demand.HAND_OVER:
		return tip
	var helpless := sim.rivals.fleet_helpless(sim, ultimatum.rival, sim.now)
	return tip % ("Costs no Confidence or points at the review, since the fleet cannot win" if helpless else
			"Costs %d Confidence and %d points at the review (nothing if your staff said the fleet cannot win)" % [
			roundi(Rivals.HAND_OVER_CONFIDENCE), roundi(Rivals.HAND_OVER_REVIEW)])


# Puts a bar on the newest card that fills as its day comes nearer.
func _add_wait(sim: Simulation, item: Object, color: Color) -> void:
	var card := _incidents.get_child(-1)
	var gauge := Gauge.new()
	gauge.custom_minimum_size.y = 6
	gauge.fill = color
	gauge.show_value(_gone(sim, item))
	card.set_meta("gauge", gauge)
	card.get_child(0).add_child(gauge)
	card.get_child(0).move_child(gauge, 1)


# How much of a campaign, or of the month before people may talk of an uprising, is over: from 0 to 1.
static func _gone(sim: Simulation, item: Object) -> float:
	if item is Uprisings.Uprising:
		return 1.0 - float(Uprisings.next_talk(item, sim.now)) / Uprisings.TALK_DAYS
	return 1.0 - (item.deadline - sim.now) / Opinion.CAMPAIGN_DAYS


static func _days_left(sim: Simulation, item: Object) -> String:
	if item is Diplomacy.Envoy:
		return "News from Day %d" % roundi(item.news_day) if item.stage != Diplomacy.Stage.WAITING else \
				"Waiting at Sol for a ship"
	if item is Diplomacy.Treaty:
		return "Next report Day %d" % Readiness.next_report_day(ceili(sim.now))
	if item is Uprisings.Uprising:
		return "Since Day %d" % roundi(item.began) + (" · people may talk in %d d" % Uprisings.next_talk(item, sim.now)
				if Uprisings.can_own_up(item) else "")
	if item is Reserve.Crisis:
		return "An offer: nothing happens if you leave it"
	var days := maxi(0, ceili(item.deadline - sim.now))
	var plural := "" if days == 1 else "s"
	if item is War.Motion:
		return "The council votes in %d day%s, on the estimate as it stands" % [days, plural]
	if item is War.Armistice:
		return "A frigate must reach the border within %d day%s, or the request lapses" % [days, plural]
	if item is Credibility.Crossing:
		return "Answer within %d day%s, or the line is broken" % [days, plural]
	if item is Independence.Declaration:
		return "Answer within %d day%s, or it takes your silence as a refusal" % [days, plural]
	if item is Demands.Demand:
		return ("Camped since Day %d" % roundi(item.camped) if Demands.known_camp(sim, item)
				else "Answer within %d day%s, or they rob the colony and make camp there" % [days, plural])
	if item is Separatism.Petition:
		return "Answer within %d day%s, or it takes your silence as a refusal" % [days, plural]
	if item is Opinion.Campaign:
		return "The voters choose in %d day%s" % [days, plural]
	if item is Opinion.Statement:
		return "The news media lose interest in %d day%s" % [days, plural]
	if item is Rivals.Ultimatum:
		return "Answer within %d day%s, or it takes your silence as a refusal" % [days, plural]
	return "Decide within %d day%s, or the fleet takes silence as standing by the officer" % [days, plural]


func _pick(card: MandateCard) -> void:
	if card.mandate.star >= 0:
		star_picked.emit(card.mandate.star)


static func _capitalized(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


static func confidence_color(confidence: float, probation := Government.PROBATION) -> Color:
	if confidence < probation:
		return ConsoleTheme.HOSTILE
	return ConsoleTheme.STALE if confidence < 40.0 else Color.WHITE
