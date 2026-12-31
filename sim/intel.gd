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

## The council's response. Each rival adds a share of the year's budget by the level sent,
## up to a limit, all of it at Confidence 40 or above and half below.
const SUPPLEMENT: Array[float] = [0.0, 0.03, 0.06, 0.10, 0.15]
const SUPPLEMENT_LIMIT := 0.30
const FULL_SUPPLEMENT_CONFIDENCE := 40.0
## Each level of the highest threat above Low moves the council's split this many points
## from Personnel, half to O&M and half to Procurement.
const SPLIT_PULL := 2.0
## Losses to a rival rated this high count half at the review.
const ALLOWANCE_LEVEL := Level.SEVERE
## The Hawks' mandates that answer a threat: days with a frigate near the colony nearest the
## rival, or days watching its space.
const FRONTIER_DAYS := 180.0
const WATCH_DAYS := 60.0

## Each year a value the rival holds may come to light, a step at a time: suspected, then inferred.
const VALUE_CHANCE := 0.25
const FALSE_VALUE_CHANCE := 0.15
const SUSPECTED := 1
const INFERRED := 2

## Agents: each year the Admiral may put money into learning about one rival. It is a share of the
## budget, paid out of the money to build with. Each list goes by Effort.
enum Effort { NONE, MODEST, MAJOR }
const EFFORT_NAMES: Array[String] = ["None", "Modest", "Major"]
const EFFORT_SHARE: Array[float] = [0.0, 0.015, 0.03]
## How much likelier its values are to come to light, and wrong ones to be suspected.
const AGENT_VALUES: Array[float] = [1.0, 1.6, 2.2]
const AGENT_FALSE_VALUES: Array[float] = [1.0, 0.7, 0.4]
## How far agents tip the scales toward its real intention. With agents, one telling event is
## enough to judge by instead of two.
const AGENT_HINT: Array[float] = [0.0, 0.75, 2.0]
## The chance each quarter that they count its fleet, with no ship near. Such a count is one off this
## often, is worth half a sighting, and never gives high confidence.
const AGENT_COUNT_CHANCE: Array[float] = [0.0, 0.3, 0.6]
const AGENT_MISCOUNT_CHANCE := 0.5
const AGENT_COUNT_WORTH := 0.5
## The chance each quarter of finding out that it courts a colony.
const AGENT_COURTING_CHANCE: Array[float] = [0.3, 0.45, 0.6]
## The chance of finding out whether a rival that demands a colony means it or is bluffing.
const AGENT_THREAT_CHANCE: Array[float] = [0.0, 0.5, 0.9]
const QUARTER := 91
## Hawks like it and Industrialists would rather have ships. Doves like it only for a rival the
## council is talking to or has a treaty with.
const EFFORT_FEELING: Array[float] = [0.0, 1.0, 2.0]


