class_name Roster
extends RefCounted
## The officers who command the ships, and those waiting at Sol for a ship. A captain
## can only join or leave a ship that is docked at Sol. Cargo transports have civilian crews
## and need no captain.

## Chance of a mishap on a mission, by how well the captain suits the ship.
const RISKS: Array[float] = [0.2, 0.08, 0.03, 0.01]
## The same when the first officer has to command.
const FIRST_OFFICER_RISK := 0.35
## What goes wrong, by kind of ship, when the ship survives.
const MISHAPS := {
	"survey": "the survey fails and the ship limps home",
	"colony": "a hard landing costs half the settlers and supplies",
}

const RECRUITS_PER_YEAR := 2
## The Personnel share of the budget: from this share on, recruits start a point better
## in their specialty and officers ashore wait a quarter longer before growing restless.
const GENEROUS_SHARE := 30
const EXTRA_PATIENCE := 91.0
const COURSE_DAYS := 182
## How long the staff recommend leaving an officer on one ship.
const TOUR_YEARS := 3
## From this many years on, a tour can end with no hard feelings.
const SHORT_TOUR_YEARS := 2
## Days' notice the staff give before a tour ends.
const TOUR_NOTICE := 182
## After that an officer worries about promotion: every so many days they think this much less
## of the Admiral.
const OVERDUE_DAYS := 60
const OVERDUE_FEELING := 3.0
## The first captains took their ships this many days apart, so their tours don't end together.
const STAGGER := 120.0
## Years in command at one rank, with a course finished there, before the next.
const YEARS_PER_RANK := 2
## A first officer who brings a ship through this many days alone earns it.
const PROVING_DAYS := 730.0
## Confidence lost with a ship that had no captain.
const LOSS_COST := 10.0
## Battles an officer has to come through to get better at tactics.
const BATTLES_PER_SKILL := 3

const LAST_NAMES: Array[String] = [
	"Abara", "Bakker", "Cardoso", "Delacroix", "Eriksen", "Farouk", "Galvez", "Hoshino", "Ivanova", "Jansen",
	"Kapoor", "Laurent", "Maddox", "Nakamura", "Oyelaran", "Pacheco", "Quintero", "Rahman", "Salgado", "Thorne",
	"Underwood", "Vasquez", "Winther", "Xu", "Yilmaz", "Zielinski", "Ashworth", "Bergström", "Chaudhry", "Dragan",
	"Espinoza", "Fitzgerald", "Grigoryan", "Hollis", "Ito", "Juarez", "Kuznetsov", "Lindgren", "Mwangi", "Nyström",
]

## Multiplies every chance of a mishap.
var danger := 1.0
## Share of mishaps under a first officer that cost the whole ship. A captain always saves it.
var loss_share := 0.4
## Everyone who has ever joined. An officer's id is their place in this list.
var officers: Array[Officer] = []
## This year's applicants.
var candidates: Array[Officer] = []
var recruits_left := RECRUITS_PER_YEAR
## The share of recruits who still sign up.
var dodging := 1.0

var _rng: SimRng
var _names_used := {}
# When headquarters heard of each mishap on a ship without a captain.
var _captainless_mishaps: Array[float] = []
var _losses: Array[float] = []
# Those of them that were frigates lost in battle.
var _battle_losses: Array[float] = []


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 19 + 11)
	for ship in sim.ships:
		if needs_captain(ship):
			var officer := _new_officer(Officer.ROLE_SKILLS[ship.role][0])
			_enlist(officer)
			_take_command(officer, ship, -STAGGER * (officer.id % 6))
	# Some already have a step behind them, frigate captains first: they will lead squadrons.
	var seniors := serving()
	seniors.sort_custom(func(a: Officer, b: Officer) -> bool:
		return [int(sim.ships[a.ship].role != "frigate"), a.id] < [int(sim.ships[b.ship].role != "frigate"), b.id])
	for officer in seniors.slice(0, maxi(1, seniors.size() / 6)):
		officer.rank = Officer.Rank.COMMANDER
	_find_candidates()


# ---------- Questions ----------

