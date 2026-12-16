extends SceneTree
## Runs all tests and exits with code 1 if any fail:
##   godot --headless --path . -s tests/run_tests.gd

const REFERENCE := "res://tests/fixtures/web_prototype.json"
const TOLERANCE := 1e-6

var _checks := 0
var _failures := 0


func _initialize() -> void:
	_test_matches_web_prototype()
	_test_frame_rate_does_not_matter()
	_test_estimate_matches_arrival()
	_test_past_survives_new_orders()
	_test_auto_pause()
	_test_every_star_is_reachable()
	_test_systems_match_surveys()
	_test_known_bodies()
	_test_ship_sides()
	_test_last_known_shortcut()
	_test_red_dwarfs_are_quicker()
	_test_colony_life()
	_test_choose_world()
	_test_raids_and_frigates()
	_test_freighters_share_colonies()
	_test_budget()
	_test_home_condition()
	_test_economy_repeats()
	print("%d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures else 0)


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		if _failures <= 25:
			printerr("FAILED: ", what)


func _check_near(a: Variant, b: Variant, what: String) -> void:
	_check(_same(a, b), "%s: got %s, expected %s" % [what, a, b])


# Compares nested lists, allowing tiny rounding differences in numbers.
func _same(a: Variant, b: Variant) -> bool:
	if a is Array and b is Array:
		if a.size() != b.size():
			return false
		for i in a.size():
			if not _same(a[i], b[i]):
				return false
		return true
	if (a is int or a is float) and (b is int or b is float):
		return absf(a - b) <= TOLERANCE
	return typeof(a) == typeof(b) and a == b


# The same seeds and orders must give the same sector, movements and messages as
# the original prototype.
func _test_matches_web_prototype() -> void:
	var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE))
	_check_near(1.0 / Simulation.TICK_DAYS, reference.ticksPerDay, "ticks per day")
	for run: Dictionary in reference.runs:
		_compare_run(run, reference)


func _compare_run(run: Dictionary, reference: Dictionary) -> void:
	var label := "seed %d %s" % [run.seed, run.era]
	var sim := Simulation.new(int(run.seed), run.era, false)
	# The prototype used the same crossing time everywhere.
	for star in sim.stars:
		star.crossing = 1.0
	for i in run.stars.size():
		var star := sim.stars[i]
		var expected: Dictionary = run.stars[i]
		for field: String in expected:
			_check_near(star.get(field), expected[field], "%s star %d %s" % [label, i, field])
		_check_near(Array(sim.lanes[i]), run.lanes[i], "%s star %d lanes" % [label, i])
	_check_near(Array(sim.hops), run.hops, label + " hops")
	for i in run.raiders.size():
		_check_near(_legs(sim.raiders[i].track), run.raiders[i], "%s raider %d" % [label, i])

	var ticks := int(reference.ticksPerDay)
	var orders: Array = reference.orders.duplicate()
	var samples := 0
	for n in int(reference.days) * ticks + 1:
		if n:
			sim.tick()
		while not orders.is_empty() and int(orders[0][0]) * ticks == n:
			var order: Array = orders.pop_front()
			var ship := sim.ships[int(order[1])]
			if not ship.gone:
				sim.order_ship(ship, int(order[2]))
		if n % (50 * ticks) == 0:
			for i in sim.ships.size():
				var known := sim.last_known(sim.ships[i])
				var expected: Dictionary = run.positions[samples][i]
				_check_near([known.time, _state(known.state)], [expected.time, expected.state],
						"%s ship %d known position on day %d" % [label, i, n / ticks])
			samples += 1

	for i in run.ships.size():
		var ship := sim.ships[i]
		_check(ship.alive == run.ships[i].alive and ship.gone == run.ships[i].gone, "%s ship %d fate" % [label, i])
		_check_near(_legs(ship.track), run.ships[i].legs, "%s ship %d legs" % [label, i])
	for i in run.known.size():
		_check([sim.stars[i].survey_known, sim.stars[i].outpost_known] == run.known[i], "%s star %d knowledge" % [label, i])
	for i in run.sightings.size():
		var raider := sim.raiders[i]
		_check_near([raider.known_star, raider.known_day] if raider.is_known() else null, run.sightings[i],
				"%s raider %d sighting" % [label, i])
	_check_near(sim.log_entries.size(), run.log.size(), label + " log length")
	for i in mini(sim.log_entries.size(), run.log.size()):
		var entry := sim.log_entries[i]
		_check_near([entry.time, entry.text, entry.type], run.log[i], "%s log line %d" % [label, i])


