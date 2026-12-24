class_name Opinion
extends RefCounted
## What the people of Sol think: how far they support the fleet, and how much appetite they have for
## a fight. They judge by the news that reaches Sol. Opinion always drifts back toward the middle, and
## it never touches a review: it nudges votes on war and peace, and it decides elections.

const MIDDLE := 50.0
## How far opinion drifts back in a year.
const PER_YEAR := 10.0
const STEP_DAYS := 10
## Where support settles, by the home world's condition, from crisis to thriving.
const HOME: Array[float] = [-15.0, -8.0, -4.0, 0.0, 8.0]
## A long war wears the appetite down: where it settles falls this much for each year, up to a limit.
const WAR_WEARY := -10.0
const MOST_WEARY := -25.0

## What each kind of news does: [support, appetite].
const NEWS := {
	"ship_lost": [-4.0, -2.0], "battle_loss": [-5.0, -4.0], "battle_won": [3.0, 1.0], "battle_drawn": [-1.0, 0.0],
	"raid": [-2.0, 1.0], "outpost": [2.0, 0.0], "grown": [1.0, 0.0], "slowdown": [-1.0, 0.0],
	"uprising": [-3.0, 0.0], "crushed": [-3.0, -3.0], "charter": [1.0, -1.0], "calmed": [2.0, 0.0],
	"refused_fire": [-1.0, -2.0], "independence": [-5.0, 0.0], "joined": [-6.0, 4.0],
	"claim": [0.0, 1.0], "harassed": [-1.0, 3.0], "attack": [-3.0, 6.0], "blockade": [-2.0, 5.0], "ultimatum": [0.0, 5.0],
	"armistice": [2.0, -3.0], "peace": [4.0, -5.0], "treaty": [2.0, -4.0], "violation": [0.0, 3.0],
}
## The same kind of news again within this many days counts for this much.
const REPEAT_DAYS := 60.0
const REPEAT := 0.35
## Toward Force the state keeps bad news quiet: at the far end it does this much less to support.
const HUSHED := 0.5
## A lie to the council that comes out.
const LIED := -5.0
## A new Admiral takes over this much of the old one's standing.
const INHERITED := 0.5

## How far an appetite of 100 or 0 moves a councillor's vote on war or peace, by regime.
const VOTE_WEIGHT: Array[float] = [0.1, 0.2, 0.35, 0.5, 0.75]

## Elections: every four years from the Republic to the Concord. The public must lean at least this
## far for a seat to move.
const ELECTION_YEARS := 4
const SWING := 8.0
## Voters tire of a faction: its lean falls this much for each seat it holds above two, and rises for
## each below.
const PER_SEAT := 3.0
## What each world at the Colony stage adds: loyal ones to the Industrialists, others to the Doves.
const WORLD_VOTE := 2.0
const MOST_WORLDS := 6.0
## Hard times at home speak for the Industrialists.
const HARD_TIMES: Array[float] = [14.0, 9.0, 2.0, 0.0, 0.0]
## A new councillor starts this much warmer or cooler for each point of support above or below 50.
const COATTAILS := 0.4

## Polls come out each quarter, off by up to this much. A Martial Hegemony prints its own.
const POLL_ERROR := 3.0
const OFFICIAL_FLOOR := 80.0

const SUPPORT_WORDS: Array[String] = ["hostile", "unhappy", "divided", "behind the fleet", "proud of the fleet"]
const APPETITE_WORDS: Array[String] = ["wants peace", "tired of fighting", "wary", "ready to fight", "wants a fight"]


## One election: the lean of each faction, and who won and lost the seat.
class Election:
	extends RefCounted
	var year: int
	var leans: Array[float] = []
	## The faction that gained a seat, or -1.
	var winner := -1


var support := MIDDLE
var appetite := MIDDLE
## The latest poll, and the one before, as [support, appetite].
var poll: Array[float] = [MIDDLE, MIDDLE]
var last_poll: Array[float] = [MIDDLE, MIDDLE]
var elections: Array[Election] = []
## What moved it: [day, kind, support, appetite].
var changes: Array = []
var _last := {}
var _rng: SimRng


func _init(sim: Simulation) -> void:
	_rng = SimRng.new(sim.seed_value * 79 + 47)


func run_day(sim: Simulation, day: int) -> void:
	if sim.government.ending or day == 0:
		return
	if day % STEP_DAYS == 0:
		var step := PER_YEAR * STEP_DAYS / Economy.YEAR
		support = move_toward(support, MIDDLE + HOME[sim.economy.condition], step)
		appetite = move_toward(appetite, MIDDLE + _weariness(sim, day), step)
	if day % (ELECTION_YEARS * Economy.YEAR) == 0 and holds_elections(sim):
		_elect(sim, day)
	if day % Economy.YEAR == 0 or Readiness.QUARTER_DAYS.has(day % Economy.YEAR):
		_take_poll()