static func needs_captain(ship: Ship) -> bool:
	return role_needs_captain(ship.role) and not ship.gone and not ship.laid_up


## Cargo transports, envoy ships, transports and tankers sail under their masters, and need no captain from the bench.
static func role_needs_captain(role: String) -> bool:
	return role not in ["cargo", "envoy", "transport", "tanker"]


func captain_of(ship: Ship) -> Officer:
	return officers[ship.captain] if ship.captain >= 0 else null


## Officers still in the service.
func serving() -> Array[Officer]:
	return officers.filter(func(o: Officer) -> bool: return o.status != Officer.Status.GONE)


func idle() -> Array[Officer]:
	return officers.filter(func(o: Officer) -> bool: return o.status == Officer.Status.IDLE)


## The most officers the service will pay for: one for each ship and a bench, for courses and tours.
func capacity(sim: Simulation) -> int:
	var ships := _ships(sim)
	return ships + maxi(3, ceili(ships / 3.0) + 1)


func _ships(sim: Simulation) -> int:
	return sim.ships.filter(needs_captain).size()


## Chance of a mishap on the ship's next mission. With as_known, as far as the player can tell.
func risk(ship: Ship, as_known: bool) -> float:
	var captain := captain_of(ship)
	return danger * (RISKS[captain.fit(ship.role, as_known)] if captain else FIRST_OFFICER_RISK)


static func is_at_sol(sim: Simulation, ship: Ship) -> bool:
	var state := ship.track.state_at(sim.now)
	return ship.alive and state.kind == Leg.Kind.STAY and state.star == 0 and state.f == 0.0


## A captain can be changed only while a ship is docked at Sol without orders.
static func is_open(sim: Simulation, ship: Ship) -> bool:
	return needs_captain(ship) and sim.economy.can_lay_up(sim, ship)


## A ship can take a new captain docked at Sol without orders, or docked the same way at a
## forward shipyard, where the captain goes out with the next courier.
static func can_crew(sim: Simulation, ship: Ship) -> bool:
	if is_open(sim, ship):
		return true
	if not needs_captain(ship) or not ship.alive or ship.laid_up or ship.ordered_duty != null or ship.ordered_hunting \
			or ship.ordered_exploring or ship.unconfirmed_orders() > 0:
		return false
	var state := ship.track.state_at(sim.now)
	return (state.kind == Leg.Kind.STAY and state.f == 0.0 and state.star != 0
			and sim.economy.shipyard_at(state.star, sim.now) != null)


func can_assign(sim: Simulation, officer: Officer, ship: Ship) -> bool:
	if not can_crew(sim, ship) or officer.ship == ship.id:
		return false
	return (officer.status == Officer.Status.IDLE
			or officer.status == Officer.Status.COMMAND and is_open(sim, sim.ships[officer.ship]))


func can_recruit(sim: Simulation) -> bool:
	return recruits_left > 0 and not candidates.is_empty() and serving().size() < capacity(sim)


## Places left at a rank.
func rank_slots(sim: Simulation, rank: Officer.Rank) -> int:
	var ships := _ships(sim)
	var places: int = [ships + 99, ceili(ships / 2.0), ceili(ships / 4.0), floori(ships / 8.0)][rank]
	return places - serving().filter(func(o: Officer) -> bool: return o.rank == rank).size()


## Why an officer can't be promoted now, or "" if they can.
func promotion_bar(sim: Simulation, officer: Officer) -> String:
	if officer.rank == Officer.Rank.COMMODORE:
		return "Already at the highest rank"
	var next := (officer.rank + 1) as Officer.Rank
	var needs: Array[String] = []
	var short := YEARS_PER_RANK * Economy.YEAR - officer.command_days(sim.now)
	if short > 0.0:
		needs.append("%s more in command" % Officer.span(ceilf(short)))
	if officer.courses_done() == 0:
		needs.append("to finish the course" if officer.status == Officer.Status.TRAINING and officer.courses else "a course")
	if not needs.is_empty():
		return "Needs " + " and ".join(needs)
	if rank_slots(sim, next) <= 0:
		return "No %s's post is free in a fleet this size" % Officer.RANK_NAMES[next].to_lower()
	return ""