func _legs(track: Track) -> Array:
	var result := []
	for i in track.legs.size():
		var leg := track.legs[i]
		# A leg ends when the next one starts, even if it was planned to run longer.
		var end := track.legs[i + 1].t0 if i + 1 < track.legs.size() else leg.t1
		if leg.kind == Leg.Kind.JUMP:
			result.append([leg.kind, leg.from_star, leg.to_star, leg.t0, end])
		else:
			result.append([leg.kind, leg.star, leg.f0, leg.t0, end])
	return result


func _state(state: TrackState) -> Array:
	if state.is_jumping():
		return [state.kind, state.from_star, state.to_star, state.progress]
	return [state.kind, state.star, state.f]


func _test_frame_rate_does_not_matter() -> void:
	var logs: Array[String] = []
	for frame_days: float in [0.01, 0.5, 37.0]:
		var sim := Simulation.new(1977, "Middle")
		sim.order_ship(sim.ships[0], 5)
		sim.order_ship(sim.ships[2], 17)
		while sim.now < 370.0:
			sim.advance(frame_days, false)
		var lines := sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool: return e.time <= 365.0)
		logs.append("\n".join(lines.map(func(e: Simulation.LogEntry) -> String: return "%f %s" % [e.time, e.text])))
	_check(logs[0] == logs[1] and logs[1] == logs[2], "same result at any frame rate")


func _test_estimate_matches_arrival() -> void:
	for era_name in Era.NAMES:
		var sim := Simulation.new(42, era_name)
		for dest in [0, 7, 31]:
			var ship := sim.ships[0]
			ship.track.legs = [Leg.stay(0, 0.0, 0.0, Leg.FOREVER)] as Array[Leg]
			ship.orders.clear()
			var estimate := sim.estimate(ship, dest)
			sim.order_ship(ship, dest)
			sim.tick()
			_check_near(ship.arrival_time, estimate.arrival_day, "%s estimate to star %d" % [era_name, dest])


func _test_past_survives_new_orders() -> void:
	var sim := Simulation.new(1977, "Middle")
	var ship := sim.ships[0]
	sim.order_ship(ship, 5)
	while sim.now < 40.0:
		sim.tick()
	var before := _state(ship.track.state_at(20.0))
	sim.order_ship(ship, 0)
	while sim.now < 80.0:
		sim.tick()
	_check(ship.orders[1].applied, "second order delivered")
	_check_near(_state(ship.track.state_at(20.0)), before, "position on day 20 unchanged by a later order")
	_check_near(sim.ships[0].arrival_star, 0, "ship turned back")


func _test_auto_pause() -> void:
	var sim := Simulation.new(1977, "Middle")
	sim.order_ship(sim.ships[0], 5)
	_check(sim.advance(2000.0, true), "stops when an important report arrives")
	_check(sim.now < 2000.0 and sim.log_entries[0].type != "cmd", "stops at the report")
	var stopped := sim.now
	sim.advance(1.0, false)
	_check_near(sim.now, stopped + 1.0, "leftover time is dropped after a stop")


func _test_every_star_is_reachable() -> void:
	for seed_value in 300:
		var sim := Simulation.new(seed_value, "Early")
		_check(not Array(sim.hops).has(Simulation.UNREACHABLE), "seed %d: every star reachable" % seed_value)


