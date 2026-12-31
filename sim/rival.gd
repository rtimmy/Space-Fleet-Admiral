class_name Rival
extends RefCounted
## A rival splinter state at the sector's edge. It has one intention and two cultural values,
## and stands somewhere on a ladder of escalation toward the Admiral's state. Its intention and
## values are hidden: headquarters sees only what its ships do.

enum Intention { EXPANSIONIST, OPPORTUNIST, DEFENSIVE, HOSTILE }
const INTENTION_NAMES: Array[String] = ["expansionist", "opportunist", "defensive", "hostile"]

## Shalom Schwartz's ten basic values, in the order of his circle: neighbors agree and
## opposites pull apart.
enum Value { SELF_DIRECTION, STIMULATION, HEDONISM, ACHIEVEMENT, POWER, SECURITY, CONFORMITY, TRADITION,
		BENEVOLENCE, UNIVERSALISM }
const VALUE_NAMES: Array[String] = ["self-direction", "stimulation", "hedonism", "achievement", "power",
		"security", "conformity", "tradition", "benevolence", "universalism"]

enum Step { QUIET, PROBES, CLAIMS, SHADOWING, HARASSMENT, CLASHES, ULTIMATUM }
const STEP_NAMES: Array[String] = ["quiet", "probes", "claims", "shadowing", "harassment", "border clashes",
		"ultimatum"]
## The highest step this version of the game acts out.
const TOP_STEP := Step.ULTIMATUM
## How far each intention usually climbs.
const USUAL_TOP: Array[int] = [Step.ULTIMATUM, Step.CLASHES, Step.SHADOWING, Step.ULTIMATUM]

## Values this far apart on the circle, or farther, make a divided state.
const DIVIDED_STEPS := 4
## Each value raises or lowers some of a rival's traits by about a quarter.
const LOW := 0.75
const HIGH := 1.25
const EFFECTS := {
	Value.SELF_DIRECTION: {"readability": LOW, "drift": HIGH},
	Value.STIMULATION: {"aggression": HIGH, "nerve": HIGH, "drift": HIGH},
	Value.HEDONISM: {"arms": LOW, "loss_tolerance": LOW},
	Value.ACHIEVEMENT: {"arms": HIGH},
	Value.POWER: {"aggression": HIGH, "arms": HIGH},
	Value.SECURITY: {"aggression": LOW, "home_guard": HIGH},
	Value.CONFORMITY: {"readability": HIGH, "drift": LOW},
	Value.TRADITION: {"grudge": HIGH, "drift": LOW},
	Value.BENEVOLENCE: {"aggression": LOW, "loss_tolerance": LOW, "grudge": HIGH},
	Value.UNIVERSALISM: {"aggression": LOW, "arms": LOW},
}
const TRAITS: Array[String] = ["aggression", "nerve", "loss_tolerance", "arms", "readability", "grudge", "drift",
		"home_guard"]

# Trust: how far it believes the fleet and the council will act in good faith, 0 to 100. Its
# values set where it starts and how fast it builds; it collapses as fast as anything.
const TRUST_START := 40.0
const TRUST_RANGE: Array[float] = [25.0, 60.0]
const TRUSTING_VALUES: Array[int] = [Value.BENEVOLENCE, Value.UNIVERSALISM, Value.CONFORMITY]
const TRUSTING_START := 10.0
const POWER_START := -15.0
const TRUSTING_RATE := 1.3
const POWER_RATE := 0.7
## Gains in a year are capped; losses are not.
const TRUST_GAIN_CAP := 15.0
const TRUST_LOW := 30.0
const TRUST_DEEP := 60.0
const TRUST_HIGH := 70.0
const TRUST_WORDS: Array[String] = ["suspicious", "wary", "open", "trusting"]
const TRUST_TREATY := 10.0
const TRUST_HELD := 8.0
const TRUST_COMPLIED := 3.0
const TRUST_VIOLATION := -15.0
const TRUST_FIRED := -20.0
const TRUST_FALSE_PROTEST := -10.0
const TRUST_SUSPENDED := -15.0
const TRUST_SUSPENDED_FALSE := -30.0
const TRUST_INCURSION := -10.0

## Ships it sends into the Admiral's space.
enum Kind { SCOUT, WARSHIPS }
## What its warships are sent to do.
enum Mission { SHADOW, HARASS, CLASH, BLOCKADE, COUNTERATTACK }
const MISSION_NAMES: Array[String] = ["shadowing", "harassing shipping", "looking for a fight", "blockading a colony",
		"taking a colony back"]

## The council's standing rules for the fleet toward this rival. A vote for war sets them to Engage, and
## open war to War.
enum Rules { HOLD_FIRE, DEFEND, ENGAGE, WAR }
const RULES_NAMES: Array[String] = ["Hold fire", "Defend", "Engage", "War"]
const RULES_TIPS: Array[String] = [
	"Fire only when fired upon.",
	"Fire on its warships when they threaten our ships or colonies.",
	"Attack its warships on sight, outside its own systems.",
	"Attack its warships on sight, and its home when ordered to.",
]


