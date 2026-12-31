class_name Government
extends RefCounted
## The player's employer. A council of seven (fewer toward Martial Hegemony) issues mandates, reviews each year and
## gains or loses Confidence in the Admiral, who is the player. It knows only what headquarters knows.

const SEATS := 7
## The regimes along the Force/Diplomacy axis, from Force to Diplomacy, the alignment each
## begins at when chosen at setup, and the alignment above which each one starts.
enum Regime { MARTIAL_HEGEMONY, EXPANSIONIST_STATE, REPUBLIC, COMMONWEALTH, CONCORD }
const REGIME_NAMES: Array[String] = ["Martial Hegemony", "Expansionist State", "Republic", "Commonwealth", "Concord"]
const REGIME_ALIGNMENTS: Array[float] = [-80.0, -40.0, 0.0, 40.0, 80.0]
const REGIME_FLOORS: Array[float] = [-100.0, -59.5, -19.5, 19.5, 59.5]
## The council keeps all its seats down to this alignment, the Expansionist State's center. Past it a
## seat is abolished for each 10 points toward Force, until one remains at the extreme.
const FULL_COUNCIL := -40.0
## The Hawks ask for a review of the fleet at most this many years apart; a Martial Hegemony
## every year.
const FLEET_REVIEW_GAP := 2
## How long a drill mandate wants the same frigates kept together.
const DRILL_DAYS := 120.0
## How near a rival's space a colony must be for the Hawks to want a red line around it.
const RED_LINE_JUMPS := 3
## The Hawks stop asking for forward shipyards once there are this many.
const MOST_SHIPYARDS_ASKED := 2
## It asks for mines and depots only while there are fewer than this many.
const MOST_MINES_ASKED := 3
const MOST_DEPOTS_ASKED := 3
## It wants a depot this many jumps or more from the nearest fuel. The Hawks want theirs this near a rival's space.
const DEPOT_GAP := 2
const DEPOT_NEAR_RIVAL := 3
const STARTING_CONFIDENCE := 50.0
const SUCCESSOR_CONFIDENCE := 40.0
## An Admiral in good standing can retire after this many years and name a successor.
const YEARS_TO_RETIRE := 5
const NOMINEE_CONFIDENCE := 60.0
## Below this the Admiral is on probation.
const PROBATION := 25.0
## Once this many Admirals in a row have been removed, the office is abolished.
const MAX_REMOVALS := 3
const BRIEFING_GAIN := 8.0
## Confidence lost each time the council has to cover a shortfall.
const BAILOUT_COST := 5.0
## No mandate is given more years than this, except to found the colony that home needs.
const LONGEST_MANDATE := 4
## Time allowed compared with the estimate, normally and on probation.
const SLACK := 1.35
const PROBATION_SLACK := 1.1

const FIRST_NAMES: Array[String] = [
	"Ines", "Tomas", "Adaeze", "Henrik", "Mei", "Rafael", "Noor", "Callum", "Yuki", "Priya", "Anton", "Leila",
	"Samuel", "Ingrid", "Kofi", "Marisol", "Dmitri", "Hana", "Owen", "Zanele",
]
const LAST_NAMES: Array[String] = [
	"Varga", "Okafor", "Lindqvist", "Tanaka", "Moreau", "Castellan", "Haddad", "Reyes", "Novak", "Mbeki", "Iyer",
	"Sorensen", "Whitlock", "Duarte", "Petrov", "Achterberg", "Kowalski", "Osei", "Brandt", "Ferreira",
]

var confidence := STARTING_CONFIDENCE
var councillors: Array[Councillor] = []
## Mandates in force, and those settled since the last review.
var mandates: Array[Mandate] = []
var reviews: Array[Review] = []
var admiral: String
var admiral_since := 1
var removals := 0
## Why the game ended, or "" while it goes on.
var ending := ""

var _rng: SimRng
var _names_used := {}
# The next review goes easy on a new Admiral.
var _grace := true
var _failing_reviews := 0
var _bailouts := 0
var _last_briefing_year := 0
# Kinds of mandate settled at the latest review. They get a rest, except living space.
var _just_settled: Array[Mandate.Kind] = []
var _last_fleet_review := -100
## The council's answers to the Admiral's readiness requests, oldest first.
var answers: Array[Answer] = []
## Things to do with rivals this year, for the review: [text, points, Doves count it twice].
var _rival_notes: Array = []


## Each faction's preferred split of the budget, in percent: O&M, Personnel, Procurement.
## The full table also gives MILCON and R&D; until they are in the game, the rest is
## scaled up to make 100.
const FACTION_SPLITS := {
	Councillor.Faction.HAWKS: [20.0, 15.0, 45.0],
	Councillor.Faction.DOVES: [25.0, 30.0, 20.0],
	Councillor.Faction.INDUSTRIALISTS: [30.0, 15.0, 25.0],
}
## A raise backed by problems in the year's readiness reports is pulled back this much as far.
const EVIDENCE_PULL := 0.5
## The council cuts a priority when it sets the share this many points below the request.
const CUT := 10


## The council's answer to one readiness request.
class Answer:
	## The year the split is for.
	var year: int
	var asked: Array[int] = []
	## The council's own split: the seats' average.
	var preference: Array[float] = []
	var enacted: Array[int] = []
	## For each seat, in council order: true if it backed the request.
	var backers: Array[bool] = []
	## For each priority: the year's readiness reports backed a raise in it.
	var evidence: Array[bool] = []
	## For each priority: the council cut it.
	var cuts: Array[bool] = []
	## The smallest O&M share that pays the upkeep.
	var floor := 0
	## Confidence when the council answered.
	var confidence := 0.0
	## The Intel.Effort paid for with this answer, the rival it went to and what it cost.
	var agents := Intel.Effort.NONE
	var agents_target: Rival
	var agents_cost := 0.0
	## Points the threat assessment moved from Personnel toward O&M and Procurement.
	var threat_pull := 0.0

	func is_cut(priority: Economy.Priority) -> bool:
		return not cuts.is_empty() and cuts[priority]


## Where the state stands from −100 (Force) to +100 (Diplomacy). It starts where setup puts
## it and drifts with what the fleet and the council do: see RegimeDrift.
var alignment := 0.0
var drift := RegimeDrift.new()
var conduct := Conduct.new()
var refusals := Refusals.new()


## The regime its alignment puts it in.
func regime() -> Regime:
	var result := Regime.MARTIAL_HEGEMONY
	for i in REGIME_FLOORS.size():
		if alignment >= REGIME_FLOORS[i]:
			result = i as Regime
	return result


func regime_name() -> String:
	return REGIME_NAMES[regime()]


## The government's name, such as "the Terran Republic".
func government_name() -> String:
	return RegimeDrift.government_name(regime())


## The Admiral's title under this regime, such as "Marshal".
func title() -> String:
	return RegimeDrift.title(regime())


## A seat changes hands toward a faction: from Doves to Hawks or Hawks to Doves, or from the
## Industrialists when that faction is down to one seat. Every faction keeps at least one.
## A seat won by the Industrialists comes from the larger of the others. Returns who takes the
## seat, or null if none could change hands.
func move_seat(sim: Simulation, toward: Councillor.Faction) -> Councillor:
	var away := Councillor.Faction.DOVES if toward == Councillor.Faction.HAWKS else Councillor.Faction.HAWKS
	if toward == Councillor.Faction.INDUSTRIALISTS:
		if seats(Councillor.Faction.DOVES) > seats(away):
			away = Councillor.Faction.DOVES
	elif seats(away) <= 1:
		away = Councillor.Faction.INDUSTRIALISTS
	if seats(away) <= 1:
		return null
	var leaving: Councillor
	for member in councillors:
		if member.faction == away and (leaving == null or member.relationship < leaving.relationship):
			leaving = member
	var member := Councillor.new()
	member.name = _new_name()
	member.faction = toward
	member.character = _rng.index(Councillor.TRAIT_NAMES.size()) as Councillor.Trait
	member.project = _new_project(sim, member)
	councillors[councillors.find(leaving)] = member
	sim.add_log(sim.now, "%s (%s) loses a seat on the council; %s takes it for the %ss." % [leaving.name,
			Councillor.FACTION_NAMES[away], member.name, Councillor.FACTION_NAMES[toward]], "cmd")
	return member