# What's in each system must agree with the survey report for it.
func _test_systems_match_surveys() -> void:
	var worlds: Array[String] = ["none", "marginal", "good"]
	for seed_value in 100:
		for star in Simulation.new(seed_value, "Middle").stars:
			var label := "seed %d %s" % [seed_value, star.name]
			var planets := 0
			var best_world := 0
			var best_tier := 0
			var ordered := true
			var sensible := true
			for i in star.bodies.size():
				var body := star.bodies[i]
				planets += 0 if body.is_belt() else 1
				best_world = maxi(best_world, worlds.find(body.world))
				best_tier = maxi(best_tier, SystemGenerator.TIERS.find(body.resources))
				ordered = ordered and (i == 0 or body.orbit_au > star.bodies[i - 1].orbit_au * 1.1)
				var giant := body.kind in [SystemBody.Kind.GAS_GIANT, SystemBody.Kind.ICE_GIANT]
				sensible = (sensible and body.output >= 1 and body.output <= 10
						and (body.capacity > 0.0 or body.name == "Earth")
						and not (giant and body.orbit_au < star.habitable_au * SystemGenerator.FROST_LINE))
			_check(planets == star.planets, label + ": planet count")
			_check(worlds[best_world] == star.world, label + ": best world")
			_check(SystemGenerator.TIERS[best_tier] == star.resources, label + ": richest resource")
			_check(ordered, label + ": orbits in order and apart")
			_check(sensible, label + ": sensible bodies")
			_check(star.main_body in star.bodies and star.main_body.world == star.world, label + ": main body")


func _test_known_bodies() -> void:
	var sim := Simulation.new(1977, "Middle")
	var star := sim.stars[5]
	_check(star.known_bodies().is_empty(), "nothing known before a survey")
	star.outpost_known = true
	_check(star.known_bodies() == [star.main_body], "an outpost reveals its own world")
	star.survey_known = true
	_check(star.known_bodies().size() == star.bodies.size(), "a survey reveals everything")


# A ship leaves a system on the side facing its next star and arrives on the side
# facing the one it came from.
func _test_ship_sides() -> void:
	var sim := Simulation.new(1977, "Middle")
	var ship := sim.ships[0]
	var route := sim.find_route(0, 5)
	sim.order_ship(ship, 5)
	sim.tick()
	var outbound := ship.track.state_at(45.0)
	_check(outbound.star == 0 and outbound.gate_to == route[1], "leaves toward the next star")
	var inbound := ship.track.state_at(ship.arrival_time - 10.0)
	_check(inbound.star == 5 and inbound.gate_to == route[-2], "arrives from the previous star")


# Finding the last report quickly must give the same answer as checking every step.
func _test_last_known_shortcut() -> void:
	for era_name in Era.NAMES:
		var sim := Simulation.new(99, era_name)
		var ship := sim.ships[0]
		var same := true
		for leg_number in 8:
			sim.order_ship(ship, (leg_number * 11 + 3) % 40)
			for i in 12:
				sim.advance(23.4375, false)
				var time := sim.now
				while time > 0.0 and time + sim.report_delay(ship.track.state_at(time)) > sim.now + 1e-6:
					time -= 0.5
				same = same and absf(sim.last_known(ship).time - maxf(time, 0.0)) < 1e-6
		_check(same, era_name + ": last known position")


func _test_red_dwarfs_are_quicker() -> void:
	var sim := Simulation.new(1977, "Middle")
	for star in sim.stars:
		var days := sim.crossing_days(star.id)
		_check(days < 35.0 if star.type == "M" else days <= 90.0, star.name + ": crossing time")
	_check_near(sim.crossing_days(0), 90.0, "Sol crossing time")


func _first_site(sim: Simulation) -> StarSystem:
	for star in sim.stars:
		if star.id != 0 and star.world == "good" and sim.hops[star.id] <= Economy.REACH:
			return star
	return null


