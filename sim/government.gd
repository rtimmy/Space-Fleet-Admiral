class_name Government
extends RefCounted
## The player's employer. A council of seven issues mandates, reviews each year and
## gains or loses Confidence in the Admiral, who is the player. It knows only what headquarters knows.

const SEATS := 7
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


func _init(sim: Simulation) -> void:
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
	_issue_mandates(sim, 1)


func on_probation() -> bool:
	return confidence < PROBATION


func seats(faction: Councillor.Faction) -> int:
	return councillors.filter(func(c: Councillor) -> bool: return c.faction == faction).size()


func can_brief(sim: Simulation) -> bool:
	return ending == "" and _last_briefing_year < _year(sim)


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
	for mandate in mandates:
		if mandate.state != Mandate.State.OPEN:
			continue
		mandate.check(sim, review_due and mandate.deadline_year * Economy.YEAR <= day)
		if mandate.state != Mandate.State.OPEN and not review_due:
			var met := mandate.state == Mandate.State.MET
			sim.send_report(day, "Mandate %s: %s." % ["met" if met else "failed", mandate.describe(sim)],
					"rep" if met else "hos", not met)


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
			review.partial[mandate] = mandate.progress(sim)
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
		var kept := mandates.size()
		_issue_mandates(sim, review.year + 1)
		review.issued.assign(mandates.slice(kept))
		for member in councillors:
			if member.project == null and _rng.next() < 0.5:
				member.project = _new_project(sim, member)
	reviews.append(review)
	var text := "Review of Year %d: grade %s. Confidence %d → %d." % [review.year,
			Review.GRADES[review.grade], roundi(review.confidence_before), roundi(review.confidence_after)]
	sim.send_report(day, (text + " " + review.verdict).strip_edges(),
			"hos" if review.is_failing() else "rep", true)


# Losses, cost and the state of the home world.
func _weigh_the_rest(sim: Simulation, review: Review, day: int) -> void:
	var raids := sim.economy.raids_heard(day - Economy.YEAR, day)
	if raids:
		var sent := raids + sim.economy.deliveries_since(day - Economy.YEAR)
		review.add_note("Raiders took %d of %d shipments" % [raids, sent], -ceilf(15.0 * raids / sent))
	var mishaps := sim.roster.captainless_mishaps(day - Economy.YEAR, day)
	var lost := sim.roster.losses(day - Economy.YEAR, day)
	if lost:
		review.add_note("%d ship%s lost without a captain aboard" % [lost, "" if lost == 1 else "s"], -minf(20.0, lost * 10.0))
	var beaten := sim.combat.clans_beaten(day - Economy.YEAR, day)
	if beaten:
		review.add_note("%d raider clan%s destroyed" % [beaten, "" if beaten == 1 else "s"], minf(12.0, beaten * 6.0))
	# Those without a captain have been counted already.
	var fallen := (sim.combat.frigates_lost(day - Economy.YEAR, day)
			- sim.roster.battle_losses(day - Economy.YEAR, day))
	if fallen:
		review.add_note("%d frigate%s lost in battle" % [fallen, "" if fallen == 1 else "s"], -minf(12.0, fallen * 4.0))
	if mishaps:
		review.add_note("%d mishap%s on ships sent out without a captain" % [mishaps, "" if mishaps == 1 else "s"],
				-minf(15.0, mishaps * 5.0))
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
			if mandate.sponsor() == member.faction:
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
	if confidence <= 0.0 or _failing_reviews >= 2:
		review.verdict = _relieve(sim)
	elif on_probation() and not was_on_probation:
		review.verdict = "Admiral %s is on probation. Two failing reviews in a row will end this command." % admiral
	elif was_on_probation and not on_probation():
		review.verdict = "Probation is over."


# The Admiral is replaced. The council's opinions start afresh, and unfinished
# mandates get another year. Returns what to tell the player.
func _relieve(sim: Simulation) -> String:
	removals += 1
	var text := "Admiral %s is relieved of command." % admiral
	if removals >= MAX_REMOVALS:
		ending = ("The council has removed %d Admirals in a row. It abolishes the office and hands the fleet "
				+ "to someone else.") % MAX_REMOVALS
		return text + " " + ending
	admiral = _new_name()
	admiral_since = _year(sim)
	confidence = SUCCESSOR_CONFIDENCE
	_failing_reviews = 0
	_grace = true
	for member in councillors:
		member.relationship = Councillor.NEUTRAL
	sim.roster.change_admiral(true)
	for mandate in mandates:
		mandate.deadline_year += 1
	return text + " Admiral %s takes over, and you carry on with Confidence at %d." % [
			admiral, SUCCESSOR_CONFIDENCE]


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
	if ending or retirement_bar(sim) != "" or not nominees(sim).has(successor):
		return
	sim.add_log(sim.now, "Admiral %s retires with honor. %s becomes Admiral." % [admiral, successor.titled_name()], "cmd")
	sim.roster.leave_service(sim, successor)
	admiral = successor.name
	admiral_since = _year(sim)
	confidence = NOMINEE_CONFIDENCE
	removals = 0
	_failing_reviews = 0
	_grace = true
	sim.roster.change_admiral(false)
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
		if (days == INF or mandate.kind in _just_settled
				or mandates.any(func(m: Mandate) -> bool: return m.kind == mandate.kind)):
			return
		mandate.deadline_year = _deadline(sim, for_year, days)
		if mandate.kind == Mandate.Kind.SETTLE_WORLD or mandate.deadline_year - for_year < LONGEST_MANDATE:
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
		# A little over a year's output in up to two years, as freighters take a while.
		add.call(Mandate.new(Mandate.Kind.DELIVER, -1, roundf(output)), 4.0 if short_of_materials else 2.0,
				Economy.YEAR * 1.2)
	if raids:
		add.call(Mandate.new(Mandate.Kind.SAFE_SHIPPING, -1, 0 if raids == 1 else raids), 1.5 + raids * 0.5, 1.0)
	if raids and sim.raiders.any(func(r: Raider) -> bool: return r.is_known()) and Mandate.frigates(sim) >= 2:
		# Finding one takes a while.
		add.call(Mandate.new(Mandate.Kind.DESTROY_CLAN), 1.0 + raids * 0.5, Economy.YEAR * 1.5)
	if economy.upkeep_ahead(sim) + 4.0 < economy.budget * 0.8:
		add.call(Mandate.new(Mandate.Kind.FRIGATES, -1, Mandate.frigates(sim) + 1), 1.5 + raids * 0.5,
				_days_to_build(sim, "frigate"))
	return result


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
			and sim.economy.hub_jumps[star.id] <= Economy.REACH)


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
	# Each settlement mandate needs a colony ship of its own.
	var ready := sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "colony" and not s.gone and not s.laid_up and s.ordered_star < 0).size()
	var promised := mandates.filter(func(m: Mandate) -> bool:
		return m.kind in [Mandate.Kind.SETTLE_WORLD, Mandate.Kind.SETTLE_RICH]).size()
	if ready <= promised:
		nearest += _days_to_build(sim, "colony") * (promised - ready + 1)
	return nearest


# Days until a new ship could be ready. Short of funds means waiting for next year's budget.
func _days_to_build(sim: Simulation, role: String) -> float:
	return Economy.SHIP_TYPES[role].days + (0.0 if sim.economy.can_build(role) else float(Economy.YEAR))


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
			options.append(Mandate.new(Mandate.Kind.FRIGATES, -1, Mandate.frigates(sim) + 2 + _rng.index(2)))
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
