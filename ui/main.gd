extends Control
## The main screen: connects the controls, map and panels to the simulation.

enum List { FLEET, COLONIES, SURVEYS, OFFICERS, GROUPS }

## Game days per real second.
const SPEEDS: Array[float] = [0.0, 1.0, 7.0, 30.0]
## The terms a game can have, in years. 0 is no end.
const TERMS: Array[int] = [10, 20, 0]
const DEFAULT_TERM := 20
const SPEED_LABELS: Array[String] = ["Pause", "1 d/s", "7 d/s", "30 d/s"]
const PANEL_REFRESH_SECONDS := 0.25
const SPEED_KEYS := {KEY_1: 1, KEY_2: 2, KEY_3: 3, KEY_KP_1: 1, KEY_KP_2: 2, KEY_KP_3: 3}

var sim: Simulation
var speed := 0.0
# What Space goes back to.
var _last_speed := SPEEDS[1]

var _selected_ship := 0
var _selected_star := -1
var _selected_body: SystemBody
var _shown_list := List.FLEET
var _shown_revision := -1
var _shown_reviews := 0
var _told_the_end := false
var _since_refresh := 0.0
var _shown_alignment := 0.0
var _speed_buttons: Array[Button] = []
var _readiness := ReadinessScreen.new()
var _budget := BudgetScreen.new()
var _personnel := PersonnelScreen.new()
# The interface's scale on this screen, when the personnel screen isn't open.
var _screen_scale := 1.0
var _record := RecordScreen.new()
var _awards := AwardsScreen.new()
var _threats := ThreatScreen.new()
var _confirm := ConfirmPanel.new()
var _saves := SaveScreen.new(_confirm)
var _notice := Notice.new()
var _sounds := Sounds.new()
# The newest log entry when the log was last looked at, to notice reports that come in after it.
var _heard: Simulation.LogEntry
# The game as it was when last saved or loaded: see SaveGame.fingerprint().
var _kept := PackedByteArray()
# What the player last called this game when saving it.
var _save_name := ""
# The yearly save being written, if any, and the year it was last made in.
var _autosave: SaveGame.Job
var _autosaved_year := 0

@onready var _clock: Label = %Clock
## Which news stops the clock.
var alerts := AlertLevels.new()
var _feed := NewsFeed.new()
@onready var _era: OptionButton = %Era
var _regime := OptionButton.new()
var _term := OptionButton.new()
var _attention := AttentionPanel.new()
# The ship, colony, officer or surveyed system whose card or row the last click was on, or null.
var _clicked: Object
var _search := SearchBox.new()
## For tests and scripted sessions: start with the seed in the scene, and let it decide the luck too.
var repeatable := false
# The player has entered a seed since the last sector was made.
var _seed_entered := false
@onready var _seed: SpinBox = %Seed
@onready var _maps: MapArea = %MapArea
@onready var _system: SystemPanel = %SystemPanel
@onready var _home: HomePanel = %HomePanel
@onready var _ships: ShipList = %Ships
@onready var _colonies: ColonyList = %Colonies
@onready var _freight: FreightCard = %FreightCard
var _fuel := FuelCard.new()
@onready var _building: BuildingList = %Building
@onready var _surveys: SurveyList = %Surveys
@onready var _officers: OfficerList = %Officers
@onready var _groups: GroupList = %Groups
@onready var _mandates: MandatesPanel = %MandatesPanel
@onready var _battle: BattleScreen = %BattleScreen
@onready var _council: CouncilScreen = %CouncilScreen
@onready var _epilogue: EpilogueScreen = %EpilogueScreen
@onready var _log: LogPanel = %LogPanel


## How long the yearly save may hold up each frame, in seconds.
const AUTOSAVE_STEP := 0.006

## Seeds picked at random stay short enough to note down.
const MOST_SEED := 99999


func _enter_tree() -> void:
	# Before the rest of the screen, so that it hears of every button.
	if not _sounds.get_parent():
		add_child(_sounds, false, INTERNAL_MODE_FRONT)
	_choose_face(_saved_face())


