class_name Landings
extends RefCounted
## Troops put ashore. A transport carries a regiment: the ship waits in orbit while its troops are
## on the ground, and ordering it away takes them off again. Troops make taking a lost colony or
## winning back one of ours quicker. In a war the council voted for, they can also take a rival's
## colony, though never its home. The peace then settles whether we keep it or give it back.

enum Advice { NONE, KEEP, GIVE_BACK }

## Days a frigate must hold orbit, with no enemy warship about, before troops can land.
const ORBIT_DAYS := 10
## The chance that one, two, three or four regiments take a world, and the days before another try.
const CHANCE: Array[float] = [0.2, 0.5, 0.8, 0.95]
const RETRY_DAYS := 60
## Once our frigates leave, a rival posts a new guard after this long.
const GUARD_DAYS := 90
const DEAD := 0.1
const LOYALTY := 10.0
const UNREST := 70.0
## What a world taken in a war still going on sends home.
const SHARE := 0.5
const FEELINGS := {
	Councillor.Faction.HAWKS: 6.0, Councillor.Faction.INDUSTRIALISTS: 3.0, Councillor.Faction.DOVES: -10.0,
}
## What others make of it: lost colonies, our own, and every other rival.
const WORD_GOODWILL := -15.0
const WORD_LOYALTY := -5.0
const WORD_TRUST := -10.0
const WORD_RESOLVE := 8.0

## Troops hold a world alone this long, once.
const HOLD_ALONE := 90.0
## How long warships sent to take it back stay.
const COUNTER_STAY := 60.0
const FELL_CONFIDENCE := 3.0
const FELL_REVIEW := -4.0
const FELL_FEELINGS := {Councillor.Faction.HAWKS: -3.0, Councillor.Faction.DOVES: -2.0}

## What each world held is worth in the terms of a peace, and the terms at which a rival lets one go.
const EDGE := 2
const KEEP_EDGE := 2.0
const GIVE_BACK_CHANCE := 1.5
const KEPT_FEELINGS := {Councillor.Faction.DOVES: -4.0}
const GIVEN_FEELINGS := {Councillor.Faction.HAWKS: -6.0, Councillor.Faction.DOVES: 4.0}
const GIVEN_TRUST := 15.0
## The Industrialists would keep a world this big. The Admiral's advice counts double with this
## much Confidence.
const WORTH_KEEPING := 100000.0
const TRUSTED := 60.0
## Days our ships may take to leave a world given back.
const LEAVE_DAYS := 180.0

## A transport lost counts as two frigates.
const LOST_REVIEW := -8.0
const TRANSPORT_FEELINGS := {Councillor.Faction.HAWKS: 2.0, Councillor.Faction.DOVES: -2.0}
## Soldiers at a colony that never asked for them.
const RESENTED := -10.0
## The Hawks ask for a colony where the council gives orders, and allow this long.
const DEMAND_BELOW := -9.5
const DEMAND_DAYS := 545.0
## The Hawks go this many jumps further for a world with a belt rich in iridium.
const BELT_HOPS := 2


## A rival's colony, and what became of it in a war.
class World:
	extends RefCounted
	var star := -1
	var rival: Rival
	var people := 0.0
	## Warships posted there in a war, or null; the last headquarters saw of them, or -1 if never.
	var guard: Rival.Detachment
	var guard_from := 0.0
	var known_guard := -1
	var known_day := 0.0
	## Days our frigates have held orbit, and the first day troops may try again.
	var orbit_days := 0
	var retry := -INF
	## When our troops took it, and when headquarters heard; -1 before that.
	var taken := -1.0
	var heard := -1.0
	var colony: Colony
	## What its rival wanted before the war.
	var intention := Rival.Intention.DEFENSIVE
	## The rival's one attempt to take it back.
	var counter := Retaking.Counter.NONE
	var counter_from := 0.0
	## When troops holding it alone must give up, or -1; and when it fell again, or -1.
	var troops_until := -1.0
	var fell := -1.0
	var advice := Advice.NONE
	## What the council told its envoy to do about it.
	var decided := Advice.NONE
	## A peace has made it ours for good.
	var settled := false
	## It has changed hands, and this record is closed.
	var over := false

	func stage() -> Colony.Stage:
		return Colony.Stage.COLONY if people >= Colony.STAGE_POPULATION[Colony.Stage.COLONY] else Colony.Stage.SETTLEMENT

	## Ours, as far as headquarters knows.
	func is_held() -> bool:
		return heard >= 0.0 and not over


