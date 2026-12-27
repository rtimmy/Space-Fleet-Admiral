class_name Opinion
extends RefCounted
## What the people of Sol think: how far they support the fleet, and how much appetite they have for
## a fight. They judge by the news that reaches Sol. Opinion always drifts back toward the middle, and
## it never touches a review: it nudges votes on war and peace and the budget, and it decides elections.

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
	"uprising": [-3.0, 0.0], "crushed": [-3.0, -3.0], "occupied": [-1.0, -2.0], "won_over": [4.0, -1.0], "charter": [1.0, -1.0], "calmed": [2.0, 0.0],
	"refused_fire": [-1.0, -2.0], "independence": [-5.0, 0.0], "joined": [-6.0, 4.0],
	"claim": [0.0, 1.0], "harassed": [-1.0, 3.0], "attack": [-3.0, 6.0], "blockade": [-2.0, 5.0], "ultimatum": [0.0, 5.0],
	"stranger": [-1.0, 1.0], "strangers": [-1.0, 2.0], "warships_home": [-2.0, 4.0], "scout_home": [0.0, 0.5],
	"retaken": [5.0, -1.0], "armistice": [2.0, -3.0], "peace": [4.0, -5.0], "treaty": [2.0, -4.0], "violation": [0.0, 3.0],
	"open_war": [-1.0, -1.0], "war_won": [7.0, -3.0], "war_lost": [-8.0, -4.0],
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
## The campaign opens this long before.
const CAMPAIGN_DAYS := 90
## What voters say moved them, by what changed their appetite for a fight.
const REASONS := {
	"ship_lost": "crews lost", "battle_loss": "defeat in battle", "battle_won": "victories in battle", "raid": "raids on the colonies",
	"crushed": "the dead of an uprising", "occupied": "a world taken from its people", "won_over": "a lost colony won over", "charter": "a colony's charter", "refused_fire": "an officer who would not fire",
	"joined": "a colony lost to a rival", "claim": "rival claims", "harassed": "harassed shipping", "attack": "attacks by a rival",
	"blockade": "a blockade", "retaken": "a colony won back", "ultimatum": "a rival's ultimatum", "stranger": "strange ships at Sol", "strangers": "strange ships at Sol",
	"warships_home": "a rival's warships at Sol", "scout_home": "a rival's scouts at Sol", "armistice": "the armistice", "peace": "peace", "treaty": "a treaty",
	"open_war": "open war", "war_won": "a war won", "war_lost": "a war lost",
	"violation": "broken treaties", "took responsibility": "your admission of responsibility", "defended the fleet": "your defense of the fleet",
}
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

## Where there are elections, the council minds the latest poll when it sets what Sol pays the fleet:
## up to this share more or less, reached this far from the middle.
const MOST_BUDGET := 0.06
const BUDGET_SPAN := 30.0

## Polls come out each quarter, off by up to this much. A Martial Hegemony publishes its own.
const POLL_ERROR := 3.0
const OFFICIAL_FLOOR := 80.0

## The Admiral may make a statement on these, within this many days, and then not again for a while.
## Raids are common, so they come up less often.
const STATEMENTS := {
	"ship_lost": "{ship} was lost with its crew",
	"battle_loss": "{ship} was lost in battle at {place}",
	"raid": "raiders struck {place}",
	"crushed": "the fleet fired on the people of {place}",
	"independence": "{place} has left Sol",
	"joined": "{place} has left Sol and joined {rival}",
}
const STATEMENT_DAYS := 30.0
const STATEMENT_GAP := 90.0
const RAID_GAP := 365.0
## Taking responsibility: support won, what the Doves think, and the Confidence it costs by regime.
## The more a state leans on force, the more it takes an admission for weakness. It never ends a command.
const BLAME_SUPPORT := 5.0
## An admission cools the appetite for a fight by this much, and defending the fleet warms it.
const STATEMENT_APPETITE := 3.0
const BLAME_DOVES := 2.0
const BLAME_CONFIDENCE: Array[float] = [6.0, 5.0, 4.0, 3.0, 2.0]
## Defending the fleet pleases the Hawks and annoys the Doves. The public agrees if it already
## supports the fleet, and otherwise takes it as an excuse.
const DEFEND_SUPPORT := 2.0
const DEFEND_FEELINGS := {Councillor.Faction.HAWKS: 3.0, Councillor.Faction.DOVES: -3.0}

const SUPPORT_WORDS: Array[String] = ["hostile", "unhappy", "divided", "behind the fleet", "proud of the fleet"]
const APPETITE_WORDS: Array[String] = ["wants peace", "tired of fighting", "wary", "ready to fight", "wants a fight"]


enum Answer { NONE, BLAME, DEFEND, SILENCE }


## Something the public expects the Admiral to speak about.
class Statement:
	extends RefCounted
	var kind: String
	## What happened, as part of a sentence.
	var what: String
	var day: float
	var deadline: float
	var answer := Answer.NONE
	## The result stays quiet until the player has had a chance to watch it.
	var battle: Battle


