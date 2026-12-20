class_name Intel
extends RefCounted
## The Director of Fleet Intelligence and what headquarters knows of the rival states. Once a
## year, with the fourth-quarter readiness report, the Director drafts a threat assessment.
## The Admiral may shade each rival's threat level a step before it goes to the council, and
## the next review may find the shading out.

enum Level { LOW, MODERATE, SUBSTANTIAL, SEVERE, CRITICAL }
const LEVEL_NAMES: Array[String] = ["Low", "Moderate", "Substantial", "Severe", "Critical"]
## The highest step each level predicts for the year ahead.
const LEVEL_TOP: Array[int] = [Rival.Step.PROBES, Rival.Step.SHADOWING, Rival.Step.HARASSMENT, Rival.Step.CLASHES,
		Rival.Step.ULTIMATUM]
const LEVEL_FORECASTS: Array[String] = ["nothing beyond probes", "claims or shadowing", "harassment of shipping",
		"border clashes", "an ultimatum"]

enum Sure { LOW, MODERATE, HIGH }
const SURE_NAMES: Array[String] = ["low", "moderate", "high"]
## How often an estimate is off, by its confidence.
const WRONG_CHANCE: Array[float] = [0.35, 0.15, 0.05]

## The Director's leaning, hidden from the Admiral, who learns it by comparing reports with events.
enum Slant { EVEN, ALARMIST, COMPLACENT }
const SLANT_NAMES: Array[String] = ["even-handed", "alarmist", "complacent"]
## How often a slanted Director rates a threat a level high, or low.
const SLANT_CHANCE := 1.0 / 3.0

## Every so many days, each rival's fleet may be counted if one of our ships or outposts is in
## or next to its space, with a chance for each look and no more often than COUNT_GAP days.
const WATCH_EVERY := 10
const COUNT_GAP := 30.0
const COUNT_CHANCE := 0.5
## A count is one ship off this often, less for a readable rival.
const MISCOUNT_CHANCE := 0.3
## How far from its space a ship or outpost can count its fleet.
const WATCH_JUMPS := 1

## Shading found out at the review costs these points; Industrialists count a raised level
## twice and Hawks a lowered one.
const SHADING_POINTS := 6.0
const FOUND_OUT_CHANCE := 0.5

## Each year a value the rival holds may come to light, a step at a time: suspected, then inferred.
const VALUE_CHANCE := 0.25
const FALSE_VALUE_CHANCE := 0.15
const SUSPECTED := 1
const INFERRED := 2


## What headquarters has heard of one rival.
class Dossier:
	var rival: Rival
	## [heard, day, step, ships, detail, star]: news that the rival acted at a step of its ladder,
	## and where, or -1. For a clash, detail is "raid" for an outpost raided, "border" for firing
	## on frigates next to its own space and "fired" elsewhere; for an ultimatum, the Rivals.Demand.
	var evidence: Array = []
	## [heard, day, warships counted].
	var counts: Array = []
	## Rival.Value: SUSPECTED or INFERRED. Some suspicions are wrong.
	var values_seen := {}

	## The highest step headquarters heard of it acting at, after one day and up to another.
	func highest_heard(after: float, until: float) -> int:
		var best := -1
		for item: Array in evidence:
			if item[0] > after and item[0] <= until:
				best = maxi(best, item[2])
		return best


## The Director's view of one rival in one assessment.
class Estimate:
	var rival: Rival
	var fleet_low := 0
	var fleet_high := 0
	var fleet_sure := Sure.LOW
	## "growing", "steady", "shrinking" or "unknown".
	var trend := "unknown"
	## A Rival.Intention, or -1 when too little is known.
	var intention := -1
	var intention_sure := Sure.LOW
	var inferred: Array[int] = []
	var suspected: Array[int] = []
	## What it was seen doing this year, one line for each kind of thing.
	var activity: Array[String] = []
	var highest_seen := -1
	## The Director's level, and the level the Admiral sent.
	var director_level := Level.LOW
	var level := Level.LOW
	var gaps: Array[String] = []
	## Last year's assessment set against what happened, or "".
	var record := ""
	## Set by the review that found the shading out.
	var found_out := false
	## Its real intention when the estimate was made, for checking the Director's accuracy.
	## Never shown.
	var truth := -1

	func shaded() -> int:
		return level - director_level

	func forecast() -> String:
		var text := "Most likely %s" % LEVEL_FORECASTS[level]
		if level < Level.CRITICAL:
			text += "; possibly %s" % LEVEL_FORECASTS[level + 1]
		return text

	func fleet_text() -> String:
		var size := "%d warship%s" % [fleet_low, "" if fleet_low == 1 else "s"]
		if fleet_high > fleet_low:
			size = "%d to %d warships" % [fleet_low, fleet_high]
		var trend_text := "" if trend == "unknown" else ", %s" % trend
		return "%s%s · %s confidence" % [size, trend_text, SURE_NAMES[fleet_sure]]

	func intention_text() -> String:
		if intention < 0:
			return "Unknown"
		return "%s · %s confidence" % [Rival.INTENTION_NAMES[intention].capitalize(), SURE_NAMES[intention_sure]]

	func values_text() -> String:
		var parts: Array[String] = []
		if not inferred.is_empty():
			parts.append("inferred: " + ", ".join(inferred.map(func(v: int) -> String: return Rival.VALUE_NAMES[v])))
		if not suspected.is_empty():
			parts.append("suspected: " + ", ".join(suspected.map(func(v: int) -> String: return Rival.VALUE_NAMES[v])))
		return "; ".join(parts) if not parts.is_empty() else "None inferred yet"