## Officers at Sol who would resent seeing a ship leave without a captain.
func who_would_resent(ship: Ship) -> Array[Officer]:
	return idle().filter(func(o: Officer) -> bool: return o.fit(ship.role, true) >= Officer.Fit.FAIR)


## The officer at Sol, waiting or in training, who suits a ship best. Null if there is none.
func best_for(ship: Ship, status: Officer.Status) -> Officer:
	var best: Officer
	for officer in officers:
		if officer.status == status and (best == null
				or officer.fit(ship.role, true) > best.fit(ship.role, true)):
			best = officer
	return best


## Who could command each ship under construction (Economy.Construction -> Officer) if nobody
## were assigned elsewhere first. Nobody is counted twice, and ships already waiting at Sol
## without a captain come first. Ships with nobody to command them are left out.
func captains_for_new_ships(sim: Simulation) -> Dictionary:
	var free := serving().filter(func(o: Officer) -> bool:
		return o.status in [Officer.Status.IDLE, Officer.Status.TRAINING])
	for ship in sim.ships:
		if ship.captain < 0 and is_open(sim, ship):
			free.erase(_best_by(free, ship.role, sim.now))
	var found := {}
	for order in sim.economy.building():
		if not role_needs_captain(order.role):
			continue
		var officer := _best_by(free, order.role, order.ready_day)
		if officer:
			found[order] = officer
			free.erase(officer)
	return found


# The best of these officers for a kind of ship who is at Sol and not on a course by a day.
static func _best_by(choices: Array, role: String, day: float) -> Officer:
	var best: Officer
	for officer: Officer in choices:
		if officer.status == Officer.Status.TRAINING and officer.back_from_course > day:
			continue
		if best == null or officer.fit(role, true) > best.fit(role, true):
			best = officer
	return best


## Mishaps on ships without a captain that headquarters heard of between two days.
func captainless_mishaps(after: float, until: float) -> int:
	return _captainless_mishaps.filter(func(t: float) -> bool: return t > after and t <= until).size()


## The same for ships lost.
func losses(after: float, until: float) -> int:
	return _losses.filter(func(t: float) -> bool: return t > after and t <= until).size()


## Those of them that were frigates lost in battle.
func battle_losses(after: float, until: float) -> int:
	return _battle_losses.filter(func(t: float) -> bool: return t > after and t <= until).size()


# ---------- The player's decisions ----------

func recruit(sim: Simulation, candidate: Officer) -> void:
	if not can_recruit(sim) or not candidates.has(candidate):
		return
	candidates.erase(candidate)
	recruits_left -= 1
	candidate.idle_since = sim.now
	_enlist(candidate, sim.now)
	sim.add_log(sim.now, "%s joins the fleet and awaits a command at Sol." % candidate.titled_name(), "cmd")


func assign(sim: Simulation, officer: Officer, ship: Ship) -> void:
	if not can_assign(sim, officer, ship):
		return
	var waited := sim.now - officer.idle_since if officer.status == Officer.Status.IDLE else 0.0
	if officer.status == Officer.Status.COMMAND:
		if sim.now - officer.took_command > Economy.YEAR and not officer.has_served_tour(sim.now):
			officer.feel(-4.0)
		officer.close_posting(sim.now)
		sim.ships[officer.ship].captain = -1
	var before := captain_of(ship)
	if before:
		var served := before.has_served_tour(sim.now)
		if served:
			_log_tour(sim, before, ship)
		_put_ashore(before, ship, sim.now)
		if not served:
			before.feel(-8.0)
	for other in idle():
		# Those who have waited longer feel passed over.
		if (other != officer and other != before and sim.now - other.idle_since > waited + 90.0
				and other.fit(ship.role, true) >= Officer.Fit.FAIR):
			other.feel(-5.0)
	officer.feel(Awards.pride_in(sim, officer, ship))
	_take_command(officer, ship, sim.now)
	sim.add_log(sim.now, "%s takes command of %s." % [officer.titled_name(), ship.name], "cmd")


