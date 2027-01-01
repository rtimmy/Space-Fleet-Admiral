class_name DecisionCards
extends VBoxContainer
## The cards of what waits for the Admiral, all laid out alike: the deadline and what silence means, how old
## the news is, what happened, and the choices. Under each choice are who approves or objects and what it
## costs. The tooltip only adds detail. The inbox borrows the cards for its list.

## The Admiral decided what to do about an incident.
signal incident_decided(incident: Rivals.Incident, choice: Rivals.Choice)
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
## The Admiral calls up the reserve, at a price.
signal reserve_called(price: Reserve.Price)
## The Admiral answers raiders.
signal demand_answered(demand: Demands.Demand, answer: Demands.Answer)
## The Admiral agrees to or refuses what a colony asks for.
signal petition_answered(petition: Separatism.Petition, agree: bool)
## The Admiral answered an ultimatum.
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
## What each costs, as short as can be.
static var UPRISING_PRICES := {
	Uprisings.Choice.PROMISE: "It gives back the port once you deliver. Other colonies learn that this works.",
	Uprisings.Choice.CHARTER: "Talks take 30 days. If it accepts, it governs itself and sends home half of what it makes, for good.",
	Uprisings.Choice.PRESSURE: "Needs frigates in orbit. After 60 days it gives in or hardens. Its grievance remains.",
	Uprisings.Choice.FORCE: "Needs a frigate whose commanding officer will fire. One person in seven dies, and every other colony's loyalty falls by 12.",
	Uprisings.Choice.LET_GO: "It becomes a state of its own. Costs %d Confidence and %d points at the review." % [
			roundi(Independence.CONFIDENCE * Independence.LET_GO), roundi(Independence.REVIEW * Independence.LET_GO)],
}
const PETITION_PRICES: Array[String] = [
	"Supplies must reach it within a year. Kept, its loyalty rises by 15. Broken, it falls by 20.",
	"A frigate must guard it for 60 days within a year. Kept, its loyalty rises by 15. Broken, it falls by 20.",
	"It sends home 30% less from now on. Its loyalty rises by 15.",
	"It speaks in the council from now on. Its loyalty rises by 15.",
]
const CHOICE_PRICES := {
	Rivals.Choice.STAND_BY: "The officer is grateful. The rival holds a grudge.",
	Rivals.Choice.REPRIMAND: "The rival may step back. A proud officer may resign.",
	Rivals.Choice.RELIEVE: "The officer goes ashore at Sol. The rival is likelier to step back. A proud officer may resign.",
	Rivals.Choice.COVER_UP: "Nothing happens now. Even odds that it comes out, and then everyone thinks worse of you.",
}
const REFUSE_COLONY_PRICES := {
	Rivals.Threat.UNDECIDED: " It may blockade the colony, or be bluffing.",
	Rivals.Threat.MEANT: " It will blockade the colony and try to take it.",
	Rivals.Threat.BLUFF: " It won't blockade the colony over this.",
}
## Deadlines this near stand out, in days.
const SOON := 30.0
## Feelings from this many points up get two arrows.
const STRONG := 5.0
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

var cards: Array[Control] = []
# What the Chief of Staff says about each, or null, and what the answers are called.
var _advice: Array[ChiefOfStaff.Advice] = []
var _spoken: Array[Dictionary] = []
# What the cards are about, in the same order.
var _waiting: Array = []
var _shown := ""


## Forgets the last game. Its decisions can look the same as this one's.
func clear() -> void:
	_shown = ""
	_drop_cards()


## What the Chief of Staff says about a decision, or null.
func advice_for(target: Variant) -> ChiefOfStaff.Advice:
	var at := cards.find(card_for(target))
	return _advice[at] if at >= 0 else null


## What each answer to a decision is called when it is spoken of.
func spoken_for(target: Variant) -> Dictionary:
	var at := cards.find(card_for(target))
	return _spoken[at] if at >= 0 else {}


