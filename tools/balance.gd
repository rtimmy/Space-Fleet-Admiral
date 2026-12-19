extends SceneTree
## Plays many sectors with simple scripted commanders and prints how home fares.
## Run: godot --headless --path . --script res://tools/balance.gd
##
## idle: gives no orders. steady: surveys, settles the best worlds, keeps them supplied
## and guarded. convoy: the same, but its frigates escort freighters instead of standing
## guard. dutiful: like steady, but puts what the council asks for first.
## hunter: like dutiful, but keeps a squadron of up to three frigates hunting raiders, and
##   promotes its leader to Captain when it can, for the squadron's bonus.
## alone: like dutiful, but sends every new ship out under its first officer.
## greedy: settles anything, anywhere, and builds only colony ships.

const YEARS := 20
const HUNTERS := 3
const SEEDS := [1977, 42, 7, 99, 1234, 5150]

# Mandates met and failed, by kind.
var _outcomes := {}


func _init() -> void:
	for era_name in Era.NAMES:
		for style: String in ["idle", "steady", "dutiful", "hunter", "alone", "convoy", "greedy"]:
			print("\n%s / %s   condition by year (0 crisis .. 4 thriving)" % [era_name, style])
			for seed_value: int in SEEDS:
				_play(seed_value, era_name, style)
			for kind: Mandate.Kind in _outcomes:
				print("      %s: met %d, failed %d" % [Mandate.Kind.keys()[kind], _outcomes[kind][0], _outcomes[kind][1]])
			_outcomes.clear()
	quit()


func _play(seed_value: int, era_name: String, style: String) -> void:
	var sim := Simulation.new(seed_value, era_name)
	var eco := sim.economy
	var line := ""
	var shortfalls := 0
	var started := Time.get_ticks_msec()
	for year in YEARS:
		for step in 73:
			sim.advance(5.0, false)
			if style != "idle":
				_command(sim, style)
		line += str(int(eco.condition))
		if eco.shortfall > 0.0:
			shortfalls += 1
	var stages := [0, 0, 0, 0]
	for colony in eco.colonies:
		stages[colony.stage] += 1
	var raids := 0
	for entry in sim.log_entries:
		if entry.text.begins_with("RAID"):
			raids += 1
	var gov := sim.government
	var grades := ""
	for review in gov.reviews:
		grades += Review.GRADES[review.grade]
		for mandate in review.settled:
			var tally: Array = _outcomes.get_or_add(mandate.kind, [0, 0])
			tally[0 if mandate.state == Mandate.State.MET else 1] += 1
	var mishaps := 0
	for entry in sim.log_entries:
		mishaps += int(entry.text.begins_with("MISHAP") or entry.text.begins_with("LOST"))
	var left := sim.roster.officers.size() - sim.roster.serving().size()
	var lost := sim.roster.losses(0.0, INF)
	print("         grades %s  confidence %d  removed %d%s  officers %d (%d idle, %d left)  late mishaps %d lost %d  battles %d (%d drilled) clans beaten %d frigates lost %d" % [
			grades, gov.confidence, gov.removals, "  OVER" if gov.ending else "", sim.roster.serving().size(),
			sim.roster.idle().size(), left, mishaps, lost,
			sim.combat.battles.size(), sim.combat.battles.filter(func(b: Battle) -> bool:
				return b.units.any(func(u: Battle.Unit) -> bool: return u.drill > 0)).size(),
			sim.combat.clans_beaten(0.0, INF), sim.combat.frigates_lost(0.0, INF)])
	var bands := sim.raiders.filter(func(r: Raider) -> bool: return not r.destroyed).map(
			func(r: Raider) -> int: return r.hulls.size())
	print("         clans now %s, %d joined others" % [bands, sim.raiders.filter(
			func(r: Raider) -> bool: return r.joined != null).size()])
	print("  %5d  %s  stages %s  budget %.0f upkeep %.0f funds %.0f  materials %.2f room %.2f  ships %d raiders %d raids %d short %d  (%d ms)" % [
			seed_value, line, stages, eco.budget, eco.upkeep, eco.funds, eco.materials_ratio(sim.now),
			eco.room_ratio(sim.now), sim.ships.filter(func(s: Ship) -> bool: return s.alive).size(),
			sim.raiders.size(), raids, shortfalls, Time.get_ticks_msec() - started])


