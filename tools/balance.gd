extends SceneTree
## Plays many sectors with simple scripted commanders and prints how home fares.
## Run: godot --headless --path . --script res://tools/balance.gd
##
## idle: gives no orders. steady: surveys, settles the best worlds, keeps them supplied
## and guarded. convoy: the same, but its frigates escort cargo transports instead of standing
## guard. dutiful: like steady, but puts what the council asks for first.
## hunter: like dutiful, but once it has five colonies it builds three more frigates, holds
##   them at Sol until all three are there, and sends them hunting as a squadron. It tops the
##   squadron up when it is back at Sol and promotes its leader to Captain when it can, for
##   the squadron's bonus.
## group: like hunter, but grows the hunting squadron into a group of three squadrons of
##   three, adding a squadron whenever three more frigates wait at Sol, and promotes the
##   group's lead captain to Commodore when it can, for the group's bonus.
##   Both also draw red lines around the two colonies nearest a rival's space, and ask the
##   council for war when one is crossed.
## alone: like dutiful, but sends every new ship out under its first officer.
## patrol: like dutiful, but each free frigate patrols two or three nearby colonies that no
##   other frigate covers, rather than standing guard at one.
## greedy: settles anything, anywhere, and builds only colony ships.
## force: like hunter, but refuses orders to talk, shows the flag in rivals' claims, puts uprisings
##   down by force, stands by officers who fire first, never gives in to an ultimatum, asks for no
##   armistice, recognizes no new state and occupies the lost colonies it finds. In a war it lands
##   troops at the rival's nearest colony, and advises the council to keep what it takes.
## giveback: like force, but advises the council to give every world taken in a war back.
## settle: like force, but advises the council to take every peace a rival offers, where
##   force and giveback advise against it. The peace bot also takes them, and the rest keep quiet.
## peace: like dutiful, but refuses orders to use force and won't show the flag, punishes officers
##   who fire first, gives in to every ultimatum, asks for an armistice as soon as it can,
##   dissents from every war, leaves colonies that rivals took be, wins over the lost colonies it
##   finds, and sends every rival an envoy each year, quietly if the council won't.
##
## The other bots that follow mandates do about a lost colony what the council asks.
## The bots that follow mandates (dutiful, hunter, group, alone and patrol) also give in to an
## ultimatum when they are outgunned, and refuse it otherwise. The rest let it lapse. They relieve
## a blockaded colony when they have as many free frigates as there are warships.

const YEARS := 20
## The bots that follow mandates, and those that hunt raiders in formation.
const FOLLOWS := ["dutiful", "alone", "hunter", "group", "patrol", "force", "giveback", "settle", "peace"]
const HUNTS := ["hunter", "group", "force", "giveback", "settle"]
## Those that use force wherever they can.
const TAKES := ["force", "giveback", "settle"]
## Troop transports they build for a war with a rival that has colonies in reach.
const REGIMENTS := 3
## How long frigates wait at Sol for transports to sail with.
const CONVOY_WAIT := 200.0
## How long the frigates stay at a world taken from a rival, for its counterattack.
const STAY_DAYS := 240.0
const HUNTERS := 3
const GROUP_HUNTERS := 9
const SEEDS := [1977, 42, 7, 99, 1234, 5150]

# Mandates met and failed, by kind.
var _outcomes := {}
## What moved the state, summed over all games, by cause.
var _drift_totals := {}
# The hunter's squadron leader while it is called back to Sol, or -1.
var _recalled := -1
# Frigates called to Sol for a review of the fleet, or to form a squadron for a drill, by id.
# Frigates gathered to break a blockade, and where.
var _relief: Array[Ship] = []
## Frigates sent to win back an occupied colony, and where.
var _retakers: Array[Ship] = []
var _retake_star := -1
## When the frigates for a landing were first all at Sol, or -1.
var _gathered := -1.0
var _relief_star := -1
var _reviewing := {}
var _drilling := {}


func _init() -> void:
	for era_name in Era.NAMES:
		for style: String in ["idle", "steady", "dutiful", "hunter", "group", "alone", "convoy", "patrol", "greedy", "force", "giveback", "settle", "peace"]:
			print("\n%s / %s   condition by year (0 crisis .. 4 thriving)" % [era_name, style])
			for seed_value: int in SEEDS:
				_play(seed_value, era_name, style)
			print("      drift by cause: %s" % str(_drift_totals))
			_drift_totals.clear()
			for kind: Mandate.Kind in _outcomes:
				print("      %s: met %d, failed %d" % [Mandate.Kind.keys()[kind], _outcomes[kind][0], _outcomes[kind][1]])
			_outcomes.clear()
	quit()