# The answers to a decision that the staff may advise: [the button's text, what they call it]. The text is
# "" for one that needs no button.
static func _answers(sim: Simulation, item: Object) -> Dictionary:
	if item is Rivals.Ultimatum:
		return {Rivals.Answer.GIVE_IN: ["Give in", "Give in"], Rivals.Answer.REFUSE: ["Refuse", "Refuse"]}
	if item is Rivals.Incident:
		var result := {}
		for choice: Rivals.Choice in CHOICE_PRICES:
			result[choice] = [Rivals.CHOICE_NAMES[choice], Rivals.CHOICE_NAMES[choice]]
		return result
	if item is Demands.Demand:
		if Demands.known_camp(sim, item):
			return {Demands.Answer.PAY: ["Pay", "Pay"], Demands.Answer.REFUSE: ["", "Drive them out"]}
		return {Demands.Answer.PAY: ["Pay", "Pay"], Demands.Answer.REFUSE: ["Refuse", "Refuse"],
				Demands.Answer.BLUFF: ["Bluff (%d%%)" % _percent(sim.demands.bluff_chance(sim, item)), "Bluff"]}
	if item is Credibility.Crossing:
		return {ChiefOfStaff.YES: ["Ask the council for war", "Ask the council for war"], ChiefOfStaff.NO: ["", "Answer with the fleet"]}
	if item is War.Motion:
		return {ChiefOfStaff.Estimate.SEND: ["Send it now", "Send it as it is"], ChiefOfStaff.Estimate.ROSIER: ["Rosier ▲", "Make it rosier"],
				ChiefOfStaff.Estimate.GRIMMER: ["Grimmer ▼", "Make it grimmer"], ChiefOfStaff.Estimate.DISSENT: ["Enter a dissent", "Enter a dissent"]}
	if item is Diplomacy.Treaty:
		return {ChiefOfStaff.YES: ["Report it to the council", "Report it"], ChiefOfStaff.NO: ["Set it aside", "Set it aside"]}
	if item is Uprisings.Uprising:
		var result := {}
		for choice: Uprisings.Choice in UPRISING_CHOICES:
			result[choice] = ["", "Keep to your orders"] if choice == item.choice else [UPRISING_CHOICES[choice][0], UPRISING_CHOICES[choice][0]]
		return result
	if item is Independence.Declaration:
		return {ChiefOfStaff.YES: ["Recognize it", "Recognize it"], ChiefOfStaff.NO: ["Refuse", "Refuse"]}
	if item is Separatism.Petition:
		var agree := "Promise it" if item.is_promise() else "Agree"
		return {ChiefOfStaff.YES: [agree, agree], ChiefOfStaff.NO: ["Refuse", "Refuse"]}
	if item is Opinion.Statement:
		return {Opinion.Answer.BLAME: ["Take responsibility", "Take responsibility"], Opinion.Answer.DEFEND: ["Defend the fleet", "Defend the fleet"],
				Opinion.Answer.SILENCE: ["Say nothing", "Say nothing"]}
	if item is Reserve.Crisis:
		var trust := "For %d Confidence" % roundi(Reserve.CONFIDENCE_COST)
		var money := "For %d of next year's budget" % roundi(Reserve.BUDGET_COST)
		return {Reserve.Price.CONFIDENCE: [trust, "Call them up, f" + trust.substr(1)], Reserve.Price.BUDGET: [money, "Call them up, f" + money.substr(1)],
				ChiefOfStaff.WAIT: ["", "Hold them back"]}
	return {}


# Asks the Chief of Staff about every card, and outlines the answer they would give.
func _take_advice(sim: Simulation) -> void:
	_advice.clear()
	_spoken.clear()
	for i in cards.size():
		var answers := _answers(sim, _waiting[i])
		var buttons := {}
		for button: Button in cards[i].find_children("*", "Button", true, false):
			buttons[button.text] = button
		var open := []
		var spoken := {}
		# With nothing to press there is nothing to decide.
		for answer: int in answers if not buttons.is_empty() else {}:
			if answers[answer][0] == "" or buttons.has(answers[answer][0]):
				open.append(answer)
				spoken[answer] = answers[answer][1]
		var advice := ChiefOfStaff.advise(sim, _waiting[i], open)
		_advice.append(advice)
		_spoken.append(spoken)
		var pick: Button = buttons.get(answers[advice.answer][0]) if advice else null
		for button: Button in buttons.values():
			var look := &"Primary" if button == pick else &""
			if button.theme_type_variation != look:
				button.theme_type_variation = look


## The card about a target of an Attention.Item, or null.
func card_for(target: Variant) -> Control:
	for i in _waiting.size():
		if is_same(_waiting[i], target) or target is String and target == Attention.RESERVE and _waiting[i] is Reserve.Crisis:
			return cards[i]
	return null


