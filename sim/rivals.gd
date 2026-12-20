class_name Rivals
extends RefCounted
## The sector's rival states: where they are, what they decide each quarter and each year, and
## what headquarters sees of the ships they send.
##
## Each quarter a rival weighs what provokes it against what deters it, and may climb a step
## on its ladder or step back down. Each step brings something it does: scouts probing the
## Admiral's systems, claims on empty systems, warships shadowing the Admiral's colonies.

const NAMES: Array[Array] = [
	["the Vel Compact", "VEL"], ["the Ardent Directorate", "ARD"], ["the Free Worlds of Talos", "TAL"],
	["the Ossian Hegemony", "OSS"], ["the Meridian Concord", "MER"], ["the Corvane League", "COR"],
	["the Iskander Protectorate", "ISK"], ["the Halden Union", "HAL"],
]
const COLORS: Array[Color] = [Color("b98cff"), Color("ff6fc8"), Color("ff9a4a")]
const MOST := 3
## Jumps from Sol to a rival's home, tried in turn until one fits, and between rivals.
const HOME_JUMPS: Array[int] = [4, 3, 2]
const APART := 3
## Warships it starts with: this many and up to two more. One rival always has at least STRONG.
const START_WARSHIPS := 2
const STRONG := 4
const MAX_WARSHIPS := 10
const BUILD_PER_YEAR := 0.35
## Jumps from its space that count as its border, and as within its reach.
const NEAR := 2
const REACH := 3
## How far its scouts go, and how long they look around.
const PROBE_JUMPS := 5
const PROBE_STAY: Array[float] = [15.0, 30.0]
## How long its warships hold station in the Admiral's system, and how many go.
const SHADOW_STAY: Array[float] = [60.0, 120.0]
const SHADOW_SHIPS := 2
const MAX_CLAIMS := 3
## The chance of a claim each quarter, for rivals that live to expand and for the others.
const KEEN_CLAIM_CHANCE := 0.35
const CLAIM_CHANCE := 0.15
const MOST_CHANCE := 0.8
## A rival provoked by less than this more than it is deterred may step down anyway.
const CALM_BELOW := 0.15
const CALM_CHANCE := 0.1
## Each year: the chance a rival whose situation has changed changes its intention, and the
## chance any rival drifts to another; both are scaled by its drift.
const CHANGE_CHANCE := 0.5
const DRIFT_CHANCE := 0.04
const REPEAT_CONTACT_DAYS := 45

var list: Array[Rival] = []
var _rng: SimRng


func _init(sim: Simulation) -> void:
	_rng = SimRng.new(sim.seed_value * 13 + 5)
	_place(sim)


func by_id(id: int) -> Rival:
	return list[id] if id >= 0 and id < list.size() else null


static func color(rival: Rival) -> Color:
	return COLORS[rival.id % COLORS.size()]


# ---------- Setup ----------

func _place(sim: Simulation) -> void:
	var names := NAMES.duplicate()
	for i in 1 + _rng.index(MOST):
		var home := _pick_home(sim)
		if home < 0:
			break
		var rival := Rival.new()
		rival.id = list.size()
		var picked: Array = names.pop_at(_rng.index(names.size()))
		rival.name = picked[0]
		rival.tag = picked[1]
		rival.home = home
		rival.systems.append(home)
		var around := Array(sim.lanes[home]).filter(func(id: int) -> bool:
			return id != 0 and sim.stars[id].rival < 0 and sim.hops[id] >= 2 and not _near_other(id, 1))
		for j in mini(1 + _rng.index(2), around.size()):
			rival.systems.append(around.pop_at(_rng.index(around.size())))
		for id in rival.systems:
			sim.stars[id].rival = rival.id
		rival.intention = _rng.index(Rival.Intention.size()) as Rival.Intention
		var first := _rng.index(Rival.Value.size())
		var second := _rng.index(Rival.Value.size() - 1)
		rival.values.assign([first, second + 1 if second >= first else second])
		rival.leading = _rng.index(2)
		rival.warships = START_WARSHIPS + _rng.index(3)
		if rival.values.has(Rival.Value.ACHIEVEMENT):
			rival.skill += 1
		rival.reach = sim.count_hops(rival.systems)
		rival.scout = _detachment(rival, Rival.Kind.SCOUT)
		rival.shadow = _detachment(rival, Rival.Kind.WARSHIPS)
		list.append(rival)
	if not list.is_empty():
		var strongest := list[0]
		for rival in list:
			if rival.warships > strongest.warships:
				strongest = rival
		strongest.warships = maxi(strongest.warships, STRONG)