## What headquarters has heard of one rival.
class Dossier:
	var rival: Rival
	## [heard, day, step, ships, detail, star]: news that the rival acted at a step of its ladder,
	## and where, or -1. For a clash, detail is "raid" for an outpost raided, "border" for firing
	## on frigates next to its own space and "fired" elsewhere; for an ultimatum, the Rivals.Demand.
	var evidence: Array = []
	## [heard, day, warships counted], and true at the end if agents counted them.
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
	## The Director's read of how far it trusts us: an index into Rival.TRUST_WORDS.
	var trust_band := 1
	var trust_sure := Sure.LOW
	## Its real band, for checking the Director. Never shown.
	var trust_truth := 1
	## The Director's read of how far it believes the fleet will answer: an index into
	## Credibility.WORDS, and its real band, never shown.
	var resolve_band := 1
	var resolve_sure := Sure.LOW
	var resolve_truth := 1
	## What it was seen doing this year, one line for each kind of thing.
	var activity: Array[String] = []
	var highest_seen := -1
	## The Director's level, and the level the Admiral sent.
	var director_level := Level.LOW
	var level := Level.LOW
	var gaps: Array[String] = []
	## An Effort: what was spent on it in the year behind this estimate.
	var effort := Effort.NONE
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

	func trust_text() -> String:
		return "%s · %s confidence" % [Rival.TRUST_WORDS[trust_band].capitalize(), SURE_NAMES[trust_sure]]

	func resolve_text() -> String:
		var words := Credibility.WORDS[resolve_band]
		return "%s · %s confidence" % [words.left(1).to_upper() + words.substr(1), SURE_NAMES[resolve_sure]]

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
	## What the council added to the budget for it.
	var supplement := 0.0

	## The highest level sent, or the Director's while it is a draft.
	func highest() -> int:
		var best := 0
		for estimate in estimates:
			best = maxi(best, estimate.level)
		return best

	## The share of the budget the council adds for these levels, before Confidence.
	func supplement_share() -> float:
		var share := 0.0
		for estimate in estimates:
			share += SUPPLEMENT[estimate.level]
		return minf(SUPPLEMENT_LIMIT, share)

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
## Its own stream, so reading Trust leaves the rest of the Director's work unchanged.
var _trust_rng: SimRng
var _resolve_rng: SimRng
## What the Admiral asks for next year: an Effort, and the id of the rival it goes to, or -1.
var asked_effort := Effort.NONE
var asked_target := -1
## What this year's money bought.
var effort := Effort.NONE
var target := -1
# Their own stream, so that agents change nothing about what ships and outposts see.
var _agent_rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 41 + 3)
	_trust_rng = SimRng.new(sim.seed_value * 43 + 17)
	_resolve_rng = SimRng.new(sim.seed_value * 47 + 19)
	_agent_rng = SimRng.new(sim.seed_value * 53 + 29)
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


## The latest assessment the council has.
func latest_sent() -> Assessment:
	for i in range(assessments.size() - 1, -1, -1):
		if assessments[i].approved:
			return assessments[i]
	return null


## What headquarters can tell of a rival's fleet on a day, as the staff would draft it.
func fleet_estimate(rival: Rival, day: int) -> Estimate:
	var estimate := Estimate.new()
	estimate.rival = rival
	_estimate_fleet(dossier(rival), estimate, day, rival.trait_of("readability"))
	return estimate


## The highest threat level the council has, or will have once the draft goes in.
func threat_level() -> int:
	var shown := latest()
	return shown.highest() if shown else Level.LOW


## What the council would add to a budget for an assessment, at a Confidence.
static func supplement_for(assessment: Assessment, budget: float, confidence: float) -> float:
	var share := assessment.supplement_share()
	if confidence < FULL_SUPPLEMENT_CONFIDENCE:
		share /= 2.0
	return budget * share


## The council answers the assessment just sent: a threat supplement to this year's budget,
## split like the rest, and a Hawk mandate against the worst threat.
func respond(sim: Simulation) -> void:
	var assessment := latest()
	if assessment == null or not assessment.approved or assessment.supplement > 0.0:
		return
	var economy := sim.economy
	var amount := supplement_for(assessment, economy.budget, sim.government.confidence)
	if amount > 0.005:
		assessment.supplement = amount
		economy.add_supplement(amount)
		sim.add_log(sim.now, "THREAT SUPPLEMENT: the council adds %.1f to Year %d's budget for the threats in the assessment%s." % [
				amount, assessment.year + 1, ", half of it, doubting the Admiral"
				if sim.government.confidence < FULL_SUPPLEMENT_CONFIDENCE else ""], "rep")
	var worst: Estimate
	for estimate in assessment.estimates:
		if worst == null or estimate.level > worst.level:
			worst = estimate
	if worst == null or worst.level < Level.MODERATE:
		return
	if worst.level >= Level.SUBSTANTIAL:
		var nearest := -1
		for colony in economy.known_colonies(sim.now):
			var star := colony.star.id
			if worst.rival.reach[star] <= Rivals.REACH and (nearest < 0 or worst.rival.reach[star] < worst.rival.reach[nearest]):
				nearest = star
		if nearest >= 0:
			sim.government.add_threat_mandate(sim, Mandate.Kind.FRONTIER, nearest, worst.rival.id, FRONTIER_DAYS)
			return
	if worst.fleet_sure == Sure.LOW:
		sim.government.add_threat_mandate(sim, Mandate.Kind.WATCH, worst.rival.home, worst.rival.id, WATCH_DAYS)


