class_name Battle
extends RefCounted
## One fight between frigates and a raider clan, settled in rounds. Everything that
## happens is kept as a list of events, so the screen can play it back.

enum Outcome { DESTROYED, DROVE_OFF, WITHDREW, LOST }
enum Act { RANGE, HIT, MISS, DISABLED, DESTROYED, LEAVE }

const FRIGATE_HULL := Ship.FULL_HULL
const RAIDER_HULL := 6.0
const MAX_ROUNDS := 16
## Chance to hit at close, medium and long range.
const HIT: Array[float] = [0.5, 0.38, 0.24]
## Chance that a side breaking off gets away in a round, at each range.
const ESCAPE: Array[float] = [0.35, 0.65, 0.9]
## Each point of skill above or below 2 changes the chance to hit by this much.
const HIT_PER_SKILL := 0.05
## Hunters are harder to shake off.
const PURSUIT := 0.25
## Raiders run once they have lost this share of their hulls.
const RAIDER_NERVE := 0.5
const RANGE_NAMES: Array[String] = ["Close range", "Medium range", "Long range"]


## A ship in the fight.
class Unit:
	var name: String
	var ours: bool
	## Id of one of our ships, or -1.
	var ship := -1
	## Who commands it, or null for a first officer or a raider.
	var captain: Officer
	var skill := 1
	var full := 1.0
	var before := 1.0
	var hull := 1.0
	## Still fighting.
	var active := true
	var destroyed := false
	## The captain of a lost ship got out alive.
	var captain_saved := false
	## Afterwards the ship asked to come home for repairs, or had to go.
	var asks_home := false
	var sent_home := false
	## Where it went to be repaired.
	var yard := 0


class Event:
	var round_number: int
	var act: Act
	var unit: Unit
	var target: Unit
	var damage := 0.0
	## RANGE only: 0 close, 1 medium, 2 long.
	var distance := 2


var star: StarSystem
var day := 0
## When the news reached headquarters.
var heard := 0.0
var clan: Raider
var units: Array[Unit] = []
var events: Array[Event] = []
var outcome := Outcome.DROVE_OFF
## What decided it, in a few words.
var reason := ""
## Our senior captain present, or null.
var commander: Officer
## The report in the log.
var text := ""
## Our side went looking for this fight.
var pursuing := false
## The player has seen how it ended.
var seen := false
## Who led whom before and after (ship id -> id of the ship it follows, or -1).
var leaders_before := {}
var leaders_after := {}

## The share of hulls we may lose before breaking off.
var _limit := 0.5
var _hits := {true: 0, false: 0}
var _expected := {true: 0.0, false: 0.0}


## The frigates that survived and those that didn't.
func ours(only_destroyed := false) -> Array[Unit]:
	return units.filter(func(u: Unit) -> bool: return u.ours and (u.destroyed or not only_destroyed))


func raiders_left() -> int:
	return units.filter(func(u: Unit) -> bool: return not u.ours and not u.destroyed).size()


## The raiders that got away are in poor shape.
func raiders_damaged() -> bool:
	var left := units.filter(func(u: Unit) -> bool: return not u.ours and not u.destroyed)
	var hull := 0.0
	for unit: Unit in left:
		hull += unit.hull
	return not left.is_empty() and hull < left.size() * RAIDER_HULL * Raider.DAMAGED


func raiders_met() -> int:
	return units.filter(func(u: Unit) -> bool: return not u.ours).size()


func is_won() -> bool:
	return outcome in [Outcome.DESTROYED, Outcome.DROVE_OFF]


func add_frigate(ship: Ship, captain: Officer, as_known := false) -> void:
	var unit := Unit.new()
	unit.name = ship.name
	unit.ours = true
	unit.ship = ship.id
	unit.captain = captain
	unit.skill = captain.skills[Officer.Skill.TACTICS] if captain else 1
	unit.full = FRIGATE_HULL
	unit.hull = ship.known_hull if as_known else ship.hull
	unit.before = unit.hull
	units.append(unit)


func add_raider(hull: float, skill: int) -> void:
	var unit := Unit.new()
	unit.name = "Raider %d" % (raiders_met() + 1)
	unit.skill = skill
	unit.full = RAIDER_HULL
	unit.hull = hull
	unit.before = hull
	units.append(unit)


## Fights it out. The limit is the share of hulls our side is told to lose at most; the
## commander's character bends it. With as_known, only by the traits the player can see.
func fight(rng: SimRng, limit: float, as_known := false) -> void:
	commander = _senior()
	_limit = limit
	var wanted := 1
	if commander:
		for i in commander.traits_known if as_known else commander.traits.size():
			match commander.traits[i]:
				Officer.Trait.BOLD, Officer.Trait.GLORY_SEEKER:
					_limit += 0.15
					wanted = 0
				Officer.Trait.CAUTIOUS:
					_limit -= 0.15
					wanted = 2
				Officer.Trait.MAVERICK:
					_limit += (rng.next() - 0.5) * 0.4
	else:
		# A first officer may lose their nerve, or hang on too long.
		_limit += (rng.next() - 0.5) * 0.5
	var distance := 2
	_note(0, Act.RANGE, null, null, 0.0, distance)
	for round_number in range(1, MAX_ROUNDS + 1):
		var edge := 0.5 + 0.06 * (_skill(true) - _skill(false))
		var goal := wanted if rng.next() < edge else 0
		if goal != distance:
			distance += signi(goal - distance)
			_note(round_number, Act.RANGE, null, null, 0.0, distance)
		_exchange_fire(rng, round_number, distance)
		if _active(false).is_empty():
			outcome = Outcome.DESTROYED
			break
		if _active(true).is_empty():
			outcome = Outcome.LOST
			break
		if _lost_share(false) >= RAIDER_NERVE and rng.next() < ESCAPE[distance] - (PURSUIT if pursuing else 0.0):
			_leave(round_number, false)
			outcome = Outcome.DROVE_OFF
			break
		if _lost_share(true) >= _limit and rng.next() < ESCAPE[distance]:
			_leave(round_number, true)
			outcome = Outcome.WITHDREW
			break
		if round_number == MAX_ROUNDS:
			var held := _lost_share(true) <= _lost_share(false)
			outcome = Outcome.DROVE_OFF if held else Outcome.WITHDREW
			_leave(round_number, not held)
	_settle_fates(rng)
	_find_reason()


