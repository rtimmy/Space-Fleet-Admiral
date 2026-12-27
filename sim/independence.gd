class_name Independence
extends RefCounted
## A colony left in revolt warns Sol, then leaves: it becomes a state of its own, or joins a rival
## that has been courting it. It leaves when its declaration reaches Sol, so nothing on the map
## gives the news away before the courier does.

## A colony in revolt warns Sol below this loyalty, and leaves below the second, at least this
## many days after the warning. A frigate in orbit, or talks on a charter, holds it back.
const WARN_BELOW := 20.0
const LEAVE_BELOW := 10.0
const NOTICE_DAYS := 365.0

## What losing a colony costs, and the share of it if the Admiral let it go in peace.
const CONFIDENCE := 8.0
const REVIEW := 10.0
const LET_GO := 0.5
const RESOLVE := -6.0
## What colonies that are less than loyal make of it.
const OTHERS := -5.0

const ANSWER_DAYS := 90.0
const RECOGNIZE_FEELINGS := {Councillor.Faction.HAWKS: -5.0, Councillor.Faction.DOVES: 4.0}
const REFUSE_FEELINGS := {Councillor.Faction.HAWKS: 3.0, Councillor.Faction.DOVES: -4.0}
const RECOGNIZE_TRUST := 20.0
const REFUSE_TRUST := -20.0

## Courting: an expansionist or opportunist rival within reach of a disloyal colony starts with
## this chance each quarter. Agents may find it out (see Intel), and a frigate on guard does at once,
## which also ends it.
const COURT_CHANCE := 0.25
const COURTED := -10.0

const NAMES: Array[String] = ["the Free State of %s", "the Republic of %s", "the %s Assembly", "the Independent Worlds of %s"]


class Courtship:
	extends RefCounted
	var rival: Rival
	var colony: Colony
	var began: float
	## When headquarters hears of it.
	var found := INF
	var ended := false


## A new state asks to be recognized.
class Declaration:
	extends RefCounted
	var state: Rival
	var star: int
	var heard: float
	var deadline: float
	## The Admiral once closed its port, or had it taken by force.
	var forced := false
	var answered := false
	var recognized := false


var courtships: Array[Courtship] = []
var declarations: Array[Declaration] = []
## Colonies that joined a rival.
var joined := 0
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 73 + 43)


func run_day(sim: Simulation, day: int) -> void:
	for declaration in open():
		if day >= declaration.deadline:
			answer(sim, declaration, false, day)
	if day > 0 and (day % Economy.YEAR == 0 or Readiness.QUARTER_DAYS.has(day % Economy.YEAR)):
		_court(sim, day)


## Declarations that wait for an answer.
func open() -> Array[Declaration]:
	return declarations.filter(func(d: Declaration) -> bool: return not d.answered)


# ---------- Courting ----------

func courtship_of(colony: Colony) -> Courtship:
	for courtship in courtships:
		if courtship.colony == colony and not courtship.ended:
			return courtship
	return null


## The rival headquarters knows to be courting a colony, or null.
func known_suitor(sim: Simulation, colony: Colony) -> Rival:
	var courtship := courtship_of(colony)
	return courtship.rival if courtship and sim.now >= courtship.found else null


static func may_court(sim: Simulation, rival: Rival, star: int) -> bool:
	return (rival.intention in [Rival.Intention.EXPANSIONIST, Rival.Intention.OPPORTUNIST]
			and rival.reach[star] <= Rivals.REACH
			and not (sim.diplomacy and sim.diplomacy.treaty_with(rival)))


func _court(sim: Simulation, day: int) -> void:
	for courtship in courtships:
		if courtship.ended:
			continue
		var colony := courtship.colony
		if (not sim.economy.colonies.has(colony) or colony.loyalty >= Separatism.LOYAL
				or not may_court(sim, courtship.rival, colony.star.id)):
			courtship.ended = true
			continue
		var guarded := not Combat.defenders(sim, colony.star.id, day).is_empty()
		if guarded:
			courtship.ended = true
			_tell(sim, colony.star.id, day, "INTEL: agents of %s left %s in a hurry when the fleet arrived. They had promised its people protection." % [
					courtship.rival.name, colony.name], "rep")
		elif courtship.found == INF and _rng.next() < sim.intel.courting_chance(courtship.rival):
			courtship.found = day + sim.courier_delay(colony.star.id, 0.0)
			_tell(sim, colony.star.id, day, "INTEL: agents of %s are at %s, promising its people a better home. A frigate on guard would drive them out." % [
					courtship.rival.name, colony.name], "hos")
	for colony in sim.economy.colonies:
		if (colony.stage < Colony.Stage.SETTLEMENT or colony.loyalty >= Separatism.DISLOYAL or courtship_of(colony)
				or not Combat.defenders(sim, colony.star.id, day).is_empty()):
			continue
		for rival in sim.rivals.list:
			if may_court(sim, rival, colony.star.id) and _rng.next() < COURT_CHANCE:
				var courtship := Courtship.new()
				courtship.rival = rival
				courtship.colony = colony
				courtship.began = day
				courtships.append(courtship)
				break


# ---------- Leaving ----------

## Whether a colony in revolt warns Sol or leaves today.
func consider(sim: Simulation, uprising: Uprisings.Uprising, held_back: bool, day: int) -> void:
	var colony := uprising.colony
	if uprising.warned == INF:
		if colony.loyalty < WARN_BELOW:
			uprising.warned = day
			sim.uprisings._tell(sim, uprising, day, "WARNING: the leaders at %s say that Sol has until about Day %d to settle with them. After that they will declare independence." % [
					colony.name, roundi(day + NOTICE_DAYS)], "hos").then(_heard_warning.bind(uprising))
	elif not held_back and colony.loyalty < LEAVE_BELOW and day >= uprising.warned + NOTICE_DAYS:
		declare(sim, uprising, day)