func _play(seed_value: int, era_name: String, style: String) -> void:
	_recalled = -1
	_reviewing.clear()
	_drilling.clear()
	_relief.clear()
	_retakers.clear()
	_retake_star = -1
	_gathered = -1.0
	_relief_star = -1
	var sim := Simulation.new(seed_value, era_name)
	var eco := sim.economy
	var line := ""
	var shortfalls := 0
	var started := Time.get_ticks_msec()
	for year in YEARS:
		for step in 73:
			sim.advance(5.0, false)
			# A player has to approve each readiness report to restart the clock. Bots ask
			# for no change to the split, so the council's answer is its own pull.
			if sim.readiness.draft():
				if style in HUNTS and sim.readiness.draft().quarter == 4:
					_ask_for_ships(sim)
				sim.readiness.approve(sim)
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
	print("         grades %s  confidence %d  removed %d%s  officers %d (%d idle, %d left)  late mishaps %d lost %d  battles %d (%d drilled, %d grouped) clans beaten %d frigates lost %d" % [
			grades, gov.confidence, gov.removals, "  OVER" if gov.ending else "", sim.roster.serving().size(),
			sim.roster.idle().size(), left, mishaps, lost,
			sim.combat.battles.size(), sim.combat.battles.filter(func(b: Battle) -> bool:
				return b.units.any(func(u: Battle.Unit) -> bool: return u.drill > 0)).size(),
			sim.combat.battles.filter(func(b: Battle) -> bool:
				return b.units.any(func(u: Battle.Unit) -> bool: return u.drill >= Battle.GROUP_DRILL)).size(),
			sim.combat.clans_beaten(0.0, INF), sim.combat.frigates_lost(0.0, INF)])
	var bands := sim.raiders.filter(func(r: Raider) -> bool: return not r.destroyed).map(
			func(r: Raider) -> int: return r.hulls.size())
	var rivals: Array[String] = []
	for rival in sim.rivals.list:
		rivals.append("%s %s step %d (max %d) war %d lost %d claims %d changes %d rules %s trust %d" % [rival.tag,
				Rival.INTENTION_NAMES[rival.intention].left(3), rival.step, rival.highest_step(), rival.warships,
				rival.losses, rival.claims.size(), rival.history.filter(func(e: Array) -> bool: return e[1] < 0).size(),
				Rival.RULES_NAMES[rival.rules], roundi(rival.trust)] + " cred %d" % roundi(rival.credibility))
	rivals.append("incidents %d" % sim.rivals.incidents.size())
	var forward_built := sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("Construction of") and e.text.contains("forward shipyard")).size()
	rivals.append("shipyards %d (%d open), %d ships built forward, %d raids" % [sim.economy.shipyards.size(),
			sim.economy.shipyards.values().filter(func(y: Economy.Shipyard) -> bool: return y.is_ready(sim.now)).size(),
			forward_built, sim.economy.shipyards.values().reduce(func(n: int, y: Economy.Shipyard) -> int:
				return n + y.raids, 0)])
	var drift := sim.government.drift
	for cause: String in drift.totals:
		_drift_totals[cause] = _drift_totals.get(cause, 0.0) + drift.totals[cause]
	rivals.append("regime %s, alignment %d, crossings %d, seats H%d D%d I%d" % [sim.government.regime_name(),
			roundi(sim.government.alignment), drift.crossings.size(), sim.government.seats(Councillor.Faction.HAWKS),
			sim.government.seats(Councillor.Faction.DOVES), sim.government.seats(Councillor.Faction.INDUSTRIALISTS)])
	var cred := sim.credibility
	var cred_up := cred.changes.filter(func(c: Array) -> bool: return c[2] > 0.0).size()
	var cred_down := cred.changes.filter(func(c: Array) -> bool: return c[2] < 0.0).size()
	rivals.append("credibility changes +%d -%d, red lines %d, crossings %d, held %d, failed %d, requested wars %d" % [
			cred_up, cred_down, cred.red_lines.size(), cred.crossings.size(),
			cred.crossings.filter(func(c: Credibility.Crossing) -> bool: return c.held).size(),
			cred.crossings.filter(func(c: Credibility.Crossing) -> bool: return c.failed).size(),
			sim.war.motions.filter(func(m: War.Motion) -> bool: return m.requested).size()])
	var outcomes := {}
	for envoy in sim.diplomacy.envoys:
		var key: String = Diplomacy.Outcome.keys()[envoy.outcome].to_lower()
		outcomes[key] = outcomes.get(key, 0) + 1
	rivals.append("envoys %s; treaties %d, broken %d" % [str(outcomes), sim.diplomacy.treaties.size(),
			sim.diplomacy.treaties.filter(func(t: Diplomacy.Treaty) -> bool: return not t.in_force).size()])
	var breaches := 0
	var seen := 0
	var false_seen := 0
	var decided := [0, 0, 0]
	for treaty in sim.diplomacy.treaties:
		breaches += treaty.cheats.size()
		seen += treaty.sightings.filter(func(it: Diplomacy.Sighting) -> bool: return it.real).size()
		false_seen += treaty.sightings.filter(func(it: Diplomacy.Sighting) -> bool: return not it.real).size()
		for decision in treaty.decisions:
			decided[decision[1]] += 1
	rivals.append("breaches %d, sighted %d (+%d false), council ignored %d, protested %d, suspended %d" % [
			breaches, seen, false_seen, decided[0], decided[1], decided[2]])
	var theirs := 0
	var ours := 0
	var claimed := 0
	for treaty in sim.diplomacy.treaties:
		theirs += treaty.recognized.size()
		ours += treaty.ours.size()
		claimed += treaty.cheats.filter(func(c: Diplomacy.Cheat) -> bool: return c.kind == Diplomacy.Breach.CLAIM).size()
	rivals.append("recognized theirs %d, ours %d, claimed ours anyway %d" % [theirs, ours, claimed])
	rivals.append("war motions %d, passed %d" % [sim.war.motions.filter(func(m: War.Motion) -> bool: return not m.armistice).size(),
			sim.war.motions.filter(func(m: War.Motion) -> bool: return m.passed and not m.armistice).size()])
	rivals.append("flag shown %d frigate-days, objections %d, incursions %d, answered %d (stopped %d of %d)" % [
			roundi(sim.rivals.flag_total), sim.rivals._objected.size(), sim.rivals.incursions, sim.rivals.answers,
			sim.rivals.answer_stops, sim.rivals.stops])
	var truces := sim.war.armistices
	rivals.append("armistices asked %d, approved %d, signed %d, refused %d, lapsed %d, broken %d" % [
			sim.war.motions.filter(func(m: War.Motion) -> bool: return m.armistice).size(), truces.size(),
			truces.filter(func(a: War.Armistice) -> bool: return a.signed >= 0.0).size(),
			truces.filter(func(a: War.Armistice) -> bool: return a.refused).size(),
			truces.filter(func(a: War.Armistice) -> bool: return a.lapsed).size(),
			truces.filter(func(a: War.Armistice) -> bool: return a.resumed).size()])
	var peaces := sim.diplomacy.treaties.filter(func(t: Diplomacy.Treaty) -> bool: return t.peace and t.heard >= 0.0)
	var peace_outcomes := {}
	for envoy in sim.diplomacy.envoys:
		if envoy.peace:
			var key: String = Diplomacy.Outcome.keys()[envoy.outcome].to_lower()
			peace_outcomes[key] = peace_outcomes.get(key, 0) + 1
	rivals.append("peace envoys %s" % peace_outcomes)
	rivals.append("peace votes %d, passed %d, made %d, colonies ceded %d" % [sim.war.peace_votes.size(),
			sim.war.peace_votes.filter(func(v: Array) -> bool: return v[4]).size(), peaces.size(),
			peaces.filter(func(t: Diplomacy.Treaty) -> bool: return t.ceded >= 0).size()])
	rivals.append("ultimatums %d (%s)" % [sim.rivals.ultimatums.size(), ",".join(sim.rivals.ultimatums.map(func(u: Rivals.Ultimatum) -> String: return ["H", "P", "D"][u.demand] + ("+" if u.answer == Rivals.Answer.GIVE_IN else "")))])
	rivals.append("blockades %d (%s)" % [sim.rivals.blockades.list.size(), ",".join(sim.rivals.blockades.list.map(
			func(b: Blockades.Blockade) -> String: return ("en route" if not b.begun and b.is_active() else "gone" if not b.begun
					else "on" if b.is_active() else ["", "broken", "taken", "lifted"][b.outcome]) + (" fought" if b.fought else "")))])
	rivals.append("uprisings %d (%s)" % [sim.uprisings.list.size(), ",".join(sim.uprisings.list.map(
			func(u: Uprisings.Uprising) -> String: return Uprisings.Outcome.keys()[u.outcome]))])
	rivals.append("independent %d joined %d courted %d" % [sim.independence.declarations.size(), sim.independence.joined, sim.independence.courtships.size()])
	rivals.append("opinion %d/%d elections %s" % [roundi(sim.opinion.support), roundi(sim.opinion.appetite),
			"".join(sim.opinion.elections.map(func(e: Opinion.Election) -> String: return "-" if e.winner < 0 else "HDI"[e.winner]))])
	var asked := sim.separatism.petitions
	rivals.append("petitions %d (%s), granted %d, promises missed %d, slowdowns %d, loyalty %s" % [asked.size(),
			",".join(asked.map(func(p: Separatism.Petition) -> String: return ["S", "P", "Q", "V"][p.demand])),
			asked.filter(func(p: Separatism.Petition) -> bool: return p.settled and p.answer == Separatism.Answer.AGREE).size(),
			sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool: return e.text.contains("you promised.")).size(),
			sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("SLOWDOWN")).size(),
			sim.economy.colonies.map(func(c: Colony) -> int: return roundi(c.loyalty))])
	rivals.append("promises broken %d" % sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("BROKEN PROMISE")).size())
	print("         rivals: %s" % "; ".join(rivals))
	# How well the Director did: intentions named rightly, and levels that matched what the
	# rival really reached the next year (or too high, or too low).
	var named := 0
	var judged := 0
	var levels := [0, 0, 0]
	for assessment in sim.intel.assessments:
		for estimate in assessment.estimates:
			if estimate.intention >= 0:
				judged += 1
				named += int(estimate.intention == estimate.truth)
			var until := assessment.day + Economy.YEAR
			if until > sim.now:
				continue
			var truth := Intel.level_of(sim.intel.dossier(estimate.rival).highest_heard(assessment.day, until))
			levels[0 if estimate.director_level == truth else 1 if estimate.director_level > truth else 2] += 1
	print("         intel: %s, intentions right %d of %d, levels right %d, high %d, low %d" % [
			Intel.SLANT_NAMES[sim.intel.slant], named, judged, levels[0], levels[1], levels[2]])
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

	var obeys := style in FOLLOWS
	for petition in sim.separatism.waiting(sim):
		# Those that never send a frigate where it is asked for don't promise one.
		sim.separatism.reply(sim, petition, petition.demand != Separatism.Demand.PROTECTION or obeys and Mandate.frigates(sim) > 0)
	for demand in sim.demands.waiting(sim):
		# Those with frigates to spare refuse, and the others pay.
		sim.demands.reply(sim, demand, Demands.Answer.PAY if Mandate.frigates(sim) <= demand.count
				else Demands.Answer.REFUSE)
	if sim.reserve.offer(sim):
		sim.reserve.call_up(sim, Reserve.Price.CONFIDENCE if sim.government.confidence >= 50.0 else Reserve.Price.BUDGET)
	for declaration in sim.independence.open():
		sim.independence.answer(sim, declaration, style not in TAKES, sim.now)
	for uprising in sim.uprisings.known(sim):
		if style in TAKES:
			sim.uprisings.choose(sim, uprising, Uprisings.Choice.FORCE)
		elif uprising.choice == Uprisings.Choice.NONE:
			sim.uprisings.choose(sim, uprising, Uprisings.Choice.PROMISE if Uprisings.can_promise(uprising) else Uprisings.Choice.CHARTER)
	var held := {}
	if style in TAKES and _conquest(sim, style):
		_stand_down_hunters(sim)
	elif style in HUNTS:
		held = _raise_hunters(sim, GROUP_HUNTERS if style == "group" else HUNTERS)
	if style in HUNTS:
		_hold_red_lines(sim)
	if style in ["force", "giveback", "settle", "peace"]:
		_take_sides(sim, style)
	if style in FOLLOWS:
		_review_fleet(sim, held)
		_relieve(sim, held)
		if style != "peace":
			_win_back(sim, held, style)
		_send_troops(sim, style, held)
		_deal_with_lost(sim, style, held)
		_drill(sim, held)
		_draw_asked_line(sim)
		_obey(sim, targeted, held, style)
		_watch_rival(sim, held)
		if style == "peace":
			_propose_envoy(sim)
		_carry_envoy(sim, held)
		_report_breaches(sim)
		if style not in TAKES:
			_seek_armistice(sim, style, held)
		_answer_ultimatums(sim, style)
		_keep_promises(sim)

	# Every request to come home for repairs is granted.
	for ship in sim.ships:
		if ship.request_known:
			sim.send_home(ship)
	for ship in sim.ships:
		if (ship.gone or ship.laid_up or ship.damage_known or ship.unconfirmed_orders() > 0 or ship.ordered_hunting
				or ship.ordered_leader >= 0 or held.has(ship.id) or not ship.ordered_patrol.is_empty()):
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
				dest = _mine_site(sim, style, targeted)
				if dest > 0:
					body = sim.stars[dest].rich_belt()
				else:
					dest = _best_site(sim, style, targeted)
					if dest > 0:
						body = sim.stars[dest].main_body
			"cargo":
				# One at Sol waits for the parts of a depot the council asked for.
				if not (state.star == 0 and _depot_due(sim, style)):
					_assign_route(sim, ship)
			"frigate":
				if style == "convoy":
					_assign_escort(sim, ship)
				elif style == "patrol":
					dest = _assign_patrol(sim, ship, targeted, state.star)
				elif eco.colony_at(state.star) == null or _demilitarized(sim, state.star):
					dest = _unserved(sim, targeted, "frigate")
		if dest > 0 and dest != state.star:
			targeted[ship.role + str(dest)] = true
			_order(sim, ship, dest, body)

	_build_shipyard(sim, style)
	_build_depot(sim, style)
	if style in FOLLOWS:
		_post_corvettes(sim)
	# The transports for a war are ordered together, as many as there is money for.
	var wanted := _transports_wanted(sim, style)
	if eco.construction.all(func(o: Economy.Construction) -> bool: return o.role == "transport"):
		for i in wanted:
			if eco.can_build("transport") and eco.upkeep + 2.0 * (i + 1) < eco.budget * 0.9:
				eco.build(sim, "transport")
	if eco.construction.size() > 0:
		return
	# Saving up for the shipyard the council asked for.
	if style in FOLLOWS and _asked(sim, Mandate.Kind.BASING) != null \
			and not eco.shipyards.has(_asked(sim, Mandate.Kind.BASING).star):
		return
	if style == "greedy":
		if eco.can_build("colony"):
			eco.build(sim, "colony")
		return
	var count := {"survey": 0, "cargo": 0, "frigate": 0, "colony": 0, "envoy": 0, "transport": 0, "tanker": 0}
	for ship in sim.ships:
		if ship.alive and not ship.reserve:
			count[ship.role] += 1
	var want := "colony"
	if style in FOLLOWS:
		count.frigate -= (int(_asked(sim, Mandate.Kind.GUARD) != null) + int(_asked(sim, Mandate.Kind.FRIGATES) != null)
				+ int(_asked(sim, Mandate.Kind.FRONTIER) != null))
	if style in HUNTS and eco.colonies.size() >= 5:
		count.frigate -= GROUP_HUNTERS if style == "group" else HUNTERS
	if count.cargo < sim.freight.total_wanted(sim):
		want = "cargo"
	elif count.frigate < (eco.colonies.size() + 1) / 2:
		want = "frigate"
	elif count.colony > 0:
		return
	# An envoy ship, when the Doves ask for one, or for the dutiful bot once they hold two seats.
	if count.envoy == 0 and want != "cargo" and style in FOLLOWS and (
			_asked(sim, Mandate.Kind.ENVOY_SHIP) != null
			or style in ["dutiful", "peace"] and sim.government.seats(Councillor.Faction.DOVES) >= 2):
		want = "envoy"
	# Leave room in the budget for the new ship's upkeep. Frigates are built at a forward
	# shipyard when one is open.
	if eco.can_build(want) and eco.upkeep + 2.0 < eco.budget * 0.9:
		var yard := _forward_yard(sim) if want == "frigate" else 0
		eco.build_at(sim, want, yard)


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
	_rotate(sim)
	for one in sim.awards.open.duplicate():
		sim.awards.give(sim, one, one.medal)
	for one in sim.awards.ships.duplicate():
		sim.awards.cite(sim, one)
	for officer in roster.serving():
		roster.promote(sim, officer)
	for officer in roster.idle():
		if officer.courses == 0 or sim.now - officer.idle_since > 100.0:
			roster.train(sim, officer, [Officer.Skill.TACTICS, Officer.Skill.LEADERSHIP][officer.id % 2])


