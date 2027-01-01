extends SceneTree
## Runs all tests and exits with code 1 if any fail:
##   godot --headless --path . -s tests/run_tests.gd

const REFERENCE := "res://tests/fixtures/web_prototype.json"
const TOLERANCE := 1e-6

var _checks := 0
var _failures := 0


func _initialize() -> void:
	# Nothing added to the root is in the tree before the first frame.
	await process_frame
	# An earlier run may have had the same process number.
	_clear_saves()
	_test_matches_web_prototype()
	_test_frame_rate_does_not_matter()
	_test_estimate_matches_arrival()
	_test_past_survives_new_orders()
	_test_auto_pause()
	_test_alert_kinds()
	await _test_alerts_on_screen()
	_test_every_star_is_reachable()
	_test_systems_match_surveys()
	_test_known_bodies()
	_test_ship_sides()
	_test_last_known_shortcut()
	_test_red_dwarfs_are_quicker()
	_test_crossings_are_pinned()
	_test_jump_limit_is_outside()
	_test_ships_climb_to_the_limit()
	_test_map_labels_leave()
	_test_star_names()
	_test_contacts_on_system_map()
	await _test_mars_is_settled()
	_test_colony_life()
	_test_colony_names()
	_test_portraits()
	_test_emblems()
	_test_rooms()
	_test_readiness_room()
	await _test_liking_lines_up()
	_test_council_votes()
	_test_luck()
	await _test_barren_site()
	await _test_random_start()
	_test_choose_world()
	_test_raids_and_frigates()
	_test_supply_routes()
	_test_feeder_route()
	_test_convoys()
	_test_ambush_between_jumps()
	_test_wealth_attracts_raiders()
	_test_auto_explore()
	_test_stop_exploring()
	_test_budget()
	_test_personnel_report()
	_test_posting_moves()
	_test_service_records()
	_test_records_of_convoys()
	_test_records_of_landings()
	await _test_record_screen()
	_test_fuel_burns()
	_test_refueling_stops()
	_test_fuel_sources()
	_test_pressing_on()
	_test_bringing_fuel()
	_test_groups_refuel()
	_test_fuel_and_standing_orders()
	_test_rich_belts()
	_test_fuel_stocks()
	_test_iridium_drawn()
	_test_iridium_priority()
	_test_iridium_mines()
	_test_convoys_wait_together()
	_test_depot_fuel_building()
	_test_depot_fuel_hauled()
	_test_depot_fuel_lost()
	_test_raiders_rob_fuel()
	_test_raiders_raid_depots()
	_test_rival_range()
	_test_rivals_raid_depots()
	_test_rivals_want_fuel()
	_test_medals_recommended()
	_test_medals_given()
	_test_medals_and_promotion()
	await _test_awards_screen()
	_test_passed_over()
	_test_unit_citations()
	_test_medals_and_politics()
	_test_raiders_demand()
	_test_demands_refused()
	_test_raiders_bluffed()
	_test_raiders_camp()
	_test_standing_raid_orders()
	_test_small_clans_first()
	await _test_demand_cards()
	_test_corvettes_ordered()
	_test_corvettes_by_route()
	_test_corvettes_guard()
	_test_corvettes_fight()
	_test_corvettes_come_home()
	await _test_corvette_buttons()
	_test_reserve_called()
	_test_reserve_goes_back()
	_test_reserve_ships()
	await _test_reserve_card()
	_test_fuel_mandates()
	_test_hawks_want_depots_and_belts()
	_test_treaty_shares_fuel()
	_test_treaties_draft_fuel()
	_test_fuel_readiness()
	_test_claims_in_war()
	_test_tanker_fuel()
	_test_tanker_fuel_alone()
	_test_tanker_weight()
	await _test_depot_fuel_on_screen()
	await _test_fuel_on_screen()
	await _test_stocks_on_screen()
	_test_streamers()
	_test_campaigns()
	_test_memorial()
	await _test_flag_screen()
	await _test_crew_board()
	await _test_personnel_scale()
	await _test_text_size()
	await _test_keys()
	await _test_title_painting()
	_test_ledger()
	_test_ships_a_year()
	_test_mandates_count_the_money()
	_test_build_plans()
	_test_home_condition()
	_test_economy_repeats()
	_test_mandates_make_sense()
	_test_mandates_wait_for_news()
	_test_investigating()
	await _test_investigate_button()
	_test_guard_and_safe_shipping()
	_test_votes()
	_test_confidence_and_removal()
	_test_council_favors()
	_test_captains()
	_test_leaving_without_a_captain()
	_test_survey_mishap()
	_test_lost_ships()
	_test_hard_landing()
	_test_battle_odds()
	_test_postures()
	_test_battle_news()
	_test_squadrons()
	_test_repairs()
	_test_damage_requests()
	_test_weapons()
	_test_range_changes()
	_test_magazines_and_systems()
	_test_field_repairs()
	_test_convoy_changes_hands()
	_test_hunting()
	_test_clans_come_back()
	_test_forecast()
	_test_waiting_ashore()
	_test_training_and_promotion()
	await _test_tours()
	_test_learning_in_command()
	_test_untrained_captain()
	_test_retiring_as_admiral()
	_test_captains_for_new_ships()
	_test_readiness_ratings()
	_test_officers_reasons()
	_test_readiness_reports()
	_test_misreporting()
	_test_doves_and_crews()
	_test_commitments()
	_test_requests_for_funds()
	_test_readiness_request()
	_test_personnel_share()
	_test_squadron_readiness()
	_test_squadron_drill()
	_test_groups()
	_test_group_reorganizing()
	_test_group_changes()
	_test_joining()
	await _test_groups_tab()
	_test_group_readiness()
	_test_clans_grow()
	_test_clans_join()
	_test_rivals_placed()
	_test_rival_values()
	_test_rival_ladder()
	_test_rival_deterrence()
	_test_rival_claims()
	_test_rival_contacts()
	_test_ships_at_sol()
	_test_warship_battle()
	_test_harassment()
	_test_border_clashes()
	_test_incidents()
	_test_breaking_the_rules()
	_test_rules_votes()
	_test_ultimatums()
	_test_shipyard_ultimatums()
	_test_handing_over_when_helpless()
	_test_blockades_sail()
	_test_agents_call_bluffs()
	_test_blockade_seizes()
	_test_blockade_broken()
	_test_retaking()
	_test_retaking_garrison()
	_test_retaking_leave()
	_test_retaking_defied()
	_test_retaking_counterattack()
	_test_retaking_barred()
	_test_retaking_saved()
	await _test_retake_screens()
	_test_distinct_intentions()
	_test_counting_a_fleet()
	_test_threat_estimates()
	_test_agents()
	_test_staff_file_reports()
	await _test_readiness_by_exception()
	await _test_agents_request()
	_test_threat_assessment()
	_test_shading_found_out()
	_test_threat_supplement()
	_test_threat_mandates()
	_test_loss_allowance()
	_test_war_motion()
	_test_war_vote()
	_test_war_judged()
	_test_envoy_voyage()
	_test_envoy_attacked()
	_test_ship_list()
	_test_other_lists()
	_test_attention()
	await _test_find_ship()
	await _test_right_click_orders()
	await _test_sky()
	await _test_sounds()
	await _test_shortcuts()
	_test_saves_of_played_games()
	_test_saves_of_busy_games()
	_test_what_saves_can_hold()
	_test_damaged_saves()
	_test_hostile_saves()
	_test_saves_with_freighters()
	_test_older_saves()
	_test_old_name()
	_test_save_files()
	await _test_save_screen()
	await _test_autosave()
	_test_log()
	await _test_search()
	_test_lit_side()
	await _test_panel_width()
	_test_faces()
	_test_known_position_is_steady()
	_test_treaty()
	_test_leaving_the_zone()
	_test_treaty_watch_card()
	_test_cheat_chance()
	_test_breach_seen()
	_test_breach_decided()
	_test_trust()
	_test_trust_moves()
	_test_order_warnings()
	_test_recognized_claims()
	_test_peace()
	_test_envoy_ship()
	_test_armistice()
	_test_armistice_judged()
	_test_show_flag()
	_test_flag_answered()
	_test_flag_reach()
	_test_incursion()
	_test_watch()
	_test_patrol()
	_test_raiders_go_by_watch()
	_test_credibility()
	_test_red_lines()
	_test_regime_credibility()
	_test_regime_drift()
	await _test_chrome_shift()
	await _test_council_voice()
	_test_news()
	_test_loyalty()
	await _test_petition_card()
	_test_uprising()
	_test_uprising_endings()
	_test_term()
	_test_epilogue_headings()
	_test_epilogue_text()
	_test_chronicle()
	await _test_epilogue_screen()
	_test_conduct()
	_test_conduct_recorded()
	_test_refusals()
	await _test_refusal_button()
	_test_lost_colonies_placed()
	_test_lost_colony_mandate()
	_test_occupation()
	_test_landing_force()
	_test_taking_a_world()
	_test_landing_fails()
	_test_world_answered()
	_test_world_in_the_peace()
	_test_peace_talks_over_worlds()
	_test_troops_elsewhere()
	_test_transports_lost()
	_test_conquest_mandate()
	await _test_landing_screens()
	_test_landings_saved()
	_test_convoys_form()
	_test_convoy_joined_later()
	_test_convoy_lands()
	_test_convoy_beaten()
	await _test_convoy_screens()
	_test_convoy_saved()
	_test_lead_never_loops()
	_test_rival_resolve()
	_test_rival_offers_peace()
	await _test_peace_offer_shown()
	_test_open_war_starts()
	_test_open_war_campaign()
	_test_open_war_home()
	_test_open_war_won()
	_test_open_war_lost()
	_test_open_war_saved()
	await _test_open_war_screens()
	_test_winning_over()
	_test_rival_takes_lost_colony()
	_test_proposed_envoy()
	await _test_envoy_and_lost_buttons()
	_test_chief_of_staff()
	await _test_chief_in_inbox()
	_test_standing_repairs()
	_test_standing_tours()
	await _test_standing_menu()
	await _test_order_dock()
	_test_couriers()
	await _test_first_steps()
	await _test_first_times()
	_test_decision_cards()
	await _test_uprising_card()
	_test_independence()
	_test_courting()
	await _test_declaration_card()
	_test_play_down()
	_test_kept_quiet()
	_test_rumors()
	await _test_request_buttons()
	_test_campaign()
	await _test_election_shown()
	await _test_bars()
	_test_opinion()
	_test_weariness()
	_test_weariness_effects()
	await _test_weariness_shown()
	_test_elections()
	await _test_statements()
	_test_public_budget()
	_test_regime_rules()
	_test_council_seats()
	_test_hawk_mandates()
	_test_forward_shipyards()
	_test_shipyard_raids()
	_test_opportunist_shipyard_raids()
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
# the original prototype. The prototype had a 40-star sector in every era, so the
# later eras are checked on that sector rather than their own larger one.
func _test_matches_web_prototype() -> void:
	var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE))
	_check_near(1.0 / Simulation.TICK_DAYS, reference.ticksPerDay, "ticks per day")
	for run: Dictionary in reference.runs:
		_compare_run(run, reference)


func _compare_run(run: Dictionary, reference: Dictionary) -> void:
	var label := "seed %d %s" % [run.seed, run.era]
	var sim := Simulation.new(int(run.seed), run.era, false, true)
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
				# The prototype looked back in half-day steps, so its report could be that much older.
				var about := "%s ship %d known position on day %d" % [label, i, n / ticks]
				_check(known.time > expected.time - 0.001 and known.time < expected.time + 0.5,
						"%s: day %s, prototype day %s" % [about, known.time, expected.time])
				_check_near(_state(sim.ships[i].track.state_at(expected.time)), expected.state, about + ", prototype's day")
				_check_near(_state(known.state), _state(sim.ships[i].track.state_at(known.time)), about + ", state")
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
		# The prototype called barren worlds "none", and only its last drive was fusion.
		var text := entry.text.replace("best world barren", "best world none").replace("none, only an asteroid belt", "none")
		text = text.replace("Early fusion", "Chemical").replace("Improved fusion", "Nuclear thermal").replace("Advanced fusion", "Fusion")
		# It also gave away the day a courier would really arrive, which is now kept from the player.
		if text.begins_with("Courier dispatched: "):
			for ship in sim.ships:
				for order in ship.orders:
					if order.sent == entry.time and text.begins_with("Courier dispatched: %s to " % ship.name):
						text = text.replace("about Day %d." % roundi(order.expected), "about Day %d." % roundi(order.delivered))
		_check_near([entry.time, text, entry.type], run.log[i], "%s log line %d" % [label, i])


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


func _test_alert_kinds() -> void:
	_check(AlertLevels.KINDS.size() == Alerts.Kind.size(), "every kind of news has a name and a level")
	var sim := Simulation.new(1977, "Middle")
	sim.send_report(3.0, "A scout.", "hos", true, Alerts.Kind.CONTACT)
	sim.send_report(6.0, "Nobody sorted this.", "rep", true)
	sim.send_report(9.0, "Not important.", "rep", false, Alerts.Kind.DECISION)
	var stops := AlertLevels.new().stopping()
	_check(Alerts.Kind.DECISION in stops and Alerts.Kind.BATTLE in stops and Alerts.Kind.CONTACT not in stops, "decisions and battles stop the clock at first")
	_check(sim.advance(20.0, true, stops), "stops for news that nobody sorted")
	_check_near(sim.now, 6.0, "but not for a scout")
	_check(sim.log_entries[0].kind == Alerts.Kind.DECISION, "the log knows the kind")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.kind == Alerts.Kind.CONTACT), "also of what didn't stop the clock")
	sim.advance(5.0, true, stops)
	_check_near(sim.now, 11.0, "news that isn't important never stops it")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text == "Not important." and e.kind == -1), "and has no kind")
	sim.send_report(12.0, "Another.", "rep", true)
	_check(not sim.advance(5.0, true, []), "nothing stops it if the player says so")
	# News still on its way in an older save has no kind.
	_check(Simulation.Report.new().kind == Alerts.Kind.DECISION, "without a kind it counts as serious")


func _test_alerts_on_screen() -> void:
	DirAccess.make_dir_recursive_absolute(SaveGame.folder)
	var levels := AlertLevels.new()
	levels.set_level(Alerts.Kind.RAID, AlertLevels.Level.STOP)
	levels.save_choices()
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	_check(main.alerts.level(Alerts.Kind.RAID) == AlertLevels.Level.STOP, "the choice is kept between sessions")
	main.get_node("%CouncilScreen").close()
	var menu: AlertMenu = main.find_child("Alerts", true, false)
	(menu.find_child("Defaults", true, false) as Button).pressed.emit()
	_check(main.alerts.level(Alerts.Kind.RAID) == AlertLevels.Level.NOTIFY, "the defaults come back")
	_check(main.sim.readiness.staff_file, "the staff file routine reports at first")
	(menu.find_child("EveryReport", true, false) as CheckBox).button_pressed = true
	_check(not main.sim.readiness.staff_file, "unless every report is to wait")
	main.new_sector()
	_check(not main.sim.readiness.staff_file, "also in the next game")
	main.get_node("%CouncilScreen").close()
	main.alerts.save_choices()
	var kept := AlertLevels.new()
	kept.load_choices()
	_check(kept.every_report, "and the next session")
	main.alerts.reset()
	var sim: Simulation = main.sim
	var feed: NewsFeed = main._feed
	sim.send_report(sim.now + 0.1, "A survey of Sol.", "rep", true, Alerts.Kind.SURVEY)
	sim.send_report(sim.now + 0.2, "A ship on station.", "rep", true, Alerts.Kind.STATION)
	main.set_speed(30.0)
	main._process(0.05)
	_check(main.speed == 30.0 and feed.get_child_count() == 1, "news to notify of comes up while the clock runs, and the rest is only logged")
	sim.send_report(sim.now + 0.1, "Something to decide.", "hos", true)
	main._process(0.05)
	_check(main.speed == 0.0 and feed.get_child_count() == 2, "a decision stops the clock and comes up")
	feed._process(NewsFeed.SECONDS + 1.0)
	_check(feed.get_child_count() == 1 and (feed.get_child(0) as Button).text == "Something to decide.", "what stopped the clock stays while it stands still")
	main.set_speed(1.0)
	feed._process(NewsFeed.SECONDS + 1.0)
	_check(feed.get_child_count() == 0, "and goes once it runs again")
	main.set_speed(0.0)
	sim.add_log(sim.now, "READINESS: the staff have drafted a report.", "rep")
	sim.log_entries[0].kind = Alerts.Kind.DECISION
	main.refresh()
	_check(feed.get_child_count() == 0, "what opens a screen of its own isn't told twice")
	for i in 9:
		sim.add_log(sim.now, "News %d." % i, "rep")
		sim.log_entries[0].kind = Alerts.Kind.COLONY
	main.refresh()
	_check(feed.get_child_count() == NewsFeed.MOST and (feed.get_child(-1) as Button).text == "News 8.", "only the newest have room")
	(feed.get_child(-1) as Button).pressed.emit()
	_check(feed.get_child_count() == NewsFeed.MOST - 1, "clicking a line takes it away")
	main.new_sector()
	_check(feed.get_child_count() == 0, "another game starts without the last one's news")
	# The other tests start from the defaults.
	levels.reset()
	levels.save_choices()
	root.remove_child(main)
	main.free()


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


# Finding the last report directly must give the same answer as searching for it.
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
				# Then finely through the half day after it.
				var later := minf(time + 0.5, sim.now)
				while later > time and later + sim.report_delay(ship.track.state_at(later)) > sim.now + 1e-6:
					later -= 0.005
				same = same and absf(sim.last_known(ship).time - maxf(maxf(time, later), 0.0)) < 0.006
		_check(same, era_name + ": last known position")


func _test_red_dwarfs_are_quicker() -> void:
	var sim := Simulation.new(1977, "Middle")
	for star in sim.stars:
		var days := sim.crossing_days(star.id)
		_check(days < 35.0 if star.type == "M" else days <= 90.0, star.name + ": crossing time")
	_check_near(sim.crossing_days(0), 90.0, "Sol crossing time")


# Travel times go by the star's type alone, wherever its jump limit is drawn.
func _test_crossings_are_pinned() -> void:
	var pinned := {"M": 0.3548387096774194, "K": 0.7526881720430108, "G": 1.0, "F": 1.0, "A": 1.0, "D": 0.3225806451612903}
	var seen := {}
	for seed_value in 12:
		for era_name in Era.NAMES:
			for star in Simulation.new(seed_value, era_name).stars:
				seen[star.type] = true
				_check(absf(star.crossing - pinned[star.type]) < 1e-12, "%s: crossing of a %s star" % [star.name, star.type])
	_check(seen.size() == pinned.size(), "every type of star is checked")


func _system_map(sim: Simulation, star: StarSystem) -> SystemMap:
	var map := SystemMap.new()
	root.add_child(map)
	map.size = Vector2(900, 700)
	map.sim = sim
	map.open(star)
	map._set_scale()
	return map


func _test_jump_limit_is_outside() -> void:
	for seed_value in 20:
		for star in Simulation.new(seed_value, "Middle").stars:
			_check(star.jump_limit_au >= star.main_body.orbit_au * 2.1, "%s: the jump limit is well outside the main world" % star.name)
	# Before a survey, the map shows only what the star's type tells.
	var sim := Simulation.new(1977, "Middle")
	for star in sim.stars:
		if star.id == 0 or star.survey_known or star.outpost_known:
			continue
		var map := _system_map(sim, star)
		var place := map._port_place()
		star.main_body = SystemBody.new()
		star.main_body.orbit_au = 50.0
		star.jump_limit_au = 90.0
		map._set_scale()
		_check(map._limit_au() == SystemGenerator.usual_limit(star.type) and map._port_place() == place,
				star.name + ": the map gives nothing away before a survey")
		map.free()


# From the main world a ship goes up out of the plane, meets the sphere of the jump limit, and
# never comes near the star on the way.
func _test_ships_climb_to_the_limit() -> void:
	var sim := Simulation.new(1977, "Middle")
	for star in sim.stars:
		star.survey_known = true
		var map := _system_map(sim, star)
		var radius := map._spread(star.jump_limit_au)
		var port := map._port_place()
		var good := true
		for gate: int in sim.lanes[star.id]:
			var toward := map._on_circle(map._gate_angle(gate), 1.0)
			for slot in 7:
				var state := TrackState.new()
				state.kind = Leg.Kind.CROSS
				state.star = star.id
				state.gate_from = -1
				state.gate_to = gate
				state.f = 1.0
				var limit := map._ship_place(state, slot)
				var climb := limit - port
				good = good and absf(limit.length() - radius) < 1e-4
				good = good and climb.z > Vector2(climb.x, climb.y).length() * 0.8
				for i in 21:
					state.f = i / 20.0
					var place := map._ship_place(state, slot)
					good = good and Vector2(place.x, place.y).length() > port.length() * 0.25 and place.length() <= radius + 1e-4
				if slot == 3:
					good = good and climb.dot(toward) > 0.0
		_check(good, star.name + ": ships climb out to the jump limit")
		map.free()


# A label may be nudged to stay whole while the thing it names is in view, and leaves with it.
func _test_map_labels_leave() -> void:
	var sim := Simulation.new(1977, "Middle")
	var map := _system_map(sim, sim.stars[0])
	var view := Rect2(Vector2.ZERO, map.size)
	var label := func(thing: Vector2) -> Rect2: return map._free_area(thing, Rect2(thing + Vector2(10, -12), Vector2(120, 15)))
	_check(view.encloses(label.call(Vector2(800, 300))), "a label is nudged into view beside its star")
	_check(label.call(Vector2(890, 300)).end.x > 940.0, "but doesn't stick to the edge")
	for thing: Vector2 in [Vector2(-150, 300), Vector2(910, 300), Vector2(400, -20), Vector2(400, 730)]:
		_check(not view.intersects(label.call(thing)), "a label leaves the map with its star, at %s" % thing)
	map.free()


# Star names keep clear of their star's rings, of each other and of ships.
func _test_star_names() -> void:
	var map := StarMap.new()
	map.size = Vector2(900, 700)
	var at := Vector2(400, 300)
	var words := Vector2(90, 20)
	var first := map._name_area(at, 21.0, words)
	_check(first.position.x >= at.x + 21.0 and absf(first.get_center().y - at.y) < 0.01, "a name stands to the right of the outermost ring")
	map._ship_markers.append(Rect2(at + Vector2(40, -5), Vector2(10, 10)))
	_check(map._name_area(at, 21.0, words).end.x <= at.x - 21.0, "on the left if a ship is in the way")
	_check(map._name_area(Vector2(60, 300), 5.0, words).position.x > 60.0, "or on the right near the left edge")
	map._ship_markers.clear()
	for i in 10:
		var area := map._name_area(at, 21.0, words)
		_check(not map._label_areas.any(func(other: Rect2) -> bool: return other.intersects(area)), "names don't cover each other")
		_check(not area.intersects(Rect2(at - Vector2(15, 15), Vector2(30, 30))) or i >= 8, "nor the star")
		map._label_areas.append(area)
	_check(not map._name_area(at, 21.0, words, false).has_area(), "in a crowd a minor name is left out")
	map.free()


# The system map lists every sighting headquarters has heard of, and no more than the reports said.
func _test_contacts_on_system_map() -> void:
	var sim := Simulation.new(1977, "Middle")
	sim.raiders.resize(1)
	var star := sim.stars[5]
	var rival: Rival = sim.rivals.list[0]
	var map := _system_map(sim, star)
	_check(map.contacts().is_empty(), "nothing has been reported yet")
	sim.now = 100.0
	sim.raiders[0].sighted(star.id, 95, 98.0, 2)
	rival.shadow.count = 2
	Rivals.sighted(rival.shadow, star.id, 90, 98.0, false, 2)
	Rivals.sighted(rival.scout, star.id, 80, 98.0, true, 1)
	var seen := map.contacts()
	_check(seen.size() == 3 and seen[0].text == "2 RAIDERS · 5d old", "raiders and rivals' ships are listed together")
	_check(seen[1].text == "2 UNIDENTIFIED SHIPS · 10d old" and Color(seen[1].color, 1.0) == StarMap.UNIDENTIFIED,
			"unidentified ships don't show whose they are")
	_check(seen[2].text == "%s SCOUT · 20d old" % rival.tag.to_upper()
			and Color(seen[2].color, 1.0).is_equal_approx(Color(Rivals.color(rival), 1.0)), "a known scout has its state's color")
	rival.shadow.count = 3
	_check(map.contacts()[1].text.begins_with("2 "), "the count stays as it was reported")
	Rivals.sighted(rival.shadow, star.id, 96, 99.0, true, 3)
	_check(map.contacts()[0].text == "3 %s WARSHIPS · 4d old" % rival.tag.to_upper(), "until there is newer word")
	var blockade := Blockades.Blockade.new()
	blockade.rival = rival
	blockade.star = star.id
	blockade.heard = 99.0
	sim.rivals.blockades.list.append(blockade)
	_check(map.contacts().size() == 2, "warships blockading the colony are drawn at it, not twice")
	map.star = sim.stars[6]
	_check(map.contacts().is_empty(), "other systems show nothing")
	map.free()


# Mars is part of the home world from the start: it is shown as settled, and is no place for a colony ship.
func _test_mars_is_settled() -> void:
	var people := 0.0
	for era_name in Era.NAMES:
		var early := Simulation.new(1977, era_name)
		var world: SystemBody = early.stars[0].bodies.filter(func(b: SystemBody) -> bool: return b.name == "Mars")[0]
		_check(world.home_people > people and world.home_people < world.capacity * 1e6, era_name + ": Mars is settled, more so in later eras")
		_check(early.economy.colony_at(0) == null, era_name + ": and is not one of the fleet's colonies")
		people = world.home_people
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var mars: SystemBody = sim.stars[0].bodies.filter(func(b: SystemBody) -> bool: return b.name == "Mars")[0]
	var ship := _ship_of(sim, "colony")
	var note: Label = main.get_node("%OrderNote")
	var send: Button = main.get_node("%SendButton")
	main.select_ship(ship.id)
	main.select_star(0)
	_check(send.disabled and note.text.contains("Mars is already settled"), "a colony ship at Sol is told why it can't settle there")
	main.select_body(mars)
	_check(send.disabled and note.text.contains("governed from Earth"), "and the same with Mars selected")
	sim.raiders.clear()
	sim.rivals.list.clear()
	sim.order_ship(ship, 5)
	sim.advance(20.0, false)
	main.refresh()
	_check(not send.disabled and note.text.contains("settlers still aboard"), "one on its way can be called home")
	sim.order_ship(ship, 0, mars)
	sim.advance(300.0, false)
	_check(ship.alive and sim.economy.colony_at(0) == null and ship.track.state_at(sim.now).star == 0, "and founds nothing at Sol")
	main.queue_free()
	await process_frame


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


# A supplied colony grows and its cargo transport brings materials home; news lags behind.
# Where nothing is livable, the order form offers the richest site, and a ship sent there lands.
func _test_barren_site() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var ship := _ship_of(sim, "colony")
	var star: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool:
		return s.world == "none" and s.planets > 0 and s.resources == "exotic" and s.rival < 0 and sim.hops[s.id] <= 3)[0]
	var site: Button = main.get_node("%SystemPanel")._site
	var note: Label = main.get_node("%OrderNote")
	var send: Button = main.get_node("%SendButton")
	main.select_ship(ship.id)
	main.select_star(star.id)
	_check(not site.visible and note.text.contains("hasn't been surveyed"), "an unsurveyed system gives nothing away")
	star.survey_known = true
	main.refresh()
	var body: SystemBody = main.get_node("%SystemPanel")._site_body
	var yields := func(b: SystemBody) -> float: return b.output * Economy.TIER_VALUE[b.resources]
	_check(site.visible and note.text.contains(body.name) and note.text.contains(body.resources), "a site is offered")
	_check(star.bodies.all(func(b: SystemBody) -> bool: return yields.call(b) <= yields.call(body)), "the one that yields most")
	_check(star.best_world() == "barren", "its best world is called barren")
	site.pressed.emit()
	_check(send.text == "Settle " + body.name and not site.visible, "choosing it readies the order")
	send.pressed.emit()
	sim.rivals.list.clear()
	sim.raiders.clear()
	sim.advance(400.0, false)
	_check(sim.economy.colony_at(star.id) != null and sim.economy.colony_at(star.id).body == body, "and the settlers land there")
	var good: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool: return s.world == "good" and s.id != 0)[0]
	_check(good.best_world() == "good", "a livable world is described as before")
	main.queue_free()
	await process_frame


# Two games on one seed share their sector and people, but not their luck.
func _test_luck() -> void:
	var games: Array[Simulation] = []
	for luck: int in [0, 0, 12345]:
		games.append(Simulation.new(1977, "Middle"))
		if luck:
			games[-1].vary_luck(luck)
	var start := func(sim: Simulation) -> Array:
		return [sim.stars.map(func(s: StarSystem) -> Array: return [s.full_name(), s.x, s.world, s.resources, s.rival]),
				sim.rivals.list.map(func(r: Rival) -> Array: return [r.name, r.home, r.intention, r.values]),
				sim.roster.officers.map(func(o: Officer) -> Array: return [o.name, o.skills]),
				sim.government.councillors.map(func(c: Councillor) -> Array: return [c.name, c.faction]),
				sim.raiders.map(func(r: Raider) -> int: return r.track.legs[0].star)]
	_check(start.call(games[0]) == start.call(games[2]), "a seed gives the same sector and people whatever the luck")
	var rolls := func(sim: Simulation) -> Array:
		return sim.luck_streams().map(func(r: SimRng) -> float: return r.next())
	var sources := 0
	for file in DirAccess.get_files_at("res://sim"):
		if file.ends_with(".gd"):
			for line in FileAccess.get_file_as_string("res://sim/" + file).split("\n"):
				sources += int(line.begins_with("var ") and line.strip_edges().ends_with(": SimRng"))
	_check(games[2].luck_streams().size() == sources and sources > 10, "every source of luck is varied (%d)" % sources)
	for sim in games:
		for ship: Ship in [sim.ships[0], sim.ships[1]]:
			sim.set_exploring(ship, true)
		sim.advance(1500.0, false)
	var story := func(sim: Simulation) -> Array:
		return sim.log_entries.map(func(e: Simulation.LogEntry) -> String: return e.text)
	_check(story.call(games[0]) == story.call(games[1]), "without varying it, a game repeats exactly")
	_check(story.call(games[0]) != story.call(games[2]), "with other luck, the same orders turn out differently")
	var first: Array = rolls.call(games[0])
	var other: Array = rolls.call(games[2])
	_check(range(first.size()).all(func(i: int) -> bool: return first[i] != other[i]), "in every part of the game")


# The game opens on a random sector, and typing a seed plays that one.
func _test_random_start() -> void:
	var seeds := {}
	for i in 3:
		var main: Control = load("res://ui/main.tscn").instantiate()
		root.add_child(main)
		await process_frame
		seeds[main.sim.seed_value] = true
		if i == 2:
			var title: TitleScreen = main._title
			_check(title.visible and not main._playing and not title._buttons.resume.visible, "the game opens on the title screen")
			title._buttons.new.pressed.emit()
			var before := title.seed_value
			(title.find_child("Another", true, false) as Button).pressed.emit()
			_check(title.seed_value != before and title._seed.text == str(title.seed_value), "another sector is a click away")
			title._seed.text = "42"
			title._seed.text_changed.emit("42")
			for text: String in ["", "-3", "x9", "0"]:
				title._seed.text = text
				title._seed.text_changed.emit(text)
			_check(title.seed_value == 42, "a typed seed is used, and what isn't a seed is passed over")
			var waited := 0
			while title._sector.is_busy() and waited < 2000:
				waited += 1
				await create_timer(0.005).timeout
			var there := Simulation.new(42, "Middle")
			_check(title._sector.stars.map(func(s: StarSystem) -> String: return s.name) == there.stars.map(func(s: StarSystem) -> String: return s.name)
					and title._sector._jumps == Array(there.hops), "the sector it gives turns behind the choices")
			title._buttons.begin.pressed.emit()
			_check(main.sim.seed_value == 42 and main._playing and not title.visible and main._council.visible, "and the council receives its new Admiral")
			_check(main.sim.stars[1].name == Simulation.new(42, "Middle").stars[1].name, "and gives its sector")
		main.queue_free()
		await process_frame
	_check(seeds.size() > 1, "the game opens on a different sector each time")


# An outpost with only a catalog number is named when it becomes a settlement, and headquarters
# uses the name everywhere once it hears. A world with a Rush-era name keeps it.
func _test_colony_names() -> void:
	var sim := Simulation.new(1977, "Middle")
	var free := sim.stars.filter(func(s: StarSystem) -> bool:
		return s.id != 0 and s.main_body and s.rival < 0 and sim.hops[s.id] <= 3)
	var plain: StarSystem = free.filter(func(s: StarSystem) -> bool: return s.claim == "")[0]
	var claimed: StarSystem = free.filter(func(s: StarSystem) -> bool: return s.claim != "")[0]
	var colony := sim.economy.found_colony(sim, plain, plain.main_body, sim.now)
	var old := sim.economy.found_colony(sim, claimed, claimed.main_body, sim.now)
	var number := plain.name
	var log_panel := LogPanel.new()
	root.add_child(log_panel)
	_check(colony.name == plain.main_body.name and plain.short_name() == number, "an outpost goes by its catalog number")
	colony.population = Colony.STAGE_POPULATION[1] + 100.0
	old.population = colony.population
	sim.advance(2.0, false)
	_check(colony.stage == Colony.Stage.SETTLEMENT and colony.chosen_name != "", "a settlement chooses a name")
	_check(colony.name == plain.main_body.name and plain.short_name() == number, "which isn't known until word arrives")
	log_panel.show_log(sim)
	sim.advance(sim.courier_delay(plain.id, 0.0) + 2.0, false)
	_check(colony.name in Economy.COLONY_NAMES and plain.short_name() == colony.name, "the colony and its star then share it")
	_check(plain.full_name() == "%s “%s”" % [number, colony.name], "beside the catalog number")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("named it %s." % colony.name)),
			"the report says so")
	log_panel.show_log(sim)
	_check(log_panel._named.get(colony.name) == "star:%d" % plain.id, "and the log links the new name")
	_check(SearchBox.find(sim, colony.name)[0].target == colony and SearchBox.find(sim, number)[0].target == colony,
			"search finds it by either")
	_check(old.name == claimed.claim and old.chosen_name == "", "a Rush-era name is kept")
	log_panel.queue_free()
	# No two alike, and none already in use elsewhere.
	var taken := {}
	for names: Array in [SectorGenerator.CLAIMS, SectorGenerator.MORE_CLAIMS] + Economy.SHIP_NAMES.values():
		for its_name: String in names:
			taken[its_name] = true
	var unique := true
	for i in 200:
		var its_name := sim.economy.next_colony_name() if i else colony.name
		unique = unique and not taken.has(its_name)
		taken[its_name] = true
	_check(unique, "colony names are never used twice")


func _test_colony_life() -> void:
	for with_cargo_transport: bool in [true, false]:
		var sim := Simulation.new(42, "Middle")
		sim.raiders.clear()
		sim.rivals.list.clear()
		var star := _first_site(sim)
		sim.order_ship(_ship_of(sim, "colony"), star.id)
		while sim.economy.colonies.is_empty():
			sim.advance(1.0, false)
		var colony := sim.economy.colonies[0]
		_check(not colony.is_known(sim.now), "founding is not known at once")
		_check(sim.economy.known_colonies(sim.now).is_empty(), "unknown colony is not listed")
		sim.advance(colony.news_delay + 1.0, false)
		_check(colony.is_known(sim.now) and star.outpost_known, "founding becomes known")
		if with_cargo_transport:
			sim.freight.assign(sim, _ship_of(sim, "cargo"), 0, star.id)
		sim.advance(365.0 * 5, false)
		var known := colony.last_known(sim.now)
		var newest := sim.now - colony.news_delay
		_check(known.day <= newest and known.day > newest - 11.0, "news lags")
		if with_cargo_transport:
			_check(colony.stage >= Colony.Stage.SETTLEMENT, "supplied colony grows")
			_check(sim.economy.materials_delivered(sim.now) > 0.0, "cargo transport delivers")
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


# Raiders rob cargo transports unless a frigate is in the system.
func _test_raids_and_frigates() -> void:
	for guarded: bool in [false, true]:
		var sim := Simulation.new(42, "Middle")
		var star := _first_site(sim)
		var raider := sim.raiders[0]
		sim.raiders.assign([raider])
		sim.combat.boldness = 0.0
		raider.track.legs.assign([Leg.stay(star.id, 1.0, 0.0, Leg.FOREVER)])
		if guarded:
			_ship_of(sim, "frigate").track.legs.assign([Leg.stay(star.id, 0.0, 0.0, Leg.FOREVER)])
		var cargo_transport := _ship_of(sim, "cargo")
		cargo_transport.track.legs.assign([Leg.stay(star.id, 0.5, 0.0, Leg.FOREVER)])
		sim.advance(5.0, false)
		_check(cargo_transport.has_supplies == guarded, "raid happens only without a frigate")


func _test_budget() -> void:
	var sim := Simulation.new(7, "Middle")
	var eco := sim.economy
	_check_near(eco.funds, eco.budget * eco.split[Economy.Priority.PROCUREMENT] / 100.0, "starting money to build with")
	_check_near(eco.om_funds, eco.budget * eco.split[Economy.Priority.OM] / 100.0 - eco.upkeep, "upkeep comes out of O&M")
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
	_check(eco.shortfall > 0.0 and eco.funds == 0.0 and eco.om_funds == 0.0, "too much upkeep causes a shortfall")
	_check(not eco.can_build("survey"), "no building during a shortfall")
	var short := eco.shortfall
	eco.ask_council(sim)
	_check(eco.shortfall == 0.0 and is_equal_approx(eco.owed, short), "council advance is owed")
	while sim.now < 731.0:
		sim.advance(1.0, false)
	_check(eco.budget >= Economy.MINIMUM_BUDGET, "there is always a minimum budget")


# What is left of a year's budget after 20% for Personnel and the upkeep buys two or three ships
# while the fleet is small, but not everything at once, and fewer as the fleet grows.
func _test_ships_a_year() -> void:
	for era_name in Era.NAMES:
		var eco := Simulation.new(7, era_name).economy
		var free := eco.budget * 0.8 - eco.upkeep
		var pair := eco.cost("frigate") + eco.cost("colony")
		_check(free >= pair - 0.01, "%s: a frigate and a colony ship in a year (%.1f of %.1f)" % [era_name, free, pair])
		_check(free < pair + eco.cost("frigate"), "%s: but not another frigate too" % era_name)
		_check(eco.funds >= eco.cost("colony"), "%s: the first year can start with a colony ship" % era_name)
		# Four frigates, three cargo transports, two survey ships and four colonies.
		var grown := eco.budget * 0.8 - 16.0
		_check(grown < pair and grown > 0.0, "%s: a grown fleet leaves less to build with (%.1f)" % [era_name, grown])


# Deadlines allow for the money that other open mandates already call for.
func _test_mandates_count_the_money() -> void:
	var sim := Simulation.new(7, "Middle")
	var gov := sim.government
	var eco := sim.economy
	var fleet := sim.ships.filter(func(s: Ship) -> bool: return s.role != "colony" and s.role != "frigate")
	sim.ships.assign(fleet)
	gov.mandates.clear()
	eco.funds = 10.0
	var alone := gov._days_to_build(sim, "frigate")
	_check_near(alone, eco.build_days("frigate"), "with the money in hand a frigate takes only its building")
	var settle := Mandate.new(Mandate.Kind.SETTLE_WORLD)
	gov.mandates.append(settle)
	_check_near(gov._money_promised(sim), eco.cost("colony"), "a settlement mandate calls for a colony ship")
	_check_near(gov._days_to_build(sim, "frigate"), alone + Economy.YEAR, "so the frigate waits a year for its money")
	eco.funds = 14.0
	_check_near(gov._days_to_build(sim, "frigate"), alone, "unless there is enough for both")
	eco.build(sim, "colony")
	_check(gov._money_promised(sim) == 0.0, "a colony ship being built is paid for")
	_check_near(gov._days_to_build(sim, "frigate"), alone, "and the rest still buys the frigate")
	eco.funds = 0.0
	eco.om_funds = 0.0
	eco.split.assign([80, 20, 0])
	_check_near(gov._days_to_build(sim, "frigate"), alone + Economy.YEAR * Government.LONGEST_MANDATE,
			"with nothing coming in to build with, it is years away")


# Every year's money adds up: what came in equals what went out, what is left and what is unpaid.
func _test_ledger() -> void:
	var sim := Simulation.new(7, "Middle")
	var eco := sim.economy
	var balanced := func() -> bool:
		var y := eco.this_year()
		return absf(y.money_in() - (y.spent() + eco.funds + eco.om_funds - eco.shortfall)) < 1e-6
	_check(eco.ledger.size() == 1 and eco.this_year().year == 1 and balanced.call(), "the first year opens balanced")
	_check_near(eco.this_year().total_upkeep(), eco.upkeep, "upkeep by kind adds up")
	eco.build(sim, "survey")
	_check(eco.this_year().ships["survey"] == 3.0 and balanced.call(), "a new ship is counted")
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.salvos = 2
	frigate.track.legs.assign([Leg.stay(0, 0.0, 0.0, Leg.FOREVER)])
	sim.advance(40.0, false)
	_check(eco.this_year().repairs > 0.0 and balanced.call(), "repairs and torpedoes are counted")
	eco.grant(1.5)
	_check(eco.this_year().grants == 1.5 and balanced.call(), "a grant is counted")
	var ahead := eco.projection(sim, 3)
	_check(ahead.size() == 3 and ahead[0].year == 2 and ahead.all(func(y: Economy.Year) -> bool: return y.projected),
			"three projected years")
	_check_near(ahead[0].total_upkeep(), eco.upkeep_ahead(sim), "projected upkeep counts ships being built")
	_check_near(ahead[0].repaid, 1.5, "next year repays the grant")
	_check(ahead[0].fleet["survey"] == eco.fleet_by_role(sim, false)["survey"] + 1, "ships on order count ahead")
	while sim.now < 366.0:
		sim.advance(1.0, false)
		if not balanced.call():
			break
	_check(balanced.call(), "balanced every day")
	var first := eco.ledger[0]
	_check(eco.ledger.size() == 2 and absf(first.money_in() - (first.spent() + first.left + first.om_left)) < 1e-6,
			"a closed year adds up")
	_check_near(eco.this_year().repaid, 1.5, "the advance is repaid")
	_check(first.fleet["survey"] == 3 and first.fleet["frigate"] == 1, "the year closes with the fleet in service: %s" % first.fleet)
	_check_near(eco.this_year().carried + eco.this_year().lapsed, first.left + first.om_left,
			"savings carry over, less any over the limit")

	# A shortfall: lay up a ship, then the council covers the rest.
	for i in 30:
		sim.ships.append(Ship.new(sim.ships.size(), "Extra %d" % i, "frigate"))
	while sim.now < 731.0:
		sim.advance(1.0, false)
	_check(eco.shortfall > 0.0 and balanced.call(), "a shortfall is upkeep still unpaid")
	var extra := sim.ships[sim.ships.size() - 1]
	extra.track.legs.assign([Leg.stay(0, 0.0, 0.0, Leg.FOREVER)])
	var short := eco.shortfall
	eco.lay_up(sim, extra)
	_check(extra.laid_up and eco.shortfall < short and balanced.call(), "laying up cuts the upkeep owed")
	eco.ask_council(sim)
	_check(eco.this_year().covered > 0.0 and balanced.call(), "the council's cover is counted")


func _test_personnel_report() -> void:
	var sim := Simulation.new(7, "Middle")
	var roster := sim.roster
	var ship: Ship = sim.ships.filter(func(s: Ship) -> bool: return s.captain >= 0 and Roster.is_open(sim, s))[0]
	var officer := roster.captain_of(ship)
	var began := officer.took_command
	_check(officer.postings(0.0).size() == 1 and officer.record.is_empty(), "a first command, not yet over")
	sim.advance(20.0, false)
	var ashore := sim.now
	roster.relieve(sim, officer)
	_check(officer.record.size() == 1 and officer.record[0].ship == ship.id and officer.record[0].from == began
			and officer.record[0].to == ashore, "a finished command goes on the record")
	sim.advance(10.0, false)
	roster.train(sim, officer, Officer.Skill.LOGISTICS)
	var back := officer.back_from_course
	var screen := PersonnelScreen.new()
	root.add_child(screen)
	screen.show_personnel(sim)
	_check(screen.find_child("Course%d" % Officer.Skill.LOGISTICS, true, false).find_children("*", "Label", true, false).any(
			func(l: Label) -> bool: return l.text.contains("Back Day %d" % back)), "the board says when they are back")
	_check(screen._table.get_child_count() == (roster.serving().size() + 1) * PersonnelScreen.COLUMNS.size(), "one line per officer")
	var own: Dictionary = screen._officers.rows.filter(func(r: Dictionary) -> bool: return r.officer == officer)[0]
	_check(own.bars.map(func(b: Dictionary) -> String: return b.kind) == ["command", "wait", "course"]
			and own.bars[2].to == back and own.bars[2].text == "back Day %d" % back, "their command, wait and course: %s" % [own.bars])
	var its_row: Dictionary = screen._ships.rows.filter(func(r: Dictionary) -> bool: return r.ship == ship)[0]
	_check(its_row.bars.size() == 1 and its_row.bars[0].to == ashore and its_row.bars[0].tour < 0.0, "the ship remembers its captain")
	sim.advance(back - sim.now + 1.0, false)
	_check(officer.record.size() == 2 and officer.record[1].studied == Officer.Skill.LOGISTICS and officer.record[1].to == back,
			"so does the course")
	# Moving straight from one ship to another.
	roster.assign(sim, officer, ship)
	var took := sim.now
	sim.advance(5.0, false)
	var other: Array = sim.ships.filter(func(s: Ship) -> bool: return s != ship and Roster.is_open(sim, s))
	if not other.is_empty():
		roster.assign(sim, officer, other[0])
		_check(officer.record.size() == 3 and officer.record[2].from == took and officer.record[2].ship == ship.id
				and officer.postings(sim.now).size() == 4, "a move ends one command and starts another")
	_check_saved(sim, "officers' records", 30)
	_clear_saves()
	screen.show_personnel(sim)
	_check(Officer.span(1.0) == "1 day" and Officer.span(364.0) == "364 days"
			and Officer.span(Economy.YEAR * 3.0) == "3.0 years", "spans in words")
	screen.queue_free()


# Nothing is on record before headquarters hears of it, and ship and officer agree.
func _test_service_records() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	sim.roster.danger = 0.0
	var records := sim.records
	var survey := _ship_of(sim, "survey")
	var surveyor := sim.roster.captain_of(survey)
	sim.order_ship(survey, sim.lanes[0][0])
	while records.entries.is_empty() and sim.now < 1000.0:
		sim.advance(1.0, false)
	_check(records.entries.size() == 1 and records.of_ship(sim, survey).is_empty(), "a survey isn't on record until word of it comes")
	sim.advance(records.entries[0].heard - sim.now + 1.0, false)
	var known := records.of_ship(sim, survey)
	_check(known.size() == 1 and known[0].kind == ServiceRecords.Kind.SURVEY and known[0].success
			and known[0].star == sim.lanes[0][0], "then it is")
	_check(records.of_officer(sim, surveyor) == known, "on the officer's record as well")

	# A battle, with one ship lost.
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	var battle := Battle.new()
	battle.star = sim.stars[sim.lanes[0][0]]
	battle.day = roundi(sim.now)
	battle.add_frigate(frigate, captain)
	battle.add_raider(4.0, 1)
	battle.units[0].destroyed = true
	battle.outcome = Battle.Outcome.LOST
	records.note_battle(sim, battle, sim.now)
	sim.combat.battles.push_front(battle)
	known = records.of_officer(sim, captain)
	_check(ServiceRecords.count(known, ServiceRecords.Kind.BATTLE) == 1 and ServiceRecords.count(known, ServiceRecords.Kind.BATTLE, true) == 0
			and ServiceRecords.count(known, ServiceRecords.Kind.LOST) == 1, "a lost battle and a lost ship")
	_check(ServiceRecords.told(sim, known).is_empty(), "the screen says nothing of a battle not yet watched")
	battle.seen = true
	_check(ServiceRecords.told(sim, known).size() == 2 and RecordScreen.totals(known) == "1 battle, 0 won · 1 ship lost",
			"and tells it afterwards: " + RecordScreen.totals(known))
	frigate.gone = true
	_check(records.of_ship(sim, frigate).size() == 2, "a lost ship keeps its record")
	frigate.gone = false

	# Those who commanded a ship, in order.
	var home: Ship = sim.ships.filter(func(s: Ship) -> bool: return s.captain >= 0 and Roster.is_open(sim, s))[0]
	var first := sim.roster.captain_of(home)
	sim.roster.relieve(sim, first)
	sim.advance(3.0, false)
	sim.roster.recruit(sim, sim.roster.candidates[0])
	var second: Officer = sim.roster.officers.back()
	sim.roster.assign(sim, second, home)
	_check(ServiceRecords.commands_of(sim, home).map(func(c: Array) -> Officer: return c[0]) == [first, second], "its commanding officers, in order")
	var loaded := _check_saved(sim, "service records", 30)
	_check(loaded != null and loaded.records.entries.size() >= 3, "they are saved")
	_clear_saves()


func _test_records_of_convoys() -> void:
	var sim := _with_colonies(1)
	var colony := sim.economy.colonies[0]
	var frigate := _ship_of(sim, "frigate")
	var cargo_transport := _ship_of(sim, "cargo")
	sim.freight.assign(sim, cargo_transport, 0, colony.star.id)
	sim.freight.set_escort(sim, cargo_transport, frigate)
	var trips := 0
	var was_there := false
	for i in 1500:
		sim.advance(1.0, false)
		var state := cargo_transport.track.state_at(sim.now)
		var there := state.star == colony.star.id and state.f <= 0.0 and not state.is_jumping()
		trips += int(there and not was_there)
		was_there = there
	sim.advance(sim.courier_delay(colony.star.id, 0.0), false)
	var mine := sim.records.of_ship(sim, frigate)
	_check(trips >= 3 and absi(ServiceRecords.count(mine, ServiceRecords.Kind.CONVOY) - trips) <= 1,
			"each trip counts once: %d of %d" % [mine.size(), trips])
	_check(ServiceRecords.count(sim.records.of_ship(sim, cargo_transport), ServiceRecords.Kind.CONVOY) == mine.size(), "for the cargo transport as well")
	var lines := RecordScreen.deeds(mine)
	_check(lines.size() == 1 and lines[0].what == "%d convoys brought in" % mine.size(), "convoys to one place share a line")
	# A cargo transport on its own is no convoy.
	sim.freight.set_escort(sim, cargo_transport, null)
	sim.advance(400.0, false)
	var before := sim.records.entries.size()
	sim.advance(600.0, false)
	_check(sim.records.entries.size() == before, "a lone cargo transport earns nothing")


func _test_records_of_landings() -> void:
	for wins: bool in [true, false]:
		var made := _conquest_war()
		var sim: Simulation = made[0]
		var world: Landings.World = made[2]
		_run_landings(sim, 10, 10)
		var ships := _convoy(sim, 6, 4)
		for ship in ships:
			_place(ship, world.star)
		ships[0].retaking = world.star
		_force_luck(sim, 4, wins)
		_run_landings(sim, 11, 22)
		var noted := sim.records.entries.filter(func(e: ServiceRecords.Entry) -> bool: return e.kind == ServiceRecords.Kind.LANDING)
		_check(noted.size() == 4 and noted.all(func(e: ServiceRecords.Entry) -> bool: return e.success == wins and e.star == world.star),
				"every transport has the landing on record: %d" % noted.size())
		var lost := sim.records.entries.filter(func(e: ServiceRecords.Entry) -> bool: return e.kind == ServiceRecords.Kind.LOST)
		_check(lost.size() == ships.filter(func(s: Ship) -> bool: return not s.alive).size(), "and every loss: %d" % lost.size())


# A quiet sector where a ship's tank holds what it is given.
func _fuel_sim() -> Simulation:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	sim.economy.draws_raiders = false
	sim.rivals.list.clear()
	sim.lost_colonies.list.clear()
	sim.tick()
	return sim


# A ship that is lying still has had it since it came, so that headquarters may know.
func _set_fuel(sim: Simulation, ship: Ship, level: float) -> void:
	ship.fuel_days.clear()
	ship.fuel_levels.clear()
	Fuel._set_left(ship, minf(sim.now, ship.track.legs.back().t0), level)


# A system this many jumps out with nothing to refuel at.
func _far(sim: Simulation, hops: int, but: Array[int] = []) -> int:
	for star in sim.stars:
		if sim.hops[star.id] == hops and star.id not in but:
			return star.id
	return -1


func _until_still(sim: Simulation, ship: Ship, most := 3000) -> void:
	for i in most:
		sim.advance(1.0, false)
		if ship.unconfirmed_orders() == 0 and not ship.arrival_pending:
			return


func _test_fuel_burns() -> void:
	var sim := _fuel_sim()
	var ship := _ship_of(sim, "frigate")
	_check(Fuel.left(ship, 0.0) == 12.0, "a frigate starts with 12 crossings")
	var far := _far(sim, 4)
	sim.order_ship(ship, far)
	sim.tick()
	var out := sim.crossing_days(0)
	_check_near(Fuel.left(ship, ship.track.legs[1].t0 + out / 2.0), 11.5, "half a crossing burns half")
	_check_near(Fuel.left(ship, ship.arrival_time), 10.0, "four jumps cost one crossing out and one in")
	_until_still(sim, ship)
	sim.advance(200.0, false)
	_check_near(Fuel.left(ship, sim.now), 10.0, "waiting in orbit burns nothing")
	_check_near(Fuel.left(ship, 0.0), 12.0, "what it had in the past stays known")
	_check(Fuel.known_left(sim, ship) == Fuel.left(ship, sim.last_known(ship).time), "headquarters knows as of the last report")
	sim.order_ship(ship, 0)
	_until_still(sim, ship)
	_check(Fuel.left(ship, sim.now) == 12.0, "it fills up at Sol")
	for role: String in Fuel.TANKS:
		_check(Fuel.BURNS.has(role) and Fuel.TANKS[role] >= 2.0 * Fuel.RESERVE, "%s can go out and back" % role)


func _test_refueling_stops() -> void:
	var sim := _fuel_sim()
	var ship := _ship_of(sim, "frigate")
	var near := _far(sim, 1)
	var far := _far(sim, 3)
	var trips := 0
	# Never home on its own account: out and back between two systems until the tank is low.
	sim.order_ship(ship, near)
	_until_still(sim, ship)
	for i in 4:
		sim.order_ship(ship, far if i % 2 == 0 else near)
		_until_still(sim, ship)
		trips += 1
	_check_near(Fuel.left(ship, sim.now), 2.0, "five trips leave the reserve")
	sim.advance(150.0, false)
	_check(not Fuel.known_dry(sim, ship) and not ship.stranded, "which is enough to leave")
	var plan := sim.estimate(ship, far)
	_check(plan.fuel.via == 0 and plan.refuel_days > 0.0 and plan.fuel.left == 10.0, "the order form sees the stop at Sol")
	sim.order_ship(ship, far)
	while ship.unconfirmed_orders() > 0 or ship.orders.back().applied == false:
		sim.advance(1.0, false)
	_check(ship.arrival_star == 0 and ship.refuel_for == far, "so it goes to Sol first")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("It will refuel at Sol")), "and says so")
	_until_still(sim, ship)
	_check(ship.track.state_at(sim.now).star == far and ship.refuel_for < 0, "and then where it was sent")
	# Couriers are given in whole days.
	_check(absf(ship.arrival_time - plan.arrival_day) < 1.0, "when the form said")
	_check_near(Fuel.left(ship, sim.now), 10.0, "with a full tank less two")
	_check(ship.station == far, "on station there")
	_check(_check_saved(sim, "fuel", 60) != null, "a game with fuel can be saved")
	_clear_saves()


func _test_fuel_sources() -> void:
	var sim := _with_colonies(3)
	var colony := sim.economy.colonies[0]
	var star := colony.star
	star.bodies.assign(star.bodies.filter(func(b: SystemBody) -> bool:
		return b.kind != SystemBody.Kind.GAS_GIANT and b.kind != SystemBody.Kind.ICE_GIANT))
	_check(not Fuel.is_source(sim, star.id) and SystemPanel.fuel_text(sim, star) == "", "a colony without a giant has no fuel")
	var ship := _ship_of(sim, "frigate")
	_place(ship, star.id)
	_set_fuel(sim, ship, 5.0)
	sim.advance(3.0, false)
	_check(Fuel.left(ship, sim.now) == 5.0, "so a ship there gets none")
	var giant := SystemBody.new()
	giant.kind = SystemBody.Kind.ICE_GIANT
	giant.name = "Giant"
	star.bodies.append(giant)
	star.survey_known = true
	_check(Fuel.is_known_source(sim, star.id) and SystemPanel.fuel_text(sim, star).begins_with("Ships refuel here"), "with one it has")
	sim.advance(2.0, false)
	_check(Fuel.left(ship, sim.now) == 5.0, "but nothing in store yet")
	colony.fuel = 20.0
	sim.advance(2.0, false)
	_check(Fuel.left(ship, sim.now) == 12.0, "and the ship fills up")
	var empty: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool:
		return Fuel.has_giant(s) and sim.economy.colony_at(s.id) == null and s.id != 0 and s.rival < 0)[0]
	empty.survey_known = true
	_check(not Fuel.is_source(sim, empty.id) and SystemPanel.fuel_text(sim, empty).begins_with("None yet"), "a giant without a colony has none")
	# The stop that makes the trip shortest is chosen.
	var beyond := _far(sim, 5, [star.id] as Array[int])
	_set_fuel(sim, ship, 3.0)
	_place(ship, _far(sim, 1, [star.id] as Array[int]))
	var stop := Fuel.forecast(sim, ship, beyond).via
	var length := func(id: int) -> int: return sim.jumps(ship.track.state_at(sim.now).star, id) + sim.jumps(id, beyond)
	_check(stop >= 0 and length.call(stop) <= length.call(0) and length.call(stop) <= length.call(star.id), "it refuels on the shortest way")


func _test_pressing_on() -> void:
	var sim := _fuel_sim()
	var ship := _ship_of(sim, "frigate")
	var near := _far(sim, 1)
	var far := _far(sim, 2)
	_place(ship, near)
	_set_fuel(sim, ship, 3.0)
	_check(sim.estimate(ship, far).fuel.via == 0 and sim.estimate(ship, far, true).fuel.via < 0, "it can be told not to stop")
	sim.order_ship(ship, far, null, false, false, true)
	_until_still(sim, ship)
	sim.advance(2.0, false)
	_check(ship.track.state_at(sim.now).star == far, "then it goes straight there")
	_check_near(Fuel.left(ship, sim.now), 1.0, "and has too little to leave")
	_check(ship.stranded, "so it is stranded")
	sim.advance(120.0, false)
	_check(Fuel.known_dry(sim, ship) and sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("OUT OF FUEL")).size() == 1, "headquarters hears once")
	sim.order_ship(ship, 0)
	sim.advance(120.0, false)
	_check(ship.track.state_at(sim.now).star == far and not ship.arrival_pending, "it can't follow an order to leave")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("too little fuel to leave") and e.text.contains("acknowledges")),
			"and says why")
	# Another ship with some to spare is enough to get it going.
	var other := _add_ship(sim, "frigate")
	_place(other, far)
	_set_fuel(sim, other, 6.0)
	sim.advance(2.0, false)
	_check_near(Fuel.left(other, sim.now), 5.0, "the other gives up one crossing")
	_check(not ship.stranded and ship.arrival_pending and ship.arrival_star == 0, "and it carries out the order it had")
	_until_still(sim, ship)
	_check(ship.track.state_at(sim.now).star == 0 and Fuel.left(ship, sim.now) == 12.0, "home again")


func _test_bringing_fuel() -> void:
	var sim := _fuel_sim()
	var ship := _ship_of(sim, "frigate")
	var cargo_transport := _ship_of(sim, "cargo")
	var far := _far(sim, 2)
	_place(ship, far)
	sim.advance(60.0, false)
	sim.fuel.send_fuel(sim, ship)
	_check(cargo_transport.fuel_run < 0, "no fuel is sent to a ship that has some")
	_set_fuel(sim, ship, 0.0)
	sim.advance(120.0, false)
	_check(sim.fuel.carrier(sim) == cargo_transport and Fuel.known_dry(sim, ship), "a cargo transport at Sol can help")
	sim.fuel.send_fuel(sim, ship)
	_check(cargo_transport.fuel_run == far and sim.fuel.incoming(sim, far) == cargo_transport, "one is sent")
	_check(ShipList.mission(sim, cargo_transport).begins_with("Taking fuel"), "and the list says so")
	_until_still(sim, cargo_transport)
	_check(Fuel.left(ship, sim.now) == 12.0 and not ship.stranded, "the frigate has a full tank")
	_check(cargo_transport.fuel_run < 0 and cargo_transport.track.state_at(sim.now).star == 0, "and the cargo transport is home")
	_check(Fuel.carried(cargo_transport, sim.now) == 0.0 and sim.fuel.deuterium > 100.0, "what it had left is back in store")
	# Nobody needs it any more when it gets there.
	sim.advance(5.0, false)
	_set_fuel(sim, ship, 0.0)
	sim.advance(120.0, false)
	sim.fuel.send_fuel(sim, ship)
	_set_fuel(sim, ship, 12.0)
	_until_still(sim, cargo_transport)
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("nobody in need")), "it says when nobody needs any")
	sim.advance(5.0, false)
	_check(cargo_transport.ordered_star == 0 and sim.economy.can_lay_up(sim, cargo_transport), "free for other work")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("refueled %s" % ship.name)), "as reported")


func _test_groups_refuel() -> void:
	var sim := _fuel_sim()
	var ships := _convoy(sim, 2, 1)
	var near := _far(sim, 1)
	var far := _far(sim, 2)
	for ship in ships:
		_place(ship, near)
		_set_fuel(sim, ship, 10.0)
	_set_fuel(sim, ships[2], 3.0)
	sim.advance(40.0, false)
	_check(sim.estimate(ships[0], far).fuel.via == 0, "the one with least decides for all")
	sim.order_ship(ships[0], far)
	sim.advance(60.0, false)
	_check(ships.all(func(s: Ship) -> bool: return s.refuel_for == far or s.track.state_at(sim.now).star == 0), "they all go for fuel")
	_until_still(sim, ships[0])
	for ship in ships:
		_check(ship.track.state_at(sim.now).star == far, "%s is there" % ship.role)
		_check_near(Fuel.left(ship, sim.now), Fuel.tank(ship) - 2.0, "%s filled up on the way" % ship.role)
	_check(ships[1].leader == ships[0].id and ships[2].escort == ships[0].id, "still together")
	# One that can't move at all doesn't hold the others back.
	for ship in ships:
		_set_fuel(sim, ship, 4.0)
	_set_fuel(sim, ships[2], 0.0)
	ships[0].laid_up = false
	sim.replan(ships[0], sim.now, 0)
	_check(ships[0].arrival_star == 0 and ships[1].arrival_pending and not ships[2].arrival_pending, "the frigates go without it")


func _test_fuel_and_standing_orders() -> void:
	# A patrol breaks off for fuel and takes up its round again.
	var sim := _fuel_sim()
	var ship := _ship_of(sim, "frigate")
	var stops: Array[int] = [_far(sim, 1), _far(sim, 2), _far(sim, 3)]
	sim.set_patrol(ship, stops)
	var seen := {}
	var least := 12.0
	var home := 0
	var was_home := true
	for i in 3000:
		sim.advance(1.0, false)
		var state := ship.track.state_at(sim.now)
		least = minf(least, Fuel.left(ship, sim.now))
		var is_home := state.kind == Leg.Kind.STAY and state.star == 0 or state.kind != Leg.Kind.JUMP and state.star == 0
		if is_home and not was_home:
			home += 1
			seen.clear()
		was_home = is_home
		if state.kind == Leg.Kind.STAY and state.star != 0:
			seen[state.star] = true
	_check(home >= 2 and least >= 0.0 and not ship.stranded, "it goes for fuel by itself: %d times, least %.2f" % [home, least])
	_check(ship.patrol == stops and ship.ordered_patrol == stops, "and stays on patrol")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("is low on fuel and will refuel at Sol")), "headquarters is told")
	# An exploring survey ship comes back for fuel and goes out again.
	sim = _fuel_sim()
	var scout := _ship_of(sim, "survey")
	for officer in sim.roster.officers:
		officer.skills.fill(5)
	sim.set_exploring(scout, true)
	sim.advance(3.0, false)
	_set_fuel(sim, scout, 5.0)
	var refueled := false
	for i in 1500:
		sim.advance(1.0, false)
		refueled = refueled or scout.fuel_levels[-1] == 24.0
	_check(refueled and scout.exploring and scout.ordered_exploring and not scout.stranded, "a survey ship refuels and explores on")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("has refueled at")), "and says where it is going")
	# A ship from a game saved before there was fuel has a full tank, wherever it is.
	var old := _fuel_sim()
	var frigate := _ship_of(old, "frigate")
	_place(frigate, _far(old, 2))
	frigate.fuel_days.clear()
	frigate.fuel_levels.clear()
	old.advance(3.0, false)
	_check(Fuel.left(frigate, old.now) == 12.0 and not frigate.stranded, "ships of older games start with a full tank")


func _test_rich_belts() -> void:
	for era_name in Era.NAMES:
		for seed_value in [1, 7, 42, 1977]:
			var sim := Simulation.new(seed_value, era_name)
			var rich := sim.stars.filter(func(s: StarSystem) -> bool: return s.rich_belt() != null)
			var within := func(hops: int) -> int:
				return rich.filter(func(s: StarSystem) -> bool: return sim.hops[s.id] <= hops and s.rival < 0).size()
			_check(within.call(3) >= 1 and within.call(5) >= 2 and sim.stars[0].rich_belt() == null, "%s %d: rich belts near Sol" % [era_name, seed_value])
			_check(rich.all(func(s: StarSystem) -> bool: return s.rich_belt().is_belt()), "only belts are rich")
			var again := Simulation.new(seed_value, era_name)
			_check(rich.all(func(s: StarSystem) -> bool: return again.stars[s.id].rich_belt() != null), "the seed decides which")
	var bare := Simulation.new(42, "Middle", false)
	_check(bare.stars.all(func(s: StarSystem) -> bool: return s.rich_belt() == null), "none without an economy")


func _test_fuel_stocks() -> void:
	var sim := _fuel_sim()
	var fuel := sim.fuel
	var ship := _ship_of(sim, "frigate")
	_check(fuel.deuterium == 120.0, "two years' deuterium to start with")
	sim.advance(100.0, false)
	_check(fuel.deuterium == 120.0, "and no room for more")
	_set_fuel(sim, ship, 5.0)
	sim.advance(1.0, false)
	_check(Fuel.left(ship, sim.now) == 12.0 and absf(fuel.deuterium - 113.0) < 0.3, "filling up takes it from the stock")
	# With little left, ships further down the line leave some for those ahead.
	fuel.line.assign([Fuel.Traffic.WARSHIPS, Fuel.Traffic.CARGO_TRANSPORTS, Fuel.Traffic.SURVEY, Fuel.Traffic.SETTLERS])
	var scout := _ship_of(sim, "survey")
	fuel.deuterium = 20.0
	_set_fuel(sim, scout, 2.0)
	_set_fuel(sim, ship, 5.0)
	sim.advance(1.0, false)
	_check(Fuel.left(ship, sim.now) == 12.0 and Fuel.left(scout, sim.now) == 2.0, "the first in line are served first")
	var far := _far(sim, 2)
	sim.order_ship(scout, far)
	sim.advance(2.0, false)
	_check(fuel.waiting(sim) == ([scout] as Array[Ship]) and fuel.lacks(sim, scout) == "deuterium", "the other waits at Sol")
	_check(not scout.stranded and not Fuel.known_dry(sim, scout), "without being stranded")
	fuel.deuterium = 60.0
	sim.advance(2.0, false)
	_check(fuel.waiting(sim).is_empty() and scout.arrival_star == far, "and leaves once there is enough")


func _test_iridium_drawn() -> void:
	var sim := _fuel_sim()
	var fuel := sim.fuel
	var ship := _ship_of(sim, "frigate")
	var near := _far(sim, 1)
	var far := _far(sim, 3)
	var a_day: float = Fuel.SOL_IRIDIUM["Middle"] / Economy.YEAR
	fuel.iridium = 50.0
	var start := int(sim.now)
	sim.order_ship(ship, far)
	sim.tick()
	_check_near(fuel.iridium, 44.0, "three jumps out and three back")
	_until_still(sim, ship)
	sim.order_ship(ship, 0)
	_until_still(sim, ship)
	sim.advance(1.0, false)
	_check(absf(fuel.iridium - 44.0 - a_day * (sim.now - start)) < 0.3, "and coming home costs no more")
	# What a ship doesn't use goes back, and what it uses beyond that is made good.
	fuel.iridium = 50.0
	start = int(sim.now)
	sim.order_ship(ship, near)
	_until_still(sim, ship)
	sim.order_ship(ship, far)
	_until_still(sim, ship)
	sim.order_ship(ship, 0)
	_until_still(sim, ship)
	sim.advance(1.0, false)
	var jumps := 1 + sim.jumps(near, far) + 3
	_check(absf(fuel.iridium - (50.0 - jumps) - a_day * (sim.now - start)) < 0.3, "%d jumps are charged for a longer trip" % jumps)
	_check(ship.iridium_held == 0.0, "it holds none at Sol")
	# Nobody leaves without it, but those away can always come home.
	_place(ship, far)
	fuel.iridium = 0.0
	sim.order_ship(ship, 0)
	_until_still(sim, ship)
	_check(ship.track.state_at(sim.now).star == 0, "a ship away comes home with none in stock")
	fuel.iridium = 0.0
	var settler := _ship_of(sim, "colony")
	sim.order_ship(settler, near)
	sim.advance(2.0, false)
	_check(fuel.waiting(sim).has(settler) and fuel.lacks(sim, settler) == "iridium", "one at Sol waits")
	sim.order_ship(settler, 0)
	sim.advance(1.0, false)
	_check(fuel.waiting(sim).is_empty(), "until it is told to stay")
	_check(_check_saved(sim, "fuel stocks", 60) != null, "a game with stocks can be saved")
	_clear_saves()


func _test_iridium_priority() -> void:
	var sim := _fuel_sim()
	var fuel := sim.fuel
	fuel.line.assign([Fuel.Traffic.SURVEY, Fuel.Traffic.CARGO_TRANSPORTS, Fuel.Traffic.WARSHIPS, Fuel.Traffic.SETTLERS])
	var ship := _ship_of(sim, "frigate")
	var scout := _ship_of(sim, "survey")
	fuel.iridium = 10.0
	sim.order_ship(ship, _far(sim, 1))
	sim.order_ship(scout, _far(sim, 2))
	sim.advance(1.0, false)
	_check(fuel.waiting(sim) == ([ship] as Array[Ship]) and scout.arrival_pending, "only the first in line leaves")
	fuel.move_up(Fuel.Traffic.WARSHIPS)
	fuel.move_up(Fuel.Traffic.WARSHIPS)
	_check(fuel.line == ([Fuel.Traffic.WARSHIPS, Fuel.Traffic.SURVEY, Fuel.Traffic.CARGO_TRANSPORTS, Fuel.Traffic.SETTLERS] as Array[int]), "the order can be changed")
	sim.advance(1.0, false)
	_check(fuel.waiting(sim).is_empty() and ship.arrival_pending, "which lets it go")
	fuel.move_up(Fuel.Traffic.WARSHIPS)
	_check(fuel.line[0] == Fuel.Traffic.WARSHIPS, "the first stays first")


func _test_iridium_mines() -> void:
	var sim := _with_colonies(1)
	var fuel := sim.fuel
	var colony := sim.economy.colonies[0]
	var belt := SystemBody.new()
	belt.kind = SystemBody.Kind.BELT
	belt.name = "Belt"
	belt.capacity = 0.01
	colony.star.bodies.append(belt)
	_check(Fuel.mined(sim, colony) == 0.0, "an ordinary colony mines none")
	belt.iridium = true
	colony.body = belt
	colony.supplies = 5000.0
	colony.unrest = 0.0
	_check_near(Fuel.mined(sim, colony), Fuel.SOL_IRIDIUM["Middle"] * Fuel.STAGE_IRIDIUM[colony.stage], "one on a rich belt does")
	colony.iridium = 7.0
	var cargo_transport := _ship_of(sim, "cargo")
	sim.freight.assign(sim, cargo_transport, 0, colony.star.id)
	for i in 1500:
		sim.advance(1.0, false)
		if not fuel._iridium_brought.is_empty():
			break
	_check(not fuel._iridium_brought.is_empty() and fuel._iridium_brought[0].y >= 7.0, "a cargo transport brings it to Sol")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("iridium from")), "and the log says so")
	var ship := Ship.new(0, "x", "cargo")
	ship.iridium_cargo = 2.0
	_check(Fuel.cargo_text(ship) == "2.0 iridium", "iridium alone")
	ship.cargo = 3.0
	_check(Fuel.cargo_text(ship) == "3.0 materials and 2.0 iridium", "with materials")


func _test_convoys_wait_together() -> void:
	var sim := _with_colonies(1)
	var star := sim.economy.colonies[0].star.id
	var cargo_transport := _ship_of(sim, "cargo")
	var frigate := _ship_of(sim, "frigate")
	sim.fuel.iridium = -2.0
	sim.freight.assign(sim, cargo_transport, 0, star)
	sim.freight.set_escort(sim, cargo_transport, frigate)
	sim.advance(5.0, false)
	_check(sim.fuel.waiting(sim).size() == 2, "the whole convoy waits: %d" % sim.fuel.waiting(sim).size())
	sim.fuel.iridium = 60.0
	sim.advance(2.0, false)
	_check(cargo_transport.arrival_star == star and frigate.arrival_star == star and cargo_transport.arrival_time == frigate.arrival_time,
			"and leaves together")


# An open depot with this much in store, that headquarters has known of for a while.
func _add_depot(sim: Simulation, star: int, fuel: float) -> Depots.Depot:
	var depot := Depots.Depot.new()
	depot.star = star
	depot.ready_day = -1000
	depot.set_fuel(-1000.0, fuel)
	sim.depots.list.append(depot)
	sim.stars[star].survey_known = true
	sim.stars[star].surveyed = true
	return depot


func _test_depot_fuel_building() -> void:
	var sim := _fuel_sim()
	var star := sim.stars[_far(sim, 2)]
	var cargo_transport := _ship_of(sim, "cargo")
	_check(not sim.depots.fits(sim, star), "no depot where nothing is surveyed")
	star.survey_known = true
	star.surveyed = true
	_check(sim.depots.fits(sim, star) and not sim.depots.fits(sim, sim.stars[0]), "one fits in a surveyed system, and not at Sol")
	sim.economy.funds = 5.0
	_check(sim.depots.problem(sim) != "", "it takes money")
	sim.economy.funds = 10.0
	sim.depots.order(sim, star)
	_check(sim.economy.funds == 4.0 and cargo_transport.depot_run == star.id and sim.depots.problem(sim) != "", "a cargo transport takes the parts")
	_check(sim.economy.this_year().depots == 6.0, "the ledger has it")
	sim.economy.funds = 10.0
	sim.depots.order(sim, star)
	_check(sim.economy.funds == 10.0, "it can't be ordered twice")
	_until_still(sim, cargo_transport)
	var depot := sim.depots.at(star.id)
	_check(depot != null and not depot.is_open(sim.now) and cargo_transport.track.state_at(sim.now).star == 0 and cargo_transport.depot_run < 0,
			"the parts are unloaded and the cargo transport is home")
	_check(not Fuel.is_known_source(sim, star.id), "it isn't open yet")
	var before := sim.economy.total_upkeep(sim)
	while sim.now < depot.ready_day + sim.courier_delay(star.id, 0.0) + 2.0:
		sim.advance(5.0, false)
	_check(depot.is_known(sim) and Fuel.is_known_source(sim, star.id), "it opens after 180 days")
	_check_near(sim.economy.total_upkeep(sim), before + 0.5, "and costs upkeep")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("fuel depot at") and e.text.contains("is open")), "as reported")
	_check(_check_saved(sim, "a depot", 200) != null, "a game with a depot can be saved")
	_clear_saves()
	# A rival gets there first.
	sim = _fuel_sim()
	star = sim.stars[_far(sim, 2)]
	star.survey_known = true
	cargo_transport = _ship_of(sim, "cargo")
	sim.economy.funds = 10.0
	sim.depots.order(sim, star)
	star.rival_claim = 0
	_until_still(sim, cargo_transport)
	sim.advance(1.0, false)
	_check(sim.depots.list.is_empty() and cargo_transport.depot_run < 0 and sim.economy.this_year().depots == 0.0, "the parts come home and are paid back")
	# Changing its orders at Sol gives the money back too.
	sim = _fuel_sim()
	star = sim.stars[_far(sim, 2)]
	star.survey_known = true
	cargo_transport = _ship_of(sim, "cargo")
	sim.economy.funds = 10.0
	sim.depots.order(sim, star)
	sim.depots.release(sim, cargo_transport)
	_check(sim.economy.funds == 10.0 and cargo_transport.depot_run < 0, "parts taken off at Sol cost nothing")


func _test_depot_fuel_hauled() -> void:
	var sim := _fuel_sim()
	var star := _far(sim, 2)
	var depot := _add_depot(sim, star, 0.0)
	var cargo_transport := _ship_of(sim, "cargo")
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.text.contains("no cargo transport fills it")), "the staff ask for a cargo transport")
	sim.fuel.deuterium = 60.0
	sim.depots.set_hauling(sim, cargo_transport, true)
	_check(cargo_transport.hauls and ShipList.status(sim, cargo_transport) == ShipList.Status.MISSION, "a cargo transport is given the work")
	sim.advance(2.0, false)
	_check(cargo_transport.fuel_run < 0, "it leaves Sol half a store")
	sim.fuel.deuterium = 120.0
	sim.advance(2.0, false)
	_check(cargo_transport.fuel_run == star and Fuel.carried(cargo_transport, sim.now) == 36.0 and sim.fuel.deuterium < 85.0, "it takes a load from Sol")
	_until_still(sim, cargo_transport)
	_check(depot.fuel() >= 30.0 and depot.fuel() <= 36.0, "and stores it, less what it burns: %.1f" % depot.fuel())
	_check(Fuel.carried(cargo_transport, sim.now) == 0.0 and cargo_transport.hauls, "it comes home for more")
	sim.advance(30.0, false)
	for i in 2000:
		sim.advance(1.0, false)
		if depot.fuel() >= Depots.CAPACITY - Depots.LEAST_LOAD and cargo_transport.fuel_run < 0 and not cargo_transport.arrival_pending:
			break
	sim.advance(20.0, false)
	_check(depot.fuel() <= Depots.CAPACITY and cargo_transport.fuel_run < 0, "it waits when there is no room: %.1f" % depot.fuel())
	# A ship refuels there, and officers count on it.
	var ship := _ship_of(sim, "frigate")
	_place(ship, star)
	_set_fuel(sim, ship, 4.0)
	var held := depot.fuel()
	sim.advance(2.0, false)
	_check(Fuel.left(ship, sim.now) == 12.0, "a frigate fills up at the depot")
	_check_near(depot.fuel(), held - 8.0, "from what is in store")
	sim.advance(60.0, false)
	_check_near(depot.known_fuel(sim), held - 8.0, "headquarters hears of it later")
	var beyond := -1
	for id in sim.lanes[star]:
		if sim.hops[id] == 3:
			beyond = id
	if beyond >= 0:
		_place(ship, beyond)
		_set_fuel(sim, ship, 3.0)
		_check(Fuel.plot(sim, ship, [] as Array[Ship], sim.now, _far(sim, 4), 0.0).via == star, "ships go there when it is nearest")
	sim.depots.set_hauling(sim, cargo_transport, false)
	_check(not cargo_transport.hauls, "it can be let go")


func _test_depot_fuel_lost() -> void:
	var sim := _fuel_sim()
	var star := _far(sim, 2)
	var rival: Rival = Simulation.new(42, "Middle").rivals.list[0]
	rival.systems.assign([sim.lanes[star][0]])
	rival.claims.clear()
	_check(sim.stars[star].main_body == null or sim.rivals.claim_targets(sim, rival).has(star), "a rival next door may claim it")
	var targets := sim.rivals.claim_targets(sim, rival)
	_add_depot(sim, star, 20.0)
	_check(not sim.rivals.claim_targets(sim, rival).has(star) and sim.rivals.claim_targets(sim, rival).size() >= targets.size() - 1, "rivals don't claim a system with a depot")
	var other := Simulation.new(42, "Middle")
	_add_depot(other, star, 20.0)
	other.stars[star].rival = other.rivals.list[0].id
	other.advance(1.0, false)
	_check(other.depots.list.is_empty() and not Fuel.is_source(other, star), "one is lost when a rival takes the system")


# A clan alone in the sector, resting at a system, in a game with fuel depots.
func _clan_at(sim: Simulation, star: int) -> Raider:
	var clan := Raider.new()
	clan.name = "Test clan"
	clan.hulls.assign([Battle.RAIDER_HULL])
	clan.track.legs.assign([Leg.stay(star, 1.0, 0.0, Leg.FOREVER)])
	sim.raiders.assign([clan])
	return clan


func _heard(sim: Simulation, begins: String) -> Array:
	return sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with(begins))


func _test_raiders_rob_fuel() -> void:
	var sim := _fuel_sim()
	var star := _far(sim, 2)
	var depot := _add_depot(sim, star, 0.0)
	var clan := _clan_at(sim, star)
	var hauler := _ship_of(sim, "cargo")
	hauler.cargo = 0.0
	hauler.has_supplies = false
	Fuel._set_carried(hauler, 0.0, 36.0)
	hauler.fuel_run = star
	hauler.track.legs.assign([Leg.stay(star, 0.5, 0.0, Leg.FOREVER)])
	sim.economy._rob_cargo_transports(sim, 1)
	_check(Fuel.carried(hauler, 1.0) == 0.0, "raiders take the fuel a cargo transport carries")
	_check(clan.plunder == 1 and clan.year_plunder == 2, "and it counts twice toward staying big")
	_check(sim.economy._last_raid_news == INF, "no materials were lost")
	sim.fuel._deliver(sim, hauler, star, 2.0)
	_check(depot.fuel() == 0.0, "nothing is left to deliver")
	sim.advance(120.0, false)
	_check(_heard(sim, "RAID: raiders took fuel for 36 crossings from").size() == 1, "headquarters hears what was taken")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("with no fuel left to give")), "and that it arrived empty")
	hauler.cargo = 2.0
	hauler.iridium_cargo = 1.5
	hauler.track.legs.assign([Leg.stay(star, 0.5, 0.0, Leg.FOREVER)])
	clan.track.legs.assign([Leg.stay(star, 1.0, 0.0, Leg.FOREVER)])
	sim.economy._rob_cargo_transports(sim, 200)
	_check(hauler.cargo == 0.0 and hauler.iridium_cargo == 0.0 and clan.year_plunder == 3, "ordinary cargo counts once")


func _test_raiders_raid_depots() -> void:
	var sim := _fuel_sim()
	var star := _far(sim, 2)
	var depot := _add_depot(sim, star, 40.0)
	var clan := _clan_at(sim, star)
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, star)
	sim.economy._rob_depots(sim, 1)
	_check(depot.fuel() == 40.0, "a frigate on guard keeps a depot safe")
	_place(frigate, 0)
	sim.economy._rob_depots(sim, 1)
	_check(depot.fuel() == 16.0 and clan.year_plunder == 2, "without one, raiders help themselves")
	_check(sim.depots.at(star).known_fuel(sim) == 40.0, "headquarters doesn't know yet")
	sim.economy._rob_depots(sim, 2)
	_check(depot.fuel() == 16.0, "a clan doesn't come back at once")
	sim.economy._rob_depots(sim, 1 + Depots.RAID_GAP)
	_check(depot.fuel() == 0.0, "but it does later")
	sim.economy._rob_depots(sim, 1 + 2 * Depots.RAID_GAP)
	_check(clan.year_plunder == 4, "an empty depot is not worth a raid")
	sim.raiders.clear()
	sim.advance(200.0, false)
	_check(_heard(sim, "RAID: raiders took fuel for 24 crossings from the depot").size() == 1, "headquarters hears of the raid")
	_check(clan.known_star == star, "and where the clan was")
	# Depots with fuel in them draw raiders; an empty one doesn't.
	_check(not sim.economy._raid_targets(sim).has(star), "nobody goes for an empty depot")
	depot.set_fuel(sim.now, 30.0)
	_check(sim.economy._raid_targets(sim).has(star) and sim.economy._fuel_places(sim).has(star), "a full one draws them")
	var other := _far(sim, 2, [star] as Array[int])
	var picks := {star: 0, other: 0}
	for i in 600:
		picks[sim.economy._least_watched(sim, [star, other] as Array[int], 1, {star: true})] += 1
	_check(picks[star] > 350 and picks[star] < 450, "twice as much as other places: %d of 600" % picks[star])


func _test_rival_range() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 3)
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	sim.rivals._choose_target(sim, rival)
	_check(rival.target_star == star, "a hostile rival wants a colony in reach")
	rival.reach[star] = 5
	sim.rivals._choose_target(sim, rival)
	_check(rival.target_star < 0 and not sim.rivals._can_sail(sim, rival, star), "but none past four jumps")
	rival.at_war = true
	sim.rivals._choose_target(sim, rival)
	_check(rival.target_star == star and Rivals.range_of(rival) == 6, "at war it goes farther")
	rival.reach[star] = 7
	_check(not Rivals.in_range(rival, star), "though not past six")
	rival.intention = Rival.Intention.EXPANSIONIST
	_check(Rivals.range_of(rival) == 4, "and only a hostile one")
	rival.reach[star] = 3
	_check(sim.open_war.next_target(sim, rival, 3) == star, "a war campaign keeps to the same range")
	rival.reach[star] = 5
	_check(sim.open_war.next_target(sim, rival, 3) < 0, "and goes no farther")
	_check(Retaking.strike_back(sim, rival, star, 30.0, 10) == Retaking.Counter.DONE, "nor does a counterattack")


func _test_rivals_raid_depots() -> void:
	var pair := _lone_rival(Rival.Intention.OPPORTUNIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 3)
	_check(sim.rivals.depot_target(sim, rival, 5) < 0, "no depot, nothing to raid")
	var depot := _add_depot(sim, star, 30.0)
	depot.set_fuel(-500.0, 0.0)
	_check(sim.rivals.depot_target(sim, rival, 5) < 0, "an empty one is not worth a trip")
	depot.set_fuel(-400.0, 30.0)
	_check(sim.rivals.depot_target(sim, rival, 5) == star, "an opportunist sees a depot nobody guards")
	_ship_of(sim, "cargo").hauls = true
	_check(sim.rivals.available_top(sim, rival, 5) == Rival.Step.CLASHES, "and it is reason enough for a border clash")
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, star)
	_seen(sim)
	_check(sim.rivals.depot_target(sim, rival, 5) < 0, "a guarded one it leaves alone")
	_place(frigate, 0)
	_seen(sim)
	var detachment := _station(rival, star, Rival.Mission.CLASH)
	sim.rivals._clash(sim, detachment, star, 5)
	_check(depot.fuel() == 0.0 and sim.depots.open_at(sim, star, 6) == null and not Fuel.is_source(sim, star), "its warships burn the fuel and wreck the depot")
	_check(depot.is_known(sim) and depot.known_fuel(sim) == 30.0, "headquarters doesn't know yet")
	_check(sim.rivals.depot_target(sim, rival, 6) < 0, "there is nothing left to raid")
	detachment.track.legs.assign([Leg.stay(rival.home, 1.0, 0.0, Leg.FOREVER)])
	detachment.home_by = 0.0
	rival.step = Rival.Step.QUIET
	sim.advance(ceilf(5.0 + sim.courier_delay(star, 0.0)), false)
	_check(depot.is_known_wrecked(sim) and SystemPanel.fuel_text(sim, sim.stars[star]).begins_with("Depot wrecked"), "then the news comes")
	_check(_heard(sim, "ATTACK: ").size() == 1 and _heard(sim, "ATTACK: ")[0].text.contains("burned fuel for 30 crossings"), "with what was lost")
	_check(rival.raided_heard > 0.0, "and the council counts it as a raid")
	sim.advance(300.0, false)
	_check(depot.is_known(sim) and not depot.is_known_wrecked(sim), "it is mended in time")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("is mended and open again")), "and reports so")


func _test_rivals_want_fuel() -> void:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 3)
	var system := sim.stars[star]
	for body in system.bodies:
		body.iridium = false
	system.bodies.assign(system.bodies.filter(func(b: SystemBody) -> bool: return b.kind not in [SystemBody.Kind.GAS_GIANT, SystemBody.Kind.ICE_GIANT]))
	system.outpost = true
	system.outpost_known = true
	var colony := sim.economy.found_colony(sim, system, system.main_body, 0.0)
	rival.credibility = 60.0
	_check(sim.rivals.wanted_colony(sim, rival) < 0, "a colony three jumps off is too far to demand")
	colony.body.iridium = true
	_check(Rivals._distance(sim, rival, star) == 2 and sim.rivals.wanted_colony(sim, rival) == star, "unless it mines iridium")
	sim.rivals._issue_ultimatum(sim, rival, 10)
	_check(sim.rivals.ultimatums.back().text(sim).contains("and its iridium"), "and the ultimatum says so")
	colony.body.iridium = false
	# Belts rich in iridium are claimed first.
	for body: SystemBody in sim.stars.map(func(s: StarSystem) -> SystemBody: return s.rich_belt()).filter(func(b: SystemBody) -> bool: return b != null):
		body.iridium = false
	var targets := sim.rivals.claim_targets(sim, rival)
	var wanted := targets.filter(func(id: int) -> bool: return sim.hops[id] > Rivals.SOL_BELTS and not sim.stars[id].bodies.is_empty()).back() as int
	sim.stars[wanted].bodies[0].iridium = true
	_check(targets.size() > 1, "it has a choice of systems to claim")
	sim.rivals._claim(sim, rival, 10)
	_check(rival.claims.has(wanted), "it claims the one with a rich belt")


func _test_claims_in_war() -> void:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	sim.roster.danger = 0.0
	var site := _first_site(sim)
	site.rival_claim = rival.id
	site.rival_claim_known = rival.id
	rival.claims.assign([site.id])
	_check(sim.rivals.bars_claim(sim, site.id) and not sim.depots.fits(sim, site), "a claim keeps the fleet out")
	rival.at_war = true
	site.survey_known = true
	_check(not sim.rivals.bars_claim(sim, site.id) and sim.depots.fits(sim, site), "in a war it doesn't")
	var ship := _ship_of(sim, "colony")
	ship.arrival_time = 5.0
	sim._settle(ship, site, 8.0)
	_check(site.outpost and site.rival_claim < 0 and rival.claims.is_empty(), "settlers take the system")
	_check(site.rival_claim_known == rival.id, "headquarters hears later")
	sim.advance(20.0, false)
	_check(site.rival_claim_known < 0, "and then the claim is off the map")
	# A world taken from a rival mines the rich belt in its system.
	var colony := sim.economy.colony_at(site.id)
	colony.body.iridium = false
	_check(not Fuel.mines(colony) and Fuel.mined(sim, colony) == 0.0, "a colony on a planet mines no belt")
	colony.digs_belt = true
	_check(Fuel.mines(colony) and Fuel.mined(sim, colony) > 0.0, "one that was a rival's does")


# A settled system that headquarters has heard of.
func _settle_far(sim: Simulation, star: int, stage := Colony.Stage.OUTPOST) -> Colony:
	sim.stars[star].survey_known = true
	sim.stars[star].surveyed = true
	var colony := sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, -3000.0)
	colony.stage = stage
	colony._history.clear()
	colony.record(-1000.0)
	sim.stars[star].outpost_known = true
	return colony


func _wants(sim: Simulation, kind: Mandate.Kind) -> Mandate:
	for option: Array in sim.government._options(sim, floori(sim.now / Economy.YEAR) + 1):
		if option[0].kind == kind:
			return option[0]
	return null


# A battle in the books for this ship, as headquarters would hear of it now.
func _note_win(sim: Simulation, ship: Ship, odds := 0.5, led := 1, hull := 1.0, at_colony := false) -> ServiceRecords.Entry:
	var entry := sim.records.note(ServiceRecords.Kind.BATTLE, ship, sim.lanes[0][0], sim.now, sim.now, true, "2 raider ships")
	entry.odds = odds
	entry.led = led
	entry.hull_left = hull
	entry.at_colony = at_colony
	return entry


func _medal_sim() -> Simulation:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	for officer in sim.roster.officers:
		officer.traits.assign([Officer.Trait.POLITICAL])
		officer.relationship = 50.0
	return sim


func _recommend_for(sim: Simulation, officer: Officer, medal: Awards.Medal) -> Awards.Recommendation:
	var entry := ServiceRecords.Entry.new()
	entry.officer = officer.id
	entry.ship = officer.ship
	entry.star = 0
	var one := Awards._recommend(entry, medal, "For the test.")
	sim.awards.open.append(one)
	return one


func _test_medals_recommended() -> void:
	var sim := _medal_sim()
	var awards := sim.awards
	var frigate := _ship_of(sim, "frigate")
	var survey := _ship_of(sim, "survey")
	var judged := func(entry: ServiceRecords.Entry) -> int:
		var one := awards._judge(sim, entry)
		return one.medal if one else -1
	_check(judged.call(_note_win(sim, frigate)) == -1, "an easy win earns nothing")
	_check(judged.call(_note_win(sim, frigate, 1.2)) == Awards.Medal.COMBAT, "beating a stronger force does")
	_check(judged.call(_note_win(sim, frigate)) == Awards.Medal.COMBAT, "and so does every third win")
	_check(judged.call(_note_win(sim, frigate, 1.2, 0)) == Awards.Medal.COMMENDATION, "those who followed are commended")
	_check(judged.call(_note_win(sim, frigate, 0.3, 1, 1.0, true)) == Awards.Medal.GUARDIAN, "defending a colony earns the Guardian's Cross")
	_check(judged.call(_note_win(sim, frigate, 0.8, 3)) == Awards.Medal.COMMAND, "leading three ships in a hard fight, Distinguished Command")
	_check(judged.call(_note_win(sim, frigate, 0.5, 0, 0.2)) == Awards.Medal.VALOR, "winning in a wreck, Valor")
	sim.records.entries.clear()
	sim.records._unheard.clear()
	awards._counts.clear()
	# In a batch at the end of the year, the best for each officer.
	for i in 10:
		sim.records.note(ServiceRecords.Kind.SURVEY, survey, 1, 0.0, 0.0)
	_note_win(sim, frigate, 1.2)
	_note_win(sim, frigate, 0.3, 1, 1.0, true)
	sim.advance(300.0, false)
	_check(awards.open.is_empty(), "nothing is put forward during the year")
	while sim.now < 366.0:
		sim.advance(1.0, false)
		if sim.readiness.draft():
			sim.readiness.approve(sim)
	var mine := awards.open.filter(func(r: Awards.Recommendation) -> bool: return r.officer in [frigate.captain, survey.captain])
	_check(mine.size() == 2 and mine[0].medal == Awards.Medal.GUARDIAN and mine[1].medal == Awards.Medal.RECONNAISSANCE,
			"one each at the year's end, the greatest first")
	_check(mine[1].citation.contains("10 systems"), "with a citation: " + mine[1].citation)
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "awards"), "the Admiral is told")
	awards._put_forward(sim, roundi(awards.open[0].day) + 365)
	_check(awards.open.is_empty(), "undecided, they lapse after a year")
	# Valor doesn't wait, but a battle not yet watched does.
	var battle := Battle.new()
	battle.star = sim.stars[sim.lanes[0][0]]
	battle.day = roundi(sim.now)
	battle.add_frigate(frigate, sim.roster.captain_of(frigate))
	battle.add_raider(6.0, 1)
	battle.commander = sim.roster.captain_of(frigate)
	battle.units[0].hull = 2.0
	battle.outcome = Battle.Outcome.DESTROYED
	_check_near(battle.odds(), 6.0 / battle.units[0].before, "odds compare the hulls")
	sim.records.note_battle(sim, battle, sim.now)
	sim.combat.battles.push_front(battle)
	sim.advance(2.0, false)
	_check(awards.open.is_empty(), "a battle the player hasn't watched isn't given away")
	battle.seen = true
	sim.advance(1.0, false)
	_check(awards.open.size() == 1 and awards.open[0].medal == Awards.Medal.VALOR, "valor is put forward at once")
	_check(_check_saved(sim, "recommendations", 30) != null, "they are saved")
	# The dead can be honored; those who left can't.
	var captain := sim.roster.captain_of(frigate)
	captain.status = Officer.Status.GONE
	captain.killed = true
	awards.run_day(sim, 400)
	_check(awards.open.size() == 1, "it stands if the officer died")
	awards.give(sim, awards.open[0], Awards.Medal.VALOR)
	_check(captain.awards.size() == 1 and sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("posthumously")), "and goes on their record")
	var other := sim.roster.captain_of(survey)
	_recommend_for(sim, other, Awards.Medal.COMBAT)
	other.status = Officer.Status.GONE
	awards.run_day(sim, 401)
	_check(awards.open.is_empty(), "not if they left the fleet")
	_clear_saves()


func _test_medals_given() -> void:
	var sim := _medal_sim()
	var awards := sim.awards
	var officers := sim.roster.officers
	var gained := func(officer: Officer, medal: Awards.Medal, given: Awards.Medal) -> float:
		var before := officer.relationship
		awards.give(sim, _recommend_for(sim, officer, medal), given)
		return officer.relationship - before
	var combat := Awards.Medal.COMBAT
	_check_near(gained.call(officers[0], combat, combat), 6.0, "the first is worth the most")
	_check_near(gained.call(officers[0], combat, combat), 5.1, "the next one less")
	_check(officers[0].awards.size() == 2 and Awards.list_text(officers[0]) == "Fleet Combat Medal ×2", "both are kept")
	_check_near(officers[0].reputation(), 3.0 * 1.85, "and add to their reputation")
	_check(Awards.reputation_name(officers[0]) == "Respected" and Awards.reputation_name(officers[1]) == "None yet", "which has a name")
	for i in 10:
		awards._given.append(Vector2(combat, sim.now))
	_check_near(awards.worth(combat, sim.now), Awards.LEAST_WORTH, "handed out freely, it is worth little")
	_check_near(awards.worth(combat, sim.now + 3.0 * 365.0), 1.0, "until those are three years old")
	_check_near(awards.worth(Awards.Medal.VALOR, sim.now), 1.0, "other medals keep their worth")
	awards._given.clear()
	for pair: Array in [[Officer.Trait.AMBITIOUS, 1.5], [Officer.Trait.GLORY_SEEKER, 2.0], [Officer.Trait.HUMANITARIAN, 0.5]]:
		officers[1].traits.assign([pair[0]])
		officers[1].relationship = 50.0
		awards._given.clear()
		_check_near(gained.call(officers[1], combat, combat), 6.0 * pair[1], "%s takes it their own way" % Officer.TRAIT_NAMES[pair[0]])
	# More than was earned.
	awards._given.clear()
	officers[2].traits.assign([Officer.Trait.BY_THE_BOOK])
	var before := officers[2].relationship
	gained.call(officers[0], combat, Awards.Medal.COMMENDATION)
	_check(officers[2].relationship == before, "a lesser award offends nobody")
	gained.call(officers[0], combat, Awards.Medal.VALOR)
	_check_near(officers[2].relationship, before - Awards.UNEARNED, "a greater one offends a By-the-book officer")
	var one := _recommend_for(sim, officers[0], combat)
	awards.give(sim, one, Awards.Medal.RECONNAISSANCE)
	_check(awards.open.has(one), "only what is on offer can be given")
	var count := officers[0].awards.size()
	awards.decline(sim, one)
	_check(awards.open.is_empty() and officers[0].awards.size() == count, "or nothing")
	awards.give(sim, one, combat)
	_check(officers[0].awards.size() == count, "a decision is final")
	# Fame makes a Glory-seeker hold on longer.
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	captain.traits.assign([Officer.Trait.GLORY_SEEKER])
	captain.awards.clear()
	var limits: Array[float] = []
	for i in 2:
		var battle := Battle.new()
		battle.star = sim.stars[1]
		battle.add_frigate(frigate, captain)
		battle.add_raider(6.0, 1)
		battle.fight(SimRng.new(1), 0.4)
		limits.append(battle._limit)
		awards.give(sim, _recommend_for(sim, captain, combat), Awards.Medal.VALOR)
	_check_near(limits[1] - limits[0], Battle.PROUD_LIMIT, "a famous Glory-seeker risks more")


func _test_medals_and_promotion() -> void:
	var sim := _medal_sim()
	var able: Array[Officer] = []
	for officer in sim.roster.serving():
		officer.rank = Officer.Rank.LT_COMMANDER
		officer.took_command = -3000.0
		officer.promoted = -3000.0
		officer.courses = 1
		able.append(officer)
	var junior := able[0]
	var senior := able[1]
	senior.years_in_command = 9
	_check(sim.roster.promotion_bar(sim, junior) == "" and sim.roster.promotion_bar(sim, senior) == "", "both qualify")
	sim.awards.give(sim, _recommend_for(sim, junior, Awards.Medal.COMBAT), Awards.Medal.COMBAT)
	var before := senior.relationship
	sim.roster.promote(sim, junior)
	_check(junior.rank == Officer.Rank.COMMANDER and senior.relationship == before, "nobody minds a decorated officer going first")
	# An Ambitious one with a medal expects it.
	senior.traits.assign([Officer.Trait.AMBITIOUS])
	sim.awards.give(sim, _recommend_for(sim, senior, Awards.Medal.COMBAT), Awards.Medal.COMMENDATION)
	_check(senior.expects_promotion < 0.0, "a commendation promises nothing")
	sim.awards.give(sim, _recommend_for(sim, senior, Awards.Medal.COMBAT), Awards.Medal.COMBAT)
	_check_near(senior.expects_promotion, 730.0, "a medal does")
	before = senior.relationship
	sim.awards.run_day(sim, 729)
	_check(senior.relationship == before, "they wait two years")
	sim.awards.run_day(sim, 730)
	_check_near(senior.relationship, before - Awards.LET_DOWN if sim.roster.promotion_bar(sim, senior) == "" else before, "and are let down")
	_check(senior.expects_promotion < 0.0, "once")


func _test_awards_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main._council.close()
	var sim: Simulation = main.sim
	var captain := sim.roster.captain_of(_ship_of(sim, "frigate"))
	for i in 3:
		_recommend_for(sim, captain, Awards.Medal.COMBAT)
	main.refresh()
	main.go_to("awards")
	var screen: AwardsScreen = main._awards
	_check(screen.visible and screen._rows.get_child_count() == 3 and screen._all.visible, "each has a row")
	var row: Control = screen._rows.get_child(0)
	var pick: OptionButton = row.find_children("*", "OptionButton", true, false)[0]
	_check(pick.item_count == 4 and pick.text == "Fleet Combat Medal (recommended)", "the recommended medal is chosen: " + pick.text)
	pick.select(0)
	pick.item_selected.emit(0)
	(row.find_child("Give", true, false) as Button).pressed.emit()
	_check(captain.awards.size() == 1 and captain.awards[0].medal == Awards.Medal.COMMENDATION, "another can be given")
	(screen._rows.get_child(0).find_child("Decline", true, false) as Button).pressed.emit()
	_check(captain.awards.size() == 1 and screen._rows.get_child_count() == 1, "or none")
	screen._all.pressed.emit()
	_check(captain.awards.size() == 2 and not screen.visible, "with the last decided it closes")
	var cited := Awards.ShipRecommendation.new()
	cited.ship = captain.ship
	cited.officer = captain.id
	cited.star = 0
	cited.text = "For the test."
	sim.awards.ships.append(cited)
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "awards"), "a ship waits for a decision too")
	main.go_to("awards")
	_check(screen._rows.get_child_count() == 1, "and has a row")
	(screen._rows.get_child(0).find_child("Give", true, false) as Button).pressed.emit()
	_check(sim.ships[captain.ship].citations.size() == 1 and not screen.visible, "it can be cited")
	main.open_record(sim.ships[captain.ship])
	_check(main._record._medals_heading.visible and main._record._medals.get_child_count() == 4, "its record shows the citation")
	main._record.close()
	main.open_record(captain)
	_check(main._record._medals.get_child_count() == 8 and main._record._summary.text.contains("reputation"), "the record lists both")
	main._record.close()
	main.go_to(captain)
	main.refresh()
	_check(main._officers.card_of(captain)._medals.visible, "and the card shows their ribbons")
	main.free()


# An outpost with a clan of so many ships at it, and no other raiders or rivals.
func _raided(ships := 3) -> Array:
	var sim := Simulation.new(42, "Middle")
	sim.rivals.list.clear()
	sim.intel.dossiers.clear()
	sim.economy.draws_raiders = false
	sim.combat.boldness = 0.0
	sim.roster.danger = 0.0
	var star := _first_site(sim)
	star.outpost = true
	star.outpost_known = true
	var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
	colony.news_delay = 0.0
	colony.supplies = 600.0
	var raider := sim.raiders[0]
	sim.raiders.assign([raider])
	raider.hulls.clear()
	for i in ships:
		raider.hulls.append(Battle.RAIDER_HULL)
	raider.track.legs.assign([Leg.stay(star.id, 1.0, 0.0, Leg.FOREVER)])
	return [sim, colony, raider]


# Runs until something is true, and says whether it came true. Reports are approved.
func _until(sim: Simulation, done: Callable, most := 900.0) -> bool:
	var end := sim.now + most
	while sim.now < end:
		if done.call():
			return true
		sim.advance(1.0, false)
		if sim.readiness.draft():
			sim.readiness.approve(sim)
	return done.call()


func _test_raiders_demand() -> void:
	var made := _raided()
	var sim: Simulation = made[0]
	var colony: Colony = made[1]
	var raider: Raider = made[2]
	sim.advance(2.0, false)
	_check(sim.demands.list.size() == 1, "a clan at an unguarded colony makes a demand")
	var demand := sim.demands.list[0]
	_check(demand.goods == Demands.Goods.SUPPLIES and demand.amount > 0.0, "of what the colony has: " + demand.goods_text())
	_check(raider.track.state_at(sim.now).is_jumping(), "and leaves")
	_check(sim.demands.waiting(sim).is_empty(), "Sol doesn't know yet")
	_check(_until(sim, func() -> bool: return not sim.demands.waiting(sim).is_empty()), "until the news arrives")
	_check_near(demand.returns - demand.deadline, sim.courier_delay(demand.star, 0.0), "there is always time for an answer to get there")
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "demand"), "the Admiral is told")
	_check(_check_saved(sim, "a demand", 200) != null, "it is saved")
	var hawk: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.HAWKS)[0]
	var before := hawk.relationship
	made = _raided()
	sim = made[0]
	colony = made[1]
	_until(sim, func() -> bool: return not sim.demands.waiting(sim).is_empty())
	demand = sim.demands.list[0]
	hawk = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.HAWKS)[0]
	before = hawk.relationship
	sim.demands.reply(sim, demand, Demands.Answer.PAY)
	_check_near(hawk.relationship, before + Demands.HAWKS, "Hawks don't like paying")
	_check(sim.demands.waiting(sim).is_empty(), "it is answered")
	colony.supplies = 500.0
	var last := [500.0]
	_check(_until(sim, func() -> bool:
		if demand.state == Demands.State.SETTLED:
			return true
		last[0] = colony.supplies
		return false), "they come back for it")
	_check(sim.now >= demand.returns and absf(last[0] - colony.supplies - demand.amount) <= 1.5, "and take what they asked for")
	_check(sim.demands.is_safe(demand.raider, demand.star, sim.now + 300.0) and not sim.demands.is_safe(demand.raider, demand.star, sim.now + 400.0),
			"that clan leaves it alone for a year")
	_check(not sim.demands.is_safe(Raider.new(), demand.star, sim.now), "others promised nothing")
	_check(colony.wrecked_until < sim.now, "nothing was broken")
	# The next one asks for more.
	var share := demand.amount
	var next := Demands.Demand.new()
	next.raider = demand.raider
	next.colony = colony
	colony.supplies = 600.0
	sim.demands._name_price(sim, next, int(sim.now))
	_check_near(next.amount, minf(600.0, share * (1.0 + Demands.PAID_BEFORE)), "having been paid, they ask for more")
	for i in 9:
		sim.demands._paid.append(sim.now)
	_check_near(sim.demands.price(sim.now), Demands.DEAREST, "but there is a limit")
	# A colony with nothing in store pays out of what it makes.
	next.goods = Demands.Goods.MATERIALS
	next.amount = 2.0
	colony.stock = 0.5
	sim.demands._hand_over(sim, next, int(sim.now), "")
	_check(colony.stock == 0.0 and is_equal_approx(colony.owes, 1.5), "what it lacks, it owes")
	sim.advance(5.0, false)
	_check(colony.stock == 0.0 and colony.owes < 1.5, "and works off")
	_clear_saves()


func _test_demands_refused() -> void:
	for guards: int in [0, 3]:
		var made := _raided()
		var sim: Simulation = made[0]
		var colony: Colony = made[1]
		_until(sim, func() -> bool: return not sim.demands.waiting(sim).is_empty())
		var demand := sim.demands.list[0]
		sim.demands.reply(sim, demand, Demands.Answer.REFUSE)
		for i in guards:
			_place(_add_ship(sim, "frigate"), demand.star)
		_until(sim, func() -> bool: return demand.state == Demands.State.SETTLED)
		_check(demand.state == Demands.State.SETTLED, "they come back and go")
		_check((colony.wrecked_until > sim.now) == (guards == 0), "with %d frigates there it is %s" % [guards, "safe" if guards else "robbed"])
		_check(not sim.demands.is_safe(demand.raider, demand.star, sim.now + 1.0), "it is no safer afterward")
		if guards == 0:
			_check(demand.taken[0] > 100.0, "they took supplies")
			sim.advance(1.0, false)
			var normal := colony.output
			colony.wrecked_until = -INF
			sim.advance(1.0, false)
			_check(colony.output > normal * 1.8, "and it made half as much")


func _test_raiders_bluffed() -> void:
	var made := _raided()
	var sim: Simulation = made[0]
	_until(sim, func() -> bool: return not sim.demands.waiting(sim).is_empty())
	var demand := sim.demands.list[0]
	var unseen := sim.demands.bluff_chance(sim, demand)
	_check_near(unseen, Demands.BLUFF, "with no frigate ever seen there, few believe it")
	sim.watch._sum[demand.star] = sim.watch.window * 3
	_check_near(sim.demands.bluff_chance(sim, demand), Demands.BLUFF + Demands.BLUFF_WATCHED, "more do where there are often frigates")
	sim.watch._sum[demand.star] = 0
	sim.demands._called.append(sim.now)
	_check(sim.demands.bluff_chance(sim, demand) < unseen, "fewer after a bluff was called")
	# Both ways it can end.
	var seen := {}
	for seed_value in 60:
		made = _raided()
		sim = made[0]
		var colony: Colony = made[1]
		sim.demands._look_around(sim, made[2], 1)
		demand = sim.demands.list[0]
		demand.answer = Demands.Answer.BLUFF
		sim.demands._rng = SimRng.new(seed_value)
		sim.demands._come_back(sim, demand, 1)
		var robbed := colony.wrecked_until > 0.0
		seen[robbed] = true
		_check(demand.state == Demands.State.SETTLED and sim.demands.is_safe(demand.raider, demand.star, 100.0) == not robbed, "believed, they stay away for a while")
		if robbed:
			_check_near(demand.taken[0] / (demand.taken[0] + colony.supplies), Demands.BLUFF_CALLED, "a called bluff costs more")
		if seen.size() == 2:
			break
	_check(seen.size() == 2, "a bluff can go either way")


func _test_raiders_camp() -> void:
	var made := _raided()
	var sim: Simulation = made[0]
	var colony: Colony = made[1]
	var raider: Raider = made[2]
	_until(sim, func() -> bool: return not sim.demands.waiting(sim).is_empty())
	var demand := sim.demands.list[0]
	_check(_until(sim, func() -> bool: return demand.state == Demands.State.CAMPED), "ignored, they make camp")
	_check(sim.demands.waiting(sim).is_empty(), "Sol hears of it later")
	var people := colony.population
	_until(sim, func() -> bool: return Demands.known_camp(sim, demand))
	sim.advance(100.0, false)
	_check(raider.track.state_at(sim.now).star == demand.star and demand.state == Demands.State.CAMPED, "they stay")
	_check(colony.population <= people and colony.unrest > 5.0, "nobody comes, and people are afraid")
	_check(sim.demands.waiting(sim).size() == 1, "they can still be paid to go")
	_check(_check_saved(sim, "a camp", 60) != null, "a camp is saved")
	sim.demands.reply(sim, demand, Demands.Answer.REFUSE)
	_check(demand.answer == Demands.Answer.IGNORED, "refusing changes nothing now")
	sim.demands.reply(sim, demand, Demands.Answer.PAY)
	_check(_until(sim, func() -> bool: return demand.state == Demands.State.SETTLED, 120.0) and sim.demands.is_safe(demand.raider, demand.star, sim.now), "paid, they go")
	# Driven out.
	made = _raided()
	sim = made[0]
	colony = made[1]
	_until(sim, func() -> bool: return not sim.demands.list.is_empty() and sim.demands.list[0].state == Demands.State.CAMPED)
	demand = sim.demands.list[0]
	var took := demand.taken[0]
	for i in 3:
		_place(_add_ship(sim, "frigate"), demand.star)
	var held := colony.supplies
	_check(_until(sim, func() -> bool:
		if demand.state == Demands.State.SETTLED:
			return true
		held = colony.supplies
		took = demand.taken[0]
		return false, 120.0), "enough frigates drive them out")
	_check(colony.supplies > 0.4 * took, "and win back half of what they took")
	_clear_saves()


func _test_standing_raid_orders() -> void:
	var made := _raided()
	var sim: Simulation = made[0]
	var colony: Colony = made[1]
	sim.demands.set_standing(sim, colony, Demands.Standing.PAY)
	_check(Demands._standing_at(colony, sim.now) == Demands.Standing.ASK, "the order takes time to arrive")
	_check(Demands._standing_at(colony, colony.raid_orders_from) == Demands.Standing.PAY, "and then counts")
	colony.raid_orders_from = 0.0
	var before := colony.supplies
	sim.advance(1.0, false)
	var demand := sim.demands.list[0]
	_check(demand.state == Demands.State.SETTLED and colony.supplies < before - 50.0, "told to pay, it pays on the spot")
	_until(sim, func() -> bool: return demand.settled_heard <= sim.now)
	_check(sim.demands.waiting(sim).is_empty() and sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("The colony paid, as you ordered")),
			"and the Admiral only hears of it")
	made = _raided()
	sim = made[0]
	colony = made[1]
	colony.raid_orders_new = Demands.Standing.REFUSE
	sim.advance(1.0, false)
	demand = sim.demands.list[0]
	_check(demand.answer == Demands.Answer.REFUSE and demand.state == Demands.State.MADE, "told to refuse, there is still time to send help")


func _test_small_clans_first() -> void:
	for seed_value in range(1, 9):
		for raider in Simulation.new(seed_value, "Early").raiders:
			_check(raider.hulls.size() <= Demands.SMALL_CLAN, "no big clan at the start")
	var made := _raided(1)
	var sim: Simulation = made[0]
	for i in 30:
		sim.combat.plundered(sim, made[2])
	_check(made[2].hulls.size() == Demands.SMALL_CLAN, "nor while there is only an outpost")
	made[1].stage = Colony.Stage.SETTLEMENT
	for i in 30:
		sim.combat.plundered(sim, made[2])
	_check(made[2].hulls.size() == Raider.MAX_GROWN, "a richer colony feeds a bigger one")


# Puts corvettes on guard at a colony, as if they had always been there.
func _post(sim: Simulation, star: int, count: int) -> Array[Corvettes.Corvette]:
	var result: Array[Corvettes.Corvette] = []
	for i in count:
		var corvette := Corvettes.Corvette.new()
		corvette.name = "Corvette %d" % (sim.corvettes.list.size() + 1)
		corvette.star = star
		corvette.bound = star
		sim.corvettes.list.append(corvette)
		result.append(corvette)
	return result


func _test_corvettes_ordered() -> void:
	var made := _raided(1)
	var sim: Simulation = made[0]
	var colony: Colony = made[1]
	var star := colony.star.id
	sim.raiders.clear()
	var eco := sim.economy
	eco.funds = 20.0
	var upkeep := eco.total_upkeep(sim)
	sim.corvettes.order(sim, colony)
	_check_near(eco.funds, 16.0, "two cost four")
	_check_near(eco.this_year().corvettes, 4.0, "and are in the ledger")
	_check(sim.corvettes.coming(sim, star).size() == 2 and sim.corvettes.known_at(sim, star).is_empty(), "they are on order")
	_check_near(eco.total_upkeep(sim), upkeep, "and cost no upkeep yet")
	_check_near(eco.upkeep_ahead(sim), upkeep + 1.0, "but will")
	_check(ColonyCard.guard(sim, star).begins_with("Corvettes on the way"), "the colony's card says so")
	var cargo_transport := _ship_of(sim, "cargo")
	_check(_until(sim, func() -> bool: return cargo_transport.corvette_run == star, 80.0), "once built, a cargo transport without a route takes them")
	_check(sim.corvettes.aboard(cargo_transport).size() == 2 and not cargo_transport.has_supplies, "in place of a load")
	_check(sim.fuel.carrier(sim) != cargo_transport, "and has no time for anything else")
	_check(_check_saved(sim, "corvettes on the way", 60) != null, "it is saved")
	_check(_until(sim, func() -> bool: return sim.corvettes.known_at(sim, star).size() == 2), "they reach the colony")
	_check(sim.corvettes.guarding(star, sim.now).size() == 2 and Mandate.is_guarded(sim, star), "and guard it")
	_check_near(eco.total_upkeep(sim), upkeep + 1.0, "for one a year")
	_check(_until(sim, func() -> bool: return Roster.is_at_sol(sim, cargo_transport) and cargo_transport.corvette_run < 0 and cargo_transport.has_supplies), "the cargo transport comes home")
	_check(sim.corvettes.problem(sim, star) == "", "there is room for two more")
	_post(sim, star, 2)
	_check(sim.corvettes.problem(sim, star) != "", "and then no more")
	_clear_saves()
	# At a colony with its own shipyard they need no cargo transport.
	made = _raided(1)
	sim = made[0]
	colony = made[1]
	star = colony.star.id
	sim.raiders.clear()
	var yard := Economy.Shipyard.new()
	yard.star = star
	yard.ready_day = -200
	sim.economy.shipyards[star] = yard
	sim.economy.funds = 20.0
	sim.corvettes.order(sim, colony)
	_check(sim.corvettes.guarding(star, sim.now).is_empty(), "not before they are built")
	_check(_until(sim, func() -> bool: return sim.corvettes.known_at(sim, star).size() == 2, 150.0), "its own shipyard builds them there")
	# A cargo transport lost on the way takes them with it.
	var pair := _post(sim, 0, 2)
	cargo_transport = _ship_of(sim, "cargo")
	for corvette in pair:
		corvette.carrier = cargo_transport.id
	cargo_transport.alive = false
	sim.advance(1.0, false)
	_check(not pair[0].alive and not sim.corvettes.list.has(pair[0]), "lost with their cargo transport")
	sim.economy.cede_colony(sim, colony)
	sim.advance(1.0, false)
	_check(sim.corvettes.guarding(star, sim.now).is_empty(), "or with their colony")


func _test_corvettes_by_route() -> void:
	var made := _raided(1)
	var sim: Simulation = made[0]
	var colony: Colony = made[1]
	var star := colony.star.id
	sim.raiders.clear()
	var cargo_transport := _ship_of(sim, "cargo")
	sim.send_duty(cargo_transport, sim.freight.plan(sim, 0, star), "a route")
	_until(sim, func() -> bool: return cargo_transport.duty != null and not _is_home(sim, cargo_transport), 200.0)
	for corvette in _post(sim, 0, 2):
		corvette.bound = star
	_check(_until(sim, func() -> bool: return sim.corvettes.aboard(cargo_transport).size() == 2), "a cargo transport on a route takes them on its next trip")
	_check(cargo_transport.corvette_run < 0 and not cargo_transport.has_supplies, "in place of supplies")
	_check(_until(sim, func() -> bool: return sim.corvettes.guarding(star, sim.now).size() == 2), "and drops them there")
	_check(cargo_transport.duty != null, "it keeps its route")
	_check(_until(sim, func() -> bool: return cargo_transport.has_supplies), "with supplies the next time")


func _is_home(sim: Simulation, ship: Ship) -> bool:
	var state := ship.track.state_at(sim.now)
	return not state.is_jumping() and state.star == 0


func _test_corvettes_guard() -> void:
	var made := _raided(2)
	var sim: Simulation = made[0]
	var star: int = made[1].star.id
	var raider: Raider = made[2]
	_post(sim, star, 2)
	_check(not Combat.is_deterred(sim, raider, star, 1), "two are too few for two raiders")
	raider.hulls.pop_back()
	_check(Combat.is_deterred(sim, raider, star, 1), "but enough for one")
	raider.hulls.append(Battle.RAIDER_HULL)
	_post(sim, star, 2)
	_check(Combat.is_deterred(sim, raider, star, 1), "four are enough for two")
	sim.advance(2.0, false)
	_check(sim.demands.list.is_empty(), "who then ask for nothing")
	_check(Mandate.is_guarded(sim, star), "a guard by the council's reckoning")
	sim.corvettes.list.resize(1)
	_check(not Mandate.is_guarded(sim, star), "one alone is not")
	_check(Mandate.frigates(sim) == 1 and Combat.defenders(sim, star, sim.now).is_empty(), "they are no frigates")
	# Raiders come to know of them over months.
	_check(sim.watch.deters(star, 1) < 0.05, "unknown at first")
	_post(sim, star, 1)
	sim.raiders.clear()
	sim.advance(sim.watch.window * 4.0, false)
	_check(sim.watch.deters(star, 1) > 0.9 and sim.watch.frigates(star) == 0.0, "then raiders stay away, and rivals don't care")


func _test_corvettes_fight() -> void:
	var seen := {}
	for seed_value in 40:
		var made := _raided(2)
		var sim: Simulation = made[0]
		var star: int = made[1].star.id
		var raider: Raider = made[2]
		var pair := _post(sim, star, 2)
		sim.combat._rng = SimRng.new(seed_value)
		var none: Array[Ship] = []
		var battle := sim.combat._fight(sim, raider, none, 1, false)
		_check(battle.corvettes().size() == 2 and battle.ours().is_empty(), "corvettes can fight on their own")
		_check(battle.text.contains("Corvette 1 and Corvette 2 met"), "the report names them: " + battle.text)
		for i in 2:
			var unit := battle.corvettes()[i]
			_check(pair[i].alive != unit.destroyed and pair[i].hull == unit.hull, "what happened to them stays")
			seen[unit.destroyed] = true
		seen["won" if battle.is_won() else "beaten"] = true
		var confidence := sim.government.confidence
		_until(sim, func() -> bool: return battle.heard > 0.0, 200.0)
		_check(sim.combat.battles.has(battle) and sim.government.confidence >= confidence - 0.01, "headquarters hears of it, and nobody blames the Admiral")
		if seen.size() == 4:
			break
	_check(seen.size() == 4, "they win some and lose some")
	# Beside a frigate, and mended afterwards.
	var made := _raided(2)
	var sim: Simulation = made[0]
	var star: int = made[1].star.id
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, star)
	var pair := _post(sim, star, 2)
	var battle := sim.combat._fight(sim, made[2], [frigate] as Array[Ship], 1, false)
	_check(battle.our_side().size() == 3 and battle.ours().size() == 1, "they fight beside frigates")
	sim.raiders.clear()
	pair[0].alive = true
	pair[0].hull = 2.0
	pair[0].salvos = 0
	_check(not pair[0].can_fight(sim.now), "one badly hurt keeps out of it")
	sim.advance(200.0, false)
	_check(pair[0].hull == Corvettes.FULL_HULL and pair[0].salvos == Corvettes.FULL_SALVOS and pair[0].can_fight(sim.now), "until it is mended")


func _test_corvettes_come_home() -> void:
	var made := _raided(1)
	var sim: Simulation = made[0]
	var colony: Colony = made[1]
	var star := colony.star.id
	sim.raiders.clear()
	var pair := _post(sim, star, 2)
	sim.corvettes.recall(sim, star)
	_check(not sim.corvettes.can_recall(sim, star), "told once")
	_check(_until(sim, func() -> bool: return sim.corvettes.idle(sim).size() == 2), "a cargo transport fetches them")
	_check(sim.corvettes.guarding(star, sim.now).is_empty() and pair[0].star == 0, "they wait at Sol")
	sim.economy.funds = 0.0
	_check(sim.corvettes.price(sim) == 0.0 and sim.corvettes.problem(sim, star) == "", "and cost nothing to send out again")
	sim.corvettes.order(sim, colony)
	_check(sim.corvettes.list.size() == 2 and pair[0].bound == star, "the same two")
	_check(_until(sim, func() -> bool: return sim.corvettes.guarding(star, sim.now).size() == 2), "go back")


func _test_corvette_buttons() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main._council.close()
	var sim: Simulation = main.sim
	var star := _first_site(sim)
	star.outpost = true
	star.outpost_known = true
	var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
	colony.news_delay = 0.0
	main.select_star(star.id)
	main.refresh()
	var panel: SystemPanel = main._system
	_check(panel._corvettes.visible and not panel._corvettes.disabled and not panel._corvettes_home.visible, "a colony can have corvettes: " + panel._corvettes.text)
	panel._corvettes.pressed.emit()
	_check(sim.corvettes.coming(sim, star.id).size() == 2, "the button orders them")
	_post(sim, star.id, 2)
	main.refresh()
	_check(panel._corvettes.disabled and panel._corvettes_home.visible, "no more than four")
	panel._corvettes_home.pressed.emit()
	_check(not panel._corvettes_home.visible, "and they can be called home")
	main.select_star(0)
	main.refresh()
	_check(not panel._corvettes.visible, "Sol needs none")
	main.free()


# A raided outpost whose trouble headquarters has heard of.
func _in_crisis() -> Array:
	var made := _raided()
	var sim: Simulation = made[0]
	_until(sim, func() -> bool: return not sim.demands.waiting(sim).is_empty())
	return made


func _test_reserve_called() -> void:
	var calm := Simulation.new(42, "Middle")
	_check(calm.reserve.offer(calm) == null, "no crisis, no reserve")
	calm.reserve.call_up(calm, Reserve.Price.BUDGET)
	_check(not calm.reserve.is_out, "and none can be called")
	for price: Reserve.Price in [Reserve.Price.CONFIDENCE, Reserve.Price.BUDGET]:
		var made := _in_crisis()
		var sim: Simulation = made[0]
		var star: int = made[1].star.id
		var crisis := sim.reserve.offer(sim)
		_check(crisis != null and crisis.star == star and not crisis.is_grave and crisis.by_raiders, "raiders' demands are a crisis")
		var gov := sim.government
		gov.mandates.clear()
		for kind: Mandate.Kind in [Mandate.Kind.DELIVER, Mandate.Kind.GUARD, Mandate.Kind.SAFE_SHIPPING]:
			var mandate := Mandate.new(kind, star if kind == Mandate.Kind.GUARD else -1)
			mandate.deadline_year = 2
			gov.mandates.append(mandate)
		var confidence := gov.confidence
		var owed := sim.economy.owed
		var fleet := sim.ships.size()
		var upkeep := sim.economy.total_upkeep(sim)
		var dove: Councillor = gov.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.DOVES)[0]
		var liked := dove.relationship
		sim.reserve.call_up(sim, price)
		_check_near(confidence - gov.confidence, 5.0 if price == Reserve.Price.CONFIDENCE else 0.0, "Confidence paid")
		_check_near(sim.economy.owed - owed, 0.0 if price == Reserve.Price.CONFIDENCE else 4.0, "budget paid")
		_check(dove.relationship < liked, "the Doves don't like it")
		_check(gov.mandates.map(func(m: Mandate) -> int: return m.deadline_year) == [3, 2, 2], "what has nothing to do with it can wait a year")
		_check(sim.reserve.offer(sim) == null and sim.ships.size() == fleet, "they aren't here yet")
		sim.advance(Reserve.READY_DAYS + 1.0, false)
		_check(sim.ships.size() == fleet + 2 and sim.ships[-1].role == "frigate" and Roster.is_at_sol(sim, sim.ships[-1]), "then two frigates wait at Sol")
		_check_near(sim.economy.total_upkeep(sim), upkeep, "and cost the fleet nothing to keep")
		_check(Mandate.frigates(sim) == Mandate.own_frigates(sim) + 2, "they don't count as a bigger fleet")
	# With a colony already being starved, the Doves don't mind.
	var made := _raided()
	var sim: Simulation = made[0]
	_until(sim, func() -> bool: return not sim.demands.list.is_empty() and Demands.known_camp(sim, sim.demands.list[0]))
	_check(sim.reserve.offer(sim).is_grave, "a camp is worse")
	sim.government.confidence = 4.0
	sim.reserve.call_up(sim, Reserve.Price.CONFIDENCE)
	_check(not sim.reserve.is_out, "Confidence the Admiral doesn't have can't be spent")
	# Frigates enough on guard: no crisis.
	for i in 3:
		_place(_add_ship(sim, "frigate"), made[1].star.id)
	_check(sim.reserve.offer(sim) == null, "nor is it one where the guard is a match for them")


func _test_reserve_ships() -> void:
	var made := _in_crisis()
	var sim: Simulation = made[0]
	sim.reserve.call_up(sim, Reserve.Price.BUDGET)
	sim.advance(Reserve.READY_DAYS + 1.0, false)
	var ship := sim.ships[-1]
	_check_near(ship.hull, 8.0, "an old hull")
	_check(not ship.known_needs_repair() and ship.repair_needed() == 0.0, "that no yard can make new")
	ship.hull = 5.0
	ship.learn()
	sim.economy.om_funds = 50.0
	_check(_until(sim, func() -> bool: return ship.repair_needed() <= 0.0, 200.0), "a yard mends it")
	_check_near(ship.hull, 8.0, "as far as it goes")
	sim.economy.lay_up(sim, ship)
	_check(not ship.laid_up, "it isn't the Admiral's to lay up")


func _test_reserve_goes_back() -> void:
	var made := _in_crisis()
	var sim: Simulation = made[0]
	sim.reserve.call_up(sim, Reserve.Price.BUDGET)
	sim.advance(Reserve.READY_DAYS + 1.0, false)
	var pair: Array[Ship] = [sim.ships[-2], sim.ships[-1]]
	var away: int = sim.lanes[0][0]
	sim.order_ship(pair[0], away)
	_until(sim, func() -> bool: return sim.now >= sim.reserve.until - 80.0)
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("back in storage from Day")), "the Admiral is reminded")
	_until(sim, func() -> bool: return sim.now >= sim.reserve.until + 1.0)
	_check(pair[1].laid_up and not pair[0].laid_up and sim.reserve.is_out, "the one at Sol goes into storage at once")
	_check(pair[0].ordered_star == 0, "the other is called home")
	sim.order_ship(pair[0], away)
	sim.advance(1.0, false)
	_check(pair[0].ordered_star == 0, "whatever the Admiral says")
	_check(_check_saved(sim, "the reserve", 60) != null, "it is saved")
	_check(_until(sim, func() -> bool: return pair[0].laid_up, 900.0) and not sim.reserve.is_out, "and goes back too")
	_check(not sim.economy.can_reactivate(pair[0]), "only a crisis brings them out again")
	# Called again after three years, and one was lost.
	var count := sim.ships.size()
	pair[0].alive = false
	pair[0].gone = true
	pair[1].hull = 3.0
	_check(not sim.reserve.is_ready_to_call(sim), "not twice in three years")
	sim.reserve.called = sim.now - Reserve.GAP
	_check(sim.reserve.is_ready_to_call(sim) and sim.reserve.left(sim) == 1, "then one is left")
	sim.reserve.is_out = true
	sim.reserve.until = sim.now + 400.0
	sim.reserve._commission(sim, int(sim.now))
	_check(sim.ships.size() == count and not pair[1].laid_up and pair[1].hull == 8.0 and pair[0].laid_up, "and only that one comes")
	pair[1].alive = false
	pair[1].gone = true
	sim.reserve.is_out = false
	_check(not sim.reserve.is_ready_to_call(sim), "lost ships aren't replaced")
	_clear_saves()


func _test_reserve_card() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main._council.close()
	var sim: Simulation = main.sim
	var star := _first_site(sim)
	star.outpost = true
	star.outpost_known = true
	var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
	colony.news_delay = 0.0
	var raider := sim.raiders[0]
	raider.known_star = star.id
	raider.known_count = 2
	main.refresh()
	var card: Control = main._inbox.decisions.cards[0]
	main.refresh()
	_check(main._inbox.decisions.cards[0] == card, "the card isn't made again each time")
	var buttons: Array = card.find_children("*", "Button", true, false)
	_check(buttons.map(func(b: Button) -> String: return b.text) == ["For 5 Confidence", "For 4 of next year's budget"], "two ways to pay")
	(buttons[1] as Button).pressed.emit()
	_check(sim.reserve.is_out and sim.economy.owed == 4.0 and main._inbox.decisions.cards.size() == 0, "one calls them up")
	sim.reserve._commission(sim, 0)
	main.show_list(main.List.FLEET)
	main.select_ship(sim.ships[-1].id)
	main.refresh()
	var shown: ShipCard = main._ships.card_of(sim.ships[-1])
	_check(shown._note.text.contains("On loan from the reserve") and not shown._service.visible, "their cards say so")
	main.free()


func _test_demand_cards() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main._council.close()
	var sim: Simulation = main.sim
	var star := _first_site(sim)
	star.outpost = true
	star.outpost_known = true
	var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
	colony.news_delay = 0.0
	var raider := sim.raiders[0]
	raider.track.legs.assign([Leg.stay(star.id, 1.0, 0.0, Leg.FOREVER)])
	sim.demands._look_around(sim, raider, 1)
	var demand := sim.demands.list[0]
	demand.heard = 0.0
	main.refresh()
	var buttons: Array = main._inbox.decisions.cards[0].find_children("*", "Button", true, false)
	_check(buttons.map(func(b: Button) -> String: return b.text) == ["Pay", "Refuse", "Bluff (20%)"], "a card offers the answers")
	(buttons[1] as Button).pressed.emit()
	_check(demand.answer == Demands.Answer.REFUSE and sim.demands.waiting(sim).is_empty(), "and gives one")
	main.go_to(colony)
	main.refresh()
	var card: ColonyCard = main._colonies.card_of(colony)
	_check(card._raid_orders.visible and ColonyCard.trouble(sim, colony).begins_with("Raiders come back"), "the colony's card tells of it")
	card._raid_orders.item_selected.emit(Demands.Standing.PAY)
	_check(colony.raid_orders_new == Demands.Standing.PAY, "and sets its orders")
	main.free()


func _test_passed_over() -> void:
	var sim := _medal_sim()
	var awards := sim.awards
	var one := sim.roster.officers[0]
	var other := sim.roster.officers[1]
	var combat := Awards.Medal.COMBAT
	var refuse := func(officer: Officer, medal: Awards.Medal) -> void: awards.decline(sim, _recommend_for(sim, officer, medal))
	var grant := func(officer: Officer, medal: Awards.Medal) -> void: awards.give(sim, _recommend_for(sim, officer, medal), medal)
	refuse.call(one, combat)
	refuse.call(other, combat)
	_check(one.relationship == 50.0 and other.relationship == 50.0, "turning everyone down offends nobody")
	awards.start_afresh()
	refuse.call(one, combat)
	grant.call(other, Awards.Medal.VALOR)
	_check(one.relationship == 50.0, "nor does decorating someone who did more")
	awards.start_afresh()
	refuse.call(one, combat)
	var waiting := _recommend_for(sim, other, combat)
	_check(awards.would_resent(sim, waiting) == ([one] as Array[Officer]) and awards._outcomes.size() == 1, "the staff warn of it")
	awards.give(sim, waiting, combat)
	_check_near(one.relationship, 47.0, "but one who did as well feels passed over")
	grant.call(other, combat)
	_check_near(one.relationship, 47.0, "once")
	# The other way round, and harder on some.
	awards.start_afresh()
	one.traits.assign([Officer.Trait.GLORY_SEEKER])
	one.relationship = 50.0
	grant.call(other, combat)
	waiting = _recommend_for(sim, one, combat)
	_check(awards.favored_over(sim, waiting) == other, "the staff warn of that too")
	awards.decline(sim, waiting)
	_check_near(one.relationship, 44.0, "a Glory-seeker minds twice as much")
	# Not one who got something, nor after a year.
	awards.start_afresh()
	one.relationship = 50.0
	grant.call(one, Awards.Medal.COMMENDATION)
	var before := one.relationship
	grant.call(other, combat)
	refuse.call(one, combat)
	_check(one.relationship == before, "nobody minds who got something that year")
	awards.start_afresh()
	refuse.call(one, combat)
	sim.now += 400.0
	waiting = _recommend_for(sim, other, combat)
	waiting.day = sim.now
	awards.give(sim, waiting, combat)
	_check(one.relationship == before, "nor a year later")
	# Leaving it undecided is turning it down.
	awards.start_afresh()
	waiting = _recommend_for(sim, one, combat)
	waiting.day = sim.now
	var also := _recommend_for(sim, other, combat)
	also.day = sim.now
	awards.give(sim, also, combat)
	awards._put_forward(sim, roundi(sim.now) + 365)
	_check(one.relationship < before, "letting it lapse is no better")
	_check(_check_saved(sim, "passed over", 10) != null, "it is saved")
	_clear_saves()


func _test_unit_citations() -> void:
	var sim := _medal_sim()
	var awards := sim.awards
	var frigate := _ship_of(sim, "frigate")
	var survey := _ship_of(sim, "survey")
	var captain := sim.roster.captain_of(frigate)
	var year := func(ship: Ship, wins: int, odds: float, surveys: int) -> Awards.ShipRecommendation:
		var entries := []
		for i in wins:
			entries.append(_note_win(sim, ship, odds))
		for i in surveys:
			entries.append(sim.records.note(ServiceRecords.Kind.SURVEY, ship, 1, 0.0, 0.0))
		return Awards._judge_ship(sim, entries)
	_check(year.call(frigate, 2, 1.0, 0) == null and year.call(survey, 0, 0.0, 6) == null, "a good year isn't enough")
	_check(year.call(frigate, 3, 0.5, 0) != null, "three wins are")
	_check(year.call(frigate, 1, 1.25, 0) != null, "or one against a much stronger force")
	_check(year.call(survey, 0, 0.0, 7) != null, "or seven surveys")
	# Through the year's end.
	sim.records.entries.clear()
	sim.records._unheard.clear()
	for i in 3:
		_note_win(sim, frigate, 0.5)
	while sim.now < 366.0:
		sim.advance(1.0, false)
		if sim.readiness.draft():
			sim.readiness.approve(sim)
	_check(awards.ships.size() == 1 and awards.ships[0].ship == frigate.id and awards.ships[0].officer == captain.id,
			"the staff recommend it at the year's end")
	_check(awards._this_year.is_empty(), "and start afresh")
	_check(_check_saved(sim, "citations", 10) != null, "it is saved")
	# Given.
	var level := Awards.ship_reputation(sim, frigate)
	captain.traits.assign([Officer.Trait.HUMANITARIAN])
	captain.relationship = 50.0
	awards.cite(sim, awards.ships[0])
	_check(frigate.citations.size() == 1 and awards.ships.is_empty(), "it goes on the ship's record")
	_check_near(captain.relationship, 56.0, "a Humanitarian is glad for the crew")
	_check(Awards.citation_feeling(captain, 0) == 3.0, "the player isn't told of a trait not yet seen")
	captain.traits.assign([Officer.Trait.AMBITIOUS])
	_check(Awards.citation_feeling(captain, 1) == 0.0, "an Ambitious officer gets nothing out of it")
	_check(Awards.ship_reputation(sim, frigate) > level, "the ship is better known")
	_check_near(awards.citation_worth(sim.now), 0.85, "the next is worth less")
	# Officers are proud to be given such a ship, once.
	for i in 5:
		var more := Awards.Citation.new()
		more.standing = 3.0
		frigate.citations.append(more)
	_check(Awards.ship_reputation(sim, frigate) == 4, "it can become a legend")
	_check(Awards.pride_in(sim, captain, frigate) == 0.0, "its captain has had that already")
	var next := sim.roster._new_officer(Officer.Skill.TACTICS)
	sim.roster._enlist(next, sim.now)
	next.idle_since = sim.now
	next.relationship = 50.0
	sim.roster._put_ashore(captain, frigate, sim.now)
	if Roster.is_open(sim, frigate):
		sim.roster.assign(sim, next, frigate)
		_check_near(next.relationship, 56.0, "a new one is proud to serve")
		_check(Awards.pride_in(sim, next, frigate) == 0.0, "the first time")
	else:
		_check(false, "the frigate is at Sol")
	_clear_saves()


func _test_medals_and_politics() -> void:
	var sim := _medal_sim()
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	var rivals := sim.rivals
	var rival := rivals.list[0]
	var combat := Awards.Medal.COMBAT
	var fired := func(choice: Rivals.Choice) -> Rivals.Incident:
		var battle := Battle.new()
		battle.star = sim.stars[1]
		battle.add_frigate(frigate, captain)
		battle.rival = rival
		var incident := Rivals.Incident.new()
		incident.rival = rival
		incident.ship = frigate
		incident.captain = captain
		incident.battle = battle
		incident.heard = sim.now
		incident.deadline = sim.now + 30.0
		incident.choice = choice
		rivals.incidents.append(incident)
		return incident
	var decorate := func() -> int:
		var before := sim.government.conduct.acts.size()
		sim.awards.give(sim, _recommend_for(sim, captain, combat), combat)
		return sim.government.conduct.acts.size() - before
	_check(decorate.call() == 0, "a medal is no business of the council's")
	var open: Rivals.Incident = fired.call(Rivals.Choice.NONE)
	_check(decorate.call() == 1 and open.choice == Rivals.Choice.STAND_BY, "for one who fired first, it stands by them")
	_check(decorate.call() == 0, "once")
	fired.call(Rivals.Choice.STAND_BY)
	_check(decorate.call() == 0, "it adds nothing if the Admiral did so already")
	var hidden: Rivals.Incident = fired.call(Rivals.Choice.COVER_UP)
	_check(decorate.call() == 0, "nor if the council doesn't know")
	hidden.exposed = true
	_check(decorate.call() == 1, "but it does once that is out")
	var old: Rivals.Incident = fired.call(Rivals.Choice.REPRIMAND)
	old.heard = sim.now - 400.0
	_check(decorate.call() == 0, "a year later it is forgotten")
	old.heard = sim.now
	_check(decorate.call() == 1 and old.decorated and old.choice == Rivals.Choice.REPRIMAND, "it undoes a reprimand")
	# Headlines for the greatest.
	var waiting := sim.news._waiting.size()
	sim.awards.give(sim, _recommend_for(sim, captain, combat), combat)
	_check(sim.news._waiting.size() == waiting, "most medals make no news")
	var support := sim.opinion.support
	sim.awards.give(sim, _recommend_for(sim, captain, Awards.Medal.VALOR), Awards.Medal.VALOR)
	_check(sim.news._waiting.size() == waiting + 1 and sim.news._waiting.back().kind == "decorated" and sim.opinion.support > support,
			"valor does, and the public likes it")
	for lines: Array in News.HEADLINES["decorated"]:
		for line: String in lines:
			_check(not line.format(sim.news._waiting.back().words).contains("{"), "the headline is complete")


func _test_fuel_mandates() -> void:
	var sim := _fuel_sim()
	var gov := sim.government
	gov.mandates.clear()
	for star in sim.stars:
		for body in star.bodies:
			body.iridium = false
	_check(_wants(sim, Mandate.Kind.FUEL_MINE) == null, "no mine is asked for while no rich belt is known")
	_check(_wants(sim, Mandate.Kind.FUEL_RESERVE) == null and _wants(sim, Mandate.Kind.FUEL_DEPOT) == null, "nor a reserve or a depot with nothing to go by")
	var near := _far(sim, 1)
	sim.stars[near].main_body.iridium = true
	_check(_wants(sim, Mandate.Kind.FUEL_MINE) == null, "nor when only the player could know")
	sim.stars[near].survey_known = true
	var mine := _wants(sim, Mandate.Kind.FUEL_MINE)
	_check(mine != null and mine.sponsor() == Councillor.Faction.INDUSTRIALISTS and mine.weight() == 2.0, "a known one draws the Industrialists")
	mine.start(sim)
	mine.check(sim, false)
	_check(mine.state == Mandate.State.OPEN, "it isn't met yet")
	_settle_far(sim, near)
	mine.check(sim, false)
	_check(Fuel.known_mines(sim) == 1 and mine.state == Mandate.State.MET, "a colony on the belt meets it")
	# A depot, for a colony far from any fuel.
	var far := _far(sim, 4)
	for star in sim.stars:
		star.bodies.assign(star.bodies.filter(func(b: SystemBody) -> bool: return b.kind not in [SystemBody.Kind.GAS_GIANT, SystemBody.Kind.ICE_GIANT]))
	_settle_far(sim, far)
	var depot := _wants(sim, Mandate.Kind.FUEL_DEPOT)
	_check(depot != null and depot.star == far and depot.sponsor() == Councillor.Faction.INDUSTRIALISTS, "the colony furthest from fuel should have a depot")
	gov.mandates.append(depot)
	depot.start(sim)
	_check(gov._money_promised(sim) >= Depots.COST and depot.progress_text(sim) == "Not begun", "its cost is set aside")
	var beside: int = sim.lanes[far][0]
	var built := _add_depot(sim, beside, 0.0)
	built.ready_day = roundi(sim.now) + 50
	depot.check(sim, false)
	_check(depot.state == Mandate.State.OPEN and depot.progress_text(sim).begins_with("Being built"), "one being built next door is on the way")
	built.ready_day = -1000
	depot.check(sim, false)
	_check(depot.state == Mandate.State.MET, "and meets it once open")
	gov.mandates.clear()
	# A reserve counts only at the review.
	sim.fuel.began = sim.now - 800.0
	sim.fuel.iridium = 10.0
	var reserve := _wants(sim, Mandate.Kind.FUEL_RESERVE)
	_check(reserve != null and reserve.goal == Fuel.SOL_IRIDIUM["Middle"], "a year's worth is at least what Sol makes")
	reserve.start(sim)
	sim.fuel.iridium = reserve.goal + 5.0
	reserve.check(sim, false)
	_check(reserve.state == Mandate.State.OPEN and reserve.progress(sim) == 1.0, "having it early settles nothing")
	sim.fuel.iridium = reserve.goal - 1.0
	reserve.check(sim, true)
	_check(reserve.state == Mandate.State.FAILED, "short at the review, it fails")
	reserve = Mandate.new(Mandate.Kind.FUEL_RESERVE, -1, 45.0)
	sim.fuel.iridium = 45.0
	reserve.check(sim, true)
	_check(reserve.state == Mandate.State.MET, "with enough it is met")


func _test_hawks_want_depots_and_belts() -> void:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	sim.lost_colonies.list.clear()
	for star in sim.stars:
		star.bodies.assign(star.bodies.filter(func(b: SystemBody) -> bool: return b.kind not in [SystemBody.Kind.GAS_GIANT, SystemBody.Kind.ICE_GIANT]))
	var at := -1
	for star in sim.stars:
		if star.rival < 0 and star.rival_claim < 0 and star.main_body and rival.reach[star.id] <= 3 and sim.hops[star.id] >= 2 and sim.hops[star.id] < 99:
			at = star.id
	_settle_far(sim, at)
	var depot := _wants(sim, Mandate.Kind.FUEL_DEPOT)
	_check(depot != null and depot.star == at and depot.sponsor() == Councillor.Faction.HAWKS, "near a rival the Hawks want the depot")
	# A shortage and a rival with a belt.
	var hawk: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.HAWKS)[0]
	var motion := War.Motion.new()
	motion.rival = rival
	for star in sim.stars:
		for body in star.bodies:
			body.iridium = false
	var before := sim.war.lean(sim, motion, hawk, sim.now)
	sim.fuel.iridium = 1.0
	sim.fuel.began = -400.0
	sim.fuel._iridium_used.append(Vector2(sim.now, 200.0))
	_check(sim.fuel.is_short(sim), "iridium is short")
	_check_near(sim.war.lean(sim, motion, hawk, sim.now), before, "but the rival has none")
	var home := sim.stars[rival.home]
	home.survey_known = true
	home.main_body.iridium = true
	_check_near(sim.war.lean(sim, motion, hawk, sim.now), before + War.IRIDIUM_LEAN, "with a rich belt, war looks better to the Hawks")


func _test_treaty_shares_fuel() -> void:
	var made := _treaty_sim(Rival.Intention.DEFENSIVE)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var treaty: Diplomacy.Treaty = made[2]
	treaty.cheats.clear()
	treaty.port = rival.home
	treaty.demilitarized.erase(rival.home)
	treaty.iridium = 8.0
	treaty.materials = 2.0
	treaty.bound_from = 10.0
	_check(treaty.terms(sim).any(func(t: String) -> bool: return t.contains("8.0 iridium a year for 2.0 materials")), "the terms say what is traded")
	_check(sim.diplomacy.port_at(rival.home, 5.0) == null and sim.diplomacy.port_at(rival.home, 20.0) == treaty, "the port opens when the treaty binds")
	var iridium := sim.fuel.iridium
	var ratio := sim.economy.materials_ratio(0.0)
	treaty.next_trade = -1.0
	for day in range(10, 10 + 365 + 1):
		sim.diplomacy._trade(sim, treaty, day)
	_check_near(sim.fuel.iridium - iridium, 8.0, "a year brings the year's iridium")
	_check(sim.economy.materials_ratio(0.0) < ratio and sim.economy.total_delivered == 0.0, "for materials home would have had")
	treaty.iridium = -8.0
	sim.fuel.iridium = 1.0
	treaty.next_trade = 400.0
	sim.diplomacy._trade(sim, treaty, 400)
	_check(sim.fuel.iridium == 1.0, "we can't send what we don't have")
	sim.fuel.iridium = 9.0
	treaty.next_trade = 500.0
	sim.diplomacy._trade(sim, treaty, 500)
	_check_near(sim.fuel.iridium, 7.0, "a quarter's share goes to the rival")
	# A frigate calls at the port.
	sim.now = 600.0
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, rival.home)
	_set_fuel(sim, frigate, 3.0)
	var incursions := sim.rivals.incursions
	sim.rivals._watch_frigates(sim, 600)
	_check(sim.rivals.incursions == incursions and sim.diplomacy._breach(sim, treaty, 600) == "", "it may be there")
	_check(Fuel.is_known_port(sim, rival.home) and Fuel.is_source(sim, rival.home), "and refuel")
	sim.fuel._fill(sim, frigate, rival.home, 600.0)
	_check(Fuel.left(frigate, 600.0) == 12.0, "to a full tank")
	_check(SystemPanel.fuel_text(sim, sim.stars[rival.home]).contains("by treaty"), "the panel says so")
	_check(not sim.diplomacy.order_warnings(sim, frigate, rival.home).any(func(t: String) -> bool: return t.contains("rules of engagement")), "sending one there breaks no rule")
	# The rival shuts it.
	var cheat := sim.diplomacy.start_cheat(sim, treaty, 600.0, Diplomacy.Breach.CUT_OFF)
	_check(cheat.kind == Diplomacy.Breach.CUT_OFF and sim.diplomacy.port_at(rival.home, 601.0) == null, "a rival that breaks its word shuts the port")
	_check(treaty.sightings.back().real and treaty.sightings.back().sure == Intel.Sure.HIGH, "which nobody can miss")
	_check(not Fuel.is_source(sim, rival.home), "no more fuel there")
	sim.rivals._watch_frigates(sim, 601)
	_check(sim.rivals.incursions == incursions, "a frigate caught there isn't taken for a raid")
	treaty.next_trade = 610.0
	iridium = sim.fuel.iridium
	sim.diplomacy._trade(sim, treaty, 610)
	_check(sim.fuel.iridium == iridium, "and the trade has stopped")
	treaty.iridium = 0.0
	treaty.port = -1
	_check(sim.diplomacy.start_cheat(sim, treaty, 900.0, Diplomacy.Breach.CUT_OFF).kind != Diplomacy.Breach.CUT_OFF, "with nothing shared there is nothing to cut off")


func _test_treaties_draft_fuel() -> void:
	var trades := 0
	var ports := 0
	for i in 60:
		var pair := _lone_rival(Rival.Intention.DEFENSIVE) if i == 0 else []
		if i == 0:
			_draft_sim = pair
		var sim: Simulation = _draft_sim[0]
		var rival: Rival = _draft_sim[1]
		sim.stars[rival.home].main_body.iridium = i % 2 == 0
		for star in rival.systems:
			if star != rival.home:
				for body in sim.stars[star].bodies:
					body.iridium = false
		sim.diplomacy.envoys.clear()
		var treaty := sim.diplomacy._draft_treaty(sim, sim.diplomacy.appoint(sim, rival, Diplomacy.border_system(sim, rival)), 0)
		_check(treaty.iridium >= 0.0 and (treaty.iridium == 0.0 or i % 2 == 0), "it sells only what it has")
		_check(treaty.port < 0 or rival.systems.has(treaty.port) and not treaty.demilitarized.has(treaty.port), "a port is its own, and warships may be there")
		trades += int(treaty.iridium > 0.0)
		ports += int(treaty.port >= 0)
	_check(trades > 5 and trades < 28 and ports > 10 and ports < 50, "some treaties share fuel: %d trades, %d ports" % [trades, ports])
	_draft_sim = []


var _draft_sim: Array = []


func _test_fuel_readiness() -> void:
	var sim := _fuel_sim()
	var ship := _ship_of(sim, "frigate")
	for pair: Array in [[12.0, 1], [6.0, 1], [5.0, 2], [4.0, 2], [3.0, 3], [2.0, 3], [1.0, 4]]:
		_check(Readiness.fuel_rating(ship, pair[0]) == pair[1], "%s crossings rate %d" % pair)
	var far := _far(sim, 4)
	for star in sim.stars:
		star.bodies.assign(star.bodies.filter(func(b: SystemBody) -> bool: return b.kind not in [SystemBody.Kind.GAS_GIANT, SystemBody.Kind.ICE_GIANT]))
	sim.stars[far].survey_known = true
	_place(ship, far)
	_set_fuel(sim, ship, 1.0)
	_check(Readiness.rate(sim, ship, true).areas[Readiness.Area.SUPPLY] == 4, "a dry frigate is C4 in supply, torpedoes or not")
	_check(Readiness._short_of(sim, [ship] as Array[Ship]) == "Fuel is running low", "and its officer says why")
	_set_fuel(sim, ship, 12.0)
	ship.known_salvos = 2
	_check(Readiness.rate(sim, ship, true).areas[Readiness.Area.SUPPLY] == 3, "the worse of the two counts")
	_check(Readiness._short_of(sim, [ship] as Array[Ship]) == "Torpedoes are running low", "whichever it is")
	ship.known_salvos = 8
	_set_fuel(sim, ship, 1.0)
	sim.fuel.began = -400.0
	sim.fuel.iridium = 1.0
	sim.fuel.deuterium = 1.0
	sim.fuel._iridium_used.append(Vector2(sim.now, 300.0))
	sim.fuel._deuterium_used.append(Vector2(sim.now, 300.0))
	for star in sim.stars:
		for body in star.bodies:
			body.iridium = false
	sim.stars[_far(sim, 1)].main_body.iridium = true
	sim.stars[_far(sim, 1)].survey_known = true
	var report := Readiness.Report.new()
	report.day = roundi(sim.now)
	report.approved = true
	sim.readiness._find_problems(sim, report)
	var found := {}
	for issue in report.issues:
		sim.readiness._plan_fix(sim, issue, report.day)
		found[issue.kind] = issue
	for kind: Readiness.Problem in [Readiness.Problem.DRY, Readiness.Problem.NO_DEPOT, Readiness.Problem.DEUTERIUM, Readiness.Problem.IRIDIUM]:
		_check(found.has(kind) and found[kind].fix != "" and found[kind].estimate > 0, "%s is listed with a fix" % Readiness.Problem.keys()[kind])
	_check(found[Readiness.Problem.NO_DEPOT].star == far and found[Readiness.Problem.NO_DEPOT].cost == Depots.COST, "a depot would do for the far post")
	_check(found[Readiness.Problem.IRIDIUM].fix.begins_with("Open a mine at"), "and a mine for the iridium")
	sim.readiness.reports.append(report)
	var backing := sim.readiness.problems_backing(sim.now - 10.0, sim.now)
	_check(backing[Economy.Priority.OM] >= 2 and backing[Economy.Priority.PROCUREMENT] >= 2, "they back O&M and Procurement")
	for kind: Readiness.Problem in found:
		if kind in [Readiness.Problem.DRY, Readiness.Problem.NO_DEPOT, Readiness.Problem.DEUTERIUM, Readiness.Problem.IRIDIUM]:
			sim.readiness._commit(sim, found[kind], sim.now)
	var open := func() -> Array: return sim.readiness.commitments.filter(func(c: Readiness.Commitment) -> bool: return sim.readiness._delivered(sim, c))
	_check(open.call().is_empty(), "nothing is delivered yet")
	_add_depot(sim, far, 40.0)
	_set_fuel(sim, ship, 12.0)
	sim.fuel._iridium_used.clear()
	sim.fuel._deuterium_used.clear()
	_check(open.call().size() == 4, "each is once headquarters hears it is done")


func _test_tanker_fuel() -> void:
	var sim := _fuel_sim()
	var ships := _convoy(sim, 2, 0)
	var tanker := _add_ship(sim, "tanker")
	_place(tanker, 0)
	_check(not Roster.needs_captain(tanker) and Fuel.carried(tanker, sim.now) == 0.0, "a tanker is built empty and needs no commanding officer")
	sim.advance(2.0, false)
	_check(Fuel.carried(tanker, sim.now) == 48.0 and sim.fuel.deuterium < 75.0, "it loads at Sol")
	Convoys.join(sim, tanker, ships[0])
	_check(tanker.escort == ships[0].id and Convoys.room(sim, ships[0]) == 3, "it joins a formation like a transport")
	var a := _far(sim, 2)
	var b := _far(sim, 3)
	for ship: Ship in ships + ([tanker] as Array[Ship]):
		_place(ship, a)
	for ship in ships:
		_set_fuel(sim, ship, 3.0)
	sim.advance(1.0, false)
	_check(ships.all(func(s: Ship) -> bool: return Fuel.left(s, sim.now) == 12.0), "it fills the ships it sails with")
	_check_near(Fuel.carried(tanker, sim.now), 30.0, "from its load")
	# With 30 to share, the two and the tanker go on for longer than their own tanks last.
	sim.advance(60.0, false)
	var trips := 0
	while trips < 20:
		var dest := b if trips % 2 == 0 else a
		if sim.estimate(ships[0], dest).fuel.via >= 0:
			break
		sim.order_ship(ships[0], dest)
		_until_still(sim, ships[0])
		sim.advance(60.0, false)
		trips += 1
	# The frigates burn 4 a trip, and have 20 above their reserves. Of the 30 in the load they get a little over
	# half, as the tanker burns about 3.4 a trip itself. That makes 36, and a last trip would leave them short.
	_check(trips == 8, "it takes them %d trips before they need fuel" % trips)
	_check(ships.all(func(s: Ship) -> bool: return Fuel.left(s, sim.now) >= 2.0 - 0.01) and Fuel.left(tanker, sim.now) >= 2.0 - 0.01, "each keeps its reserve")
	_check(tanker.track.state_at(sim.now).star == ships[0].track.state_at(sim.now).star, "and it stays with them")
	_check(_check_saved(sim, "a tanker", 100) != null, "a game with a tanker can be saved")
	_clear_saves()


func _test_tanker_fuel_alone() -> void:
	var sim := _fuel_sim()
	var tanker := _add_ship(sim, "tanker")
	var ship := _ship_of(sim, "frigate")
	var far := _far(sim, 2)
	_place(tanker, far)
	_place(ship, far)
	Fuel._set_carried(tanker, 0.0, 10.0)
	_set_fuel(sim, ship, 0.0)
	sim.advance(2.0, false)
	_check(Fuel.left(ship, sim.now) == 2.0 and Fuel.carried(tanker, sim.now) == 8.0 and not ship.stranded, "it helps a stranded ship")
	_set_fuel(sim, tanker, 0.0)
	sim.advance(2.0, false)
	_check(Fuel.left(tanker, sim.now) > 5.0 and Fuel.carried(tanker, sim.now) == 0.0, "and can burn its own load")
	sim.fuel.deuterium = 60.0
	_place(tanker, 0)
	_set_fuel(sim, tanker, 12.0)
	sim.advance(1.0, false)
	_check(Fuel.carried(tanker, sim.now) == 0.0, "at Sol it leaves half a store")
	_check(ShipList.ROLE_TITLES.size() == ShipList.ROLES.size(), "every class has a heading")
	for role: String in Economy.SHIP_TYPES:
		_check(ShipList.ROLES.has(role) and MapView.SHIP_LETTERS.has(role) and HomePanel.BUILD_NAMES.has(role) and MoneyBar.COLORS.has(role)
				and FleetChart.ROLE_NAMES.has(role) and Economy.SHIP_NAMES.has(role) and Fuel.TANKS.has(role), "%s is known everywhere" % role)


func _test_tanker_weight() -> void:
	var sim := _fuel_sim()
	var tanker := _add_ship(sim, "tanker")
	_place(tanker, _far(sim, 2))
	_check_near(Fuel.burn(tanker), 1.4, "an empty tanker burns little more than a frigate")
	var aboard := func() -> float: return Fuel.left(tanker, sim.now) * Fuel.burn(tanker) + Fuel.carried(tanker, sim.now)
	_set_fuel(sim, tanker, Fuel.tank(tanker))
	var before: float = aboard.call()
	Fuel._set_carried(tanker, sim.now, 48.0)
	_check_near(Fuel.burn(tanker), 2.4, "a full one burns more")
	_check(absf(Fuel.left(tanker, sim.now) - 12.0) < 0.001 and absf(Fuel.tank(tanker) - 12.0) < 0.001, "and the same tank takes it less far")
	_check(absf(aboard.call() - before - 48.0) < 0.001, "the load adds to what is aboard, and nothing else changes")
	# Two thirsty frigates.
	var ships := _convoy(sim, 2, 0)
	var away := tanker.track.legs[0].star
	_place(tanker, 0)
	Convoys.join(sim, tanker, ships[0])
	for ship: Ship in ships + ([tanker] as Array[Ship]):
		_place(ship, away)
	for ship in ships:
		_set_fuel(sim, ship, 3.0)
	_set_fuel(sim, tanker, 5.0)
	before = aboard.call()
	sim.advance(1.0, false)
	var given: float = ships.reduce(func(sum: float, s: Ship) -> float: return sum + Fuel.left(s, sim.now) - 3.0, 0.0)
	_check(given > 17.9 and absf(before - aboard.call() - given) < 0.01, "what it hands over is all it loses")
	_check(Fuel.burn(tanker) < 2.0 and Fuel.left(tanker, sim.now) > 12.0, "and it is lighter for it")
	Fuel.strip(tanker, sim.now)
	_check_near(Fuel.burn(tanker), 1.4, "robbers lighten it too")
	# Headquarters still believes the last report.
	sim.advance(1.0, false)
	_check(Fuel.known_left(sim, tanker) <= Fuel.known_tank(sim, tanker) + 0.001, "the tank is never said to be more than full")


func _test_depot_fuel_on_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	sim.raiders.clear()
	var star := sim.stars.filter(func(s: StarSystem) -> bool: return sim.hops[s.id] == 2 and s.rival < 0)[0] as StarSystem
	main.select_star(star.id)
	main.refresh()
	_check(not main._system._depot.visible, "no depot in an unknown system")
	star.survey_known = true
	star.surveyed = true
	sim.economy.funds = 20.0
	main.refresh()
	_check(main._system._depot.visible and not main._system._depot.disabled, "a surveyed one offers it")
	main._system._depot.pressed.emit()
	_check(_ship_of(sim, "cargo").depot_run == star.id and main._system._depot.disabled, "the button sends a cargo transport")
	sim.depots.release(sim, _ship_of(sim, "cargo"))
	_ship_of(sim, "cargo").orders.clear()
	_ship_of(sim, "cargo").ordered_star = -1
	_add_depot(sim, star.id, 20.0)
	main.refresh()
	_check(not main._system._depot.visible and SystemPanel.fuel_text(sim, star).begins_with("Depot: 20 of 48"), "the panel says what is in store")
	sim.advance(1.0, false)
	var cargo_transport := _ship_of(sim, "cargo")
	main.select_ship(cargo_transport.id)
	main.refresh()
	var card: ShipCard = main._ships.card_of(cargo_transport)
	_check(card._haul.visible, "a cargo transport can be set to filling it")
	card._haul.pressed.emit()
	_check(cargo_transport.hauls and card._haul.text == "Stop filling depots", "with one click")
	var tanker := _add_ship(sim, "tanker")
	main.select_ship(tanker.id)
	main.refresh()
	_check(main._ships.card_of(tanker)._note.text.contains("Carries fuel for 0 of 48"), "a tanker's card shows its load")
	main.free()


func _test_stocks_on_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	sim.raiders.clear()
	var ship := _ship_of(sim, "frigate")
	sim.fuel.iridium = 0.0
	main.select_ship(ship.id)
	main.select_star(_far(sim, 2))
	main.refresh()
	_check(main._system._breaks.visible and main._system._breaks.text.contains("isn't enough iridium"), "the order form warns")
	_check(not main._system._send.disabled, "but the order can be given")
	main.send_order()
	sim.advance(2.0, false)
	main.refresh()
	_check(main._fuel._waiting.text == "Waiting for iridium: " + ship.name, "the fuel card says who waits")
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.text == ship.name + " waits at Sol for iridium"), "and so does the list of things to see to")
	_check(main._ships.card_of(ship)._note.text.contains("Waits at Sol for iridium"), "and the ship's card")
	var last: int = sim.fuel.line[3]
	main._fuel._ups[3].pressed.emit()
	_check(sim.fuel.line[2] == last and main._fuel._rows[2].text.contains(Fuel.TRAFFIC_NAMES[last]), "the order is changed on the card")
	var star := sim.stars.filter(func(s: StarSystem) -> bool: return s.rich_belt() != null)[0] as StarSystem
	_check(not SystemMarks.of(star).has(SystemMarks.Mark.IRIDIUM), "a rich belt is unknown before a survey")
	star.survey_known = true
	_check(SystemMarks.of(star).has(SystemMarks.Mark.IRIDIUM) and SurveyCard.worth(star) >= 2.0, "and marked after it")
	main.free()


func _test_fuel_on_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	sim.raiders.clear()
	var ship := _ship_of(sim, "frigate")
	sim.tick()
	var near := _far(sim, 1)
	var far := _far(sim, 2)
	main.select_ship(ship.id)
	main.refresh()
	var card: ShipCard = main._ships.card_of(ship)
	_check(card._note.text.contains("Fuel: 12 of 12 crossings"), "the card shows the tank: " + card._note.text)
	main.select_star(far)
	main.refresh()
	_check(not main._system._press_on.visible, "nothing to press on past with a full tank")
	_place(ship, near)
	_set_fuel(sim, ship, 3.0)
	sim.advance(40.0, false)
	main.refresh()
	_check(main._system._press_on.visible and main._system._press_on.tooltip_text.contains("1 of 12"), "with a low one there is")
	_check(main._system._estimate.get_children().any(func(c: Node) -> bool: return c is Label and c.text.begins_with("Refuel first at")),
			"and the form shows the stop")
	main.press_on()
	_check(ship.orders.back().presses_on and ship.orders.back().dest == far, "the button gives the order")
	_set_fuel(sim, ship, 1.0)
	ship.orders.clear()
	_place(ship, near)
	sim.advance(40.0, false)
	main.refresh()
	card = main._ships.card_of(ship)
	_check(card._fuel.visible and not card._fuel.disabled and card._fuel.text.begins_with("Send "), "a stranded ship can be sent fuel")
	_check(main._system._send.disabled and main._system._send.text == "Too little fuel to go", "but no orders to leave")
	card._fuel.pressed.emit()
	_check(_ship_of(sim, "cargo").fuel_run == near and card._fuel.disabled, "once")
	main.free()


func _streamer(sim: Simulation, ship: Ship, its_name: String) -> Streamers.Streamer:
	for streamer in Streamers.of_ship(sim, ship):
		if streamer.name == its_name:
			return streamer
	return null


func _test_streamers() -> void:
	for kind in range(1, Streamers.Kind.size()):
		var steps: Array = Streamers.MILESTONES[kind]
		_check(steps.size() == 3 and steps[0] < steps[1] and steps[1] < steps[2], "three rising milestones: " + Streamers.NAMES[kind])
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	var records := sim.records
	var frigate := _ship_of(sim, "frigate")
	var star := sim.lanes[0][0]
	var logged := func() -> Array:
		return sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("STREAMER")).map(
				func(e: Simulation.LogEntry) -> String: return e.text)
	for i in 2:
		records.note(ServiceRecords.Kind.BATTLE, frigate, star, 0.0, 0.0)
	records.note(ServiceRecords.Kind.BATTLE, frigate, star, 0.0, 0.0, false)
	records.note(ServiceRecords.Kind.BATTLE, frigate, star, 1.0, 5.0).at_colony = true
	sim.advance(3.0, false)
	_check(Streamers.of_ship(sim, frigate).is_empty() and logged.call().is_empty(), "two wins, a defeat and one not yet heard of earn nothing")
	var close := Streamers.progress(sim, frigate)
	_check(close.size() == 1 and close[0].done == 2 and close[0].next() == 3, "but are on the way")
	sim.advance(3.0, false)
	var combat := _streamer(sim, frigate, "Combat")
	_check(combat != null and combat.grade == Streamers.Grade.BRONZE and combat.earned[0].day == 1.0, "the third earns bronze")
	_check(logged.call() == ["STREAMER: %s earns the bronze Combat streamer." % frigate.name], "and the log says so, once: %s" % [logged.call()])
	for i in 7:
		records.note(ServiceRecords.Kind.BATTLE, frigate, star, sim.now, sim.now).at_colony = true
	sim.advance(2.0, false)
	combat = _streamer(sim, frigate, "Combat")
	_check(combat.grade == Streamers.Grade.GOLD and combat.earned.size() == 3 and combat.next() == 0, "one streamer rises to gold")
	_check(_streamer(sim, frigate, "Colony Defense").grade == Streamers.Grade.GOLD, "wins at a colony count for defense too")
	_check(Streamers.of_ship(sim, frigate).size() == 2, "two streamers, not six")
	# A result the player hasn't seen isn't given away.
	var other := _add_ship(sim, "frigate")
	for i in 2:
		records.note(ServiceRecords.Kind.BATTLE, other, star, 0.0, 0.0)
	var battle := Battle.new()
	battle.star = sim.stars[star]
	battle.day = roundi(sim.now)
	battle.add_frigate(other, null)
	battle.add_raider(4.0, 1)
	battle.outcome = Battle.Outcome.DESTROYED
	records.note_battle(sim, battle, sim.now)
	sim.combat.battles.push_front(battle)
	var before: int = logged.call().size()
	sim.advance(2.0, false)
	_check(Streamers.of_ship(sim, other).is_empty() and logged.call().size() == before, "a battle not yet watched keeps its streamer secret")
	battle.seen = true
	sim.advance(2.0, false)
	_check(_streamer(sim, other, "Combat") != null and logged.call().size() == before + 1, "until it has been")
	_check(_check_saved(sim, "streamers", 30) != null, "all of it can be saved")
	_clear_saves()


func _test_campaigns() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var world: Landings.World = made[2]
	rival.wars = 1
	_run_landings(sim, 10, 10)
	var ships := _convoy(sim, 6, 4)
	for ship in ships:
		_place(ship, world.star)
	ships[0].retaking = world.star
	_force_luck(sim, 4, true)
	_run_landings(sim, 11, 30)
	sim.now = 400.0
	for battle in sim.combat.battles:
		battle.seen = true
	var place := sim.stars[world.star].short_name()
	for ship in [ships[0], ships.back()]:
		_check(_streamer(sim, ship, "War with " + rival.name) != null, "%s took part in the war" % ship.role)
		_check(_streamer(sim, ship, "Capture of " + place) != null, "and in taking " + place)
	_check(_streamer(sim, ships.back(), "Landing").grade == Streamers.Grade.BRONZE, "a landing that holds earns bronze")
	var stayed: Ship = sim.ships.filter(func(s: Ship) -> bool: return s.role == "survey")[0]
	_check(Streamers.of_ship(sim, stayed).is_empty(), "a ship that stayed home earns neither")
	var entries := sim.records.entries.size()
	sim.records.note_war(rival, [ships[0]] as Array[Ship], world.star, 31.0, 31.0)
	_check(sim.records.entries.size() == entries, "a war counts once")
	rival.wars = 2
	sim.records.note_war(rival, [ships[0]] as Array[Ship], world.star, 31.0, 31.0)
	_check(_streamer(sim, ships[0], "Second war with " + rival.name) != null, "the next one is another")
	rival.at_war = false
	entries = sim.records.entries.size()
	sim.records.note_war(rival, [stayed] as Array[Ship], world.star, 31.0, 31.0)
	_check(sim.records.entries.size() == entries, "and in peace there is none")
	# Convoys take part near the rival's space, and only there.
	rival.at_war = true
	rival.wars = 3
	var guard := _add_ship(sim, "frigate")
	var cargo_transport := _add_ship(sim, "cargo")
	var far := 0
	for other in sim.stars:
		if rival.reach[other.id] > rival.reach[far]:
			far = other.id
	sim.records.note_convoy(sim, guard, [cargo_transport] as Array[Ship], far, 32.0, 32.0)
	_check(rival.reach[far] > ServiceRecords.WAR_ZONE and Streamers.of_ship(sim, guard).is_empty(), "a convoy far from the war isn't in it")
	sim.records.note_convoy(sim, guard, [cargo_transport] as Array[Ship], world.star, 33.0, 33.0)
	for ship: Ship in [guard, cargo_transport]:
		_check(_streamer(sim, ship, "Third war with " + rival.name) != null, "one near it is, the %s too" % ship.role)
	# Putting down an uprising.
	var calm := _with_colonies(1)
	var colony := calm.economy.colonies[0]
	var frigate := _ship_of(calm, "frigate")
	_place(frigate, colony.star.id)
	calm.records.note_campaign("Pacification of " + colony.name, ServiceRecords.present(calm, colony.star.id, calm.now), colony.star.id, calm.now, calm.now)
	_check(_streamer(calm, frigate, "Pacification of " + colony.name) != null and Streamers.of_ship(calm, _ship_of(calm, "survey")).is_empty(),
			"only ships that were there have an operation's streamer")


func _test_memorial() -> void:
	var sim := Simulation.new(42, "Middle")
	_check(sim.records.lost(sim).is_empty(), "nothing lost at the start")
	var frigate := _ship_of(sim, "frigate")
	var settler := _ship_of(sim, "colony")
	for i in 3:
		sim.records.note(ServiceRecords.Kind.BATTLE, frigate, 1, 0.0, 0.0)
	sim.records.note(ServiceRecords.Kind.LOST, frigate, 1, 0.0, 0.0, false, "in battle")
	sim.records.note(ServiceRecords.Kind.SETTLED, settler, 1, 0.0, 0.0)
	for ship: Ship in [frigate, settler]:
		ship.gone = true
	_check(sim.records.lost(sim) == ([frigate] as Array[Ship]), "a lost ship is remembered, and a colony ship that landed isn't lost")
	_check(_streamer(sim, frigate, "Combat") != null, "it keeps its streamers")


func _test_flag_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var frigate := _ship_of(sim, "frigate")
	main.refresh()
	_check(not main._ships._memorial.visible, "no memorial until a ship is lost")
	for i in 4:
		sim.records.note(ServiceRecords.Kind.BATTLE, frigate, 1, 0.0, 0.0)
	main.select_ship(frigate.id)
	main.refresh()
	_check(main._ships.card_of(frigate)._record.text.ends_with("1 streamer"), "the card counts its streamers")
	main.open_record(frigate)
	var ribbons: Array = main._record._ribbons.get_children()
	_check(ribbons.size() == 1 and main._record._goals.text.contains("silver Combat (4 of 6)"), "the flag shows it, and the next: " + main._record._goals.text)
	if not ribbons.is_empty():
		ribbons[0].button_pressed = true
	_check(main._record._story.text.contains(sim.roster.captain_of(frigate).titled_name()), "clicking it tells how it was earned")
	main._record.close()
	sim.records.note(ServiceRecords.Kind.LOST, frigate, 1, 0.0, 0.0, false, "in battle")
	frigate.gone = true
	main.refresh()
	_check(main._ships._memorial.visible, "then there is a memorial")
	main._ships._memorial.pressed.emit()
	var links: Array = main._record._memorial.find_children("*", "LinkButton", true, false)
	_check(main._record._title.text == "FLEET MEMORIAL" and links.size() == 2 and links[0].text == frigate.name, "with the ship and its last officer")
	if not links.is_empty():
		links[0].pressed.emit()
	_check(main._record._title.text.begins_with(frigate.name.to_upper()) and main._record._flag.visible, "whose record it opens")
	main._record._back.pressed.emit()
	_check(main._record._memorial.visible and not main._record._flag.visible, "and Back returns to it")
	main.free()


func _test_record_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var ship: Ship = sim.ships.filter(func(s: Ship) -> bool: return s.captain >= 0)[0]
	var captain := sim.roster.captain_of(ship)
	main.select_ship(ship.id)
	main.refresh()
	var card: ShipCard = main._ships.card_of(ship)
	_check(card._record.visible, "a selected ship has the button")
	card._record.pressed.emit()
	_check(main._record.visible and main._record._title.text.begins_with(ship.name.to_upper()), "it opens the ship's record")
	_check(not main._record._back.visible and main._record._none.visible, "with nothing done yet")
	var names: Array = main._record._posts.find_children("*", "LinkButton", true, false)
	_check(names.size() == 1 and names[0].text == captain.titled_name(), "and its commanding officer")
	if not names.is_empty():
		names[0].pressed.emit()
	_check(main._record._title.text == captain.titled_name().to_upper() and main._record._back.visible, "whose name opens theirs")
	main._record._back.pressed.emit()
	_check(main._record._title.text.begins_with(ship.name.to_upper()), "and Back returns")
	main._record.close()
	main._officers.record_requested.emit(captain)
	_check(main._record.visible and main._record._title.text == captain.titled_name().to_upper(), "the Officers tab opens it too")
	main.free()


func _test_posting_moves() -> void:
	var sim := Simulation.new(7, "Middle")
	var roster := sim.roster
	sim.economy.split = [40, 20, 40]
	var docked := sim.ships.filter(func(s: Ship) -> bool: return Roster.is_open(sim, s))
	_check(docked.size() >= 2, "two ships at Sol to try: %d" % docked.size())
	var ship: Ship = docked[0]
	var other: Ship = docked[1]
	for one: Ship in [ship, other]:
		if one.captain >= 0:
			roster.relieve(sim, roster.captain_of(one))
	roster.recruits_left = 1
	var recruit: Officer = roster.candidates[0]
	var second: Officer = roster.candidates[1]
	recruit.skills.assign([2, 2, 2, 2, 2])
	# A recruit to a ship, in one step.
	_check(PostingMoves.costs(sim, recruit, ship).is_empty(), "nobody minds a recruit")
	PostingMoves.move(sim, recruit, ship)
	_check(roster.captain_of(ship) == recruit and roster.recruits_left == 0, "a recruit takes a ship in one step")
	_check(PostingMoves.bar(sim, second, other) != "" and PostingMoves.bar(sim, second, null) != "", "no more recruits than the year allows")
	PostingMoves.move(sim, second, other)
	_check(roster.candidates.has(second) and other.captain < 0, "and a barred move does nothing")
	_check(PostingMoves.bar(sim, recruit, ship) != "", "not to the ship they have")
	# A captain to another ship, and to a course.
	PostingMoves.move(sim, recruit, other)
	_check(ship.captain < 0 and roster.captain_of(other) == recruit, "a captain changes ships")
	_check(PostingMoves.costs(sim, recruit, null).size() == 1, "relieving them early is resented")
	PostingMoves.move(sim, recruit, Officer.Skill.TACTICS)
	_check(other.captain < 0 and recruit.status == Officer.Status.TRAINING and recruit.courses == 1, "a captain goes to The Academy")
	_check(PostingMoves.bar(sim, recruit, Officer.Skill.DIPLOMACY) != "" and PostingMoves.bar(sim, recruit, Officer.Skill.TACTICS) != "",
			"not to a course that isn't taught, or the one they are on")
	# Second thoughts before it starts cost nothing.
	recruit.idle_since = -5.0
	_check(PostingMoves.costs(sim, recruit, null).is_empty(), "a course that hasn't begun can be dropped freely")
	PostingMoves.move(sim, recruit, null)
	_check(recruit.status == Officer.Status.IDLE and recruit.courses == 0 and recruit.idle_since == -5.0
			and recruit.record.all(func(p: Officer.Posting) -> bool: return p.status != Officer.Status.TRAINING), "as if they had never gone")
	recruit.idle_since = -5000.0
	roster.train(sim, recruit, Officer.Skill.TACTICS)
	roster.leave_course(sim, recruit)
	_check(recruit.restless, "and it doesn't make them patient again")
	# Leaving one under way.
	PostingMoves.move(sim, recruit, Officer.Skill.TACTICS)
	sim.advance(30.0, false)
	_check(PostingMoves.costs(sim, recruit, ship).size() == 1, "leaving a course has a price")
	_check(PostingMoves.bar(sim, recruit, ship) == "", "but it can be done: %s" % PostingMoves.bar(sim, recruit, ship))
	PostingMoves.move(sim, recruit, ship)
	_check(roster.captain_of(ship) == recruit and recruit.skills[Officer.Skill.TACTICS] == 2, "they take the ship and learn nothing")
	_check(recruit.courses == 1 and recruit.courses_done() == 0 and roster.promotion_bar(sim, recruit).contains("a course"),
			"it counts as one taken, but not toward promotion")
	_check(recruit.record.back().status == Officer.Status.TRAINING and recruit.record.back().to == sim.now, "their record says when they left")
	_check_saved(sim, "a course left unfinished", 60)
	_clear_saves()
	roster.relieve(sim, recruit)
	# From one course to another, with every place taken.
	for officer in roster.serving():
		if officer.status == Officer.Status.TRAINING:
			roster.leave_course(sim, officer)
	roster.train(sim, recruit, Officer.Skill.LOGISTICS)
	sim.economy.split = [40, 10, 50]
	_check(PostingMoves.bar(sim, recruit, Officer.Skill.LEADERSHIP) == "", "a course that hasn't begun can be changed for another")
	PostingMoves.move(sim, recruit, Officer.Skill.LEADERSHIP)
	_check(recruit.status == Officer.Status.TRAINING and recruit.studying == Officer.Skill.LEADERSHIP and recruit.courses == 2, "their place goes with them")
	sim.advance(3.0, false)
	_check(PostingMoves.bar(sim, recruit, Officer.Skill.EXPLORATION).contains("both courses"), "but never a third course")
	var waiting := roster.idle()
	_check(not waiting.is_empty() and PostingMoves.bar(sim, waiting[0], Officer.Skill.LEADERSHIP).begins_with("The only course place is taken: %s has it" % recruit.name), "others wait for a place")


func _test_crew_board() -> void:
	var sim := Simulation.new(7, "Middle")
	var board := CrewBoard.new()
	root.add_child(board)
	board.show_crews(sim)
	await process_frame
	var chips := board.find_children("*", "OfficerChip", true, false)
	_check(chips.size() == sim.roster.serving().size() + sim.roster.candidates.size(), "everyone is on the board once: %d" % chips.size())
	for ship in sim.ships:
		_check((board.find_child("Ship%d" % ship.id, true, false) != null) == Roster.needs_captain(ship), "%s has a place if it needs an officer" % ship.name)
	var ship: Ship = sim.ships.filter(func(s: Ship) -> bool: return Roster.is_open(sim, s) and s.captain >= 0)[0]
	var box: DropBox = board.find_child("Ship%d" % ship.id, true, false)
	var candidate: Officer = sim.roster.candidates[0]
	var asked := []
	board.dropped.connect(func(officer: Officer, target: Variant) -> void: asked.append([officer, target]))
	_check(box._can_drop_data(Vector2.ZERO, candidate) and board._hint.text.contains(candidate.name) and board._hint.text.contains("fit"),
			"it says what a drop would do: %s" % board._hint.text)
	box._drop_data(Vector2.ZERO, candidate)
	_check(asked == [[candidate, ship]], "a drop asks for the move")
	_check(not box._can_drop_data(Vector2.ZERO, "something else"), "only officers can be dropped")
	var closed: DropBox = board.find_child("Course%d" % Officer.Skill.DIPLOMACY, true, false)
	_check(not closed._can_drop_data(Vector2.ZERO, candidate) and board._hint.text.contains("diplomacy"), "and it says why not")
	ship.ordered_hunting = true
	board.show_crews(sim)
	await process_frame
	var captain := sim.roster.captain_of(ship)
	var chip: OfficerChip = board.find_children("*", "OfficerChip", true, false).filter(func(c: OfficerChip) -> bool: return c.officer == captain)[0]
	_check(chip.bar != "" and chip._get_drag_data(Vector2.ZERO) == null, "a captain with orders can't be dragged")
	board.queue_free()
	await process_frame


func _test_personnel_scale() -> void:
	_check(PersonnelScreen.zoom_for(Vector2(1917, 1003)) < 1.01, "a 1080p window shows it as it was laid out")
	_check(PersonnelScreen.zoom_for(Vector2(1440, 900)) == 1.0, "a small one never shrinks it")
	_check(PersonnelScreen.zoom_for(Vector2(3840, 2000)) == 2.0, "it grows with the window")
	_check(PersonnelScreen.zoom_for(Vector2(5120, 1500)) == 1.5, "and still fits a very wide one")
	var before := root.size
	root.size = Vector2i(3840, 2000)
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	for i in 3:
		await process_frame
	var map: MapView = main._maps._sector
	map.zoom_by(3.0, Vector2(100, 100))
	var view := map.camera()
	main.open_personnel()
	for i in 3:
		await process_frame
	_check(is_equal_approx(root.content_scale_factor, 2.0) and is_equal_approx(main.size.x, 1920.0), "opening it scales everything: %s" % main.size)
	root.size = Vector2i(2880, 1500)
	await process_frame
	_check(is_equal_approx(root.content_scale_factor, 1.5), "and it follows the window's size")
	root.size = Vector2i(3840, 2000)
	await process_frame
	main._personnel.close()
	for i in 3:
		await process_frame
	_check(root.content_scale_factor == 1.0 and map.camera() == view, "closing it puts the scale and the map back: %s, %s" % [view, map.camera()])
	main.free()
	root.size = before


func _test_text_size() -> void:
	DirAccess.make_dir_recursive_absolute(SaveGame.folder)
	var before := root.size
	root.size = Vector2i(1920, 1000)
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	var settle := func() -> void:
		for i in 5:
			await process_frame
	main._council.close()
	await settle.call()
	_check(root.content_scale_factor == 1.0, "text starts at its usual size")
	main._maps._sector.zoom_by(3.0, Vector2(100, 100))
	main.open_title()
	main._title.show_page(TitleScreen.Page.SETTINGS)
	main._title._sizes[2].pressed.emit()
	main._title.back()
	main._title.back()
	await settle.call()
	_check_near(root.content_scale_factor, 1.5, "and grows by half")
	_check(main.size.is_equal_approx(Vector2(1920, 1000) / 1.5) and main.get_node("Layout").get_combined_minimum_size().x <= main.size.x, "with everything still in the window")
	main._feed.post(main.sim.log_entries[0], "Something long enough to need the whole width of its line, and then some.", true)
	var ultimatum := Rivals.Ultimatum.new()
	ultimatum.rival = main.sim.rivals.list[0]
	ultimatum.heard = 0.0
	ultimatum.deadline = 90.0
	main.sim.rivals.ultimatums.append(ultimatum)
	main.refresh()
	await settle.call()
	var rects := func(names: Array) -> Array: return names.map(func(n: Control) -> Rect2: return n.get_global_rect())
	var shown: Array = rects.call([main._feed, main._mandates, main._inbox, main.get_node("%Hint"), main.get_node("%ZoomIn")])
	_check(main._inbox.is_open(), "the ultimatum opens the inbox")
	for pair: Array in [[0, 1], [0, 2], [1, 2], [2, 4]]:
		_check(not (shown[pair[0]] as Rect2).intersects(shown[pair[1]]), "the parts over the map keep clear of each other: %s, %s, %s" % [pair, shown[pair[0]], shown[pair[1]]])
	_check((shown[2] as Rect2).intersects(shown[3]) == (main.get_node("%Hint").self_modulate.a == 0.0), "the hint gives way to the inbox")
	var middle: Vector2 = main._maps.get_global_rect().get_center()
	_check(not (shown[1] as Rect2).has_point(middle) and not (shown[2] as Rect2).has_point(middle), "and of Sol")
	main.sim.rivals.ultimatums.clear()
	main.refresh()
	await settle.call()
	_check(main.get_node("%Hint").self_modulate.a == 1.0, "and comes back")
	var view: Array = main._maps._sector.camera()
	for open: Callable in [main.open_council, main.open_budget, main.open_threats, main.open_personnel, main.open_awards, main.open_record.bind(main.sim.ships[0]),
			main.open_saves.bind(true), main.open_title]:
		open.call()
		await settle.call()
		for screen: Control in main._screens():
			if screen.visible:
				var frame: Control = main._frame_of(screen)
				_check(frame == null or frame.get_combined_minimum_size().x <= main.size.x and frame.get_combined_minimum_size().y <= main.size.y,
						"%s fits: %s in %s" % [screen.get_script().get_global_name(), frame.get_combined_minimum_size() if frame else Vector2.ZERO, main.size])
				screen.visible = false
		await settle.call()
		_check_near(root.content_scale_factor, 1.5, "the map's size comes back")
	_check(main._maps._sector.camera() == view, "and its view: %s, %s" % [view, main._maps._sector.camera()])
	main.open_title()
	for page: TitleScreen.Page in TitleScreen.Page.values():
		main._title.show_page(page)
		await settle.call()
		_check(main._title.frame().get_combined_minimum_size().y <= main.size.y, "page %d of the title screen fits: %s in %s" % [page, main._title.frame().get_combined_minimum_size(), main.size])
	main._title.visible = false
	root.size = Vector2i(1200, 720)
	await settle.call()
	_check_near(root.content_scale_factor, 1.2, "a small window takes what it has room for")
	_check(main._title._size_note.text.contains("120%"), "and the settings say so")
	root.size = Vector2i(800, 500)
	await settle.call()
	_check_near(root.content_scale_factor, 1.0, "but text never shrinks")
	_check(main._saved_text_size() == 150, "the choice is kept")
	main._choose_text_size(100)
	main.free()
	root.content_scale_factor = 1.0
	root.size = before


func _test_title_painting() -> void:
	var sounds := Sounds.new()
	var title := TitleScreen.new(sounds, ConsoleTheme.Face.values()[0])
	root.add_child(title)
	title.open(false)
	var painting := title._painting
	var first := painting.shown
	_check(painting.get_index() > title._sky.get_index() and painting.get_index() < title._shade.get_index() and painting.get_index() < title._sector.get_index(),
			"the painting lies in the sky, behind the sector")
	title.open(true, -1.0)
	_check(painting.shown != first and painting.material.get_shader_parameter("painting") == TitlePainting.PAINTINGS[painting.shown][0], "the menu shows another one next time")
	for i in TitlePainting.PAINTINGS.size() - 1:
		title.open(true, 1.0)
	_check(painting.shown == first, "and after the last comes the first again")
	var sector := title._sector
	while sector.is_busy():
		await process_frame
	sector.size = Vector2(700, 900)
	sector._fit()
	var raided := {}
	for i in 400:
		sector._raid(0.1)
		if sector._raided >= 0:
			raided[sector._raided] = true
	_check(raided.size() >= 3 and not raided.has(0), "stars are raided one after another, but never Sol: %s" % [raided.keys()])
	for star in sector.stars:
		if sector._jumps[star.id] > 0:
			var way := sector._way_home(star.id)
			if way.size() != sector._jumps[star.id] + 1 or way[-1] != 0:
				_check(false, "news takes the fewest jumps to Sol: %s from star %d" % [way, star.id])
	sector._forget_raids()
	sector._next_raid = 1000.0
	sector._raided = sector._jumps.find(sector._jumps.max())
	sector._raid_age = 0.0
	sector._raid(1.0)
	_check(sector._news.is_empty(), "no news leaves while the raid goes on")
	sector._raid(SectorPreview.RAID_SECONDS)
	_check(sector._raided == -1 and sector._news.size() == 1 and sector._alarm_age == INF, "the raid is over before Sol hears of it")
	for i in ceili(sector._jumps.max() / SectorPreview.COURIER_SPEED / 0.1) + 1:
		sector._raid(0.1)
	_check(sector._news.is_empty() and sector._alarm_age < 0.3, "and then the news arrives")
	sector._news.append([sector._way_home(1), 0.0])
	title.show_page(TitleScreen.Page.NEW_GAME)
	sector._raid(100.0)
	_check(sector._raided == -1 and sector._news.is_empty(), "none is while the player chooses a sector")
	sounds.free()
	title.free()


func _test_keys() -> void:
	DirAccess.make_dir_recursive_absolute(SaveGame.folder)
	KeyBindings.reset()
	_check(KeyBindings.NAMES.size() == KeyBindings.Action.size() and KeyBindings.DEFAULTS.size() == KeyBindings.Action.size(), "every action has a name and a key")
	_check(KeyBindings.action_for(KEY_KP_2) == KeyBindings.Action.MEDIUM, "the number pad works too")
	_check(KeyBindings.change(KeyBindings.Action.FIND, KEY_ESCAPE) != "" and KeyBindings.label(KeyBindings.Action.FIND) == "F", "Esc can't be given away")
	_check(KeyBindings.change(KeyBindings.Action.BACK, KEY_F) != "" and KeyBindings.label(KeyBindings.Action.BACK) == "Esc", "nor traded")
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main._council.close()
	var press := func(code: Key) -> void:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = true
		root.push_input(event)
	var keys: KeyControls = main._title._keys
	var give := func(action: KeyBindings.Action, code: Key) -> void:
		keys._buttons[action].pressed.emit()
		press.call(code)
	main.open_title()
	main._title.show_page(TitleScreen.Page.SETTINGS)
	give.call(KeyBindings.Action.FOLD, KEY_F5)
	_check(SaveGame.quick_save() == null and KeyBindings.label(KeyBindings.Action.FOLD) == "F5" and KeyBindings.label(KeyBindings.Action.SAVE) == "M",
			"a key in use is traded, and doesn't do its work meanwhile")
	_check(keys._note.text.contains("Quick save had that key"), "which it says: " + keys._note.text)
	give.call(KeyBindings.Action.PAUSE, KEY_SHIFT)
	_check(keys._waiting == KeyBindings.Action.PAUSE, "Shift alone is no key")
	press.call(KEY_ESCAPE)
	_check(keys._waiting == -1 and main._title.page == TitleScreen.Page.SETTINGS and KeyBindings.label(KeyBindings.Action.PAUSE) == "Space", "Esc leaves it as it was")
	give.call(KeyBindings.Action.PAUSE, KEY_P)
	give.call(KeyBindings.Action.BACK, KEY_Q)
	press.call(KEY_Q)
	press.call(KEY_Q)
	_check(not main._title.visible, "the new key goes back")
	press.call(KEY_Q)
	_check(main._title.visible, "and opens the menu")
	press.call(KEY_ESCAPE)
	_check(not main._title.visible, "as Esc still does")
	press.call(KEY_SPACE)
	_check(main.speed == 0.0, "the old key does nothing")
	press.call(KEY_P)
	_check(main.speed > 0.0, "and the new one runs the clock")
	press.call(KEY_P)
	_check(main._maps._hint.text.begins_with("Drag") and main._maps._hint.text.contains("P to pause") and main._speed_buttons[0].tooltip_text.begins_with("P ")
			and main._mandates._fold.tooltip_text.contains("(F5)") and main._inbox._header.tooltip_text.contains("(I)"), "the hints name the new keys")
	main.open_saves(true)
	main._saves.visible = false
	main._search.open(main.sim)
	press.call(KEY_M)
	_check(SaveGame.quick_save() == null, "a letter that saves can still be typed")
	main._search.close()
	KeyBindings.reset()
	KeyBindings.load_choices()
	_check(KeyBindings.label(KeyBindings.Action.PAUSE) == "P" and KeyBindings.label(KeyBindings.Action.SAVE) == "M", "the keys are kept")
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	for odd: Variant in ["x", -5, KEY_P, KEY_SHIFT, KEY_ESCAPE]:
		file.set_value("keys", "FIND", odd)
		file.save(GroupedList.settings_path())
		KeyBindings.load_choices()
		_check(KeyBindings.label(KeyBindings.Action.PAUSE) == "Space", "nonsense in the file brings back the defaults: %s" % odd)
	file.erase_section("keys")
	file.set_value("keys", "FIND", KEY_I)
	file.save(GroupedList.settings_path())
	KeyBindings.load_choices()
	_check(KeyBindings.label(KeyBindings.Action.FIND) == "I" and KeyBindings.label(KeyBindings.Action.INBOX) not in ["I", ""], "an action newer than the file takes a free key")
	(keys.find_child("DefaultKeys", true, false) as Button).pressed.emit()
	_check(KeyBindings.label(KeyBindings.Action.FIND) == "F", "as does the button")
	main.free()


func _test_build_plans() -> void:
	var sim := Simulation.new(7, "Middle")
	var eco := sim.economy
	var plan := eco.plan_build(sim, "survey", 50.0)
	_check(eco.plans.size() == 1 and plan.day == 50, "a build can be planned")
	eco.move_plan(sim, plan, -20.0)
	_check(plan.day == 0, "never before today")
	eco.move_plan(sim, plan, 50.0)
	_check(is_equal_approx(eco.planned_this_year()["survey"], 3.0), "planned money this year")
	sim.advance(49.0, false)
	_check(eco.construction.is_empty(), "not before its day")
	sim.advance(2.0, false)
	_check(eco.plans.is_empty() and eco.construction.size() == 1 and eco.construction[0].ready_day == 50 + 60,
			"ordered on its day")
	sim.advance(70.0, false)
	var built: Ship = sim.ships.back()
	_check(built.role == "survey" and built.ordered_day == 50.0 and built.ready_day == 110.0, "the ship knows when it was built")

	# Not enough money: it waits, says so once, and goes ahead with next year's budget.
	eco.funds = 7.0
	var frigate_plan := eco.plan_build(sim, "frigate", sim.now)
	var second := eco.plan_build(sim, "frigate", sim.now)
	var third := eco.plan_build(sim, "frigate", sim.now)
	var fourth := eco.plan_build(sim, "frigate", sim.now)
	var gaps := eco.plan_gaps(sim, 3)
	_check(gaps[frigate_plan] == 0.0 and gaps[third] > 0.0, "the staff see which plans the money won't reach: %s" % [gaps.values()])
	var warnings := func() -> int:
		return sim.log_entries.filter(func(e) -> bool: return e.text.begins_with("A planned frigate")).size()
	sim.advance(5.0, false)
	_check(eco.plans.size() >= 1 and eco.plans.has(fourth) and fourth.waiting, "the last waits for money")
	var told: int = warnings.call()
	sim.advance(30.0, false)
	_check(warnings.call() == told and told >= 1, "told once")
	var waiting := eco.plans.size()
	while sim.now < 370.0:
		sim.advance(1.0, false)
	_check(eco.plans.size() == waiting - 2 and eco.plans.has(fourth), "next year's budget starts the next two, not the last")

	# Plans count in the projection: money the year they are ordered, upkeep once ready.
	sim = Simulation.new(7, "Middle")
	eco = sim.economy
	eco.plan_build(sim, "frigate", 400.0)
	var ahead := eco.projection(sim, 3)
	_check(ahead[0].ships["frigate"] == 6.0 and ahead[1].ships["frigate"] == 0.0, "its cost falls in Year 2")
	_check(ahead[1].upkeep["frigate"] - ahead[0].upkeep["frigate"] == 2.0 and ahead[1].fleet["frigate"] == ahead[0].fleet["frigate"] + 1,
			"its upkeep starts the year after it is ready")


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


# Founds known colonies near Sol, without raiders, for the freight tests.
func _with_colonies(count: int) -> Simulation:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	sim.economy.draws_raiders = false
	sim.rivals.list.clear()
	# The nearest habitable systems first, so colonies sit close to Sol.
	var near := sim.stars.duplicate()
	near.sort_custom(func(x: StarSystem, y: StarSystem) -> bool:
		return sim.hops[x.id] < sim.hops[y.id] or (sim.hops[x.id] == sim.hops[y.id] and x.id < y.id))
	for star: StarSystem in near:
		if (star.world != "none" and star.id != 0 and sim.hops[star.id] <= Economy.REACH
				and sim.economy.colonies.size() < count):
			star.outpost = true
			star.outpost_known = true
			sim.economy.found_colony(sim, star, star.main_body, 0.0)
	sim.advance(120.0, false)
	return sim


func _add_ship(sim: Simulation, role: String) -> Ship:
	var ship := Ship.new(sim.ships.size(), "%s %d" % [role, sim.ships.size()], role)
	sim.ships.append(ship)
	return ship


# Once given a route, a cargo transport keeps running it until told to stop.
func _test_supply_routes() -> void:
	var sim := _with_colonies(2)
	var freight := sim.freight
	var ship := _ship_of(sim, "cargo")
	var colony := sim.economy.colonies[0]
	var other := sim.economy.colonies[1]
	var empty: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and not s.outpost)[0]
	_check(freight.plan(sim, 0, empty.id) == null, "no route to a system without a colony")
	_check(freight.plan(sim, colony.star.id, other.star.id) == null, "outposts can't supply each other")
	var back := freight.plan(sim, colony.star.id, 0)
	_check(back.from == 0 and back.to == colony.star.id, "a route works whichever end is picked first")
	_check(freight.starts(sim, ship, colony.star.id) == ([0] as Array[int]), "a route starts where the ship is")
	_check(freight.cargo_transports_serving(sim, colony.star.id).is_empty(), "nobody serves the colony yet")
	sim.advance(50.0, false)
	_check(ship.track.state_at(sim.now).f == 0.0, "a cargo transport without a route stays put")

	freight.assign(sim, ship, 0, colony.star.id)
	var ran_out := false
	for i in 300:
		sim.advance(10.0, false)
		ran_out = ran_out or (colony.supplies <= 0.0 and colony.stage < Colony.Stage.COLONY)
	_check(not ran_out, "one cargo transport keeps a nearby colony supplied")
	_check(sim.economy.materials_delivered(sim.now) > 0.0, "and brings its materials home")
	_check(other.supplies == 0.0 or other.is_hub(), "the other colony gets nothing")
	_check(not sim.economy.can_lay_up(sim, ship), "a cargo transport on a route can't be laid up")

	freight.assign(sim, ship, 0, other.star.id)
	sim.advance(400.0, false)
	_check(other.supplies > 0.0, "a new route replaces the old one")
	freight.end_route(sim, ship)
	sim.advance(400.0, false)
	var state := ship.track.state_at(sim.now)
	_check(state.star == 0 and state.kind == Leg.Kind.STAY and state.f == 0.0, "ending a route brings it home")
	_check(sim.economy.can_lay_up(sim, ship), "then it can be laid up")


# A grown colony can supply a smaller one, and pass its materials on to Sol.
func _test_feeder_route() -> void:
	var sim := _with_colonies(2)
	var hub := sim.economy.colonies[0]
	var small := sim.economy.colonies[1]
	_check(not sim.freight.can_supply(sim, hub.star.id), "an outpost can't supply others")
	hub.population = 200000.0
	sim.advance(hub.news_delay + 30.0, false)
	_check(sim.freight.can_supply(sim, hub.star.id), "a grown colony can")
	var ship := _ship_of(sim, "cargo")
	sim.freight.assign(sim, ship, hub.star.id, small.star.id)
	_check(ship.ordered_duty.from == hub.star.id, "the route starts at the hub")
	# With fuel at the hub, it has no need of Sol.
	var giant := SystemBody.new()
	giant.kind = SystemBody.Kind.GAS_GIANT
	hub.star.bodies.append(giant)
	small.supplies = 0.0
	hub.stock = 0.0
	var fed := false
	var visited_sol := false
	for i in 2000:
		var carried := ship.cargo
		var stock := hub.stock
		sim.advance(1.0, false)
		var state := ship.track.state_at(sim.now)
		# Unloaded at the hub: its stock grows by at least the cargo.
		fed = fed or (carried > 0.0 and ship.cargo == 0.0 and state.star == hub.star.id
				and hub.stock >= stock + carried - 0.001)
		visited_sol = visited_sol or (i > 200 and not state.is_jumping() and state.star == 0)
	_check(small.supplies > 0.0, "the hub supplies the small colony")
	_check(fed, "its materials pile up at the hub")
	_check(not visited_sol, "the cargo transport never goes back to Sol")
	var alone := sim.freight.cargo_transports_needed(sim, hub, 0)
	_check(alone >= 1, "the hub still needs a cargo transport of its own")
	sim.freight.assign(sim, _add_ship(sim, "cargo"), 0, hub.star.id)
	var before := sim.economy.materials_delivered(sim.now)
	sim.advance(1000.0, false)
	_check(sim.economy.materials_delivered(sim.now) > before, "a second cargo transport brings them home")


# Every crossing a cargo transport makes must be beside its escort.
func _test_convoys() -> void:
	for late: bool in [false, true]:
		var sim := _with_colonies(1)
		var freight := sim.freight
		var colony := sim.economy.colonies[0]
		var frigate := _ship_of(sim, "frigate")
		var first := _ship_of(sim, "cargo")
		var second := _add_ship(sim, "cargo")
		_check(not freight.can_escort(sim, frigate, first), "nothing to escort without a route")
		freight.assign(sim, first, 0, colony.star.id)
		if late:
			# The first is already well on its way, and the frigate is at the colony.
			frigate.track.legs.assign([Leg.stay(colony.star.id, 0.0, 0.0, Leg.FOREVER)])
			sim.advance(80.0, false)
		freight.assign(sim, second, 0, colony.star.id)
		freight.set_escort(sim, first, frigate)
		freight.set_escort(sim, second, frigate)
		_check(Array(frigate.ordered_duty.convoy) == [first.id, second.id], "both join the convoy")
		sim.advance(900.0 if late else 1.0, false)
		var trips := 0
		var together := true
		var was_there := false
		for i in 2000:
			sim.advance(1.0, false)
			var a := _state(first.track.state_at(sim.now))
			together = (together and _same(a, _state(second.track.state_at(sim.now)))
					and _same(a, _state(frigate.track.state_at(sim.now))))
			var there := first.track.state_at(sim.now).star == colony.star.id
			trips += int(there and not was_there)
			was_there = there
		_check(together, "the convoy stays together (late joiner: %s)" % late)
		_check(trips >= 4, "the convoy keeps running: %d trips" % trips)
		_check(colony.supplies > 0.0 or colony.is_hub(), "the convoy delivers")

		# Taking the frigate away sends the cargo transports on alone.
		var elsewhere := sim.stars[sim.lanes[0][0]].id
		sim.order_ship(frigate, elsewhere)
		_check(first.ordered_duty.escort < 0 and second.ordered_duty.escort < 0, "the convoy is dissolved")
		sim.advance(800.0, false)
		_check(frigate.track.state_at(sim.now).star == elsewhere, "the frigate goes where it was sent")
		var stored := colony.supplies
		_check(first.duty.escort < 0 and first.duty.to == colony.star.id, "the cargo transports keep their route")
		_check(stored > 0.0 or colony.is_hub(), "and go on supplying the colony")

		# An escort with nobody left to protect waits at its next stop.
		freight.set_escort(sim, first, _add_ship(sim, "frigate"))
		var guard: Ship = sim.ships.back()
		sim.advance(400.0, false)
		freight.end_route(sim, first)
		_check(guard.ordered_duty == null, "an empty convoy ends")
		sim.advance(500.0, false)
		_check(guard.duty == null and guard.track.state_at(sim.now).kind == Leg.Kind.STAY, "its escort holds")


# Raiders catch lone cargo transports at the systems they pass through, but not convoys.
func _test_ambush_between_jumps() -> void:
	for escorted: bool in [false, true]:
		var sim := Simulation.new(42, "Middle")
		var far: StarSystem
		for star in sim.stars:
			if sim.hops[star.id] >= 2 and sim.hops[star.id] < 9 and star.world != "none":
				far = star
				break
		far.outpost = true
		far.outpost_known = true
		sim.economy.found_colony(sim, far, far.main_body, 0.0)
		var route := sim.find_route(0, far.id)
		var raider := sim.raiders[0]
		sim.raiders.assign([raider])
		sim.combat.boldness = 0.0
		sim.advance(150.0, false)
		var ship := _ship_of(sim, "cargo")
		sim.freight.assign(sim, ship, 0, far.id)
		if escorted:
			sim.freight.set_escort(sim, ship, _ship_of(sim, "frigate"))
		raider.track.legs.assign([Leg.stay(route[1], 1.0, 0.0, Leg.FOREVER)])
		# Until just before the cargo transport reaches the colony, watching for a robbery.
		while not (ship.track.state_at(sim.now).star == far.id):
			raider.track.legs.assign([Leg.stay(route[1], 1.0, 0.0, Leg.FOREVER)])
			sim.advance(1.0, false)
		_check(ship.has_supplies == escorted, "an ambush between jumps only works on a lone cargo transport")


# Poor sectors keep the raiders they start with; rich ones draw one more a year.
func _test_wealth_attracts_raiders() -> void:
	var poor := Simulation.new(42, "Middle")
	poor.advance(3000.0, false)
	_check(poor.raiders.size() == Simulation.STARTING_RAIDERS, "no colonies, no more raiders")

	var sim := Simulation.new(42, "Middle")
	sim.rivals.list.clear()
	for star in sim.stars:
		if star.id != 0 and star.world != "none" and sim.economy.colonies.size() < 10:
			star.outpost = true
			star.outpost_known = true
			sim.economy.found_colony(sim, star, star.main_body, 0.0)
			sim.economy.colonies.back().population = 2e6
	var last := sim.raiders.size()
	for year in 8:
		sim.advance(365.0, false)
		_check(sim.raiders.size() - last in [0, 1], "at most one new clan a year")
		last = sim.raiders.size()
	_check(last == Economy.MAX_RAIDERS, "wealth draws raiders up to the limit: %d" % last)
	var names := {}
	for raider in sim.raiders:
		names[raider.name] = true
		var state := raider.track.state_at(sim.now)
		_check(state.is_jumping() or state.star != 0, "raiders stay away from Sol")
	_check(names.size() == last, "each clan has its own name")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("Word of rich")),
			"headquarters hears about it")


# Two explorers chart every system without visiting one twice, then come home.
func _test_auto_explore() -> void:
	for era_name in Era.NAMES:
		var sim := Simulation.new(42, era_name)
		sim.roster.danger = 0.0
		var scouts := sim.ships.filter(func(s: Ship) -> bool: return s.role == "survey")
		for ship: Ship in scouts:
			sim.set_exploring(ship, true)
		sim.set_exploring(_ship_of(sim, "frigate"), true)
		_check(not _ship_of(sim, "frigate").ordered_exploring, "only survey ships explore")
		sim.advance(1.0, false)
		_check(scouts[0].ordered_star > 0 and scouts[0].ordered_star != scouts[1].ordered_star,
				"headquarters hears two different targets")
		_check(not sim.economy.can_lay_up(sim, scouts[0]), "an exploring ship can't be laid up")
		while scouts.any(func(s: Ship) -> bool: return s.ordered_exploring) and sim.now < 60000.0:
			sim.advance(50.0, false)
		var visits := {}
		for ship: Ship in scouts:
			for leg in ship.track.legs:
				if leg.kind == Leg.Kind.STAY and leg.f0 == 0.0 and leg.star != 0:
					visits[leg.star] = visits.get(leg.star, 0) + 1
		for star in sim.stars:
			if star.id != 0 and sim.hops[star.id] < Simulation.UNREACHABLE:
				_check(star.survey_known, "%s: %s is surveyed" % [era_name, star.name])
				_check(visits.get(star.id, 0) == 1, "%s: %s is visited once" % [era_name, star.name])
		sim.advance(2000.0, false)
		for ship: Ship in scouts:
			var state := ship.track.state_at(sim.now)
			_check(state.star == 0 and state.f == 0.0 and not ship.exploring, "explorers come home at the end")
			_check(sim.economy.can_lay_up(sim, ship), "and can then be laid up")


func _test_stop_exploring() -> void:
	var sim := Simulation.new(1977, "Middle")
	var ship := _ship_of(sim, "survey")
	sim.set_exploring(ship, true)
	sim.advance(400.0, false)
	sim.set_exploring(ship, false)
	sim.advance(1500.0, false)
	var state := ship.track.state_at(sim.now)
	_check(state.kind == Leg.Kind.STAY and state.star != 0 and sim.stars[state.star].survey_known,
			"a stopped explorer holds at the system it surveyed last")
	_check(ship.ordered_star == state.star, "and headquarters knows where")

	# Changing one's mind twice while the news is still in transit.
	sim.set_exploring(ship, true)
	sim.advance(200.0, false)
	sim.set_exploring(ship, false)
	sim.advance(40.0, false)
	sim.set_exploring(ship, true)
	sim.advance(400.0, false)
	_check(ship.ordered_exploring and ship.exploring, "old news doesn't cancel a new order")

	# An ordinary order also ends exploring.
	sim.order_ship(ship, 0)
	_check(not ship.ordered_exploring and ship.ordered_star == 0, "a direct order replaces exploring")
	sim.advance(1500.0, false)
	state = ship.track.state_at(sim.now)
	_check(not ship.exploring and state.star == 0, "the ship obeys it")
	_check(ship.ordered_star == 0, "late reports don't change the order")


# Across eras and years, mandates are varied, dated and never missing.
func _test_mandates_make_sense() -> void:
	_check(Simulation.new(5, "Middle", false).government == null, "no council without an economy")
	for era_name in Era.NAMES:
		for seed_value: int in [1, 2, 3]:
			var sim := Simulation.new(seed_value, era_name)
			var gov := sim.government
			var where := "%s seed %d" % [era_name, seed_value]
			_check(gov.councillors.size() == Government.SEATS, where + ": seven seats")
			for faction: Councillor.Faction in Councillor.Faction.values():
				_check(gov.seats(faction) >= 2, where + ": every faction has two seats")
			_check(gov.mandates.any(func(m: Mandate) -> bool: return m.type_name() == "Living space"),
					where + ": the first mandates include living space")
			for year in 6:
				_check(gov.reviews.size() == year, "%s: one review a year" % where)
				_check(gov.mandates.size() in [2, 3, 4], "%s: %d mandates" % [where, gov.mandates.size()])
				var kinds := {}
				for mandate in gov.mandates:
					kinds[mandate.kind] = true
					_check(mandate.deadline_year > year, "%s: deadline has passed" % where)
					_check(mandate.describe(sim) != "" and mandate.progress_text(sim) != "", where + ": described")
				_check(kinds.size() == gov.mandates.size(), where + ": no two mandates of a kind")
				sim.advance(365.0, false)
			var again := Simulation.new(seed_value, era_name)
			again.advance(365.0 * 6, false)
			_check(again.log_entries.map(func(e: Simulation.LogEntry) -> String: return e.text)
					== sim.log_entries.map(func(e: Simulation.LogEntry) -> String: return e.text),
					where + ": the same council every time")


func _only_mandate(sim: Simulation, mandate: Mandate, year: int) -> Mandate:
	mandate.deadline_year = year
	mandate.start(sim)
	sim.government.mandates.assign([mandate])
	return mandate


# Other tests count the saves there are.
func _drop_save(its_name: String) -> void:
	for info in SaveGame.list():
		if info.name == its_name:
			SaveGame.delete(info.path)


func _test_investigating() -> void:
	var sim := Simulation.new(1977, "Late")
	sim.raiders.clear()
	var star := sim.stars[sim.lanes[0][0]]
	star.surveyed = false
	star.survey_known = false
	var frigate := _ship_of(sim, "frigate")
	var officer := sim.roster.captain_of(frigate)
	officer.skills[Officer.Skill.EXPLORATION] = 3
	_check(sim.investigation_days(frigate) == 60 and sim.can_investigate(frigate, star.id), "Exploration 3 takes 60 days")
	_check(not sim.can_investigate(_ship_of(sim, "survey"), star.id) and not sim.can_investigate(frigate, 0), "only frigates investigate, and not at Sol")
	var mandate := _only_mandate(sim, Mandate.new(Mandate.Kind.SURVEY_STAR, star.id), 1)
	_check(mandate.needs_text().contains("frigate"), "the mandate says what it takes")
	# Merely being there finds out nothing.
	sim.order_ship(frigate, star.id)
	while (sim.last_known(frigate).state.star != star.id or sim.last_known(frigate).state.kind != Leg.Kind.STAY) and sim.now < 300.0:
		sim.tick()
	_check(sim.last_known(frigate).state.star == star.id and not star.surveyed, "a frigate on station doesn't survey")
	# Ordered to, it starts where it is.
	sim.order_ship(frigate, star.id, null, true)
	_check(frigate.ordered_investigation == star.id and ShipList.mission(sim, frigate) == "Investigating", "headquarters sees it investigating")
	while frigate.investigating < 0:
		sim.tick()
	var began := sim.now
	while not star.surveyed and sim.now < began + 200.0:
		sim.tick()
	_check(absf(sim.now - began - 60.0) <= 2.0, "it takes its 60 days: %.1f" % (sim.now - began))
	_check(not star.survey_known, "and the news has still to travel")
	while not star.survey_known and sim.now < began + 400.0:
		sim.tick()
	_check(frigate.ordered_investigation == -1 and frigate.investigating == -1, "then it is done")
	sim.government._check_mandates(sim, floori(sim.now), false)
	_check(mandate.state == Mandate.State.MET, "and the mandate is met")
	_check(not sim.can_investigate(frigate, star.id), "a surveyed system needs no more of it")
	_check(sim.last_known(frigate).state.star == star.id, "the frigate stays on station")

	# Leaving stops the work, days done still count, and without a commanding officer nothing happens.
	star.surveyed = false
	star.survey_known = false
	sim.order_ship(frigate, star.id, null, true)
	while frigate.investigating < 0:
		sim.tick()
	frigate.investigated_star = -1
	sim.advance(20.0, false)
	var done := frigate.investigated_days
	_check(done >= 18 and done <= 21, "each day counts: %d" % done)
	var saved := SaveGame.save(sim, SaveGame.Kind.NAMED, "investigating")
	_check(saved == "", "a game can be saved partway")
	_drop_save("investigating")
	frigate.captain = -1
	sim.advance(20.0, false)
	_check(frigate.investigated_days == done, "without a commanding officer the work stops")
	_check(sim.investigation_days(frigate) == 0 and not sim.can_investigate(frigate, star.id), "and can't be ordered")
	frigate.captain = officer.id
	sim.order_ship(frigate, 0)
	_check(frigate.ordered_investigation == -1, "orders elsewhere end it")
	sim.advance(100.0, false)
	done = frigate.investigated_days
	_check(frigate.investigating == -1 and not star.surveyed, "and it leaves the work unfinished")
	sim.order_ship(frigate, star.id, null, true)
	sim.advance(10.0, false)
	while (frigate.arrival_pending or frigate.investigating < 0) and sim.now < 5000.0:
		sim.tick()
	began = sim.now
	while not star.surveyed and sim.now < began + 200.0:
		sim.tick()
	_check(absf(sim.now - began - (60.0 - done)) <= 2.0, "back again, it goes on where it left off: %.1f" % (sim.now - began))

	# In a squadron the best explorer counts, and a new lead ship carries on.
	var second := _add_ship(sim, "frigate")
	var mate: Officer = sim.roster.serving().filter(func(o: Officer) -> bool: return o != officer)[0]
	second.captain = mate.id
	mate.skills[Officer.Skill.EXPLORATION] = 5
	second.ordered_leader = frigate.id
	_check(sim.investigation_days(frigate) == 40, "the best explorer in the squadron counts")
	frigate.investigating = star.id
	frigate.ordered_investigation = star.id
	sim.combat._hand_over(sim, frigate, second)
	sim.combat._hand_over_known(sim, frigate, second)
	_check(second.investigating == star.id and second.ordered_investigation == star.id and frigate.investigating == -1
			and frigate.ordered_investigation == -1, "and a new lead ship takes over the work")
	_clear_saves()


func _test_investigate_button() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var star := sim.stars[sim.lanes[0][0]]
	star.surveyed = false
	star.survey_known = false
	var button: Button = main._system._investigate
	main.select_ship(_ship_of(sim, "survey").id)
	main.select_star(star.id)
	_check(not button.visible, "a survey ship needs no such order")
	var frigate := _ship_of(sim, "frigate")
	main.select_ship(frigate.id)
	main.select_star(star.id)
	_check(button.visible and not button.disabled and button.text.contains("%d days" % sim.investigation_days(frigate)), "a frigate can be sent to investigate: " + button.text)
	button.pressed.emit()
	_check(frigate.ordered_investigation == star.id and button.disabled, "one click sends it, once")
	star.survey_known = true
	main.refresh()
	_check(not button.visible, "a surveyed system has nothing to investigate")
	main.free()


func _test_mandates_wait_for_news() -> void:
	var sim := Simulation.new(1977, "Late")
	var star := sim.stars[sim.lanes[0][0]]
	var mandate := _only_mandate(sim, Mandate.new(Mandate.Kind.SURVEY_STAR, star.id), 1)
	sim.order_ship(_ship_of(sim, "survey"), star.id)
	while not star.surveyed and sim.now < 300.0:
		sim.tick()
	_check(star.surveyed and not star.survey_known, "surveyed, news on its way")
	sim.government._check_mandates(sim, floori(sim.now), false)
	_check(mandate.state == Mandate.State.OPEN, "not met before the news arrives")
	while not star.survey_known and sim.now < 300.0:
		sim.tick()
	sim.advance(6.0, false)
	_check(mandate.state == Mandate.State.MET, "met once headquarters knows")
	sim.advance(365.0 - sim.now, false)
	_check(sim.government.reviews.back().settled == [mandate], "settled at the review")
	_check(not mandate in sim.government.mandates, "and cleared away")


func _test_guard_and_safe_shipping() -> void:
	var sim := _with_colonies(1)
	var place := sim.economy.colonies[0].star.id
	var guard := _only_mandate(sim, Mandate.new(Mandate.Kind.GUARD, place), 99)
	guard.check(sim, false)
	_check(guard.state == Mandate.State.OPEN, "nobody on guard yet")
	var frigate := _ship_of(sim, "frigate")
	sim.order_ship(frigate, place)
	guard.check(sim, false)
	_check(guard.state == Mandate.State.OPEN, "ordered is not the same as there")
	for i in 80:
		sim.advance(5.0, false)
	_check(guard.state == Mandate.State.MET, "frigate on guard")

	var safe := _only_mandate(sim, Mandate.new(Mandate.Kind.SAFE_SHIPPING, -1, 1), 99)
	sim.economy._raid_news.append(sim.now + 1.0)
	sim.economy._raid_news.append(sim.now + 30.0)
	sim.advance(10.0, false)
	_check(safe.state == Mandate.State.OPEN, "one loss is allowed")
	sim.advance(30.0, false)
	_check(safe.state == Mandate.State.FAILED, "two are too many")
	safe = _only_mandate(sim, Mandate.new(Mandate.Kind.SAFE_SHIPPING, -1, 0), 1)
	safe.check(sim, true)
	_check(safe.state == Mandate.State.MET, "nothing lost by the deadline")


# The same year looks different to different councillors.
func _test_votes() -> void:
	var review := Review.new()
	var won := Mandate.new(Mandate.Kind.GUARD, 1)
	won.state = Mandate.State.MET
	var lost := Mandate.new(Mandate.Kind.SETTLE_WORLD)
	lost.state = Mandate.State.FAILED
	review.settled.assign([won, lost])
	review.partial = {won: 1.0, lost: 0.0}
	var hawk := Councillor.new()
	hawk.faction = Councillor.Faction.HAWKS
	hawk.character = Councillor.Trait.IDEALIST
	var dove := Councillor.new()
	dove.faction = Councillor.Faction.DOVES
	dove.character = Councillor.Trait.IDEALIST
	_check(hawk.score(review, 50.0) > dove.score(review, 50.0) + 10.0, "factions care about their own mandates")
	var before := hawk.score(review, 50.0)
	hawk.relationship = 90.0
	_check(hawk.score(review, 50.0) > before, "a friend is kinder")
	hawk.character = Councillor.Trait.HARDLINER
	hawk.relationship = 50.0
	_check(hawk.score(review, 50.0) < before, "a hardliner is stricter")
	for pair: Array in [[100.0, 0], [85.0, 0], [84.9, 1], [55.0, 2], [40.0, 3], [39.9, 4], [0.0, 4]]:
		_check(Review.grade_for(pair[0]) == pair[1], "grade for %s" % pair[0])


# Fails everything there is until the next review.
func _bad_year(sim: Simulation) -> Review:
	for mandate in sim.government.mandates:
		mandate.deadline_year = 1
		mandate.state = Mandate.State.FAILED
	for member in sim.government.councillors:
		member.relationship = 0.0
	sim.advance(365.0 * (sim.government.reviews.size() + 1) - sim.now, false)
	return sim.government.reviews.back()


func _test_confidence_and_removal() -> void:
	var sim := Simulation.new(11, "Middle")
	var gov := sim.government
	var first := gov.admiral
	_check(_bad_year(sim).grade == 2 and gov.confidence == 50.0, "the first review is lenient")
	_check(_bad_year(sim).grade == 4 and gov.confidence == 35.0, "an F costs 15")
	_check("probation" in _bad_year(sim).verdict and gov.on_probation(), "probation below 25")
	_bad_year(sim)
	_check(gov.admiral == first, "one failure on probation is survivable")
	_bad_year(sim)
	_check(gov.admiral != first and gov.removals == 1, "two are not")
	_check(gov.confidence == Government.SUCCESSOR_CONFIDENCE, "a successor starts at 40")
	_check(gov.councillors.all(func(c: Councillor) -> bool: return c.band() == 2), "opinions start afresh")
	_check(_bad_year(sim).grade == 2, "and so does the leniency")
	for i in 12:
		if not sim.is_over():
			_bad_year(sim)
	_check(sim.is_over() and gov.removals == 3, "three removals end it")
	var count := gov.reviews.size()
	sim.advance(800.0, false)
	_check(gov.reviews.size() == count, "no reviews afterwards")


func _test_council_favors() -> void:
	var sim := Simulation.new(1977, "Middle")
	var gov := sim.government
	var member := gov.councillors[0]
	gov.brief(sim, member)
	_check(member.relationship == 50.0 + Government.BRIEFING_GAIN, "a briefing helps")
	gov.brief(sim, gov.councillors[1])
	_check(gov.councillors[1].relationship == 50.0, "but only one a year")
	sim.advance(366.0, false)
	_check(gov.can_brief(sim), "and again next year")

	sim.economy.shortfall = 3.0
	var before := gov.confidence
	sim.economy.ask_council(sim)
	_check(gov.confidence == before - Government.BAILOUT_COST, "being bailed out costs Confidence")

	member = gov.councillors[2]
	member.character = Councillor.Trait.PRAGMATIST
	member.relationship = 50.0
	member.project = Mandate.new(Mandate.Kind.FRIGATES, -1, Mandate.frigates(sim) + 1)
	_add_ship(sim, "frigate")
	sim.advance(6.0, false)
	_check(member.project == null and member.relationship == 65.0, "a finished project earns goodwill")


func _test_captains() -> void:
	_check(Simulation.new(5, "Middle", false).roster == null, "no officers without an economy")
	var sim := Simulation.new(42, "Middle")
	var roster := sim.roster
	for ship in sim.ships:
		_check((ship.captain >= 0) == (ship.role != "cargo"), ship.name + ": cargo transports have civilian crews")
	_check(roster.capacity(sim) == 7, "four ships and a bench of three")
	_check(roster.candidates.size() in [3, 4, 5], "3 to 5 candidates")
	roster.recruit(sim, roster.candidates[0])
	roster.recruit(sim, roster.candidates[0])
	_check(roster.serving().size() == 6 and not roster.can_recruit(sim), "two recruits a year")
	var fresh := roster.officers[4]
	var wren := sim.ships[1]
	var before := roster.captain_of(wren)
	roster.assign(sim, fresh, wren)
	_check(wren.captain == fresh.id and before.status == Officer.Status.IDLE and before.ship < 0, "captains swap at Sol")
	_check(before.relationship < 50.0, "and the one put ashore minds")
	roster.assign(sim, roster.officers[0], wren)
	_check(sim.ships[0].captain < 0 and wren.captain == 0, "a captain can change ships at Sol")
	roster.auto_assign(sim)
	_check(sim.ships[0].captain >= 0, "auto-assign fills the empty ship")
	sim.order_ship(wren, sim.lanes[0][0])
	_check(not roster.can_assign(sim, before, wren), "not once it has orders")
	sim.advance(5.0, false)
	_check(not roster.can_assign(sim, before, wren), "nor once it has left")
	var frigate := _ship_of(sim, "frigate")
	var captain := roster.captain_of(frigate)
	sim.economy.lay_up(sim, frigate)
	_check(frigate.captain < 0 and captain.status == Officer.Status.IDLE, "laying up puts the captain ashore")


func _strand(sim: Simulation, ship: Ship) -> Officer:
	var officer := sim.roster.captain_of(ship)
	sim.roster.relieve(sim, officer)
	return officer


func _test_leaving_without_a_captain() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.roster.danger = 0.0
	var wren := sim.ships[1]
	var officer := _strand(sim, wren)
	var before := officer.relationship
	_check(is_equal_approx(sim.roster.risk(wren, true) + 1.0, 1.0), "danger scales the risk")
	sim.roster.danger = 1.0
	_check(sim.roster.risk(wren, true) == Roster.FIRST_OFFICER_RISK, "a first officer is the riskiest choice")
	for fit_risk in Roster.RISKS:
		_check(fit_risk < Roster.FIRST_OFFICER_RISK, "any captain is better")
	sim.roster.danger = 0.0
	sim.order_ship(wren, sim.lanes[0][0])
	_check(officer.relationship == before - 8.0, "the officer left behind resents it")
	sim.order_ship(wren, sim.lanes[0][1])
	_check(officer.relationship == before - 8.0, "but only once a voyage")
	var count := sim.roster.serving().size()
	sim.advance(Roster.PROVING_DAYS - 10.0, false)
	_check(wren.captain < 0, "a first officer needs two years to earn the ship")
	sim.advance(15.0, false)
	_check(wren.captain >= 0 and sim.roster.officers[wren.captain].id >= count, "a first officer who copes earns the ship")


func _test_survey_mishap() -> void:
	var sim := Simulation.new(42, "Middle")
	var wren := sim.ships[1]
	var officer := _strand(sim, wren)
	sim.roster.danger = 100.0
	sim.roster.loss_share = 0.0
	var star := sim.stars[sim.lanes[0][0]]
	sim.order_ship(wren, star.id)
	while not wren.damaged and sim.now < 600.0:
		sim.tick()
	_check(wren.damaged and not star.surveyed, "the survey failed")
	_check(not wren.damage_known and sim.roster.captainless_mishaps(0.0, sim.now) == 0, "headquarters hasn't heard")
	while not wren.damage_known and sim.now < 900.0:
		sim.tick()
	_check(wren.ordered_star == 0, "headquarters hears it is coming home")
	_check(sim.roster.captainless_mishaps(0.0, sim.now) == 1, "and the council will count it")
	var orders := wren.orders.size()
	sim.order_ship(wren, star.id)
	_check(wren.orders.size() == orders, "a damaged ship takes no orders")
	while wren.damaged and sim.now < 2000.0:
		sim.tick()
	_check(Roster.is_at_sol(sim, wren), "repaired at Sol")
	sim.advance(1.0, false)
	_check(sim.roster.can_assign(sim, officer, wren) or officer.status != Officer.Status.IDLE, "and open to a captain")

	# Orders that were already on their way are refused.
	sim = Simulation.new(42, "Middle")
	wren = sim.ships[1]
	sim.roster.danger = 100.0
	sim.roster.loss_share = 0.0
	sim.order_ship(wren, star.id)
	while not wren.damaged:
		sim.tick()
	sim.order_ship(wren, sim.lanes[0][1])
	sim.advance(400.0, false)
	_check(wren.unconfirmed_orders() == 0 and Roster.is_at_sol(sim, wren), "it comes home all the same")

	# An explorer with a captain goes out again by itself, and in the end charts everything.
	sim = Simulation.new(42, "Late")
	for i in 2:
		sim.set_exploring(sim.ships[i], true)
	sim.roster.danger = 5.0
	sim.advance(365.0 * 12, false)
	_check(sim.stars.all(func(s: StarSystem) -> bool:
		return s.id == 0 or s.survey_known or sim.hops[s.id] >= Simulation.UNREACHABLE), "explorers get there in the end")


func _test_hard_landing() -> void:
	for danger: float in [0.0, 1000.0]:
		var sim := Simulation.new(42, "Middle")
		sim.raiders.clear()
		sim.roster.danger = danger
		var ship := _ship_of(sim, "colony")
		var captain := sim.roster.captain_of(ship)
		var star: StarSystem = sim.stars.filter(
				func(s: StarSystem) -> bool: return s.id != 0 and s.world == "good" and sim.hops[s.id] <= 3)[0]
		sim.order_ship(ship, star.id)
		while ship.alive:
			sim.tick()
		var colony := sim.economy.colonies[0]
		_check_near(roundf(colony.population / 50.0), 10.0 if danger == 0.0 else 5.0, "settlers landed")
		_check(captain.status == Officer.Status.COMMAND, "the captain isn't home yet")
		while not ship.gone:
			sim.tick()
		_check(captain.status == Officer.Status.IDLE and captain.ship < 0, "and comes home with the news")


func _test_battle_odds() -> void:
	# Wins and frigates lost in many battles between some frigates and raiders.
	var tally := func(frigates: int, raiders: int, tactics: int, limit: float) -> Vector2:
		var rng := SimRng.new(5)
		var result := Vector2.ZERO
		for n in 400:
			var battle := Battle.new()
			for i in frigates:
				var officer := Officer.new()
				officer.skills[Officer.Skill.TACTICS] = tactics
				battle.add_frigate(Ship.new(i, "F%d" % i, "frigate"), officer if tactics else null)
			for i in raiders:
				battle.add_raider(Battle.RAIDER_HULL, 2)
			battle.fight(rng, limit)
			result += Vector2(float(battle.is_won()), battle.ours(true).size()) / 400.0
			var last := battle.events.back() as Battle.Event
			_check(last.round_number <= Battle.MAX_ROUNDS and battle.reason != "", "battles end, for a reason")
			for unit in battle.units:
				_check(unit.hull >= 0.0 and (unit.hull > 0.0) != unit.destroyed, "a ship is lost or it isn't")
		return result
	_check(tally.call(1, 1, 3, 0.5).x > 0.75, "a frigate beats a raider")
	_check(tally.call(1, 2, 3, 0.5).x < 0.55, "but two are a match for it")
	_check(tally.call(2, 2, 3, 0.5).x > tally.call(1, 2, 3, 0.5).x + 0.3, "squadrons do far better")
	_check(tally.call(1, 2, 5, 0.5).x > tally.call(1, 2, 1, 0.5).x + 0.1, "good captains win more")
	_check(tally.call(1, 2, 5, 2.0).y < tally.call(1, 2, 1, 2.0).y - 0.1, "and lose fewer ships")
	_check(tally.call(1, 3, 2, 0.25).y < tally.call(1, 3, 2, 2.0).y - 0.3, "breaking off early saves ships")


# A campaign with one clan of a given size waiting at the jump limit of a star near Sol.
# Somewhere worth robbing, far from anything else, so that clans may grow big: see Demands.most_ships().
func _enrich(sim: Simulation) -> void:
	var far: StarSystem = sim.stars[0]
	for star in sim.stars:
		if star.main_body and star.rival < 0 and sim.hops[star.id] > sim.hops[far.id]:
			far = star
	sim.economy.found_colony(sim, far, far.main_body, 0.0).stage = Colony.Stage.SETTLEMENT


func _with_clan(count: int) -> Simulation:
	var sim := Simulation.new(42, "Middle")
	sim.roster.danger = 0.0
	var clan := sim.raiders[0]
	sim.raiders.assign([clan])
	clan.hulls.assign(range(count).map(func(_i: int) -> float: return Battle.RAIDER_HULL))
	clan.track.legs.assign([Leg.stay(sim.lanes[0][0], 1.0, 0.0, Leg.FOREVER)])
	return sim


func _place(ship: Ship, star_id: int) -> void:
	ship.track.legs.assign([Leg.stay(star_id, 0.0, 0.0, Leg.FOREVER)])


# Raiders and rivals learn where frigates keep watch only over months. This lets them
# know the frigates as placed, as if they had always been there.
func _seen(sim: Simulation) -> void:
	sim.watch.start(sim)


func _test_postures() -> void:
	for posture: Ship.Posture in Ship.Posture.values():
		var sim := _with_clan(1)
		var frigate := _ship_of(sim, "frigate")
		var star := sim.lanes[0][0]
		_place(frigate, star)
		sim.set_stance(frigate, posture, Ship.Withdraw.HALF)
		var defends := sim.combat.protects(sim, sim.raiders[0], star, 0)
		_check(defends, "a new order takes time to arrive")
		sim.raiders[0].fought = -1000
		sim.advance(20.0, false)
		sim.raiders[0].track.legs.assign([Leg.stay(star, 1.0, 0.0, Leg.FOREVER)])
		_check(frigate.posture == Ship.Posture.DEFENSIVE, "the courier is still on its way")
		sim.advance(200.0, false)
		_check(frigate.posture == posture and frigate.unconfirmed_orders() == 0, "posture arrives by courier")
		_check((sim.raiders[0].fought > 0) == (posture == Ship.Posture.AGGRESSIVE), "only the aggressive start fights")
		_check(Combat.defenders(sim, star, sim.now).is_empty() == (posture == Ship.Posture.PEACEFUL
				or frigate.damaged or not frigate.alive), "the peaceful don't defend anyone")
	# A hunt overrides a peaceful posture.
	var hunters := _with_clan(1)
	var hunter := _ship_of(hunters, "frigate")
	_place(hunter, hunters.lanes[0][0])
	hunter.posture = Ship.Posture.PEACEFUL
	_check(Combat.defenders(hunters, hunters.lanes[0][0], 0).is_empty(), "peaceful")
	hunter.hunting = true
	_check(Combat.defenders(hunters, hunters.lanes[0][0], 0).size() == 1, "but not on a hunt")
	# Orders about fighting don't cancel orders to go somewhere.
	var sim := _with_clan(1)
	var frigate := _ship_of(sim, "frigate")
	sim.order_ship(frigate, sim.lanes[0][1])
	sim.set_stance(frigate, Ship.Posture.AGGRESSIVE, Ship.Withdraw.NEVER)
	sim.advance(1.0, false)
	_check(frigate.arrival_star == sim.lanes[0][1] and frigate.withdraw == Ship.Withdraw.NEVER, "both orders count")


func _test_battle_news() -> void:
	var sim := _with_clan(3)
	var star := sim.lanes[0][0]
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	_place(frigate, star)
	sim.advance(50.0, false)
	frigate.withdraw = Ship.Withdraw.NEVER
	frigate.hull = 1.0
	captain.traits.clear()
	var battle: Battle
	# Fight until it is lost.
	for n in 60:
		frigate.hull = 1.0
		sim.raiders[0].hulls.assign([6.0, 6.0, 6.0])
		battle = sim.combat._fight(sim, sim.raiders[0], [frigate] as Array[Ship], 50, false)
		if not frigate.alive:
			break
		sim._reports.clear()
		frigate.damaged = false
		_place(frigate, star)
	_check(not frigate.alive and battle.outcome == Battle.Outcome.LOST, "lost against the odds")
	_check(not frigate.gone and captain.status == Officer.Status.COMMAND and sim.combat.battles.is_empty(),
			"nobody at home knows")
	var before := sim.government.confidence
	while not frigate.gone and sim.now < 400.0:
		sim.tick()
	_check(sim.now > 50.0 + sim.courier_delay(star, 0.0) - 1.0, "the news takes as long as a courier")
	_check(captain.status == Officer.Status.GONE and captain.killed, "the captain died with the ship")
	_check(sim.government.confidence == before - Combat.LOSS_COST, "the council takes it badly")
	_check(sim.combat.battles.size() == 1 and sim.log_entries[0].battle == battle, "the log leads to the replay")
	_check(sim.raiders[0].known_count == battle.raiders_left(), "and the survivors have been counted")


func _test_squadrons() -> void:
	var sim := _with_clan(1)
	sim.raiders[0].hulls.assign([0.5])
	var head := _ship_of(sim, "frigate")
	var mate := _add_ship(sim, "frigate")
	var third := _add_ship(sim, "frigate")
	sim.combat.join(sim, mate, head)
	sim.combat.join(sim, third, head)
	_check(Combat.squadron(sim, head).size() == 3, "three frigates together")
	_check(not Combat.can_join(sim, head, mate), "a leader can't follow")
	var there := sim.lanes[0][1]
	sim.order_ship(head, there)
	for day in 120:
		sim.advance(1.0, false)
		_check(_same(_state(head.track.state_at(sim.now)), _state(mate.track.state_at(sim.now))), "they move as one")
	sim.advance(300.0, false)
	_check(mate.track.state_at(sim.now).star == there, "and get there")
	_check(sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool:
			return "on station" in e.text).size() == 1, "one report for all")
	_check(not Combat.can_join(sim, third, head), "squadrons form at Sol only")

	# The leader is lost: the next in line takes over, and headquarters hears later.
	head.hull = 0.01
	mate.station = -1
	var battle := Battle.new()
	battle.star = sim.stars[there]
	battle.clan = sim.raiders[0]
	for ship: Ship in [head, mate, third]:
		battle.add_frigate(ship, sim.roster.captain_of(ship))
		battle.leaders_before[ship.id] = ship.leader
	battle.units[0].destroyed = true
	battle.units[0].hull = 0.0
	sim.combat._apply_damage(sim, battle, floori(sim.now))
	for ship: Ship in [head, mate, third]:
		battle.leaders_after[ship.id] = ship.leader
	_check(mate.leader < 0 and third.leader == mate.id and mate.station == there, "the next frigate takes over")
	_check(mate.ordered_leader == head.id, "headquarters doesn't know yet")
	# An order to the old leader reaches whoever leads now.
	sim.order_ship(head, 0)
	sim.combat.heard(sim, battle, sim.now)
	_check(head.gone and mate.ordered_leader < 0 and third.ordered_leader == mate.id, "now it does")
	sim.advance(400.0, false)
	_check(Roster.is_at_sol(sim, mate) and Roster.is_at_sol(sim, third), "the squadron came home")
	sim.order_ship(third, there)
	sim.advance(1.0, false)
	_check(third.leader < 0 and third.ordered_leader < 0 and mate.track.state_at(sim.now).kind == Leg.Kind.STAY,
			"a frigate with orders of its own leaves the squadron")
	sim.combat.join(sim, third, mate)
	_check(third.leader < 0, "and can't rejoin on the way out")


func _test_repairs() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var head := _ship_of(sim, "frigate")
	var mate := _add_ship(sim, "frigate")
	sim.combat.join(sim, mate, head)
	var there := sim.lanes[0][0]
	sim.order_ship(head, there)
	sim.advance(300.0, false)
	var battle := Battle.new()
	for ship: Ship in [head, mate]:
		battle.add_frigate(ship, sim.roster.captain_of(ship))
	battle.units[0].hull = 2.0
	sim.combat._apply_damage(sim, battle, floori(sim.now))
	_check(head.damaged and head.leader == mate.id and mate.leader < 0, "a battered leader hands over")
	sim.advance(1.0, false)
	_check(head.track.state_at(sim.now).kind == Leg.Kind.CROSS
			and mate.track.state_at(sim.now).kind == Leg.Kind.STAY, "and goes home alone")
	sim.advance(600.0, false)
	_check(head.hull == Battle.FRIGATE_HULL and not head.damaged, "repaired at Sol")
	_check(_same(_state(head.track.state_at(sim.now)), _state(mate.track.state_at(sim.now))), "then back with the others")

	# A lone guard returns to its post.
	sim = _with_clan(1)
	sim.raiders.clear()
	head = _ship_of(sim, "frigate")
	sim.order_ship(head, there)
	sim.advance(300.0, false)
	battle = Battle.new()
	battle.add_frigate(head, sim.roster.captain_of(head))
	battle.units[0].hull = 2.0
	sim.combat._apply_damage(sim, battle, floori(sim.now))
	sim.advance(600.0, false)
	_check(head.track.state_at(sim.now).star == there and head.hull == Battle.FRIGATE_HULL, "a guard goes back to its post")


# A battle that leaves a frigate with some of its hull.
func _battered(sim: Simulation, ship: Ship, hull: float) -> Battle:
	var battle := Battle.new()
	battle.star = sim.stars[ship.track.state_at(sim.now).star]
	battle.clan = sim.raiders[0]
	battle.day = floori(sim.now)
	battle.add_frigate(ship, sim.roster.captain_of(ship))
	battle.add_raider(Battle.RAIDER_HULL, 2)
	battle.units[0].hull = hull
	sim.combat._apply_damage(sim, battle, floori(sim.now))
	battle.text = "A battle."
	return battle


func _test_damage_requests() -> void:
	_check(is_equal_approx(Battle.firepower(5.0, 10.0), 0.85), "half a hull, 15% less firepower")
	var sim := _with_clan(1)
	var star := sim.lanes[0][0]
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	captain.traits.assign([Officer.Trait.AMBITIOUS])
	_check(sim.combat.asks_home_at(captain) == Combat.ASK_HOME, "most captains ask at half")
	captain.traits.assign([Officer.Trait.BY_THE_BOOK])
	_check(sim.combat.asks_home_at(captain) == Combat.ASK_HOME_BY_THE_BOOK, "by the book, sooner")
	captain.traits.assign([Officer.Trait.BOLD])
	_check(sim.combat.asks_home_at(captain) == Combat.ASK_HOME_BOLD, "bold, later")
	captain.traits.assign([Officer.Trait.AMBITIOUS])

	sim.order_ship(frigate, star)
	sim.advance(300.0, false)
	var battle := _battered(sim, frigate, 6.0)
	_check(not frigate.asked and not frigate.damaged, "light damage: carry on")
	battle = _battered(sim, frigate, 4.0)
	_check(frigate.asked and not frigate.damaged and battle.units[0].asks_home, "heavier: ask to come home")
	_check("asks to bring" in sim.combat.describe(sim, battle), "and says so")
	_check(not frigate.request_known, "headquarters doesn't know yet")
	sim.combat.heard(sim, battle, sim.now)
	_check(frigate.request_known and frigate.known_hull == 4.0, "now it does")

	# Refused: the captain minds, and asks again only after more damage.
	var before := captain.relationship
	sim.carry_on(frigate)
	_check(captain.relationship == before - Combat.REFUSAL_FEELING and frigate.refused and not frigate.request_known,
			"a refusal hurts")
	sim.advance(200.0, false)
	_check(not frigate.asked and frigate.track.state_at(sim.now).star == star, "it carries on")
	_battered(sim, frigate, 3.5)
	_check(not frigate.asked, "a little more damage doesn't change its mind")
	battle = _battered(sim, frigate, 2.6)
	_check(frigate.asked, "a lot more does")
	sim.combat.heard(sim, battle, sim.now)

	# Other orders refuse a request too.
	before = captain.relationship
	sim.order_ship(frigate, sim.lanes[0][1])
	_check(not frigate.request_known and captain.relationship == before - Combat.REFUSAL_FEELING,
			"sending it elsewhere is a refusal")
	sim.advance(200.0, false)

	# Approved: home, repaired over weeks and for money, then back to its post.
	sim.combat.heard(sim, _battered(sim, frigate, 4.0), sim.now)
	frigate.request_known = true
	sim.send_home(frigate)
	_check(frigate.damage_known and not sim.can_send_home(frigate), "on its way home")
	var spent := sim.economy.spent_on_repairs
	var docked := -1.0
	var until := sim.now + 600.0
	while sim.now < until and (docked < 0.0 or frigate.hull < Ship.FULL_HULL):
		sim.advance(1.0, false)
		if docked < 0.0 and Roster.is_at_sol(sim, frigate):
			docked = sim.now
			_check(frigate.hull < Ship.FULL_HULL, "not repaired on arrival")
	var took := sim.now - docked
	_check(took > 15.0 and took < 35.0, "repairs take weeks: %d days" % took)
	_check(is_equal_approx(sim.economy.spent_on_repairs - spent, 0.6 * 6.0 * Economy.REPAIR_COST_SHARE), "and cost money")
	_check(not frigate.damaged and not frigate.refused, "repaired")
	sim.advance(300.0, false)
	_check(frigate.track.state_at(sim.now).star == sim.lanes[0][1], "and back at its post")

	# The yard is slower when home struggles, and stops without money.
	var rate := sim.economy.repair_rate(frigate)
	sim.economy.condition = Economy.Condition.STRAINED
	_check(sim.economy.repair_rate(frigate) < rate, "Strained, slower")
	sim.economy.condition = Economy.Condition.SHORTAGES
	_check(sim.economy.repair_rate(frigate) < rate * 0.6, "Shortages, slower still")
	sim.economy.condition = Economy.Condition.STABLE
	var survey := _ship_of(sim, "survey")
	survey.hull = 5.0
	sim.economy.om_funds = 0.0
	sim.economy.funds = 10.0
	sim.advance(5.0, false)
	_check(survey.hull == 5.0 and survey.repair_stalled, "no O&M money, no repairs, whatever is left to build with")

	# Badly damaged ships come home whatever their orders.
	sim = _with_clan(1)
	frigate = _ship_of(sim, "frigate")
	_battered(sim, frigate, 2.0)
	_check(frigate.damaged and not frigate.asked, "below a quarter, home")

	# Without an answer, a captain may come home anyway.
	sim = _with_clan(1)
	frigate = _ship_of(sim, "frigate")
	sim.order_ship(frigate, star)
	sim.advance(300.0, false)
	sim.roster.captain_of(frigate).traits.assign([Officer.Trait.MAVERICK])
	_battered(sim, frigate, 4.0)
	_check(frigate.asked, "asked")
	sim.advance(400.0, false)
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return "had no answer" in e.text),
			"gave up waiting and came home")

	# A ship lost after a refusal costs twice as much.
	for refused: bool in [false, true]:
		sim = _with_clan(1)
		frigate = _ship_of(sim, "frigate")
		frigate.refused = refused
		battle = _battered(sim, frigate, 4.0)
		battle.units[0].destroyed = true
		battle.units[0].hull = 0.0
		var confidence := sim.government.confidence
		sim.combat.heard(sim, battle, sim.now)
		_check(confidence - sim.government.confidence == Combat.LOSS_COST * (2.0 if refused else 1.0),
				"the price of a refused request")

	# Hunters hear when a clan is hurt.
	sim = _with_clan(2)
	frigate = _ship_of(sim, "frigate")
	battle = _battered(sim, frigate, 8.0)
	battle.units[1].hull = 1.0
	battle.add_raider(2.0, 2)
	battle.outcome = Battle.Outcome.DROVE_OFF
	sim.combat.heard(sim, battle, sim.now)
	_check(sim.raiders[0].known_damaged and battle.raiders_damaged(), "a wounded clan")


func _test_field_repairs() -> void:
	var sim := _with_colonies(1)
	var colony := sim.economy.colonies[0]
	var here := colony.star.id
	_check(not sim.economy.has_yard(here) and sim.nearest_yard(here) == 0, "an outpost has no yard")
	colony.population = Colony.STAGE_POPULATION[Colony.Stage.COLONY]
	sim.advance(3.0, false)
	_check(colony.stage == Colony.Stage.COLONY and sim.economy.has_yard(here), "a colony has one")
	_check(not sim.is_known_yard(here), "headquarters hears of it later")
	sim.advance(sim.courier_delay(here, 0.0) + 10.0, false)
	_check(sim.is_known_yard(here) and sim.nearest_yard(here, true) == here, "now it knows")
	var clan := Raider.new()
	clan.hulls.assign([Battle.RAIDER_HULL])
	clan.track.legs.assign([Leg.stay(here, 1.0, 0.0, Leg.FOREVER)])
	sim.raiders.assign([clan])
	sim.combat.boldness = 0.0

	# Badly damaged at the colony: repaired where it is.
	var frigate := _ship_of(sim, "frigate")
	sim.order_ship(frigate, here)
	sim.advance(400.0, false)
	_check(frigate.track.state_at(sim.now).star == here, "on guard at the colony")
	_check(not sim.can_send_home(frigate) or frigate.known_hull >= Ship.FULL_HULL, "nothing to send home")
	sim.combat.heard(sim, _battered(sim, frigate, 2.0), sim.now)
	_check(frigate.damaged and frigate.yard == here and frigate.ordered_star == here, "repaired at the colony")
	var field := sim.economy.repair_rate(frigate, here)
	_check(is_equal_approx(field, sim.economy.repair_rate(frigate, 0) * Economy.FIELD_YARD_SPEED), "more slowly than Sol")
	var start := sim.now
	while frigate.damaged and sim.now < start + 200.0:
		sim.advance(1.0, false)
	_check(not frigate.damaged and frigate.hull == Ship.FULL_HULL, "repaired")
	# 80% of the hull at 60% of Sol's speed.
	_check(sim.now - start > 45.0 and sim.now - start < 60.0, "in about 53 days: %d" % (sim.now - start))
	_check(frigate.track.state_at(sim.now).star == here, "without leaving")
	_check(frigate.damage_known, "the news is still on its way")
	sim.advance(sim.courier_delay(here, 0.0) + 2.0, false)
	_check(not frigate.damage_known and frigate.known_hull == Ship.FULL_HULL, "and then arrives")

	# A guard at a colony with a yard is patched up between fights.
	frigate.hull = 8.0
	sim.advance(15.0, false)
	_check(frigate.hull == Ship.FULL_HULL and frigate.track.state_at(sim.now).star == here, "topped up on station")

	# A ship nearer the colony than Sol goes there.
	var beyond := -1
	for star in sim.stars:
		if star.id != here and sim.jumps(star.id, here) < sim.jumps(star.id, 0):
			beyond = star.id
	_check(beyond >= 0, "there is a system closer to the colony")
	var other := _add_ship(sim, "frigate")
	var officer := sim.roster._new_officer(Officer.Skill.TACTICS)
	sim.roster._enlist(officer)
	sim.roster._take_command(officer, other, sim.now)
	_place(other, beyond)
	_battered(sim, other, 2.0)
	_check(other.yard == here, "goes to the nearer yard")
	sim.advance(400.0, false)
	_check(not other.damaged and other.track.state_at(sim.now).star == here, "and is repaired there")

	# Without a captain it goes to Sol, where one can be put aboard.
	var alone := _add_ship(sim, "frigate")
	_place(alone, beyond)
	_check(alone.captain < 0, "no captain")
	_battered(sim, alone, 2.0)
	_check(alone.yard == 0, "goes to Sol")
	alone.known_hull = 4.0
	alone.damage_known = false
	_check(sim.yard_for(alone, beyond, true) == 0, "headquarters sends it there too")


func _test_convoy_changes_hands() -> void:
	var sim := _with_colonies(1)
	var place := sim.economy.colonies[0].star.id
	var head := _ship_of(sim, "frigate")
	var mate := _add_ship(sim, "frigate")
	var cargo_transport := _ship_of(sim, "cargo")
	sim.combat.join(sim, mate, head)
	sim.freight.assign(sim, cargo_transport, 0, place)
	sim.freight.set_escort(sim, cargo_transport, head)
	_check(not sim.freight.can_escort(sim, mate, cargo_transport), "only a leader can be given a convoy")
	sim.advance(400.0, false)
	_check(mate.track.state_at(sim.now).star == head.track.state_at(sim.now).star, "the whole squadron escorts")
	sim.combat._hand_over(sim, head, mate)
	sim.combat._hand_over_known(sim, head, mate)
	_check(cargo_transport.duty.escort == mate.id and cargo_transport.ordered_duty.escort == mate.id, "the convoy follows the new leader")
	var brought := sim.economy.total_delivered
	sim.advance(1500.0, false)
	_check(sim.economy.total_delivered > brought and mate.duty != null, "and supplies keep moving")


func _test_hunting() -> void:
	var beaten := 0
	var left_alone := 0
	for seed_value in 16:
		for hunting: bool in [true, false] if seed_value < 8 else [true]:
			var sim := Simulation.new(seed_value, "Middle")
			sim.roster.danger = 0.0
			var head := _ship_of(sim, "frigate")
			for i in 2:
				sim.combat.join(sim, _add_ship(sim, "frigate"), head)
			if hunting:
				sim.set_hunting(head, true)
				_check(head.ordered_hunting and not sim.economy.can_lay_up(sim, head), "hunting")
			for ship in sim.ships:
				sim.set_exploring(ship, true)
			sim.advance(365.0 * 6, false)
			if hunting:
				beaten += sim.combat.clans_beaten(0.0, INF)
			else:
				left_alone += sim.combat.clans_beaten(0.0, INF)
	_check(left_alone == 0, "nobody destroys raiders by accident")
	# Hunters won't chase a clan into a rival's space, so a clan that keeps behind one is safe.
	_check(beaten >= 4, "hunters find and destroy clans: %d of 32" % beaten)

	# Hunters stop when told, and wait at Sol when there is nothing to find.
	var sim := _with_clan(1)
	sim.raiders.clear()
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	sim.set_hunting(frigate, true)
	sim.advance(150.0, false)
	_check(frigate.track.state_at(sim.now).star != 0, "waiting for word")
	sim.advance(400.0, false)
	_check(Roster.is_at_sol(sim, frigate) and frigate.hunting and frigate.ordered_hunting, "no news brings them home")
	var clan := Raider.new()
	clan.hulls.assign([6.0])
	clan.track.legs.assign([Leg.stay(sim.lanes[0][1], 1.0, 0.0, Leg.FOREVER)])
	clan.sighted(sim.lanes[0][0], floori(sim.now), sim.now, 1)
	sim.raiders.assign([clan])
	sim.advance(110.0, false)
	_check(frigate.track.state_at(sim.now).star == sim.lanes[0][0], "and a new sighting sends them out again")
	sim = _with_clan(1)
	frigate = _ship_of(sim, "frigate")
	sim.raiders[0].sighted(sim.lanes[0][0], 1, 0.0, 1)
	sim.combat.boldness = 0.0
	sim.raiders[0].track.legs.assign([Leg.stay(sim.lanes[0][1], 1.0, 0.0, Leg.FOREVER)])
	sim.set_hunting(frigate, true)
	sim.advance(110.0, false)
	var state := frigate.track.state_at(sim.now)
	_check(state.star == sim.lanes[0][0] and state.f == 1.0, "it goes to the jump limit where they were seen")
	frigate.hunting_since = -1000.0
	sim.advance(30.0, false)
	_check(frigate.track.state_at(sim.now).star == state.star, "and stays a while, however long the trip was")
	sim.set_hunting(frigate, false)
	sim.advance(300.0, false)
	_check(not frigate.hunting and frigate.track.state_at(sim.now).f == 0.0, "and then into orbit when called off")


func _test_clans_come_back() -> void:
	var sim := _with_colonies(1)
	var eco := sim.economy
	var count := sim.raiders.size()
	eco._attract_raiders(sim, 182)
	_check(sim.raiders.size() == count + 1 and not sim.raiders.back().hulls.is_empty(), "a colony attracts raiders")
	sim.raiders[0].destroyed = true
	sim.raiders[0].fought = 190
	eco._attract_raiders(sim, 547)
	_check(sim.raiders.size() == count + 1, "but none for a year after a clan is destroyed")
	eco._attract_raiders(sim, 912)
	_check(sim.raiders.size() == count + 2, "then they are back")
	var names := {}
	for raider in sim.raiders:
		names[raider.name] = true
	_check(names.size() == sim.raiders.size(), "names aren't reused")

	var mandate := Mandate.new(Mandate.Kind.DESTROY_CLAN)
	mandate.start(sim)
	mandate.check(sim, false)
	_check(mandate.state == Mandate.State.OPEN, "a clan is still wanted")
	var battle := Battle.new()
	battle.clan = sim.raiders[1]
	battle.star = sim.stars[0]
	sim.combat.heard(sim, battle, sim.now)
	mandate.check(sim, false)
	_check(mandate.state == Mandate.State.MET and not sim.raiders[1].is_known(), "and now it isn't")


func _test_forecast() -> void:
	var sim := Simulation.new(42, "Middle")
	var frigate := _ship_of(sim, "frigate")
	var one := sim.combat.forecast(sim, [frigate] as Array[Ship], 1)
	var three := sim.combat.forecast(sim, [frigate] as Array[Ship], 3)
	_check(one.x > 0.6 and three.x < 0.2 and three.y > one.y, "more raiders are worse")
	_check(sim.combat.forecast(sim, [frigate, _add_ship(sim, "frigate")] as Array[Ship], 3).x > three.x, "help helps")
	var plain := _run_wars(false)
	_check(plain == _run_wars(false), "the same seed gives the same wars")
	_check(plain == _run_wars(true), "and looking at forecasts changes nothing")


func _run_wars(with_forecasts: bool) -> Array:
	var sim := _with_colonies(2)
	sim.add_raider(0.0, SimRng.new(3))
	sim.combat.fit_out(sim, sim.raiders[0])
	for i in 2:
		sim.freight.assign(sim, _add_ship(sim, "cargo"), 0, sim.economy.colonies[i].star.id)
	sim.set_hunting(_ship_of(sim, "frigate"), true)
	for year in 8:
		sim.advance(365.0, false)
		if with_forecasts:
			sim.combat.forecast(sim, [_ship_of(sim, "frigate")] as Array[Ship], 2)
	return sim.log_entries.map(func(e: Simulation.LogEntry) -> String: return e.text)


func _test_waiting_ashore() -> void:
	var sim := Simulation.new(42, "Middle")
	var officer := _strand(sim, sim.ships[1])
	officer.traits.assign([Officer.Trait.CAUTIOUS])
	officer.relationship = 50.0
	sim.advance(360.0, false)
	_check(not officer.restless and officer.relationship >= 48.0, "patient for a year")
	sim.advance(25.0, false)
	_check(officer.restless, "then restless, with a warning")
	var warned := false
	while officer.status == Officer.Status.IDLE and sim.now < 2000.0:
		sim.advance(5.0, false)
		warned = warned or sim.log_entries.any(func(e: Simulation.LogEntry) -> bool:
			return "thinking of resigning" in e.text)
	_check(officer.status == Officer.Status.GONE and warned, "resigns after a second warning")
	_check(sim.now > 500.0, "but not at once: day %d" % roundi(sim.now))

	officer = Officer.new()
	var patient := officer.patience()
	officer.traits.assign([Officer.Trait.AMBITIOUS])
	_check(officer.patience() < patient, "the ambitious tire sooner")


func _test_training_and_promotion() -> void:
	var sim := Simulation.new(42, "Middle")
	var roster := sim.roster
	var officer := _strand(sim, sim.ships[1])
	officer.skills[Officer.Skill.TACTICS] = 2
	roster.train(sim, officer, Officer.Skill.TACTICS)
	_check(not roster.can_assign(sim, officer, sim.ships[1]), "no recall from a course")
	sim.advance(180.0, false)
	_check(officer.status == Officer.Status.TRAINING and officer.skills[0] == 2, "still studying just before six months")
	sim.advance(4.0, false)
	_check(officer.status == Officer.Status.IDLE and officer.skills[0] == 3, "six months later, better at it")
	_check(not officer.restless, "and not restless yet")
	roster.train(sim, officer, Officer.Skill.TACTICS)
	sim.advance(184.0, false)
	_check(officer.skills[0] == 4 and not officer.can_train(), "two courses at most")
	sim.advance(734.0 - sim.now, false)

	var captain := roster.officers[0]
	_check(captain.years_in_command == 2 and captain.traits_known == captain.traits.size(), "service shows their traits")
	_check(roster.promotion_bar(sim, captain) == "Needs a course", "two years in command aren't enough: %s" % roster.promotion_bar(sim, captain))
	captain.courses = 1
	_check(roster.promotion_bar(sim, captain) == "", "with a course they are, for Commander")
	var before := captain.relationship
	roster.promote(sim, captain)
	_check(captain.rank == Officer.Rank.COMMANDER and captain.relationship > before, "promotion pleases")
	_check(captain.courses == 0 and roster.promotion_bar(sim, captain) == "Needs 2.0 years more in command and a course",
			"each rank asks for both again: %s" % roster.promotion_bar(sim, captain))
	captain.age = Officer.RETIREMENT_AGE
	sim.advance(11.0, false)
	_check(captain.status == Officer.Status.GONE and sim.ships[0].captain < 0, "the old retire")


func _test_tours() -> void:
	var sim := Simulation.new(42, "Middle")
	var roster := sim.roster
	var starts := roster.serving().map(func(o: Officer) -> float: return o.took_command)
	_check(starts == [0.0, -120.0, -240.0, -360.0], "the first tours don't all end together: %s" % [starts])
	_check(roster.officers.all(func(o: Officer) -> bool: return o.command_days(100.0) == 100.0),
			"but time before the game began doesn't count toward promotion")
	# The third officer's tour, with the ship kept at Sol.
	var officer := roster.officers[3]
	var ship := sim.ships[officer.ship]
	officer.rank = Officer.Rank.LT_COMMANDER
	var ends := ceili(officer.tour_end())
	for day in range(ends - 200, ends + 130):
		officer.relationship = 50.0 if day <= ends else officer.relationship
		roster._watch_tours(sim, day)
	_check(officer.relationship == 50.0 - 2.0 * Roster.OVERDUE_FEELING, "past it, they mind every 60 days: %s" % officer.relationship)
	officer.rank = Officer.Rank.COMMODORE
	roster._watch_tours(sim, ends + 180)
	_check(officer.relationship == 44.0 and not officer.is_overdue(ends + 180.0), "a Commodore doesn't")
	officer.rank = Officer.Rank.LT_COMMANDER
	var words := sim._reports.filter(func(r: Simulation.Report) -> bool:
		return r.text.begins_with("TOURS:") and r.text.contains(officer.name))
	_check(words.size() == 2 and words[0].arrives == ends - Roster.TOUR_NOTICE and words[1].arrives == ends,
			"one notice, and one word when it is over")
	# On the way home nobody is to blame.
	var kestrel := sim.ships[0]
	sim.order_ship(kestrel, sim.lanes[0][0])
	sim.advance(8.0, false)
	kestrel.ordered_star = 0
	var captain := roster.captain_of(kestrel)
	captain.relationship = 50.0
	roster._watch_tours(sim, ceili(captain.tour_end()) + 60)
	_check(captain.relationship == 50.0, "nor does one on the way home")

	# Ending a tour, early and after two years.
	var others := func() -> Array: return roster.serving().filter(func(o: Officer) -> bool: return o != officer).map(
			func(o: Officer) -> float: return o.relationship)
	officer.took_command = sim.now - 1.9 * Economy.YEAR
	_check(not officer.has_served_tour(sim.now), "not quite two years")
	officer.took_command = sim.now - 2.1 * Economy.YEAR
	officer.relationship = 50.0
	var was: Array = others.call()
	roster.relieve(sim, officer)
	_check(officer.status == Officer.Status.IDLE and officer.relationship == 50.0 and others.call() == was,
			"after two years nobody minds")
	_check(sim.log_entries[0].text.contains("ends a tour of 2.1 years"), "and the log says so: %s" % sim.log_entries[0].text)
	roster.assign(sim, officer, ship)
	officer.took_command = sim.now - 2.1 * Economy.YEAR
	roster.recruit(sim, roster.candidates[0])
	roster.assign(sim, roster.officers.back(), ship)
	_check(officer.status == Officer.Status.IDLE and officer.relationship == 50.0, "nor when someone else takes over")
	# Passed over: only by those who qualified as well.
	var rivals := [roster.officers[0], officer]
	for one: Officer in rivals:
		one.rank = Officer.Rank.LT_COMMANDER
		one.record.clear()
		one.took_command = sim.now
		one.relationship = 50.0
		one.years_in_command = 5
		one.courses = 0
	rivals[1].years_in_command = 1
	var past := Officer.Posting.new()
	past.to = sim.now
	past.from = sim.now - 800.0
	for one: Officer in rivals:
		one.promoted = past.from
		one.record.append(past)
	rivals[1].courses = 1
	roster.promote(sim, rivals[1])
	_check(rivals[1].rank == Officer.Rank.COMMANDER and rivals[0].relationship == 50.0, "nobody is passed over without a course")
	rivals[1].rank = Officer.Rank.LT_COMMANDER
	rivals[1].promoted = past.from
	for one: Officer in rivals:
		one.courses = 1
	roster.promote(sim, rivals[1])
	_check(rivals[0].relationship == 45.0, "with one, they mind")
	await _test_tour_mark()


# A ship's card says when its captain is due to rotate, whether the card is open or not.
func _test_tour_mark() -> void:
	var sim := Simulation.new(42, "Middle")
	var ship := sim.ships[0]
	var captain := sim.roster.captain_of(ship)
	captain.rank = Officer.Rank.LT_COMMANDER
	var card := ShipCard.new()
	var shown := func(days_left: float) -> String:
		captain.took_command = sim.now - Roster.TOUR_YEARS * Economy.YEAR + days_left
		card.show_ship(sim, ship)
		return card._tour._label.text if card._tour.visible else ""
	for open: bool in [false, true]:
		card.selected = open
		_check(shown.call(Roster.TOUR_NOTICE + 1.0) == "", "no mark before the staff give notice")
		_check(shown.call(120.0) == "CO's tour ends in 120 days" and not card._tour._over, "then the days left")
		_check(shown.call(-1.0) == "Tour over: change CO now" and card._tour._over, "and once it is over, that they can go")
		captain.rank = Officer.Rank.COMMODORE
		_check(shown.call(-1.0) == "", "but not for a Commodore")
		captain.rank = Officer.Rank.LT_COMMANDER
	sim.order_ship(ship, sim.lanes[0][0])
	sim.advance(8.0, false)
	_check(shown.call(-1.0) == "Tour over: change CO at Sol", "away from Sol, it says where")
	ship.captain = -1
	_check(shown.call(-1.0) == "", "and it goes with the captain")
	card.free()
	await _test_tour_warning()


# The order form warns before a captain whose tour is over is sent out from Sol again.
func _test_tour_warning() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var panel: SystemPanel = main._system
	var ship: Ship = _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(ship)
	var target: int = sim.lanes[0][0]
	var show := func(days_left: float) -> void:
		captain.took_command = sim.now - Roster.TOUR_YEARS * Economy.YEAR + days_left
		panel._show_order_form(sim, sim.stars[target], ship, null)
	captain.rank = Officer.Rank.COMMANDER
	var plan := sim.estimate(ship, target)
	var trip := (plan.arrival_day - sim.now) * 2.0
	show.call(trip + 1.0)
	_check(not panel._warning.visible and panel._send.text.begins_with("Send " + ship.name), "no warning if they can be back in time")
	show.call(trip - 1.0)
	_check(panel._warning.visible and panel._warning.text.contains("ends in %d days, before they could be back" % ceili(trip - 1.0))
			and panel._warning.text.contains("Day %d" % roundi(sim.now + trip)), "a note if their tour ends before that")
	_check(panel._send.text.begins_with("Send " + ship.name) and panel._send.theme_type_variation == "Primary", "with the usual button")
	var settler := _ship_of(sim, "colony")
	sim.roster.captain_of(settler).took_command = sim.now - Roster.TOUR_YEARS * Economy.YEAR + 5.0
	panel._show_order_form(sim, sim.stars[target], settler, null)
	_check(not panel._warning.visible, "but not for a colony ship, which doesn't come back")
	show.call(-5.0)
	_check(panel._warning.visible and panel._warning.text.contains(captain.name) and panel._warning.text.contains("Nobody is waiting")
			and panel._send.text == "Send with the same CO" and not panel._send.disabled, "a warning once it is over, but the ship can go")
	sim.roster.recruit(sim, sim.roster.candidates[0])
	show.call(-5.0)
	_check(panel._warning.text.contains("Waiting at Sol: " + sim.roster.idle()[0].name), "with who could take over")
	var lead := _add_ship(sim, "frigate")
	lead.captain = sim.roster.idle()[0].id
	sim.roster.idle()[0].ship = lead.id
	ship.ordered_leader = lead.id
	panel._show_order_form(sim, sim.stars[target], lead, null)
	_check(panel._warning.visible and panel._warning.text.contains(ship.name), "a captain sailing with the ship counts too")
	ship.ordered_leader = -1
	sim.order_ship(ship, target)
	sim.advance(8.0, false)
	show.call(-5.0)
	_check(not panel._warning.visible, "away from Sol there is nothing to change")
	# The quick way home, whichever system is picked.
	main._selected_ship = ship.id
	panel._show_order_form(sim, sim.stars[target], ship, null)
	_check(panel._return.visible and not panel._return.disabled and panel._return.text == "Return to Sol", "a ship away from Sol can be called back")
	_check(panel._return.get_index() == panel._send.get_index() + 1, "just below the button that sends it")
	panel._show_order_form(sim, sim.stars[0], ship, null)
	_check(not panel._return.visible, "with Sol picked, the button above does it")
	main._selected_star = target
	panel._return.pressed.emit()
	_check(ship.ordered_star == 0 and ship.orders.back().dest == 0, "one press orders it to Sol, not to the system picked")
	_check(panel._return.visible and panel._return.disabled and panel._return.text == "Already returning to Sol", "and once is enough")
	ship.ordered_star = target
	ship.request_known = true
	panel._show_order_form(sim, sim.stars[target], ship, null)
	_check(not panel._return.visible, "a request to come home for repairs is answered on the card")
	ship.request_known = false
	panel._show_order_form(sim, sim.stars[target], _ship_of(sim, "survey"), null)
	_check(not panel._return.visible, "a ship at Sol has nowhere to return from")
	# The orders given on the ship's card.
	var other := Simulation.new(42, "Middle")
	var card := ShipCard.new()
	card.selected = true
	var patrol := PatrolPlan.new()
	for role: String in ["survey", "frigate"]:
		var one := _ship_of(other, role)
		var aboard := other.roster.captain_of(one)
		aboard.rank = Officer.Rank.COMMANDER
		if role == "frigate":
			one.patrol_draft.assign([other.lanes[0][0], other.lanes[0][1], other.lanes[0][2]])
		var buttons: Array = [card._explore] if role == "survey" else [card._hunt, patrol._send]
		for over: bool in [false, true, false]:
			aboard.took_command = -Roster.TOUR_YEARS * Economy.YEAR + (-5.0 if over else 5.0)
			card.show_ship(other, one)
			patrol.show_plan(other, one, null)
			for button: Button in buttons:
				_check(button.visible and button.text.contains("same CO") == over and button.tooltip_text.contains(aboard.name) == over
						and (button.theme_type_variation == "Danger") == over, "%s warns only once the tour is over: %s" % [role, button.text])
		aboard.took_command = -2000.0
		one.captain = -1
		card.show_ship(other, one)
		patrol.show_plan(other, one, null)
		_check(buttons.all(func(b: Button) -> bool: return b.text.contains("without a CO")), "no captain at all is the graver warning")
	card.free()
	patrol.free()
	main.queue_free()
	await process_frame


func _test_learning_in_command() -> void:
	var sim := Simulation.new(42, "Middle")
	var roster := sim.roster
	var frigate := _ship_of(sim, "frigate")
	var officer := roster.captain_of(frigate)
	officer.skills.assign([1, 4, 1, 1, 1])
	_check(officer.next_skill("frigate") == Officer.Skill.TACTICS and officer.learning_left("frigate") == 182, "a beginner needs six months")
	var levels := {}
	for day in range(1, 365 * 13):
		roster._learn(sim, day)
		var level: int = officer.skills[Officer.Skill.TACTICS]
		if not levels.has(level):
			levels[level] = day
	_check(levels == {1: 1, 2: 182, 3: 182 + 365, 4: 182 + 365 + 548, 5: 182 + 365 + 548 * 2}, "then a year and a year and a half: %s" % [levels])
	_check(officer.skills[Officer.Skill.LOGISTICS] == 5, "after the main skill comes the second")
	_check(officer.next_skill("frigate") == -1 and officer.learning_left("frigate") == 0, "until there is no more to learn")
	# A different kind of ship teaches something else, from the start.
	officer.skills.assign([1, 1, 1, 1, 1])
	officer.learned = 0.0
	for day in 100:
		roster._learn(sim, day)
	_check(officer.learning_left("frigate") == 82 and officer.learning_left("survey") == 182, "progress is in one skill")
	roster.relieve(sim, officer)
	roster._learn(sim, 101)
	_check(officer.learned == 100.0, "and none is made ashore")
	_check(_reports_with(sim, "has improved in tactics, to 2") == 1, "headquarters says so")


func _test_untrained_captain() -> void:
	var sim := Simulation.new(42, "Middle")
	var roster := sim.roster
	var frigate := _ship_of(sim, "frigate")
	var captain := roster.captain_of(frigate)
	var issues := func() -> Array:
		var report := Readiness.Report.new()
		report.day = 91
		sim.readiness._find_problems(sim, report)
		for issue in report.issues:
			sim.readiness._plan_fix(sim, issue, 91)
		return report.issues.filter(func(i: Readiness.Issue) -> bool: return i.kind == Readiness.Problem.UNTRAINED and i.ship == frigate.id)
	captain.skills[Officer.Skill.TACTICS] = 2
	_check(issues.call().is_empty(), "a captain with some training is no problem")
	captain.skills[Officer.Skill.TACTICS] = 1
	for other in roster.serving():
		if other != captain:
			other.skills.assign([1, 1, 1, 1, 1])
	var issue: Readiness.Issue = issues.call()[0]
	_check(issue.text.contains(frigate.name) and issue.text.contains("Tactics 1") and issue.cause.contains("A course in tactics"),
			"a beginner is, and a course is the last resort: %s %s" % [issue.text, issue.cause])
	_check(issue.estimate > Roster.COURSE_DAYS and issue.estimate <= 370, "which takes a while: %d" % issue.estimate)
	# A captain who would do as well on the other's ship.
	var survey := _ship_of(sim, "survey")
	var other := roster.captain_of(survey)
	other.skills.assign([3, 1, 1, 2, 1])
	captain.skills[Officer.Skill.EXPLORATION] = 1
	_check(issues.call()[0].cause.contains("A course"), "no exchange that leaves the other ship worse off")
	captain.skills[Officer.Skill.EXPLORATION] = 2
	_check(issues.call()[0].cause.contains("exchange with %s" % other.titled_name()), "but a fair one: %s" % issues.call()[0].cause)
	roster.recruit(sim, roster.candidates[0])
	var fresh: Officer = roster.officers.back()
	fresh.skills[Officer.Skill.TACTICS] = 2
	issue = issues.call()[0]
	_check(issue.cause.contains(fresh.name) and issue.cause.contains("waiting at Sol") and issue.estimate < 60,
			"someone waiting comes first: %s, %d days" % [issue.cause, issue.estimate])
	# A promise to fix it.
	issue.due = 182
	sim.readiness._commit(sim, issue, 91.0)
	var promise: Readiness.Commitment = sim.readiness.commitments.back()
	_check(not sim.readiness._delivered(sim, promise), "not yet done")
	roster.relieve(sim, captain)
	_check(not sim.readiness._delivered(sim, promise), "nor by leaving the ship without a captain")
	roster.assign(sim, fresh, frigate)
	_check(sim.readiness._delivered(sim, promise), "done once a better captain has the ship")


func _test_retiring_as_admiral() -> void:
	var sim := Simulation.new(42, "Middle")
	var gov := sim.government
	_check(gov.retirement_bar(sim) != "", "too soon")
	gov.admiral_since = -5
	_check(sim.roster.serving().filter(func(o: Officer) -> bool: return o.rank == Officer.Rank.COMMANDER).size() == 1
			and sim.roster.captain_of(_ship_of(sim, "frigate")).rank == Officer.Rank.COMMANDER, "the frigate's captain starts a rank up")
	sim.roster.captain_of(_ship_of(sim, "frigate")).rank = Officer.Rank.LT_COMMANDER
	_check(gov.retirement_bar(sim) != "", "nobody senior enough")
	var heir := sim.roster.officers[0]
	heir.rank = Officer.Rank.COMMANDER
	_check(gov.retirement_bar(sim) == "" and gov.nominees(sim) == [heir], "one nominee")
	gov.removals = 2
	gov.retire(sim, heir)
	_check(gov.admiral == heir.name and gov.confidence == 60.0, "the chosen officer takes over at 60")
	_check(gov.removals == 0, "an honorable exit ends the run of removals")
	_check(heir.status == Officer.Status.GONE and sim.ships[0].captain < 0, "and gives up their ship")
	_check(sim.roster.officers[1].relationship == 30.0, "bonds drop one band")


func _test_lost_ships() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.roster.danger = 100.0
	sim.roster.loss_share = 1.0
	var kestrel := sim.ships[0]
	var wren := sim.ships[1]
	sim.roster.relieve(sim, sim.roster.captain_of(wren))
	sim.order_ship(kestrel, sim.lanes[0][0])
	sim.order_ship(wren, sim.lanes[0][1])
	while (wren.alive or not kestrel.damaged) and sim.now < 900.0:
		sim.tick()
	_check(not wren.alive and not wren.gone, "lost, but headquarters hopes")
	_check(kestrel.alive, "a captain brings the ship home")
	var before := sim.government.confidence
	while not wren.gone and sim.now < 900.0:
		sim.tick()
	_check(sim.government.confidence == before - Roster.LOSS_COST, "the news costs Confidence")
	_check(sim.roster.losses(0.0, sim.now) == 1, "and counts at the review")

	# Cargo transports whose escort is lost carry on alone.
	sim = _with_colonies(1)
	var place := sim.economy.colonies[0].star.id
	var frigate := _ship_of(sim, "frigate")
	var cargo_transport := _ship_of(sim, "cargo")
	sim.freight.assign(sim, cargo_transport, 0, place)
	sim.freight.set_escort(sim, cargo_transport, frigate)
	sim.advance(150.0, false)
	sim.lose_ship(frigate, sim.stars[0], sim.now)
	sim.advance(400.0, false)
	_check(cargo_transport.ordered_duty.escort < 0 and cargo_transport.duty.escort < 0, "the convoy is dissolved")
	var brought := sim.economy.total_delivered
	sim.advance(1200.0, false)
	_check(sim.economy.total_delivered > brought, "and supplies keep moving")


func _test_captains_for_new_ships() -> void:
	var sim := Simulation.new(42, "Middle")
	var eco := sim.economy
	var roster := sim.roster
	eco.funds = 100.0
	eco.build(sim, "colony")
	eco.build(sim, "survey")
	eco.build(sim, "cargo")
	var orders := eco.building()
	_check(orders.map(func(o: Economy.Construction) -> String: return o.role) == ["survey", "cargo", "colony"],
			"soonest first")
	_check(orders[0].progress(0.0) == 0.0 and is_equal_approx(orders[0].progress(30.0), 0.5), "halfway after 30 of 60 days")
	_check(orders[0].time_left(17.5) == "43 days" and orders[0].time_left(59.5) == "1 day", "time left")
	_check(roster.captains_for_new_ships(sim).is_empty(), "everyone has a ship")

	roster.recruit(sim, roster.candidates[0])
	var first := roster.officers[4]
	var found := roster.captains_for_new_ships(sim)
	_check(found.size() == 1 and found[orders[0]] == first, "one officer is promised only once")
	roster.recruit(sim, roster.candidates[0])
	found = roster.captains_for_new_ships(sim)
	_check(found.size() == 2 and found[orders[0]] != found[orders[2]], "two officers, two ships")
	_check(not found.has(orders[1]), "cargo transports need nobody")

	var wren_captain := _strand(sim, sim.ships[1])
	roster.discharge(sim, wren_captain)
	_check(roster.captains_for_new_ships(sim).size() == 1, "a ship waiting at Sol comes first")
	roster.auto_assign(sim)
	var last := roster.idle()[0]
	roster.train(sim, last, Officer.Skill.TACTICS)
	_check(roster.captains_for_new_ships(sim).is_empty(), "a course can end too late")
	last.back_from_course = 150
	found = roster.captains_for_new_ships(sim)
	_check(found.size() == 1 and found[orders[2]] == last, "or in time for a later ship")
	sim.advance(61.0, false)
	_check(eco.building().size() == 2 and sim.ships.back().name == orders[0].ship_name, "finished ships join the fleet")


# Torpedoes are stopped by the target's point defense; railguns pass through or wreck.
func _test_weapons() -> void:
	# How often torpedoes get through to a side of so many ships.
	var through := func(defenders: int, salvo: int, working: bool) -> float:
		var rng := SimRng.new(9)
		var hits := 0
		for n in 2000:
			var battle := Battle.new()
			battle.add_frigate(Ship.new(0, "F", "frigate"), null)
			for i in defenders:
				battle.add_raider(Battle.RAIDER_HULL, 2)
			for unit in battle.units:
				unit.pdc_ok = working or unit.ours
				unit.capacity = Battle.PDC_CAPACITY if unit.pdc_ok else 0
			for i in salvo:
				var torpedo := battle._note(1, Battle.Act.HIT, battle.units[0], battle.units[1], 0.0, 2)
				torpedo.weapon = Battle.Weapon.TORPEDO
				battle._defend(rng, torpedo)
				hits += int(torpedo.act == Battle.Act.HIT)
		return hits / (2000.0 * salvo)
	_check_near(roundf(through.call(1, 1, true) * 10.0), 4.0, "one ship's point defense stops most torpedoes")
	_check(through.call(3, 2, true) < through.call(1, 2, true) - 0.2, "ships cover each other")
	_check(through.call(1, 6, true) > through.call(1, 2, true) + 0.2, "a big salvo overwhelms point defense")
	_check(through.call(1, 2, false) == 1.0, "without point defense every torpedo hits")

	var rng := SimRng.new(4)
	var damages := {}
	var close_hits := 0
	var medium_hits := 0
	for n in 400:
		for distance in [0, 1]:
			var battle := Battle.new()
			battle.add_frigate(Ship.new(0, "F", "frigate"), null)
			battle.add_raider(Battle.RAIDER_HULL, 2)
			var shot := battle._fire_railgun(rng, 1, battle.units[0], battle.units[1], distance)
			if shot.act == Battle.Act.HIT:
				damages[shot.damage] = true
				_check(shot.critical == (shot.damage == 4.0), "a critical hit does the most damage")
				if distance == 0:
					close_hits += 1
				else:
					medium_hits += 1
	_check(damages.keys().size() == 2 and damages.has(4.0) and damages.has(1.0), "a slug wrecks or passes clean through")
	_check(close_hits > medium_hits * 1.8, "railguns hardly miss close in")

	# Who keeps the range: frigates stand off, raiders close in, and frigates with no
	# torpedoes must close in too.
	var ranges := func(posture: Ship.Posture, salvos: int) -> Vector2:
		var count := Vector2.ZERO
		var fights := SimRng.new(3)
		for n in 300:
			var ship := Ship.new(0, "F", "frigate")
			ship.salvos = salvos
			var battle := Battle.new()
			battle.add_frigate(ship, null)
			battle.add_raider(Battle.RAIDER_HULL, 2)
			battle.posture = posture
			battle.fight(fights, 0.5)
			for event in battle.events:
				if event.act in [Battle.Act.HIT, Battle.Act.MISS] and event.unit.ours:
					count += Vector2(float(event.weapon == Battle.Weapon.TORPEDO), float(event.distance == 0))
		return count
	var standing_off: Vector2 = ranges.call(Ship.Posture.DEFENSIVE, Ship.FULL_SALVOS)
	var closing: Vector2 = ranges.call(Ship.Posture.AGGRESSIVE, Ship.FULL_SALVOS)
	var empty: Vector2 = ranges.call(Ship.Posture.DEFENSIVE, 0)
	_check(standing_off.x > 0.0 and standing_off.y == 0.0, "defensive frigates stand off with torpedoes")
	_check(closing.y > 300.0, "aggressive ones close in")
	_check(empty.x == 0.0, "no torpedoes, none fired")

	# Defensive frigates win more; aggressive ones destroy more clans, at a price.
	var tally := func(posture: Ship.Posture) -> Vector3:
		var result := Vector3.ZERO
		var fights := SimRng.new(6)
		for n in 600:
			var battle := Battle.new()
			battle.add_frigate(Ship.new(0, "F", "frigate"), null)
			battle.add_raider(Battle.RAIDER_HULL, 2)
			battle.posture = posture
			battle.fight(fights, 0.5)
			result += Vector3(float(battle.is_won()), float(battle.outcome == Battle.Outcome.DESTROYED),
					battle.ours(true).size()) / 600.0
		return result
	var careful: Vector3 = tally.call(Ship.Posture.DEFENSIVE)
	var bold: Vector3 = tally.call(Ship.Posture.AGGRESSIVE)
	_check(bold.y > careful.y + 0.1, "closing in destroys more clans: %.2f vs %.2f" % [bold.y, careful.y])
	_check(bold.z > careful.z, "but loses more ships")

	# A knocked-out drive makes it harder to get away.
	var battle := Battle.new()
	battle.add_frigate(Ship.new(0, "F", "frigate"), null)
	battle.add_raider(Battle.RAIDER_HULL, 2)
	var fine := battle._escape(true, 2)
	battle.units[0].drive_ok = false
	_check(battle._escape(true, 2) < fine - 0.2, "a damaged drive slows a getaway")


# Torpedoes come first. Then the range closes, and opens again at most once, for our torpedoes.
func _test_range_changes() -> void:
	var rng := SimRng.new(8)
	var closed := 0
	var opened := 0
	for n in 600:
		var battle := Battle.new()
		for i in 1 + n % 2:
			battle.add_frigate(Ship.new(i, "F%d" % i, "frigate"), null)
		for i in 2:
			battle.add_raider(Battle.RAIDER_HULL, 2)
		battle.posture = (Ship.Posture.AGGRESSIVE if n % 3 == 0 else Ship.Posture.DEFENSIVE) as Ship.Posture
		battle.fight(rng, 0.5)
		var shots := battle.events.filter(func(e: Battle.Event) -> bool: return e.act in [Battle.Act.HIT, Battle.Act.MISS])
		_check(shots[0].distance == 2 and shots[0].weapon == Battle.Weapon.TORPEDO, "the first shots are torpedoes at long range")
		var outward := 0
		for event in battle.events:
			if event.act != Battle.Act.RANGE or event.round_number == 0:
				continue
			_check(event.round_number > 1 and absi(event.distance - event.before) == 1, "then the range changes a step at a time")
			_check(event.mover != "" and event.why != "" and Battle.range_text(event).ends_with("."), "and it is said who changed it, and why")
			if event.distance > event.before:
				outward += 1
				_check(event.by_us and event.why.contains("torpedoes"), "only we open it, to use torpedoes")
			else:
				closed += 1
		_check(outward <= 1, "and only once")
		opened += outward
		_check((battle.range_story().contains("closed in")) == battle.events.any(func(e: Battle.Event) -> bool:
			return e.act == Battle.Act.RANGE and e.distance < e.before), "the report tells it too")
	_check(closed > 200 and opened > 50, "it does change: %d closed, %d opened" % [closed, opened])
	# With no torpedoes on either side there is nothing to wait for.
	var empty := Battle.new()
	empty.add_frigate(Ship.new(0, "F", "frigate"), null)
	empty.add_raider(Battle.RAIDER_HULL, 2)
	for unit in empty.units:
		unit.salvos = 0
	empty.fight(rng, 0.5)
	_check(empty.events[1].act == Battle.Act.RANGE and empty.events[1].round_number == 1, "without torpedoes they close at once")


# Torpedoes are used up and restocked at a yard. Knocked-out systems stay out until the
# yard has put them right, which adds to the repair time.
func _test_magazines_and_systems() -> void:
	var sim := _with_clan(1)
	var frigate := _ship_of(sim, "frigate")
	var battle := Battle.new()
	battle.star = sim.stars[0]
	battle.clan = sim.raiders[0]
	battle.add_frigate(frigate, sim.roster.captain_of(frigate))
	battle.add_raider(Battle.RAIDER_HULL, 2)
	battle.units[0].hull = 8.0
	battle.units[0].salvos = 1
	battle.units[0].pdc_ok = false
	battle.units[0].lost_systems.append(Battle.System.PDC)
	sim.combat._apply_damage(sim, battle, floori(sim.now))
	_check(frigate.salvos == 1 and frigate.pdc_hit and not frigate.drive_hit, "the ship keeps what the fight left it")
	_check(is_equal_approx(frigate.repair_needed(), 2.0 + Ship.SYSTEM_WORK), "the mount adds to the yard work")
	var text := sim.combat.describe(sim, battle)
	_check(text.contains("lost a point-defense mount"), "the report names the damage: " + text)
	_check(battle.units[0].asks_home and text.contains("home for repairs, with its point defense out"),
			"and the captain wants a yard for it: " + text)
	sim.combat.heard(sim, battle, sim.now)
	_check(frigate.known_pdc_hit and frigate.known_salvos == 1, "headquarters hears of it")
	var known := sim.combat.forecast(sim, [frigate], 2)
	frigate.known_salvos = Ship.FULL_SALVOS
	frigate.known_pdc_hit = false
	_check(sim.combat.forecast(sim, [frigate], 2).x > known.x, "the odds account for it")
	frigate.known_salvos = 1
	frigate.known_pdc_hit = true

	# A captain out of torpedoes asks to rearm, and can be sent home for it.
	var other := _add_ship(sim, "frigate")
	_place(other, sim.lanes[0][0])
	var empty := Battle.new()
	empty.star = sim.stars[0]
	empty.clan = sim.raiders[0]
	empty.add_frigate(other, null)
	empty.units[0].salvos = 0
	sim.combat._apply_damage(sim, empty, floori(sim.now))
	_check(empty.units[0].asks_home and sim.combat.describe(sim, empty).contains("home to rearm, with no torpedoes left"),
			"out of torpedoes: asks to rearm")
	sim.combat.heard(sim, empty, sim.now)
	_check(sim.can_send_home(other), "and can be sent home for it")

	# At Sol it is rearmed at once and repaired over a few days.
	var funds := sim.economy.om_funds
	var days := sim.economy.repair_days_left(frigate)
	frigate.hull = Ship.FULL_HULL
	_check(sim.economy.repair_days_left(frigate) < days and frigate.repair_needed() > 0.0, "a mount alone still needs the yard")
	frigate.hull = 8.0
	_check(Roster.is_at_sol(sim, frigate), "the frigate is at Sol")
	sim.advance(1.0, false)
	_check(frigate.salvos == Ship.FULL_SALVOS and frigate.known_salvos == Ship.FULL_SALVOS, "rearmed at Sol")
	_check(sim.economy.om_funds < funds, "for O&M money")
	_check(frigate.pdc_hit, "the mount waits for the hull")
	var start := sim.now
	while frigate.pdc_hit and sim.now < start + 100.0:
		sim.advance(1.0, false)
	_check(not frigate.pdc_hit and not frigate.known_pdc_hit and frigate.repair_needed() == 0.0, "repaired")
	_check(sim.now - start >= days - 2 and sim.now - start <= days + 2, "in the time the yard said: %d vs %d" % [sim.now - start, days])


func _test_readiness_ratings() -> void:
	var sim := _with_clan(1)
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	var rating := Readiness.rate(sim, frigate, false)
	_check(rating.areas[Readiness.Area.SUPPLY] == 1 and rating.areas[Readiness.Area.EQUIPMENT] == 1,
			"a fresh frigate is fully supplied and equipped")
	for pair: Array in [[9.5, 1], [8.0, 2], [6.0, 3], [4.0, 4]]:
		frigate.hull = pair[0]
		_check(Readiness.rate(sim, frigate, false).areas[Readiness.Area.EQUIPMENT] == pair[1], "hull %s" % pair[0])
	frigate.hull = 9.5
	frigate.drive_hit = true
	_check(Readiness.rate(sim, frigate, false).areas[Readiness.Area.EQUIPMENT] == 3, "a system out is C3")
	_check(Readiness.rate(sim, frigate, true).areas[Readiness.Area.EQUIPMENT] == 1, "headquarters hasn't heard")
	for pair: Array in [[8, 1], [5, 2], [2, 3], [1, 4]]:
		frigate.salvos = pair[0]
		_check(Readiness.rate(sim, frigate, false).areas[Readiness.Area.SUPPLY] == pair[1], "%d salvos" % pair[0])
	_check(Readiness.rate(sim, frigate, false).overall() == 4, "the worst area sets the rating")
	captain.skills[Officer.Skill.TACTICS] = 5
	_check(Readiness.rate(sim, frigate, false).areas[Readiness.Area.TRAINING] == 1, "a skilled captain is well trained")
	captain.skills[Officer.Skill.TACTICS] = 1
	_check(Readiness.rate(sim, frigate, false).areas[Readiness.Area.TRAINING] == 4, "a novice is not")
	var survey := _ship_of(sim, "survey")
	_check(Readiness.rate(sim, survey, false).areas[Readiness.Area.SUPPLY] == 1, "a survey ship's supply is its fuel")
	_set_fuel(sim, survey, 9.0)
	_check(Readiness.rate(sim, survey, true).areas[Readiness.Area.SUPPLY] == 2, "and falls with it")
	sim.roster.relieve(sim, sim.roster.captain_of(survey))
	var alone := Readiness.rate(sim, survey, false)
	_check(alone.areas[Readiness.Area.PERSONNEL] == 4 and alone.areas[Readiness.Area.TRAINING] == 4,
			"a first officer in command is C4 in personnel and training")
	survey.laid_up = true
	_check(Readiness.rate(sim, survey, true).overall() == Readiness.IN_YARD, "laid up is C5")

	# Captains rate their own ships by their character.
	frigate.drive_hit = false
	frigate.salvos = 3
	frigate.hull = 6.0
	captain.skills[Officer.Skill.TACTICS] = 3
	# With no history, a captain judges the ship as it is now.
	sim.readiness._history.clear()
	# Traits change how well a captain fits the ship, so each is compared with the truth under it.
	captain.traits.assign([Officer.Trait.BY_THE_BOOK])
	var truth := Readiness.rate(sim, frigate, false)
	_check(sim.readiness._captain_rating(sim, frigate, captain).areas == truth.areas, "by the book: as it is")
	captain.traits.assign([Officer.Trait.BOLD])
	truth = Readiness.rate(sim, frigate, false)
	var bold := sim.readiness._captain_rating(sim, frigate, captain)
	_check(bold.areas[Readiness.Area.EQUIPMENT] == truth.areas[Readiness.Area.EQUIPMENT] - 1
			and bold.areas[Readiness.Area.SUPPLY] == truth.areas[Readiness.Area.SUPPLY] - 1, "bold: better")
	captain.traits.assign([Officer.Trait.CAUTIOUS])
	truth = Readiness.rate(sim, frigate, false)
	_check(sim.readiness._captain_rating(sim, frigate, captain).overall() == truth.overall() + 1, "cautious: worse")


# An officer who rates a ship differently gives a cause only if something happened to it.
func _test_officers_reasons() -> void:
	var sim := _fuel_sim()
	var part := sim.readiness
	var ship := _ship_of(sim, "survey")
	var captain := sim.roster.captain_of(ship)
	var alone: Array[Ship] = [ship]
	var rated := func(areas: Array) -> Readiness.Rating:
		var rating := Readiness.Rating.new()
		rating.areas = PackedInt32Array(areas)
		return rating
	var says := func(own: Array, truth: Array) -> String:
		var entry := Readiness.Entry.new()
		entry.captain = rated.call(own)
		part._note_change(entry, ship.id, captain, rated.call(truth), alone)
		return entry.reason
	var fine := [1, 0, 1, 1]
	says.call(fine, fine)
	for area: int in [0, 2, 3]:
		var worse := fine.duplicate()
		worse[area] = 2
		_check(says.call(worse, fine) == Readiness.DOUBTS[area] + ".", "an opinion is given as one, area %d" % area)
		_check(says.call(fine, fine) == Readiness.SECOND_THOUGHTS[area] + ".", "and so is a change of mind")
	part.heard_of_damage(sim, ship, sim.now, 6.0, "in a mishap at Ross 4574", true)
	_check(says.call([1, 0, 4, 1], [1, 0, 4, 1]) == "We were damaged in a mishap at Ross 4574.", "real damage has its real cause")
	part.repaired(ship)
	_check(says.call(fine, fine) == "The repairs are done.", "and real repairs are told")
	says.call(fine, fine)
	_check(says.call([1, 0, 2, 2], [1, 0, 1, 2]) == "The crew needs drill.", "what really changed comes before an opinion")
	# A save from before the true rating was kept.
	part._captain_last[ship.id] = [captain.id, rated.call(fine)]
	_check(says.call([1, 0, 2, 1], fine) == Readiness.DOUBTS[2] + ".", "an older save invents nothing either")


func _test_readiness_reports() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var frigate := _ship_of(sim, "frigate")
	sim.roster.captain_of(frigate).traits.assign([Officer.Trait.BY_THE_BOOK])
	frigate.known_hull = 4.0
	frigate.known_salvos = 2
	sim.advance(90.0, false)
	_check(sim.readiness.draft() == null, "no report before the end of the quarter")
	sim.advance(2.0, false)
	var report := sim.readiness.draft()
	_check(report != null and report.quarter == 1 and report.year == 1, "drafted at the end of the first quarter")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("READINESS")),
			"and the Admiral is told")
	_check(report.entries.size() == sim.ships.filter(func(s: Ship) -> bool: return not s.gone).size(),
			"every ship is rated")
	var entry := report.entry_for(frigate.id)
	_check(entry.staff_overall() == 4 and entry.reported == 4, "the staff rate what headquarters knows")
	_check(entry.captain != null and entry.captain.areas[Readiness.Area.EQUIPMENT] == 1, "the captain knows the ship is fine")
	var kinds := report.issues.filter(func(i: Readiness.Issue) -> bool: return i.ship == frigate.id).map(
			func(i: Readiness.Issue) -> Readiness.Problem: return i.kind)
	_check(kinds.has(Readiness.Problem.REPAIRS) and kinds.has(Readiness.Problem.TORPEDOES), "its problems are listed")
	_check(not report.support.is_empty(), "with the supporting capabilities")
	sim.readiness.approve(sim)
	_check(report.approved and sim.readiness.draft() == null and sim.readiness.latest() == report, "approved")
	_check(sim.readiness.misreports(0.0, INF) == 0, "an honest report costs nothing")

	# A report nobody approves goes in as drafted.
	sim.advance(91.0, false)
	_check(sim.readiness.draft().quarter == 2, "the second quarter")
	sim.advance(91.0, false)
	_check(sim.readiness.reports.size() == 3 and sim.readiness.reports[1].approved, "the second went in as drafted")
	sim.advance(92.0, false)
	_check(sim.readiness.draft().quarter == 4 and sim.government.reviews.size() == 1, "the fourth comes with the review")

	# Losses and damage, with the crew killed.
	sim.readiness.heard_of_damage(sim, frigate, sim.now, 5.0, "in a test", false)
	sim.advance(91.0, false)
	var later := sim.readiness.draft()
	_check(later.crew_killed == 10 and later.losses.size() == 1, "half a hull kills a quarter of the crew")
	_check(later.issues.any(func(i: Readiness.Issue) -> bool: return i.cause.contains("in a test")),
			"and the damage explains the repairs")


func _test_commitments() -> void:
	_check(Readiness.next_report_day(1) == 91 and Readiness.next_report_day(91) == 91
			and Readiness.next_report_day(92) == 182 and Readiness.next_report_day(300) == 365
			and Readiness.next_report_day(366) == 456, "commitments fall due on report days")

	# A damaged frigate away from a yard: commit to repair it, and don't.
	var sim := _with_clan(1)
	sim.raiders.clear()
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.known_hull = 4.0
	sim.advance(92.0, false)
	var report := sim.readiness.draft()
	var repairs: Array = report.issues.filter(func(i: Readiness.Issue) -> bool:
		return i.kind == Readiness.Problem.REPAIRS and i.ship == frigate.id)
	_check(repairs.size() == 1, "the damage is a problem")
	var issue: Readiness.Issue = repairs[0]
	_check(issue.fix.begins_with("Repair") and issue.estimate > 0 and issue.cost > 0.0, "the staff plan a fix: %s %d days, %.1f" % [issue.fix, issue.estimate, issue.cost])
	var choices := Readiness.due_choices(report, issue)
	_check(choices[0] >= report.day + issue.estimate and choices[1] > choices[0]
			and choices.all(func(d: int) -> bool: return Readiness.next_report_day(d) == d), "due on report days after the estimate")
	issue.due = choices[1]
	sim.readiness.approve(sim)
	_check(sim.readiness.commitments.size() == 1 and issue.commitment != null, "approving makes the fix a commitment")
	sim.advance(choices[0] - sim.now + 0.5, false)
	_check(sim.readiness.commitments[0].state == Readiness.Kept.OPEN, "open until it is due")
	var next := sim.readiness.draft()
	_check(next != null and next.day == choices[0], "the next report is drafted")
	var again: Array = next.issues.filter(func(i: Readiness.Issue) -> bool: return i.kind == Readiness.Problem.REPAIRS)
	_check(not again.is_empty() and again[0].commitment == sim.readiness.commitments[0], "a later report shows the commitment")
	_check(next.commitments.has(sim.readiness.commitments[0]), "and lists it")
	again[0].due = Readiness.due_choices(next, again[0])[0]
	sim.readiness.approve(sim)
	_check(sim.readiness.commitments.size() == 1, "no second commitment to the same fix")
	sim.advance(choices[1] - sim.now + 0.5, false)
	_check(sim.readiness.commitments[0].state == Readiness.Kept.MISSED, "not repaired by the due date: missed")
	_check(sim.readiness.commitments_settled(Readiness.Kept.MISSED, 0.0, INF) == 1, "counted once")

	# Delivered: headquarters hears the ship is repaired.
	sim = _with_clan(1)
	sim.raiders.clear()
	frigate = _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.known_hull = 4.0
	sim.advance(92.0, false)
	report = sim.readiness.draft()
	issue = report.issues.filter(func(i: Readiness.Issue) -> bool: return i.kind == Readiness.Problem.REPAIRS)[0]
	issue.due = Readiness.due_choices(report, issue)[1]
	sim.readiness.approve(sim)
	frigate.hull = Ship.FULL_HULL
	sim.advance(3.0, false)
	_check(sim.readiness.commitments[0].state == Readiness.Kept.OPEN, "nothing counts until headquarters hears")
	frigate.known_hull = Ship.FULL_HULL
	sim.advance(1.0, false)
	_check(sim.readiness.commitments[0].state == Readiness.Kept.MET, "delivered once headquarters hears")

	# A ship lost before the fix is done: missed.
	sim = _with_clan(1)
	sim.raiders.clear()
	frigate = _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.known_salvos = 2
	frigate.salvos = 2
	sim.advance(92.0, false)
	report = sim.readiness.draft()
	issue = report.issues.filter(func(i: Readiness.Issue) -> bool: return i.kind == Readiness.Problem.TORPEDOES)[0]
	_check(issue.fix.begins_with("Restock"), "torpedoes are restocked at a yard")
	issue.due = Readiness.due_choices(report, issue)[0]
	sim.readiness.approve(sim)
	sim.readiness.heard_of_loss(sim, frigate, sim.now + 1.0, "in a test")
	_check(sim.readiness.commitments[0].state == Readiness.Kept.MISSED
			and sim.readiness.commitments[0].why.contains("lost"), "a lost ship can't be fixed")

	# A problem left out can't be promised.
	sim = _with_clan(1)
	sim.raiders.clear()
	frigate = _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.known_hull = 4.0
	sim.advance(92.0, false)
	report = sim.readiness.draft()
	issue = report.issues[0]
	issue.left_out = true
	issue.due = Readiness.due_choices(report, issue)[0]
	sim.readiness.approve(sim)
	_check(sim.readiness.commitments.is_empty(), "no commitment on a problem left out")

	# At the review: kept fixes add points; broken ones cost, twice as much with Industrialists.
	_check(Readiness.kept_points(1) == 2.0 and Readiness.kept_points(9) == 8.0, "+2 each, up to +8")
	_check(Readiness.broken_points(1) == 3.0 and Readiness.broken_points(9) == 12.0, "−3 each, up to −12")
	var review := Review.new()
	var member := Councillor.new()
	member.character = Councillor.Trait.PRAGMATIST
	member.relationship = Councillor.NEUTRAL
	var scores := {}
	for faction in [Councillor.Faction.HAWKS, Councillor.Faction.INDUSTRIALISTS]:
		member.faction = faction
		review.broken = 0
		var clean := member.score(review, 50.0)
		review.broken = 2
		scores[faction] = clean - member.score(review, 50.0)
	_check(is_equal_approx(scores[Councillor.Faction.HAWKS], 6.0)
			and is_equal_approx(scores[Councillor.Faction.INDUSTRIALISTS], 12.0), "Industrialists mind broken fixes twice as much")


func _test_requests_for_funds() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.known_hull = 4.0
	sim.advance(92.0, false)
	var report := sim.readiness.draft()
	var issue: Readiness.Issue = report.issues.filter(func(i: Readiness.Issue) -> bool:
		return i.kind == Readiness.Problem.REPAIRS)[0]
	_check(Readiness.can_ask(issue), "a fix that costs money can be asked for")
	for member in sim.government.councillors:
		member.relationship = 80.0
	var hawk: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool:
		return c.faction == Councillor.Faction.HAWKS)[0]
	var industrialist: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool:
		return c.faction == Councillor.Faction.INDUSTRIALISTS)[0]
	_check(sim.readiness.lean(sim, hawk, issue) > sim.readiness.lean(sim, industrialist, issue),
			"Hawks lean toward readiness requests, Industrialists against")
	var cheap := sim.readiness.lean(sim, industrialist, issue)
	issue.cost *= 3.0
	_check(sim.readiness.lean(sim, industrialist, issue) < cheap, "Industrialists mind costly ones more")
	issue.cost /= 3.0
	var funds := sim.economy.om_funds
	var owed := sim.economy.owed
	issue.ask = true
	sim.readiness.approve(sim)
	_check(issue.grant != null and issue.grant.granted, "a friendly council grants it: %s" % issue.grant.tally())
	_check(is_equal_approx(sim.economy.om_funds, funds + issue.cost) and is_equal_approx(sim.economy.owed, owed + issue.cost),
			"the money goes to O&M now, out of next year's budget")
	sim.advance(91.0, false)
	var again: Array = sim.readiness.draft().issues.filter(func(i: Readiness.Issue) -> bool:
		return i.kind == Readiness.Problem.REPAIRS)
	_check(not again.is_empty() and again[0].grant == issue.grant and not Readiness.can_ask(again[0]),
			"a problem already paid for can't be asked for again")

	# A hostile council refuses, and it costs nothing.
	sim = _with_clan(1)
	sim.raiders.clear()
	frigate = _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.known_hull = 4.0
	sim.advance(92.0, false)
	report = sim.readiness.draft()
	issue = report.issues.filter(func(i: Readiness.Issue) -> bool: return i.kind == Readiness.Problem.REPAIRS)[0]
	for member in sim.government.councillors:
		member.relationship = 10.0
	funds = sim.economy.funds
	var confidence := sim.government.confidence
	issue.ask = true
	sim.readiness.approve(sim)
	_check(issue.grant != null and not issue.grant.granted, "a hostile council refuses: %s" % issue.grant.tally())
	_check(sim.economy.funds == funds and sim.government.confidence == confidence, "a refusal costs nothing")

	# Misreporting makes the council doubt the next request.
	for member in sim.government.councillors:
		member.relationship = Councillor.NEUTRAL
	var before := sim.readiness.lean(sim, sim.government.councillors[0], issue)
	sim.readiness._misreports.append(sim.now)
	_check(sim.readiness.lean(sim, sim.government.councillors[0], issue)
			< before, "misreports found out count against a request")


func _test_misreporting() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	captain.traits.assign([Officer.Trait.BOLD])
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.known_hull = 4.0
	sim.advance(92.0, false)
	var report := sim.readiness.draft()
	report.entry_for(frigate.id).reported = 1
	var feelings := sim.government.councillors.map(func(c: Councillor) -> float: return c.relationship)
	sim.readiness.approve(sim)
	_check(sim.readiness.misreports(0.0, INF) == 0, "nobody can tell at the briefing")
	sim.readiness.heard_of_loss(sim, frigate, sim.now + 1.0, "in a test")
	_check(sim.readiness.misreports(0.0, INF) == 1, "a ship reported ready is lost: found out")
	_check(sim.government.councillors.all(func(c: Councillor) -> bool:
		return c.relationship < feelings[sim.government.councillors.find(c)]), "every councillor minds")
	sim.readiness.heard_of_damage(sim, frigate, sim.now + 2.0, 1.0, "again", true)
	_check(sim.readiness.misreports(0.0, INF) == 1, "found out once")

	# Overruling a by-the-book captain: they tell the council.
	sim = _with_clan(1)
	sim.raiders.clear()
	frigate = _ship_of(sim, "frigate")
	captain = sim.roster.captain_of(frigate)
	captain.traits.assign([Officer.Trait.BY_THE_BOOK])
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	sim.advance(92.0, false)
	report = sim.readiness.draft()
	var entry := report.entry_for(frigate.id)
	_check(entry.staff.areas[Readiness.Area.EQUIPMENT] == 1 and entry.captain.overall() == 4, "only the captain knows")
	_check(entry.reported == 4, "the draft takes the captain's word when it is worse")
	entry.reported = entry.staff_overall()
	var before := captain.relationship
	sim.readiness.approve(sim)
	_check(captain.relationship < before, "overruling a captain costs their goodwill")
	_check(sim.readiness.misreports(0.0, INF) == 1, "and a by-the-book captain tells the council")

	# Approving every draft as written is never misreporting, whatever the captains are like.
	sim = _with_clan(1)
	for officer in sim.roster.officers:
		officer.traits.assign([Officer.Trait.BY_THE_BOOK])
	for ship in sim.ships:
		if ship.role != "cargo":
			_place(ship, sim.lanes[0][0])
			ship.hull = 4.0
	sim.advance(365.0 * 2.0, false)
	_check(sim.readiness.reports.size() == 8 and sim.readiness.misreports(0.0, INF) == 0, "honest drafts are never found out")

	# A problem left out, and the mandate it was about fails.
	sim = _with_clan(1)
	sim.raiders.clear()
	var wanted := Mandate.new(Mandate.Kind.FRIGATES, -1, 5.0)
	wanted.start(sim)
	wanted.deadline_year = 9
	sim.government.mandates.append(wanted)
	sim.advance(92.0, false)
	report = sim.readiness.draft()
	var issue: Readiness.Issue = report.issues.filter(func(i: Readiness.Issue) -> bool:
		return i.kind == Readiness.Problem.FRIGATES)[0]
	issue.left_out = true
	sim.readiness.approve(sim)
	wanted.state = Mandate.State.FAILED
	wanted.settled = sim.now + 1.0
	sim.advance(3.0, false)
	_check(sim.readiness.misreports(0.0, INF) == 1, "a problem left out comes to light")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("MISREPORTED")),
			"and the Admiral hears of it")

	# At the review, misreporting costs points, twice as many with Hawks.
	var review := Review.new()
	review.misreports = 1
	var hawk := Councillor.new()
	hawk.faction = Councillor.Faction.HAWKS
	var dove := Councillor.new()
	dove.faction = Councillor.Faction.DOVES
	for member: Councillor in [hawk, dove]:
		member.character = Councillor.Trait.PRAGMATIST
	_check_near(dove.score(review, 50.0) - hawk.score(review, 50.0), Readiness.MISREPORT_POINTS, "Hawks mind it more")


func _test_doves_and_crews() -> void:
	# A ship lost without a captain and two frigates lost in battle, one of them captainless.
	var sim := _with_clan(1)
	var day := float(Economy.YEAR)
	sim.roster._losses.append_array([day - 10.0, day - 5.0])
	sim.roster._battle_losses.append(day - 5.0)
	sim.combat._frigates_lost.append_array([day - 5.0, day - 4.0])
	var review := Review.new()
	review.year = 1
	sim.government._weigh_the_rest(sim, review, int(day))
	_check_near(review.crew_losses, -24.0, "two lost without a captain (−20) and one other frigate (−4)")
	_check(review.notes.any(func(n: String) -> bool: return n.contains("lost in battle (−4, half again for Doves)")),
			"the note says Doves count it half again")
	var hawk := Councillor.new()
	hawk.faction = Councillor.Faction.HAWKS
	var dove := Councillor.new()
	dove.faction = Councillor.Faction.DOVES
	var industrialist := Councillor.new()
	industrialist.faction = Councillor.Faction.INDUSTRIALISTS
	for member: Councillor in [hawk, dove, industrialist]:
		member.character = Councillor.Trait.PRAGMATIST
	# Keep the scores off the floor so the difference shows.
	review.adjustment += 40.0
	_check_near(hawk.score(review, 50.0) - dove.score(review, 50.0), 12.0, "Doves count crews lost half again")
	_check_near(hawk.score(review, 50.0), industrialist.score(review, 50.0), "the others count them once")
	# Other points are scored the same by everyone.
	var calm := Review.new()
	calm.add_note("Home is strained", -4.0)
	_check_near(hawk.score(calm, 50.0), dove.score(calm, 50.0), "a strained home counts the same for Doves")


func _rated(personnel: int, equipment: int) -> Readiness.Rating:
	var rating := Readiness.Rating.new()
	rating.areas[Readiness.Area.PERSONNEL] = personnel
	rating.areas[Readiness.Area.EQUIPMENT] = equipment
	return rating


func _test_squadron_readiness() -> void:
	var both := Readiness.combine([_rated(1, 1), _rated(1, 1), _rated(1, 2)] as Array[Readiness.Rating])
	_check(both.areas[Readiness.Area.EQUIPMENT] == 1, "two-thirds ready: ready")
	var battered := Readiness.combine([_rated(1, 1), _rated(1, 1), _rated(1, 4)] as Array[Readiness.Rating])
	_check(battered.areas[Readiness.Area.EQUIPMENT] == 3, "but never more than a step better than the worst")
	var split := Readiness.combine([_rated(1, 1), _rated(2, 2), _rated(2, 2)] as Array[Readiness.Rating])
	_check(split.areas[Readiness.Area.PERSONNEL] == 2 and split.areas[Readiness.Area.SUPPLY] == 0,
			"two of three at C2: C2, and areas no ship has stay out")
	var captain := Officer.new()
	captain.rank = Officer.Rank.CAPTAIN
	_check(Readiness._led_by(_rated(1, 1), captain).areas[Readiness.Area.PERSONNEL] == 1, "a Captain leads well")
	captain.rank = Officer.Rank.COMMANDER
	_check(Readiness._led_by(_rated(1, 1), captain).areas[Readiness.Area.PERSONNEL] == 2, "a Commander: C2 at best")

	# Two frigates together are a section, rated ship by ship.
	var sim := _with_clan(1)
	sim.raiders.clear()
	var head := _ship_of(sim, "frigate")
	var second := _add_ship(sim, "frigate")
	sim.combat.join(sim, second, head)
	sim.advance(92.0, false)
	_check(sim.readiness.draft().squadron_led_by(head.id) == null, "a section is not a squadron")

	# Three make a squadron, listed above its ships.
	sim = _with_clan(1)
	sim.raiders.clear()
	head = _ship_of(sim, "frigate")
	second = _add_ship(sim, "frigate")
	var third := _add_ship(sim, "frigate")
	for ship: Ship in [second, third]:
		sim.combat.join(sim, ship, head)
	sim.advance(92.0, false)
	var report := sim.readiness.draft()
	var squadron := report.squadron_led_by(head.id)
	_check(squadron != null and squadron.members.size() == 3 and squadron.name.begins_with(head.name), "a squadron")
	_check(report.entries.find(squadron) < report.entries.find(report.entry_for(second.id)), "listed above its ships")
	_check(report.entry_for(head.id) != null and report.entry_for(third.id) != null, "which are rated too")
	_check(squadron.staff.areas[Readiness.Area.PERSONNEL] >= 2, "a Lt. Commander in the lead holds it back")
	_check(squadron.captain != null and squadron.captain_id == head.captain, "its commander rates it")

	# Reporting it better than it is: any of its ships can give it away, once.
	squadron.reported = 1
	_check(squadron.staff_overall() > 1, "the squadron is not ready")
	squadron.captain = null
	sim.readiness.approve(sim)
	sim.readiness.heard_of_loss(sim, third, sim.now + 1.0, "in a test")
	_check(sim.readiness.misreports(0.0, INF) == 1, "a lost ship shows the squadron was not ready")
	sim.readiness.heard_of_loss(sim, second, sim.now + 2.0, "in a test")
	_check(sim.readiness.misreports(0.0, INF) == 1, "found out once")


func _test_squadron_drill() -> void:
	var sim := _with_clan(3)
	var head := _ship_of(sim, "frigate")
	var leader := sim.roster.captain_of(head)
	var second := _add_ship(sim, "frigate")
	var third := _add_ship(sim, "frigate")
	sim.combat.join(sim, second, head)
	var pair: Array[Ship] = [head, second]
	leader.rank = Officer.Rank.CAPTAIN
	_check(Combat.drill(sim, head, pair) == 0, "a section gets no bonus")
	sim.combat.join(sim, third, head)
	var all: Array[Ship] = [head, second, third]
	_check(Combat.drill(sim, third, all) == Battle.SQUADRON_DRILL, "a squadron under a Captain does")
	_check(Combat.drill(sim, third, all, true) == Battle.SQUADRON_DRILL, "and headquarters knows it")
	_check(Combat.drill(sim, head, pair) == 0, "but only with three of it there")
	var won_with := sim.combat.forecast(sim, all, 3)
	leader.rank = Officer.Rank.COMMANDER
	_check(Combat.drill(sim, head, all) == 0, "under a Commander it sails together without the bonus")
	var won_without := sim.combat.forecast(sim, all, 3)
	_check(won_with.x > won_without.x, "the bonus shows in the odds (%.2f against %.2f)" % [won_with.x, won_without.x])

	var battle := Battle.new()
	battle.add_frigate(head, leader, false, 1)
	battle.add_frigate(second, null)
	_check(battle.units[0].drill == 1 and battle.units[1].drill == 0, "each ship carries its own bonus")


# Taking ships out of a formation, at Sol and by courier, and handing over the lead.
func _test_group_changes() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var head := _frigate_with(sim, Officer.Rank.CAPTAIN)
	var mate := _frigate_with(sim, Officer.Rank.CAPTAIN)
	var third := _frigate_with(sim, Officer.Rank.COMMANDER)
	sim.combat.join(sim, mate, head)
	sim.combat.join(sim, third, head)
	sim.combat.take_out(sim, third)
	_check(third.leader < 0 and third.ordered_leader < 0 and third.orders.is_empty(), "at Sol a ship leaves at once, without a courier")
	_check(Combat.departing(sim, head).is_empty(), "so nothing is on its way")
	sim.combat.join(sim, third, head)
	head.posture = Ship.Posture.AGGRESSIVE
	head.ordered_posture = Ship.Posture.AGGRESSIVE
	_check(Combat.can_change_lead(sim, head), "the lead can change hands at Sol")
	sim.combat.change_lead(sim, mate)
	_check(mate.leader < 0 and mate.ordered_leader < 0 and head.leader == mate.id and head.ordered_leader == mate.id
			and third.leader == mate.id and third.ordered_leader == mate.id, "all now follow the new lead ship")
	_check(mate.posture == Ship.Posture.AGGRESSIVE and mate.ordered_posture == Ship.Posture.AGGRESSIVE, "which keeps the group's orders")
	sim.combat.change_lead(sim, head)

	var there := sim.lanes[0][0]
	sim.order_ship(head, there)
	_check(not Combat.can_change_lead(sim, head), "but not with orders on the way")
	sim.advance(400.0, false)
	_check(Combat.known_together(sim, head, third), "they arrive together")
	sim.combat.change_lead(sim, mate)
	_check(mate.ordered_leader == head.id, "nor away from Sol")
	sim.combat.take_out(sim, third)
	_check(third.ordered_leader < 0 and third.leader == head.id, "away from Sol a courier has to tell it")
	_check(Combat.departing(sim, head) == ([third] as Array[Ship]) and Combat.known_squadron(sim, head).size() == 2,
			"until it answers it is leaving")
	sim.combat.hand_over_known(sim, head)
	_check(Combat.departing(sim, mate) == ([third] as Array[Ship]), "whoever leads by then")
	sim.combat._hand_over_known(sim, mate, head)
	sim.advance(200.0, false)
	_check(third.leader < 0 and Combat.departing(sim, head).is_empty(), "then it is gone")
	_check(third.track.state_at(sim.now).star == there and third.track.state_at(sim.now).kind == Leg.Kind.STAY, "and holds where it was")
	mate.damage_known = true
	_check(not Combat.can_take_out(sim, mate), "a ship away for repairs takes no orders")


# A frigate is sent to join others away from Sol. It finds them, follows them or gives up, and
# counts toward their drill only after a month.
func _test_joining() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var head := _frigate_with(sim, Officer.Rank.CAPTAIN)
	var mate := _frigate_with(sim, Officer.Rank.COMMANDER)
	var third := _frigate_with(sim, Officer.Rank.COMMANDER)
	var fourth := _frigate_with(sim, Officer.Rank.COMMANDER)
	var combat := sim.combat
	_check(not Combat.can_send_to_join(sim, third, head), "at Sol there is no need for a courier")
	combat.join(sim, mate, head)
	var there := sim.lanes[0][0]
	sim.order_ship(head, there)
	sim.advance(400.0, false)
	var ways := combat.options(sim, third).filter(func(o: Combat.Option) -> bool: return o.move == Combat.Move.FOLLOW)
	_check(ways.size() == 1 and ways[0].head == head, "one at Sol can be sent to join them: %s" % [ways.map(func(o: Combat.Option) -> String: return o.label)])
	_check(combat.options(sim, head).is_empty() and combat.options(sim, mate).is_empty(), "those in a group can't")
	combat.reorganize(sim, third, ways[0])
	_check(third.ordered_join.join == head.id and third.ordered_leader < 0 and third.ordered_star == there, "it has its orders")
	_check(Combat.incoming(sim, head) == ([third] as Array[Ship]) and ShipList.mission(sim, third) == "Joining " + head.name, "and shows as joining")
	_check(combat.options(sim, third).any(func(o: Combat.Option) -> bool: return o.head == head and o.current), "in its menu too")
	var expected := third.ordered_join.join_day
	while third.leader < 0 and sim.now < expected + 5.0:
		sim.advance(1.0, false)
	_check(third.leader == head.id and absf(sim.now - expected) < 2.5, "it falls in when expected: Day %.1f, %.1f" % [sim.now, expected])
	_check(third.ordered_leader < 0 and Combat.known_squadron(sim, head).size() == 2, "headquarters hasn't heard")
	var all: Array[Ship] = [head, mate, third]
	_check(Combat.drill(sim, head, all) == 0, "a newcomer makes no drill")
	var joined := third.joined_day
	_check(Combat.drill(sim, head, all, false, joined + 29.0) == 0 and Combat.drill(sim, head, all, false, joined + 30.0) > 0,
			"until 30 days have gone by")
	var heard := joined + sim.courier_delay(there, 0.0)
	sim.advance(heard - 1.0 - sim.now, false)
	_check(third.ordered_leader < 0, "news of it takes a courier")
	sim.advance(2.0, false)
	print("heard after %d days" % roundi(heard - joined))
	_check(third.ordered_leader == head.id and third.ordered_join == null and third.known_joined_day == joined, "now it has")
	third.known_joined_day = sim.now - 10.0
	_check(Combat.drill(sim, head, all, true) == 0 and GroupCard.drill_day(all) == ceili(sim.now + 20.0), "but they haven't drilled yet")
	_check("No bonus until Day" in GroupCard.bonuses(sim, Combat.formation(sim, head, true))[0][0], "and the card says so")
	_check("Squadron drill from Day" in "\n".join(ShipCard._frigate_notes(sim, third)), "as does the ship's")
	third.known_joined_day = joined
	sim.advance(maxf(1.0, joined + 31.0 - sim.now), false)
	_check(Combat.drill(sim, head, all) == Battle.SQUADRON_DRILL and Combat.drill(sim, third, all, true) == Battle.SQUADRON_DRILL,
			"after 30 days together they have")

	# A fourth finds them gone and follows. The rest keep their drill.
	combat.send_to_join(sim, fourth, head)
	_check(fourth.ordered_star == there, "it is sent where they were")
	sim.advance(2.0, false)
	sim.order_ship(head, 0)
	var start := sim.now
	while fourth.leader < 0 and sim.now < start + 400.0:
		sim.advance(1.0, false)
	_check(fourth.leader == head.id and _together_now(sim, fourth, head), "it catches up with them")
	sim.advance(100.0, false)
	_check(fourth.ordered_leader == head.id and Roster.is_at_sol(sim, fourth) and Roster.is_at_sol(sim, head), "and is home with them")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with(fourth.name + " is following")), "having said so")
	_check(fourth.joined_day < 0.0, "at Sol they drill before they sail")

	# They move as one afterward.
	sim.order_ship(head, there)
	for day in 60:
		sim.advance(1.0, false)
		_check(_together_now(sim, fourth, head) and _together_now(sim, third, head), "one order moves them all")
	sim.advance(200.0, false)

	# Orders sent to it before headquarters hears that it has joined are its own.
	var fifth := _frigate_with(sim, Officer.Rank.COMMANDER)
	combat.send_to_join(sim, fifth, head)
	while fifth.leader < 0 and sim.now < 3000.0:
		sim.advance(1.0, false)
	_check(fifth.ordered_join != null, "it has just joined")
	sim.order_ship(fifth, 0)
	sim.advance(300.0, false)
	_check(fifth.leader < 0 and fifth.ordered_leader < 0 and Roster.is_at_sol(sim, fifth), "it goes home")
	_check(head.track.state_at(sim.now).star == there and Combat.squadron(sim, head).size() == 4, "and the others stay")

	# Called off on the way, it holds where it is bound.
	combat.send_to_join(sim, fifth, head)
	sim.advance(3.0, false)
	combat.stop_joining(sim, fifth)
	sim.advance(300.0, false)
	_check(fifth.joining == null and fifth.leader < 0 and fifth.ordered_join == null, "it can be called off")

	# The lead ship is lost, with nobody to take over.
	var lone := _frigate_with(sim, Officer.Rank.CAPTAIN)
	sim.order_ship(lone, there)
	sim.advance(200.0, false)
	var last := _frigate_with(sim, Officer.Rank.COMMANDER)
	combat.send_to_join(sim, last, lone)
	sim.advance(2.0, false)
	lone.alive = false
	sim.advance(200.0, false)
	_check(last.joining == null and last.ordered_join == null and last.leader < 0 and last.station == there
			and last.ordered_star == there, "with nobody to join it holds there")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return "found no sign of " + lone.name in e.text), "and says so")

	# One lead ship hands over to another while a frigate is on its way.
	var late := _frigate_with(sim, Officer.Rank.COMMANDER)
	combat.send_to_join(sim, late, head)
	sim.advance(2.0, false)
	combat.go_home(sim, head, sim.now)
	var lead := sim.ships[head.leader]
	sim.advance(200.0, false)
	_check(lead != head and late.leader == lead.id, "it joins whoever leads by then")

	# A saved game keeps a frigate that is on its way.
	var saved := _frigate_with(sim, Officer.Rank.COMMANDER)
	combat.send_to_join(sim, saved, last)
	sim.advance(3.0, false)
	var loaded := _check_saved(sim, "joining", 200)
	_check(loaded != null and loaded.ships[saved.id].leader == saved.leader and saved.leader == last.id, "it joins there too")

	# A patrol can be joined, and a full squadron can't.
	var roving := _frigate_with(sim, Officer.Rank.CAPTAIN)
	sim.set_patrol(roving, [there, sim.lanes[0][1]] as Array[int])
	sim.advance(100.0, false)
	var chaser := _frigate_with(sim, Officer.Rank.COMMANDER)
	combat.send_to_join(sim, chaser, roving)
	start = sim.now
	while chaser.leader < 0 and sim.now < start + 400.0:
		sim.advance(1.0, false)
	_check(chaser.leader == roving.id, "a patrol is caught")
	print("caught a patrol after %d days" % roundi(sim.now - start))
	var apart := 0
	for day in 200:
		sim.advance(1.0, false)
		apart += int(not _together_now(sim, chaser, roving))
	_check(apart == 0, "and they patrol together: %d days apart" % apart)
	for i in 4:
		combat.send_to_join(sim, _frigate_with(sim, Officer.Rank.COMMANDER), roving)
	_check(not Combat.can_send_to_join(sim, _frigate_with(sim, Officer.Rank.COMMANDER), roving), "ships on their way take up room")
	_clear_saves()


func _together_now(sim: Simulation, a: Ship, b: Ship) -> bool:
	return Combat._together(a.track.state_at(sim.now), b.track.state_at(sim.now))


# The groups tab: empty, creating, a card's lines and a departure on its way.
func _test_groups_tab() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var list: GroupList = main.get_node("%Groups")
	main.get_node("%GroupsTab").pressed.emit()
	_check(list.visible and not main.get_node("%Ships").visible, "the tab shows the groups")
	_check(list._about.visible and list._create.visible and list._have.text.begins_with("You have 1 frigate, 1 free"),
			"with none, it says what they are for: %s" % list._have.text)
	var head := _frigate_with(sim, Officer.Rank.CAPTAIN)
	var mate := _frigate_with(sim, Officer.Rank.COMMANDER)
	var third := _frigate_with(sim, Officer.Rank.COMMANDER)
	var laid := _frigate_with(sim, Officer.Rank.COMMANDER)
	laid.laid_up = true
	list._create.pressed.emit()
	var picker := list._picker
	_check(picker.visible and picker._create.disabled, "creating starts with nobody picked")
	_check(picker._blocked_rows[laid].note().contains("Laid up"), "a ship that can't join says why")
	picker.choose_lead(head)
	picker.toggle(mate)
	_check(picker._outlook.text.begins_with("No bonus yet") and not picker._create.disabled, "two make a group without a bonus")
	picker.toggle(third)
	_check(picker._outlook.text.begins_with("Bonus in battle"), "three under a Captain earn one")
	picker._create.pressed.emit()
	_check(Combat.known_squadron(sim, head) == ([head, mate, third] as Array[Ship]) and not picker.visible, "the group is formed")
	_check(main._selected_ship == head.id, "and its lead ship selected")
	var card := list.card_of(head)
	_check(card.title() == "%s's squadron" % head.name and card._bonus.get_child(0).text.begins_with("Bonus"), "its card has its name and bonus")
	_check(not list._about.visible and main.get_node("%GroupsTab").text == "Groups (1)", "the tab counts it")
	card._member_rows[mate].picked.emit()
	_check(main._selected_ship == mate.id and card.selected, "clicking a member selects it")
	card._member_rows[mate].button("Lead").pressed.emit()
	card = list.card_of(mate)
	_check(card != null and list.card_of(head) == null and card._bonus.get_child(0).text.contains("is a Commander"),
			"under a Commander the bonus goes, and it says why")
	card._member_rows[head].button("Lead").pressed.emit()
	card = list.card_of(head)
	card._add.button_pressed = true
	_check(card._add_box.visible and card._joiner_rows[laid].note().contains("Laid up")
			and not card._joiner_rows[laid].button("Add").visible, "adding lists those that can't join too")
	var first: Ship = sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate")[0]
	card._joiner_rows[first].button("Add").pressed.emit()
	_check(first.ordered_leader == head.id, "and adds those that can")
	card._member_rows[first].button("Remove").pressed.emit()
	_check(first.ordered_leader < 0, "removing works at once at Sol")

	var there: int = sim.lanes[0][0]
	main.select_star(there)
	_check(not card._send.disabled and card._send.text.ends_with(sim.stars[there].short_name()), "the group can be sent from its card")
	card._send.pressed.emit()
	_check(head.ordered_star == there and card._note.text.begins_with("Orders on the way: go to") and not card._add.disabled,
			"and shows the order on its way: %s" % card._note.text)
	main.select_ship(head.id)
	main.show_list(0)
	var ship_card: ShipCard = main.get_node("%Ships").card_of(head)
	_check(ship_card._squadron_note.visible and not ship_card._squadron.visible, "the ship's card says why it can't be regrouped")
	ship_card._squadron_note.pressed.emit()
	_check(list.visible, "and leads to the tab")
	sim.advance(400.0, false)
	main.refresh()
	card._member_rows[third].button("Remove").pressed.emit()
	_check(card._member_rows[third].note().begins_with("Leaving the group"), "a departure on its way stays on the card")
	_check(card._bonus.get_child(0).text.begins_with("No bonus yet"), "without counting toward the bonus")
	card._disband.pressed.emit()
	_check(mate.ordered_leader == head.id, "disbanding away from Sol asks again")
	card._disband.pressed.emit()
	_check(mate.ordered_leader < 0 and list.card_of(head) == card and card.title().ends_with("breaking up"), "then it breaks up")
	sim.advance(300.0, false)
	main.refresh()
	_check(list.card_of(head) == null and list._about.visible, "and is gone once they have answered")
	for wide: Control in [list, picker]:
		_check(wide.get_combined_minimum_size().x <= 250.0, "it fits the panel: %s" % wide.get_combined_minimum_size().x)
	main.queue_free()
	await process_frame


# A frigate at Sol with a captain of a rank.
func _frigate_with(sim: Simulation, rank: Officer.Rank, years := 0) -> Ship:
	var ship := _add_ship(sim, "frigate")
	var officer := sim.roster._new_officer(Officer.Skill.TACTICS)
	sim.roster._enlist(officer)
	sim.roster._take_command(officer, ship, sim.now)
	officer.rank = rank
	officer.years_in_command = years
	return ship


# Puts ships under a lead ship in a squadron of its formation.
func _under(sim: Simulation, head: Ship, ships: Array, group_no: int, squadron_no: int) -> void:
	for ship: Ship in ships:
		if ship != head:
			Combat._follow(sim, ship, head, group_no, squadron_no)
	if ships.has(head):
		head.group_no = group_no
		head.squadron_no = squadron_no


func _test_groups() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var flag := _frigate_with(sim, Officer.Rank.COMMODORE)
	var second := _frigate_with(sim, Officer.Rank.CAPTAIN, 5)
	var third := _frigate_with(sim, Officer.Rank.CAPTAIN, 2)
	var rest: Array[Ship] = []
	for i in 6:
		rest.append(_frigate_with(sim, Officer.Rank.COMMANDER))
	_under(sim, flag, [flag, rest[0], rest[1]], 0, 0)
	_under(sim, flag, [second, rest[2], rest[3]], 0, 1)
	_under(sim, flag, [third, rest[4], rest[5]], 0, 2)
	var all := Combat.squadron(sim, flag)
	_check(all.size() == 9, "nine frigates sail together")
	var top := Combat.organize(sim, all, flag)
	_check(top.level == Combat.Level.GROUP and top.parts.size() == 3 and top.lead() == flag, "three squadrons: a group")
	_check(top.parts[1].lead() == second and top.parts[2].lead() == third,
			"each squadron away from the lead ship is led by its senior captain")
	_check(top.name() == "%s's group" % flag.name, "named for its lead ship")
	_check(Combat.drill(sim, rest[3], all) == Battle.GROUP_DRILL, "a group under a Commodore drills twice as well")
	_check(Combat.drill(sim, rest[3], all, true) == Battle.GROUP_DRILL, "and headquarters knows it")
	sim.roster.captain_of(flag).rank = Officer.Rank.CAPTAIN
	_check(Combat.drill(sim, rest[3], all) == Battle.SQUADRON_DRILL, "under a Captain, only its squadrons drill")
	sim.roster.captain_of(flag).rank = Officer.Rank.COMMODORE
	sim.roster.captain_of(third).rank = Officer.Rank.COMMANDER
	_check(Combat.drill(sim, rest[5], all) == 0, "a squadron under a Commander drills not at all")
	_check(Combat.drill(sim, rest[3], all) == Battle.GROUP_DRILL, "while the others still do")
	sim.roster.captain_of(third).rank = Officer.Rank.CAPTAIN
	var without: Array[Ship] = []
	without.assign(all.filter(func(s: Ship) -> bool: return s != rest[5] and s != rest[4]))
	_check(Combat.drill(sim, rest[3], without) == Battle.SQUADRON_DRILL, "two squadrons there are not a group")
	_check(Combat.drill(sim, third, without) == 0, "and a section has no drill")

	# A second group makes a fleet.
	var flag2 := _frigate_with(sim, Officer.Rank.COMMODORE)
	var more: Array[Ship] = []
	for i in 8:
		more.append(_frigate_with(sim, Officer.Rank.CAPTAIN))
	_under(sim, flag, [flag2, more[0], more[1]], 1, 0)
	_under(sim, flag, more.slice(2, 5), 1, 1)
	_under(sim, flag, more.slice(5, 8), 1, 2)
	all = Combat.squadron(sim, flag)
	top = Combat.organize(sim, all, flag)
	_check(top.level == Combat.Level.FLEET and top.parts.size() == 2, "two groups: a fleet")
	_check(top.parts[1].lead() == flag2, "its second group led by its Commodore")
	_check(top.name() == "%s's fleet" % flag.name, "a fleet the Admiral hasn't named")
	flag.formation_name = "Home Fleet"
	_check(Combat.organize(sim, all, flag).name() == "Home Fleet", "and one they have")
	_check(Combat.drill(sim, more[7], all) == Battle.GROUP_DRILL, "a fleet adds nothing to its groups' drill")
	_check(top.formal_units().size() == 1 + 2 + 6, "a fleet, two groups and six squadrons")

	# In battle, each ship fights with its drill.
	var clan := Raider.new()
	clan.hulls.assign([Battle.RAIDER_HULL])
	clan.track.legs.assign([Leg.stay(0, 0.0, 0.0, Leg.FOREVER)])
	var battle := sim.combat._fight(sim, clan, all, 0, false)
	_check(battle.units.filter(func(u: Battle.Unit) -> bool: return u.ours and u.drill == Battle.GROUP_DRILL).size()
			== all.size(), "every ship of the fleet fought with its group's drill")


func _test_group_reorganizing() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var flag := _frigate_with(sim, Officer.Rank.COMMODORE)
	var others: Array[Ship] = []
	for i in 9:
		others.append(_frigate_with(sim, Officer.Rank.CAPTAIN))
	var labels := func(ship: Ship) -> Array:
		return sim.combat.options(sim, ship).map(func(o: Combat.Option) -> String: return o.label)

	# Squadrons fill to six, then a new squadron starts.
	for i in 5:
		sim.combat.join(sim, others[i], flag)
	_check(Combat.squadron(sim, flag).size() == 6, "six in a squadron")
	_check(not Combat.can_join(sim, others[5], flag), "and no more")
	var options := sim.combat.options(sim, others[5])
	_check(options[0].current and options[0].move == Combat.Move.LEAVE, "a frigate on its own")
	var fresh: Array = options.filter(func(o: Combat.Option) -> bool: return o.head == flag and o.squadron_no < 0)
	_check(fresh.size() == 1 and options.filter(func(o: Combat.Option) -> bool:
			return o.head == flag and o.squadron_no >= 0).is_empty(),
			"only a new squadron has room: %s" % [labels.call(others[5])])
	sim.combat.reorganize(sim, others[5], fresh[0])
	_check(others[5].ordered_leader == flag.id and others[5].squadron_no == 1, "it starts a second squadron")
	# The next can go into either.
	options = sim.combat.options(sim, others[6])
	var into_second: Array = options.filter(func(o: Combat.Option) -> bool:
		return o.head == flag and o.squadron_no == 1)
	_check(into_second.size() == 1 and into_second[0].label.ends_with("%s's section" % others[5].name),
			"each squadron named in the menu: %s" % [into_second[0].label if into_second else ""])
	sim.combat.reorganize(sim, others[6], into_second[0])
	_check(others[6].squadron_no == 1, "and joins it")

	# A follower moves between squadrons of its own formation.
	options = sim.combat.options(sim, others[0])
	var current: Array = options.filter(func(o: Combat.Option) -> bool: return o.current)
	_check(current.size() == 1 and current[0].squadron_no == 0, "its own squadron is where it is")
	var move: Array = options.filter(func(o: Combat.Option) -> bool:
		return o.move == Combat.Move.JOIN and o.squadron_no == 1)
	sim.combat.reorganize(sim, others[0], move[0])
	_check(others[0].squadron_no == 1 and others[0].ordered_leader == flag.id, "it moves to the second")

	# The lead ship of a squadron away from the flag takes it off on its own.
	var top := Combat.formation(sim, flag, true)
	var second_lead := top.parts[1].lead()
	options = sim.combat.options(sim, second_lead)
	var detach: Array = options.filter(func(o: Combat.Option) -> bool: return o.move == Combat.Move.DETACH)
	_check(detach.size() == 1, "its leader can take the squadron away: %s" % [labels.call(second_lead)])
	sim.combat.reorganize(sim, second_lead, detach[0])
	_check(second_lead.ordered_leader < 0 and Combat.known_squadron(sim, second_lead).size() == 3,
			"and leads it on its own")
	_check(Combat.known_squadron(sim, flag).size() == 5, "leaving the flag's squadron")

	# A whole squadron is brought under another lead ship, as a squadron of its own.
	options = sim.combat.options(sim, second_lead)
	var merge: Array = options.filter(func(o: Combat.Option) -> bool:
		return o.move == Combat.Move.MERGE and o.head == flag)
	_check(merge.size() == 1 and merge[0].label.begins_with("Brings its squadron"), "%s" % [labels.call(second_lead)])
	sim.combat.reorganize(sim, second_lead, merge[0])
	top = Combat.formation(sim, flag, true)
	_check(top.ships.size() == 8 and top.parts.size() == 2, "two squadrons under the flag")
	for i in [7, 8]:
		sim.combat.join(sim, others[i], others[1])
	sim.combat.join(sim, others[1], null)
	var third_head := others[7]
	sim.combat.join(sim, others[8], third_head)
	sim.combat.join(sim, others[1], third_head)
	_check(Combat.known_squadron(sim, third_head).size() == 3, "a third squadron forms apart")
	options = sim.combat.options(sim, third_head)
	merge = options.filter(func(o: Combat.Option) -> bool: return o.move == Combat.Move.MERGE and o.head == flag)
	sim.combat.reorganize(sim, third_head, merge[0])
	top = Combat.formation(sim, flag, true)
	_check(top.level == Combat.Level.GROUP and top.parts.size() == 3, "and joins as the third: a group")
	_check(top.parts.all(func(u: Combat.Unit) -> bool: return u.ships.size() <= Combat.SQUADRON_MAX),
			"no squadron over six")

	# A group brought under another lead ship comes as a group: a fleet.
	var flag2 := _frigate_with(sim, Officer.Rank.COMMODORE)
	var group2: Array[Ship] = [flag2]
	for i in 8:
		group2.append(_frigate_with(sim, Officer.Rank.CAPTAIN))
	_under(sim, flag2, group2.slice(0, 3), 0, 0)
	_under(sim, flag2, group2.slice(3, 6), 0, 1)
	_under(sim, flag2, group2.slice(6, 9), 0, 2)
	_check(Combat.formation(sim, flag2, true).level == Combat.Level.GROUP, "another group")
	options = sim.combat.options(sim, flag2)
	merge = options.filter(func(o: Combat.Option) -> bool: return o.move == Combat.Move.MERGE and o.head == flag)
	_check(merge[0].label.begins_with("Brings its group"), "%s" % [merge[0].label])
	sim.combat.reorganize(sim, flag2, merge[0])
	top = Combat.formation(sim, flag, true)
	_check(top.level == Combat.Level.FLEET and top.parts.size() == 2 and top.ships.size() == 19, "a fleet of 19")
	_check(top.parts[1].lead() == flag2, "its second group still under its Commodore")
	# Taking a group away from the fleet.
	options = sim.combat.options(sim, flag2)
	detach = options.filter(func(o: Combat.Option) -> bool:
		return o.move == Combat.Move.DETACH and "group" in o.label)
	_check(detach.size() == 1, "the second group's leader can take it away: %s" % [labels.call(flag2)])
	sim.combat.reorganize(sim, flag2, detach[0])
	_check(Combat.formation(sim, flag2, true).level == Combat.Level.GROUP
			and Combat.formation(sim, flag, true).level == Combat.Level.GROUP, "two groups again")

	# Away from Sol, nothing changes.
	sim.order_ship(flag, sim.lanes[0][0])
	sim.advance(1.0, false)
	_check(sim.combat.options(sim, others[2]).is_empty(), "a group on its way isn't reorganized")


func _test_group_readiness() -> void:
	var sim := _with_clan(1)
	sim.raiders.clear()
	var flag := _frigate_with(sim, Officer.Rank.COMMODORE)
	var leads: Array[Ship] = [flag, _frigate_with(sim, Officer.Rank.CAPTAIN), _frigate_with(sim, Officer.Rank.CAPTAIN)]
	for i in 3:
		var ships: Array[Ship] = [leads[i], _frigate_with(sim, Officer.Rank.COMMANDER),
				_frigate_with(sim, Officer.Rank.COMMANDER)]
		_under(sim, flag, ships, 0, i)
	var lone := _frigate_with(sim, Officer.Rank.COMMANDER)
	sim.advance(92.0, false)
	var report := sim.readiness.draft()
	var group := report.led_by(flag.id, Combat.Level.GROUP)
	_check(group != null and group.members.size() == 9 and group.depth == 0, "the group has a line of its own")
	var first := report.led_by(flag.id, Combat.Level.SQUADRON)
	var last := report.led_by(leads[2].id, Combat.Level.SQUADRON)
	_check(first != null and last != null and first.depth == 1, "its squadrons too, set in under it")
	var at := report.entries.find(group)
	_check(at < report.entries.find(first) and report.entries.find(first) < report.entries.find(last),
			"group, then its squadrons")
	_check(report.entry_for(leads[2].id).depth == 2 and report.entry_for(lone.id).depth == 0,
			"ships under their squadrons, and a frigate on its own at the top")
	_check(group.captain_id == flag.captain, "its Commodore rates it")
	_check(last.captain_id == leads[2].captain, "each squadron's leader rates it")
	_check(group.staff.areas[Readiness.Area.PERSONNEL] <= first.staff.areas[Readiness.Area.PERSONNEL] + 1,
			"rated from its squadrons")
	sim = _with_clan(1)
	sim.raiders.clear()
	flag = _frigate_with(sim, Officer.Rank.CAPTAIN)
	for i in 3:
		var ships: Array[Ship] = [flag if i == 0 else _frigate_with(sim, Officer.Rank.CAPTAIN),
				_frigate_with(sim, Officer.Rank.CAPTAIN), _frigate_with(sim, Officer.Rank.CAPTAIN)]
		_under(sim, flag, ships, 0, i)
	sim.advance(92.0, false)
	group = sim.readiness.draft().led_by(flag.id, Combat.Level.GROUP)
	_check(group.staff.areas[Readiness.Area.PERSONNEL] >= 2, "without a Commodore, no better than C2 in personnel")


func _test_clans_grow() -> void:
	var sim := _with_clan(1)
	_enrich(sim)
	var clan := sim.raiders[0]
	for i in Raider.GROW_PLUNDER - 1:
		sim.combat.plundered(sim, clan)
	_check(clan.hulls.size() == 1, "a robbery or two is not enough")
	sim.combat.plundered(sim, clan)
	_check(clan.hulls.size() == 2 and clan.plunder == 0, "a few buy another ship")
	for i in 30:
		sim.combat.plundered(sim, clan)
	_check(clan.hulls.size() == Raider.MAX_GROWN, "up to %d on its own" % Raider.MAX_GROWN)

	clan.year_plunder = Raider.UPKEEP_PLUNDER
	sim.combat.new_year(sim, 365)
	_check(clan.hulls.size() == Raider.MAX_GROWN and clan.year_plunder == 0, "a big clan that robs enough keeps its ships")
	clan.hulls[1] = 1.0
	sim.combat.new_year(sim, 730)
	_check(clan.hulls.size() == Raider.MAX_GROWN - 1 and not clan.hulls.has(1.0), "one that doesn't loses its worst")
	for i in 20:
		sim.combat.new_year(sim, 730 + 365 * i)
	_check(clan.hulls.size() == Raider.RECRUITED, "but not below what it can recruit")

	sim = _with_clan(1)
	_enrich(sim)
	clan = sim.raiders[0]
	clan.fought = 300
	clan.beaten = true
	for i in 20:
		clan.year_plunder = 1
		sim.combat.new_year(sim, 365)
	_check(clan.hulls.size() == 1, "a clan beaten this year finds no recruits")
	for i in 20:
		sim.combat.new_year(sim, 1000)
	_check(clan.hulls.size() == 1, "nor does one that robbed nobody")
	for i in 20:
		clan.year_plunder = 1
		sim.combat.new_year(sim, 1000)
	_check(clan.hulls.size() == Raider.RECRUITED, "others do, now and then, up to %d" % Raider.RECRUITED)


func _test_clans_join() -> void:
	for watched in [false, true]:
		var sim := _with_clan(2)
		_enrich(sim)
		var big := sim.raiders[0]
		var here: int = big.track.legs[0].star
		var there := -1
		for next in sim.lanes[here]:
			if next != 0:
				there = next
		var small := Raider.new()
		small.name = "Small"
		small.hulls.assign([Battle.RAIDER_HULL])
		small.track.legs.assign([Leg.stay(there, 1.0, 0.0, Leg.FOREVER)])
		small.known_star = there
		sim.raiders.append(small)
		for ship in sim.ships:
			_place(ship, 0)
		if watched:
			_place(_ship_of(sim, "survey"), here)
		var tries := 0
		while small.joining == null and tries < 500:
			sim.combat.gather_clans(sim, 0)
			tries += 1
		_check(small.joining == big, "the smaller clan sets out to join the bigger one")
		_check(Combat.is_gathering(sim, big) and Combat.is_gathering(sim, small), "both are busy meeting")
		sim.advance(Simulation.JUMP_DAYS + 3.0, false)
		_check(small.destroyed and small.joined == big and small.band() == big, "they are one band")
		_check(big.hulls.size() == 3, "with all their ships")
		sim.advance(60.0, false)
		_check(small.known_joined == watched, "headquarters hears of it only if someone saw it")
		_check(small.is_known() != watched, "and then stops looking for the small clan")

	# Two that would be too many together stay apart.
	var sim := _with_clan(Raider.MAX_BAND - 1)
	var other := Raider.new()
	other.hulls.assign([Battle.RAIDER_HULL, Battle.RAIDER_HULL])
	other.track.legs.assign([Leg.stay(sim.raiders[0].track.legs[0].star, 1.0, 0.0, Leg.FOREVER)])
	sim.raiders.append(other)
	for i in 200:
		sim.combat.gather_clans(sim, 0)
	_check(other.joining == null, "no band bigger than %d" % Raider.MAX_BAND)


# The annual readiness request: the Admiral asks for a split of the budget, the council
# answers with the Q4 report, and what it cuts shares the blame at the next review.
func _test_readiness_request() -> void:
	var sim := Simulation.new(7, "Middle")
	var eco := sim.economy
	var gov := sim.government
	var sum := func(split: Array) -> int:
		var total := 0
		for share: int in split:
			total += share
		return total
	_check(sum.call(eco.split) == 100 and eco.split.all(func(x: int) -> bool: return x % Economy.SPLIT_STEP == 0),
			"the first split adds up to 100 in steps of 5: %s" % [eco.split])
	_check(eco.split[Economy.Priority.OM] >= gov.om_floor(sim), "and pays the upkeep, with room for repairs")
	_check(Government.round_split([33.4, 26.6, 40.0]) == [35, 25, 40], "shares round to steps that add up")
	_check(Government.apply_floor([20, 30, 50], 45) == [45, 30, 25], "O&M is raised to the floor from Procurement first")
	_check(Economy.om_floor(20.0, 6.0) == 35, "the floor: upkeep's 30% and one step more")
	_check(Roster.recruits_for(20) == 2 and Roster.recruits_for(30) == 3 and Roster.recruits_for(45) == 4
			and Roster.recruits_for(5) == 1, "recruits by Personnel share")

	eco.request = [40, 25, 35]
	eco.set_request(Economy.Priority.OM, 52)
	_check(eco.request == [50, 25, 25], "a raise in one share comes out of Procurement first: %s" % [eco.request])
	# A year when upkeep needs more than last year's share, as when the fleet has grown.
	eco.request = [40, 25, 35]
	eco.set_request(Economy.Priority.OM, 60, 60)
	_check(eco.request == [60, 25, 15], "O&M is raised to the floor: %s" % [eco.request])
	eco.set_request(Economy.Priority.PERSONNEL, 20, 60)
	_check(eco.request == [60, 20, 20], "and the rest can still be moved: %s" % [eco.request])
	eco.set_request(Economy.Priority.PROCUREMENT, 45, 60)
	_check(eco.request == [60, 0, 40], "but not out of O&M: %s" % [eco.request])
	eco.set_request(Economy.Priority.OM, 40, 60)
	_check(eco.request == [60, 0, 40], "which stays at the floor: %s" % [eco.request])
	eco.request = [50, 25, 25]
	eco.set_request(Economy.Priority.PROCUREMENT, 75)
	_check(eco.request == [25, 0, 75] and sum.call(eco.request) == 100, "then out of the others: %s" % [eco.request])

	# How far the council pulls the request toward its own split.
	for member in gov.councillors:
		member.relationship = 50.0
	eco.request = [60, 20, 20]
	gov.confidence = 100.0
	_check(gov.forecast_answer(sim, 365).enacted == [60, 20, 20], "at Confidence 100 the request stands")
	gov.confidence = 0.0
	var council := Government.round_split(gov.preference([]))
	_check(gov.forecast_answer(sim, 365).enacted == Government.apply_floor(council, gov.om_floor(sim)),
			"at Confidence 0 the council's own split: %s" % [gov.forecast_answer(sim, 365).enacted])
	gov.confidence = 50.0
	var half := gov.forecast_answer(sim, 365)
	_check(half.enacted[0] < 60 and half.enacted[0] > council[0], "at 50, halfway: %s" % [half.enacted])
	_check(half.cuts[Economy.Priority.OM] and not half.cuts[Economy.Priority.PERSONNEL], "cutting O&M by 10 or more is a cut")
	for member in gov.councillors:
		member.relationship = 70.0
	_check(gov.forecast_answer(sim, 365).enacted == [60, 20, 20] and gov.forecast_answer(sim, 365).backers.all(
			func(b: bool) -> bool: return b), "Loyal councillors back the request")

	# Evidence from the year's reports.
	for member in gov.councillors:
		member.relationship = 50.0
	gov.confidence = 0.0
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, sim.lanes[0][0])
	frigate.hull = 4.0
	frigate.known_hull = 4.0
	var unbacked := gov.forecast_answer(sim, 365).enacted[0]
	sim.advance(92.0, false)
	var report := sim.readiness.draft()
	_check(report.issues.any(func(i: Readiness.Issue) -> bool: return i.kind == Readiness.Problem.REPAIRS),
			"the report lists the damage")
	sim.readiness.approve(sim)
	var evidence := sim.readiness.evidence(0.0, 365.0)
	_check(evidence[Economy.Priority.OM] and not evidence[Economy.Priority.PERSONNEL], "damage backs O&M")
	var backed := gov.forecast_answer(sim, 365)
	_check(backed.enacted[0] > unbacked, "a raise the reports back is pulled back less: %d vs %d" % [backed.enacted[0], unbacked])
	sim.readiness._misreports.append(100.0)
	_check(not sim.readiness.evidence(0.0, 365.0)[Economy.Priority.OM], "misreporting found out voids the evidence")
	sim.readiness._misreports.clear()

	# The Q4 report carries the request; approving it splits the new year's money.
	for member in gov.councillors:
		member.relationship = 70.0
	while sim.now < 366.0:
		sim.advance(1.0, false)
	report = sim.readiness.draft()
	_check(report != null and report.quarter == 4, "the fourth-quarter report waits")
	var y2 := eco.this_year()
	var money := eco.funds + eco.om_funds + y2.personnel
	eco.request = [55, 20, 25]
	sim.readiness.approve(sim)
	_check(report.answer != null and report.answer.year == 2 and gov.answer_for(2) == report.answer, "the council answers for Year 2")
	_check(eco.split == [55, 20, 25] and y2.split == eco.split and y2.asked == [55, 20, 25], "a Loyal council enacts it")
	_check(is_equal_approx(eco.funds + eco.om_funds + y2.personnel, money), "the money is split again, none lost")
	_check_near(y2.personnel, y2.budget * 0.2, "Personnel's share is paid")
	_check(absf(y2.money_in() - (y2.spent() + eco.funds + eco.om_funds - eco.shortfall)) < 1e-6, "and the year still adds up")
	_check(eco.request == eco.split, "next year's request starts from this split")

	# A cut shares the blame at the next review.
	var review := Review.new()
	review.year = 2
	var mandate := Mandate.new(Mandate.Kind.FRIGATES, -1, 3.0)
	mandate.state = Mandate.State.FAILED
	review.settled.append(mandate)
	review.partial[mandate] = 0.0
	var member: Councillor = gov.councillors[0]
	var blamed := member.score(review, 50.0)
	review.cuts = [false, false, true]
	_check(member.score(review, 50.0) > blamed, "with Procurement cut, a failed frigate mandate counts half")


# The Personnel share sets recruits, course places and patience ashore.
func _test_personnel_share() -> void:
	var sim := Simulation.new(7, "Middle")
	var roster := sim.roster
	sim.economy.split = [40, 10, 50]
	_check(Roster.course_places(10) == 1, "one course place per 10 points")
	for candidate in roster.candidates.slice(0, 2):
		roster.recruit(sim, candidate)
	var idle := roster.idle()
	var waiting: Array = roster.officers.filter(func(o: Officer) -> bool:
		return o.status == Officer.Status.IDLE and o.can_train())
	if waiting.size() >= 2:
		roster.train(sim, waiting[0], Officer.Skill.TACTICS)
		_check(waiting[0].status == Officer.Status.TRAINING, "the first takes the place")
		_check(roster.training_bar(sim, waiting[1]) == "The only course place is taken: %s has it until Day %d." % [
				waiting[0].name, waiting[0].back_from_course], "the second waits, and is told for whom")
		_check(PostingMoves.bar(sim, waiting[1], Officer.Skill.TACTICS) == roster.training_bar(sim, waiting[1]), "wherever they are sent from")
		var card := OfficerCard.new()
		card.selected = true
		card.show_officer(sim, waiting[1])
		_check(card._train_bar.visible and card._train_bar.text.contains(waiting[0].name) and card._train.disabled, "the card says so")
		card.selected = false
		card.show_officer(sim, waiting[1])
		_check(not card._train_bar.visible, "but not when it is small")
		card.selected = true
		card.show_officer(sim, waiting[0])
		_check(not card._train_bar.visible, "nor to the one on the course")
		sim.economy.split = [40, 20, 40]
		_check(roster.training_bar(sim, waiting[1]) == "", "a bigger share opens another")
		card.show_officer(sim, waiting[1])
		_check(not card._train_bar.visible and not card._train.disabled, "and the card lets them go")
		card.free()
		roster.train(sim, waiting[1], Officer.Skill.TACTICS)
		waiting[1].back_from_course += 30
		_check(roster.places_taken(sim).begins_with("All 2 course places are taken. The next is free on Day %d, when %s" % [
				waiting[0].back_from_course, waiting[0].name]), "with more places it names the first to finish")
		sim.economy.split = [40, 10, 50]
		_check(roster.places_taken(sim).contains("Day %d, when %s" % [waiting[1].back_from_course, waiting[1].name]),
				"after a cut, one place is free only when both have finished")
		sim.economy.split = [40, 5, 55]
		_check(roster.places_taken(sim).contains("too small"), "a tiny share pays for none")
	else:
		_check(false, "two officers ashore to train: %d" % idle.size())
	roster.recruits_left = 2
	sim.economy.split = [40, 20, 40]
	roster.personnel_changed(20, 40)
	_check(roster.recruits_left == 4, "a raise mid-year brings more recruits")


func _test_rivals_placed() -> void:
	var counts := {}
	var strong := true
	var apart := true
	var held := true
	for era_name in Era.NAMES:
		for seed_value: int in [1977, 42, 7, 99, 1234, 5150]:
			var sim := Simulation.new(seed_value, era_name)
			var list := sim.rivals.list
			counts[list.size()] = true
			strong = strong and list.any(func(r: Rival) -> bool: return r.warships >= Rivals.STRONG)
			for rival in list:
				var from_home := sim.count_hops([rival.home])
				held = held and rival.home != 0 and rival.values[0] != rival.values[1]
				for id in rival.systems:
					held = held and sim.stars[id].rival == rival.id and id != 0
				for other in list:
					if other != rival:
						apart = apart and from_home[other.home] >= Rivals.APART
	_check(counts.keys().all(func(n: int) -> bool: return n >= 1 and n <= Rivals.MOST) and counts.size() > 1,
			"one to three rivals, and not always the same number")
	_check(strong, "at least one rival is strong enough to be dangerous")
	_check(held, "a rival holds its home and its colonies, never Sol, with two different values")
	_check(apart, "rivals' homes are well apart")


func _test_rival_values() -> void:
	_check(Rival.divided(Rival.Value.SELF_DIRECTION, Rival.Value.CONFORMITY), "opposites on the circle divide a state")
	_check(not Rival.divided(Rival.Value.POWER, Rival.Value.SECURITY), "neighbors don't")
	_check(not Rival.divided(Rival.Value.UNIVERSALISM, Rival.Value.SELF_DIRECTION)
			and Rival.divided(Rival.Value.UNIVERSALISM, Rival.Value.POWER), "the circle wraps around")
	var rival := Rival.new()
	rival.values.assign([Rival.Value.POWER, Rival.Value.STIMULATION])
	_check_near(rival.trait_of("aggression"), 1.5625, "two values that agree add up")
	rival.values.assign([Rival.Value.STIMULATION, Rival.Value.TRADITION])
	rival.leading = 1
	_check(rival.is_divided() and rival.trait_of("aggression") == 1.0 and rival.trait_of("grudge") == Rival.HIGH,
			"in a divided state only the leading value counts")


# A rival on its own, for the ladder tests: no other rivals, no raiders, nothing of the
# Admiral's near it unless a test puts it there.
func _lone_rival(intention: Rival.Intention) -> Array:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	var rival := sim.rivals.list[0]
	sim.rivals.list.assign([rival])
	rival.intention = intention
	rival.values.assign([Rival.Value.POWER, Rival.Value.STIMULATION])
	rival.step = Rival.Step.QUIET
	return [sim, rival]


# A star near the rival that it doesn't hold, at a given number of jumps from its space.
func _near_rival(sim: Simulation, rival: Rival, jumps: int) -> int:
	for star in sim.stars:
		if star.id != 0 and star.rival < 0 and rival.reach[star.id] == jumps and sim.rivals._route_ok(sim, rival, star.id):
			return star.id
	return -1


func _test_rival_ladder() -> void:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var highest := 0
	for quarter in range(1, 13):
		sim.rivals.weigh(sim, rival, quarter * 91)
		highest = maxi(highest, rival.step)
	_check(rival.step == Rival.Step.CLAIMS and highest == Rival.Step.CLAIMS,
			"an expansionist climbs to claims, but has nothing of the Admiral's to shadow")
	_check(not rival.claims.is_empty() and not rival.scout.is_home(12 * 91 + 1), "it claims systems and sends scouts")
	var claimed := sim.stars[rival.claims[0]]
	_check(claimed.rival_claim == rival.id and claimed.rival_claim_known < 0, "headquarters hears of a claim later")
	# A colony near its border gives it something to shadow.
	var site := _near_rival(sim, rival, 2)
	sim.stars[site].outpost = true
	sim.economy.found_colony(sim, sim.stars[site], sim.stars[site].main_body, 0.0)
	for quarter in range(13, 25):
		sim.rivals.weigh(sim, rival, quarter * 91)
	_check(rival.step == Rival.Step.SHADOWING and rival.shadow.target == site, "then it shadows the colony")
	_check(rival.history.size() >= 3 and rival.highest_step() == Rival.Step.SHADOWING, "its history records each step")
	_check(rival.step <= Rival.TOP_STEP, "no rival goes past shadowing yet")


func _test_rival_deterrence() -> void:
	# An opportunist backs down when the Admiral's frigates are within its reach.
	var pair := _lone_rival(Rival.Intention.OPPORTUNIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	rival.step = Rival.Step.SHADOWING
	rival.warships = 2
	var post := _near_rival(sim, rival, 2)
	for i in 4:
		_place(_add_ship(sim, "frigate"), post)
	_seen(sim)
	for quarter in range(1, 9):
		sim.rivals.weigh(sim, rival, quarter * 91)
	_check(rival.step == Rival.Step.QUIET and rival.deterred >= 4, "frigates in reach deter an opportunist")

	# Frigates near its border are what provoke a defensive rival, and it calms down once they go.
	pair = _lone_rival(Rival.Intention.DEFENSIVE)
	sim = pair[0]
	rival = pair[1]
	post = _near_rival(sim, rival, 1)
	var frigates: Array[Ship] = []
	for i in 2:
		frigates.append(_add_ship(sim, "frigate"))
		_place(frigates[-1], post)
	_seen(sim)
	for quarter in range(1, 13):
		sim.rivals.weigh(sim, rival, quarter * 91)
	_check(rival.step == Rival.Step.SHADOWING and rival.shadow.target == post,
			"frigates on its border provoke a defensive rival into shadowing them")
	for ship in frigates:
		_place(ship, 0)
	_seen(sim)
	for quarter in range(13, 41):
		sim.rivals.weigh(sim, rival, quarter * 91)
	_check(rival.step == Rival.Step.QUIET, "and it calms down once they leave")


func _test_rival_claims() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.roster.danger = 0.0
	var rival := sim.rivals.list[0]
	var ship := _ship_of(sim, "colony")
	var site := _first_site(sim)
	site.rival_claim = rival.id
	sim.order_ship(ship, site.id)
	sim.advance(400.0, false)
	_check(ship.alive and not site.outpost, "settlers won't land in a system a rival has claimed")
	_check(site.rival_claim_known == rival.id, "and headquarters learns of the claim from them")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("won't land")),
			"the colony ship reports it")
	_check(not sim.government._is_site(sim, site), "the council won't ask for a claimed system")

	# A mandate to settle a system that a rival then claims is withdrawn, not failed.
	sim = Simulation.new(42, "Middle")
	rival = sim.rivals.list[0]
	site = _first_site(sim)
	var gov := sim.government
	var mandate := Mandate.new(Mandate.Kind.SETTLE_STAR, site.id)
	mandate.start(sim)
	mandate.deadline_year = 1
	gov.mandates.append(mandate)
	gov.councillors[0].project = Mandate.new(Mandate.Kind.SETTLE_STAR, site.id)
	site.rival_claim = rival.id
	site.rival_claim_known = rival.id
	sim.advance(400.0, false)
	_check(not gov.mandates.has(mandate) and mandate.state == Mandate.State.OPEN
			and not gov.reviews[0].settled.has(mandate), "the council withdraws the mandate, and the review ignores it")
	_check(gov.councillors[0].project == null, "a councillor drops a project to settle it")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("Mandate withdrawn")),
			"headquarters is told")


func _test_rival_contacts() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var post := _near_rival(sim, rival, 2)
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, post)
	rival.shadow.count = 2
	sim.rivals._dispatch(sim, rival.shadow, 0, post, 120.0)
	sim.rivals._dispatch(sim, rival.scout, 0, 0, 20.0)
	sim.advance(300.0, false)
	var at_post := sim.stars[post].full_name()
	var shadowing := sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("CONTACT: 2 unidentified ships at %s" % at_post))
	_check(shadowing.size() == 1 and shadowing[0].text.contains("holding station"),
			"warships holding station are reported once, not every few weeks, and not known at first")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("IDENTIFIED: the ships at %s are 2 warships of %s" % [at_post, rival.name])),
			"then the frigate works out whose they are")
	_check(rival.shadow.known_star == post and rival.shadow.known_identified, "headquarters marks where they were seen")
	var at_sol := sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("CONTACT: ") and e.text.contains("at Sol on Day"))
	_check(at_sol.any(func(e: Simulation.LogEntry) -> bool:
		return e.text.contains("scout ship of " + rival.name) or e.text.contains("an unidentified ship")),
			"home sensors see a scout at Sol")
	_check(rival.scout.is_home(300.0) and rival.shadow.is_home(300.0), "both go home afterward")
	# Without the Admiral's ships or outposts there, nobody sees them.
	pair = _lone_rival(Rival.Intention.HOSTILE)
	sim = pair[0]
	rival = pair[1]
	sim.rivals._dispatch(sim, rival.shadow, 0, _near_rival(sim, rival, 2), 60.0)
	sim.advance(200.0, false)
	_check(not rival.shadow.is_known(), "unwatched systems tell headquarters nothing")


# Ships at Sol that nobody can name alarm the Hawks and the public; a frigate on guard helps.
func _test_ships_at_sol() -> void:
	# What a visit costs with the Hawks and does to the public, and the alarms raised.
	var visit := func(warships: bool, known: bool, guarded: bool, treaty := false, visits := 1) -> Array:
		var pair := _lone_rival(Rival.Intention.HOSTILE)
		var sim: Simulation = pair[0]
		var rival: Rival = pair[1]
		var frigate := _ship_of(sim, "frigate")
		_place(frigate, 0 if guarded else _near_rival(sim, rival, 2))
		if treaty:
			rival.trust = Rival.TRUST_DEEP
		var hawk: Councillor = sim.government.councillors.filter(
				func(c: Councillor) -> bool: return c.faction == Councillor.Faction.HAWKS)[0]
		var before := hawk.relationship
		var ships := rival.shadow if warships else rival.scout
		if warships:
			ships.count = 2
			ships.hulls.assign([Battle.FRIGATE_HULL, Battle.FRIGATE_HULL])
		for i in visits:
			ships.asked_by = -1
			ships.known_identified = known
			ships.asked_by = 20 + Rivals.ALARM_AFTER
			sim.rivals._ask_about(sim, ships, 20)
			_check(known or hawk.relationship == before or i > 0, "nobody is alarmed at once")
			sim.rivals._ask_about(sim, ships, 20 + Rivals.ALARM_AFTER)
		return [before - hawk.relationship, sim.opinion.appetite - 50.0, _reports_with(sim, "ALARM:"),
				_reports_with(sim, rival.name)]
	var stranger: Array = visit.call(false, false, false)
	_check(stranger[0] == 2.0 and stranger[1] > 0.0 and stranger[2] == 1, "a ship nobody can name alarms the Hawks and the public")
	_check(stranger[3] == 0, "and the report doesn't give away whose it is")
	_check(visit.call(false, false, false, true) == stranger, "nor does how much it matters")
	var strangers: Array = visit.call(true, false, false)
	_check(strangers[0] > stranger[0], "several alarm more than one")
	_check(visit.call(false, false, true)[0] == stranger[0] / 2.0, "a frigate on guard calms them")
	var scout: Array = visit.call(false, true, false)
	_check(scout[0] < stranger[0] and scout[0] > 0.0, "a scout everyone knows is less of a worry")
	_check(visit.call(false, true, true)[2] == 0 and visit.call(false, true, false, true)[2] == 0,
			"and none with a frigate there, or from a rival that trusts us")
	var warships: Array = visit.call(true, true, false)
	_check(warships[0] > strangers[0] and warships[1] > scout[1], "a rival's warships alarm most")
	_check(visit.call(true, true, false, true)[0] == warships[0] / 2.0, "less from a rival that trusts us")
	_check(visit.call(false, false, false, false, 3) == stranger, "once in half a year at most")
	# In play: the contact warns of it, and the alarm says what to do.
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	_place(_ship_of(sim, "frigate"), _near_rival(sim, pair[1], 2))
	var said := func(text: String) -> bool:
		return sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains(text))
	for i in 12:
		if not said.call("ALARM: after 5 days"):
			sim.rivals._alarms.clear()
			sim.rivals._dispatch(sim, pair[1].scout, roundi(sim.now), 0, 20.0)
			sim.advance(120.0, false)
	_check(said.call("The council wants to know whose it is within 5 days."), "the contact says the council is waiting")
	_check(said.call("ALARM: after 5 days nobody can say") and said.call("A frigate at Sol identifies ships sooner"),
			"then the alarm says what would help")


# Rival warships sent somewhere to stay, on a mission.
func _station(rival: Rival, star: int, mission: Rival.Mission, count := 2) -> Rival.Detachment:
	var detachment := rival.shadow
	detachment.mission = mission
	detachment.count = count
	detachment.hulls.assign(range(count).map(func(_i: int) -> float: return Battle.FRIGATE_HULL))
	detachment.track.legs.assign([Leg.stay(star, 1.0, 0.0, Leg.FOREVER)])
	detachment.target = star
	detachment.home_by = Leg.FOREVER
	return detachment


func _armed(sim: Simulation, star: int, traits: Array = []) -> Ship:
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, star)
	var captain := sim.roster.captain_of(frigate)
	if captain and not traits.is_empty():
		captain.traits.assign(traits)
	return frigate


func _test_warship_battle() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	var frigate := _armed(sim, star)
	var detachment := _station(rival, star, Rival.Mission.CLASH, 2)
	var warships := rival.warships
	var battle := sim.rivals.fight(sim, detachment, [frigate], 5, Battle.Cause.THEY_FIRED)
	var theirs := battle.units.filter(func(u: Battle.Unit) -> bool: return not u.ours)
	_check(theirs.size() == 2 and theirs.all(func(u: Battle.Unit) -> bool: return u.frigate and u.full == Battle.FRIGATE_HULL),
			"rival warships fight as frigates of their own make")
	_check(battle.text.begins_with("BATTLE: %s met 2 warships of %s" % [frigate.name, rival.name])
			and battle.text.contains("They fired first."), "the report says whose they were and who fired: " + battle.text)
	_check(rival.warships == warships - (2 - detachment.hulls.size()) and detachment.identified,
			"the rival loses the warships it lost, and everyone knows whose they were")


func _test_harassment() -> void:
	var pair := _lone_rival(Rival.Intention.OPPORTUNIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	var cargo_transport := _ship_of(sim, "cargo")
	cargo_transport.has_supplies = false
	cargo_transport.cargo = 3.0
	cargo_transport.track.legs.assign([Leg.stay(star, 0.5, 0.0, Leg.FOREVER)])
	var detachment := _station(rival, star, Rival.Mission.HARASS)
	sim.rivals._on_station(sim, detachment, 1)
	_check(cargo_transport.cargo == 0.0, "warships impound a lone cargo transport's cargo")
	sim.advance(200.0, false)
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("HARASSED: 2 warships of")),
			"headquarters hears who did it")
	_check(rival.harassed_heard > 0.0, "and remembers it")

	# Under hold fire a frigate can only try to face them down; it never fights.
	var frigate := _armed(sim, star)
	rival.rules = Rival.Rules.HOLD_FIRE
	var faced := 0
	for attempt in 40:
		cargo_transport.cargo = 3.0
		detachment.stopped.clear()
		sim.rivals._harass(sim, detachment, star, 400 + attempt)
		faced += int(cargo_transport.cargo > 0.0)
	_check(detachment.fought < 0 and faced > 0 and faced < 40,
			"under hold fire the frigate faces them down sometimes, and never fires: %d of 40" % faced)
	# Under defend it fights for the cargo transport when they won't back off, if it isn't outnumbered.
	rival.rules = Rival.Rules.DEFEND
	cargo_transport.cargo = 3.0
	detachment.stopped.clear()
	sim.rivals._harass(sim, detachment, star, 450)
	_check(detachment.fought < 0, "one frigate stands aside from two warships")
	detachment.hulls.resize(1)
	detachment.count = 1
	for attempt in 40:
		if detachment.fought >= 0 or detachment.hulls.is_empty():
			break
		cargo_transport.cargo = 3.0
		detachment.stopped.clear()
		sim.rivals._harass(sim, detachment, star, 500 + attempt * 20)
	_check(detachment.fought >= 500, "under defend the frigate fights for the cargo transport")


func _test_border_clashes() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var colony := sim.economy.colony_at(star)
	colony.stock = 5.0
	var detachment := _station(rival, star, Rival.Mission.CLASH, 3)
	sim.rivals._on_station(sim, detachment, 1)
	_check(is_equal_approx(colony.stock, 5.0 - Rivals.OUTPOST_TAKE) and colony.unrest >= Rivals.OUTPOST_UNREST,
			"with no frigate there, they raid the outpost")
	sim.rivals._on_station(sim, detachment, 2)
	_check(is_equal_approx(colony.stock, 5.0 - Rivals.OUTPOST_TAKE), "once a trip")
	detachment.raided = false
	_place(_add_ship(sim, "frigate"), star)
	sim.rivals._on_station(sim, detachment, 3)
	_check(detachment.fought == 3, "on its next trip, a frigate there is fired on")
	_check(detachment.hulls.is_empty() or detachment.home_by < Leg.FOREVER, "and then they go home")
	sim.advance(300.0, false)
	_check(rival.clashed_heard > 0.0 and sim.log_entries.any(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("COUNCIL: the Hawks moved to set the rules of engagement toward %s to engage" % rival.name)),
			"the Hawks move to engage")


func _test_incidents() -> void:
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	var frigate := _armed(sim, star, [Officer.Trait.BOLD, Officer.Trait.GLORY_SEEKER, Officer.Trait.MAVERICK])
	frigate.posture = Ship.Posture.AGGRESSIVE
	var detachment := _station(rival, star, Rival.Mission.SHADOW)
	detachment.target = -1
	var calm := _add_ship(sim, "frigate")
	_place(calm, star)
	calm.posture = Ship.Posture.PEACEFUL
	for day in range(1, 400):
		if detachment.fought >= 0:
			break
		sim.rivals._fleet_fires(sim, detachment, star, day)
	_check(detachment.fought > 0, "a hot-headed captain fires on unidentified ships")
	sim.advance(float(detachment.fought), false)
	while sim.rivals.incidents.is_empty() and sim.now < 800.0:
		sim.advance(1.0, false)
	var incidents := sim.rivals.open_incidents()
	_check(incidents.size() == 1 and incidents[0].battle.cause == Battle.Cause.INCIDENT
			and incidents[0].ship == frigate, "the Admiral hears of an incident to decide")
	_check(rival.stirred > 0.0, "the rival takes it as provocation")
	var dove: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.DOVES)[0]
	var before := dove.relationship
	sim.rivals.decide(sim, incidents[0], Rivals.Choice.REPRIMAND)
	_check(dove.relationship > before and sim.rivals.open_incidents().is_empty(), "a reprimand pleases the Doves")

	# Left undecided, the fleet takes silence as standing by the captain.
	var battle := sim.rivals.fight(sim, _station(rival, star, Rival.Mission.SHADOW), [frigate], roundi(sim.now),
			Battle.Cause.INCIDENT)
	battle.instigator = frigate
	sim.advance(400.0, false)
	_check(sim.rivals.incidents.size() == 2 and sim.rivals.incidents[1].choice == Rivals.Choice.STAND_BY,
			"silence means standing by the captain")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("PROTEST: ")),
			"the rival protests")

	# A false report may be found out, and Doves mind it twice as much.
	battle = sim.rivals.fight(sim, _station(rival, star, Rival.Mission.SHADOW), [calm], roundi(sim.now),
			Battle.Cause.INCIDENT)
	while sim.rivals.open_incidents().is_empty():
		sim.advance(1.0, false)
	var incident: Rivals.Incident = sim.rivals.open_incidents()[0]
	sim.rivals.decide(sim, incident, Rivals.Choice.COVER_UP)
	incident.exposed_day = sim.now + 5.0
	sim.advance(400.0, false)
	_check(incident.exposed and sim.government.reviews.back().notes.any(func(n: String) -> bool:
		return n.contains("as a raider fight") and n.contains("twice that for Doves")), "a cover-up found out costs at the review")


func _test_breaking_the_rules() -> void:
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	var frigate := _armed(sim, star)
	frigate.posture = Ship.Posture.AGGRESSIVE
	var detachment := _station(rival, star, Rival.Mission.SHADOW, 1)
	detachment.target = -1
	detachment.identified = true
	for day in range(1, 200):
		sim.rivals._fleet_fires(sim, detachment, star, day)
	_check(detachment.fought < 0, "under defend, frigates leave identified warships alone")
	frigate.engage_rivals = true
	for day in range(200, 400):
		if detachment.fought >= 0:
			break
		sim.rivals._fleet_fires(sim, detachment, star, day)
	_check(detachment.fought >= 200, "told to fire on them, a frigate does")
	var outnumbered := _station(rival, star, Rival.Mission.SHADOW, 2)
	outnumbered.identified = true
	outnumbered.fought = -1000
	for day in range(1, 100):
		sim.rivals._fleet_fires(sim, outnumbered, star, 400 + day)
	_check(outnumbered.fought < 0, "but not against more warships than it has frigates")
	detachment = _station(rival, star, Rival.Mission.SHADOW, 1)
	detachment.identified = true
	detachment.fought = -1000
	# Whatever the last fight did to it, and wherever it went for repairs.
	frigate.damaged = false
	frigate.hull = Ship.FULL_HULL
	frigate.salvos = Ship.FULL_SALVOS
	_place(frigate, star)
	for day in range(500, 700):
		if detachment.fought >= 0:
			break
		sim.rivals._fleet_fires(sim, detachment, star, day)
	sim.advance(float(detachment.fought) + 200.0, false)
	var noted: Array[String] = []
	for note: Array in sim.government._rival_notes:
		noted.append(note[0])
	for review in sim.government.reviews:
		noted.append_array(review.notes)
	_check(rival.breach_heard > 0.0 and noted.any(func(n: String) -> bool:
		return n.begins_with("Fired on %s's warships against the council's rules" % rival.name)), "the review counts it")
	# With the rules at engage it is no breach.
	pair = _lone_rival(Rival.Intention.DEFENSIVE)
	sim = pair[0]
	rival = pair[1]
	rival.rules = Rival.Rules.ENGAGE
	frigate = _armed(sim, star)
	frigate.posture = Ship.Posture.AGGRESSIVE
	detachment = _station(rival, star, Rival.Mission.SHADOW, 1)
	detachment.target = -1
	detachment.identified = true
	for day in range(1, 200):
		if detachment.fought >= 0:
			break
		sim.rivals._fleet_fires(sim, detachment, star, day)
	sim.advance(300.0, false)
	_check(detachment.fought > 0 and sim.government._rival_notes.is_empty() and rival.breach_heard < 0.0,
			"under engage, attacking is within the rules")


func _test_ultimatums() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var cargo_transport := _add_ship(sim, "cargo")
	cargo_transport.ordered_duty = Duty.new(0, star)
	cargo_transport.duty = cargo_transport.ordered_duty
	rival.step = Rival.Step.ULTIMATUM
	sim.rivals._issue_ultimatum(sim, rival, 10)
	var ultimatum := sim.rivals.open_ultimatum(rival)
	_check(ultimatum != null and ultimatum.demand == Rivals.Demand.HAND_OVER and ultimatum.star == star,
			"it demands the small colony near its border")
	_check(sim.rivals.open_ultimatums().is_empty(), "nothing to answer before it arrives")
	sim.rivals.heard_ultimatum(sim, rival, 30.0)
	_check(ultimatum.is_open() and is_equal_approx(ultimatum.deadline, 30.0 + Rivals.ANSWER_DAYS),
			"once it arrives the Admiral has a while to answer")
	var hawk: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.HAWKS)[0]
	var liked := hawk.relationship
	sim.rivals.answer(sim, ultimatum, Rivals.Answer.GIVE_IN)
	_check(sim.economy.colony_at(star) == null and sim.stars[star].rival == rival.id
			and rival.systems.has(star) and not sim.stars[star].outpost, "giving in hands the colony over")
	_check(cargo_transport.ordered_duty == null, "and ends the route that served it")
	_check(hawk.relationship < liked, "the Hawks think less of the fleet")
	_check(rival.step <= Rival.Step.CLAIMS and sim.rivals.available_top(sim, rival, roundi(sim.now) + 30) <= Rival.Step.CLAIMS,
			"the rival is content for a while")
	_check(sim.rivals.open_ultimatum(rival) == null, "and the ultimatum is settled")

	# With no small colony near, it demands the fleet keep away. Silence is a refusal.
	rival.content_until = -1.0
	rival.step = Rival.Step.ULTIMATUM
	sim.rivals._issue_ultimatum(sim, rival, 100)
	ultimatum = sim.rivals.open_ultimatum(rival)
	_check(ultimatum.demand == Rivals.Demand.PULL_BACK, "with no small colony near, it demands the fleet keep away")
	sim.rivals.heard_ultimatum(sim, rival, 120.0)
	sim.rivals._follow_up_ultimatums(sim, 120 + Rivals.ANSWER_DAYS)
	_check(ultimatum.answer == Rivals.Answer.REFUSE and rival.refused_day == 120.0 + Rivals.ANSWER_DAYS,
			"left unanswered, it takes silence as a refusal")
	var near := _near_rival(sim, rival, 1)
	var frigate := _armed(sim, near)
	rival.warships = 6
	rival.step = Rival.Step.ULTIMATUM
	sim.rivals._send_warships(sim, rival, 220)
	_check(rival.shadow.mission == Rival.Mission.CLASH and rival.shadow.count == Rivals.CLASH_SHIPS + 1,
			"after a refusal it comes looking for a fight, with one more ship")

	# Giving in to a demand to keep away, then breaking the promise.
	sim.rivals._recall(sim, rival.shadow, 221)
	rival.refused_day = -1000.0
	sim.rivals._issue_ultimatum(sim, rival, 600)
	ultimatum = sim.rivals.open_ultimatum(rival)
	sim.rivals.heard_ultimatum(sim, rival, sim.now)
	sim.rivals.answer(sim, ultimatum, Rivals.Answer.GIVE_IN)
	_check(rival.pulled_back(sim.now + Rivals.PULLBACK_GRACE + 1.0) and not rival.pulled_back(sim.now),
			"giving in leaves time to get the frigates out")
	sim.rivals._follow_up_ultimatums(sim, roundi(sim.now + Rivals.PULLBACK_GRACE) + 1)
	_check(rival.pullback_until < 0.0 and rival.refused_day > 0.0 and frigate.alive,
			"a frigate still near its space breaks the promise")


func _test_shipyard_ultimatums() -> void:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var eco := sim.economy
	var gov := sim.government
	rival.credibility = 60.0
	var star := _near_rival(sim, rival, 3)
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	var colony := eco.found_colony(sim, sim.stars[star], sim.stars[star].main_body, -500.0)
	colony.stage = Colony.Stage.COLONY
	colony._history[0].stage = Colony.Stage.COLONY
	colony.news_delay = 0.0
	var yard := Economy.Shipyard.new()
	yard.star = star
	yard.ready_day = 50
	eco.shipyards[star] = yard
	_check(sim.rivals.unwelcome_shipyard(sim, rival, 10.0) < 0, "a half-built shipyard draws no demand")
	yard.ready_day = 0
	_check(sim.rivals.unwelcome_shipyard(sim, rival, 10.0) == star, "a finished one within 3 jumps does")
	var jumps := rival.reach[star]
	rival.reach[star] = 4
	_check(sim.rivals.unwelcome_shipyard(sim, rival, 10.0) < 0, "but not one farther off")
	rival.reach[star] = jumps
	_check(sim.rivals.wanted_colony(sim, rival) < 0, "it wants no colony here")
	sim.rivals._issue_ultimatum(sim, rival, 10)
	var ultimatum := sim.rivals.open_ultimatum(rival)
	_check(ultimatum.demand == Rivals.Demand.DISMANTLE and ultimatum.star == star
			and ultimatum.text(sim).contains("dismantle"), "so it demands the shipyard be dismantled")
	sim.rivals.heard_ultimatum(sim, rival, 30.0)

	var order := Economy.Construction.new()
	order.role = "frigate"
	order.ship_name = "Forward"
	order.yard = star
	order.ready_day = 500
	eco.construction.append(order)
	var home_order := Economy.Construction.new()
	home_order.role = "frigate"
	home_order.ship_name = "Home"
	home_order.ready_day = 500
	eco.construction.append(home_order)
	var basing := Mandate.new(Mandate.Kind.BASING, star)
	var calm := Mandate.new(Mandate.Kind.CALM, star)
	gov.mandates.append_array([basing, calm])
	var confidence := gov.confidence
	eco.funds = 40.0
	eco.shortfall = 0.0
	sim.rivals.answer(sim, ultimatum, Rivals.Answer.GIVE_IN)
	_check(not eco.shipyards.has(star) and eco.colony_at(star) == colony and sim.stars[star].outpost,
			"giving in takes down the shipyard and keeps the colony")
	_check(not eco.construction.has(order) and eco.construction.has(home_order), "a ship being built there is lost, others aren't")
	_check(not gov.mandates.has(basing) and gov.mandates.has(calm), "the council stops asking for a shipyard there, and only that")
	_check_near(gov.confidence, confidence - 6.0, "it costs 6 Confidence")
	_check(rival.content_until > sim.now and rival.step <= Rival.Step.CLAIMS, "the rival is content")
	_check(not eco.can_build_shipyard(sim, star), "none may be built there again")
	rival.at_war = true
	_check(eco.can_build_shipyard(sim, star), "unless it comes to war")
	rival.at_war = false
	rival.content_until = sim.now
	_check(eco.can_build_shipyard(sim, star), "or the four years are up")

	# Refusing keeps the shipyard. One gone before the answer is a demand to keep away.
	eco.shipyards[star] = yard
	sim.rivals._issue_ultimatum(sim, rival, 100)
	ultimatum = sim.rivals.open_ultimatum(rival)
	sim.rivals.heard_ultimatum(sim, rival, 120.0)
	sim.rivals.answer(sim, ultimatum, Rivals.Answer.REFUSE, 130.0)
	_check(eco.shipyards.has(star) and rival.refused_day == 130.0, "refusing keeps the shipyard and angers the rival")
	sim.rivals._issue_ultimatum(sim, rival, 900)
	ultimatum = sim.rivals.open_ultimatum(rival)
	eco.shipyards.erase(star)
	sim.rivals.heard_ultimatum(sim, rival, 920.0)
	_check(ultimatum.demand == Rivals.Demand.PULL_BACK, "with the shipyard gone it demands the fleet keep away")

	# With both to choose from, it asks for either.
	ultimatum.answer = Rivals.Answer.REFUSE
	eco.shipyards[star] = yard
	rival.intention = Rival.Intention.HOSTILE
	rival.target_star = star
	var demands := {}
	for i in 30:
		sim.rivals._issue_ultimatum(sim, rival, 1000)
		ultimatum = sim.rivals.open_ultimatum(rival)
		demands[ultimatum.demand] = true
		ultimatum.answer = Rivals.Answer.REFUSE
	_check(demands.has(Rivals.Demand.HAND_OVER) and demands.has(Rivals.Demand.DISMANTLE) and demands.size() == 2,
			"a rival that wants the colony too asks for one or the other")

	# A red line covers the shipyard as well.
	var line := Credibility.RedLine.new()
	line.star = star
	sim.credibility.red_lines.append(line)
	sim.credibility.heard_ultimatum(sim, rival, star, 1100.0, true)
	var crossing := sim.credibility.open_crossing(line, rival)
	_check(crossing != null, "demanding a shipyard behind a red line crosses it")


# The council goes easier on handing a colony over when the staff say the fleet cannot win.
func _test_handing_over_when_helpless() -> void:
	for helpless: bool in [true, false]:
		var pair := _lone_rival(Rival.Intention.HOSTILE)
		var sim: Simulation = pair[0]
		var rival: Rival = pair[1]
		var star := _near_rival(sim, rival, 2)
		sim.stars[star].outpost = true
		sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
		for ship in sim.ships:
			if ship.role == "frigate":
				ship.gone = true
		if not helpless:
			for i in 12:
				_add_ship(sim, "frigate")
		_check((sim.war.staff_outlook(sim, rival, sim.now) == War.Outlook.CANNOT_WIN) == helpless,
				"the staff say the fleet %s" % ("cannot win" if helpless else "can put up a fight"))
		sim.rivals._issue_ultimatum(sim, rival, 10)
		var ultimatum := sim.rivals.open_ultimatum(rival)
		sim.rivals.heard_ultimatum(sim, rival, sim.now)
		var tip := DecisionCards._give_in_tip(sim, ultimatum)
		_check(tip.contains("Costs no Confidence or points" if helpless else "Costs 8 Confidence and 10 points"), "the card says what it costs")
		_check(DecisionCards._outlook_note(sim, ultimatum).contains("cannot win") == helpless, "and what the staff think")
		var confidence := sim.government.confidence
		sim.rivals.answer(sim, ultimatum, Rivals.Answer.GIVE_IN)
		_check_near(confidence - sim.government.confidence, 0.0 if helpless else 8.0,
				"handing it over costs %s" % ("nothing" if helpless else "full price"))
		_check(sim.government._rival_notes.is_empty() if helpless else is_equal_approx(sim.government._rival_notes.back()[1], -10.0),
				"at the review too")
	for stage: Colony.Stage in [Colony.Stage.OUTPOST, Colony.Stage.SETTLEMENT, Colony.Stage.COLONY, Colony.Stage.CORE_WORLD]:
		var pair := _lone_rival(Rival.Intention.HOSTILE)
		var sim: Simulation = pair[0]
		var rival: Rival = pair[1]
		var star := _near_rival(sim, rival, 2)
		sim.stars[star].outpost = true
		sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
		sim.economy.colony_at(star).stage = stage
		sim.rivals._issue_ultimatum(sim, rival, 10)
		var ultimatum := sim.rivals.open_ultimatum(rival)
		ultimatum.demand = Rivals.Demand.HAND_OVER
		ultimatum.star = star
		sim.rivals.heard_ultimatum(sim, rival, sim.now)
		var member := sim.government.councillors[0]
		member.faction = Councillor.Faction.INDUSTRIALISTS
		member.relationship = 50.0
		sim.rivals.answer(sim, ultimatum, Rivals.Answer.GIVE_IN)
		_check_near(member.relationship, [48.0, 46.0, 44.0, 42.0][stage],
				"an Industrialist minds losing a bigger colony more (%s)" % Colony.STAGE_NAMES[stage])


# A colony near a rival, refused to it. Returns [sim, rival, star].
func _refused_colony(intention: Rival.Intention, stage := Colony.Stage.OUTPOST) -> Array:
	var pair := _lone_rival(intention)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	var colony := sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, -200.0)
	colony.stage = stage
	colony.population = Colony.STAGE_POPULATION[stage] + 500.0
	for ship in sim.ships:
		if ship.role == "frigate":
			ship.gone = true
			ship.alive = false
	rival.warships = 6
	rival.step = Rival.Step.CLASHES
	rival.refused_day = 0.0
	rival.blockade_star = star
	return [sim, rival, star]


func _hear_until(sim: Simulation, day: float) -> void:
	sim.now = day
	sim._deliver_reports()


func _test_blockades_sail() -> void:
	# Whether it means it.
	var pair := _refused_colony(Rival.Intention.HOSTILE)
	var rival: Rival = pair[1]
	rival.credibility = 40.0
	_check_near(Blockades.chance(rival), 0.95, "a hostile state nearly always means it")
	rival.credibility = 50.0
	_check_near(Blockades.chance(rival), 0.7, "less often against an Admiral it believes")
	rival.intention = Rival.Intention.EXPANSIONIST
	_check_near(Blockades.chance(rival), 0.55, "an expansionist bluffs more often")
	rival.intention = Rival.Intention.OPPORTUNIST
	_check_near(Blockades.chance(rival), 0.0, "an opportunist never does it")
	# Refusing rolls for it, only over a colony.
	for demand: Rivals.Demand in [Rivals.Demand.HAND_OVER, Rivals.Demand.PULL_BACK]:
		var meant := 0
		pair = _refused_colony(Rival.Intention.HOSTILE)
		var sim: Simulation = pair[0]
		rival = pair[1]
		for i in 200:
			rival.credibility = 40.0
			rival.blockade_star = -1
			var ultimatum := Rivals.Ultimatum.new()
			ultimatum.rival = rival
			ultimatum.demand = demand
			ultimatum.star = pair[2]
			ultimatum.heard = 0.0
			sim.rivals.answer(sim, ultimatum, Rivals.Answer.REFUSE, 0.0)
			meant += int(rival.blockade_star == pair[2])
		_check(meant > 175 and meant < 200 if demand == Rivals.Demand.HAND_OVER else meant == 0,
				"refused, it means it about as often as it should (%d of 200)" % meant)
	# What keeps it at home.
	for case: String in ["sails", "weak", "guarded", "red line", "core world", "content", "calm", "too late", "gone"]:
		pair = _refused_colony(Rival.Intention.HOSTILE)
		var sim: Simulation = pair[0]
		rival = pair[1]
		var star: int = pair[2]
		var day := 10
		match case:
			"weak":
				rival.warships = 2
			"guarded":
				for i in 6:
					var frigate := _add_ship(sim, "frigate")
					_place(frigate, star)
				sim.watch.start(sim)
			"red line":
				var line := Credibility.RedLine.new()
				line.star = star
				line.known[rival.id] = true
				sim.credibility.red_lines.append(line)
				rival.tests_lines = false
			"core world":
				sim.economy.colony_at(star).stage = Colony.Stage.CORE_WORLD
			"content":
				rival.content_until = 100.0
			"calm":
				rival.step = Rival.Step.SHADOWING
			"too late":
				day = 740
			"gone":
				sim.economy.colonies.clear()
		_check(sim.rivals.blockades.sail(sim, rival, day) == (case == "sails"), "blockade: %s" % case)
		if case == "sails":
			var blockade := sim.rivals.blockades.of(rival)
			_check(rival.shadow.count == 3 and rival.shadow.mission == Rival.Mission.BLOCKADE and blockade.warships == 3,
					"it sends three of its six warships")
			_check(rival.blockade_star == -1 and not sim.rivals.blockades.sail(sim, rival, day), "one blockade at a time")
	# How long it holds: longer for a bigger colony, and for one farther by courier.
	for stage: Colony.Stage in [Colony.Stage.OUTPOST, Colony.Stage.SETTLEMENT, Colony.Stage.COLONY]:
		pair = _refused_colony(Rival.Intention.HOSTILE, stage)
		pair[0].rivals.blockades.sail(pair[0], pair[1], 10)
		var held: Blockades.Blockade = pair[0].rivals.blockades.of(pair[1])
		_check(absf(held.falls - held.begins - [90.0, 120.0, 180.0][stage] - 2.0 * pair[0].courier_delay(pair[2], 0.0)) <= 1.0,
				"a blockade of a %s lasts as long as it should" % Colony.STAGE_NAMES[stage])


# A rival decides whether it means it when it demands a colony, and agents may find out.
func _test_agents_call_bluffs() -> void:
	var pair := _refused_colony(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	rival.credibility = 40.0
	rival.blockade_star = -1
	var known: Array[int] = [0, 0, 0]
	var threats := {}
	for effort: Intel.Effort in Intel.Effort.values():
		sim.intel.effort = effort
		sim.intel.target = rival.id
		for i in 100:
			sim.rivals.ultimatums.clear()
			sim.rivals._issue_ultimatum(sim, rival, 10)
			var ultimatum := sim.rivals.open_ultimatum(rival)
			_check(ultimatum.demand == Rivals.Demand.HAND_OVER and ultimatum.threat != Rivals.Threat.UNDECIDED
					and ultimatum.known_threat() == Rivals.Threat.UNDECIDED, "it has decided, and nobody at home knows yet")
			sim.rivals.heard_ultimatum(sim, rival, 20.0)
			known[effort] += int(ultimatum.threat_known)
			var note: String = DecisionCards.THREAT_NOTES[ultimatum.known_threat()]
			var tip := DecisionCards._refuse_tip(ultimatum)
			if ultimatum.threat_known:
				var bluff := ultimatum.threat == Rivals.Threat.BLUFF
				threats[ultimatum.threat] = true
				_check(note.contains("bluffing") == bluff and tip.contains("won't blockade") == bluff, "the card says what agents found out")
			else:
				_check(note == "" and tip.contains("may be bluffing"), "without word from agents, the card says it may be a bluff")
			sim.rivals.answer(sim, ultimatum, Rivals.Answer.REFUSE)
			_check((rival.blockade_star == pair[2]) == (ultimatum.threat == Rivals.Threat.MEANT), "refused, it does what it had decided")
	_check(known[0] == 0 and known[1] > 30 and known[1] < 70 and known[2] > 78, "a bigger effort finds out more often: %s" % [known])
	_check(threats.size() == 2, "agents report both threats and bluffs")
	# Agents working against somebody else don't know, and a demand to keep away has no threat to a colony.
	sim.intel.target = rival.id + 1
	sim.rivals.ultimatums.clear()
	sim.rivals._issue_ultimatum(sim, rival, 10)
	sim.rivals.heard_ultimatum(sim, rival, 20.0)
	_check(not sim.rivals.open_ultimatum(rival).threat_known, "agents elsewhere can't tell")
	sim.intel.target = rival.id
	sim.rivals.ultimatums.clear()
	sim.rivals._issue_ultimatum(sim, rival, 10)
	sim.economy.colonies.clear()
	sim.rivals.heard_ultimatum(sim, rival, 20.0)
	var moot := sim.rivals.open_ultimatum(rival)
	_check(moot.demand == Rivals.Demand.PULL_BACK and moot.known_threat() == Rivals.Threat.UNDECIDED,
			"with the colony gone there is nothing to find out")


# Runs the rivals and the colonies day by day, and lets reports arrive.
func _run_blockade(sim: Simulation, from: int, until: int) -> void:
	for day in range(from, until + 1):
		sim.economy._run_colony(sim, sim.economy.colonies[0], day) if not sim.economy.colonies.is_empty() else null
		for rival in sim.rivals.list:
			sim.rivals._on_station(sim, rival.shadow, day)
		sim.rivals.blockades.run_day(sim, day)
		_hear_until(sim, day)


func _test_blockade_seizes() -> void:
	for fights: bool in [false, true]:
		var pair := _refused_colony(Rival.Intention.HOSTILE, Colony.Stage.SETTLEMENT)
		var sim: Simulation = pair[0]
		var rival: Rival = pair[1]
		var star: int = pair[2]
		var colony := sim.economy.colony_at(star)
		var member := sim.government.councillors[0]
		member.faction = Councillor.Faction.INDUSTRIALISTS
		member.relationship = 80.0
		rival.rules = Rival.Rules.DEFEND
		_check(sim.rivals.blockades.sail(sim, rival, 10), "it sails")
		var blockade := sim.rivals.blockades.of(rival)
		_run_blockade(sim, 10, roundi(blockade.begins) - 1)
		_check(sim.rivals.blockades.at(star) == null, "nothing is cut off before it arrives")
		var people := colony.population
		_run_blockade(sim, roundi(blockade.begins), roundi(blockade.begins) + 1)
		people = colony.population
		var unrest := colony.unrest
		_check(blockade.begun and sim.rivals.blockades.at(star) == blockade, "then the colony is cut off")
		_check(sim.rivals.blockades.known_at(star) == null, "which headquarters doesn't know yet")
		var heard := ceili(blockade.begins + sim.courier_delay(star, 0.0)) + 1
		_run_blockade(sim, roundi(blockade.begins) + 2, heard)
		_check(sim.rivals.blockades.known_at(star) == blockade, "until the news comes by courier")
		_check(ColonyCard.trouble(sim, colony).contains("falls on Day %d" % roundi(blockade.falls)), "with the day it will fall")
		_check_near(member.relationship, 78.0, "the Industrialists mind at once")
		_check(is_equal_approx(colony.population, people), "it stops growing")
		_check_near(colony.unrest - unrest, (heard - roundi(blockade.begins) - 1) * 5.0 / 30.0, "and its people grow restless")
		# A cargo transport brings nothing in and takes nothing out.
		var cargo_transport := _ship_of(sim, "cargo")
		cargo_transport.has_supplies = true
		cargo_transport.cargo = 0.0
		colony.stock = 5.0
		sim.freight.cargo_transport_arrived(sim, cargo_transport, star, sim.now)
		_check(cargo_transport.has_supplies and cargo_transport.cargo == 0.0 and colony.stock == 5.0, "no cargo transport gets through")
		_run_blockade(sim, heard + 1, heard + 65)
		_check_near(member.relationship, 76.0, "and mind more each month")
		if fights:
			var frigate := _add_ship(sim, "frigate")
			_place(frigate, star)
			frigate.hull = 1.0
			_run_blockade(sim, heard + 66, heard + 66)
			_check(blockade.fought and blockade.is_active(), "one frigate can't drive three warships away")
			frigate.alive = false
		var confidence := sim.government.confidence
		var liked := member.relationship
		_run_blockade(sim, heard + 67, roundi(blockade.falls))
		_check(blockade.outcome == Blockades.Outcome.SEIZED and sim.economy.colony_at(star) == colony,
				"on the last day it falls, and headquarters doesn't know yet")
		confidence = sim.government.confidence
		var months := blockade.months
		_run_blockade(sim, roundi(blockade.falls) + 1, roundi(blockade.falls + sim.courier_delay(star, 0.0)) + 2)
		_check(sim.economy.colony_at(star) == null and sim.stars[star].rival == rival.id and rival.systems.has(star),
				"the news hands the colony to the rival")
		_check_near(confidence - sim.government.confidence, 4.0 if fights else 10.0, "it costs less after a fight")
		_check_near(sim.government._rival_notes.back()[1], -5.0 if fights else -12.0, "at the review too")
		_check(blockade.months == months and months == 4, "the Industrialists count four months at most")
		_check_near(member.relationship, 80.0 - 2.0 - 4.0 - 4.0, "and then the lost settlement")
		_check(rival.content_until < 0.0, "taking it doesn't make the rival content")
		_check(sim.rivals.blockades.known_at(star) == null, "the blockade is over")


# A lone rival has just taken a colony by force. Returns the game, the rival and the occupation.
func _occupied(stage := Colony.Stage.SETTLEMENT) -> Array:
	var pair := _refused_colony(Rival.Intention.HOSTILE, stage)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	rival.blockade_star = -1
	rival.refused_day = -1000.0
	sim.government.councillors[0].faction = Councillor.Faction.HAWKS
	sim.now = 10.0
	var colony := sim.rivals.cede(sim, rival, pair[2])
	return [sim, rival, sim.retaking.seized(sim, rival, colony, 10.0)]


func _run_retaking(sim: Simulation, from: int, until: int) -> void:
	for day in range(from, until + 1):
		for rival in sim.rivals.list:
			sim.rivals._on_station(sim, rival.shadow, day)
		sim.retaking.run_day(sim, day)
		_hear_until(sim, day)


# Frigates that win easily, sent to retake a system and already there.
func _retakers(sim: Simulation, star: int, count := 6) -> Array[Ship]:
	var result: Array[Ship] = []
	for i in count:
		var frigate := _add_ship(sim, "frigate")
		_place(frigate, star)
		frigate.retaking = star
		result.append(frigate)
	return result


func _test_retaking() -> void:
	var set_up := _occupied()
	var sim: Simulation = set_up[0]
	var rival: Rival = set_up[1]
	var occupation: Retaking.Occupation = set_up[2]
	var star := occupation.star
	var colony := occupation.colony
	_check(occupation.garrison.hulls.size() == 1 and rival.garrisoned == 1 and rival.free_warships() == 5, "one warship guards a settlement")
	_check(sim.economy.colony_at(star) == null and sim.retaking.at(star) == occupation, "the colony is occupied")
	occupation.leave_until = 370.0
	occupation.hold = 60
	var people := colony.population
	var confidence := sim.government.confidence - 20.0
	sim.government.confidence = confidence
	var frigates := _retakers(sim, star)
	_run_retaking(sim, 11, 11)
	_check(occupation.garrison.hulls.is_empty() and rival.garrisoned == 0, "the garrison is beaten")
	_check(sim.government.drift.shifts.any(func(s: Array) -> bool: return s[1] == RegimeDrift.RETAKING), "the state moves toward Force")
	# Nobody comes back for it in this test.
	occupation.counter = Retaking.Counter.DONE
	_run_retaking(sim, 12, 40)
	_check(occupation.held_days == 29, "each day held counts (%d)" % occupation.held_days)
	_check(sim._reports.any(func(report: Simulation.Report) -> bool: return report.text.contains("until about Day 71"))
			or occupation.known_safe == 71.0, "headquarters is told when it should be safe")
	for frigate in frigates:
		_place(frigate, 0)
	_run_retaking(sim, 41, 41)
	_check(occupation.held_days == 0, "leaving starts the count again")
	for frigate in frigates:
		_place(frigate, star)
	_run_retaking(sim, 42, 101)
	_check(occupation.freed == 101.0 and sim.economy.colony_at(star) == null, "it is free after 60 days, which headquarters doesn't know")
	_run_retaking(sim, 102, 102 + ceili(sim.courier_delay(star, 0.0)))
	_check(sim.economy.colony_at(star) == colony and sim.stars[star].rival < 0 and not rival.systems.has(star), "the news brings the colony back")
	_check(sim.stars[star].outpost_known and rival.reach[star] == 2, "and the rival's space shrinks")
	_check_near(colony.population, people * 0.8, "with four in five of its people")
	_check(colony.stage == Colony.Stage.SETTLEMENT, "still a settlement")
	_check_near(colony.loyalty, 60.0, "loyal")
	_check_near(colony.supplies, 60.0, "and short of supplies")
	_check_near(sim.government.confidence, confidence + 6.0, "the council is pleased")
	_check(sim.government._rival_notes.any(func(n: Array) -> bool: return n[1] == 10.0), "the review counts it")
	_check(sim.retaking.at(star) == null and sim.retaking.is_spared(star, sim.now + 700.0), "and the rival doesn't ask for it again soon")
	_check(frigates[0].retaking == -1, "the frigates have done what they came for")
	# The longer it was held, the less comes back.
	set_up = _occupied(Colony.Stage.COLONY)
	sim = set_up[0]
	occupation = set_up[2]
	_check(occupation.garrison.hulls.size() == 2 and occupation.hold >= 90, "a colony is guarded by two and takes longer")
	_check(occupation.hold >= Retaking._news_to_rival(sim, occupation) + Retaking._jumps_from(sim, occupation) * Simulation.JUMP_DAYS,
			"long enough for the rival to answer")
	occupation.colony.population = 1000000.0
	sim.retaking._free(sim, occupation, 10 + 3 * 365)
	_check_near(occupation.colony.population, 500000.0, "after three years half its people are left")
	_check_near(occupation.colony.loyalty, 30.0, "and few are loyal")
	_check(occupation.colony.stage == Colony.Stage.COLONY, "still a colony")
	sim.retaking._free(sim, occupation, 10 + 20 * 365)
	_check(occupation.colony.population == 200000.0 and occupation.colony.loyalty == 30.0, "it gets no worse than that")


func _test_retaking_garrison() -> void:
	var set_up := _occupied()
	var sim: Simulation = set_up[0]
	var rival: Rival = set_up[1]
	var occupation: Retaking.Occupation = set_up[2]
	occupation.leave_until = 370.0
	rival.skill = 5
	occupation.garrison.hulls.assign([Battle.FRIGATE_HULL, Battle.FRIGATE_HULL, Battle.FRIGATE_HULL, Battle.FRIGATE_HULL])
	rival.garrisoned = 4
	var weak := _retakers(sim, occupation.star, 1)
	weak[0].hull = 1.0
	sim.government.confidence = 70.0
	_run_retaking(sim, 11, 11)
	_check(rival.garrisoned == occupation.garrison.hulls.size() and rival.garrisoned > 0, "a garrison that wins stays")
	weak[0].alive = false
	_run_retaking(sim, 12, 12 + ceili(sim.courier_delay(occupation.star, 0.0)))
	_check(sim.government.confidence < 70.0, "a beaten attack costs Confidence")
	_check(sim.government._rival_notes.filter(func(n: Array) -> bool: return n[1] == Retaking.BEATEN_REVIEW).size() == 1, "and counts once at the review")
	_check(occupation.known_ships == rival.garrisoned, "headquarters knows what is left")
	occupation.garrison.hulls[0] = 5.0
	occupation.garrison.fought = 11
	_run_retaking(sim, 13, 11 + Retaking.MEND_DAYS)
	_check_near(occupation.garrison.hulls[0], Battle.FRIGATE_HULL, "left alone, it mends")


func _test_retaking_leave() -> void:
	var set_up := _occupied()
	var sim: Simulation = set_up[0]
	var rival: Rival = set_up[1]
	var occupation: Retaking.Occupation = set_up[2]
	_check(not Retaking.has_leave(occupation, 10.0), "short of war it takes the council's leave")
	rival.at_war = true
	_check(Retaking.has_leave(occupation, 10.0) and not sim.retaking.can_ask(sim, occupation), "in a war it doesn't")
	rival.at_war = false
	var member := Councillor.new()
	var leans: Array[float] = []
	for faction: Councillor.Faction in [Councillor.Faction.HAWKS, Councillor.Faction.INDUSTRIALISTS, Councillor.Faction.DOVES]:
		member.faction = faction
		leans.append(sim.retaking.lean(sim, occupation, member))
	_check(leans[0] > leans[1] and leans[1] > leans[2], "Hawks are keenest, Doves least")
	member.faction = Councillor.Faction.INDUSTRIALISTS
	occupation.stage = Colony.Stage.COLONY
	_check(sim.retaking.lean(sim, occupation, member) > leans[1], "Industrialists care more for a bigger colony")
	occupation.stage = Colony.Stage.SETTLEMENT
	for wins: bool in [true, false]:
		for councillor in sim.government.councillors:
			councillor.faction = Councillor.Faction.HAWKS if wins else Councillor.Faction.DOVES
		sim.government.confidence = 100.0 if wins else 0.5
		occupation.asked = -INF
		_check(sim.retaking.can_ask(sim, occupation), "the Admiral may ask")
		sim.retaking.ask(sim, occupation)
		_check(not sim.retaking.can_ask(sim, occupation), "once")
		var vote := roundi(occupation.vote_day)
		for i in 9:
			if wins:
				_add_ship(sim, "frigate")
		sim.retaking.run_day(sim, vote)
		_check((occupation.leave_until == vote + 365.0) == wins, "Hawks vote for it, Doves against")
		if wins:
			var feeling := sim.government.councillors[0].relationship
			sim.now = vote + 366.0
			sim.retaking._lapse(sim, occupation, vote + 366)
			_check(sim.government.confidence == 97.0 and sim.government.councillors[0].relationship < feeling, "leave nobody used counts against the Admiral")
			sim.now = 10.0
			for ship in sim.ships:
				ship.gone = ship.gone or ship.role == "frigate"
	# The Hawks demand it back, a Hegemony's always.
	sim.government.confidence = 60.0
	sim.government.councillors[0].faction = Councillor.Faction.HAWKS
	sim.government.alignment = -90.0
	sim.now = 365.0
	sim.retaking._demand(sim, occupation, 365)
	_check(occupation.mandate != null and sim.government.mandates.has(occupation.mandate), "the Hawks want it back")
	_check(Retaking.has_leave(occupation, 365.0), "which is leave enough")
	_check(occupation.mandate.describe(sim) == "Retake %s from %s" % [sim.stars[occupation.star].short_name(), rival.name], occupation.mandate.describe(sim))
	occupation.mandate.check(sim, false)
	_check(occupation.mandate.state == Mandate.State.OPEN, "not met yet")
	sim.stars[occupation.star].outpost_known = true
	occupation.mandate.check(sim, false)
	_check(occupation.mandate.state == Mandate.State.MET, "met once it is ours")


func _test_retaking_defied() -> void:
	var costs: Array[float] = []
	for alignment: float in [-90.0, 0.0, 90.0]:
		var set_up := _occupied()
		var sim: Simulation = set_up[0]
		var rival: Rival = set_up[1]
		var occupation: Retaking.Occupation = set_up[2]
		sim.government.alignment = alignment
		sim.government.confidence = 80.0
		var trust := rival.trust
		_retakers(sim, occupation.star)
		_run_retaking(sim, 11, 12 + ceili(sim.courier_delay(occupation.star, 0.0)))
		costs.append(80.0 - sim.government.confidence)
		_check(rival.trust < trust, "the rival trusts us less")
		_check(sim.government.drift.shifts.any(func(s: Array) -> bool: return s[1] == RegimeDrift.RETAKING_DEFIED), "the state moves further toward Force")
	_check_near(costs[0], 8.0 * 0.4, "a Hegemony hardly minds")
	_check_near(costs[1], 8.0, "a Republic minds")
	_check_near(costs[2], 12.0, "a Concord minds most")


func _test_retaking_counterattack() -> void:
	for wins: bool in [false, true]:
		var set_up := _occupied()
		var sim: Simulation = set_up[0]
		var rival: Rival = set_up[1]
		var occupation: Retaking.Occupation = set_up[2]
		occupation.leave_until = 370.0
		var frigates := _retakers(sim, occupation.star, 8)
		_run_retaking(sim, 11, 11)
		_check(occupation.counter == Retaking.Counter.COMING and occupation.counter_from > 11.0, "the news has to reach the rival")
		_run_retaking(sim, 12, ceili(occupation.counter_from))
		_check(occupation.counter == Retaking.Counter.SENT and rival.shadow.count == 3 and rival.shadow.target == occupation.star,
				"then it sends three warships")
		if wins:
			for frigate in frigates:
				frigate.alive = false
			_add_ship(sim, "frigate")
			sim.ships[-1].hull = 1.0
			sim.ships[-1].retaking = occupation.star
			_place(sim.ships[-1], occupation.star)
			rival.skill = 5
		var day := ceili(occupation.counter_from) + 1
		while occupation.counter == Retaking.Counter.SENT and day < 500:
			_run_retaking(sim, day, day)
			if wins and rival.shadow.fought > 11:
				sim.ships[-1].alive = false
			day += 1
		if wins:
			_check(occupation.garrison.hulls.size() == rival.garrisoned and rival.garrisoned > 0 and occupation.held_days == 0, "winning, they stay as the new garrison")
			_check(rival.shadow.is_home(day), "and none are left on the way")
		else:
			_check(occupation.garrison.hulls.is_empty() and occupation.held_days > 0, "beaten, they go home, and the count goes on")
		_run_retaking(sim, day, day + 40)
		_check(occupation.counter == Retaking.Counter.DONE, "it tries once")


func _test_retaking_barred() -> void:
	var set_up := _occupied()
	var sim: Simulation = set_up[0]
	var occupation: Retaking.Occupation = set_up[2]
	occupation.leave_until = 370.0
	var treaty := Diplomacy.Treaty.new()
	treaty.rival = set_up[1]
	treaty.in_force = true
	sim.diplomacy.treaties.append(treaty)
	var frigates := _retakers(sim, occupation.star)
	_run_retaking(sim, 11, 11)
	_check(Retaking.is_barred(sim, occupation) and not occupation.garrison.hulls.is_empty(), "a treaty stops the attack")
	_check(frigates[0].retaking == -1 and not Retaking.has_leave(occupation, 12.0), "and takes back the council's leave")
	_check(not sim.retaking.can_order(sim, frigates[0], occupation.star) and not sim.retaking.can_ask(sim, occupation), "nor can it be ordered or asked for")


func _test_retaking_saved() -> void:
	var set_up := _occupied()
	var sim: Simulation = set_up[0]
	var occupation: Retaking.Occupation = set_up[2]
	occupation.leave_until = 370.0
	_retakers(sim, occupation.star)
	sim.advance(6.0, false)
	_check_saved(sim, "an occupied colony", 200)
	_clear_saves()


func _test_retake_screens() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var set_up := _occupied()
	var sim: Simulation = set_up[0]
	var occupation: Retaking.Occupation = set_up[2]
	main.sim = sim
	var frigate := _add_ship(sim, "frigate")
	main.refresh()
	main.select_ship(frigate.id)
	main.select_star(occupation.star)
	var button: Button = main._system._retake
	_check(button.visible and button.text.contains("without leave") and button.theme_type_variation == "Danger", "without leave the order is a warning: " + button.text)
	main.open_council()
	var ask: Button = main._council.find_child("AskRetake", true, false)
	_check(ask != null, "the Council screen offers a vote")
	if ask:
		ask.pressed.emit()
	_check(occupation.vote_day > 0.0, "which one click asks for")
	main._council.close()
	occupation.leave_until = 900.0
	main.refresh()
	_check(not button.text.contains("without leave") and not main._system._breaks.visible, "with leave there is nothing to warn of")
	button.pressed.emit()
	_check(frigate.ordered_retaking == occupation.star and button.disabled, "one click sends it, once")
	_check(ShipList.mission(sim, frigate).begins_with("Retaking"), "and the ship list says so")
	main.free()


func _test_blockade_broken() -> void:
	var pair := _refused_colony(Rival.Intention.HOSTILE, Colony.Stage.COLONY)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star: int = pair[2]
	rival.rules = Rival.Rules.HOLD_FIRE
	var yard := Economy.Shipyard.new()
	yard.star = star
	yard.ready_day = 5
	sim.economy.shipyards[star] = yard
	var order := Economy.Construction.new()
	order.role = "frigate"
	order.ship_name = "Test"
	order.yard = star
	order.days = 1000
	order.ready_day = 1000
	sim.economy.construction.append(order)
	sim.rivals.blockades.sail(sim, rival, 10)
	var blockade := sim.rivals.blockades.of(rival)
	_run_blockade(sim, 10, roundi(blockade.begins) + 20)
	_check(order.unheard == 21 and not yard.is_working(sim.now), "no work is done in the shipyard (%d)" % order.unheard)
	for i in 9:
		var frigate := _add_ship(sim, "frigate")
		_place(frigate, star)
	var confidence := sim.government.confidence
	var day := roundi(blockade.begins) + 21
	_run_blockade(sim, day, day + 60)
	_check(blockade.outcome == Blockades.Outcome.BROKEN and blockade.fought, "frigates in strength break it, even under Hold fire")
	_check(rival.step <= Rival.Step.CLAIMS, "and the rival steps down")
	_run_blockade(sim, day + 61, day + 61 + roundi(sim.courier_delay(star, 0.0)))
	_check(sim.economy.colony_at(star) != null, "the colony is saved")
	_check(sim.government._rival_notes.any(func(n: Array) -> bool: return n[1] == 6.0), "the review counts it")
	_check(sim.government.confidence > confidence or confidence >= 100.0, "and the council is pleased")
	_check(order.unheard == 0 and order.ready_day > 1000, "headquarters learns the ship is late")
	# A treaty, ceasefire or armistice calls them home.
	pair = _refused_colony(Rival.Intention.HOSTILE)
	sim = pair[0]
	rival = pair[1]
	sim.rivals.blockades.sail(sim, rival, 10)
	blockade = sim.rivals.blockades.of(rival)
	_run_blockade(sim, 10, roundi(blockade.begins) + 5)
	sim.rivals.cease_fire(sim, rival, roundi(blockade.begins) + 6)
	_run_blockade(sim, roundi(blockade.begins) + 6, roundi(blockade.begins) + 7)
	_check(blockade.outcome == Blockades.Outcome.LIFTED and sim.rivals.blockades.at(pair[2]) == null, "a ceasefire lifts it")


func _test_counting_a_fleet() -> void:
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	rival.warships = 5
	var file := sim.intel.dossier(rival)
	for day in range(10, 400, Intel.WATCH_EVERY):
		sim.intel._watch(sim, day)
	_check(file.counts.is_empty(), "nobody near its space, nobody counts its fleet")
	_armed(sim, _near_rival(sim, rival, 1))
	for day in range(410, 800, Intel.WATCH_EVERY):
		sim.intel._watch(sim, day)
	_check(file.counts.size() >= 3, "a frigate next to its space counts its fleet")
	_check(file.counts.all(func(c: Array) -> bool: return absi(c[2] - 5) <= 1 and c[0] > c[1]),
			"close to the truth, and heard later by courier")
	var gaps := 1000
	for i in range(1, file.counts.size()):
		gaps = mini(gaps, file.counts[i][1] - file.counts[i - 1][1])
	_check(gaps >= Intel.COUNT_GAP, "not more often than once a month")


func _test_threat_estimates() -> void:
	_check(Intel.level_of(Rival.Step.QUIET) == Intel.Level.LOW and Intel.level_of(Rival.Step.SHADOWING) == Intel.Level.MODERATE
			and Intel.level_of(Rival.Step.HARASSMENT) == Intel.Level.SUBSTANTIAL
			and Intel.level_of(Rival.Step.ULTIMATUM) == Intel.Level.CRITICAL, "levels follow the ladder")
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	rival.values.assign([Rival.Value.CONFORMITY, Rival.Value.TRADITION])
	var estimate := Intel.Estimate.new()
	estimate.rival = rival
	sim.intel._estimate_intention(sim.intel.dossier(rival), estimate, 365, 1.0)
	_check(estimate.intention == -1, "with nothing seen, its intention is unknown")
	for i in 4:
		sim.intel.note(rival, 100.0 + i, 90.0 + i, Rival.Step.CLAIMS)
	sim.intel.note(rival, 200.0, 190.0, Rival.Step.ULTIMATUM, 0, Rivals.Demand.HAND_OVER, 5)
	var right := 0
	for trial in 40:
		estimate = Intel.Estimate.new()
		estimate.rival = rival
		sim.intel._estimate_intention(sim.intel.dossier(rival), estimate, 365, rival.trait_of("readability"))
		right += int(estimate.intention == Rival.Intention.EXPANSIONIST)
	_check(estimate.intention_sure == Intel.Sure.HIGH and right >= 32,
			"claims and an ultimatum read as expansion: a hostile state hardly claims")
	var hostile := _lone_rival(Rival.Intention.HOSTILE)
	var other: Rival = hostile[1]
	other.values.assign([Rival.Value.CONFORMITY, Rival.Value.TRADITION])
	for i in 4:
		hostile[0].intel.note(other, 100.0 + i * 50, 90.0 + i * 50, Rival.Step.CLASHES, 2, "fired", 7)
	hostile[0].intel.note(other, 320.0, 310.0, Rival.Step.ULTIMATUM, 0, Rivals.Demand.HAND_OVER, 7)
	right = 0
	for trial in 40:
		estimate = Intel.Estimate.new()
		estimate.rival = other
		hostile[0].intel._estimate_intention(hostile[0].intel.dossier(other), estimate, 365, 1.0)
		right += int(estimate.intention == Rival.Intention.HOSTILE)
	_check(right >= 32, "coming back again and again to one colony, without claiming, reads as hostile")
	var opportunist := _lone_rival(Rival.Intention.OPPORTUNIST)
	var raider: Rival = opportunist[1]
	raider.values.assign([Rival.Value.CONFORMITY, Rival.Value.TRADITION])
	for i in 3:
		opportunist[0].intel.note(raider, 100.0 + i * 50, 90.0 + i * 50, Rival.Step.CLASHES, 2, "raid", 7 + i)
	opportunist[0].intel.note(raider, 300.0, 290.0, Rival.Step.HARASSMENT, 2, null, 4)
	right = 0
	for trial in 40:
		estimate = Intel.Estimate.new()
		estimate.rival = raider
		opportunist[0].intel._estimate_intention(opportunist[0].intel.dossier(raider), estimate, 365, 1.0)
		right += int(estimate.intention == Rival.Intention.OPPORTUNIST)
	_check(right >= 28, "raiding outposts nobody guards reads as opportunism")
	for i in 3:
		sim.intel.note(rival, 230.0 + i, 220.0 + i, Rival.Step.SHADOWING, 2, null, 5)
	var defensive := _lone_rival(Rival.Intention.DEFENSIVE)
	var quiet: Rival = defensive[1]
	quiet.values.assign([Rival.Value.CONFORMITY, Rival.Value.TRADITION])
	for i in 5:
		defensive[0].intel.note(quiet, 100.0 + i * 50, 90.0 + i * 50, Rival.Step.SHADOWING, 2, null, 7)
	right = 0
	for trial in 40:
		estimate = Intel.Estimate.new()
		estimate.rival = quiet
		defensive[0].intel._estimate_intention(defensive[0].intel.dossier(quiet), estimate, 365, 1.0)
		right += int(estimate.intention == Rival.Intention.DEFENSIVE)
	_check(estimate.intention_sure >= Intel.Sure.MODERATE and right >= 28, "a state that only ever shadows reads as defensive")
	var counts := sim.intel.dossier(rival).counts
	counts.append([20.0, 10.0, 3])
	counts.append([340.0, 330.0, 5])
	estimate = Intel.Estimate.new()
	estimate.rival = rival
	sim.intel._estimate_fleet(sim.intel.dossier(rival), estimate, 365, 1.0)
	_check(estimate.fleet_low <= 5 and estimate.fleet_high >= 5 and estimate.trend == "growing",
			"the fleet is the last count, and growing")
	_check(estimate.fleet_sure == Intel.Sure.HIGH, "two counts this year give high confidence")
	estimate = Intel.Estimate.new()
	estimate.rival = rival
	sim.intel._estimate_fleet(sim.intel.dossier(rival), estimate, 335, 1.0)
	_check(estimate.fleet_sure != Intel.Sure.HIGH and estimate.trend == "unknown",
			"a count not yet heard counts for nothing")


func _test_agents() -> void:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	rival.values.assign([Rival.Value.CONFORMITY, Rival.Value.TRADITION])
	var intel := sim.intel
	var eco := sim.economy
	var adds_up := func() -> bool:
		var y := eco.this_year()
		return absf(y.money_in() - (y.spent() + eco.funds + eco.om_funds - eco.shortfall)) < 1e-6
	_check(intel.pay_agents(sim) == 0.0 and intel.effort == Intel.Effort.NONE, "agents cost nothing until asked for")
	intel.ask_agents(Intel.Effort.MAJOR, rival)
	eco.funds = 10.0
	eco.this_year().budget += 0.0
	var year := eco.this_year()
	year.carried += 10.0 - (year.money_in() - year.spent() - eco.om_funds + eco.shortfall)
	var hawk: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.HAWKS)[0]
	hawk.relationship = 50.0
	var cost := intel.pay_agents(sim)
	_check(absf(cost - eco.budget * 0.03) < 1e-6 and absf(eco.funds - (10.0 - cost)) < 1e-6, "a major effort takes 3% of the budget, from the money to build with")
	_check(adds_up.call(), "and the ledger still balances")
	_check(hawk.relationship > 50.0, "Hawks approve")
	_check(intel.effort_on(rival) == Intel.Effort.MAJOR and intel.courting_chance(rival) == 0.6, "agents look out for courting")
	_check(absf(eco.projection(sim, 1)[0].intelligence - eco.projection(sim, 1)[0].budget * 0.03) < 1e-6, "next year's forecast counts them too")
	eco.funds = eco.budget * 0.02
	intel.pay_agents(sim)
	_check(intel.effort == Intel.Effort.MODEST and eco.funds >= 0.0, "with too little money the effort is a modest one")
	eco.funds = 0.0
	intel.pay_agents(sim)
	_check(intel.effort == Intel.Effort.NONE and intel.target == -1 and eco.funds == 0.0, "and with none there is no effort")
	# Agents count the fleet with no ship near, never with high confidence.
	intel.effort = Intel.Effort.MAJOR
	intel.target = rival.id
	var file := intel.dossier(rival)
	file.counts.clear()
	for quarter in 40:
		intel._agents_count(sim, (quarter + 1) * Intel.QUARTER)
	_check(file.counts.size() > 14 and file.counts.size() < 34, "a major effort counts a fleet in about 6 quarters of 10: %d of 40" % file.counts.size())
	_check(file.counts.all(func(c: Array) -> bool: return absi(c[2] - rival.warships) <= 1), "at most one ship off")
	file.counts.assign([[10.0, 10.0, 4, true], [100.0, 100.0, 4, true], [190.0, 190.0, 4, true], [280.0, 280.0, 5, true]])
	var estimate := Intel.Estimate.new()
	estimate.rival = rival
	intel._estimate_fleet(file, estimate, 365, 1.0)
	_check(estimate.fleet_sure == Intel.Sure.MODERATE, "agents alone never give high confidence")
	file.counts.append([150.0, 150.0, 3])
	file.counts.append([200.0, 200.0, 3])
	estimate = Intel.Estimate.new()
	estimate.rival = rival
	intel._estimate_fleet(file, estimate, 365, 1.0)
	_check(estimate.fleet_sure == Intel.Sure.HIGH and estimate.fleet_low == 3 and estimate.fleet_high == 3, "what ships saw goes before what agents say")
	# One telling event is enough, and the real intention shows more often.
	intel.note(rival, 200.0, 190.0, Rival.Step.CLAIMS)
	var right: Array[int] = [0, 0, 0]
	for effort: Intel.Effort in Intel.Effort.values():
		for trial in 60:
			estimate = Intel.Estimate.new()
			estimate.rival = rival
			estimate.effort = effort
			intel._estimate_intention(file, estimate, 365, 1.0)
			right[effort] += int(estimate.intention == rival.intention)
	_check(right[0] == 0 and right[1] > 0 and right[2] > 42, "agents make sense of a single event: %s" % [right])
	var found: Array[int] = [0, 0, 0]
	for effort: Intel.Effort in Intel.Effort.values():
		for trial in 300:
			file.values_seen.clear()
			estimate = Intel.Estimate.new()
			estimate.rival = rival
			estimate.effort = effort
			intel._infer_values(file, estimate, 365, 1.0)
			found[effort] += rival.values.filter(func(v: int) -> bool: return file.values_seen.has(v)).size()
	_check(found[0] < found[1] and found[1] < found[2], "and bring its values to light sooner: %s" % [found])
	# Kept in a saved game, and a game from before there were agents still runs.
	_check(SaveGame.save(sim, SaveGame.Kind.NAMED, "agents") == "", "a game with agents can be saved")
	_drop_save("agents")
	intel._agent_rng = null
	intel._agents_count(sim, 364)
	_check(intel._agent_rng != null, "an older game gets luck for them")
	_clear_saves()


func _test_staff_file_reports() -> void:
	var quiet := func(file: bool) -> Simulation:
		var made := _with_clan(1)
		made.raiders.clear()
		made.readiness.staff_file = file
		# Commanding officers who say what is so, and ships with nothing wrong.
		for ship in made.ships:
			var captain := made.roster.captain_of(ship)
			if captain:
				captain.traits.assign([Officer.Trait.BY_THE_BOOK])
				for skill in captain.skills.size():
					captain.skills[skill] = 5
		return made
	var sim: Simulation = quiet.call(true)
	var hurt := _ship_of(sim, "frigate")
	hurt.known_salvos = 2
	sim.advance(92.0, false)
	var first := sim.readiness.draft()
	_check(first != null and first.entry_for(hurt.id).is_new, "a new problem waits for the Admiral")
	_check(first.count_new() == first.issues.size() + first.entries.filter(func(e: Readiness.Entry) -> bool:
		return e.is_new and not first.issues.any(func(i: Readiness.Issue) -> bool: return i.ship == e.ship)).size(),
			"a ship and what is wrong with it count once")
	_check(first.issues.all(func(i: Readiness.Issue) -> bool: return i.is_new), "on the first report everything is new")
	sim.readiness.approve(sim)
	_check(not first.filed, "the Admiral's own approval isn't a filing")
	# The same again: put to the Admiral once.
	var again := Readiness.Report.new()
	var entry := Readiness.Entry.new()
	entry.ship = hurt.id
	entry.staff = first.entry_for(hurt.id).staff.copy()
	again.entries.append(entry)
	var issue := Readiness.Issue.new()
	issue.kind = Readiness.Problem.TORPEDOES
	issue.ship = hurt.id
	again.quarter = 2
	again.issues.append(issue)
	Readiness._mark_new(again, first)
	_check(entry.is_low() and not entry.is_new and not issue.is_new and not Readiness._needs_admiral(sim, again),
			"an old problem alone doesn't wait")
	again.quarter = 4
	_check(Readiness._needs_admiral(sim, again), "the annual report always does")
	again.quarter = 2
	issue.kind = Readiness.Problem.NO_CAPTAIN
	Readiness._mark_new(again, first)
	_check(issue.is_new and Readiness._needs_admiral(sim, again), "another problem with the same ship does")
	Readiness._mark_new(again, null)
	_check(entry.is_new, "as does a rating that was never reported")

	# A year of play, once with the staff filing and once not.
	for file: bool in [true, false]:
		sim = quiet.call(file)
		var waited := 0
		while sim.now < Economy.YEAR - 1.0:
			sim.advance(1.0, false)
			if sim.readiness.draft():
				waited += 1
				_check(not file or sim.readiness.draft().count_new() > 0, "what waits has something new")
				sim.readiness.approve(sim)
		var filed := sim.readiness.reports.filter(func(r: Readiness.Report) -> bool: return r.filed)
		_check(sim.readiness.reports.size() == 3 and waited + filed.size() == 3 and (filed.size() > 0) == file,
				"the staff file reports only if told to")
		for report: Readiness.Report in filed:
			_check(report.approved and report.count_new() == 0 and report.entries.all(func(e: Readiness.Entry) -> bool:
				return e.reported == e.drafted()), "as they drafted it")
		_check(sim.readiness._watches.is_empty(), "which is never misreporting")
		_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool:
			return e.text.begins_with("READINESS: nothing new") and e.kind == -1) == file, "and it is logged, without stopping the clock")


func _test_readiness_by_exception() -> void:
	var sim := Simulation.new(1977, "Middle")
	while not sim.readiness.draft():
		sim.advance(1.0, false)
	var report := sim.readiness.draft()
	for entry in report.entries:
		entry.staff.areas = PackedInt32Array([1, 1, 1, 1])
		entry.staff.in_yard = false
		entry.age = 1.0
		entry.captain = entry.staff.copy() if entry.captain else null
		entry.reported = 1
	var ships := report.entries.filter(func(e: Readiness.Entry) -> bool: return not e.is_formation())
	var screen := ReadinessScreen.new()
	root.add_child(screen)
	var rows := func() -> int: return screen._body.find_children("*", "OptionButton", true, false).filter(
			func(o: OptionButton) -> bool: return o.get_item_text(0) == "Report C1").size()
	var press := func() -> void:
		(screen._body.find_child("ShowAll", true, false) as Button).pressed.emit()
	screen.open(sim, report)
	_check(rows.call() == 0 and report.summary() == "%d ships C1 or C2" % ships.size(), "a fit fleet is a count, not a list")
	ships[0].staff.areas[Readiness.Area.SUPPLY] = 3
	ships[0].reported = 3
	ships[1].staff.in_yard = true
	ships[1].captain = null
	ships[1].reported = Readiness.IN_YARD
	screen.open(sim, report)
	_check(rows.call() == 1 and report.summary().ends_with("1 below C2 or not heard from · 1 in the yard or laid up"),
			"a ship below C2 is listed, and one in the yard only counted")
	press.call()
	_check(rows.call() == report.entries.size(), "every ship is one click away")
	ships[2].reported = 4
	press.call()
	_check(rows.call() == 2, "one the Admiral reports differently stays listed")
	screen.open(sim, report)
	_check(not screen._shows_all, "and it opens on the exceptions again")
	screen.free()
	await process_frame


func _test_agents_request() -> void:
	var sim := Simulation.new(1977, "Middle")
	while not (sim.readiness.draft() and sim.now >= Economy.YEAR):
		sim.advance(1.0, false)
		if sim.readiness.draft() and sim.now < Economy.YEAR:
			sim.readiness.approve(sim)
	var screen := ReadinessScreen.new()
	root.add_child(screen)
	screen.open(sim, sim.readiness.draft())
	var buttons := func() -> Array[Node]:
		return screen._request.find_child("Agents", true, false).get_children().filter(func(n: Node) -> bool: return n is Button)
	_check(buttons.call().size() == 3 and buttons.call()[0].button_pressed, "the request offers three efforts, starting with none")
	buttons.call()[1].pressed.emit()
	await process_frame
	_check(sim.intel.asked_effort == Intel.Effort.MODEST and sim.intel.asked_rival(sim) != null, "a modest effort goes to the greatest threat first")
	var pick: OptionButton = buttons.call()[3]
	var last := sim.rivals.list.size() - 1
	pick.item_selected.emit(last)
	await process_frame
	_check(sim.intel.asked_rival(sim) == sim.rivals.list[last], "and can be turned on another rival")
	sim.economy.funds += 50.0
	sim.readiness.approve(sim)
	var answer: Government.Answer = sim.government.answers.back()
	_check(answer.agents == Intel.Effort.MODEST and answer.agents_target == sim.rivals.list[last]
			and absf(sim.economy.this_year().intelligence - answer.agents_cost) < 1e-6 and answer.agents_cost > 0.0,
			"approving the report pays for it")
	screen.open(sim, screen.report)
	_check(screen._request.find_child("Agents", true, false) == null, "after that it can only be read")
	var guard := 0
	while sim.intel.assessments.size() < 2 and guard < 500:
		guard += 1
		sim.advance(1.0, false)
		if sim.readiness.draft() and sim.now < 2 * Economy.YEAR:
			sim.readiness.approve(sim)
	_check(sim.intel.latest().estimate_for(sim.rivals.list[last]).effort == Intel.Effort.MODEST, "the next assessment draws on them")
	var threats := ThreatScreen.new()
	root.add_child(threats)
	threats.open(sim, sim.intel.latest())
	_check(threats._body.find_children("*", "Label", true, false).any(func(l: Label) -> bool:
		return l.text == "A modest intelligence effort last year"), "and says so")
	threats.free()
	screen.free()


func _test_threat_assessment() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	sim.intel.slant = Intel.Slant.EVEN
	sim.intel.note(rival, 200.0, 190.0, Rival.Step.HARASSMENT, 2)
	sim.advance(Economy.YEAR + 1.0, false)
	var assessment := sim.intel.draft()
	_check(assessment != null and assessment.year == 1 and assessment.estimates.size() == 1,
			"the Director drafts an assessment at the year's end")
	var estimate := assessment.estimates[0]
	_check(estimate.highest_seen == Rival.Step.HARASSMENT and estimate.activity.has("Cargo transports stopped once"),
			"it lists what the rival was seen doing")
	_check(absi(estimate.director_level - Intel.Level.SUBSTANTIAL) <= 2, "and rates it from that")
	_check(not estimate.gaps.is_empty() and assessment.recommendation != "", "it names the gaps and recommends")
	sim.intel.shade(estimate, 1)
	sim.intel.shade(estimate, 1)
	_check(estimate.shaded() == 1 or estimate.director_level == Intel.Level.CRITICAL, "shading moves one step at most")
	while sim.readiness.draft():
		sim.readiness.approve(sim)
	_check(assessment.approved and sim.intel.draft() == null, "it goes to the council with the readiness report")
	sim.intel.shade(estimate, -1)
	_check(estimate.shaded() == 1 or estimate.director_level == Intel.Level.CRITICAL, "and can't be shaded once sent")
	sim.advance(Economy.YEAR, false)
	_check(sim.intel.assessments.size() == 2 and sim.intel.draft().estimates[0].record.begins_with("Last year"),
			"next year's assessment recalls last year's")


func _test_shading_found_out() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var played_down := _shaded_assessment(sim, rival, Intel.Level.SEVERE, Intel.Level.SUBSTANTIAL, 0)
	sim.intel.note(rival, 300.0, 280.0, Rival.Step.CLASHES, 3)
	var review := Review.new()
	sim.intel.judge(sim, review, Economy.YEAR)
	_check(played_down.estimates[0].found_out and review.hawk_double < 0.0, "a threat played down comes out when it climbs past")
	var hawk: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool:
		return c.faction == Councillor.Faction.HAWKS)[0]
	var dove: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool:
		return c.faction == Councillor.Faction.DOVES)[0]
	hawk.relationship = dove.relationship
	hawk.character = dove.character
	_check(hawk.score(review, 50.0) < dove.score(review, 50.0), "Hawks mind it twice as much")
	var found := 0
	for trial in 20:
		var played_up := _shaded_assessment(sim, rival, Intel.Level.LOW, Intel.Level.MODERATE, Economy.YEAR * (trial + 1))
		review = Review.new()
		sim.intel.judge(sim, review, Economy.YEAR * (trial + 2))
		found += int(played_up.estimates[0].found_out)
	_check(found > 2 and found < 18, "a threat played up comes out about half the time when it stays quiet")
	var right := _shaded_assessment(sim, rival, Intel.Level.SEVERE, Intel.Level.SUBSTANTIAL, Economy.YEAR * 30)
	sim.intel.note(rival, Economy.YEAR * 30 + 50.0, Economy.YEAR * 30 + 40.0, Rival.Step.HARASSMENT, 2)
	review = Review.new()
	sim.intel.judge(sim, review, Economy.YEAR * 31)
	_check(not right.estimates[0].found_out and review.notes.is_empty(),
			"lowering an alarmist's rating to the truth is never found out")


func _test_threat_supplement() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var eco := sim.economy
	var assessment := _shaded_assessment(sim, rival, Intel.Level.SEVERE, Intel.Level.SEVERE, 0)
	var before := eco.funds + eco.om_funds
	sim.government.confidence = 50.0
	sim.intel.respond(sim)
	_check_near(assessment.supplement, eco.budget * 0.10, "a severe threat adds a tenth of the budget")
	_check_near(eco.funds + eco.om_funds - before,
			assessment.supplement * (eco.split[Economy.Priority.OM] + eco.split[Economy.Priority.PROCUREMENT]) / 100.0,
			"split like the budget")
	var y := eco.this_year()
	_check(absf(y.money_in() - (y.spent() + eco.funds + eco.om_funds - eco.shortfall)) < 1e-6, "and the ledger balances")
	sim.intel.respond(sim)
	_check_near(eco.this_year().supplement, assessment.supplement, "only once")
	_check_near(Intel.supplement_for(assessment, 10.0, 30.0), 0.5, "half from a council that doubts the Admiral")
	assessment.estimates[0].level = Intel.Level.CRITICAL
	var other := Intel.Estimate.new()
	other.rival = rival
	other.level = Intel.Level.CRITICAL
	assessment.estimates.append(other)
	_check_near(assessment.supplement_share(), Intel.SUPPLEMENT_LIMIT, "up to a limit")
	var calm := sim.government.forecast_answer(sim, roundi(sim.now))
	_check(is_equal_approx(calm.threat_pull, Intel.SPLIT_PULL * Intel.Level.CRITICAL),
			"the worst threat pulls the council's split away from Personnel")


func _test_threat_mandates() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, -100.0)
	_shaded_assessment(sim, rival, Intel.Level.SUBSTANTIAL, Intel.Level.SUBSTANTIAL, 0)
	sim.intel.respond(sim)
	var frontier: Array = sim.government.mandates.filter(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.FRONTIER)
	_check(frontier.size() == 1 and frontier[0].star == star, "the Hawks want a frigate near the colony nearest the rival")
	for ship in sim.ships:
		ship.laid_up = ship.role == "frigate"
	frontier[0].tick(sim, 5.0)
	_check(frontier[0].days_done == 0.0, "no frigate near, no days")
	_place(_add_ship(sim, "frigate"), star)
	for i in 36:
		frontier[0].tick(sim, 5.0)
	frontier[0].check(sim, false)
	_check(frontier[0].state == Mandate.State.MET, "half a year with a frigate near meets it")
	var quiet := _lone_rival(Rival.Intention.DEFENSIVE)
	var other_sim: Simulation = quiet[0]
	var watched: Rival = quiet[1]
	var unsure := _shaded_assessment(other_sim, watched, Intel.Level.MODERATE, Intel.Level.MODERATE, 0)
	unsure.estimates[0].fleet_sure = Intel.Sure.LOW
	other_sim.intel.respond(other_sim)
	var watch: Array = other_sim.government.mandates.filter(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.WATCH)
	_check(watch.size() == 1 and watch[0].describe(other_sim).contains(watched.name),
			"a rival nobody can count gets a mandate to watch its space")
	_place(_add_ship(other_sim, "survey"), _near_rival(other_sim, watched, 1))
	watch[0].tick(other_sim, 5.0)
	_check(watch[0].days_done == 5.0, "a ship next to its space watches it")


func _test_loss_allowance() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var day := Economy.YEAR * 2
	_shaded_assessment(sim, rival, Intel.Level.SEVERE, Intel.Level.SEVERE, Economy.YEAR)
	for i in 2:
		sim.combat._frigates_lost.append(day - 100.0)
		sim.combat._lost_to.append([day - 100.0, rival.id])
	var review := Review.new()
	sim.government._weigh_the_rest(sim, review, day)
	_check(is_equal_approx(review.crew_losses, -4.0), "frigates lost to a rival rated severe count half")
	var lowered := _lone_rival(Rival.Intention.HOSTILE)
	var other_sim: Simulation = lowered[0]
	var other: Rival = lowered[1]
	var hidden := _shaded_assessment(other_sim, other, Intel.Level.CRITICAL, Intel.Level.SEVERE, Economy.YEAR)
	other_sim.intel.note(other, day - 50.0, day - 60.0, Rival.Step.ULTIMATUM)
	for i in 2:
		other_sim.combat._frigates_lost.append(day - 100.0)
		other_sim.combat._lost_to.append([day - 100.0, other.id])
	review = Review.new()
	other_sim.government._weigh_the_rest(other_sim, review, day)
	_check(hidden.estimates[0].found_out and is_equal_approx(review.crew_losses, -8.0),
			"none for a threat played down and found out")


# A frigate headquarters heard was lost to a rival on a day.
func _lose_frigate_to(sim: Simulation, rival: Rival, day: float) -> void:
	sim.combat._frigates_lost.append(day)
	sim.combat._lost_to.append([day, rival.id])


func _test_war_motion() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var war := sim.war
	war.run_day(sim, Economy.YEAR)
	_check(war.motions.is_empty(), "no war motion without a reason")
	_lose_frigate_to(sim, rival, Economy.YEAR - 10.0)
	war.run_day(sim, Economy.YEAR)
	_check(war.open_motions().size() == 1 and war.motions[0].reason.contains("destroyed 1"),
			"the Hawks move for war after the rival sinks a frigate")
	war.run_day(sim, Economy.YEAR)
	_check(war.motions.size() == 1, "one motion at a time")
	var motion := war.motions[0]
	_check(motion.frigates == Mandate.frigates(sim) and motion.fleet_sure == Intel.Sure.LOW
			and motion.staff_outlook == War.Outlook.CANNOT_WIN, "the staff can't promise a win against a fleet they can't count")
	_check(motion.losses_high <= motion.frigates, "nor expect to lose more frigates than there are")
	war.shade(motion, 1)
	war.shade(motion, 1)
	_check(motion.outlook == War.Outlook.DOUBTFUL and motion.shaded() == 1, "shading goes one step at most")
	war.shade(motion, -1)
	war.shade(motion, -1)
	_check(motion.outlook == War.Outlook.CANNOT_WIN, "and no lower than the worst")
	sim.government.confidence = 50.0
	war.run_day(sim, roundi(motion.deadline))
	_check(not motion.is_open() and not motion.passed and not rival.at_war,
			"at the deadline the council votes, and won't fight a war it is told it can't win")
	rival.raided_heard = Economy.YEAR * 2 - 5.0
	war.run_day(sim, Economy.YEAR * 2)
	_check(war.motions.size() == 1, "after a vote fails, the Hawks wait two years to move again")
	# The Hawks look each quarter: the first new year after the wait.
	var again := ceili((motion.voted_day + RegimeRules.FAILED_MOTION_GAP) / Economy.YEAR) * Economy.YEAR
	rival.raided_heard = again - 5.0
	war.run_day(sim, again)
	_check(war.motions.size() == 2 and war.motions[1].reason.contains("raided"), "a raid on a colony is a reason too")


func _test_war_vote() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var war := sim.war
	var gov := sim.government
	gov.confidence = 50.0
	var motion := war.raise(sim, rival, "for a test", 100.0)
	motion.outlook = War.Outlook.COSTLY
	var dove: Councillor
	var hawk: Councillor
	for member in gov.councillors:
		if member.faction == Councillor.Faction.DOVES:
			dove = member
		elif member.faction == Councillor.Faction.HAWKS:
			hawk = member
	dove.relationship = 70.0
	var before := war.lean(sim, motion, dove, 100.0)
	_check(war.lean(sim, motion, hawk, 100.0) > 0.0 and before < 0.0, "Hawks lean toward war and Doves away")
	var drift_was := gov.drift.pending()
	war.set_dissent(motion, true)
	_check_near(war.lean(sim, motion, dove, 100.0), before - War.DISSENT_TRUSTED, "a councillor who trusts you heeds your dissent")
	var hawk_was := hawk.relationship
	war.vote(sim, motion, 110.0)
	_check_near(hawk.relationship, maxf(0.0, hawk_was - War.DISSENT_COST), "and the Hawks hold it against you")
	_check(motion.passed or gov.drift.pending() == drift_was + RegimeDrift.WAR_VOTED_DOWN,
			"a war voted down leans the state toward Diplomacy")
	var other := _lone_rival(Rival.Intention.HOSTILE)
	var war_sim: Simulation = other[0]
	var enemy: Rival = other[1]
	war_sim.government.confidence = 50.0
	_shaded_assessment(war_sim, enemy, Intel.Level.SEVERE, Intel.Level.SEVERE, 0)
	var case := war_sim.war.raise(war_sim, enemy, "for a test", 400.0)
	case.outlook = War.Outlook.CAN_WIN
	war_sim.war.vote(war_sim, case, 410.0)
	_check(case.passed and case.yes == war_sim.government.councillors.size(),
			"a severe threat the fleet can beat wins every vote")
	_check(enemy.at_war and enemy.rules == Rival.Rules.ENGAGE, "and war sets the rules to engage")
	_check(war_sim.government.drift.totals.get("went to war", 0.0) == RegimeDrift.WAR, "and war leans the state toward Force")
	war_sim.rivals._council_reconsiders(war_sim, enemy, 410 + roundi(Rivals.QUIET_FOR_DEFEND) + 10)
	_check(enemy.at_war, "a war lasts at least a year")
	war_sim.rivals._council_reconsiders(war_sim, enemy, 410 + Economy.YEAR + 10)
	_check(enemy.at_war and enemy.rules == Rival.Rules.ENGAGE, "and only peace ends it")


func _test_war_judged() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	sim.government.confidence = 50.0
	_shaded_assessment(sim, rival, Intel.Level.MODERATE, Intel.Level.MODERATE, 0)
	var motion := sim.war.raise(sim, rival, "for a test", 400.0)
	motion.outlook = War.Outlook.CAN_WIN
	sim.war.vote(sim, motion, 410.0)
	# The council voted for war over the Admiral's dissent.
	motion.dissent = true
	var day := Economy.YEAR * 2
	for i in 2:
		_lose_frigate_to(sim, rival, 500.0)
	var review := Review.new()
	sim.government._weigh_the_rest(sim, review, day)
	_check(motion.passed and is_equal_approx(review.crew_losses, -4.0),
			"frigates lost in a war you warned against count half")
	_check(motion.judged, "a rosier estimate is judged when the war goes badly")
	_check(review.notes.any(func(n: String) -> bool: return n.begins_with("The war against")), "the review sums up the war")


# Delivers every report due by a day, as if the clock had reached it.
func _deliver_until(sim: Simulation, day: float) -> void:
	sim.now = day
	sim._deliver_reports()


func _test_envoy_voyage() -> void:
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var diplomacy := sim.diplomacy
	var border := Diplomacy.border_system(sim, rival)
	_check(border > 0 and rival.reach[border] == 1, "the border system is next to the rival's space")
	var envoy := diplomacy.appoint(sim, rival, border)
	envoy.envoy_trait = Diplomacy.Trait.IDEALIST
	_check(sim.government.mandates.any(func(m: Mandate) -> bool:
		return m.kind == Mandate.Kind.CONTACT and m.rival_id == rival.id), "the Doves ask for contact")
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, 0)
	var dove: Councillor
	for member in sim.government.councillors:
		if member.faction == Councillor.Faction.DOVES:
			dove = member
	var dove_was := dove.relationship
	diplomacy.enter_dissent(sim)
	_check(envoy.dissent and dove.relationship < dove_was, "a dissent costs the Doves' regard at once")
	_check(diplomacy.can_embark(sim, frigate), "a frigate at Sol can carry the envoy")
	diplomacy.embark(sim, frigate)
	_check(envoy.stage == Diplomacy.Stage.SAILING and diplomacy.carrier(sim) == frigate, "the envoy goes aboard")
	_check(not diplomacy.can_embark(sim, _ship_of(sim, "cargo")), "and nobody else can take them")
	_place(frigate, border)
	var escort := _add_ship(sim, "frigate")
	_place(escort, border)
	diplomacy.run_day(sim, 100)
	_check(envoy.stage == Diplomacy.Stage.CONTACT and envoy.complained.has("size"),
			"at the border the envoy broadcasts, and an idealist complains of any escort")
	_place(frigate, sim.lanes[0][0] if sim.lanes[0][0] != border else sim.lanes[0][1])
	diplomacy.run_day(sim, 101)
	_check(envoy.stage == Diplomacy.Stage.SAILING, "taking the ship away stops the broadcast")
	_place(frigate, border)
	diplomacy.run_day(sim, 102)
	envoy.stage = Diplomacy.Stage.AWAITING
	envoy.delegation_day = 103.0
	diplomacy.run_day(sim, 103)
	_check(envoy.stage == Diplomacy.Stage.TALKS and envoy.talks_end >= 103 + Diplomacy.TALKS_DAYS[0],
			"the delegation comes, and talks begin")
	envoy.talks_end = 104.0
	diplomacy.run_day(sim, 104)
	_check(envoy.stage == Diplomacy.Stage.RETURNING and envoy.outcome in [Diplomacy.Outcome.TREATY,
			Diplomacy.Outcome.NO_DEAL, Diplomacy.Outcome.WALKOUT], "the talks end, and the envoy waits to go home")
	_place(frigate, 0)
	diplomacy.run_day(sim, 105)
	_check(envoy.stage == Diplomacy.Stage.DONE and diplomacy.active_envoy() == null, "back at Sol the envoy goes ashore")


func _test_envoy_attacked() -> void:
	var killed := 0
	var escaped := 0
	for i in 12:
		var pair := _lone_rival(Rival.Intention.HOSTILE)
		var sim: Simulation = pair[0]
		var rival: Rival = pair[1]
		rival.warships = 4
		var border := Diplomacy.border_system(sim, rival)
		var envoy := sim.diplomacy.appoint(sim, rival, border)
		sim.diplomacy._rng = SimRng.new(i)
		if i % 2 == 0:
			sim.diplomacy.enter_dissent(sim)
		var cargo_transport := _ship_of(sim, "cargo")
		_place(cargo_transport, 0)
		sim.diplomacy.embark(sim, cargo_transport)
		_place(cargo_transport, border)
		envoy.stage = Diplomacy.Stage.CONTACT
		sim.diplomacy._attack(sim, envoy, 200)
		_deliver_until(sim, 400.0)
		var review := Review.new()
		sim.diplomacy.judge(sim, review, ceili(envoy.ended_heard))
		var share := 0.5 if envoy.dissent else 1.0
		if envoy.outcome == Diplomacy.Outcome.KILLED:
			killed += 1
			_check(envoy.killed and is_equal_approx(review.dove_double, Diplomacy.KILLED_POINTS * share),
					"a killed envoy costs the review, Doves double, half with a dissent")
			_check(sim.government.mandates.any(func(m: Mandate) -> bool:
				return m.kind == Mandate.Kind.CONTACT and m.state == Mandate.State.FAILED), "and the mandate fails")
			sim.war.run_day(sim, Economy.YEAR)
			_check(not sim.war.motions.is_empty() and sim.war.motions[0].reason.contains("envoy"),
					"and the Hawks move for war")
		else:
			escaped += 1
			_check(envoy.escaped and envoy.stage == Diplomacy.Stage.RETURNING, "an envoy who got away waits to go home")
	_check(killed > 0 and escaped > 0, "an unescorted cargo transport sometimes gets away")


# What the fleet list shows follows what headquarters knows, in the groups and order chosen.
func _test_ship_list() -> void:
	var sim := Simulation.new(7, "Middle")
	sim.ships.clear()
	var guard := _add_ship(sim, "frigate")
	var asks := _add_ship(sim, "frigate")
	var idle := _add_ship(sim, "survey")
	var away := _add_ship(sim, "survey")
	var laid := _add_ship(sim, "cargo")
	var lost := _add_ship(sim, "frigate")
	var near: int = sim.lanes[0][0]
	_place(guard, near)
	guard.ordered_star = near
	asks.request_known = true
	asks.known_hull = 4.0
	_place(asks, near)
	asks.ordered_star = near
	away.ordered_star = near
	laid.laid_up = true
	lost.gone = true
	var list := ShipList.new()
	var make := func(_ship: Ship) -> ShipCard: return ShipCard.new()
	sim._known_cache.clear()
	sim.now = 100.0
	list.show_ships(sim, idle.id, make)
	_check(list.contents().map(func(g: Array) -> String: return g[0]) == ["Asking for repairs", "Waiting for orders",
			"Under way", "On station", "Laid up"], "ships are grouped by what they are doing, urgent first: %s" % [list.contents()])
	_check(list.card_of(lost) == null, "a lost ship has no card")
	var open: ShipCard = list.card_of(idle)
	var closed: ShipCard = list.card_of(guard)
	_check(open._explore.visible and not closed._posture.visible and not closed._age.visible, "only the selected card shows its orders")
	_check(closed._alert.text == "No commanding officer" and closed._alert.visible, "a short card still says what is wrong")
	_check(ShipCard.brief(sim, away).begins_with("To "), "and where a ship is bound")
	list._header("Laid up").pressed.emit()
	list.show_ships(sim, idle.id, make)
	_check(not list.card_of(laid).visible and list.card_of(idle).visible, "a folded group hides its cards")
	list.unfold(laid)
	list.show_ships(sim, idle.id, make)
	_check(list.card_of(laid).visible, "and shows them again")
	list.choose(ShipList.Group.NONE, ShipList.Sort.DAMAGED)
	list.show_ships(sim, idle.id, make)
	_check(list.contents().size() == 1 and list.contents()[0][1][0] == asks.name, "the most damaged ship comes first")
	list.choose(ShipList.Group.LOCATION, ShipList.Sort.NEAREST)
	list.show_ships(sim, idle.id, make)
	_check(list.contents()[0][0] == sim.stars[0].short_name() and list.contents()[1][1].size() == 2, "Sol is the first location")
	list.choose(ShipList.Group.ROLE, ShipList.Sort.NAME)
	list.show_ships(sim, idle.id, make)
	_check(list.contents().map(func(g: Array) -> int: return g[1].size()) == [2, 2, 1], "and ships can be grouped by class")
	list.choose(ShipList.Group.FORMATION, ShipList.Sort.OLDEST_REPORT)
	asks.ordered_leader = guard.id
	list.show_ships(sim, idle.id, make)
	_check(list.contents()[0][1].size() == 2 and list.contents()[1][0] == "Sailing alone", "or by formation")
	list.free()


# The "needs you" list names what headquarters knows of, most pressing first, and nothing else.
func _test_attention() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	sim.government.mandates.clear()
	sim.now = 100.0
	for ship in sim.ships:
		ship.laid_up = true
	var kinds := func() -> Array:
		sim._known_cache.clear()
		return Attention.gather(sim).map(func(i: Attention.Item) -> String: return i.kind)
	_check(kinds.call() == [], "with nothing to do, nothing is listed: %s" % [kinds.call()])
	var frigate := _add_ship(sim, "frigate")
	_check(kinds.call() == ["idle", "captain"], "an idle ship without a captain is listed for both")
	var second := _add_ship(sim, "survey")
	var third := _add_ship(sim, "envoy")
	_check(Attention.gather(sim)[0].targets == [frigate, second], "ships share a line, and an envoy ship waits by design")
	third.laid_up = true
	var panel := Inbox.new()
	var went := []
	panel.picked.connect(func(target: Variant) -> void: went.append(target))
	panel.show_items(sim)
	_check(panel.visible and panel._header.text.contains("2 matters for your decision") and not panel._scroll.visible, "it starts as one line")
	_check(panel._look[0] == Attention.Urgency.LATER, "in a plain color when nothing presses")
	root.add_child(panel)
	panel.show_items(sim)
	_check(panel._pulse == null, "and stays still")
	panel._header.pressed.emit()
	_check(panel._scroll.visible and panel._lines.get_child_count() == 2, "and opens into a list")
	for i in 3:
		panel._pick(0)
	_check(went == [frigate, second, frigate], "clicking again goes to the next ship")
	panel._header.pressed.emit()
	panel.show_items(sim)
	_check(panel.visible and panel._look[1] and panel._header.text == "2 matters pending", "once looked at, the bar goes quiet")
	var fourth := _add_ship(sim, "survey")
	panel.show_items(sim)
	_check(not panel._look[1] and panel._pulse == null, "until another ship is waiting")
	fourth.laid_up = true
	panel.show_items(sim)
	_check(panel._look[1], "and is quiet again once that ship is seen to")
	fourth.laid_up = false
	panel.show_items(sim)
	_check(not panel._look[1], "though the same ship waiting again is new")
	fourth.laid_up = true
	var settler := _add_ship(sim, "colony")
	settler.captain = 0
	for other in sim.stars:
		other.survey_known = false
	_check(not Attention.idle_ships(sim).has(settler), "a colony ship with no world to settle isn't waiting for orders")
	var world: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.rival < 0 and s.rival_claim_known < 0)[0]
	world.survey_known = true
	world.world = "none"
	_check(not Attention.idle_ships(sim).has(settler), "nor for a barren system")
	world.world = "marginal"
	_check(Attention.idle_ships(sim).has(settler), "but it is once a livable world is known")
	settler.ordered_star = world.id
	var settler_two := _add_ship(sim, "colony")
	_check(not Attention.idle_ships(sim).has(settler_two), "unless another ship is bound for the only one")
	settler.laid_up = true
	settler_two.laid_up = true
	world.survey_known = false
	frigate.request_known = true
	frigate.known_hull = 3.0
	var ultimatum := Rivals.Ultimatum.new()
	ultimatum.rival = rival
	ultimatum.deadline = 150.0
	sim.rivals.ultimatums.append(ultimatum)
	_check(not kinds.call().has("ultimatum"), "an ultimatum still on its way is not listed")
	ultimatum.heard = 100.0
	var mandate := Mandate.new(Mandate.Kind.SURVEY_COUNT, -1, 99.0)
	mandate.deadline_year = 1
	sim.government.mandates.append(mandate)
	_check(kinds.call().slice(0, 2) == ["ultimatum", "asking"] and not kinds.call().has("mandate"), "decisions with a deadline come first")
	_check(Attention.gather(sim)[0].line(sim.now).ends_with("50\u00a0d"), "with the days left")
	panel.show_items(sim)
	_check(panel._header.text.contains("2 urgent"), "the heading counts the urgent ones")
	_check(panel._look[0] == Attention.Urgency.URGENT and panel._pulse != null, "turns red, and pulses for something new")
	_check(panel._open, "it opens by itself")
	panel._header.pressed.emit()
	panel._header.pressed.emit()
	panel._header.pressed.emit()
	_check(not panel._open and not panel._look[1], "and stays red after a look, while something is urgent")
	panel._pulse.kill()
	panel._pulse = null
	panel.show_items(sim)
	_check(panel._pulse == null, "but only once")
	var note := Attention.Item.new()
	note.urgency = Attention.Urgency.NOTE
	note.targets = [rival]
	panel._items.assign([note])
	panel._show_lines()
	_check(panel._header.text == "1 under way" and panel._look[1], "what needs nothing isn't counted, and is quiet")
	panel._items.clear()
	panel._show_lines()
	_check(not panel.visible, "with nothing to do the bar is gone")
	panel.free()
	sim.now = 300.0
	_check(kinds.call().find("mandate") == 2, "a mandate is listed once its deadline is near")
	mandate.goal = 0.5
	mandate.baseline = -1.0
	_check(not kinds.call().has("mandate"), "unless what it asks for is already done")
	mandate.state = Mandate.State.MET
	var star: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.main_body and s.rival < 0)[0]
	var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
	colony._history.clear()
	colony.supplies = 5000.0
	colony.unrest = 60.0
	colony.record(0.0)
	_check(kinds.call().has("colony") and not kinds.call().has("mandate"), "so is a colony in trouble, and a mandate that is met is not")
	var captain := sim.roster.serving()[0]
	captain.status = Officer.Status.COMMAND
	captain.rank = Officer.Rank.COMMANDER
	captain.ship = frigate.id
	frigate.captain = captain.id
	captain.took_command = sim.now - Roster.TOUR_YEARS * Economy.YEAR + 1.0
	_check(not kinds.call().has("tour"), "a captain still on their tour is not listed")
	captain.took_command -= 2.0
	var tour: Array = Attention.gather(sim).filter(func(i: Attention.Item) -> bool: return i.kind == "tour")
	_check(tour.size() == 1 and tour[0].targets == [captain] and tour[0].urgency == Attention.Urgency.SOON, "one past the end of it is")
	frigate.ordered_star = 0
	_check(kinds.call().has("tour"), "also while their ship lies at Sol")
	frigate.track.legs.assign([Leg.stay(star.id, 0.0, 0.0, Leg.FOREVER)])
	_check(not kinds.call().has("tour"), "but not once their ship is called home")
	frigate.ordered_star = 1
	_check(kinds.call().has("tour"), "though they are if it is sent elsewhere")
	captain.rank = Officer.Rank.COMMODORE
	_check(not kinds.call().has("tour"), "and a Commodore has no tour to end")


# The console clicks, chimes for reports, and saves its gravest sound for battles and ultimatums.
func _test_sounds() -> void:
	var sounds := Sounds.new()
	root.add_child(sounds)
	sounds.set_process(false)
	sounds.play(Sounds.Cue.REPORT)
	sounds.play(Sounds.Cue.GRAVE)
	sounds.play(Sounds.Cue.DECISION)
	_check(sounds.latest == -1, "cues wait for the frame to end")
	sounds._process(0.02)
	_check(sounds.latest == Sounds.Cue.GRAVE, "and only the gravest is heard")
	sounds.play(Sounds.Cue.DECISION)
	sounds._process(0.02)
	_check(sounds.latest == Sounds.Cue.GRAVE, "nothing lesser talks over it")
	sounds._process(10.0)
	sounds.play(Sounds.Cue.REPORT)
	sounds._process(0.02)
	_check(sounds.latest == Sounds.Cue.REPORT, "until it is done")
	_check(not sounds._hum.playing and sounds._players.all(func(p: AudioStreamPlayer) -> bool: return not p.playing), "scripts make no noise")
	var button := Button.new()
	root.add_child(button)
	button.pressed.emit()
	_check(sounds.latest == Sounds.Cue.CLICK, "a new button clicks")
	button.free()
	for stream in Sounds.STREAMS + [Sounds.HUM]:
		_check(stream.get_length() > 0.04, "%s has a sound in it" % stream.resource_path)
	var ends: AudioStreamWAV = sounds._hum.stream
	_check(ends.loop_mode == AudioStreamWAV.LOOP_FORWARD and absf(ends.loop_end / float(ends.mix_rate) - 64.0) < 0.01, "the pad goes round without a gap")

	# The player's levels are kept, and a damaged file does no harm.
	DirAccess.make_dir_recursive_absolute(GroupedList.settings_path().get_base_dir())
	var menu := SoundControls.new(sounds)
	root.add_child(menu)
	menu._effects.value = 0.25
	menu._mute.button_pressed = true
	_check(sounds.effects == 0.25 and sounds.muted, "the controls set the levels")
	sounds.save()
	var again := Sounds.new()
	root.add_child(again)
	_check(again.effects == 0.25 and again.muted, "which are kept")
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	file.set_value("sound", "effects", "loud")
	file.set_value("sound", "hum", 40.0)
	file.set_value("sound", "muted", false)
	file.save(GroupedList.settings_path())
	var odd := Sounds.new()
	root.add_child(odd)
	_check(odd.effects == Sounds.EFFECTS and odd.hum == 1.0 and not odd.muted, "nonsense in the file is set right")
	file.erase_section("sound")
	file.save(GroupedList.settings_path())
	for node: Node in [menu, sounds, again, odd]:
		node.free()

	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	await process_frame
	main._sounds.latest = -1
	main.sim.add_log(main.sim.now, "An order.", "cmd")
	main.refresh()
	main._sounds._process(10.0)
	_check(main._sounds.latest == -1, "the player's own orders are quiet")
	main.sim.add_log(main.sim.now, "News.", "rep")
	main.refresh()
	main._sounds._process(10.0)
	_check(main._sounds.latest == Sounds.Cue.REPORT, "a report chimes")
	main._inbox.noticed.emit(["petition"] as Array[String])
	main._sounds._process(10.0)
	_check(main._sounds.latest == Sounds.Cue.DECISION, "a decision has its own sound")
	main._inbox.noticed.emit(["ultimatum"] as Array[String])
	main._sounds._process(10.0)
	_check(main._sounds.latest == Sounds.Cue.GRAVE, "an ultimatum is grave")
	main._sounds.latest = -1
	main.new_sector()
	main._sounds._process(10.0)
	_check(main._sounds.latest == -1, "a new sector starts quietly")
	main.queue_free()
	await process_frame


# The sky turns exactly as the maps do, and swings over when a system opens.
func _test_sky() -> void:
	var map := MapView.new()
	map._yaw = 0.7
	map._pitch = 1.1
	var basis := SpaceSky.camera_basis(0.7, 1.1)
	for p: Vector3 in [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0.3, -2.0, 5.0)]:
		_check((basis * map._to_camera(p)).is_equal_approx(p), "the sky's camera undoes the map's: %s" % p)
	map.free()
	var maps: MapArea = load("res://ui/main.tscn").instantiate().get_node("%MapArea")
	var main := maps.owner
	root.add_child(main)
	await process_frame
	await process_frame
	var sky := maps._sky
	_check(sky.get_index() == 0 and sky.mouse_filter == Control.MOUSE_FILTER_IGNORE, "it is behind everything and out of the way")
	var painting := func(seed_value: int) -> Basis:
		sky.hang(seed_value)
		sky.look(0.0, 1.0)
		return sky.material.get_shader_parameter("to_painting")
	_check(painting.call(5) == painting.call(5) and painting.call(5) != painting.call(6), "each sector has a sky of its own, and keeps it")
	maps._sector._yaw = 2.0
	maps._process(0.0)
	_check(sky._look == Vector2(2.0, maps._sector._pitch), "it follows the sector map")
	maps._opening = 1.0
	maps._process(0.0)
	_check(is_equal_approx(sky._look.y, maps._system._pitch) and is_equal_approx(angle_difference(sky._look.x, maps._system._yaw), 0.0),
			"and the system's when that is open")
	main.queue_free()
	await process_frame


func _test_right_click_orders() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	main.custom_minimum_size = Vector2(1440, 900)
	root.add_child(main)
	await process_frame
	main.get_node("%CouncilScreen").close()
	for i in 4:
		await process_frame
	var sim: Simulation = main.sim
	var map: StarMap = main._maps._sector
	var button := func(which: MouseButton, down: bool, at: Vector2) -> void:
		var event := InputEventMouseButton.new()
		event.button_index = which
		event.position = at
		event.pressed = down
		map._gui_input(event)
	var right := func(star: int, moved := Vector2.ZERO) -> void:
		var at := map.star_position(sim.stars[star])
		button.call(MOUSE_BUTTON_RIGHT, true, at)
		button.call(MOUSE_BUTTON_RIGHT, false, at + moved)
	var frigate := _ship_of(sim, "frigate")
	var captain := sim.roster.captain_of(frigate)
	captain.took_command = sim.now
	sim.raiders.clear()
	main.select_ship(frigate.id)
	var there: int = sim.lanes[0][0] if sim.lanes[0][0] != 0 else sim.lanes[0][1]
	right.call(there, Vector2(30, 0))
	_check(frigate.ordered_star == -1 and map._pan == map._whole_pan, "a right-drag neither sends nor pans")
	button.call(MOUSE_BUTTON_LEFT, true, map.star_position(sim.stars[there]))
	right.call(there)
	button.call(MOUSE_BUTTON_LEFT, false, map.star_position(sim.stars[there]))
	_check(frigate.ordered_star == -1, "nor does a right-click during another drag")
	right.call(0)
	_check(frigate.ordered_star == -1 and main._notice._text.text.contains("is at Sol"), "a ship isn't sent where it is")
	# Whatever the form would warn of keeps the ship where it is.
	var held := func(ship: Ship, what: String) -> void:
		main.select_ship(ship.id)
		var before := ship.ordered_star
		var orders := ship.unconfirmed_orders()
		right.call(there)
		_check(ship.ordered_star == before and ship.unconfirmed_orders() == orders and main._selected_star == there
				and main._notice._text.text.begins_with("Not sent"), what)
	captain.took_command = sim.now - Roster.TOUR_YEARS * Economy.YEAR - 5.0
	held.call(frigate, "a tour that is over asks first")
	captain.took_command = sim.now
	var form: SystemPanel = main._system
	for i in 4:
		await process_frame
	var pane := form._order_note.get_parent()
	while not pane is ScrollContainer:
		pane = pane.get_parent()
	_check((pane as Control).get_global_rect().grow(1.0).encloses(form._order_note.get_global_rect()), "and the form comes into view")
	right.call(there)
	_check(frigate.ordered_star == there and main._selected_star == there and frigate.unconfirmed_orders() == 1
			and main._notice._text.text.contains("ordered to"), "a right-click on a star sends the selected ship")
	right.call(there)
	_check(frigate.unconfirmed_orders() == 1, "but not twice")
	frigate.ordered_star = -1
	frigate.ordered_hunting = true
	held.call(frigate, "as does work the order would end")
	frigate.ordered_hunting = false
	frigate.ordered_investigation = 0
	held.call(frigate, "such as an investigation")
	_check(main._system._order_note.text.contains("is investigating"), "which the form says")
	frigate.ordered_investigation = -1
	var raider := Raider.new()
	raider.known_star = there
	raider.known_day = sim.now
	raider.known_count = Raider.MAX_BAND
	sim.raiders.append(raider)
	main.refresh()
	if sim.combat.forecast(sim, Combat.known_squadron(sim, frigate), Raider.MAX_BAND).x < 0.5:
		held.call(frigate, "raiders who would likely win ask first")
	sim.raiders.clear()
	var post := frigate.captain
	frigate.captain = -1
	held.call(frigate, "a ship without a commanding officer asks first")
	frigate.captain = post
	held.call(_ship_of(sim, "colony"), "a colony ship asks where to settle")
	held.call(_ship_of(sim, "cargo"), "a cargo transport asks for its route")
	main.select_ship(frigate.id)
	right.call(there)
	_check(frigate.ordered_star == there, "with nothing left to warn of it goes")
	# In a system there is nothing to right-click.
	main._maps.enter_system(there)
	main._maps._system._right_clicked(Vector2(100, 100))
	_check(frigate.ordered_star == there, "the system view gives no orders")
	main.queue_free()
	await process_frame


# A double-click on a ship's card finds it on the map, whatever the first click left under the mouse.
func _test_find_ship() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	main.custom_minimum_size = Vector2(1440, 900)
	root.add_child(main)
	await process_frame
	main.get_node("%CouncilScreen").close()
	main.select_ship(0)
	for i in 4:
		await process_frame
	var click := func(at: Vector2, double := false) -> void:
		for down: bool in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.position = at
			event.global_position = at
			event.pressed = down
			event.double_click = double and down
			root.push_input(event, true)
	var map: StarMap = main._maps._sector
	var ship: Ship = main.sim.ships[1]
	var card: ShipCard = main._ships.card_of(ship)
	(main._ships.find_parent("Scroll") as ScrollContainer).ensure_control_visible(card)
	for i in 2:
		await process_frame
	var at := card.get_global_rect().end - Vector2(12, 8)
	click.call(at)
	_check(main._selected_ship == 1 and map._flashed_ship == -1, "one click on a card only selects the ship")
	for i in 4:
		await process_frame
	click.call(at, true)
	_check(map._flashed_ship == 1 and map._glide != null, "a double-click finds it on the map")
	_check(main._selected_ship == 1, "and nothing else gets the second click")
	map._flashed_ship = -1
	click.call(Vector2(700, 20))
	click.call(at, true)
	_check(map._flashed_ship == -1, "a click elsewhere in between starts over")
	var places := {}
	for slot in 16:
		places[map._ship_at(main.sim.last_known(ship).state, slot).round()] = true
	_check(places.size() == 16, "ships at one star don't cover each other: %d places" % places.size())
	main._maps.enter_system(0)
	main._find_ship(ship)
	_check(main._maps.in_system and main._maps._system._flashed_ship == 1, "a ship in the open system is pointed out there")
	var captain: Officer = main.sim.roster.serving().filter(func(o: Officer) -> bool: return o.status == Officer.Status.COMMAND)[0]
	main._maps.leave_system()
	main.show_list(main.List.OFFICERS)
	for i in 4:
		await process_frame
	var officer_card: OfficerCard = main._officers.card_of(captain)
	at = officer_card._name.get_global_rect().get_center()
	click.call(at)
	click.call(at, true)
	_check(map._flashed_ship == captain.ship and main._officers._selected == captain, "an officer is found aboard their ship")
	captain.status = Officer.Status.IDLE
	main._find(captain)
	_check(map._flashed_star == 0 and map._flashed_ship == -1, "or at Sol without one")
	var star: StarSystem = main.sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.main_body and s.rival < 0)[0]
	var colony: Colony = main.sim.economy.found_colony(main.sim, star, star.main_body, 0.0)
	star.outpost = true
	star.outpost_known = true
	colony.news_delay = 0.0
	_check(colony.is_known(main.sim.now), "headquarters knows of the colony")
	main.show_list(main.List.COLONIES)
	main.refresh()
	for i in 4:
		await process_frame
	at = main._colonies.card_of(colony)._name.get_global_rect().get_center()
	click.call(at)
	click.call(at, true)
	_check(map._flashed_star == star.id and main._selected_star == star.id, "and a colony at its star")
	var barren: StarSystem = main.sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s != star)[-1]
	barren.survey_known = true
	main.show_list(main.List.SURVEYS)
	main.refresh()
	for i in 4:
		await process_frame
	at = main._surveys.card_of(barren)._name.get_global_rect().get_center()
	click.call(at)
	click.call(at, true)
	_check(map._flashed_star == barren.id and main._selected_star == barren.id, "so is a surveyed system")
	map._stop_gliding()
	map._zoom = StarMap.OPEN_ZOOM * 0.8
	map._pan += map.size / 2.0 - map.star_position(barren)
	map._wheel_turned(1.18, map.size / 2.0)
	_check(not main._maps.in_system, "the wheel stays on the sector map until few other stars are in view")
	var gap := func(zoom: float) -> float:
		map._zoom = zoom
		return map._ship_at(main.sim.last_known(ship).state, 0).distance_to(map._ship_at(main.sim.last_known(ship).state, 1))
	var near: float = gap.call(StarMap.OPEN_ZOOM)
	var far: float = gap.call(30.0)
	_check(absf(near - 3.0 * far) < 0.1, "ships at one star are three times as far apart up close: %.3f and %.3f" % [near, far])
	map._zoom = StarMap.OPEN_ZOOM * 0.95
	map._pan += map.size / 2.0 - map.star_position(barren)
	map._wheel_turned(1.18, map.size / 2.0)
	map._wheel_turned(1.18, map.size / 2.0)
	_check(main._maps.in_system and main._maps._system.star == barren, "and then opens the system")
	var wheel_out := func() -> void:
		for i in 40:
			if main._maps.in_system:
				main._maps._system._wheel_turned(1.0 / 1.18, map.size / 2.0)
	for i in 4:
		await process_frame
	wheel_out.call()
	for i in 4:
		await process_frame
	_check(not main._maps.in_system and map._zoom >= StarMap.OPEN_ZOOM * 0.99,
			"zooming out of a system the wheel opened stays close to its star: %.0f" % map._zoom)
	map.fit()
	var wide: float = map._zoom
	main._maps.enter_system(barren.id)
	wheel_out.call()
	_check(not main._maps.in_system and map._zoom >= StarMap.OPEN_ZOOM * 0.99
			and map.star_position(barren).distance_to(map.size / 2.0) < 1.0,
			"so does zooming out of one opened from the wide view: %.0f" % map._zoom)
	map.fit()
	main._maps.enter_system(barren.id)
	main._maps._back.pressed.emit()
	_check(not main._maps.in_system and is_equal_approx(map._zoom, wide), "the back button returns to the view it was opened from")
	for i in 4:
		await process_frame
	_check(is_equal_approx(map._zoom, wide), "and it still fits once the panels have settled")
	main._maps.enter_system(barren.id)
	for i in 4:
		await process_frame
	main._find_ship(ship)
	await create_timer(StarMap.FOCUS_SECONDS + 0.3).timeout
	_check(not main._maps.in_system and map._zoom >= StarMap.FOCUS_ZOOM * 0.99,
			"finding a ship elsewhere while a system is open zooms all the way to it: %.0f" % map._zoom)
	main.free()


# The keys work whatever was clicked last, and leave typing and open screens alone.
func _test_shortcuts() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	# Without a window, the screen would be too small for the cards.
	main.custom_minimum_size = Vector2(1440, 900)
	root.add_child(main)
	await process_frame
	var press := func(code: Key, shift := false) -> void:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = true
		event.shift_pressed = shift
		root.push_input(event)
	press.call(KEY_2)
	_check(main.speed == 0.0, "the keys wait while the council is open")
	main.get_node("%CouncilScreen").close()
	press.call(KEY_2)
	_check(main.speed == 7.0, "2 sets the second speed")
	main._speed_buttons[3].grab_focus()
	press.call(KEY_SPACE)
	_check(main.speed == 0.0, "Space pauses, whatever button has the focus")
	press.call(KEY_SPACE)
	_check(main.speed == 7.0, "and carries on at the last speed")
	main.set_speed(0.0)
	var idle := Attention.idle_ships(main.sim)
	_check(idle.size() >= 3, "a new fleet waits for orders")
	main.select_ship(idle[0].id)
	press.call(KEY_TAB)
	_check(main._selected_ship == idle[1].id, "Tab goes to the next idle ship")
	press.call(KEY_TAB, true)
	press.call(KEY_TAB, true)
	_check(main._selected_ship == idle.back().id, "and Shift+Tab goes back, around the end")
	var mandates: MandatesPanel = main.get_node("%MandatesPanel")
	var inbox: Inbox = main._inbox
	_check(not mandates.is_open() and mandates._fold.text == "Mandates (%d)" % main.sim.government.mandates.size(), "the mandates start as a strip")
	press.call(KEY_M)
	main.refresh()
	_check(mandates._scroll.visible, "M opens them")
	press.call(KEY_I)
	_check(inbox.is_open() and not mandates.is_open(), "I opens the inbox, and folds them")
	press.call(KEY_M)
	_check(not inbox.is_open() and mandates.is_open(), "and the other way round")
	var ultimatum := Rivals.Ultimatum.new()
	ultimatum.rival = main.sim.rivals.list[0]
	ultimatum.heard = 0.0
	ultimatum.deadline = 90.0
	main.sim.rivals.ultimatums.append(ultimatum)
	main.refresh()
	var card := func() -> Control: return inbox.decisions.card_for(ultimatum)
	_check(inbox.is_open() and card.call().is_visible_in_tree() and not mandates.is_open(), "a new decision opens the inbox at its card")
	press.call(KEY_I)
	main.refresh()
	_check(not inbox.is_open(), "which can be folded away too")
	main.go_to(ultimatum)
	_check(card.call().is_visible_in_tree(), "going to a decision shows it")
	inbox._pick(0)
	_check(inbox.is_open() and not card.call().is_visible_in_tree(), "clicking its line folds the card")
	inbox._pick(0)
	_check(card.call().is_visible_in_tree(), "and opens it again")
	var last := ultimatum
	for i in 24:
		last = Rivals.Ultimatum.new()
		last.rival = ultimatum.rival
		last.heard = 0.0
		last.deadline = 90.0
		main.sim.rivals.ultimatums.append(last)
	main.refresh()
	_check(card.call().is_visible_in_tree(), "more decisions don't take over from the one that is open")
	for i in 6:
		await process_frame
	var zoom: Control = main.get_node("%ZoomIn")
	_check(inbox._scroll.get_v_scroll_bar().visible and inbox.get_global_rect().end.y <= zoom.get_global_rect().position.y,
			"many of them scroll, clear of the zoom buttons (%d, %d)" % [inbox.get_global_rect().end.y, zoom.get_global_rect().position.y])
	main.go_to(last)
	for i in 6:
		await process_frame
	_check(inbox._scroll.get_global_rect().grow(1.0).encloses(inbox.decisions.card_for(last).get_global_rect()), "going to a decision scrolls to it")
	var at := inbox._scroll.scroll_vertical
	main.sim.now += 1.0
	main.refresh()
	for i in 4:
		await process_frame
	_check(at > 0 and inbox._scroll.scroll_vertical == at, "the list stays where it was as days pass")
	main.sim.rivals.ultimatums.clear()
	inbox.close()
	main.refresh()
	main.sim.rivals.ultimatums.append(ultimatum)
	main.refresh()
	_check(inbox.is_open(), "a decision that comes back opens it")
	main.sim.rivals.ultimatums.clear()
	main.refresh()
	_check(not inbox.is_open(), "and it folds by itself once that is made")
	main.open_title()
	main._title.show_page(TitleScreen.Page.NEW_GAME)
	main._title._seed.grab_focus()
	press.call(KEY_2)
	_check(main.speed == 0.0, "typing a seed doesn't start the clock")
	main.queue_free()
	await process_frame


# The log can be narrowed to one subject, and its entries lead to what they are about.
func _test_log() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var ship := _add_ship(sim, "frigate")
	var star: StarSystem = sim.stars[5]
	var panel := LogPanel.new()
	var went := []
	panel.picked.connect(func(target: Variant) -> void: went.append(target))
	var topics_of := func(text: String, type := "rep") -> Array:
		sim.add_log(sim.now, text, type)
		panel.show_log(sim)
		var topics: Array = panel._lines[sim.log_entries[0]].topics.keys()
		topics.sort()
		return topics
	var text := func() -> String: return panel._lines[sim.log_entries[0]].text
	_check(topics_of.call("%s acknowledges orders for %s." % [ship.name, star.full_name()]) == [LogPanel.Topic.FLEET],
			"orders are about the fleet")
	_check(text.call().begins_with("[url=star:5]") and text.call().contains("[url=ship:%d]" % ship.id),
			"the entry leads to the star, and the ship's name to the ship")
	_check(text.call().contains("[u]%s[/u]" % star.full_name()), "a star's full name is one link")
	_check(topics_of.call("CONTACT: raiders, 2 ships, at %s on Day 3." % star.full_name()) == [LogPanel.Topic.BATTLES], "raiders are under battles")
	_check(topics_of.call("CONTACT: raiders, 2 ships, at Sol on Day 3 (sighted by %s)." % ship.name) == [LogPanel.Topic.BATTLES],
			"whichever ship saw them")
	_check(topics_of.call("Personnel: 3 candidates are applying.") == [LogPanel.Topic.FLEET] and text.call().begins_with("[url=officers]"),
			"candidates lead to the officers")
	_check(topics_of.call("Mandate met: Have 2 frigates in service.") == [LogPanel.Topic.COUNCIL], "a mandate is under the council")
	_check(text.call().begins_with("[url=council]"), "and leads there")
	_check(topics_of.call("CLAIM: %s claims %s." % [rival.name, star.full_name()]) == [LogPanel.Topic.RIVALS], "a claim is about a rival")
	_check(topics_of.call("Construction of Ceres (cargo transport) has begun at Sol.") == [LogPanel.Topic.FLEET], "building is about the fleet")
	_check(topics_of.call("Bastion: supplies are low.") == [LogPanel.Topic.COLONIES], "supplies are about a colony")
	_check(topics_of.call("NEWS: %s claims %s." % [rival.name, star.full_name()], "news") == [LogPanel.Topic.NEWS], "a headline is only news")
	panel.choose(LogPanel.Topic.RIVALS)
	_check(panel._text.get_parsed_text().contains("CLAIM") and not panel._text.get_parsed_text().contains("Mandate"), "a filter hides the rest")
	_check(panel._buttons[0].text == "All" and not panel._buttons[0].button_pressed, "with nothing new")
	topics_of.call("Mandate met: Survey 3 systems.")
	_check(panel._buttons[0].text == "All · 1 new", "news it hides is counted")
	panel.choose(LogPanel.Topic.ALL)
	_check(panel._buttons[0].text == "All" and panel._text.get_parsed_text().contains("Survey 3"), "and shown again under All")
	var battle := Battle.new()
	battle.star = star
	sim.add_log(sim.now, "BATTLE: %s won." % ship.name, "rep")
	sim.log_entries[0].battle = battle
	panel.show_log(sim)
	_check(not text.call().contains("won"), "a battle not yet watched keeps its result")
	panel._pick(text.call().get_slice("[url=", 1).get_slice("]", 0))
	_check(went == [battle], "and leads to the replay")
	battle.seen = true
	panel.show_log(sim)
	_check(text.call().contains("won"), "until it has been watched")
	panel._pick("ship:%d" % ship.id)
	panel._pick("star:5")
	panel._pick("council")
	_check(went.slice(1) == [ship, star, "council"], "links lead to ships, stars and screens")
	ship.gone = true
	panel.show_log(sim)
	_check(not text.call().contains("[url=ship:"), "a lost ship is not a link")
	panel.free()


# Anything headquarters knows of can be found by part of its name.
func _test_search() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main.get_node("%CouncilScreen").close()
	var sim: Simulation = main.sim
	var search: SearchBox = main._search
	var press := func(code: Key) -> void:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = true
		root.push_input(event)
	var targets := func(typed: String) -> Array:
		return SearchBox.find(sim, typed).map(func(m: SearchBox.Match) -> Object: return m.target)
	var ship := sim.ships[1]
	_check(targets.call(ship.name.to_lower()).front() == ship, "a ship is found in lower case")
	_check(targets.call(ship.name.left(3)).has(ship), "and by the start of its name")
	_check(targets.call("") == [] and targets.call("zzzz") == [], "nothing is found for nothing")
	ship.gone = true
	_check(not targets.call(ship.name).has(ship), "a ship that is gone is not found")
	ship.gone = false
	var officer: Officer = sim.roster.serving()[0]
	_check(targets.call(officer.name.get_slice(" ", 1)).has(officer), "an officer is found by surname")
	var star: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.claim and s.main_body and s.rival < 0)[0]
	_check(targets.call(star.claim).has(star) and targets.call(star.name).has(star), "a star by either of its names")
	var colony := sim.economy.found_colony(sim, star, star.main_body, sim.now)
	_check(targets.call(star.name).has(star), "a colony headquarters hasn't heard of is not given away")
	colony.founded_day -= colony.news_delay
	_check(targets.call(star.name).has(colony) and not targets.call(star.name).has(star), "a known one stands for its star")
	press.call(KEY_F)
	_check(search.visible and search._edit.has_focus(), "F opens the search")
	search._edit.text = ship.name
	search._search(ship.name)
	press.call(KEY_ENTER)
	_check(not search.visible and main._selected_ship == ship.id, "Enter goes to the best match")
	press.call(KEY_F)
	search._search("a")
	press.call(KEY_DOWN)
	_check(search._at == 1 and search._rows.get_child(1).button_pressed, "the arrows choose another")
	press.call(KEY_ESCAPE)
	_check(not search.visible, "Esc closes it")
	press.call(KEY_2)
	_check(main.speed == 7.0, "and the shortcuts work again")
	press.call(KEY_F)
	main.open_council()
	_check(not search.visible, "it gives way to a screen that opens")
	main.queue_free()
	await process_frame


# The sunlit side of a planet covers as much of its disc as the light should, whichever way it falls.
func _test_lit_side() -> void:
	var map := SystemMap.new()
	var corners := SystemMap._lit_triangles()
	for z: float in [-1.0, -0.9, -0.4, 0.0, 0.5, 1.0]:
		var points := map._lit_side(Vector2(50, 40), 4.0, Vector3(sqrt(1.0 - z * z), 0.0, z))
		var area := 0.0
		for i in range(0, corners.size(), 3):
			var a := points[corners[i]]
			area += absf((points[corners[i + 1]] - a).cross(points[corners[i + 2]] - a)) / 2.0
		var share := area / (PI * 16.0)
		_check(absf(share - (1.0 + clampf(z, -0.95, 0.95)) / 2.0) < 0.02, "with the light at %.1f, %.2f of the disc is lit" % [z, share])
	map.free()


# An open forward shipyard's buttons fit the system panel.
func _test_panel_width() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var star: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.main_body and s.rival < 0)[0]
	var colony := sim.economy.found_colony(sim, star, star.main_body, -3000.0)
	colony.stage = Colony.Stage.COLONY
	colony._history.clear()
	colony.record(-1000.0)
	main.select_star(star.id)
	var panel: SystemPanel = main.get_node("%SystemPanel")
	var width := panel.get_combined_minimum_size().x
	var yard := Economy.Shipyard.new()
	yard.star = star.id
	yard.ready_day = -1500
	sim.economy.shipyards[star.id] = yard
	main.refresh()
	_check(panel._forward_builds.is_visible_in_tree(), "an open shipyard shows what it can build")
	_check(panel.get_combined_minimum_size().x <= width, "without widening the panel")
	main.queue_free()
	await process_frame


# Every typeface can show the marks the console uses, at about the same size.
func _test_faces() -> void:
	var line := "Upkeep takes 80% of the O&M money."
	var plex := ConsoleTheme.PLEX_SANS.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 100)
	for face: ConsoleTheme.Face in ConsoleTheme.Face.values():
		ConsoleTheme.use_face(face)
		var its_name := ConsoleTheme.FACE_NAMES[face]
		var size := ConsoleTheme.sans.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 100)
		# Workbench sits on shorter lines, which only leaves more room.
		_check(absf(size.x / plex.x - 1.0) < 0.1 and size.y / plex.y > 0.8 and size.y / plex.y < 1.1, "%s is about as large as Plex: %s" % [its_name, size / plex])
		for mark in "→·–…“”’−×":
			var known := ConsoleTheme.sans.has_char(mark.unicode_at(0))
			for other in ConsoleTheme.sans.fallbacks:
				known = known or other.has_char(mark.unicode_at(0))
			_check(known, "%s can show %s" % [its_name, mark])
			known = ConsoleTheme.title.has_char(mark.unicode_at(0))
			for other in (ConsoleTheme.title as FontFile).fallbacks if ConsoleTheme.title is FontFile else ConsoleTheme.sans.fallbacks + [ConsoleTheme.sans]:
				known = known or other.has_char(mark.unicode_at(0))
			_check(known, "titles in %s can show %s" % [its_name, mark])
		var digits := func(text: String) -> float: return ConsoleTheme.mono.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x
		_check(is_equal_approx(digits.call("1111"), digits.call("8080")), "%s lines up figures in columns" % its_name)
		_check(is_equal_approx(ConsoleTheme.clock.get_string_size("1111").x, ConsoleTheme.clock.get_string_size("8080").x), "the date keeps still in %s" % its_name)
	# The default set shows every kind of name in VT323, and running text in Electrolize.
	ConsoleTheme.use_face(ConsoleTheme.Face.WORKBENCH_TITLES)
	var names := ConsoleTheme.build()
	for type: String in ["ShipName", "SystemEntry", "SystemName", "Category", "NameLink", "NameRow", "NamePicker", "NameEntry"]:
		_check(names.get_font("font", type) == ConsoleTheme.mono_bold, "%s is in VT323" % type)
	for type: String in ["Note", "Value", "Heading", "Condition"]:
		_check(names.get_font("font", type) in [ConsoleTheme.sans, ConsoleTheme.sans_bold], "%s is in Electrolize" % type)
	ConsoleTheme.use_face(ConsoleTheme.Face.PLEX)


# The console's frames, headings and banners drift with the state; contacts and warnings never do.
func _test_chrome_shift() -> void:
	ConsoleTheme.use_alignment(0.0)
	_check(ConsoleTheme.chrome == ConsoleTheme.CHROME and ConsoleTheme.line == ConsoleTheme.LINE, "a centered state has the plain console")
	var before := -1.0
	for alignment in range(100, -101, -20):
		ConsoleTheme.use_alignment(alignment)
		var warmth := ConsoleTheme.header.r - ConsoleTheme.header.b
		_check(before == -1.0 or warmth > before, "the header is redder at %d" % alignment)
		before = warmth
		for ground: Color in [ConsoleTheme.panel, ConsoleTheme.header, ConsoleTheme.field]:
			for text: Color in [ConsoleTheme.chrome, ConsoleTheme.INK, ConsoleTheme.DIM, ConsoleTheme.HOSTILE]:
				_check(_contrast(text, ground) >= 3.6, "text can be read at %d: %.1f" % [alignment, _contrast(text, ground)])
		var theme := ConsoleTheme.build()
		_check(theme.get_color("font_color", "ShipName") == ConsoleTheme.FRIENDLY
				and theme.get_stylebox("normal", "Danger").border_color == ConsoleTheme.HOSTILE, "friendly and hostile stay as they are")
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main._title.regime = Government.Regime.REPUBLIC
	main.new_sector()
	_check(main.theme.get_color("font_color", "Title") == ConsoleTheme.CHROME, "a Republic starts with the plain console")
	main.sim.government.alignment = -30.0
	main.refresh()
	_check(main.theme.get_color("font_color", "Title") == ConsoleTheme.CHROME.lerp(ConsoleTheme.CHROME_COLORS[0], 0.3),
			"and drifts within a regime, not only between them")
	main._choose_face(ConsoleTheme.Face.PLEX)
	_check(main.theme.get_stylebox("panel", "HeaderPanel").bg_color == ConsoleTheme.header
			and ConsoleTheme.header != ConsoleTheme.HEADER_COLORS[1], "a change of typeface keeps the tint")
	main.new_sector()
	_check(main.theme.get_color("font_color", "Title") == ConsoleTheme.CHROME, "a new sector starts afresh")
	main.queue_free()
	await process_frame


# The council's tone runs from commands to requests. What it wants stays the same.
func _test_council_voice() -> void:
	var sim := Simulation.new(1977, "Middle", true, false)
	var gov := sim.government
	var mandate := Mandate.new(Mandate.Kind.SURVEY_COUNT, -1, 3.0)
	for pair in [[-100.0, "You will survey 3 more systems"], [-49.0, "You are to survey 3 more systems"],
			[0.0, "Survey 3 more systems"], [10.0, "Please survey 3 more systems"], [100.0, "We ask that you survey 3 more systems"]]:
		gov.alignment = pair[0]
		_check(CouncilVoice.ask(sim, mandate) == pair[1], "at %d: %s" % [pair[0], CouncilVoice.ask(sim, mandate)])
	gov.alignment = -15.0
	_check(gov.regime() == Government.Regime.REPUBLIC and CouncilVoice.tone(-15.0) == CouncilVoice.Tone.ORDER,
			"the tone hardens before the government changes")
	for tone in CouncilVoice.Tone.size():
		var alignment := CouncilVoice.FLOORS[tone]
		gov.alignment = alignment
		var plain := tone == CouncilVoice.Tone.PLAIN
		_check((CouncilVoice.closing(alignment) == "") == plain, "only a plain council says nothing more")
		_check(CouncilVoice.briefing(gov).contains(gov.admiral) and CouncilVoice.briefing(gov).contains(gov.government_name())
				and CouncilVoice.briefing(gov).contains("vote"), "every briefing names the Admiral and state, and says there is a vote")
		for grade in Review.GRADES.size():
			_check((CouncilVoice.remark(alignment, grade) == "") == plain, "and after a review")
	gov.alignment = -90.0
	gov.add_mandate(sim, Mandate.Kind.ENVOY_SHIP, 0, -1, "The council answers")
	sim.advance(1.0, false)
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("mandate: You will have an envoy ship in service.")),
			"a new mandate is worded so in the log")
	var card := MandateCard.new()
	root.add_child(card)
	card.show_mandate(sim, gov.mandates.back())
	_check(card._status.text == "You will have an envoy ship in service", "and on its card")
	_check(card._icon.heading == "Diplomacy" and card._icon.tint == Color.TRANSPARENT, "with the icon for its heading")
	var headings := {}
	for kind: Mandate.Kind in Mandate.INFO:
		headings[Mandate.INFO[kind][0]] = true
		_check(MandateIcon.DRAWINGS.has(Mandate.INFO[kind][0]), "%s mandates have an icon" % Mandate.INFO[kind][0])
	_check(MandateIcon.DRAWINGS.size() == headings.size(), "and no icon goes unused")
	gov.mandates.back().state = Mandate.State.MET
	card.show_mandate(sim, gov.mandates.back())
	_check(card._status.text == "Have an envoy ship in service", "but plainly once it is settled")
	_check(card._icon.tint == MandateCard.OUTCOME_COLORS[Mandate.State.MET], "and its icon shows the outcome")
	card.queue_free()
	while gov.reviews.is_empty():
		sim.advance(5.0, false)
	var review: Review = gov.reviews.back()
	_check((review.verdict == "") != (review.remark == ""), "a hard council remarks on a review unless it has a verdict")
	await process_frame


# Headlines come from real events, after word of them, in a voice that suits the state.
func _test_news() -> void:
	var words := {"ship": "Wren", "place": "Bastion", "rival": "the X", "Rival": "The X", "admiral": "Varga", "home": "strained",
			"officer": "Captain Ito", "medal": "Medal of Valor"}
	for kind: String in News.HEADLINES:
		for voice: News.Voice in News.Voice.values():
			for line: String in News.lines_for(kind, voice):
				_check(not line.format(words).contains("{"), "%s: every word is filled in: %s" % [kind, line])
		_check(not News.lines_for(kind, News.Voice.PLAIN).is_empty() and not News.lines_for(kind, News.Voice.OPEN).is_empty(),
				"%s: only an official voice is silent" % kind)
	_check(News.voice(-5.0, 0.0) == News.Voice.PLAIN and News.voice(-80.0, 0.99) == News.Voice.OFFICIAL
			and News.voice(80.0, 0.99) == News.Voice.OPEN, "plain in the center, slanted at the ends")
	_check(News.voice(-40.0, 0.4) == News.Voice.OFFICIAL and News.voice(-40.0, 0.6) == News.Voice.PLAIN, "and a mix between")
	var headlines := func(sim: Simulation) -> Array:
		return sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool: return e.type == "news")
	for regime in [Government.Regime.MARTIAL_HEGEMONY, Government.Regime.CONCORD]:
		var sim := Simulation.new(1977, "Middle", true, false, regime)
		var rival: Rival = sim.rivals.list[0]
		sim.news.post(sim, "raid", null, 3)
		sim.news.post(sim, "war", rival)
		sim.news.post(sim, "ultimatum", rival)
		sim.news.post(sim, "ultimatum", rival)
		sim.advance(1.0, false)
		_check(headlines.call(sim).is_empty(), "the news media take a day or two")
		sim.advance(30.0, false)
		var texts: Array = headlines.call(sim).map(func(e: Simulation.LogEntry) -> String: return e.text)
		var count := func(part: String) -> int: return texts.filter(func(t: String) -> bool: return t.contains(part)).size()
		var official: bool = regime == Government.Regime.MARTIAL_HEGEMONY
		_check(count.call("raiders") == (0 if official else 1), "only an open press mentions a raid")
		_check(count.call("To arms!" if official else "march against it") == 1, "war is told each side's way")
		_check(count.call("does not bow" if official else "ultimatum") == 1, "the same news isn't reported twice")
		var times: Array = headlines.call(sim).map(func(e: Simulation.LogEntry) -> float: return e.time)
		for i in times.size() - 1:
			_check(times[i] - times[i + 1] >= News.GAP, "headlines are spaced out")
	# A battle's result isn't given away before it has been watched.
	var quiet := Simulation.new(1977, "Middle")
	var battle := Battle.new()
	quiet.news.post(quiet, "battle_won", null, 3, {}, battle)
	quiet.advance(10.0, false)
	_check(headlines.call(quiet).is_empty(), "a battle nobody has watched stays out of the news")
	battle.seen = true
	quiet.advance(1.0, false)
	_check(headlines.call(quiet).size() == 1, "and is in them once it has been")
	for i in 4:
		quiet.news.post(quiet, "outpost", null, 3)
	quiet.government.alignment = 80.0
	quiet.advance(40.0, false)
	var said: Array = headlines.call(quiet).map(func(e: Simulation.LogEntry) -> String: return e.text)
	_check(said.size() == 5 and range(3).all(func(i: int) -> bool: return said[i] != said[i + 1]), "never the same words twice running")
	# Headlines change nothing else.
	var with := Simulation.new(7, "Middle")
	var without := Simulation.new(7, "Middle")
	without.news._last = INF
	with.advance(1500.0, false)
	without.advance(1500.0, false)
	var plain := func(sim: Simulation) -> Array:
		return sim.log_entries.filter(func(e: Simulation.LogEntry) -> bool: return e.type != "news").map(
				func(e: Simulation.LogEntry) -> String: return e.text).slice(0, 100)
	_check(plain.call(with) == plain.call(without) and headlines.call(with).size() > headlines.call(without).size(),
			"the game goes the same with and without them")


# A sector with one supplied settlement next to Sol, and no raiders or rivals to disturb it.
func _loyal_colony(jumps := 1) -> Array:
	var sim := Simulation.new(1977, "Middle")
	sim.raiders.clear()
	sim.rivals.list.clear()
	sim.intel.dossiers.clear()
	for star in sim.stars:
		if sim.hops[star.id] == jumps and star.main_body and star.rival < 0:
			star.outpost = true
			star.outpost_known = true
			var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
			colony.stage = Colony.Stage.SETTLEMENT
			colony.population = 3000.0
			colony.news_delay = 0.0
			return [sim, colony]
	return []


# Advances with the colony kept in supplies, or kept without.
func _live(sim: Simulation, colony: Colony, days: int, supplied := true) -> void:
	for i in days / 10:
		colony.supplies = 100.0 if supplied else 0.0
		sim.advance(10.0, false)


func _test_loyalty() -> void:
	# A well-supplied colony within reach never petitions.
	var pair := _loyal_colony()
	var sim: Simulation = pair[0]
	var colony: Colony = pair[1]
	_live(sim, colony, 2000)
	_check(sim.separatism.petitions.is_empty() and is_equal_approx(colony.loyalty, 60.0), "looked after, a colony stays loyal")
	# One left without supplies loses loyalty over years, and asks for them.
	pair = _loyal_colony()
	sim = pair[0]
	colony = pair[1]
	_live(sim, colony, 360, false)
	_check(colony.loyalty < 52.0 and colony.loyalty > 48.0, "loyalty falls about 10 a year (%.0f)" % colony.loyalty)
	_check(colony.unrest > 25.0 and ", ".join(colony.complaints) == "no supplies", "unrest is quicker, and it says why")
	while sim.separatism.waiting(sim).is_empty() and sim.now < 2000.0:
		_live(sim, colony, 10, false)
	var petition: Separatism.Petition = sim.separatism.waiting(sim).front()
	_check(petition != null and petition.demand == Separatism.Demand.SUPPLIES, "a colony without supplies asks for them")
	_check(sim.now >= petition.sent + sim.courier_delay(petition.star, 0.0), "the petition comes by courier")
	# Promised and delivered.
	var before := colony.loyalty
	sim.separatism.reply(sim, petition, true)
	_check(sim.separatism.promises(sim) == [petition], "the promise is remembered")
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "promise"), "and on the list of what needs you")
	_live(sim, colony, 60)
	_check(petition.settled and colony.loyalty > before + 10.0 and not colony.slowdown, "supplies keep the promise")
	_live(sim, colony, 60)
	_check(sim.separatism.promises(sim).is_empty(), "and headquarters hears of it")

	# Turned down, ignored, or promised and let down: each colony works slowly, by how much it was hurt.
	var loyalties := []
	for way in ["refuse", "ignore", "break"]:
		pair = _loyal_colony()
		sim = pair[0]
		colony = pair[1]
		colony.loyalty = 39.0
		colony.unrest = 50.0
		_live(sim, colony, 70, false)
		petition = sim.separatism.waiting(sim).front()
		_check(petition != null, "%s: it petitions" % way)
		if way != "ignore":
			sim.separatism.reply(sim, petition, way == "break")
		before = colony.loyalty
		var normal := colony.output
		while not colony.slowdown and sim.now < 1500.0:
			_live(sim, colony, 10, false)
		_check(petition.settled and colony.slowdown, "%s: it slows down" % way)
		loyalties.append(before - colony.loyalty)
		_live(sim, colony, 10, false)
		_check(colony.output < normal * 0.6, "%s: half as much is sent" % way)
		var told := func(text: String) -> bool: return sim.log_entries.any(
				func(e: Simulation.LogEntry) -> bool: return e.text.contains(text))
		_live(sim, colony, 50, false)
		_check(told.call("gives no reason") and not told.call("SLOWDOWN at"), "%s: first only that less is shipped" % way)
		_live(sim, colony, 60, false)
		_check(told.call("SLOWDOWN at"), "%s: the reason comes later" % way)
		_check(ColonyCard.trouble(sim, colony) == "Shipping half of what it should." or colony.last_known(sim.now).supplies <= 0.0, "it shows on its card")
		colony.loyalty = 50.0
		_live(sim, colony, 10)
		_check(not colony.slowdown, "%s: won back, it goes back to work" % way)
	_check(loyalties[0] < loyalties[1] and loyalties[1] < loyalties[2], "a refusal hurts least and a broken promise most %s" % [loyalties])

	# A quota and a say cost goodwill at once, and last.
	for demand: Separatism.Demand in [Separatism.Demand.QUOTA, Separatism.Demand.SAY]:
		pair = _loyal_colony()
		sim = pair[0]
		colony = pair[1]
		var faction := Councillor.Faction.INDUSTRIALISTS if demand == Separatism.Demand.QUOTA else Councillor.Faction.HAWKS
		var likes := func() -> float:
			return sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == faction)[0].relationship
		var liked: float = likes.call()
		colony.loyalty = 35.0
		sim.separatism._petition(sim, colony, demand, 0)
		sim.separatism.reply(sim, sim.separatism.petitions[0], true)
		_check(is_equal_approx(likes.call(), liked - 3.0), "granting it costs goodwill")
		_live(sim, colony, 60)
		_check(colony.has_say == (demand == Separatism.Demand.SAY) and (colony.quota < 1.0) == (demand == Separatism.Demand.QUOTA)
				and colony.loyalty > 45.0, "and the colony has what it asked for")

	# Beyond reach, even a supplied colony turns away over a few years. Each answer leads somewhere else.
	for agree: bool in [true, false]:
		pair = _loyal_colony(Economy.REACH + 1)
		sim = pair[0]
		colony = pair[1]
		while sim.separatism.waiting(sim).is_empty() and sim.now < 2000.0:
			_live(sim, colony, 10)
		_check(sim.now > 600.0 and sim.now < 1500.0, "a distant colony petitions after two to four years (Day %d)" % sim.now)
		sim.separatism.reply(sim, sim.separatism.waiting(sim)[0], agree)
		_live(sim, colony, 1500)
		_check(colony.slowdown != agree and sim.separatism.petitions.size() == (1 if agree else 2),
				"heard, it is content; turned down, it works slowly and asks again")

	# A guard makes a distant colony loyal, and it wants one after an attack.
	pair = _loyal_colony()
	sim = pair[0]
	colony = pair[1]
	_check(sim.separatism._causes(sim, colony, true).any(func(c: Array) -> bool: return c[1] == Separatism.GUARDED), "a guard counts")
	colony.attacked = 100.0
	_check(sim.separatism._demand(sim, colony, false, 200) == Separatism.Demand.PROTECTION, "attacked, it asks for a frigate")
	_check(sim.separatism._demand(sim, colony, true, 200) != Separatism.Demand.PROTECTION, "but not with one there")
	before = colony.loyalty
	sim.separatism.attack_settled(sim, colony.star.id, false)
	_check(colony.loyalty == before + Separatism.ATTACK_UNANSWERED, "an unanswered attack is held against Sol")
	# A colony that is lost takes its petition with it.
	sim.separatism._petition(sim, colony, Separatism.Demand.SAY, 0)
	sim.economy.cede_colony(sim, colony)
	sim.advance(1.0, false)
	_check(sim.separatism.petitions[0].settled and sim.separatism.waiting(sim).is_empty(), "a lost colony's petition is dropped")


# The icon on the first decision card, or nothing.
func _icon_of(panel: DecisionCards) -> String:
	for icon: Node in panel.cards[0].find_children("*", "Control", true, false):
		if icon is MandateIcon:
			return icon.heading if MandateIcon.DECISIONS.has(icon.heading) else ""
	return ""


func _test_petition_card() -> void:
	var pair := _loyal_colony()
	var sim: Simulation = pair[0]
	var colony: Colony = pair[1]
	sim.separatism._petition(sim, colony, Separatism.Demand.PROTECTION, 0)
	sim.advance(60.0, false)
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.sim = sim
	var panel: DecisionCards = main._inbox.decisions
	main._inbox.show_items(sim)
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "petition"), "a petition is on the list of what needs you")
	var answers := []
	panel.petition_answered.connect(func(p: Separatism.Petition, agree: bool) -> void: answers.append([p, agree]))
	var buttons := panel.cards[0].find_children("*", "Button", true, false)
	_check(buttons.size() == 2 and buttons[0].text == "Promise it", "a petition's card has two answers")
	_check(_icon_of(panel) == "Petition", "and its own icon")
	buttons[0].pressed.emit()
	_check(answers == [[sim.separatism.petitions[0], true]] and sim.separatism.petitions[0].answer == Separatism.Answer.AGREE,
			"and passes them on")
	_check(sim.separatism.waiting(sim).is_empty(), "an answered petition no longer waits")
	main.queue_free()
	await process_frame


# A colony in revolt that headquarters has heard of, and the uprising.
func _revolt(demand: Separatism.Demand, regime := Government.Regime.REPUBLIC) -> Array:
	var pair := _loyal_colony()
	var sim: Simulation = pair[0]
	var colony: Colony = pair[1]
	sim.government.alignment = [-80.0, -40.0, 0.0, 40.0, 80.0][regime]
	colony.last_demand = demand
	colony.loyalty = 28.0
	colony.slowdown = true
	colony.supplies = 100.0
	var uprising := sim.uprisings.rise(sim, colony, 0)
	_live(sim, colony, 60)
	return [sim, colony, uprising]


# Puts a fit frigate in orbit at a system, for good.
func _new_guard(sim: Simulation, star: int, captain := -1) -> Ship:
	var ship := Ship.new(sim.ships.size(), "Test %d" % sim.ships.size(), "frigate")
	ship.track.legs.assign([Leg.stay(star, 0.0, 0.0, Leg.FOREVER)])
	ship.captain = captain
	sim.ships.append(ship)
	return ship


func _test_uprising() -> void:
	# Turned down twice, a distant colony slows down and then rises.
	var pair := _loyal_colony(Economy.REACH + 1)
	var sim: Simulation = pair[0]
	var colony: Colony = pair[1]
	var refused := 0
	while sim.uprisings.list.is_empty() and sim.now < 4000.0:
		_live(sim, colony, 10)
		for petition in sim.separatism.waiting(sim):
			sim.separatism.reply(sim, petition, false)
			refused += 1
	_check(sim.uprisings.list.size() == 1 and refused == 2, "a second refusal brings an uprising (%d, Day %d)" % [refused, sim.now])
	var uprising: Uprisings.Uprising = sim.uprisings.list[0]
	_check(sim.uprisings.known(sim).is_empty() and sim.government.mandates.all(func(m: Mandate) -> bool:
		return m.kind != Mandate.Kind.UPRISING), "nobody at Sol knows yet")
	while sim.now < uprising.heard + Uprisings.BRIEF_DAYS + 1.0:
		_live(sim, colony, 10)
	_check(sim.uprisings.known(sim) == [uprising] and uprising.mandate != null and sim.government.mandates.has(uprising.mandate),
			"soon after the news comes a mandate")
	_check(ColonyCard.trouble(sim, colony).begins_with("In revolt"), "its card says so")
	# One uprising at a time.
	var other := Colony.new(sim.stars[1], colony.body, 0.0, 50.0, 0.0)
	other.slowdown = true
	other.turned_down = 3
	other.loyalty = 5.0
	other.unrest = 80.0
	sim.uprisings.consider(sim, other, roundi(sim.now))
	_check(sim.uprisings.list.size() == 1, "one uprising at a time")
	# Supplies go in and nothing comes out.
	var cargo_transport := Ship.new(sim.ships.size(), "Hauler", "cargo")
	cargo_transport.has_supplies = true
	colony.stock = 5.0
	colony.supplies = 0.0
	sim.freight.cargo_transport_arrived(sim, cargo_transport, colony.star.id, sim.now)
	_check(cargo_transport.cargo == 0.0 and colony.stock == 5.0 and colony.supplies > 0.0, "supplies go in and nothing comes out")

	# Each state words it its own way, and the Hawks press for it only where the council gives orders.
	var texts := ["You will pacify", "You are to restore order at", "End the uprising at", "Please settle the dispute at",
			"We ask that you carry an offer to"]
	for regime in 5:
		var parts := _revolt(Separatism.Demand.SAY, regime as Government.Regime)
		var mandate: Mandate = parts[2].mandate
		_check(CouncilVoice.ask(parts[0], mandate).begins_with(texts[regime]), CouncilVoice.ask(parts[0], mandate))
		_check(parts[0].government.refusals.can_refuse(parts[0], mandate), "any order about it can be refused")
		if regime == 0:
			parts[0].government.alignment = 80.0
			_check(mandate.describe(parts[0]).begins_with("Pacify"), "a mandate keeps its wording")
			parts[0].government.refusals.refuse(parts[0], mandate)
			_check(mandate.state == Mandate.State.FAILED and parts[2].is_active() and not parts[0].government.refusals.can_refuse(parts[0], mandate),
					"refused, the mandate fails and the uprising goes on")


func _judge(faction: Councillor.Faction) -> Councillor:
	var member := Councillor.new()
	member.faction = faction
	member.character = Councillor.Trait.IDEALIST
	return member


# Hawks like force, Doves like diplomacy, and the seats decide.
func _test_conduct() -> void:
	var hawk := _judge(Councillor.Faction.HAWKS)
	var dove := _judge(Councillor.Faction.DOVES)
	var trader := _judge(Councillor.Faction.INDUSTRIALISTS)
	var plain := hawk.score(Review.new(), 50.0)
	var conduct := Conduct.new()
	conduct.add(-4.0, 10.0, "retook a colony")
	conduct.add(2.0, 500.0, "held talks")
	var review := Review.new()
	review.conduct = conduct.take(365.0)
	_check(review.conduct.size() == 1 and conduct.acts.size() == 1, "news still on its way counts next year")
	_check_near(hawk.score(review, 50.0), plain + 6.0, "Hawks like force")
	_check_near(dove.score(review, 50.0), plain - 6.0, "Doves don't")
	_check_near(trader.score(review, 50.0), plain, "Industrialists don't mind")
	_check(Conduct.line(review.conduct[0]) == "Conduct: retook a colony (Hawks +6, Doves −6)", Conduct.line(review.conduct[0]))
	var lost := conduct.add(-6.0, 0.0, "fired first", false, true)
	_check(Conduct.points([lost] as Array[Conduct.Act], Councillor.Faction.HAWKS) == 0.0
			and Conduct.points([lost] as Array[Conduct.Act], Councillor.Faction.DOVES) == -9.0, "force that fails pleases nobody")
	var defied := conduct.add(-4.0, 0.0, "attacked", true)
	_check(defied.weight == -8.0 and defied.text.ends_with("when the council wanted talks"), "defying the council counts double")
	var much: Array[Conduct.Act] = [defied, defied]
	_check(Conduct.points(much, Councillor.Faction.HAWKS) == 15.0 and Conduct.points(much, Councillor.Faction.DOVES) == -15.0,
			"up to 15 points either way")


# Acts reach the review from where they happen.
func _test_conduct_recorded() -> void:
	for regime: Government.Regime in [Government.Regime.MARTIAL_HEGEMONY, Government.Regime.CONCORD]:
		var parts := _revolt(Separatism.Demand.SAY, regime)
		var sim: Simulation = parts[0]
		sim.government.conduct.acts.clear()
		sim.uprisings._heard_crushed(sim, parts[1])
		var acts := sim.government.conduct.acts
		_check(acts.size() == 1 and acts[0].weight == RegimeDrift.CRUSHED * (2.0 if regime == Government.Regime.CONCORD else 1.0),
				"crushing an uprising counts, double where the council wanted talks")
		sim.uprisings._heard_charter(sim, parts[2])
		_check(acts.size() == 2 and acts[1].weight == RegimeDrift.CHARTER * (1.0 if regime == Government.Regime.CONCORD else 2.0),
				"so does a charter, double where it wanted force")
	# A year reviewed: the acts are named, and a new Admiral starts clean.
	var sim := Simulation.new(42, "Middle")
	sim.government.conduct.add(-6.0, 100.0, "fired first")
	sim.advance(365.0, false)
	var review: Review = sim.government.reviews.back()
	_check(review.notes.has("Conduct: fired first (Hawks +9, Doves −9)") and sim.government.conduct.acts.is_empty(), "the review names them")
	sim.government.conduct.add(-6.0, 400.0, "fired first")
	sim.government.lose_confidence(sim, 200.0)
	_check(sim.government.conduct.acts.is_empty(), "a successor doesn't answer for them")
	# Failing a mandate no longer moves the state; only refusing does.
	var other := Simulation.new(42, "Middle")
	for mandate in other.government.mandates:
		mandate.state = Mandate.State.FAILED
	other.advance(365.0, false)
	_check(not other.government.drift.totals.keys().any(func(k: String) -> bool: return k.begins_with("refused a")), "failing isn't refusing")


func _test_refusals() -> void:
	for regime in 5:
		var sim := Simulation.new(42, "Middle", true, false, regime)
		var gov := sim.government
		var refusals := gov.refusals
		gov.confidence = 50.0
		for member in gov.councillors:
			member.relationship = 50.0
		var flag := Mandate.new(Mandate.Kind.SHOW_FLAG, 1, 30.0)
		var contact := Mandate.new(Mandate.Kind.CONTACT, 1)
		var patrol := Mandate.new(Mandate.Kind.GUARD, 1)
		for mandate: Mandate in [flag, contact, patrol]:
			mandate.rival_id = sim.rivals.list[0].id
			mandate.deadline_year = 2
			mandate.start(sim)
			gov.mandates.append(mandate)
		_check(not refusals.can_refuse(sim, patrol), "routine orders can't be refused")
		var backs_peace := Refusals.is_backed(refusals.votes(sim, flag))
		var backs_force := Refusals.is_backed(refusals.votes(sim, contact))
		_check(backs_peace == (gov.seats(Councillor.Faction.DOVES) * 2 > gov.councillors.size()), "a council of Doves backs refusing force: %d" % regime)
		_check(backs_force == (gov.seats(Councillor.Faction.HAWKS) * 2 > gov.councillors.size()), "a council of Hawks backs refusing talks: %d" % regime)
		var refused := flag if regime >= 2 else contact
		var backed := backs_peace if regime >= 2 else backs_force
		var side := -1.0 if refused == contact else 1.0
		var pending := gov.drift.pending()
		refusals.refuse(sim, refused)
		_check(gov.mandates.has(refused) != backed, "a refusal the council backs is withdrawn")
		_check(gov.confidence == (50.0 if backed else 46.0), "and one it doesn't costs Confidence")
		_check(gov.drift.pending() == pending + side * Refusals.DRIFT, "the state moves away from the order")
		for member in gov.councillors:
			var feels := 0.0
			if member.faction == refused.sponsor():
				feels = -4.0 if backed else -8.0
			elif member.faction != Councillor.Faction.INDUSTRIALISTS:
				feels = 2.0 if backed else 4.0
			_check(member.relationship == 50.0 + feels, "each side takes it its own way")
		_check(refusals.bar(sim, contact if refused == flag else flag) != "", "one a year")
		_check(refusals.rests(refused.kind, sim.now + 700.0) and not refusals.rests(refused.kind, sim.now + 731.0), "no such order for two years")
	# Industrialists decide in a Republic, if they like the Admiral and trust is high.
	var sim := Simulation.new(42, "Middle")
	var gov := sim.government
	gov.confidence = 90.0
	var flag := Mandate.new(Mandate.Kind.SHOW_FLAG, 1, 30.0)
	flag.rival_id = sim.rivals.list[0].id
	flag.start(sim)
	gov.mandates.append(flag)
	for member in gov.councillors:
		member.relationship = 50.0
	_check(not Refusals.is_backed(gov.refusals.votes(sim, flag)), "a Republic doesn't stand behind just anyone")
	for member in gov.councillors:
		member.relationship = 65.0
	_check(Refusals.is_backed(gov.refusals.votes(sim, flag)), "but it does behind an Admiral it likes")
	flag.issued = sim.now - 61.0
	_check(not Refusals.is_open_to(sim, flag), "only within 60 days")
	# Refused and kept, through a save.
	flag.issued = sim.now
	gov.refusals.refuse(sim, flag)
	gov.conduct.add(-6.0, 100.0, "fired first")
	var loaded := _check_saved(sim, "a refusal", 10)
	_check(loaded.government.refusals.list.size() == 1 and loaded.government.conduct.acts.size() == 1, "saves keep both")
	# An unbacked refusal isn't also punished as a failure at the review.
	var other := Simulation.new(42, "Middle")
	var order := Mandate.new(Mandate.Kind.SHOW_FLAG, 1, 30.0)
	order.deadline_year = 1
	order.rival_id = other.rivals.list[0].id
	order.start(other)
	other.government.mandates.assign([order])
	other.government.refusals.refuse(other, order)
	_check(order.refused and order.progress_text(other) == "Refused", "it says so")
	other.advance(365.0, false)
	_check(other.government.reviews[0].settled.has(order) and other.government.reviews[0].partial[order] == 0.0, "and earns nothing")
	_clear_saves()


func _test_refusal_button() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	var flag := Mandate.new(Mandate.Kind.SHOW_FLAG, 1, 30.0)
	flag.rival_id = sim.rivals.list[0].id
	flag.deadline_year = 2
	flag.start(sim)
	sim.government.mandates.append(flag)
	var panel: MandatesPanel = main._mandates
	panel.show_mandates(sim)
	var button: Button
	for card in panel._cards:
		if card.mandate == flag:
			button = card._refuse
		elif not card.mandate.kind in Refusals.KINDS:
			_check(not card._refuse.visible, "routine orders have no such button")
	_check(button.visible and button.text.begins_with("Refuse the order (not backed, "), "the vote is on the button: %s" % button.text)
	_check(button.tooltip_text.contains(sim.government.councillors[0].name), "and who votes how in the tooltip")
	button.pressed.emit()
	panel.show_mandates(sim)
	_check(not flag.refused and button.text.begins_with("Press again"), "one press asks")
	button.pressed.emit()
	_check(flag.refused, "the second refuses")
	panel.show_mandates(sim)
	_check(not button.visible, "and the button goes")
	main.queue_free()
	await process_frame


func _test_term() -> void:
	var sim := Simulation.new(11, "Middle", true, false, Government.Regime.REPUBLIC, 2)
	var gov := sim.government
	_check(sim.log_entries[-1].text.contains("Term: 2 years"), "the log says how long the term is")
	sim.advance(366.0, false)
	_check(not sim.is_over() and sim.epilogue() == null, "the first review doesn't end it")
	_check(gov.reviews[0].remark.contains("One year of the term is left"), "the review before the last says so")
	_check(gov.mandates.all(func(m: Mandate) -> bool: return m.deadline_year <= 2 or not gov.reviews[0].issued.has(m)),
			"no yearly mandate of the last year outlasts it")
	sim.advance(800.0, false)
	_check(sim.is_over() and sim.term_over and gov.ending == "" and gov.reviews.size() == 2, "the second does")
	_check(sim.now == 730.0 and gov.reviews[1].issued.is_empty(), "time stands still, and no mandates follow")
	var epilogue := sim.epilogue()
	gov.confidence = 0.0
	_check(sim.epilogue() == epilogue, "the epilogue is written once")
	gov.confidence = 50.0
	_check_saved(sim, "a term that is over", 20)
	_clear_saves()
	sim.play_on()
	_check(not sim.is_over() and sim.epilogue() == null and gov.mandates.size() >= 2, "playing on, the council gives orders again")
	sim.advance(400.0, false)
	_check(gov.reviews.size() == 3 and not sim.is_over(), "and there is no second end")
	var endless := Simulation.new(11, "Middle")
	endless.advance(366.0, false)
	_check(not endless.government.reviews[0].remark.contains("term"), "a game with no end never mentions a term")


func _ended_term() -> Simulation:
	var sim := Simulation.new(11, "Middle", true, false, Government.Regime.REPUBLIC, 1)
	sim.advance(366.0, false)
	# To be written again once a test has changed something.
	sim.chronicle.epilogue = null
	return sim


func _test_epilogue_headings() -> void:
	for case: Array in [[75.0, Epilogue.Heading.HONOR], [59.0, Epilogue.Heading.HANDS_OVER], [24.0, Epilogue.Heading.CLOUD]]:
		var sim := _ended_term()
		sim.economy.condition = Economy.Condition.STABLE
		sim.government.confidence = case[0]
		_check(sim.epilogue().heading == case[1], "Confidence %d: %s" % [case[0], Epilogue.HEADINGS[case[1]]])
	var hungry := _ended_term()
	hungry.government.confidence = 90.0
	hungry.economy.condition = Economy.Condition.CRISIS
	_check(hungry.epilogue().heading == Epilogue.Heading.CLOUD, "a Crisis at home spoils it")
	var fired := Simulation.new(11, "Middle", true, false, Government.Regime.REPUBLIC, 1)
	var name := fired.government.admiral
	fired.advance(364.0, false)
	fired.government.confidence = 0.0
	fired.government._grace = false
	for member in fired.government.councillors:
		member.relationship = 0.0
	for mandate in fired.government.mandates:
		mandate.state = Mandate.State.FAILED
	fired.advance(5.0, false)
	_check(fired.chronicle.admirals.size() == 1, "removed at the last review")
	if fired.chronicle.admirals.size() == 1:
		_check(fired.epilogue().heading == Epilogue.Heading.CLOUD and fired.epilogue().opening.contains(name),
				"the epilogue is about the one removed: " + fired.epilogue().opening)
		_check(fired.epilogue().part("The Admirals").lines.size() == 1, "and not about whoever took over that day")
	var gone := Simulation.new(11, "Middle")
	for i in Government.MAX_REMOVALS:
		gone.advance(100.0, false)
		gone.government.lose_confidence(gone, 200.0)
	_check(gone.is_over() and gone.epilogue().heading == Epilogue.Heading.ABOLISHED, "three removals")
	_check(gone.epilogue().part("The Admirals").lines.size() == 3, "all three are listed")
	gone.play_on()
	_check(gone.is_over(), "nobody plays on without an office")


func _test_epilogue_text() -> void:
	var sim := _ended_term()
	var gov := sim.government
	var rival := sim.rivals.list[0]
	gov.alignment = -45.0
	gov.drift.crossings = [[365, Government.Regime.REPUBLIC, Government.Regime.EXPANSIONIST_STATE]]
	gov.drift.totals = {"refused a Dove order": -9.0, "went to war": -10.0, "showed the flag": -2.0, "signed a treaty": 5.0}
	gov.drift.counts = {"refused a Dove order": 3, "went to war": 1, "showed the flag": 1, "signed a treaty": 1}
	rival.at_war = true
	var text := sim.epilogue().text()
	_check(text.contains("The council voted for a war. You refused three orders from the Doves."), "the two largest causes: " + text)
	_check(text.contains("Against that: you signed a treaty."), "and the largest the other way")
	_check(not text.contains("showed the flag"), "and no more")
	_check(text.contains("It became the Terran Directorate in Year 1."), "the state's path")
	_check(text.contains("At war with %s" % rival.name) and text.contains("The war with %s outlives" % rival.name), "the war, now and after")
	# Every cause the rules give has words for it.
	var shift := RegEx.create_from_string("(?s)(?:drift\\.shift|_act)\\(sim, RegimeDrift|drift\\.shift\\(")
	var causes := 0
	for file in DirAccess.get_files_at("res://sim"):
		if file.ends_with(".gd"):
			var code := FileAccess.get_file_as_string("res://sim/" + file)
			for found in shift.search_all(code):
				var call := code.substr(found.get_start(), 300).get_slice("\n\n", 0)
				var why := call.get_slice("\"", 1)
				if call.contains("\"") and not why.contains("%s order") and call.find("\"") < 200:
					var drift := RegimeDrift.new()
					drift.shift(1.0, 0.0, why)
					_check(Epilogue.CAUSES.has(drift.totals.keys()[0]), "words for “%s” (%s)" % [drift.totals.keys()[0], file])
					causes += 1
	_check(causes > 15, "found the causes: %d" % causes)
	for side: String in ["Hawk", "Dove"]:
		_check(Epilogue.CAUSES.has("refused a %s order" % side), "and for refusals")


func _test_chronicle() -> void:
	var sim := Simulation.new(11, "Middle")
	var record := sim.chronicle
	_check(record.admirals.is_empty() and record.alignments == [[0.0, 0.0]], "a new record")
	for i in 5:
		sim.now = 100.0 + i
		Chronicle.note(sim, Chronicle.Kind.SHIP, "ship %d" % i)
	sim.now = 200.0
	Chronicle.note(sim, Chronicle.Kind.REGIME, "the state changed")
	sim.now = 365.0
	Chronicle.note(sim, Chronicle.Kind.WAR, "a war")
	sim.now = 366.0
	Chronicle.note(sim, Chronicle.Kind.SHIP, "a late ship")
	var texts := record.chosen().map(func(e: Chronicle.Event) -> String: return e.text)
	_check(texts == ["The state changed", "A war", "A late ship"], "two a year, by weight, in order of date: %s" % str(texts))
	for i in 12:
		sim.now = 800.0 + i * 365.0
		Chronicle.note(sim, i % 9 as Chronicle.Kind, "event %d" % i)
	_check(record.chosen().size() == Chronicle.MOST_EVENTS, "at most eight")
	sim.now = 10.0
	var before := sim.economy.colonies.size()
	var played := Simulation.new(7, "Late")
	var bot := _bot()
	_bot_plays(bot, played, 1500, "dutiful")
	bot.free()
	_check(before == 0 and played.chronicle.has(Chronicle.Kind.FOUNDED), "the first colony is noted")
	_check(played.chronicle.alignments.size() == 5, "and where the state stood each year")


func _test_epilogue_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	_check(main.sim.term_years == 20, "a new game lasts twenty years unless told otherwise")
	main._title.term = 0
	main.new_sector()
	_check(main.sim.term_years == 0, "or has no end")
	main._show_sim(_ended_term())
	main.set_speed(7.0)
	_check(main.speed == 0.0, "the clock stays stopped")
	main.open_council()
	_check(main._council._close.text == "Read the epilogue" and main._council.find_child("Retire", true, false) == null, "the last review leads to the epilogue")
	main._council.close()
	await process_frame
	var screen: EpilogueScreen = main._epilogue
	_check(screen.visible and screen._play_on.visible and screen._line.is_visible_in_tree(), "which offers to play on and shows the state's path")
	_check(screen._line._get_tooltip(Vector2(9999.0, 10.0)).begins_with("After Year 1"), "with a tip for each year: " + screen._line._get_tooltip(Vector2(9999.0, 10.0)))
	_check(screen.get_combined_minimum_size().y <= 900.0, "it fits: %s" % screen.get_combined_minimum_size())
	screen.find_child("LastReview", true, false).pressed.emit()
	_check(main._council.visible and not screen.visible, "and leads back")
	main._council.close()
	screen._play_on.pressed.emit()
	_check(not main.sim.is_over() and main._council.visible and not screen.visible, "playing on opens the council with new mandates")
	main._council.close()
	_check(not screen.visible, "and no epilogue")
	main.set_speed(7.0)
	main.sim.readiness.draft()
	main.queue_free()
	await process_frame


func _test_uprising_endings() -> void:
	# A promise kept, and other colonies take note.
	var parts := _revolt(Separatism.Demand.PROTECTION)
	var sim: Simulation = parts[0]
	var colony: Colony = parts[1]
	var uprising: Uprisings.Uprising = parts[2]
	sim.uprisings.choose(sim, uprising, Uprisings.Choice.PROMISE)
	_live(sim, colony, 100)
	_check(uprising.is_active(), "a promise alone ends nothing")
	_new_guard(sim, colony.star.id)
	_live(sim, colony, 70)
	_check(uprising.outcome == Uprisings.Outcome.PROMISE and colony.unrest <= 40.0, "a frigate on guard does")
	_check(uprising.mandate.state == Mandate.State.OPEN, "the council hasn't heard yet")
	_live(sim, colony, 60)
	_check(uprising.mandate.state == Mandate.State.MET and sim.uprisings.known(sim).is_empty(), "then the mandate is met")

	# Left alone, it only grows more bitter, frigates or not.
	parts = _revolt(Separatism.Demand.SAY)
	_new_guard(parts[0], parts[1].star.id)
	var loyal_before: float = parts[1].loyalty
	_live(parts[0], parts[1], 360)
	_check(parts[2].is_active() and parts[1].loyalty < loyal_before - 8.0, "time favors the rebels")
	# A ship sent from Sol the moment a charter is offered carries it.
	parts[0].uprisings.choose(parts[0], parts[2], Uprisings.Choice.CHARTER)
	var sent := _ship_of(parts[0], "frigate")
	parts[0].order_ship(sent, parts[1].star.id)
	_live(parts[0], parts[1], 250)
	_check(parts[0].log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("%s has brought the offer" % sent.name)),
			"a ship that leaves at once carries the offer")

	# Asked for more than supplies or a guard, it wants to govern itself.
	parts = _revolt(Separatism.Demand.QUOTA)
	sim = parts[0]
	colony = parts[1]
	uprising = parts[2]
	sim.uprisings.choose(sim, uprising, Uprisings.Choice.PROMISE)
	_check(uprising.choice == Uprisings.Choice.NONE, "that can't be promised")
	sim.uprisings.choose(sim, uprising, Uprisings.Choice.CHARTER)
	var here := _new_guard(sim, colony.star.id)
	_live(sim, colony, 60)
	_check(uprising.talks_end == INF, "a ship already there carries no offer")
	uprising.aboard[here.id] = true
	_live(sim, colony, 10)
	_check(uprising.talks_end < INF, "one from Sol does")
	colony.loyalty = 100.0
	var tries := 0
	while uprising.is_active() and tries < 10:
		tries += 1
		_live(sim, colony, 40)
		if uprising.is_active():
			_check(uprising.choice == Uprisings.Choice.CHARTER, "the refusal isn't known before the courier comes")
			_live(sim, colony, 60)
			_check(uprising.choice == Uprisings.Choice.NONE, "then it can be offered again")
			sim.uprisings.choose(sim, uprising, Uprisings.Choice.CHARTER)
			uprising.aboard[here.id] = true
	_check(uprising.outcome == Uprisings.Outcome.CHARTER and colony.has_say and colony.quota == 0.5, "a charter ends it for good")
	var alignment_before := sim.government.drift.pending()
	_live(sim, colony, 60)
	_check(sim.government.drift.pending() > alignment_before, "and moves the state toward Diplomacy")
	_check(Uprisings.charter_chance(25.0, true) > Uprisings.charter_chance(25.0, false)
			and Uprisings.charter_chance(25.0, false) > Uprisings.charter_chance(0.0, false), "loyalty and an envoy ship help")

	# A closed port: a loyal colony gives in, a disloyal one hardens.
	for loyal: bool in [true, false]:
		parts = _revolt(Separatism.Demand.SAY)
		sim = parts[0]
		colony = parts[1]
		uprising = parts[2]
		for i in 3 if loyal else 1:
			_new_guard(sim, colony.star.id)
		sim.uprisings.choose(sim, uprising, Uprisings.Choice.PRESSURE)
		_live(sim, colony, 40)
		_check(uprising.days == 0, "the order takes time to arrive")
		var ended := false
		for i in 40:
			colony.loyalty = 100.0 if loyal else 0.0
			_live(sim, colony, 10)
			ended = not uprising.is_active()
			if ended or not loyal and i > 12:
				break
		_check(ended == loyal, "a closed port moves only a colony with some loyalty left")

	# Force: captains may refuse, and it is held against Sol everywhere.
	parts = _revolt(Separatism.Demand.SAY)
	sim = parts[0]
	colony = parts[1]
	uprising = parts[2]
	var second: StarSystem
	for star in sim.stars:
		if sim.hops[star.id] == 1 and star != colony.star and star.main_body and star.rival < 0:
			second = star
	var elsewhere := sim.economy.found_colony(sim, second, second.main_body, sim.now)
	sim.uprisings.choose(sim, uprising, Uprisings.Choice.FORCE)
	_live(sim, colony, 60)
	_check(uprising.is_active(), "force needs a frigate there")
	var people := colony.population
	while uprising.is_active() and sim.now < 1000.0:
		_new_guard(sim, colony.star.id)
		_live(sim, colony, 10)
	_check(uprising.outcome == Uprisings.Outcome.CRUSHED and colony.population < people * 0.95 and colony.loyalty <= 10.0, "then it is over at a price")
	var before := elsewhere.loyalty
	var doves := func() -> float: return sim.government.councillors.filter(
			func(c: Councillor) -> bool: return c.faction == Councillor.Faction.DOVES)[0].relationship
	var liked: float = doves.call()
	_live(sim, colony, 50)
	_check(doves.call() < liked, "the Doves turn on the Admiral when they hear")
	elsewhere.supplies = 100.0
	_live(sim, colony, 60)
	_check(elsewhere.loyalty < before - 8.0, "and other colonies when they do (%.0f, was %.0f)" % [elsewhere.loyalty, before])
	colony.slowdown = true
	colony.slowed = 0.0
	colony.turned_down = 2
	colony.unrest = 90.0
	sim.uprisings.consider(sim, colony, roundi(sim.now))
	_check(sim.uprisings.list.size() == 1, "crushed, it stays quiet for a year")

	# A captain who refused is not asked again, whatever the orders in between.
	parts = _revolt(Separatism.Demand.SAY)
	sim = parts[0]
	uprising = parts[2]
	var balker := _new_guard(sim, uprising.star)
	uprising.asked[-1 - balker.id] = true
	for choice in [Uprisings.Choice.FORCE, Uprisings.Choice.PRESSURE, Uprisings.Choice.FORCE]:
		sim.uprisings.choose(sim, uprising, choice)
	_live(sim, parts[1], 100)
	_check(uprising.is_active() and uprising.asked.size() == 1, "a refusal stands")

	var captain := Officer.new()
	var plain := Uprisings.refuse_chance(captain, colony)
	captain.traits.append(Officer.Trait.HUMANITARIAN)
	var humane := Uprisings.refuse_chance(captain, colony)
	colony.guards[captain] = 200
	_check(plain < humane and humane < Uprisings.refuse_chance(captain, colony), "a humanitarian who guarded them refuses most")
	# A colony lost to a rival takes its uprising with it.
	parts = _revolt(Separatism.Demand.SAY)
	parts[0].economy.cede_colony(parts[0], parts[1])
	parts[0].advance(1.0, false)
	_check(parts[2].outcome == Uprisings.Outcome.LOST and parts[0].uprisings.known(parts[0]).is_empty(), "a lost colony's uprising is over")


# The Chief of Staff's advice bends with the state, but its arguments don't.
func _test_chief_of_staff() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var star := _first_site(sim)
	var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
	colony.news_delay = 0.0
	sim.now = 100.0
	var ultimatum := Rivals.Ultimatum.new()
	ultimatum.rival = pair[1]
	ultimatum.demand = Rivals.Demand.HAND_OVER
	ultimatum.star = star.id
	var incident := Rivals.Incident.new()
	incident.rival = pair[1]
	var petition := Separatism.Petition.new()
	petition.colony = colony
	petition.star = star.id
	petition.demand = Separatism.Demand.QUOTA
	var motion := War.Motion.new()
	motion.rival = pair[1]
	var raid := Demands.Demand.new()
	raid.colony = colony
	raid.star = star.id
	raid.count = 2
	var uprising := Uprisings.Uprising.new()
	uprising.colony = colony
	uprising.star = star.id
	uprising.demand = Separatism.Demand.QUOTA
	var declaration := Independence.Declaration.new()
	declaration.state = pair[1]
	var statement := Opinion.Statement.new()
	var crisis := Reserve.Crisis.new()
	var crossing := Credibility.Crossing.new()
	crossing.rival = pair[1]
	var items: Array[Object] = [ultimatum, incident, petition, motion, raid, uprising, declaration, statement, crisis, crossing]
	var picks := {}
	for alignment: float in [-80.0, 0.0, 80.0]:
		sim.government.alignment = alignment
		for item in items:
			var all := ChiefOfStaff.arguments(sim, item)
			var open := []
			for argument in all:
				_check(argument.text.ends_with(".") and argument.weight > 0.0 and absf(argument.slant) <= 1.0, "a whole argument: %s" % argument.text)
				if argument.answer not in open:
					open.append(argument.answer)
			var advice := ChiefOfStaff.advise(sim, item, open)
			picks.get_or_add(item, []).append(advice.answer)
			var said := advice.reason
			for other: Array in advice.others:
				said += other[1]
			for argument in all:
				_check(argument.answer == advice.answer or said.contains(argument.text), "nothing that speaks for another answer is held back: %s" % argument.text)
			_check(all.any(func(a: ChiefOfStaff.Argument) -> bool: return a.text == advice.reason and a.answer == advice.answer), "the reason is one of them")
			_check((advice.tone in ChiefOfStaff.FIRM) == (alignment < 0.0 and advice.tone != "") and (alignment != 0.0 or advice.tone == ""), "the tone suits the state")
			_check(ChiefOfStaff.advise(sim, item, [open[0]]).answer == open[0], "only answers that are open are advised")
	_check(picks[ultimatum][0] == Rivals.Answer.REFUSE and picks[ultimatum][2] == Rivals.Answer.GIVE_IN, "a Hegemony's staff refuse where a Concord's give in: %s" % [picks[ultimatum]])
	_check(picks[incident] == [Rivals.Choice.STAND_BY, Rivals.Choice.REPRIMAND, Rivals.Choice.RELIEVE], "three states, three answers to an incident: %s" % [picks[incident]])
	_check(picks[petition] == [ChiefOfStaff.NO, ChiefOfStaff.YES, ChiefOfStaff.YES], "a Hegemony's staff turn colonies down: %s" % [picks[petition]])
	_check(picks[declaration] == [ChiefOfStaff.NO, ChiefOfStaff.YES, ChiefOfStaff.YES], "and don't recognize new states: %s" % [picks[declaration]])
	# Some facts outweigh any leaning.
	for alignment: float in [-100.0, 100.0]:
		sim.government.alignment = alignment
		ultimatum.threat = Rivals.Threat.BLUFF
		ultimatum.threat_known = true
		_check(ChiefOfStaff.advise(sim, ultimatum, [Rivals.Answer.GIVE_IN, Rivals.Answer.REFUSE]).answer == Rivals.Answer.REFUSE, "nobody gives in to a known bluff")
	# What only the rival knows stays out of it.
	ultimatum.threat_known = false
	var guess := ChiefOfStaff.arguments(sim, ultimatum).map(func(a: ChiefOfStaff.Argument) -> String: return a.text)
	ultimatum.threat = Rivals.Threat.MEANT
	_check(ChiefOfStaff.arguments(sim, ultimatum).map(func(a: ChiefOfStaff.Argument) -> String: return a.text) == guess, "the staff know no more than headquarters")
	_check(ChiefOfStaff.name_of(sim) == ChiefOfStaff.name_of(Simulation.new(42, "Middle")), "a game keeps its Chief of Staff")
	for first in ChiefOfStaff.FIRST_NAMES:
		_check(Portrait.SUITS.has(first), "%s has a face" % first)
	for last in ChiefOfStaff.LAST_NAMES:
		_check(last not in Government.LAST_NAMES, "%s is nobody else's name" % last)


func _test_chief_in_inbox() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var inbox := Inbox.new()
	root.add_child(inbox)
	var incident := Rivals.Incident.new()
	incident.rival = pair[1]
	incident.battle = Battle.new()
	incident.battle.star = sim.stars[1]
	incident.ship = sim.ships[0]
	incident.deadline = 60.0
	inbox.show_items(sim)
	_check(not inbox._chief.visible, "a folded inbox says nothing")
	sim.rivals.incidents.append(incident)
	inbox.show_items(sim)
	await process_frame
	var words := func() -> String: return inbox._chief._words.text
	var outlined := func() -> Array:
		return inbox.decisions.cards[0].find_children("*", "Button", true, false).filter(func(b: Button) -> bool:
			return b.theme_type_variation == &"Primary").map(func(b: Button) -> String: return b.text)
	_check(inbox._chief.is_visible_in_tree() and words.call().begins_with(Rivals.CHOICE_NAMES[Rivals.Choice.REPRIMAND] + "."), "the Chief of Staff speaks about the open decision: %s" % words.call())
	_check(outlined.call() == [Rivals.CHOICE_NAMES[Rivals.Choice.REPRIMAND]], "their answer is outlined, and no other")
	_check(inbox._chief._more.visible and not inbox._chief._others.visible, "the other side is a click away")
	inbox._chief._more.pressed.emit()
	_check(inbox._chief._others.visible and inbox._chief._others.text.count("\n") == 2, "and speaks for all three other answers")
	sim.government.alignment = -80.0
	inbox.show_items(sim)
	_check(outlined.call() == [Rivals.CHOICE_NAMES[Rivals.Choice.STAND_BY]] and inbox._chief._others.visible, "the advice follows the state, and the list stays open")
	inbox._pick(0)
	_check(words.call() == "The top one can't wait." and not inbox._chief._more.visible, "with nothing open they speak about the list")
	inbox.clear()
	_check(not inbox._chief.visible, "a new game starts afresh")
	inbox.queue_free()


# Every choice says what it costs and who minds, and the council then does as the card says.
func _test_decision_cards() -> void:
	var texts := func(from: Node, its_name: String) -> Array:
		return from.find_children(its_name, "", true, false)
	for demand: Rivals.Demand in [Rivals.Demand.PULL_BACK, Rivals.Demand.DISMANTLE, Rivals.Demand.HAND_OVER]:
		for given: Rivals.Answer in [Rivals.Answer.GIVE_IN, Rivals.Answer.REFUSE]:
			var pair := _lone_rival(Rival.Intention.HOSTILE)
			var sim: Simulation = pair[0]
			var star := _first_site(sim)
			var colony := sim.economy.found_colony(sim, star, star.main_body, 0.0)
			colony.news_delay = 0.0
			sim.economy.shipyards[star.id] = 0.0
			sim.now = 100.0
			var ultimatum := Rivals.Ultimatum.new()
			ultimatum.rival = pair[1]
			ultimatum.demand = demand
			ultimatum.star = star.id
			ultimatum.issued = 60.0
			ultimatum.heard = 90.0
			ultimatum.deadline = 150.0
			sim.rivals.ultimatums.append(ultimatum)
			var panel := DecisionCards.new()
			panel.show_decisions(sim)
			var card := panel.card_for(ultimatum)
			var due: Label = card.get_meta("due")
			_check((card.get_meta("age") as Label).text == "News from Day 60, 40 days old", "the card says how old the news is: %s" % (card.get_meta("age") as Label).text)
			_check(due.get_theme_color("font_color") == ConsoleTheme.INK, "a far deadline is plain")
			sim.now = 125.0
			panel.show_decisions(sim)
			_check(due.get_theme_color("font_color") == ConsoleTheme.STALE and (card.get_meta("age") as Label).text.contains("65 days"), "a near one stands out, and the news grows older")
			_check(texts.call(card, "Price").size() == 2, "both answers have a price")
			# One councillor of each faction, all of the same mind.
			var gov := sim.government
			for member in gov.councillors:
				member.relationship = 50.0
			var shown: Dictionary = Rivals.REFUSE_FEELINGS if given == Rivals.Answer.REFUSE else DecisionCards._give_in_feelings(sim, ultimatum)
			sim.rivals.answer(sim, ultimatum, given)
			for member in gov.councillors:
				_check(signf(member.relationship - 50.0) == signf(shown.get(member.faction, 0.0)), "%ss feel as the card says (demand %d, answer %d): %.1f" % [Councillor.FACTION_NAMES[member.faction], demand, given, member.relationship - 50.0])
			panel.free()
	# Without Doves on the council nobody is said to speak for them.
	var panel := DecisionCards.new()
	panel._seated.assign([Councillor.Faction.HAWKS])
	panel._add_card(null, "A", "", "", [["Go", "", func() -> void: pass, "A price.", {Councillor.Faction.HAWKS: -6.0, Councillor.Faction.DOVES: 3.0}]])
	var council: Array = texts.call(panel.cards[0], "Council")
	_check(council.size() == 1 and council[0].get_child_count() == 1 and council[0].get_child(0).text == "Hawks ▼▼", "only factions with a seat are named")
	panel.free()


func _test_uprising_card() -> void:
	var parts := _revolt(Separatism.Demand.SUPPLIES, Government.Regime.MARTIAL_HEGEMONY)
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.sim = parts[0]
	var panel: DecisionCards = main._inbox.decisions
	main._inbox.show_items(parts[0])
	_check(_icon_of(panel) == "Uprising", "an uprising has its own icon")
	var labels := func() -> Array:
		return panel.cards[0].find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text)
	_check(labels.call() == ["Promise it", "Offer a charter", "Close the port", "Use force", "Let it go"], "every choice is on the card: %s" % [labels.call()])
	_check(panel.cards[0].find_children("Price", "", true, false).size() == 5, "with its price")
	(panel.cards[0].find_children("*", "Button", true, false)[3] as Button).pressed.emit()
	main._inbox.show_items(parts[0])
	_check(parts[2].choice == Uprisings.Choice.FORCE and not labels.call().has("Use force"), "a choice is passed on, and leaves the card")
	main.queue_free()
	await process_frame


# A rival state next to a colony, with no ships of its own about.
func _suitor(sim: Simulation, colony: Colony, intention: Rival.Intention) -> Rival:
	for star in sim.stars:
		star.rival = -1
		star.rival_claim = -1
	var rival := Rival.new()
	rival.id = sim.rivals.list.size()
	rival.name = "the Vel Compact"
	rival.tag = "VEL"
	rival.values.assign([Rival.Value.SECURITY, Rival.Value.TRADITION])
	rival.intention = intention
	rival.home = Array(sim.lanes[colony.star.id]).filter(func(id: int) -> bool: return id != 0)[0]
	rival.systems.append(rival.home)
	sim.stars[rival.home].rival = rival.id
	rival.reach = sim.count_hops(rival.systems)
	rival.scout = sim.rivals._detachment(rival, Rival.Kind.SCOUT)
	rival.shadow = sim.rivals._detachment(rival, Rival.Kind.WARSHIPS)
	sim.rivals.list.append(rival)
	sim.credibility.meet(rival)
	return rival


func _until_it_leaves(sim: Simulation, colony: Colony, most := 2500.0) -> void:
	while sim.economy.colonies.has(colony) and sim.now < most:
		_live(sim, colony, 10)


func _test_independence() -> void:
	# Left alone, it warns Sol and then leaves, once Sol hears of it.
	var parts := _revolt(Separatism.Demand.SAY)
	var sim: Simulation = parts[0]
	var colony: Colony = parts[1]
	var uprising: Uprisings.Uprising = parts[2]
	for star in sim.stars:
		star.rival = -1
		star.rival_claim = -1
	sim.government.confidence = 80.0
	var second: StarSystem
	for star in sim.stars:
		if sim.hops[star.id] == 1 and star != colony.star and star.main_body:
			second = star
	var elsewhere := sim.economy.found_colony(sim, second, second.main_body, sim.now)
	elsewhere.loyalty = 30.0
	while uprising.declared == INF and sim.now < 2500.0:
		_live(sim, colony, 10)
	_check(uprising.warned < uprising.declared - Independence.NOTICE_DAYS + 1.0 and uprising.warning_heard, "it gives fair warning")
	_check(uprising.declared > 400.0 and uprising.declared < 1100.0, "it leaves in its second or third year (Day %d)" % uprising.declared)
	_check(sim.economy.colonies.has(colony) and sim.rivals.list.is_empty() and sim.uprisings.known(sim) == [uprising]
			and colony.star.outpost, "Sol goes on as before until it hears")
	var before := sim.government.confidence
	sim.uprisings.choose(sim, uprising, Uprisings.Choice.FORCE)
	_new_guard(sim, uprising.star)
	_until_it_leaves(sim, colony)
	_check(uprising.outcome == Uprisings.Outcome.INDEPENDENT and uprising.asked.is_empty(), "orders that come too late change nothing")
	_check(sim.rivals.list.size() == 1 and colony.star.rival == 0 and not colony.star.outpost, "then it is a state")
	_check(uprising.mandate.state == Mandate.State.FAILED and sim.uprisings.known(sim).is_empty(), "and the mandate has failed")
	_check(sim.government.confidence < before - 5.0, "the council thinks less of the Admiral")
	var state := sim.rivals.list[0]
	_check(state.tag.length() == 3 and state.name.contains(colony.name) and state.warships == 1
			and state.intention == Rival.Intention.DEFENSIVE and sim.rivals.by_id(state.id) == state, "small and wary: %s" % state.name)
	var declaration := sim.independence.open()[0]
	var trust := state.trust
	sim.independence.answer(sim, declaration, true, sim.now)
	_check(state.trust > trust and sim.independence.open().is_empty(), "recognized, it trusts more")
	sim.independence.answer(sim, declaration, false, sim.now)
	_check(declaration.recognized, "once only")
	var incursions := sim.rivals.incursions
	sim.advance(60.0, false)
	_check(sim.rivals.incursions == incursions, "a frigate there has time to leave")
	sim.advance(200.0, false)
	_check(sim.rivals.incursions > incursions, "but not forever")
	# It plays on as any state does, through assessments and years.
	for i in 15:
		sim.government.confidence = 80.0
		sim.advance(100.0, false)
	_check(sim.government.ending == "", "the Admiral is still in office")
	_check(sim.intel.dossier(state).rival == state and sim.intel.latest().estimate_for(state) != null, "intelligence keeps a file on it")
	_check(elsewhere.loyalty != 30.0, "the others heard")

	# A frigate in orbit holds it back.
	parts = _revolt(Separatism.Demand.SAY)
	_new_guard(parts[0], parts[1].star.id)
	_live(parts[0], parts[1], 1500)
	_check(parts[2].is_active() and parts[2].declared == INF and parts[1].loyalty == 0.0, "a frigate in orbit holds it back")

	# Left unanswered, a colony that was shelled turns hostile; one that wasn't stays wary.
	for forced: bool in [true, false]:
		parts = _revolt(Separatism.Demand.SAY)
		sim = parts[0]
		if forced:
			parts[1].crushed = 0.0
		_until_it_leaves(sim, parts[1])
		sim.advance(Independence.ANSWER_DAYS + 5.0, false)
		_check(sim.independence.declarations[0].answered and not sim.independence.declarations[0].recognized, "silence is a refusal")
		_check((sim.rivals.list[0].intention == Rival.Intention.HOSTILE) == forced, "how it was treated decides what it becomes")

	# Let go, it leaves at once and costs half as much.
	parts = _revolt(Separatism.Demand.SAY)
	sim = parts[0]
	sim.uprisings.choose(sim, parts[2], Uprisings.Choice.LET_GO)
	_until_it_leaves(sim, parts[1])
	_check(sim.now < 220.0 and sim.independence.declarations[0].recognized and sim.independence.open().is_empty(), "let go, it leaves in peace (Day %d)" % sim.now)
	# Lost to a rival before the news came, it can't leave as well.
	parts = _revolt(Separatism.Demand.SAY)
	sim = parts[0]
	sim.independence.declare(sim, parts[2], roundi(sim.now))
	sim.economy.cede_colony(sim, parts[1])
	sim.advance(200.0, false)
	_check(sim.rivals.list.is_empty() and sim.independence.declarations.is_empty(), "a colony lost first founds no state")
	# Tags on the map never clash.
	parts = _revolt(Separatism.Demand.SAY)
	var tags := {}
	for i in 12:
		tags[parts[0].rivals.found_state(parts[0], parts[1], parts[0].independence._rng, "the Free State").tag] = true
	_check(tags.size() == 12, "every state has its own tag: %s" % [tags.keys()])


func _test_courting() -> void:
	for intention: Rival.Intention in [Rival.Intention.OPPORTUNIST, Rival.Intention.DEFENSIVE]:
		var parts := _revolt(Separatism.Demand.SAY)
		var sim: Simulation = parts[0]
		var colony: Colony = parts[1]
		var rival := _suitor(sim, colony, intention)
		rival.values.assign([Rival.Value.SECURITY, Rival.Value.SECURITY])
		while sim.economy.colonies.has(colony) and sim.now < 2500.0:
			rival.intention = intention
			_live(sim, colony, 10)
			if sim.independence.courtship_of(colony) and sim.independence.courtship_of(colony).found > sim.now:
				_check(sim.independence.known_suitor(sim, colony) == null, "nobody knows until it is found out")
		if intention == Rival.Intention.OPPORTUNIST:
			_check(colony.star.rival == rival.id and sim.independence.joined == 1 and sim.rivals.list.size() == 1, "courted, it joins its suitor")
			_check(rival.systems.has(colony.star.id) and sim.independence.open().is_empty(), "with nothing to recognize")
		else:
			_check(sim.independence.courtships.is_empty() and sim.rivals.list.size() == 2, "a defensive rival courts nobody")
	# A frigate on guard drives the agents out.
	var parts := _revolt(Separatism.Demand.SAY)
	var sim: Simulation = parts[0]
	var rival := _suitor(sim, parts[1], Rival.Intention.OPPORTUNIST)
	var courtship := Independence.Courtship.new()
	courtship.rival = rival
	courtship.colony = parts[1]
	sim.independence.courtships.append(courtship)
	_new_guard(sim, parts[1].star.id)
	_live(sim, parts[1], 100)
	_check(courtship.ended, "a frigate drives its agents out")


func _test_declaration_card() -> void:
	var parts := _revolt(Separatism.Demand.SAY)
	var sim: Simulation = parts[0]
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.sim = sim
	_until_it_leaves(sim, parts[1])
	var panel: DecisionCards = main._inbox.decisions
	main._inbox.show_items(sim)
	var buttons := panel.cards[0].find_children("*", "Button", true, false)
	_check(buttons.map(func(b: Button) -> String: return b.text) == ["Recognize it", "Refuse"], "the card asks")
	(buttons[0] as Button).pressed.emit()
	_check(sim.independence.declarations[0].recognized and panel.cards.size() == 0 or sim.independence.open().is_empty(), "and passes on the answer")
	main.queue_free()
	await process_frame


func _test_play_down() -> void:
	# The Admiral hears first, and has a few days.
	for played: bool in [true, false]:
		for way: Uprisings.Choice in [Uprisings.Choice.PROMISE, Uprisings.Choice.FORCE, Uprisings.Choice.LET_GO]:
			var pair := _loyal_colony()
			var sim: Simulation = pair[0]
			var colony: Colony = pair[1]
			colony.last_demand = Separatism.Demand.PROTECTION
			colony.loyalty = 28.0
			colony.supplies = 100.0
			var uprising := sim.uprisings.rise(sim, colony, 0)
			while sim.uprisings.known(sim).is_empty():
				sim.advance(1.0, false)
			_check(uprising.mandate == null and Uprisings.can_play_down(uprising), "the council doesn't know yet")
			sim.uprisings._council_rng = SimRng.new(1)
			var points := sim.readiness.misreports(-1.0, INF)
			if played:
				sim.uprisings.play_down(sim, uprising)
			# Quarters pass only after it is settled.
			sim.advance(Uprisings.BRIEF_DAYS + 1.0, false)
			_check((uprising.mandate == null) == played and not Uprisings.can_play_down(uprising), "played down, there is no mandate")
			sim.uprisings.choose(sim, uprising, way)
			for i in 3 if way != Uprisings.Choice.LET_GO else 0:
				_new_guard(sim, uprising.star)
			while sim.now < 700.0 and sim.uprisings.known(sim).has(uprising):
				# Nobody talks, so only what the Admiral does gives it away.
				if played and not uprising.briefed and roundi(sim.now) % 5 == 0:
					sim.uprisings._council_rng = _quiet_rng()
				colony.supplies = 100.0
				sim.advance(1.0, false)
			_check(not uprising.is_active(), "it is settled")
			var found := sim.readiness.misreports(-1.0, INF) - points
			_check(found == int(played and way != Uprisings.Choice.PROMISE), "force or losing it gives the lie away (%s, %s, %d)" % [played, way, found])

	# Otherwise it comes out in time, and then the council gives its mandate.
	var pair := _loyal_colony()
	var sim: Simulation = pair[0]
	var colony: Colony = pair[1]
	colony.last_demand = Separatism.Demand.SAY
	colony.loyalty = 28.0
	var uprising := sim.uprisings.rise(sim, colony, 0)
	_new_guard(sim, uprising.star)
	_live(sim, colony, 50)
	sim.uprisings.play_down(sim, uprising)
	var support := sim.opinion.support
	while not uprising.briefed and sim.now < 9000.0:
		support = sim.opinion.support
		colony.supplies = 100.0
		sim.advance(1.0, false)
	_check(uprising.mandate != null and sim.readiness.misreports(-1.0, INF) == 1 and sim.opinion.support < support, "in the end it comes out")
	sim.uprisings.come_out(sim, uprising, "Again.")
	_check(sim.readiness.misreports(-1.0, INF) == 1, "only once")
	_check(Uprisings.COMES_OUT[0] < Uprisings.COMES_OUT[4], "a free press digs harder")


# While an uprising is played down, nothing from that colony makes the news.
func _test_kept_quiet() -> void:
	for played: bool in [true, false]:
		var pair := _loyal_colony()
		var sim: Simulation = pair[0]
		var colony: Colony = pair[1]
		colony.last_demand = Separatism.Demand.SAY
		var uprising := sim.uprisings.rise(sim, colony, 0)
		while sim.uprisings.known(sim).is_empty():
			sim.advance(1.0, false)
		if played:
			sim.uprisings.play_down(sim, uprising)
		sim.advance(Uprisings.BRIEF_DAYS + 1.0, false)
		var printed: Array[String] = []
		sim.uprisings._council_rng = _quiet_rng()
		sim.economy.tell(sim, colony, sim.now, "Unrest there.", "hos", "unrest")
		sim.economy.tell(sim, colony, sim.now, "It works slowly.", "hos", "slowdown")
		var support := sim.opinion.changes.size()
		sim.advance(sim.courier_delay(colony.star.id, 0.0) + 2.0, false)
		for change: Array in sim.opinion.changes.slice(support):
			printed.append(change[1])
		_check(printed.has("slowdown") != played, "played down, the news media report nothing (%s)" % played)


# People talk first, then the council finds out; or the Admiral owns up in time.
func _test_rumors() -> void:
	for owns_up: bool in [true, false]:
		var pair := _loyal_colony()
		var sim: Simulation = pair[0]
		var colony: Colony = pair[1]
		colony.last_demand = Separatism.Demand.SAY
		var uprising := sim.uprisings.rise(sim, colony, 0)
		while sim.uprisings.known(sim).is_empty():
			sim.advance(1.0, false)
		_check(not Uprisings.can_own_up(uprising), "nothing to own up to yet")
		sim.uprisings.play_down(sim, uprising)
		var calm := sim.uprisings.talk_chance(sim, uprising)
		_new_guard(sim, uprising.star)
		sim.ships[-1].ordered_star = uprising.star
		_check(is_equal_approx(sim.uprisings.talk_chance(sim, uprising), calm * Uprisings.FRIGATE_TALK), "a frigate draws questions")
		var sure := Uprisings.TALK_DAYS + 1
		while not uprising.rumored and sim.now < 5000.0:
			colony.supplies = 100.0
			sim.advance(1.0, false)
		_check(not uprising.briefed and uprising.mandate == null and sim.readiness.misreports(-1.0, INF) == 0, "rumors come first")
		if owns_up:
			var confidence := sim.government.confidence
			sim.uprisings.own_up(sim, uprising)
			sim.uprisings.own_up(sim, uprising)
			_check(uprising.briefed and uprising.mandate != null and sim.readiness.misreports(-1.0, INF) == 0
					and is_equal_approx(sim.government.confidence, confidence - Uprisings.LATE_CONFIDENCE), "owning up costs a little, once")
			sim.advance(sure, false)
			_check(sim.readiness.misreports(-1.0, INF) == 0, "and then nothing is left to find out")
		else:
			while not uprising.briefed and sim.now < 9000.0:
				colony.supplies = 100.0
				sim.advance(1.0, false)
			_check(sim.readiness.misreports(-1.0, INF) == 1 and uprising.mandate != null, "then the truth")


# Luck whose next number is high, so that nothing with a small chance happens.
func _quiet_rng() -> SimRng:
	for i in range(1, 500):
		if SimRng.new(i).next() > 0.9:
			return SimRng.new(i)
	return null


# A year of war with a rival, a day at a time, with nothing else going on.
func _tire_a_year(sim: Simulation, from: int) -> float:
	var before := sim.weariness.value
	for day in range(from + 1, from + 366):
		sim.weariness.run_day(sim, day)
	return sim.weariness.value - before


func _at_war(sim: Simulation, rival: Rival, day: float) -> void:
	rival.at_war = true
	rival.war_day = day
	rival.rules = Rival.Rules.ENGAGE


func _test_weariness() -> void:
	var sim := Simulation.new(42, "Middle")
	var tired := sim.weariness
	var rival := sim.rivals.list[0]
	var other := sim.rivals.list[1]
	sim.economy.upkeep = 0.0
	sim.economy.condition = Economy.Condition.STABLE
	_check(_tire_a_year(sim, 0) == 0.0, "nobody tires in peace")
	_at_war(sim, rival, 365.0)
	_check_near(_tire_a_year(sim, 365), 6.0, "a year of war")
	_at_war(sim, other, 730.0)
	_check_near(_tire_a_year(sim, 730), 9.0, "a second war adds half as much again")
	other.at_war = false
	rival.open_war = true
	rival.open_day = 1095.0
	_check_near(_tire_a_year(sim, 1095), 6.0, "open war doesn't count before Sol hears of it")
	rival.rules = Rival.Rules.WAR
	_check_near(_tire_a_year(sim, 1460), 12.0, "then it tires twice as fast")
	sim.economy.condition = Economy.Condition.CRISIS
	sim.economy.budget = 10.0
	sim.economy.upkeep = 8.0
	_check_near(_tire_a_year(sim, 1825), 24.0, "faster in a crisis and with a costly fleet")
	_check(tired.because().begins_with("open war"), "it knows what tired it most: %s" % tired.because())
	# Losses, as Sol hears of them, and once each.
	var before := tired.value
	sim.combat._lost_to.append([2191.0, rival.id])
	tired.run_day(sim, 2191)
	tired.run_day(sim, 2192)
	_check(tired.value - before > 2.0 and tired.value - before < 2.3, "a frigate lost counts once: %.2f" % (tired.value - before))
	before = tired.value
	var blockade := Blockades.Blockade.new()
	blockade.rival = rival
	blockade.outcome = Blockades.Outcome.SEIZED
	blockade.heard = 2100.0
	blockade.ended_heard = 2194.0
	sim.rivals.blockades.list.append(blockade)
	tired.run_day(sim, 2194)
	tired.run_day(sim, 2195)
	_check(tired.value - before > 8.0 and tired.value - before < 8.3, "so does a colony: %.2f" % (tired.value - before))
	# Peace brings relief at once, then slowly.
	before = tired.value
	tired.heard("armistice")
	_check_near(tired.value, before - 8.0, "an armistice is a relief")
	rival.at_war = false
	before = tired.value
	for day in range(2196, 2196 + 365):
		tired.run_day(sim, day)
	_check_near(tired.value, before - 15.0, "and a year of peace rests people")
	_check(tired.value > 0.0, "but a new war starts from what is left")
	tired.value = 3.0
	tired.world_taken()
	_check(tired.value == 0.0, "it never goes below nothing")
	# A rival that struck first.
	sim = Simulation.new(42, "Middle")
	sim.economy.upkeep = 0.0
	sim.economy.condition = Economy.Condition.STABLE
	rival = sim.rivals.list[0]
	rival.struck_heard = 300.0
	sim.weariness.run_day(sim, 365)
	_at_war(sim, rival, 365.0)
	_check_near(_tire_a_year(sim, 365), 3.0, "people bear the first year of a war the rival brought on")
	rival.struck_heard = 720.0
	_check_near(_tire_a_year(sim, 730), 6.0, "but not the second")
	# A save from before this was kept.
	sim.weariness = Weariness.new()
	sim.weariness.run_day(sim, 1500)
	_check(sim.weariness.value < 0.1, "an old save doesn't tire Sol for all the years before: %.2f" % sim.weariness.value)
	# The home of a rival, beaten once a war.
	sim.weariness.value = 50.0
	rival.open_day = 900.0
	sim.weariness.home_beaten(rival)
	sim.weariness.home_beaten(rival)
	_check(sim.weariness.value == 45.0, "beating its home counts once")


func _test_weariness_effects() -> void:
	for regime in 5:
		var sim := Simulation.new(42, "Middle", true, false, regime)
		var tired := sim.weariness
		var free := regime >= Government.Regime.REPUBLIC
		var name := Government.REGIME_NAMES[regime]
		var peace := Mandate.new(Mandate.Kind.CONTACT, 1)
		peace.peace = true
		var talks := Mandate.new(Mandate.Kind.CONTACT, 1)
		var member := sim.government.councillors[0]
		var lean := sim.government.refusals.lean(sim, peace, member)
		var colony := sim.economy.found_colony(sim, sim.stars[1], sim.stars[1].main_body, 0.0)
		var yard := sim.economy.build_days("cargo")
		var frigate := sim.economy.build_days("frigate")
		tired.value = 39.0
		tired._restage(sim, 10)
		_check(tired.stage == Weariness.Stage.RESTED, "39 is not tired yet")
		tired.value = 45.0
		tired._restage(sim, 11)
		_check(tired.stage == Weariness.Stage.TIRED and _reports_with(sim, "WAR-WEARINESS: Sol is tired") == 1, "45 is, and it is reported")
		_check_near(sim.government.refusals.lean(sim, peace, member) - lean, -0.3 if free else 0.0, "%s: refusing peace is harder" % name)
		_check_near(sim.government.refusals.lean(sim, talks, member), lean, "%s: other talks are not" % name)
		var settles: Array = sim.separatism._causes(sim, colony, false).filter(func(c: Array) -> bool: return c[0] == "tired of the war")
		_check(settles.is_empty() if free else settles[0][1] == -5.0, "%s: colonies turn only where nobody may complain" % name)
		_check(sim.economy.build_days("cargo") == yard and sim.roster.recruits(30) == 3, "%s: nothing slows yet" % name)
		tired.value = 90.0
		tired._restage(sim, 12)
		_check(tired.stage == Weariness.Stage.EXHAUSTED, "90 is exhausted")
		_check_near(tired.refusal_confidence(sim, peace), 8.0 if free else 4.0, "%s: what refusing peace costs" % name)
		_check_near(tired.refusal_confidence(sim, talks), 4.0, "%s: and refusing other orders" % name)
		_check(sim.economy.build_days("cargo") == (roundi(yard * 1.25) if free else yard), "%s: strikes" % name)
		_check(absi(sim.economy.build_days("frigate") - roundi(frigate * 1.25)) <= 1, "%s: a frigate takes longer either way" % name)
		_check((sim.economy.build_days("cargo", 5) == yard) and sim.roster.recruits(30) == (3 if free else 1), "%s: recruits" % name)
		_check(Epilogue.write(sim).text().contains("worn out by war"), "the epilogue says so")
		_check(tired.note(sim).contains("worn out") and tired.note(sim).contains("90") == (regime > 0), "%s: the war form warns" % name)
		tired.value = 66.0
		tired._restage(sim, 13)
		_check(tired.stage == Weariness.Stage.EXHAUSTED, "it doesn't flicker at the edge")
		tired.value = 10.0
		tired._restage(sim, 14)
		_check(tired.stage == Weariness.Stage.RESTED and sim.economy.build_days("cargo") == yard
				and sim.roster.recruits(30) == 3 and tired.note(sim) == "", "%s: and it all ends" % name)
	# Where the public settles.
	var sim := Simulation.new(42, "Middle")
	sim.economy.condition = Economy.Condition.STABLE
	sim.weariness.value = 100.0
	for i in 200:
		sim.opinion.run_day(sim, (i + 1) * 10 + 14600 * 10 + 5 - 5)
		sim.weariness.value = 100.0
	_check_near(sim.opinion.appetite, 20.0, "a worn-out public wants peace")
	_check_near(sim.opinion.support, 30.0, "and thinks less of the fleet")


func _test_weariness_shown() -> void:
	for regime in [0, 2]:
		var sim := Simulation.new(42, "Middle", true, false, regime)
		sim.weariness.value = 80.0
		sim.weariness.from = {"war": 50.0, "cut_off": 30.0}
		sim.weariness._restage(sim, 5)
		var screen := CouncilScreen.new()
		root.add_child(screen)
		screen.show_council(sim)
		_check((screen.find_child("Weariness", true, false) != null) == (regime == 2), "a Hegemony publishes no figure")
		var notes := screen.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text.contains(
				"years of war and colonies cut off" if regime == 2 else "Your staff say people are worn out"))
		_check(notes.size() == 1, "the screen says what tired Sol, or what the staff think")
		screen.queue_free()
	await process_frame


func _test_opinion() -> void:
	var sim := Simulation.new(1977, "Middle")
	var opinion := sim.opinion
	opinion.heard(sim, "attack")
	_check(opinion.support < 50.0 and opinion.appetite > 50.0, "an attack angers the public")
	var first := opinion.appetite - 50.0
	opinion.heard(sim, "attack")
	_check(opinion.appetite - 50.0 - first < first / 2.0, "the same news again counts for less")
	for kind: String in Opinion.NEWS:
		_check(News.HEADLINES.has(kind), "%s is news" % kind)
	# It never sticks at either end.
	for i in 10:
		opinion.move(sim, -5.0, 5.0, "test")
	_check(opinion.support > 10.0 and opinion.appetite < 90.0, "the ends are hard to reach (%.0f, %.0f)" % [opinion.support, opinion.appetite])
	# The state hides bad news from the public, not good.
	var drops: Array[float] = []
	for alignment: float in [-100.0, 0.0]:
		sim.government.alignment = alignment
		opinion.support = 50.0
		opinion.move(sim, -10.0, 0.0, "test")
		drops.append(50.0 - opinion.support)
	_check(drops[0] == 5.0 and drops[1] == 10.0, "under a Hegemony half of it gets through")
	# Votes on war and peace.
	sim = Simulation.new(1977, "Middle")
	opinion = sim.opinion
	var rival := sim.rivals.list[0]
	var member := sim.government.councillors[0]
	opinion.appetite = 50.0
	_check(opinion.war_lean(sim) == 0.0, "in the middle the public says nothing")
	var peace := sim.war.peace_lean(sim, rival, member, 0.0)
	opinion.appetite = 80.0
	_check(sim.war.peace_lean(sim, rival, member, 0.0) < peace, "an angry public is against peace")
	var nudges: Array[float] = []
	for regime in 5:
		sim.government.alignment = Government.REGIME_ALIGNMENTS[regime]
		nudges.append(opinion.war_lean(sim))
	_check(nudges[0] < nudges[2] and nudges[2] < nudges[4], "the public counts for most in a Concord")
	# It drifts back, lower when home is badly off, and long wars tire it.
	sim = Simulation.new(1977, "Middle")
	opinion = sim.opinion
	sim.rivals.list.clear()
	for start: float in [0.0, 100.0]:
		opinion.support = start
		opinion.appetite = start
		for i in 80:
			opinion.run_day(sim, (i + 1) * 10 + 1460 * 10 + 5 - 5)
		_check(absf(opinion.appetite - 50.0) < absf(start - 50.0) - 10.0, "it drifts back from %d" % start)
	sim.economy.condition = Economy.Condition.CRISIS
	opinion.support = 35.0
	opinion.run_day(sim, 10)
	_check(opinion.support == 35.0, "in a crisis support settles low")
	# Polls are near the truth, except the state's own.
	opinion.support = 20.0
	opinion._take_poll()
	_check(absf(opinion.poll[0] - 20.0) <= Opinion.POLL_ERROR and opinion.published(sim) == opinion.poll[0], "a poll is about right")
	sim.government.alignment = -80.0
	_check(opinion.published(sim) >= 80.0, "the state's figure flatters")


func _test_statements() -> void:
	var sim := Simulation.new(1977, "Middle")
	var opinion := sim.opinion
	for kind: String in Opinion.STATEMENTS:
		_check(News.HEADLINES.has(kind) and Opinion.NEWS[kind][0] < 0.0, "%s is bad news" % kind)
	sim.news.post(sim, "outpost", null, 3)
	_check(opinion.statements.is_empty(), "good news needs no statement")
	sim.news.post(sim, "ship_lost", null, 3, {"ship": "Wren"})
	sim.news.post(sim, "raid", null, 3)
	_check(opinion.open_statements().size() == 1 and opinion.statements[0].what == "Wren was lost with its crew", "one at a time")
	# What each answer does.
	var hawk: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.HAWKS)[0]
	var dove: Councillor = sim.government.councillors.filter(func(c: Councillor) -> bool: return c.faction == Councillor.Faction.DOVES)[0]
	for case: Array in [[Opinion.Answer.BLAME, 40.0, 5.0, -4.0, 0, 1], [Opinion.Answer.DEFEND, 40.0, -1.6, 0.0, 1, -1],
			[Opinion.Answer.DEFEND, 60.0, 1.6, 0.0, 1, -1], [Opinion.Answer.SILENCE, 40.0, 0.0, 0.0, 0, 0]]:
		opinion.statements.clear()
		opinion.expect_statement(sim, "ship_lost", {"ship": "Wren"})
		opinion.support = case[1]
		sim.government.confidence = 50.0
		sim.government.alignment = 0.0
		hawk.relationship = 50.0
		dove.relationship = 50.0
		var statement := opinion.statements[0]
		opinion.make_statement(sim, statement, case[0])
		opinion.make_statement(sim, statement, Opinion.Answer.BLAME)
		_check(is_equal_approx(opinion.support, case[1] + case[2]) and is_equal_approx(sim.government.confidence, 50.0 + case[3]),
				"answer %d: support %.1f, confidence %.1f" % [case[0], opinion.support, sim.government.confidence])
		_check(signf(hawk.relationship - 50.0) == case[4] and signf(dove.relationship - 50.0) == case[5], "and what the factions think")
		_check(opinion.open_statements().is_empty(), "it is answered once")
	# An admission costs most under force, and never ends a command.
	var costs: Array[float] = []
	for regime in 5:
		sim.government.alignment = Government.REGIME_ALIGNMENTS[regime]
		costs.append(opinion.blame_cost(sim))
	_check(costs[0] > costs[2] and costs[2] > costs[4], "a Hegemony takes it for weakness")
	sim.government.confidence = 2.0
	opinion.statements.clear()
	opinion.expect_statement(sim, "ship_lost", {"ship": "Wren"})
	opinion.make_statement(sim, opinion.statements[0], Opinion.Answer.BLAME)
	_check(sim.government.confidence == 1.0 and sim.government.ending == "", "it never ends a command")

	# Raids come up once a year, other things sooner; silence lapses; a new Admiral owes nothing.
	sim = Simulation.new(1977, "Middle")
	opinion = sim.opinion
	opinion.expect_statement(sim, "raid", {"place": "Cairn"})
	var support := opinion.support
	opinion.run_day(sim, 29)
	_check(opinion.open_statements().size() == 1, "it waits 30 days")
	opinion.run_day(sim, 31)
	_check(opinion.open_statements().is_empty() and opinion.support == support, "and then lapses, at no cost")
	opinion.statements[0].day = -100.0
	opinion.expect_statement(sim, "raid", {"place": "Cairn"})
	_check(opinion.statements.size() == 1, "raids are common")
	opinion.expect_statement(sim, "independence", {"place": "Cairn"})
	_check(opinion.open_statements().size() == 1, "a colony leaving isn't")
	opinion.heard(sim, "removed")
	_check(opinion.open_statements().is_empty(), "a new Admiral has nothing to answer for")
	# A battle's result isn't given away.
	opinion.statements.clear()
	var battle := Battle.new()
	battle.seen = false
	opinion.expect_statement(sim, "battle_loss", {"ship": "Wren", "place": "Cairn"}, battle)
	_check(opinion.open_statements().is_empty(), "nothing before the battle is watched")
	battle.seen = true
	_check(opinion.open_statements().size() == 1, "then journalists ask")
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "statement"), "it is on the list of what needs you")

	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.sim = sim
	var panel: DecisionCards = main._inbox.decisions
	main._inbox.show_items(sim)
	var buttons := panel.cards[0].find_children("*", "Button", true, false)
	_check(buttons.map(func(b: Button) -> String: return b.text) == ["Take responsibility", "Defend the fleet", "Say nothing"], "the card asks")
	_check(_icon_of(panel) == "Statement", "with its own icon")
	(buttons[0] as Button).pressed.emit()
	_check(opinion.statements[0].answer == Opinion.Answer.BLAME and panel.cards.size() == 0, "and passes on the answer")
	main.queue_free()
	await process_frame


func _test_public_budget() -> void:
	var sim := Simulation.new(1977, "Middle")
	var opinion := sim.opinion
	for case: Array in [[50.0, 0.0], [65.0, 0.03], [80.0, 0.06], [100.0, 0.06], [35.0, -0.03], [0.0, -0.06]]:
		opinion.poll[0] = case[0]
		_check(is_equal_approx(opinion.budget_share(sim), case[1]), "a poll of %d moves the budget by %.2f" % case)
	for regime in 5:
		sim.government.alignment = Government.REGIME_ALIGNMENTS[regime]
		_check((opinion.budget_share(sim) != 0.0) == (regime >= Government.Regime.REPUBLIC), "only where there are elections")
	# The new year's budget, its forecast and its report agree.
	var budgets: Array[float] = []
	for poll: float in [20.0, 50.0, 80.0]:
		sim = Simulation.new(1977, "Middle")
		while sim.now < 364.0:
			sim.advance(1.0, false)
		sim.opinion.poll[0] = poll
		var forecast := sim.economy.projection(sim, 2)
		sim.economy._start_year(sim, 365)
		budgets.append(sim.economy.budget)
		_check(is_equal_approx(forecast[0].budget, sim.economy.budget), "the forecast is right (%.2f, %.2f)" % [forecast[0].budget, sim.economy.budget])
		_check(is_equal_approx(forecast[1].budget, forecast[0].budget) == (poll == 50.0), "and looks one year ahead")
		sim.advance(1.0, false)
		_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("Public ")) == (poll != 50.0), "the report says so")
	_check(is_equal_approx(budgets[2] / budgets[1], 1.06) and is_equal_approx(budgets[0] / budgets[1], 0.94), "by 6% at most")


# The buttons of the annual request, in a year when upkeep needs more than last year's share.
func _test_request_buttons() -> void:
	var sim := Simulation.new(1977, "Middle")
	while not (sim.readiness.draft() and sim.now >= Economy.YEAR):
		sim.advance(1.0, false)
		if sim.readiness.draft() and sim.now < Economy.YEAR:
			sim.readiness.approve(sim)
	sim.economy.upkeep = sim.economy.budget * 0.54
	sim.economy.request = [40, 25, 35]
	var screen := ReadinessScreen.new()
	root.add_child(screen)
	screen.open(sim, sim.readiness.draft())
	var press := func(which: int) -> void:
		var buttons := screen._request.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text in ["+", "−"])
		_check(not buttons[which].disabled, "button %d can be pressed" % which)
		buttons[which].pressed.emit()
	_check(sim.economy.request == [60, 25, 15], "the request starts at what upkeep needs: %s" % [sim.economy.request])
	press.call(2)
	_check(sim.economy.request == [60, 20, 20], "less for Personnel is more for Procurement: %s" % [sim.economy.request])
	press.call(5)
	_check(sim.economy.request == [60, 15, 25], "and the other way about: %s" % [sim.economy.request])
	press.call(1)
	_check(sim.economy.request == [65, 15, 20], "O&M can go up: %s" % [sim.economy.request])
	screen.queue_free()
	await process_frame


func _test_campaign() -> void:
	var sim := Simulation.new(1977, "Middle")
	var opinion := sim.opinion
	_check(opinion.forecast(sim).contains("no faction"), "at first nobody stands out")
	opinion.heard(sim, "attack")
	opinion.move(sim, 0.0, 1.0, "claim")
	opinion.move(sim, 0.0, 2.0, "defended the fleet")
	opinion.move(sim, 0.0, -9.0, "peace")
	opinion.poll[1] = 80.0
	_check(opinion.forecast(sim).ends_with("the Hawks, moved by attacks by a rival and your defense of the fleet."), opinion.forecast(sim))
	opinion.poll[1] = 20.0
	_check(opinion.forecast(sim).ends_with("the Doves, moved by peace."), opinion.forecast(sim))
	for kind: String in Opinion.NEWS:
		_check(Opinion.NEWS[kind][1] == 0.0 or Opinion.REASONS.has(kind), "voters can say %s moved them" % kind)
	# The election says the same.
	opinion.appetite = 90.0
	opinion._elect(sim, 1)
	sim.advance(1.0, false)
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool:
		return e.text.begins_with("ELECTION") and e.text.contains("moved by attacks by a rival")), "the result gives the reasons")
	sim = Simulation.new(1977, "Middle")
	sim.opinion.run_day(sim, 1460 - Opinion.CAMPAIGN_DAYS)
	sim.advance(1400.0, false)
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("CAMPAIGN")), "a campaign comes first")


# What the player sees of an uprising kept quiet, a campaign and its result.
func _test_election_shown() -> void:
	var texts := func(from: Node) -> String:
		return "\n".join(from.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
	var pair := _loyal_colony()
	var sim: Simulation = pair[0]
	var colony: Colony = pair[1]
	colony.last_demand = Separatism.Demand.SAY
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.sim = sim
	var panel: DecisionCards = main._inbox.decisions
	var uprising := sim.uprisings.rise(sim, colony, 0)
	while sim.uprisings.known(sim).is_empty():
		sim.advance(1.0, false)
	main._inbox.show_items(sim)
	_check(not texts.call(main._inbox).contains("CHANCE") and not texts.call(main._inbox).contains("% chance"), "no odds before it is played down")
	sim.uprisings.play_down(sim, uprising)
	main._inbox.show_items(sim)
	_check(texts.call(main._inbox).contains("KEPT FROM THE COUNCIL: 15% chance each month"), "then the odds stand out")
	var odds := main._inbox.find_child("Odds", true, false) as Gauge
	_check(odds and is_equal_approx(odds.value, sim.uprisings.talk_chance(sim, uprising)), "and as a bar")
	_check(texts.call(main._inbox).contains("people may talk in %d d" % Uprisings.next_talk(uprising, sim.now)), "with the days left")
	for day in 70:
		var next := Uprisings.next_talk(uprising, uprising.heard + day)
		_check(next >= 1 and next <= Uprisings.TALK_DAYS, "within a month")
	main.queue_free()
	await process_frame

	sim = Simulation.new(1977, "Middle")
	var screen := CouncilScreen.new()
	root.add_child(screen)
	screen.show_council(sim)
	_check(texts.call(screen).contains("NEXT ELECTION: 1460 DAYS, AT THE END OF YEAR 4"), "the countdown is on the council screen")
	var gauge := func(its_name: String) -> Gauge: return screen._members.find_children(its_name, "Control", true, false).back()
	_check(gauge.call("Election").filled() == Vector2.ZERO and gauge.call("Election").parts == 4, "with a bar of four years, empty at first")
	sim.now = 730.0
	sim.opinion.poll.assign([30.0, 20.0])
	sim.opinion.last_poll.assign([45.0, 60.0])
	screen.show_council(sim)
	_check(is_equal_approx(gauge.call("Election").value, 0.5), "half full halfway")
	_check(is_equal_approx(gauge.call("Support").filled().y, 0.3) and is_equal_approx(gauge.call("Support").before, 0.45), "support fills to the poll and marks the last one")
	_check(gauge.call("Appetite").filled().is_equal_approx(Vector2(0.2, 0.5)) and gauge.call("Appetite").fill == CouncilScreen.FACTION_COLORS[Councillor.Faction.DOVES],
			"a wish for peace fills left of the middle in the Doves' color")
	sim.opinion.poll[1] = 80.0
	screen.show_council(sim)
	_check(gauge.call("Appetite").filled().is_equal_approx(Vector2(0.5, 0.8)) and gauge.call("Appetite").fill == CouncilScreen.FACTION_COLORS[Councillor.Faction.HAWKS],
			"a wish for a fight fills right of it in the Hawks'")
	var campaign := Opinion.Campaign.new()
	campaign.deadline = 1460.0
	sim.now = 1370.0
	_check(is_zero_approx(DecisionCards._gone(sim, campaign)), "a campaign's bar starts empty")
	sim.now = 1460.0
	_check(is_equal_approx(DecisionCards._gone(sim, campaign), 1.0), "and is full on election day")
	sim.now = 0.0
	sim.opinion.appetite = 90.0
	sim.opinion.run_day(sim, 1460 - Opinion.CAMPAIGN_DAYS)
	_check(sim.opinion.campaign != null and sim.opinion.campaign.deadline == 1460.0, "the campaign has its card")
	sim.opinion.appetite = 90.0
	sim.opinion.run_day(sim, 1460)
	_check(sim.opinion.campaign == null and sim.opinion.elections[-1].member != null, "until the election")
	var review := Review.new()
	review.year = 4
	for member in sim.government.councillors:
		review.votes.append(Review.PASSING)
	sim.government.reviews.append(review)
	screen.show_council(sim)
	var shown: String = texts.call(screen)
	_check(shown.contains("ELECTION RESULT") and shown.contains("The voters turn to the Hawks") and shown.count("Newly elected") == 1,
			"the review shows the result and who is new")
	review.year = 5
	screen.show_council(sim)
	_check(not texts.call(screen).contains("ELECTION RESULT"), "for that year only")
	screen.queue_free()
	await process_frame


# Bars on the colony panel, the budget and the mandates.
func _test_bars() -> void:
	var pair := _loyal_colony()
	var sim: Simulation = pair[0]
	var colony: Colony = pair[1]
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.sim = sim
	colony.supplies = sim.economy.full_supplies() * 0.5
	colony.unrest = 30.0
	colony.loyalty = 30.0
	colony._history.clear()
	colony.record(sim.now)
	main.select_star(colony.star.id)
	main.refresh()
	var grid: GridContainer = main.get_node("%ColonyFacts")
	var row := func(title: String) -> Control:
		for i in range(0, grid.get_child_count(), 2):
			if grid.get_child(i).visible and grid.get_child(i).text == title:
				return grid.get_child(i + 1)
		return null
	_check(is_equal_approx(row.call("Supplies").get_child(1).value, 0.5), "supplies show as part of a full store")
	_check(is_equal_approx(row.call("Mood").get_child(1).value, 0.7) and row.call("Mood").get_child(1).fill == ConsoleTheme.HOSTILE, "an angry colony's bar is red")
	_check(is_equal_approx(row.call("Loyalty").get_child(1).value, 0.3) and row.call("Loyalty").get_child(1).fill == ConsoleTheme.STALE, "a wavering one's is amber")
	_check(row.call("Freight").get_child(0).state == StatusMark.State.MISSING and row.call("Guard").get_child(0).state == StatusMark.State.WANTED,
			"rings show a missing cargo transport and guard")
	_check(not row.call("Stage").get_child(1).visible and row.call("Stage").get_child(0).state == StatusMark.State.NONE, "plain facts have neither")
	var home: HomePanel = main._home
	home._show_shares(0.8, 1.6)
	_check(home._now.fill == ConsoleTheme.CHROME and home._next.fill == ConsoleTheme.HOSTILE and home._next_share.text == "160%", "upkeep beyond the money is red")
	_check(home._now.limits == home._next.limits and home._next.value > home._next.limits[0] and home._now.value < home._now.limits[0],
			"and runs past the line")
	main.queue_free()
	# A sector with rivals, for the mandates about them and the threat assessment.
	sim = Simulation.new(1977, "Middle")
	var a_rival: Rival = sim.rivals.list[0]
	_check(ThreatScreen._sureness("Wary · low confidence") == ["Wary", 0] and ThreatScreen._sureness("Unknown") == ["Unknown", -1],
			"the staff's confidence is read off an estimate")
	var estimate := Intel.Estimate.new()
	estimate.rival = a_rival
	estimate.fleet_low = 2
	estimate.fleet_high = 5
	var threats := ThreatScreen.new()
	root.add_child(threats)
	threats._sim = sim
	var rival_card := threats._rival_card(estimate, false)
	threats.add_child(rival_card)
	var fleet: Pips = rival_card.find_child("Fleet", true, false)
	var ours: Pips = rival_card.find_child("Ours", true, false)
	_check(fleet.count == 5 and fleet.lit == 2 and fleet.maybe == 5 and fleet.cell == ours.cell and ours.lit == Mandate.frigates(sim),
			"its fleet and ours are drawn to one scale")
	threats.queue_free()
	var officer: Officer = sim.roster.serving()[0]
	var person := OfficerCard.new()
	root.add_child(person)
	person.show_officer(sim, officer)
	_check(person._strip.visible and person._strip._skills == officer.skills and not person._strip.full, "a compact officer card shows every skill")
	person.selected = true
	person.show_officer(sim, officer)
	_check(person._strip.visible and person._strip.full and not person._status.visible, "and spells them out when selected")
	_check(range(1, 6).map(SkillStrip.color_of) == [ConsoleTheme.HOSTILE, ConsoleTheme.CHROME, ConsoleTheme.CHROME,
			ConsoleTheme.CHROME, ConsoleTheme.SURVEYED], "red for the weakest, green for the best, plain between")
	person.queue_free()
	var chips := AreaChips.new()
	var its_rating := Readiness.Rating.new()
	its_rating.areas = PackedInt32Array([1, 0, 3, 4])
	chips.show_rating(its_rating)
	_check(chips.tooltip_text.count("\n") == 2 and chips.tooltip_text.contains("Equipment: 3, partly ready"), "areas that don't apply are left out")
	chips.free()
	var card := MandateCard.new()
	root.add_child(card)
	for kind: Mandate.Kind in Mandate.Kind.values():
		var mandate := Mandate.new(kind)
		mandate.kind = kind
		mandate.goal = 3.0
		if not mandate.is_counted():
			continue
		mandate.star = colony.star.id
		if kind in [Mandate.Kind.WATCH, Mandate.Kind.SHOW_FLAG]:
			mandate.rival_id = a_rival.id
		if kind == Mandate.Kind.GROW:
			mandate.goal = Colony.Stage.COLONY
		card.show_mandate(sim, mandate)
		_check(card._gauge.visible and card._gauge.parts >= 1 and mandate.progress(sim) >= 0.0, "a counted mandate has a bar")
		mandate.state = Mandate.State.MET
		card.show_mandate(sim, mandate)
		_check(not card._gauge.visible, "until it is settled")
	card.queue_free()
	await process_frame


func _test_elections() -> void:
	for regime in 5:
		var sim := Simulation.new(1977, "Middle", true, false, regime)
		_check(Opinion.holds_elections(sim) == (regime >= Government.Regime.REPUBLIC), "who holds elections")
	for case: Array in [[80.0, Economy.Condition.STABLE, 0], [20.0, Economy.Condition.STABLE, 1], [50.0, Economy.Condition.CRISIS, 2],
			[52.0, Economy.Condition.STABLE, -1]]:
		var sim := Simulation.new(1977, "Middle")
		sim.opinion.appetite = case[0]
		sim.opinion.support = 90.0
		sim.economy.condition = case[1]
		var before := [0, 1, 2].map(func(f: int) -> int: return sim.government.seats(f as Councillor.Faction))
		sim.opinion._elect(sim, 1460)
		var after := [0, 1, 2].map(func(f: int) -> int: return sim.government.seats(f as Councillor.Faction))
		_check(sim.opinion.elections[0].winner == case[2], "the voters choose %d" % case[2])
		for f in 3:
			_check(after[f] >= 1, "every faction keeps a seat")
		if case[2] >= 0:
			_check(after[case[2]] == before[case[2]] + 1 and sim.government.councillors.size() == 7, "one seat moves")
			_check(sim.government.councillors.any(func(c: Councillor) -> bool: return c.relationship == 66.0), "a popular Admiral has a friend in it")
		else:
			_check(after == before, "or none")
	# Four years on, by themselves, and a council can't be emptied of a faction.
	var sim := Simulation.new(1977, "Middle")
	_check(Opinion.next_election(sim) == 4, "the first is at the end of Year 4")
	for i in 6:
		sim.opinion.appetite = 100.0
		sim.opinion._elect(sim, 1460)
	_check(sim.government.seats(Councillor.Faction.DOVES) == 1 and sim.government.seats(Councillor.Faction.HAWKS) == 5, "the others keep one each")
	var tired := sim.opinion.leans(sim)
	_check(tired[0] == 50.0 - 3.0 * Opinion.PER_SEAT and tired[1] > -50.0, "voters tire of a faction with many seats")
	sim = Simulation.new(1977, "Middle")
	for i in 74:
		sim.government.confidence = 80.0
		sim.advance(20.0, false)
	_check(sim.opinion.elections.size() == 1 and sim.opinion.elections[0].year == 4 or not Opinion.holds_elections(sim), "held on time")


func _contrast(a: Color, b: Color) -> float:
	var one := a.srgb_to_linear().get_luminance()
	var other := b.srgb_to_linear().get_luminance()
	return (maxf(one, other) + 0.05) / (minf(one, other) + 0.05)


# A ship's last reported position moves along its track and never back, out from Sol or home. When
# news from the next system takes longer to arrive, it waits at the end of the jump.
func _test_known_position_is_steady() -> void:
	var sim := Simulation.new(1977, "Middle", true, false)
	var ship := sim.ships[0]
	var far: int = sim.stars.filter(func(s: StarSystem) -> bool: return sim.hops[s.id] == 3)[0].id
	var out := sim.find_route(0, far)
	var home := out.duplicate()
	home.reverse()
	ship.track.legs.clear()
	var day := 0.0
	for route: Array in [out, home]:
		ship.track.legs.append(Leg.stay(route[0], 0.0, day, day + 20.0))
		day += 20.0
		for i in range(1, route.size()):
			ship.track.legs.append(Leg.cross(route[i - 1], 0.0 if i == 1 else 1.0, 1.0, day, day + 20.0))
			ship.track.legs.append(Leg.jump(route[i - 1], route[i], day + 20.0, day + 27.0))
			day += 27.0
		ship.track.legs.append(Leg.cross(route[-1], 1.0, 0.0, day, day + 20.0))
		day += 20.0
	ship.track.legs.append(Leg.stay(0, 0.0, day, Leg.FOREVER))
	var before := 0.0
	var steady := true
	var newest := true
	var waited := 0.0
	var step := 0.07
	sim.now = 0.0
	while sim.now < day + 100.0:
		sim._known_cache.clear()
		var known := sim.last_known(ship)
		steady = steady and known.time >= before - 2.0 * Simulation.JUST_BEFORE
		if known.state.is_jumping() and known.state.progress > 0.999:
			waited += step
		# Nothing later than this has reached headquarters yet.
		for later: float in [0.01, 0.2, 0.5]:
			var time := known.time + later
			newest = newest and (time > sim.now or time + sim.report_delay(ship.track.state_at(time)) > sim.now + 1e-6)
		before = known.time
		sim.now += step
	_check(steady, "a ship's reported position never goes back")
	_check(newest, "and is the newest that has arrived")
	_check(waited > 3.0, "it waits at the end of a jump away from Sol (%.1f days)" % waited)


func _test_other_lists() -> void:
	var sim := Simulation.new(7, "Middle")
	sim.now = 50.0
	var officers := OfficerList.new()
	sim.roster._find_candidates()
	var recruit: Officer = sim.roster.candidates[0]
	sim.roster.recruits_left = 1
	for ship in sim.ships.duplicate():
		_add_ship(sim, "frigate")
	sim.roster.recruit(sim, recruit)
	_check(recruit.joined == 50.0, "an officer's joining day is kept")
	for group in OfficerList.Group.size():
		for sort in OfficerList.Sort.size():
			officers.choose(group, sort)
			officers.show_officers(sim)
			var shown := 0
			for part: Array in officers.contents():
				shown += part[1].size()
			_check(shown == sim.roster.serving().size(), "every officer is listed once")
	officers.choose(OfficerList.Group.NONE, OfficerList.Sort.SERVICE)
	officers.show_officers(sim)
	_check(officers.contents()[0][1].back() == recruit.name, "the newest officer has the shortest service")
	recruit.restless = true
	officers.pick(recruit)
	officers.show_officers(sim)
	var others := sim.roster.serving().filter(func(o: Officer) -> bool: return o != recruit)
	_check(officers.card_of(recruit)._train.visible and not officers.card_of(others[0])._train.visible
			and not officers.card_of(others[0])._age.visible, "only the selected officer's card is open")
	officers._selected = null
	officers.show_officers(sim)
	_check(officers.card_of(recruit)._alert.visible and not officers.card_of(recruit)._train.visible, "a compact card still shows a restless officer")
	officers.clear()
	officers.free()
	var surveys := SurveyList.new()
	for star in sim.stars:
		star.survey_known = star.id % 2 == 1
	for group in SurveyList.Group.size():
		for sort in SurveyList.Sort.size():
			surveys.choose(group, sort)
			surveys.show_surveys(sim, -1)
	surveys.choose(SurveyList.Group.HABITABILITY, SurveyList.Sort.NEAREST)
	surveys.show_surveys(sim, -1)
	_check(surveys.contents()[0][0] == "Good worlds", "good worlds come first")
	surveys.free()
	var colonies := ColonyList.new()
	var stars := sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.main_body)
	for i in 3:
		var colony := sim.economy.found_colony(sim, stars[i], stars[i].main_body, 0.0)
		colony.population = 1000.0 * (i + 1)
		colony._history.clear()
		colony.record(0.0)
	sim.now = 500.0
	var make := func(_colony: Colony) -> ColonyCard: return ColonyCard.new()
	for group in ColonyList.Group.size():
		for sort in ColonyList.Sort.size():
			colonies.choose(group, sort)
			_check(colonies.show_colonies(sim, -1, make) == sim.economy.colonies.size(), "every known colony is listed")
	colonies.choose(ColonyList.Group.NONE, ColonyList.Sort.PEOPLE)
	colonies.show_colonies(sim, -1, make)
	_check(colonies.contents()[0][1][0] == sim.economy.colonies[2].name, "the biggest colony comes first")
	var chosen := sim.economy.colonies[1]
	colonies.show_colonies(sim, chosen.star.id, make)
	var other := colonies.card_of(sim.economy.colonies[2])
	_check(colonies.card_of(chosen)._note.visible and not other._note.visible and not other._age.visible
			and other._brief_age.visible, "only the selected colony's card is open")
	sim.economy.colonies.remove_at(0)
	_check(colonies.show_colonies(sim, -1, make) == 2 and colonies._cards.size() == 2, "a colony that is lost leaves the list")
	colonies.free()


func _test_treaty() -> void:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var diplomacy := sim.diplomacy
	var border := Diplomacy.border_system(sim, rival)
	var envoy := diplomacy.appoint(sim, rival, border)
	sim.government.add_mandate(sim, Mandate.Kind.TREATY, border, rival.id, "test")
	var treaty := diplomacy._draft_treaty(sim, envoy, 300)
	treaty.cap = -1
	_check(treaty.demilitarized.has(border), "the border system is demilitarized")
	rival.step = Rival.Step.CLASHES
	diplomacy._heard_treaty(sim, treaty)
	_check(rival.rules == Rival.Rules.HOLD_FIRE and rival.step == Rival.Step.CLAIMS
			and sim.rivals.available_top(sim, rival, 400) <= Rival.Step.CLAIMS, "a pact holds the rival at claims")
	_check(sim.government.mandates.any(func(m: Mandate) -> bool:
		return m.kind == Mandate.Kind.TREATY and m.state == Mandate.State.MET), "the treaty mandate is met")
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, border)
	diplomacy.run_day(sim, roundi(treaty.heard) + 1)
	_check(treaty.protested.is_empty(), "the fleet has time to comply")
	var day := roundi(treaty.bind_day()) + 1
	diplomacy.run_day(sim, day)
	_check(treaty.protested.size() == 1, "a frigate in a demilitarized system breaks the treaty")
	diplomacy.run_day(sim, day + 1)
	_check(treaty.protested.size() == 1, "the rival waits for its protest to be heeded")
	_deliver_until(sim, day + 200.0)
	_check(treaty.violations_heard.size() == 1 and treaty.in_force, "the council hears of it")
	_check(treaty.comply_by >= day + sim.courier_delay(rival.home, 0.0) + sim.courier_delay(border, 0.0) + sim.crossing_days(border),
			"there is time to act on a protest after hearing it")
	diplomacy.run_day(sim, floori(treaty.comply_by) - 1)
	_check(treaty.protested.size() == 1, "one long stay isn't a second violation until then")
	day = ceili(treaty.comply_by)
	diplomacy.run_day(sim, day)
	_deliver_until(sim, day + 200.0)
	_check(not treaty.in_force and rival.rules == Rival.Rules.DEFEND, "broken twice, the rival renounces it")
	var review := Review.new()
	diplomacy.judge(sim, review, ceili(treaty.violations_heard.back()))
	_check(is_equal_approx(review.dove_double, Diplomacy.VIOLATION_POINTS * 2), "the review counts each violation")
	var kept := _lone_rival(Rival.Intention.DEFENSIVE)
	var other: Simulation = kept[0]
	var friend: Rival = kept[1]
	var held := other.diplomacy._draft_treaty(other, other.diplomacy.appoint(other, friend,
			Diplomacy.border_system(other, friend)), 10)
	other.diplomacy._heard_treaty(other, held)
	review = Review.new()
	other.diplomacy.judge(other, review, Economy.YEAR * 2)
	var drift := other.government.drift
	_check(drift.totals.get("signed a treaty", 0.0) == RegimeDrift.TREATY, "a treaty leans the state toward Diplomacy")
	_check(drift.totals.get("recognized claims", 0.0) == (RegimeDrift.RECOGNIZED
			if not held.recognized.is_empty() else 0.0), "and so does recognizing the rival's claims")
	_check(drift.totals.get("kept the treaty", 0.0) == RegimeDrift.TREATY_HELD, "and keeping it all year")
	_check(review.notes.any(func(n: String) -> bool: return n.contains("held all year")), "a treaty that held earns credit")
	var motion := other.war.raise(other, friend, "for a test", 800.0)
	motion.outlook = War.Outlook.CAN_WIN
	other.government.confidence = 80.0
	other.war.vote(other, motion, 810.0)
	_check(motion.passed and not held.in_force, "a vote for war ends the treaty")


# The frigate that carried the envoy is at the border when the treaty is signed. Ordered home
# at once, it leaves without breaking the treaty; left there, it breaks it.
func _test_leaving_the_zone() -> void:
	for era: String in ["Early", "Middle", "Late"]:
		for late: bool in [false, true]:
			var sim := Simulation.new(7, era)
			sim.raiders.clear()
			var rival: Rival = sim.rivals.list[0]
			var border := Diplomacy.border_system(sim, rival)
			var treaty := sim.diplomacy._draft_treaty(sim, sim.diplomacy.appoint(sim, rival, border), 0)
			treaty.cap = 0
			var frigate := _ship_of(sim, "frigate")
			for ship in sim.ships:
				ship.laid_up = ship != frigate
			_place(frigate, border)
			sim.diplomacy._heard_treaty(sim, treaty)
			_check(treaty.bind_day() >= sim.courier_delay(border, 0.0) + sim.crossing_days(border) + Diplomacy.GRACE_DAYS,
					"%s: the deadline allows for the order and the trip out" % era)
			# Even an order sent just before the deadline is in time.
			while late and sim.now < treaty.bind_day() - 5.0:
				sim.advance(1.0, false)
			sim.order_ship(frigate, 0)
			var until := treaty.bind_day() + 500.0
			while sim.now < until and treaty.leaving.has(frigate.id):
				sim.advance(1.0, false)
			_check(not treaty.leaving.has(frigate.id), "%s: the frigate gets out" % era)
			_check(treaty.protested.is_empty(), "%s: leaving when told breaks nothing" % era)
			_place(frigate, border)
			sim.diplomacy._watch_treaty(sim, treaty, maxi(int(sim.now), roundi(treaty.bind_day())) + 1)
			_check(treaty.protested.size() == 1, "%s: coming back does" % era)


# The card for a rival's breaches refreshes without an error, though a treaty has no deadline.
func _test_treaty_watch_card() -> void:
	var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
	_check(DecisionCards._days_left(made[0], made[2]).begins_with("Next report Day"), "a treaty card gives the next report day")


# A rival under a treaty signed and heard on Day 0.
func _treaty_sim(intention: Rival.Intention) -> Array:
	var pair := _lone_rival(intention)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var treaty := sim.diplomacy._draft_treaty(sim, sim.diplomacy.appoint(sim, rival, Diplomacy.border_system(sim, rival)), 0)
	treaty.cap = -1
	sim.diplomacy._heard_treaty(sim, treaty)
	for ship in sim.ships:
		_place(ship, 0)
	return [sim, rival, treaty]


func _test_cheat_chance() -> void:
	var made := _treaty_sim(Rival.Intention.OPPORTUNIST)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var treaty: Diplomacy.Treaty = made[2]
	rival.values.assign([Rival.Value.SECURITY, Rival.Value.BENEVOLENCE])
	rival.warships = 0
	var plain := sim.diplomacy.cheat_chance(sim, treaty, 100)
	rival.values.assign([Rival.Value.POWER, Rival.Value.STIMULATION])
	_check(sim.diplomacy.cheat_chance(sim, treaty, 100) > plain * 2.0, "power and stimulation cheat more")
	rival.values.assign([Rival.Value.CONFORMITY, Rival.Value.SECURITY])
	_check(sim.diplomacy.cheat_chance(sim, treaty, 100) < plain * 0.5, "conformity hardly ever cheats")
	rival.values.assign([Rival.Value.SECURITY, Rival.Value.BENEVOLENCE])
	rival.warships = Mandate.frigates(sim) + 3
	_check(sim.diplomacy.cheat_chance(sim, treaty, 100) >= plain * 2.9, "an opportunist cheats when the fleet looks weak")
	rival.warships = 0
	treaty.emboldened_until = 200
	_check(is_equal_approx(sim.diplomacy.cheat_chance(sim, treaty, 100), plain * Diplomacy.EMBOLDENED), "ignored, it grows bolder")
	var count := 0
	for day in range(Diplomacy.GRACE_DAYS, 3000):
		sim.diplomacy._cheat(sim, treaty, day)
	count = treaty.cheats.size()
	_check(count > 0, "a bound rival sometimes breaks the treaty")
	var before := rival.warships
	var cheat := sim.diplomacy.start_cheat(sim, treaty, 3100, Diplomacy.Breach.BUILDUP)
	_check(cheat.kind != Diplomacy.Breach.BUILDUP or rival.warships == before + 1, "a buildup adds a warship")
	_check(cheat.kind != Diplomacy.Breach.BUILDUP or rival.reach[cheat.star] == 0, "just outside the zone")


func _test_breach_seen() -> void:
	var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = made[0]
	var treaty: Diplomacy.Treaty = made[2]
	var cheat := sim.diplomacy.start_cheat(sim, treaty, 100, Diplomacy.Breach.PATROL)
	var surveyor := _ship_of(sim, "survey")
	_place(surveyor, cheat.star)
	for day in range(100, 160, 5):
		sim.diplomacy._observe(sim, treaty, day)
	_check(not treaty.sightings.is_empty() and treaty.sightings[0].real and treaty.sightings[0].sure == Intel.Sure.HIGH,
			"a survey ship in the zone sees the patrol clearly")
	_check(treaty.heard_as(Diplomacy.Heard.NEW).is_empty(), "the news is not home yet")
	_deliver_until(sim, 400.0)
	_check(treaty.heard_as(Diplomacy.Heard.NEW).size() == treaty.sightings.size(), "until a courier brings it")
	# Unmarked ships stop a loaded cargo transport next to the zone.
	var stops := sim.diplomacy.start_cheat(sim, treaty, 500, Diplomacy.Breach.UNMARKED)
	var cargo_transport := _ship_of(sim, "cargo")
	var next: int = sim.lanes[stops.star][0]
	_place(cargo_transport, next if not treaty.rival.systems.has(next) else stops.star)
	var seen := treaty.sightings.size()
	for day in range(500, 600, 5):
		cargo_transport.cargo = 2.0
		sim.diplomacy._unmarked_stops(sim, treaty, stops, day)
		if treaty.sightings.size() > seen:
			break
	_check(treaty.sightings.size() > seen and cargo_transport.cargo == 0.0 and treaty.sightings.back().sure == Intel.Sure.LOW,
			"unmarked warships impound cargo, and the crew can only guess whose")
	# With no breach, ships near the zone now and then see things.
	var other := _treaty_sim(Rival.Intention.DEFENSIVE)
	var quiet: Diplomacy.Treaty = other[2]
	_place(_ship_of(other[0], "survey"), quiet.demilitarized[0])
	for day in range(100, 6000, 5):
		other[0].diplomacy._observe(other[0], quiet, day)
	_check(not quiet.sightings.is_empty() and quiet.sightings.all(func(it: Diplomacy.Sighting) -> bool:
		return not it.real and it.sure == Intel.Sure.LOW), "false sightings are low confidence")


func _test_breach_decided() -> void:
	var outcomes := {}
	for case in [["high", true], ["low", false]]:
		var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
		var sim: Simulation = made[0]
		var treaty: Diplomacy.Treaty = made[2]
		for member in sim.government.councillors:
			member.relationship = 50.0
		var ship := _ship_of(sim, "survey")
		var cheat := sim.diplomacy.start_cheat(sim, treaty, 100, Diplomacy.Breach.PATROL) if case[1] else null
		var sure := Intel.Sure.HIGH if case[0] == "high" else Intel.Sure.LOW
		for i in (3 if case[0] == "high" else 1):
			sim.diplomacy._sighting(sim, treaty, case[1], Diplomacy.Breach.PATROL, treaty.demilitarized[0], ship, sure, 100 + i, "test")
		_deliver_until(sim, 300.0)
		sim.diplomacy.report_sightings(treaty)
		_check(treaty.heard_as(Diplomacy.Heard.PENDING).size() == treaty.sightings.size(), "reported sightings wait for the quarterly report")
		sim.diplomacy.council_decides(sim, 300.0)
		_check(treaty.heard_as(Diplomacy.Heard.PENDING).is_empty() and treaty.decisions.size() == 1, "the council decides once")
		outcomes[case[0]] = treaty.decisions[0][1]
		if case[0] == "high":
			_check(treaty.decisions[0][1] != Diplomacy.Decision.IGNORE, "three clear sightings make the council act")
			_check(treaty.decisions[0][1] != Diplomacy.Decision.PROTEST or treaty.active_cheat(300.0) == null and treaty.chastened_until > 300.0,
					"a protest ends a real breach and chastens the rival")
			_check(treaty.decisions[0][1] != Diplomacy.Decision.SUSPEND or not treaty.in_force, "a suspension ends the treaty")
		else:
			_check(treaty.decisions[0][1] == Diplomacy.Decision.IGNORE and treaty.in_force, "one low-confidence sighting is let go")
	# The council acts on a wrong report: half the time it comes out, and costs Confidence.
	var found := 0
	for i in 12:
		var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
		var sim: Simulation = made[0]
		var treaty: Diplomacy.Treaty = made[2]
		sim.diplomacy._rng = SimRng.new(i)
		sim.government.confidence = 60.0
		sim.diplomacy._maybe_found_wrong(sim, treaty, 100.0, Diplomacy.WRONG_CONFIDENCE)
		_deliver_until(sim, 400.0)
		if sim.government.confidence < 60.0:
			found += 1
	_check(found > 0 and found < 12, "a wrong report is found out some of the time")
	var sim := _treaty_sim(Rival.Intention.EXPANSIONIST)[0] as Simulation
	var dove: Councillor
	for member in sim.government.councillors:
		if member.faction == Councillor.Faction.DOVES:
			dove = member
	_check(sim.diplomacy.council_lean(sim, dove, 2.5) > sim.diplomacy.council_lean(sim, dove, 0.2), "evidence moves even the Doves")


func _test_trust() -> void:
	var rival := Rival.new()
	rival.values.assign([Rival.Value.BENEVOLENCE, Rival.Value.UNIVERSALISM])
	rival.start_trust()
	_check(rival.trust == Rival.TRUST_RANGE[1], "values that trust readily start high")
	rival.values.assign([Rival.Value.POWER, Rival.Value.STIMULATION])
	rival.start_trust()
	_check(rival.trust == Rival.TRUST_RANGE[0], "power starts low")
	_check(rival.climb_factor() > 1.0, "a suspicious rival climbs faster")
	rival.values.assign([Rival.Value.SECURITY, Rival.Value.HEDONISM])
	rival.start_trust()
	rival.change_trust(10.0, 10.0)
	rival.change_trust(10.0, 20.0)
	_check(is_equal_approx(rival.trust, Rival.TRUST_START + Rival.TRUST_GAIN_CAP), "gains are capped each year")
	rival.change_trust(10.0, 400.0)
	_check(is_equal_approx(rival.trust, Rival.TRUST_START + Rival.TRUST_GAIN_CAP + 10.0), "the cap starts again next year")
	rival.change_trust(-40.0, 401.0)
	_check(is_equal_approx(rival.trust, 25.0), "losses are not capped")
	var power := Rival.new()
	power.values.assign([Rival.Value.POWER, Rival.Value.SECURITY])
	power.change_trust(10.0, 10.0)
	_check(power.trust < Rival.TRUST_START + 10.0, "power builds trust slowly")
	# Trust sets how much a rival risks on the fleet.
	var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = made[0]
	var treaty: Diplomacy.Treaty = made[2]
	var other: Rival = made[1]
	other.trust = 80.0
	var trusting := sim.diplomacy.cheat_chance(sim, treaty, 100)
	other.trust = 20.0
	_check(sim.diplomacy.cheat_chance(sim, treaty, 100) > trusting * 1.5, "a suspicious rival cheats more")
	var buildups := 0
	for i in 40:
		if sim.diplomacy.start_cheat(sim, treaty, 200 + i * 100).kind == Diplomacy.Breach.BUILDUP:
			buildups += 1
	var outside := treaty.demilitarized.any(func(z: int) -> bool:
		return Array(sim.lanes[z]).any(func(n: int) -> bool: return other.reach[n] == 0))
	_check(not outside or buildups > 20, "and mostly hedges with buildups")
	var deep := _lone_rival(Rival.Intention.DEFENSIVE)
	var friend: Rival = deep[1]
	friend.trust = 70.0
	var envoy: Diplomacy.Envoy = deep[0].diplomacy.appoint(deep[0], friend, Diplomacy.border_system(deep[0], friend))
	var terms: Diplomacy.Treaty = deep[0].diplomacy._draft_treaty(deep[0], envoy, 10)
	_check(terms.cap >= 0 or terms.withdrawn >= 0, "a trusting rival gives one term more")
	# The Director's read is surest under a treaty.
	var right := 0
	for i in 20:
		var est := Intel.Estimate.new()
		sim.intel._trust_rng = SimRng.new(i)
		sim.intel._read_trust(sim, other, est, 100)
		_check(est.trust_sure == Intel.Sure.HIGH, "under a treaty the Director reads Trust with high confidence")
		if est.trust_band == est.trust_truth:
			right += 1
	_check(right >= 14, "and mostly reads it right")


func _test_trust_moves() -> void:
	var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var treaty: Diplomacy.Treaty = made[2]
	rival.values.assign([Rival.Value.SECURITY, Rival.Value.HEDONISM])
	rival.trust = 50.0
	sim.diplomacy._credit_treaty(sim, treaty, roundi(treaty.heard) + Economy.YEAR)
	_check(is_equal_approx(rival.trust, 50.0 + Rival.TRUST_HELD), "a year the treaty holds builds trust")
	sim.diplomacy.fleet_violated(sim, treaty, 500.0, "for a test")
	_check(is_equal_approx(rival.trust, 50.0 + Rival.TRUST_HELD + Rival.TRUST_VIOLATION), "a violation it sees costs trust")
	var after := rival.trust
	sim.diplomacy.fired_on(sim, rival, 520.0, treaty.demilitarized[0])
	_check(is_equal_approx(rival.trust, after), "a protest about firing first costs nothing more: the shots already did")
	sim.diplomacy._credit_treaty(sim, treaty, 520 + Diplomacy.COMPLY_DAYS)
	_check(is_equal_approx(rival.trust, after + Rival.TRUST_COMPLIED), "complying after its protest earns a little back")
	sim.diplomacy._credit_treaty(sim, treaty, 521 + Diplomacy.COMPLY_DAYS)
	_check(is_equal_approx(rival.trust, after + Rival.TRUST_COMPLIED), "once")
	# The council acting on false sightings costs trust; a suspension over them costs most.
	made = _treaty_sim(Rival.Intention.EXPANSIONIST)
	sim = made[0]
	rival = made[1]
	treaty = made[2]
	var before := rival.trust
	var ship := _ship_of(sim, "survey")
	for member in sim.government.councillors:
		member.relationship = 100.0
	for i in 3:
		sim.diplomacy._sighting(sim, treaty, false, Diplomacy.Breach.PATROL, treaty.demilitarized[0], ship, Intel.Sure.HIGH, 600 + i, "test")
	_deliver_until(sim, 900.0)
	sim.diplomacy.report_sightings(treaty)
	sim.diplomacy.council_decides(sim, 900.0)
	var decision: int = treaty.decisions.back()[1]
	var expected := {Diplomacy.Decision.IGNORE: 0.0, Diplomacy.Decision.PROTEST: Rival.TRUST_FALSE_PROTEST,
			Diplomacy.Decision.SUSPEND: Rival.TRUST_SUSPENDED_FALSE}
	_check(decision != Diplomacy.Decision.IGNORE and is_equal_approx(rival.trust, maxf(0.0, before + expected[decision])),
			"acting on false sightings costs the rival's trust")


func _test_order_warnings() -> void:
	var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var treaty: Diplomacy.Treaty = made[2]
	var frigate := _ship_of(sim, "frigate")
	var zone := treaty.demilitarized[0]
	var warned := sim.diplomacy.order_warnings(sim, frigate, zone)
	_check(warned.size() >= 1 and warned[0].contains("no warships"), "the order form warns of a demilitarized system")
	_check(sim.diplomacy.order_warnings(sim, _ship_of(sim, "survey"), zone).is_empty(), "but not for a survey ship")
	var far := -1
	for star in sim.stars:
		if star.id > 0 and rival.reach[star.id] > Diplomacy.CAP_JUMPS + 1 and not sim.find_route(0, star.id).has(zone):
			far = star.id
			break
	_check(far < 0 or sim.diplomacy.order_warnings(sim, frigate, far).is_empty(), "nor for a system well away from it")
	# Passing through counts.
	var beyond := -1
	for star in sim.stars:
		var route := sim.find_route(0, star.id)
		if route.size() > 2 and Array(route).slice(1, route.size() - 1).has(zone):
			beyond = star.id
			break
	_check(beyond < 0 or sim.diplomacy.order_warnings(sim, frigate, beyond).any(func(w: String) -> bool:
		return w.contains("on the way")), "a route through the zone warns too")
	# The frigate cap.
	var near := -1
	for star in sim.stars:
		if star.id > 0 and rival.reach[star.id] <= Diplomacy.CAP_JUMPS and not treaty.demilitarized.has(star.id):
			near = star.id
			break
	if near >= 0:
		treaty.cap = 0
		_check(sim.diplomacy.order_warnings(sim, frigate, near).any(func(w: String) -> bool:
			return w.contains("the treaty allows 0")), "the order form warns of the frigate cap")
		treaty.cap = -1
	# A promise to keep away.
	treaty.in_force = false
	rival.pullback_until = 1000.0
	_check(sim.diplomacy.order_warnings(sim, frigate, zone).any(func(w: String) -> bool:
		return w.contains("promise")), "the order form warns of a promise to keep away")
	rival.pullback_until = -1.0
	# The envoy's ship, sent away from the border.
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	var other: Simulation = pair[0]
	var envoy := other.diplomacy.appoint(other, pair[1], Diplomacy.border_system(other, pair[1]))
	var cargo_transport := _ship_of(other, "cargo")
	_place(cargo_transport, 0)
	var dutiful := _ship_of(other, "cargo")
	other.order_ship(dutiful, envoy.border)
	_check(dutiful.ordered_star != envoy.border, "a cargo transport without the envoy takes no plain move order")
	other.diplomacy.embark(other, cargo_transport)
	other.order_ship(cargo_transport, envoy.border)
	_check(cargo_transport.ordered_star == envoy.border and cargo_transport.ordered_duty == null, "the envoy's cargo transport sails for the border")
	_check(other.diplomacy.order_warnings(other, cargo_transport, envoy.border).is_empty(), "which breaks nothing")
	_check(other.diplomacy.order_warnings(other, cargo_transport, 0).any(func(w: String) -> bool: return w.contains("walkout")),
			"sending it elsewhere warns that the talks would end")


func _test_recognized_claims() -> void:
	# Drafting: recognized claims leave the zone, and the border never does.
	var drafted := 0
	for i in 30:
		var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
		var sim: Simulation = pair[0]
		var rival: Rival = pair[1]
		for n in 3:
			var targets := sim.rivals.claim_targets(sim, rival)
			if not targets.is_empty():
				sim.rivals.claim_star(sim, rival, sim.stars[targets[0]], 0)
		var envoy := sim.diplomacy.appoint(sim, rival, Diplomacy.border_system(sim, rival))
		envoy.envoy_trait = Diplomacy.Trait.IDEALIST
		sim.diplomacy._rng = SimRng.new(i)
		var treaty := sim.diplomacy._draft_treaty(sim, envoy, 10)
		if not treaty.recognized.is_empty():
			drafted += 1
			_check(treaty.demilitarized.has(envoy.border), "the border stays demilitarized")
			_check(treaty.recognized.all(func(star: int) -> bool:
				return rival.claims.has(star) and not treaty.demilitarized.has(star) and star != envoy.border),
					"a recognized claim is the rival's own, outside the zone")
	_check(drafted > 0, "treaties sometimes recognize the rival's claims")
	var made := _treaty_sim(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var treaty: Diplomacy.Treaty = made[2]
	var targets := sim.rivals.claim_targets(sim, rival)
	_check(targets.size() >= 2, "the test rival has systems left to claim")
	if targets.size() < 2:
		return
	# Ours: the rival may not claim it.
	treaty.ours.assign([targets[0]])
	_check(not sim.rivals.claim_targets(sim, rival).has(targets[0]), "the rival does not claim a system it recognizes as ours")
	# Theirs: a frigate there breaks the treaty, and the order form says so.
	sim.rivals.claim_star(sim, rival, sim.stars[targets[1]], 0)
	treaty.recognized.assign([targets[1]])
	var frigate := _ship_of(sim, "frigate")
	_check(sim.diplomacy.order_warnings(sim, frigate, targets[1]).any(func(w: String) -> bool: return w.contains("recognizes")),
			"the order form warns of a recognized claim")
	_place(frigate, targets[1])
	sim.diplomacy._watch_treaty(sim, treaty, roundi(treaty.bind_day()) + 5)
	_check(treaty.protested.size() == 1, "a frigate in a recognized claim breaks the treaty")
	_place(frigate, 0)
	# Claiming ours anyway is a breach headquarters hears of for certain.
	# A treaty with no zone left still has somewhere for a patrol to go.
	var zone := treaty.demilitarized.duplicate()
	treaty.demilitarized.clear()
	var patrol := sim.diplomacy.start_cheat(sim, treaty, 250, Diplomacy.Breach.PATROL)
	_check(patrol.star == rival.home, "with no zone, a patrol shows itself at home")
	treaty.cheats.erase(patrol)
	treaty.demilitarized.assign(zone)
	var cheat := sim.diplomacy.start_cheat(sim, treaty, 300, Diplomacy.Breach.CLAIM)
	_check(cheat.kind == Diplomacy.Breach.CLAIM and sim.stars[targets[0]].rival_claim == rival.id, "the rival claims a system it recognized as ours")
	var sighting: Diplomacy.Sighting = treaty.sightings.back()
	_check(sighting.real and sighting.sure == Intel.Sure.HIGH and sighting.kind == Diplomacy.Breach.CLAIM,
			"its broadcast is evidence beyond doubt")
	_deliver_until(sim, 600.0)
	_check(sim.stars[targets[0]].rival_claim_known == rival.id and sighting.heard >= 0.0, "headquarters hears the claim")
	# A protest makes it withdraw the claim.
	for member in sim.government.councillors:
		member.relationship = 50.0
	sim.diplomacy.report_sightings(treaty)
	sim.government.confidence = 50.0
	sim.diplomacy.council_decides(sim, 600.0)
	var decision: int = treaty.decisions.back()[1]
	_check(decision != Diplomacy.Decision.IGNORE, "the council acts on a claim it heard for itself")
	if decision == Diplomacy.Decision.PROTEST:
		_check(sim.stars[targets[0]].rival_claim < 0 and not rival.claims.has(targets[0]), "protested, the rival withdraws the claim")
		_deliver_until(sim, 1200.0)
		_check(sim.stars[targets[0]].rival_claim_known < 0, "and headquarters hears it has")


func _test_envoy_ship() -> void:
	# Building one: no captain, and the factions notice.
	var sim := Simulation.new(42, "Middle")
	sim.economy.funds = 20.0
	var dove := sim.government.councillors.filter(func(m: Councillor) -> bool: return m.faction == Councillor.Faction.DOVES)
	var hawk := sim.government.councillors.filter(func(m: Councillor) -> bool: return m.faction == Councillor.Faction.HAWKS)
	var dove_was: float = dove[0].relationship if not dove.is_empty() else 0.0
	var hawk_was: float = hawk[0].relationship if not hawk.is_empty() else 0.0
	sim.economy.build(sim, "envoy")
	_check(sim.economy.construction.back().role == "envoy", "an envoy ship can be ordered")
	_check(not Roster.role_needs_captain("envoy"), "and needs no captain")
	if not dove.is_empty():
		_check(dove[0].relationship > dove_was, "the Doves like it")
	if not hawk.is_empty():
		_check(hawk[0].relationship < hawk_was, "the Hawks don't")
	_check(sim.economy.upkeep_by_kind(sim, true).envoy == Economy.SHIP_TYPES.envoy.upkeep, "its upkeep is its own kind")
	# Carrying the envoy: the best chance of a meeting.
	var agreed := {"cargo": 0, "envoy": 0}
	for role: String in agreed:
		for i in 60:
			var pair := _lone_rival(Rival.Intention.DEFENSIVE)
			var test_sim: Simulation = pair[0]
			var rival: Rival = pair[1]
			rival.trust = 40.0
			var border := Diplomacy.border_system(test_sim, rival)
			var envoy := test_sim.diplomacy.appoint(test_sim, rival, border)
			envoy.envoy_trait = Diplomacy.Trait.PROFESSIONAL
			var ship := _ship_of(test_sim, "cargo") if role == "cargo" else _add_ship(test_sim, "envoy")
			_place(ship, 0)
			_check(test_sim.diplomacy.can_embark(test_sim, ship), "a %s at Sol can take the envoy" % role)
			test_sim.diplomacy.embark(test_sim, ship)
			_place(ship, border)
			envoy.stage = Diplomacy.Stage.CONTACT
			test_sim.diplomacy._rng = SimRng.new(i)
			test_sim.diplomacy._answer(test_sim, envoy, 200)
			agreed[role] += int(envoy.outcome == Diplomacy.Outcome.AGREED)
	_check(agreed.envoy > agreed.cargo, "an envoy ship is likelier to get a meeting (%d to %d)" % [agreed.envoy, agreed.cargo])
	# Attacked, it usually gets away.
	var escaped := {"cargo": 0, "envoy": 0}
	for role: String in escaped:
		for i in 80:
			var pair := _lone_rival(Rival.Intention.HOSTILE)
			var test_sim: Simulation = pair[0]
			var rival: Rival = pair[1]
			rival.warships = 4
			var border := Diplomacy.border_system(test_sim, rival)
			var envoy := test_sim.diplomacy.appoint(test_sim, rival, border)
			var ship := _ship_of(test_sim, "cargo") if role == "cargo" else _add_ship(test_sim, "envoy")
			_place(ship, 0)
			test_sim.diplomacy.embark(test_sim, ship)
			_place(ship, border)
			envoy.stage = Diplomacy.Stage.CONTACT
			test_sim.diplomacy._rng = SimRng.new(i)
			test_sim.diplomacy._attack(test_sim, envoy, 200)
			escaped[role] += int(envoy.outcome == Diplomacy.Outcome.ESCAPED)
	_check(escaped.envoy > escaped.cargo, "an envoy ship gets away more often (%d to %d)" % [escaped.envoy, escaped.cargo])
	# After a mission on a frigate comes to nothing, the Doves may ask for one.
	var asked := 0
	for i in 10:
		var pair := _lone_rival(Rival.Intention.DEFENSIVE)
		var test_sim: Simulation = pair[0]
		var rival: Rival = pair[1]
		var envoy := test_sim.diplomacy.appoint(test_sim, rival, Diplomacy.border_system(test_sim, rival))
		var frigate := _ship_of(test_sim, "frigate")
		_place(frigate, 0)
		test_sim.diplomacy.embark(test_sim, frigate)
		test_sim.diplomacy._ask_rng = SimRng.new(i)
		test_sim.diplomacy._end(test_sim, envoy, 100.0, Diplomacy.Outcome.REFUSED, "No.")
		_deliver_until(test_sim, 400.0)
		var mandate: Array = test_sim.government.mandates.filter(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.ENVOY_SHIP)
		if not mandate.is_empty():
			asked += 1
			_check(mandate[0].describe(test_sim) == "Have an envoy ship in service" and mandate[0].star < 0,
					"the Doves' mandate asks for an envoy ship")
			_add_ship(test_sim, "envoy")
			mandate[0].check(test_sim, false)
			_check(mandate[0].state == Mandate.State.MET, "and one in service meets it")
	_check(asked > 0 and asked < 10, "the Doves sometimes ask for one (%d of 10)" % asked)


func _test_armistice() -> void:
	var made := _war_sim()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var near: int = made[2]
	var war := sim.war
	_check(not war.can_request_armistice(sim, rival, 500.0), "no armistice in a war's first half year")
	_check(war.can_request_armistice(sim, rival, 600.0), "then the Admiral may ask")
	# How the council leans, with the fleet behind.
	for i in 2:
		sim.combat._lost_to.append([450.0 + i, rival.id])
	_check(war.standing(sim, rival, 600.0) == War.Standing.BEHIND, "two frigates lost and none sunk: the fleet is behind")
	var motion := war.request_armistice(sim, rival, 600.0)
	_check(motion != null and motion.armistice and motion.deadline == 600.0 + War.VOTE_DAYS and motion.text().contains("armistice"),
			"the request goes to the council with a war estimate")
	_check(war.request_armistice(sim, rival, 610.0) == null, "one request at a time")
	var hawk := Councillor.new()
	hawk.faction = Councillor.Faction.HAWKS
	hawk.relationship = 50.0
	var dove := Councillor.new()
	dove.faction = Councillor.Faction.DOVES
	dove.relationship = 50.0
	_check(war.armistice_lean(sim, motion, dove, 620.0) > 0.0, "Doves are for an armistice")
	var behind := war.armistice_lean(sim, motion, hawk, 620.0)
	rival.losses += 4
	war.note_sunk(rival, 500.0, 4)
	_check(war.standing(sim, rival, 620.0) == War.Standing.AHEAD, "four sunk to two lost: ahead")
	_check(war.armistice_lean(sim, motion, hawk, 620.0) < behind, "Hawks are firmer against it with the fleet ahead")
	motion.staff_outlook = War.Outlook.DOUBTFUL
	motion.outlook = War.Outlook.DOUBTFUL
	var before := war.armistice_lean(sim, motion, hawk, 620.0)
	war.shade(motion, -1)
	_check(motion.shaded() == -1 and war.armistice_lean(sim, motion, hawk, 620.0) > before,
			"a grimmer estimate leans the council toward it")
	# The vote: asking costs the Hawks more after a dissent against the war.
	var war_motion := War.Motion.new()
	war_motion.rival = rival
	war_motion.passed = true
	war_motion.voted = true
	war_motion.dissent = true
	war.motions.insert(0, war_motion)
	sim.government.councillors.assign([hawk, dove, _member(Councillor.Faction.DOVES)])
	war.vote(sim, motion, 630.0)
	_check(is_equal_approx(hawk.relationship, 50.0 - War.ARMISTICE_HAWKS[War.Standing.AHEAD] - War.TOLD_YOU_SO),
			"with the fleet ahead, after a dissent, the Hawks take it hard")
	_check(is_equal_approx(dove.relationship, 50.0 + War.ARMISTICE_DOVES[War.Standing.AHEAD]), "the Doves are pleased, a little")
	_check(motion.passed and war.pending_armistice(rival) != null, "the Doves carry the vote")
	var armistice := war.pending_armistice(rival)
	_check(not war.can_request_armistice(sim, rival, 640.0), "no second request while one waits")
	# The flag of truce: nothing happens until a frigate is at the border.
	for ship in sim.ships:
		_place(ship, 0)
	war.run_day(sim, 640)
	_check(armistice.is_pending(), "it waits for a frigate at the border")
	var frigate := _ship_of(sim, "frigate")
	_place(frigate, near)
	rival.trust = 100.0
	war._rng = SimRng.new(3)
	war.run_day(sim, 650)
	_check(armistice.answered == 650.0 and armistice.signed == 650.0 and armistice.star == near,
			"a rival losing the war accepts when the frigate arrives")
	_check(sim.rivals.available_top(sim, rival, 660) <= Rival.Step.SHADOWING, "and stops fighting at once")
	_check(rival.at_war, "headquarters doesn't know yet")
	_deliver_until(sim, 900.0)
	_check(not rival.at_war and rival.rules == Rival.Rules.DEFEND and armistice.heard > 650.0,
			"when it hears, the war ends and the rules go back to defend")
	_check(sim.diplomacy.treaty_with(rival) == null and sim.economy.colony_at(near) != null,
			"nothing is settled: no treaty, and the colony stays ours")
	# Each year it holds, Trust creeps up.
	rival.trust = 40.0
	war.run_day(sim, ceili(armistice.next_trust))
	_check(is_equal_approx(rival.trust, 40.0 + War.ARMISTICE_TRUST * rival.trust_rate()), "a year without fighting builds Trust")
	# In its first year a clash breaks it.
	war.clashed(sim, rival, 700, near)
	_check(armistice.ended == 700.0 and armistice.resumed and rival.at_war and rival.rules == Rival.Rules.ENGAGE,
			"a clash in the first year breaks it, and the war resumes")
	# After a year it holds through one.
	var sturdy := War.Armistice.new()
	sturdy.rival = rival
	sturdy.motion = motion
	sturdy.signed = 100.0
	sturdy.heard = 120.0
	war.armistices.append(sturdy)
	rival.at_war = false
	war.clashed(sim, rival, 700, near)
	_check(sturdy.in_force() and not rival.at_war, "after a year, a clash doesn't end it")
	# A treaty takes its place.
	war.end_armistice(rival, 800.0, "a treaty")
	_check(war.armistice_with(rival) == null, "a treaty replaces it")


# A rival with a claim, and every ship at Sol.
func _claim_sim(intention: Rival.Intention) -> Array:
	var pair := _lone_rival(intention)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var claim := _near_rival(sim, rival, 1)
	sim.rivals.claim_star(sim, rival, sim.stars[claim], 0)
	for ship in sim.ships:
		_place(ship, 0)
	return [sim, rival, claim]


func _test_show_flag() -> void:
	var made := _claim_sim(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var claim: int = made[2]
	var rivals := sim.rivals
	var frigate := _ship_of(sim, "frigate")
	rival.flag_since = 100.0
	var calm := rivals.pressure(sim, rival, 110)
	_place(frigate, claim)
	for day in range(100, 110):
		rivals._watch_frigates(sim, day)
	_check(rival.flag_days == 10.0 and rival.flag_star == claim, "a frigate in its claim shows the flag each day")
	_check(sim.diplomacy.order_warnings(sim, _ship_of(sim, "frigate"), claim).is_empty(), "showing the flag breaks no rule")
	_check(rivals.pressure(sim, rival, 110).x > calm.x, "an expansionist is provoked")
	_check(rivals.shadow_target(sim, rival, 110) == claim, "and sends its warships to shadow the frigate")
	rivals.weigh(sim, rival, 110)
	_check(rival.flag_days == 0.0 and rival.flag_since == 110.0, "the count starts over each time it weighs its course")
	# An opportunist is deterred.
	var other := _claim_sim(Rival.Intention.OPPORTUNIST)
	var opp_sim: Simulation = other[0]
	var opp: Rival = other[1]
	opp.flag_since = 100.0
	var before := opp_sim.rivals.pressure(opp_sim, opp, 110)
	opp.flag_days = 10.0
	var after := opp_sim.rivals.pressure(opp_sim, opp, 110)
	_check(after.y > before.y and after.x == before.x, "an opportunist is deterred")
	# A hostile state may test the frigates.
	var hostile := _claim_sim(Rival.Intention.HOSTILE)
	var h_sim: Simulation = hostile[0]
	var h_rival: Rival = hostile[1]
	var h_claim: int = hostile[2]
	var wanted := _near_rival(h_sim, h_rival, 2)
	h_sim.economy.found_colony(h_sim, h_sim.stars[wanted], h_sim.stars[wanted].main_body, 0.0)
	_place(_ship_of(h_sim, "frigate"), h_claim)
	h_sim.rivals._watch_frigates(h_sim, 100)
	_check(h_sim.rivals.clash_target(h_sim, h_rival, 200) == wanted, "without the flag shown, it goes for the colony it wants")
	var tested := 0
	for i in 40:
		tested += int(h_sim.rivals.clash_target(h_sim, h_rival, 100) == h_claim)
	_check(tested > 5 and tested < 35, "a hostile rival tests them about half the time (%d of 40)" % tested)
	# The Hawks ask for it.
	var gov := sim.government
	for member in gov.councillors:
		member.faction = Councillor.Faction.HAWKS
	gov.mandates.clear()
	var second := _near_rival(sim, rival, 2)
	rivals.claim_star(sim, rival, sim.stars[second], 0)
	rivals._heard_claim(sim, rival, second)
	var asked: Array = gov.mandates.filter(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.SHOW_FLAG)
	_check(asked.size() == 1 and asked[0].star == second and asked[0].goal == Rivals.FLAG_MANDATE_DAYS,
			"with Hawks on the council, a claim brings a mandate to show the flag there")
	rivals._heard_claim(sim, rival, claim)
	_check(gov.mandates.filter(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.SHOW_FLAG).size() == 1, "one at a time")
	var mandate: Mandate = asked[0]
	mandate.tick(sim, 5.0)
	_check(mandate.days_done == 0.0, "no frigate there, no days")
	_place(_add_ship(sim, "frigate"), second)
	for i in 12:
		mandate.tick(sim, 5.0)
	mandate.check(sim, false)
	_check(mandate.state == Mandate.State.MET, "sixty days with a frigate there meets it")
	# Under a treaty the Doves object, once.
	var with_treaty := _treaty_sim(Rival.Intention.EXPANSIONIST)
	var t_sim: Simulation = with_treaty[0]
	var t_rival: Rival = with_treaty[1]
	var free := -1
	for star in t_sim.stars:
		if star.id != 0 and star.rival < 0 and t_rival.reach[star.id] == 2 and t_sim.diplomacy.demilitarized(star.id) == null:
			free = star.id
			break
	t_sim.rivals.claim_star(t_sim, t_rival, t_sim.stars[free], 0)
	_deliver_until(t_sim, 200.0)
	var dove := _member(Councillor.Faction.DOVES)
	t_sim.government.councillors.assign([dove])
	var t_frigate := _ship_of(t_sim, "frigate")
	_check(t_sim.diplomacy.order_warnings(t_sim, t_frigate, free).any(func(w: String) -> bool: return w.contains("Doves object")),
			"the order form says the Doves will object under a treaty")
	_place(t_frigate, free)
	for day in range(200, 210):
		t_sim.rivals._watch_frigates(t_sim, day)
	_deliver_until(t_sim, 400.0)
	_check(is_equal_approx(dove.relationship, 50.0 - Rivals.FLAG_OBJECTION), "the Doves object once while the treaty is in force")


# An expansionist answers frigates in its claim by harassing shipping before it climbs to it.
func _test_flag_answered() -> void:
	var made := _claim_sim(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var claim: int = made[2]
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var cargo_transport := _add_ship(sim, "cargo")
	cargo_transport.ordered_duty = Duty.new(0, star)
	cargo_transport.duty = cargo_transport.ordered_duty
	rival.step = Rival.Step.CLAIMS
	rival.warships = 4
	_check(sim.rivals.harass_target(sim, rival) >= 0, "there is shipping in reach")
	_check(not sim.rivals.answers_flag(sim, rival, 100), "no flag shown, no answer")
	_place(_ship_of(sim, "frigate"), claim)
	sim.rivals._watch_frigates(sim, 100)
	_check(sim.rivals.answers_flag(sim, rival, 120), "frigates in its claim: it may answer from the claims step")
	_check(not sim.rivals.answers_flag(sim, rival, 100 + Rivals.FLAG_ANSWER_DAYS + 1), "not once the flag is long gone")
	var sent := 0
	for i in 20:
		rival.shadow = sim.rivals._detachment(rival, Rival.Kind.WARSHIPS)
		sim.rivals._act(sim, rival, 120)
		if not rival.shadow.is_home(120) and rival.shadow.mission == Rival.Mission.HARASS:
			sent += 1
			_check(rival.shadow.answering == claim, "its warships go to harass shipping in answer")
	_check(sent > 5 and sent < 20, "most quarters, not every one (%d of 20)" % sent)
	# Opportunists and rivals held back don't answer this way.
	rival.intention = Rival.Intention.OPPORTUNIST
	_check(not sim.rivals.answers_flag(sim, rival, 120), "an opportunist doesn't")
	rival.intention = Rival.Intention.DEFENSIVE
	_check(sim.rivals.answers_flag(sim, rival, 120), "a defensive state answers too, though it never climbs to harassment")
	rival.intention = Rival.Intention.EXPANSIONIST
	rival.content_until = 1000.0
	_check(not sim.rivals.answers_flag(sim, rival, 120), "nor a rival content after an ultimatum")


# Answering, it looks for shipping one jump farther than usual.
func _test_flag_reach() -> void:
	var sim: Simulation
	var rival: Rival
	var far := -1
	for seed_value in range(1, 40):
		sim = Simulation.new(seed_value, "Middle")
		sim.raiders.clear()
		rival = sim.rivals.list[0]
		sim.rivals.list.assign([rival])
		rival.intention = Rival.Intention.DEFENSIVE
		for star in sim.stars:
			if star.id != 0 and star.rival < 0 and star.main_body and rival.reach[star.id] == Rivals.REACH + 1 \
					and sim.rivals._route_ok(sim, rival, star.id) \
					and Array(sim.find_route(0, star.id)).all(func(s: int) -> bool: return s == 0 or rival.reach[s] > Rivals.REACH):
				far = star.id
				break
		if far >= 0:
			break
	if far < 0:
		_check(false, "some map has a lane from Sol just beyond a rival's reach")
		return
	var claim := _near_rival(sim, rival, 1)
	sim.rivals.claim_star(sim, rival, sim.stars[claim], 0)
	for ship in sim.ships:
		_place(ship, 0)
	sim.stars[far].outpost = true
	sim.stars[far].outpost_known = true
	sim.economy.found_colony(sim, sim.stars[far], sim.stars[far].main_body, 0.0)
	var cargo_transport := _add_ship(sim, "cargo")
	cargo_transport.ordered_duty = Duty.new(0, far)
	cargo_transport.duty = cargo_transport.ordered_duty
	rival.step = Rival.Step.CLAIMS
	_check(sim.rivals.harass_target(sim, rival) < 0, "a lane just beyond its reach is out of reach for harassment")
	# Any stop on the lane one jump farther will do; on a larger map there may be more than one.
	var answer := sim.rivals.harass_target(sim, rival, Rivals.REACH + Rivals.FLAG_REACH)
	_check(answer >= 0 and rival.reach[answer] == Rivals.REACH + Rivals.FLAG_REACH
			and answer in Array(sim.find_route(0, far)), "but not for an answer")
	_place(_ship_of(sim, "frigate"), claim)
	sim.rivals._watch_frigates(sim, 100)
	_check(sim.rivals.answers_flag(sim, rival, 120), "so it can answer the flag there")


func _test_incursion() -> void:
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	for ship in sim.ships:
		_place(ship, 0)
	var frigate := _ship_of(sim, "frigate")
	_check(sim.diplomacy.order_warnings(sim, frigate, rival.home).any(func(w: String) -> bool: return w.contains("rules of engagement")),
			"the order form warns before a frigate enters a rival's own space")
	# Ordered past it, a frigate goes around if it can.
	for star in sim.stars:
		var plain := sim.find_route(0, star.id)
		if star.rival < 0 and plain.size() > 2 and Array(plain).slice(1, -1).any(func(s: int) -> bool: return sim.stars[s].rival >= 0):
			var around := sim.ship_route(frigate, 0, star.id)
			_check(around.is_empty() or not Array(around).slice(1, -1).any(func(s: int) -> bool: return sim.stars[s].rival >= 0)
					or around == plain, "a frigate routes around a rival's space when it can")
	rival.trust = 50.0
	var stirred := rival.stirred
	var dove := _member(Councillor.Faction.DOVES)
	sim.government.councillors.assign([dove])
	_place(frigate, rival.home)
	for day in range(100, 110):
		sim.rivals._watch_frigates(sim, day)
	_check(is_equal_approx(rival.trust, 50.0 + Rival.TRUST_INCURSION) and rival.stirred > stirred,
			"an incursion stirs the rival and costs its trust, once a visit")
	_deliver_until(sim, 300.0)
	_check(is_equal_approx(dove.relationship, 50.0 - Rivals.INCURSION_DOVES), "the Doves hear of it")
	_place(frigate, 0)
	sim.rivals._watch_frigates(sim, 310)
	_place(frigate, rival.home)
	rival.at_war = true
	sim.rivals._watch_frigates(sim, 320)
	_check(is_equal_approx(rival.trust, 50.0 + Rival.TRUST_INCURSION), "at war, it's no incursion")


func _member(faction: Councillor.Faction) -> Councillor:
	var member := Councillor.new()
	member.faction = faction
	member.relationship = 50.0
	return member


# Shading an armistice request is judged like a war estimate.
func _test_armistice_judged() -> void:
	var found := 0
	var even_found := 0
	for i in 12:
		var made := _war_sim()
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		for standing: War.Standing in [War.Standing.AHEAD, War.Standing.EVEN]:
			var motion := War.Motion.new()
			motion.rival = rival
			motion.armistice = true
			motion.staff_outlook = War.Outlook.DOUBTFUL
			motion.outlook = War.Outlook.CANNOT_WIN
			var armistice := War.Armistice.new()
			armistice.rival = rival
			armistice.motion = motion
			armistice.standing = standing
			armistice.signed = 100.0
			armistice.heard = 130.0
			sim.war.armistices.assign([armistice])
			sim.war._rng = SimRng.new(i)
			var review := Review.new()
			sim.war._judge_armistices(sim, review, 400)
			_check(armistice.judged, "a grimmer estimate is judged at the next review")
			if standing == War.Standing.AHEAD:
				found += int(motion.found_out)
				if motion.found_out:
					_check(review.hawk_double < 0.0, "found out with the fleet ahead, the Hawks count it twice")
			else:
				even_found += int(motion.found_out)
	_check(found > 0 and found < 12, "found out about half the time with the fleet ahead (%d of 12)" % found)
	_check(even_found == 0, "never with the war even")


# A war with an expansionist rival begun on Day 400, and a small colony next to its space.
func _war_sim() -> Array:
	var pair := _lone_rival(Rival.Intention.EXPANSIONIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var near := _near_rival(sim, rival, 1)
	if near >= 0 and sim.stars[near].main_body:
		sim.economy.found_colony(sim, sim.stars[near], sim.stars[near].main_body, 0.0)
	rival.at_war = true
	rival.war_day = 400.0
	rival.war_losses_from = rival.losses
	rival.rules = Rival.Rules.ENGAGE
	rival.step = Rival.Step.CLASHES
	return [sim, rival, near]


func _test_peace() -> void:
	var made := _war_sim()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var near: int = made[2]
	_check(near >= 0 and sim.economy.colony_at(near) != null, "the test war has a colony at the border")
	if near < 0 or sim.economy.colony_at(near) == null:
		return
	# The council weighs war-weariness against resolve.
	var dove: Councillor = null
	var hawk: Councillor = null
	for member in sim.government.councillors:
		if member.faction == Councillor.Faction.DOVES and dove == null:
			dove = member
		elif member.faction == Councillor.Faction.HAWKS and hawk == null:
			hawk = member
	rival.clashed_heard = 500.0
	if dove and hawk:
		_check(sim.war.peace_lean(sim, rival, hawk, 600.0) < 0.0, "a Hawk won't sue for peace in a war going well")
		var calm := sim.war.peace_lean(sim, rival, dove, 600.0)
		var hawk_calm := sim.war.peace_lean(sim, rival, hawk, 600.0)
		for i in 3:
			sim.combat._lost_to.append([450.0 + i, rival.id])
		var dove_shift := sim.war.peace_lean(sim, rival, dove, 600.0) - calm
		_check(dove_shift > 0.9, "frigates lost wear the Doves down")
		_check(is_equal_approx(dove_shift, War.DOVE_LOSSES * (sim.war.peace_lean(sim, rival, hawk, 600.0) - hawk_calm)),
				"and the Doves feel them 1.5 times")
	sim.war._consider_peace(sim, rival, 500)
	_check(sim.war.peace_votes.is_empty(), "no vote on peace in the first half year")
	for member in sim.government.councillors:
		member.faction = Councillor.Faction.DOVES
	sim.war._consider_peace(sim, rival, 700)
	_check(sim.war.peace_votes.size() == 1 and sim.war.peace_votes[0][4], "a war-weary council sues for peace")
	var envoy := sim.diplomacy.active_envoy()
	_check(envoy != null and envoy.peace and envoy.rival == rival, "and sends an envoy")
	var mandate: Mandate = sim.government.mandates.back()
	_check(mandate.kind == Mandate.Kind.CONTACT and mandate.peace and mandate.describe(sim).contains("peace"),
			"with a mandate to sue for peace")
	_check(rival.at_war and not sim.diplomacy.ceasefire_with(rival), "the war goes on until the rival agrees to talk")
	sim.war._consider_peace(sim, rival, 900)
	_check(sim.war.peace_votes.size() == 1, "no second vote while the envoy is out")
	# A ceasefire while the talks go on.
	envoy.stage = Diplomacy.Stage.TALKS
	envoy.delegation_day = 750.0
	_check(sim.diplomacy.ceasefire_with(rival), "agreeing to talk brings a ceasefire")
	_check(sim.rivals.available_top(sim, rival, 760) <= Rival.Step.SHADOWING, "and its warships stop fighting")
	# Talks that fail: the war goes on.
	rival.rules = Rival.Rules.HOLD_FIRE
	sim.diplomacy._heard_failure(sim, envoy)
	_check(rival.rules == Rival.Rules.ENGAGE, "failed peace talks end the ceasefire")
	# Terms follow the war: losing it costs the colony.
	var losing := 0
	var winning := 0
	for i in 20:
		sim.diplomacy._rng = SimRng.new(i)
		envoy.envoy_trait = Diplomacy.Trait.PROFESSIONAL
		var treaty := sim.diplomacy._draft_treaty(sim, envoy, 760)
		losing += int(treaty.ceded == near)
		_check(treaty.peace and treaty.terms(sim)[0].begins_with("peace"), "the treaty is a peace")
		sim.diplomacy.treaties.erase(treaty)
	_check(losing == 20, "a war lost three frigates to none hands over the colony it wants")
	rival.losses += 6
	for i in 20:
		sim.diplomacy._rng = SimRng.new(i)
		var treaty := sim.diplomacy._draft_treaty(sim, envoy, 760)
		winning += int(treaty.ceded >= 0)
		sim.diplomacy.treaties.erase(treaty)
	_check(winning == 0, "a war the fleet is winning gives up nothing")
	# Ratified, the peace ends the war and hands over the colony.
	rival.losses -= 6
	sim.diplomacy._rng = SimRng.new(1)
	var peace := sim.diplomacy._draft_treaty(sim, envoy, 760)
	sim.now = 800.0
	var confidence := sim.government.confidence
	var trader := sim.government.councillors[0]
	trader.faction = Councillor.Faction.INDUSTRIALISTS
	trader.relationship = 50.0
	sim.economy.colony_at(near).stage = Colony.Stage.COLONY
	# Terms about fuel please them.
	peace.iridium = 0.0
	peace.port = -1
	sim.diplomacy._heard_treaty(sim, peace)
	_check_near(trader.relationship, 44.0, "the Industrialists mind a bigger colony lost in the peace more")
	_check(not rival.at_war and rival.war_ended == 800.0 and rival.rules == Rival.Rules.HOLD_FIRE, "a peace ends the war")
	_check(sim.economy.colony_at(near) == null and sim.stars[near].rival == rival.id, "and hands over the colony")
	_check(sim.government.confidence < confidence, "which costs the council's confidence")
	_check(sim.diplomacy.treaty_with(rival) == peace, "the peace binds like a treaty")


func _shaded_assessment(sim: Simulation, rival: Rival, director_level: Intel.Level, sent: Intel.Level,
		day: int) -> Intel.Assessment:
	var assessment := Intel.Assessment.new()
	assessment.day = day
	assessment.approved = true
	var estimate := Intel.Estimate.new()
	estimate.rival = rival
	estimate.director_level = director_level
	estimate.level = sent
	assessment.estimates.append(estimate)
	sim.intel.assessments.append(assessment)
	return assessment


func _test_distinct_intentions() -> void:
	# A hostile state fixes on the Admiral's colony nearest it; an expansionist roams.
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var near := _near_rival(sim, rival, 2)
	var far := _near_rival(sim, rival, 3)
	for star: int in [near, far]:
		sim.stars[star].outpost = true
		sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var targets := {}
	for i in 20:
		targets[sim.rivals.shadow_target(sim, rival, 10)] = true
	_check(targets.keys() == [near] and sim.rivals.clash_target(sim, rival, 10) == near,
			"a hostile state shadows and fights over the one colony it wants")
	sim.economy.colony_at(near).stage = Colony.Stage.COLONY
	rival.step = Rival.Step.ULTIMATUM
	sim.rivals._issue_ultimatum(sim, rival, 20)
	_check(sim.rivals.open_ultimatum(rival).star == near, "and demands it, however big it has grown")
	rival.set_intention(Rival.Intention.EXPANSIONIST, 30)
	targets.clear()
	for i in 40:
		targets[sim.rivals.shadow_target(sim, rival, 40)] = true
	_check(targets.size() == 2, "an expansionist patrols its whole frontier")
	_check(Rivals.max_claims(rival) > Rivals.MAX_CLAIMS, "and holds more claims")
	# An opportunist goes where no frigate guards.
	rival.set_intention(Rival.Intention.OPPORTUNIST, 50)
	_armed(sim, near)
	_seen(sim)
	_check(sim.rivals.clash_target(sim, rival, 60) == far, "an opportunist raids the colony nobody guards")


func _test_rules_votes() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var hawks := sim.government.councillors.filter(func(c: Councillor) -> bool:
		return c.faction == Councillor.Faction.HAWKS).size()
	var passed := sim.rivals.motion(sim, rival, Rival.Rules.ENGAGE, Councillor.Faction.HAWKS, "to test", 100)
	_check(passed == (hawks * 2 > sim.government.councillors.size()), "the Hawks alone can't change the rules")
	rival.rules = Rival.Rules.DEFEND
	rival.harassed_heard = 150.0
	passed = sim.rivals.motion(sim, rival, Rival.Rules.ENGAGE, Councillor.Faction.HAWKS, "to test", 200)
	_check(passed and rival.rules == Rival.Rules.ENGAGE, "with shipping harassed, the Industrialists join them")
	_check(not sim.rivals.motion(sim, rival, Rival.Rules.DEFEND, Councillor.Faction.DOVES, "to test", 210),
			"no new vote straight after the last")
	sim.rivals._council_reconsiders(sim, rival, 200 + int(Rivals.QUIET_FOR_DEFEND) + 400)
	_check(rival.rules == Rival.Rules.DEFEND, "after a quiet half year the Doves bring back defend")


# Raiders and rivals know where frigates keep watch only from what they saw a while ago.
func _test_watch() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	sim.rivals.list.clear()
	var frigate := _ship_of(sim, "frigate")
	var post := sim.lanes[0][0]
	_check(sim.watch.level(0) == 1.0 and sim.watch.level(post) == 0.0,
			"at first they know the fleet as it starts, at Sol")
	_check(sim.watch.window == 180 and sim.watch.lag == 30, "in the Middle era they look back 180 days, 30 days late")
	_place(frigate, post)
	sim.advance(sim.watch.lag - 1, false)
	_check(sim.watch.level(post) == 0.0, "a frigate that has just arrived isn't known yet")
	sim.advance(sim.watch.window / 2.0, false)
	var part := sim.watch.level(post)
	_check(part > 0.4 and part < 0.6, "half a window later it shows half the time: %.2f" % part)
	sim.advance(sim.watch.window, false)
	_check(sim.watch.level(post) == 1.0, "a fixed post shows plainly")
	_check(is_equal_approx(sim.watch.deters(post, 1), 1.0) and is_equal_approx(sim.watch.deters(post, 2), 0.5),
			"a band twice the frigates usually there is less put off")


# A patrol visits its systems in a changing order and says nothing unless something happens.
func _test_patrol() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	sim.rivals.list.clear()
	sim.economy.draws_raiders = false
	var frigate := _ship_of(sim, "frigate")
	var stops: Array[int] = []
	for id in sim.lanes[0]:
		if stops.size() < 3:
			stops.append(id)
	if stops.size() < 3:
		_check(false, "Sol has three neighbors on this map")
		return
	sim.set_patrol(frigate, [stops[0]] as Array[int])
	_check(frigate.ordered_patrol.is_empty(), "a patrol needs at least two systems")
	sim.set_patrol(frigate, stops)
	_check(frigate.ordered_patrol == stops, "headquarters notes the patrol")
	var logged := sim.log_entries.size()
	var visits: Array[int] = []
	var stays: Array[float] = []
	var came := 0.0
	var seen := {}
	for id in stops:
		seen[id] = 0.0
	for day in 2000:
		sim.advance(1.0, false)
		if day >= 1000:
			for id in stops:
				seen[id] += sim.watch.level(id) / 1000.0
		var state := frigate.track.state_at(sim.now)
		var in_orbit := state.kind == Leg.Kind.STAY and state.f == 0.0
		if in_orbit and (visits.is_empty() or state.star != visits[-1]):
			if not visits.is_empty() and came > 0.0:
				stays.append(sim.now - 1.0 - came)
			visits.append(state.star)
			came = sim.now
		elif not in_orbit and came > 0.0 and stays.size() < visits.size():
			stays.append(sim.now - 1.0 - came)
			came = -1.0
	_check(frigate.patrol == stops, "the frigate takes up the patrol")
	# Now and then it goes by Sol for fuel.
	_check(stops.all(func(id: int) -> bool: return visits.count(id) >= 4),
			"it keeps visiting every system: %s" % str(visits))
	var steps := {}
	var repeats := false
	for i in range(1, visits.size()):
		repeats = repeats or visits[i] == visits[i - 1]
		steps[Vector2i(visits[i - 1], visits[i])] = true
	_check(not repeats and steps.size() >= 5, "in a changing order: %d different legs" % steps.size())
	_check(stays.size() >= 5 and stays.all(func(d: float) -> bool:
			return d >= Simulation.PATROL_STAY[0] - 1.0 and d <= Simulation.PATROL_STAY[1] + 1.0),
			"staying 20 to 40 days at each: %s" % str(stays.slice(0, 8)))
	var said := sim.log_entries.slice(logged).filter(func(e: Simulation.LogEntry) -> bool:
		return e.text.contains("on station"))
	_check(said.is_empty(), "a patrol doesn't report each stop")
	_check(stops.all(func(id: int) -> bool: return seen[id] > 0.1 and seen[id] < 0.7),
			"each system is watched part of the time, on average: %s" % str(seen.values()))
	sim.order_ship(frigate, 0)
	_check(frigate.ordered_patrol.is_empty(), "another order ends the patrol")
	sim.advance(200.0, false)
	_check(frigate.patrol.is_empty() and frigate.track.state_at(sim.now).star == 0, "and the frigate goes where it was sent")


# Raiders choose where to go by watch: a fixed post keeps a lone raider away, and a band
# bigger than the frigates usually there is only partly put off.
func _test_raiders_go_by_watch() -> void:
	var sim := _with_clan(1)
	var guarded := sim.lanes[0][0]
	var open := sim.lanes[0][1]
	_place(_ship_of(sim, "frigate"), guarded)
	_seen(sim)
	var picks := {guarded: 0, open: 0}
	for i in 300:
		picks[sim.economy._least_watched(sim, [guarded, open] as Array[int], 1)] += 1
	_check(picks[guarded] == 0, "a lone raider never picks a system with a frigate always there")
	picks = {guarded: 0, open: 0}
	for i in 300:
		picks[sim.economy._least_watched(sim, [guarded, open] as Array[int], 2)] += 1
	_check(picks[guarded] > 60 and picks[guarded] < 140,
			"two raiders pick it about a third of the time: %d of 300" % picks[guarded])


# A rival's read of the Admiral's resolve: what moves it, how word travels, and what it does.
func _test_credibility() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	var cred := sim.credibility
	_check(sim.rivals.list.size() >= 2, "a sector with more than one rival, for word to travel")
	var rival := sim.rivals.list[0]
	var other := sim.rivals.list[1]
	_check(rival.credibility == Credibility.START and other.credibility == Credibility.START, "every rival starts at 50")
	cred.change(sim, rival, 10.0, 0.0, "test")
	_check_near(rival.credibility, 60.0, "a change moves that rival's read")
	_check_near(other.credibility, 55.0, "and every other rival takes half")
	cred.change(sim, rival, 100.0, 0.0, "test")
	_check(rival.credibility == 100.0, "it tops out at 100")
	for r in sim.rivals.list:
		r.credibility = 50.0
	_check_near(Credibility.climb_factor(rival), 1.0, "at 50 it climbs as before")
	rival.credibility = 0.0
	_check_near(Credibility.climb_factor(rival), 1.5, "doubting the Admiral, it climbs half again as readily")
	_check_near(Credibility.fall_factor(rival), 0.5, "and steps back half as readily")
	rival.credibility = 100.0
	_check_near(Credibility.climb_factor(rival), 0.5, "sure of an answer, it climbs half as readily")
	_check_near(Credibility.fall_factor(rival), 1.5, "and steps back half again as readily")

	# Showing the flag: a point for every 30 frigate-days, at most 3 a quarter.
	for r in sim.rivals.list:
		r.credibility = 50.0
	cred.flag_shown(sim, rival, 45.0, 91.0)
	_check_near(rival.credibility, 51.0, "45 frigate-days in its claims earn a point")
	cred.flag_shown(sim, rival, 400.0, 182.0)
	_check_near(rival.credibility, 54.0, "and no more than 3 in a quarter")

	# Ultimatums.
	for r in sim.rivals.list:
		r.credibility = 50.0
	cred.refused_ultimatum(sim, rival, 10.0)
	_check_near(rival.credibility, 58.0, "refusing an ultimatum earns 8")
	cred.gave_in(sim, rival, 20.0)
	_check_near(rival.credibility, 43.0, "giving in costs 15")
	_check_near(other.credibility, 50.0 + 4.0 - 7.5, "and every other rival hears of both")

	# An incident nobody answers.
	for r in sim.rivals.list:
		r.credibility = 50.0
	var far := -1
	for star in sim.stars:
		if star.id != 0 and sim.hops[star.id] >= 3 and star.rival < 0:
			far = star.id
			break
	for i in 4:
		cred.heard_of(sim, rival, Credibility.Kind.STOP, far, 100.0)
	cred.run_day(sim, 150)
	_check_near(rival.credibility, 50.0, "the fleet has 90 days to answer")
	cred.run_day(sim, 191)
	_check_near(rival.credibility, 41.0, "unanswered stopped cargo transports cost 3 each, at most 9 a quarter")
	_check(cred.grievances.is_empty(), "and are settled")
	cred.heard_of(sim, rival, Credibility.Kind.RAID, far, 200.0)
	cred.run_day(sim, 291)
	_check_near(rival.credibility, 36.0, "an unanswered attack costs 5")
	# Answered by a frigate reaching the system.
	var frigate := _armed(sim, far)
	cred.heard_of(sim, rival, Credibility.Kind.CLASH, far, 300.0)
	cred.run_day(sim, 301)
	_check(cred.grievances.is_empty(), "a frigate reaching the system answers it")
	cred.run_day(sim, 400)
	_check_near(rival.credibility, 36.0, "and it costs nothing")
	_place(frigate, 0)
	# Or by showing the flag in its claims.
	cred.heard_of(sim, rival, Credibility.Kind.STOP, far, 400.0)
	rival.flag_day = 420.0
	cred.run_day(sim, 421)
	_check(cred.grievances.is_empty(), "so does showing the flag in its claims")

	# Fights.
	for r in sim.rivals.list:
		r.credibility = 50.0
	cred.faced_down(sim, rival, 500.0)
	_check_near(rival.credibility, 55.0, "facing down its harassers earns 5")
	cred.clashed(sim, rival, false, 510.0)
	_check_near(rival.credibility, 57.0, "standing and fighting in a clash earns 2 even when beaten")
	cred.armistice_asked(sim, rival, false, 520.0)
	_check_near(rival.credibility, 57.0, "asking for an armistice when not ahead costs nothing")
	cred.armistice_asked(sim, rival, true, 530.0)
	_check_near(rival.credibility, 52.0, "asking while ahead costs 5")

	# Memories fade each year, and the Hawks count the year's change at the review.
	rival.credibility = 90.0
	cred._year_start[rival.id] = 50.0
	var review := Review.new()
	cred.judge(sim, review)
	_check(review.hawk_only > 0.0 and review.notes.size() == 1, "the Hawks count a year of rising credibility")
	var hawk: Councillor
	var dove: Councillor
	for member in sim.government.councillors:
		if member.faction == Councillor.Faction.HAWKS:
			hawk = member
		elif member.faction == Councillor.Faction.DOVES:
			dove = member
	if hawk and dove:
		var plain := Review.new()
		_check_near(hawk.score(review, 50.0) - hawk.score(plain, 50.0), review.hawk_only, "in the Hawks' score")
		_check_near(dove.score(review, 50.0), dove.score(plain, 50.0), "and the Doves don't")
	cred.run_day(sim, Economy.YEAR * 2)
	_check_near(rival.credibility, 86.0, "each year it drifts a tenth of the way back to 50")

	# Doubting the Admiral, an ultimatum demands a bigger colony.
	var pair := _lone_rival(Rival.Intention.OPPORTUNIST)
	var lone: Simulation = pair[0]
	var bold: Rival = pair[1]
	var star := _near_rival(lone, bold, Rivals.REACH)
	lone.stars[star].outpost = true
	lone.stars[star].outpost_known = true
	lone.economy.found_colony(lone, lone.stars[star], lone.stars[star].main_body, 0.0)
	_check(lone.rivals.wanted_colony(lone, bold) < 0, "believing the Admiral, it asks for no colony that far off")
	bold.credibility = 20.0
	_check(lone.rivals.wanted_colony(lone, bold) == star, "doubting the Admiral, it does")

	# Its read changes the odds that it climbs: over many quarters, a doubting rival climbs more.
	var climbs := [0, 0]
	for i in 2:
		var test := _lone_rival(Rival.Intention.EXPANSIONIST)
		var tsim: Simulation = test[0]
		var trival: Rival = test[1]
		trival.credibility = 10.0 if i == 0 else 90.0
		for quarter in range(1, 201):
			trival.step = Rival.Step.QUIET
			tsim.rivals.weigh(tsim, trival, quarter * 91)
			climbs[i] += int(trival.step > Rival.Step.QUIET)
			trival.credibility = 10.0 if i == 0 else 90.0
	_check(climbs[0] > climbs[1], "a rival that doubts the Admiral climbs more often (%d against %d)" % climbs)


func _test_red_lines() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var cred := sim.credibility
	var star := _near_rival(sim, rival, 2)
	_check(not cred.can_declare(sim, star), "a red line goes around a colony")
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var doves := _feeling(sim, Councillor.Faction.DOVES)
	var line := cred.declare(sim, star)
	_check(line != null and cred.line_at(star) == line, "the Admiral draws a red line around a colony")
	_check(doves < 0.0 or _feeling(sim, Councillor.Faction.DOVES) < doves, "the Doves dislike it")
	_check(cred.declare(sim, star) == null, "only one line around a system")
	rival.credibility = 60.0
	rival.target_star = star
	rival.tests_lines = false
	_check(not cred.deters(rival, star), "it only keeps a rival away once the rival hears of it")
	cred.run_day(sim, roundi(line.heard_by[rival.id]) + 1)
	_check(cred.deters(rival, star), "a rival that believes the Admiral keeps away")
	_check(sim.rivals.wanted_colony(sim, rival) != star, "and demands some other colony")
	rival.tests_lines = true
	_check(not cred.deters(rival, star), "but in a quarter it tests lines, it may strike there")
	var tests := 0
	for i in 400:
		cred.roll_tests(rival)
		tests += int(rival.tests_lines)
	_check(tests > 20 and tests < 65, "a rival that believes the Admiral tests lines about one quarter in ten (%d of 400)" % tests)
	rival.credibility = 40.0
	tests = 0
	for i in 400:
		cred.roll_tests(rival)
		tests += int(rival.tests_lines)
	_check(tests > 60 and tests < 140, "one that doubts the Admiral, about one quarter in four (%d of 400)" % tests)

	# Crossed and answered by asking the council for war.
	for r in sim.rivals.list:
		r.credibility = 40.0
	var day := 400.0
	cred.heard_of(sim, rival, Credibility.Kind.RAID, star, day)
	var crossing := cred.open_crossing(line, rival)
	_check(crossing != null and cred.open_crossings().size() == 1, "an attack behind the line crosses it")
	cred.heard_of(sim, rival, Credibility.Kind.STOP, star, day + 5.0)
	_check(cred.open_crossings().size() == 1, "once, until it is settled")
	var hawks := _feeling(sim, Councillor.Faction.HAWKS)
	_check(sim.war.can_ask_for_war(sim, rival), "the Admiral may ask the council for war")
	var motion := sim.war.ask_for_war(sim, rival, "after it crossed the red line", day + 10.0)
	_check(motion != null and motion.requested and motion.text().begins_with("You ask the council"), "the motion is the Admiral's")
	cred.run_day(sim, roundi(day) + 11)
	_check(crossing.held and not crossing.is_open(), "asking for war answers the line")
	_check_near(rival.credibility, 50.0, "the line held: +10")
	_check(hawks < 0.0 or _feeling(sim, Councillor.Faction.HAWKS) > hawks, "the Hawks approve")

	# Crossed again, and left unanswered.
	sim.war.motions.clear()
	day = 700.0
	cred.heard_of(sim, rival, Credibility.Kind.CLASH, star, day)
	crossing = cred.open_crossing(line, rival)
	var confidence := sim.government.confidence
	cred.run_day(sim, roundi(day) + 50)
	_check(crossing.is_open(), "the Admiral has 90 days")
	cred.run_day(sim, roundi(day + Credibility.ANSWER_DAYS))
	_check(crossing.failed, "after which the line is broken")
	_check(rival.credibility < 30.0, "and every rival thinks much less of the Admiral's word")
	_check(sim.government.confidence < confidence, "and so does the council")

	# Crossed, and answered by fighting its warships.
	rival.credibility = 40.0
	cred.heard_of(sim, rival, Credibility.Kind.STOP, star, 900.0)
	crossing = cred.open_crossing(line, rival)
	cred.fought(rival, 950.0)
	cred.run_day(sim, 951)
	_check(crossing.held, "fighting its warships anywhere answers the line")

	# An ultimatum demanding the colony crosses it too.
	cred.heard_ultimatum(sim, rival, star, 1000.0)
	_check(cred.open_crossing(line, rival) != null, "so does an ultimatum demanding the colony")

	# Withdrawing a line.
	rival.credibility = 50.0
	cred.withdraw(sim, line)
	_check(cred.line_at(star) == null and cred.open_crossings().is_empty(), "the Admiral can withdraw a line")
	_check_near(rival.credibility, 45.0, "which costs 5 with every rival")


# How a faction's councillors feel about the Admiral, all together; -1 if it holds no seat.
func _feeling(sim: Simulation, faction: Councillor.Faction) -> float:
	var members := sim.government.councillors.filter(func(m: Councillor) -> bool: return m.faction == faction)
	if members.is_empty():
		return -1.0
	var total := 0.0
	for member: Councillor in members:
		total += member.relationship
	return total


# The Admiral's regime sets where every rival's read of the Admiral's resolve starts.
func _test_regime_credibility() -> void:
	var republic := Simulation.new(42, "Middle")
	_check(republic.government.regime() == Government.Regime.REPUBLIC and republic.government.alignment == 0.0,
			"a sector starts as a Republic unless told otherwise")
	_check(republic.rivals.list.all(func(r: Rival) -> bool: return r.credibility == 50.0), "where rivals start at 50")
	var expected := [60.0, 55.0, 50.0, 45.0, 40.0]
	for regime in Government.Regime.size():
		var sim := Simulation.new(42, "Middle", true, false, regime)
		_check(sim.government.regime() == regime, "%s starts as itself" % Government.REGIME_NAMES[regime])
		_check(sim.rivals.list.all(func(r: Rival) -> bool: return r.credibility == expected[regime]),
				"a %s starts every rival at %d" % [Government.REGIME_NAMES[regime], expected[regime]])
		_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool:
				return e.text.contains(Government.REGIME_NAMES[regime])), "and says so in the log")
		if regime == Government.Regime.CONCORD:
			var rival := sim.rivals.list[0]
			rival.credibility = 90.0
			sim.credibility.run_day(sim, Economy.YEAR)
			_check_near(rival.credibility, 85.0, "memories fade back toward the regime's starting point")
	var gov := republic.government
	for pair: Array in [[-100.0, 0], [-60.0, 0], [-59.0, 1], [-20.0, 1], [-19.0, 2], [19.0, 2], [20.0, 3], [59.0, 3],
			[60.0, 4], [100.0, 4]]:
		gov.alignment = pair[0]
		_check(gov.regime() == pair[1], "alignment %d is a %s" % [pair[0], Government.REGIME_NAMES[pair[1]]])


func _reports_with(sim: Simulation, text: String) -> int:
	return sim._reports.filter(func(r: Simulation.Report) -> bool: return r.text.contains(text)).size()


# The state drifts along the Force/Diplomacy axis with what the fleet and the council do.
func _test_regime_drift() -> void:
	var sim := Simulation.new(42, "Middle")
	var gov := sim.government
	var drift := gov.drift
	_check(gov.title() == "Admiral" and gov.government_name() == "the Terran Republic", "a Republic has an Admiral")
	drift.shift(RegimeDrift.WAR, 10.0, "test")
	drift.shift(RegimeDrift.TREATY, 20.0, "test")
	_check(gov.alignment == 0.0, "nothing moves until the review")
	drift.apply(sim, 365)
	_check_near(gov.alignment, -2.0, "the review applies the year's drift")
	_check(drift.shifts.is_empty(), "and starts a new year")
	for i in 4:
		drift.shift(RegimeDrift.BROKE_TREATY, 30.0, "test")
	drift.apply(sim, 730)
	_check_near(gov.alignment, -2.0 - RegimeDrift.MOST_A_YEAR, "at most 25 in a year")

	# Crossing into a new regime.
	var hawks := gov.seats(Councillor.Faction.HAWKS)
	_check(gov.regime() == Government.Regime.EXPANSIONIST_STATE, "the state has become an Expansionist State")
	_check(drift.crossings.size() == 1 and _reports_with(sim, "THE STATE CHANGES") == 1, "with an announcement")
	_check(gov.title() == "Marshal" and gov.government_name() == "the Terran Directorate",
			"a new name for the government and a new title for the Admiral")
	_check(gov.councillors.size() == Government.SEATS, "the council keeps its size")
	_check(sim.credibility.baseline == 55.0, "rivals now expect a firmer answer")
	var before := Simulation.new(42, "Middle")
	_check(hawks == before.government.seats(Councillor.Faction.HAWKS) + 1, "and a seat goes to the Hawks")

	# Inertia: far from the center, it is hard to pull back.
	gov.alignment = -75.0
	drift.shift(20.0, 800.0, "test")
	drift.apply(sim, 1095)
	_check_near(gov.alignment, -75.0 + 20.0 * (1.0 - 75.0 / RegimeDrift.INERTIA), "moving back toward the center is slower")
	gov.alignment = 10.0
	drift.shift(-20.0, 1100.0, "test")
	drift.apply(sim, 1460)
	_check_near(gov.alignment, 10.0 - 20.0 * (1.0 - 10.0 / RegimeDrift.INERTIA), "near the center, hardly at all")

	# Warnings as a threshold nears.
	gov.alignment = -5.0
	var headlines := _reports_with(sim, "NEWS:")
	drift.shift(-8.0, 1500.0, "test")
	drift.apply(sim, 1825)
	_check(gov.regime() == Government.Regime.REPUBLIC and _reports_with(sim, "NEWS:") == headlines + 1,
			"close to a new regime, the news warns of it")

	# A state that starts away from the center has a council to match.
	var republic := Simulation.new(42, "Middle")
	var hegemony := Simulation.new(42, "Middle", true, false, Government.Regime.MARTIAL_HEGEMONY)
	var concord := Simulation.new(42, "Middle", true, false, Government.Regime.CONCORD)
	_check(hegemony.government.seats(Councillor.Faction.HAWKS) * 2 > hegemony.government.councillors.size()
			and republic.government.seats(Councillor.Faction.HAWKS) * 2 < republic.government.councillors.size(),
			"a Hegemony starts with the Hawks in the majority")
	_check(concord.government.seats(Councillor.Faction.DOVES) > republic.government.seats(Councillor.Faction.DOVES),
			"a Concord starts with more Doves")
	_check(hegemony.government.title() == "Lord Admiral" and concord.government.title() == "Commissioner",
			"and its own title for the head of the fleet")
	for faction in Councillor.Faction.size():
		_check(concord.government.seats(faction) >= 1,
				"in a Concord every faction keeps a seat (%s)" % Councillor.FACTION_NAMES[faction])

	# What moves it.
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	var lone: Simulation = pair[0]
	var rival: Rival = pair[1]
	var frigate := _armed(lone, rival.home)
	lone.rivals._incursion(lone, rival, frigate, rival.home, 50)
	_check(lone.government.drift.pending() == RegimeDrift.INCURSION, "sending frigates into a rival's space leans toward Force")
	lone.government.drift.flag_shown(rival, 100.0)
	lone.government.drift.flag_shown(rival, 200.0)
	_check(lone.government.drift.pending() == RegimeDrift.INCURSION + RegimeDrift.FLAG,
			"showing the flag in its claims leans toward Force, once a year")
	lone.government.drift.flag_shown(rival, 400.0)
	_check(lone.government.drift.pending() == RegimeDrift.INCURSION + 2.0 * RegimeDrift.FLAG, "and again the next year")


# What each regime gives the Admiral and holds against them.
# Seats are abolished as the state moves toward Martial Hegemony, and restored as it moves back.
func _test_portraits() -> void:
	for first in Government.FIRST_NAMES:
		_check(Portrait.SUITS.has(first) and Portrait.faces_for(first).size() >= 3, "%s has at least three faces to draw on" % first)
	for face: String in Portrait.AGES:
		_check(ResourceLoader.exists(Portrait.FOLDER + face + ".jpg"), "the portrait %s exists" % face)
	var sim := Simulation.new(1977, "Middle")
	var twin := Simulation.new(1977, "Middle")
	# Opening the officers first or the council first makes no difference.
	Portrait.face_of(sim, sim.roster.officers[0])
	Portrait.face_of(twin, twin.government.councillors[-1])
	var seen := {}
	for i in sim.government.councillors.size():
		var member := sim.government.councillors[i]
		var face := Portrait.face_of(sim, member)
		_check(face in Portrait.faces_for(member.name.get_slice(" ", 0)), "%s's face suits the name" % member.name)
		_check(face == Portrait.face_of(twin, twin.government.councillors[i]), "the same game gives the same faces")
		_check(not seen.has(face), "no two councillors share a face")
		seen[face] = true
	var officer := sim.roster.officers[0]
	var before := Portrait.face_of(sim, officer)
	officer.age += 20
	sim.roster._enlist(sim.roster._new_officer(Officer.Skill.TACTICS))
	Portrait.face_of(sim, sim.roster.officers[-1])
	_check(Portrait.face_of(sim, officer) == before, "a person keeps their face as they age and others join")
	# A face takes the state's tones when the console builds its theme again.
	var screen := Control.new()
	root.add_child(screen)
	var portrait := Portrait.new(44)
	screen.add_child(portrait)
	for alignment: float in [-100.0, 0.0, 100.0]:
		ConsoleTheme.use_alignment(alignment)
		screen.theme = ConsoleTheme.build()
		var place := 0 if alignment < 0.0 else 1 if alignment == 0.0 else 2
		var tones: ShaderMaterial = portrait.material
		_check(CouncilRoom.TONES["middle"][place].is_equal_approx(tones.get_shader_parameter("middle"))
				and Portrait.EDGES[place].is_equal_approx(tones.get_shader_parameter("edge")), "a face has the state's tones at %d" % alignment)
	ConsoleTheme.use_alignment(0.0)
	screen.free()


func _test_emblems() -> void:
	for state in Rivals.NAMES:
		_check(ResourceLoader.exists(Emblem.path_for(state[1])), "%s has an emblem" % state[0])
	var sim := Simulation.new(1977, "Middle")
	var rival := sim.rivals.list[0]
	var emblem := Emblem.of_rival(rival, 64)
	_check(emblem.texture != null and emblem.self_modulate == Rivals.color(rival), "an emblem has its rival's map color")
	emblem.free()
	# The days left still count down on a card whose heading sits beside an emblem.
	var ultimatum := Rivals.Ultimatum.new()
	ultimatum.rival = rival
	ultimatum.star = rival.home
	ultimatum.demand = Rivals.Demand.PULL_BACK
	ultimatum.heard = 0.0
	ultimatum.deadline = 90.0
	sim.rivals.ultimatums.append(ultimatum)
	var panel := DecisionCards.new()
	panel.show_decisions(sim)
	var due: Label = panel.cards[0].get_meta("due")
	var before := due.text
	sim.now += 10.0
	panel.show_decisions(sim)
	_check(due.text != before and is_same(due, panel.cards[0].get_meta("due")),
			"an ultimatum's days left count down (%s, then %s)" % [before, due.text])
	# Every other card about a rival carries its emblem too.
	var motion := War.Motion.new()
	motion.rival = rival
	motion.deadline = 60.0
	sim.war.motions.append(motion)
	var truce := War.Armistice.new()
	truce.rival = rival
	truce.deadline = 60.0
	sim.war.armistices.append(truce)
	var crossing := Credibility.Crossing.new()
	crossing.rival = rival
	crossing.star = rival.home
	crossing.deadline = 60.0
	sim.credibility.crossings.append(crossing)
	var envoy := Diplomacy.Envoy.new()
	envoy.rival = rival
	envoy.border = rival.home
	sim.diplomacy.envoys.append(envoy)
	var treaty := Diplomacy.Treaty.new()
	treaty.rival = rival
	var sighting := Diplomacy.Sighting.new()
	sighting.star = rival.home
	sighting.heard = 0.0
	treaty.sightings.append(sighting)
	sim.diplomacy.treaties.append(treaty)
	panel.show_decisions(sim)
	var emblems := panel.find_children("*", "TextureRect", true, false).filter(func(n: Node) -> bool:
		return n is Emblem and n.self_modulate == Rivals.color(rival))
	_check(panel.cards.size() == 6 and emblems.size() == 6,
			"every card about a rival has its emblem (%d of %d)" % [emblems.size(), panel.cards.size()])
	_check(_icon_of(panel) == "", "and no icon beside it")
	panel.clear()
	panel._add_card(null, "ELECTION CAMPAIGN", "", "", [], ConsoleTheme.FRIENDLY, "", "Election")
	_check(_icon_of(panel) == "Election", "an election campaign has an icon")
	panel.free()


func _test_rooms() -> void:
	_check(CouncilRoom.PAINTINGS.size() == Government.REGIME_NAMES.size(), "every kind of government has a council room")
	for regime in Government.REGIME_NAMES.size():
		var sim := Simulation.new(1977, "Middle", true, false, regime)
		var screen := CouncilScreen.new()
		screen.show_council(sim)
		_check(sim.government.regime() == regime and screen._room.texture == CouncilRoom.PAINTINGS[regime],
				"the council of the %s meets in its own room" % Government.REGIME_NAMES[regime])
		var path: String = Emblem.path_for(Government.REGIME_NAMES[regime].replace(" ", "_"))
		var tone: Color = screen._room.material.get_shader_parameter("middle")
		_check((tone.r > tone.b) == (regime == Government.Regime.MARTIAL_HEGEMONY)
				and (regime != Government.Regime.REPUBLIC or tone == CouncilRoom.TONES["middle"][1]),
				"lit red under a Hegemony, and the plain blue under a Republic")
		_check(screen._emblem.texture != null and screen._emblem.texture.resource_path == path, "under its own emblem")
		screen.free()


# The readiness report is briefed in the council's room, which hides the map.
func _test_readiness_room() -> void:
	for regime: Government.Regime in [Government.Regime.MARTIAL_HEGEMONY, Government.Regime.CONCORD]:
		var sim := Simulation.new(1977, "Middle", true, false, regime)
		while not sim.readiness.draft():
			sim.advance(1.0, false)
		var screen := ReadinessScreen.new()
		var council := CouncilScreen.new()
		screen.open(sim, sim.readiness.draft())
		council.show_council(sim)
		_check(screen._room.texture == CouncilRoom.PAINTINGS[sim.government.regime()] and screen._room.get_index() == 0,
				"the report lies over the council's room")
		for tone in CouncilRoom.TONES:
			_check(screen._room.material.get_shader_parameter(tone) == council._room.material.get_shader_parameter(tone),
					"lit as it is for the council")
		screen.free()
		council.free()


# The pips come after the word, so they start at one place whatever its length.
func _test_liking_lines_up() -> void:
	var sim := Simulation.new(1977, "Middle")
	for i in sim.government.councillors.size():
		sim.government.councillors[i].relationship = 10.0 + 20.0 * (i % 5)
	var screen := CouncilScreen.new()
	root.add_child(screen)
	screen.open(sim)
	await process_frame
	await process_frame
	var starts := {}
	var words := {}
	for pips: Pips in screen._members.find_children("Liking", "", true, false):
		starts[roundi(pips.global_position.x)] = true
		var word: Label = pips.get_parent().get_child(pips.get_index() - 1)
		words[word.text] = true
	_check(starts.size() == 1 and words.size() > 2 and words.keys().all(func(w: String) -> bool: return w in Councillor.BAND_NAMES),
			"pips line up after words of any length: %s %s" % [starts.keys(), words.keys()])
	screen.queue_free()
	await process_frame


# After a review, each councillor's row says how they voted.
func _test_council_votes() -> void:
	var sim := Simulation.new(1977, "Middle")
	var screen := CouncilScreen.new()
	screen.show_council(sim)
	_check(screen._members.find_children("Voted", "Label", true, false).is_empty(), "nobody has voted at the first briefing")
	var review := Review.new()
	for i in sim.government.councillors.size():
		review.votes.append(i % Review.GRADES.size())
	sim.government.reviews.append(review)
	screen.show_council(sim)
	for i in sim.government.councillors.size():
		var voted: Array[Node] = screen._members.get_child(i).find_children("Voted", "Label", true, false)
		_check(voted.size() == 1 and voted[0].text == Review.GRADES[review.votes[i]], "councillor %d's row shows their vote" % i)
	screen.free()


func _test_council_seats() -> void:
	_check(Government.seats_for(0.0) == 7 and Government.seats_for(-40.0) == 7, "a full council down to -40")
	_check(Government.seats_for(-60.0) == 5 and Government.seats_for(-80.0) == 3
			and Government.seats_for(-100.0) == 1, "then a seat fewer for each 10 points, down to one")

	var start := Simulation.new(42, "Middle", true, false, Government.Regime.MARTIAL_HEGEMONY)
	var gov := start.government
	_check(gov.councillors.size() == 3, "a Martial Hegemony starts with three seats")
	_check(gov.seats(Councillor.Faction.DOVES) == 0 and gov.seats(Councillor.Faction.HAWKS) >= 2,
			"held by the Hawks, with no Doves")
	_check(_reports_with(start, "abolishes") == 0, "without reports")
	_check(not gov.mandates.any(func(m: Mandate) -> bool: return m.sponsor() == Councillor.Faction.DOVES),
			"and no one asks for Dove mandates")

	var sim := Simulation.new(42, "Middle")
	gov = sim.government
	gov.alignment = -80.0
	gov.fit_council(sim, 400)
	_check(gov.councillors.size() == 3 and _reports_with(sim, "abolishes a council seat") == 4,
			"each seat abolished is reported")
	_check(gov.seats(Councillor.Faction.DOVES) == 0 and _reports_with(sim, "no longer sit on the council") >= 1,
			"the Doves' seats go first")
	_check(not gov.mandates.any(func(m: Mandate) -> bool: return m.sponsor() == Councillor.Faction.DOVES),
			"and their mandates are withdrawn")
	_check(gov.seats(Councillor.Faction.HAWKS) == 2 and gov.seats(Councillor.Faction.INDUSTRIALISTS) == 1,
			"then the larger faction's, so an Industrialist stays")
	gov.alignment = -100.0
	gov.fit_council(sim, 800)
	_check(gov.councillors.size() == 1 and gov.seats(Councillor.Faction.HAWKS) == 1, "the last seat is a Hawk's")
	gov.alignment = 0.0
	gov.fit_council(sim, 1200)
	_check(gov.councillors.size() == Government.SEATS and _reports_with(sim, "restores a council seat") == 6,
			"seats come back as the state moves away from Force")
	for faction: Councillor.Faction in Councillor.Faction.values():
		_check(gov.seats(faction) >= 2, "%ss get seats back" % Councillor.FACTION_NAMES[faction])


# A review of the fleet, a readiness standard, a squadron drill and a red line.
func _test_hawk_mandates() -> void:
	var sim := Simulation.new(42, "Middle")
	var gov := sim.government
	var at_sol := Mandate.frigates_at_sol(sim)
	_add_ship(sim, "frigate")
	_add_ship(sim, "frigate")
	_check(Mandate.frigates_at_sol(sim) == at_sol + 2, "frigates in orbit at Sol are counted")
	var review := Mandate.new(Mandate.Kind.FLEET_REVIEW, -1, at_sol + 2)
	review.due_day = 200.0
	review.start(sim)
	sim.now = 150.0
	review.check(sim, false)
	_check(review.state == Mandate.State.OPEN, "a review of the fleet waits for its day")
	sim.now = 200.0
	review.check(sim, false)
	_check(review.state == Mandate.State.MET, "and is met if enough frigates are at Sol on the day")
	var short := Mandate.new(Mandate.Kind.FLEET_REVIEW, -1, at_sol + 3)
	short.due_day = 200.0
	short.check(sim, false)
	_check(short.state == Mandate.State.FAILED, "or failed if too few are")
	_check(review.describe(sim).contains("Day 200"), "it names the day")
	_check(gov._days_to_gather(sim, 2) == 0.0, "frigates at Sol need no time to gather")
	var far := _add_ship(sim, "frigate")
	var distant: StarSystem = sim.stars.filter(func(s: StarSystem) -> bool:
		return sim.hops[s.id] >= 4 and sim.hops[s.id] < Simulation.UNREACHABLE)[0]
	far.track.legs[0] = Leg.stay(distant.id, 0.0, 0.0, Leg.FOREVER)
	_check(gov._days_to_gather(sim, Mandate.frigates(sim)) == gov._trip_days(sim, distant),
			"one far away takes the courier out and the trip back")
	far.gone = true

	# Offered every two years, every year under a Martial Hegemony.
	gov.mandates.clear()
	gov._just_settled.clear()
	var kinds := func(year: int) -> Array:
		return gov._options(sim, year).map(func(o: Array) -> Mandate.Kind: return o[0].kind)
	_check(kinds.call(2).has(Mandate.Kind.FLEET_REVIEW), "the Hawks may ask for a review of the fleet")
	gov._last_fleet_review = 2
	_check(not kinds.call(3).has(Mandate.Kind.FLEET_REVIEW), "but not the year after one")
	gov.alignment = -80.0
	_check(kinds.call(3).has(Mandate.Kind.FLEET_REVIEW), "unless the state is a Martial Hegemony")
	gov.alignment = 0.0
	_check(kinds.call(2).has(Mandate.Kind.DRILL) == (Mandate.frigates(sim) >= Combat.SQUADRON_SIZE),
			"a drill once there are three frigates")

	# A readiness standard: two reports in a row, as reported.
	var ready := Mandate.new(Mandate.Kind.READINESS)
	ready.start(sim)
	gov.mandates.append(ready)
	var frigate := _add_ship(sim, "frigate")
	var report_with := func(rating: int, day: int) -> Readiness.Report:
		var report := Readiness.Report.new()
		report.day = day
		for ship in sim.ships:
			if ship.role == "frigate":
				var entry := Readiness.Entry.new()
				entry.ship = ship.id
				entry.staff = Readiness.Rating.new()
				entry.reported = rating if ship == frigate else 1
				report.entries.append(entry)
		return report
	_check(gov._has_unready_frigate(sim, report_with.call(4, 210)), "a frigate rated C4 is a reason to ask")
	_check(not gov._has_unready_frigate(sim, report_with.call(5, 210)), "one in the yard is not")
	gov.report_approved(sim, report_with.call(3, 300))
	ready.check(sim, false)
	_check(ready.in_a_row == 1 and ready.state == Mandate.State.OPEN, "one report rating every frigate C3 counts")
	gov.report_approved(sim, report_with.call(4, 390))
	_check(ready.in_a_row == 0, "a frigate rated C4 starts the count again")
	gov.report_approved(sim, report_with.call(5, 480))
	gov.report_approved(sim, report_with.call(2, 570))
	ready.check(sim, false)
	_check(ready.state == Mandate.State.MET, "two in a row meet it")
	var shaded := Mandate.new(Mandate.Kind.READINESS)
	shaded.start(sim)
	shaded.in_a_row = 1
	sim.readiness._misreports.append(sim.now + 1.0)
	sim.now += 2.0
	shaded.check(sim, false)
	_check(shaded.state == Mandate.State.FAILED, "misreporting found out fails it")

	# A drill: the same three frigates formed together.
	sim = Simulation.new(7, "Middle")
	var head := _frigate_with(sim, Officer.Rank.CAPTAIN)
	var second := _frigate_with(sim, Officer.Rank.COMMANDER)
	var third := _frigate_with(sim, Officer.Rank.COMMANDER)
	var drill := Mandate.new(Mandate.Kind.DRILL, -1, 120.0)
	drill.tick(sim, 5.0)
	_check(drill.days_done == 0.0 and drill.members.is_empty(), "no days without a squadron")
	sim.combat.join(sim, second, head)
	sim.combat.join(sim, third, head)
	for i in 4:
		drill.tick(sim, 5.0)
	_check(drill.days_done == 20.0 and drill.members.size() == 3, "days count while the squadron holds together")
	sim.combat.join(sim, third, null)
	drill.tick(sim, 5.0)
	_check(drill.days_done == 0.0 and drill.members.is_empty(), "a ship leaving starts the count again")
	sim.combat.join(sim, third, head)
	for i in 24:
		drill.tick(sim, 5.0)
	drill.check(sim, false)
	_check(drill.state == Mandate.State.MET, "120 days together meet it")
	_check(drill.describe(sim).contains("squadron"), "it says what to form")

	# A red line: drawn within 60 days and held.
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	sim = pair[0]
	var rival: Rival = pair[1]
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	sim.stars[star].outpost_known = true
	sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var line := Mandate.new(Mandate.Kind.RED_LINE, star)
	line.rival_id = rival.id
	line.due_day = sim.now + Mandate.RED_LINE_DAYS
	line.start(sim)
	var late := Mandate.new(Mandate.Kind.RED_LINE, star)
	late.due_day = line.due_day
	late.start(sim)
	sim.now += 30.0
	line.check(sim, false)
	_check(line.state == Mandate.State.OPEN and not line.drawn, "there is time to draw the line")
	var undrawn := Mandate.new(Mandate.Kind.RED_LINE, star)
	undrawn.due_day = sim.now - 1.0
	undrawn.check(sim, false)
	_check(undrawn.state == Mandate.State.FAILED, "a line not drawn in time fails it")
	sim.credibility.declare(sim, star)
	line.check(sim, false)
	_check(line.drawn and line.state == Mandate.State.OPEN, "the line is drawn")
	line.check(sim, true)
	_check(line.state == Mandate.State.MET, "and held until the review")
	late.check(sim, false)
	sim.credibility.withdraw(sim, sim.credibility.line_at(star))
	late.check(sim, false)
	_check(late.state == Mandate.State.FAILED, "so does withdrawing it")


# A forward shipyard at a Colony-stage world builds some ships there and repairs at full speed.
func _test_forward_shipyards() -> void:
	var sim := _with_colonies(1)
	var eco := sim.economy
	var colony := eco.colonies[0]
	var here := colony.star.id
	eco.funds = 40.0
	_check(not eco.can_build_shipyard(sim, here), "an outpost can't have a shipyard")
	colony.population = Colony.STAGE_POPULATION[Colony.Stage.COLONY]
	sim.advance(colony.news_delay + 30.0, false)
	eco.funds = 40.0
	_check(eco.can_build_shipyard(sim, here), "a Colony-stage world can")
	var upkeep := eco.holding_upkeep(colony)
	var basing := Mandate.new(Mandate.Kind.BASING, here)
	basing.start(sim)
	eco.build_shipyard(sim, here)
	_check_near(eco.funds, 40.0 - Economy.SHIPYARD_COST, "it costs 12 from the building funds")
	_check_near(eco.this_year().shipyards, Economy.SHIPYARD_COST, "and the ledger shows it")
	_check_near(eco.holding_upkeep(colony), upkeep + Economy.SHIPYARD_UPKEEP, "it adds 1 a year to upkeep")
	_check(not eco.can_build_shipyard(sim, here), "one to a colony")
	_check(not eco.can_build_at(sim, "frigate", here), "it builds nothing until it is open")
	var yard: Economy.Shipyard = eco.shipyards[here]
	_check(yard.ready_day == yard.begun + Economy.SHIPYARD_DAYS, "it takes a year")
	sim.advance(yard.ready_day - sim.now + 1.0, false)
	_check(eco.shipyard_at(here, sim.now) != null and eco.known_shipyard(sim, here) == null,
			"once open, headquarters hears of it by courier")
	basing.check(sim, false)
	_check(basing.state == Mandate.State.OPEN, "so the Hawks' mandate waits for the news")
	sim.advance(sim.courier_delay(here, 0.0) + 2.0, false)
	basing.check(sim, false)
	_check(basing.state == Mandate.State.MET, "and is met when it comes")
	eco.funds = 40.0
	_check(eco.can_build_at(sim, "frigate", here) and eco.can_build_at(sim, "envoy", here), "it builds frigates and envoy ships")
	_check(not eco.can_build_at(sim, "colony", here) and not eco.can_build_at(sim, "survey", here),
			"but not colony or survey ships")
	var probe := Ship.new(999, "probe", "frigate")
	_check_near(eco.repair_rate(probe, here),
			Ship.FULL_HULL / (Economy.SHIP_TYPES["frigate"].days * Economy.REPAIR_TIME_SHARE) * Economy.SHIPYARD_REPAIR_SPEED,
			"it repairs at Sol's full speed")
	var ships := sim.ships.size()
	eco.build_at(sim, "frigate", here)
	var order: Economy.Construction = eco.construction.back()
	_check(order.yard == here and order.days == ceili(eco.build_days("frigate") / Economy.FORWARD_BUILD_SPEED),
			"a frigate takes a third longer there")
	sim.advance(order.days + 2.0, false)
	var built: Ship = sim.ships.back()
	_check(sim.ships.size() == ships + 1 and eco.system_of(built, sim.now) == here, "and is launched at the shipyard")
	_check(Roster.can_crew(sim, built) and not Roster.is_open(sim, built), "where it can take a captain")
	eco.cede_colony(sim, colony)
	_check(not eco.shipyards.has(here), "a shipyard is lost with its colony")


# A hostile rival's warships raid a forward shipyard with no frigate on guard.
func _test_shipyard_raids() -> void:
	var pair := _lone_rival(Rival.Intention.HOSTILE)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var eco := sim.economy
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	eco.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var yard := Economy.Shipyard.new()
	yard.star = star
	yard.ready_day = 50
	eco.shipyards[star] = yard
	_check(sim.rivals.shipyard_target(sim, rival, 10) < 0, "a shipyard still being built is not a target")
	yard.ready_day = 0
	_check(sim.rivals.shipyard_target(sim, rival, 1) == star, "a hostile rival goes for a working shipyard in reach")
	var jumps := rival.reach[star]
	rival.reach[star] = 4
	_check(sim.rivals.shipyard_target(sim, rival, 1) == star, "as far as 4 jumps from its space")
	rival.reach[star] = 5
	_check(sim.rivals.shipyard_target(sim, rival, 1) < 0, "but no farther")
	rival.reach[star] = jumps
	rival.intention = Rival.Intention.EXPANSIONIST
	_check(sim.rivals.shipyard_target(sim, rival, 1) < 0, "others leave it alone")
	var detachment := _station(rival, star, Rival.Mission.CLASH, 2)
	sim.rivals._on_station(sim, detachment, 1)
	_check(yard.raids == 0, "even when they attack the colony")
	rival.intention = Rival.Intention.HOSTILE

	var order := Economy.Construction.new()
	order.role = "frigate"
	order.ship_name = "Forward"
	order.yard = star
	order.days = 100
	order.ready_day = 100
	eco.construction.append(order)
	var docked := _add_ship(sim, "cargo")
	docked.track.legs.assign([Leg.stay(star, 0.0, 0.0, Leg.FOREVER)])
	var guard := _armed(sim, star)
	detachment = _station(rival, star, Rival.Mission.CLASH, 2)
	detachment.raided = false
	sim.rivals._on_station(sim, detachment, 2)
	_check(yard.raids == 0 and detachment.fought == 2, "a frigate on guard is fought instead, and the shipyard is safe")
	_place(guard, 0)
	docked.hull = Ship.FULL_HULL
	detachment = _station(rival, star, Rival.Mission.CLASH, 2)
	detachment.raided = false
	sim.rivals._on_station(sim, detachment, 3)
	_check(yard.raids == 1 and yard.is_ready(3) and not yard.is_working(4) and yard.is_working(3 + Economy.RAID_CLOSES_DAYS),
			"with no guard the raid shuts it for 90 days")
	_check_near(docked.hull, Ship.FULL_HULL * (1.0 - Economy.RAID_DAMAGE), "and damages ships docked there")
	_check(sim.rivals.shipyard_target(sim, rival, 4) < 0, "a shut shipyard is no longer a target")
	_check(order.ready_day == 100 and order.unheard == Economy.RAID_CLOSES_DAYS and yard.known_closed_until == 0
			and docked.known_hull == Ship.FULL_HULL, "headquarters doesn't know yet")
	var report: Simulation.Report = null
	for sent in sim._reports:
		if sent.text.contains("They wrecked the forward shipyard"):
			report = sent
	_check(report != null and not report.on_arrival.is_empty(), "word of it goes by courier")
	for effect in report.on_arrival:
		effect.call()
	_check(order.ready_day == 190 and order.days == 190 and order.unheard == 0 and yard.known_closed_until == 93
			and is_equal_approx(docked.known_hull, docked.hull), "and then the dates slip")
	eco.funds = 40.0
	_check(not eco.can_build_at(sim, "frigate", star), "nothing can be ordered at a shut shipyard")
	eco._finish_construction(sim, 189)
	_check(eco.construction.has(order), "the ship in the yard is late")
	eco._finish_construction(sim, 190)
	_check(not eco.construction.has(order), "by the days lost")


# An opportunist's do too, but only where it has seen no frigate keep watch.
func _test_opportunist_shipyard_raids() -> void:
	var pair := _lone_rival(Rival.Intention.OPPORTUNIST)
	var sim: Simulation = pair[0]
	var rival: Rival = pair[1]
	var eco := sim.economy
	var star := _near_rival(sim, rival, 2)
	sim.stars[star].outpost = true
	eco.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	var yard := Economy.Shipyard.new()
	yard.star = star
	eco.shipyards[star] = yard
	_check(sim.rivals.shipyard_target(sim, rival, 1) == star, "an opportunist goes for a shipyard with no frigate on guard")
	var detachment := _station(rival, star, Rival.Mission.CLASH, 2)
	detachment.raided = false
	sim.rivals._on_station(sim, detachment, 1)
	_check(yard.raids == 1 and not yard.is_working(2), "and its raid shuts it")
	yard.closed_until = 0
	_armed(sim, star)
	for day in range(1, 400):
		sim.watch.record(sim, day)
	_check(not Rivals.is_unguarded(sim, star) and sim.rivals.shipyard_target(sim, rival, 1) < 0,
			"but it leaves one alone where it has seen a frigate keep watch")
	rival.intention = Rival.Intention.HOSTILE
	_check(sim.rivals.shipyard_target(sim, rival, 1) == star, "which doesn't put off a hostile rival")


func _test_regime_rules() -> void:
	var republic := Simulation.new(42, "Middle")
	var hegemony := Simulation.new(42, "Middle", true, false, Government.Regime.MARTIAL_HEGEMONY)
	var commonwealth := Simulation.new(42, "Middle", true, false, Government.Regime.COMMONWEALTH)
	var concord := Simulation.new(42, "Middle", true, false, Government.Regime.CONCORD)
	_check_near(hegemony.economy.cost("frigate"), 4.5, "a Hegemony builds frigates for a quarter less")
	_check_near(republic.economy.cost("frigate"), 6.0, "a Republic pays full price")
	_check_near(hegemony.economy.cost("survey"), 3.0, "and the discount is for warships only")
	_check(concord.economy.build_days("frigate") == 150, "a Concord is slow to arm")
	concord.economy.funds = 50.0
	concord.economy.build(concord, "frigate", 10.0)
	var order: Economy.Construction = concord.economy.construction.back()
	_check(order.ready_day == 160 and is_equal_approx(order.progress(85.0), 0.5), "and its yards take the longer time")

	# Rivals fear a Hegemony.
	var rival: Rival = hegemony.rivals.list[0]
	var was := rival.credibility
	hegemony.credibility.change(hegemony, rival, 10.0, 10.0, "test")
	_check_near(rival.credibility, was + 15.0, "under a Hegemony what the Admiral does counts half again")
	was = rival.credibility
	hegemony.credibility.change(hegemony, rival, -10.0, 10.0, "test")
	_check_near(rival.credibility, was - 10.0, "but failures count the same")

	# A Commonwealth needs five votes for a war the rival didn't start.
	var target: Rival = commonwealth.rivals.list[0]
	_check(RegimeRules.war_votes(commonwealth.government.regime(), target, 100.0) == 5, "a Commonwealth needs 5 votes")
	_check(RegimeRules.war_votes(republic.government.regime(), republic.rivals.list[0], 100.0) == 0, "a Republic a majority")
	commonwealth.credibility.heard_of(commonwealth, target, Credibility.Kind.RAID, target.home, 90.0)
	_check(RegimeRules.war_votes(commonwealth.government.regime(), target, 100.0) == 0, "unless the rival struck first")
	_check(RegimeRules.war_votes(commonwealth.government.regime(), target, 90.0 + 400.0) == 5, "within the past year")
	var motion := commonwealth.war.raise(commonwealth, target, "for a test", 600.0)
	motion.outlook = War.Outlook.CAN_WIN
	commonwealth.government.confidence = 50.0
	commonwealth.war.vote(commonwealth, motion, 610.0)
	_check(motion.passed == (motion.yes >= 5), "the vote counts five, not a majority")

	# A Concord's inquiry.
	var foe: Rival = concord.rivals.list[0]
	_shaded_assessment(concord, foe, Intel.Level.SEVERE, Intel.Level.SEVERE, 0)
	concord.credibility.heard_of(concord, foe, Credibility.Kind.RAID, foe.home, 395.0)
	var war := concord.war.raise(concord, foe, "for a test", 400.0)
	war.outlook = War.Outlook.CAN_WIN
	concord.government.confidence = 80.0
	concord.war.vote(concord, war, 410.0)
	if war.passed:
		_check(_reports_with(concord, "INQUIRY") == 1, "a Concord opens an inquiry into a war")

	# A Hegemony keeps diplomacy closed and purges quickly.
	_check(not RegimeRules.CONTACT_OPEN[hegemony.government.regime()], "a Hegemony's Doves don't ask for contact")
	_check(RegimeRules.FAILING_REVIEWS[hegemony.government.regime()] == 1, "and one failing review on probation ends a command")
	hegemony.government.confidence = 27.0
	republic.government.confidence = 27.0
	_check(hegemony.government.on_probation() and not republic.government.on_probation(),
			"a Hegemony puts the Admiral on probation sooner")
	var restless: Colony = hegemony.economy.colonies[0] if not hegemony.economy.colonies.is_empty() else null
	if restless:
		restless.unrest = 0.0
		hegemony.economy._run_colony(hegemony, restless, 10)
		_check(restless.unrest > 0.0, "a Hegemony's colonies are never quiet")

	# A war voted down leans toward Diplomacy once a year, whichever rival.
	var drift := republic.government.drift
	var before := drift.pending()
	drift.voted_down(republic.rivals.list[0], 1000.0)
	drift.voted_down(republic.rivals.list[-1], 1010.0)
	_check_near(drift.pending(), before + RegimeDrift.WAR_VOTED_DOWN, "a war voted down counts once a year")

	# Crossing into a regime changes the economy's rules too.
	republic.government.alignment = -15.0
	republic.government.drift.shift(-10.0, 300.0, "test")
	republic.government.drift.apply(republic, 365)
	_check(republic.government.regime() == Government.Regime.EXPANSIONIST_STATE and is_equal_approx(republic.economy.cost("frigate"), 5.4),
			"an Expansionist State builds frigates for a tenth less")


# ---------- Saved games ----------

const NO_BOT := """extends "res://tools/balance.gd"
func _init() -> void:
	pass
"""


# One of the balance tool's commanders, without the games it plays by itself.
func _bot() -> SceneTree:
	var script := GDScript.new()
	script.source_code = NO_BOT
	script.reload()
	return script.new()


func _bot_plays(bot: SceneTree, sim: Simulation, days: int, style: String) -> void:
	for step in days / 5:
		sim.advance(5.0, false)
		if sim.readiness.draft():
			sim.readiness.approve(sim)
		bot._command(sim, style)


# Every list and dictionary in a game that two variables share. A saved game would part them.
func _shared_lists(sim: Simulation) -> Array[String]:
	var writer := SaveGame.Writer.new()
	writer.pack(sim)
	var seen := {}
	var shared: Array[String] = []
	for object in writer._found:
		for field: StringName in SaveGame.fields(object.get_script()):
			_note_list(object.get(field), "%s.%s" % [SaveGame._name_of(object.get_script()), field], seen, shared)
	return shared


func _note_list(value: Variant, where: String, seen: Dictionary, shared: Array[String]) -> void:
	if not (value is Array or value is Dictionary) or value.is_read_only():
		return
	var alike: Array = seen.get_or_add(hash(value), [])
	for other: Array in alike:
		if is_same(other[0], value):
			shared.append("%s and %s" % [other[1], where])
			return
	alike.append([value, where])
	for item: Variant in value if value is Array else value.keys() + value.values():
		_note_list(item, where, seen, shared)


# The first difference between two games, or "". It walks both by itself rather than trust what
# SaveGame writes. Objects have to match one to one, so that what was shared still is.
func _difference(a: Object, b: Object) -> String:
	var partner := {a: b}
	var taken := {b: true}
	var queue: Array[Object] = [a]
	var i := 0
	while i < queue.size():
		var one := queue[i]
		i += 1
		var other: Object = partner[one]
		for property in one.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not property.name.ends_with("_cache"):
				var where := "%s.%s" % [SaveGame._name_of(one.get_script()), property.name]
				var found := _value_difference(one.get(property.name), other.get(property.name), where, partner, taken, queue)
				if found:
					return found
	return ""


func _value_difference(a: Variant, b: Variant, where: String, partner: Dictionary, taken: Dictionary, queue: Array[Object]) -> String:
	if a == null and b == null:
		return ""
	if typeof(a) != typeof(b):
		return "%s: %s and %s" % [where, a, b]
	if a is Object:
		if partner.has(a):
			return "" if partner[a] == b else "%s: another object" % where
		if taken.has(b) or a.get_script() != b.get_script():
			return "%s: another object" % where
		partner[a] = b
		taken[b] = true
		queue.append(a)
		return ""
	if a is Callable:
		if a.get_method() != b.get_method():
			return "%s: %s and %s" % [where, a, b]
		return _value_difference([a.get_object()] + a.get_bound_arguments(), [b.get_object()] + b.get_bound_arguments(),
				where, partner, taken, queue)
	if a is Array:
		if a.size() != b.size() or not a.is_same_typed(b):
			return "%s: lists of %d and %d" % [where, a.size(), b.size()]
		for i in a.size():
			var found := _value_difference(a[i], b[i], "%s[%d]" % [where, i], partner, taken, queue)
			if found:
				return found
		return ""
	if a is Dictionary:
		if a.size() != b.size() or not a.is_same_typed(b):
			return "%s: dictionaries of %d and %d" % [where, a.size(), b.size()]
		return _value_difference(a.keys() + a.values(), b.keys() + b.values(), where + "{}", partner, taken, queue)
	return "" if is_same(a, b) or a is float and is_nan(a) and is_nan(b) or not a is float and a == b else "%s: %s and %s" % [where, a, b]


# Saves and loads a game, compares the two, lets both go on, and compares them again.
func _check_saved(sim: Simulation, what: String, days := 380, style := "") -> Simulation:
	_check(_shared_lists(sim).is_empty(), "%s: no two variables share a list: %s" % [what, _shared_lists(sim).slice(0, 3)])
	var error := SaveGame.save(sim, SaveGame.Kind.QUICK, what)
	_check(error == "", "%s: it saves: %s" % [what, error])
	var loaded := SaveGame.open(SaveGame.quick_save().path)
	_check(loaded.sim != null, "%s: it loads: %s" % [what, loaded.error])
	if loaded.sim == null:
		return null
	_check_near(_difference(sim, loaded.sim), "", "%s: nothing differs" % what)
	for game: Simulation in [sim, loaded.sim]:
		var bot := _bot() if style else null
		for step in days / 5:
			if bot:
				_bot_plays(bot, game, 5, style)
			else:
				game.advance(5.0, false)
				if game.readiness.draft():
					game.readiness.approve(game)
		if bot:
			bot.free()
	_check_near(_difference(sim, loaded.sim), "", "%s: nor after %d days more" % [what, days])
	_check(sim.log_entries.size() == loaded.sim.log_entries.size() and sim.log_entries[0].text == loaded.sim.log_entries[0].text
			and sim.now == loaded.sim.now, "%s: the log goes on the same" % what)
	return loaded.sim


func _clear_saves() -> void:
	for file in DirAccess.get_files_at(SaveGame.folder) if DirAccess.dir_exists_absolute(SaveGame.folder) else PackedStringArray():
		DirAccess.remove_absolute(SaveGame.folder.path_join(file))
	DirAccess.remove_absolute(SaveGame.folder)


# Games the bots have played, in each era and under several governments.
func _test_saves_of_played_games() -> void:
	_check(not SaveGame.folder.begins_with("user://"), "tests keep their saves away from the player's")
	_check(not GroupedList.settings_path().begins_with("user://"), "and don't go by the player's choices for lists")
	for game: Array in [
			[1977, "Early", Government.Regime.REPUBLIC, "dutiful", 5], [42, "Middle", Government.Regime.REPUBLIC, "group", 6],
			[7, "Late", 0, "patrol", 4], [99, "Middle", 4, "convoy", 4], [5150, "Late", 1, "hunter", 5]]:
		var sim := Simulation.new(game[0], game[1], true, false, game[2])
		sim.vary_luck(game[0] * 977)
		var bot := _bot()
		_bot_plays(bot, sim, game[4] * 365 + 40, game[3])
		bot.free()
		# Part of a step is still to come.
		sim.advance(0.04, false)
		_check_saved(sim, "seed %d, %s" % [game[0], game[1]], 380, game[3])
	_clear_saves()


# Everything that is rare in play, caught halfway.
func _test_saves_of_busy_games() -> void:
	# A group away from Sol, with a frigate leaving it and the courier on its way.
	var sim := _with_clan(2)
	var head := _frigate_with(sim, Officer.Rank.CAPTAIN)
	var mate := _frigate_with(sim, Officer.Rank.CAPTAIN)
	var third := _frigate_with(sim, Officer.Rank.COMMANDER)
	sim.combat.join(sim, mate, head)
	sim.combat.join(sim, third, head)
	sim.order_ship(head, sim.lanes[0][0])
	sim.advance(400.0, false)
	sim.combat.take_out(sim, third)
	sim.order_ship(mate, 0)
	_check(not Combat.departing(sim, head).is_empty() and third.unconfirmed_orders() > 0, "a departure is on its way")
	var loaded := _check_saved(sim, "a group")
	_check(loaded != null and loaded.ships[third.id].leader < 0 and Combat.departing(loaded, loaded.ships[head.id]).is_empty(),
			"and the frigate leaves in the loaded game too")

	# A battle fought, its report still on its way.
	sim = _with_clan(2)
	for ship: Ship in [_frigate_with(sim, Officer.Rank.CAPTAIN), _frigate_with(sim, Officer.Rank.CAPTAIN)]:
		sim.set_stance(ship, Ship.Posture.AGGRESSIVE, Ship.Withdraw.NEVER)
		sim.order_ship(ship, sim.lanes[0][0])
	while sim.now < 400.0 and not sim._reports.any(func(r: Simulation.Report) -> bool: return r.battle != null):
		sim.advance(1.0, false)
	_check(sim.combat.battles.is_empty() and sim.now < 400.0, "headquarters hasn't heard of the battle")
	loaded = _check_saved(sim, "a battle")
	_check(loaded != null and not loaded.combat.battles.is_empty(), "the loaded game does")

	# A colony cut off by a rival's warships.
	var refused := _refused_colony(Rival.Intention.HOSTILE, Colony.Stage.SETTLEMENT)
	sim = refused[0]
	sim.rivals.blockades.sail(sim, refused[1], 10)
	var blockade := sim.rivals.blockades.list[0]
	var day := roundi(blockade.begins) + 5
	_run_blockade(sim, 10, day)
	sim._tick = roundi(day / Simulation.TICK_DAYS)
	sim._last_detection_day = day
	_check(sim.rivals.blockades.at(refused[2]) == blockade, "a blockade is on")
	_check_saved(sim, "a blockade")

	# An uprising of each kind of ending, with the news of it still to come.
	for ending in 5:
		var trio := _revolt(Separatism.Demand.PROTECTION)
		sim = trio[0]
		var uprising: Uprisings.Uprising = trio[2]
		match ending:
			0: sim.uprisings._crush(sim, uprising, sim.ships[2], 70)
			1: sim.uprisings._settle_charter(sim, uprising, 70)
			2: sim.uprisings._kept_promise(sim, uprising, 70)
			3: sim.independence.declare(sim, uprising, 70)
			4: sim.uprisings.rise(sim, trio[1], 70)
		_check(sim._reports.any(func(r: Simulation.Report) -> bool: return not r.on_arrival.is_empty()), "news %d is on its way" % ending)
		_check_saved(sim, "an uprising, %d" % ending)

	# A treaty the fleet has broken, a rival that has broken it, an envoy, and a red line.
	var trio := _treaty_sim(Rival.Intention.EXPANSIONIST)
	sim = trio[0]
	var rival: Rival = trio[1]
	var treaty: Diplomacy.Treaty = trio[2]
	sim.diplomacy.fleet_violated(sim, treaty, 1, "a test")
	sim.diplomacy._maybe_found_wrong(sim, treaty, 1, 2.0)
	sim.credibility.declare(sim, sim.lanes[0][0])
	var envoy := sim.diplomacy.appoint(sim, rival, Diplomacy.border_system(sim, rival))
	sim.diplomacy._complain(sim, envoy, "claim", 1, "a claim")
	envoy.ship = 2
	sim.diplomacy._attack(sim, envoy, 1)
	_check_saved(sim, "a treaty")

	# A war, a blockade and an armistice.
	trio = _war_sim()
	sim = trio[0]
	rival = trio[1]
	sim.war.request_armistice(sim, rival, sim.now)
	if sim.economy.colonies.size() > 0:
		_station(rival, trio[2], Rival.Mission.CLASH, 2)
		sim.rivals._on_station(sim, rival.shadow, 3)
	_check_saved(sim, "a war")

	# A forward shipyard being built, and wrecked, with word of that on its way.
	sim = _with_colonies(2)
	var colony := sim.economy.colonies[0]
	colony.population = Colony.STAGE_POPULATION[Colony.Stage.COLONY]
	sim.advance(colony.news_delay + 30.0, false)
	sim.economy.funds = 60.0
	sim.economy.build_shipyard(sim, colony.star.id)
	_check(sim.economy.shipyards.size() == 1, "a shipyard is building")
	var raid := sim.economy.raid_shipyard(sim, colony.star.id, roundi(sim.now))
	sim.send_report(sim.now + 20.0, "Wrecked.", "hos", true).then(raid[1])
	_check_saved(sim, "a shipyard")

	# Numbers that a text file would lose.
	sim = Simulation.new(5, "Middle")
	sim.government._rival_notes.append([INF, -INF, NAN, 0.1 + 0.2, -0.0, 1 << 62, Vector2(0.1, INF), &"a", "Ž", {7: [1], sim.ships[0]: null}])
	loaded = _check_saved(sim, "numbers", 0)
	_check(loaded.government._rival_notes[-1][9].has(loaded.ships[0]) and loaded.government._rival_notes[-1][5] == 1 << 62,
			"keys that are objects and large numbers survive")
	_clear_saves()


# Fails when a class in sim/ gets a variable that a saved game can't hold: see SaveGame.
func _test_what_saves_can_hold() -> void:
	var classes := SaveGame.classes()
	_check(classes.size() > 80 and classes.has("Simulation.Report"), "every class in sim/ is known")
	for its_name: String in classes:
		var script: GDScript = classes[its_name]
		for method in script.get_script_method_list():
			if method.name == "_init":
				_check(method.default_args.size() == method.args.size(), "%s can be made with no arguments" % its_name)
		for field: StringName in SaveGame.fields(script):
			_check(_can_hold(SaveGame.fields(script)[field], classes), "a saved game can hold %s.%s" % [its_name, field])
	for file in DirAccess.get_files_at("res://sim"):
		if not file.ends_with(".gd") or file == "save_game.gd":
			continue
		var source := FileAccess.get_file_as_string("res://sim/" + file)
		_check(not RegEx.create_from_string("(?m)^\\s*static var ").search(source), "%s has no static variables, which no save would keep" % file)
		_check(not RegEx.create_from_string("\\.then\\(\\s*func\\b").search(source) and not source.contains("on_arrival = "),
				"%s gives reports named functions" % file)
	var bad := GDScript.new()
	bad.source_code = "extends RefCounted\nvar a: Node\nvar b: Image\nvar c: Array[Node] = []\nvar d: Signal\nvar e: RID\nvar f := 1\nvar g: Dictionary[int, Node] = {}\n"
	bad.reload()
	for property in bad.get_script_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			_check(_can_hold(property, classes) == (property.name == "f"), "a variable like %s is caught" % property.name)

	# The checks the other tests lean on do notice.
	var one := Simulation.new(5, "Middle")
	var two := Simulation.new(5, "Middle")
	_check(_difference(one, two) == "" and _shared_lists(one).is_empty(), "two games from one seed are the same")
	two.ships[1].orders = two.ships[0].orders
	_check(not _shared_lists(two).is_empty(), "a shared list is found")
	two.news._rng.next()
	_check_near(_difference(one, two).get_slice(":", 0), "SimRng._state", "and so is luck that has moved on")

	# What no declaration shows is caught when it is saved, and no file is written.
	for thing: Variant in [Image.new(), func() -> void: pass, Callable(self, "_check"), process_frame]:
		var sim := Simulation.new(5, "Middle")
		sim.government._rival_notes.append([thing])
		var writer := SaveGame.Writer.new()
		writer.pack(sim)
		_check(writer.problems.size() == 1 and writer.problems[0].begins_with("Government._rival_notes: "),
				"%s can't be saved, and the message says where it is" % type_string(typeof(thing)))
	_check(not SaveGame.can_keep(func() -> void: pass) and SaveGame.can_keep(Simulation.new(5, "Middle").news.heard_headline.bind(null, "", 0)),
			"nor a function without a name")


func _can_hold(property: Dictionary, classes: Dictionary) -> bool:
	# An inner class shows up only as its base.
	var is_ours := func(its_name: String) -> bool: return its_name == "RefCounted" or classes.has(its_name)
	match property.type:
		TYPE_RID, TYPE_SIGNAL:
			return false
		TYPE_OBJECT:
			return is_ours.call(String(property["class_name"]))
		TYPE_ARRAY, TYPE_DICTIONARY:
			var names := PackedStringArray()
			for type in Variant.Type.TYPE_MAX:
				names.append(type_string(type))
			for held: String in property.hint_string.split(";", false):
				if held in ["RID", "Signal"] or not (names.has(held) or is_ours.call(held) or held.contains(".") or held == "Variant"):
					return false
	return true


# Writes a save whose sum is right, whatever is in it.
func _forge(data: Variant, path: String, about := {}) -> void:
	var says := {"kind": 0, "name": "Forged", "day": 1.0, "era": "Middle", "regime": "Republic", "seed": 1, "saved": 1.0, "view": {}}
	says.merge(about, true)
	DirAccess.make_dir_recursive_absolute(SaveGame.folder)
	SaveGame._write(path, var_to_bytes(says), var_to_bytes(data))


func _test_damaged_saves() -> void:
	var sim := Simulation.new(5, "Middle")
	sim.advance(30.0, false)
	SaveGame.save(sim, SaveGame.Kind.NAMED, "Whole")
	var path := SaveGame.list()[0].path
	var whole := FileAccess.get_file_as_bytes(path)
	var broken := SaveGame.folder.path_join("broken.save")
	var refused := func(bytes: PackedByteArray) -> String:
		FileAccess.open(broken, FileAccess.WRITE).store_buffer(bytes)
		var loaded := SaveGame.open(broken)
		return loaded.error if loaded.sim == null else ""
	for length: int in [0, 5, 11, 14, 40, 60, 200, whole.size() / 2, whole.size() - 1]:
		_check(refused.call(whole.slice(0, length)) == SaveGame.DAMAGED, "a file cut off at %d is refused" % length)
	_check(refused.call(whole + whole.slice(0, 9)) == SaveGame.DAMAGED, "so is one with something added")
	for at in range(0, whole.size(), maxi(1, whole.size() / 60)):
		var changed := whole.duplicate()
		changed[at] ^= 0x55
		_check(refused.call(changed) != "", "a changed byte at %d is noticed" % at)
	var newer := whole.duplicate()
	newer.encode_u32(SaveGame.MAGIC.length(), SaveGame.FORMAT + 1)
	_check(refused.call(newer) == SaveGame.NEWER, "a newer save says that it is newer")
	_check(refused.call("not a save at all".to_utf8_buffer()) == SaveGame.DAMAGED, "another kind of file is refused")
	_check(SaveGame.open(SaveGame.folder.path_join("none.save")).error != "", "a missing file is too")
	_check(refused.call(whole) == "", "and the whole file still opens")
	_clear_saves()


# Files made by somebody who means harm: right sums, wrong contents.
func _test_hostile_saves() -> void:
	var sim := Simulation.new(5, "Middle")
	var path := SaveGame.folder.path_join("forged.save")
	var refused := func(data: Variant) -> bool:
		_forge(data, path)
		var loaded := SaveGame.open(path)
		return loaded.sim == null and loaded.error != ""
	var writer := SaveGame.Writer.new()
	var good: Array = bytes_to_var(writer.pack(sim))
	_check(not refused.call(good), "a forged copy of a real game opens")
	for junk: Variant in [null, 3, "x", {}, [], [[], []], [good[0]], [good[0], []], [good[0], [[0]]], [good[0], [7, 8]], [[["Ship", []]], [[0]]]]:
		_check(refused.call(junk), "refused: %s" % str(junk).left(40))
	for its_class: String in ["Node", "FileAccess", "OS", "SaveGame", "SaveGame.Job", "res://tools/balance.gd", "user://x.gd", "Main", "MapView", ""]:
		var data: Array = good.duplicate(true)
		data[0].append([its_class, []])
		data[1].append([data[0].size() - 1])
		_check(refused.call(data), "a file can't make a “%s”" % its_class)

	# The news queue is where functions are kept.
	var queue: int = good[0][0][1].find(&"_reports") + 1
	var news := writer._found.find(sim.news)
	var report := SaveGame.fields(SaveGame.classes()["Simulation.Report"]).keys()
	var calling := func(id: Variant, method: Variant, arguments: Variant) -> Array:
		var data: Array = good.duplicate(true)
		data[0].append(["Simulation.Report", [&"arrives", &"text", &"type", &"on_arrival"]])
		data[1].append([data[0].size() - 1, 0.0, "x", "rep", [SaveGame.Mark.ARRAY, TYPE_CALLABLE, [[SaveGame.Mark.FUNCTION, id, method, arguments]]]])
		data[1][0][queue] = [SaveGame.Mark.OBJECTS, "Simulation.Report", PackedInt32Array([data[1].size() - 1])]
		return data
	_check(report.has(&"on_arrival") and not refused.call(calling.call(news, "heard_headline", [[SaveGame.Mark.OBJECT, 0], "raid", 0])),
			"a function that headquarters could hear of opens")
	for method: String in ["free", "set_script", "post", "call", "_init", "heard_nothing", "heard_headline.bind", "queue_free", "notification"]:
		_check(refused.call(calling.call(news, method, [])), "but a file can't name “%s”" % method)
	_check(refused.call(calling.call(news, "heard_headline", [])), "nor leave out what a function needs")
	_check(refused.call(calling.call(-1, "heard_headline", [1, 2, 3])) and refused.call(calling.call(1 << 40, "heard_headline", [1, 2, 3]))
			and refused.call(calling.call(news, 5, [])) and refused.call(calling.call(news, "heard_headline", 5)), "nor point nowhere")

	# Values of the wrong kind for the variable they are for.
	var fields: Array = good[0][0][1]
	for bad: Array in [
			[&"now", "x"], [&"now", INF], [&"now", -5.0], [&"stars", 5], [&"stars", [SaveGame.Mark.ARRAY, 0, []]],
			[&"stars", [SaveGame.Mark.OBJECTS, "Ship", PackedInt32Array()]], [&"stars", [SaveGame.Mark.OBJECTS, "StarSystem", PackedInt32Array()]],
			[&"ships", [SaveGame.Mark.OBJECTS, "Ship", PackedInt32Array([0])]], [&"economy", [SaveGame.Mark.OBJECT, news]], [&"economy", null],
			[&"economy", [SaveGame.Mark.OBJECT, 1 << 30]], [&"economy", [SaveGame.Mark.OBJECT, -7]], [&"economy", {}], [&"economy", [99, 1, 2]],
			[&"economy", []], [&"economy", [SaveGame.Mark.DICTIONARY, 0, 0, [1], []]], [&"hops", PackedInt64Array()], [&"_reports", [SaveGame.Mark.ARRAY, 2, ["x"]]]]:
		var data: Array = good.duplicate(true)
		data[1][0][fields.find(bad[0]) + 1] = bad[1]
		_check(refused.call(data), "refused: %s = %s" % [bad[0], str(bad[1]).left(40)])
	var deep: Array = [SaveGame.Mark.ARRAY, 0, []]
	for i in 200:
		deep = [SaveGame.Mark.ARRAY, 0, [deep]]
	var nested: Array = good.duplicate(true)
	nested[1][0][fields.find(&"_reports") + 1] = deep
	_check(refused.call(nested), "lists within lists without end are refused")
	for about: Dictionary in [{"name": 5}, {"day": NAN}, {"view": []}, {"kind": 9}, {"saved": INF}]:
		_forge(good, path, about)
		_check(SaveGame.open(path).error == SaveGame.DAMAGED and SaveGame.read_info(path).error == SaveGame.DAMAGED, "refused: %s" % about)
	_clear_saves()


# A game saved before something was added to the rules, or that has something since taken away.
func _test_saves_with_freighters() -> void:
	var sim := Simulation.new(5, "Middle")
	sim.advance(400.0, false)
	sim.add_log(sim.now, "Freighters wait for a freighter.", "cmd")
	var ship := _ship_of(sim, "cargo")
	var trades: Dictionary = sim.economy.this_year().upkeep.duplicate()
	_check(trades.has("cargo"), "upkeep is noted by role")
	# The same game as it was written before the name changed.
	var old_words := func(value: Variant, again: Callable) -> Variant:
		if value is Array:
			return value.map(func(item: Variant) -> Variant: return again.call(item, again))
		return "freighter" if value is String and value == "cargo" else value
	var data: Array = old_words.call(bytes_to_var(SaveGame.Writer.new().pack(sim)), old_words)
	var path := SaveGame.folder.path_join("freighters.save")
	_forge(data, path)
	var bytes := FileAccess.get_file_as_bytes(path)
	bytes.encode_u32(SaveGame.MAGIC.length(), SaveGame.FREIGHTERS_UNTIL)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()
	var loaded := SaveGame.open(path)
	_check(loaded.sim != null, "a save with freighters opens: %s" % loaded.error)
	if loaded.sim:
		_check(loaded.sim.ships[ship.id].role == "cargo", "they are cargo transports now")
		_check(loaded.sim.economy.this_year().upkeep == trades, "in the accounts too")
		_check(loaded.sim.log_entries.any(func(entry: Variant) -> bool: return entry.text == "Cargo transports wait for a cargo transport."), "and in the log")
		loaded.sim.advance(100.0, false)
		_check(loaded.sim.economy.funds >= 0.0 and loaded.sim.now == 500.0, "and the game goes on")
	_check(Ship.type_name("cargo", true) == "Cargo transport" and Ship.type_name("frigate") == "frigate", "each role has a name to show")
	_clear_saves()


func _test_older_saves() -> void:
	var sim := Simulation.new(5, "Middle")
	sim.advance(200.0, false)
	var data: Array = bytes_to_var(SaveGame.Writer.new().pack(sim))
	var drop := func(its_class: String, field: StringName) -> void:
		for kind in data[0].size():
			if data[0][kind][0] == its_class:
				var at: int = data[0][kind][1].find(field)
				_check(at >= 0, "%s.%s is in the save" % [its_class, field])
				data[0][kind][1].remove_at(at)
				for row: Array in data[1]:
					if row[0] == kind:
						row.remove_at(at + 1)
	drop.call("Ship", &"formation_name")
	drop.call("Ship", &"withdraw")
	drop.call("Simulation", &"opinion")
	drop.call("Combat", &"_rng")
	data[0][0][1].append(&"horoscopes")
	data[1][0].append([SaveGame.Mark.ARRAY, 0, [1, 2]])
	var path := SaveGame.folder.path_join("old.save")
	_forge(data, path)
	var loaded := SaveGame.open(path)
	_check(loaded.sim != null, "a save without some variables opens: %s" % loaded.error)
	if loaded.sim == null:
		return
	_check(loaded.sim.ships[0].withdraw == Ship.Withdraw.HALF and loaded.sim.ships[0].formation_name == "", "they take their defaults")
	_check(loaded.sim.opinion != null and loaded.sim.opinion._rng != null and loaded.sim.combat._rng != null,
			"a new part of the game starts afresh, and so does new luck")
	loaded.sim.advance(400.0, false)
	_check(loaded.sim.now == 600.0, "and the game goes on")
	_clear_saves()


# The game had another name once, and Godot kept its files under that.
func _test_old_name() -> void:
	var old := SaveGame.folder.path_join("old_name")
	var new := SaveGame.folder.path_join("new_name")
	SaveGame.bring_from(old, new)
	_check(not DirAccess.dir_exists_absolute(new), "nothing happens for somebody new to the game")
	DirAccess.make_dir_recursive_absolute(old.path_join("saves"))
	for file: String in ["lists.cfg", "saves/quick.save", "saves/notes.txt"]:
		var out := FileAccess.open(old.path_join(file), FileAccess.WRITE)
		out.store_string("first")
		out.close()
	SaveGame.bring_from(old, new)
	_check(FileAccess.get_file_as_string(new.path_join("saves/quick.save")) == "first", "saves come along")
	_check(FileAccess.get_file_as_string(new.path_join("lists.cfg")) == "first", "and so do the settings")
	_check(not FileAccess.file_exists(new.path_join("saves/notes.txt")), "but nothing else")
	_check(FileAccess.file_exists(old.path_join("saves/quick.save")), "the old ones stay")
	DirAccess.remove_absolute(new.path_join("saves/quick.save"))
	SaveGame.bring_from(old, new)
	_check(not FileAccess.file_exists(new.path_join("saves/quick.save")), "it happens once, so a deleted save doesn't come back")
	for file: String in ["old_name/lists.cfg", "old_name/saves/quick.save", "old_name/saves/notes.txt", "old_name/saves", "old_name",
			"new_name/lists.cfg", "new_name/saves", "new_name"]:
		DirAccess.remove_absolute(SaveGame.folder.path_join(file))


func _test_save_files() -> void:
	_check(SaveGame.list().is_empty() and SaveGame.quick_save() == null, "there are no saves to begin with")
	var sim := Simulation.new(5, "Late", true, false, Government.Regime.REPUBLIC)
	sim.advance(400.0, false)
	SaveGame.save(sim, SaveGame.Kind.NAMED, "  First  ", {"star": 3})
	SaveGame.save(sim, SaveGame.Kind.NAMED, "Second")
	var saves := SaveGame.list()
	_check(saves.size() == 2 and saves[0].name == "Second" and saves[1].name == "First", "the newest comes first")
	_check(saves[1].day == 400.0 and saves[1].era == "Late" and saves[1].regime == sim.government.regime_name()
			and saves[1].seed_value == 5 and absf(saves[1].saved - Time.get_unix_time_from_system()) < 60.0, "each says what it holds")
	_check(SaveGame.open(saves[1].path).view == {"star": 3}, "what was on screen is kept")
	sim.advance(10.0, false)
	SaveGame.save(sim, SaveGame.Kind.NAMED, "First", {}, saves[1].path)
	saves = SaveGame.list()
	_check(saves.size() == 2 and saves[0].name == "First" and saves[0].day == 410.0, "a save can be written over")

	# The old save stays when the new one can't be written.
	DirAccess.make_dir_absolute(saves[0].path + ".tmp")
	_check(SaveGame.save(sim, SaveGame.Kind.NAMED, "Third", {}, saves[0].path) != "" and SaveGame.open(saves[0].path).sim != null,
			"one that can't be written leaves the old one alone")
	DirAccess.remove_absolute(saves[0].path + ".tmp")
	FileAccess.open(saves[0].path + ".tmp", FileAccess.WRITE).store_string("half a sa")
	_check(SaveGame.list().size() == 2 and SaveGame.open(saves[0].path).sim != null, "nor does one cut short replace it")
	# Or the game stops with the new one whole, but not yet in its place.
	DirAccess.rename_absolute(saves[1].path, saves[1].path + ".tmp")
	_check(SaveGame.list().size() == 2 and FileAccess.file_exists(saves[1].path), "a finished one is put in its place later")

	for i in 5:
		sim.advance(1.0, false)
		SaveGame.save(sim, SaveGame.Kind.AUTO, "Autosave")
	var autosaves := SaveGame.list().filter(func(it: SaveGame.Info) -> bool: return it.kind == SaveGame.Kind.AUTO)
	_check(autosaves.map(func(it: SaveGame.Info) -> float: return it.day) == [415.0, 414.0, 413.0], "the last three yearly saves are kept")
	_check(SaveGame.list().size() == 5, "and none of the player's own are dropped")
	SaveGame.delete(saves[0].path)
	_check(SaveGame.list().size() == 4, "a save can be deleted")
	_clear_saves()


# Whatever on the screens still points into an old game.
func _left_over(main: Control, old: Simulation) -> Array[String]:
	var writer := SaveGame.Writer.new()
	writer.pack(old)
	var stale := {}
	for object in writer._found:
		stale[object] = true
	var found: Array[String] = []
	for node: Node in [main] + main.find_children("*", "", true, false):
		var script: Script = node.get_script()
		if script:
			for property in node.get_property_list():
				if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
					_find_stale(node.get(property.name), "%s.%s" % [script.resource_path.get_file(), property.name], stale, found)
		for its_name in node.get_meta_list():
			_find_stale(node.get_meta(its_name), "%s meta %s" % [node.name, its_name], stale, found)
		for its_signal in node.get_signal_list():
			for connection in node.get_signal_connection_list(its_signal.name):
				_find_stale(connection.callable, "%s %s" % [node.get_path(), its_signal.name], stale, found)
	return found


func _find_stale(value: Variant, where: String, stale: Dictionary, found: Array[String]) -> void:
	if value is Array:
		for item: Variant in value:
			_find_stale(item, where, stale, found)
	elif value is Dictionary:
		for item: Variant in value.keys() + value.values():
			_find_stale(item, where, stale, found)
	elif value is Callable:
		_find_stale(value.get_bound_arguments(), where, stale, found)
	elif is_instance_valid(value) and value is Object and stale.has(value):
		found.append(where)


func _test_save_screen() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	main.custom_minimum_size = Vector2(1440, 900)
	root.add_child(main)
	await process_frame
	var press := func(code: Key) -> void:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = true
		root.push_input(event)
	main._council.close()
	press.call(KEY_F9)
	_check(SaveGame.list().is_empty() and not main._confirm.visible and main._notice.visible, "with no quick save F9 says so")

	# Something of everything: a battle, a decision waiting, colonies, officers and a report.
	var bot := _bot()
	_bot_plays(bot, main.sim, 365 * 3 + 30, "dutiful")
	bot.free()
	var there: int = main.sim.lanes[0][0]
	main.select_star(there)
	main.show_list(4)
	main.refresh()
	for screen: Callable in [main.open_council, main.open_budget, main.open_threats, main.open_readiness]:
		screen.call()
	_check(not main.sim.combat.battles.is_empty(), "there has been a battle")
	main.open_battles()
	press.call(KEY_F5)
	_check(SaveGame.quick_save() != null and SaveGame.quick_save().day == main.sim.now, "F5 saves whatever is open")
	var old: Simulation = main.sim
	var day := old.now
	press.call(KEY_F9)
	_check(main.sim != old and not main._confirm.visible, "F9 loads at once when nothing would be lost")
	_check(_difference(old, main.sim) == "" and main.speed == 0.0, "the same game, stopped")
	_check(main._selected_star == there and main._shown_list == 4, "with the same star and list")
	await process_frame
	# A screen that is closed is filled again when it opens.
	for screen: Callable in [main.open_council, main.open_budget, main.open_threats, main.open_readiness, main.open_battles]:
		screen.call()
	_check([main._council, main._budget, main._readiness, main._battle].all(func(it: Control) -> bool: return it.visible), "every screen opens")
	_check_near(_left_over(main, old).slice(0, 5), [], "no screen holds on to the game before")
	main.open_save(SaveGame.quick_save().path)
	_check([main._council, main._budget, main._threats, main._readiness, main._battle, main._saves].all(
			func(it: Control) -> bool: return not it.visible), "and the screens are closed")
	_check(main._log._text.get_parsed_text().contains(main.sim.log_entries[0].text.left(30)), "the log is back")

	# An order is play too, even with the clock stopped.
	old = main.sim
	main.sim.send_move(main.sim.ships[0], there)
	main.refresh()
	press.call(KEY_F9)
	_check(main.sim == old and main._confirm.visible, "F9 asks when the game has moved on")
	press.call(KEY_F9)
	press.call(KEY_SPACE)
	press.call(KEY_ESCAPE)
	_check(main.sim == old and not main._confirm.visible and main.speed == 0.0, "Esc keeps this game")
	press.call(KEY_F9)
	main._confirm._yes.pressed.emit()
	_check(main.sim != old and main.sim.now == day, "and Load goes back")

	# Saving under a name, over it, and deleting it.
	main.open_saves(true)
	var saves: SaveScreen = main._saves
	saves._name.text = "Mine"
	saves._name.text_submitted.emit("Mine")
	_check(not saves.visible and SaveGame.list()[0].name == "Mine", "a game is saved under a name")
	main.sim.advance(5.0, false)
	main.open_saves(true)
	_check(saves._name.text == "Mine", "which is offered again")
	saves._save.pressed.emit()
	_check(main._confirm.visible and SaveGame.list()[0].day == day, "a name in use asks before it writes over it")
	main._confirm._yes.pressed.emit()
	_check(SaveGame.list().size() == 2 and SaveGame.list()[0].day == day + 5.0, "then does")
	FileAccess.open(SaveGame.folder.path_join("bad.save"), FileAccess.WRITE).store_string("nonsense")
	main.open_saves(false)
	old = main.sim
	main.open_save(SaveGame.folder.path_join("bad.save"))
	_check(main.sim == old and saves.visible and saves._note.text == SaveGame.DAMAGED, "a bad save is refused and this game stays")
	_check(saves._list.get_child_count() == 3 and saves.find_children("Load", "Button", true, false).size() == 2, "it has no Load button")
	# A bad save goes by its file's date, in whole seconds, so its place in the list varies.
	var place := SaveGame.list().find_custom(func(i: SaveGame.Info) -> bool: return i.error != "")
	(saves.find_children("Delete", "Button", true, false)[place] as Button).pressed.emit()
	_check(main._confirm.visible and SaveGame.list().size() == 3, "deleting asks first")
	main._confirm._yes.pressed.emit()
	_check(SaveGame.list().size() == 2 and SaveGame.list().all(func(i: SaveGame.Info) -> bool: return i.error == ""), "then deletes")
	saves.load_requested.emit(SaveGame.list()[1])
	_check(main.sim != old and main.sim.now == day and not saves.visible, "loading from the list")

	# A view from a file can say anything.
	for view: Dictionary in [{}, {"star": 1 << 40, "ship": -4, "list": 99, "maps": 3, "body": 7}, {"star": "x", "maps": {"in_system": 1, "sector": [1, 2]}},
			{"star": 2, "body": 900, "maps": {"in_system": true, "sector": [NAN, 0.0, 1.0, Vector2.ZERO], "system": [0.0, 9.0, 1e300, Vector2(INF, 0)]}}]:
		SaveGame.save(main.sim, SaveGame.Kind.NAMED, "Odd", view, SaveGame.folder.path_join("odd.save"))
		main.open_save(SaveGame.folder.path_join("odd.save"))
		main.refresh()
		_check(is_finite(main._maps._sector._zoom) and is_finite(main._maps._system._pitch) and main._selected_ship == 0, "a strange view does no harm")
	_check(main._maps.in_system and main._selected_star == 2, "and a system comes back open")

	# The menu over a game under way.
	var title: TitleScreen = main._title
	main._maps.leave_system()
	press.call(KEY_ESCAPE)
	_check(title.visible and title._buttons.resume.visible and title._buttons.save.visible and not title._buttons["continue"].visible, "Esc on the map opens the menu")
	press.call(KEY_SPACE)
	_check(main.speed == 0.0, "the clock doesn't run behind it")
	title._buttons.load.pressed.emit()
	_check(saves.visible and saves.get_index() > title.get_index(), "saves open over it")
	press.call(KEY_ESCAPE)
	_check(not saves.visible and title.visible, "and close first")
	press.call(KEY_ESCAPE)
	_check(not title.visible, "then the menu does")
	main._kept = SaveGame.fingerprint(main.sim)
	var fresh: Simulation = main.sim
	main.open_title()
	title.show_page(TitleScreen.Page.NEW_GAME)
	title._regimes[0].pressed.emit()
	title._eras[2].pressed.emit()
	title._terms[2].pressed.emit()
	_check(ConsoleTheme.shown_alignment == Government.REGIME_ALIGNMENTS[0] and title._buttons.begin.text.contains("Lord Admiral"),
			"the console takes the colors of the state being looked at")
	press.call(KEY_ESCAPE)
	_check(title.page == TitleScreen.Page.FRONT and ConsoleTheme.shown_alignment == main.sim.government.alignment, "and goes back with it")
	title.show_page(TitleScreen.Page.NEW_GAME)
	main.sim.advance(5.0, false)
	title._buttons.begin.pressed.emit()
	_check(main.sim == fresh and main._confirm.visible and main._confirm._yes.text == "Start a new game", "a new game asks once this one has moved on")
	main._confirm._no.pressed.emit()
	_check(main.sim == fresh and title.visible and not main._confirm.visible, "and Cancel keeps it")
	title._buttons.begin.pressed.emit()
	main._confirm._yes.pressed.emit()
	_check(main.sim != fresh and main.sim.era.name == "Late" and main.sim.starting_regime == 0 and main.sim.term_years == 0
			and main.sim.seed_value == title.seed_value and not title.visible, "which it then starts, as it was set up")
	_check(main._kept == SaveGame.fingerprint(main.sim), "a new game has nothing to lose yet")
	main.sim.advance(5.0, false)
	main.open_title()
	title._buttons.quit.pressed.emit()
	_check(main._confirm.visible and main._confirm._yes.text == "Quit", "quitting asks too")
	main._confirm._no.pressed.emit()
	# From a fresh start the newest save is one click away.
	var again: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(again)
	await process_frame
	_check(again._title._buttons["continue"].visible, "Continue is offered when there is a save")
	press.call(KEY_ESCAPE)
	_check(again._title.visible, "and Esc has no game to go back to")
	again._title._buttons["continue"].pressed.emit()
	_check(again._playing and not again._title.visible and again.sim.now > 0.0, "it opens that save")
	again.queue_free()
	main.queue_free()
	await process_frame
	_clear_saves()


func _test_autosave() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main.set_process(false)
	main._council.close()
	main.sim.advance(364.5, false)
	if main.sim.readiness.draft():
		main.sim.readiness.approve(main.sim)
	main.alerts.set_all(AlertLevels.Level.NOTIFY)
	main.set_speed(30.0)
	_check(SaveGame.list().is_empty(), "nothing is saved during the year")
	main._process(0.05)
	var at: float = main.sim.now
	_check(at >= 365.0 and main._autosave != null, "a new year starts a save")
	var pieces := 0
	while main._autosave and pieces < 500:
		main._process(0.05)
		pieces += 1
	_check(pieces > 1 and main.sim.now == at, "made a little at a time, while the clock waits")
	_check(SaveGame.list().size() == 1 and SaveGame.list()[0].kind == SaveGame.Kind.AUTO and SaveGame.list()[0].day == at, "it is the game at that moment")
	_check(SaveGame.open(SaveGame.list()[0].path).sim != null, "and it opens")

	# The player acts before it is done.
	main._autosave = SaveGame.Job.new(main.sim, SaveGame.Kind.AUTO, "Autosave", main._view())
	var event := InputEventKey.new()
	event.keycode = KEY_M
	event.pressed = true
	root.push_input(event)
	_check(main._autosave == null and SaveGame.list().size() == 2, "a key press finishes it first")
	main.queue_free()
	await process_frame
	_clear_saves()


# A sector with one lost colony that headquarters has just found, and no rival that wants it.
func _lost_colony(people := 5000.0, goodwill := 40.0, regime := Government.Regime.REPUBLIC) -> Array:
	var sim := Simulation.new(42, "Middle", true, false, regime)
	sim.raiders.clear()
	for rival in sim.rivals.list:
		rival.intention = Rival.Intention.DEFENSIVE
	var lost := sim.lost_colonies.list[0]
	lost.people = people
	lost.goodwill = goodwill
	sim.stars[lost.star].survey_known = true
	sim.stars[lost.star].surveyed = true
	sim.lost_colonies.run_day(sim, 0)
	return [sim, lost]


# Runs only what bears on lost colonies, day by day.
func _live_lost(sim: Simulation, days: int) -> void:
	for i in days:
		sim.now += 1.0
		sim._known_cache.clear()
		sim.lost_colonies.run_day(sim, int(sim.now))
		sim._deliver_reports()


func _put_frigates(sim: Simulation, star: int, count: int) -> void:
	for i in count:
		var ship := Ship.new(sim.ships.size(), "Occupier %d" % i, "frigate")
		ship.track.legs.assign([Leg.stay(star, 0.0, 0.0, Leg.FOREVER)])
		sim.ships.append(ship)


func _test_lost_colonies_placed() -> void:
	for era: String in ["Early", "Middle", "Late"]:
		for seed_value in range(1, 13):
			var sim := Simulation.new(seed_value, era)
			var list := sim.lost_colonies.list
			_check(list.size() == LostColonies.HOW_MANY[era], "%s %d has its lost colonies" % [era, seed_value])
			var stars := {}
			for lost in list:
				var star := sim.stars[lost.star]
				stars[lost.star] = true
				_check(star.claim != "" and star.world != "none" and star.rival < 0 and star.rival_claim < 0 and lost.star != 0, "on a named, livable, free world")
				_check(lost.people >= 2000.0 and lost.people <= LostColonies.PEOPLE[era][1] and lost.goodwill >= 15.0 and lost.goodwill <= 60.0, "of the right size and temper")
				_check(lost.heard < 0.0 and sim.lost_colonies.known_at(lost.star) == null, "nobody knows of it")
				for rival in sim.rivals.list:
					_check(not sim.rivals.claim_targets(sim, rival).has(lost.star), "and no rival claims it")
			_check(stars.size() == list.size(), "no two at one star")
			for mandate in sim.government.mandates:
				var near := sim.lost_colonies.nearest_unfound(sim)
				if mandate.kind == Mandate.Kind.SURVEY_STAR and sim.hops[near.star] <= Economy.REACH + 1:
					_check(mandate.star == near.star, "the council's first question is about the nearest")
	_check(Simulation.new(1977, "Middle", true, true).lost_colonies.list.is_empty(), "the prototype's sector has none")


func _test_lost_colony_mandate() -> void:
	for regime in 5:
		var parts := _lost_colony(5000.0, 40.0, regime)
		var sim: Simulation = parts[0]
		var lost: LostColonies.Lost = parts[1]
		_check(sim.lost_colonies.known_at(lost.star) == lost and not sim.government._is_site(sim, sim.stars[lost.star]), "found, and no place for settlers")
		_live_lost(sim, 9)
		_check(lost.mandate == null, "the council takes ten days")
		_live_lost(sim, 1)
		var hawkish := regime <= Government.Regime.EXPANSIONIST_STATE
		_check(lost.mandate.sponsor() == (Councillor.Faction.HAWKS if hawkish else Councillor.Faction.DOVES), "who asks depends on the state: %d" % regime)
		_check(lost.mandate.deadline_year >= 4 and sim.government.refusals.can_refuse(sim, lost.mandate), "with years to do it, and it can be refused")
		sim.lost_colonies.choose(sim, lost, LostColonies.Order.OCCUPY)
		_check(sim.government.refusals.can_refuse(sim, lost.mandate) != hawkish, "until the Admiral starts on it")
	# A colony ship that gets there first meets them.
	var sim := Simulation.new(42, "Middle")
	var lost := sim.lost_colonies.list[0]
	sim.lost_colonies.heard_of_people(lost.star)
	sim.lost_colonies.run_day(sim, 1)
	_check(lost.heard == 1.0, "settlers who meet them bring the news")


func _test_occupation() -> void:
	for bitter in [false, true]:
		var parts := _lost_colony(5000.0, 20.0 if bitter else 40.0)
		var sim: Simulation = parts[0]
		var lost: LostColonies.Lost = parts[1]
		var gov := sim.government
		var delay := ceili(sim.courier_delay(lost.star, 0.0))
		_live_lost(sim, 11)
		_put_frigates(sim, lost.star, 2)
		for ship in sim.ships.slice(-2):
			lost.asked[-1 - ship.id] = false
		_live_lost(sim, 40)
		_check(lost.is_active(), "frigates do nothing without orders")
		var other: LostColonies.Lost = sim.lost_colonies.list[1]
		var others_goodwill := other.goodwill
		var trust := sim.rivals.list[0].trust
		var funds := sim.economy.funds
		var owed := sim.economy.owed
		var pending := gov.drift.pending()
		sim.lost_colonies.choose(sim, lost, LostColonies.Order.OCCUPY)
		_live_lost(sim, delay + LostColonies.DAYS[0] - 2)
		_check(lost.is_active(), "it takes a month")
		_live_lost(sim, 3)
		var colony := sim.economy.colony_at(lost.star)
		_check(lost.fate == LostColonies.Fate.OCCUPIED and colony != null and colony.stage == Colony.Stage.SETTLEMENT, "then the world is ours")
		_check(absf(colony.population - 5000.0 * (0.85 if bitter else 0.95)) < 1.0, "some die, more if they were bitter")
		_check(colony.loyalty == 15.0 and colony.unrest == 60.0, "and they hate it")
		_check(not lost.over and sim.economy.funds == funds, "headquarters hasn't heard")
		_live_lost(sim, delay + 1)
		_check(lost.over and sim.stars[lost.star].outpost_known and sim.economy.funds == funds + 5.0 and sim.economy.owed == owed, "it does, and has the stores for good")
		_check(gov.drift.pending() < pending - 5.0, "the state moves toward Force")
		_check(other.goodwill == maxf(0.0, others_goodwill - 15.0) and sim.rivals.list[0].trust == trust - 5.0, "others take note")
		var act: Conduct.Act = gov.conduct.acts[-1]
		_check(act.weight == -16.0, "the Doves wanted them won over, so it counts double")
		lost.mandate.check(sim, false)
		_check(lost.mandate.state == Mandate.State.MET, "but the mandate is met")
		sim.lost_colonies.choose(sim, lost, LostColonies.Order.PACT)
		_check(lost.order == LostColonies.Order.OCCUPY, "and there is no more to choose")
		var causes := sim.separatism._causes(sim, colony, true)
		_check(causes.any(func(c: Array) -> bool: return c[1] == -25.0), "it rankles")
		sim.now += 3651.0
		_check(not sim.separatism._causes(sim, colony, true).any(func(c: Array) -> bool: return c[1] == -25.0), "for ten years")
	# Officers who refuse don't count, and a big one takes three ships and twice the time.
	var parts := _lost_colony(150000.0)
	var sim: Simulation = parts[0]
	var lost: LostColonies.Lost = parts[1]
	_put_frigates(sim, lost.star, 3)
	for ship in sim.ships.slice(-3):
		lost.asked[-1 - ship.id] = false
	lost.asked[-1 - sim.ships[-1].id] = true
	sim.lost_colonies.choose(sim, lost, LostColonies.Order.OCCUPY)
	_live_lost(sim, 200)
	_check(lost.is_active() and lost.days == 0, "two of the three it takes are not enough")
	lost.asked[-1 - sim.ships[-1].id] = false
	_live_lost(sim, 61)
	_check(lost.fate == LostColonies.Fate.OCCUPIED and sim.economy.colony_at(lost.star).stage == Colony.Stage.COLONY, "three are, in two months")


func _test_winning_over() -> void:
	var parts := _lost_colony(5000.0, 35.0)
	var sim: Simulation = parts[0]
	var lost: LostColonies.Lost = parts[1]
	var part := sim.lost_colonies
	var gov := sim.government
	var delay := ceili(sim.courier_delay(lost.star, 0.0))
	_live_lost(sim, 11)
	_check(not part.can_choose(sim, lost, LostColonies.Order.PACT), "they aren't ready for a pact")
	var cargo_transport := part.aid_ship(sim)
	_check(cargo_transport != null and part.wants_load(sim, lost), "there is a cargo transport for aid")
	part.send_aid(sim, lost, cargo_transport)
	_check(part.aid_ship(sim) != cargo_transport and part.loads_coming(sim, lost) == 1, "and it is on its way")
	while cargo_transport.aid_star >= 0 and sim.now < 900.0:
		sim.advance(5.0, false)
		if sim.readiness.draft():
			sim.readiness.approve(sim)
	_check(cargo_transport.aid_star < 0 and lost.loads.size() == 1 and lost.goodwill >= 45.0, "it arrives, and they think better of Sol")
	_check(gov.drift.totals.get("sent aid to a lost colony", 0.0) != 0.0 or gov.drift.shifts.any(func(s: Array) -> bool: return s[2] == "sent aid to a lost colony"), "the state takes note")
	while not Roster.is_at_sol(sim, cargo_transport) and sim.now < 1500.0:
		sim.advance(5.0, false)
		if sim.readiness.draft():
			sim.readiness.approve(sim)
	_check(Roster.is_at_sol(sim, cargo_transport), "the cargo transport comes home by itself")

	parts = _lost_colony(5000.0, 60.0)
	sim = parts[0]
	lost = parts[1]
	part = sim.lost_colonies
	gov = sim.government
	_live_lost(sim, 11)
	part.choose(sim, lost, LostColonies.Order.PACT)
	_check(lost.order == LostColonies.Order.PACT, "a pact is offered")
	var ship: Ship = sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate")[0]
	_check(lost.aboard.has(ship.id), "a frigate at Sol has the offer aboard")
	ship.track.legs.assign([Leg.stay(lost.star, 0.0, 0.0, Leg.FOREVER)])
	_live_lost(sim, LostColonies.TALKS_DAYS + 2)
	_check(lost.pact > 0.0 and lost.pact_heard < 0.0 and part.revenue() == 0.0, "it is signed, and headquarters doesn't know yet")
	_live_lost(sim, delay + 1)
	_check(lost.pact_heard > 0.0 and part.revenue() == Economy.STAGE_REVENUE[Colony.Stage.SETTLEMENT] * 0.5, "then it pays")
	lost.mandate.check(sim, false)
	_check(lost.mandate.state == Mandate.State.MET, "which is what the Doves asked for")
	_check(not part.can_choose(sim, lost, LostColonies.Order.JOIN), "joining takes a year")
	lost.last_load = sim.now
	lost.goodwill = 70.0
	ship.track.legs.assign([Leg.stay(0, 0.0, 0.0, Leg.FOREVER)])
	_live_lost(sim, 366 + delay)
	_check(lost.goodwill == 80.0 and lost.known_goodwill == 80.0, "a year of the pact brings them closer")
	part.choose(sim, lost, LostColonies.Order.JOIN)
	ship.track.legs.assign([Leg.stay(lost.star, 0.0, 0.0, Leg.FOREVER)])
	_live_lost(sim, LostColonies.TALKS_DAYS + delay + 3)
	var colony := sim.economy.colony_at(lost.star)
	_check(lost.fate == LostColonies.Fate.JOINED and lost.over and colony != null, "then they join")
	_check(colony.loyalty == 75.0 and colony.has_say and colony.quota == 0.5 and part.revenue() == 0.0, "loyal, with a say, and on their own terms")

	# A pact nobody keeps ends; occupying a world under one is a breach of faith.
	for broken in [false, true]:
		parts = _lost_colony(5000.0, 50.0)
		sim = parts[0]
		lost = parts[1]
		lost.pact = 0.0
		lost.pact_heard = 0.0
		var credibility := sim.rivals.list[0].credibility
		if broken:
			sim.lost_colonies._occupy(sim, lost, sim.ships[0], 1)
			_live_lost(sim, delay + 5)
			_check(sim.rivals.list[0].credibility == credibility - 6.0 and sim.government.conduct.acts[-1].weight == -16.0, "breaking a pact costs credibility and counts double")
		else:
			_live_lost(sim, 366 + delay)
			_check(lost.goodwill == 35.0 and lost.pact < 0.0 and lost.pact_heard < 0.0, "a pact with no supplies ends")


func _test_rival_takes_lost_colony() -> void:
	for how in 3:
		var parts := _lost_colony()
		var sim: Simulation = parts[0]
		var lost: LostColonies.Lost = parts[1]
		var rival := sim.rivals.list[0]
		rival.intention = Rival.Intention.HOSTILE
		rival.reach[lost.star] = 2
		var delay := ceili(sim.courier_delay(lost.star, 0.0))
		_live_lost(sim, 11)
		lost.suitor = rival
		lost.takes = 100.0
		if how == 1:
			_put_frigates(sim, lost.star, 1)
		elif how == 2:
			lost.pact = 12.0
		var confidence := sim.government.confidence
		_live_lost(sim, 100 + delay)
		if how == 0:
			_check(lost.fate == LostColonies.Fate.TAKEN and sim.stars[lost.star].rival == rival.id and rival.systems.has(lost.star), "a rival takes a world nobody guards")
			_check(sim.government.confidence == confidence - 3.0 and not sim.government.mandates.has(lost.mandate), "which costs Confidence, and the mandate lapses")
		else:
			_check(lost.is_active() and lost.suitor == null, "a frigate or a pact stops it")


func _test_proposed_envoy() -> void:
	for regime in 5:
		var sim := Simulation.new(42, "Middle", true, false, regime)
		var gov := sim.government
		var rival := sim.rivals.list[0]
		gov.confidence = 50.0
		for member in gov.councillors:
			member.relationship = 50.0
		var agrees := Diplomacy.council_agrees(sim, rival)
		_check(agrees == (regime > 0 and gov.seats(Councillor.Faction.HAWKS) * 2 < gov.councillors.size()), "the council agrees unless Hawks hold it, and never in a Hegemony: %d" % regime)
		_check(sim.diplomacy.can_propose(sim, rival), "an envoy can always be proposed")
		var mandates := gov.mandates.size()
		var envoy := sim.diplomacy.propose(sim, rival)
		_check(envoy.requested and envoy.quiet != agrees and gov.mandates.size() == mandates, "it goes openly or in secret, with no mandate")
		_check(not sim.diplomacy.can_propose(sim, sim.rivals.list[1]), "one at a time")
		sim.diplomacy._follow(sim, envoy, 100)
		_check(envoy.is_active(), "it waits to be sent")
		sim.diplomacy._heard_talks(sim, envoy)
		sim.diplomacy._heard_talks(sim, envoy)
		_check(is_equal_approx(gov.confidence, 50.0 - (0.0 if agrees else 4.0 * RegimeRules.QUIET_ENVOY[regime])), "secret talks come out once")
		sim.diplomacy._follow(sim, envoy, 180)
		_check(not envoy.is_active() and gov._rival_notes.size() == int(agrees), "one never sent counts against the Admiral who asked for it")
		_check(not sim.diplomacy.can_propose(sim, rival) and sim.diplomacy.can_propose(sim, sim.rivals.list[1]), "once a year for each rival")
		sim.now = 366.0
		_check(sim.diplomacy.can_propose(sim, rival), "then again")
		rival.at_war = true
		_check(not sim.diplomacy.can_propose(sim, rival), "not in a war")
	# It can go all the way to a treaty; the council votes on one made in secret.
	for accepted in [false, true]:
		var sim := Simulation.new(42, "Middle", true, false, Government.Regime.CONCORD if accepted else Government.Regime.MARTIAL_HEGEMONY)
		var gov := sim.government
		var rival := sim.rivals.list[0]
		gov.confidence = 50.0
		var envoy := sim.diplomacy.appoint(sim, rival, Diplomacy.border_system(sim, rival), false, true, true)
		envoy.ship = 0
		sim.diplomacy._heard_agreement(sim, envoy)
		_check(rival.rules == Rival.Rules.HOLD_FIRE and not gov.mandates.any(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.TREATY), "talks bring no mandate")
		var treaty := sim.diplomacy._draft_treaty(sim, envoy, 1)
		treaty.quiet = true
		var trust := rival.trust
		var claims := rival.claims.size()
		sim.diplomacy._heard_treaty(sim, treaty)
		_check(treaty.in_force == accepted, "a council of Doves accepts it, one of Hawks doesn't")
		if not accepted:
			_check(rival.trust == trust - 10.0 and rival.rules == Rival.Rules.DEFEND and rival.claims.size() == claims + int(treaty.withdrawn >= 0), "and the rival takes it badly")


func _test_envoy_and_lost_buttons() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var sim: Simulation = main.sim
	main._council.open(sim)
	var button := main._council.find_child("EnvoyButton*", true, false) as Button
	_check(button != null and button.text.contains("envoy"), "the council screen offers an envoy")
	button.pressed.emit()
	_check(sim.diplomacy.active_envoy() != null and sim.diplomacy.active_envoy().requested, "and sends one")
	main._council.close()
	var lost := sim.lost_colonies.list[0]
	main._selected_star = lost.star
	main.refresh()
	var box: Control = main._system._lost
	_check(not box.is_visible_in_tree(), "nothing is said of people nobody has found")
	sim.stars[lost.star].survey_known = true
	lost.goodwill = 60.0
	sim.lost_colonies.run_day(sim, 1)
	main.refresh()
	_check(box.is_visible_in_tree() and main._system._lost_note.text.contains("cut off since the Rush"), "then the system shows them")
	main._system._lost_orders[2].pressed.emit()
	_check(lost.order == LostColonies.Order.OCCUPY and main._system._lost_orders[3].visible, "they can be occupied")
	main._system._lost_orders[3].pressed.emit()
	_check(lost.order == LostColonies.Order.NONE, "or let be")
	main._system._lost_orders[0].pressed.emit()
	_check(lost.order == LostColonies.Order.PACT, "or offered a pact")
	if not main._system._aid.disabled:
		main._system._aid.pressed.emit()
		_check(sim.lost_colonies.loads_coming(sim, lost) == 1, "or sent aid")
	# All of it is in a saved game.
	_check(SaveGame.save(sim, SaveGame.Kind.QUICK, "Lost") == "", "a game with lost colonies can be saved")
	if SaveGame.quick_save():
		var again := SaveGame.open(SaveGame.quick_save().path).sim as Simulation
		_check(again.lost_colonies.list[0].order == LostColonies.Order.PACT and again.diplomacy.active_envoy().requested, "a saved game keeps it")
	main.queue_free()
	await process_frame
	_clear_saves()


# ---------- Troop transports ----------

# A war with a rival that has one colony, and nobody else about: [sim, rival, its colony].
func _conquest_war(regime := Government.Regime.REPUBLIC) -> Array:
	var sim := Simulation.new(42, "Middle", true, false, regime)
	sim.raiders.clear()
	for other in sim.rivals.list:
		other.intention = Rival.Intention.DEFENSIVE
	var rival: Rival = sim.rivals.list[0]
	if rival.systems.size() < 2:
		for near in sim.lanes[rival.home]:
			if near != 0 and sim.stars[near].rival < 0 and not sim.lost_colonies.holds(near):
				rival.systems.append(near)
				sim.stars[near].rival = rival.id
				break
		rival.reach = sim.count_hops(rival.systems)
		sim.landings._find_worlds(sim)
	rival.warships = 5
	rival.at_war = true
	rival.war_day = 0.0
	rival.war_losses_from = rival.losses
	for ship in sim.ships:
		if ship.role == "frigate":
			ship.gone = true
			ship.alive = false
	sim.now = 10.0
	return [sim, rival, sim.landings.target_at(rival.systems[1])]


func _run_landings(sim: Simulation, from: int, until: int) -> void:
	for day in range(from, until + 1):
		for rival in sim.rivals.list:
			sim.rivals._on_station(sim, rival.shadow, day)
		sim.landings.run_day(sim, day)
		_hear_until(sim, day)


func _transports(sim: Simulation, star: int, count: int, landing := true) -> Array[Ship]:
	var result: Array[Ship] = []
	for i in count:
		var ship := _add_ship(sim, "transport")
		_place(ship, star)
		ship.retaking = star if landing else -1
		result.append(ship)
	return result


# Lands with luck that never fails, or always does.
func _force_luck(sim: Simulation, troops: int, wins: bool) -> void:
	for seed_value in 1000:
		var rng := SimRng.new(seed_value)
		if (rng.next() < Landings.chance(troops)) == wins:
			sim.landings._rng = SimRng.new(seed_value)
			return


func _test_landing_force() -> void:
	_check(Landings.chance(0) == 0.0 and Landings.chance(1) == 0.2 and Landings.chance(4) == 0.95 and Landings.chance(9) == 0.95, "more troops, better odds")
	var worlds := 0
	for era: String in Era.NAMES:
		for seed_value in range(1, 9):
			var sim := Simulation.new(seed_value, era)
			for world in sim.landings.list:
				worlds += 1
				_check(world.star != world.rival.home and world.rival.systems.has(world.star), "a rival's home can't be taken")
				var span: Array = LostColonies.PEOPLE[era]
				_check(world.people >= span[0] and world.people <= span[1], "its colonies have people")
	_check(worlds > 10, "rivals have colonies: %d" % worlds)
	var sim := Simulation.new(42, "Middle")
	var hawk: Councillor = null
	var dove: Councillor = null
	sim.government.councillors[0].faction = Councillor.Faction.HAWKS
	sim.government.councillors[1].faction = Councillor.Faction.DOVES
	hawk = sim.government.councillors[0]
	dove = sim.government.councillors[1]
	hawk.relationship = 50.0
	dove.relationship = 50.0
	sim.economy.funds = 20.0
	sim.economy.build(sim, "transport")
	_check(sim.economy.funds == 14.0 and sim.economy.construction.size() == 1 and sim.economy.construction[0].days == 120, "it costs 6 and takes 120 days")
	_check(hawk.relationship > 50.0 and dove.relationship < 50.0, "Hawks like ordering one, Doves don't")
	_check(not Roster.role_needs_captain("transport"), "it needs no captain from the bench")
	# A game from before there were transports has no money noted for them.
	sim.economy.this_year().ships.erase("transport")
	sim.economy.this_year().upkeep.erase("transport")
	sim.economy.build(sim, "transport")
	_check(sim.economy.this_year().ships["transport"] == 6.0, "an older year's accounts take one too")


func _test_taking_a_world() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var world: Landings.World = made[2]
	var star := world.star
	var frigate := _add_ship(sim, "frigate")
	_check(sim.landings.can_order(sim, frigate, star), "in a war its colony can be attacked")
	_check(not sim.landings.can_order(sim, frigate, rival.home), "but not its home")
	rival.at_war = false
	_check(not sim.landings.can_order(sim, frigate, star), "nor anything short of war")
	rival.at_war = true
	_run_landings(sim, 10, 10)
	_check(world.guard != null and world.guard.hulls.size() == 1 and rival.garrisoned == 1, "in a war one of its warships stands guard")
	var fleet := _retakers(sim, star)
	_run_landings(sim, 11, 11)
	_check(world.guard == null and rival.garrisoned == 0, "which is beaten")
	_run_landings(sim, 12, 15)
	_check(world.known_guard == 0 or sim._reports.any(func(r: Simulation.Report) -> bool: return r.text.contains("is open")), "headquarters will hear")
	_check(world.orbit_days == 4, "then each day in orbit counts: %d" % world.orbit_days)
	var troops := _transports(sim, star, 3)
	var late := _transports(sim, 0, 1)[0]
	late.retaking = star
	_force_luck(sim, 3, true)
	_run_landings(sim, 16, 40)
	_check(world.taken < 0.0, "the troops wait for the last transport sent")
	late.retaking = -1
	var people := world.people
	var gov := sim.government
	var pending := gov.drift.pending()
	var lost: LostColonies.Lost = sim.lost_colonies.list[0]
	var goodwill := lost.goodwill
	_run_landings(sim, 41, 41)
	_check(world.taken == 41.0 and rival.intention == Rival.Intention.HOSTILE, "they land, and the rival turns hostile")
	_check_near(world.people, people * 0.9, "one in ten dies")
	_check(world.heard < 0.0 and sim.economy.colony_at(star) == null and gov.drift.pending() == pending, "headquarters hasn't heard")
	world.counter = Retaking.Counter.DONE
	_run_landings(sim, 42, 42 + ceili(sim.courier_delay(star, 0.0)))
	var colony := sim.economy.colony_at(star)
	_check(colony != null and world.colony == colony and sim.stars[star].rival == -1 and not rival.systems.has(star), "it does, and the world is ours")
	_check(colony.loyalty == 10.0 and colony.unrest == 70.0 and colony.revenue_share == 0.5 and colony.population == world.people, "resentful, and half as useful")
	_check_near(gov.drift.pending(), pending - 10.0, "the state moves toward Force")
	_check(gov.conduct.acts[-1].weight == -10.0 and lost.goodwill == maxf(0.0, goodwill - 15.0), "the council and others take note")
	_check(sim.landings.held(rival) == ([world] as Array[Landings.World]), "it is held until a peace")
	var weary := sim.war.peace_lean(sim, rival, gov.councillors[0], sim.now)
	world.settled = true
	_check_near(weary - sim.war.peace_lean(sim, rival, gov.councillors[0], sim.now), War.TAKEN_LEAN, "the council sees something to bargain with")
	world.settled = false
	_check(Diplomacy.war_edge(sim, rival, sim.now) == 3, "and helps the terms: a warship sunk, and a world")
	# Troops keep order where force took the world.
	for ship in fleet:
		ship.alive = false
	var with_troops := sim.separatism._causes(sim, colony, false)
	_check(with_troops.any(func(c: Array) -> bool: return c[1] == Separatism.GUARDED), "troops are as good as a frigate on guard")
	for ship in troops:
		_place(ship, 0)
	_check(not sim.separatism._causes(sim, colony, false).any(func(c: Array) -> bool: return c[1] == Separatism.GUARDED), "until they leave")


func _test_landing_fails() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	_retakers(sim, world.star)
	var troops := _transports(sim, world.star, 3)
	_force_luck(sim, 3, false)
	_run_landings(sim, 10, 10)
	var day := 11
	while world.retry < 0.0 and day < 60:
		_run_landings(sim, day, day)
		day += 1
	_check(world.taken < 0.0 and troops.filter(func(s: Ship) -> bool: return s.alive).size() == 1, "half the transports are lost, rounded up")
	_check(world.retry == day - 1 + 60, "and the rest must wait two months")
	_check(not troops.any(func(s: Ship) -> bool: return s.gone), "headquarters hasn't heard")
	_force_luck(sim, 1, true)
	_run_landings(sim, day, roundi(world.retry) - 1)
	_check(world.taken < 0.0, "no second try yet")
	_run_landings(sim, roundi(world.retry), roundi(world.retry))
	_check(world.taken == world.retry, "then the last one goes in")
	_run_landings(sim, roundi(world.retry) + 1, roundi(world.retry) + ceili(sim.courier_delay(world.star, 0.0)))
	_check(troops.filter(func(s: Ship) -> bool: return s.gone).size() == 2, "headquarters hears of both ships")
	_check(sim.government._rival_notes.filter(func(n: Array) -> bool: return n[1] == -8.0).size() == 2, "and the review counts each as two frigates")


func _test_world_answered() -> void:
	# With no frigate the troops hold for 90 days, once, and then the world is lost with them.
	for relieved: bool in [false, true]:
		var made := _conquest_war()
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		var world: Landings.World = made[2]
		var star := world.star
		var fleet := _retakers(sim, star)
		var troops := _transports(sim, star, 4)
		_force_luck(sim, 4, true)
		var day := 10
		while world.taken < 0.0 and day < 60:
			_run_landings(sim, day, day)
			day += 1
		_check(world.taken > 0.0 and world.counter == Retaking.Counter.COMING, "it is taken, and the rival will hear")
		for ship in fleet:
			_place(ship, 0)
		rival.shadow.track.legs.assign([Leg.stay(rival.home, 1.0, 0.0, Leg.FOREVER)])
		rival.shadow.home_by = 0.0
		while world.troops_until < 0.0 and day < 400:
			_run_landings(sim, day, day)
			day += 1
		_check(world.troops_until > 0.0 and rival.shadow.target == star, "its warships come, and the troops hold out")
		_run_landings(sim, day, day + 60)
		_check(world.fell < 0.0 and troops[0].alive and world.is_held(), "for three months")
		if relieved:
			for ship in fleet:
				_place(ship, star)
			_run_landings(sim, day + 61, day + 160)
			_check(world.fell < 0.0 and world.is_held() and world.counter == Retaking.Counter.DONE, "frigates that come in time save it, and there is no second try")
			continue
		_run_landings(sim, day + 61, day + 100)
		_check(world.fell > 0.0 and not troops[0].alive, "then it falls, and the troops with it")
		_run_landings(sim, day + 101, day + 101 + ceili(sim.courier_delay(star, 0.0)))
		_check(sim.economy.colony_at(star) == null and sim.stars[star].rival == rival.id and rival.systems.has(star), "it is the rival's again")
		var again := sim.landings.target_at(star)
		_check(again != null and again != world and again.guard != null and again.people > 0.0, "guarded, and can be attacked again")
		_check(rival.garrisoned == again.guard.hulls.size(), "with every warship counted once")


# A world taken from a rival and heard of, with nobody coming for it.
func _held_world() -> Array:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	world.taken = 9.0
	world.intention = made[1].intention
	made[1].intention = Rival.Intention.HOSTILE
	sim.landings._heard_taken(sim, world)
	world.counter = Retaking.Counter.DONE
	return made


func _test_world_in_the_peace() -> void:
	for keep: bool in [true, false]:
		var made := _held_world()
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		var world: Landings.World = made[2]
		var gov := sim.government
		# The council votes by faction, and the Admiral's advice counts once, or twice when trusted.
		for i in gov.councillors.size():
			gov.councillors[i].faction = [Councillor.Faction.HAWKS, Councillor.Faction.DOVES, Councillor.Faction.INDUSTRIALISTS][0 if i < 3 else 1 if i < 6 else 2]
		world.people = 50000.0
		_check(Landings.votes(sim, world) == Vector2i(3, 4), "Industrialists don't want a small world")
		world.people = 100000.0
		_check(Landings.votes(sim, world) == Vector2i(4, 3), "but they want a big one")
		gov.confidence = 50.0
		world.people = 50000.0
		sim.landings.advise(sim, world, Landings.Advice.KEEP)
		_check(Landings.votes(sim, world) == Vector2i(4, 4) and Landings.would_keep(sim, world), "a tie goes as the Admiral advised")
		gov.confidence = 60.0
		_check(Landings.votes(sim, world) == Vector2i(5, 4), "trusted, the advice counts twice")
		sim.landings.advise(sim, world, Landings.Advice.KEEP if keep else Landings.Advice.GIVE_BACK)
		_check(sim.landings.would_give_back(sim, rival) == not keep, "the council follows")
		sim.landings.instruct(sim, rival)
		_check(world.decided == (Landings.Advice.KEEP if keep else Landings.Advice.GIVE_BACK), "and tells its envoy")
		sim.landings.advise(sim, world, Landings.Advice.GIVE_BACK if keep else Landings.Advice.KEEP)
		_check(world.advice == (Landings.Advice.KEEP if keep else Landings.Advice.GIVE_BACK), "after that advice is too late")
		var treaty := Diplomacy.Treaty.new()
		treaty.rival = rival
		treaty.peace = true
		(treaty.kept if keep else treaty.returned).append(world.star)
		sim.diplomacy.treaties.append(treaty)
		_check(treaty.terms(sim).any(func(t: String) -> bool: return t.contains("gives up" if keep else "gives")), "the terms say so")
		var trust := rival.trust
		var pending := gov.drift.pending()
		var colony := world.colony
		var frigate := _add_ship(sim, "frigate")
		_place(frigate, world.star)
		var said := sim.landings.settle(sim, treaty)
		_check(said.contains(colony.name), said)
		if keep:
			_check(world.settled and colony.revenue_share == 1.0 and sim.economy.colony_at(world.star) == colony, "kept, it is ours for good")
			_check(rival.intention == Rival.Intention.HOSTILE and gov.drift.pending() == pending, "and the rival stays hostile")
		else:
			_check(world.over and sim.economy.colony_at(world.star) == null and rival.systems.has(world.star), "given back, it is the rival's")
			_check_near(gov.drift.pending(), pending + 5.0, "the state moves back halfway")
			_check(rival.trust == trust + 15.0 and rival.intention == Rival.Intention.DEFENSIVE, "and the rival trusts us more")
			_check(sim.landings.is_leaving(world.star, sim.now + 100.0) and frigate.ordered_star == 0, "our ships are ordered home, and have time to go")
			sim.landings.run_day(sim, roundi(sim.now) + 1)
			_check(sim.landings.at(world.star).people == colony.population, "its people are still there")
		_check(sim.landings.held(rival).is_empty(), "nothing is left to settle")
	# News of a landing that comes after the peace changes nothing.
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	var treaty := Diplomacy.Treaty.new()
	treaty.rival = made[1]
	treaty.peace = true
	treaty.heard = 9.0
	sim.diplomacy.treaties.append(treaty)
	made[1].at_war = false
	world.taken = 9.0
	sim.landings._heard_taken(sim, world)
	_check(sim.economy.colony_at(world.star) == null and world.over and sim.stars[world.star].rival == made[1].id, "the peace came first")


# How often talks with a rival end in peace, with the council's mind made up about its world.
func _peace_rate(decided: Landings.Advice, edge_lost: int) -> float:
	var signed := 0
	for i in 200:
		var made: Array = _held_world() if i == 0 else _peace_made
		_peace_made = made
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		var world: Landings.World = made[2]
		world.decided = decided
		rival.trust = 50.0
		rival.war_losses_from = rival.losses + edge_lost
		sim.diplomacy._rng = SimRng.new(i)
		var envoy := Diplomacy.Envoy.new()
		envoy.name = "Envoy"
		envoy.rival = rival
		envoy.peace = true
		envoy.skill = 3
		envoy.envoy_trait = Diplomacy.Trait.VAIN
		envoy.border = world.star
		envoy.ship = 0
		envoy.stage = Diplomacy.Stage.TALKS
		sim.diplomacy._conclude(sim, envoy, 20)
		signed += int(envoy.outcome == Diplomacy.Outcome.TREATY)
		sim.diplomacy.treaties.clear()
		sim._reports.clear()
		rival.claims.clear()
	return signed / 200.0


var _peace_made: Array


func _test_peace_talks_over_worlds() -> void:
	var made := _held_world()
	var held_sim: Simulation = made[0]
	var loser: Rival = made[1]
	_check(loser.intention == Rival.Intention.HOSTILE and held_sim.landings.stance(loser) == Rival.Intention.DEFENSIVE, "a rival bargains for its world as it did before")
	made[2].intention = Rival.Intention.HOSTILE
	_check(held_sim.landings.stance(loser) == Rival.Intention.EXPANSIONIST, "and never as a hostile one")
	made[2].settled = true
	_check(held_sim.landings.stance(loser) == Rival.Intention.HOSTILE, "until it is settled")
	made[2].settled = false
	# The council asks for peace again at once, though the Admiral refused the last envoy.
	for member in held_sim.government.councillors:
		member.faction = Councillor.Faction.DOVES
	held_sim.now = 700.0
	var refusal := Refusals.Refusal.new()
	refusal.kind = Mandate.Kind.CONTACT
	refusal.day = 699.0
	held_sim.government.refusals.list.append(refusal)
	held_sim.war._consider_peace(held_sim, loser, 700)
	_check(held_sim.war.peace_votes.size() == 1, "a world taken reopens the question of peace")
	var keep := _peace_rate(Landings.Advice.KEEP, 0)
	var give := _peace_rate(Landings.Advice.GIVE_BACK, 0)
	var keep_losing := _peace_rate(Landings.Advice.KEEP, 2)
	var give_losing := _peace_rate(Landings.Advice.GIVE_BACK, 2)
	_check(keep > 0.0 and give > keep * 1.2, "a rival signs sooner to get its world back: %.2f, %.2f" % [keep, give])
	_check(keep_losing == 0.0, "it won't sign one away unless the war went badly: %.2f" % keep_losing)
	_check_near(give_losing, give, "but always takes one back")


func _test_troops_elsewhere() -> void:
	# A lost colony falls sooner, and fewer die.
	for bitter: bool in [false, true]:
		var parts := _lost_colony(5000.0, 20.0 if bitter else 40.0)
		var sim: Simulation = parts[0]
		var lost: LostColonies.Lost = parts[1]
		_put_frigates(sim, lost.star, 1)
		lost.asked[-1 - sim.ships[-1].id] = false
		_live_lost(sim, 1)
		sim.lost_colonies.choose(sim, lost, LostColonies.Order.OCCUPY)
		var delay := ceili(sim.courier_delay(lost.star, 0.0))
		_live_lost(sim, delay + 40)
		_check(lost.is_active(), "one frigate isn't enough")
		_transports(sim, lost.star, 1, false)
		_live_lost(sim, 9)
		_check(lost.is_active(), "with a regiment it takes ten days")
		_live_lost(sim, 2)
		var colony := sim.economy.colony_at(lost.star)
		_check(lost.fate == LostColonies.Fate.OCCUPIED and colony.loyalty == 20.0, "and no longer")
		_check(absf(colony.population - 5000.0 * (0.94 if bitter else 0.98)) < 1.0, "fewer die")
	# A bigger one takes two.
	var parts := _lost_colony(150000.0)
	var lost: LostColonies.Lost = parts[1]
	_put_frigates(parts[0], lost.star, 1)
	lost.asked[-1 - parts[0].ships[-1].id] = false
	parts[0].lost_colonies.choose(parts[0], lost, LostColonies.Order.OCCUPY)
	_transports(parts[0], lost.star, 1, false)
	_live_lost(parts[0], 90)
	_check(lost.is_active(), "one regiment can't hold a colony")
	_transports(parts[0], lost.star, 1, false)
	_live_lost(parts[0], 11)
	_check(lost.fate == LostColonies.Fate.OCCUPIED, "two can")
	# One of ours is won back in fewer days, but not before the rival can answer.
	var set_up := _occupied(Colony.Stage.COLONY)
	var sim: Simulation = set_up[0]
	var occupation: Retaking.Occupation = set_up[2]
	occupation.leave_until = 370.0
	occupation.hold = 200
	_retakers(sim, occupation.star, 10)
	_transports(sim, occupation.star, 1, false)
	_run_retaking(sim, 11, 11)
	var day := 12
	while occupation.freed < 0.0 and day < 250:
		occupation.counter = Retaking.Counter.DONE
		_run_retaking(sim, day, day)
		day += 1
	_check(occupation.held_days == maxi(100, Retaking._answer_days(sim, occupation)), "half the time: %d" % occupation.held_days)
	# With the frigates beaten they hold out alone.
	set_up = _occupied()
	sim = set_up[0]
	occupation = set_up[2]
	occupation.leave_until = 370.0
	occupation.hold = 300
	var fleet := _retakers(sim, occupation.star)
	_transports(sim, occupation.star, 1, false)
	_run_retaking(sim, 11, 20)
	var held := occupation.held_days
	for ship in fleet:
		_place(ship, 0)
	var detachment := Rival.Detachment.new()
	detachment.rival = occupation.rival
	detachment.hulls = [100.0] as Array[float]
	sim.retaking.on_station(sim, detachment, occupation.star, 21)
	_check(occupation.troops_until == 111.0 and occupation.garrison.hulls.is_empty(), "troops hold a colony alone")
	sim.retaking.run_day(sim, 22)
	_check(occupation.held_days == held, "and what was won isn't lost yet")
	sim.retaking.on_station(sim, detachment, occupation.star, 111)
	_check(not occupation.garrison.hulls.is_empty(), "but not for ever")
	# Nobody asked for soldiers at a colony founded by choice.
	var pair := _lone_rival(Rival.Intention.DEFENSIVE)
	sim = pair[0]
	var colony := sim.economy.colonies[0] if not sim.economy.colonies.is_empty() else null
	if colony == null:
		var star := sim.lanes[0][0]
		colony = sim.economy.found_colony(sim, sim.stars[star], sim.stars[star].main_body, 0.0)
	_transports(sim, colony.star.id, 1, false)
	_check(sim.separatism._causes(sim, colony, false).any(func(c: Array) -> bool: return c[1] == Landings.RESENTED), "soldiers are resented there")


func _test_transports_lost() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	_run_landings(sim, 10, 10)
	var alone := _transports(sim, world.star, 1)[0]
	_run_landings(sim, 11, 11)
	_check(not alone.alive and not alone.gone, "warships destroy a transport with no frigate to cover it")
	_run_landings(sim, 12, 12 + ceili(sim.courier_delay(world.star, 0.0)))
	_check(alone.gone and sim.government._rival_notes[-1][1] == -8.0, "and the council hears")
	# Passing through, it isn't caught.
	var passing := _transports(sim, world.star, 1, false)[0]
	passing.track.legs.assign([Leg.stay(world.star, 40.0, 0.5, Leg.FOREVER)])
	_run_landings(sim, 58, 59)
	_check(passing.alive, "on its way through it isn't caught")
	passing.alive = false
	var other := _transports(sim, 0, 1)[0]
	_run_landings(sim, 60, 70)
	_check(other.alive, "elsewhere it is safe")
	made[1].at_war = false
	var visitor := _transports(sim, world.star, 1)[0]
	_run_landings(sim, 71, 73)
	_check(visitor.alive and visitor.retaking == -1, "short of war nobody fires, or lands")


func _test_conquest_mandate() -> void:
	for regime: Government.Regime in [Government.Regime.MARTIAL_HEGEMONY, Government.Regime.CONCORD]:
		var made := _conquest_war(regime)
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		sim.government.councillors[0].faction = Councillor.Faction.HAWKS
		sim.now = 365.0
		sim.landings.run_day(sim, 365)
		var asked := sim.government.mandates.filter(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.TAKE_COLONY)
		_check(asked.size() == int(regime == Government.Regime.MARTIAL_HEGEMONY), "only a state that gives orders asks for a world")
		if asked.is_empty():
			continue
		var mandate: Mandate = asked[0]
		_check(mandate.describe(sim) == "Take %s from %s" % [sim.stars[made[2].star].short_name(), rival.name] and mandate.weight() == 2.0, mandate.describe(sim))
		_check(sim.government.refusals.can_refuse(sim, mandate), "it can be refused")
		sim.landings.run_day(sim, 730)
		_check(sim.government.mandates.filter(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.TAKE_COLONY).size() == 1, "and is given once a war")
		sim.stars[made[2].star].outpost_known = true
		mandate.check(sim, false)
		_check(mandate.state == Mandate.State.MET, "it is met once the world is ours")
		mandate.state = Mandate.State.OPEN
		rival.at_war = false
		sim.landings.run_day(sim, 731)
		_check(not sim.government.mandates.has(mandate), "and lapses when the war ends")


func _test_landing_screens() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	main.sim = sim
	var frigate := _add_ship(sim, "frigate")
	var transport := _add_ship(sim, "transport")
	var envoy := _add_ship(sim, "envoy")
	for ship: Ship in [frigate, transport]:
		_place(ship, 0)
		main.refresh()
		main.select_ship(ship.id)
		main.select_star(world.star)
		var button: Button = main._system._retake
		_check(button.visible and button.text.begins_with("Attack" if ship == frigate else "Land troops"), "the order is there: " + button.text)
		button.pressed.emit()
		_check(ship.ordered_retaking == world.star and button.disabled, "one click gives it, once")
		_check(ShipList.mission(sim, ship).begins_with("Attacking" if ship == frigate else "Landing"), "and the ship list says so")
	_check(not main._system._warning.visible, "a transport needs no captain")
	main.select_ship(envoy.id)
	_check(not main._system._warning.visible, "nor does an envoy ship")
	world.taken = 9.0
	sim.landings._heard_taken(sim, world)
	main.refresh()
	main.open_council()
	var advise: Button = main._council.find_child("AdviseGiveBack", true, false)
	_check(advise != null, "the Council screen asks what to do with a world taken")
	if advise:
		advise.pressed.emit()
	_check(world.advice == Landings.Advice.GIVE_BACK, "and one click advises it")
	main.free()


# Frigates and transports at Sol, the transports in convoy with the first frigate.
func _convoy(sim: Simulation, frigates: int, transports: int) -> Array[Ship]:
	var result: Array[Ship] = []
	for i in frigates + transports:
		var ship := _add_ship(sim, "frigate" if i < frigates else "transport")
		_place(ship, 0)
		result.append(ship)
	for i in range(1, frigates):
		sim.combat.join(sim, result[i], result[0])
	for i in range(frigates, frigates + transports):
		Convoys.join(sim, result[i], result[0])
	return result


func _test_convoys_form() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	var ships := _convoy(sim, 1, 3)
	var lead := ships[0]
	_check(Convoys.known(sim, lead).size() == 2 and ships[3].escort == -1, "a frigate covers two transports and no more")
	var mate := _add_ship(sim, "frigate")
	_place(mate, 0)
	sim.combat.join(sim, mate, lead)
	Convoys.join(sim, ships[3], lead)
	_check(Convoys.transports(sim, lead).size() == 3 and Convoys.room(sim, lead) == 1, "another frigate covers two more")
	_check(Combat.known_squadron(sim, lead).size() == 2 and Combat.squadron(sim, lead).size() == 2, "transports are no part of the squadron")
	_check(not sim.can_patrol(lead), "a convoy can't patrol")
	sim.set_hunting(lead, true)
	_check(not lead.ordered_hunting, "or hunt")
	sim.combat.change_lead(sim, mate)
	_check(Convoys.known(sim, mate).size() == 3 and Convoys.transports(sim, mate).size() == 3, "a new lead ship takes the convoy over")
	sim.order_ship(mate, world.star, null, false, true)
	for ship: Ship in ships + ([mate] as Array[Ship]):
		_check(ship.track.legs.size() == 1, "nobody leaves before the order is given")
	sim.advance(12.0, false)
	for ship: Ship in ships:
		_check(ship.arrival_pending and is_equal_approx(ship.arrival_time, mate.arrival_time) and ship.arrival_star == world.star, "one order moves them all")
	sim.order_ship(ships[3], 0)
	_check(ships[3].ordered_escort == -1 and Convoys.known(sim, mate).size() == 2, "orders of its own take a transport out")
	sim.advance(30.0, false)
	_check(ships[3].escort == -1 and ships[1].escort == mate.id, "and only that one")
	# Laying up the only frigate ends the convoy.
	var others := _convoy(sim, 1, 1)
	sim.economy.lay_up(sim, others[0])
	_check(others[1].escort == -1 and others[1].ordered_escort == -1, "a lead ship laid up covers nobody")


func _test_convoy_joined_later() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	made[1].at_war = false
	var lead := _add_ship(sim, "frigate")
	var near: int = sim.lanes[0][0]
	_place(lead, near)
	lead.ordered_star = near
	lead.station = near
	var ship := _add_ship(sim, "transport")
	_place(ship, 0)
	_check(not Convoys.can_join(sim, ship, lead) and Combat.can_send_to_join(sim, ship, lead), "away from Sol it is sent to join")
	sim.combat.send_to_join(sim, ship, lead)
	_check(Convoys.room(sim, lead) == 1, "it takes its place at once")
	sim.advance(200.0, false)
	_check(ship.escort == lead.id and ship.ordered_escort == lead.id and ship.leader == -1, "it falls in, and headquarters hears")
	sim.order_ship(lead, 0)
	sim.advance(200.0, false)
	_check(ship.track.state_at(sim.now).star == 0 and lead.track.state_at(sim.now).star == 0, "and moves with the lead ship from then on")


func _test_convoy_lands() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	_run_landings(sim, 10, 10)
	var ships := _convoy(sim, 6, 4)
	for ship in ships:
		_place(ship, world.star)
	ships[0].retaking = world.star
	_force_luck(sim, 4, true)
	_run_landings(sim, 11, 30)
	_check(world.taken > 0.0 and ships.slice(6).all(func(s: Ship) -> bool: return s.alive), "one order beats the guard and lands the troops")
	# Its troops hold the ground when the last frigate has to go home.
	world.counter = Retaking.Counter.DONE
	var lead := ships[0]
	for ship in ships.slice(1, 6):
		ship.alive = false
	lead.station = world.star
	sim.combat.go_home(sim, lead, 31.0)
	_check(lead.arrival_pending and not ships[6].arrival_pending and ships[6].escort == lead.id, "troops on the ground stay when it goes for repairs")
	Convoys.catch_up(sim, ships[6], 32)
	_check(not ships[6].arrival_pending, "and don't go after it")


func _test_convoy_beaten() -> void:
	# Damaged, the last frigate takes the transports home with it.
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	_run_landings(sim, 10, 10)
	var ships := _convoy(sim, 1, 2)
	for ship in ships:
		_place(ship, world.star)
	sim.combat.go_home(sim, ships[0], 11.0)
	_check(ships[1].arrival_pending and ships[1].arrival_star == ships[0].arrival_star, "transports go with a beaten frigate")
	sim.landings._catch_transports(sim, 11)
	_check(ships[1].alive and ships[2].alive, "and aren't caught as they leave")
	# With every frigate destroyed they are on their own.
	var away := 0
	var gone := 0
	for i in 60:
		var group := _convoy(sim, 1, 2)
		for ship in group:
			_place(ship, world.star)
		var battle := Battle.new()
		battle.rival = made[1]
		battle.star = sim.stars[world.star]
		battle.day = 12
		battle.add_frigate(group[0], null, false, 0)
		group[0].alive = false
		Convoys.scatter(sim, battle, 12)
		for ship in group.slice(1):
			away += int(ship.alive and ship.arrival_pending and ship.arrival_star == 0)
			gone += int(not ship.alive)
			_check(ship.escort == -1, "the convoy is no more")
	_check(away + gone == 120 and away > 25 and away < 60, "about a third get away: %d" % away)
	var last := sim.ships[-1]
	_check(last.ordered_escort >= 0, "headquarters hasn't heard")
	_hear_until(sim, 14 + ceili(sim.courier_delay(world.star, 0.0)))
	_check(last.ordered_escort == -1 and (last.gone if not last.alive else last.ordered_star == 0), "and then has")
	# Raiders have no use for soldiers.
	var pair := _convoy(sim, 1, 1)
	for ship in pair:
		_place(ship, world.star)
	var raid := Battle.new()
	raid.star = sim.stars[world.star]
	raid.day = roundi(sim.now)
	raid.add_frigate(pair[0], null, false, 0)
	pair[0].alive = false
	Convoys.scatter(sim, raid, raid.day)
	_check(pair[1].alive and pair[1].arrival_star == 0, "raiders let them go")


func _test_convoy_screens() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	main.sim = sim
	var lead := _add_ship(sim, "frigate")
	var transport := _add_ship(sim, "transport")
	for ship: Ship in [lead, transport]:
		_place(ship, 0)
	main.refresh()
	main.select_ship(transport.id)
	var offered := sim.combat.options(sim, transport).filter(func(o: Combat.Option) -> bool: return o.move == Combat.Move.JOIN)
	_check(offered.size() == 1 and offered[0].label == "In convoy with " + lead.name, "a transport's card offers the frigate")
	main.set_formation(offered[0], transport)
	_check(Convoys.known_lead(sim, transport) == lead, "and picking it forms the convoy")
	main.select_ship(lead.id)
	main.select_star(world.star)
	_check(main._system._retake.text.begins_with("Attack and land"), main._system._retake.text)
	main._system._retake.pressed.emit()
	_check(lead.ordered_retaking == world.star and ShipList.mission(sim, ShipList.head_of(sim, transport)).begins_with("Attacking"), "one order covers both")
	main.select_ship(transport.id)
	main.select_star(world.star)
	_check(main._system._order_note.text.contains("out of the convoy"), "the form warns before splitting it")
	main.free()


func _test_convoy_saved() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var ships := _convoy(sim, 3, 4)
	sim.order_ship(ships[0], made[2].star, null, false, true)
	sim.advance(20.0, false)
	_check_saved(sim, "a convoy on its way", 200)
	_clear_saves()


func _test_landings_saved() -> void:
	var made := _conquest_war()
	var sim: Simulation = made[0]
	var world: Landings.World = made[2]
	_retakers(sim, world.star)
	_transports(sim, world.star, 4)
	sim.advance(30.0, false)
	_check_saved(sim, "troops at a rival's colony", 200)
	_clear_saves()


# The lead changed hands without headquarters hearing, and then it puts the new lead under the old one.
func _test_lead_never_loops() -> void:
	var sim := Simulation.new(42, "Middle")
	var old := _ship_of(sim, "frigate")
	var now := _add_ship(sim, "frigate")
	var third := _add_ship(sim, "frigate")
	for ship: Ship in [old, now, third]:
		_place(ship, 0)
	old.leader = now.id
	third.leader = now.id
	sim.combat.join(sim, now, old)
	_check(now.leader == old.id and old.leader == -1, "the ship headquarters named leads")
	_check(third.leader == -1, "and nobody follows a ship that follows another")
	_check(Combat.squadron(sim, now)[0] == old and Combat.squadron(sim, old).size() == 2, "so there is always one lead to find")


# ---------- Open war ----------

# A war half a year old between the Admiral and one rival, with a small colony in its reach.
func _open_war_sim(started := false) -> Array:
	var made := _war_sim()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	sim.now = 600.0
	rival.warships = 6
	if started:
		sim.open_war._begin(sim, rival, 600.0, false)
		OpenWar._set_rules(rival)
	return [sim, rival, made[2]]


func _seat_all(sim: Simulation, faction: Councillor.Faction) -> void:
	for member in sim.government.councillors:
		member.faction = faction


# A rival in a limited war that has lost this much resolve and is past its first year.
func _tired_rival(resolve: float) -> Array:
	var made := _open_war_sim()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	rival.intention = Rival.Intention.EXPANSIONIST
	rival.war_day = 100.0
	sim.overtures._last = 600
	sim.overtures.lost[rival.id] = resolve
	return [sim, rival]


func _test_rival_resolve() -> void:
	var made := _tired_rival(0.0)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var over := sim.overtures
	var advance := func(days: int) -> float:
		var before: float = over.lost[rival.id]
		var from := over._last
		for day in range(from + 1, from + days + 1):
			over.run_day(sim, day)
		return over.lost[rival.id] - before
	_check_near(advance.call(365), 8.0, "a year of a limited war")
	rival.open_war = true
	_check_near(advance.call(365), 12.0, "a year of open war")
	rival.open_war = false
	rival.losses += 2
	_check(absf(advance.call(1) - 12.0) < 0.1, "two warships sunk")
	_check(absf(advance.call(1)) < 0.1, "count once")
	var blockade := Blockades.Blockade.new()
	blockade.rival = rival
	blockade.outcome = Blockades.Outcome.SEIZED
	blockade.ended = 1.0
	sim.rivals.blockades.list.append(blockade)
	_check(absf(advance.call(1) + 8.0) < 0.1, "a colony won gives heart")
	sim.combat._lost_to.append([700.0, rival.id])
	_check(absf(advance.call(1) + 2.0) < 0.1, "so does a frigate destroyed")
	var siege := OpenWar.Siege.new()
	siege.rival = rival
	siege.held = 5
	sim.open_war.sieges.append(siege)
	_check(absf(advance.call(30) - 5.6) < 0.2, "closed yards wear it down")
	sim.open_war.sieges.clear()
	_check(not over.is_tiring(rival), "not tiring yet")
	over.lost[rival.id] = 45.0
	_check(over.is_tiring(rival), "from 40 it is")
	rival.building = 0.0
	sim.rivals._new_year(sim, rival, 1460)
	var slow := rival.building
	over.lost[rival.id] = 0.0
	rival.building = 0.0
	sim.rivals._new_year(sim, rival, 1460)
	_check(slow < rival.building and slow > 0.0, "a tiring rival builds less (%.2f, %.2f)" % [slow, rival.building])
	rival.at_war = false
	over.lost[rival.id] = 45.0
	_check(absf(advance.call(1) + 22.5) < 0.1, "the end of a war gives back half")
	_check_near(advance.call(365), -15.0, "and peace restores the rest")
	# A save from before this was kept.
	sim.overtures = Overtures.new()
	rival.at_war = true
	rival.losses = 9
	sim.overtures.run_day(sim, 3000)
	_check(sim.overtures.lost[rival.id] < 0.1, "an old save doesn't count what came before")


func _test_rival_offers_peace() -> void:
	# When it asks.
	for case: Array in [[59.0, 0, 0.0, false], [61.0, 0, 0.0, true], [61.0, 2, 0.0, false], [61.0, 0, 400.0, false]]:
		var made := _tired_rival(case[0])
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		rival.war_day += case[2]
		for i in int(case[1]):
			sim.combat._lost_to.append([500.0, rival.id])
		sim.overtures.run_day(sim, 601)
		_check((sim.overtures.offer_from(rival) != null) == case[3], "it offers only when it has had enough, isn't winning and a year has passed: %s" % [case])
	var hostile := _tired_rival(65.0)
	hostile[1].intention = Rival.Intention.HOSTILE
	hostile[0].overtures.run_day(hostile[0], 601)
	_check(hostile[0].overtures.offer_from(hostile[1]) == null, "a hostile one holds out longer")
	# What the council does with it.
	for accepts: bool in [true, false]:
		var made := _tired_rival(80.0)
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		var over := sim.overtures
		rival.losses = rival.war_losses_from + 3
		rival.clashed_heard = 590.0
		sim.war.note_sunk(rival, 590.0, 3)
		over._seen[rival.id] = [rival.losses, 0, 0, 0]
		over.run_day(sim, 601)
		var offer := over.offer_from(rival)
		_check(offer.pays and sim.diplomacy.ceasefire_with(rival) and Landings.is_barred(sim, rival), "a loser pays, and the shooting stops")
		_check(not offer.is_open(), "the council waits for the courier")
		over._heard_offer(offer, sim)
		_check(offer.is_open() and offer.deadline == sim.now + 30.0, "then it takes a month")
		_seat_all(sim, Councillor.Faction.DOVES if accepts else Councillor.Faction.HAWKS)
		_check(Overtures.would_accept(sim, offer) == accepts, "Doves take it and Hawks don't")
		var plain := Overtures.votes(sim, offer)
		sim.government.confidence = 70.0
		over.advise(sim, offer, Overtures.Advice.REFUSE)
		_check(Overtures.votes(sim, offer).y == plain.y + 2, "a trusted Admiral's advice counts twice")
		var drift := sim.government.drift.pending()
		sim.weariness.value = 50.0
		var resolve: float = over.lost[rival.id]
		over.vote(sim, offer)
		_check(offer.accepted == accepts and not rival.offering, "the council can end a war against the Admiral's advice")
		_check(rival.at_war != accepts, "and then it is over")
		if accepts:
			_check(sim.government.drift.pending() - drift == 6.0 and sim.weariness.value < 50.0, "a peace like any other")
			_check(OpenWar.PAYMENT == sim.open_war.payments(sim, sim.now + 1000.0) and sim.open_war.payments(sim, sim.now + 1200.0) == 0.0, "paid for three years")
			_check(rival.content_until >= sim.now + 730.0, "and it keeps quiet for two")
		else:
			_check(sim.government.drift.pending() - drift == -3.0 and sim.weariness.value == 55.0, "turning it down costs at home")
			_check(over.lost[rival.id] == resolve - 20.0, "and gives the rival heart")
			over.lost[rival.id] = 90.0
			over.run_day(sim, 620)
			_check(over.offer_from(rival) == null, "it doesn't ask again at once")
	# Another end to the war comes first.
	var ended := _tired_rival(80.0)
	var sim: Simulation = ended[0]
	var rival: Rival = ended[1]
	sim.overtures.run_day(sim, 601)
	rival.at_war = false
	sim.overtures.run_day(sim, 602)
	_check(sim.overtures.offer_from(rival) == null and not rival.offering, "an offer lapses with the war")
	# What the staff think, and what agents know.
	var made := _tired_rival(55.0)
	sim = made[0]
	rival = made[1]
	_check(sim.overtures.mood(sim, rival) == Overtures.Mood.FIRM, "the staff go by what Sol has heard")
	sim.intel.target = rival.id
	sim.intel.effort = Intel.Effort.values()[-1]
	_check(sim.overtures.mood(sim, rival) == Overtures.Mood.BREAKING, "agents know better")
	_check(Epilogue.write(sim).text().contains("was close to asking for peace"), "and the epilogue tells")
	# An offer under way survives a save.
	sim.overtures.lost[rival.id] = 80.0
	sim.overtures.run_day(sim, 601)
	_check_saved(sim, "a rival offering peace", 60)
	_clear_saves()


func _test_peace_offer_shown() -> void:
	var made := _tired_rival(80.0)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	sim.overtures.run_day(sim, 601)
	sim.overtures._heard_offer(sim.overtures.offer_from(rival), sim)
	var screen := CouncilScreen.new()
	root.add_child(screen)
	screen.show_council(sim)
	var given := []
	screen.peace_advised.connect(func(_offer: Overtures.Offer, advice: Overtures.Advice) -> void: given.append(advice))
	for button_name: String in ["AdvisePeace", "AdviseWar"]:
		(screen.find_child(button_name, true, false) as Button).pressed.emit()
	_check(given == [Overtures.Advice.ACCEPT, Overtures.Advice.REFUSE], "both kinds of advice can be given")
	var lines := screen.find_children("*", "Label", true, false).filter(func(l: Label) -> bool:
		return l.text.contains("weighs its offer of peace") and not l.text.contains("Your staff think"))
	_check(lines.size() == 1, "the rival's line says so")
	sim.overtures.vote(sim, sim.overtures.offer_from(rival))
	rival.at_war = true
	screen.show_council(sim)
	_check(screen.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.contains("Your staff think")),
			"without an offer it says how the rival bears up")
	screen.queue_free()
	await process_frame


func _test_open_war_starts() -> void:
	var made := _open_war_sim()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var open := sim.open_war
	rival.war_day = 500.0
	_check(not open.can_ask(sim, rival, 600.0), "not in the first half year of a war")
	rival.war_day = 400.0
	_check(open.can_ask(sim, rival, 600.0), "after that the Admiral can ask")
	_check(open.home_of(sim, rival.home) == null, "a home is safe in a limited war")
	open._consider(sim, rival, 600)
	_check(sim.war.open_motions().is_empty(), "the Hawks need a reason")
	rival.blockaded_heard = 590.0
	open._consider(sim, rival, 600)
	var motion: War.Motion = sim.war.open_motions()[0]
	_check(motion.open and not motion.requested and motion.text().contains("open war"), "and a blockade is one")
	_check(sim.war.last_motion(rival) == null and not open.can_ask(sim, rival, 610.0), "one motion at a time, apart from those for war")
	motion.outlook = War.Outlook.CAN_WIN
	var member := sim.government.councillors[0]
	var leaning := sim.war.lean(sim, motion, member, 610.0)
	motion.open = false
	_check_near(leaning - sim.war.lean(sim, motion, member, 610.0), OpenWar.lean(sim, member), "everyone is warier of it")
	motion.open = true
	_seat_all(sim, Councillor.Faction.HAWKS)
	var drift := sim.government.drift.pending()
	sim.war.vote(sim, motion, 610.0)
	_check(motion.passed and rival.open_war and rival.rules == Rival.Rules.WAR and rival.war_day == 400.0, "the vote makes it open war")
	_check_near(sim.government.drift.pending(), drift - 6.0, "and moves the state toward Force")
	_check(sim.government.conduct.acts.is_empty(), "the Admiral didn't ask for it")
	_check(open.home_of(sim, rival.home) == rival, "its home can be attacked")
	sim.rivals.motion(sim, rival, Rival.Rules.ENGAGE, Councillor.Faction.HAWKS, "to test", 2000)
	_check(rival.rules == Rival.Rules.WAR, "no other motion softens the rules")
	rival.at_war = false
	open.run_day(sim, 611)
	_check(not rival.open_war and rival.rules == Rival.Rules.DEFEND and open.records[0].ended == 611.0, "it ends with the war")

	# Started by the rival.
	made = _open_war_sim()
	sim = made[0]
	rival = made[1]
	rival.intention = Rival.Intention.DEFENSIVE
	for i in 100:
		sim.open_war._rival_considers(sim, rival, 600)
	_check(not rival.open_war, "a defensive rival never starts it")
	rival.intention = Rival.Intention.HOSTILE
	rival.warships = Mandate.frigates(sim) - 1
	for i in 100:
		sim.open_war._rival_considers(sim, rival, 600)
	_check(not rival.open_war, "nor one weaker than the fleet")
	rival.warships = 10
	drift = sim.government.drift.pending()
	for i in 100:
		sim.open_war._rival_considers(sim, rival, 600)
	_check(rival.open_war and sim.open_war.records.size() == 1 and sim.open_war.records[0].by_rival, "a strong hostile one does")
	_check(rival.rules == Rival.Rules.ENGAGE, "headquarters hasn't heard")
	_hear_until(sim, 900.0)
	_check(rival.rules == Rival.Rules.WAR and sim.government.drift.pending() == drift, "then the rules change, and the state doesn't move")


func _test_open_war_campaign() -> void:
	var made := _open_war_sim(true)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var star: int = made[2]
	var open := sim.open_war
	_seen(sim)
	_check(star >= 0 and open.next_target(sim, rival, 3) == star, "it goes for the colony in reach")
	var colony := sim.economy.colony_at(star)
	colony.stage = Colony.Stage.CORE_WORLD
	_check(open.next_target(sim, rival, 3) < 0, "but not for a core world")
	colony.stage = Colony.Stage.OUTPOST
	rival.open_war = false
	_check(not open.campaign(sim, rival, 600), "nor in a limited war")
	rival.open_war = true
	var frigate := _add_ship(sim, "frigate")
	var second := _add_ship(sim, "frigate")
	var third := _add_ship(sim, "frigate")
	for ship: Ship in [frigate, second, third]:
		_place(ship, star)
	_seen(sim)
	_check(open.next_target(sim, rival, 3) < 0, "enough frigates on guard put it off")
	for ship: Ship in [frigate, second, third]:
		_place(ship, 0)
	_seen(sim)
	rival.step = Rival.Step.QUIET
	rival.refused_day = -1000.0
	_check(open.campaign(sim, rival, 600), "it sails without an ultimatum")
	var blockade := sim.rivals.blockades.of(rival)
	_check(blockade != null and blockade.star == star and blockade.warships >= 2 and blockade.warships <= 3, "with two or three warships")
	_check(not open.campaign(sim, rival, 610), "one blockade at a time")
	_check(open.next_target(sim, rival, 3) < 0, "and nobody else goes for that colony meanwhile")
	Blockades._end(blockade, Blockades.Outcome.LIFTED, 700)
	rival.shadow.track.legs.assign([Leg.stay(rival.home, 1.0, 0.0, Leg.FOREVER)])
	rival.shadow.home_by = 700.0
	_check(not open.campaign(sim, rival, 800) and open.campaign(sim, rival, 900), "half a year between them")
	made = _open_war_sim(true)
	made[1].warships = 4
	made[1].home_attacked = 590.0
	_seen(made[0])
	var kept: int = ceili(4 * OpenWar.HOME_SHARE * made[1].trait_of("home_guard"))
	_check(made[0].open_war.campaign(made[0], made[1], 600) == (4 - kept >= 2), "it keeps more at home once that was attacked")
	made[1].warships = 0
	made[1].building = 0.0
	made[1].closed_days = Economy.YEAR
	made[0].rivals._new_year(made[0], made[1], 730)
	_check(made[1].building == 0.0 and made[1].closed_days == 0, "idle yards build nothing")
	made[1].building = 5.0
	made[1].limit_until = 2000.0
	made[0].rivals._new_year(made[0], made[1], 1095)
	_check(made[1].warships == 3, "and a limit on its warships holds")


# Days pass at a rival's home.
func _run_siege(sim: Simulation, from: int, until: int) -> void:
	for day in range(from, until + 1):
		sim.open_war.run_day(sim, day)
		_hear_until(sim, day)


func _test_open_war_home() -> void:
	var made := _open_war_sim(true)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var open := sim.open_war
	var fleet: Array[Ship] = []
	for i in 6:
		var ship := _add_ship(sim, "frigate")
		_place(ship, rival.home)
		fleet.append(ship)
	_check(open.can_order(sim, fleet[0], rival.home) and not open.can_order(sim, _add_ship(sim, "transport"), rival.home), "frigates can attack it, troops can't land")
	_run_siege(sim, 601, 601)
	_check(open.sieges.is_empty() and rival.warships == 6, "nothing happens without the order")
	for ship in fleet:
		ship.retaking = rival.home
	rival.warships = 1
	_run_siege(sim, 602, 602)
	var siege := open.siege_of(rival)
	_check(siege != null and rival.home_attacked == 602.0, "with it, the fleet attacks")
	_check(rival.warships >= 0 and rival.losses <= 1, "the yard defenses don't count as warships")
	# As if they had won.
	siege.beaten = true
	siege.silenced = true
	siege.fought = 602.0
	rival.warships = 2
	rival.shadow.track.legs.assign([Leg.stay(rival.home, 1.0, 0.0, Leg.FOREVER)])
	rival.garrisoned = 2
	for ship in fleet:
		ship.alive = true
		_place(ship, rival.home)
		ship.retaking = rival.home
	_run_siege(sim, 603, 610)
	_check(siege.held == 8 and rival.closed_days == 8 and open.yards_closed(rival), "holding orbit closes the yards: %d" % siege.held)
	_run_siege(sim, 611, 602 + OpenWar.BREAK_DAYS)
	var offer := open.offer_from(rival)
	_check(offer != null and not open.is_fought(sim, rival), "after %d days it asks for terms, and stops fighting" % OpenWar.BREAK_DAYS)
	_check(not offer.is_open() or offer.heard >= offer.made, "headquarters hears later")
	_check(sim.government.drift.totals.get("attacked a home", 0.0) == -4.0, "attacking a home moves the state once")
	var last := _open_war_sim(true)
	last[1].warships = 0
	_run_siege(last[0], 601, 601)
	_check(last[0].open_war.offer_from(last[1]) != null, "so does a rival with no warships left")


func _offered(sim: Simulation, rival: Rival) -> OpenWar.Offer:
	sim.open_war._sue(sim, rival, 600, "To test.")
	var offer := sim.open_war.offer_from(rival)
	sim.open_war._heard_offer(offer, sim)
	return offer


func _test_open_war_won() -> void:
	for term: OpenWar.Term in [OpenWar.Term.COLONY, OpenWar.Term.REPARATIONS, OpenWar.Term.LIMIT]:
		var made := _conquest_war()
		var sim: Simulation = made[0]
		var rival: Rival = made[1]
		var world: Landings.World = made[2]
		sim.now = 600.0
		sim.open_war._begin(sim, rival, 300.0, false)
		OpenWar._set_rules(rival)
		_seat_all(sim, {OpenWar.Term.COLONY: Councillor.Faction.HAWKS, OpenWar.Term.REPARATIONS: Councillor.Faction.INDUSTRIALISTS,
				OpenWar.Term.LIMIT: Councillor.Faction.DOVES}[term])
		var offer := _offered(sim, rival)
		_check(sim.open_war.leading(sim, offer) == term, "each faction wants its own terms")
		sim.government.confidence = 50.0
		var world_star := sim.open_war.prize(sim, rival).star
		_run_siege(sim, 601, 630)
		_check(offer.chosen == term and not rival.at_war and not rival.open_war, "the council chooses, and the war is over")
		_check(sim.government.confidence == 56.0 and sim.open_war.records[0].won, "to the Admiral's credit")
		_check(rival.content_until > sim.now and rival.rules == Rival.Rules.DEFEND, "it keeps to itself for a while")
		match term:
			OpenWar.Term.COLONY:
				_check(sim.economy.colony_at(world_star) != null and sim.stars[world_star].rival < 0 and world != null, "a colony changes hands")
				_check(sim.landings.at(world_star).settled, "for good")
			OpenWar.Term.REPARATIONS:
				_check(sim.open_war.payments(sim, sim.now) == 4.0 and sim.open_war.payments(sim, sim.now + 5.0 * Economy.YEAR) == 0.0, "it pays for five years")
				rival.at_war = true
				_check(sim.open_war.payments(sim, sim.now) == 0.0, "but not in another war")
			_:
				_check(rival.warships == 3 and rival.limit_until > sim.now, "it scraps all but three warships")
	# The Admiral's advice.
	var made := _conquest_war()
	var sim: Simulation = made[0]
	made[1].open_war = true
	var offer := _offered(sim, made[1])
	for i in 7:
		sim.government.councillors[i].faction = [Councillor.Faction.HAWKS, Councillor.Faction.DOVES, Councillor.Faction.INDUSTRIALISTS][i % 3]
	sim.government.confidence = 70.0
	sim.open_war.advise(sim, offer, OpenWar.Term.REPARATIONS)
	_check(sim.open_war.votes(sim, offer)[OpenWar.Term.REPARATIONS] == 4 and sim.open_war.leading(sim, offer) == OpenWar.Term.REPARATIONS, "it counts as two votes")
	made[1].at_war = false
	sim.open_war.run_day(sim, 601)
	_check(offer.lapsed and not offer.is_open(), "an offer lapses if the war ends some other way")


func _test_open_war_lost() -> void:
	var made := _open_war_sim(true)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var star: int = made[2]
	var open := sim.open_war
	for i in 6:
		_add_ship(sim, "frigate")
	_seen(sim)
	_check(not open.is_beaten(sim, rival), "a fleet as strong as the rival's isn't beaten")
	for i in 2:
		var blockade := Blockades.Blockade.new()
		blockade.rival = rival
		blockade.star = star
		blockade.outcome = Blockades.Outcome.SEIZED
		blockade.ended_heard = 610.0
		sim.rivals.blockades.list.append(blockade)
	_check(open.is_beaten(sim, rival), "it is after two colonies are lost")
	sim.rivals.blockades.list.clear()
	for ship in sim.ships:
		if ship.role == "frigate":
			ship.gone = true
			ship.alive = false
	_check(open.is_beaten(sim, rival), "or with too few frigates left")
	_seat_all(sim, Councillor.Faction.DOVES)
	sim.government.confidence = 50.0
	open._consider_giving_in(sim, rival, 700)
	_check(not open.is_fought(sim, rival) and rival.at_war, "the council gives in, and its answer is on the way")
	_hear_until(sim, 1000.0)
	_check(not rival.at_war and open.records[0].lost and sim.stars[star].rival == rival.id, "the rival takes a colony, and the war is over")
	_check(sim.government.confidence < 43.0, "at the Admiral's cost")
	# A rival that lost a world gets that one back, and no other.
	made = _conquest_war()
	made[2].taken = 9.0
	made[0].landings._heard_taken(made[0], made[2])
	made[0].open_war._begin(made[0], made[1], 10.0, true)
	made[0].open_war._yielding[made[1].id] = 10
	var colonies: int = made[0].economy.colonies.size()
	made[0].open_war._heard_defeat(made[0], made[1])
	_check(made[0].economy.colonies.size() == colonies - 1 and made[0].stars[made[2].star].rival == made[1].id, "a world taken goes back, and nothing else")
	made = _open_war_sim(true)
	_seat_all(made[0], Councillor.Faction.HAWKS)
	made[1].war_day = 590.0
	made[1].clashed_heard = 600.0
	for ship: Ship in made[0].ships:
		ship.gone = ship.gone or ship.role == "frigate"
		ship.alive = not ship.gone
	made[0].open_war._consider_giving_in(made[0], made[1], 700)
	_check(made[0].open_war.is_fought(made[0], made[1]), "Hawks fight on")


func _test_open_war_saved() -> void:
	var made := _open_war_sim(true)
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	# Saved games run on a clock of their own, from the start.
	_offered(sim, rival).deadline = 30.0
	_check_saved(sim, "a rival asking for terms", 60)
	_check(sim.open_war.offers[0].chosen != OpenWar.Term.NONE, "and the council still chooses: %s" % sim.open_war.offers[0].lapsed)
	_clear_saves()


func _test_open_war_screens() -> void:
	var made := _open_war_sim()
	var sim: Simulation = made[0]
	var rival: Rival = made[1]
	var main: Control = load("res://ui/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.sim = sim
	var council: CouncilScreen = main._council
	council.open(sim)
	await process_frame
	var ask: Button = council.find_child("AskOpenWar", true, false)
	_check(ask != null, "the Council screen offers open war")
	ask.pressed.emit()
	await process_frame
	_check(sim.war.open_motions().size() == 1 and sim.war.open_motions()[0].requested, "and asks for it")
	sim.war.motions.clear()
	sim.open_war._begin(sim, rival, 600.0, false)
	OpenWar._set_rules(rival)
	var offer := _offered(sim, rival)
	council.open(sim)
	await process_frame
	var advise: Button = council.find_child("AdviseReparations", true, false)
	_check(advise != null, "a beaten rival's terms are on it")
	advise.pressed.emit()
	await process_frame
	_check(offer.advice == OpenWar.Term.REPARATIONS, "with a button for each")
	sim.open_war.offers.clear()
	var frigate := _add_ship(sim, "frigate")
	_place(frigate, 0)
	main.refresh()
	main.select_ship(frigate.id)
	main.select_star(rival.home)
	var button: Button = main._system._retake
	_check(button.visible and button.text.contains("home"), "the order form attacks its home")
	button.pressed.emit()
	_check(frigate.ordered_retaking == rival.home and button.disabled, "one click gives the order")
	_check(ShipList.mission(sim, frigate).begins_with("Attacking"), "and the ship list says so")
	main.free()


# The staff grant a captain's request, unless it would leave a post empty or call off an operation.
func _test_standing_repairs() -> void:
	var sim := _with_clan(1)
	var star := sim.lanes[0][0]
	var frigate := _ship_of(sim, "frigate")
	var orders := sim.standing
	sim.order_ship(frigate, star)
	sim.advance(300.0, false)
	var ask := func() -> void:
		frigate.hull = 4.0
		frigate.known_hull = 4.0
		frigate.request_known = true
	ask.call()
	sim.advance(2.0, false)
	_check(frigate.request_known, "without the order they ask")
	orders.repairs = StandingOrders.Repairs.GRANT
	sim.advance(2.0, false)
	_check(frigate.request_known and orders.why_not_repair(sim, frigate).ends_with("would have no frigate"), "the only frigate at its post is left to the Admiral")
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "asking" and i.text.contains("would have no frigate")), "and the inbox says why")
	orders.empties_posts = true
	frigate.ordered_retaking = star
	_check(orders.why_not_repair(sim, frigate) != "", "an operation is always left to the Admiral")
	frigate.ordered_retaking = -1
	var before := sim.roster.captain_of(frigate).relationship
	sim.advance(2.0, false)
	_check(not frigate.request_known and frigate.damage_known and frigate.ordered_star == 0, "otherwise it is granted")
	_check(sim.roster.captain_of(frigate).relationship == before, "which is no refusal")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.begins_with("By your standing orders")), "and it is on the log")
	# A second frigate there keeps the post.
	var pair := _with_clan(1)
	var first := _ship_of(pair, "frigate")
	var second := Ship.new(pair.ships.size(), "Second", "frigate")
	pair.ships.append(second)
	for one: Ship in [first, second]:
		_place(one, star)
		one.ordered_star = star
	pair.advance(100.0, false)
	_check(pair.standing.why_not_repair(pair, first) == "", "nor does the post stand empty with another frigate there")
	second.damage_known = true
	second.ordered_star = 0
	_check(pair.standing.why_not_repair(pair, first) != "", "unless that one is going home too")


func _test_standing_tours() -> void:
	var made := func() -> Array:
		var sim := Simulation.new(42, "Middle")
		sim.raiders.clear()
		sim.roster.danger = 0.0
		var ship := _ship_of(sim, "survey")
		var old := sim.roster.captain_of(ship)
		old.rank = Officer.Rank.LT_COMMANDER
		old.took_command = -4.0 * Economy.YEAR
		for other in sim.roster.serving():
			if other != old:
				other.rank = Officer.Rank.COMMODORE
		for i in 2:
			sim.roster.recruit(sim, sim.roster.candidates[0])
			sim.roster.officers[-1].skills.fill(3 + i)
			sim.roster.officers[-1].traits.clear()
		# The better one has waited less.
		sim.roster.officers[-2].idle_since = -100.0
		sim.roster.officers[-1].idle_since = -50.0
		return [sim, ship, old, sim.roster.officers[-2], sim.roster.officers[-1]]
	var game: Array = made.call()
	var sim: Simulation = game[0]
	var ship: Ship = game[1]
	var old: Officer = game[2]
	sim.advance(3.0, false)
	_check(sim.roster.captain_of(ship) == old, "without the order nobody is relieved")
	sim.standing.tours = StandingOrders.Tours.AT_SOL
	var felt: float = old.relationship
	var better: float = game[4].relationship
	sim.advance(2.0, false)
	_check(sim.roster.captain_of(ship) == game[3], "the one who has waited longest takes over, not the best")
	_check(old.status == Officer.Status.IDLE and old.relationship == felt and game[4].relationship == better, "and nobody minds")
	_check(sim.log_entries.any(func(e: Simulation.LogEntry) -> bool: return e.text.contains("has taken over") and e.kind == Alerts.Kind.OFFICER), "the Admiral hears of it")

	# Away from Sol.
	for work: String in ["explore", "stay"]:
		game = made.call()
		sim = game[0]
		ship = game[1]
		var star := sim.lanes[0][0]
		if work == "explore":
			sim.set_exploring(ship, true)
		else:
			sim.order_ship(ship, star)
		sim.advance(150.0, false)
		sim.standing.tours = StandingOrders.Tours.AT_SOL
		sim.advance(5.0, false)
		_check(sim.roster.captain_of(ship) == game[2] and sim.standing.errands.is_empty(), "%s: one away from Sol is left alone" % work)
		sim.standing.tours = StandingOrders.Tours.CALL_HOME
		for i in 200:
			if not sim.standing.errands.is_empty():
				break
			sim.advance(1.0, false)
		_check(sim.standing.errands.size() == 1 and ship.ordered_star == 0, "%s: unless it is to be called home" % work)
		DirAccess.make_dir_recursive_absolute(SaveGame.folder)
		SaveGame.save(sim, SaveGame.Kind.QUICK, "Quick save")
		var again := SaveGame.open(SaveGame.quick_save().path).sim
		_check(again.standing.tours == StandingOrders.Tours.CALL_HOME and again.standing.errands[0].order == again.ships[ship.id].orders.back(), "%s: a save keeps it" % work)
		for i in 400:
			if sim.standing.errands.is_empty():
				break
			sim.advance(1.0, false)
		_check(sim.roster.captain_of(ship) == game[3], "%s: it changes officers at Sol" % work)
		_check(ship.ordered_exploring if work == "explore" else ship.ordered_star == star, "%s: and goes back to what it did" % work)

	# Another order ends the errand.
	game = made.call()
	sim = game[0]
	ship = game[1]
	sim.order_ship(ship, sim.lanes[0][0])
	sim.standing.tours = StandingOrders.Tours.CALL_HOME
	for i in 300:
		if not sim.standing.errands.is_empty():
			break
		sim.advance(1.0, false)
	sim.order_ship(ship, sim.lanes[0][1])
	sim.advance(1.0, false)
	_check(sim.standing.errands.is_empty() and ship.ordered_star == sim.lanes[0][1], "the Admiral's own order comes first")
	# Nobody to take over.
	game = made.call()
	sim = game[0]
	for one: Officer in [game[3], game[4]]:
		one.skills.fill(1)
	sim.standing.tours = StandingOrders.Tours.CALL_HOME
	sim.advance(3.0, false)
	_check(sim.roster.captain_of(game[1]) == game[2] and sim.standing.why_not_relieve(sim, game[2]) == "nobody ashore suits it", "a poor fit never takes over")
	_check(Attention.gather(sim).any(func(i: Attention.Item) -> bool: return i.kind == "tour" and i.text.contains("nobody ashore suits it")), "and the inbox says why")


func _test_standing_menu() -> void:
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main.get_node("%CouncilScreen").close()
	var menu: StandingMenu = main.find_child("StandingOrders", true, false)
	_check(menu._repairs[0].button_pressed and menu._tours[0].button_pressed and menu._posts.disabled, "at first the staff ask")
	menu._repairs[1].pressed.emit()
	menu._tours[2].pressed.emit()
	menu._posts.button_pressed = true
	var orders: StandingOrders = main.sim.standing
	_check(orders.repairs == StandingOrders.Repairs.GRANT and orders.tours == StandingOrders.Tours.CALL_HOME and orders.empties_posts, "the choices reach the staff")
	main.new_sector()
	_check(main.sim.standing.repairs == StandingOrders.Repairs.ASK and menu._repairs[0].button_pressed and not menu._posts.button_pressed, "a new game starts without them")
	main.queue_free()


# Ship, destination, price and Send are in one place that never scrolls away, and a patrol is planned and sent there.
func _test_order_dock() -> void:
	var before := root.size
	root.size = Vector2i(1440, 900)
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main.get_node("%CouncilScreen").close()
	var sim: Simulation = main.sim
	var form: SystemPanel = main._system
	var dock: OrderDock = main.get_node("%Orders")
	var title: Label = main.get_node("%OrderTitle")
	var frigate := _ship_of(sim, "frigate")
	var stars := sim.lanes[0]
	main.select_ship(frigate.id)
	_check(dock.is_visible_in_tree() and title.text == frigate.name and not form._send.visible and not form.patrol.visible, "with no star picked it only names the ship")
	main.select_star(stars[0])
	_check(title.text == "%s → %s" % [frigate.name, sim.stars[stars[0]].short_name()], "then also where it would go")
	_check(form._send.is_visible_in_tree() and not form._legs.visible, "with the button, and the legs folded")
	form._legs_toggle.pressed.emit()
	_check(form._legs.visible, "which a click unfolds")
	form._legs_toggle.pressed.emit()
	for role: String in ["frigate", "colony", "cargo", "survey"]:
		main.select_ship(_ship_of(sim, role).id)
		for i in 5:
			await process_frame
		var panel: Control = dock.get_parent_control()
		_check(panel.get_global_rect().grow(1.0).encloses(dock.get_global_rect()), "%s: the form stays inside the panel" % role)
		_check(dock.size.y < panel.size.y * 0.7, "%s: and leaves room for the system: %d of %d" % [role, dock.size.y, panel.size.y])
		_check(not form._send.visible or panel.get_global_rect().encloses(form._send.get_global_rect()), "%s: the button is always in view" % role)
	main.select_ship(frigate.id)
	_check(form.sends_at_once and form._send.theme_type_variation == &"Primary", "a plain order is ready to go")
	form.patrol._add.pressed.emit()
	_check(frigate.patrol_draft == [stars[0]] and form.patrol._send.disabled and not form.patrol._add.visible, "one system is no patrol yet")
	main.select_star(stars[1])
	form.patrol._add.pressed.emit()
	_check(not form.patrol._send.disabled and form.patrol._send.theme_type_variation == &"Primary" and not form._send.visible, "with two it can go, and the form is about nothing else")
	main.order_to(stars[1])
	_check(frigate.patrol_draft.size() == 2 and frigate.unconfirmed_orders() == 0, "a right-click now sends nothing")
	sim.roster.captain_of(frigate).took_command = -5.0 * Economy.YEAR
	main._choose_text_size(150)
	main.refresh()
	for i in 12:
		await process_frame
	_check(form._warning.visible and form._warning.text.contains("tour"), "a tour that is over is in plain sight")
	var layout: Control = main.get_node("Layout")
	_check(layout.get_combined_minimum_size().y <= main.size.y + 1.0, "large text never pushes the screen out of the window: %d of %d" % [layout.get_combined_minimum_size().y, main.size.y])
	main._choose_text_size(100)
	sim.roster.captain_of(frigate).took_command = 0.0
	main.refresh()
	(form.patrol._stops.get_child(0) as Button).pressed.emit()
	_check(frigate.patrol_draft == [stars[1]] and form.patrol._stops.get_child_count() == 1, "a click takes a stop off")
	main.select_star(stars[0])
	form.patrol._add.pressed.emit()
	form.patrol._send.pressed.emit()
	_check(frigate.ordered_patrol == [stars[1], stars[0]] and frigate.patrol_draft.is_empty(), "and the patrol is sent from there")
	_check(form.patrol._send.text == "Stop patrolling", "where it can be stopped again")
	form.patrol._send.pressed.emit()
	_check(frigate.ordered_patrol.is_empty(), "which it is")
	main.queue_free()
	root.size = before
	await process_frame


# Couriers follow headquarters' timetable and give nothing away.
func _test_couriers() -> void:
	var sim := Simulation.new(42, "Middle")
	sim.raiders.clear()
	sim.rivals.list.clear()
	sim.roster.danger = 0.0
	var ship := _ship_of(sim, "frigate")
	var near := sim.lanes[0][0]
	sim.order_ship(ship, near)
	var trip: CourierOrder = ship.orders.back()
	_check(Couriers.of_ship(sim, ship).is_empty(), "no courier to a ship at Sol")
	_check(trip.arrives > sim.now and trip.word_due > trip.arrives, "but a day to expect it, and word of it")
	sim.advance(trip.arrives + 1.0, false)
	var found := Couriers.of_ship(sim, ship)
	_check(found.size() == 1 and found[0].kind == Couriers.Kind.ARRIVAL and found[0].star == near and not found[0].is_outbound(), "then word of its arrival is on the way")
	sim.advance(trip.word_due - sim.now + 2.0, false)
	_check(Couriers.of_ship(sim, ship).is_empty() and Couriers.awaited_trip(sim, ship) == null, "until it comes")
	# An order to a ship far off.
	sim.order_ship(ship, 0)
	var order: CourierOrder = ship.orders.back()
	found = Couriers.of_ship(sim, ship)
	_check(found.size() == 1 and found[0].kind == Couriers.Kind.ORDER and found[0].star == near and found[0].is_outbound(), "orders travel out")
	_check_near(found[0].progress(sim.now), 0.0, "from Sol")
	_check_near(found[0].progress(order.delivered), 1.0, "to the ship")
	_check(ShipCard.courier_notes(sim, ship)[0].begins_with("Orders reach it about Day %d" % roundi(order.delivered)), "the card says when")
	# It is lost before they reach it: nothing on the map says so.
	ship.alive = false
	sim.advance(order.delivered - sim.now + 1.0, false)
	found = Couriers.of_ship(sim, ship)
	_check(found.size() == 1 and found[0].kind == Couriers.Kind.ANSWER and not found[0].is_outbound(), "a lost ship still seems to answer")
	sim.advance(order.answer_due() - sim.now + 12.0, false)
	_check(Couriers.of_ship(sim, ship).filter(func(c: Couriers.Courier) -> bool: return c.kind == Couriers.Kind.ANSWER).is_empty(), "until the answer is due")
	_check(ShipCard.courier_notes(sim, ship)[0].contains("days late"), "and then the card says how late it is: %s" % [ShipCard.courier_notes(sim, ship)])
	ship.gone = true
	_check(Couriers.of_ship(sim, ship).is_empty(), "once the loss is known nothing is expected")

	# Dates go by where the ship was last reported, and never by where it is.
	var dates: Array[float] = []
	var logged: Array[String] = []
	for moved: bool in [false, true]:
		sim = Simulation.new(42, "Middle")
		ship = _ship_of(sim, "frigate")
		_place(ship, near)
		sim.advance(200.0, false)
		if moved:
			# It left ten days ago, of which no word can have come.
			ship.track.legs.assign([Leg.stay(near, 0.0, 0.0, sim.now - 10.0), Leg.stay(Array(sim.hops).find(2), 0.0, sim.now - 10.0, Leg.FOREVER)])
			sim._known_cache.clear()
		sim.set_stance(ship, Ship.Posture.AGGRESSIVE, Ship.Withdraw.HALF)
		order = ship.orders.back()
		dates.append(order.expected)
		logged.append(sim.log_entries[0].text)
		_check((absf(order.delivered - order.expected) > 1.0) == moved, "the courier itself goes by the truth")
		_check(not order.is_rough, "and headquarters thinks it is at anchor")
	_check(dates[0] == dates[1] and logged[0] == logged[1], "the same day is shown either way: %s" % [dates])
	sim = Simulation.new(42, "Middle")
	ship = _ship_of(sim, "frigate")
	sim.order_ship(ship, near)
	sim.advance(20.0, false)
	sim.order_ship(ship, sim.lanes[0][1])
	_check(ship.orders.back().is_rough and ShipCard.courier_notes(sim, ship)[0].contains("weeks off"), "a ship on the move makes for a rough date, and the card says so")
	# Orders from a save made before these dates were kept have none.
	ship.orders.assign([CourierOrder.new(sim.now, sim.now + 30.0, near)])
	_check(ShipCard.courier_notes(sim, ship) == (["Orders not confirmed yet"] as Array[String]) and Couriers.of_ship(sim, ship).is_empty(), "an older save's orders show no date")


# The Chief of Staff's tour can be followed to its end with nothing but its own buttons.
func _test_first_steps() -> void:
	var before := root.size
	root.size = Vector2i(1440, 900)
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main.get_node("%CouncilScreen").close()
	var sim: Simulation = main.sim
	sim.raiders.clear()
	sim.roster.danger = 0.0
	_check(not main._tour.visible, "there is no tour unless it is asked for")
	main.on_tour = true
	main.refresh()
	for i in 4:
		await process_frame
	var tour: TourCard = main._tour
	_check(tour.is_visible_in_tree() and main.get_node("%Hint").self_modulate.a == 0.0, "the tour takes the place of the hint")
	_check(not tour.get_global_rect().intersects(main.get_node("%ZoomIn").get_global_rect()) and main._maps.get_global_rect().encloses(tour.get_global_rect()),
			"and keeps inside the map: %s" % tour.get_global_rect())
	_check(main._view().tour, "a saved game keeps it")
	for i in 4:
		main._feed.post(sim.log_entries[0], "Something long enough to take up a few lines of the little room there is. ".repeat(2), true)
	main._maps.size.y = 420.0
	for i in 4:
		await process_frame
	main._feed._process(0.0)
	var news: Array = main._feed.get_children().filter(func(l: Control) -> bool: return l.visible)
	_check(news.size() < 4 and news.all(func(l: Control) -> bool: return l.position.y + main._feed.position.y + l.get_combined_minimum_size().y <= tour.position.y),
			"news that has no room above the tour is hidden: %d lines left" % news.size())
	main._feed.clear()
	main.get_node("Layout/Body").queue_sort()
	for i in 4:
		await process_frame
	var parts: Array[int] = []
	var orders := 0
	while sim.now < 365.0 * 4.0 and not tour._lesson.is_last:
		if parts.is_empty() or parts[-1] != tour._lesson.part:
			parts.append(tour._lesson.part)
		if tour._lesson.ship and tour._lesson.action:
			var ship := tour._lesson.ship
			tour._action.pressed.emit()
			_check(main._selected_ship == ship.id and main._selected_star == tour._lesson.star.id, "“Show me” selects the ship and the star")
			_check(main._system._send.is_visible_in_tree() and not main._system._send.disabled, "and the order is ready to send: %s" % tour._words.text)
			main._system._send.pressed.emit()
			orders += 1
			_check(tour._lesson.ship != ship or tour._lesson.is_last, "sending it moves the tour on: %s" % tour._words.text)
		sim.advance(10.0, false)
		if sim.readiness.draft():
			sim.readiness.approve(sim)
		main.refresh()
	_check(tour._lesson.is_last and parts[0] == FirstSteps.Part.SURVEY and FirstSteps.Part.SETTLE in parts and FirstSteps.Part.SUPPLY in parts and orders >= 4,
			"survey, settle, supply, done: %s on Day %d, %d orders" % [parts, sim.now, orders])
	_check(tour._action.text == "Thank you" and not tour._leave.visible, "then they take their leave")
	main._inbox.toggle()
	main._show_tour()
	_check(not main._inbox.is_open() or not tour.visible, "they never speak in two places at once")
	DirAccess.make_dir_recursive_absolute(GroupedList.settings_path().get_base_dir())
	main.end_tour()
	_check(not tour.visible and not main._title.guided and main._had_tour(), "and the next new game doesn't offer the tour by itself")
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	file.erase_section("tour")
	file.save(GroupedList.settings_path())
	main.queue_free()
	await process_frame
	root.size = before

	# Where people of the Rush live, settlers won't land, so it is no world to send them to.
	sim = Simulation.new(42, "Middle")
	var lost := sim.lost_colonies.list[0]
	var taken := sim.stars[lost.star]
	taken.world = "marginal"
	taken.survey_known = true
	_check(Attention.has_world_to_settle(sim), "as long as nobody knows of them it seems free")
	lost.heard = sim.now
	_check(not Attention.has_world_to_settle(sim), "but not once they are found")
	var found := FirstSteps.lesson(sim)
	_check(found.part == FirstSteps.Part.SURVEY and found.text.contains("came in the Rush") and found.star != taken, "the tour says why, and sends a survey ship on: %s" % found.text)
	# A colony ship that got there before the news waits for orders.
	var settlers := _ship_of(sim, "colony")
	_place(settlers, taken.id)
	settlers.ordered_star = taken.id
	sim.advance(200.0, false)
	_check(FirstSteps.lesson(sim).part == FirstSteps.Part.SURVEY, "the tour doesn't wait for a landing that won't happen")
	var free := _first_site(sim)
	if free.id == taken.id or sim.lost_colonies.holds(free.id):
		free = sim.stars.filter(func(s: StarSystem) -> bool: return s.id != 0 and s.rival < 0 and not sim.lost_colonies.holds(s.id))[0]
		free.world = "good"
	free.survey_known = true
	found = FirstSteps.lesson(sim)
	_check(found.part == FirstSteps.Part.SETTLE and found.star == free and found.ship == settlers, "and sends that ship on once there is a free world: %s" % found.text)

	# What is missing has to be built first.
	sim = Simulation.new(42, "Middle")
	_ship_of(sim, "colony").gone = true
	for ship in sim.ships:
		if ship.role == "survey":
			ship.gone = true
	var lesson := FirstSteps.lesson(sim)
	_check(lesson.build == "survey" or lesson.text.contains("no money"), "without survey ships it says to build one: %s" % lesson.text)
	var site := _first_site(sim)
	site.survey_known = true
	lesson = FirstSteps.lesson(sim)
	_check(lesson.part == FirstSteps.Part.SETTLE and (lesson.build == "colony" or lesson.text.contains("no money")), "and the same for a colony ship: %s" % lesson.text)
	sim.economy.funds = 100.0
	sim.economy.build(sim, "colony")
	_check(FirstSteps.lesson(sim).text.contains("being built") and FirstSteps.lesson(sim).action == "", "and then to wait for it")


func _test_first_times() -> void:
	var before := root.size
	root.size = Vector2i(1440, 900)
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await process_frame
	main.get_node("%CouncilScreen").close()
	var sim: Simulation = main.sim
	var tour: TourCard = main._tour
	main.on_tour = true
	main.explains = true
	main.refresh()
	_check(tour._lesson.topic < 0 and not tour._understood.visible, "the first step comes before anything else")
	while tour._lesson.topic < 0 and tour._lesson.ship and tour._lesson.action:
		tour._action.pressed.emit()
		main._system._send.pressed.emit()
	_check(tour._lesson.topic == FirstTimes.Topic.MANDATES and tour._understood.visible, "then, while the ships are away, the mandates: %s" % tour._words.text)
	tour._action.pressed.emit()
	for i in 4:
		await process_frame
	_check(main._mandates.is_open() and tour.visible and tour.modulate.a == 1.0 and tour._lesson.topic == FirstTimes.Topic.MANDATES, "“Show me” opens them, and the words stay")
	_check(not main._mandates.get_global_rect().intersects(tour.get_global_rect()), "next to each other: %s and %s" % [main._mandates.get_global_rect(), tour.get_global_rect()])
	main._mandates.fold()
	root.size = Vector2i(960, 600)
	for i in 4:
		await process_frame
	_check(tour.modulate.a == 1.0, "in a small window they still speak")
	main._mandates.toggle_fold()
	for i in 6:
		await process_frame
	_check(tour.modulate.a == 0.0 and tour.mouse_behavior_recursive == Control.MOUSE_BEHAVIOR_DISABLED, "but not over the mandates")
	main._mandates.fold()
	for i in 6:
		await process_frame
	_check(tour.modulate.a == 1.0 and tour.mouse_behavior_recursive == Control.MOUSE_BEHAVIOR_INHERITED, "and they are back once those are folded")
	root.size = Vector2i(1440, 900)
	tour._understood.pressed.emit()
	_check(tour._lesson.topic < 0 and main.on_tour, "“Understood” goes back to the steps")
	main.go_to("candidates")
	for i in 6:
		await process_frame
	var officers: OfficerList = main._officers
	_check(officers.find_parent("Scroll").get_global_rect().has_point(officers._applying.global_position + Vector2(1.0, 1.0)), "recruits are looked for where the candidates are")
	var view: Dictionary = main._view()
	main.explained.clear()
	main._set_view(view)
	_check(main.explains and main.explained == ([FirstTimes.Topic.MANDATES] as Array[int]), "a saved game keeps what was explained")
	main.explained.clear()
	main._set_view({"tour": true, "explained": ["x", 99, -1]})
	_check(main.explains and main.explained.is_empty(), "an older or a damaged one does no harm")
	main.on_tour = false
	main.explained.assign(FirstTimes.Topic.values().slice(1))
	DirAccess.make_dir_recursive_absolute(GroupedList.settings_path().get_base_dir())
	main.refresh()
	tour._understood.pressed.emit()
	_check(not main.explains and not tour.visible and main._had_tour(), "after the last one they are done")
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	file.erase_section("tour")
	file.save(GroupedList.settings_path())
	main.queue_free()
	await process_frame
	root.size = before

	sim = Simulation.new(42, "Middle")
	var none: Array[int] = []
	for topic: FirstTimes.Topic in FirstTimes.Topic.values():
		_check(FirstTimes.lesson(sim, topic) == null, "on the first day nothing has come up: %s" % FirstTimes.NAMES[topic])
	sim.now = 40.0
	_check(FirstTimes.choose(sim, none, -1, true) == -1 and FirstTimes.choose(sim, none, -1, false) == FirstTimes.Topic.RECRUITS, "recruits wait for a pause in the steps")
	var ship := _ship_of(sim, "frigate")
	sim.roster.relieve(sim, sim.roster.captain_of(ship))
	_check(FirstTimes.choose(sim, none, -1, true) == FirstTimes.Topic.OFFICERS and FirstTimes.lesson(sim, FirstTimes.Topic.OFFICERS).target == ship,
			"a ship without an officer doesn't: %s" % FirstTimes.lesson(sim, FirstTimes.Topic.OFFICERS).text)
	_check(FirstTimes.lesson(sim, FirstTimes.Topic.RECRUITS) == null, "with somebody ashore there is no call for recruits")
	_check(FirstTimes.lesson(sim, FirstTimes.Topic.CAREERS) == null, "nor for a course, as long as the ship needs them")
	sim.roster.assign(sim, sim.roster.idle()[0], ship)
	_check(FirstTimes.choose(sim, none, FirstTimes.Topic.OFFICERS, true) == -1, "it goes away once the ship has an officer")
	sim.roster.recruit(sim, sim.roster.candidates[0])
	var career := FirstTimes.lesson(sim, FirstTimes.Topic.CAREERS)
	_check(career != null and career.target == sim.roster.idle()[0], "somebody ashore could take a course: %s" % (career.text if career else ""))
	sim.now = 310.0
	_check(FirstTimes.choose(sim, none, FirstTimes.Topic.CAREERS, false) == FirstTimes.Topic.CAREERS, "what is being read stays")
	_check(FirstTimes.choose(sim, none, -1, true) == FirstTimes.Topic.REVIEW, "the first review is explained before it comes")
	var officer := sim.roster.captain_of(ship)
	officer.took_command = sim.now - Roster.TOUR_YEARS * Economy.YEAR - 1.0
	var tours := FirstTimes.lesson(sim, FirstTimes.Topic.TOURS)
	_check(tours != null and sim.roster.serving().any(func(o: Officer) -> bool: return o == tours.target and o.is_overdue(sim.now)), "a tour is over")
	sim.standing.tours = StandingOrders.Tours.AT_SOL
	_check(FirstTimes.lesson(sim, FirstTimes.Topic.TOURS) == null, "which is no news to those who left it to the staff")