func _exchange_fire(rng: SimRng, round_number: int, distance: int) -> void:
	# Everyone fires at once, so a ship destroyed this round still gets its shot.
	var shots: Array[Event] = []
	for unit in units:
		if not unit.active:
			continue
		var targets := _active(not unit.ours)
		var target: Unit = targets[rng.index(targets.size())]
		# Half the time, go for the weakest.
		if rng.next() < 0.5:
			for other in targets:
				if other.hull < target.hull:
					target = other
		var chance := HIT[distance] + (unit.skill - 2) * HIT_PER_SKILL
		if unit.ours and commander:
			chance += (commander.skills[Officer.Skill.LEADERSHIP] - 2) * 0.015
		chance *= firepower(unit.hull, unit.full)
		_expected[unit.ours] += chance
		var hit := rng.next() < chance
		_hits[unit.ours] += int(hit)
		shots.append(_note(round_number, Act.HIT if hit else Act.MISS, unit, target,
				float(1 + rng.index(3 if unit.ours else 2)) if hit else 0.0, distance))
	for shot in shots:
		shot.target.hull -= shot.damage
	for unit in units:
		if not unit.active or unit.hull > 0.0:
			continue
		unit.active = false
		unit.hull = 0.0
		# A good captain can get a crippled ship out of the line.
		if unit.ours and rng.next() < _save_chance(unit):
			unit.hull = 1.0
			_note(round_number, Act.DISABLED, unit, null, 0.0, distance)
		else:
			unit.destroyed = true
			_note(round_number, Act.DESTROYED, unit, null, 0.0, distance)


## A damaged ship hits less often: at half its hull, 15% less.
static func firepower(hull: float, full: float) -> float:
	return 0.7 + 0.3 * clampf(hull / full, 0.0, 1.0)


static func _save_chance(unit: Unit) -> float:
	return 0.25 + 0.09 * unit.skill if unit.captain else 0.15


func _leave(round_number: int, our_side: bool) -> void:
	for unit in _active(our_side):
		_note(round_number, Act.LEAVE, unit, null, 0.0, 2)


# Crippled ships left on a lost field may be finished off. Comrades who hold the field
# pick up survivors.
func _settle_fates(rng: SimRng) -> void:
	var mates := ours().filter(func(u: Unit) -> bool: return not u.destroyed).size()
	for unit in ours():
		if not unit.destroyed and not unit.active and not is_won() and rng.next() < 0.5:
			unit.destroyed = true
			unit.hull = 0.0
			_note(events.back().round_number, Act.DESTROYED, unit, null, 0.0, 2)
		if unit.destroyed and unit.captain:
			unit.captain_saved = is_won() and mates > 0 and rng.next() < 0.6


func _find_reason() -> void:
	var count := ours().size()
	var met := raiders_met()
	var won := is_won()
	var skill_gap := _skill(true, true) - _skill(false, true)
	var luck: float = (_hits[true] - _expected[true]) - (_hits[false] - _expected[false])
	var worn := ours().any(func(u: Unit) -> bool: return u.before < u.full * 0.7)
	if won and count > met or not won and met > count:
		reason = "numbers"
	elif not won and worn:
		reason = "the frigates went in already damaged"
	elif not won and commander == null:
		reason = "no captain was aboard to lead the fight"
	elif won and skill_gap >= 1.0:
		reason = "%s's handling of the fight" % commander.titled_name() if commander else "better gunnery"
	elif not won and skill_gap <= -1.0:
		reason = "the raiders were better at this"
	elif won and luck >= 1.5 or not won and luck <= -1.5:
		reason = "good luck" if won else "bad luck"
	else:
		reason = "frigates are tougher than raiders" if won else "the raiders pressed harder"


func _senior() -> Officer:
	var best: Officer
	for unit in ours():
		var officer := unit.captain
		if officer and (best == null or [officer.rank, officer.years_in_command, -officer.id]
				> [best.rank, best.years_in_command, -best.id]):
			best = officer
	return best


func _active(our_side: bool) -> Array[Unit]:
	return units.filter(func(u: Unit) -> bool: return u.ours == our_side and u.active)


func _skill(our_side: bool, everyone := false) -> float:
	var total := 0.0
	var count := 0
	for unit in units:
		if unit.ours == our_side and (unit.active or everyone):
			total += unit.skill
			count += 1
	return total / maxi(1, count)


# The share of a side's hulls lost since the fight began.
func _lost_share(our_side: bool) -> float:
	var before := 0.0
	var left := 0.0
	for unit in units:
		if unit.ours == our_side:
			before += unit.before
			left += maxf(0.0, unit.hull)
	return 1.0 - left / before


func _note(round_number: int, act: Act, unit: Unit, target: Unit, damage: float, distance: int) -> Event:
	var event := Event.new()
	event.round_number = round_number
	event.act = act
	event.unit = unit
	event.target = target
	event.damage = damage
	event.distance = distance
	events.append(event)
	return event