# Wherever the inbox has put them.
func _drop_cards() -> void:
	for card in cards:
		card.get_parent().remove_child(card)
		card.queue_free()
	cards.clear()
	_advice.clear()
	_spoken.clear()
	_waiting = []


## Makes a card for each decision that waits for the Admiral, with the choices, and gives back the targets
## of those that are new.
func show_decisions(sim: Simulation) -> Array:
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
	# An election can change who is there to approve.
	key += "/%s" % [sim.government.councillors.map(func(c: Councillor) -> int: return c.faction)]
	for ultimatum in ultimatums:
		key += "/%s%s" % [_outlook_note(sim, ultimatum), ultimatum.threat_known]
	if key == _shown:
		for i in waiting.size():
			var card := cards[i]
			_show_dates(card, sim, waiting[i])
			if card.has_meta("gauge"):
				(card.get_meta("gauge") as Gauge).show_value(_gone(sim, waiting[i]))
		_take_advice(sim)
		return []
	_shown = key
	var fresh_items := waiting.filter(func(item: Object) -> bool: return not _waiting.any(func(old: Object) -> bool:
		return old == item or old is Reserve.Crisis and item is Reserve.Crisis))
	_drop_cards()
	_waiting = waiting
	_council_of(sim.government)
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
			var weight := Diplomacy.evidence(fresh + pending)
			choices.append(["Report it to the council", BREACH_REPORT_TIP % weight, breach_reported.emit.bind(treaty),
					"The council protests, suspends the treaty or lets it go. The evidence weighs %.1f; one sure sighting weighs 1." % weight])
			choices.append(["Set it aside", BREACH_ASIDE_TIP, breach_set_aside.emit.bind(treaty),
					"Nobody hears of these sightings. The treaty still binds the fleet."])
		_add_card(treaty.rival, "TREATY WATCH: %s" % treaty.rival.name.trim_prefix("the ").to_upper(),
				_days_left(sim, treaty), body, choices)
	if envoy:
		var choices: Array = []
		if envoy.stage == Diplomacy.Stage.WAITING and not envoy.dissent and not envoy.requested:
			choices.append(["Enter a dissent", ENVOY_DISSENT_TIP, envoy_dissent.emit,
					"If the envoy is attacked or killed, the review counts it half.", {Councillor.Faction.DOVES: -Diplomacy.DISSENT_COST}])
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
					func() -> void: war_shaded.emit(motion, 1), _shade_price(motion, 1)])
		if motion.outlook > maxi(War.Outlook.CANNOT_WIN, motion.staff_outlook - 1):
			choices.append(["Grimmer ▼", ARMISTICE_GRIMMER_TIP if motion.armistice else GRIMMER_TIP,
					func() -> void: war_shaded.emit(motion, -1), _shade_price(motion, -1)])
		if motion.armistice or motion.requested:
			pass
		elif motion.dissent:
			choices.append(["Withdraw dissent", "Take your dissent off the record before the vote.",
					func() -> void: war_dissent.emit(motion, false), "It comes off the record before the vote."])
		else:
			choices.append(["Enter a dissent", DISSENT_TIP, func() -> void: war_dissent.emit(motion, true),
					"Councillors who trust you lean against war. If it goes badly, lost frigates count half at the review.",
					{Councillor.Faction.HAWKS: -War.DISSENT_COST}])
		choices.append(["Send it now", "The council votes at once on the estimate as it stands.",
				func() -> void: war_sent.emit(motion), "The council votes on the estimate as it stands."])
		_add_card(motion.rival, "%s: %s" % ["ARMISTICE REQUEST" if motion.armistice else "OPEN WAR MOTION" if motion.open else "WAR MOTION",
				motion.rival.name.trim_prefix("the ").to_upper()], _days_left(sim, motion),
				motion.text(), choices, ConsoleTheme.FRIENDLY if motion.armistice else ConsoleTheme.HOSTILE)
	for crossing: Credibility.Crossing in crossed:
		var choices: Array = []
		if sim.war.can_ask_for_war(sim, crossing.rival):
			choices.append(["Ask the council for war", ASK_WAR_TIP + sim.weariness.note(sim), func() -> void: war_requested.emit(crossing),
					"The council votes in 30 days. Asking answers the red line, whichever way it votes." + sim.weariness.note(sim),
					{Councillor.Faction.HAWKS: Credibility.LINE_HAWKS}])
		_add_card(crossing.rival, "RED LINE CROSSED: %s" % crossing.rival.name.trim_prefix("the ").to_upper(), _days_left(sim, crossing),
				("%s struck at %s, behind your red line. Answer by fighting its warships anywhere, or by asking the "
				+ "council for war. Answered: +%d credibility with it. Unanswered: %d with it, "
				+ "half that with every other rival, and the Hawks and the council think less of you.") % [
				_capitalized(crossing.rival.name), sim.stars[crossing.star].full_name(), roundi(Credibility.LINE_HELD),
				roundi(Credibility.LINE_FAILED)], choices)
	for uprising: Uprisings.Uprising in uprisings:
		var choices: Array = []
		for choice: Uprisings.Choice in UPRISING_CHOICES:
			if choice != uprising.choice and (choice != Uprisings.Choice.PROMISE or Uprisings.can_promise(uprising)):
				choices.append([UPRISING_CHOICES[choice][0], UPRISING_CHOICES[choice][1],
						func() -> void: uprising_ordered.emit(uprising, choice), UPRISING_PRICES[choice], _uprising_feelings(sim, uprising, choice)])
		if Uprisings.can_play_down(uprising):
			choices.append(["Play it down", PLAY_DOWN_TIP, func() -> void: uprising_played_down.emit(uprising),
					"No mandate and no news, so you have time. But people may talk, and being found out counts as a misreport."])
		if Uprisings.can_own_up(uprising):
			choices.append(["Tell the council", OWN_UP_TIP, func() -> void: uprising_owned_up.emit(uprising),
					"Costs %d Confidence for telling it late, but isn't a misreport. The news media hear of it too." % roundi(Uprisings.LATE_CONFIDENCE)])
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
			var alert := cards[-1].find_child("Warning", true, false)
			alert.add_sibling(odds)
	for declaration: Independence.Declaration in declared:
		_add_card(declaration.state, "INDEPENDENCE: %s" % declaration.state.name.trim_prefix("the ").to_upper(), _days_left(sim, declaration),
				"%s was a colony of Sol. It asks you to recognize %s." % [
				sim.stars[declaration.star].short_name(), declaration.state.name], [
				["Recognize it", RECOGNIZE_TIP, func() -> void: declaration_answered.emit(declaration, true),
						"It trusts you more, and can sign a treaty. The state moves toward Diplomacy.", Independence.RECOGNIZE_FEELINGS],
				["Refuse", NOT_RECOGNIZE_TIP, func() -> void: declaration_answered.emit(declaration, false),
						("It turns hostile, since you closed its port or used force." if declaration.forced else "It trusts you less.")
						+ " The state moves toward Force.", Independence.REFUSE_FEELINGS],
			])
	for demand: Demands.Demand in demands:
		_add_demand(sim, demand)
	for trouble: Reserve.Crisis in crisis:
		_add_reserve(sim, trouble)
	for petition: Separatism.Petition in petitions:
		_add_card(null, "PETITION FROM %s" % petition.colony.name.to_upper(), _days_left(sim, petition),
				petition.text() + (" It is already working slowly. Turned down again, it may rise." if petition.colony.last_known(sim.now).slowdown else ""), [
				["Promise it" if petition.is_promise() else "Agree", PETITION_TIPS[petition.demand],
						func() -> void: petition_answered.emit(petition, true), PETITION_PRICES[petition.demand],
						Separatism.GRANT_FEELINGS.get(petition.demand, {})],
				["Refuse", PETITION_REFUSE_TIP, func() -> void: petition_answered.emit(petition, false),
						"Its loyalty falls by 10, and it may work slowly. Silence costs 15."],
			], ConsoleTheme.FRIENDLY, "", "Petition")
	for ultimatum in ultimatums:
		_add_card(ultimatum.rival, "ULTIMATUM FROM %s" % ultimatum.rival.name.trim_prefix("the ").to_upper(), _days_left(sim, ultimatum),
				ultimatum.text(sim) + THREAT_NOTES[ultimatum.known_threat()] + _outlook_note(sim, ultimatum), [
					["Give in", _give_in_tip(sim, ultimatum), func() -> void:
						ultimatum_answered.emit(ultimatum, Rivals.Answer.GIVE_IN), _give_in_price(sim, ultimatum), _give_in_feelings(sim, ultimatum)],
					["Refuse", _refuse_tip(ultimatum), func() -> void: ultimatum_answered.emit(ultimatum, Rivals.Answer.REFUSE),
						"For two years it looks for a fight every quarter, with one more warship."
						+ (REFUSE_COLONY_PRICES[ultimatum.known_threat()] if ultimatum.demand == Rivals.Demand.HAND_OVER else ""),
						Rivals.REFUSE_FEELINGS],
				])
	for incident in open:
		var choices: Array = []
		for choice: Rivals.Choice in [Rivals.Choice.STAND_BY, Rivals.Choice.REPRIMAND, Rivals.Choice.RELIEVE,
				Rivals.Choice.COVER_UP]:
			choices.append([Rivals.CHOICE_NAMES[choice], CHOICE_TIPS[choice],
					func() -> void: incident_decided.emit(incident, choice), CHOICE_PRICES[choice], Rivals.CHOICE_FEELINGS.get(choice, {})])
		_add_card(incident.rival, "INCIDENT WITH %s" % incident.rival.name.trim_prefix("the ").to_upper(), _days_left(sim, incident),
				incident.text(), choices)
	for statement: Opinion.Statement in statements:
		_add_card(null, "A WORD TO THE PUBLIC", _days_left(sim, statement),
				"%s. Journalists ask what you have to say." % _capitalized(statement.what), [
				["Take responsibility", "Support rises by about %d, the Doves approve and voters grow less keen on a fight, but it costs %d Confidence." % [
						roundi(Opinion.BLAME_SUPPORT), roundi(sim.opinion.blame_cost(sim))],
						func() -> void: statement_made.emit(statement, Opinion.Answer.BLAME),
						"Costs %d Confidence. Support rises by about %d, and voters grow less keen on a fight." % [roundi(sim.opinion.blame_cost(sim)), roundi(Opinion.BLAME_SUPPORT)],
						{Councillor.Faction.DOVES: Opinion.BLAME_DOVES}],
				["Defend the fleet", DEFEND_TIP, func() -> void: statement_made.emit(statement, Opinion.Answer.DEFEND),
						"Support rises by %d if it is 50 or more, and falls by %d if not. Voters grow readier for a fight." % [roundi(Opinion.DEFEND_SUPPORT), roundi(Opinion.DEFEND_SUPPORT)],
						Opinion.DEFEND_FEELINGS],
				["Say nothing", "", func() -> void: statement_made.emit(statement, Opinion.Answer.SILENCE), "Nothing changes."],
			], ConsoleTheme.FRIENDLY, "", "Statement")
	for campaign: Opinion.Campaign in campaigns:
		_add_card(null, "ELECTION CAMPAIGN", _days_left(sim, campaign),
				sim.opinion.forecast(sim) + " One council seat is at stake.", [], ConsoleTheme.FRIENDLY, "", "Election")
		_add_wait(sim, campaign, ConsoleTheme.FRIENDLY)
	for i in cards.size():
		_show_dates(cards[i], sim, waiting[i])
	_take_advice(sim)
	return fresh_items.map(func(item: Object) -> Variant: return Attention.RESERVE if item is Reserve.Crisis else item)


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
# The factions with a seat on the council, for the cards made next.
var _seated: Array[Councillor.Faction] = []