class Assessment:
	var year := 0
	var day := 0
	var estimates: Array[Estimate] = []
	var recommendation := ""
	var approved := false
	## The review a year later has judged its shading.
	var judged := false

	func estimate_for(rival: Rival) -> Estimate:
		for estimate in estimates:
			if estimate.rival == rival:
				return estimate
		return null


var director := ""
var slant := Slant.EVEN
## By rival id.
var dossiers := {}
var assessments: Array[Assessment] = []
var _rng: SimRng


func _init(sim: Simulation) -> void:
	_rng = SimRng.new(sim.seed_value * 41 + 3)
	# From its own draw, so the roster's officers are the same with or without a Director.
	director = "%s %s" % [Government.FIRST_NAMES[_rng.index(Government.FIRST_NAMES.size())],
			Roster.LAST_NAMES[_rng.index(Roster.LAST_NAMES.size())]]
	slant = _rng.index(Slant.size()) as Slant
	for rival in sim.rivals.list:
		dossier(rival)


func dossier(rival: Rival) -> Dossier:
	if not dossiers.has(rival.id):
		var created := Dossier.new()
		created.rival = rival
		dossiers[rival.id] = created
	return dossiers[rival.id]


## The assessment waiting for the Admiral, or null.
func draft() -> Assessment:
	return assessments.back() if not assessments.is_empty() and not assessments.back().approved else null


## The assessment waiting for the Admiral, or else the latest one sent.
func latest() -> Assessment:
	return assessments.back() if not assessments.is_empty() else null


## Headquarters heard that a rival acted at a step of its ladder.
func note(rival: Rival, heard: float, day: float, step: int, ships := 0, detail: Variant = null, star := -1) -> void:
	dossier(rival).evidence.append([heard, day, step, ships, detail, star])


func run_day(sim: Simulation, day: int) -> void:
	if sim.government.ending or sim.rivals.list.is_empty():
		return
	if day % WATCH_EVERY == 0:
		_watch(sim, day)
	if day % Economy.YEAR == 0 and day > 0:
		_draft(sim, day)


# ---------- Watching ----------

# A ship or outpost in or next to a rival's space may count its fleet.
func _watch(sim: Simulation, day: int) -> void:
	for rival in sim.rivals.list:
		var file := dossier(rival)
		if not file.counts.is_empty() and day - file.counts.back()[1] < COUNT_GAP:
			continue
		var delay := INF
		for star in sim.stars:
			if star.id != 0 and rival.reach[star.id] <= WATCH_JUMPS:
				delay = minf(delay, sim.lookout(star.id, day)[0])
		if delay == INF or _rng.next() >= minf(1.0, COUNT_CHANCE * rival.trait_of("readability")):
			continue
		var counted := rival.warships
		if _rng.next() < MISCOUNT_CHANCE / rival.trait_of("readability"):
			counted = maxi(0, counted + (1 if _rng.next() < 0.5 else -1))
		file.counts.append([day + delay, day, counted])


# ---------- The assessment ----------

func _draft(sim: Simulation, day: int) -> void:
	if draft():
		approve(sim)
	var assessment := Assessment.new()
	assessment.year = day / Economy.YEAR
	assessment.day = day
	var previous := latest()
	for rival in sim.rivals.list:
		assessment.estimates.append(_estimate(sim, rival, day, previous))
	assessment.recommendation = _recommend(sim, assessment)
	assessments.append(assessment)
	sim.send_report(day, "INTEL: %s, the Director of Fleet Intelligence, has drafted the threat assessment for Year %d. It goes to the council with the readiness report."
			% [director, assessment.year + 1], "rep", true)