## How many seats the council has at an alignment.
static func seats_for(at: float) -> int:
	if at >= FULL_COUNCIL:
		return SEATS
	return clampi(1 + roundi((SEATS - 1) * (at + 100.0) / (FULL_COUNCIL + 100.0)), 1, SEATS)


## Abolishes or restores seats until the council has as many as the alignment allows. The Doves'
## seats go first, then the larger of the Hawks and Industrialists (the Industrialists on a tie), and
## the last seat is a Hawk's. A restored seat goes to the faction with the fewest, the Doves first.
func fit_council(sim: Simulation, day: int, quiet := false) -> void:
	var wanted := seats_for(alignment)
	while councillors.size() > wanted:
		var away := Councillor.Faction.DOVES
		if seats(away) == 0:
			var hawks := seats(Councillor.Faction.HAWKS)
			var industrialists := seats(Councillor.Faction.INDUSTRIALISTS)
			if councillors.size() == 2 and hawks > 0:
				away = Councillor.Faction.INDUSTRIALISTS if industrialists > 0 else Councillor.Faction.HAWKS
			elif hawks > industrialists:
				away = Councillor.Faction.HAWKS
			else:
				away = Councillor.Faction.INDUSTRIALISTS
		var leaving: Councillor
		for member in councillors:
			if member.faction == away and (leaving == null or member.relationship < leaving.relationship):
				leaving = member
		councillors.erase(leaving)
		var last := seats(away) == 0
		if quiet:
			continue
		sim.send_report(day, "The %s abolishes a council seat: %s (%s) loses it, and %d seats remain.%s" % [
				government_name(), leaving.name, Councillor.FACTION_NAMES[away], councillors.size(),
				(" The %s no longer sit on the council." % Councillor.FACTION_NAMES[away]) if last else ""],
				"hos", false)
		if last:
			for mandate in mandates.duplicate():
				if mandate.sponsor() == away:
					withdraw(sim, mandate, "No one on the council speaks for it now.")
	while councillors.size() < wanted:
		var toward := Councillor.Faction.DOVES
		for faction: Councillor.Faction in [Councillor.Faction.INDUSTRIALISTS, Councillor.Faction.HAWKS]:
			if seats(faction) < seats(toward):
				toward = faction
		var member := Councillor.new()
		member.name = _new_name()
		member.faction = toward
		member.character = _rng.index(Councillor.TRAIT_NAMES.size()) as Councillor.Trait
		member.project = _new_project(sim, member)
		councillors.append(member)
		if not quiet:
			sim.send_report(day, "The %s restores a council seat: %s takes it for the %s, and the council has %d seats." % [
					government_name(), member.name, Councillor.FACTION_NAMES[toward], councillors.size()], "rep", false)


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 17 + 3)
	admiral = _new_name()
	# Two seats for each faction and one more for whichever leads.
	var leaders := _rng.index(3)
	for i in SEATS:
		var member := Councillor.new()
		member.name = _new_name()
		member.faction = (leaders if i == SEATS - 1 else i % 3) as Councillor.Faction
		member.character = _rng.index(Councillor.TRAIT_NAMES.size()) as Councillor.Trait
		councillors.append(member)
	for member in councillors:
		member.project = _new_project(sim, member)
	# A state that starts away from the center has its council tilted to match: a seat for each step.
	alignment = REGIME_ALIGNMENTS[sim.starting_regime]
	sim.economy.regime = regime()
	var steps := sim.starting_regime - Regime.REPUBLIC
	for i in absi(steps):
		move_seat(sim, Councillor.Faction.HAWKS if steps < 0 else Councillor.Faction.DOVES)
	# A state that starts deep toward Force starts with the smaller council, without reports.
	fit_council(sim, 0, true)
	# In the first year the council sets the split to its own preference.
	var first := round_split(preference([]))
	sim.economy.open_first_year(sim, apply_floor(first, Economy.om_floor(sim.economy.budget, sim.economy.upkeep)))
	_issue_mandates(sim, 1)


# ---------- The annual readiness request ----------

## A faction's preferred split, scaled to the priorities in the game.
static func faction_split(faction: Councillor.Faction) -> Array[float]:
	var shares: Array = FACTION_SPLITS[faction]
	var total := 0.0
	for share: float in shares:
		total += share
	var result: Array[float] = []
	for share: float in shares:
		result.append(share / total * 100.0)
	return result


## Whether a councillor backs the Admiral's request rather than their faction's split.
static func backs_request(member: Councillor) -> bool:
	return member.band() >= 3


## The council's preferred split: the average over all seats, where Loyal and Devoted
## councillors take the Admiral's request as their own.
func preference(asked: Array[int]) -> Array[float]:
	var result: Array[float] = [0.0, 0.0, 0.0]
	for member in councillors:
		var wanted: Array = asked if backs_request(member) and not asked.is_empty() else faction_split(member.faction)
		for p in 3:
			result[p] += float(wanted[p]) / councillors.size()
	return result


## Shares rounded to steps of 5 that still add up to 100.
static func round_split(raw: Array[float]) -> Array[int]:
	var step := float(Economy.SPLIT_STEP)
	var result: Array[int] = []
	var left := roundi(100.0 / step)
	var rest: Array = []
	for p in raw.size():
		var units := floori(raw[p] / step + 1e-6)
		result.append(units)
		left -= units
		rest.append([raw[p] / step - units, p])
	rest.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for i in left:
		result[rest[i % rest.size()][1]] += 1
	for p in result.size():
		result[p] *= Economy.SPLIT_STEP
	return result


## A split with O&M raised to at least the floor, taken from Procurement, then Personnel.
static func apply_floor(split: Array[int], floor: int) -> Array[int]:
	var result := split.duplicate()
	var need: int = floor - result[Economy.Priority.OM]
	if need <= 0:
		return result
	result[Economy.Priority.OM] = floor
	for p in [Economy.Priority.PROCUREMENT, Economy.Priority.PERSONNEL]:
		var take := mini(need, result[p])
		result[p] -= take
		need -= take
	return result


## The smallest O&M share the request may ask for: enough for this year's upkeep.
func om_floor(sim: Simulation) -> int:
	return Economy.om_floor(sim.economy.budget, sim.economy.upkeep)


## What the council would answer to the request as it stands, with the year's reports
## up to a day as evidence.
func forecast_answer(sim: Simulation, day: int) -> Answer:
	return _answer(sim, sim.economy.request, om_floor(sim), day - Economy.YEAR, day)


## The council answers the request that went in with the fourth-quarter report of the
## year ending on a day, and the budget for the year starting then is split that way.
func answer_request(sim: Simulation, day: int) -> Answer:
	var answer := _answer(sim, sim.economy.request, om_floor(sim), day - Economy.YEAR, day)
	answer.year = floori(float(day) / Economy.YEAR) + 1
	answers.append(answer)
	sim.economy.enact(sim, answer.enacted, answer.asked)
	var parts: Array[String] = []
	for p in 3:
		var part := "%s %d%%" % [Economy.PRIORITY_NAMES[p], answer.enacted[p]]
		if answer.enacted[p] != answer.asked[p]:
			part += " (asked %d%%)" % answer.asked[p]
		parts.append(part)
	sim.add_log(sim.now, "READINESS REQUEST: the council splits Year %d's budget: %s." % [answer.year, ", ".join(parts)],
			"hos" if answer.cuts.has(true) else "rep")
	return answer