# A star at the sector's edge, far from Sol and from the other rivals.
func _pick_home(sim: Simulation) -> int:
	for jumps in HOME_JUMPS:
		var options := sim.stars.filter(func(s: StarSystem) -> bool:
			return (s.id != 0 and s.rival < 0 and sim.hops[s.id] >= jumps
					and sim.hops[s.id] < Simulation.UNREACHABLE and not _near_other(s.id, APART - 1)))
		if options.is_empty():
			continue
		options.sort_custom(func(a: StarSystem, b: StarSystem) -> bool:
			return a.x * a.x + a.y * a.y + a.z * a.z > b.x * b.x + b.y * b.y + b.z * b.z)
		var outer := maxi(1, options.size() / 3)
		return options[_rng.index(outer)].id
	return -1


func _near_other(star: int, jumps: int) -> bool:
	return list.any(func(r: Rival) -> bool: return r.reach[star] <= jumps)


func _detachment(rival: Rival, kind: Rival.Kind) -> Rival.Detachment:
	var detachment := Rival.Detachment.new()
	detachment.rival = rival
	detachment.kind = kind
	detachment.track.legs.append(Leg.stay(rival.home, 1.0, 0.0, Leg.FOREVER))
	return detachment


# ---------- As time passes ----------

func run_day(sim: Simulation, day: int) -> void:
	var in_year := day % Economy.YEAR
	if day > 0 and in_year == 0:
		for rival in list:
			_new_year(sim, rival, day)
	if day > 0 and (in_year == 0 or Readiness.QUARTER_DAYS.has(in_year)):
		for rival in list:
			weigh(sim, rival, day)
	_detect(sim, day)


## What provokes a rival and what deters it now, as x and y. It sees the truth within its reach.
func pressure(sim: Simulation, rival: Rival, day: int) -> Vector2:
	var near_colonies := 0
	var open_colonies := 0
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if rival.reach[star] <= NEAR:
			near_colonies += 1
		if rival.reach[star] <= REACH and _frigates_at(sim, star, day) == 0:
			open_colonies += 1
	var near_frigates := 0
	var reach_frigates := 0
	var laid_up := 0
	for ship in sim.ships:
		if ship.role != "frigate" or not ship.alive:
			continue
		if ship.laid_up:
			laid_up += 1
			continue
		var star := sim.economy.system_of(ship, day)
		if star >= 0 and rival.reach[star] <= NEAR:
			near_frigates += 1
		if star >= 0 and rival.reach[star] <= REACH:
			reach_frigates += 1
	var strength := float(maxi(1, rival.warships))
	match rival.intention:
		Rival.Intention.EXPANSIONIST:
			return Vector2(0.2 + 0.25 * near_colonies + (0.15 if not claim_targets(sim, rival).is_empty() else 0.0),
					near_frigates / strength)
		Rival.Intention.OPPORTUNIST:
			return Vector2(0.2 + 0.3 * open_colonies + 0.1 * laid_up, reach_frigates / strength)
		Rival.Intention.DEFENSIVE:
			return Vector2(0.1 + 0.3 * near_frigates + 0.1 * near_colonies, 0.35)
	_choose_target(sim, rival)
	return Vector2(0.4 + (0.2 if rival.target_star >= 0 else 0.0), near_frigates / strength)