var list: Array[World] = []
## People at worlds that changed hands, by star, for when a rival has them.
var people := {}
## Until when our ships may still be at a world given back, by star.
var leaving := {}
## The start of the war in which the Hawks last asked for a colony, by rival id.
var _demanded := {}
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 97 + 53)
	_find_worlds(sim)


## A rival's colony, or one taken from it, or null.
func at(star: int) -> World:
	for world in list:
		if world.star == star and not world.over:
			return world
	return null


## A rival's colony there that headquarters doesn't know to be ours, or null.
func target_at(star: int) -> World:
	var world := at(star)
	return world if world and world.heard < 0.0 else null


## Worlds taken from a rival that no peace has settled, as headquarters knows.
func held(rival: Rival) -> Array[World]:
	return list.filter(func(w: World) -> bool: return w.rival == rival and w.is_held() and not w.settled)


## Transports in orbit, whose regiments are on the ground.
static func regiments(sim: Simulation, star: int, day: float) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "transport" and s.alive and not s.laid_up and Uprisings._in_orbit(s, star, day))


static func chance(count: int) -> float:
	return 0.0 if count < 1 else CHANCE[mini(count, CHANCE.size()) - 1]


# Every colony of a rival has people, from the same range as the lost colonies of the era.
func _find_worlds(sim: Simulation) -> void:
	for rival in sim.rivals.list:
		for star in rival.systems:
			if star == rival.home or at(star) or sim.retaking and sim.retaking.at(star):
				continue
			var world := World.new()
			world.star = star
			world.rival = rival
			var span: Array = LostColonies.PEOPLE[sim.era.name]
			var drawn := span[0] * pow(span[1] / span[0], _rng.next()) as float
			world.people = people.get(star, drawn)
			people.erase(star)
			list.append(world)


static func is_barred(sim: Simulation, rival: Rival) -> bool:
	return (sim.diplomacy and (sim.diplomacy.treaty_with(rival) or sim.diplomacy.ceasefire_with(rival))
			or sim.war and sim.war.armistice_with(rival) != null)


static func is_open(sim: Simulation, rival: Rival) -> bool:
	return rival.at_war and not is_barred(sim, rival)


## Whether headquarters may order a ship to attack a rival's colony, or a transport to land there.
func can_order(sim: Simulation, ship: Ship, star: int) -> bool:
	var world := target_at(star)
	return (world != null and is_open(sim, world.rival) and ship.role in ["frigate", "transport"]
			and not ship.gone and not ship.laid_up and not ship.damage_known)


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	_find_worlds(sim)
	if day % Economy.YEAR == 0:
		for rival in sim.rivals.list:
			_demand(sim, rival, day)
	_drop_demands(sim)
	for world in list:
		if world.over:
			continue
		if world.taken < 0.0:
			_press(sim, world, day)
		elif world.heard >= 0.0 and world.fell < 0.0 and (sim.stars[world.star].rival >= 0
				or sim.economy.colony_at(world.star) != world.colony):
			# It was taken by blockade, ceded, or left Sol.
			world.over = true
		elif not world.settled:
			_answer(sim, world, day)
	_catch_transports(sim, day)


