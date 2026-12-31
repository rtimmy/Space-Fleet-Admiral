class_name Separatism
extends RefCounted
## What each colony thinks of Sol. Loyalty changes over years, unlike unrest, which is how restless
## a colony is today. A colony that is both disloyal and restless petitions the council for one
## thing. If it is turned down it works slowly, and less of what it makes reaches home. News of
## all of it travels by courier.

## Loyalty moves this far in a year toward where the colony's treatment would settle it.
const PER_YEAR := 10.0
const STEP_DAYS := 10
## Where loyalty settles, and what moves that.
const SETTLES := 60.0
const GUARDED := 20.0
const NO_SUPPLIES := -35.0
const OUT_OF_REACH := -25.0
const CUT_OFF := -25.0
## A world that needs nothing from Sol gives more than it gets, unless its quota was lowered or
## it has a say in the council.
const GIVES_MORE := -10.0
const LOW_QUOTA := 10.0
## A colony in revolt loses all loyalty in time, and one put down by force takes no comfort from
## a frigate on guard for five years.
const IN_REVOLT := -100.0
const BITTER_DAYS := 1825.0
const HAS_SAY := 15.0

## What an attack answered in time, or not, and a blockade broken by the fleet do at once.
const ATTACK_ANSWERED := 5.0
const ATTACK_UNANSWERED := -8.0
const BLOCKADE_BROKEN := 10.0

## Below this loyalty and at this unrest a settlement or larger petitions, but not again within GAP days.
const PETITION_LOYALTY := 40.0
const PETITION_UNREST := 25.0
const PETITION_GAP := 730.0
const ANSWER_DAYS := 90.0
## Days a promise to a colony has to come true, once word of it arrives, and the days a frigate
## must have stood guard by then.
const PROMISE_DAYS := 365.0
const GUARD_DAYS := 60
const GRANTED := 15.0
const REFUSED := -10.0
const IGNORED := -15.0
const BROKE_PROMISE := -20.0

## Below this a colony works slowly whatever was said to it. A colony that was turned down does so
## below LOYAL, and goes back to work at LOYAL.
const DISLOYAL := 25.0
const LOYAL := 45.0
const DEVOTED := 70.0
const SLOW_OUTPUT := 0.5
## The first word is only that less is arriving. Why comes out this much later.
const REASON_AFTER := 60.0
## The share of its materials a colony with a lowered quota still sends home.
const LOWERED_QUOTA := 0.7
const QUOTA_INDUSTRIALISTS := -3.0
const SAY_HAWKS := -3.0
## How the factions take granting what a colony asks for.
const GRANT_FEELINGS := {
	Demand.QUOTA: {Councillor.Faction.INDUSTRIALISTS: QUOTA_INDUSTRIALISTS},
	Demand.SAY: {Councillor.Faction.HAWKS: SAY_HAWKS},
}

enum Demand { SUPPLIES, PROTECTION, QUOTA, SAY }
const ASKS: Array[String] = [
	"Its stores are empty. It asks for a cargo transport to bring supplies.",
	"Its people don't feel safe. They ask for a frigate to stand guard there.",
	"It says it sends home more than it gets back. It asks to keep 30% of what it makes.",
	"It supports itself now, and asks for a say in the council.",
]
const PROMISES: Array[String] = ["supplies", "a frigate on guard", "a lower quota", "a say in the council"]
enum Answer { NONE, AGREE, REFUSE, IGNORED }


## People taken by force remember it for ten years.
const OCCUPIED := -25.0
const OCCUPIED_DAYS := 3650.0


## One thing a colony asks for.
class Petition:
	extends RefCounted
	var colony: Colony
	var star: int
	var demand: Demand
	var sent: float
	## When headquarters hears of it, and when silence becomes a refusal.
	var heard: float
	var deadline: float
	var answer := Answer.NONE
	## When the answer reaches the colony.
	var arrives := INF
	var delivered := false
	## The day a promise must have come true.
	var due := INF
	var days_guarded := 0
	var settled := false
	## When headquarters hears whether the promise was kept.
	var settled_heard := INF

	func is_promise() -> bool:
		return demand in [Demand.SUPPLIES, Demand.PROTECTION]

	func text() -> String:
		return "%s has sent a petition, dated Day %d. %s" % [colony.name, roundi(sent), ASKS[demand]]


var petitions: Array[Petition] = []


func run_day(sim: Simulation, day: int) -> void:
	for petition in petitions:
		if not petition.settled:
			_follow_up(sim, petition, day)
	if day % STEP_DAYS != 0:
		return
	for colony in sim.economy.colonies:
		_step(sim, colony, day)


# ---------- What moves loyalty ----------