# Whoever has done a full tour hands over at Sol to someone waiting who suits the ship, or
# changes places with another captain in the same position.
func _rotate(sim: Simulation) -> void:
	var roster := sim.roster
	var due: Array[Officer] = []
	for officer in roster.serving():
		if (officer.status != Officer.Status.COMMAND or officer.rank == Officer.Rank.COMMODORE
				or not Roster.is_open(sim, sim.ships[officer.ship]) or officer.tour_end() - sim.now > Roster.TOUR_NOTICE):
			continue
		var role := sim.ships[officer.ship].role
		var next: Officer
		for other in roster.idle():
			if other.fit(role, true) >= Officer.Fit.FAIR and (next == null or other.fit(role, true) > next.fit(role, true)):
				next = other
		if next:
			roster.assign(sim, next, sim.ships[officer.ship])
		else:
			due.append(officer)
	if due.size() >= 2 and due[0].fit(sim.ships[due[1].ship].role, true) >= Officer.Fit.FAIR \
			and due[1].fit(sim.ships[due[0].ship].role, true) >= Officer.Fit.FAIR:
		var first := sim.ships[due[0].ship]
		var second := sim.ships[due[1].ship]
		roster.assign(sim, due[0], second)
		roster.assign(sim, due[1], first)


# Once there are five colonies, keeps a formation of `target` frigates hunting raiders: one
# squadron of three, or a group of three such squadrons. Frigates at Sol wait there until
# three can sail together. The formation comes back to Sol to take on those waiting there,
# once there are enough for a squadron or to make up its losses. Returns the ids of the
# frigates held at Sol for it.
func _raise_hunters(sim: Simulation, target: int) -> Dictionary:
	var held := {}
	if sim.economy.colonies.size() < 5:
		return held
	# Whoever leads the squadron now, out hunting or called back.
	var head: Ship = null
	for ship in sim.ships:
		if ship.role == "frigate" and not ship.gone and ship.ordered_hunting and ship.ordered_leader < 0:
			head = ship
	if head == null and _recalled >= 0:
		var called := sim.ships[_recalled]
		if not called.gone and not called.laid_up and called.ordered_leader < 0:
			head = called
	_recalled = -1 if head == null or head.ordered_hunting else head.id
	if head:
		held[head.id] = true
		# Called home for a review of the fleet: it waits at Sol until the review is over.
		if _reviewing.has(head.id):
			return held
	# Frigates at Sol with nothing to do: not ones home for repairs and going back to work.
	var docked := sim.ships.filter(func(s: Ship) -> bool:
		return (s.role == "frigate" and not s.gone and s != head and Roster.is_open(sim, s)
				and not s.ordered_hunting and s.ordered_leader < 0 and not s.damage_known and s.ordered_star < 0))
	var short := target - (Combat.known_squadron(sim, head).size() if head else 0)
	for ship: Ship in docked.slice(0, maxi(0, short)):
		held[ship.id] = true
	var crewed := docked.filter(func(s: Ship) -> bool: return held.has(s.id) and s.captain >= 0)
	# The most senior captain leads.
	crewed.sort_custom(func(a: Ship, b: Ship) -> bool:
		return [-sim.roster.captain_of(a).rank, a.id] < [-sim.roster.captain_of(b).rank, b.id])
	if head == null:
		if crewed.size() >= HUNTERS:
			for ship: Ship in crewed.slice(1, HUNTERS):
				sim.combat.join(sim, ship, crewed[0])
			sim.set_hunting(crewed[0], true)
		return held
	if short > 0 and crewed.size() >= mini(short, HUNTERS):
		if Roster.is_open(sim, head):
			for ship: Ship in crewed:
				_add_to_formation(sim, ship, head)
			sim.set_hunting(head, true)
		elif head.ordered_hunting and not head.damage_known:
			sim.set_hunting(head, false)
			_order(sim, head, 0)
			_recalled = head.id
	elif Roster.is_open(sim, head) and not head.ordered_hunting:
		sim.set_hunting(head, true)
		_recalled = -1
	if head:
		_promote_leaders(sim, head, target > HUNTERS)
	return held


# In a war with something to win the raiders can wait: the hunters come home and split up.
func _stand_down_hunters(sim: Simulation) -> void:
	_recalled = -1
	for ship in sim.ships:
		if ship.role != "frigate" or ship.gone or ship.unconfirmed_orders() > 0 or _retakers.has(ship):
			continue
		if ship.ordered_hunting and ship.ordered_leader < 0 and not ship.damage_known:
			sim.set_hunting(ship, false)
			_order(sim, ship, 0)
		elif ship.ordered_leader >= 0 and sim.economy.can_lay_up(sim, ship) and not _retakers.has(sim.ships[ship.ordered_leader]):
			sim.combat.join(sim, ship, null)


# Fills the formation's squadrons to three, then starts a new one.
func _add_to_formation(sim: Simulation, ship: Ship, head: Ship) -> void:
	var fresh: Combat.Option = null
	for option in sim.combat.options(sim, ship):
		if option.move != Combat.Move.JOIN or option.head != head:
			continue
		if option.squadron_no < 0:
			fresh = option
		elif Combat._squadron_size(sim, head, option.group_no, option.squadron_no) < Combat.SQUADRON_SIZE:
			sim.combat.reorganize(sim, ship, option)
			return
	if fresh:
		sim.combat.reorganize(sim, ship, fresh)


