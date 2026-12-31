class_name KeyControls
extends VBoxContainer
## The choice of keys, for the settings: press one's button, then the key it should have.

signal changed

var _buttons: Array[Button] = []
var _note := Label.new()
# The action waiting for a key, or -1.
var _waiting := -1


func _init() -> void:
	add_theme_constant_override("separation", 6)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 4)
	add_child(grid)
	# Down the first column, then the second.
	var half := ceili(KeyBindings.NAMES.size() / 2.0)
	_buttons.resize(KeyBindings.NAMES.size())
	for i in KeyBindings.NAMES.size():
		var action := i / 2 + (i % 2) * half
		var label := Label.new()
		label.theme_type_variation = "Value"
		label.text = KeyBindings.NAMES[action]
		label.size_flags_horizontal = SIZE_EXPAND_FILL
		grid.add_child(label)
		var button := Button.new()
		button.name = "Key%d" % action
		button.theme_type_variation = "Tab"
		button.toggle_mode = true
		button.custom_minimum_size.x = 96
		button.pressed.connect(_wait_for.bind(action))
		button.focus_exited.connect(func() -> void:
			if _waiting == action:
				_wait_for(-1))
		grid.add_child(button)
		_buttons[action] = button
	var foot := HBoxContainer.new()
	add_child(foot)
	_note.theme_type_variation = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.size_flags_horizontal = SIZE_EXPAND_FILL
	_note.size_flags_vertical = SIZE_SHRINK_CENTER
	foot.add_child(_note)
	var defaults := Button.new()
	defaults.name = "DefaultKeys"
	defaults.text = "Default keys"
	defaults.pressed.connect(func() -> void:
		KeyBindings.reset()
		_keep(""))
	foot.add_child(defaults)
	visibility_changed.connect(func() -> void: _wait_for(-1))
	_wait_for(-1)


## Takes the key pressed for the action that is waiting for one. Gives back false if none is.
func take(key: Key) -> bool:
	if _waiting < 0:
		return false
	if key in KeyBindings.MODIFIERS:
		return true
	var action := _waiting as KeyBindings.Action
	if key == KEY_ESCAPE and action != KeyBindings.Action.BACK:
		_wait_for(-1)
		return true
	_keep(KeyBindings.change(action, key))
	return true


func _keep(note: String) -> void:
	KeyBindings.save_choices()
	_wait_for(-1)
	if note:
		_note.text = note
	changed.emit()


func _wait_for(action: int) -> void:
	# Pressing the same button again gives up.
	_waiting = -1 if action == _waiting else action
	for i in _buttons.size():
		_buttons[i].set_pressed_no_signal(i == _waiting)
		_buttons[i].text = "Press a key" if i == _waiting else KeyBindings.label(i)
	_note.text = ("Press the key for “%s”, or Esc to leave it as it is." % KeyBindings.NAMES[_waiting] if _waiting >= 0
			else "Shift with “%s” goes to the one before. Esc always goes back." % KeyBindings.NAMES[KeyBindings.Action.NEXT_SHIP])
