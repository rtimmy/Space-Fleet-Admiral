class_name Awards
extends RefCounted
## Medals for officers. The staff recommend them from the service records, once headquarters has
## heard of a deed and the player has watched the battle: in a batch at the end of each year, and at
## once for valor. The Admiral decides. A medal changes how officers feel and how they are
## regarded, never how well they do their work.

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


## Waiting for the Admiral, oldest first.
var open: Array[Recommendation] = []
# Deserved this year, and put forward at the end of it.
var _deserved: Array[Recommendation] = []
# How often each officer has done each kind of thing, by "officer/kind".
var _counts := {}
# The kind and day of every medal given.
var _given: Array[Vector2] = []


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


# The best of what each officer did this year. Those nobody decided on since last year lapse.
func _put_forward(sim: Simulation, day: int) -> void:
	open = open.filter(func(r: Recommendation) -> bool: return day - r.day < Economy.YEAR)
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
	open.erase(one)
	var officer := sim.roster.officers[one.officer]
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


func decline(sim: Simulation, one: Recommendation) -> void:
	if open.has(one):
		open.erase(one)
		sim.add_log(sim.now, "You turn down the staff's recommendation for %s." % sim.roster.officers[one.officer].titled_name(), "cmd")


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