## Gives every ship waiting at Sol without a captain the best officer available.
func auto_assign(sim: Simulation) -> void:
	while true:
		var best_officer: Officer
		var best_ship: Ship
		for ship in sim.ships:
			if ship.captain >= 0 or not can_crew(sim, ship):
				continue
			for officer in idle():
				if best_officer == null or officer.fit(ship.role, true) > best_officer.fit(best_ship.role, true):
					best_officer = officer
					best_ship = ship
		if best_officer == null:
			return
		assign(sim, best_officer, best_ship)


func relieve(sim: Simulation, officer: Officer) -> void:
	if officer.status != Officer.Status.COMMAND or not is_open(sim, sim.ships[officer.ship]):
		return
	var ship := sim.ships[officer.ship]
	if officer.has_served_tour(sim.now):
		_log_tour(sim, officer, ship)
		_put_ashore(officer, ship, sim.now)
		return
	_put_ashore(officer, ship, sim.now)
	officer.feel(-12.0)
	_everyone_notices(officer)
	sim.add_log(sim.now, "%s is relieved of command of %s." % [officer.titled_name(), ship.name], "cmd")


func _log_tour(sim: Simulation, officer: Officer, ship: Ship) -> void:
	sim.add_log(sim.now, "%s ends a tour of %s in command of %s." % [officer.titled_name(),
			Officer.span(sim.now - officer.took_command), ship.name], "cmd")


## Lets an idle officer go, which frees their place.
func discharge(sim: Simulation, officer: Officer) -> void:
	if officer.status != Officer.Status.IDLE:
		return
	officer.status = Officer.Status.GONE
	_everyone_notices(officer)
	sim.add_log(sim.now, "%s is discharged from the fleet." % officer.titled_name(), "cmd")


## The council changed the Personnel share: this year's recruits change with it.
func personnel_changed(before: int, after: int) -> void:
	recruits_left = maxi(0, recruits_left + recruits(after) - recruits(before))


## Recruits a year at a Personnel share: 2 at 20%, 1 more for every 10 points over, 1 under 10%.
static func recruits_for(share: int) -> int:
	return 1 if share < 10 else RECRUITS_PER_YEAR + maxi(0, floori((share - 20) / 10.0))


## The same as things stand: fewer sign up in a forceful state worn out by war.
func recruits(share: int) -> int:
	return maxi(1, floori(recruits_for(share) * dodging))


## Officers who can be on a course at once: one for every 10 points of Personnel share.
static func course_places(share: int) -> int:
	return floori(share / 10.0)


func _personnel_share(sim: Simulation) -> int:
	return sim.economy.split[Economy.Priority.PERSONNEL] if sim.economy else 20


func students() -> int:
	return officers.filter(func(o: Officer) -> bool: return o.status == Officer.Status.TRAINING).size()


func course_places_now(sim: Simulation) -> int:
	return course_places(_personnel_share(sim))


## Calls an officer back from a course before its end. They learn nothing from it, and it still
## counts as one they have taken, unless it hasn't started yet.
func leave_course(sim: Simulation, officer: Officer) -> void:
	if officer.status != Officer.Status.TRAINING:
		return
	var skill := Officer.SKILL_NAMES[officer.studying].to_lower()
	if not officer.has_begun_course(sim.now):
		# Nothing has happened yet: they go on waiting as before.
		officer.courses -= 1
		officer.status = Officer.Status.IDLE
		officer.restless = _overdue(sim, officer, sim.now) >= 0.0
		sim.add_log(sim.now, "%s won't take the course in %s after all." % [officer.titled_name(), skill], "cmd")
		return
	officer.close_posting(sim.now)
	officer.unfinished += 1
	officer.status = Officer.Status.IDLE
	officer.idle_since = sim.now
	sim.add_log(sim.now, "%s leaves the course in %s unfinished." % [officer.titled_name(), skill], "cmd")


