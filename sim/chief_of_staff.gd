class_name ChiefOfStaff
extends RefCounted
## The Admiral's Chief of Staff, who recommends an answer to each decision.
##
## The staff weigh arguments. Every argument is true as far as headquarters knows, but the state decides
## how heavily each one counts: toward Force the hard answers seem better, toward Diplomacy the gentle ones.
## So the advice can be one-sided and never false, and it changes as slowly as the state does. The arguments
## for the other answers can always be asked for, including any the staff made little of.
##
## Nothing here is kept or changes the game: it is worked out again from what headquarters knows.

## How much a state at either end of the axis bends an argument's weight. At 1 it could silence one.
const BIAS := 0.8
## From this far along the axis, from 0 to 1, the tone changes too.
const OUTSPOKEN := 0.35

## For answers that have no number of their own in the rules.
const NO := 0
const YES := 1
## Letting an offer of the reserve pass. Prices start at 0.
const WAIT := -1
enum Estimate { SEND, ROSIER, GRIMMER, DISSENT, WITHDRAW }

## None is also a councillor's or an officer's name.
const FIRST_NAMES: Array[String] = ["Ingrid", "Samuel", "Leila", "Henrik", "Marisol", "Kofi", "Mei", "Callum"]
const LAST_NAMES: Array[String] = ["Aldane", "Vance", "Straker", "Marchetti", "Halloran", "Ravel", "Quist", "Thorne"]

const FIRM: Array[String] = ["Don't keep them waiting.", "This is no time to look soft.", "Be quick about it."]
const GENTLE: Array[String] = ["There is no hurry to do harm.", "I would sooner be patient.", "Leave them a way out."]


class Argument:
	extends RefCounted
	var answer := 0
	var weight := 0.0
	## From -1, for a hard line, to 1, for a gentle one.
	var slant := 0.0
	var text := ""


class Advice:
	extends RefCounted
	var answer := 0
	## The argument that counts most with the staff.
	var reason := ""
	## How they put it, or "".
	var tone := ""
	## What speaks for each of the other answers, strongest first: [answer, text].
	var others: Array = []


static func name_of(sim: Simulation) -> String:
	var number := absi(("chief %d" % sim.seed_value).hash())
	return "%s %s" % [FIRST_NAMES[number % FIRST_NAMES.size()], LAST_NAMES[number / FIRST_NAMES.size() % LAST_NAMES.size()]]


## From -1, full Force, to 1, full Diplomacy.
static func lean(sim: Simulation) -> float:
	return clampf(sim.government.alignment / 100.0, -1.0, 1.0) if sim.government else 0.0


## What an argument counts for with staff who lean this way.
static func felt(argument: Argument, its_lean: float) -> float:
	return argument.weight * (1.0 + BIAS * argument.slant * its_lean)


## What the staff would do about a decision, out of the answers open to the Admiral, or null if they
## have nothing to say.
static func advise(sim: Simulation, item: Object, open: Array) -> Advice:
	var heard := arguments(sim, item).filter(func(a: Argument) -> bool: return a.answer in open)
	if heard.is_empty():
		return null
	var its_lean := lean(sim)
	var scores := {}
	var plain := {}
	for argument: Argument in heard:
		scores[argument.answer] = scores.get(argument.answer, 0.0) + felt(argument, its_lean)
		plain[argument.answer] = plain.get(argument.answer, 0.0) + argument.weight
	var advice := Advice.new()
	advice.answer = heard[0].answer
	for answer: int in scores:
		if scores[answer] > scores[advice.answer]:
			advice.answer = answer
	var best: Argument = null
	for argument: Argument in heard:
		if argument.answer == advice.answer and (best == null or felt(argument, its_lean) > felt(best, its_lean)):
			best = argument
	advice.reason = best.text
	if absf(its_lean) >= OUTSPOKEN and best.slant * its_lean > 0.0:
		var words := FIRM if its_lean < 0.0 else GENTLE
		advice.tone = words[absi(best.text.hash()) % words.size()]
	# In order of their real weight, not of what the staff think of them.
	var rest: Array = scores.keys().filter(func(answer: int) -> bool: return answer != advice.answer)
	rest.sort_custom(func(a: int, b: int) -> bool: return [-plain[a], a] < [-plain[b], b])
	for answer: int in rest:
		var texts: Array[String] = []
		for argument: Argument in heard:
			if argument.answer == answer and argument.text != best.text:
				texts.append(argument.text)
		if not texts.is_empty():
			advice.others.append([answer, " ".join(texts)])
	return advice