func _ready() -> void:
	_match_screen_scale()
	for i in SPEEDS.size():
		var button := Button.new()
		button.text = SPEED_LABELS[i]
		button.toggle_mode = true
		button.custom_minimum_size.y = 32
		button.tooltip_text = "Space pauses, and carries on at the last speed" if i == 0 else "Key %d" % i
		button.pressed.connect(set_speed.bind(SPEEDS[i]))
		%Speeds.add_child(button)
		_speed_buttons.append(button)
	for era_name in Era.NAMES:
		_era.add_item(era_name)
	_era.select(Era.NAMES.find("Middle"))
	_era.item_selected.connect(func(_index: int) -> void: _start_over())
	var regime_label := Label.new()
	regime_label.theme_type_variation = "Dim"
	regime_label.text = "Government"
	regime_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_freight.add_sibling(_fuel)
	_fuel.moved_up.connect(func(traffic: Fuel.Traffic) -> void:
		sim.fuel.move_up(traffic)
		refresh())
	alerts.load_choices()
	alerts.changed.connect(_tell_staff)
	%Speeds.add_sibling(AlertMenu.new(alerts))
	_era.add_sibling(regime_label)
	regime_label.add_sibling(_regime)
	for name in Government.REGIME_NAMES:
		_regime.add_item(name)
	_regime.select(Government.Regime.REPUBLIC)
	_regime.tooltip_text = ("Where the state starts, from Force to Diplomacy. Rivals take a warlike state's threats "
			+ "more seriously and a peaceable one's less: their read of your resolve starts higher or lower.")
	_regime.item_selected.connect(func(_index: int) -> void: _start_over())
	var term_label := Label.new()
	term_label.theme_type_variation = "Dim"
	term_label.text = "Term"
	term_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var term_group := HBoxContainer.new()
	term_group.add_theme_constant_override("separation", 12)
	term_group.add_child(term_label)
	term_group.add_child(_term)
	_regime.add_sibling(term_group)
	for years in TERMS:
		_term.add_item("%d years" % years if years else "No end", years)
	_term.select(_term.get_item_index(DEFAULT_TERM))
	_term.tooltip_text = ("The game ends with the review of this year, and an epilogue tells what you leave behind. "
			+ "You can still play on.")
	_term.item_selected.connect(func(_index: int) -> void: _start_over())
	%NewSector.pressed.connect(func() -> void: _unless_dropped(_new_map))
	%NewSector.tooltip_text = "A random sector, or the one for a seed you have typed"
	%ShowTruth.toggled.connect(_maps.set_show_truth)
	var coverage := CheckBox.new()
	coverage.text = "Show coverage"
	coverage.tooltip_text = ("How often frigates have been at each system lately, as raiders and rivals know it. "
			+ "The ring fills as a system is watched more of the time.")
	coverage.toggled.connect(_maps.set_show_coverage)
	%ShowTruth.add_sibling(coverage)
	_maps.star_picked.connect(select_star)
	_maps.star_ordered.connect(order_to)
	_maps.body_picked.connect(select_body)
	_maps.view_changed.connect(refresh)
	_system.body_picked.connect(select_body)
	_system.view_requested.connect(func() -> void: _maps.enter_system(_selected_star))
	_system.order_requested.connect(send_order)
	_system.patrol_toggled.connect(toggle_patrol_stop)
	_system.investigate_requested.connect(send_to_investigate)
	_system.retake_requested.connect(send_to_retake)
	_system.press_on_requested.connect(press_on)
	_system.return_requested.connect(return_to_sol)
	_system.red_line_toggled.connect(func() -> void:
		var line := sim.credibility.line_at(_selected_star)
		if line:
			sim.credibility.withdraw(sim, line)
		else:
			sim.credibility.declare(sim, _selected_star)
		refresh())
	_system.lost_colony_ordered.connect(func(order: LostColonies.Order) -> void:
		sim.lost_colonies.choose(sim, sim.lost_colonies.known_at(_selected_star), order)
		refresh())
	_system.aid_requested.connect(func() -> void:
		var lost := sim.lost_colonies.known_at(_selected_star)
		sim.lost_colonies.send_aid(sim, lost, sim.lost_colonies.aid_ship(sim))
		refresh())
	_system.shipyard_requested.connect(func() -> void:
		sim.economy.build_shipyard(sim, _selected_star)
		refresh())
	_system.corvettes_requested.connect(func() -> void:
		sim.corvettes.order(sim, sim.economy.colony_at(_selected_star))
		refresh())
	_system.corvettes_recalled.connect(func() -> void:
		sim.corvettes.recall(sim, _selected_star)
		refresh())
	_system.depot_requested.connect(func() -> void:
		sim.depots.order(sim, sim.stars[_selected_star])
		refresh())
	_system.forward_build_requested.connect(func(role: String) -> void:
		sim.economy.build_at(sim, role, _selected_star)
		refresh())
	_home.build_requested.connect(build_ship)
	_home.council_asked.connect(ask_council)
	_home.yard_pressed.connect(show_building)
	_system.route_start_picked.connect(refresh)
	_mandates.star_picked.connect(open_star)
	_mandates.incident_decided.connect(decide_incident)
	_mandates.ultimatum_answered.connect(answer_ultimatum)
	_mandates.uprising_ordered.connect(func(uprising: Uprisings.Uprising, choice: Uprisings.Choice) -> void:
		sim.uprisings.choose(sim, uprising, choice)
		refresh())
	_mandates.mandate_refused.connect(func(mandate: Mandate) -> void:
		sim.government.refusals.refuse(sim, mandate)
		refresh())
	_mandates.uprising_played_down.connect(func(uprising: Uprisings.Uprising) -> void:
		sim.uprisings.play_down(sim, uprising)
		refresh())
	_mandates.uprising_owned_up.connect(func(uprising: Uprisings.Uprising) -> void:
		sim.uprisings.own_up(sim, uprising)
		refresh())
	_mandates.statement_made.connect(func(statement: Opinion.Statement, answer: Opinion.Answer) -> void:
		sim.opinion.make_statement(sim, statement, answer)
		refresh())
	_mandates.declaration_answered.connect(func(declaration: Independence.Declaration, recognize: bool) -> void:
		sim.independence.answer(sim, declaration, recognize, sim.now)
		refresh())
	_mandates.reserve_called.connect(func(price: Reserve.Price) -> void:
		sim.reserve.call_up(sim, price)
		refresh())
	_mandates.demand_answered.connect(func(demand: Demands.Demand, answer: Demands.Answer) -> void:
		sim.demands.reply(sim, demand, answer)
		refresh())
	_mandates.petition_answered.connect(func(petition: Separatism.Petition, agree: bool) -> void:
		sim.separatism.reply(sim, petition, agree)
		refresh())
	_mandates.war_shaded.connect(func(motion: War.Motion, change: int) -> void:
		sim.war.shade(motion, change)
		refresh())
	_mandates.war_dissent.connect(func(motion: War.Motion, dissent: bool) -> void:
		sim.war.set_dissent(motion, dissent)
		refresh())
	_mandates.breach_reported.connect(func(treaty: Diplomacy.Treaty) -> void:
		sim.diplomacy.report_sightings(treaty)
		refresh())
	_mandates.breach_set_aside.connect(func(treaty: Diplomacy.Treaty) -> void:
		sim.diplomacy.set_aside(treaty)
		refresh())
	_mandates.envoy_dissent.connect(func() -> void:
		sim.diplomacy.enter_dissent(sim)
		refresh())
	_mandates.war_requested.connect(func(crossing: Credibility.Crossing) -> void:
		sim.war.ask_for_war(sim, crossing.rival, "after its warships struck %s, behind your red line"
				% sim.stars[crossing.star].short_name())
		refresh())
	_mandates.war_sent.connect(func(motion: War.Motion) -> void:
		sim.war.vote(sim, motion, sim.now)
		refresh())
	_mandates.council_requested.connect(open_council)
	_mandates.battles_requested.connect(open_battles)
	_battle.result_seen.connect(_rewrite_log)
	_battle.closed.connect(_show_new_review)
	_council.brief_requested.connect(brief)
	_council.armistice_requested.connect(func(rival: Rival) -> void:
		sim.war.request_armistice(sim, rival, sim.now)
		_council.open(sim)
		refresh())
	_council.open_war_requested.connect(func(rival: Rival) -> void:
		sim.open_war.ask(sim, rival)
		_council.open(sim)
		refresh())
	_council.terms_advised.connect(func(offer: OpenWar.Offer, term: OpenWar.Term) -> void:
		sim.open_war.advise(sim, offer, term)
		_council.open(sim)
		refresh())
	_council.peace_advised.connect(func(offer: Overtures.Offer, advice: Overtures.Advice) -> void:
		sim.overtures.advise(sim, offer, advice)
		_council.open(sim)
		refresh())
	_council.envoy_requested.connect(func(rival: Rival) -> void:
		sim.diplomacy.propose(sim, rival)
		_council.open(sim)
		refresh())
	_council.retake_leave_requested.connect(func(occupation: Retaking.Occupation) -> void:
		sim.retaking.ask(sim, occupation)
		_council.open(sim)
		refresh())
	_council.advice_given.connect(func(world: Landings.World, advice: Landings.Advice) -> void:
		sim.landings.advise(sim, world, advice)
		_council.open(sim)
		refresh())
	_council.closed.connect(func() -> void:
		if sim.is_over():
			open_epilogue()
		else:
			_show_new_readiness())
	_epilogue.review_requested.connect(func() -> void:
		_epilogue.visible = false
		open_council())
	_epilogue.play_on_requested.connect(play_on)
	_battle.closed.connect(_show_new_readiness)
	_readiness.approved.connect(approve_readiness)
	_mandates.readiness_requested.connect(open_readiness)
	add_child(_readiness)
	_readiness.threats_requested.connect(open_threats)
	_mandates.threats_requested.connect(open_threats)
	_threats.closed.connect(_show_new_readiness)
	add_child(_threats)
	_mandates.budget_requested.connect(open_budget)
	_home.budget_requested.connect(open_budget)
	add_child(_budget)
	_officers.report_requested.connect(open_personnel)
	_personnel.officer_picked.connect(func(officer: Officer) -> void:
		_personnel.close()
		go_to(officer))
	_personnel.moved.connect(move_officer)
	_personnel.promoted.connect(func(officer: Officer) -> void:
		promote(officer)
		_personnel.show_personnel(sim))
	add_child(_personnel)
	_personnel.visibility_changed.connect(_scale_personnel)
	get_window().size_changed.connect(_scale_personnel)
	_awards.changed.connect(refresh)
	_awards.record_requested.connect(open_record)
	add_child(_awards)
	_officers.record_requested.connect(open_record)
	_ships.memorial_requested.connect(func() -> void: open_record(sim))
	add_child(_record)
	%FleetTab.pressed.connect(show_list.bind(List.FLEET))
	%ColoniesTab.pressed.connect(show_list.bind(List.COLONIES))
	%SurveysTab.pressed.connect(show_list.bind(List.SURVEYS))
	%OfficersTab.pressed.connect(show_list.bind(List.OFFICERS))
	%GroupsTab.pressed.connect(show_list.bind(List.GROUPS))
	_groups.changed.connect(refresh)
	_groups.ship_picked.connect(_pick_ship)
	_groups.orders_requested.connect(go_to)
	_officers.auto_assign_requested.connect(auto_assign)
	_officers.clicked.connect(func(officer: Officer) -> void: _clicked = officer)
	_officers.recruited.connect(recruit)
	_officers.training_picked.connect(train)
	_officers.promoted.connect(promote)
	_officers.removed.connect(remove_officer)
	for list: GroupedList in [_ships, _colonies, _surveys, _officers]:
		list.load_choices()
		list.changed.connect(refresh)
	_council.successor_picked.connect(retire)
	_surveys.star_picked.connect(func(id: int) -> void:
		_clicked = sim.stars[id]
		open_star(id))
	_maps.add_child(_attention)
	_attention.picked.connect(go_to)
	_attention.noticed.connect(func(kinds: Array[String]) -> void:
		_sounds.play(Sounds.Cue.GRAVE if "ultimatum" in kinds else Sounds.Cue.DECISION))
	_log.picked.connect(go_to)
	_maps.add_child(_feed)
	_feed.picked.connect(_log.open_entry)
	_search.picked.connect(go_to)
	add_child(_search)
	# Under the screens, which come up over a search.
	move_child(_search, _council.get_index())
	var find := Button.new()
	find.text = "Find…"
	find.tooltip_text = "Find a ship, officer, colony or star by name (F)"
	find.pressed.connect(func() -> void: _search.open(sim))
	%NewSector.add_sibling(find)
	var faces := OptionButton.new()
	faces.name = "Faces"
	for face_name in ConsoleTheme.FACE_NAMES:
		faces.add_item(face_name)
	faces.select(_saved_face())
	faces.tooltip_text = "The typeface used everywhere. Kept between sessions."
	faces.item_selected.connect(func(index: int) -> void:
		var file := ConfigFile.new()
		file.load(GroupedList.settings_path())
		file.set_value("display", "face", index)
		file.save(GroupedList.settings_path())
		_choose_face(index as ConsoleTheme.Face))
	find.get_parent().add_child(faces)
	faces.add_sibling(SoundMenu.new(_sounds))
	var save := Button.new()
	save.name = "Save"
	save.text = "Save"
	save.tooltip_text = "Save this game under a name (F5 makes a quick save)"
	save.pressed.connect(open_saves.bind(true))
	find.add_sibling(save)
	var load_button := Button.new()
	load_button.name = "Load"
	load_button.text = "Load"
	load_button.tooltip_text = "Open a saved game (F9 goes back to the quick save)"
	load_button.pressed.connect(open_saves.bind(false))
	save.add_sibling(load_button)
	_saves.save_requested.connect(save_as)
	_saves.load_requested.connect(func(info: SaveGame.Info) -> void:
		_unless_unsaved("Load “%s”" % info.name, open_save.bind(info.path)))
	for panel: Control in [_saves, _confirm, _notice]:
		add_child(panel)
	_seed.tooltip_text = ("Decides the stars, rivals, officers and council. To play a sector again, type its seed "
			+ "and press New sector: accidents and battles will turn out differently.")
	_seed.get_line_edit().tooltip_text = _seed.tooltip_text
	_seed.get_line_edit().text_changed.connect(func(_text: String) -> void: _seed_entered = true)
	_seed.value_changed.connect(func(_value: float) -> void: _seed_entered = true)
	_new_map()


