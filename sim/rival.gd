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

## Ships it sends into the Admiral's space.
enum Kind { SCOUT, WARSHIPS }
## What its warships are sent to do.
enum Mission { SHADOW, HARASS, CLASH }
const MISSION_NAMES: Array[String] = ["shadowing", "harassing shipping", "looking for a fight"]

## The council's standing rules for the fleet toward this rival. A vote for war sets them to Engage.
enum Rules { HOLD_FIRE, DEFEND, ENGAGE }
const RULES_NAMES: Array[String] = ["Hold fire", "Defend", "Engage"]
const RULES_TIPS: Array[String] = [
	"Fire only when fired upon.",
	"Fire on its warships when they threaten our ships or colonies.",
	"Attack its warships on sight, outside its own systems.",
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
	## Freighters it has stopped or been faced down over, by ship id: the day.
	var stopped := {}
	## It raided the outpost it was sent to, on this trip.
	var raided := false
	## Where it is sent, and the day it is due home again.
	var target := -1
	var home_by := 0.0
	## Latest sighting headquarters knows about.
	var known_star := -1
	var known_day := 0
	var known_heard := 0.0
	## Latest sighting by anyone, to avoid repeat reports.
	var seen_star := -1
	var seen_day := -1000
	## The trip it was last seen on, by the day it was due home.
	var seen_trip := -1.0

	func is_known() -> bool:
		return known_star >= 0

	func is_home(t: float) -> bool:
		var state := track.state_at(t)
		return not state.is_jumping() and state.star == rival.home and t >= home_by

	func label() -> String:
		if not known_identified:
			return "%d unidentified ship%s" % [count, "" if count == 1 else "s"]
		if kind == Kind.SCOUT:
			return "%s scout" % rival.tag
		return "%d %s warship%s" % [count, rival.tag, "" if count == 1 else "s"]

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
## Warships it has lost, this year and in all.
var year_losses := 0
var losses := 0
## The last day its warships stopped a freighter, fired first on the fleet, or were fired on
## against the council's rules. Headquarters' knowledge, for the council's votes.
var harassed_heard := -1000.0
var clashed_heard := -1000.0
## The last day headquarters heard its warships raided one of the Admiral's colonies.
var raided_heard := -1000.0
## The council has declared war on it, and when; and when the last war ended.
var at_war := false
var war_day := -1000.0
var war_ended := -1000.0
## The last day headquarters heard its warships killed an envoy.
var envoy_killed_heard := -1000.0
var breach_heard := -1000.0
## The day the Admiral refused its last ultimatum, or let it lapse.
var refused_day := -1000.0
## The day it last issued an ultimatum.
var ultimatum_day := -1000.0
## After the Admiral gave in to a demand to pull back: frigates must stay out of systems
## within two jumps of its space from the first day to the second.
var pullback_from := -1.0
var pullback_until := -1.0
## After the Admiral gave in, it is content for a while and climbs no higher than claims.
var content_until := -1.0
## Progress toward its next warship.
var building := 0.0
## [day, step] whenever its step changed, and [day, -1 - intention] whenever its intention did.
var history: Array = []


func full_name() -> String:
	return name


## Its values pull against each other, so one or the other leads from year to year.
func is_divided() -> bool:
	return Rival.divided(values[0], values[1])


static func divided(a: int, b: int) -> bool:
	var apart := absi(a - b)
	return mini(apart, Value.size() - apart) >= DIVIDED_STEPS


## The values that shape it this year.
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