## The answer for a year, or null.
func answer_for(year: int) -> Answer:
	for answer in answers:
		if answer.year == year:
			return answer
	return null


# The enacted split moves the request toward the council's preference: all the way at
# Confidence 0, halfway at 50 and not at all at 100. A raise the year's readiness reports
# back is pulled back only half as far.
func _answer(sim: Simulation, asked: Array[int], floor: int, after: float, until: float) -> Answer:
	var answer := Answer.new()
	answer.asked = asked.duplicate()
	answer.preference = preference(asked)
	if sim.intel:
		answer.threat_pull = Intel.SPLIT_PULL * sim.intel.threat_level()
		var moved := minf(answer.threat_pull, answer.preference[Economy.Priority.PERSONNEL])
		answer.preference[Economy.Priority.PERSONNEL] -= moved
		answer.preference[Economy.Priority.OM] += moved / 2.0
		answer.preference[Economy.Priority.PROCUREMENT] += moved / 2.0
	answer.floor = floor
	answer.confidence = confidence
	answer.evidence = sim.readiness.evidence(after, until)
	for member in councillors:
		answer.backers.append(backs_request(member))
	var pull := 1.0 - confidence / 100.0
	var last := sim.economy.split
	var raw: Array[float] = []
	var backed: Array[bool] = []
	for p in 3:
		backed.append(asked[p] > last[p] and answer.evidence[p])
		var k := pull * (EVIDENCE_PULL if backed[p] else 1.0)
		raw.append(asked[p] + k * (answer.preference[p] - asked[p]))
	# Backed raises keep what the pull leaves them; the other shares make up the 100.
	var kept := 0.0
	var rest := 0.0
	for p in 3:
		if backed[p]:
			kept += raw[p]
		else:
			rest += raw[p]
	if rest > 0.0 and kept < 100.0:
		for p in 3:
			if not backed[p]:
				raw[p] *= (100.0 - kept) / rest
	answer.enacted = apply_floor(round_split(raw), floor)
	for p in 3:
		answer.cuts.append(answer.enacted[p] <= asked[p] - CUT)
	return answer


func on_probation() -> bool:
	return confidence < probation_line()


## The Confidence below which the Admiral is on probation under this regime.
func probation_line() -> float:
	return RegimeRules.PROBATION[regime()]


func seats(faction: Councillor.Faction) -> int:
	return councillors.filter(func(c: Councillor) -> bool: return c.faction == faction).size()


func can_brief(sim: Simulation) -> bool:
	return not sim.is_over() and _last_briefing_year < _year(sim)


## A personal briefing, once a year.
func brief(sim: Simulation, member: Councillor) -> void:
	if not can_brief(sim):
		return
	_last_briefing_year = _year(sim)
	member.feel(BRIEFING_GAIN)
	sim.add_log(sim.now, "Admiral %s briefs Councillor %s in person." % [admiral, member.name], "cmd")


## The council had to cover the fleet's upkeep.
func bailed_out(sim: Simulation) -> void:
	_bailouts += 1
	_lose_confidence(sim, BAILOUT_COST)


## A ship never came back.
func ship_lost(sim: Simulation, cost: float) -> void:
	_lose_confidence(sim, cost)


## The fleet has wiped out a raider clan.
func clan_destroyed() -> void:
	if ending:
		return
	confidence = minf(100.0, confidence + Combat.CLAN_REWARD)
	for member in councillors:
		if member.faction == Councillor.Faction.HAWKS:
			member.feel(5.0)


## Each faction's councillors think better or worse of the Admiral.
func factions_feel(changes: Dictionary) -> void:
	for member in councillors:
		member.feel(changes.get(member.faction, 0.0))


func lose_confidence(sim: Simulation, amount: float) -> void:
	_lose_confidence(sim, amount)


## What a report brings with it: the factions' feelings about it, or Confidence lost over it.
func heard_feelings(changes: Dictionary) -> void:
	factions_feel(changes)


func heard_lost_confidence(sim: Simulation, amount: float) -> void:
	_lose_confidence(sim, amount)


## Something to do with a rival that the review will count, with Doves counting it twice if
## dove_double.
func add_rival_note(text: String, points: float, dove_double := false) -> void:
	_rival_notes.append([text, points, dove_double])


func _lose_confidence(sim: Simulation, amount: float) -> void:
	confidence = maxf(0.0, confidence - amount)
	if confidence <= 0.0 and ending == "":
		sim.send_report(sim.now, _relieve(sim), "hos", true)


func run_day(sim: Simulation, day: int) -> void:
	if ending:
		return
	var review_due := day % Economy.YEAR == 0
	if day % 5 == 0 or review_due:
		_check_mandates(sim, day, review_due)
		_check_projects(sim, day)
	if review_due:
		_review(sim, day)


# The year now under way. Rounded, because a review runs in the last moment of the old one.
func _year(sim: Simulation) -> int:
	return floori(roundf(sim.now) / Economy.YEAR) + 1


# ---------- Reviews ----------

func _check_mandates(sim: Simulation, day: int, review_due: bool) -> void:
	_withdraw_claimed(sim, day)
	for mandate in mandates:
		if mandate.state != Mandate.State.OPEN:
			continue
		if day % 5 == 0:
			mandate.tick(sim, 5.0)
		mandate.check(sim, review_due and mandate.deadline_year * Economy.YEAR <= day)
		if mandate.state != Mandate.State.OPEN and not review_due:
			var met := mandate.state == Mandate.State.MET
			sim.send_report(day, "Mandate %s: %s." % ["met" if met else "failed", mandate.describe(sim)],
					"rep" if met else "hos", not met)


## The Hawks answer the threat assessment with a mandate for the year: keep frigates near the
## colony nearest a rival, or watch its space.
func add_threat_mandate(sim: Simulation, kind: Mandate.Kind, star: int, rival_id: int, days: float) -> void:
	if (refusals.rests(kind, sim.now)
			or mandates.any(func(m: Mandate) -> bool: return m.kind == kind and m.state == Mandate.State.OPEN)):
		return
	var mandate := Mandate.new(kind, star, days)
	mandate.rival_id = rival_id
	mandate.deadline_year = _year(sim)
	mandate.start(sim)
	mandates.append(mandate)
	sim.send_report(sim.now, "The Hawks answer the threat assessment with a new mandate: %s." % CouncilVoice.ask(sim, mandate),
			"rep", false)


## A mandate the council issues during the year, about a rival: an envoy's mission, which
## takes a trip to a border system and the news back, and some days there.
func add_mandate(sim: Simulation, kind: Mandate.Kind, star: int, rival_id: int, why: String, days_there := 0.0) -> Mandate:
	var mandate := Mandate.new(kind, star, days_there if kind == Mandate.Kind.SHOW_FLAG else 1.0)
	mandate.rival_id = rival_id
	mandate.deadline_year = _deadline(sim, _year(sim), _trip_days(sim, sim.stars[star]) + days_there)
	mandate.start(sim)
	mandates.append(mandate)
	sim.send_report(sim.now, "%s with a new mandate: %s." % [why, CouncilVoice.ask(sim, mandate)], "rep", false)
	return mandate


## The colony at a system was handed over to a rival: mandates and projects about it lapse.
func withdraw_for(sim: Simulation, star_id: int, why: String) -> void:
	var about := func(m: Mandate) -> bool: return m.star == star_id and m.state == Mandate.State.OPEN
	for mandate: Mandate in mandates.filter(about):
		sim.send_report(sim.now, "Mandate withdrawn: %s. %s" % [mandate.describe(sim), why], "rep", false)
	mandates = mandates.filter(func(m: Mandate) -> bool: return not about.call(m))
	for member in councillors:
		if member.project and about.call(member.project):
			member.project = null