## The colony declares itself free. It leaves when Sol hears.
func declare(sim: Simulation, uprising: Uprisings.Uprising, day: int, let_go := false) -> void:
	if uprising.declared < INF:
		return
	uprising.declared = day
	uprising.let_go = let_go
	var courtship := courtship_of(uprising.colony)
	var suitor := courtship.rival if courtship and not let_go and may_court(sim, courtship.rival, uprising.star) else null
	var text := "INDEPENDENCE: %s has broken with Sol and joined %s." % [uprising.colony.name, suitor.name] if suitor else \
			"INDEPENDENCE: %s has declared itself a free state, in a broadcast to every world." % uprising.colony.name
	sim.uprisings._tell(sim, uprising, day, text, "hos").then(_heard_departure.bind(sim, uprising, suitor))


func _heard_warning(uprising: Uprisings.Uprising) -> void:
	uprising.warning_heard = true


func _heard_departure(sim: Simulation, uprising: Uprisings.Uprising, suitor: Rival) -> void:
	var colony := uprising.colony
	# It may have been lost some other way while the news was on its way.
	if not uprising.is_active() or not sim.economy.colonies.has(colony):
		return
	sim.uprisings.come_out(sim, uprising, "%s has left Sol after a revolt of %d days." % [colony.name, roundi(sim.now - uprising.began)], false)
	var day := sim.now
	var gov := sim.government
	uprising.outcome = Uprisings.Outcome.INDEPENDENT
	uprising.ended_heard = day
	if uprising.mandate and uprising.mandate.state == Mandate.State.OPEN:
		uprising.mandate.state = Mandate.State.FAILED
		uprising.mandate.settled = day
	var courtship := courtship_of(colony)
	if courtship:
		courtship.ended = true
	var share := LET_GO if uprising.let_go else 1.0
	gov.factions_feel({Councillor.Faction.INDUSTRIALISTS: Rivals.HAND_OVER_TRADE[colony.stage]})
	var note := "Lost %s, which declared independence" % colony.name
	if suitor:
		sim.rivals.cede(sim, suitor, uprising.star)
		joined += 1
		note = "Lost %s, which joined %s" % [colony.name, suitor.name]
		gov.factions_feel(REFUSE_FEELINGS)
		sim.credibility.change(sim, suitor, RESOLVE, day, "a colony joined it")
		sim.news.post(sim, "joined", suitor, uprising.star)
	else:
		Chronicle.note(sim, Chronicle.Kind.COLONY, "%s became a state of its own." % colony.name, colony.name)
		sim.economy.cede_colony(sim, colony)
		var state := sim.rivals.found_state(sim, colony, _rng, _name(colony))
		gov.withdraw_for(sim, uprising.star, "%s is a state of its own." % colony.name)
		if not uprising.let_go:
			sim.credibility.change(sim, state, RESOLVE, day, "a colony broke away")
		var declaration := Declaration.new()
		declaration.state = state
		declaration.star = uprising.star
		declaration.heard = day
		declaration.deadline = day + ANSWER_DAYS
		declaration.forced = colony.crushed > -INF or uprising.pressed
		declarations.append(declaration)
		sim.news.post(sim, "independence", state, uprising.star)
		if uprising.let_go:
			note = "Let %s go its own way" % colony.name
			answer(sim, declaration, true, day)
	gov.add_rival_note(note, -REVIEW * share)
	for other in sim.economy.colonies:
		if other.loyalty < Separatism.LOYAL:
			sim.uprisings.shock(sim, other, OTHERS)
	gov.lose_confidence(sim, CONFIDENCE * share)


func _name(colony: Colony) -> String:
	return NAMES[_rng.index(NAMES.size())] % colony.name


## The Admiral recognizes a new state, or refuses to. Silence is a refusal.
func answer(sim: Simulation, declaration: Declaration, recognize: bool, day: float) -> void:
	if declaration.answered:
		return
	declaration.answered = true
	declaration.recognized = recognize
	var state := declaration.state
	state.trust = clampf(state.trust + (RECOGNIZE_TRUST if recognize else REFUSE_TRUST), 0.0, 100.0)
	sim.government.factions_feel(RECOGNIZE_FEELINGS if recognize else REFUSE_FEELINGS)
	sim.government.drift.shift(RegimeDrift.RECOGNIZED_STATE if recognize else RegimeDrift.REFUSED_STATE, day,
			"recognized a colony that broke away" if recognize else "refused to recognize a colony that broke away")
	sim.government.conduct.add(RegimeDrift.RECOGNIZED_STATE if recognize else RegimeDrift.REFUSED_STATE, day,
			"%s %s" % ["recognized" if recognize else "refused to recognize", state.name])
	if not recognize and declaration.forced:
		state.set_intention(Rival.Intention.HOSTILE, roundi(day))
	sim.add_log(day, "You recognize %s. It is a neighbor now, and an envoy can offer it a treaty." % state.name if recognize else
			"Sol does not recognize %s. It is on its own, and trusts you less for it." % state.name, "cmd")


func _tell(sim: Simulation, star: int, day: float, text: String, type: String) -> void:
	sim.send_report(day + sim.courier_delay(star, 0.0), "%s (Dated Day %d.)" % [text, roundi(day)], type, true)