# A rival's colony in a war: a warship guards it, and our ships may be there to take it.
func _press(sim: Simulation, world: World, day: int) -> void:
	var rival := world.rival
	if not rival.systems.has(world.star):
		_dismiss(world)
		world.over = true
		return
	if not is_open(sim, rival):
		_dismiss(world)
		world.orbit_days = 0
		world.guard_from = 0.0
		for ship in sim.ships:
			if ship.retaking == world.star:
				ship.retaking = -1
		return
	var fit := sim.rivals._frigates_in(sim, world.star, day)
	if not fit.any(func(s: Ship) -> bool: return Combat._head(sim, s).retaking == world.star):
		world.orbit_days = 0
		if world.guard == null and day >= world.guard_from and rival.free_warships() > 0:
			world.guard = Retaking.post(rival, world.star, [Battle.FRIGATE_HULL] as Array[float], day)
		return
	if world.guard:
		world.orbit_days = 0
		if day - world.guard.fought >= Rivals.REGROUP_DAYS:
			_attack(sim, world, fit, day)
		return
	world.guard_from = day + GUARD_DAYS
	if not fit.any(func(s: Ship) -> bool: return Uprisings._in_orbit(s, world.star, day)):
		world.orbit_days = 0
		return
	world.orbit_days += 1
	if world.orbit_days < ORBIT_DAYS or day < world.retry:
		return
	var troops := regiments(sim, world.star, day)
	# The troops go in together, once every transport sent to land there has come.
	if troops.is_empty() or sim.ships.any(func(s: Ship) -> bool:
			return s.role == "transport" and s.alive and s.retaking == world.star and not troops.has(s)):
		return
	_land(sim, world, troops, day)


static func _dismiss(world: World) -> void:
	if world.guard:
		world.rival.garrisoned = maxi(0, world.rival.garrisoned - world.guard.hulls.size())
		world.guard = null


func _attack(sim: Simulation, world: World, fit: Array[Ship], day: int) -> void:
	var rival := world.rival
	var posted := world.guard.hulls.size()
	var battle := sim.rivals.fight(sim, world.guard, fit, day, Battle.Cause.THEY_FIRED, true)
	if sim.credibility:
		sim.credibility.clashed(sim, rival, battle.is_won(), day)
	var heard := day + sim.courier_delay(world.star, 0.0)
	if battle.is_won() or world.guard.hulls.is_empty():
		rival.garrisoned = maxi(0, rival.garrisoned - posted)
		world.guard = null
		world.guard_from = day + GUARD_DAYS
		sim.send_report(heard, "The way to %s is open. After %d days with a frigate in orbit, troops can land." % [
				sim.stars[world.star].full_name(), ORBIT_DAYS], "rep", true).then(_heard_guard.bind(world, day, 0))
		return
	rival.garrisoned = maxi(0, rival.garrisoned - posted + world.guard.hulls.size())
	sim.send_report(heard, "ATTACK FAILED: %s still guards %s." % [Rivals._capitalized(rival.name),
			sim.stars[world.star].full_name()], "hos", false).then(_heard_guard.bind(world, day, world.guard.hulls.size()))


func _heard_guard(world: World, day: int, count: int) -> void:
	world.known_guard = count
	world.known_day = day