func _estimate(sim: Simulation, rival: Rival, day: int, previous: Assessment) -> Estimate:
	var file := dossier(rival)
	var estimate := Estimate.new()
	estimate.rival = rival
	estimate.truth = rival.intention
	var readable := rival.trait_of("readability")
	_estimate_fleet(file, estimate, day, readable)
	_estimate_intention(file, estimate, day, readable)
	_infer_values(file, estimate, day, readable)
	_describe_activity(file, estimate, day)

	# The Director's level: the highest step it was seen at in the last two years. A rival at
	# the top swings between clashes and ultimatums from one year to the next.
	var expected := maxi(estimate.highest_seen, file.highest_heard(day - 2 * Economy.YEAR, day - Economy.YEAR))
	var level := level_of(expected)
	var sure := mini(estimate.fleet_sure, estimate.intention_sure)
	if _rng.next() < WRONG_CHANCE[sure]:
		level += 1 if _rng.next() < 0.5 else -1
	if slant != Slant.EVEN and _rng.next() < SLANT_CHANCE:
		level += 1 if slant == Slant.ALARMIST else -1
	estimate.director_level = clampi(level, Level.LOW, Level.CRITICAL) as Level
	estimate.level = estimate.director_level
	_find_gaps(sim, file, estimate, day)

	var before := previous.estimate_for(rival) if previous and previous.approved else null
	if before:
		var reached := "nothing seen" if estimate.highest_seen < 0 else Rival.STEP_NAMES[estimate.highest_seen]
		estimate.record = "Last year the Director rated it %s%s. It reached %s." % [LEVEL_NAMES[before.director_level],
				"; you sent %s" % LEVEL_NAMES[before.level] if before.level != before.director_level else "", reached]
	return estimate


func _estimate_fleet(file: Dossier, estimate: Estimate, day: int, readable: float) -> void:
	var counts := file.counts.filter(func(c: Array) -> bool: return c[0] <= day)
	var recent := counts.filter(func(c: Array) -> bool: return day - c[1] <= Economy.YEAR)
	var score := recent.size() * readable
	estimate.fleet_sure = Sure.HIGH if score >= 2.0 else Sure.MODERATE if score >= 0.75 else Sure.LOW
	if counts.is_empty():
		var most := 1
		for item: Array in file.evidence:
			if item[0] <= day:
				most = maxi(most, item[3])
		estimate.fleet_low = most
		estimate.fleet_high = most + 3
		return
	var last: Array = counts.back()
	var counted: int = last[2]
	var spread: Array[int] = [2, 1, 0]
	estimate.fleet_low = maxi(0, counted - mini(1, spread[estimate.fleet_sure]))
	estimate.fleet_high = counted + spread[estimate.fleet_sure]
	for i in range(counts.size() - 1, -1, -1):
		if last[1] - counts[i][1] >= 300:
			var then: int = counts[i][2]
			estimate.trend = "growing" if counted > then else "shrinking" if counted < then else "steady"
			break


