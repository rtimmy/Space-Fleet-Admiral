class_name SoundMenu
extends Button
## A button that opens the volume controls.

var _sounds: Sounds
var _panel := PopupPanel.new()
var _effects := HSlider.new()
var _hum := HSlider.new()
var _mute := CheckBox.new()


func _init(sounds: Sounds) -> void:
	_sounds = sounds
	name = "Sound"
	tooltip_text = "How loud the game is. Kept between sessions."
	var rows := GridContainer.new()
	rows.columns = 2
	rows.add_theme_constant_override("h_separation", 12)
	rows.add_theme_constant_override("v_separation", 8)
	_panel.add_child(rows)
	add_child(_panel)
	for line: Array in [["Alerts and clicks", _effects], ["Background hum", _hum]]:
		var label := Label.new()
		label.theme_type_variation = "Value"
		label.text = line[0]
		rows.add_child(label)
		var slider: HSlider = line[1]
		slider.max_value = 1.0
		slider.step = 0.05
		slider.custom_minimum_size = Vector2(150, 20)
		slider.size_flags_vertical = SIZE_SHRINK_CENTER
		slider.value_changed.connect(func(_value: float) -> void: _change())
		rows.add_child(slider)
	# A sample at the new level.
	_effects.drag_ended.connect(func(_changed: bool) -> void: _sounds.play(Sounds.Cue.DECISION))
	_mute.text = "Mute everything"
	_mute.toggled.connect(func(_on: bool) -> void: _change())
	rows.add_child(_mute)
	pressed.connect(_open)
	_panel.popup_hide.connect(_sounds.save)


func _ready() -> void:
	_show_state()


func _open() -> void:
	_effects.set_value_no_signal(_sounds.effects)
	_hum.set_value_no_signal(_sounds.hum)
	_mute.set_pressed_no_signal(_sounds.muted)
	_panel.reset_size()
	var at := get_screen_position() + Vector2(0, size.y + 4)
	_panel.popup(Rect2i(Vector2i(at), Vector2i.ZERO))


func _change() -> void:
	_sounds.effects = _effects.value
	_sounds.hum = _hum.value
	_sounds.muted = _mute.button_pressed
	_sounds.apply()
	_show_state()


func _show_state() -> void:
	text = "Sound off" if _sounds.muted else "Sound"