## One election: the lean of each faction, and who won and lost the seat.
class Election:
	extends RefCounted
	var year: int
	var leans: Array[float] = []
	## The faction that gained a seat, or -1.
	var winner := -1
	## Who took the seat, if anyone.
	var member: Councillor
	## The result in words.
	var text: String


## The last weeks before an election.
class Campaign:
	extends RefCounted
	var deadline: float


var support := MIDDLE
var appetite := MIDDLE
## The latest poll, and the one before, as [support, appetite].
var poll: Array[float] = [MIDDLE, MIDDLE]
var last_poll: Array[float] = [MIDDLE, MIDDLE]
var elections: Array[Election] = []
var statements: Array[Statement] = []
## The campaign under way, or null.
var campaign: Campaign
## What moved it: [day, kind, support, appetite].
var changes: Array = []
var _last := {}
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 79 + 47)


func run_day(sim: Simulation, day: int) -> void:
	if sim.government.ending or day == 0:
		return
	for statement in statements:
		if statement.answer == Answer.NONE and day >= statement.deadline:
			statement.answer = Answer.SILENCE
	if day % STEP_DAYS == 0:
		var step := PER_YEAR * STEP_DAYS / Economy.YEAR
		support = move_toward(support, MIDDLE + HOME[sim.economy.condition], step)
		appetite = move_toward(appetite, MIDDLE + _weariness(sim, day), step)
	if campaign and (day >= campaign.deadline or not holds_elections(sim)):
		campaign = null
	if day % (ELECTION_YEARS * Economy.YEAR) == 0 and holds_elections(sim):
		_elect(sim, day)
	elif (day + CAMPAIGN_DAYS) % (ELECTION_YEARS * Economy.YEAR) == 0 and holds_elections(sim):
		campaign = Campaign.new()
		campaign.deadline = day + CAMPAIGN_DAYS
		sim.send_report(day, "CAMPAIGN: the voters choose in %d days. %s" % [CAMPAIGN_DAYS, forecast(sim)], "cmd", true)
	if day % Economy.YEAR == 0 or Readiness.QUARTER_DAYS.has(day % Economy.YEAR):
		_take_poll()


func _weariness(sim: Simulation, day: int) -> float:
	var result := 0.0
	for rival in sim.rivals.list:
		if rival.at_war:
			# Open war wears people out twice as fast.
			var days := day - rival.war_day + (day - rival.open_day if rival.open_war else 0.0)
			result = minf(result, maxf(MOST_WEARY, days / Economy.YEAR * WAR_WEARY))
	return result


## Sol hears a piece of news. Its effect may be a share of the usual.
func heard(sim: Simulation, kind: String, share := 1.0) -> void:
	if kind == "removed":
		support = lerpf(MIDDLE, support, INHERITED)
		# The new Admiral has nothing to answer for.
		for statement in statements:
			if statement.answer == Answer.NONE:
				statement.answer = Answer.SILENCE
		return
	if not NEWS.has(kind):
		return
	share *= REPEAT if sim.now < _last.get(kind, -INF) + REPEAT_DAYS else 1.0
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


## What the latest poll does to Sol's part of the next budget, as a share of it.
func budget_share(sim: Simulation) -> float:
	return clampf((poll[0] - MIDDLE) / BUDGET_SPAN, -1.0, 1.0) * MOST_BUDGET if holds_elections(sim) else 0.0


# ---------- Statements ----------

## A piece of news may call for a word from the Admiral. Words fill in the ship, place and rival.
func expect_statement(sim: Simulation, kind: String, words: Dictionary, battle: Battle = null) -> void:
	if not STATEMENTS.has(kind) or sim.government.ending:
		return
	for earlier in statements:
		if sim.now < earlier.day + (RAID_GAP if kind == "raid" and earlier.kind == "raid" else STATEMENT_GAP):
			return
	var statement := Statement.new()
	statement.kind = kind
	statement.what = STATEMENTS[kind].format(words)
	statement.day = sim.now
	statement.deadline = sim.now + STATEMENT_DAYS
	statement.battle = battle
	statements.append(statement)


func open_statements() -> Array[Statement]:
	return statements.filter(func(s: Statement) -> bool:
		return s.answer == Answer.NONE and (s.battle == null or s.battle.seen))


func blame_cost(sim: Simulation) -> float:
	return minf(BLAME_CONFIDENCE[sim.government.regime()], maxf(0.0, sim.government.confidence - 1.0))


