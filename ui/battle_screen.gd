class_name BattleScreen
extends ColorRect
## Battle reports. A new one can be watched before its result is shown, and the latest
## battles can be played again.

## The player has been shown how a battle ended.
signal result_seen
signal closed

const SPEEDS: Array[float] = [1.0, 2.0, 4.0, 8.0]
const OUTCOME_NAMES: Array[String] = ["Clan destroyed", "Driven off", "Withdrew", "Beaten"]
const OUTCOME_COLORS: Array[Color] = [
	ConsoleTheme.SURVEYED, ConsoleTheme.SURVEYED, ConsoleTheme.STALE, ConsoleTheme.HOSTILE,
]

var _battles: Array[Battle] = []
var _battle: Battle
# The result is on the screen.
var _told := false
var _speed := 0

var _title := Label.new()
var _close := Button.new()
var _list := VBoxContainer.new()
var _view := BattleView.new()
var _caption := Label.new()
var _play := Button.new()
var _speed_button := Button.new()
var _skip := Button.new()
var _outcome := Label.new()
var _text := Label.new()


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.8)
	visible = false
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	frame.add_child(rows)

	var top := HBoxContainer.new()
	rows.add_child(top)
	_title.theme_type_variation = "Title"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_title)
	_close.name = "Close"
	_close.text = "Back to work"
	_close.pressed.connect(close)
	top.add_child(_close)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	rows.add_child(columns)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = 210
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_list)

	var stage := VBoxContainer.new()
	stage.add_theme_constant_override("separation", 8)
	columns.add_child(stage)
	stage.add_child(_view)
	_view.finished.connect(_tell)
	var controls := HBoxContainer.new()
	stage.add_child(controls)
	_play.name = "Play"
	_play.pressed.connect(_toggle_play)
	controls.add_child(_play)
	_speed_button.pressed.connect(func() -> void:
		_speed = (_speed + 1) % SPEEDS.size()
		_update_controls())
	_speed_button.tooltip_text = "Playback speed"
	controls.add_child(_speed_button)
	_skip.name = "Skip"
	_skip.pressed.connect(func() -> void:
		_view.skip_to_end()
		_tell())
	controls.add_child(_skip)
	_caption.theme_type_variation = "Data"
	_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	controls.add_child(_caption)
	_outcome.theme_type_variation = "Condition"
	stage.add_child(_outcome)
	_text.theme_type_variation = "Value"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Room for the report, so that nothing jumps when it appears.
	_text.custom_minimum_size = Vector2(760, 84)
	stage.add_child(_text)


func _process(_delta: float) -> void:
	if visible and _battle:
		_caption.text = _view.caption()


## Shows the battles headquarters knows about, the newest first, opening one of them.
func open(battles: Array[Battle], battle: Battle) -> void:
	_battles = battles
	visible = true
	_show(battle)


func close() -> void:
	if _battle and not _battle.seen:
		_tell()
	_view.playing = false
	visible = false
	closed.emit()


## Forgets the battle on show without telling its result, as another game takes over.
func stop() -> void:
	_view.playing = false
	_view.battle = null
	_battle = null
	_battles = []
	for button in _list.get_children():
		_list.remove_child(button)
		button.queue_free()


func _show(battle: Battle) -> void:
	_battle = battle
	_told = false
	_view.show_battle(battle)
	if battle.seen:
		_view.skip_to_end()
		_told = true
	_update()
	_play.grab_focus()


func _toggle_play() -> void:
	if _view.playing:
		_view.playing = false
	else:
		_view.play()
	_update_controls()


# The result may be shown now.
func _tell() -> void:
	_told = true
	if not _battle.seen:
		_battle.seen = true
		result_seen.emit()
	_update()


func _update() -> void:
	_title.text = "BATTLE AT %s · DAY %d" % [_battle.star.short_name().to_upper(), _battle.day]
	_outcome.text = OUTCOME_NAMES[_battle.outcome] if _told else "A battle report has come in"
	_outcome.add_theme_color_override("font_color", OUTCOME_COLORS[_battle.outcome] if _told else ConsoleTheme.INK)
	if _told:
		_text.text = "%s %s" % [_battle.text.trim_prefix("BATTLE: "), _battle.range_story()]
	else:
		var names := Combat.names(_battle.our_side())
		_text.text = "%s met %s. The news took %d days to get here." % [names, _battle.enemy_text(),
				roundi(_battle.heard - _battle.day)]
	_list_battles()
	_update_controls()


func _update_controls() -> void:
	_view.speed = SPEEDS[_speed]
	_play.text = "Pause" if _view.playing else "Watch again" if _told else "Watch the battle" if _view.time <= 0.0 else "Go on"
	_play.theme_type_variation = "" if _told else "Primary"
	_close.theme_type_variation = "Primary" if _told else ""
	_speed_button.text = "Speed ×%d" % roundi(SPEEDS[_speed])
	_skip.text = "Read the result"
	_skip.visible = not _told or _view.playing


func _list_battles() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for battle in _battles:
		var button := Button.new()
		button.theme_type_variation = "Row"
		button.toggle_mode = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.text = "Day %d · %s\n%s" % [battle.day, battle.star.short_name(),
				OUTCOME_NAMES[battle.outcome] if battle.seen else "New report"]
		button.add_theme_color_override("font_color", OUTCOME_COLORS[battle.outcome] if battle.seen else ConsoleTheme.INK)
		button.set_pressed_no_signal(battle == _battle)
		button.pressed.connect(_show.bind(battle))
		_list.add_child(button)