## The council stops asking for a forward shipyard at a system.
func withdraw_basing(sim: Simulation, star: int, why: String) -> void:
	var about := func(m: Mandate) -> bool: return m.kind == Mandate.Kind.BASING and m.star == star
	for mandate: Mandate in mandates.filter(about):
		withdraw(sim, mandate, why)
	for member in councillors:
		if member.project and about.call(member.project):
			member.project = null


## The council withdraws a mandate that is no longer the fleet's to meet. It doesn't count.
func withdraw(sim: Simulation, mandate: Mandate, why: String) -> void:
	if not mandates.has(mandate) or mandate.state != Mandate.State.OPEN:
		return
	sim.send_report(sim.now, "Mandate withdrawn: %s. %s" % [mandate.describe(sim), why], "rep", false)
	mandates.erase(mandate)


# Once headquarters hears that a rival has claimed a system the council wanted settled, the
# council withdraws the mandate, and a councillor drops the project. Neither counts at the review.
func _withdraw_claimed(sim: Simulation, day: int) -> void:
	for mandate: Mandate in mandates.duplicate():
		if mandate.kind != Mandate.Kind.FUEL_DEPOT or mandate.state != Mandate.State.OPEN:
			continue
		if not mandate.depot_places(sim).any(func(place: int) -> bool:
				return sim.depots.at(place) != null or sim.depots.builder(sim, place) != null or sim.depots.fits(sim, sim.stars[place])):
			withdraw(sim, mandate, "There is nowhere left to build one.")
	var claimed := func(m: Mandate) -> bool:
		return m.kind == Mandate.Kind.SETTLE_STAR and m.state == Mandate.State.OPEN and sim.stars[m.star].rival_claim_known >= 0
	for mandate: Mandate in mandates.filter(claimed):
		var star := sim.stars[mandate.star]
		sim.send_report(day, "Mandate withdrawn: %s. %s has claimed it, and the council won't send settlers into a dispute." % [
				mandate.describe(sim), Rivals._capitalized(sim.rivals.by_id(star.rival_claim_known).name)], "rep", false)
	mandates = mandates.filter(func(m: Mandate) -> bool: return not claimed.call(m))
	for member in councillors:
		if member.project and claimed.call(member.project):
			var star := sim.stars[member.project.star]
			sim.send_report(day, "Councillor %s drops “%s” now that %s has claimed it." % [
					member.name, member.project.describe(sim), sim.rivals.by_id(star.rival_claim_known).name], "rep", false)
			member.project = null


func _check_projects(sim: Simulation, day: int) -> void:
	for member in councillors:
		if member.project == null:
			continue
		member.project.check(sim, false)
		if member.project.state == Mandate.State.MET:
			member.feel(25.0 if member.character == Councillor.Trait.CORRUPT else 15.0)
			sim.send_report(day, "Councillor %s got what they wanted: “%s”. They think better of you." % [
					member.name, member.project.describe(sim)], "rep", false)
			member.project = null


func _review(sim: Simulation, day: int) -> void:
	var review := Review.new()
	review.year = floori(float(day) / Economy.YEAR)
	for mandate in mandates:
		if mandate.state != Mandate.State.OPEN:
			review.settled.append(mandate)
			review.partial[mandate] = 0.0 if mandate.refused else mandate.progress(sim)
	mandates = mandates.filter(func(m: Mandate) -> bool: return m.state == Mandate.State.OPEN)
	_weigh_the_rest(sim, review, day)

	_just_settled.assign(review.settled.filter(
			func(m: Mandate) -> bool: return not _is_about_living_space(m)).map(
			func(m: Mandate) -> Mandate.Kind: return m.kind))

	var total := 0.0
	for member in councillors:
		var score := member.score(review, confidence)
		total += score
		review.votes.append(Review.grade_for(score))
	review.grade = Review.grade_for(total / councillors.size())
	if _grace and review.is_failing():
		review.grade = Review.PASSING
		review.verdict = "The council goes easy on a new Admiral's first review."
	_grace = false
	_update_relationships(review)
	_settle_confidence(sim, review)
	if ending == "":
		drift.apply(sim, day)
		if review.verdict == "":
			review.remark = CouncilVoice.remark(alignment, review.grade)

	if sim.chronicle:
		sim.chronicle.alignments.append([day, alignment])
	if ending == "" and review.year == sim.term_years:
		sim.term_over = true
		review.remark = (review.remark + " The term is over.").strip_edges()
	elif ending == "":
		_give_orders(sim, review)
		if review.year == sim.term_years - 1:
			review.remark += " One year of the term is left."
	reviews.append(review)
	var text := "Review of Year %d: grade %s. Confidence %d → %d." % [review.year,
			Review.GRADES[review.grade], roundi(review.confidence_before), roundi(review.confidence_after)]
	sim.send_report(day, (text + " " + review.verdict + review.remark).strip_edges(),
			"hos" if review.is_failing() else "rep", true)


# The council's orders for the year after a review.
func _give_orders(sim: Simulation, review: Review) -> void:
	var kept := mandates.size()
	_issue_mandates(sim, review.year + 1)
	review.issued.assign(mandates.slice(kept))
	for member in councillors:
		if member.project == null and _rng.next() < 0.5:
			member.project = _new_project(sim, member)


## The player plays on after the end of the term: the council gives the orders it held back.
func go_on(sim: Simulation) -> void:
	_give_orders(sim, reviews.back())
	sim.add_log(sim.now, "The council asks you to stay on, for as long as you like.", "cmd")