func _command(sim: Simulation, style: String) -> void:
	_staff(sim, style)
	var eco := sim.economy
	if eco.shortfall > 0.0:
		eco.ask_council(sim)
	var targeted := {}
	for ship in sim.ships:
		if ship.alive and ship.ordered_star >= 0:
			targeted[ship.role + str(ship.ordered_star)] = true

	if style in ["dutiful", "alone", "hunter"]:
		_obey(sim, targeted)

	if style == "hunter":
		_raise_hunters(sim)
	# Every request to come home for repairs is granted.
	for ship in sim.ships:
		if ship.request_known:
			sim.send_home(ship)
	for ship in sim.ships:
		if (ship.gone or ship.laid_up or ship.damage_known or ship.unconfirmed_orders() > 0 or ship.ordered_hunting
				or ship.ordered_leader >= 0):
			continue
		var state := sim.last_known(ship).state
		if state.kind != Leg.Kind.STAY or state.f > 0.0:
			continue
		var dest := -1
		var body: SystemBody = null
		match ship.role:
			"survey":
				dest = _nearest(sim, func(s: StarSystem) -> bool:
					return not s.surveyed and not targeted.has("survey%d" % s.id))
			"colony":
				dest = _best_site(sim, style, targeted)
				if dest > 0:
					body = sim.stars[dest].main_body
			"freighter":
				_assign_route(sim, ship)
			"frigate":
				if style == "convoy":
					_assign_escort(sim, ship)
				elif eco.colony_at(state.star) == null:
					dest = _unserved(sim, targeted, "frigate")
		if dest > 0 and dest != state.star:
			targeted[ship.role + str(dest)] = true
			sim.order_ship(ship, dest, body)

	if eco.construction.size() > 0:
		return
	if style == "greedy":
		if eco.can_build("colony"):
			eco.build(sim, "colony")
		return
	var count := {"survey": 0, "freighter": 0, "frigate": 0, "colony": 0}
	for ship in sim.ships:
		if ship.alive:
			count[ship.role] += 1
	var want := "colony"
	if style in ["dutiful", "alone", "hunter"]:
		count.frigate -= int(_asked(sim, Mandate.Kind.GUARD) != null) + int(_asked(sim, Mandate.Kind.FRIGATES) != null)
	if style == "hunter" and eco.colonies.size() >= 5:
		count.frigate -= HUNTERS
	if count.freighter < sim.freight.total_wanted(sim):
		want = "freighter"
	elif count.frigate < (eco.colonies.size() + 1) / 2:
		want = "frigate"
	elif count.colony > 0:
		return
	# Leave room in the budget for the new ship's upkeep.
	if eco.can_build(want) and eco.upkeep + 2.0 < eco.budget * 0.9:
		eco.build(sim, want)


# Recruits whoever suits some ship, trains those with nothing to do and fills empty ships.
func _staff(sim: Simulation, style: String) -> void:
	var roster := sim.roster
	if style == "alone":
		return
	var best: Officer
	for candidate in roster.candidates:
		for role: String in Officer.ROLE_SKILLS:
			if candidate.fit(role, true) >= Officer.Fit.FAIR:
				best = candidate
	if best:
		roster.recruit(sim, best)
	roster.auto_assign(sim)
	for officer in roster.idle():
		if sim.now - officer.idle_since > 100.0:
			roster.train(sim, officer, [Officer.Skill.TACTICS, Officer.Skill.LEADERSHIP][officer.id % 2])


# Puts frigates at Sol into a hunting squadron once there are guards for the colonies,
# and tops it up when it is back at Sol.
func _raise_hunters(sim: Simulation) -> void:
	var frigates := sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate" and not s.gone and not s.laid_up)
	var hunting := frigates.filter(func(s: Ship) -> bool: return s.ordered_hunting or s.ordered_leader >= 0)
	var docked := frigates.filter(func(s: Ship) -> bool: return Roster.is_open(sim, s) and s.captain >= 0)
	if hunting.is_empty() and docked.size() >= 2:
		for ship: Ship in docked.slice(1, HUNTERS):
			sim.combat.join(sim, ship, docked[0])
		sim.set_hunting(docked[0], true)
	# A squadron back at Sol takes on frigates waiting there.
	for head: Ship in hunting:
		if head.ordered_leader < 0 and docked.has(head):
			for ship: Ship in docked:
				if Combat.known_squadron(sim, head).size() < HUNTERS and Combat.can_join(sim, ship, head):
					sim.combat.join(sim, ship, head)
	for ship in hunting:
		var captain := sim.roster.captain_of(ship)
		if ship.ordered_leader < 0 and captain and captain.rank < Combat.SQUADRON_RANK:
			sim.roster.promote(sim, captain)


