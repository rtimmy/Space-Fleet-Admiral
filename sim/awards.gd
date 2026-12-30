class_name Awards
extends RefCounted
## Medals for officers. The staff recommend them from the service records, once headquarters has
## heard of a deed and the player has watched the battle: in a batch at the end of each year, and at
## once for valor. The Admiral decides. A medal changes how officers feel and how they are
## regarded, never how well they do their work. Those who are passed over notice.
##
## Ships can earn a unit citation, which is rare and stays with the ship.

## From the least to the greatest. Saved games hold these by number.
enum Medal { COMMENDATION, RECONNAISSANCE, COMBAT, GUARDIAN, COMMAND, VALOR }

const NAMES: Array[String] = ["Commendation", "Reconnaissance Medal", "Fleet Combat Medal", "Guardian's Cross",
		"Distinguished Command Medal", "Medal of Valor"]
## What each does to how the officer feels about the Admiral, and to their reputation.
const FEELING: Array[float] = [3.0, 6.0, 6.0, 8.0, 10.0, 12.0]
const STANDING: Array[float] = [1.0, 3.0, 3.0, 4.0, 5.0, 8.0]
## Each one of the same kind given in this many years takes a share off what the next is worth.
const RECENT_YEARS := 3
const INFLATION := 0.15
const LEAST_WORTH := 0.25

const AMBITIOUS := 1.5
const GLORY := 2.0
const HUMANITARIAN := 0.5
## What By-the-book officers think of a medal above what the staff recommended.
const UNEARNED := 3.0
## An Ambitious officer with a medal expects a promotion within this many years.
const EXPECT_YEARS := 2
const LET_DOWN := 5.0

## One medal for every so many systems surveyed, battles won and convoys brought in.
const SURVEYS := 10
const BATTLES := 3
const CONVOYS := 10
## The enemy's hulls against ours: an even fight or worse, and enough to call a big one hard.
const EVEN := 1.0
const HARD := 0.7
const BIG := 3
## Valor is winning with this much of the hull left, or none.
const CRIPPLED := 0.3

## Turned down while someone who did no more was decorated: this share of what the medal would have
## been worth to them, the other way.
const SLIGHT := 0.5

## A ship is recommended for a citation after so many battles won or systems surveyed in one year, or
## for beating a force this much stronger.
const CITED_BATTLES := 3
const CITED_SURVEYS := 7
const CITED_ODDS := 1.25
const CITATION := "Unit Citation"
const CITATION_STANDING := 3.0
## What it means to the officer who was in command. It honors the crew: a Humanitarian likes that
## best, and those who want the credit themselves get nothing out of it.
const CITATION_FEELING := 3.0
const SHIP_REPUTATIONS: Array[String] = ["None yet", "Known", "Respected", "Renowned", "Legendary"]
const SHIP_SCORES: Array[float] = [0.0, 1.0, 4.0, 8.0, 14.0]
## How an officer feels about being given a ship like that for the first time.
const PROUD_TO_SERVE: Array[float] = [0.0, 1.0, 2.0, 4.0, 6.0]

## Medals from this one up are news in the capital.
const HEADLINE := Medal.COMMAND

const REPUTATIONS: Array[String] = ["None yet", "Noted", "Respected", "Decorated", "Celebrated"]
const REPUTATION_SCORES: Array[float] = [0.0, 1.0, 5.0, 12.0, 25.0]


## A medal an officer holds.
class Award:
	var medal := Medal.COMMENDATION
	var day := 0.0
	var citation := ""
	## What it added to their reputation.
	var standing := 0.0


class Recommendation:
	var officer := -1
	var medal := Medal.COMMENDATION
	var citation := ""
	var ship := -1
	var star := -1
	var day := 0.0
	## What the Admiral may give instead, from the least to the greatest.
	var choices: Array[Medal] = []


## A ship recommended for a citation. The officer is the one in command at the time, or -1.
class ShipRecommendation:
	var ship := -1
	var officer := -1
	var star := -1
	var text := ""
	var day := 0.0


## A citation a ship holds.
class Citation:
	var day := 0.0
	var text := ""
	## What it added to the ship's reputation.
	var standing := 0.0


## What became of a recommendation. Worth is that of the medal the staff recommended.
class Outcome:
	var officer := -1
	var worth := 0.0
	var day := 0.0
	var given := false
	## Turned down, and resented already.
	var settled := false