# Losses, cost and the state of the home world.
func _weigh_the_rest(sim: Simulation, review: Review, day: int) -> void:
	for note: Array in _rival_notes:
		if note[2]:
			review.add_dove_note(note[0], note[1])
		else:
			review.add_note(note[0], note[1])
	_rival_notes.clear()
	review.conduct = conduct.take(day)
	for act in review.conduct:
		review.notes.append(Conduct.line(act))
	var raids := sim.economy.raids_heard(day - Economy.YEAR, day)
	if raids:
		var sent := raids + sim.economy.deliveries_since(day - Economy.YEAR)
		review.add_note("Raiders took %d of %d shipments" % [raids, sent], -ceilf(15.0 * raids / sent))
	# A priority the council cut shares the blame for the failures it explains.
	var answer := answer_for(review.year)
	review.cuts = answer.cuts.duplicate() if answer else [false, false, false]
	var om_share := 0.5 if review.cuts[Economy.Priority.OM] else 1.0
	var personnel_share := 0.5 if review.cuts[Economy.Priority.PERSONNEL] else 1.0
	var mishaps := sim.roster.captainless_mishaps(day - Economy.YEAR, day)
	var lost := sim.roster.losses(day - Economy.YEAR, day)
	if lost:
		review.add_loss_note("%d ship%s lost without a commanding officer aboard%s" % [lost, "" if lost == 1 else "s",
				"; the council cut Personnel" if personnel_share < 1.0 else ""], -minf(20.0, lost * 10.0) * personnel_share)
	if sim.intel:
		sim.intel.judge(sim, review, day)
	if sim.war:
		sim.war.judge(sim, review, day)
	if sim.diplomacy:
		sim.diplomacy.judge(sim, review, day)
	if sim.credibility:
		sim.credibility.judge(sim, review)
	var beaten := sim.combat.clans_beaten(day - Economy.YEAR, day)
	if beaten:
		review.add_note("%d raider clan%s destroyed" % [beaten, "" if beaten == 1 else "s"], minf(12.0, beaten * 6.0))
	# Those without a captain have been counted already.
	var fallen := (sim.combat.frigates_lost(day - Economy.YEAR, day)
			- sim.roster.battle_losses(day - Economy.YEAR, day))
	if fallen:
		# Losses to a rival the assessment rated Severe or worse count half.
		# So do losses in a war the Admiral dissented from that went the way they warned.
		var excused := 0
		var excused_to: Array[String] = []
		var allowed: Array[Rival] = sim.intel.allowed(day) if sim.intel else []
		var warned: Array[int] = sim.war.excused() if sim.war else []
		var why := ""
		if sim.rivals:
			for rival in sim.rivals.list:
				if not allowed.has(rival) and not warned.has(rival.id):
					continue
				var to_rival := sim.combat.frigates_lost_to(rival.id, day - Economy.YEAR, day)
				if to_rival > 0:
					excused += to_rival
					excused_to.append(rival.name)
		excused = mini(excused, fallen)
		if om_share < 1.0:
			why += "; the council cut O&M"
		if excused > 0:
			why += "; %d to %s count half: %s" % [excused, " and ".join(excused_to),
					"you warned against the war" if not warned.is_empty() else "rated a severe threat"]
		review.add_loss_note("%d frigate%s lost in battle%s" % [fallen, "" if fallen == 1 else "s", why],
				-minf(12.0, (fallen - excused / 2.0) * 4.0) * om_share)
	if mishaps:
		review.add_note("%d mishap%s on ships sent out without a commanding officer%s" % [mishaps, "" if mishaps == 1 else "s",
				"; the council cut Personnel" if personnel_share < 1.0 else ""], -minf(15.0, mishaps * 5.0) * personnel_share)
	if review.cuts[Economy.Priority.PROCUREMENT]:
		review.notes.append("The council cut Procurement: frigate and settlement mandates failed count half")
	review.misreports = sim.readiness.misreports(day - Economy.YEAR, day)
	if review.misreports:
		review.notes.append("Misreported readiness found out %s (−%d, twice that for Hawks)" % [
				"once" if review.misreports == 1 else "%d times" % review.misreports,
				Readiness.misreport_points(review.misreports)])
	var kept := sim.readiness.commitments_settled(Readiness.Kept.MET, day - Economy.YEAR, day)
	if kept:
		review.add_note("%d fix%s delivered as committed" % [kept, "" if kept == 1 else "es"],
				Readiness.kept_points(kept))
	review.broken = sim.readiness.commitments_settled(Readiness.Kept.MISSED, day - Economy.YEAR, day)
	if review.broken:
		review.notes.append("%d fix%s not delivered as committed (−%d, twice that for Industrialists)" % [
				review.broken, "" if review.broken == 1 else "es", Readiness.broken_points(review.broken)])
	if _bailouts:
		review.add_note("The council had to cover the fleet's upkeep", -6.0)
	_bailouts = 0
	match sim.economy.condition:
		Economy.Condition.CRISIS:
			review.add_note("Home is in crisis", -15.0)
		Economy.Condition.SHORTAGES:
			review.add_note("Shortages at home", -8.0)
		Economy.Condition.STRAINED:
			review.add_note("Home is strained", -4.0)
		Economy.Condition.THRIVING:
			review.add_note("Home is thriving", 5.0)


func _update_relationships(review: Review) -> void:
	for member in councillors:
		for mandate in review.settled:
			if mandate.sponsor() == member.faction and not mandate.refused:
				member.feel(5.0 if mandate.state == Mandate.State.MET else -5.0)
		# Patience with an ignored project runs out.
		if member.project and review.year * Economy.YEAR - member.project.issued > Economy.YEAR * 3:
			member.feel(-3.0)


func _settle_confidence(sim: Simulation, review: Review) -> void:
	review.confidence_before = confidence
	var was_on_probation := on_probation()
	confidence = clampf(confidence + Review.CONFIDENCE_CHANGES[review.grade], 0.0, 100.0)
	review.confidence_after = confidence
	_failing_reviews = _failing_reviews + 1 if was_on_probation and review.is_failing() else 0
	if confidence <= 0.0 or _failing_reviews >= RegimeRules.FAILING_REVIEWS[regime()]:
		review.verdict = _relieve(sim)
	elif on_probation() and not was_on_probation:
		review.verdict = "Admiral %s is on probation. %s will end this command." % [admiral,
				"Another failing review" if RegimeRules.FAILING_REVIEWS[regime()] == 1 else "Two failing reviews in a row"]
	elif was_on_probation and not on_probation():
		review.verdict = "Probation is over."


# The Admiral is replaced. The council's opinions start afresh, and unfinished
# mandates get another year. Returns what to tell the player.
func _relieve(sim: Simulation) -> String:
	removals += 1
	if sim.chronicle:
		sim.chronicle.leaves(sim, Chronicle.Left.REMOVED)
	Chronicle.note(sim, Chronicle.Kind.ADMIRAL, "%s %s was removed by the council." % [title(), admiral])
	var text := "Admiral %s is relieved of command." % admiral
	if removals >= MAX_REMOVALS:
		ending = ("The council has removed %d Admirals in a row. It abolishes the office and hands the fleet "
				+ "to someone else.") % MAX_REMOVALS
		return text + " " + ending
	sim.news.post(sim, "removed", null, -1, {"admiral": title() + " " + admiral})
	admiral = _new_name()
	admiral_since = _year(sim)
	confidence = SUCCESSOR_CONFIDENCE
	_failing_reviews = 0
	_grace = true
	for member in councillors:
		member.relationship = Councillor.NEUTRAL
	_start_afresh()
	sim.roster.change_admiral(true)
	if sim.awards:
		sim.awards.start_afresh()
	for mandate in mandates:
		mandate.deadline_year += 1
	return text + " Admiral %s takes over, and you carry on with Confidence at %d." % [
			admiral, SUCCESSOR_CONFIDENCE]


# A new Admiral doesn't answer for what the last one did.
func _start_afresh() -> void:
	conduct.acts.clear()
	refusals.start_afresh()


## Why the Admiral can't retire and name a successor now, or "" if they can.
func retirement_bar(sim: Simulation) -> String:
	if _year(sim) - admiral_since < YEARS_TO_RETIRE:
		return "An Admiral can retire after %d years in office" % YEARS_TO_RETIRE
	if confidence < STARTING_CONFIDENCE:
		return "The council accepts your choice only with Confidence at %d or more" % STARTING_CONFIDENCE
	return "" if not nominees(sim).is_empty() else "Nobody of Commander's rank or above is at Sol"


## Officers who could succeed the Admiral: experienced enough, and at Sol.
func nominees(sim: Simulation) -> Array[Officer]:
	return sim.roster.serving().filter(func(o: Officer) -> bool:
		return o.rank >= Officer.Rank.COMMANDER and (o.status == Officer.Status.IDLE
				or o.status == Officer.Status.COMMAND and Roster.is_open(sim, sim.ships[o.ship])))


## The Admiral retires with honor, and the player carries on as the officer they chose.
func retire(sim: Simulation, successor: Officer) -> void:
	if sim.is_over() or retirement_bar(sim) != "" or not nominees(sim).has(successor):
		return
	sim.add_log(sim.now, "Admiral %s retires with honor. %s becomes Admiral." % [admiral, successor.titled_name()], "cmd")
	sim.chronicle.leaves(sim, Chronicle.Left.RETIRED)
	Chronicle.note(sim, Chronicle.Kind.ADMIRAL, "%s %s retired with honor." % [title(), admiral])
	sim.roster.leave_service(sim, successor)
	admiral = successor.name
	admiral_since = _year(sim)
	confidence = NOMINEE_CONFIDENCE
	removals = 0
	_failing_reviews = 0
	_grace = true
	_start_afresh()
	sim.roster.change_admiral(false)
	if sim.awards:
		sim.awards.start_afresh()
	for mandate in mandates:
		mandate.deadline_year += 1


