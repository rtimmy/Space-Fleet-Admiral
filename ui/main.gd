extends Control
## The main screen: connects the controls, map and panels to the simulation.

enum List { FLEET, COLONIES, SURVEYS, OFFICERS, GROUPS }

## Game days per real second.
const SPEEDS: Array[float] = [0.0, 1.0, 7.0, 30.0]
const SPEED_LABELS: Array[String] = ["Pause", "1 d/s", "7 d/s", "30 d/s"]
const PANEL_REFRESH_SECONDS := 0.25
## The least room the map and its panels need, before the text is enlarged. Text stops growing at that.
const LEAST_ROOM := Vector2(1000, 600)
## Space around a screen that comes up over the map.
const SCREEN_EDGE := Vector2(24, 24)
## What the hint at the bottom of the map takes up when it has two lines.
const HINT_ROOM := 54.0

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
# How dense this screen is, and how much larger the player wants the text.
var _screen_scale := 1.0
var _text_scale := 1.0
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
var _standing := StandingMenu.new()
var _feed := NewsFeed.new()
var _title: TitleScreen
var _inbox := Inbox.new()
var _tour := TourCard.new()
## The Chief of Staff is showing the player the first steps in this game.
var on_tour := false
## The Chief of Staff explains things the first time they come up, and which ones they have (FirstTimes.Topic).
var explains := false
var explained: Array[int] = []
# The one on the card now, or -1.
var _explaining := -1
# The ship, colony, officer or surveyed system whose card or row the last click was on, or null.
var _clicked: Object
var _search := SearchBox.new()
## For tests and scripted sessions: go straight to a game, always with the same seed, and let it decide
## the luck too.
var repeatable := false
# The player has begun or loaded a game. Before that, one waits unseen behind the title screen.
var _playing := false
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