func _ship_of(sim: Simulation, role: String) -> Ship:
	for ship in sim.ships:
		if ship.role == role:
			return ship
	return null


# A supplied colony grows and its freighter brings materials home; news lags behind.
func _test_colony_life() -> void:
	for with_freighter: bool in [true, false]:
		var sim := Simulation.new(42, "Middle")
		sim.raiders.clear()
		var star := _first_site(sim)
		sim.order_ship(_ship_of(sim, "colony"), star.id)
		if not with_freighter:
			_ship_of(sim, "freighter").laid_up = true
		while sim.economy.colonies.is_empty():
			sim.advance(1.0, false)
		var colony := sim.economy.colonies[0]
		_check(not colony.is_known(sim.now), "founding is not known at once")
		_check(sim.economy.known_colonies(sim.now).is_empty(), "unknown colony is not listed")
		sim.advance(colony.news_delay + 1.0, false)
		_check(colony.is_known(sim.now) and star.outpost_known, "founding becomes known")
		sim.advance(365.0 * 5, false)
		var known := colony.last_known(sim.now)
		var newest := sim.now - colony.news_delay
		_check(known.day <= newest and known.day > newest - 11.0, "news lags")
		if with_freighter:
			_check(colony.stage >= Colony.Stage.SETTLEMENT, "supplied colony grows")
			_check(sim.economy.materials_delivered(sim.now) > 0.0, "freighter delivers")
		else:
			_check(colony.stage == Colony.Stage.OUTPOST, "unsupplied outpost does not grow")
			_check(colony.supplies == 0.0, "supplies run out")
			_check(sim.economy.materials_delivered(sim.now) == 0.0, "only what arrives counts")


# A colony ship settles the body it was told to, livable or not.
func _test_choose_world() -> void:
	var sim := Simulation.new(42, "Late")
	for star in sim.stars:
		if star.id == 0 or star.bodies.size() < 2 or sim.hops[star.id] > Economy.REACH:
			continue
		var body: SystemBody = star.bodies.back()
		sim.order_ship(_ship_of(sim, "colony"), star.id, body)
		sim.advance(150.0, false)
		_check(sim.economy.colonies.size() == 1 and sim.economy.colonies[0].body == body, "settles the chosen body")
		return


# Raiders rob freighters unless a frigate is in the system.
func _test_raids_and_frigates() -> void:
	for guarded: bool in [false, true]:
		var sim := Simulation.new(42, "Middle")
		var star := _first_site(sim)
		var raider := sim.raiders[0]
		sim.raiders.assign([raider])
		raider.track.legs.assign([Leg.stay(star.id, 1.0, 0.0, Leg.FOREVER)])
		if guarded:
			_ship_of(sim, "frigate").track.legs.assign([Leg.stay(star.id, 0.0, 0.0, Leg.FOREVER)])
		var freighter := _ship_of(sim, "freighter")
		freighter.track.legs.assign([Leg.stay(star.id, 0.5, 0.0, Leg.FOREVER)])
		sim.advance(5.0, false)
		_check(freighter.has_supplies == guarded, "raid happens only without a frigate")


func _test_budget() -> void:
	var sim := Simulation.new(7, "Middle")
	var eco := sim.economy
	_check_near(eco.funds, eco.budget - eco.upkeep, "starting funds")
	var before := eco.funds
	eco.build(sim, "survey")
	_check_near(eco.funds, before - 3.0, "building costs funds")
	sim.advance(61.0, false)
	_check(sim.ships.size() == 6 and eco.construction.is_empty(), "ship is completed")
	var scout := _ship_of(sim, "survey")
	var upkeep := eco.total_upkeep(sim)
	eco.lay_up(sim, scout)
	_check(scout.laid_up and eco.total_upkeep(sim) < upkeep, "laying up saves upkeep")
	sim.order_ship(scout, 5)
	_check(scout.orders.is_empty(), "laid-up ships take no orders")
	eco.reactivate(sim, scout)
	_check(not scout.laid_up, "ship returns to service")

	# More ships than the budget can pay for.
	for i in 20:
		sim.ships.append(Ship.new(sim.ships.size(), "Extra %d" % i, "frigate"))
	while sim.now < 366.0:
		sim.advance(1.0, false)
	_check(eco.shortfall > 0.0 and eco.funds == 0.0, "too much upkeep causes a shortfall")
	_check(not eco.can_build("survey"), "no building during a shortfall")
	var short := eco.shortfall
	eco.ask_council(sim)
	_check(eco.shortfall == 0.0 and is_equal_approx(eco.owed, short), "council advance is owed")
	while sim.now < 731.0:
		sim.advance(1.0, false)
	_check(eco.budget >= Economy.MINIMUM_BUDGET, "there is always a minimum budget")