## Who is in the way when every course place is taken, or "" if one is free.
func places_taken(sim: Simulation) -> String:
	var places := course_places_now(sim)
	if students() < places:
		return ""
	if places <= 0:
		return "The Personnel share is too small to pay for a course place."
	var studying := officers.filter(func(o: Officer) -> bool: return o.status == Officer.Status.TRAINING)
	studying.sort_custom(func(a: Officer, b: Officer) -> bool: return a.back_from_course < b.back_from_course)
	# After a cut in the share, more may be studying than there are places.
	var next: Officer = studying[studying.size() - places]
	if places == 1 and studying.size() == 1:
		return "The only course place is taken: %s has it until Day %d." % [next.name, next.back_from_course]
	return "%s taken. The next is free on Day %d, when %s finishes." % [
			"The only course place is" if places == 1 else "All %d course places are" % places, next.back_from_course, next.name]


## Why an officer can't start a course now, or "" if they can.
func training_bar(sim: Simulation, officer: Officer) -> String:
	if not officer.can_train():
		return "%s has taken both courses open to a %s" % [officer.name, Officer.RANK_NAMES[officer.rank]]
	return places_taken(sim)


func train(sim: Simulation, officer: Officer, skill: Officer.Skill) -> void:
	if training_bar(sim, officer) != "" or officer.skills[skill] >= Officer.MAX_SKILL:
		return
	officer.status = Officer.Status.TRAINING
	officer.studying = skill
	officer.courses += 1
	officer.restless = false
	officer.back_from_course = ceili(sim.now) + COURSE_DAYS
	sim.add_log(sim.now, "%s starts a course in %s at Sol. It ends on Day %d." % [
			officer.titled_name(), Officer.SKILL_NAMES[skill].to_lower(), officer.back_from_course], "cmd")


func promote(sim: Simulation, officer: Officer) -> void:
	if promotion_bar(sim, officer) != "":
		return
	# Those who qualified too, and have served longer, feel passed over, unless the other is better
	# regarded for their medals.
	for other in serving():
		if (other != officer and other.rank == officer.rank
				and other.years_in_command > officer.years_in_command and other.reputation() >= officer.reputation()
				and promotion_bar(sim, other) == ""):
			other.feel(-5.0)
	officer.rank = (officer.rank + 1) as Officer.Rank
	officer.promoted = sim.now
	officer.expects_promotion = -1.0
	officer.courses = 0
	officer.unfinished = 0
	officer.feel(15.0)
	sim.add_log(sim.now, "%s is promoted to %s." % [
			officer.name, Officer.RANK_NAMES[officer.rank]], "cmd")


# ---------- What ships report ----------

## A ship has been given orders. Leaving Sol without a captain offends those who could have led it.
func order_given(sim: Simulation, ship: Ship) -> void:
	if not needs_captain(ship) or ship.captain >= 0 or ship.alone_since >= 0.0 or not is_at_sol(sim, ship):
		return
	ship.alone_since = sim.now
	var offended := who_would_resent(ship)
	for officer in offended:
		officer.feel(-8.0)
	var text := "%s leaves Sol under its first officer." % ship.name
	if not offended.is_empty():
		text += " %d idle officer%s at Sol could have led it, and took note." % [
				offended.size(), "" if offended.size() == 1 else "s"]
	sim.add_log(sim.now, text, "cmd")


## Decides whether a ship's mission goes wrong.
func has_mishap(ship: Ship, t: float) -> bool:
	if _rng.next() >= risk(ship, false):
		return false
	if ship.captain < 0:
		# The first officer has to start proving themselves again.
		ship.alone_since = t
	return true


## Decides whether a mishap destroys the ship.
func is_fatal(ship: Ship) -> bool:
	return ship.captain < 0 and _rng.next() < loss_share


## News that a ship without a captain was lost. The council and the whole fleet hear of it.
func heard_of_loss(sim: Simulation, ship: Ship, day: float) -> void:
	_losses.append(day)
	mourn()
	sim.freight.release_convoy(sim, ship)
	sim.government.ship_lost(sim, LOSS_COST)