## Waiting for the Admiral, oldest first.
var open: Array[Recommendation] = []
var ships: Array[ShipRecommendation] = []
# Deserved this year, and put forward at the end of it.
var _deserved: Array[Recommendation] = []
# How often each officer has done each kind of thing, by "officer/kind".
var _counts := {}
# The kind and day of every medal given.
var _given: Array[Vector2] = []
# The days of every citation given.
var _cited: Array[float] = []
var _outcomes: Array[Outcome] = []
# What ships have done since the last year's end.
var _this_year: Array[ServiceRecords.Entry] = []


func _init(sim: Simulation = null) -> void:
	if sim and sim.records:
		# In a game saved before there were medals, what is already on record counts toward the next.
		for entry in sim.records.entries:
			if entry.officer >= 0 and entry.success and entry.heard <= sim.now:
				_count(entry)


# ---------- Recommending ----------

## Headquarters has heard of these, and the player knows how they ended. True if the staff
## recommend something at once.
func consider(sim: Simulation, entries: Array[ServiceRecords.Entry]) -> bool:
	var at_once := false
	for entry in entries:
		if entry.success and entry.kind in [ServiceRecords.Kind.BATTLE, ServiceRecords.Kind.SURVEY]:
			_this_year.append(entry)
		if entry.officer < 0 or not entry.success:
			continue
		var found := _judge(sim, entry)
		if found == null:
			continue
		if found.medal == Medal.VALOR:
			var officer := sim.roster.officers[found.officer]
			if _is_eligible(officer):
				open.append(found)
				at_once = true
				sim.add_log(sim.now, "DECORATIONS: the staff recommend %s for the Medal of Valor%s." % [officer.titled_name(),
						", posthumously" if officer.killed else ""], "rep")
		else:
			_deserved.append(found)
	return at_once


func run_day(sim: Simulation, day: int) -> void:
	open = open.filter(func(r: Recommendation) -> bool: return _is_eligible(sim.roster.officers[r.officer]))
	for officer in sim.roster.serving():
		if officer.expects_promotion >= 0.0 and day >= officer.expects_promotion:
			officer.expects_promotion = -1.0
			# One who doesn't qualify, or for whom there is no post, understands.
			if sim.roster.promotion_bar(sim, officer) == "":
				officer.feel(-LET_DOWN)
				sim.add_log(sim.now, "%s was decorated and expected a promotion by now." % officer.titled_name(), "hos")
	if day % Economy.YEAR == 0:
		_put_forward(sim, day)
		_put_ships_forward(sim, day)


# The best of what each officer did this year. Those nobody decided on since last year lapse.
func _put_forward(sim: Simulation, day: int) -> void:
	for one in open.filter(func(r: Recommendation) -> bool: return day - r.day >= Economy.YEAR):
		open.erase(one)
		_note_outcome(sim, one, false)
	_outcomes = _outcomes.filter(func(o: Outcome) -> bool: return day - o.day < 2 * Economy.YEAR)
	var best := {}
	for one in _deserved:
		if not best.has(one.officer) or one.medal >= best[one.officer].medal:
			best[one.officer] = one
	_deserved.clear()
	var fresh: Array[Recommendation] = []
	for one: Recommendation in best.values():
		if _is_eligible(sim.roster.officers[one.officer]):
			one.day = day
			fresh.append(one)
	if fresh.is_empty():
		return
	fresh.sort_custom(func(a: Recommendation, b: Recommendation) -> bool:
		return a.medal > b.medal if a.medal != b.medal else a.officer < b.officer)
	open.append_array(fresh)
	sim.add_log(sim.now, "DECORATIONS: the staff recommend %s for the past year." % (
			sim.roster.officers[fresh[0].officer].titled_name() if fresh.size() == 1 else "%d officers" % fresh.size()), "rep")


# Ships that did something out of the ordinary this year.
func _put_ships_forward(sim: Simulation, day: int) -> void:
	ships = ships.filter(func(r: ShipRecommendation) -> bool: return day - r.day < Economy.YEAR)
	var by_ship := {}
	for entry in _this_year:
		var its: Array = by_ship.get_or_add(entry.ship, [])
		its.append(entry)
	_this_year.clear()
	var names: Array[Ship] = []
	for id: int in by_ship:
		var one := _judge_ship(sim, by_ship[id])
		if one:
			one.day = day
			ships.append(one)
			names.append(sim.ships[id])
	if not names.is_empty():
		sim.add_log(sim.now, "DECORATIONS: the staff recommend %s for a unit citation." % Combat.names(names), "rep")