func make_statement(sim: Simulation, statement: Statement, answer: Answer) -> void:
	if statement.answer != Answer.NONE or answer == Answer.NONE:
		return
	statement.answer = answer
	var words := {"admiral": sim.government.title() + " " + sim.government.admiral}
	match answer:
		Answer.BLAME:
			sim.government.lose_confidence(sim, blame_cost(sim))
			sim.government.factions_feel({Councillor.Faction.DOVES: BLAME_DOVES})
			move(sim, BLAME_SUPPORT, -STATEMENT_APPETITE, "took responsibility")
			sim.add_log(sim.now, "STATEMENT: %s. You take responsibility." % _sentence(statement.what), "cmd")
			sim.news.post(sim, "took_blame", null, -1, words)
		Answer.DEFEND:
			sim.government.factions_feel(DEFEND_FEELINGS)
			move(sim, DEFEND_SUPPORT if support >= MIDDLE else -DEFEND_SUPPORT, STATEMENT_APPETITE, "defended the fleet")
			sim.add_log(sim.now, "STATEMENT: %s. You defend the fleet." % _sentence(statement.what), "cmd")
			sim.news.post(sim, "defended", null, -1, words)


static func _sentence(what: String) -> String:
	return what.left(1).to_upper() + what.substr(1)


# ---------- Polls ----------

func _take_poll() -> void:
	last_poll = poll.duplicate()
	poll = [_ask(support), _ask(appetite)]


func _ask(truth: float) -> float:
	return clampf(truth + (_rng.next() * 2.0 - 1.0) * POLL_ERROR, 0.0, 100.0)


## Whether the state publishes figures of its own instead of a poll.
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
func leans(sim: Simulation, by_poll := false) -> Array[float]:
	var wish := (poll[1] if by_poll else appetite) - MIDDLE
	var loyal := 0.0
	var restless := 0.0
	for colony in sim.economy.colonies:
		if colony.stage >= Colony.Stage.COLONY:
			if colony.loyalty >= Separatism.LOYAL:
				loyal += WORLD_VOTE
			else:
				restless += WORLD_VOTE
	var result: Array[float] = [wish, -wish + minf(restless, MOST_WORLDS),
			HARD_TIMES[sim.economy.condition] + minf(loyal, MOST_WORLDS)]
	for faction in result.size():
		result[faction] -= PER_SEAT * (sim.government.seats(faction as Councillor.Faction) - 2)
	return result


static func _leader(its_leans: Array[float]) -> int:
	return its_leans.find(its_leans.max())


## How the voters lean on the latest poll, and why.
func forecast(sim: Simulation) -> String:
	var now := leans(sim, true)
	var best := _leader(now)
	if now[best] < SWING:
		return "On the latest poll no faction stands out, so the council would stay as it is."
	return "On the latest poll they lean toward the %ss%s." % [Councillor.FACTION_NAMES[best], _because(sim, best)]


# What has moved voters toward a faction since the last election: at most two things, the strongest first.
func _because(sim: Simulation, faction: int) -> String:
	var reasons: Array[String] = []
	if faction == Councillor.Faction.INDUSTRIALISTS:
		if HARD_TIMES[sim.economy.condition] > 0.0:
			reasons.append("hard times at home")
		if sim.economy.colonies.any(func(c: Colony) -> bool: return c.stage >= Colony.Stage.COLONY and c.loyalty >= Separatism.LOYAL):
			reasons.append("the votes of loyal colonies")
	else:
		var toward := 1.0 if faction == Councillor.Faction.HAWKS else -1.0
		var totals := {}
		var since: float = elections[-1].year * Economy.YEAR if not elections.is_empty() and elections[-1].year * Economy.YEAR < sim.now else -INF
		for change: Array in changes:
			if change[0] > since and REASONS.has(change[1]) and change[3] * toward > 0.0:
				totals[change[1]] = totals.get(change[1], 0.0) + absf(change[3])
		var kinds := totals.keys()
		kinds.sort_custom(func(a: String, b: String) -> bool: return totals[a] > totals[b])
		for kind: String in kinds.slice(0, 2):
			reasons.append(REASONS[kind])
	return ", moved by " + " and ".join(reasons) if not reasons.is_empty() else ""


func _elect(sim: Simulation, day: int) -> void:
	var election := Election.new()
	election.year = day / Economy.YEAR
	election.leans = leans(sim)
	var best := _leader(election.leans)
	var because := _because(sim, best)
	elections.append(election)
	var text := "ELECTION: no faction stood out, and the voters leave the council as it is."
	if election.leans[best] >= SWING:
		var member := sim.government.move_seat(sim, best as Councillor.Faction)
		if member:
			election.winner = best
			election.member = member
			member.relationship = clampf(Councillor.NEUTRAL + (support - MIDDLE) * COATTAILS, 0.0, 100.0)
			text = "ELECTION: the voters turn to the %ss%s. They gain a seat on the council. Councillor %s was elected %s." % [
					Councillor.FACTION_NAMES[best], because, member.name,
					"on your good name" if support >= 60.0 else "on promises to rein you in" if support < 40.0 else "with little said about you"]
	election.text = text.trim_prefix("ELECTION: ")
	sim.send_report(day, text, "cmd", true)