## A frigate was lost in battle. Its captain may have been picked up by the others.
func heard_of_battle_loss(sim: Simulation, ship: Ship, unit: Battle.Unit, day: float) -> void:
	# Worse if its captain had asked to come home and was refused.
	var blame := 2.0 if ship.refused else 1.0
	if ship.refused:
		mourn()
	if unit.captain == null:
		_losses.append(day)
		_battle_losses.append(day)
		sim.government.ship_lost(sim, LOSS_COST * blame)
		return
	sim.government.ship_lost(sim, Combat.LOSS_COST * blame)
	_put_ashore(unit.captain, ship, day)
	if not unit.captain_saved:
		unit.captain.status = Officer.Status.GONE
		unit.captain.killed = true


## Officers who have been in a battle think more of an Admiral who sends them to win, and
## learn from it.
func tested_in_battle(officer: Officer, won: bool) -> void:
	officer.battles += 1
	officer.feel(4.0 if won else -2.0)
	if officer.battles % BATTLES_PER_SKILL == 0 and officer.skills[Officer.Skill.TACTICS] < Officer.MAX_SKILL:
		officer.skills[Officer.Skill.TACTICS] += 1


## Losing a ship weighs on everyone.
func mourn() -> void:
	for officer in serving():
		officer.feel(-3.0)


func heard_of_mishap(ship: Ship, day: float) -> void:
	var captain := captain_of(ship)
	if captain:
		captain.feel(-5.0)
	else:
		_captainless_mishaps.append(day)


func heard_of_success(ship: Ship) -> void:
	var captain := captain_of(ship)
	if captain:
		captain.feel(2.0)


## A colony ship has been taken apart. Its captain came home with the courier.
func ship_used_up(ship: Ship, day: float) -> void:
	var captain := captain_of(ship)
	if captain:
		_put_ashore(captain, ship, day)


func laid_up(ship: Ship, day: float) -> void:
	var captain := captain_of(ship)
	if captain:
		_put_ashore(captain, ship, day)
		captain.feel(-5.0)


## A ship on loan from the reserve goes back. Its captain knew it would.
func stored(ship: Ship, day: float) -> void:
	var captain := captain_of(ship)
	if captain:
		_put_ashore(captain, ship, day)


func back_at_sol(sim: Simulation, ship: Ship, t: float) -> void:
	_prove_first_officer(sim, ship, t)
	ship.alone_since = -1.0


# A first officer who has managed alone for long enough becomes the captain.
func _prove_first_officer(sim: Simulation, ship: Ship, t: float) -> void:
	if not needs_captain(ship) or ship.captain >= 0 or ship.alone_since < 0.0 or t - ship.alone_since < PROVING_DAYS:
		return
	var officer := _new_officer(Officer.ROLE_SKILLS[ship.role][0])
	# Able enough, but not the best there is.
	officer.skills[Officer.ROLE_SKILLS[ship.role][0]] = 2 + _rng.index(2)
	officer.feel(10.0)
	_enlist(officer, t)
	_take_command(officer, ship, t)
	sim.send_report(t, "%s's first officer has earned the ship. %s takes command."
			% [ship.name, officer.titled_name()], "rep", true, Alerts.Kind.OFFICER)


## An officer at Sol leaves the fleet for another post.
func leave_service(sim: Simulation, officer: Officer) -> void:
	if officer.status == Officer.Status.COMMAND:
		_put_ashore(officer, sim.ships[officer.ship], sim.now)
	officer.status = Officer.Status.GONE


## A new Admiral knows nobody, or is known to them less well.
func change_admiral(removed: bool) -> void:
	for officer in serving():
		if removed:
			officer.relationship = Officer.NEUTRAL
		else:
			officer.feel(-20.0)


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	for officer in officers:
		if officer.status == Officer.Status.TRAINING and officer.back_from_course <= day:
			officer.close_posting(day)
			officer.status = Officer.Status.IDLE
			officer.idle_since = day
			officer.skills[officer.studying] += 1
			officer.feel(3.0)
			sim.send_report(day, "%s has finished a course in %s and awaits a command." % [
					officer.titled_name(), Officer.SKILL_NAMES[officer.studying].to_lower()], "rep", true, Alerts.Kind.TRAINING)
	_learn(sim, day)
	_watch_tours(sim, day)
	if day % 10 == 0:
		for officer in idle():
			_wait(sim, officer, day)
		_retire_the_old(sim, day)
	if day % Economy.YEAR == 0:
		_end_year(sim, day)