## Given after "--" on the command line, this adds a box that shows where everything really is.
const TRUTH_FLAG := "--show-truth"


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
		button.pressed.connect(set_speed.bind(SPEEDS[i]))
		%Speeds.add_child(button)
		_speed_buttons.append(button)
	_freight.add_sibling(_fuel)
	_fuel.moved_up.connect(func(traffic: Fuel.Traffic) -> void:
		sim.fuel.move_up(traffic)
		refresh())
	alerts.load_choices()
	alerts.changed.connect(_tell_staff)
	_standing.changed.connect(refresh)
	%Speeds.add_sibling(_standing)
	%Speeds.add_sibling(AlertMenu.new(alerts))
	%ShowTruth.visible = TRUTH_FLAG in OS.get_cmdline_user_args()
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
	_system.patrol.stop_added.connect(add_patrol_stop)
	_system.patrol.stop_dropped.connect(func(star: int) -> void:
		sim.ships[_selected_ship].patrol_draft.erase(star)
		refresh())
	_system.patrol.sent.connect(func() -> void: press_patrol(sim.ships[_selected_ship]))
	_system.patrol.cleared.connect(func() -> void:
		sim.ships[_selected_ship].patrol_draft.clear()
		refresh())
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
	_inbox.decisions.incident_decided.connect(decide_incident)
	_inbox.decisions.ultimatum_answered.connect(answer_ultimatum)
	_inbox.decisions.uprising_ordered.connect(func(uprising: Uprisings.Uprising, choice: Uprisings.Choice) -> void:
		sim.uprisings.choose(sim, uprising, choice)
		refresh())
	_mandates.mandate_refused.connect(func(mandate: Mandate) -> void:
		sim.government.refusals.refuse(sim, mandate)
		refresh())
	_inbox.decisions.uprising_played_down.connect(func(uprising: Uprisings.Uprising) -> void:
		sim.uprisings.play_down(sim, uprising)
		refresh())
	_inbox.decisions.uprising_owned_up.connect(func(uprising: Uprisings.Uprising) -> void:
		sim.uprisings.own_up(sim, uprising)
		refresh())
	_inbox.decisions.statement_made.connect(func(statement: Opinion.Statement, answer: Opinion.Answer) -> void:
		sim.opinion.make_statement(sim, statement, answer)
		refresh())
	_inbox.decisions.declaration_answered.connect(func(declaration: Independence.Declaration, recognize: bool) -> void:
		sim.independence.answer(sim, declaration, recognize, sim.now)
		refresh())
	_inbox.decisions.reserve_called.connect(func(price: Reserve.Price) -> void:
		sim.reserve.call_up(sim, price)
		refresh())
	_inbox.decisions.demand_answered.connect(func(demand: Demands.Demand, answer: Demands.Answer) -> void:
		sim.demands.reply(sim, demand, answer)
		refresh())
	_inbox.decisions.petition_answered.connect(func(petition: Separatism.Petition, agree: bool) -> void:
		sim.separatism.reply(sim, petition, agree)
		refresh())
	_inbox.decisions.war_shaded.connect(func(motion: War.Motion, change: int) -> void:
		sim.war.shade(motion, change)
		refresh())
	_inbox.decisions.war_dissent.connect(func(motion: War.Motion, dissent: bool) -> void:
		sim.war.set_dissent(motion, dissent)
		refresh())
	_inbox.decisions.breach_reported.connect(func(treaty: Diplomacy.Treaty) -> void:
		sim.diplomacy.report_sightings(treaty)
		refresh())
	_inbox.decisions.breach_set_aside.connect(func(treaty: Diplomacy.Treaty) -> void:
		sim.diplomacy.set_aside(treaty)
		refresh())
	_inbox.decisions.envoy_dissent.connect(func() -> void:
		sim.diplomacy.enter_dissent(sim)
		refresh())
	_inbox.decisions.war_requested.connect(func(crossing: Credibility.Crossing) -> void:
		sim.war.ask_for_war(sim, crossing.rival, "after its warships struck %s, behind your red line"
				% sim.stars[crossing.star].short_name())
		refresh())
	_inbox.decisions.war_sent.connect(func(motion: War.Motion) -> void:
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
	get_window().size_changed.connect(_scale_interface)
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
	_maps.add_child(_inbox)
	_inbox.picked.connect(go_to)
	_inbox.noticed.connect(func(kinds: Array[String]) -> void:
		_sounds.play(Sounds.Cue.GRAVE if "ultimatum" in kinds else Sounds.Cue.DECISION))
	_log.picked.connect(go_to)
	_maps.add_child(_feed)
	_maps.add_child(_tour)
	_tour.shown.connect(show_lesson)
	_tour.finished.connect(finish_lesson)
	_tour.ended.connect(end_tour)
	_tour.resized.connect(_make_way)
	_tour.visibility_changed.connect(_make_way)
	_feed.picked.connect(_log.open_entry)
	_inbox.opened.connect(_mandates.fold)
	_inbox.resized.connect(_show_tour)
	_mandates.opened.connect(_inbox.close)
	_inbox.resized.connect(_make_way)
	_inbox.visibility_changed.connect(_make_way)
	_maps.resized.connect(_make_way)
	_mandates.resized.connect(_make_way)
	(%Hint as Label).resized.connect(_make_way)
	_search.picked.connect(go_to)
	add_child(_search)
	# Under the screens, which come up over a search.
	move_child(_search, _council.get_index())
	var find := Button.new()
	find.name = "Find"
	find.text = "Find…"
	find.pressed.connect(func() -> void: _search.open(sim))
	%Speeds.get_parent().add_child(find)
	%Speeds.get_parent().move_child(find, %ShowTruth.get_index())
	var menu := Button.new()
	menu.name = "Menu"
	menu.text = "Menu"
	menu.pressed.connect(open_title)
	%Speeds.get_parent().add_child(menu)
	KeyBindings.load_choices()
	_title = TitleScreen.new(_sounds, _saved_face())
	_title.guided = not _had_tour()
	_title.keys_changed.connect(_show_keys)
	_title.text_size_picked.connect(_choose_text_size)
	_title.resumed.connect(refresh)
	_title.continue_requested.connect(func(info: SaveGame.Info) -> void: open_save(info.path))
	_title.begin_requested.connect(func() -> void: _unless_dropped(begin))
	_title.save_requested.connect(open_saves.bind(true))
	_title.load_requested.connect(open_saves.bind(false))
	_title.quit_requested.connect(func() -> void: _unless_unsaved("Quit", _quit, "Quit"))
	_title.alignment_shown.connect(_use_alignment)
	_title.face_picked.connect(func(face: ConsoleTheme.Face) -> void:
		var file := ConfigFile.new()
		file.load(GroupedList.settings_path())
		file.set_value("display", "face", face)
		file.save(GroupedList.settings_path())
		_choose_face(face))
	add_child(_title)
	_saves.save_requested.connect(save_as)
	_saves.load_requested.connect(func(info: SaveGame.Info) -> void:
		_unless_unsaved("Load “%s”" % info.name, open_save.bind(info.path)))
	for panel: Control in [_saves, _confirm, _notice]:
		add_child(panel)
	_show_keys()
	for screen in _screens():
		screen.visibility_changed.connect(_scale_interface)
		var frames: Array[Control] = [_frame_of(screen)]
		if screen == _title:
			frames.assign(_title._pages)
		for frame in frames:
			if frame:
				# Its contents can change while it is open, and the title screen turns its pages.
				frame.minimum_size_changed.connect(_scale_interface.call_deferred)
				frame.visibility_changed.connect(_scale_interface.call_deferred)
	_text_scale = _saved_text_size() / 100.0
	_scale_interface()
	if repeatable:
		begin()
	else:
		_title.roll_seed()
		new_sector()
		_title.open(false)


## Shows the menu, with the clock stopped.
func open_title() -> void:
	set_speed(0.0)
	_search.close()
	_notice.hide()
	_title.open(_playing, sim.government.alignment, sim.seed_value, sim.era.name)


# The inbox hangs below the mandates, and the news stays clear of both.
func _make_way() -> void:
	var below := _mandates.position.y + _mandates.size.y + 6.0
	_inbox.sit_at(below)
	_tour.fit(_maps.size.x)
	# In a small window they step aside for the mandates too, until those are folded away.
	_tour.step_aside(_mandates.is_open() and _mandates.get_rect().intersects(_tour.get_rect()))
	var lowest := _tour.position.y - 6.0 if _tour.visible else INF
	if _mandates.is_open():
		_feed.fit(_maps.size.x - _mandates.size.x, NewsFeed.AT.y, lowest)
	else:
		var beside := _maps.size.x - (_inbox.size.x if _inbox.visible else 0.0)
		# With large text in a small window there is no room beside the inbox's bar, only below it.
		if beside < NewsFeed.LEAST_WIDTH + NewsFeed.AT.x * 3.0 and not _inbox.is_open():
			beside = _maps.size.x
			below += _inbox.size.y + 6.0
		_feed.fit(beside, below, lowest)
	# The hint gives way when the inbox needs the room.
	var hint := %Hint as Label
	hint.self_modulate.a = 0.0 if _tour.visible or _inbox.visible and _inbox.get_global_rect().intersects(hint.get_global_rect()) else 1.0
	_notice.lift(maxf(0.0, (_tour.size.y if _tour.visible else hint.size.y) + 14.0 - HINT_ROOM))


# Everything that names a key.
func _show_keys() -> void:
	for i in _speed_buttons.size():
		var key := KeyBindings.label((KeyBindings.Action.PAUSE + i) as KeyBindings.Action)
		_speed_buttons[i].tooltip_text = "%s pauses, and carries on at the last speed" % key if i == 0 else "Key %s" % key
	(%Speeds.get_parent().get_node("Find") as Button).tooltip_text = "Find a ship, officer, colony or star by name (%s)" % KeyBindings.label(KeyBindings.Action.FIND)
	(%Speeds.get_parent().get_node("Menu") as Button).tooltip_text = "New game, save, load, settings and quit (%s)" % KeyBindings.label(KeyBindings.Action.BACK)
	_maps.show_hint()
	_mandates.show_fold()
	_inbox.show_key()


func _quit() -> void:
	if _autosave:
		_go_on_autosaving(INF)
	get_tree().quit()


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
	if key and key.pressed and not key.echo and _title.take_key(key.keycode):
		get_viewport().set_input_as_handled()
		return
	if key == null or not key.pressed or key.echo or key.ctrl_pressed or key.alt_pressed or key.meta_pressed:
		return
	var action := KeyBindings.action_for(key.keycode)
	if (action in [KeyBindings.Action.SAVE, KeyBindings.Action.LOAD] and _playing and not _saves.visible and not _confirm.visible
			and (typing == null or KeyBindings.is_function_key(key.keycode))):
		get_viewport().set_input_as_handled()
		if action == KeyBindings.Action.SAVE:
			quick_save()
		else:
			quick_load()
		return
	if typing:
		return
	# Esc itself comes later, once lists and boxes have had their use of it.
	if action == KeyBindings.Action.BACK and key.keycode != KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_go_back()
		return
	if _screens().any(func(screen: Control) -> bool: return screen.visible):
		return
	match action:
		KeyBindings.Action.PAUSE:
			set_speed(0.0 if speed > 0.0 else _last_speed)
		KeyBindings.Action.SLOW, KeyBindings.Action.MEDIUM, KeyBindings.Action.FAST:
			set_speed(SPEEDS[action - KeyBindings.Action.PAUSE])
		KeyBindings.Action.NEXT_SHIP:
			_next_idle_ship(-1 if key.shift_pressed else 1)
		KeyBindings.Action.FIND:
			_search.open(sim)
		KeyBindings.Action.FOLD:
			_mandates.toggle_fold()
		KeyBindings.Action.INBOX:
			_inbox.toggle()
		_:
			return
	get_viewport().set_input_as_handled()


# Every screen that comes up over the map, the topmost first.
func _screens() -> Array[Control]:
	return [_confirm, _saves, _title, _battle, _council, _epilogue, _threats, _readiness, _budget, _personnel, _record, _awards]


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
	if event.is_action_pressed("ui_cancel"):
		_go_back()


# Closes the topmost screen, or leaves the system view, or opens the menu.
func _go_back() -> void:
	for screen in _screens():
		if screen.visible:
			if screen == _title:
				_title.back()
			else:
				screen.call("close")
			return
	if _maps.in_system:
		_maps.leave_system()
	else:
		open_title()


# Starts a new game, asking first if this one isn't saved. After the office is abolished there is
# nothing left to lose.
func _unless_dropped(then: Callable) -> void:
	if sim.government.ending:
		then.call()
	else:
		_unless_unsaved("Start a new game", then, "Start a new game")


## Starts the game that the title screen has set up, for the player to play.
func begin() -> void:
	_playing = true
	new_sector()
	on_tour = _title.guided and not repeatable
	explains = on_tour
	refresh()


## Makes the game that the title screen has set up.
func new_sector() -> void:
	var new_sim := Simulation.new(_title.seed_value, _title.era_name, true, false, _title.regime, _title.term)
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
	_standing.show_sim(sim)
	_clicked = null
	on_tour = false
	explains = false
	explained.clear()
	_explaining = -1
	_autosave = null
	_autosaved_year = int(sim.now / Economy.YEAR)
	_search.close()
	_maps.show_sim(sim)
	for list: GroupedList in [_ships, _colonies, _surveys, _officers]:
		list.clear()
	_groups.clear()
	_inbox.clear()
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
	for screen in _screens():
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
		_notice.tell("Quick save made · %s · %s goes back to it" % [SaveScreen.date(sim.now), KeyBindings.label(KeyBindings.Action.LOAD)])


## Goes back to the quick save, asking first if that would lose anything.
func quick_load() -> void:
	var info := SaveGame.quick_save()
	if info == null:
		_notice.tell("There is no quick save yet. %s makes one." % KeyBindings.label(KeyBindings.Action.SAVE))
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
	_playing = true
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
		"tour": on_tour, "explains": explains, "explained": explained.duplicate(), "star": _selected_star, "ship": _selected_ship, "list": _shown_list, "maps": _maps.view(),
		"body": sim.stars[_selected_star].known_bodies().find(_selected_body) if _selected_star >= 0 else -1,
	}


