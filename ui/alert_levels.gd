class_name AlertLevels
extends RefCounted
## How much each kind of important news interrupts the player. Kept between sessions, and not part of a saved game.

signal changed

## STOP stops the clock, NOTIFY shows the news over the map while the clock runs, LOG only writes it in the log.
enum Level { STOP, NOTIFY, LOG }

const LEVEL_NAMES: Array[String] = ["Stop", "Notify", "Log only"]
const SECTION := "alerts"

## In the order of Alerts.Kind: what it is called, what it covers, and its level at first.
const KINDS: Array[Array] = [
	["Decisions and serious news", "Ultimatums, demands, petitions, votes, reviews, uprisings, losses and anything else that matters", Level.STOP],
	["Battles", "Battle reports, and captains who ask to come home after one", Level.STOP],
	["Raids and harassment", "Raiders and rivals who rob colonies, depots and cargo transports", Level.NOTIFY],
	["Raiders and warships sighted", "Also an unidentified ship at Sol that the council asks about", Level.NOTIFY],
	["Other ships sighted", "Scouts and unidentified ships", Level.LOG],
	["Survey results", "Also people of the Rush who are found", Level.NOTIFY],
	["Ships ready for orders", "Built, repaired, back at Sol, or unable to do what they were sent for", Level.NOTIFY],
	["Ships on station", "Arrivals, and ships that join a squadron", Level.LOG],
	["Colonies", "Founding, growth, supplies, unrest, pacts and depots", Level.NOTIFY],
	["Officers", "Tours that are over, and officers who leave or think of it", Level.NOTIFY],
	["Officers' training and plans", "Finished courses, tours that end soon, and officers growing restless", Level.LOG],
	["Decorations", "Medals the staff recommend during the year", Level.NOTIFY],
	["Politics", "Claims, election campaigns, the threat assessment and war-weariness", Level.NOTIFY],
]

var _levels: Array[Level] = []


func _init() -> void:
	reset()


func reset() -> void:
	_levels.clear()
	for kind in KINDS:
		_levels.append(kind[2])
	changed.emit()


func level(kind: Alerts.Kind) -> Level:
	return _levels[kind]


func set_level(kind: Alerts.Kind, to: Level) -> void:
	_levels[kind] = to
	changed.emit()


func set_all(to: Level) -> void:
	_levels.fill(to)
	changed.emit()


## The kinds that stop the clock.
func stopping() -> Array[Alerts.Kind]:
	var found: Array[Alerts.Kind] = []
	for kind: Alerts.Kind in Alerts.Kind.values():
		if _levels[kind] == Level.STOP:
			found.append(kind)
	return found


## Restores the choices of the last session.
func load_choices() -> void:
	var file := ConfigFile.new()
	if file.load(GroupedList.settings_path()) != OK:
		return
	for kind: Alerts.Kind in Alerts.Kind.values():
		var kept: Variant = file.get_value(SECTION, Alerts.Kind.keys()[kind], _levels[kind])
		if kept is int and kept >= 0 and kept < Level.size():
			_levels[kind] = kept
	changed.emit()


func save_choices() -> void:
	var file := ConfigFile.new()
	file.load(GroupedList.settings_path())
	for kind: Alerts.Kind in Alerts.Kind.values():
		file.set_value(SECTION, Alerts.Kind.keys()[kind], int(_levels[kind]))
	file.save(GroupedList.settings_path())