func _weariness(sim: Simulation, day: int) -> float:
	var result := 0.0
	for rival in sim.rivals.list:
		if rival.at_war:
			result = minf(result, maxf(MOST_WEARY, (day - rival.war_day) / Economy.YEAR * WAR_WEARY))
	return result


## Sol hears a piece of news.
func heard(sim: Simulation, kind: String) -> void:
	if kind == "removed":
		support = lerpf(MIDDLE, support, INHERITED)
		return
	if not NEWS.has(kind):
		return
	var share := REPEAT if sim.now < _last.get(kind, -INF) + REPEAT_DAYS else 1.0
	_last[kind] = sim.now
	move(sim, NEWS[kind][0] * share, NEWS[kind][1] * share, kind)


func move(sim: Simulation, for_support: float, for_appetite: float, why: String) -> void:
	if for_support < 0.0:
		for_support *= 1.0 - HUSHED * clampf(-sim.government.alignment / 100.0, 0.0, 1.0)
	support = _pushed(support, for_support)
	appetite = _pushed(appetite, for_appetite)
	changes.append([sim.now, why, for_support, for_appetite])


# The farther opinion is from the middle, the harder it is to push it farther.
static func _pushed(value: float, amount: float) -> float:
	if amount * (value - MIDDLE) > 0.0:
		amount *= 1.0 - absf(value - MIDDLE) / MIDDLE
	return clampf(value + amount, 0.0, 100.0)


## How far the public moves each councillor toward war, or, taken away, toward peace.
func war_lean(sim: Simulation) -> float:
	return (appetite - MIDDLE) / MIDDLE * VOTE_WEIGHT[sim.government.regime()]


# ---------- Polls ----------

func _take_poll() -> void:
	last_poll = poll.duplicate()
	poll = [_ask(support), _ask(appetite)]


func _ask(truth: float) -> float:
	return clampf(truth + (_rng.next() * 2.0 - 1.0) * POLL_ERROR, 0.0, 100.0)


## Whether the state prints figures of its own instead of a poll.
static func is_official(sim: Simulation) -> bool:
	return sim.government.regime() == Government.Regime.MARTIAL_HEGEMONY


## Support as published.
func published(sim: Simulation) -> float:
	return OFFICIAL_FLOOR + poll[0] * (100.0 - OFFICIAL_FLOOR) / 100.0 if is_official(sim) else poll[0]


static func word(words: Array[String], value: float) -> String:
	return words[clampi(floori(value / 20.0), 0, words.size() - 1)]


# ---------- Elections ----------

static func holds_elections(sim: Simulation) -> bool:
	return sim.government.regime() >= Government.Regime.REPUBLIC


## The year at whose end the next election falls.
static func next_election(sim: Simulation) -> int:
	return (floori(sim.now / (ELECTION_YEARS * Economy.YEAR)) + 1) * ELECTION_YEARS


## How far the public leans to each faction, in Councillor.Faction order.
func leans(sim: Simulation) -> Array[float]:
	var loyal := 0.0
	var restless := 0.0
	for colony in sim.economy.colonies:
		if colony.stage >= Colony.Stage.COLONY:
			if colony.loyalty >= Separatism.LOYAL:
				loyal += WORLD_VOTE
			else:
				restless += WORLD_VOTE
	var result: Array[float] = [appetite - MIDDLE, MIDDLE - appetite + minf(restless, MOST_WORLDS),
			HARD_TIMES[sim.economy.condition] + minf(loyal, MOST_WORLDS)]
	for faction in result.size():
		result[faction] -= PER_SEAT * (sim.government.seats(faction as Councillor.Faction) - 2)
	return result


func _elect(sim: Simulation, day: int) -> void:
	var election := Election.new()
	election.year = day / Economy.YEAR
	election.leans = leans(sim)
	elections.append(election)
	var best := 0
	for i in election.leans.size():
		if election.leans[i] > election.leans[best]:
			best = i
	var text := "ELECTION: the voters leave the council as it is."
	if election.leans[best] >= SWING:
		var member := sim.government.move_seat(sim, best as Councillor.Faction)
		if member:
			election.winner = best
			member.relationship = clampf(Councillor.NEUTRAL + (support - MIDDLE) * COATTAILS, 0.0, 100.0)
			text = "ELECTION: the voters turn to the %ss, who gain a seat on the council. Councillor %s was elected %s." % [
					Councillor.FACTION_NAMES[best], member.name,
					"on your good name" if support >= 60.0 else "on promises to rein you in" if support < 40.0 else "with little said about you"]
	sim.send_report(day, text, "cmd", true)