# Goes back to it. This is from a file, so none of it is certain.
func _set_view(view: Dictionary) -> void:
	var number := func(key: String, size: int, otherwise: int) -> int:
		var value: Variant = view.get(key)
		return value if value is int and value >= 0 and value < size else otherwise
	show_list(number.call("list", List.size(), List.FLEET))
	on_tour = view.get("tour") is bool and view.tour
	# Games saved before there were explanations have them if they were on the tour.
	explains = view.explains if view.get("explains") is bool else on_tour
	if view.get("explained") is Array:
		for topic: Variant in view.explained:
			if topic is int and topic in FirstTimes.Topic.values() and topic not in explained:
				explained.append(topic)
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


## While a patrol is being planned this adds the star to it. Otherwise it
## sends the selected ship to a star at once, if the order form has nothing to warn of or to ask.
## Otherwise it only opens the form there.
func order_to(id: int) -> void:
	select_star(id)
	var ship := sim.ships[_selected_ship]
	var place := sim.stars[id].short_name()
	if PatrolPlan.is_open(sim, ship):
		var had := id in ship.patrol_draft
		add_patrol_stop()
		_notice.tell("%s is on the patrol already" % place if had else "%s added to the patrol" % place if id in ship.patrol_draft
				else "A patrol covers at most %d systems" % Simulation.PATROL_MAX)
		return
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


