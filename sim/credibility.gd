class_name Credibility
extends RefCounted
## Each rival's read of the Admiral's resolve: when pushed, does the Admiral answer? Separate
## from Trust, which is about keeping agreements. It moves with what rivals see the fleet do,
## word of it travels to the other rivals, and it makes a rival bolder or more careful. The
## Admiral can also draw red lines around colonies, and must then hold them.

const START := 50.0
## How far the Admiral's regime moves where every rival starts, from Martial Hegemony to
## Concord: a warlike state is believed to answer, a peaceable one is doubted.
const REGIME_START: Array[float] = [10.0, 5.0, 0.0, -5.0, -10.0]
## Each year it drifts this share of the way back to where it started, as memories fade.
const DRIFT := 0.1
## Every other rival takes this share of each change.
const SPREAD := 0.5

const FACED_DOWN := 5.0
const CLASH_WON := 5.0
const CLASH_LOST := 2.0
const REFUSED := 8.0
const GAVE_IN := -15.0
const FLAG_PER_DAYS := 30.0
const FLAG_MOST := 3.0
const STOP_UNANSWERED := -3.0
const STOPS_MOST := -9.0
const ATTACK_UNANSWERED := -5.0
const ARMISTICE_AHEAD := -5.0
## An incident is answered if frigates reach its system, or show the flag in the rival's
## claims, within this many days of headquarters hearing of it.
const ANSWER_DAYS := 90.0

## Below this, an ultimatum asks for a colony rather than for frigates to keep away.
const BOLD_DEMANDS := 30.0

const MOST_LINES := 2
## At or above this credibility a rival respects a red line, testing it only now and then;
## below it, it tests one more often. The chance it tests lines in a quarter, either way.
const LINE_RESPECTED := 50.0
const LINE_TEST := 0.25
const LINE_TEST_BELIEVING := 0.1
const LINE_HELD := 10.0
const LINE_FAILED := -25.0
const LINE_WITHDRAWN := -5.0
const LINE_HAWKS := 3.0
const LINE_FAILED_HAWKS := -5.0
const LINE_FAILED_CONFIDENCE := 3.0
const LINE_DOVES := -2.0
## Review points for the Hawks for each point the rivals' average read rose or fell in a year.
const REVIEW_RATE := 0.3
const REVIEW_MOST := 6.0

## How a rival reads the Admiral's resolve, in words, below 30, 50, 70 and above.
const WORDS: Array[String] = ["doubts we will answer", "unsure we will answer", "expects an answer", "fears our answer"]

enum Kind { STOP, CLASH, RAID }
const KIND_NAMES: Array[String] = ["stopped a cargo transport", "fired on the fleet", "attacked a colony"]


## Something a rival did that the fleet should answer.
class Grievance:
	extends RefCounted
	var rival: Rival
	var kind: Kind
	var star: int
	var heard: float
	var answered := false
	var settled := false


## "An attack on this system will be answered."
class RedLine:
	extends RefCounted
	var star: int
	var declared: float
	## When each rival hears of it, by id.
	var heard_by := {}
	## The rivals that have heard of it, by id.
	var known := {}


## A rival struck a red line: the Admiral must answer it.
class Crossing:
	extends RefCounted
	var line: RedLine
	var rival: Rival
	var star: int
	var heard: float
	var deadline: float
	var held := false
	var failed := false

	func is_open() -> bool:
		return not held and not failed


var grievances: Array[Grievance] = []
var red_lines: Array[RedLine] = []
var crossings: Array[Crossing] = []
## Every change, for the record: [day, rival id, amount, why]. Spread shares are not listed.
var changes: Array = []
## Each rival's credibility when the year began, by id.
var _year_start := {}
## Stopped cargo transports already counted against each rival this quarter, by id, in points.
var _stops_counted := {}
## Days the Admiral asked the council for war on each rival, by id.
var _war_asked := {}
## Days the fleet last fought each rival's warships, by id.
var _fought := {}
var _rng: SimRng