func _choose_face(face: ConsoleTheme.Face) -> void:
	ConsoleTheme.use_face(face)
	ConsoleTheme.use_alignment(_shown_alignment)
	theme = ConsoleTheme.build()


static func _saved_face() -> ConsoleTheme.Face:
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	return clampi(int(file.get_value("display", "face", ConsoleTheme.Face.WORKBENCH_TITLES)), 0, ConsoleTheme.FACE_NAMES.size() - 1) as ConsoleTheme.Face


func _process(delta: float) -> void:
	if _autosave:
		# The clock waits. So does a menu that is open, as its clicks don't come through _input().
		_go_on_autosaving(AUTOSAVE_STEP if get_viewport().get_embedded_subwindows().is_empty() else INF)
		return
	if speed <= 0.0:
		return
	# Cap the step so a stalled window doesn't skip ahead.
	if sim.advance(minf(delta, 0.1) * speed, true, alerts.stopping()):
		set_speed(0.0)
	if int(sim.now / Economy.YEAR) != _autosaved_year:
		_autosaved_year = int(sim.now / Economy.YEAR)
		_autosave = SaveGame.Job.new(sim, SaveGame.Kind.AUTO, "Autosave", _view())
	_maps.refresh()
	_update_clock()
	_show_new_battle()
	_show_new_review()
	_show_new_readiness()
	_since_refresh += delta
	if _since_refresh > PANEL_REFRESH_SECONDS or sim.revision != _shown_revision:
		refresh()