## Adds the selected system to the selected frigate's patrol plan.
func add_patrol_stop() -> void:
	var ship := sim.ships[_selected_ship]
	if _selected_star < 0 or not sim.can_patrol(ship):
		return
	if _selected_star not in ship.patrol_draft and ship.patrol_draft.size() < Simulation.PATROL_MAX:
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


## Opens the list of officers at this year's candidates.
func show_candidates() -> void:
	show_list(List.OFFICERS)
	await get_tree().process_frame
	await get_tree().process_frame
	var scroll := _officers.find_parent("Scroll") as ScrollContainer
	scroll.scroll_vertical += int(_officers.candidates_top() - scroll.global_position.y)


## Selects a system and brings it into view on the sector map.
func open_star(id: int) -> void:
	_maps.leave_system()
	_maps.show_star(id)
	select_star(id)


## Selects what the Chief of Staff is talking about, and leaves the rest to the player.
func show_lesson(lesson: FirstSteps.Lesson) -> void:
	if lesson.topic >= 0:
		go_to(lesson.target)
		return
	if lesson.build:
		_home.point_out_building()
		return
	show_list(List.FLEET)
	select_ship(lesson.ship.id)
	open_star(lesson.star.id)
	_maps.point_out_star(lesson.star.id)
	_system.show_orders()