## Rivals whose losses count half at the review that ends on a day: rated Severe or worse in
## the assessment sent at the start of that year, unless the level was lowered and found out.
func allowed(day: int) -> Array[Rival]:
	var result: Array[Rival] = []
	for assessment in assessments:
		if not assessment.approved or assessment.day < day - Economy.YEAR or assessment.day >= day:
			continue
		for estimate in assessment.estimates:
			if estimate.level >= ALLOWANCE_LEVEL and not (estimate.found_out and estimate.shaded() < 0):
				result.append(estimate.rival)
	return result


## Whether one of the Admiral's ships or outposts is in or next to a rival's space, as far
## as headquarters knows.
static func watching(sim: Simulation, rival: Rival) -> bool:
	for star in sim.stars:
		if star.id == 0 or rival.reach[star.id] > WATCH_JUMPS:
			continue
		if star.outpost_known:
			return true
	for ship in sim.ships:
		if ship.gone or ship.laid_up:
			continue
		var state := sim.last_known(ship).state
		if not state.is_jumping() and state.star != 0 and rival.reach[state.star] <= WATCH_JUMPS:
			return true
	return false


## Headquarters heard that a rival acted at a step of its ladder.
func note(rival: Rival, heard: float, day: float, step: int, ships := 0, detail: Variant = null, star := -1) -> void:
	dossier(rival).evidence.append([heard, day, step, ships, detail, star])


func run_day(sim: Simulation, day: int) -> void:
	if sim.government.ending or sim.rivals.list.is_empty():
		return
	if day % WATCH_EVERY == 0:
		_watch(sim, day)
	if day % QUARTER == 0 and day > 0:
		_agents_count(sim, day)
	if day % Economy.YEAR == 0 and day > 0:
		_draft(sim, day)


# ---------- Agents ----------

## What is being spent on learning about a rival this year.
func effort_on(rival: Rival) -> Effort:
	return effort if rival.id == target else Effort.NONE


## Asks for an effort against a rival next year. It stands for later years until changed.
func ask_agents(p_effort: Effort, rival: Rival) -> void:
	asked_effort = p_effort if rival else Effort.NONE
	asked_target = rival.id if rival else -1


func asked_rival(sim: Simulation) -> Rival:
	return _rival(sim, asked_target)


static func effort_cost(p_effort: Effort, budget: float) -> float:
	return budget * EFFORT_SHARE[p_effort]


## What next year's request would cost out of a budget.
func asked_cost(sim: Simulation, budget: float) -> float:
	return effort_cost(asked_effort, budget) if asked_rival(sim) else 0.0


## How each faction would take an effort against a rival.
static func effort_feelings(sim: Simulation, p_effort: Effort, rival: Rival) -> Dictionary:
	var feeling := EFFORT_FEELING[p_effort]
	var talking := sim.diplomacy != null and (sim.diplomacy.treaty_with(rival) != null
			or sim.diplomacy.envoys.any(func(e: Diplomacy.Envoy) -> bool: return e.rival == rival and e.ended_heard < 0.0))
	return {Councillor.Faction.HAWKS: feeling, Councillor.Faction.INDUSTRIALISTS: -feeling,
			Councillor.Faction.DOVES: feeling if talking else 0.0}