# What a ship's year deserves, or null. The entries are its battles won and surveys finished.
static func _judge_ship(sim: Simulation, entries: Array) -> ShipRecommendation:
	var battles := entries.filter(func(e: ServiceRecords.Entry) -> bool: return e.kind == ServiceRecords.Kind.BATTLE)
	var surveys := entries.size() - battles.size()
	var hardest: ServiceRecords.Entry
	for entry: ServiceRecords.Entry in battles:
		if hardest == null or entry.odds > hardest.odds:
			hardest = entry
	var one := ShipRecommendation.new()
	var last: ServiceRecords.Entry = entries.back()
	if hardest and hardest.odds >= CITED_ODDS:
		last = hardest
		one.text = "For beating %s at %s on Day %d, a force much stronger than ours." % [hardest.detail,
				sim.stars[hardest.star].short_name(), roundi(hardest.day)]
	elif battles.size() >= CITED_BATTLES:
		last = battles.back()
		one.text = "For winning %d battles in a year, the latest of them at %s." % [battles.size(), sim.stars[last.star].short_name()]
	elif surveys >= CITED_SURVEYS:
		one.text = "For surveying %d systems in a year." % surveys
	else:
		return null
	one.ship = last.ship
	one.officer = last.officer
	one.star = last.star
	return one


# Those still serving, and those who died.
static func _is_eligible(officer: Officer) -> bool:
	return officer.killed or officer.status != Officer.Status.GONE


func _count(entry: ServiceRecords.Entry) -> int:
	var key := "%d/%d" % [entry.officer, entry.kind]
	_counts[key] = _counts.get(key, 0) + 1
	return _counts[key]


# What a deed deserves, or null.
func _judge(sim: Simulation, entry: ServiceRecords.Entry) -> Recommendation:
	var done := _count(entry)
	var at := sim.stars[entry.star].short_name()
	var its_ship := sim.ships[entry.ship].name
	match entry.kind:
		ServiceRecords.Kind.SURVEY:
			if done % SURVEYS == 0:
				return _recommend(entry, Medal.RECONNAISSANCE, "For surveying %d systems, the latest of them %s in %s." % [done, at, its_ship])
		ServiceRecords.Kind.CONVOY:
			if done % CONVOYS == 0:
				return _recommend(entry, Medal.COMMENDATION, "For bringing in %d convoys, the latest of them to %s in %s." % [done, at, its_ship])
		ServiceRecords.Kind.SETTLED:
			return _recommend(entry, Medal.COMMENDATION, "For founding the outpost at %s without a mishap." % at)
		ServiceRecords.Kind.BATTLE:
			var against := "%s at %s on Day %d" % [entry.detail, at, roundi(entry.day)]
			if entry.hull_left <= CRIPPLED:
				return _recommend(entry, Medal.VALOR, "For fighting on against %s, until %s." % [against,
						"%s was lost, in a battle that was won" % its_ship if entry.hull_left <= 0.0
						else "the battle was won with %d%% of %s's hull left" % [ceili(entry.hull_left * 100.0), its_ship]])
			if entry.led >= BIG and entry.odds >= HARD:
				return _recommend(entry, Medal.COMMAND, "For leading %d ships to victory over %s." % [entry.led, against])
			if entry.led > 0 and entry.at_colony:
				return _recommend(entry, Medal.GUARDIAN, "For defending the colony at %s against %s, on Day %d." % [at, entry.detail, roundi(entry.day)])
			if entry.led > 0 and entry.odds >= EVEN:
				return _recommend(entry, Medal.COMBAT, "For beating %s, a force as strong as their own or stronger." % against)
			if done % BATTLES == 0:
				return _recommend(entry, Medal.COMBAT, "For winning %d battles, the latest of them against %s." % [done, against])
			if entry.at_colony or entry.odds >= EVEN:
				return _recommend(entry, Medal.COMMENDATION, "For their part in the victory over %s." % against)
	return null


static func _recommend(entry: ServiceRecords.Entry, medal: Medal, citation: String) -> Recommendation:
	var one := Recommendation.new()
	one.officer = entry.officer
	one.medal = medal
	one.citation = citation
	one.ship = entry.ship
	one.star = entry.star
	one.day = entry.heard
	one.choices.append(Medal.COMMENDATION)
	# The medal for their line of work, if there is one.
	if medal in [Medal.RECONNAISSANCE, Medal.COMBAT, Medal.GUARDIAN]:
		one.choices.append(medal)
	elif entry.kind == ServiceRecords.Kind.BATTLE:
		one.choices.append(Medal.COMBAT)
	one.choices.append(Medal.COMMAND)
	one.choices.append(Medal.VALOR)
	return one