# ---------- Choosing mandates ----------

func _issue_mandates(sim: Simulation, for_year: int) -> void:
	var colonies := sim.economy.known_colonies(sim.now).size()
	var wanted := 2 if colonies == 0 else 3 if colonies < 4 else 4
	while mandates.size() < wanted:
		var options := _options(sim, for_year)
		# There is always one about living space, if one can be found.
		if not mandates.any(_is_about_living_space):
			var housing := options.filter(func(o: Array) -> bool: return _is_about_living_space(o[0]))
			if not housing.is_empty():
				options = housing
		if options.is_empty() and _just_settled.is_empty():
			return
		if options.is_empty():
			# Nothing new to ask for, so ask for the same again.
			_just_settled.clear()
			continue
		var mandate := _pick(options)
		mandate.start(sim)
		mandates.append(mandate)
		if mandate.kind == Mandate.Kind.FLEET_REVIEW:
			_last_fleet_review = for_year


static func _is_about_living_space(mandate: Mandate) -> bool:
	return mandate.type_name() == "Living space"


func _pick(options: Array) -> Mandate:
	var total := 0.0
	for option: Array in options:
		total += option[1]
	var roll := _rng.next() * total
	for option: Array in options:
		roll -= option[1]
		if roll <= 0.0:
			return option[0]
	return options.back()[0]


# Every mandate that makes sense now, as [mandate, how much the council wants it].
# Each has a deadline that can be met.
func _options(sim: Simulation, for_year: int) -> Array:
	var economy := sim.economy
	var result := []
	var add := func(mandate: Mandate, need: float, days: float) -> void:
		if (days == INF or mandate.kind in _just_settled or refusals.rests(mandate.kind, sim.now)
				or mandates.any(func(m: Mandate) -> bool: return m.kind == mandate.kind)):
			return
		mandate.deadline_year = _deadline(sim, for_year, days)
		# In the last year of the term, nothing that would outlast it.
		if for_year == sim.term_years and mandate.deadline_year > for_year:
			return
		if mandate.kind == Mandate.Kind.SETTLE_WORLD or mandate.deadline_year - for_year < LONGEST_MANDATE:
			if seats(mandate.sponsor()) > 0:
				result.append([mandate, need * (0.4 + seats(mandate.sponsor()) * 0.3)])
	var short_of_materials := economy.materials_ratio(sim.now) < 1.0
	var raids := economy.raids_heard(sim.now - Economy.YEAR, sim.now)

	add.call(Mandate.new(Mandate.Kind.SETTLE_WORLD), 5.0 if economy.room_ratio(sim.now) < 1.0 else 3.0,
			_days_to_settle(sim, false))
	if sim.stars.any(func(s: StarSystem) -> bool: return _is_site(sim, s) and s.resources == "exotic"):
		add.call(Mandate.new(Mandate.Kind.SETTLE_RICH), 4.0 if short_of_materials else 2.0, _days_to_settle(sim, true))
	_add_survey_options(sim, for_year, add)
	_add_colony_options(sim, raids, add)

	var output := 0.0
	for colony in economy.known_colonies(sim.now):
		output += colony.last_known(sim.now).output
	if output >= 2.0:
		# A little over a year's output in up to two years, as cargo transports take a while.
		add.call(Mandate.new(Mandate.Kind.DELIVER, -1, roundf(output)), 4.0 if short_of_materials else 2.0,
				Economy.YEAR * 1.2)
	if raids:
		add.call(Mandate.new(Mandate.Kind.SAFE_SHIPPING, -1, 0 if raids == 1 else raids), 1.5 + raids * 0.5, 1.0)
	if raids and sim.raiders.any(func(r: Raider) -> bool: return r.is_known()) and Mandate.frigates(sim) >= 2:
		# Finding one takes a while.
		add.call(Mandate.new(Mandate.Kind.DESTROY_CLAN), 1.0 + raids * 0.5, Economy.YEAR * 1.5)
	if economy.upkeep_ahead(sim) + 4.0 < economy.budget * 0.8:
		add.call(Mandate.new(Mandate.Kind.FRIGATES, -1, Mandate.own_frigates(sim) + 1), 1.5 + raids * 0.5,
				_days_to_build(sim, "frigate"))
	_add_hawk_options(sim, for_year, add)
	if sim.fuel and sim.depots:
		_add_fuel_options(sim, add)
	return result


# A mine at a rich belt, a depot far from fuel, and a year's iridium in store.
func _add_fuel_options(sim: Simulation, add: Callable) -> void:
	var fuel := sim.fuel
	var short := fuel.is_short(sim)
	if Fuel.known_mines(sim) < MOST_MINES_ASKED:
		var nearest := INF
		for star in Fuel.free_belts(sim):
			if sim.economy.hub_jumps[star.id] <= Economy.REACH:
				nearest = minf(nearest, _trip_days(sim, star))
		if nearest < INF:
			add.call(Mandate.new(Mandate.Kind.FUEL_MINE), 4.0 if short else 2.0 if fuel.years_left(sim, true) < INF else 1.0,
					nearest + _days_for_colony_ship(sim))
	if sim.depots.list.size() < MOST_DEPOTS_ASKED:
		var depot := _depot_wanted(sim)
		if depot:
			var carrier := fuel.carrier(sim)
			var days := Depots.BUILD_DAYS + _trip_days(sim, sim.stars[depot.star]) + _days_to_save(sim, Depots.COST)
			# With none free, a cargo transport has to come home first, or be built.
			add.call(depot, 1.5, days + (0.0 if carrier else sim.economy.build_days("cargo") + _trip_days(sim, sim.stars[depot.star])))
	# Only once a year's use can be told.
	if sim.now - fuel.began >= Economy.YEAR:
		var goal := ceilf(maxf(fuel.used_in_year(sim), Fuel.SOL_IRIDIUM[sim.era.name]))
		if fuel.iridium < goal:
			# Half of what Sol makes can be put by.
			add.call(Mandate.new(Mandate.Kind.FUEL_RESERVE, -1, goal), 2.0 if short else 1.0,
					(goal - maxf(0.0, fuel.iridium)) / (Fuel.SOL_IRIDIUM[sim.era.name] * 0.5) * Economy.YEAR)


# Where the council would have a depot: near a rival for the Hawks, or by a colony far from fuel for the
# Industrialists, whichever is further from fuel. Null if there is nowhere.
func _depot_wanted(sim: Simulation) -> Mandate:
	var sources: Array[int] = [0]
	for star in sim.stars:
		# One being built will do.
		if star.id != 0 and (Fuel.is_known_source(sim, star.id) or sim.depots.at(star.id) or sim.depots.builder(sim, star.id)):
			sources.append(star.id)
	var gap := sim.count_hops(sources)
	var best: Mandate
	for colony in sim.economy.known_colonies(sim.now):
		var star := colony.star.id
		if gap[star] < DEPOT_GAP or gap[star] >= Simulation.UNREACHABLE or best and gap[star] <= gap[best.star]:
			continue
		var mandate := Mandate.new(Mandate.Kind.FUEL_DEPOT, star)
		if not mandate.depot_places(sim).any(func(place: int) -> bool: return sim.depots.fits(sim, sim.stars[place])):
			continue
		for rival in sim.rivals.list:
			if rival.reach[star] <= DEPOT_NEAR_RIVAL:
				mandate.rival_id = rival.id
		best = mandate
	return best