# The shortcuts come before the focused control, or Space would press whatever button was
# clicked last. They wait while a screen is open or something is being typed.
func _input(event: InputEvent) -> void:
	_find_double_clicked(event)
	if _autosave and not event is InputEventMouseMotion:
		# Whatever this does to the game comes after the save.
		_go_on_autosaving(INF)
	var typing := get_viewport().gui_get_focus_owner() as LineEdit
	if event is InputEventMouseButton and event.pressed and typing and not _search.visible \
			and not typing.get_global_rect().has_point(event.global_position):
		typing.release_focus()
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or key.ctrl_pressed or key.alt_pressed or key.meta_pressed:
		return
	if key.keycode in [KEY_F5, KEY_F9] and not _saves.visible and not _confirm.visible:
		get_viewport().set_input_as_handled()
		if key.keycode == KEY_F5:
			quick_save()
		else:
			quick_load()
		return
	if typing:
		return
	for screen: Control in [_saves, _confirm, _battle, _council, _epilogue, _threats, _readiness, _budget, _personnel, _record, _awards]:
		if screen.visible:
			return
	if key.keycode == KEY_SPACE:
		set_speed(0.0 if speed > 0.0 else _last_speed)
	elif SPEED_KEYS.has(key.keycode):
		set_speed(SPEEDS[SPEED_KEYS[key.keycode]])
	elif key.keycode == KEY_TAB:
		_next_idle_ship(-1 if key.shift_pressed else 1)
	elif key.keycode == KEY_F:
		_search.open(sim)
	elif key.keycode == KEY_M:
		_mandates.toggle_fold()
	else:
		return
	get_viewport().set_input_as_handled()


# Selects the next ship waiting for orders after the selected one, or the one before it.
func _next_idle_ship(step: int) -> void:
	var idle := Attention.idle_ships(sim)
	if idle.is_empty():
		return
	var at := idle.find(sim.ships[_selected_ship])
	if at < 0:
		at = -1 if step > 0 else 0
	go_to(idle[posmod(at + step, idle.size())])


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _confirm.visible:
		_confirm.close()
	elif event.is_action_pressed("ui_cancel") and _saves.visible:
		_saves.close()
	elif event.is_action_pressed("ui_cancel") and _battle.visible:
		_battle.close()
	elif event.is_action_pressed("ui_cancel") and _council.visible:
		_council.close()
	elif event.is_action_pressed("ui_cancel") and _epilogue.visible:
		_epilogue.close()
	elif event.is_action_pressed("ui_cancel") and _threats.visible:
		_threats.close()
	elif event.is_action_pressed("ui_cancel") and _readiness.visible:
		_readiness.close()
	elif event.is_action_pressed("ui_cancel") and _budget.visible:
		_budget.close()
	elif event.is_action_pressed("ui_cancel") and _personnel.visible:
		_personnel.close()
	elif event.is_action_pressed("ui_cancel") and _record.visible:
		_record.close()
	elif event.is_action_pressed("ui_cancel") and _awards.visible:
		_awards.close()
	elif event.is_action_pressed("ui_cancel"):
		_maps.leave_system()


# Another era or government was chosen, which takes a new game. Until the player agrees to lose
# this one the menus go on showing what it is.
func _start_over() -> void:
	var era := _era.selected
	var regime := _regime.selected
	var term := _term.selected
	_era.select(Era.NAMES.find(sim.era.name))
	_regime.select(sim.starting_regime)
	_show_term()
	_unless_dropped(func() -> void:
		_era.select(era)
		_regime.select(regime)
		_term.select(term)
		new_sector())


# The choice of term as it is in this game.
func _show_term() -> void:
	_term.select(maxi(0, _term.get_item_index(sim.term_years)))


# Starts a new game, asking first if this one isn't saved. After the office is abolished there is
# nothing left to lose.
func _unless_dropped(then: Callable) -> void:
	if sim.government.ending:
		then.call()
	else:
		_unless_unsaved("Start a new game", then, "Start a new game")


# Starts a random sector, unless the player has entered a seed.
func _new_map() -> void:
	if not repeatable and not _seed_entered:
		# The text, because new_sector() reads what the box shows, which lags behind its value.
		_seed.get_line_edit().text = str(randi_range(1, MOST_SEED))
	new_sector()


## Starts the sector whose seed is in the box.
func new_sector() -> void:
	# Include a seed that has been typed but not confirmed with Enter.
	_seed.apply()
	_seed_entered = false
	var new_sim := Simulation.new(int(_seed.value), _era.get_item_text(_era.selected), true, false,
			_regime.selected as Government.Regime, _term.get_selected_id())
	if not repeatable:
		new_sim.vary_luck(randi())
	_show_sim(new_sim)
	_save_name = ""
	open_council()
	_kept = SaveGame.fingerprint(sim)


# Puts another game on every screen, and forgets what they knew of the last one.
func _show_sim(new_sim: Simulation) -> void:
	sim = new_sim
	_tell_staff()
	_clicked = null
	_autosave = null
	_autosaved_year = int(sim.now / Economy.YEAR)
	_search.close()
	_maps.show_sim(sim)
	for list: GroupedList in [_ships, _colonies, _surveys, _officers]:
		list.clear()
	_groups.clear()
	_attention.clear()
	_feed.clear()
	_heard = null
	_mandates.clear()
	_system.clear()
	_log.clear()
	show_list(List.FLEET)
	_selected_ship = 0
	_selected_star = -1
	_shown_revision = -1
	_selected_body = null
	_shown_reviews = 0
	_told_the_end = false
	_battle.stop()
	for screen: Control in [_battle, _council, _epilogue, _readiness, _budget, _personnel, _record, _awards, _threats, _saves, _confirm]:
		screen.visible = false