func _frigates_at(sim: Simulation, star: int, day: int) -> int:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up and sim.economy.system_of(s, day) == star).size()


## Once a quarter a rival may climb a step or step back down, and then acts on where it stands.
func weigh(sim: Simulation, rival: Rival, day: int) -> void:
	var push := pressure(sim, rival, day)
	rival.deterred = rival.deterred + 1 if push.y > push.x else 0
	var climb := clampf((push.x - push.y) * rival.trait_of("aggression"), 0.0, MOST_CHANCE)
	# With little to provoke it, a rival slowly calms down.
	var calm := CALM_CHANCE if push.x - push.y < CALM_BELOW else 0.0
	var fall := clampf((push.y - push.x + calm) / rival.trait_of("grudge"), 0.0, MOST_CHANCE)
	var top := rival.top_step()
	# Shadowing needs something of the Admiral's to shadow.
	if shadow_target(sim, rival, day) < 0:
		top = mini(top, Rival.Step.CLAIMS)
	var roll := _rng.next()
	if rival.step < top and roll < climb:
		rival.set_step(rival.step + 1, day)
	elif rival.step > 0 and (roll < fall or rival.step > top):
		rival.set_step(rival.step - 1, day)
	_act(sim, rival, day)


func _act(sim: Simulation, rival: Rival, day: int) -> void:
	if rival.step >= Rival.Step.PROBES and rival.scout.is_home(day):
		var targets := probe_targets(sim, rival)
		if not targets.is_empty():
			_dispatch(sim, rival.scout, day, targets[_rng.index(targets.size())],
					lerpf(PROBE_STAY[0], PROBE_STAY[1], _rng.next()))
	elif rival.step < Rival.Step.PROBES:
		_recall(sim, rival.scout, day)
	if rival.step >= Rival.Step.CLAIMS and rival.claims.size() < MAX_CLAIMS:
		var keen := rival.intention in [Rival.Intention.EXPANSIONIST, Rival.Intention.HOSTILE]
		if _rng.next() < (KEEN_CLAIM_CHANCE if keen else CLAIM_CHANCE):
			_claim(sim, rival, day)
	if rival.step >= Rival.Step.SHADOWING and rival.shadow.is_home(day):
		var kept := ceili(rival.warships * 0.5 * rival.trait_of("home_guard"))
		var going := mini(SHADOW_SHIPS, rival.warships - kept)
		var target := shadow_target(sim, rival, day)
		if going > 0 and target >= 0:
			rival.shadow.count = going
			_dispatch(sim, rival.shadow, day, target, lerpf(SHADOW_STAY[0], SHADOW_STAY[1], _rng.next()))
	elif rival.step < Rival.Step.SHADOWING:
		_recall(sim, rival.shadow, day)


func _new_year(sim: Simulation, rival: Rival, day: int) -> void:
	rival.building += BUILD_PER_YEAR * rival.trait_of("arms")
	while rival.building >= 1.0:
		rival.building -= 1.0
		rival.warships = mini(MAX_WARSHIPS, rival.warships + 1)
	if rival.is_divided() and _rng.next() < 0.5:
		rival.leading = 1 - rival.leading
	var drift := rival.trait_of("drift")
	var frigates := sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up).size()
	var to := -1
	match rival.intention:
		Rival.Intention.DEFENSIVE:
			if rival.warships > frigates * 1.3 + 1.0:
				to = Rival.Intention.OPPORTUNIST
		Rival.Intention.EXPANSIONIST:
			if claim_targets(sim, rival).is_empty():
				to = Rival.Intention.HOSTILE
		Rival.Intention.OPPORTUNIST:
			if rival.deterred >= 3:
				to = Rival.Intention.DEFENSIVE
	if to >= 0 and _rng.next() < CHANGE_CHANCE * drift:
		rival.set_intention(to, day)
		return
	if _rng.next() < DRIFT_CHANCE * drift:
		var active := rival.active_values()
		to = _rng.index(Rival.Intention.size())
		if active.has(Rival.Value.POWER):
			to = Rival.Intention.OPPORTUNIST
		elif active.has(Rival.Value.SECURITY):
			to = Rival.Intention.DEFENSIVE
		rival.set_intention(to, day)