# A review of the fleet, a readiness standard, a squadron drill and a red line.
func _add_hawk_options(sim: Simulation, for_year: int, add: Callable) -> void:
	var frigates := Mandate.frigates(sim)
	var gap := 1 if regime() == Regime.MARTIAL_HEGEMONY else FLEET_REVIEW_GAP
	if frigates >= 2 and for_year - _last_fleet_review >= gap:
		var review := Mandate.new(Mandate.Kind.FLEET_REVIEW, -1, maxi(2, ceili(frigates / 2.0)))
		# Six to nine months out, or long enough to bring them home.
		review.due_day = sim.now + maxf(180.0 + (for_year * 37) % 90, _days_to_gather(sim, int(review.goal)) + 30.0)
		add.call(review, 1.5, review.due_day - sim.now)
	var last := sim.readiness.latest() if sim.readiness else null
	if last and _has_unready_frigate(sim, last):
		add.call(Mandate.new(Mandate.Kind.READINESS), 2.0, Economy.YEAR * 0.6)
	if frigates >= Combat.SQUADRON_SIZE:
		var drill := Mandate.new(Mandate.Kind.DRILL, -1, DRILL_DAYS)
		if frigates >= Combat.SQUADRON_SIZE * Combat.GROUP_SIZE:
			drill.level = Combat.Level.GROUP
		# Formations are put together at Sol, so the frigates have to get there first.
		var gather := _days_to_gather(sim, Combat.SQUADRON_SIZE * (1 if drill.level == Combat.Level.SQUADRON else Combat.GROUP_SIZE))
		add.call(drill, 1.5, gather + DRILL_DAYS + 30.0)
	if sim.credibility and sim.rivals and not sim.rivals.list.is_empty():
		var star := -1
		var rival: Rival = null
		for colony in sim.economy.known_colonies(sim.now):
			if not sim.credibility.can_declare(sim, colony.star.id):
				continue
			for other in sim.rivals.list:
				if (other.reach[colony.star.id] <= RED_LINE_JUMPS and (sim.diplomacy == null or sim.diplomacy.treaty_with(other) == null)
						and (rival == null or other.reach[colony.star.id] < rival.reach[star])):
					star = colony.star.id
					rival = other
		_add_basing_option(sim, add)
		if rival:
			var line := Mandate.new(Mandate.Kind.RED_LINE, star)
			line.rival_id = rival.id
			line.due_day = sim.now + Mandate.RED_LINE_DAYS
			add.call(line, 2.0, Economy.YEAR * 0.7)


# Days to bring the frigates nearest Sol home, as many as asked: the courier out and the trip
# back, by where headquarters last heard they were. INF if there aren't that many.
func _days_to_gather(sim: Simulation, count: int) -> float:
	var days: Array[float] = []
	for ship in sim.ships:
		if ship.role == "frigate" and not ship.gone and not ship.laid_up:
			var at := sim.last_known(ship).state.star
			days.append(0.0 if at == 0 else _trip_days(sim, sim.stars[at]))
	days.sort()
	return days[count - 1] if days.size() >= count else INF


# A forward shipyard at the Colony-stage world nearest a rival, if there is none there yet and
# fewer than two in all: a year to build, the news back, and the wait for the money.
func _add_basing_option(sim: Simulation, add: Callable) -> void:
	var eco := sim.economy
	if eco.shipyards.size() >= MOST_SHIPYARDS_ASKED:
		return
	var best := -1
	var gap := Simulation.UNREACHABLE
	for colony in eco.known_colonies(sim.now):
		var star := colony.star.id
		if colony.last_known(sim.now).stage < Colony.Stage.COLONY or eco.shipyards.has(star):
			continue
		if sim.rivals.shipyard_barred_until(star, sim.now) >= 0.0:
			continue
		for rival in sim.rivals.list:
			if rival.reach[star] < gap:
				gap = rival.reach[star]
				best = star
	if best < 0:
		return
	var days: float = Economy.SHIPYARD_DAYS + sim.courier_delay(best, 0.0) + _days_to_save(sim, Economy.SHIPYARD_COST)
	add.call(Mandate.new(Mandate.Kind.BASING, best), 1.5, days)


func _has_unready_frigate(sim: Simulation, report: Readiness.Report) -> bool:
	for entry in report.entries:
		if entry.is_formation():
			continue
		var ship := sim.ships[entry.ship]
		if ship.role == "frigate" and not ship.laid_up and not ship.gone:
			var rating := entry.reported if entry.reported > 0 else entry.staff_overall()
			if rating > Mandate.READINESS_RATING and rating != Readiness.IN_YARD:
				return true
	return false


## An approved readiness report counts toward the readiness mandate, if one was issued before it.
func report_approved(sim: Simulation, report: Readiness.Report) -> void:
	for mandate in mandates:
		if report.day > mandate.issued:
			mandate.count_report(sim, report)


func _add_colony_options(sim: Simulation, raids: int, add: Callable) -> void:
	var new_frigate := 0.0 if _has_free_frigate(sim) else _days_to_build(sim, "frigate")
	var raiders_about := sim.raiders.any(func(r: Raider) -> bool: return r.is_known())
	for colony in sim.economy.known_colonies(sim.now):
		var known := colony.last_known(sim.now)
		var trip := _trip_days(sim, colony.star)
		if known.stage < Colony.Stage.COLONY:
			add.call(Mandate.new(Mandate.Kind.GROW, colony.star.id, known.stage + 1), 2.0, _days_to_grow(colony, known))
		if raiders_about and not Mandate.is_guarded(sim, colony.star.id):
			add.call(Mandate.new(Mandate.Kind.GUARD, colony.star.id), 1.0 + raids * 0.5, new_frigate + trip)
		if known.unrest >= 25.0 and not sim.economy.is_overstretched(colony):
			add.call(Mandate.new(Mandate.Kind.CALM, colony.star.id), 4.0,
					trip * 2.0 + (known.unrest - 10.0) / 30.0 * Economy.YEAR)


func _add_survey_options(sim: Simulation, for_year: int, add: Callable) -> void:
	var left := sim.stars.filter(func(s: StarSystem) -> bool:
		return not s.survey_known and sim.hops[s.id] < Simulation.UNREACHABLE)
	if left.size() < 2:
		return
	left.sort_custom(func(a: StarSystem, b: StarSystem) -> bool:
		return [sim.hops[a.id], a.id] < [sim.hops[b.id], b.id])
	var scouts := sim.ships.filter(func(s: Ship) -> bool: return s.role == "survey" and not s.laid_up and not s.gone).size()
	# As many as fit in the year, or a few over a longer time.
	var count := 0
	var days := 0.0
	var travel := 0.0
	for star: StarSystem in left.slice(0, 10):
		travel += (sim.crossing_days(star.id) + Simulation.JUMP_DAYS) * 2.0 / maxi(1, scouts)
		var total := (sim.crossing_days(0) + travel + sim.courier_delay(star.id, 0.0)
				+ (0.0 if scouts else float(Economy.SHIP_TYPES.survey.days)))
		if count >= 3 and _deadline(sim, for_year, total) > for_year:
			break
		count += 1
		days = total
	add.call(Mandate.new(Mandate.Kind.SURVEY_COUNT, -1, count), 0.5 + 4.0 * left.size() / sim.stars.size(), days)
	var claimed := left.filter(func(s: StarSystem) -> bool:
		return s.claim != "" and sim.hops[s.id] <= Economy.REACH + 1)
	if not claimed.is_empty():
		var star: StarSystem = claimed[_rng.index(claimed.size())]
		# The council's best guess is where people still live, the nearest first.
		var lost := sim.lost_colonies.nearest_unfound(sim) if sim.lost_colonies else null
		if lost and claimed.has(sim.stars[lost.star]):
			star = sim.stars[lost.star]
		add.call(Mandate.new(Mandate.Kind.SURVEY_STAR, star.id), 1.5, _trip_days(sim, star) * 1.3)


# The year whose review leaves enough time.
func _deadline(sim: Simulation, for_year: int, days: float) -> int:
	var slack := PROBATION_SLACK if on_probation() else SLACK
	return maxi(for_year, ceili((sim.now + days * slack) / Economy.YEAR))