## Everything that speaks for each answer, as far as headquarters knows.
static func arguments(sim: Simulation, item: Object) -> Array[Argument]:
	var found: Array[Argument] = []
	if item is Rivals.Ultimatum:
		_ultimatum(sim, item, found)
	elif item is Rivals.Incident:
		_incident(item, found)
	elif item is Demands.Demand:
		_demand(sim, item, found)
	elif item is Credibility.Crossing:
		_crossing(sim, item, found)
	elif item is War.Motion:
		_motion(item, found)
	elif item is Diplomacy.Treaty:
		_sightings(item, found)
	elif item is Uprisings.Uprising:
		_uprising(sim, item, found)
	elif item is Independence.Declaration:
		_declaration(item, found)
	elif item is Separatism.Petition:
		_petition(sim, item, found)
	elif item is Opinion.Statement:
		_statement(sim, item, found)
	elif item is Reserve.Crisis:
		_reserve(sim, item, found)
	return found


static func _add(found: Array[Argument], answer: int, weight: float, slant: float, text: String) -> void:
	var argument := Argument.new()
	argument.answer = answer
	argument.weight = weight
	argument.slant = slant
	argument.text = text
	found.append(argument)


static func _ultimatum(sim: Simulation, ultimatum: Rivals.Ultimatum, found: Array[Argument]) -> void:
	var refuse := Rivals.Answer.REFUSE
	var give_in := Rivals.Answer.GIVE_IN
	var is_colony := ultimatum.demand == Rivals.Demand.HAND_OVER
	match sim.war.staff_outlook(sim, ultimatum.rival, sim.now):
		War.Outlook.CAN_WIN:
			_add(found, refuse, 3.0, -1.0, "If it comes to war, the fleet can win.")
		War.Outlook.COSTLY:
			_add(found, refuse, 2.0, -1.0, "If it comes to war, the fleet can win, at a heavy cost.")
		War.Outlook.DOUBTFUL:
			_add(found, give_in, 2.5, 1.0, "It is doubtful that the fleet could win a war with them.")
		War.Outlook.CANNOT_WIN:
			_add(found, give_in, 4.5, 1.0, "The fleet cannot win a war with them.")
	match ultimatum.known_threat():
		Rivals.Threat.BLUFF:
			_add(found, refuse, 12.0, 0.0, "Agents say it won't blockade the colony over this.")
		Rivals.Threat.MEANT:
			_add(found, give_in, 2.5, 0.5, "Agents say it means to blockade the colony.")
		_:
			if is_colony:
				_add(found, refuse, 1.0, -1.0, "It may be bluffing.")
	_add(found, refuse, 2.5, -0.5, "Giving in would cost us the colony at once." if is_colony
			else "Giving in would cost us the shipyard, with no other there for four years." if ultimatum.demand == Rivals.Demand.DISMANTLE
			else "Giving in would keep our frigates from its border for a year.")
	_add(found, give_in, 2.0, 1.0, "It would be content for four years. Refused, it looks for a fight for two.")


static func _incident(incident: Rivals.Incident, found: Array[Argument]) -> void:
	_add(found, Rivals.Choice.STAND_BY, 2.5, -1.0, "The officer took them for raiders, and will be grateful.")
	if incident.rival.at_war:
		_add(found, Rivals.Choice.STAND_BY, 4.0, -0.5, "We are at war with them.")
	_add(found, Rivals.Choice.REPRIMAND, 3.0, 0.2, "It may calm the rival without putting the officer ashore.")
	_add(found, Rivals.Choice.RELIEVE, 2.5, 1.0, "It is likelier than a reprimand to calm the rival.")
	if incident.defied:
		_add(found, Rivals.Choice.RELIEVE, 1.0, 0.5, "The council had asked for talks with them.")
	_add(found, Rivals.Choice.COVER_UP, 1.0, -0.3, "Nothing happens now, and it comes out only half the time.")


static func _demand(sim: Simulation, demand: Demands.Demand, found: Array[Argument]) -> void:
	if Demands.known_camp(sim, demand):
		_add(found, Demands.Answer.PAY, 2.3, 1.0, "They would leave. Until then nothing gets through.")
		_add(found, Demands.Answer.REFUSE, 2.0, -1.0, "Driving them out wins back half of what they took.")
		return
	if Reserve.known_guard(sim, demand.star) >= demand.count:
		_add(found, Demands.Answer.REFUSE, 4.0, -0.2, "When last heard from, the guard there was a match for them.")
	else:
		_add(found, Demands.Answer.PAY, 2.5, 0.6, "The guard there is too weak, as far as we know, and refused they take half of what the colony has.")
	_add(found, Demands.Answer.REFUSE, 1.5, -1.0, "Each payment makes raiders ask for more everywhere, for two years.")
	_add(found, Demands.Answer.PAY, 0.8, 1.0, "They would leave the system alone for a year.")
	var chance := sim.demands.bluff_chance(sim, demand)
	_add(found, Demands.Answer.BLUFF, chance * 5.0, -0.4, "It costs nothing if they believe it." if chance < 0.5
			else "They are likelier than not to believe it.")