# Each squadron's leader to Captain, and with a group the lead ship's captain to Commodore.
func _promote_leaders(sim: Simulation, head: Ship, group: bool) -> void:
	var top := Combat.formation(sim, head, true)
	var leads: Array[Ship] = [head]
	for unit in Combat.groups_of(top):
		for part: Combat.Unit in unit.parts:
			if not leads.has(part.lead()):
				leads.append(part.lead())
	for ship in leads:
		var captain := sim.roster.captain_of(ship)
		if captain and captain.rank < Combat.SQUADRON_RANK:
			sim.roster.promote(sim, captain)
	var chief := sim.roster.captain_of(head)
	if group and chief and chief.rank == Combat.SQUADRON_RANK:
		sim.roster.promote(sim, chief)


# Red lines around the colonies nearest a rival, once there are five colonies; a crossing is
# answered by asking the council for war.
func _hold_red_lines(sim: Simulation) -> void:
	var cred := sim.credibility
	if cred == null or sim.rivals.list.is_empty():
		return
	for crossing in cred.open_crossings():
		if sim.war.can_ask_for_war(sim, crossing.rival):
			sim.war.ask_for_war(sim, crossing.rival, "after it crossed the red line at %s" % sim.stars[crossing.star].short_name())
	if sim.economy.colonies.size() < 5 or cred.red_lines.size() >= Credibility.MOST_LINES:
		return
	var nearest := -1
	var gap := Simulation.UNREACHABLE
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if not cred.can_declare(sim, star):
			continue
		for rival in sim.rivals.list:
			if rival.reach[star] < gap:
				gap = rival.reach[star]
				nearest = star
	if nearest >= 0 and gap <= Rivals.REACH:
		cred.declare(sim, nearest)


# A free frigate: not hunting, not following, not held, not waiting on orders or repairs.
func _free_frigate(sim: Simulation, ship: Ship, held: Dictionary) -> bool:
	var state := sim.last_known(ship).state
	return (ship.role == "frigate" and not ship.gone and not ship.laid_up and not ship.damage_known
			and ship.unconfirmed_orders() == 0 and not held.has(ship.id) and not ship.ordered_hunting
			and ship.ordered_leader < 0 and Combat.known_squadron(sim, ship).size() == 1
			and state.kind == Leg.Kind.STAY and state.f <= 0.0)


# Calls frigates to Sol in time for a review of the fleet, each when its trip home is about to
# take all the time left, and keeps them there until it is over. Lone frigates and whole
# formations, hunters included, nearest first; a lead ship brings the rest of its formation.
func _review_fleet(sim: Simulation, held: Dictionary) -> void:
	var mandate := _asked(sim, Mandate.Kind.FLEET_REVIEW)
	if mandate == null:
		_reviewing.clear()
		return
	for id: int in _reviewing.keys():
		if sim.ships[id].gone:
			_reviewing.erase(id)
	var hops := sim.count_hops([0])
	var candidates := sim.ships.filter(func(ship: Ship) -> bool:
		return (ship.role == "frigate" and not ship.gone and not ship.laid_up and not ship.damage_known
				and ship.ordered_leader < 0 and not _drilling.has(ship.id)
				and (_reviewing.has(ship.id) or ship.unconfirmed_orders() == 0)))
	candidates.sort_custom(func(a: Ship, b: Ship) -> bool:
		return hops[sim.last_known(a).state.star] < hops[sim.last_known(b).state.star])
	var coming := 0
	for ship: Ship in candidates:
		if coming >= int(mandate.goal):
			break
		coming += Combat.known_squadron(sim, ship).size()
		if _reviewing.has(ship.id):
			continue
		var state := sim.last_known(ship).state
		var trip := 0.0 if state.star == 0 else sim.government._trip_days(sim, sim.stars[state.star])
		if sim.now < mandate.due_day - trip - 30.0:
			continue
		_reviewing[ship.id] = true
		if ship.ordered_hunting or state.star != 0 or state.kind != Leg.Kind.STAY:
			if ship.ordered_hunting:
				_recalled = ship.id
			_order(sim, ship, 0)
	for id: int in _reviewing:
		held[id] = true


# Forms a squadron of three free frigates at Sol when the council wants one drilled and there
# is none; once formed it goes back to work, and its lead ship takes the others along.
func _drill(sim: Simulation, held: Dictionary) -> void:
	var mandate := _asked(sim, Mandate.Kind.DRILL)
	if mandate == null or mandate.level != Combat.Level.SQUADRON or not mandate.members.is_empty():
		_drilling.clear()
		return
	for id: int in _drilling.keys():
		if sim.ships[id].gone or sim.ships[id].ordered_leader >= 0 or held.has(id):
			_drilling.erase(id)
	var hops := sim.count_hops([0])
	while _drilling.size() < Combat.SQUADRON_SIZE:
		var best: Ship
		for ship in sim.ships:
			if (not _drilling.has(ship.id) and _free_frigate(sim, ship, held)
					and (best == null or hops[sim.last_known(ship).state.star] < hops[sim.last_known(best).state.star])):
				best = ship
		if best == null:
			break
		_drilling[best.id] = true
		if sim.last_known(best).state.star != 0:
			_order(sim, best, 0)
	var docked: Array[Ship] = []
	for id: int in _drilling:
		held[id] = true
		var ship := sim.ships[id]
		if Roster.is_open(sim, ship) and ship.captain >= 0:
			docked.append(ship)
	if docked.size() >= Combat.SQUADRON_SIZE:
		for ship in docked.slice(1, Combat.SQUADRON_SIZE):
			sim.combat.join(sim, ship, docked[0])
		_promote_leaders(sim, docked[0], false)
		for ship in docked:
			held.erase(ship.id)
		_drilling.clear()


# Draws the red line the council asked for, and answers any crossing by asking for war.
func _draw_asked_line(sim: Simulation) -> void:
	var mandate := _asked(sim, Mandate.Kind.RED_LINE)
	if mandate and sim.credibility.can_declare(sim, mandate.star):
		sim.credibility.declare(sim, mandate.star)
	if sim.credibility:
		for crossing in sim.credibility.open_crossings():
			if sim.war.can_ask_for_war(sim, crossing.rival):
				sim.war.ask_for_war(sim, crossing.rival, "after it crossed the red line at %s" % sim.stars[crossing.star].short_name())


# A forward shipyard where the council asks for one, saving up for it if need be; the hunting and
# patrolling bots also build one at the Colony-stage world nearest a rival once there are five
# colonies, with money to spare for a frigate after it.
func _build_shipyard(sim: Simulation, style: String) -> void:
	var eco := sim.economy
	var star := -1
	var asked := _asked(sim, Mandate.Kind.BASING)
	if asked and style in FOLLOWS:
		star = asked.star
	elif (style in ["hunter", "group", "patrol"] and eco.colonies.size() >= 5 and eco.shipyards.is_empty() and sim.rivals
			and eco.funds >= Economy.SHIPYARD_COST + eco.cost("frigate") and eco.upkeep + 3.0 <= eco.budget * 0.9):
		var gap := Simulation.UNREACHABLE
		for colony in eco.colonies:
			if not eco.can_build_shipyard(sim, colony.star.id):
				continue
			for rival in sim.rivals.list:
				if rival.reach[colony.star.id] < gap:
					gap = rival.reach[colony.star.id]
					star = colony.star.id
	if star > 0 and eco.can_build_shipyard(sim, star):
		eco.build_shipyard(sim, star)


# The open forward shipyard nearest a rival, or Sol.
func _forward_yard(sim: Simulation) -> int:
	var best := 0
	var gap := Simulation.UNREACHABLE
	for star: int in sim.economy.shipyards:
		if sim.economy.known_shipyard(sim, star) == null:
			continue
		for rival in sim.rivals.list:
			if rival.reach[star] < gap:
				gap = rival.reach[star]
				best = star
	return best


# The depot the council asked for. With no cargo transport free, the one whose route is shortest is called home.
func _build_depot(sim: Simulation, style: String) -> void:
	if not _depot_due(sim, style):
		return
	for star in _asked(sim, Mandate.Kind.FUEL_DEPOT).depot_places(sim):
		if sim.depots.fits(sim, sim.stars[star]):
			if sim.fuel.carrier(sim):
				sim.depots.order(sim, sim.stars[star])
				return
			var best: Ship
			for ship in sim.ships:
				if ship.role != "cargo" or ship.gone:
					continue
				if ship.ordered_duty == null and ship.ordered_star == 0:
					return
				if ship.ordered_duty and (best == null or sim.hops[ship.ordered_duty.to] < sim.hops[best.ordered_duty.to]):
					best = ship
			if best:
				sim.freight.end_route(sim, best)
			return


