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
	var sim := Simulation.new(int(run.seed), run.era)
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
