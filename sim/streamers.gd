class_name Streamers
extends RefCounted
## The streamers on a ship's flag. They are worked out from its service record, which nothing is
## ever taken from, so a ship never loses one, and a lost ship keeps them all. They change nothing
## about how a ship sails or fights.

## One for each campaign a ship took part in, and one for each line of work it has done enough of.
enum Kind { CAMPAIGN, COMBAT, DEFENSE, EXPLORATION, CONVOY, LANDING, DIPLOMACY }
enum Grade { NONE, BRONZE, SILVER, GOLD }

const NAMES: Array[String] = ["Campaign", "Combat", "Colony Defense", "Exploration", "Convoy", "Landing", "Diplomatic Service"]
const GRADE_NAMES: Array[String] = ["", "Bronze", "Silver", "Gold"]
## What each counts, for one and for more.
const COUNTED: Array[Array] = [["", ""], ["battle won", "battles won"],
		["battle won at one of our colonies", "battles won at our colonies"], ["system surveyed", "systems surveyed"],
		["convoy brought in", "convoys brought in"], ["landing that held", "landings that held"],
		["treaty or peace brought back", "treaties and peaces brought back"]]
## How many it takes for bronze, silver and gold: see the balance log, 2026-12-28.
const MILESTONES: Array[Array] = [[], [3, 6, 10], [2, 3, 5], [10, 25, 50], [10, 25, 50], [1, 2, 3], [1, 2, 3]]


class Streamer:
	var kind := Kind.CAMPAIGN
	## The campaign's name, or the kind's.
	var name := ""
	## NONE for a campaign.
	var grade := Grade.NONE
	## How many it has done of what this counts.
	var done := 0
	## The entry that earned it, and each grade after.
	var earned: Array[ServiceRecords.Entry] = []

	func title() -> String:
		return "%s %s streamer" % [GRADE_NAMES[grade], name] if grade else "%s streamer" % name

	## How many it takes for the next grade, or 0 if there is none.
	func next() -> int:
		return MILESTONES[kind][grade] if kind != Kind.CAMPAIGN and grade < Grade.GOLD else 0


## The streamers on a ship's flag, campaigns first.
static func of_ship(sim: Simulation, ship: Ship) -> Array[Streamer]:
	return progress(sim, ship).filter(func(s: Streamer) -> bool: return not s.earned.is_empty())


## The same, with those it has made a start on but not earned.
static func progress(sim: Simulation, ship: Ship) -> Array[Streamer]:
	var entries := ServiceRecords.told(sim, sim.records.of_ship(sim, ship))
	# Counted in the order headquarters heard.
	entries.sort_custom(func(a: ServiceRecords.Entry, b: ServiceRecords.Entry) -> bool:
		return a.heard < b.heard if a.heard != b.heard else a.day < b.day)
	var campaigns: Array[Streamer] = []
	var work := {}
	for entry in entries:
		if entry.kind == ServiceRecords.Kind.CAMPAIGN:
			var campaign := Streamer.new()
			campaign.name = entry.detail
			campaign.earned.append(entry)
			campaigns.append(campaign)
			continue
		for kind in _counts_toward(entry):
			if not work.has(kind):
				work[kind] = Streamer.new()
				work[kind].kind = kind
				work[kind].name = NAMES[kind]
			var streamer: Streamer = work[kind]
			streamer.done += 1
			if streamer.done == streamer.next():
				streamer.grade = (streamer.grade + 1) as Grade
				streamer.earned.append(entry)
	for kind: Kind in Kind.values():
		if work.has(kind):
			campaigns.append(work[kind])
	return campaigns


static func _counts_toward(entry: ServiceRecords.Entry) -> Array[Kind]:
	var kinds: Array[Kind] = []
	if not entry.success:
		return kinds
	match entry.kind:
		ServiceRecords.Kind.BATTLE:
			kinds.append(Kind.COMBAT)
			if entry.at_colony:
				kinds.append(Kind.DEFENSE)
		ServiceRecords.Kind.SURVEY:
			kinds.append(Kind.EXPLORATION)
		ServiceRecords.Kind.CONVOY:
			kinds.append(Kind.CONVOY)
		ServiceRecords.Kind.LANDING:
			kinds.append(Kind.LANDING)
		ServiceRecords.Kind.MISSION:
			kinds.append(Kind.DIPLOMACY)
	return kinds


## For example "7 systems surveyed".
static func tally(kind: Kind, number: int) -> String:
	return "%d %s" % [number, COUNTED[kind][0 if number == 1 else 1]]