## Pays for the year's agents once the council has answered the request. If the money to build with
## doesn't cover the effort asked for, the next one down is bought instead. Returns the cost.
func pay_agents(sim: Simulation) -> float:
	var rival := asked_rival(sim)
	var economy := sim.economy
	var bought := asked_effort if rival else Effort.NONE
	while bought > Effort.NONE and (economy.shortfall > 0.0 or effort_cost(bought, economy.budget) > economy.funds):
		bought = (bought - 1) as Effort
	var before := effort
	effort = bought
	target = rival.id if bought > Effort.NONE else -1
	if bought < asked_effort and rival:
		sim.add_log(sim.now, "INTEL: there isn't enough left to build with for the %s intelligence effort you asked for%s." % [
				EFFORT_NAMES[asked_effort].to_lower(), ", so it will be a modest one" if bought > Effort.NONE else ""], "hos")
	if bought == Effort.NONE:
		if before > Effort.NONE and asked_effort == Effort.NONE:
			sim.add_log(sim.now, "INTEL: with no money for them this year, the agents abroad are called home.", "cmd")
		return 0.0
	var cost := effort_cost(bought, economy.budget)
	economy.buy_intelligence(cost)
	sim.government.factions_feel(effort_feelings(sim, bought, rival))
	sim.add_log(sim.now, "INTEL: %.1f goes to a %s intelligence effort against %s this year." % [cost,
			EFFORT_NAMES[bought].to_lower(), rival.name], "cmd")
	return cost


## The chance each quarter of finding out that a rival courts a colony.
func courting_chance(rival: Rival) -> float:
	return AGENT_COURTING_CHANCE[effort_on(rival)]


## An ultimatum over a colony has arrived. Agents working against that rival may know whether it
## would really try to take it.
func look_into_threat(sim: Simulation, ultimatum: Rivals.Ultimatum) -> void:
	var its_effort := effort_on(ultimatum.rival)
	if its_effort == Effort.NONE or ultimatum.threat == Rivals.Threat.UNDECIDED:
		return
	_ready_agent_luck(sim)
	ultimatum.threat_known = _agent_rng.next() < AGENT_THREAT_CHANCE[its_effort]
	if ultimatum.threat_known:
		sim.add_log(sim.now, "INTEL: agents report that %s %s." % [ultimatum.rival.name,
				"means to take the colony it demands" if ultimatum.threat == Rivals.Threat.MEANT
				else "is bluffing, and won't try to take the colony it demands"], "rep")


# A game saved before there were agents has no luck of theirs.
func _ready_agent_luck(sim: Simulation) -> void:
	if _agent_rng == null:
		_agent_rng = SimRng.new(sim.seed_value * 53 + 29)


func _agents_count(sim: Simulation, day: int) -> void:
	var rival := _rival(sim, target)
	if rival == null or effort == Effort.NONE:
		return
	_ready_agent_luck(sim)
	if _agent_rng.next() >= AGENT_COUNT_CHANCE[effort]:
		return
	var counted := rival.warships
	if _agent_rng.next() < AGENT_MISCOUNT_CHANCE:
		counted = maxi(0, counted + (1 if _agent_rng.next() < 0.5 else -1))
	dossier(rival).counts.append([day + sim.courier_delay(rival.home, 0.0), day, counted, true])


static func _by_agents(count: Array) -> bool:
	return count.size() > 3


static func _rival(sim: Simulation, id: int) -> Rival:
	for rival in sim.rivals.list:
		if rival.id == id:
			return rival
	return null


# ---------- Watching ----------

# A ship or outpost in or next to a rival's space may count its fleet.
func _watch(sim: Simulation, day: int) -> void:
	for rival in sim.rivals.list:
		var file := dossier(rival)
		if file.counts.any(func(c: Array) -> bool: return not _by_agents(c) and day - c[1] < COUNT_GAP):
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
			% [director, assessment.year + 1], "rep", true, Alerts.Kind.POLITICS)


func _estimate(sim: Simulation, rival: Rival, day: int, previous: Assessment) -> Estimate:
	var file := dossier(rival)
	var estimate := Estimate.new()
	estimate.rival = rival
	estimate.truth = rival.intention
	estimate.effort = effort_on(rival)
	var readable := rival.trait_of("readability")
	_estimate_fleet(file, estimate, day, readable)
	_estimate_intention(file, estimate, day, readable)
	_infer_values(file, estimate, day, readable)
	_describe_activity(file, estimate, day)
	_read_trust(sim, rival, estimate, day)
	_read_resolve(sim, rival, estimate, day)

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