# Captains learn on the job, beginners fastest.
func _learn(sim: Simulation, day: int) -> void:
	for officer in serving():
		if officer.status != Officer.Status.COMMAND:
			continue
		var role := sim.ships[officer.ship].role
		var skill := officer.next_skill(role)
		if skill < 0:
			continue
		if skill != officer.learning:
			officer.learning = skill as Officer.Skill
			officer.learned = 0.0
		officer.learned += 1.0
		if officer.learned >= Officer.LEARNING_DAYS[officer.skills[skill] - 1]:
			officer.skills[skill] += 1
			officer.learned = 0.0
			sim.send_report(day, "%s has improved in %s, to %d, in command of %s." % [officer.titled_name(),
					Officer.SKILL_NAMES[skill].to_lower(), officer.skills[skill], sim.ships[officer.ship].name], "rep", false)


# The staff give notice of a tour's end. Those kept on after it worry about promotion, unless
# their ship is on its way home.
func _watch_tours(sim: Simulation, day: int) -> void:
	var soon: Array[String] = []
	var over: Array[String] = []
	var seen_to: Array[String] = []
	for officer in serving():
		if officer.status != Officer.Status.COMMAND or officer.rank == Officer.Rank.COMMODORE:
			continue
		var ship := sim.ships[officer.ship]
		var past := day - ceili(officer.tour_end())
		if past == -TOUR_NOTICE:
			soon.append("%s of %s" % [officer.titled_name(), ship.name])
		elif past == 0:
			var staff_do := sim.standing.tours != StandingOrders.Tours.ASK and sim.standing.why_not_relieve(sim, officer) == ""
			(seen_to if staff_do else over).append("%s of %s" % [officer.titled_name(), ship.name])
		elif past > 0 and past % OVERDUE_DAYS == 0 and not is_coming_home(sim, ship):
			officer.feel(-OVERDUE_FEELING)
	if not soon.is_empty():
		sim.send_report(day, "TOURS: %d years in command end on Day %d for %s. Plan who takes over." % [
				TOUR_YEARS, day + TOUR_NOTICE, " and ".join(soon)], "rep", true, Alerts.Kind.TRAINING)
	if not over.is_empty():
		sim.send_report(day, "TOURS: the tour is over for %s. Longer on the same ship could cost them a promotion, and they know it."
				% " and ".join(over), "rep", true, Alerts.Kind.OFFICER)
	if not seen_to.is_empty():
		sim.send_report(day, "TOURS: the tour is over for %s. By your standing orders, the staff see to who takes over."
				% " and ".join(seen_to), "rep", false)


## True while a ship is on its way to Sol, as ordered. Its captain can't be relieved any sooner.
static func is_coming_home(sim: Simulation, ship: Ship) -> bool:
	return ship.ordered_star == 0 and not is_at_sol(sim, ship)


## Which ships at Sol would leave with a captain whose tour is over, if this one were sent out with
## those that sail with it, or whose tour will be over by a later day. It is the last chance for a
## while to relieve them.
static func overdue_to_leave(sim: Simulation, ship: Ship, by_day := 0.0) -> Array[Ship]:
	var over: Array[Ship] = []
	for one in Combat.known_squadron(sim, ship) if ship.ordered_leader < 0 else ([ship] as Array[Ship]):
		var captain := sim.roster.captain_of(one)
		if captain and captain.is_overdue(maxf(by_day, sim.now)) and is_open(sim, one):
			over.append(one)
	return over


# Waiting too long sours an officer, and in the end they resign.
# The days an officer ashore has waited beyond their patience, negative if there is some left.
func _overdue(sim: Simulation, officer: Officer, day: float) -> float:
	return day - officer.idle_since - officer.patience() - (EXTRA_PATIENCE if _personnel_share(sim) >= GENEROUS_SHARE else 0.0)