# ---------- Saving and loading ----------

## Shows the saved games, to save this one or to load another. The clock stops while it is open.
func open_saves(saving: bool) -> void:
	set_speed(0.0)
	_search.close()
	_notice.hide()
	_saves.open(saving, _save_name if _save_name else "%s, Year %d" % [sim.government.regime_name(), int(sim.now / Economy.YEAR) + 1])


## Saves the game under a name, in place of an old save if a path is given.
func save_as(its_name: String, path := "") -> void:
	if _save(SaveGame.Kind.NAMED, its_name, path):
		_save_name = its_name
		_saves.close()
		_notice.tell("Saved as “%s”" % its_name)


func quick_save() -> void:
	if _save(SaveGame.Kind.QUICK, "Quick save"):
		_notice.tell("Quick save made · %s · F9 goes back to it" % SaveScreen.date(sim.now))


## Goes back to the quick save, asking first if that would lose anything.
func quick_load() -> void:
	var info := SaveGame.quick_save()
	if info == null:
		_notice.tell("There is no quick save yet. F5 makes one.")
	elif info.error:
		_notice.tell(info.error, true)
	else:
		_unless_unsaved("Go back to the quick save, %s" % SaveScreen.date(info.day), open_save.bind(info.path))


func _save(kind: SaveGame.Kind, its_name: String, path := "") -> bool:
	var job := SaveGame.Job.new(sim, kind, its_name, _view(), path)
	job.finish()
	if job.error:
		_saves.show_note(job.error)
		_notice.tell(job.error, true)
		return false
	_kept = job.fingerprint
	return true


func _go_on_autosaving(seconds: float) -> void:
	if seconds == INF:
		_autosave.finish()
	if _autosave.step(seconds):
		if _autosave.error:
			_notice.tell("The yearly save failed. " + _autosave.error, true)
		_autosave = null


# Does something that ends this game, once the player agrees to lose what isn't saved.
func _unless_unsaved(what: String, then: Callable, yes := "Load") -> void:
	if _kept == SaveGame.fingerprint(sim):
		then.call()
		return
	set_speed(0.0)
	_confirm.ask("%s? This game, at %s, has gone on since you last saved it. What you have done since then will be lost." % [
			what, SaveScreen.date(sim.now)], yes, then)


## Opens a saved game, with the clock stopped. If it can't be opened, this game goes on.
func open_save(path: String) -> void:
	var loaded := SaveGame.open(path)
	if loaded.sim == null:
		if _saves.visible:
			_saves.show_note(loaded.error)
		else:
			_notice.tell(loaded.error, true)
		return
	_show_sim(loaded.sim)
	_seed.set_value_no_signal(sim.seed_value)
	_seed.get_line_edit().text = str(sim.seed_value)
	_seed_entered = false
	_era.select(Era.NAMES.find(sim.era.name))
	_regime.select(sim.starting_regime)
	_show_term()
	_shown_reviews = sim.government.reviews.size()
	_told_the_end = sim.is_over()
	_save_name = loaded.info.name if loaded.info.kind == SaveGame.Kind.NAMED else ""
	_set_view(loaded.view)
	set_speed(0.0)
	_kept = SaveGame.fingerprint(sim)
	_notice.tell("Loaded “%s” · %s" % [loaded.info.name, SaveScreen.date(sim.now)])
	if sim.is_over():
		open_council()


# What the player was looking at.
func _view() -> Dictionary:
	return {
		"star": _selected_star, "ship": _selected_ship, "list": _shown_list, "maps": _maps.view(),
		"body": sim.stars[_selected_star].known_bodies().find(_selected_body) if _selected_star >= 0 else -1,
	}


# Goes back to it. This is from a file, so none of it is certain.
func _set_view(view: Dictionary) -> void:
	var number := func(key: String, size: int, otherwise: int) -> int:
		var value: Variant = view.get(key)
		return value if value is int and value >= 0 and value < size else otherwise
	show_list(number.call("list", List.size(), List.FLEET))
	_selected_ship = number.call("ship", sim.ships.size(), 0)
	_selected_star = number.call("star", sim.stars.size(), -1)
	if view.get("maps") is Dictionary:
		_maps.set_view(view.maps, _selected_star)
	if _selected_star >= 0:
		var bodies := sim.stars[_selected_star].known_bodies()
		var body: int = number.call("body", bodies.size(), -1)
		_selected_body = bodies[body] if body >= 0 else null


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _autosave:
		_go_on_autosaving(INF)


## Stops the clock and shows the council chamber.
func open_council() -> void:
	set_speed(0.0)
	_shift_chrome()
	_council.open(sim)


## What the player leaves behind, once the game is over.
func open_epilogue() -> void:
	_epilogue.open(sim)


## Goes on with the game after the end of the term.
func play_on() -> void:
	sim.play_on()
	_show_term()
	_epilogue.visible = false
	_told_the_end = false
	open_council()
	set_speed(0.0)


func open_battles() -> void:
	set_speed(0.0)
	_battle.open(sim.combat.battles, sim.combat.battles[0])


# Opens a new battle report when the clock has stopped for it. Otherwise the log tells the
# result right away.
func _show_new_battle() -> void:
	var latest := sim.combat.battles[0] if not sim.combat.battles.is_empty() else null
	if latest == null or latest.seen or _battle.visible:
		return
	_sounds.play(Sounds.Cue.GRAVE)
	if speed == 0.0:
		open_battles()
		_rewrite_log()
	else:
		for battle in sim.combat.battles:
			battle.seen = true
		_rewrite_log()


## Shows the report waiting for approval, or else the latest one.
func open_readiness() -> void:
	var shown := sim.readiness.draft()
	if shown == null:
		shown = sim.readiness.latest()
	if shown:
		set_speed(0.0)
		_readiness.open(sim, shown)


## Shows the threat assessment waiting to go to the council, or else the latest one sent.
func open_threats() -> void:
	var shown := sim.intel.latest() if sim.intel else null
	if shown == null:
		sim.add_log(sim.now, "The Director of Fleet Intelligence drafts the first threat assessment at the end of the year.", "cmd")
		refresh()
		return
	set_speed(0.0)
	_readiness.visible = false
	_threats.open(sim, shown)