func _asked(sim: Simulation, kind: Mandate.Kind) -> Mandate:
	for mandate in sim.government.mandates:
		if mandate.kind == kind and mandate.state == Mandate.State.OPEN:
			return mandate
	return null


# Sends ships where the council wants them, if any are free.
func _obey(sim: Simulation, targeted: Dictionary) -> void:
	for pair: Array in [[Mandate.Kind.GUARD, "frigate"], [Mandate.Kind.SURVEY_STAR, "survey"]]:
		var mandate := _asked(sim, pair[0])
		if mandate == null or targeted.has(pair[1] + str(mandate.star)):
			continue
		for ship in sim.ships:
			var state := sim.last_known(ship).state
			if (ship.role == pair[1] and not ship.laid_up and ship.unconfirmed_orders() == 0
					and state.kind == Leg.Kind.STAY and state.f <= 0.0 and state.star != mandate.star
					and (ship.role == "survey" or sim.economy.colony_at(state.star) == null)):
				targeted[pair[1] + str(mandate.star)] = true
				sim.order_ship(ship, mandate.star)
				break


# Sends an unused freighter to the colony that is shortest of them.
func _assign_route(sim: Simulation, ship: Ship) -> void:
	if ship.ordered_duty:
		return
	var best: Colony
	var best_share := 1.0
	for colony in sim.economy.known_colonies(sim.now):
		var share := (float(sim.freight.freighters_serving(sim, colony.star.id).size())
				/ sim.freight.freighters_wanted(sim, colony))
		if share < best_share:
			best = colony
			best_share = share
	if best:
		sim.freight.assign(sim, ship, 0, best.star.id)


# Gives an unused frigate the freighters of the first route without an escort.
func _assign_escort(sim: Simulation, frigate: Ship) -> void:
	if frigate.ordered_duty:
		return
	for ship in sim.ships:
		if ship.role == "freighter" and ship.ordered_duty and ship.ordered_duty.escort < 0:
			for other in sim.freight.freighters_serving(sim, ship.ordered_duty.to):
				sim.freight.set_escort(sim, other, frigate)
			return


func _nearest(sim: Simulation, wanted: Callable) -> int:
	var best := -1
	for star in sim.stars:
		if star.id > 0 and sim.hops[star.id] < Simulation.UNREACHABLE and wanted.call(star):
			if best < 0 or sim.hops[star.id] < sim.hops[best]:
				best = star.id
	return best


func _best_site(sim: Simulation, style: String, targeted: Dictionary) -> int:
	var best := -1
	var best_score := 0.0
	var rich := (style in ["dutiful", "alone", "hunter"] and _asked(sim, Mandate.Kind.SETTLE_RICH) != null and sim.stars.any(
			func(s: StarSystem) -> bool:
				return (s.id != 0 and s.surveyed and not s.outpost and s.resources == "exotic"
						and sim.economy.hub_jumps[s.id] <= Economy.REACH)))
	for star in sim.stars:
		if (star.id == 0 or star.outpost or star.main_body == null or targeted.has("colony%d" % star.id)
				or sim.hops[star.id] >= Simulation.UNREACHABLE):
			continue
		if style == "greedy":
			return star.id
		if not star.surveyed or (star.world == "none" and not rich) or sim.economy.hub_jumps[star.id] > Economy.REACH:
			continue
		if rich and star.resources != "exotic":
			continue
		var body := star.main_body
		var score: float = (body.output * Economy.TIER_VALUE[body.resources] + body.capacity * 0.3) / (1.0 + sim.hops[star.id])
		if score > best_score:
			best_score = score
			best = star.id
	return best


func _unserved(sim: Simulation, targeted: Dictionary, role: String) -> int:
	for colony in sim.economy.colonies:
		if not targeted.has(role + str(colony.star.id)):
			return colony.star.id
	return -1