# ---------- Deciding ----------

## Gives an officer the medal the staff recommended, or another of the choices.
func give(sim: Simulation, one: Recommendation, medal: Medal) -> void:
	if not open.has(one) or not one.choices.has(medal):
		return
	var officer := sim.roster.officers[one.officer]
	open.erase(one)
	var share := worth(medal, sim.now)
	var award := Award.new()
	award.medal = medal
	award.day = sim.now
	award.citation = one.citation
	award.standing = STANDING[medal] * share
	officer.awards.append(award)
	_given.append(Vector2(medal, sim.now))
	if not officer.killed:
		officer.feel(FEELING[medal] * share * _taste(officer))
		if (medal > Medal.COMMENDATION and officer.traits.has(Officer.Trait.AMBITIOUS)
				and officer.rank < Officer.Rank.COMMODORE and officer.expects_promotion < 0.0):
			officer.expects_promotion = sim.now + EXPECT_YEARS * Economy.YEAR
	var text := "%s receives %s%s%s." % [officer.titled_name(), "a " if medal == Medal.COMMENDATION else "the ",
			NAMES[medal].to_lower() if medal == Medal.COMMENDATION else NAMES[medal], ", posthumously" if officer.killed else ""]
	if medal > one.medal:
		var offended := false
		for other in sim.roster.serving():
			if other != officer and other.traits.has(Officer.Trait.BY_THE_BOOK):
				other.feel(-UNEARNED)
				offended = true
		if offended:
			text += " Some officers think it more than was earned."
	sim.add_log(sim.now, text, "cmd")
	if sim.rivals:
		sim.rivals.decorated(sim, officer)
	if medal >= HEADLINE and sim.news:
		sim.news.post(sim, "decorated", null, one.star, {"officer": officer.titled_name(), "medal": NAMES[medal]})
	_note_outcome(sim, one, true)


func decline(sim: Simulation, one: Recommendation) -> void:
	if open.has(one):
		open.erase(one)
		sim.add_log(sim.now, "You turn down the staff's recommendation for %s." % sim.roster.officers[one.officer].titled_name(), "cmd")
		_note_outcome(sim, one, false)


## Gives a ship its citation.
func cite(sim: Simulation, one: ShipRecommendation) -> void:
	if not ships.has(one):
		return
	ships.erase(one)
	var ship := sim.ships[one.ship]
	var citation := Citation.new()
	citation.day = sim.now
	citation.text = one.text
	citation.standing = CITATION_STANDING * citation_worth(sim.now)
	ship.citations.append(citation)
	_cited.append(sim.now)
	var officer: Officer = sim.roster.officers[one.officer] if one.officer >= 0 else null
	if officer and officer.status != Officer.Status.GONE:
		officer.feel(citation_feeling(officer, officer.traits.size()))
	sim.add_log(sim.now, "%s receives a unit citation." % ship.name, "cmd")


func decline_ship(sim: Simulation, one: ShipRecommendation) -> void:
	if ships.has(one):
		ships.erase(one)
		sim.add_log(sim.now, "You turn down a unit citation for %s." % sim.ships[one.ship].name, "cmd")


## What a ship's citation means to the officer who was in command, going by this many of their traits.
static func citation_feeling(officer: Officer, traits: int) -> float:
	var seen := officer.traits.slice(0, traits)
	if seen.has(Officer.Trait.AMBITIOUS) or seen.has(Officer.Trait.GLORY_SEEKER):
		return 0.0
	return CITATION_FEELING * (2.0 if seen.has(Officer.Trait.HUMANITARIAN) else 1.0)


func citation_worth(now: float) -> float:
	var lately := _cited.filter(func(day: float) -> bool: return now - day < RECENT_YEARS * Economy.YEAR).size()
	return maxf(LEAST_WORTH, 1.0 - INFLATION * lately)


# ---------- Passed over ----------

func _note_outcome(sim: Simulation, one: Recommendation, given: bool) -> void:
	if sim.roster.officers[one.officer].killed:
		return
	var outcome := _outcome_of(one)
	outcome.given = given
	_outcomes.append(outcome)
	# Turning everyone down offends nobody. Decorating one who did no more than another does.
	for refused in _outcomes:
		var officer := sim.roster.officers[refused.officer]
		var other := _favored(refused)
		if other == null or officer.status == Officer.Status.GONE:
			continue
		refused.settled = true
		officer.feel(-refused.worth * SLIGHT * _taste(officer))
		sim.add_log(sim.now, "%s feels passed over: %s did no more, and was decorated." % [officer.titled_name(),
				sim.roster.officers[other.officer].titled_name()], "hos")


