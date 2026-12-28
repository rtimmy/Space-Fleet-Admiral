class_name PostingMoves
extends RefCounted
## Moving an officer in one step to a ship, onto a course or ashore, from wherever they are: a
## candidate is recruited first, a student leaves their course and a captain hands over their ship.
## A target is a Ship, an Officer.Skill to study, or null for ashore.

## Courses The Academy teaches. Diplomacy waits until officers have a use for it.
const COURSES: Array[Officer.Skill] = [
	Officer.Skill.TACTICS, Officer.Skill.LOGISTICS, Officer.Skill.EXPLORATION, Officer.Skill.LEADERSHIP,
]


## Why an officer can't be moved anywhere now, or "" if they can.
static func bar_to_leaving(sim: Simulation, officer: Officer) -> String:
	var roster := sim.roster
	if roster.candidates.has(officer):
		if roster.recruits_left <= 0:
			return "The fleet can take no more recruits this year"
		if roster.serving().size() >= roster.capacity(sim):
			return "The fleet has no room for more officers"
	elif officer.status == Officer.Status.GONE:
		return "%s has left the fleet" % officer.name
	elif officer.status == Officer.Status.COMMAND and not Roster.is_open(sim, sim.ships[officer.ship]):
		return "%s can hand over %s only while it is docked at Sol without orders" % [officer.name, sim.ships[officer.ship].name]
	return ""


## Why an officer can't be moved to a target now, or "" if they can.
static func bar(sim: Simulation, officer: Officer, target: Variant) -> String:
	var leaving := bar_to_leaving(sim, officer)
	if leaving:
		return leaving
	var studying := officer.status == Officer.Status.TRAINING
	if target is Ship:
		var ship: Ship = target
		if officer.status == Officer.Status.COMMAND and officer.ship == ship.id:
			return "%s already commands %s" % [officer.name, ship.name]
		if not Roster.can_crew(sim, ship):
			return "%s can change its commanding officer only while docked without orders" % ship.name
	elif target == null:
		if officer.status == Officer.Status.IDLE and not sim.roster.candidates.has(officer):
			return "%s is already waiting at Sol" % officer.name
	else:
		var skill: Officer.Skill = target
		var its_name := Officer.SKILL_NAMES[skill]
		if skill not in COURSES:
			return "There is no course in %s yet" % its_name.to_lower()
		if studying and officer.studying == skill:
			return "%s is already studying %s" % [officer.name, its_name.to_lower()]
		if officer.skills[skill] >= Officer.MAX_SKILL:
			return "%s's %s is already at its best" % [officer.name, its_name.to_lower()]
		if officer.courses - (1 if studying and not officer.has_begun_course(sim.now) else 0) >= Officer.MAX_COURSES:
			return "%s has taken both courses open to a %s" % [officer.name, Officer.RANK_NAMES[officer.rank]]
		var places := sim.roster.course_places_now(sim)
		if not studying and sim.roster.students() >= places:
			return "All %d course places are taken. The Personnel share pays for one place per 10%%" % places
	return ""


## What someone will lose or resent if an allowed move goes ahead, in whole sentences.
static func costs(sim: Simulation, officer: Officer, target: Variant) -> Array[String]:
	var found: Array[String] = []
	if officer.status == Officer.Status.TRAINING and officer.has_begun_course(sim.now):
		found.append("%s leaves the course in %s with %d days to go. They learn nothing from it, and it still counts as one of their %d courses as a %s." % [
				officer.titled_name(), Officer.SKILL_NAMES[officer.studying].to_lower(), ceili(officer.back_from_course - sim.now),
				Officer.MAX_COURSES, Officer.RANK_NAMES[officer.rank]])
	elif officer.status == Officer.Status.COMMAND and not officer.has_served_tour(sim.now):
		if not target is Ship:
			found.append("%s's tour on %s isn't over. They will resent being relieved of command, and the other officers will notice." % [
					officer.titled_name(), sim.ships[officer.ship].name])
		elif sim.now - officer.took_command > Economy.YEAR:
			found.append("%s's tour on %s isn't over, and they won't like being moved." % [officer.titled_name(), sim.ships[officer.ship].name])
	if target is Ship:
		var before := sim.roster.captain_of(target)
		if before and before != officer and not before.has_served_tour(sim.now):
			found.append("%s is put ashore before their tour on %s is over, and will resent it." % [before.titled_name(), (target as Ship).name])
	return found


## Moves an officer, if they can be.
static func move(sim: Simulation, officer: Officer, target: Variant) -> void:
	if bar(sim, officer, target):
		return
	var roster := sim.roster
	if roster.candidates.has(officer):
		roster.recruit(sim, officer)
	elif officer.status == Officer.Status.TRAINING:
		roster.leave_course(sim, officer)
	if target is Ship:
		roster.assign(sim, officer, target)
		return
	if officer.status == Officer.Status.COMMAND:
		roster.relieve(sim, officer)
	if target != null:
		roster.train(sim, officer, target)