# Days for a ship to get there from Sol and for the news to come back.
func _trip_days(sim: Simulation, star: StarSystem) -> float:
	return (sim.crossing_days(0) + sim.hops[star.id] * Simulation.JUMP_DAYS + sim.crossing_days(star.id)
			+ sim.courier_delay(star.id, 0.0))


# A surveyed system within reach that nobody has settled.
func _is_site(sim: Simulation, star: StarSystem) -> bool:
	return (star.id != 0 and star.survey_known and not star.outpost_known and star.main_body != null
			and (sim.lost_colonies == null or sim.lost_colonies.known_at(star.id) == null)
			and star.rival < 0 and star.rival_claim_known < 0 and sim.economy.hub_jumps[star.id] <= Economy.REACH)


# Days to found a colony on a livable world, or on one with exotic resources.
func _days_to_settle(sim: Simulation, exotic: bool) -> float:
	var nearest := INF
	for star in sim.stars:
		if _is_site(sim, star) and (star.resources == "exotic" if exotic else star.world != "none"):
			nearest = minf(nearest, _trip_days(sim, star))
	if nearest == INF:
		# Somewhere has to be found first: allow for surveys and then the trip itself.
		var near := sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and sim.hops[s.id] <= 2)
		nearest = 0.0
		for star: StarSystem in near:
			nearest += _trip_days(sim, star) * 2.0 / near.size()
	return nearest + _days_for_colony_ship(sim)


# Days until a colony ship is ready for one more settlement mandate. Each needs one of its own.
func _days_for_colony_ship(sim: Simulation) -> float:
	var ready := sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "colony" and not s.gone and not s.laid_up and s.ordered_star < 0).size()
	var promised := mandates.filter(func(m: Mandate) -> bool:
		return m.kind in [Mandate.Kind.SETTLE_WORLD, Mandate.Kind.SETTLE_RICH, Mandate.Kind.FUEL_MINE]).size()
	return 0.0 if ready > promised else _days_to_build(sim, "colony") + sim.economy.build_days("colony") * (promised - ready)


# Days until a new ship could be ready, with the wait for the money.
func _days_to_build(sim: Simulation, role: String) -> float:
	return sim.economy.build_days(role) + _days_to_save(sim, sim.economy.cost(role))


# Days until there is money for something new on top of what the council has already asked
# for: none if the building funds cover it all, otherwise the years of saving it takes.
func _days_to_save(sim: Simulation, cost: float) -> float:
	var eco := sim.economy
	var short := cost + _money_promised(sim) + eco.shortfall - eco.funds
	if short <= 0.0:
		return 0.0
	# A year brings the Procurement money and whatever O&M money is left over.
	var yearly := eco.budget * eco.split[Economy.Priority.PROCUREMENT] / 100.0 + eco.om_funds
	return float(Economy.YEAR * clampi(ceili(short / maxf(yearly, 1.0)), 1, LONGEST_MANDATE))


# What the ships and the shipyard that open mandates call for would still cost to order.
func _money_promised(sim: Simulation) -> float:
	var eco := sim.economy
	var being_built := {"colony": 0, "frigate": 0, "envoy": 0}
	for order in eco.construction:
		if being_built.has(order.role):
			being_built[order.role] += 1
	var settlers := 0
	var guards := 0
	var frigates := 0
	var total := 0.0
	for mandate in mandates:
		if mandate.state != Mandate.State.OPEN:
			continue
		match mandate.kind:
			Mandate.Kind.SETTLE_WORLD, Mandate.Kind.SETTLE_RICH, Mandate.Kind.FUEL_MINE:
				settlers += 1
			Mandate.Kind.FUEL_DEPOT:
				var begun := mandate.depot_places(sim).any(func(place: int) -> bool:
					return sim.depots.at(place) != null or sim.depots.builder(sim, place) != null)
				total += 0.0 if begun else Depots.COST
			Mandate.Kind.GUARD:
				guards += int(not Mandate.is_guarded(sim, mandate.star) and not _has_free_frigate(sim))
			Mandate.Kind.FRIGATES:
				frigates = int(mandate.goal) - Mandate.own_frigates(sim)
			Mandate.Kind.ENVOY_SHIP:
				total += eco.cost("envoy") * maxi(0, 1 - Mandate.envoy_ships(sim) - being_built.envoy)
			Mandate.Kind.BASING:
				total += 0.0 if eco.shipyards.has(mandate.star) else Economy.SHIPYARD_COST
	var colony_ships := sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "colony" and not s.gone and not s.laid_up).size()
	total += eco.cost("colony") * maxi(0, settlers - colony_ships - being_built.colony)
	# A frigate built to make up the numbers can stand guard too.
	total += eco.cost("frigate") * maxi(0, maxi(guards, frigates) - being_built.frigate)
	return total


# A frigate with nothing to do: at home or somewhere without a colony, and not escorting.
func _has_free_frigate(sim: Simulation) -> bool:
	return sim.ships.any(func(s: Ship) -> bool:
		if s.role != "frigate" or s.laid_up or s.gone or s.ordered_duty or s.ordered_hunting or s.ordered_leader >= 0 or s.ordered_star > 0:
			return false
		return sim.economy.colony_at(sim.last_known(s).state.star) == null)


func _days_to_grow(colony: Colony, known: Colony.Snapshot) -> float:
	var target := Colony.STAGE_POPULATION[known.stage + 1]
	if colony.body.capacity * 1e6 < target * 1.5:
		return INF
	var rate: float = Economy.GROWTH_PER_YEAR * Economy.WORLD_GROWTH[colony.body.world]
	return log(target / known.population) / rate * Economy.YEAR * 1.15 + colony.news_delay


# ---------- Councillors' own projects ----------

func _new_project(sim: Simulation, member: Councillor) -> Mandate:
	var options: Array[Mandate] = []
	match member.faction:
		Councillor.Faction.HAWKS:
			options.append(Mandate.new(Mandate.Kind.FRIGATES, -1, Mandate.own_frigates(sim) + 2 + _rng.index(2)))
			for colony in sim.economy.known_colonies(sim.now):
				if not Mandate.is_guarded(sim, colony.star.id):
					options.append(Mandate.new(Mandate.Kind.GUARD, colony.star.id))
		Councillor.Faction.DOVES:
			for star in sim.stars:
				if star.claim and not star.survey_known and sim.hops[star.id] < Simulation.UNREACHABLE:
					options.append(Mandate.new(Mandate.Kind.SURVEY_STAR, star.id))
				elif _is_site(sim, star) and star.world == "good":
					options.append(Mandate.new(Mandate.Kind.SETTLE_STAR, star.id))
		Councillor.Faction.INDUSTRIALISTS:
			options.append(Mandate.new(Mandate.Kind.DELIVER, -1, 10.0 + 5.0 * _rng.index(4)))
			for star in sim.stars:
				if _is_site(sim, star) and star.resources == "exotic":
					options.append(Mandate.new(Mandate.Kind.SETTLE_STAR, star.id))
	options = options.filter(func(option: Mandate) -> bool:
		return not councillors.any(func(c: Councillor) -> bool:
			return c.project != null and c.project.is_same_as(option)))
	if options.is_empty():
		return null
	var project := options[_rng.index(options.size())]
	project.start(sim)
	return project


# Last names are never repeated, so people can't be mixed up.
func _new_name() -> String:
	var first := FIRST_NAMES[_rng.index(FIRST_NAMES.size())]
	var last := LAST_NAMES[_rng.index(LAST_NAMES.size())]
	while _names_used.has(last):
		last = LAST_NAMES[_rng.index(LAST_NAMES.size())]
	_names_used[last] = true
	return "%s %s" % [first, last]