# Each choice is [label, tooltip, what it does, its price, how the factions take it], the last two if any.
func _add_card(rival: Rival, heading: String, due: String, body: String, choices: Array,
		color := ConsoleTheme.HOSTILE, warning := "", icon := "") -> void:
	var card := PanelContainer.new()
	card.theme_type_variation = "Card"
	# The inbox shows it on the line above.
	card.set_meta("heading", heading)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	card.add_child(rows)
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
	var dates := VBoxContainer.new()
	dates.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dates.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(dates)
	var left := _text(due, "Value")
	card.set_meta("due", left)
	dates.add_child(left)
	var age := _text("", "Note")
	card.set_meta("age", age)
	dates.add_child(age)
	rows.add_child(_text(body, "Value"))
	if warning:
		var alert := _text(warning, "Value")
		alert.name = "Warning"
		alert.add_theme_color_override("font_color", ConsoleTheme.STALE)
		rows.add_child(alert)
	for choice: Array in choices:
		rows.add_child(_new_choice(choice))
	cards.append(card)
	add_child(card)


func _new_choice(choice: Array) -> Control:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 1)
	var button := Button.new()
	button.text = choice[0]
	button.tooltip_text = choice[1]
	button.pressed.connect(choice[2])
	rows.add_child(button)
	var feelings: Dictionary = choice[4] if choice.size() > 4 else {}
	var council := HFlowContainer.new()
	council.name = "Council"
	council.add_theme_constant_override("h_separation", 12)
	council.add_theme_constant_override("v_separation", 0)
	for faction: Councillor.Faction in _seated:
		if feelings.get(faction, 0.0) != 0.0:
			council.add_child(_new_feeling(faction, feelings[faction]))
	if council.get_child_count():
		rows.add_child(council)
	else:
		council.free()
	if choice.size() > 3 and choice[3]:
		var price := _text(choice[3], "Note")
		price.name = "Price"
		rows.add_child(price)
	return rows