func _step(sim: Simulation, colony: Colony, day: int) -> void:
	var defenders := Combat.defenders(sim, colony.star.id, day)
	var guarded := not defenders.is_empty() or sim.corvettes.is_guarded(colony.star.id, day)
	for ship in defenders:
		var captain := sim.roster.captain_of(ship)
		if captain:
			colony.guards[captain] = colony.guards.get(captain, 0) + STEP_DAYS
	var causes := _causes(sim, colony, guarded)
	var goal := SETTLES + RegimeRules.LOYALTY[sim.government.regime()]
	colony.complaints.clear()
	for cause: Array in causes:
		goal += cause[1]
		if cause[1] < 0.0 and cause[0] != "":
			colony.complaints.append(cause[0])
	colony.loyalty = move_toward(colony.loyalty, clampf(goal, 0.0, 100.0), PER_YEAR * STEP_DAYS / Economy.YEAR)
	for petition in petitions:
		if petition.colony == colony and petition.delivered and not petition.settled and guarded:
			petition.days_guarded += STEP_DAYS
	if colony.stage < Colony.Stage.SETTLEMENT or sim.uprisings.at(colony.star.id):
		return
	var waiting := open_petition(colony)
	if (waiting == null and colony.loyalty < PETITION_LOYALTY and colony.unrest >= PETITION_UNREST
			and day >= colony.petitioned + PETITION_GAP):
		var demand := _demand(sim, colony, guarded, day)
		if demand >= 0:
			_petition(sim, colony, demand as Demand, day)
			return
	if colony.slowdown and colony.loyalty >= LOYAL:
		colony.slowdown = false
		colony.turned_down = 0
		sim.economy.tell(sim, colony, day, "Work is back to normal at %s." % colony.name, "rep")
	elif not colony.slowdown and waiting == null and colony.loyalty < DISLOYAL:
		_slow_down(sim, colony, day)
	if waiting == null:
		sim.uprisings.consider(sim, colony, day)


# What bears on a colony's loyalty: [the complaint, how far it moves where loyalty settles].
func _causes(sim: Simulation, colony: Colony, guarded: bool) -> Array:
	var causes := []
	# While it is in revolt, time only hardens it.
	if sim.uprisings.at(colony.star.id):
		return [["in revolt", IN_REVOLT]]
	# People who were fired on don't see a frigate as protection.
	if guarded and sim.now >= colony.crushed + BITTER_DAYS:
		causes.append(["", GUARDED])
	# Troops keep order where force took the world. Elsewhere nobody asked for soldiers, except at a
	# colony they have just freed.
	if not Landings.regiments(sim, colony.star.id, sim.now).is_empty():
		if colony.occupied > -INF:
			if causes.is_empty():
				causes.append(["", GUARDED])
		elif not sim.retaking.is_spared(colony.star.id, sim.now):
			causes.append(["soldiers in the streets", Landings.RESENTED])
	if colony.supplies <= 0.0 and Economy.STAGE_SELF_RELIANCE[colony.stage] < 1.0:
		causes.append(["no supplies", NO_SUPPLIES * (1.0 - Economy.STAGE_SELF_RELIANCE[colony.stage])])
	if sim.economy.is_overstretched(colony):
		causes.append(["out of reach", OUT_OF_REACH])
	if sim.rivals.blockades.at(colony.star.id):
		causes.append(["cut off", CUT_OFF])
	# What its suitors promise is their secret, until they are found out.
	if sim.independence.courtship_of(colony):
		causes.append(["courted by a rival" if sim.independence.known_suitor(sim, colony) else "", Independence.COURTED])
	if sim.now < colony.occupied + OCCUPIED_DAYS:
		causes.append(["taken by force", OCCUPIED])
	if sim.weariness.loyalty(sim) < 0.0:
		causes.append(["tired of the war", sim.weariness.loyalty(sim)])
	if colony.quota < 1.0:
		causes.append(["", LOW_QUOTA])
	if colony.has_say:
		causes.append(["", HAS_SAY])
	elif colony.stage >= Colony.Stage.COLONY and colony.quota >= 1.0:
		causes.append(["gives more than it gets", GIVES_MORE])
	return causes


## Something happened that changes a colony's loyalty at once.
func move(colony: Colony, amount: float) -> void:
	colony.loyalty = clampf(colony.loyalty + amount, 0.0, 100.0)


## A rival attacked the colony at a star, and the fleet did or didn't answer in time.
func attack_settled(sim: Simulation, star: int, answered: bool) -> void:
	var colony := sim.economy.colony_at(star)
	if colony:
		move(colony, ATTACK_ANSWERED if answered else ATTACK_UNANSWERED)


func blockade_broken(sim: Simulation, star: int) -> void:
	var colony := sim.economy.colony_at(star)
	if colony:
		move(colony, BLOCKADE_BROKEN)


# ---------- Petitions ----------

# What it wants most, or -1 if there is nothing left to ask for.
func _demand(sim: Simulation, colony: Colony, guarded: bool, day: int) -> int:
	if colony.supplies <= 0.0 and Economy.STAGE_SELF_RELIANCE[colony.stage] < 1.0:
		return Demand.SUPPLIES
	if not guarded and day - colony.attacked <= Economy.YEAR:
		return Demand.PROTECTION
	if colony.stage >= Colony.Stage.COLONY and not colony.has_say:
		return Demand.SAY
	if colony.quota >= 1.0:
		return Demand.QUOTA
	return -1 if guarded else Demand.PROTECTION