# The Director weighs what each intention would be likely to do against what was seen in
# the last two years: how high it climbed (a defensive state stops at shadowing, an opportunist
# at clashes), how much it has claimed (an expansionist wants empty space, a hostile state or
# an opportunist hardly any), where its warships went (a hostile state keeps coming back to
# the one colony it wants, while an expansionist roams its frontier) and whom it fought: an
# opportunist raids outposts nobody guards rather than fight frigates.
func _estimate_intention(file: Dossier, estimate: Estimate, day: int, readable: float) -> void:
	var seen := file.evidence.filter(func(e: Array) -> bool: return e[0] <= day and day - e[1] <= 2 * Economy.YEAR)
	var telling := seen.filter(func(e: Array) -> bool: return e[2] > Rival.Step.PROBES)
	if telling.size() < 2:
		return
	var highest := 0
	for item: Array in telling:
		highest = maxi(highest, item[2])
	var claims := file.evidence.filter(func(e: Array) -> bool: return e[0] <= day and e[2] == Rival.Step.CLAIMS).size()
	var raids := telling.filter(func(e: Array) -> bool: return e[2] == Rival.Step.CLASHES and str(e[4]) == "raid").size()
	var fights := telling.filter(func(e: Array) -> bool: return e[2] == Rival.Step.CLASHES and str(e[4]) != "raid").size()
	var places := {}
	var visits := 0
	for item: Array in telling:
		if item[2] in [Rival.Step.SHADOWING, Rival.Step.CLASHES, Rival.Step.ULTIMATUM] and item[5] >= 0:
			places[item[5]] = places.get(item[5], 0) + 1
			visits += 1
	var favorite := 0
	for star: int in places:
		favorite = maxi(favorite, places[star])
	# A little noise, so a tie goes either way.
	var scores: Array[float] = []
	for i in Rival.Intention.size():
		scores.append(_rng.next() * 0.1)
	for intention in Rival.Intention.values():
		if highest > Rival.USUAL_TOP[intention]:
			scores[intention] -= 3.0
	scores[Rival.Intention.EXPANSIONIST] += 0.6 * claims
	scores[Rival.Intention.HOSTILE] -= 0.5 * maxi(0, claims - 1)
	scores[Rival.Intention.OPPORTUNIST] -= 0.4 * maxi(0, claims - 1)
	if raids > fights:
		scores[Rival.Intention.OPPORTUNIST] += 1.5
	# A defensive state shadows the colony nearest its border too, so only a state that went
	# further counts as fixed on one colony.
	if favorite >= 3 and favorite >= 0.7 * visits and highest > Rival.Step.SHADOWING:
		scores[Rival.Intention.HOSTILE] += 2.0
	elif visits >= 3 and favorite < 0.5 * visits:
		scores[Rival.Intention.EXPANSIONIST] += 1.0
	if highest <= Rival.Step.SHADOWING:
		scores[Rival.Intention.DEFENSIVE] += 1.0 + 0.2 * telling.size()
	if highest == Rival.Step.HARASSMENT or highest == Rival.Step.CLASHES:
		scores[Rival.Intention.OPPORTUNIST] += 1.0
	var order: Array = range(scores.size())
	order.sort_custom(func(a: int, b: int) -> bool: return scores[a] > scores[b])
	var margin := (scores[order[0]] - scores[order[1]]) * readable
	estimate.intention_sure = Sure.HIGH if margin >= 2.5 else Sure.MODERATE if margin >= 1.0 else Sure.LOW
	estimate.intention = order[0]
	if _rng.next() < WRONG_CHANCE[estimate.intention_sure]:
		estimate.intention = order[1]


# Each year a value it holds may come to light a step further. Now and then a wrong one is
# suspected, and a wrong suspicion may be dropped again.
func _infer_values(file: Dossier, estimate: Estimate, day: int, readable: float) -> void:
	var seen := file.evidence.filter(func(e: Array) -> bool: return e[0] <= day and day - e[0] <= Economy.YEAR).size()
	var chance := VALUE_CHANCE * readable * (1.0 + minf(seen, 6.0) / 6.0)
	for value in estimate.rival.values:
		var known: int = file.values_seen.get(value, 0)
		if known < INFERRED and _rng.next() < chance:
			file.values_seen[value] = known + 1
	for value: int in file.values_seen.keys():
		if not estimate.rival.values.has(value) and _rng.next() < 0.5:
			file.values_seen.erase(value)
	if _rng.next() < FALSE_VALUE_CHANCE / readable:
		var wrong := _rng.index(Rival.Value.size())
		if not estimate.rival.values.has(wrong) and not file.values_seen.has(wrong):
			file.values_seen[wrong] = SUSPECTED
	for value: int in file.values_seen.keys():
		(estimate.inferred if file.values_seen[value] == INFERRED else estimate.suspected).append(value)


func _describe_activity(file: Dossier, estimate: Estimate, day: int) -> void:
	var counted := {}
	for item: Array in file.evidence:
		if item[0] > day - Economy.YEAR and item[0] <= day:
			counted[item[2]] = counted.get(item[2], 0) + 1
			estimate.highest_seen = maxi(estimate.highest_seen, item[2])
	# What was seen at each step, and whether to say how many or how often.
	var lines: Array[Array] = [
		[Rival.Step.PROBES, "Scouts seen %s", false],
		[Rival.Step.CLAIMS, "Systems claimed: %s", true],
		[Rival.Step.SHADOWING, "Warships seen in our systems %s", false],
		[Rival.Step.HARASSMENT, "Freighters stopped %s", false],
		[Rival.Step.CLASHES, "Fired on the fleet or raided an outpost %s", false],
		[Rival.Step.ULTIMATUM, "Ultimatums issued: %s", true],
	]
	for line in lines:
		var times: int = counted.get(line[0], 0)
		if times > 0:
			estimate.activity.append(line[1] % (str(times) if line[2] else "once" if times == 1 else "%d times" % times))
	if estimate.activity.is_empty():
		estimate.activity.append("Nothing seen")