## A scout or a few warships away from home. Headquarters sees them only where its own
## ships or outposts are.
class Detachment:
	var rival: Rival
	var kind := Kind.SCOUT
	var count := 1
	var mission := Mission.SHADOW
	## Each warship's hull, as it is now.
	var hulls: Array[float] = []
	var track := Track.new()
	## The fleet knows whose ships these are, on this trip.
	var identified := false
	## Headquarters has heard whose ships they are.
	var known_identified := false
	## The last day it fought.
	var fought := -1000
	## Cargo transports it has stopped or been faced down over, by ship id: the day.
	var stopped := {}
	## The claim where frigates showed the flag, when it harasses shipping in answer; else -1.
	var answering := -1
	## It raided the outpost it was sent to, on this trip.
	var raided := false
	## Where it is sent, and the day it is due home again.
	var target := -1
	var home_by := 0.0
	## Latest sighting headquarters knows about.
	var known_star := -1
	var known_day := 0
	var known_heard := 0.0
	## How many ships were seen then.
	var known_count := 0
	## Latest sighting by anyone, to avoid repeat reports.
	var seen_star := -1
	var seen_day := -1000
	## The trip it was last seen on, by the day it was due home.
	var seen_trip := -1.0
	## The day the council will ask about these ships, seen at Sol and not yet accounted for, or -1.
	var asked_by := -1

	func is_known() -> bool:
		return known_star >= 0

	func is_home(t: float) -> bool:
		var state := track.state_at(t)
		return not state.is_jumping() and state.star == rival.home and t >= home_by

	## What headquarters calls it, going by its latest sighting.
	func label() -> String:
		var seen := known_count if known_count > 0 else count
		if not known_identified:
			return "%d unidentified ship%s" % [seen, "" if seen == 1 else "s"]
		if kind == Kind.SCOUT:
			return "%s scout" % rival.tag
		return "%d %s warship%s" % [seen, rival.tag, "" if seen == 1 else "s"]

	## What it is, as its own captains or the fleet would say it.
	func what() -> String:
		if kind == Kind.SCOUT:
			return "a scout ship of %s" % rival.name
		return "%d warship%s of %s" % [count, "" if count == 1 else "s", rival.name]


var id: int
## "the Vel Compact"
var name: String
## A short tag for the map, "VEL".
var tag: String
var home: int
## Systems it holds, home first.
var systems: Array[int] = []
## Empty systems it has claimed.
var claims: Array[int] = []
var intention := Intention.EXPANSIONIST
var values: Array[int] = []
## For a divided state, which of its values leads this year.
var leading := 0
var warships := 0
## How many of them guard colonies it took by force: see Retaking.
var garrisoned := 0
var skill := 2
var step := Step.QUIET
## For a hostile rival, the Admiral's system it wants, or -1.
var target_star := -1
## Jumps from its nearest system to every star.
var reach: PackedInt64Array
var scout: Detachment
var shadow: Detachment
## Quarters in a row it was deterred.
var deterred := 0
## The council's rules of engagement toward it, and when they were set.
var rules := Rules.DEFEND
var rules_day := 0
## Provocation left over from being fired on. It fades each quarter, slowly for a rival
## that holds grudges.
var stirred := 0.0
## Frigate-days in its claims since it last weighed its course, and where they were last seen.
var flag_days := 0.0
var flag_since := 0.0
var flag_star := -1
var flag_day := -1000.0
var trust := TRUST_START
## Its read of the Admiral's resolve, from 0 to 100: see Credibility.
var credibility := Credibility.START
## Whether it will test the Admiral's red lines this quarter.
var tests_lines := false
## The last day the council heard of this rival striking the state: stopping a cargo transport,
## firing on the fleet, raiding a colony or making demands. -1 if never.
var struck_heard := -1.0
var _trust_year := -1
var _trust_gained := 0.0
## Warships it has lost, this year and in all.
var year_losses := 0
var losses := 0
## The last day its warships stopped a cargo transport, fired first on the fleet, or were fired on
## against the council's rules. Headquarters' knowledge, for the council's votes.
var harassed_heard := -1000.0
var clashed_heard := -1000.0
## The last day headquarters heard its warships raided one of the Admiral's colonies.
var raided_heard := -1000.0
## The last day headquarters heard it had cut a colony off.
var blockaded_heard := -1000.0
## The council has declared war on it, and when; and when the last war ended.
var at_war := false
var war_day := -1000.0
## How many times the council has voted for war with it.
var wars := 0
## Its losses when the war began, to measure what the war has cost it.
var war_losses_from := 0
var war_ended := -1000.0
## The war has become an open one, and when; the last day its home was attacked, and the days this
## year that a fleet has kept its yards idle: see OpenWar.
var open_war := false
var open_day := -1000.0
var home_attacked := -1000.0
var closed_days := 0
## It has offered peace, and holds its fire until the council answers.
var offering := false
## Beaten, it pays Sol until this day, or keeps few warships until this one.
var pays_until := -1.0
var limit_until := -1.0
## The last day headquarters heard its warships killed an envoy.
var envoy_killed_heard := -1000.0
var breach_heard := -1000.0
## The day the Admiral refused its last ultimatum, or let it lapse.
var refused_day := -1000.0
## The colony it was refused and means to take, or -1: see Blockades.
var blockade_star := -1
## The day it last issued an ultimatum.
var ultimatum_day := -1000.0
## After the Admiral gave in to a demand to pull back: frigates must stay out of systems
## within two jumps of its space from the first day to the second.
var pullback_from := -1.0
var pullback_until := -1.0
## After the Admiral gave in, it is content for a while and climbs no higher than claims.
var content_until := -1.0
## Systems where the Admiral gave in and dismantled a forward shipyard. None may be built there
## again while the rival is content.
var no_shipyards: Array[int] = []
## Progress toward its next warship.
var building := 0.0
## The day it broke away from Sol, or -INF for a state older than the game.
var founded := -INF
## [day, step] whenever its step changed, and [day, -1 - intention] whenever its intention did.
var history: Array = []