func _wait(sim: Simulation, officer: Officer, day: int) -> void:
	var overdue := _overdue(sim, officer, day)
	if overdue < 0.0:
		return
	if not officer.restless:
		officer.restless = true
		sim.send_report(day, "%s is growing restless without a command." % officer.titled_name(), "hos", true, Alerts.Kind.TRAINING)
		return
	# Once every 60 days.
	if floori(overdue / 60.0) == floori((overdue - 10.0) / 60.0):
		return
	var was := officer.band()
	officer.feel(-10.0)
	if officer.band() == 0:
		officer.status = Officer.Status.GONE
		sim.send_report(day, "%s has resigned, tired of waiting for a ship." % officer.titled_name(), "hos", true, Alerts.Kind.OFFICER)
	elif officer.band() == 1 and was > 1:
		sim.send_report(day, "%s is thinking of resigning. A command or a course would keep them."
				% officer.titled_name(), "hos", true, Alerts.Kind.OFFICER)


func _retire_the_old(sim: Simulation, day: int) -> void:
	for officer in serving():
		if officer.age < Officer.RETIREMENT_AGE or officer.status == Officer.Status.TRAINING:
			continue
		if officer.status == Officer.Status.COMMAND:
			if not is_open(sim, sim.ships[officer.ship]):
				continue
			_put_ashore(officer, sim.ships[officer.ship], day)
		officer.status = Officer.Status.GONE
		sim.send_report(day, "%s retires after a full career." % officer.titled_name(), "rep", true, Alerts.Kind.OFFICER)


func _end_year(sim: Simulation, day: int) -> void:
	for officer in serving():
		officer.age += 1
		if officer.status != Officer.Status.COMMAND:
			continue
		officer.years_in_command += 1
		officer.traits_known = officer.traits.size()
		var role := sim.ships[officer.ship].role
		officer.feel([-4.0, 3.0, 6.0, 6.0][officer.fit(role, false)])
	for ship in sim.ships:
		_prove_first_officer(sim, ship, day)
	var share := _personnel_share(sim)
	_find_candidates(share >= GENEROUS_SHARE)
	recruits_left = recruits(share)
	sim.send_report(day, "Personnel: %d candidates are applying." % candidates.size(), "rep", false)


# ---------- People ----------

func _enlist(officer: Officer, day := 0.0) -> void:
	officer.joined = day
	officer.id = officers.size()
	officers.append(officer)


func _take_command(officer: Officer, ship: Ship, t: float) -> void:
	officer.status = Officer.Status.COMMAND
	officer.ship = ship.id
	officer.took_command = t
	officer.restless = false
	ship.captain = officer.id
	ship.alone_since = -1.0


func _put_ashore(officer: Officer, ship: Ship, t: float) -> void:
	officer.close_posting(t)
	ship.captain = -1
	officer.status = Officer.Status.IDLE
	officer.ship = -1
	officer.idle_since = t


func _everyone_notices(except: Officer) -> void:
	for other in serving():
		if other != except:
			other.feel(-2.0)


func _find_candidates(better := false) -> void:
	candidates.clear()
	for i in 3 + _rng.index(3):
		# Suited to ships more often than not, but some are diplomats by training.
		var specialty := _rng.index(Officer.SKILL_NAMES.size()) as Officer.Skill
		var candidate := _new_officer(specialty)
		if better:
			candidate.skills[specialty] = mini(Officer.MAX_SKILL, candidate.skills[specialty] + 1)
		candidates.append(candidate)


func _new_officer(specialty: Officer.Skill) -> Officer:
	var officer := Officer.new()
	officer.name = _new_name()
	for i in officer.skills.size():
		officer.skills[i] = 1 + _rng.index(3)
	officer.skills[specialty] = 3 + _rng.index(2)
	var options: Array = Officer.Trait.values()
	for i in 1 + _rng.index(3):
		officer.traits.append(options.pop_at(_rng.index(options.size())))
	officer.age = 31 + _rng.index(17)
	return officer


func _new_name() -> String:
	while true:
		var full := "%s %s" % [Government.FIRST_NAMES[_rng.index(Government.FIRST_NAMES.size())],
				LAST_NAMES[_rng.index(LAST_NAMES.size())]]
		if not _names_used.has(full):
			_names_used[full] = true
			return full
	return ""