## Shows the fleet's money. The clock stops while it is open.
func open_budget() -> void:
	set_speed(0.0)
	_budget.open(sim)


func open_personnel() -> void:
	set_speed(0.0)
	_personnel.open(sim)


## Shows the service record of a Ship or an Officer, or the memorial if given the game. The clock stops while it is open.
func open_record(whose: Object) -> void:
	set_speed(0.0)
	_record.open(sim, whose)


## Shows the staff's recommendations for medals. The clock stops while it is open.
func open_awards() -> void:
	set_speed(0.0)
	_awards.open(sim)


# A new report stops the clock until the Admiral approves it, once nothing else is on screen.
func _show_new_readiness() -> void:
	if sim.readiness.draft() and not (_readiness.visible or _threats.visible or _battle.visible or _council.visible
			or sim.is_over()):
		open_readiness()


# Whether the staff may file a readiness report themselves.
func _tell_staff() -> void:
	sim.readiness.staff_file = not alerts.every_report


func approve_readiness() -> void:
	sim.readiness.approve(sim)
	_readiness.close()
	refresh()


func brief(member: Councillor) -> void:
	sim.government.brief(sim, member)
	_council.show_council(sim)
	refresh()


# Opens the council after a review, unless the player has chosen not to be interrupted.
func _show_new_review() -> void:
	if _battle.visible or _shown_reviews == sim.government.reviews.size() and (not sim.is_over() or _told_the_end):
		return
	_told_the_end = sim.is_over()
	_shown_reviews = sim.government.reviews.size()
	if speed == 0.0 or sim.is_over():
		open_council()


func set_speed(value: float) -> void:
	if value > 0.0 and sim.readiness.draft() and not sim.is_over():
		# The report has to be approved first.
		value = 0.0
		if not _readiness.visible and not _threats.visible:
			_readiness.open(sim, sim.readiness.draft())
	speed = 0.0 if sim.is_over() else value
	_feed.running = speed > 0.0
	if speed > 0.0:
		_last_speed = speed
	for i in SPEEDS.size():
		_speed_buttons[i].set_pressed_no_signal(SPEEDS[i] == speed)
		_speed_buttons[i].disabled = sim.is_over()
	refresh()


func select_ship(id: int) -> void:
	_selected_ship = id
	refresh()
	_ships.reveal(sim.ships[id])


# A ship was clicked in a list.
func _pick_ship(ship: Ship) -> void:
	_clicked = ship
	select_ship(ship.id)


