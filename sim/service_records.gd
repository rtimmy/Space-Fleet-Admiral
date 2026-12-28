class_name ServiceRecords
extends RefCounted
## What each ship has done, and under whom. An officer's record is made of the same entries, so the
## two always agree. An entry is written the day something happens and counts from the day
## headquarters hears of it. Lost ships keep theirs. Who commanded a ship when is on the officers'
## own records: see Officer.postings().

## LOST and SETTLED end a ship's service: a colony ship is taken apart where it lands.
enum Kind { BATTLE, SURVEY, LANDING, CONVOY, MISSION, LOST, SETTLED }


class Entry:
	var kind := Kind.BATTLE
	var day := 0.0
	## When word of it reaches headquarters.
	var heard := 0.0
	var ship := -1
	## The officer in command, or -1 for a first officer or a civilian master.
	var officer := -1
	var star := -1
	## The battle was won, the survey finished, the troops held the ground or the envoy got a treaty.
	var success := true
	## A battle at one of our colonies.
	var at_colony := false
	## Whom it was with, or how the ship was lost, for example "2 raiders".
	var detail := ""


## In the order they happened.
var entries: Array[Entry] = []
## When the records start: later than day 0 in a game saved before there were any.
var began := 0.0


func _init(sim: Simulation = null) -> void:
	if sim:
		began = sim.now


# ---------- Keeping them ----------

## The officer is the one who commands the ship now.
func note(kind: Kind, ship: Ship, star: int, day: float, heard: float, success := true, detail := "") -> Entry:
	var entry := Entry.new()
	entry.kind = kind
	entry.ship = ship.id
	entry.officer = ship.captain
	entry.star = star
	entry.day = day
	entry.heard = heard
	entry.success = success
	entry.detail = detail
	entries.append(entry)
	return entry


func note_battle(sim: Simulation, battle: Battle, heard: float) -> void:
	for unit in battle.ours():
		var ship := sim.ships[unit.ship]
		var entry := note(Kind.BATTLE, ship, battle.star.id, battle.day, heard, battle.is_won(), battle.enemy_text())
		entry.at_colony = sim.economy.colony_at(battle.star.id) != null
		if unit.destroyed:
			note(Kind.LOST, ship, battle.star.id, battle.day, heard, false, "in battle")


func note_all(kind: Kind, ships: Array[Ship], star: int, day: float, heard: float, success := true, detail := "") -> void:
	for ship in ships:
		note(kind, ship, star, day, heard, success, detail)


## A convoy has come in: the frigate and the freighters that made the trip with it.
func note_convoy(frigate: Ship, freighters: Array[Ship], star: int, day: float, heard: float) -> void:
	note(Kind.CONVOY, frigate, star, day, heard, true, Combat.names(freighters))
	note_all(Kind.CONVOY, freighters, star, day, heard, true, frigate.name)


# ---------- Reading them, as far as headquarters has heard ----------

func of_ship(sim: Simulation, ship: Ship) -> Array[Entry]:
	return entries.filter(func(e: Entry) -> bool: return e.ship == ship.id and e.heard <= sim.now)


func of_officer(sim: Simulation, officer: Officer) -> Array[Entry]:
	return entries.filter(func(e: Entry) -> bool: return e.officer == officer.id and e.heard <= sim.now)


static func count(among: Array[Entry], kind: Kind, only_successes := false) -> int:
	return among.filter(func(e: Entry) -> bool: return e.kind == kind and (e.success or not only_successes)).size()


## Everyone who has commanded a ship, in order: [officer, posting].
static func commands_of(sim: Simulation, ship: Ship) -> Array[Array]:
	var found: Array[Array] = []
	for officer in sim.roster.officers:
		for posting in officer.postings(sim.now):
			if posting.status == Officer.Status.COMMAND and posting.ship == ship.id:
				found.append([officer, posting])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[1].from < b[1].from)
	return found
