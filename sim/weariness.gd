class_name Weariness
extends RefCounted
## How tired Sol is of war, from 0 to 100, over all its wars together. It goes by what Sol has
## heard. Wars tire people the longer they last, faster when colonies are cut off or home is badly
## off, and peace rests them slowly, so a new war starts from what is left of the last. A free state
## says so: orders to make peace get harder to refuse, and then the yards strike. A forceful one
## hears nothing, until its colonies turn and nobody signs up.

enum Stage { RESTED, TIRED, EXHAUSTED }

const STAGE_NAMES: Array[String] = ["Rested", "Tired", "Exhausted"]
## Each stage starts here, and ends once weariness is this far below that.
const STARTS: Array[float] = [0.0, 40.0, 70.0]
const EASES := 5.0

## A year of war, and of open war. Each further war at the same time adds half as much again.
const LIMITED := 6.0
const OPEN := 12.0
const FURTHER := 0.5
## Under the rival's own attack, people bear the first year better.
const PROVOKED := 0.5
## A year, during a war: for each colony cut off, by the condition at home, and with upkeep above
## this share of the budget.
const CUT_OFF := 10.0
const HOME: Array[float] = [8.0, 5.0, 2.0, 0.0, 0.0]
const COSTLY := 4.0
const COSTLY_SHARE := 0.75
## A year of peace with everyone.
const REST := 15.0
## A game saved before anyone kept count starts counting now, not from its first day.
const MOST_DAYS := 30

## Once, when Sol hears of it.
const FRIGATE := 2.0
const COLONY := 8.0
const WORLD := -5.0
const HOME_BEATEN := -5.0
const ENDINGS := {"peace": -15.0, "war_won": -15.0, "armistice": -8.0, "war_lost": -8.0}

## Where appetite for a fight and support for the fleet settle: this much lower for each point.
const APPETITE := 0.3
const SUPPORT := 0.2

## By stage. In a free state: how councillors lean on refusing to make peace, the Confidence an
## unbacked refusal costs, and how long Sol's yards take.
const REFUSAL_LEAN: Array[float] = [0.0, -0.3, -0.3]
const REFUSAL_CONFIDENCE: Array[float] = [4.0, 4.0, 8.0]
const YARDS: Array[float] = [1.0, 1.0, 1.25]
## In a forceful one: where the colonies' loyalty settles, recruits, and how long frigates take.
const LOYALTY: Array[float] = [0.0, -5.0, -10.0]
const RECRUITS: Array[float] = [1.0, 1.0, 0.5]
const CREWS: Array[float] = [1.0, 1.0, 1.25]

## What tires people, in words.
const CAUSES := {"war": "years of war", "open": "open war", "cut_off": "colonies cut off", "home": "hard times at home",
	"cost": "what the fleet costs", "frigates": "frigates lost", "colonies": "colonies lost",
	"refused": "a peace turned down"}

var value := 0.0
var stage := Stage.RESTED
## What has added to it, by cause, less what has worn off.
var from := {}
# For each war, by the rival's id: whether the rival struck before it.
var _wars := {}
# The open war in which each rival's home was beaten, by the day it began.
var _homes := {}
var _last := 0


func _init(sim: Simulation = null) -> void:
	if sim:
		_last = floori(sim.now)


static func is_free(sim: Simulation) -> bool:
	return sim.government.regime() >= Government.Regime.REPUBLIC


func run_day(sim: Simulation, day: int) -> void:
	if sim.government.ending or day <= _last:
		return
	if day - _last > MOST_DAYS:
		_last = day - 1
	var part := float(day - _last) / Economy.YEAR
	var fighting: Array[Rival] = []
	for rival in sim.rivals.list:
		if not rival.at_war:
			_wars.erase(rival.id)
			continue
		fighting.append(rival)
		if not _wars.has(rival.id):
			_wars[rival.id] = RegimeRules.provoked(rival, rival.war_day)
		_change("frigates", FRIGATE * sim.combat.frigates_lost_to(rival.id, _last, day))
	for blockade in sim.rivals.blockades.list:
		if blockade.outcome == Blockades.Outcome.SEIZED and blockade.ended_heard > _last and blockade.ended_heard <= day:
			_change("colonies", COLONY)
	_last = day
	if fighting.is_empty():
		_rest(REST * part)
	else:
		_tire(sim, fighting, day, part)
	_restage(sim, day)


func _tire(sim: Simulation, fighting: Array[Rival], day: int, part: float) -> void:
	var worst := 0.0
	var kind := "war"
	for rival in fighting:
		var rate := rate_of(sim, rival, day)
		if rate > worst:
			worst = rate
			kind = "open" if is_open(rival) else "war"
	_change(kind, worst * (1.0 + FURTHER * (fighting.size() - 1)) * part)
	_change("cut_off", CUT_OFF * part * sim.rivals.blockades.list.filter(func(b: Blockades.Blockade) -> bool: return b.is_known()).size())
	_change("home", HOME[sim.economy.condition] * part)
	if sim.economy.upkeep > COSTLY_SHARE * sim.economy.budget:
		_change("cost", COSTLY * part)