static func _crossing(sim: Simulation, crossing: Credibility.Crossing, found: Array[Argument]) -> void:
	match sim.war.staff_outlook(sim, crossing.rival, sim.now):
		War.Outlook.CAN_WIN:
			_add(found, YES, 3.0, -1.0, "The fleet can win a war with them.")
		War.Outlook.COSTLY:
			_add(found, YES, 1.5, -1.0, "The fleet can win a war with them, at a heavy cost.")
		War.Outlook.DOUBTFUL:
			_add(found, NO, 1.5, 1.0, "It is doubtful that the fleet could win a war with them.")
		War.Outlook.CANNOT_WIN:
			_add(found, NO, 3.0, 1.0, "The fleet cannot win a war with them.")
	_add(found, YES, 2.0, -0.6, "Asking is answer enough, whichever way the council votes.")
	_add(found, NO, 2.5, 0.5, "One fight with its warships, anywhere, answers it without a vote for war.")


static func _motion(motion: War.Motion, found: Array[Argument]) -> void:
	var outlook := motion.staff_outlook
	if motion.shaded() != 0:
		_add(found, Estimate.SEND, 2.5, 0.0, "You have already shaded the estimate as far as it goes.")
		return
	_add(found, Estimate.SEND, 2.5, 0.0, "It is what your staff found, so nothing can come out later.")
	if outlook == War.Outlook.CAN_WIN:
		_add(found, Estimate.SEND, 1.5, -0.5, "It already says that the fleet can win.")
	if motion.armistice:
		_add(found, Estimate.GRIMMER, 1.7, 1.0, "Councillors would lean toward the armistice you asked for.")
		return
	if outlook != War.Outlook.CANNOT_WIN:
		_add(found, Estimate.ROSIER, 1.8, -1.0, "Councillors would lean toward war.")
	_add(found, Estimate.GRIMMER, 1.4, 1.0, "Councillors would lean away from war.")
	if outlook == War.Outlook.CANNOT_WIN:
		_add(found, Estimate.DISSENT, 3.4, 0.6, "The fleet cannot win. With your dissent on record, lost frigates count half at the review.")
	else:
		_add(found, Estimate.DISSENT, 1.9 if outlook == War.Outlook.DOUBTFUL else 1.0, 1.0, "Councillors who trust you would lean against war.")


static func _sightings(treaty: Diplomacy.Treaty, found: Array[Argument]) -> void:
	var weight := Diplomacy.evidence(treaty.heard_as(Diplomacy.Heard.NEW) + treaty.heard_as(Diplomacy.Heard.PENDING))
	if weight >= 1.0:
		_add(found, YES, 3.0, 0.0, "The evidence weighs as much as a sure sighting, or more.")
	else:
		_add(found, NO, 2.0, 0.3, "The evidence is thin, less than one sure sighting.")
	_add(found, YES, 2.5, -1.0, "They may be breaking their word, and only the council can act on it.")
	_add(found, NO, 1.5, 1.0, "The council may suspend the treaty over it.")


static func _uprising(sim: Simulation, uprising: Uprisings.Uprising, found: Array[Argument]) -> void:
	var loyalty := uprising.colony.last_known(sim.now).loyalty
	if uprising.choice != Uprisings.Choice.NONE:
		_add(found, uprising.choice, 2.5, 0.0, "You have given your orders. Let them do their work.")
	if Uprisings.can_promise(uprising):
		_add(found, Uprisings.Choice.PROMISE, 3.0, 0.4, "It wants %s, and gives back the port once it has that." % Uprisings.demand_text(uprising))
	var accepts := Uprisings.charter_chance(loyalty, false)
	_add(found, Uprisings.Choice.CHARTER, accepts * 4.0, 1.0, "Going by its last known loyalty, it is likelier than not to accept."
			if accepts > 0.5 else "It would end this without a shot, if it accepts.")
	var yields := Uprisings.pressure_chance(loyalty, maxi(1, floori(Reserve.known_guard(sim, uprising.star))))
	_add(found, Uprisings.Choice.PRESSURE, yields * 4.0, -0.5, "Going by its last known loyalty, it is likelier than not to give in."
			if yields > 0.5 else "The colony stays ours if it gives in, and nobody is fired on.")
	_add(found, Uprisings.Choice.FORCE, 2.4, -1.0, "Once a frigate there takes the port, it is over.")
	_add(found, Uprisings.Choice.LET_GO, 1.0, 1.0, "It costs half of what losing the colony against your will would.")
	if uprising.warning_heard:
		_add(found, Uprisings.Choice.LET_GO, 1.5, 0.5, "It has already said that it means to leave.")


