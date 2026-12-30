class_name Officer
extends RefCounted
## A ship commander, or a candidate for the post.

enum Skill { TACTICS, LOGISTICS, DIPLOMACY, EXPLORATION, LEADERSHIP }
enum Trait { BOLD, CAUTIOUS, HUMANITARIAN, GLORY_SEEKER, BY_THE_BOOK, MAVERICK, AMBITIOUS, POLITICAL }
enum Rank { LT_COMMANDER, COMMANDER, CAPTAIN, COMMODORE }
enum Status { IDLE, COMMAND, TRAINING, GONE }
enum Fit { POOR, FAIR, GOOD, EXCELLENT }

const SKILL_NAMES: Array[String] = ["Tactics", "Logistics", "Diplomacy", "Exploration", "Leadership"]
const TRAIT_NAMES: Array[String] = [
	"Bold", "Cautious", "Humanitarian", "Glory-seeker", "By-the-book", "Maverick", "Ambitious", "Political",
]
const RANK_NAMES: Array[String] = ["Lt. Commander", "Commander", "Captain", "Commodore"]
const RANK_SHORT: Array[String] = ["Lt. Cdr", "Cdr", "Capt.", "Cdre"]
const FIT_NAMES: Array[String] = ["Poor", "Fair", "Good", "Excellent"]
## The lowest score for each fit rating.
const FIT_SCORES: Array[float] = [0.0, 35.0, 50.0, 65.0]

const MAX_SKILL := 5
const NEUTRAL := 50.0
const RETIREMENT_AGE := 60
## Days in command it takes to learn the next point of a skill, from 1, 2, 3 and 4.
const LEARNING_DAYS: Array[int] = [182, 365, 548, 548]
## At each rank.
const MAX_COURSES := 2

## The skill each kind of ship calls for most, and the one that also helps.
const ROLE_SKILLS := {
	"survey": [Skill.EXPLORATION, Skill.LEADERSHIP],
	"frigate": [Skill.TACTICS, Skill.LOGISTICS],
	"colony": [Skill.LEADERSHIP, Skill.LOGISTICS],
}
## What a trait adds to the fit score on each kind of ship.
const TRAIT_FIT := {
	Trait.BOLD: {"survey": 0.0, "frigate": 8.0, "colony": -4.0},
	Trait.CAUTIOUS: {"survey": 8.0, "frigate": -8.0, "colony": 4.0},
	Trait.HUMANITARIAN: {"survey": 0.0, "frigate": -4.0, "colony": 10.0},
	Trait.GLORY_SEEKER: {"survey": 0.0, "frigate": 8.0, "colony": -8.0},
	Trait.BY_THE_BOOK: {"survey": 3.0, "frigate": 3.0, "colony": 3.0},
	Trait.MAVERICK: {"survey": 8.0, "frigate": 0.0, "colony": -6.0},
	Trait.AMBITIOUS: {"survey": 4.0, "frigate": 4.0, "colony": 4.0},
	Trait.POLITICAL: {"survey": -6.0, "frigate": -4.0, "colony": 2.0},
}

var id := -1
var name: String
## From 1 to 5, in the order of Skill.
var skills: Array[int] = [1, 1, 1, 1, 1]
var traits: Array[Trait] = []
## How many of the traits the player can see. The rest come out in service.
var traits_known := 1
var rank := Rank.LT_COMMANDER
var age := 35
var years_in_command := 0
## The day they joined the fleet, or 0 for those who were there at the start.
var joined := 0.0
## Battles survived.
var battles := 0
var killed := false
## From 0 (Hostile) to 100 (Devoted).
var relationship := NEUTRAL

var status := Status.IDLE
## The ship this officer commands, or -1.
var ship := -1
var took_command := 0.0
## When they last came ashore.
var idle_since := 0.0
## Whether the player has been warned that waiting is wearing on them.
var restless := false
## Courses started since they reached their rank.
var courses := 0
## Those of them they left before the end.
var unfinished := 0
## The day they reached their rank.
var promoted := 0.0
var studying := Skill.TACTICS
## The skill they are picking up in command, and the days they have put into it.
var learning := Skill.TACTICS
var learned := 0.0
var back_from_course := 0
## Commands and courses behind them, oldest first. Games saved before this was kept have none.
var record: Array[Posting] = []
## Medals, oldest first.
var awards: Array[Awards.Award] = []
## Decorated and ambitious, they expect a promotion by this day. -1 if not.
var expects_promotion := -1.0


## A finished command or course.
class Posting:
	var status := Status.COMMAND
	## The ship commanded, or -1 for a course.
	var ship := -1
	## The skill studied on a course.
	var studied := Skill.TACTICS
	var from := 0.0
	var to := 0.0