func _find_gaps(sim: Simulation, file: Dossier, estimate: Estimate, day: int) -> void:
	var rival := estimate.rival
	if not file.counts.any(func(c: Array) -> bool: return c[0] <= day and day - c[1] <= Economy.YEAR):
		estimate.gaps.append("Nobody has counted its fleet this year. A ship or outpost in or next to its space can.")
	if estimate.intention < 0:
		estimate.gaps.append("Too little seen to judge what it wants.")
	elif estimate.intention_sure == Sure.LOW:
		estimate.gaps.append("Its intention rests on little evidence.")
	if estimate.inferred.is_empty():
		estimate.gaps.append("Its values are guesswork.")
	var watching := false
	for star in sim.stars:
		if star.id != 0 and rival.reach[star.id] <= WATCH_JUMPS and sim.lookout(star.id, day)[0] != INF:
			watching = true
			break
	if not watching:
		estimate.gaps.append("None of our ships or outposts is watching its space now.")


func _recommend(sim: Simulation, assessment: Assessment) -> String:
	var worst: Estimate
	for estimate in assessment.estimates:
		if worst == null or estimate.director_level > worst.director_level:
			worst = estimate
	if worst and worst.director_level >= Level.SUBSTANTIAL:
		var nearest: Colony
		for colony in sim.economy.known_colonies(sim.now):
			if nearest == null or worst.rival.reach[colony.star.id] < worst.rival.reach[nearest.star.id]:
				nearest = colony
		if nearest:
			return "A squadron within two jumps of %s, the colony nearest %s." % [nearest.name, worst.rival.name]
		return "Frigates ready at Sol to meet %s." % worst.rival.name
	for estimate in assessment.estimates:
		if estimate.fleet_sure == Sure.LOW:
			return "A survey ship or frigate posted next to the space of %s, to count its fleet." % estimate.rival.name
	return "No change to the fleet's posture."


static func level_of(step: int) -> Level:
	if step <= Rival.Step.PROBES:
		return Level.LOW
	if step <= Rival.Step.SHADOWING:
		return Level.MODERATE
	return (step - Rival.Step.HARASSMENT + Level.SUBSTANTIAL) as Level


# ---------- Shading and sending ----------

## The Admiral moves a rival's level one step up or down from the Director's, before it is sent.
func shade(estimate: Estimate, change: int) -> void:
	if draft() == null:
		return
	estimate.level = clampi(estimate.level + change, maxi(Level.LOW, estimate.director_level - 1),
			mini(Level.CRITICAL, estimate.director_level + 1)) as Level


## The assessment goes to the council with the fourth-quarter readiness report.
func approve(sim: Simulation) -> void:
	var assessment := draft()
	if assessment == null:
		return
	assessment.approved = true
	sim.add_log(sim.now, "The Director's threat assessment for Year %d goes to the council: %s." % [assessment.year + 1,
			"; ".join(assessment.estimates.map(func(e: Estimate) -> String:
				return "%s %s" % [e.rival.name, LEVEL_NAMES[e.level]]))], "cmd")


## At the review, a year's shading may come out: a level raised when the rival climbed no
## higher than the Director predicted, half the time, and a level lowered whenever the rival
## climbed past what was sent.
func judge(sim: Simulation, review: Review, day: int) -> void:
	for assessment in assessments:
		if not assessment.approved or assessment.judged or assessment.day >= day:
			continue
		assessment.judged = true
		for estimate in assessment.estimates:
			var reached := dossier(estimate.rival).highest_heard(assessment.day, day)
			var director_name := LEVEL_NAMES[estimate.director_level]
			var sent := LEVEL_NAMES[estimate.level]
			if (estimate.shaded() > 0 and reached <= LEVEL_TOP[estimate.director_level]
					and _rng.next() < FOUND_OUT_CHANCE):
				estimate.found_out = true
				review.add_industrialist_note("Threat from %s played up: the Director rated it %s, you sent %s" % [
						estimate.rival.name, director_name, sent], -SHADING_POINTS)
			elif estimate.shaded() < 0 and reached > LEVEL_TOP[estimate.level]:
				estimate.found_out = true
				review.add_hawk_note("Threat from %s played down: the Director rated it %s, you sent %s" % [
						estimate.rival.name, director_name, sent], -SHADING_POINTS)