## Where every rival's read starts, and drifts back to: 50, moved by the regime.
var baseline := START


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 67 + 29)
	set_baseline(sim)
	for rival in sim.rivals.list:
		rival.credibility = baseline
		_year_start[rival.id] = baseline


## A new state takes its first read of the Admiral.
func meet(rival: Rival) -> void:
	rival.credibility = baseline
	_year_start[rival.id] = baseline


## Where reads start and drift back to follows the regime, and moves when the regime changes.
func set_baseline(sim: Simulation) -> void:
	baseline = START + REGIME_START[sim.government.regime()]


## Moves one rival's read of the Admiral, and half as far for every other rival.
func change(sim: Simulation, rival: Rival, amount: float, day: float, why: String) -> void:
	if amount == 0.0:
		return
	if amount > 0.0:
		amount *= RegimeRules.CREDIBILITY_GAINS[sim.government.regime()]
	for other in sim.rivals.list:
		var share := amount if other == rival else amount * SPREAD
		other.credibility = clampf(other.credibility + share, 0.0, 100.0)
	changes.append([day, rival.id, amount, why])


static func band(value: float) -> int:
	return 0 if value < 30.0 else 1 if value < 50.0 else 2 if value < 70.0 else 3


## How much bolder its reading of the Admiral makes it to climb: ×1.5 at 0, ×1 at 50, ×0.5 at 100.
static func climb_factor(rival: Rival) -> float:
	return 1.5 - rival.credibility / 100.0


## And how readily it steps back down: ×0.5 at 0, ×1.5 at 100.
static func fall_factor(rival: Rival) -> float:
	return 0.5 + rival.credibility / 100.0


func run_day(sim: Simulation, day: int) -> void:
	var in_year := day % Economy.YEAR
	if day > 0 and in_year == 0:
		for rival in sim.rivals.list:
			rival.credibility += (baseline - rival.credibility) * DRIFT
			_year_start[rival.id] = rival.credibility
	if day > 0 and (in_year == 0 or Readiness.QUARTER_DAYS.has(in_year)):
		_stops_counted.clear()
	for line in red_lines:
		for rival in sim.rivals.list:
			if day >= line.heard_by.get(rival.id, INF):
				line.known[rival.id] = true
	_follow_up_grievances(sim, day)
	_follow_up_crossings(sim, day)


# ---------- What the fleet does ----------

## Frigates faced down a rival's harassers, or beat them.
func faced_down(sim: Simulation, rival: Rival, day: float) -> void:
	change(sim, rival, FACED_DOWN, day, "faced down its harassers")


## The fleet fought a rival's warships, whoever started it: an answer to a red line it crossed.
func fought(rival: Rival, day: float) -> void:
	_fought[rival.id] = day


## Frigates stood and fought when a rival's warships fired on them.
func clashed(sim: Simulation, rival: Rival, won: bool, day: float) -> void:
	change(sim, rival, CLASH_WON if won else CLASH_LOST, day, "stood and fought in a clash")


## Frigates showed the flag in a rival's claims for so many frigate-days this quarter.
func flag_shown(sim: Simulation, rival: Rival, frigate_days: float, day: float) -> void:
	var gain := minf(FLAG_MOST, floorf(frigate_days / FLAG_PER_DAYS))
	if gain > 0.0:
		change(sim, rival, gain, day, "showed the flag in its claims")


func refused_ultimatum(sim: Simulation, rival: Rival, day: float) -> void:
	change(sim, rival, REFUSED, day, "refused its ultimatum")


func gave_in(sim: Simulation, rival: Rival, day: float, why := "gave in to its ultimatum") -> void:
	change(sim, rival, GAVE_IN, day, why)


func armistice_asked(sim: Simulation, rival: Rival, ahead: bool, day: float) -> void:
	if ahead:
		change(sim, rival, ARMISTICE_AHEAD, day, "asked for an armistice while ahead")