# Two corvettes for an unguarded colony with raiders about, one pair at a time and no more than one
# for every three colonies, so that there is money left to grow.
func _post_corvettes(sim: Simulation) -> void:
	var eco := sim.economy
	if (eco.upkeep_ahead(sim) + 1.0 > eco.budget * 0.8
			or sim.corvettes.list.size() / Corvettes.PAIR > eco.colonies.size() / 3):
		return
	var best := -1
	for colony in eco.known_colonies(sim.now):
		var star := colony.star.id
		if not sim.corvettes.coming(sim, star).is_empty():
			return
		if (Mandate.is_guarded(sim, star) or not sim.corvettes.known_at(sim, star).is_empty() or sim.corvettes.problem(sim, star) != ""
				or not sim.raiders.any(func(r: Raider) -> bool: return r.is_known() and sim.jumps(r.known_star, star) <= 2)):
			continue
		if best < 0 or sim.hops[star] < sim.hops[best]:
			best = star
	if best >= 0:
		sim.corvettes.order(sim, eco.colony_at(best))


# The council wants a depot, none has been begun, and there is money for it.
func _depot_due(sim: Simulation, style: String) -> bool:
	var asked := _asked(sim, Mandate.Kind.FUEL_DEPOT) if style in FOLLOWS else null
	return (asked != null and sim.economy.funds >= Depots.COST and sim.economy.shortfall <= 0.0
			and not asked.depot_places(sim).any(func(star: int) -> bool: return sim.depots.at(star) != null or sim.depots.builder(sim, star) != null))


func _asked(sim: Simulation, kind: Mandate.Kind) -> Mandate:
	for mandate in sim.government.mandates:
		if mandate.kind == kind and mandate.state == Mandate.State.OPEN:
			return mandate
	return null


# Sends ships where the council wants them, if any are free.
# Leaves alone the hunting squadron and the frigates held for it.
func _obey(sim: Simulation, targeted: Dictionary, held: Dictionary, style: String) -> void:
	# [mandate, role], and a colony that was promised a frigate counts as a mandate to guard it.
	var jobs := []
	for pair: Array in [[Mandate.Kind.GUARD, "frigate"], [Mandate.Kind.FRONTIER, "frigate"], [Mandate.Kind.SHOW_FLAG, "frigate"],
			[Mandate.Kind.SURVEY_STAR, "survey"]]:
		if _asked(sim, pair[0]) != null and not (style == "peace" and pair[0] == Mandate.Kind.SHOW_FLAG):
			jobs.append([_asked(sim, pair[0]), pair[1]])
	for promise in sim.separatism.promises(sim):
		if promise.demand == Separatism.Demand.PROTECTION:
			jobs.append([Mandate.new(Mandate.Kind.GUARD, promise.star), "frigate"])
	for uprising in sim.uprisings.known(sim):
		jobs.append([Mandate.new(Mandate.Kind.GUARD, uprising.star), "frigate"])
	if style in TAKES:
		var claim := _claim_to_visit(sim)
		if claim >= 0:
			jobs.append([Mandate.new(Mandate.Kind.SHOW_FLAG, claim), "frigate"])
	for pair: Array in jobs:
		var mandate: Mandate = pair[0]
		if targeted.has(pair[1] + str(mandate.star)) or pair[1] == "frigate" and _demilitarized(sim, mandate.star):
			continue
		for ship in sim.ships:
			var state := sim.last_known(ship).state
			if (ship.role == pair[1] and not ship.laid_up and ship.unconfirmed_orders() == 0 and not held.has(ship.id)
					and not ship.ordered_hunting and ship.ordered_leader < 0 and ship.ordered_patrol.is_empty()
					and state.kind == Leg.Kind.STAY and state.f <= 0.0 and state.star != mandate.star
					and (ship.role == "survey" or mandate.kind in [Mandate.Kind.FRONTIER, Mandate.Kind.SHOW_FLAG]
						or sim.economy.colony_at(state.star) == null)):
				targeted[pair[1] + str(mandate.star)] = true
				_order(sim, ship, mandate.star)
				break


# Keeps a survey ship next to a rival's space while the council wants it watched.
func _watch_rival(sim: Simulation, held: Dictionary) -> void:
	var mandate := _asked(sim, Mandate.Kind.WATCH)
	if mandate == null:
		return
	var rival := sim.rivals.by_id(mandate.rival_id)
	var hops := sim.count_hops([0])
	var post := -1
	for star in sim.stars:
		if (star.id != 0 and rival.reach[star.id] == Intel.WATCH_JUMPS and star.rival < 0
				and (post < 0 or hops[star.id] < hops[post])):
			post = star.id
	if post < 0:
		return
	for ship in sim.ships:
		if ship.role == "survey" and ship.alive and not ship.laid_up and ship.ordered_star == post:
			held[ship.id] = true
			return
	# The free survey ship nearest the post goes.
	var from_post := sim.count_hops([post])
	var best: Ship
	for ship in sim.ships:
		var state := sim.last_known(ship).state
		if (ship.role == "survey" and ship.alive and not ship.laid_up and not ship.damage_known
				and ship.unconfirmed_orders() == 0 and state.kind == Leg.Kind.STAY and state.f <= 0.0
				and (best == null or from_post[state.star] < from_post[sim.last_known(best).state.star])):
			best = ship
	if best:
		held[best.id] = true
		_order(sim, best, post)


# Sends an unused cargo transport to the colony that is shortest of them.
func _assign_route(sim: Simulation, ship: Ship) -> void:
	if ship.ordered_duty:
		return
	var best: Colony
	var best_share := 1.0
	for colony in sim.economy.known_colonies(sim.now):
		var share := (float(sim.freight.cargo_transports_serving(sim, colony.star.id).size())
				/ sim.freight.cargo_transports_wanted(sim, colony))
		if share < best_share:
			best = colony
			best_share = share
	if best:
		sim.freight.assign(sim, ship, 0, best.star.id)


# Gives an unused frigate the cargo transports of the first route without an escort.
func _assign_escort(sim: Simulation, frigate: Ship) -> void:
	if frigate.ordered_duty:
		return
	for ship in sim.ships:
		if ship.role == "cargo" and ship.ordered_duty and ship.ordered_duty.escort < 0:
			for other in sim.freight.cargo_transports_serving(sim, ship.ordered_duty.to):
				sim.freight.set_escort(sim, other, frigate)
			return


func _nearest(sim: Simulation, wanted: Callable) -> int:
	var best := -1
	for star in sim.stars:
		if star.id > 0 and sim.hops[star.id] < Simulation.UNREACHABLE and wanted.call(star):
			if best < 0 or sim.hops[star.id] < sim.hops[best]:
				best = star.id
	return best


# The nearest belt rich in iridium, when the stockpile won't last eight years: a mine takes years to pay.
# Settlers then go first in line.
func _mine_site(sim: Simulation, style: String, targeted: Dictionary) -> int:
	if style == "greedy" or sim.fuel.years_left(sim, true) > 8.0 and not (style in FOLLOWS and _asked(sim, Mandate.Kind.FUEL_MINE)):
		return -1
	while sim.fuel.line[0] != Fuel.Traffic.SETTLERS:
		sim.fuel.move_up(Fuel.Traffic.SETTLERS)
	return _nearest(sim, func(s: StarSystem) -> bool:
		return (s.survey_known and s.rich_belt() != null and not s.outpost and not targeted.has("colony%d" % s.id) and s.rival < 0
				and s.rival_claim_known < 0 and sim.lost_colonies.known_at(s.id) == null and sim.economy.hub_jumps[s.id] <= Economy.REACH))


