class_name ServiceRecords
extends RefCounted
## What each ship has done, and under whom. An officer's record is made of the same entries, so the
## two always agree. An entry is written the day something happens and counts from the day
## headquarters hears of it. Lost ships keep theirs. Who commanded a ship when is on the officers'
## own records: see Officer.postings().

## LOST and SETTLED end a ship's service: a colony ship is taken apart where it lands. CAMPAIGN is
## the first time a ship took part in a war or another major operation, which detail names. Saved
## games hold these by number, so add new ones at the end.
enum Kind { BATTLE, SURVEY, LANDING, CONVOY, MISSION, LOST, SETTLED, CAMPAIGN }

const ORDINALS: Array[String] = ["", "", "Second ", "Third ", "Fourth ", "Fifth "]
## A convoy to a colony this many jumps from a rival's space at most takes part in a war with it.
const WAR_ZONE := 3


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
	## Of a battle: the enemy's hulls against ours as it began, how many ships this officer led (0 if
	## someone else did), and how much of the ship's hull was left.
	var odds := 0.0
	var led := 0
	var hull_left := 1.0
	## Whom it was with, or how the ship was lost, for example "2 raiders".
	var detail := ""


## In the order they happened.
var entries: Array[Entry] = []
## When the records start: later than day 0 in a game saved before there were any.
var began := 0.0
# Those that may still earn a streamer once headquarters hears of them.
var _unheard: Array[Entry] = []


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
	_unheard.append(entry)
	return entry


func note_battle(sim: Simulation, battle: Battle, heard: float) -> void:
	for unit in battle.ours():
		var ship := sim.ships[unit.ship]
		var entry := note(Kind.BATTLE, ship, battle.star.id, battle.day, heard, battle.is_won(), battle.enemy_text())
		entry.at_colony = sim.economy.colony_at(battle.star.id) != null
		entry.odds = battle.odds()
		entry.led = battle.ours().size() if unit.captain and unit.captain == battle.commander else 0
		entry.hull_left = 0.0 if unit.destroyed else unit.hull / unit.full
		if unit.destroyed:
			note(Kind.LOST, ship, battle.star.id, battle.day, heard, false, "in battle")
		if battle.rival:
			note_war(battle.rival, [ship] as Array[Ship], battle.star.id, battle.day, heard)


func note_all(kind: Kind, ships: Array[Ship], star: int, day: float, heard: float, success := true, detail := "") -> void:
	for ship in ships:
		note(kind, ship, star, day, heard, success, detail)


## A convoy has come in: the frigate and the cargo transports that made the trip with it.
func note_convoy(sim: Simulation, frigate: Ship, cargo_transports: Array[Ship], star: int, day: float, heard: float) -> void:
	note(Kind.CONVOY, frigate, star, day, heard, true, Combat.names(cargo_transports))
	note_all(Kind.CONVOY, cargo_transports, star, day, heard, true, frigate.name)
	var together: Array[Ship] = [frigate]
	together.append_array(cargo_transports)
	for rival in sim.rivals.list:
		if rival.reach[star] <= WAR_ZONE:
			note_war(rival, together, star, day, heard)


## Ships took part in a major operation. Each counts it once.
func note_campaign(its_name: String, ships: Array[Ship], star: int, day: float, heard: float) -> void:
	for ship in ships:
		if not entries.any(func(e: Entry) -> bool: return e.kind == Kind.CAMPAIGN and e.ship == ship.id and e.detail == its_name):
			note(Kind.CAMPAIGN, ship, star, day, heard, true, its_name)


## Ships did something in a war, if there is one with this rival.
func note_war(rival: Rival, ships: Array[Ship], star: int, day: float, heard: float) -> void:
	if rival.at_war:
		var which := ORDINALS[clampi(rival.wars, 0, ORDINALS.size() - 1)]
		note_campaign("%s with %s" % [which + "War" if which == "" else which + "war", rival.name], ships, star, day, heard)


## Every ship of ours in a system.
static func present(sim: Simulation, star: int, day: float) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.alive and not s.laid_up and sim.economy.system_of(s, day) == star)


## Once a day: the log tells of streamers earned by what headquarters has just heard. A battle the
## player hasn't watched waits, so as not to give away how it ended. The staff look at the same news
## for medals: true if they recommend one at once.
func announce(sim: Simulation) -> bool:
	var fresh := told(sim, _unheard.filter(func(e: Entry) -> bool: return e.heard <= sim.now))
	if fresh.is_empty():
		return false
	var earned := {}
	for entry in fresh:
		_unheard.erase(entry)
		var ship := sim.ships[entry.ship]
		for streamer in Streamers.of_ship(sim, ship):
			if streamer.earned.has(entry):
				var title := streamer.name if streamer.kind == Streamers.Kind.CAMPAIGN else "%s %s" % [
						Streamers.GRADE_NAMES[streamer.earned.find(entry) + 1].to_lower(), streamer.name]
				var ships: Array = earned.get_or_add(title, [])
				if not ships.has(ship):
					ships.append(ship)
	for title: String in earned:
		sim.add_log(sim.now, "STREAMER: %s earn%s the %s streamer." % [Combat.names(earned[title]),
				"s" if earned[title].size() == 1 else "", title], "rep")
	return sim.awards.consider(sim, fresh)


# ---------- Reading them, as far as headquarters has heard ----------

func of_ship(sim: Simulation, ship: Ship) -> Array[Entry]:
	return entries.filter(func(e: Entry) -> bool: return e.ship == ship.id and e.heard <= sim.now)


func of_officer(sim: Simulation, officer: Officer) -> Array[Entry]:
	return entries.filter(func(e: Entry) -> bool: return e.officer == officer.id and e.heard <= sim.now)


## Leaves out battles whose report the player hasn't watched, and what came of them.
static func told(sim: Simulation, among: Array[Entry]) -> Array[Entry]:
	var waiting := sim.combat.battles.filter(func(b: Battle) -> bool: return not b.seen)
	if waiting.is_empty():
		return among
	return among.filter(func(e: Entry) -> bool:
		return not waiting.any(func(b: Battle) -> bool:
			return b.day == e.day and b.star.id == e.star and b.ours().any(func(u: Battle.Unit) -> bool: return u.ship == e.ship)))


## Ships lost in service, the latest first. A colony ship that landed isn't one of them.
func lost(sim: Simulation) -> Array[Ship]:
	var ended := {}
	for entry in entries:
		if entry.kind in [Kind.LOST, Kind.SETTLED] and entry.heard <= sim.now:
			ended[entry.ship] = entry
	var gone: Array[Ship] = sim.ships.filter(func(s: Ship) -> bool:
		if not s.gone:
			return false
		var end: Entry = ended.get(s.id)
		if end == null:
			# From before there were records, when most colony ships had landed.
			return s.role != "colony"
		return end.kind == Kind.LOST and not told(sim, [end] as Array[Entry]).is_empty())
	gone.sort_custom(func(a: Ship, b: Ship) -> bool: return a.gone_day > b.gone_day if a.gone_day != b.gone_day else a.id > b.id)
	return gone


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
