class_name FirstTimes
extends RefCounted
## What the Chief of Staff explains to a new Admiral once, the first time it matters: mandates, officers,
## recruits, tours, careers and the yearly review. The first steps teach the rest (see FirstSteps).
##
## Like the steps, each is worked out from what headquarters knows. Which ones the player has been told is
## kept with the saved game's view.

enum Topic { MANDATES, OFFICERS, REVIEW, TOURS, CAREERS, RECRUITS }

const NAMES: Array[String] = ["Mandates", "Commanding officers", "The yearly review", "Tours", "Careers", "Recruits"]
## These can't wait for a pause in the first steps.
const PRESSING: Array[Topic] = [Topic.OFFICERS, Topic.REVIEW]
## Days before the first review that it is explained.
const REVIEW_NOTICE := 60
## Recruits are explained from this day on, so as not to come straight after the mandates.
const RECRUITS_FROM := 30


## The topic to explain now, or -1. One that is being read stays until the player is done with it or it
## no longer applies. With busy, the first steps have something for the player to do,
## and in the first year the rest waits for that.
static func choose(sim: Simulation, told: Array[int], reading: int, busy: bool) -> int:
	if sim.is_over():
		return -1
	if reading >= 0 and reading not in told and lesson(sim, reading as Topic):
		return reading
	for topic: Topic in Topic.values():
		if topic not in told and (not busy or sim.now > Economy.YEAR or topic in PRESSING) and lesson(sim, topic):
			return topic
	return -1


## What there is to say about a topic, or null if it hasn't come up.
static func lesson(sim: Simulation, topic: Topic) -> FirstSteps.Lesson:
	var made: FirstSteps.Lesson
	match topic:
		Topic.MANDATES: made = _mandates(sim)
		Topic.OFFICERS: made = _officers(sim)
		Topic.REVIEW: made = _review(sim)
		Topic.TOURS: made = _tours(sim)
		Topic.CAREERS: made = _careers(sim)
		Topic.RECRUITS: made = _recruits(sim)
	if made:
		made.topic = topic
		made.action = "Show me"
	return made


# While the first survey ship is away there is time to look at what the council wants.
static func _mandates(sim: Simulation) -> FirstSteps.Lesson:
	var open := sim.government.mandates.filter(func(m: Mandate) -> bool: return m.state == Mandate.State.OPEN)
	var is_under_way := sim.ships.any(func(s: Ship) -> bool: return s.role == "survey" and not s.gone and s.ordered_star > 0)
	if open.is_empty() or not (is_under_way or sim.now > REVIEW_NOTICE):
		return null
	var first: Mandate = open[0]
	for mandate: Mandate in open:
		if mandate.deadline_year and (first.deadline_year == 0 or mandate.deadline_year < first.deadline_year):
			first = mandate
	var made := FirstSteps.Lesson.new()
	made.target = first
	made.text = "While we wait: the council judges you by its mandates. " if sim.now < REVIEW_NOTICE else "The council judges you by its mandates. "
	made.text += "One of them is “%s”" % first.describe(sim)
	if first.deadline_year:
		made.text += ", due by the review at the end of Year %d" % first.deadline_year
	made.text += ". Only what we have heard of counts, so leave time for the news to get home. %s shows them all." % KeyBindings.label(KeyBindings.Action.FOLD)
	return made


static func _officers(sim: Simulation) -> FirstSteps.Lesson:
	for ship in sim.ships:
		if ship.captain >= 0 or not Roster.is_open(sim, ship):
			continue
		var made := FirstSteps.Lesson.new()
		made.target = ship
		made.text = "%s is at Sol without a commanding officer. " % ship.name
		var best := sim.roster.best_for(ship, Officer.Status.IDLE)
		if best:
			made.text += "Pick one on the ship's card. %s counts most on this ship, and of those waiting %s suits it best: %s. " % [
					Officer.SKILL_NAMES[Officer.ROLE_SKILLS[ship.role][0]], best.titled_name(), Officer.FIT_NAMES[best.fit(ship.role, true)].to_lower()]
		elif sim.roster.can_recruit(sim):
			made.target = "candidates"
			made.text += "Nobody is waiting for a ship, so take on one of the candidates in the Officers tab, and then give them this one. "
		else:
			made.target = "officers"
			made.text += "Nobody is waiting for a ship, and we can take on no one now. "
		made.text += "It can leave under its first officer, but that is a gamble"
		made.text += ", and those who could have led it will resent it." if not sim.roster.who_would_resent(ship).is_empty() else "."
		return made
	return null