## Goes on from the first steps, or from something explained, to whatever comes next.
func finish_lesson(lesson: FirstSteps.Lesson) -> void:
	if lesson.topic < 0:
		on_tour = false
	elif lesson.topic not in explained:
		explained.append(lesson.topic)
	if not on_tour and (not explains or explained.size() == FirstTimes.Topic.size()):
		end_tour()
	else:
		refresh()


## Ends the tour and the explanations. New games no longer offer them unless the player asks.
func end_tour() -> void:
	on_tour = false
	explains = false
	_title.guided = false
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	file.set_value("tour", "done", true)
	file.save(GroupedList.settings_path())
	refresh()


static func _had_tour() -> bool:
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	return file.get_value("tour", "done", false) is bool and file.get_value("tour", "done", false)


# They don't talk in two places at once: while the inbox is open, they are there.
func _show_tour() -> void:
	var lesson: FirstSteps.Lesson = FirstSteps.lesson(sim) if on_tour else null
	_explaining = FirstTimes.choose(sim, explained, _explaining, lesson != null and lesson.action != "") if explains else -1
	if _explaining >= 0:
		lesson = FirstTimes.lesson(sim, _explaining as FirstTimes.Topic)
	if lesson:
		_tour.show_lesson(sim, lesson)
	_tour.visible = lesson != null and not _inbox.is_open()