func _land(sim: Simulation, world: World, troops: Array[Ship], day: int) -> void:
	var rival := world.rival
	var name := sim.stars[world.star].full_name()
	var heard := day + sim.courier_delay(world.star, 0.0)
	if _rng.next() >= chance(troops.size()):
		world.retry = day + RETRY_DAYS
		var lost := troops.slice(0, ceili(troops.size() / 2.0))
		sim.records.note_all(ServiceRecords.Kind.LANDING, troops, world.star, day, heard, false)
		sim.records.note_war(rival, troops, world.star, day, heard)
		sim.records.note_all(ServiceRecords.Kind.LOST, lost, world.star, day, heard, false, "in the landing")
		for ship: Ship in lost:
			ship.alive = false
			ship.arrival_pending = false
		var left := troops.size() - lost.size()
		sim.send_report(heard, "LANDING FAILED: the troops were thrown back at %s. Lost with all aboard: %s.%s" % [name,
				", ".join(lost.map(func(s: Ship) -> String: return s.name)),
				" The rest are in orbit again and can try once more from Day %d." % roundi(world.retry) if left else ""], "hos", true).then(
				_heard_lost.bind(sim, lost, world.star, "in the landing at " + name))
		return
	sim.records.note_all(ServiceRecords.Kind.LANDING, troops, world.star, day, heard)
	var here := ServiceRecords.present(sim, world.star, day)
	sim.records.note_war(rival, here, world.star, day, heard)
	sim.records.note_campaign("Capture of " + sim.stars[world.star].short_name(), here, world.star, day, heard)
	var dead := world.people * DEAD
	world.people -= dead
	world.taken = day
	world.counter = Retaking.Counter.COMING
	world.counter_from = day + Retaking.news_days(sim, world.star, rival)
	world.intention = rival.intention
	rival.intention = Rival.Intention.HOSTILE
	sim.send_report(heard, ("WORLD TAKEN: our troops hold %s, which was a colony of %s. About %s people are dead. Without troops "
			+ "or a frigate there it won't stay quiet, and %s will try to take it back.") % [name, rival.name,
			Colony.people_text(dead), rival.name], "hos", true).then(_heard_taken.bind(sim, world))


func _heard_taken(sim: Simulation, world: World) -> void:
	var rival := world.rival
	var star := sim.stars[world.star]
	if not rival.at_war and sim.diplomacy.treaty_with(rival):
		# The peace was made before the news came.
		world.over = true
		world.counter = Retaking.Counter.DONE
		people[star.id] = world.people
		_send_away(sim, star.id)
		sim.add_log(sim.now, "The peace with %s came before the news from %s: the troops are ordered out." % [
				rival.name, star.full_name()], "cmd")
		return
	var colony := join(sim, world, SHARE)
	_tell_taken(sim, world, colony)


## A rival's colony becomes one of ours, whether its people like it or not.
func join(sim: Simulation, world: World, share: float) -> Colony:
	var rival := world.rival
	var star := sim.stars[world.star]
	_dismiss(world)
	world.heard = sim.now
	star.rival = -1
	star.outpost = true
	star.outpost_known = true
	rival.systems.erase(star.id)
	rival.reach = sim.count_hops(rival.systems)
	var colony := sim.economy.found_colony(sim, star, star.main_body, sim.now)
	colony.population = world.people
	colony.stage = world.stage()
	colony.digs_belt = star.rich_belt() != null
	colony.loyalty = LOYALTY
	colony.unrest = UNREST
	colony.occupied = roundi(sim.now)
	colony.petitioned = roundi(sim.now)
	colony.revenue_share = share
	colony.record(roundi(sim.now))
	sim.economy._update_hubs(sim)
	world.colony = colony
	for ship in sim.ships:
		if ship.retaking == star.id:
			ship.retaking = -1
		if ship.ordered_retaking == star.id:
			ship.ordered_retaking = -1
	return colony


func _tell_taken(sim: Simulation, world: World, colony: Colony) -> void:
	var rival := world.rival
	var star := sim.stars[world.star]
	var gov := sim.government
	gov.factions_feel(FEELINGS)
	gov.drift.shift(RegimeDrift.TAKEN, sim.now, "took a world in the war with %s" % rival.name)
	gov.conduct.add(RegimeDrift.TAKEN, sim.now, "took %s from %s" % [colony.name, rival.name], Conduct.wants_talks(sim, rival))
	for lost in sim.lost_colonies.list:
		if lost.is_active():
			sim.lost_colonies._move(lost, WORD_GOODWILL)
			lost.known_goodwill = maxf(0.0, lost.known_goodwill + WORD_GOODWILL)
	for other in sim.economy.colonies:
		if other != colony:
			sim.uprisings.shock(sim, other, WORD_LOYALTY)
	for other in sim.rivals.list:
		if other != rival:
			other.change_trust(WORD_TRUST, sim.now)
			other.credibility = clampf(other.credibility + WORD_RESOLVE, 0.0, 100.0)
			sim.credibility.changes.append([sim.now, other.id, WORD_RESOLVE, "took a world from %s" % rival.name])
	# The council needn't wait out the year to talk about peace again.
	sim.war._last_peace.erase(rival.id)
	sim.weariness.world_taken()
	sim.news.post(sim, "occupied", null, star.id)
	Chronicle.note(sim, Chronicle.Kind.COLONY, "The fleet took %s from %s." % [colony.name, rival.name], colony.name)