# A faction and an arrow for each step it moves, up if it approves.
static func _new_feeling(faction: Councillor.Faction, amount: float) -> Label:
	var strongly := absf(amount) >= STRONG
	var label := Label.new()
	label.theme_type_variation = "Note"
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	label.text = "%ss %s" % [Councillor.FACTION_NAMES[faction], ("▲" if amount > 0.0 else "▼").repeat(2 if strongly else 1)]
	label.tooltip_text = "The %ss %s%s" % [Councillor.FACTION_NAMES[faction], "approve" if amount > 0.0 else "object", " strongly" if strongly else ""]
	label.add_theme_color_override("font_color", CouncilScreen.FACTION_COLORS[faction])
	return label


static func _text(text: String, kind: String) -> Label:
	var label := Label.new()
	label.theme_type_variation = kind
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = text
	return label


# What changes from day to day.
static func _show_dates(card: Control, sim: Simulation, item: Object) -> void:
	var due: Label = card.get_meta("due")
	due.text = _days_left(sim, item)
	var is_near: bool = "deadline" in item and item.deadline - sim.now <= SOON
	due.add_theme_color_override("font_color", ConsoleTheme.STALE if is_near else ConsoleTheme.INK)
	var age: Label = card.get_meta("age")
	age.text = _news_age(sim, item)
	age.visible = age.text != ""


