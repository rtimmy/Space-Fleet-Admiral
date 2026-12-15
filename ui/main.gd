extends Control
## The sector command screen: connects the controls, map and panels to the simulation.

## Game days per real second.
const SPEEDS: Array[float] = [0.0, 1.0, 7.0, 30.0]
const SPEED_LABELS: Array[String] = ["Pause", "1 d/s", "7 d/s", "30 d/s"]
const PANEL_REFRESH_SECONDS := 0.25
const LOG_COLORS := {"cmd": "6f8db0", "rep": "cfe6ff", "hos": "ff4d4d"}

var sim: Simulation
var speed := 0.0

var _selected_ship := 0
var _selected_star := -1
var _selected_body: SystemBody
var _shown_revision := -1
var _since_refresh := 0.0
var _cards: Array[ShipCard] = []
var _speed_buttons: Array[Button] = []

@onready var _clock: Label = %Clock
@onready var _auto_pause: CheckBox = %AutoPause
@onready var _era: OptionButton = %Era
@onready var _seed: SpinBox = %Seed
@onready var _maps: MapArea = %MapArea
@onready var _system: SystemPanel = %SystemPanel
@onready var _log: RichTextLabel = %Log


func _enter_tree() -> void:
	theme = ConsoleTheme.build()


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
	for era_name in Era.NAMES:
		_era.add_item(era_name)
	_era.select(Era.NAMES.find("Middle"))
	_era.item_selected.connect(func(_index: int) -> void: new_sector())
	%NewSector.pressed.connect(new_sector)
	%ShowTruth.toggled.connect(_maps.set_show_truth)
	_maps.star_picked.connect(select_star)
	_maps.body_picked.connect(select_body)
	_maps.view_changed.connect(refresh)
	_system.body_picked.connect(select_body)
	_system.view_requested.connect(func() -> void: _maps.enter_system(_selected_star))
	_system.order_requested.connect(send_order)
	new_sector()


func _process(delta: float) -> void:
	if speed <= 0.0:
		return
	# Cap the step so a stalled window doesn't skip ahead.
	if sim.advance(minf(delta, 0.1) * speed, _auto_pause.button_pressed):
		set_speed(0.0)
	_maps.refresh()
	_update_clock()
	_since_refresh += delta
	if _since_refresh > PANEL_REFRESH_SECONDS or sim.revision != _shown_revision:
		refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_maps.leave_system()


func new_sector() -> void:
	# Include a seed that has been typed but not confirmed with Enter.
	_seed.apply()
	sim = Simulation.new(int(_seed.value), _era.get_item_text(_era.selected))
	_maps.show_sim(sim)
	for card in _cards:
		card.queue_free()
	_cards.clear()
	for ship in sim.ships:
		var card := ShipCard.new()
		card.picked.connect(select_ship.bind(ship.id))
		%Ships.add_child(card)
		_cards.append(card)
	_selected_ship = 0
	_selected_star = -1
	_shown_revision = -1
	_selected_body = null
	set_speed(0.0)


func set_speed(value: float) -> void:
	speed = value
	for i in SPEEDS.size():
		_speed_buttons[i].set_pressed_no_signal(SPEEDS[i] == speed)
	refresh()


func select_ship(id: int) -> void:
	_selected_ship = id
	refresh()


func select_star(id: int) -> void:
	_selected_star = id
	_selected_body = null
	refresh()


func select_body(body: SystemBody) -> void:
	_selected_body = body
	refresh()


func send_order() -> void:
	sim.order_ship(sim.ships[_selected_ship], _selected_star)
	refresh()


func refresh() -> void:
	_since_refresh = 0.0
	_update_clock()
	for i in _cards.size():
		_cards[i].show_ship(sim, sim.ships[i])
		_cards[i].selected = i == _selected_ship
	_maps.select(_selected_star, _selected_ship, _selected_body)
	_maps.refresh()
	_system.show_system(sim, _selected_star, sim.ships[_selected_ship], _maps.in_system, _selected_body)
	if _shown_revision != sim.revision:
		_shown_revision = sim.revision
		_log.text = "\n".join(sim.log_entries.map(_format_entry))
		_log.scroll_to_line(0)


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
	window.content_scale_factor = screen_scale
	var room := Vector2(DisplayServer.screen_get_usable_rect(window.current_screen).size) * 0.92
	window.size = Vector2i((Vector2(window.size) * screen_scale).min(room))
	window.move_to_center()


static func _format_entry(entry: Simulation.LogEntry) -> String:
	return "[color=#8fc3ec]Day %d[/color]  [color=#%s]%s[/color]" % [
			roundi(entry.time), LOG_COLORS[entry.type], entry.text.replace("[", "[lb]")]