# ---------- The rival answers ----------

## Whether a rival's warships are out to take one of these worlds back.
func is_countering(rival: Rival) -> bool:
	return list.any(func(w: World) -> bool: return w.rival == rival and w.counter == Retaking.Counter.SENT and not w.over)


func _answer(sim: Simulation, world: World, day: int) -> void:
	var shadow := world.rival.shadow
	if not is_open(sim, world.rival):
		if world.counter == Retaking.Counter.SENT and shadow.mission == Rival.Mission.COUNTERATTACK:
			sim.rivals._recall(sim, shadow, day)
		if world.counter != Retaking.Counter.NONE:
			world.counter = Retaking.Counter.DONE
		return
	if world.counter == Retaking.Counter.SENT:
		if shadow.is_home(day) or shadow.mission != Rival.Mission.COUNTERATTACK or shadow.target != world.star:
			world.counter = Retaking.Counter.DONE
	elif world.counter == Retaking.Counter.COMING and day >= world.counter_from:
		world.counter = Retaking.strike_back(sim, world.rival, world.star, maxf(COUNTER_STAY, HOLD_ALONE + 10.0
				if not regiments(sim, world.star, day).is_empty() else 0.0), day)


## Its warships are back at a world we took: they fight our frigates, or the troops hold out alone for a while.
func on_station(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	var world := at(star)
	if world == null or world.taken < 0.0 or world.fell >= 0.0 or world.rival != detachment.rival:
		return
	var fit := sim.rivals._frigates_in(sim, star, day)
	if not fit.is_empty():
		if day - detachment.fought >= Rivals.REGROUP_DAYS:
			var battle := sim.rivals.fight(sim, detachment, fit, day, Battle.Cause.THEY_FIRED, true)
			if sim.credibility:
				sim.credibility.clashed(sim, detachment.rival, battle.is_won(), day)
		return
	if not regiments(sim, star, day).is_empty():
		if world.troops_until < 0.0:
			world.troops_until = day + HOLD_ALONE
			tell_alone(sim, star, world.rival, day)
		if day < world.troops_until:
			return
	var hulls: Array[float] = detachment.hulls.duplicate()
	detachment.hulls.clear()
	Retaking._send_home_empty(detachment.rival, day)
	world.fell = day
	world.counter = Retaking.Counter.DONE
	world.guard = Retaking.post(world.rival, star, hulls, day)
	var lost := regiments(sim, star, day)
	for ship in lost:
		ship.alive = false
	sim.records.note_all(ServiceRecords.Kind.LOST, lost, star, day, day + sim.courier_delay(star, 0.0), false,
			"when the world fell")
	sim.send_report(day + sim.courier_delay(star, 0.0), "COUNTERATTACK: %s is lost again. The warships of %s are back in force.%s" % [
			sim.stars[star].full_name(), world.rival.name, "" if lost.is_empty() else " The troops there were lost with their ships."],
			"hos", true).then(_heard_fell.bind(sim, world, lost))


## Troops hold a world with no frigate left to help them.
static func tell_alone(sim: Simulation, star: int, rival: Rival, day: int) -> void:
	sim.send_report(day + sim.courier_delay(star, 0.0), ("TROOPS ALONE: the warships of %s hold the orbit of %s. Our troops can hold out "
			+ "on the ground until about Day %d.") % [rival.name, sim.stars[star].full_name(), day + roundi(HOLD_ALONE)], "hos", true)


func _heard_fell(sim: Simulation, world: World, lost: Array[Ship]) -> void:
	_heard_lost(sim, lost, world.star, "at " + sim.stars[world.star].full_name())
	var guard := world.guard
	world.over = true
	if sim.economy.colony_at(world.star) != world.colony or world.colony == null:
		_dismiss(world)
		return
	var gov := sim.government
	sim.rivals.cede(sim, world.rival, world.star)
	gov.factions_feel(FELL_FEELINGS)
	gov.add_rival_note("Lost %s again to %s" % [world.colony.name, world.rival.name], FELL_REVIEW)
	gov.lose_confidence(sim, FELL_CONFIDENCE)
	# The same warships guard it from now on.
	_find_worlds(sim)
	var again := at(world.star)
	if again:
		again.guard = guard
		_heard_guard(again, roundi(world.fell), guard.hulls.size() if guard else 0)


# ---------- Transports ----------

# A transport is no match for warships: with no frigate to cover it, it is lost. Troops on the ground
# at a world we hold are another matter.
func _catch_transports(sim: Simulation, day: int) -> void:
	for ship in sim.ships:
		if ship.role not in Convoys.ROLES or not ship.alive or ship.laid_up or ship.arrival_pending:
			continue
		var star := sim.economy.system_of(ship, day)
		# Under way it is too hard to catch: only where it stops do warships find it.
		if star <= 0 or not Uprisings._in_orbit(ship, star, day) or not sim.rivals._frigates_in(sim, star, day).is_empty():
			continue
		var enemy := _enemy_at(sim, star, day)
		if enemy == null or ship.role == "transport" and _is_ashore(sim, star):
			continue
		ship.alive = false
		ship.arrival_pending = false
		var lost: Array[Ship] = [ship]
		sim.records.note_all(ServiceRecords.Kind.LOST, lost, star, day, day + sim.courier_delay(star, 0.0), false,
				"to warships, with no frigate to cover it")
		sim.send_report(day + sim.courier_delay(star, 0.0), "LOST: warships of %s caught %s at %s on Day %d with no frigate to cover it. All aboard are dead." % [
				enemy.name, ship.name, sim.stars[star].full_name(), day], "hos", true).then(
				_heard_lost.bind(sim, lost, star, "at " + sim.stars[star].full_name()))


# A rival at war with warships in a system, or null.
func _enemy_at(sim: Simulation, star: int, day: int) -> Rival:
	for rival in sim.rivals.list:
		if not is_open(sim, rival):
			continue
		var state := rival.shadow.track.state_at(day)
		if not rival.shadow.hulls.is_empty() and not rival.shadow.is_home(day) and not state.is_jumping() and state.star == star:
			return rival
		var world := at(star)
		if world and world.rival == rival and world.guard and not world.guard.hulls.is_empty():
			return rival
		var occupation := sim.retaking.at(star)
		if occupation and occupation.rival == rival and not occupation.garrison.hulls.is_empty():
			return rival
	return null


func _is_ashore(sim: Simulation, star: int) -> bool:
	var world := at(star)
	var occupation := sim.retaking.at(star)
	return (world != null and world.taken >= 0.0 and world.fell < 0.0 or occupation != null and occupation.garrison.hulls.is_empty()
			or sim.economy.colony_at(star) != null)


func _heard_lost(sim: Simulation, lost: Array[Ship], _star: int, where: String) -> void:
	for ship in lost:
		ship.gone = true
		ship.gone_day = sim.now
		sim.readiness.heard_of_loss(sim, ship, sim.now, where)
		if ship.role == "transport":
			sim.government.add_rival_note("Lost %s with a regiment aboard" % ship.name, LOST_REVIEW)


## Headquarters hears what became of the transports of a convoy that lost its last frigate.
func heard_scattered(sim: Simulation, head_id: int, lost: Array[Ship], home: Array[Ship], holding: Array[Ship], star: int) -> void:
	_heard_lost(sim, lost, star, "at " + sim.stars[star].full_name())
	for ship in lost:
		ship.ordered_escort = -1
	for ship: Ship in home + holding:
		# Unless headquarters has given it other orders since.
		if ship.ordered_escort == head_id:
			ship.ordered_escort = -1
			ship.ordered_retaking = -1
			ship.ordered_star = 0 if home.has(ship) else star


# ---------- What the Hawks want ----------

func _demand(sim: Simulation, rival: Rival, day: int) -> void:
	var gov := sim.government
	if (not is_open(sim, rival) or gov.ending or gov.alignment >= DEMAND_BELOW or gov.seats(Councillor.Faction.HAWKS) == 0
			or _demanded.get(rival.id, -1.0) == rival.war_day or gov.refusals.rests(Mandate.Kind.TAKE_COLONY, day)):
		return
	var nearest: World
	for world in list:
		# A belt rich in iridium is worth going further for.
		if (world.rival == rival and not world.over and world.heard < 0.0 and sim.hops[world.star] < Simulation.UNREACHABLE
				and (nearest == null or _hops_wanted(sim, world) < _hops_wanted(sim, nearest))):
			nearest = world
	if nearest == null:
		return
	_demanded[rival.id] = rival.war_day
	gov.add_mandate(sim, Mandate.Kind.TAKE_COLONY, nearest.star, rival.id, "The Hawks want more than a line on a map from the war with %s" % rival.name,
			DEMAND_DAYS)


func _hops_wanted(sim: Simulation, world: World) -> int:
	return sim.hops[world.star] - (BELT_HOPS if sim.stars[world.star].known_rich_belt() else 0)


# With no war there is nothing to take.
func _drop_demands(sim: Simulation) -> void:
	for mandate: Mandate in sim.government.mandates.duplicate():
		if (mandate.kind == Mandate.Kind.TAKE_COLONY and mandate.state == Mandate.State.OPEN
				and not is_open(sim, sim.rivals.by_id(mandate.rival_id))):
			sim.government.withdraw(sim, mandate, "The fighting with %s has stopped." % sim.rivals.by_id(mandate.rival_id).name)


# ---------- The peace ----------

func advise(sim: Simulation, world: World, advice: Advice) -> void:
	if not world.is_held() or world.settled or world.decided != Advice.NONE or world.advice == advice:
		return
	world.advice = advice
	sim.add_log(sim.now, "You advise the council to %s in a peace with %s." % [
			("keep %s" if advice == Advice.KEEP else "give %s back") % world.colony.name, world.rival.name], "cmd")


## Votes to keep a world and to give it back, with the Admiral's advice.
static func votes(sim: Simulation, world: World) -> Vector2i:
	var result := Vector2i.ZERO
	for member in sim.government.councillors:
		var keeps := (member.faction == Councillor.Faction.HAWKS
				or member.faction == Councillor.Faction.INDUSTRIALISTS and world.people >= WORTH_KEEPING)
		result += Vector2i(1, 0) if keeps else Vector2i(0, 1)
	var weight := advice_votes(sim)
	match world.advice:
		Advice.KEEP:
			result.x += weight
		Advice.GIVE_BACK:
			result.y += weight
	return result


static func advice_votes(sim: Simulation) -> int:
	return 2 if sim.government.confidence >= TRUSTED else 1


## What the council would do with a world now. A tie goes as the Admiral advised.
static func would_keep(sim: Simulation, world: World) -> bool:
	var cast := votes(sim, world)
	return cast.x > cast.y or cast.x == cast.y and world.advice == Advice.KEEP


## The council tells its envoy what to do about each world held.
func instruct(sim: Simulation, rival: Rival) -> void:
	for world in held(rival):
		if world.decided != Advice.NONE:
			continue
		var cast := votes(sim, world)
		world.decided = Advice.KEEP if would_keep(sim, world) else Advice.GIVE_BACK
		sim.add_log(sim.now, "COUNCIL: in the peace with %s, %s is to be %s, %d votes to %d." % [rival.name, world.colony.name,
				"kept" if world.decided == Advice.KEEP else "given back", maxi(cast.x, cast.y), mini(cast.x, cast.y)], "cmd")


## Talks came to nothing: the council may think again before the next.
func forget_instructions(rival: Rival) -> void:
	for world in held(rival):
		world.decided = Advice.NONE


func is_decided(rival: Rival, what: Advice) -> bool:
	return held(rival).any(func(w: World) -> bool: return w.decided == what)


## How a rival bargains: one that has lost a world as it did before it turned hostile over that, and
## never as a hostile one, because it wants the world back.
func stance(rival: Rival) -> Rival.Intention:
	for world in held(rival):
		return Rival.Intention.EXPANSIONIST if world.intention == Rival.Intention.HOSTILE else world.intention
	return rival.intention


## Whether the council would give a world back to a rival now, which makes it readier to stop fighting.
func would_give_back(sim: Simulation, rival: Rival) -> bool:
	return held(rival).any(func(w: World) -> bool: return not would_keep(sim, w))


## A treaty settles every world taken from a rival. Returns what to tell headquarters.
func settle(sim: Simulation, treaty: Diplomacy.Treaty) -> String:
	var rival := treaty.rival
	var said: Array[String] = []
	var kept_any := false
	for world in held(rival):
		# A treaty signed long after the fighting stopped leaves things as they are.
		if treaty.kept.has(world.star) or not treaty.peace:
			kept_any = true
			world.settled = true
			world.colony.revenue_share = 1.0
			sim.government.factions_feel(KEPT_FEELINGS)
			said.append("%s is ours." % world.colony.name)
		else:
			_give_back(sim, world)
			said.append("%s goes back to %s." % [world.colony.name, rival.name])
	if kept_any:
		rival.intention = Rival.Intention.HOSTILE
	return "" if said.is_empty() else " " + " ".join(said)


func _give_back(sim: Simulation, world: World) -> void:
	var rival := world.rival
	var gov := sim.government
	world.over = true
	rival.intention = world.intention
	sim.rivals.cede(sim, rival, world.star, "Sol gave %s back to %s." % [world.colony.name, rival.name])
	_send_away(sim, world.star)
	rival.change_trust(GIVEN_TRUST, sim.now)
	gov.factions_feel(GIVEN_FEELINGS)
	gov.drift.shift(RegimeDrift.GIVEN_BACK, sim.now, "gave a world back in the peace with %s" % rival.name)
	gov.conduct.add(RegimeDrift.GIVEN_BACK, sim.now, "gave %s back to %s" % [world.colony.name, rival.name])


# Ships at a world that is no longer ours come home, and have time to.
func _send_away(sim: Simulation, star: int) -> void:
	leaving[star] = sim.now + LEAVE_DAYS
	for ship in sim.ships:
		if (ship.role in ["frigate", "transport"] and not ship.gone and not ship.laid_up and not ship.damage_known
				and ship.ordered_leader < 0 and Convoys.known_lead(sim, ship) == null and sim.last_known(ship).state.next_star() == star):
			sim.order_ship(ship, 0)


func is_leaving(star: int, day: float) -> bool:
	return day < leaving.get(star, -INF)


# ---------- What the screens say ----------

func text(sim: Simulation, world: World) -> String:
	if not is_open(sim, world.rival):
		return "Can't be attacked%s" % (": the fighting has stopped" if world.rival.at_war else " short of war")
	return "Beat its guard, hold orbit %d days, then land troops" % ORBIT_DAYS