# How old the news is, or when it came if nobody knows more.
static func _news_age(sim: Simulation, item: Object) -> String:
	var day := -1.0
	if item is Rivals.Ultimatum:
		day = item.issued
	elif item is Rivals.Incident:
		day = item.battle.day if item.battle else item.heard
	elif item is Demands.Demand:
		day = item.camped if Demands.known_camp(sim, item) else item.made
	elif item is Separatism.Petition:
		day = item.sent
	elif item is Uprisings.Uprising:
		day = maxf(item.began, item.colony.last_known(sim.now).day)
	elif item is Diplomacy.Treaty:
		for sighting: Diplomacy.Sighting in item.heard_as(Diplomacy.Heard.NEW) + item.heard_as(Diplomacy.Heard.PENDING):
			day = maxf(day, sighting.day)
	elif item is Credibility.Crossing or item is Independence.Declaration:
		return "You heard on Day %d" % roundi(item.heard)
	elif item is War.Motion:
		return "Raised in the council on Day %d" % roundi(item.raised)
	if day < 0.0:
		return ""
	var old := maxi(0, floori(sim.now - day))
	return "News from Day %d, %s" % [roundi(day), "today" if old == 0 else "%d day%s old" % [old, "" if old == 1 else "s"]]


func _council_of(government: Government) -> void:
	_seated.clear()
	for faction: Councillor.Faction in Councillor.Faction.values():
		if government.seats(faction) > 0:
			_seated.append(faction)


# Letting a colony go recognizes it at once, and the Industrialists mind losing it.
static func _uprising_feelings(sim: Simulation, uprising: Uprisings.Uprising, choice: Uprisings.Choice) -> Dictionary:
	match choice:
		Uprisings.Choice.CHARTER:
			return Uprisings.CHARTER_FEELINGS
		Uprisings.Choice.FORCE:
			return Uprisings.FORCE_FEELINGS
		Uprisings.Choice.LET_GO:
			var feelings := Independence.RECOGNIZE_FEELINGS.duplicate()
			feelings[Councillor.Faction.INDUSTRIALISTS] = Rivals.HAND_OVER_TRADE[uprising.colony.last_known(sim.now).stage]
			return feelings
	return {}