# ---------- Where it goes ----------

## Systems the Admiral holds that its scouts can reach: Sol and the colonies.
func probe_targets(sim: Simulation, rival: Rival) -> Array[int]:
	var result: Array[int] = []
	if rival.reach[0] <= PROBE_JUMPS:
		result.append(0)
	for colony in sim.economy.colonies:
		if rival.reach[colony.star.id] <= PROBE_JUMPS and _route_ok(sim, rival, colony.star.id):
			result.append(colony.star.id)
	return result


## Empty systems worth claiming next to its space or its earlier claims, so it spreads one
## jump at a time. A rival that values tradition wants the ones with Rush-era claim names first.
func claim_targets(sim: Simulation, rival: Rival) -> Array[int]:
	var result: Array[int] = []
	var from := sim.count_hops(Array(rival.systems + rival.claims, TYPE_INT, "", null))
	for star in sim.stars:
		if (star.id != 0 and not star.outpost and star.rival < 0 and star.rival_claim < 0
				and star.main_body != null and from[star.id] == 1):
			result.append(star.id)
	if rival.active_values().has(Rival.Value.TRADITION):
		var named := result.filter(func(id: int) -> bool: return sim.stars[id].claim != "")
		if not named.is_empty():
			result.assign(named)
	return result


## The Admiral's system its warships would shadow: the colony it wants if it is hostile,
## otherwise the nearest colony within reach, otherwise a system near its border where the
## Admiral's frigates are. -1 if there is none.
func shadow_target(sim: Simulation, rival: Rival, day: int) -> int:
	if rival.intention == Rival.Intention.HOSTILE:
		_choose_target(sim, rival)
		if rival.target_star >= 0 and _route_ok(sim, rival, rival.target_star):
			return rival.target_star
	var best := -1
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if rival.reach[star] <= REACH and _route_ok(sim, rival, star) and (best < 0 or rival.reach[star] < rival.reach[best]):
			best = star
	if best >= 0:
		return best
	for ship in sim.ships:
		if ship.role == "frigate" and ship.alive and not ship.laid_up:
			var star := sim.economy.system_of(ship, day)
			if star > 0 and rival.reach[star] <= NEAR and sim.stars[star].rival < 0 and _route_ok(sim, rival, star):
				return star
	return -1


# A hostile rival wants the Admiral's colony nearest its space.
func _choose_target(sim: Simulation, rival: Rival) -> void:
	if rival.target_star >= 0 and sim.stars[rival.target_star].outpost:
		return
	rival.target_star = -1
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if rival.target_star < 0 or rival.reach[star] < rival.reach[rival.target_star]:
			rival.target_star = star


# Its ships never pass through Sol on the way somewhere else.
func _route_ok(sim: Simulation, rival: Rival, dest: int) -> bool:
	var route := sim.find_route(rival.home, dest)
	if route.size() < 2:
		return false
	for i in range(1, route.size() - 1):
		if route[i] == 0:
			return false
	return true


func _claim(sim: Simulation, rival: Rival, day: int) -> void:
	var targets := claim_targets(sim, rival)
	if targets.is_empty():
		return
	var star := sim.stars[targets[_rng.index(targets.size())]]
	star.rival_claim = rival.id
	rival.claims.append(star.id)
	var report := sim.send_report(day + sim.courier_delay(star.id, 0.0),
			"CLAIM: %s claims %s and warns other ships away (broadcast on Day %d)." % [
			_capitalized(rival.name), star.full_name(), day], "hos", true)
	report.effect = Simulation.Effect.RIVAL_CLAIM
	report.star = star.id
	report.rival = rival