## Headquarters heard that a rival stopped a cargo transport, fired on the fleet or attacked a colony.
func heard_of(sim: Simulation, rival: Rival, kind: Kind, star: int, day: float) -> void:
	var grievance := Grievance.new()
	grievance.rival = rival
	grievance.kind = kind
	grievance.star = star
	grievance.heard = day
	grievances.append(grievance)
	rival.struck_heard = day
	var line := line_at(star)
	if line and open_crossing(line, rival) == null:
		_cross(sim, line, rival, star, day, "%s %s at %s" % [Rivals._capitalized(rival.name), KIND_NAMES[kind],
				sim.stars[star].full_name()])


## Headquarters heard an ultimatum: one that demands a colony behind a red line, or its shipyard,
## crosses it.
func heard_ultimatum(sim: Simulation, rival: Rival, star: int, day: float, shipyard := false) -> void:
	rival.struck_heard = day
	var line := line_at(star) if star >= 0 else null
	if line and open_crossing(line, rival) == null:
		_cross(sim, line, rival, star, day, "%s demands %s%s" % [Rivals._capitalized(rival.name),
				"the end of the shipyard at " if shipyard else "", sim.stars[star].full_name()])


## The Admiral asked the council for war on a rival.
func asked_for_war(rival: Rival, day: float) -> void:
	_war_asked[rival.id] = day


func _follow_up_grievances(sim: Simulation, day: int) -> void:
	for grievance in grievances:
		if grievance.settled:
			continue
		var rival := grievance.rival
		if rival.flag_day >= grievance.heard or not _frigates_at(sim, grievance.star, day).is_empty():
			grievance.answered = true
			grievance.settled = true
			if grievance.kind == Kind.RAID:
				sim.separatism.attack_settled(sim, grievance.star, true)
			continue
		if day < grievance.heard + ANSWER_DAYS:
			continue
		grievance.settled = true
		if grievance.kind == Kind.STOP:
			var counted: float = _stops_counted.get(rival.id, 0.0)
			var cost := maxf(STOP_UNANSWERED, STOPS_MOST - counted)
			if cost < 0.0:
				_stops_counted[rival.id] = counted + cost
				change(sim, rival, cost, day, "let a stopped cargo transport go unanswered")
		else:
			change(sim, rival, ATTACK_UNANSWERED, day, "let an attack go unanswered")
			if grievance.kind == Kind.RAID:
				sim.separatism.attack_settled(sim, grievance.star, false)
	grievances = grievances.filter(func(g: Grievance) -> bool: return not g.settled)


func _frigates_at(sim: Simulation, star: int, day: int) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up and sim.economy.system_of(s, day) == star)


# ---------- Red lines ----------

func line_at(star: int) -> RedLine:
	for line in red_lines:
		if line.star == star:
			return line
	return null


## Whether the Admiral can draw a red line around this system now.
func can_declare(sim: Simulation, star: int) -> bool:
	var colony := sim.economy.colony_at(star)
	return (star != 0 and colony != null and line_at(star) == null
			and red_lines.size() < MOST_LINES and not sim.rivals.list.is_empty())


## "An attack on this system will be answered." Broadcast: each rival hears it by courier.
func declare(sim: Simulation, star: int, day := -1.0) -> RedLine:
	day = sim.now if day < 0.0 else day
	if not can_declare(sim, star):
		return null
	var line := RedLine.new()
	line.star = star
	line.declared = day
	for rival in sim.rivals.list:
		line.heard_by[rival.id] = day + sim.courier_delay(rival.home, 0.0)
	red_lines.append(line)
	sim.government.factions_feel({Councillor.Faction.DOVES: LINE_DOVES})
	sim.add_log(day, "You declare a red line: an attack on %s will be answered. Rivals will hear of it by courier." % [
			sim.stars[star].full_name()], "cmd")
	return line