# Home moves one step a year at most, and always shows where it is heading first.
func _test_home_condition() -> void:
	for era_name in Era.NAMES:
		var sim := Simulation.new(5, era_name)
		var last := sim.economy.condition
		_check(last == Economy.Condition.STABLE, "home starts stable")
		for year in 14:
			while sim.now < (year + 1) * 365.0 - 30.0:
				sim.advance(1.0, false)
			var ahead := sim.economy.condition_ahead(sim.now)
			sim.advance(31.0, false)
			var condition := sim.economy.condition
			_check(absi(condition - last) <= 1, "one step a year")
			if condition < last:
				_check(ahead < last, "a fall is shown a month in advance")
			last = condition
		_check(last == Economy.Condition.CRISIS, era_name + ": doing nothing ends in crisis")


func _test_economy_repeats() -> void:
	var results: Array[String] = []
	for step: float in [1.0, 0.37]:
		var sim := Simulation.new(99, "Late")
		var star := _first_site(sim)
		sim.order_ship(_ship_of(sim, "colony"), star.id)
		while sim.now < 2000.0:
			sim.advance(step, false)
		var text := ""
		for entry in sim.log_entries:
			if entry.time <= 1999.0:
				text += "%.3f %s\n" % [entry.time, entry.text]
		results.append(text)
	_check(results[0] == results[1], "same orders, same result at any frame rate")


# Freighters spread themselves over the colonies without orders.
func _test_freighters_share_colonies() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	var eco := sim.economy
	_check(eco.freighters_needed(sim) == 0, "no colonies, no freighters needed")
	sim.order_ship(_ship_of(sim, "freighter"), 5)
	_check(_ship_of(sim, "freighter").orders.is_empty(), "freighters take no orders")
	for star in sim.stars:
		if star.world != "none" and star.id != 0 and sim.hops[star.id] <= Economy.REACH and eco.colonies.size() < 4:
			star.outpost = true
			eco.found_colony(sim, star, star.main_body, 0.0)
	while eco.freighters_in_service(sim) < 4:
		sim.ships.append(Ship.new(sim.ships.size(), "Hauler %d" % sim.ships.size(), "freighter"))
	sim.advance(200.0, false)
	_check(eco.freighters_needed(sim) > 0, "colonies need freighters")
	var ran_out := false
	for i in 300:
		sim.advance(10.0, false)
		for colony in eco.colonies:
			ran_out = ran_out or (colony.supplies <= 0.0 and colony.stage < Colony.Stage.COLONY)
	_check(not ran_out, "enough freighters keep every colony supplied")
	_check(eco.materials_delivered(sim.now) > 0.0, "freighters bring materials home")
	var before := eco.freighters_in_service(sim)
	eco.lay_up_freighter(sim)
	sim.advance(600.0, false)
	_check(eco.freighters_in_service(sim) == before - 1, "a freighter is laid up once it is home")
	_check(eco.freighters_to_lay_up == 0, "only one is laid up")
	var stored := eco.laid_up_freighters(sim)[0]
	_check(stored.track.state_at(sim.now).star == 0 and stored.route_star < 0, "a laid-up freighter stays home")
