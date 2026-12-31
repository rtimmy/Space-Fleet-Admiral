class_name KeyBindings
extends RefCounted
## Which key does what. The player can change them, and the choice is kept between sessions. Esc always goes
## back, whatever else does.

enum Action { PAUSE, SLOW, MEDIUM, FAST, NEXT_SHIP, FIND, FOLD, INBOX, SAVE, LOAD, BACK }

const NAMES: Array[String] = ["Pause or carry on", "1 day a second", "7 days a second", "30 days a second",
		"Next waiting ship", "Find by name", "Mandates", "Inbox", "Quick save", "Back to the quick save", "Close, or open the menu"]
const DEFAULTS: Array[Key] = [KEY_SPACE, KEY_1, KEY_2, KEY_3, KEY_TAB, KEY_F, KEY_M, KEY_I, KEY_F5, KEY_F9, KEY_ESCAPE]
const SECTION := "keys"
const MODIFIERS: Array[Key] = [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK, KEY_NUMLOCK, KEY_SCROLLLOCK]

static var _keys: Array[Key] = DEFAULTS.duplicate()


## The action a key does, or -1. The digits beside the letters and on the number pad are the same.
static func action_for(key: Key) -> int:
	return _keys.find(_plain(key))


## The key's name, such as "Space".
static func label(action: Action) -> String:
	return key_name(_keys[action])


static func key_name(key: Key) -> String:
	return "Esc" if key == KEY_ESCAPE else OS.get_keycode_string(key)


## Gives an action another key, and says what else changed. If another action had the key, they trade.
static func change(action: Action, to: Key) -> String:
	to = _plain(to)
	var before := _keys[action]
	if to == before:
		return ""
	if to == KEY_ESCAPE and action != Action.BACK:
		return "Esc always goes back, so it can't do anything else."
	var other := _keys.find(to)
	if other >= 0 and before == KEY_ESCAPE:
		return "%s is taken: %s." % [key_name(to), NAMES[other]]
	_keys[action] = to
	if other < 0:
		return ""
	_keys[other] = before
	return "%s had that key, and has %s now." % [NAMES[other], key_name(before)]


static func reset() -> void:
	_keys = DEFAULTS.duplicate()


## Is it a key that types nothing, so that it can work while the player is typing?
static func is_function_key(key: Key) -> bool:
	return key >= KEY_F1 and key <= KEY_F35


## Restores the choices of the last session. If they make no sense, all go back to the defaults.
static func load_choices() -> void:
	reset()
	var file := ConfigFile.new()
	if file.load(GroupedList.settings_path()) != OK:
		return
	var kept: Array[Key] = []
	var saved: Array = Action.keys().map(func(action: String) -> Variant: return file.get_value(SECTION, action) if file.has_section_key(SECTION, action) else null)
	for action: Action in Action.values():
		# An action that is newer than the file gets a key the player hasn't given to another.
		var value: Variant = saved[action]
		if value == null:
			value = DEFAULTS[action]
			for key in range(KEY_A, KEY_Z + 1):
				if value in saved or value in kept:
					value = key
		if not value is int or value & ~KEY_CODE_MASK or value in kept or key_name(value) == "" or value in MODIFIERS or value == KEY_ESCAPE and action != Action.BACK:
			return
		kept.append(value as Key)
	_keys = kept


static func save_choices() -> void:
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	for action: Action in Action.values():
		file.set_value(SECTION, Action.keys()[action], int(_keys[action]))
	file.save(GroupedList.settings_path())


static func _plain(key: Key) -> Key:
	return (KEY_0 + key - KEY_KP_0) as Key if key >= KEY_KP_0 and key <= KEY_KP_9 else key
