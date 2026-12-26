class_name Sounds
extends Node
## The console's sounds, and how loud the player wants them. tools/make_sounds.gd makes them.
## Tests and scripts stay silent.

## In order of importance. When several come at once, only the most important is heard.
enum Cue { CLICK, REPORT, DECISION, GRAVE }

const STREAMS: Array[AudioStream] = [
	preload("../sound/click.wav"), preload("../sound/report.wav"), preload("../sound/decision.wav"), preload("../sound/grave.wav"),
]
const HUM: AudioStreamWAV = preload("../sound/hum.wav")
## Seconds before a cue may be heard again, or give way to a less important one.
const GAPS: Array[float] = [0.04, 4.0, 1.5, 2.5]
const EFFECTS := 0.7
const HUM_LEVEL := 0.35

var effects := EFFECTS
var hum := HUM_LEVEL
var muted := false
## The latest cue to be heard, or -1.
var latest := -1

var _players: Array[AudioStreamPlayer] = []
var _hum := AudioStreamPlayer.new()
# The most important cue asked for since the last frame, or -1.
var _asked := -1
# Seconds until each cue may be heard again.
var _waits: Array[float] = [0.0, 0.0, 0.0, 0.0]


func _init() -> void:
	for stream in STREAMS:
		var player := AudioStreamPlayer.new()
		player.stream = stream
		_players.append(player)
		add_child(player)
	var endless: AudioStreamWAV = HUM.duplicate()
	endless.loop_mode = AudioStreamWAV.LOOP_FORWARD
	endless.loop_end = roundi(endless.get_length() * endless.mix_rate)
	_hum.stream = endless
	add_child(_hum)


func _enter_tree() -> void:
	# Every button clicks, including those made later.
	get_tree().node_added.connect(_listen)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_listen)


func _ready() -> void:
	var file := ConfigFile.new()
	if file.load(GroupedList.settings_path()) == OK:
		effects = _level(file.get_value("sound", "effects", EFFECTS), EFFECTS)
		hum = _level(file.get_value("sound", "hum", HUM_LEVEL), HUM_LEVEL)
		muted = file.get_value("sound", "muted", false) == true
	apply()


## Asks for a cue. It is heard on the next frame, unless something more important is.
func play(cue: Cue) -> void:
	if cue == Cue.CLICK:
		_hear(cue)
	else:
		_asked = maxi(_asked, cue)


## Sets the players to the levels chosen.
func apply() -> void:
	for player in _players:
		player.volume_db = linear_to_db(maxf(effects * effects, 0.0001))
	_hum.volume_db = linear_to_db(maxf(hum * hum, 0.0001))
	var wanted := not muted and hum > 0.0 and not _is_script()
	if wanted != _hum.playing:
		_hum.playing = wanted


func save() -> void:
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	file.set_value("sound", "effects", effects)
	file.set_value("sound", "hum", hum)
	file.set_value("sound", "muted", muted)
	file.save(GroupedList.settings_path())


func _process(delta: float) -> void:
	for i in _waits.size():
		_waits[i] = maxf(0.0, _waits[i] - delta)
	if _asked >= 0:
		_hear(_asked as Cue)
		_asked = -1


func _hear(cue: Cue) -> void:
	if _waits[cue] > 0.0:
		return
	_waits[cue] = GAPS[cue]
	if cue != Cue.CLICK:
		for lesser in range(Cue.REPORT, cue):
			_waits[lesser] = maxf(_waits[lesser], GAPS[cue])
	latest = cue
	if not muted and effects > 0.0 and not _is_script():
		_players[cue].play()


func _listen(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(_click):
		node.pressed.connect(_click)


func _click() -> void:
	play(Cue.CLICK)


static func _is_script() -> bool:
	return GroupedList.settings_path() != "user://lists.cfg"


static func _level(value: Variant, otherwise: float) -> float:
	return clampf(value, 0.0, 1.0) if (value is float or value is int) and is_finite(value) else otherwise