## Taking a red line back quietly costs credibility with every rival.
func withdraw(sim: Simulation, line: RedLine, day := -1.0) -> void:
	day = sim.now if day < 0.0 else day
	if not red_lines.has(line):
		return
	red_lines.erase(line)
	for crossing in crossings:
		if crossing.line == line and crossing.is_open():
			crossing.failed = true
	for rival in sim.rivals.list:
		rival.credibility = clampf(rival.credibility + LINE_WITHDRAWN, 0.0, 100.0)
	changes.append([day, -1, LINE_WITHDRAWN, "withdrew the red line at %s" % sim.stars[line.star].full_name()])
	sim.add_log(day, "You withdraw the red line at %s." % sim.stars[line.star].full_name(), "cmd")


## Whether a rival will keep its warships away from a system for fear of the answer. It may
## test the line: it rolls once a quarter, more often if it doubts the Admiral's resolve.
func deters(rival: Rival, star: int) -> bool:
	var line := line_at(star)
	if line == null or not line.known.has(rival.id):
		return false
	return not rival.tests_lines


## Once a quarter, a rival decides whether to test red lines.
func roll_tests(rival: Rival) -> void:
	var chance := LINE_TEST_BELIEVING if rival.credibility >= LINE_RESPECTED else LINE_TEST
	rival.tests_lines = _rng.next() < chance


func open_crossing(line: RedLine, rival: Rival) -> Crossing:
	for crossing in crossings:
		if crossing.line == line and crossing.rival == rival and crossing.is_open():
			return crossing
	return null


func open_crossings() -> Array[Crossing]:
	return crossings.filter(func(c: Crossing) -> bool: return c.is_open())


func _cross(sim: Simulation, line: RedLine, rival: Rival, star: int, day: float, what: String) -> void:
	var crossing := Crossing.new()
	crossing.line = line
	crossing.rival = rival
	crossing.star = star
	crossing.heard = day
	crossing.deadline = day + ANSWER_DAYS
	crossings.append(crossing)
	sim.send_report(day, ("RED LINE CROSSED: %s. You have until Day %d to answer: fight %s's warships, or ask the "
			+ "council for war.") % [what, roundi(crossing.deadline), rival.name], "hos", true)


func _follow_up_crossings(sim: Simulation, day: int) -> void:
	for crossing in crossings:
		if not crossing.is_open():
			continue
		var rival := crossing.rival
		if (_fought.get(rival.id, -INF) >= crossing.heard or _war_asked.get(rival.id, -INF) >= crossing.heard
				or rival.at_war):
			crossing.held = true
			change(sim, rival, LINE_HELD, day, "held its red line at %s" % sim.stars[crossing.star].full_name())
			sim.government.factions_feel({Councillor.Faction.HAWKS: LINE_HAWKS})
			sim.add_log(day, "You answered %s at %s: the red line holds." % [rival.name,
					sim.stars[crossing.star].full_name()], "rep")
		elif day >= crossing.deadline:
			crossing.failed = true
			change(sim, rival, LINE_FAILED, day, "let its red line at %s be crossed" % sim.stars[crossing.star].full_name())
			sim.government.factions_feel({Councillor.Faction.HAWKS: LINE_FAILED_HAWKS})
			sim.government.lose_confidence(sim, LINE_FAILED_CONFIDENCE)
			sim.send_report(day, "RED LINE: you did not answer %s at %s. Every rival will hear that your word means little." % [
					rival.name, sim.stars[crossing.star].full_name()], "hos", true)


# ---------- The review ----------

## The Hawks count how far the rivals' read of the Admiral's resolve moved this year.
func judge(sim: Simulation, review: Review) -> void:
	if sim.rivals.list.is_empty():
		return
	var moved := 0.0
	for rival in sim.rivals.list:
		moved += rival.credibility - _year_start.get(rival.id, baseline)
	moved /= sim.rivals.list.size()
	var points := clampf(moved * REVIEW_RATE, -REVIEW_MOST, REVIEW_MOST)
	if absf(points) < 1.0:
		return
	review.add_hawk_only_note("Rivals' read of your resolve %s by %d" % ["rose" if moved > 0.0 else "fell",
			roundi(absf(moved))], roundf(points))