static func _review(sim: Simulation) -> FirstSteps.Lesson:
	if not sim.government.reviews.is_empty() or sim.now < Economy.YEAR - REVIEW_NOTICE:
		return null
	var made := FirstSteps.Lesson.new()
	made.target = "council"
	var failures: int = RegimeRules.FAILING_REVIEWS[sim.government.regime()]
	made.text = ("The council's first review is on Day %d. It weighs the mandates that were met or failed, and the year's losses and raids. "
			+ "The grade moves its Confidence in you, now %d. Below %d you are on probation, and then %s will cost you your command. "
			+ "They go easy on a new Admiral's first review.") % [Economy.YEAR, roundi(sim.government.confidence),
					roundi(sim.government.probation_line()), "one failing review" if failures == 1 else "%s failing reviews in a row" % ("two" if failures == 2 else str(failures))]
	return made


static func _tours(sim: Simulation) -> FirstSteps.Lesson:
	# Those who have left it to the staff know about tours.
	if sim.standing.tours != StandingOrders.Tours.ASK:
		return null
	for officer in sim.roster.serving():
		if not officer.is_overdue(sim.now):
			continue
		var ship := sim.ships[officer.ship]
		var made := FirstSteps.Lesson.new()
		made.target = officer
		made.text = ("%s has had %s for %d years, and that is a full tour. Longer on one ship and they worry about promotion, and think less of you. "
				% [officer.titled_name(), ship.name, Roster.TOUR_YEARS])
		made.text += "The ship is at Sol, so you can give it to someone else now. " if Roster.is_open(sim, ship) else "Officers change at Sol, so call the ship home when you can spare it. "
		made.text += "My staff can see to this by themselves: “Standing orders” is at the top."
		return made
	return null


static func _careers(sim: Simulation) -> FirstSteps.Lesson:
	var made := FirstSteps.Lesson.new()
	for officer in sim.roster.serving():
		if sim.roster.promotion_bar(sim, officer) == "":
			made.target = officer
			made.text = ("%s has the command time and the course behind them for a promotion. It makes them better on any ship, and they will think more of you. "
					+ "But posts are few, and anyone who qualifies too and has served longer will feel passed over.") % officer.titled_name()
			return made
	# A ship that waits for an officer comes before any course.
	if sim.ships.any(func(s: Ship) -> bool: return s.captain < 0 and Roster.is_open(sim, s)):
		return null
	for officer in sim.roster.idle():
		if sim.roster.training_bar(sim, officer) == "":
			made.target = officer
			made.text = ("%s is waiting at Sol, and there is a place on a course. It takes %d days and adds a point to one skill, and nobody is promoted without one. "
					+ "Don't leave officers ashore for too long: in the end they resign.") % [officer.titled_name(), Roster.COURSE_DAYS]
			return made
	return null


static func _recruits(sim: Simulation) -> FirstSteps.Lesson:
	if sim.now < RECRUITS_FROM or not sim.roster.idle().is_empty() or not sim.roster.can_recruit(sim):
		return null
	var made := FirstSteps.Lesson.new()
	made.target = "candidates"
	made.text = ("Every officer we have is on a ship, so there is nobody to take over from them or to command a new one. "
			+ "The Officers tab lists this year's candidates, and we can take %d more. Look for the skill you will need: %s") % [
					sim.roster.recruits_left, ", ".join(["survey", "frigate", "colony"].map(func(role: String) -> String:
						return "%s for a %s" % [Officer.SKILL_NAMES[Officer.ROLE_SKILLS[role][0]], "frigate" if role == "frigate" else role + " ship"]))]
	made.text += "."
	return made