func full_name() -> String:
	return name


## Warships it can send out: those not guarding a colony it took.
func free_warships() -> int:
	return maxi(0, warships - garrisoned)


## Its values pull against each other, so one or the other leads from year to year.
func is_divided() -> bool:
	return Rival.divided(values[0], values[1])


static func divided(a: int, b: int) -> bool:
	var apart := absi(a - b)
	return mini(apart, Value.size() - apart) >= DIVIDED_STEPS


## The values that shape it this year.
## Where its Trust starts, from its values.
func start_trust() -> void:
	trust = TRUST_START
	for value in values:
		if TRUSTING_VALUES.has(value):
			trust += TRUSTING_START
		elif value == Value.POWER:
			trust += POWER_START
	trust = clampf(trust, TRUST_RANGE[0], TRUST_RANGE[1])


## How fast its Trust builds.
func trust_rate() -> float:
	var rate := 1.0
	for value in values:
		if TRUSTING_VALUES.has(value):
			rate *= TRUSTING_RATE
		elif value == Value.POWER:
			rate *= POWER_RATE
	return rate


## Trust builds slowly, capped each year, and falls without limit.
func change_trust(amount: float, day: float) -> void:
	if amount > 0.0:
		var year := floori(day / 365.0)
		if year != _trust_year:
			_trust_year = year
			_trust_gained = 0.0
		amount = minf(amount * trust_rate(), TRUST_GAIN_CAP - _trust_gained)
		if amount <= 0.0:
			return
		_trust_gained += amount
	trust = clampf(trust + amount, 0.0, 100.0)


## What it risks on the fleet's good faith: 0.5 at no Trust, 1.5 at full.
func trust_factor() -> float:
	return 0.5 + trust / 100.0


## Suspicious, it climbs the ladder faster; trusting, more slowly.
func climb_factor() -> float:
	return 1.5 if trust < TRUST_LOW else 0.5 if trust > TRUST_HIGH else 1.0


## Its Trust in one word: suspicious, wary, open or trusting.
static func trust_band(value: float) -> int:
	return 0 if value < TRUST_LOW else 1 if value < 50.0 else 2 if value < TRUST_HIGH else 3


func active_values() -> Array[int]:
	if is_divided():
		return [values[leading]]
	var result: Array[int] = []
	result.assign(values)
	return result


## One of its traits, where 1 is ordinary.
func trait_of(trait_name: String) -> float:
	var result := 1.0
	for value in active_values():
		result *= EFFECTS[value].get(trait_name, 1.0)
	return result


func values_text() -> String:
	return "%s and %s%s" % [VALUE_NAMES[values[0]], VALUE_NAMES[values[1]], " (divided)" if is_divided() else ""]


## The highest step it will reach, as far as this version of the game goes.
func top_step() -> int:
	return mini(USUAL_TOP[intention], TOP_STEP)


## The Admiral has promised to keep frigates out of systems near it.
func pulled_back(t: float) -> bool:
	return t >= pullback_from and t < pullback_until


func set_step(new_step: int, day: int) -> void:
	if new_step != step:
		step = new_step as Step
		history.append([day, step])


func set_intention(new_intention: int, day: int) -> void:
	if new_intention != intention:
		intention = new_intention as Intention
		history.append([day, -1 - intention])
		deterred = 0
		if step > top_step():
			set_step(top_step(), day)


## The highest step it has reached.
func highest_step() -> int:
	var best := 0
	for entry: Array in history:
		if entry[1] >= 0:
			best = maxi(best, entry[1])
	return best