# Open war, as far as Sol has heard.
static func is_open(rival: Rival) -> bool:
	return rival.open_war and rival.rules == Rival.Rules.WAR


## What a war adds in a year.
func rate_of(sim: Simulation, rival: Rival, day: float) -> float:
	var open := is_open(rival)
	var result := OPEN if open else LIMITED
	var entry := sim.open_war.record(rival) if open else null
	if _wars.get(rival.id, false) and day - rival.war_day <= Economy.YEAR or entry and entry.by_rival and day - rival.open_day <= Economy.YEAR:
		result *= PROVOKED
	return result


func _change(cause: String, amount: float) -> void:
	if amount <= 0.0:
		return
	amount = minf(amount, 100.0 - value)
	value += amount
	from[cause] = from.get(cause, 0.0) + amount


func _rest(amount: float) -> void:
	var before := value
	value = maxf(0.0, value - amount)
	for cause: String in from:
		from[cause] *= value / before if before > 0.0 else 0.0


## Sol hears a piece of news: a war that ends lets people breathe.
func heard(kind: String) -> void:
	if ENDINGS.has(kind):
		_rest(-ENDINGS[kind])


## The council turned down a rival's offer.
func peace_refused() -> void:
	_change("refused", Overtures.REFUSED_WEARINESS)


func world_taken() -> void:
	_rest(-WORLD)


## The fleet beat a rival at its home, which counts once in a war.
func home_beaten(rival: Rival) -> void:
	if _homes.get(rival.id, -1.0) != rival.open_day:
		_homes[rival.id] = rival.open_day
		_rest(-HOME_BEATEN)


# ---------- What it does ----------

func _restage(sim: Simulation, day: int) -> void:
	var before := stage
	while stage < Stage.EXHAUSTED and value >= STARTS[stage + 1]:
		stage = (stage + 1) as Stage
	while stage > Stage.RESTED and value < STARTS[stage] - EASES:
		stage = (stage - 1) as Stage
	apply(sim)
	if stage == before:
		return
	var worse := stage > before
	var text := ("Sol is tired of war" if stage == Stage.TIRED else "Sol is worn out by war") if worse else (
			"Sol is no longer worn out by war, but still tired of it" if stage == Stage.TIRED else "Sol has got over the war")
	sim.send_report(day, "WAR-WEARINESS: %s%s. %s" % [text, ": " + because() if worse and because() else "", effect(sim)], "hos" if worse else "rep", worse, Alerts.Kind.POLITICS)
	sim.news.post(sim, "exhausted" if stage == Stage.EXHAUSTED else "tired" if worse else "rested")


## The yards and the recruiters go by this. The regime can change at any time.
func apply(sim: Simulation) -> void:
	var free := is_free(sim)
	sim.economy.strikes = YARDS[stage] if free else 1.0
	sim.economy.crews = 1.0 if free else CREWS[stage]
	sim.roster.dodging = 1.0 if free else RECRUITS[stage]


func loyalty(sim: Simulation) -> float:
	return 0.0 if is_free(sim) else LOYALTY[stage]


## Whether an order is one to end a war, which tired people want carried out.
static func _ends_war(mandate: Mandate) -> bool:
	return mandate.kind == Mandate.Kind.CONTACT and mandate.peace


func refusal_lean(sim: Simulation, mandate: Mandate) -> float:
	return REFUSAL_LEAN[stage] if _ends_war(mandate) and is_free(sim) else 0.0


func refusal_confidence(sim: Simulation, mandate: Mandate) -> float:
	return REFUSAL_CONFIDENCE[stage] if _ends_war(mandate) and is_free(sim) else Refusals.CONFIDENCE


# ---------- In words ----------

## The two things that have tired people most, or "".
func because() -> String:
	var kinds := from.keys().filter(func(c: String) -> bool: return from[c] >= 1.0)
	kinds.sort_custom(func(a: String, b: String) -> bool: return from[a] > from[b])
	var words: Array[String] = []
	for kind: String in kinds.slice(0, 2):
		words.append(CAUSES[kind])
	return " and ".join(words)


## What the stage it has reached does, under the state's regime.
func effect(sim: Simulation) -> String:
	var free := is_free(sim)
	match stage:
		Stage.TIRED:
			return ("The council is less willing to stand behind you if you refuse to make peace." if free
					else "Nobody says so aloud, but the colonies are growing less loyal.")
		Stage.EXHAUSTED:
			return ("Strikes slow Sol's yards by a quarter, and refusing to make peace costs twice the Confidence if the council doesn't back you." if free
					else "The colonies are growing less loyal, half as many recruits sign up, and frigates take a quarter longer to crew.")
	return "It has no effect on the fleet now."


## A warning for a request to go to war, or "".
func note(sim: Simulation) -> String:
	if stage == Stage.RESTED:
		return ""
	var figure := "" if Opinion.is_official(sim) else " (%d of 100)" % roundi(value)
	return " Sol is already %s%s." % ["tired of war" if stage == Stage.TIRED else "worn out by war", figure]