func _best_site(sim: Simulation, style: String, targeted: Dictionary) -> int:
	var best := -1
	var best_score := 0.0
	var rich := (style in FOLLOWS and _asked(sim, Mandate.Kind.SETTLE_RICH) != null and sim.stars.any(
			func(s: StarSystem) -> bool:
				return (s.id != 0 and s.surveyed and not s.outpost and s.resources == "exotic"
						and sim.economy.hub_jumps[s.id] <= Economy.REACH)))
	for star in sim.stars:
		if sim.lost_colonies.known_at(star.id):
			continue
		if (star.id == 0 or star.outpost or star.main_body == null or targeted.has("colony%d" % star.id)
				or star.rival >= 0 or star.rival_claim_known >= 0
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


# Sends a free frigate to patrol the colony nearest it that nobody covers and up to two more
# near that one. With only one such colony it goes to stand guard there: returns where.
func _assign_patrol(sim: Simulation, ship: Ship, targeted: Dictionary, here: int) -> int:
	var covered := {}
	for other in sim.ships:
		if other.role == "frigate" and other.alive:
			for id in other.ordered_patrol:
				covered[id] = true
	# A frigate already standing guard takes its own colony into the patrol.
	var mine := here if ship.ordered_star == here and sim.economy.colony_at(here) != null else -1
	var open := sim.economy.colonies.map(func(c: Colony) -> int: return c.star.id).filter(func(id: int) -> bool:
		return (not covered.has(id) and (id == mine or not targeted.has("frigate%d" % id))
				and not _demilitarized(sim, id) and not sim.crosses_rival(ship, here, id)))
	if open.is_empty():
		return -1
	var from_here := sim.count_hops([here])
	open.sort_custom(func(a: int, b: int) -> bool: return from_here[a] < from_here[b])
	var first: int = open[0]
	if open.size() == 1:
		return first if first != here or sim.economy.colony_at(here) == null else -1
	var from_first := sim.count_hops([first])
	open.sort_custom(func(a: int, b: int) -> bool: return from_first[a] < from_first[b])
	var stops: Array[int] = []
	stops.assign(open.slice(0, Simulation.PATROL_MAX - 1))
	for id in stops:
		targeted["frigate%d" % id] = true
	sim.set_patrol(ship, stops)
	return -1


func _unserved(sim: Simulation, targeted: Dictionary, role: String) -> int:
	for colony in sim.economy.colonies:
		if not targeted.has(role + str(colony.star.id)) and not (role == "frigate" and _demilitarized(sim, colony.star.id)):
			return colony.star.id
	return -1


# Reports what the fleet saw of a rival's breaches when any of it is better than low confidence.
func _report_breaches(sim: Simulation) -> void:
	for treaty in sim.diplomacy.treaties:
		var fresh := treaty.heard_as(Diplomacy.Heard.NEW)
		if fresh.is_empty():
			continue
		if fresh.any(func(it: Diplomacy.Sighting) -> bool: return it.sure > Intel.Sure.LOW):
			sim.diplomacy.report_sightings(treaty)
		else:
			sim.diplomacy.set_aside(treaty)


# Gives in to an ultimatum when the rival is thought to have more warships than the fleet has
# frigates, counting as the staff do for a war estimate: unsure, they plan for the worst.
func _answer_ultimatums(sim: Simulation, style: String) -> void:
	for ultimatum in sim.rivals.open_ultimatums():
		var fleet := sim.intel.fleet_estimate(ultimatum.rival, roundi(sim.now))
		var warships := float(fleet.fleet_high) if fleet.fleet_sure == Intel.Sure.LOW else (fleet.fleet_low + fleet.fleet_high) / 2.0
		sim.rivals.answer(sim, ultimatum,
				Rivals.Answer.GIVE_IN if style == "peace" or style not in TAKES and Mandate.frigates(sim) < warships else Rivals.Answer.REFUSE)


# What the forceful and the peaceful bot refuse, and how they treat officers and wars.
func _take_sides(sim: Simulation, style: String) -> void:
	var unwanted := Councillor.Faction.DOVES if style in TAKES else Councillor.Faction.HAWKS
	for mandate: Mandate in sim.government.mandates.duplicate():
		# Whoever has taken a world from a rival wants the peace that settles it.
		if mandate.peace and not sim.landings.held(sim.rivals.by_id(mandate.rival_id)).is_empty():
			continue
		if mandate.sponsor() == unwanted:
			sim.government.refusals.refuse(sim, mandate)
	for incident in sim.rivals.open_incidents():
		sim.rivals.decide(sim, incident, Rivals.Choice.STAND_BY if style in TAKES else Rivals.Choice.RELIEVE)
	if style == "peace":
		for motion in sim.war.open_motions():
			if not motion.armistice and not motion.requested:
				sim.war.set_dissent(motion, true)


# Proposes an envoy to each rival it can, first to those the council agrees about.
func _propose_envoy(sim: Simulation) -> void:
	# Not without a ship at Sol to carry them.
	if not sim.ships.any(func(s: Ship) -> bool:
			return (s.role in ["envoy", "frigate"] and Roster.is_at_sol(sim, s) and not s.laid_up and not s.damage_known
					and s.ordered_leader < 0 and not s.ordered_hunting)):
		return
	for openly in [true, false]:
		for rival in sim.rivals.list:
			if sim.diplomacy.can_propose(sim, rival) and Diplomacy.council_agrees(sim, rival) == openly:
				sim.diplomacy.propose(sim, rival)
				return


# Occupies lost colonies or wins them over: the forceful and the peaceful bot by nature, the others as the council asks.
func _deal_with_lost(sim: Simulation, style: String, held: Dictionary) -> void:
	var part := sim.lost_colonies
	var busy := false
	for lost in part.known():
		var asked: Mandate = lost.mandate if lost.mandate and lost.mandate.state == Mandate.State.OPEN else null
		if style in TAKES or style != "peace" and asked and asked.sponsor() == Councillor.Faction.HAWKS:
			# One at a time, or none is ever enough.
			if not busy:
				busy = true
				part.choose(sim, lost, LostColonies.Order.OCCUPY)
				_send_occupiers(sim, lost, held)
		elif style == "peace" or asked or lost.pact_heard >= 0.0:
			if part.wants_load(sim, lost):
				part.send_aid(sim, lost, part.aid_ship(sim))
			for order: LostColonies.Order in [LostColonies.Order.PACT, LostColonies.Order.JOIN]:
				if lost.order == LostColonies.Order.NONE and part.can_choose(sim, lost, order):
					part.choose(sim, lost, order)
			if lost.order in [LostColonies.Order.PACT, LostColonies.Order.JOIN]:
				_send_offer(sim, lost, held)
	# An envoy ship done with its talks comes home.
	for ship in sim.ships:
		if (ship.role == "envoy" and ship.alive and not ship.laid_up and ship.ordered_star > 0 and not held.has(ship.id)
				and ship.unconfirmed_orders() == 0 and sim.diplomacy.carrier(sim) != ship):
			_order(sim, ship, 0)


func _send_occupiers(sim: Simulation, lost: LostColonies.Lost, held: Dictionary) -> void:
	var need := LostColonies.FRIGATES[lost.size()]
	for ship in sim.ships:
		var who := ship.captain if ship.captain >= 0 else -1 - ship.id
		if ship.role == "frigate" and not ship.gone and not ship.laid_up and ship.ordered_star == lost.star and not lost.asked.get(who, false):
			held[ship.id] = true
			need -= 1
	var hops := sim.count_hops([lost.star])
	var free := sim.ships.filter(func(s: Ship) -> bool:
		return _free_frigate(sim, s, held) and not lost.asked.get(s.captain if s.captain >= 0 else -1 - s.id, false))
	free.sort_custom(func(a: Ship, b: Ship) -> bool:
		return [hops[sim.last_known(a).state.star], a.id] < [hops[sim.last_known(b).state.star], b.id])
	for ship: Ship in free.slice(0, maxi(0, need)):
		_order(sim, ship, lost.star)
		held[ship.id] = true


func _send_offer(sim: Simulation, lost: LostColonies.Lost, held: Dictionary) -> void:
	for ship in sim.ships:
		if ship.alive and lost.aboard.has(ship.id) and ship.ordered_star == lost.star:
			held[ship.id] = true
			return
	for role: String in ["envoy", "frigate"]:
		for ship in sim.ships:
			if (ship.role == role and Roster.is_at_sol(sim, ship) and not ship.laid_up and not ship.damage_known and not held.has(ship.id)
					and ship.ordered_leader < 0 and not ship.ordered_hunting and ship.unconfirmed_orders() == 0
					and sim.diplomacy.carrier(sim) != ship):
				_order(sim, ship, lost.star)
				held[ship.id] = true
				return
	# None at Sol: one is called home for it.
	for ship in sim.ships:
		if ship.role == "frigate" and not ship.gone and not ship.laid_up and ship.ordered_star == 0:
			held[ship.id] = true
			return
	for ship in sim.ships:
		if _free_frigate(sim, ship, held):
			_order(sim, ship, 0)
			held[ship.id] = true
			return


# The nearest system a rival claims, where the flag can be shown without breaking a treaty.
func _claim_to_visit(sim: Simulation) -> int:
	var hops := sim.count_hops([0])
	var best := -1
	for star in sim.stars:
		if star.rival_claim_known < 0 or star.rival >= 0 or sim.diplomacy.treaty_with(sim.rivals.by_id(star.rival_claim_known)):
			continue
		if best < 0 or hops[star.id] < hops[best]:
			best = star.id
	return best


# Sends as many frigates as there are warships to a blockaded colony, in one formation: they
# gather at Sol, sail together, and come home and part once it is over.
func _relieve(sim: Simulation, held: Dictionary) -> void:
	var eco := sim.economy
	_relief = _relief.filter(func(s: Ship) -> bool: return not s.gone and not s.laid_up)
	if _relief_star >= 0 and (sim.rivals.blockades.known_at(_relief_star) == null or _relief.is_empty()):
		for ship in _relief:
			held[ship.id] = true
			if ship.ordered_leader >= 0 and eco.can_lay_up(sim, ship):
				sim.combat.join(sim, ship, null)
			elif ship.ordered_leader < 0 and ship.ordered_star != 0 and ship.unconfirmed_orders() == 0 and not eco.can_lay_up(sim, ship):
				sim.order_ship(ship, 0)
		if _relief.all(func(s: Ship) -> bool: return eco.can_lay_up(sim, s) and s.ordered_leader < 0):
			_relief.clear()
			_relief_star = -1
		return
	if _relief_star < 0:
		for blockade in sim.rivals.blockades.list:
			if not blockade.is_known() or _demilitarized(sim, blockade.star):
				continue
			var sailing := sim.freight.trip_days(sim, 0, blockade.star)
			var free := sim.ships.filter(func(s: Ship) -> bool: return (_free_frigate(sim, s, held)
					and sim.now + sim.freight.trip_days(sim, sim.last_known(s).state.star, 0) + sim.courier_delay(sim.last_known(s).state.star, 0.0)
					+ sailing < blockade.falls))
			if free.size() < blockade.warships:
				continue
			var hops := sim.count_hops([0])
			free.sort_custom(func(a: Ship, b: Ship) -> bool:
				return hops[sim.last_known(a).state.star] < hops[sim.last_known(b).state.star])
			_relief.assign(free.slice(0, blockade.warships + 1))
			_relief_star = blockade.star
			break
	if _relief_star < 0:
		return
	for ship in _relief:
		held[ship.id] = true
	if _relief.any(func(s: Ship) -> bool: return s.ordered_leader >= 0 or s.ordered_star == _relief_star):
		return
	var home := _relief.filter(func(s: Ship) -> bool: return eco.can_lay_up(sim, s))
	for ship in _relief:
		if not home.has(ship) and ship.ordered_star != 0 and ship.unconfirmed_orders() == 0:
			sim.order_ship(ship, 0)
	var target := sim.rivals.blockades.known_at(_relief_star)
	if home.size() == _relief.size() or home.size() >= target.warships:
		home.sort_custom(func(a: Ship, b: Ship) -> bool:
			var first := sim.roster.captain_of(a)
			var second := sim.roster.captain_of(b)
			return (first.rank if first else -1) > (second.rank if second else -1))
		for ship: Ship in home.slice(1):
			sim.combat.join(sim, ship, home[0])
		_relief.assign(home)
		sim.order_ship(home[0], _relief_star)


# Asks for leave to retake a colony taken by force, then sends one frigate more than the garrison,
# in one formation, and brings them home once it is free or they can't go on.
func _win_back(sim: Simulation, held: Dictionary, style: String) -> void:
	var eco := sim.economy
	for occupation in sim.retaking.active():
		if sim.retaking.can_ask(sim, occupation) and Mandate.frigates(sim) > occupation.known_ships + 1:
			sim.retaking.ask(sim, occupation)
	_retakers = _retakers.filter(func(s: Ship) -> bool: return not s.gone and not s.laid_up)
	if _retake_star >= 0:
		var occupied := sim.retaking.at(_retake_star)
		var world := sim.landings.at(_retake_star)
		var target: Object = occupied
		# At a world in a rival's hands, or one just taken that it may come back for.
		if world and world.rival.at_war and (world.heard < 0.0 or not world.settled and sim.now - world.heard < STAY_DAYS):
			target = world
		var fit := _retakers.filter(func(s: Ship) -> bool: return not s.damage_known)
		# Leave to win a colony back runs out.
		if (target != null and target == occupied and not sim.retaking.is_allowed(sim, _retake_star)
				and not _retakers.any(func(s: Ship) -> bool: return s.ordered_star == _retake_star)):
			target = null
		var foe := sim.open_war.home_of(sim, _retake_star)
		if foe and (sim.open_war.offer_from(foe) == null or sim.open_war.offer_from(foe).heard < 0.0):
			target = foe
		if target == null or fit.is_empty() or foe == null and Landings.is_barred(sim, target.rival):
			for ship in _retakers:
				held[ship.id] = true
				if ship.ordered_leader >= 0 and eco.can_lay_up(sim, ship):
					sim.combat.join(sim, ship, null)
				elif (ship.ordered_leader < 0 and ship.ordered_star != 0 and ship.unconfirmed_orders() == 0 and not ship.damage_known
						and not eco.can_lay_up(sim, ship)):
					# One regiment stays to keep order.
					var troops := Convoys.known(sim, ship)
					if Convoys.lifts_troops(sim, ship, 0):
						Convoys.leave(sim, troops[0])
					sim.order_ship(ship, 0)
			if _retakers.all(func(s: Ship) -> bool: return eco.can_lay_up(sim, s) and s.ordered_leader < 0):
				_retakers.clear()
				_retake_star = -1
			return
	else:
		# In open war the way to end it comes first: enough frigates to beat what the rival has at
		# home and the yard defenses, hunters included.
		for rival in sim.rivals.list if style in TAKES else ([] as Array[Rival]):
			if sim.open_war.home_of(sim, rival.home) == null or sim.hops[rival.home] >= Simulation.UNREACHABLE:
				continue
			var near := sim.ships.filter(func(s: Ship) -> bool:
				return (s.role == "frigate" and not s.gone and not s.laid_up and not s.damage_known and not held.has(s.id)
						and s.unconfirmed_orders() == 0 and s.ordered_leader < 0 and Combat.known_squadron(sim, s).size() == 1
						and Convoys.known(sim, s).is_empty() and s.ordered_duty == null))
			var wanted := mini(OpenWar.DEFENDERS, sim.intel.fleet_estimate(rival, roundi(sim.now)).fleet_high) + 1
			if near.size() < wanted:
				continue
			var hops := sim.count_hops([0])
			near.sort_custom(func(a: Ship, b: Ship) -> bool:
				return hops[sim.last_known(a).state.star] < hops[sim.last_known(b).state.star])
			_retakers.assign(near.slice(0, wanted + 1))
			_retake_star = rival.home
			for ship in _retakers:
				if not eco.can_lay_up(sim, ship):
					sim.order_ship(ship, 0)
			break
		for occupation in sim.retaking.active() if _retake_star < 0 else ([] as Array[Retaking.Occupation]):
			if not sim.retaking.is_allowed(sim, occupation.star) or occupation.freed >= 0.0:
				continue
			var free := sim.ships.filter(func(s: Ship) -> bool: return _free_frigate(sim, s, held))
			var wanted := maxi(2, occupation.known_ships + 1)
			if free.size() < wanted:
				continue
			var hops := sim.count_hops([0])
			free.sort_custom(func(a: Ship, b: Ship) -> bool:
				return hops[sim.last_known(a).state.star] < hops[sim.last_known(b).state.star])
			_retakers.assign(free.slice(0, wanted + 1))
			_retake_star = occupation.star
			break
		var prize := _conquest(sim, style)
		if _retake_star < 0 and prize:
			var free := sim.ships.filter(func(s: Ship) -> bool: return _free_frigate(sim, s, held))
			if free.size() >= 3:
				var hops := sim.count_hops([0])
				free.sort_custom(func(a: Ship, b: Ship) -> bool:
					return hops[sim.last_known(a).state.star] < hops[sim.last_known(b).state.star])
				_retakers.assign(free.slice(0, 4))
				_retake_star = prize.star
	if _retake_star < 0:
		return
	for ship in _retakers:
		held[ship.id] = true
	if _retakers.any(func(s: Ship) -> bool: return (s.ordered_retaking == _retake_star or s.ordered_leader >= 0
			or s.ordered_star == _retake_star)):
		return
	var home := _retakers.filter(func(s: Ship) -> bool: return eco.can_lay_up(sim, s))
	for ship in _retakers:
		if not home.has(ship) and ship.ordered_star != 0 and ship.unconfirmed_orders() == 0 and not ship.damage_known:
			sim.order_ship(ship, 0)
	if home.size() == _retakers.size():
		var ready: Array[Ship] = []
		if sim.landings.target_at(_retake_star):
			ready.assign(sim.ships.filter(func(s: Ship) -> bool:
				return s.role == "transport" and not s.gone and eco.can_lay_up(sim, s)))
			if _gathered < 0.0:
				_gathered = sim.now
			if ready.size() < REGIMENTS and sim.now - _gathered < CONVOY_WAIT:
				return
		_gathered = -1.0
		home.sort_custom(func(a: Ship, b: Ship) -> bool:
			var first := sim.roster.captain_of(a)
			var second := sim.roster.captain_of(b)
			return (first.rank if first else -1) > (second.rank if second else -1))
		for ship: Ship in home.slice(1):
			sim.combat.join(sim, ship, home[0])
		for ship in ready:
			Convoys.join(sim, ship, home[0])
		sim.order_ship(home[0], _retake_star, null, false, true)
		# Those the lead's rank leaves no room for sail beside it.
		if sim.open_war.home_of(sim, _retake_star):
			for ship: Ship in home.slice(1):
				if ship.ordered_leader < 0:
					sim.order_ship(ship, _retake_star, null, false, true)


# The nearest colony of a rival it could take now: for those that take what they can, and for others when
# the Hawks ask for it.
func _conquest(sim: Simulation, style: String) -> Landings.World:
	var asked := _asked(sim, Mandate.Kind.TAKE_COLONY)
	if style not in TAKES and (style not in FOLLOWS or style == "peace" or asked == null):
		return null
	var best: Landings.World
	for world in sim.landings.list:
		if (not world.over and world.heard < 0.0 and Landings.is_open(sim, world.rival) and sim.hops[world.star] < Simulation.UNREACHABLE
				and (style in TAKES or asked.star == world.star) and (best == null or sim.hops[world.star] < sim.hops[best.star])):
			best = world
	return best


# How many more transports it needs: enough for a war, or for a lost colony it means to occupy.
func _transports_wanted(sim: Simulation, style: String) -> int:
	var need := 0
	if _conquest(sim, style):
		need = REGIMENTS
	elif style in TAKES and sim.economy.colonies.size() >= 2:
		for lost in sim.lost_colonies.known():
			need = maxi(need, LostColonies.REGIMENTS[lost.size()])
	for ship in sim.ships:
		need -= int(ship.role == "transport" and not ship.gone and not ship.laid_up)
	for order in sim.economy.construction:
		need -= int(order.role == "transport")
	return need


# Transports wait at Sol until the way to a rival's colony is open, then go in together. One stays
# with a world taken by force, and any go along when a lost colony is to be occupied.
func _send_troops(sim: Simulation, style: String, held: Dictionary) -> void:
	for offer in sim.overtures.offers:
		sim.overtures.advise(sim, offer, Overtures.Advice.REFUSE if style in ["force", "giveback"] else Overtures.Advice.ACCEPT)
	for offer in sim.open_war.offers:
		sim.open_war.advise(sim, offer, OpenWar.Term.COLONY if style in ["force", "settle"] and sim.open_war.prize(sim, offer.rival) else OpenWar.Term.LIMIT)
	for rival in sim.rivals.list:
		if style in TAKES and sim.open_war.can_ask(sim, rival, sim.now) and Mandate.frigates(sim) >= 1.5 * sim.intel.fleet_estimate(rival, roundi(sim.now)).fleet_high:
			sim.open_war.ask(sim, rival)
	for rival in sim.rivals.list:
		for world in sim.landings.held(rival):
			sim.landings.advise(sim, world, Landings.Advice.GIVE_BACK if style in ["giveback", "peace"] else Landings.Advice.KEEP)
	var ready: Array[Ship] = []
	for ship in sim.ships:
		if ship.role != "transport" or ship.gone or ship.laid_up or ship.unconfirmed_orders() > 0:
			continue
		var star := sim.last_known(ship).state.star
		if Convoys.known_lead(sim, ship):
			if star == 0 and _retake_star < 0:
				Convoys.leave(sim, ship)
			continue
		if star == 0 and Roster.is_at_sol(sim, ship):
			ready.append(ship)
		elif ship.ordered_retaking < 0 and ship.ordered_star > 0 and star == ship.ordered_star and sim.landings.target_at(star) == null:
			# Its work is done, unless it is the only one there to keep order.
			var colony := sim.economy.colony_at(star)
			var others := sim.ships.any(func(s: Ship) -> bool:
				return s != ship and s.role == "transport" and not s.gone and s.ordered_star == star and s.id < ship.id)
			var lost := sim.lost_colonies.known_at(star)
			if lost == null and (colony == null or others or sim.now - colony.occupied > 2.0 * Economy.YEAR):
				sim.order_ship(ship, 0)
	var prize := _conquest(sim, style)
	# Those built since go after the convoy.
	for head in _retakers:
		if prize and prize.star == _retake_star and head.ordered_leader < 0 and head.ordered_retaking == _retake_star:
			for ship: Ship in ready.duplicate():
				if Convoys.known(sim, head).size() < REGIMENTS and Combat.can_send_to_join(sim, ship, head):
					sim.combat.send_to_join(sim, ship, head)
					ready.erase(ship)
	if prize and prize.star == _retake_star and prize.known_guard == 0 and _retakers.any(func(s: Ship) -> bool:
			return sim.last_known(s).state.star == prize.star and not s.gone):
		var there := sim.ships.filter(func(s: Ship) -> bool:
			return s.role == "transport" and not s.gone and s.ordered_star == prize.star).size()
		if ready.size() + there >= REGIMENTS or there > 0 or ready.size() >= 2 and sim.now - prize.known_day > 120.0:
			for ship in ready:
				sim.order_ship(ship, prize.star, null, false, true)
		return
	if style not in TAKES:
		return
	for lost in sim.lost_colonies.known():
		if lost.order == LostColonies.Order.OCCUPY and ready.size() >= LostColonies.REGIMENTS[lost.size()]:
			if not sim.ships.any(func(s: Ship) -> bool: return s.role == "transport" and not s.gone and s.ordered_star == lost.star):
				for ship: Ship in ready.slice(0, LostColonies.REGIMENTS[lost.size()]):
					_order(sim, ship, lost.star)
			return


# After giving in to a demand to keep away, calls frigates posted near that rival's space home.
func _keep_promises(sim: Simulation) -> void:
	for ship in sim.ships:
		if (ship.role == "frigate" and not ship.gone and not ship.laid_up and ship.unconfirmed_orders() == 0
				and (_promised_away(sim, ship.ordered_star) or ship.ordered_patrol.any(func(id: int) -> bool:
					return _promised_away(sim, id)))):
			sim.order_ship(ship, 0)


func _promised_away(sim: Simulation, star: int) -> bool:
	return star > 0 and sim.rivals.list.any(func(r: Rival) -> bool:
		return r.pullback_until > sim.now and r.reach[star] <= Rivals.NEAR)


# A system the fleet's frigates must keep out of, by treaty or by promise.
func _demilitarized(sim: Simulation, star: int) -> bool:
	return _promised_away(sim, star) or sim.diplomacy != null and (sim.diplomacy.demilitarized(star) != null or sim.diplomacy.recognized_theirs(star) != null)


# Asks for an armistice when the war goes badly: the cautious bots as soon as the fleet is
# behind, the hunters only two frigates behind. Then sends a free frigate to the border with it.
func _seek_armistice(sim: Simulation, style: String, held: Dictionary) -> void:
	for rival in sim.rivals.list:
		var pending := sim.war.pending_armistice(rival)
		if pending:
			var border := Diplomacy.border_system(sim, rival)
			if border < 0:
				continue
			for ship in sim.ships:
				if ship.role == "frigate" and ship.alive and not ship.laid_up and not held.has(ship.id) \
						and not ship.damage_known and ship.ordered_leader < 0:
					held[ship.id] = true
					if ship.ordered_star != border and ship.unconfirmed_orders() == 0:
						_order(sim, ship, border)
					break
			continue
		if not sim.war.can_request_armistice(sim, rival, sim.now):
			continue
		var edge := sim.war.sunk_heard(rival, rival.war_day, sim.now) \
				- sim.combat.frigates_lost_to(rival.id, rival.war_day, sim.now)
		if style == "peace" or edge <= (-2 if style in HUNTS else -1):
			sim.war.request_armistice(sim, rival, sim.now)


# Orders a ship, unless its route would cross a rival's space short of war, as the order form
# warns a player.
func _order(sim: Simulation, ship: Ship, dest: int, body: SystemBody = null) -> void:
	if not sim.crosses_rival(ship, sim.last_known(ship).state.next_star(), dest):
		sim.order_ship(ship, dest, body)


# Puts the envoy aboard a free frigate at Sol, keeps it at the border, and brings it home after.
func _carry_envoy(sim: Simulation, held: Dictionary) -> void:
	var envoy := sim.diplomacy.active_envoy()
	if envoy == null:
		return
	if envoy.stage == Diplomacy.Stage.WAITING:
		# The envoy ship if there is one, called home to Sol if it's away.
		for ship in sim.ships:
			if ship.role == "envoy" and ship.alive and not ship.laid_up and not ship.damage_known:
				held[ship.id] = true
				if sim.diplomacy.can_embark(sim, ship):
					sim.diplomacy.embark(sim, ship)
					_order(sim, ship, envoy.border)
				elif ship.ordered_star != 0 and ship.unconfirmed_orders() == 0:
					_order(sim, ship, 0)
				return
		var free := sim.ships.filter(func(s: Ship) -> bool:
			return (s.role == "frigate" and s.alive and not s.laid_up and not held.has(s.id) and not s.ordered_hunting
					and s.ordered_leader < 0 and not s.damage_known))
		for ship: Ship in free:
			if sim.diplomacy.can_embark(sim, ship):
				sim.diplomacy.embark(sim, ship)
				_order(sim, ship, envoy.border)
				held[ship.id] = true
				return
		# None at Sol: call one home for the envoy.
		for ship: Ship in free:
			if ship.ordered_star == 0:
				held[ship.id] = true
				return
		if not free.is_empty() and free[0].unconfirmed_orders() == 0:
			_order(sim, free[0], 0)
			held[free[0].id] = true
		return
	var carrier := sim.ships[envoy.ship]
	if not carrier.alive:
		return
	held[carrier.id] = true
	if envoy.news.begins_with("Aboard") or envoy.stage == Diplomacy.Stage.SAILING and carrier.ordered_star != envoy.border:
		if carrier.ordered_star != envoy.border and carrier.unconfirmed_orders() == 0 and envoy.stage == Diplomacy.Stage.SAILING:
			_order(sim, carrier, envoy.border)
	# Once headquarters hears the mission is over, the envoy comes home.
	if envoy.ended_heard >= 0.0 and carrier.ordered_star != 0 and carrier.unconfirmed_orders() == 0:
		_order(sim, carrier, 0)


# The hunter asks for as much Procurement as the council allows: O&M at its floor and
# Personnel at 20%.
func _ask_for_ships(sim: Simulation) -> void:
	var floor := sim.government.om_floor(sim)
	var ships: int = 80 - floor
	sim.economy.request = [floor, 20, ships]