# A double-click on a ship, colony, officer or system in a list finds it on the map. The first click opens its card and folds
# another, so by the second one something else may be under the mouse: it must not get the click.
func _find_double_clicked(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if _clicked and event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
		_find(_clicked)
		get_viewport().set_input_as_handled()
	_clicked = null


# Officers are found aboard the ship they command. The rest of those serving are at Sol.
func _find(target: Object) -> void:
	if target is Ship:
		_find_ship(target)
	elif target is Colony:
		_maps.focus_star(target.star.id)
	elif target is StarSystem:
		_maps.focus_star(target.id)
	elif target is Officer and target.status == Officer.Status.COMMAND:
		_find_ship(sim.ships[target.ship])
	elif target is Officer and target in sim.roster.serving():
		_maps.focus_star(0)


func _find_ship(ship: Ship) -> void:
	_maps.focus_ship(ship)


func select_star(id: int) -> void:
	_selected_star = id
	_selected_body = null
	refresh()


## Sends the selected ship to a star at once, if the order form has nothing to warn of or to ask.
## Otherwise it only opens the form there.
func order_to(id: int) -> void:
	select_star(id)
	var ship := sim.ships[_selected_ship]
	var place := sim.stars[id].short_name()
	var state := sim.last_known(ship).state
	if ship.ordered_star == id and _system.sends_at_once:
		_notice.tell("%s already has orders for %s" % [ship.name, place])
	elif ship.ordered_star < 0 and state.kind == Leg.Kind.STAY and state.star == id:
		_notice.tell("%s is at %s" % [ship.name, place])
	elif _system.sends_at_once:
		var arrival := sim.estimate(ship, id).arrival_day
		send_order()
		_notice.tell("%s ordered to %s, arriving about Day %d" % [ship.name, place, roundi(arrival)])
	else:
		_notice.tell("Not sent: look at the orders for %s first" % ship.name)
		_system.show_orders()


func select_body(body: SystemBody) -> void:
	_selected_body = body
	refresh()


func send_order() -> void:
	var ship := sim.ships[_selected_ship]
	if ship.role == "cargo" and sim.diplomacy.carrier(sim) != ship:
		sim.freight.assign(sim, ship, _system.route_start, _selected_star)
	else:
		sim.order_ship(ship, _selected_star, _selected_body if ship.role == "colony" else null)
	refresh()


func send_to_investigate() -> void:
	sim.order_ship(sim.ships[_selected_ship], _selected_star, null, true)
	refresh()


func press_on() -> void:
	var ship := sim.ships[_selected_ship]
	sim.order_ship(ship, _selected_star, _selected_body if ship.role == "colony" else null, false, false, true)
	refresh()


func return_to_sol() -> void:
	sim.order_ship(sim.ships[_selected_ship], 0)
	refresh()


func send_to_retake() -> void:
	sim.order_ship(sim.ships[_selected_ship], _selected_star, null, false, true)
	refresh()


func build_ship(role: String) -> void:
	sim.economy.build(sim, role)
	refresh()


func ask_council() -> void:
	sim.economy.ask_council(sim)
	refresh()


func set_escort(frigate: Ship, cargo_transport: Ship) -> void:
	sim.freight.set_escort(sim, cargo_transport, frigate)
	refresh()


func assign_captain(officer: Officer, ship: Ship) -> void:
	if officer:
		sim.roster.assign(sim, officer, ship)
	elif ship.captain >= 0:
		sim.roster.relieve(sim, sim.roster.captain_of(ship))
	refresh()


## An officer was dragged to a ship, a course or ashore. Asks first if someone will mind.
func move_officer(officer: Officer, target: Variant) -> void:
	var go := func() -> void:
		PostingMoves.move(sim, officer, target)
		refresh()
		_personnel.show_personnel(sim)
	var costs := PostingMoves.costs(sim, officer, target)
	if costs.is_empty():
		go.call()
	else:
		_confirm.ask("\n\n".join(costs), "Go ahead", go)


func auto_assign() -> void:
	sim.roster.auto_assign(sim)
	refresh()


func recruit(candidate: Officer) -> void:
	sim.roster.recruit(sim, candidate)
	refresh()


func train(officer: Officer, skill: Officer.Skill) -> void:
	sim.roster.train(sim, officer, skill)
	refresh()


func promote(officer: Officer) -> void:
	sim.roster.promote(sim, officer)
	refresh()


func remove_officer(officer: Officer) -> void:
	if officer.status == Officer.Status.COMMAND:
		sim.roster.relieve(sim, officer)
	else:
		sim.roster.discharge(sim, officer)
	refresh()


## The Admiral retires and the player carries on as the officer they chose.
func retire(successor: Officer) -> void:
	sim.government.retire(sim, successor)
	_council.show_council(sim)
	refresh()


func toggle_exploring(ship: Ship) -> void:
	sim.set_exploring(ship, not ship.ordered_exploring)
	refresh()


func send_home(ship: Ship) -> void:
	sim.send_home(ship)
	refresh()


func carry_on(ship: Ship) -> void:
	sim.carry_on(ship)
	refresh()


## Sends the patrol planned for a frigate, or with no plan stops the one it is on.
func press_patrol(ship: Ship) -> void:
	if ship.patrol_draft.is_empty():
		sim.order_ship(ship, sim.last_known(ship).state.next_star())
	else:
		sim.set_patrol(ship, ship.patrol_draft)
	refresh()


## Adds the selected system to the selected frigate's patrol plan, or takes it off.
func toggle_patrol_stop() -> void:
	var ship := sim.ships[_selected_ship]
	if _selected_star < 0 or not sim.can_patrol(ship):
		return
	if _selected_star in ship.patrol_draft:
		ship.patrol_draft.erase(_selected_star)
	elif ship.patrol_draft.size() < Simulation.PATROL_MAX:
		ship.patrol_draft.append(_selected_star)
	refresh()


func toggle_hunting(ship: Ship) -> void:
	sim.set_hunting(ship, not ship.ordered_hunting)
	refresh()


func set_stance(posture: Ship.Posture, withdraw: Ship.Withdraw, ship: Ship) -> void:
	sim.set_stance(ship, posture, withdraw)
	refresh()


func toggle_engage(ship: Ship) -> void:
	sim.set_stance(ship, ship.ordered_posture, ship.ordered_withdraw, 0 if ship.ordered_engage_rivals else 1)
	refresh()


func answer_ultimatum(ultimatum: Rivals.Ultimatum, given: Rivals.Answer) -> void:
	sim.rivals.answer(sim, ultimatum, given)
	refresh()


func decide_incident(incident: Rivals.Incident, choice: Rivals.Choice) -> void:
	sim.rivals.decide(sim, incident, choice)
	refresh()


func set_formation(option: Combat.Option, ship: Ship) -> void:
	sim.combat.reorganize(sim, ship, option)
	refresh()


func name_fleet(name: String, ship: Ship) -> void:
	if name != ship.formation_name:
		ship.formation_name = name
		refresh()


func toggle_service(ship: Ship) -> void:
	if ship.laid_up:
		sim.economy.reactivate(sim, ship)
	elif ship.role == "cargo" and ship.ordered_duty:
		sim.freight.end_route(sim, ship)
	else:
		sim.economy.lay_up(sim, ship)
	refresh()


## Switches the left-hand list between the fleet, groups, colonies, surveyed systems and officers.
func show_list(list: List) -> void:
	_shown_list = list
	%FleetTab.set_pressed_no_signal(list == List.FLEET)
	%ColoniesTab.set_pressed_no_signal(list == List.COLONIES)
	%SurveysTab.set_pressed_no_signal(list == List.SURVEYS)
	%OfficersTab.set_pressed_no_signal(list == List.OFFICERS)
	%GroupsTab.set_pressed_no_signal(list == List.GROUPS)
	_groups.visible = list == List.GROUPS
	_officers.visible = list == List.OFFICERS
	%Ships.visible = list == List.FLEET
	_freight.visible = list == List.COLONIES
	_fuel.visible = list == List.FLEET
	_building.visible = list == List.FLEET
	%Colonies.visible = list == List.COLONIES
	_surveys.visible = list == List.SURVEYS
	(_ships.find_parent("Scroll") as ScrollContainer).scroll_vertical = 0


## Opens the fleet list at the ships under construction.
func show_building() -> void:
	show_list(List.FLEET)
	# The list has to be laid out before it can scroll.
	await get_tree().process_frame
	await get_tree().process_frame
	(_building.find_parent("Scroll") as ScrollContainer).ensure_control_visible(_building)


## Selects a system and brings it into view on the sector map.
func open_star(id: int) -> void:
	_maps.leave_system()
	_maps.show_star(id)
	select_star(id)


## Goes to whatever a line of the "needs you" list or the log, or a search, is about.
func go_to(target: Variant) -> void:
	if target is String:
		match target:
			"budget": open_budget()
			"council": open_council()
			"threats": open_threats()
			"officers": show_list(List.OFFICERS)
			"fuel": show_list(List.FLEET)
			"awards": open_awards()
			_: open_readiness()
	elif target is StarSystem:
		open_star(target.id)
	elif target is Battle:
		set_speed(0.0)
		_battle.open(sim.combat.battles if target in sim.combat.battles else [target] as Array[Battle], target)
	elif target is Ship:
		show_list(List.FLEET)
		select_ship(target.id)
		_find_ship(target)
	elif target is Officer:
		show_list(List.OFFICERS)
		_officers.pick(target)
	elif target is Colony:
		show_list(List.COLONIES)
		open_star(target.star.id)
		_colonies.reveal(target)
	else:
		var star: Variant = target.get("star")
		if star is int and star >= 0:
			open_star(star)
		_mandates.point_to(target)


# Tints the console as the state drifts between Force and Diplomacy.
func _shift_chrome() -> void:
	if _shown_alignment == sim.government.alignment:
		return
	_shown_alignment = sim.government.alignment
	ConsoleTheme.use_alignment(_shown_alignment)
	theme = ConsoleTheme.build()


func refresh() -> void:
	_since_refresh = 0.0
	_shift_chrome()
	_update_clock()
	_attention.show_items(sim)
	_home.show_home(sim)
	_mandates.show_mandates(sim)
	_show_lists()
	_system.show_system(sim, _selected_star, sim.ships[_selected_ship], _maps.in_system, _selected_body)
	_maps.select(_selected_star, _selected_ship, _selected_body, _system.route_start)
	_maps.refresh()
	if _shown_revision != sim.revision:
		_rewrite_log()


func _rewrite_log() -> void:
	_shown_revision = sim.revision
	_log.show_log(sim)
	_announce_reports()


# Whether news that stops the clock comes with a screen of its own, which says it better.
static func _opens_a_screen(entry: Simulation.LogEntry) -> bool:
	return entry.battle != null or entry.text.begins_with("READINESS:") or entry.text.begins_with("Review of ")


# Chimes when a courier has brought something since the last look, and shows what is worth it over the map.
func _announce_reports() -> void:
	var fresh: Array[Simulation.LogEntry] = []
	if _heard:
		for entry in sim.log_entries:
			if entry == _heard:
				break
			var level := alerts.level(entry.kind as Alerts.Kind) if entry.kind >= 0 else AlertLevels.Level.LOG
			if entry.type in ["rep", "hos"] and (entry.kind < 0 or level != AlertLevels.Level.LOG):
				_sounds.play(Sounds.Cue.REPORT)
			if level != AlertLevels.Level.LOG and not (speed <= 0.0 and _opens_a_screen(entry)):
				fresh.append(entry)
	# Only the newest have room.
	for i in range(mini(fresh.size(), NewsFeed.MOST) - 1, -1, -1):
		_feed.post(fresh[i], LogPanel.unspoiled(fresh[i]),
				speed <= 0.0 and alerts.level(fresh[i].kind as Alerts.Kind) == AlertLevels.Level.STOP)
	_heard = sim.log_entries[0] if not sim.log_entries.is_empty() else null


func _new_ship_card(ship: Ship) -> ShipCard:
	var card := ShipCard.new()
	card.picked.connect(_pick_ship.bind(ship))
	card.find_pressed.connect(_find_ship.bind(ship))
	card.record_pressed.connect(open_record.bind(ship))
	card.service_toggled.connect(toggle_service.bind(ship))
	card.escort_picked.connect(set_escort.bind(ship))
	card.explore_toggled.connect(toggle_exploring.bind(ship))
	card.captain_picked.connect(assign_captain.bind(ship))
	card.hunt_toggled.connect(toggle_hunting.bind(ship))
	card.patrol_pressed.connect(press_patrol.bind(ship))
	card.patrol_cleared.connect(func() -> void:
		ship.patrol_draft.clear()
		refresh())
	card.repair_pressed.connect(send_home.bind(ship))
	card.fuel_pressed.connect(func() -> void:
		sim.fuel.send_fuel(sim, ship)
		refresh())
	card.haul_toggled.connect(func() -> void:
		sim.depots.set_hauling(sim, ship, not ship.hauls)
		refresh())
	card.carry_on_pressed.connect(carry_on.bind(ship))
	card.stance_picked.connect(set_stance.bind(ship))
	card.engage_toggled.connect(toggle_engage.bind(ship))
	card.formation_picked.connect(set_formation.bind(ship))
	card.fleet_named.connect(name_fleet.bind(ship))
	card.groups_pressed.connect(show_list.bind(List.GROUPS))
	card.envoy_embarked.connect(func() -> void:
		sim.diplomacy.embark(sim, ship)
		refresh())
	return card


func _new_colony_card(colony: Colony) -> ColonyCard:
	var card := ColonyCard.new()
	card.picked.connect(func() -> void:
		_clicked = colony
		open_star(colony.star.id)
		_colonies.reveal(colony))
	card.raid_orders_picked.connect(func(standing: Demands.Standing) -> void:
		sim.demands.set_standing(sim, colony, standing)
		refresh())
	return card


func _show_lists() -> void:
	_freight.show_freight(sim)
	_fuel.show_fuel(sim)
	_ships.show_ships(sim, _selected_ship, _new_ship_card)
	var fleet := sim.ships.filter(func(s: Ship) -> bool: return not s.gone).size()
	var known := _colonies.show_colonies(sim, _selected_star, _new_colony_card)
	_building.show_building(sim)
	var building := sim.economy.construction.size()
	%FleetTab.text = "Fleet (%d + %d)" % [fleet, building] if building else "Fleet (%d)" % fleet
	%FleetTab.tooltip_text = "%d in the fleet and %d under construction" % [fleet, building] if building else ""
	%ColoniesTab.text = "Colonies (%d)" % known
	%SurveysTab.text = "Surveyed (%d)" % SurveyList.surveyed(sim).size()
	_surveys.show_surveys(sim, _selected_star)
	var waiting := sim.roster.idle().size()
	%OfficersTab.text = "Officers (%d)" % sim.roster.serving().size() if waiting == 0 else "Officers · %d idle" % waiting
	_officers.show_officers(sim)
	var groups := _groups.show_groups(sim, sim.ships[_selected_ship], _selected_star)
	%GroupsTab.text = "Groups (%d)" % groups if groups else "Groups"


func _update_clock() -> void:
	_clock.text = "Day %d · Year %d" % [int(sim.now), int(sim.now / 365.0) + 1]


# Windows reports high-density screens by DPI; scale the interface to match.
func _match_screen_scale() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var window := get_window()
	var screen_scale := DisplayServer.screen_get_dpi(window.current_screen) / 96.0
	if screen_scale <= 1.0:
		return
	_screen_scale = screen_scale
	window.content_scale_factor = screen_scale
	var room := Vector2(DisplayServer.screen_get_usable_rect(window.current_screen).size) * 0.92
	window.size = Vector2i((Vector2(window.size) * screen_scale).min(room))
	window.move_to_center()


# The personnel screen fills the window, so the whole interface grows with it while it is open.
# That keeps text sharp, and drag previews and tooltips in proportion.
func _scale_personnel() -> void:
	var window := get_window()
	var wanted := _screen_scale
	if _personnel.visible:
		_maps.hold(true)
		wanted *= PersonnelScreen.zoom_for(Vector2(window.size) / _screen_scale)
	if not is_equal_approx(window.content_scale_factor, wanted):
		window.content_scale_factor = wanted
	if not _personnel.visible:
		_maps.hold(false)
