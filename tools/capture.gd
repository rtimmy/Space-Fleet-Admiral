extends SceneTree
## Plays a short scripted session with simulated mouse clicks and saves screenshots:
##   godot --path . -s tools/capture.gd -- <output folder>

var _folder := OS.get_cmdline_user_args()[0]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Otherwise nothing is drawn while the screen is unchanged, and _save() waits forever.
	OS.low_processor_usage_mode = false
	var main: Control = load("res://ui/main.tscn").instantiate()
	main.repeatable = true
	root.add_child(main)
	await _frames(5)
	await _save("0_briefing")
	main.get_node("%CouncilScreen").close()
	await _frames(2)
	await _save("1_start")
	var map: StarMap = main.get_node("%Map")
	# Ship, then the star to send it to.
	for step: Array in [[0, 5], [1, 11], [2, 17], [3, 23]]:
		var card: Control = main.get_node("%Ships").card_of(main.sim.ships[step[0]])
		(card.find_parent("Scroll") as ScrollContainer).ensure_control_visible(card)
		await _frames(2)
		await _click(card)
		await _click_at(map.global_position + map.star_position(main.sim.stars[step[1]]))
		await _click(main.get_node("%SendButton"))
		print("ship %d ordered to star %d, expected %d" % [step[0], main.sim.ships[step[0]].ordered_star, step[1]])
	await _save("2_orders")
	await _click(main.get_node("%Speeds").get_child(3))
	var started := Time.get_ticks_msec()
	while main.speed > 0.0 and Time.get_ticks_msec() - started < 20000:
		await process_frame
	print("paused on day %d: %s" % [main.sim.now, main.sim.log_entries[0].text])
	await _save("3_paused")
	main.alerts.set_all(AlertLevels.Level.NOTIFY)
	main.set_speed(30.0)
	var frames := 0
	var slowest := 0.0
	var readiness_saved := false
	started = Time.get_ticks_msec()
	while main.sim.now < 420.0 and Time.get_ticks_msec() - started < 30000:
		await process_frame
		frames += 1
		slowest = maxf(slowest, Performance.get_monitor(Performance.TIME_PROCESS))
		if main.sim.readiness.draft() and not readiness_saved:
			readiness_saved = true
			await _save("3b_readiness")
		_approve_reports(main, 30.0)
	print("fastest speed: %.0f fps, slowest script frame %.1f ms" % [
			frames * 1000.0 / (Time.get_ticks_msec() - started), slowest * 1000.0])
	main.set_speed(0.0)
	main.get_node("%ShowTruth").button_pressed = true
	await _save("4_later")

	# A new sector in another era: found an outpost, then run until a raider is seen.
	main.get_node("%ShowTruth").button_pressed = false
	main.open_title()
	main._title.show_page(TitleScreen.Page.NEW_GAME)
	main._title.set_seed(42)
	main._title.era_name = "Late"
	await _save("4b_new_game")
	await _click(main._title.find_child("Begin", true, false))
	# The first game has moved on, so it asks.
	await _click(main._confirm._yes)
	main.get_node("%CouncilScreen").close()
	var sim: Simulation = main.sim
	print("new sector: seed %d, %s, day %d" % [sim.seed_value, sim.era.name, sim.now])
	var target: StarSystem = sim.stars.filter(
			func(s: StarSystem) -> bool: return s.id != 0 and s.world == "good")[0]
	main.select_ship(3)
	main.select_star(target.id)
	main.send_order()
	for i in 3:
		main.select_ship(i)
		main.select_star(sim.raiders[i % 2].track.state_at(60.0).next_star())
		main.send_order()
	main.set_speed(30.0)
	started = Time.get_ticks_msec()
	while (not (sim.ships[3].gone and sim.raiders.any(func(r: Raider) -> bool: return r.is_known()))
			and Time.get_ticks_msec() - started < 30000):
		await process_frame
		_approve_reports(main, 30.0)
	main.set_speed(7.0)
	await create_timer(8.0).timeout
	main.set_speed(0.0)
	main.select_star(target.id)
	print("outpost founded: %s, raiders seen: %s" % [
			target.outpost_known, sim.raiders.map(func(r: Raider) -> bool: return r.is_known())])
	await _save("5_outpost")
	main.get_node("%MapArea").enter_system(target.id)
	await create_timer(1.0).timeout
	await _save("6_outpost_system")
	main.get_node("%MapArea").leave_system()
	await create_timer(1.0).timeout
	main.get_node("%MapArea").enter_system(0)
	main.select_body(sim.stars[0].main_body)
	await create_timer(1.0).timeout
	await _save("7_sol_system")
	quit()


# Readiness reports stop the clock until approved. Approve them as drafted and carry on.
func _approve_reports(main: Control, speed: float) -> void:
	if main.sim.readiness.draft():
		main.approve_readiness()
		main.set_speed(speed)


func _click(control: Control) -> void:
	await _click_at(control.get_global_rect().get_center())


func _click_at(point: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = root.get_final_transform() * point
		event.global_position = event.position
		Input.parse_input_event(event)
		await _frames(2)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _save(file: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_folder.path_join(file + ".png"))