## Goes to whatever a line of the "needs you" list or the log, or a search, is about.
func go_to(target: Variant) -> void:
	if target is String:
		match target:
			"budget": open_budget()
			"council": open_council()
			"threats": open_threats()
			"officers": show_list(List.OFFICERS)
			"candidates": show_candidates()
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
		if target is Mandate:
			_mandates.point_to(target)
		else:
			_inbox.point_to(target)


# Tints the console as the state drifts between Force and Diplomacy.
func _shift_chrome() -> void:
	if _shown_alignment == sim.government.alignment:
		return
	_use_alignment(sim.government.alignment)


func _use_alignment(alignment: float) -> void:
	_shown_alignment = alignment
	ConsoleTheme.use_alignment(alignment)
	theme = ConsoleTheme.build()


func refresh() -> void:
	_since_refresh = 0.0
	_shift_chrome()
	_update_clock()
	_inbox.show_items(sim)
	_show_tour()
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


# Enlarges the whole interface by as much as the player wants, but no more than leaves room for what is
# on screen. That keeps text sharp, and tooltips and drag previews in proportion. The personnel screen
# fills the window, so it grows with that too.
func _scale_interface() -> void:
	var window := get_window()
	var room := Vector2(window.size) / _screen_scale
	var larger := _larger_text(room, LEAST_ROOM)
	_title.show_text_room(_text_scale, larger)
	var covered := false
	for screen in _screens():
		if not screen.visible:
			continue
		covered = true
		var frame := _frame_of(screen)
		if screen == _personnel:
			larger = maxf(PersonnelScreen.zoom_for(room), minf(larger, _larger_text(room, PersonnelScreen.LEAST_ROOM)))
		elif frame:
			larger = minf(larger, _larger_text(room, frame.get_combined_minimum_size() + SCREEN_EDGE))
	if covered:
		_maps.hold(true)
	if not is_equal_approx(window.content_scale_factor, _screen_scale * larger):
		window.content_scale_factor = _screen_scale * larger
	if not covered:
		_maps.hold(false)


# How much larger the text can be, up to what the player wants, if this much has to fit.
func _larger_text(room: Vector2, needed: Vector2) -> float:
	return clampf(minf(room.x / needed.x, room.y / needed.y), 1.0, _text_scale)


# What has to fit of a screen, or null if it fills the window.
func _frame_of(screen: Control) -> Control:
	for child in screen.get_children():
		if child is CenterContainer:
			return child
	return _title.frame() if screen == _title else null


func _choose_text_size(percent: int) -> void:
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	file.set_value("display", "text_size", percent)
	file.save(GroupedList.settings_path())
	_text_scale = percent / 100.0
	_scale_interface()


static func _saved_text_size() -> int:
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	var kept: Variant = file.get_value("display", "text_size", 100)
	return kept if kept is int and kept in TitleScreen.TEXT_SIZES else 100