static func _declaration(declaration: Independence.Declaration, found: Array[Argument]) -> void:
	_add(found, YES, 2.5, 1.0, "It would trust you more, and could sign a treaty.")
	if declaration.forced:
		_add(found, YES, 2.0, 0.5, "Refused, it turns hostile, since you closed its port or used force.")
	_add(found, NO, 2.2, -1.0, "It was a colony of Sol, and it left without leave.")


static func _petition(sim: Simulation, petition: Separatism.Petition, found: Array[Argument]) -> void:
	_add(found, YES, 2.5, 0.6, "Its loyalty rises by %d%s." % [roundi(Separatism.GRANTED), " if you keep your word" if petition.is_promise() else ""])
	if petition.colony.last_known(sim.now).slowdown:
		_add(found, YES, 1.5, 0.3, "It is already working slowly, and may rise if it is turned down again.")
	match petition.demand:
		Separatism.Demand.QUOTA:
			_add(found, NO, 2.0, -0.6, "It would send home 30% less from now on.")
		Separatism.Demand.SAY:
			_add(found, NO, 1.8, -1.0, "It would speak in the council from now on.")
		_:
			_add(found, NO, 1.5, -0.5, "A broken promise costs %d loyalty, and a refusal %d." % [roundi(-Separatism.BROKE_PROMISE), roundi(-Separatism.REFUSED)])
			var role := "frigate" if petition.demand == Separatism.Demand.PROTECTION else "cargo"
			if not sim.ships.any(func(s: Ship) -> bool: return s.role == role and _is_at_sol(sim, s)):
				_add(found, NO, 1.3, -0.2, "No %s is at Sol to send." % ("frigate" if role == "frigate" else "cargo transport"))


static func _is_at_sol(sim: Simulation, ship: Ship) -> bool:
	if ship.gone or ship.laid_up:
		return false
	var state := sim.last_known(ship).state
	return not state.is_jumping() and state.star == 0


static func _statement(sim: Simulation, _statement_made: Opinion.Statement, found: Array[Argument]) -> void:
	var cost := roundi(sim.opinion.blame_cost(sim))
	_add(found, Opinion.Answer.BLAME, 2.0, 1.0, "Support rises by about %d." % roundi(Opinion.BLAME_SUPPORT))
	# As published: an official poll flatters, and the staff read the same one.
	var poll := roundi(sim.opinion.published(sim))
	if poll >= Opinion.MIDDLE:
		_add(found, Opinion.Answer.DEFEND, 2.4, -0.6, "The latest poll has support at %d." % poll)
	else:
		_add(found, Opinion.Answer.DEFEND, 1.4, -1.0, "Voters would be readier for a fight.")
	_add(found, Opinion.Answer.SILENCE, 1.8, 0.0, "It costs nothing.")
	if sim.government.confidence < 35.0:
		_add(found, Opinion.Answer.SILENCE, 1.0, 0.0, "Confidence is at %d, and taking responsibility costs %d." % [roundi(sim.government.confidence), cost])


static func _reserve(sim: Simulation, crisis: Reserve.Crisis, found: Array[Argument]) -> void:
	var confidence := roundi(sim.government.confidence)
	var has_plenty := confidence >= 55
	for price: Reserve.Price in Reserve.Price.values():
		if crisis.is_grave:
			_add(found, price, 3.0, 0.0, "A colony is already being robbed or starved.")
		else:
			_add(found, price, 1.6, -1.0, "They would be ready at Sol in %d days." % roundi(Reserve.READY_DAYS))
	if has_plenty:
		_add(found, Reserve.Price.CONFIDENCE, 1.0, 0.0, "Confidence is at %d, so you can spare it." % confidence)
	else:
		_add(found, Reserve.Price.BUDGET, 1.0, 0.0, "Confidence is at %d, so keep what you have." % confidence)
	_add(found, WAIT, 1.0 if crisis.is_grave else 2.9, 0.8, "They can be called only once in three years.")