# How far the rival trusts us shows only in how it deals with us: the Director is surest after
# talks or under a treaty, and with no dealings at all, mostly guessing.
func _read_trust(sim: Simulation, rival: Rival, estimate: Estimate, day: int) -> void:
	var sure := Sure.LOW
	if sim.diplomacy:
		for envoy in sim.diplomacy.envoys:
			if envoy.rival == rival and envoy.ended_heard >= 0.0:
				sure = maxi(sure, Sure.HIGH if envoy.delegation_day >= 0.0 and envoy.ended_heard > day - Economy.YEAR
						else Sure.MODERATE) as Sure
		if sim.diplomacy.treaty_with(rival):
			sure = Sure.HIGH
	estimate.trust_truth = Rival.trust_band(rival.trust)
	estimate.trust_sure = sure
	estimate.trust_band = estimate.trust_truth
	if _trust_rng.next() < WRONG_CHANCE[sure]:
		estimate.trust_band = clampi(estimate.trust_band + (1 if _trust_rng.next() < 0.5 else -1), 0, 3)


# How far the rival believes the fleet will answer shows in what it has seen the fleet do: the
# more the fleet and that rival tested each other this year, the surer the Director.
func _read_resolve(sim: Simulation, rival: Rival, estimate: Estimate, day: int) -> void:
	if sim.credibility == null:
		return
	var dealings := sim.credibility.changes.filter(func(c: Array) -> bool:
		return c[1] == rival.id and c[0] > day - Economy.YEAR and c[0] <= day).size()
	var sure := Sure.HIGH if dealings >= 3 else Sure.MODERATE if dealings >= 1 else Sure.LOW
	estimate.resolve_truth = Credibility.band(rival.credibility)
	estimate.resolve_sure = sure
	estimate.resolve_band = estimate.resolve_truth
	if _resolve_rng.next() < WRONG_CHANCE[sure]:
		estimate.resolve_band = clampi(estimate.resolve_band + (1 if _resolve_rng.next() < 0.5 else -1), 0, 3)


func _estimate_fleet(file: Dossier, estimate: Estimate, day: int, readable: float) -> void:
	var counts := file.counts.filter(func(c: Array) -> bool: return c[0] <= day)
	var recent := counts.filter(func(c: Array) -> bool: return day - c[1] <= Economy.YEAR)
	var sighted := recent.filter(func(c: Array) -> bool: return not _by_agents(c))
	var score := (sighted.size() + AGENT_COUNT_WORTH * (recent.size() - sighted.size())) * readable
	estimate.fleet_sure = Sure.HIGH if score >= 2.0 and not sighted.is_empty() else Sure.MODERATE if score >= 0.75 else Sure.LOW
	if counts.is_empty():
		var most := 1
		for item: Array in file.evidence:
			if item[0] <= day:
				most = maxi(most, item[3])
		estimate.fleet_low = most
		estimate.fleet_high = most + 3
		return
	# What a ship or outpost saw this year goes before what agents say.
	var last: Array = counts.back() if sighted.is_empty() else sighted.back()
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
	if telling.size() < (2 if estimate.effort == Effort.NONE else 1):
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
	scores[estimate.rival.intention] += AGENT_HINT[estimate.effort]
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
	var chance := VALUE_CHANCE * readable * (1.0 + minf(seen, 6.0) / 6.0) * AGENT_VALUES[estimate.effort]
	for value in estimate.rival.values:
		var known: int = file.values_seen.get(value, 0)
		if known < INFERRED and _rng.next() < chance:
			file.values_seen[value] = known + 1
	for value: int in file.values_seen.keys():
		if not estimate.rival.values.has(value) and _rng.next() < 0.5:
			file.values_seen.erase(value)
	if _rng.next() < FALSE_VALUE_CHANCE / readable * AGENT_FALSE_VALUES[estimate.effort]:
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
		[Rival.Step.HARASSMENT, "Cargo transports stopped %s", false],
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