func _petition(sim: Simulation, colony: Colony, demand: Demand, day: int) -> void:
	colony.petitioned = day
	var petition := Petition.new()
	petition.colony = colony
	petition.star = colony.star.id
	petition.demand = demand
	petition.sent = day
	petition.heard = day + sim.courier_delay(petition.star, 0.0)
	petition.deadline = petition.heard + ANSWER_DAYS
	petitions.append(petition)
	sim.economy.tell(sim, colony, day, "PETITION from %s. %s" % [colony.name, ASKS[demand]], "cmd", "petition", Alerts.Kind.DECISION)


## The petition a colony has not had settled, or null.
func open_petition(colony: Colony) -> Petition:
	for petition in petitions:
		if petition.colony == colony and not petition.settled:
			return petition
	return null


## Petitions headquarters has heard of and not answered.
func waiting(sim: Simulation) -> Array[Petition]:
	return petitions.filter(func(p: Petition) -> bool:
		return p.answer == Answer.NONE and not p.settled and sim.now >= p.heard)


## Promises the Admiral has made to colonies, until word comes of how they ended.
func promises(sim: Simulation) -> Array[Petition]:
	return petitions.filter(func(p: Petition) -> bool:
		return p.answer == Answer.AGREE and p.is_promise() and sim.now < p.settled_heard)


## The Admiral answers. The council hears at once and the colony by courier.
func reply(sim: Simulation, petition: Petition, agree: bool) -> void:
	if petition.answer != Answer.NONE or petition.settled:
		return
	petition.answer = Answer.AGREE if agree else Answer.REFUSE
	petition.arrives = sim.now + sim.courier_delay(petition.star, 0.0)
	petition.due = petition.arrives + PROMISE_DAYS
	if agree:
		sim.government.factions_feel(GRANT_FEELINGS.get(petition.demand, {}))
	sim.add_log(sim.now, "You %s %s %s." % ["promise" if petition.is_promise() and agree else "grant" if agree else "refuse",
			petition.colony.name, PROMISES[petition.demand]], "cmd")


func _follow_up(sim: Simulation, petition: Petition, day: int) -> void:
	var colony := petition.colony
	if not sim.economy.colonies.has(colony):
		petition.settled = true
		petition.settled_heard = day
		return
	if petition.answer == Answer.NONE and day >= petition.deadline:
		petition.answer = Answer.IGNORED
		petition.arrives = day + sim.courier_delay(petition.star, 0.0)
	if day < petition.arrives:
		return
	if not petition.delivered:
		petition.delivered = true
		match petition.answer:
			Answer.REFUSE:
				_turned_down(sim, petition, REFUSED, day)
			Answer.IGNORED:
				_turned_down(sim, petition, IGNORED, day)
			Answer.AGREE when petition.demand == Demand.QUOTA:
				colony.quota = LOWERED_QUOTA
				_granted(sim, petition, day)
			Answer.AGREE when petition.demand == Demand.SAY:
				colony.has_say = true
				_granted(sim, petition, day)
		return
	var kept := petition.days_guarded >= GUARD_DAYS if petition.demand == Demand.PROTECTION else colony.supplies > 0.0
	if kept:
		_granted(sim, petition, day)
	elif day >= petition.due:
		sim.economy.tell(sim, colony, day, "%s never saw %s you promised." % [colony.name,
				"the supplies" if petition.demand == Demand.SUPPLIES else "enough of the frigate"], "hos")
		_turned_down(sim, petition, BROKE_PROMISE, day)


func _granted(sim: Simulation, petition: Petition, day: int) -> void:
	_settle(sim, petition, day)
	move(petition.colony, GRANTED)
	sim.economy.tell(sim, petition.colony, day, "%s has %s, and thanks you." % [petition.colony.name,
			PROMISES[petition.demand]], "rep")


func _turned_down(sim: Simulation, petition: Petition, cost: float, day: int) -> void:
	_settle(sim, petition, day)
	move(petition.colony, cost)
	petition.colony.turned_down += 1
	petition.colony.last_demand = petition.demand
	if petition.colony.loyalty < LOYAL and not petition.colony.slowdown:
		_slow_down(sim, petition.colony, day)


func _settle(sim: Simulation, petition: Petition, day: int) -> void:
	petition.settled = true
	petition.settled_heard = day + sim.courier_delay(petition.star, 0.0)
	petition.colony.petitioned = day


# ---------- Slowdowns ----------

func _slow_down(sim: Simulation, colony: Colony, day: int) -> void:
	colony.slowdown = true
	colony.slowed = day
	sim.economy.tell(sim, colony, day, "%s is shipping half of what it should. Its governor gives no reason." % colony.name, "hos")
	sim.economy.tell(sim, colony, day + REASON_AFTER,
			"SLOWDOWN at %s: its people are working slowly on purpose, and smuggling goods away." % colony.name, "hos", "slowdown")


# ---------- In words ----------

static func word(loyalty: float) -> String:
	return "Devoted" if loyalty >= DEVOTED else "Loyal" if loyalty >= LOYAL else "Wavering" if loyalty >= DISLOYAL else "Disloyal"
