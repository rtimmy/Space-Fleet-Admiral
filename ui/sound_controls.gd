class_name SoundControls
extends GridContainer
## The volume controls, for the settings.

var _sounds: Sounds
var _effects := HSlider.new()
var _hum := HSlider.new()
var _mute := CheckBox.new()


func _init(sounds: Sounds) -> void:
	_sounds = sounds
	columns = 2
	add_theme_constant_override("h_separation", 24)
	add_theme_constant_override("v_separation", 10)
	for line: Array in [["Alerts and clicks", _effects], ["Background pad", _hum]]:
		var label := Label.new()
		label.theme_type_variation = "Value"
		label.text = line[0]
		add_child(label)
		var slider: HSlider = line[1]
		slider.max_value = 1.0
		slider.step = 0.05
		slider.custom_minimum_size = Vector2(260, 20)
		slider.size_flags_vertical = SIZE_SHRINK_CENTER
		slider.value_changed.connect(func(_value: float) -> void: _change())
		slider.drag_ended.connect(func(_changed: bool) -> void: _sounds.save())
		add_child(slider)
	# A sample at the new level.
	_effects.drag_ended.connect(func(_changed: bool) -> void: _sounds.play(Sounds.Cue.DECISION))
	_mute.text = "Mute everything"
	_mute.toggled.connect(func(_on: bool) -> void: _change())
	add_child(_mute)
	# The arrow keys move a slider without a drag.
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			_sounds.save())


func show_levels() -> void:
	_effects.set_value_no_signal(_sounds.effects)
	_hum.set_value_no_signal(_sounds.hum)
	_mute.set_pressed_no_signal(_sounds.muted)


func _change() -> void:
	_sounds.effects = _effects.value
	_sounds.hum = _hum.value
	_sounds.muted = _mute.button_pressed
	_sounds.apply()