## The commands and courses behind them, and the one they are in now, which for a command
## runs up to the day given and for a course to the day it ends.
func postings(now: float) -> Array[Posting]:
	var all := record.duplicate()
	if status == Status.COMMAND:
		all.append(_posting(took_command, maxf(now, took_command)))
	elif status == Status.TRAINING:
		all.append(_posting(back_from_course - Roster.COURSE_DAYS, back_from_course))
	return all


## Puts the command or course they are in now on their record, as it ends.
func close_posting(day: float) -> void:
	if status == Status.COMMAND and day > took_command:
		record.append(_posting(took_command, day))
	elif status == Status.TRAINING:
		record.append(_posting(back_from_course - Roster.COURSE_DAYS, minf(day, back_from_course)))


func _posting(from: float, to: float) -> Posting:
	var posting := Posting.new()
	posting.status = status
	posting.ship = ship
	posting.studied = studying
	posting.from = from
	posting.to = to
	return posting


func titled_name() -> String:
	return "%s %s" % [RANK_NAMES[rank], name]


## What their medals add up to in the eyes of others.
func reputation() -> float:
	return awards.reduce(func(sum: float, a: Awards.Award) -> float: return sum + a.standing, 0.0)


func band() -> int:
	return clampi(floori(relationship / 20.0), 0, 4)


func feel(change: float) -> void:
	relationship = clampf(relationship + change, 0.0, 100.0)


## How well the officer suits a kind of ship. With as_known, only by the traits the
## player can see.
func fit(role: String, as_known: bool) -> Fit:
	var pair: Array = ROLE_SKILLS[role]
	var score: float = (skills[pair[0]] * 0.7 + skills[pair[1]] * 0.3) * 16.0
	for i in mini(traits_known, traits.size()) if as_known else traits.size():
		score += TRAIT_FIT[traits[i]][role]
	score += (relationship - NEUTRAL) * 0.2 + rank * 3.0
	for level in range(Fit.EXCELLENT, Fit.POOR, -1):
		if score >= FIT_SCORES[level]:
			return level as Fit
	return Fit.POOR


## Days ashore before the wait starts to sour them.
func patience() -> float:
	var days := float(Economy.YEAR)
	if traits.has(Trait.AMBITIOUS) or traits.has(Trait.GLORY_SEEKER):
		days *= 0.6
	if traits.has(Trait.BY_THE_BOOK):
		days *= 1.5
	# With a course behind them, they expect a ship.
	var schooled := courses > 0 or record.any(func(p: Posting) -> bool: return p.status == Status.TRAINING)
	return days * 0.6 if schooled else days


func can_train() -> bool:
	return status == Status.IDLE and courses < MAX_COURSES


## Days in command since they reached their rank.
func command_days(now: float) -> float:
	var days := 0.0
	for posting in postings(now):
		if posting.status == Status.COMMAND:
			days += maxf(0.0, posting.to - maxf(posting.from, promoted))
	return days


## Courses finished since they reached their rank.
func courses_done() -> int:
	return courses - unfinished - (1 if status == Status.TRAINING and courses > 0 else 0)


## Whether the course they are on has started: it does on the day after they are sent.
func has_begun_course(now: float) -> bool:
	return status == Status.TRAINING and now > back_from_course - Roster.COURSE_DAYS


## The skill that commanding this kind of ship teaches them next: its main one, then its second.
## -1 when they are at their best in both.
func next_skill(role: String) -> int:
	for skill: Skill in ROLE_SKILLS[role]:
		if skills[skill] < MAX_SKILL:
			return skill
	return -1


## Days in command of this kind of ship until they learn that skill's next point.
func learning_left(role: String) -> int:
	var skill := next_skill(role)
	if skill < 0:
		return 0
	return maxi(1, ceili(LEARNING_DAYS[skills[skill] - 1] - (learned if skill == learning else 0.0)))


## The day the tour they are on ends.
func tour_end() -> float:
	return took_command + Roster.TOUR_YEARS * Economy.YEAR


## Long enough on this ship to leave it with nobody thinking the worse of anyone.
func has_served_tour(now: float) -> bool:
	return status == Status.COMMAND and now - took_command >= Roster.SHORT_TOUR_YEARS * Economy.YEAR


## Too long on this ship. A Commodore has no higher rank to worry about.
func is_overdue(now: float) -> bool:
	return status == Status.COMMAND and rank < Rank.COMMODORE and now > tour_end()


## In the last months of a tour, or past the end of it.
func is_due_to_rotate(now: float) -> bool:
	return status == Status.COMMAND and rank < Rank.COMMODORE and now >= tour_end() - Roster.TOUR_NOTICE


## A stretch of days in words.
static func span(days: float) -> String:
	if days < Economy.YEAR:
		return "%d day%s" % [floori(days), "" if floori(days) == 1 else "s"]
	return "%.1f years" % (floorf(days / Economy.YEAR * 10.0) / 10.0)