# Giving in to a demand for a colony, by its size when last heard from.
static func _give_in_feelings(sim: Simulation, ultimatum: Rivals.Ultimatum) -> Dictionary:
	var colony := sim.economy.colony_at(ultimatum.star) if ultimatum.demand == Rivals.Demand.HAND_OVER else null
	return Rivals.give_in_feelings(ultimatum.demand, colony.last_known(sim.now).stage if colony else Colony.Stage.OUTPOST)


static func _give_in_price(sim: Simulation, ultimatum: Rivals.Ultimatum) -> String:
	match ultimatum.demand:
		Rivals.Demand.PULL_BACK:
			return "Frigates must leave within 60 days and stay out for a year. Costs 4 Confidence and 5 points at the review."
		Rivals.Demand.DISMANTLE:
			return "The shipyard goes, and none may be built there for four years. Costs 6 Confidence and 7 points at the review."
	return "The colony is gone at once, and the rival is content for four years. %s." % (
			"Costs no Confidence or points, since the fleet cannot win" if sim.rivals.fleet_helpless(sim, ultimatum.rival, sim.now)
			else "Costs %d Confidence and %d points at the review" % [roundi(Rivals.HAND_OVER_CONFIDENCE), roundi(Rivals.HAND_OVER_REVIEW)])


# What sending the council a better or worse outlook than the one on the table does.
static func _shade_price(motion: War.Motion, change: int) -> String:
	if motion.outlook + change == motion.staff_outlook:
		return "Back to what your staff said."
	if motion.armistice:
		return "Councillors lean against an armistice. If the war resumes and goes badly, it may come out." if change > 0 \
				else "Councillors lean toward an armistice. If the fleet was ahead, it may come out."
	return "Better than your staff said, so councillors lean toward war. If it goes badly, this may come out." if change > 0 \
			else "Worse than your staff said, so councillors lean away from war. If it goes well, this may come out."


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
	body += " They have %d%% of a new frigate's hull. They can be called once in three years, and one that is lost isn't replaced." % roundi(Ship.RESERVE_HULL * 100.0)
	var choices := []
	if Reserve.can_pay(sim, Reserve.Price.CONFIDENCE):
		choices.append(["For %d Confidence" % roundi(Reserve.CONFIDENCE_COST), "",
				func() -> void: reserve_called.emit(Reserve.Price.CONFIDENCE), "The council trusts you that much less.", crisis.feelings()])
	choices.append(["For %d of next year's budget" % roundi(Reserve.BUDGET_COST), "",
			func() -> void: reserve_called.emit(Reserve.Price.BUDGET), "You have that much less to spend next year.", crisis.feelings()])
	_add_card(null, "CALL UP THE RESERVE", _days_left(sim, crisis), body, choices, ConsoleTheme.FRIENDLY, "", "Petition")


func _add_demand(sim: Simulation, demand: Demands.Demand) -> void:
	var colony := demand.colony
	var pay := ["Pay", "They take %s, and this clan leaves the system alone for a year. The Hawks think less of you, and each payment makes demands higher everywhere for two years."
			% demand.goods_text(), func() -> void: demand_answered.emit(demand, Demands.Answer.PAY),
			"They take %s and leave the system alone for a year. Raiders ask for more everywhere for two years." % demand.goods_text(),
			{Councillor.Faction.HAWKS: Demands.HAWKS}]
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
					func() -> void: demand_answered.emit(demand, Demands.Answer.REFUSE),
					"Without enough of a guard they take half of what the colony has, and it makes half as much for 90 days."],
			["Bluff (%d%%)" % chance, "Say that the fleet is coming. They believe it more the more frigates they have seen there lately. If they don't, they take three quarters of what the colony has.",
					func() -> void: demand_answered.emit(demand, Demands.Answer.BLUFF),
					"%d%% that they believe the fleet is coming. If they don't, they take three quarters of what the colony has." % chance],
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
	var card := cards[-1]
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


static func _capitalized(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)