static func _capitalized(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


# Sends a scout or warships from home to a star, to stay a while and come home.
func _dispatch(sim: Simulation, detachment: Rival.Detachment, day: int, target: int, stay: float) -> void:
	var home := detachment.rival.home
	var route := sim.find_route(home, target)
	if route.size() < 2:
		return
	var legs := detachment.track.legs
	var i := detachment.track.leg_index_at(day)
	var waiting: Leg = legs[i]
	legs.resize(i)
	legs.append(Leg.stay(home, 1.0, waiting.t0, day))
	var t := float(day)
	for k in range(1, route.size()):
		legs.append(Leg.jump(route[k - 1], route[k], t, t + Simulation.JUMP_DAYS))
		t += Simulation.JUMP_DAYS
	legs.append(Leg.stay(target, 1.0, t, t + stay))
	t += stay
	for k in range(route.size() - 1, 0, -1):
		legs.append(Leg.jump(route[k], route[k - 1], t, t + Simulation.JUMP_DAYS))
		t += Simulation.JUMP_DAYS
	legs.append(Leg.stay(home, 1.0, t, Leg.FOREVER))
	detachment.target = target
	detachment.home_by = t


# Turns a detachment for home from wherever it is.
func _recall(sim: Simulation, detachment: Rival.Detachment, day: int) -> void:
	if detachment.home_by <= day:
		return
	var legs := detachment.track.legs
	var i := detachment.track.leg_index_at(day)
	var leg: Leg = legs[i]
	var from: int
	var t: float
	if leg.kind == Leg.Kind.JUMP:
		legs.resize(i + 1)
		from = leg.to_star
		t = leg.t1
	else:
		legs.resize(i)
		legs.append(Leg.stay(leg.star, 1.0, leg.t0, day))
		from = leg.star
		t = day
	var route := sim.find_route(from, detachment.rival.home)
	for k in range(1, route.size()):
		legs.append(Leg.jump(route[k - 1], route[k], t, t + Simulation.JUMP_DAYS))
		t += Simulation.JUMP_DAYS
	legs.append(Leg.stay(detachment.rival.home, 1.0, t, Leg.FOREVER))
	detachment.home_by = t


# ---------- What headquarters sees ----------

# Once a day, each rival scout or warship in a system with one of the Admiral's ships or
# outposts is reported.
func _detect(sim: Simulation, day: int) -> void:
	for rival in list:
		for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
			if detachment.is_home(day):
				continue
			var state := detachment.track.state_at(day)
			if state.is_jumping():
				continue
			var seen := sim.lookout(state.star, day)
			if seen[0] == INF:
				continue
			# Once a trip for each system it stops in, and not again soon after.
			if detachment.seen_star == state.star and (detachment.seen_trip == detachment.home_by
					or day - detachment.seen_day < REPEAT_CONTACT_DAYS):
				continue
			detachment.seen_trip = detachment.home_by
			var first := detachment.seen_day < 0
			detachment.seen_star = state.star
			detachment.seen_day = day
			var star := sim.stars[state.star]
			var holding := state.star == detachment.target
			var text: String
			if detachment.kind == Rival.Kind.SCOUT:
				text = "CONTACT: a scout ship of %s at %s on Day %d%s." % [rival.name, star.full_name(), day, seen[1]]
			else:
				text = "CONTACT: %d warship%s of %s at %s on Day %d%s, %s." % [
						detachment.count, "" if detachment.count == 1 else "s", rival.name, star.full_name(), day,
						seen[1], "holding station" if holding else "passing through"]
			var report := sim.send_report(day + seen[0], text, "hos", detachment.kind == Rival.Kind.WARSHIPS or first)
			report.effect = Simulation.Effect.RIVAL_SIGHTED
			report.detachment = detachment
			report.rival = rival
			report.star = state.star
			report.day = day


## News of a rival's ships reached headquarters.
static func sighted(detachment: Rival.Detachment, star: int, day: int, heard: float) -> void:
	if detachment.known_star >= 0 and detachment.known_day >= day:
		return
	detachment.known_star = star
	detachment.known_day = day
	detachment.known_heard = heard