## A new Admiral isn't held to what the last one turned down.
func start_afresh() -> void:
	_outcomes.clear()


static func _outcome_of(one: Recommendation) -> Outcome:
	var outcome := Outcome.new()
	outcome.officer = one.officer
	outcome.worth = FEELING[one.medal]
	outcome.day = one.day
	return outcome


# Someone decorated for no more than this officer was turned down for, within a year of it. Null if
# there is none, or if this officer got something too.
func _favored(refused: Outcome) -> Outcome:
	if refused.given or refused.settled:
		return null
	var found: Outcome
	for other in _outcomes:
		if not other.given or absf(other.day - refused.day) >= Economy.YEAR:
			continue
		if other.officer == refused.officer:
			return null
		if other.worth <= refused.worth:
			found = other
	return found


## Who has been decorated already for no more than this officer did, so that turning this one down
## would be resented. Null if nobody.
func favored_over(sim: Simulation, one: Recommendation) -> Officer:
	var officer := sim.roster.officers[one.officer]
	var other := _favored(_outcome_of(one))
	return sim.roster.officers[other.officer] if other and not officer.killed else null


## Those turned down before who would resent seeing this one decorated.
func would_resent(sim: Simulation, one: Recommendation) -> Array[Officer]:
	var found: Array[Officer] = []
	if sim.roster.officers[one.officer].killed:
		return found
	var outcome := _outcome_of(one)
	outcome.given = true
	_outcomes.append(outcome)
	for refused in _outcomes:
		var officer := sim.roster.officers[refused.officer]
		if _favored(refused) and officer.status != Officer.Status.GONE and not found.has(officer):
			found.append(officer)
	_outcomes.erase(outcome)
	return found


## How much of its full worth a medal has if given now, from 0.25 to 1.
func worth(medal: Medal, now: float) -> float:
	return maxf(LEAST_WORTH, 1.0 - INFLATION * given_lately(medal, now))


func given_lately(medal: Medal, now: float) -> int:
	return _given.filter(func(g: Vector2) -> bool: return int(g.x) == medal and now - g.y < RECENT_YEARS * Economy.YEAR).size()


static func _taste(officer: Officer) -> float:
	var taste := 1.0
	if officer.traits.has(Officer.Trait.AMBITIOUS):
		taste *= AMBITIOUS
	if officer.traits.has(Officer.Trait.GLORY_SEEKER):
		taste *= GLORY
	if officer.traits.has(Officer.Trait.HUMANITARIAN):
		taste *= HUMANITARIAN
	return taste


# ---------- What they add up to ----------

static func reputation_name(officer: Officer) -> String:
	var score := officer.reputation()
	var level := 0
	for i in REPUTATION_SCORES.size():
		if score >= REPUTATION_SCORES[i]:
			level = i
	# One commendation is something, even when they are common.
	return REPUTATIONS[maxi(level, 1) if not officer.awards.is_empty() else level]


## For example "Guardian's Cross, Fleet Combat Medal ×2", the greatest first.
static func list_text(officer: Officer) -> String:
	var parts: Array[String] = []
	for medal: Medal in [Medal.VALOR, Medal.COMMAND, Medal.GUARDIAN, Medal.COMBAT, Medal.RECONNAISSANCE, Medal.COMMENDATION]:
		var held := officer.awards.filter(func(a: Award) -> bool: return a.medal == medal).size()
		if held:
			parts.append(NAMES[medal] + (" ×%d" % held if held > 1 else ""))
	return ", ".join(parts)


## What a ship is known for, from its citations and streamers: from 0 to 4, by SHIP_REPUTATIONS.
static func ship_reputation(sim: Simulation, ship: Ship) -> int:
	var score := 0.0
	for citation in ship.citations:
		score += citation.standing
	for streamer in Streamers.of_ship(sim, ship):
		score += maxf(1.0, streamer.grade)
	var level := 0
	for i in SHIP_SCORES.size():
		if score >= SHIP_SCORES[i]:
			level = i
	return level


## What being given this ship would mean to an officer, who feels it only the first time.
static func pride_in(sim: Simulation, officer: Officer, ship: Ship) -> float:
	if sim.records == null or officer.postings(sim.now).any(func(p: Officer.Posting) -> bool: return p.ship == ship.id):
		return 0.0
	return PROUD_TO_SERVE[ship_reputation(sim, ship)]
