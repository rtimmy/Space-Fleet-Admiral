class_name Battle
extends RefCounted
## One fight between frigates and a raider clan, settled in rounds. Everything that
## happens is kept as a list of events, so the screen can play it back.
##
## Each range has its weapon. At long range ships fire torpedoes, which only the target
## side's point defense can stop. At medium range they fire railguns, which the target
## can dodge. Close in, railguns hardly miss and point-defense cannons rake the hull.
##
## The first exchange is at long range. After that each side tries to bring the fight to the
## range it wants. Once closed, the range opens again at most once, and only if our side wins
## the maneuver with torpedoes still to use.

enum Outcome { DESTROYED, DROVE_OFF, WITHDREW, LOST }
enum Act { RANGE, HIT, MISS, DISABLED, DESTROYED, LEAVE }
enum Weapon { PDC, RAILGUN, TORPEDO }
enum System { NONE = -1, DRIVE, PDC }
## Who started a fight with a rival: its warships, our frigates within the council's rules
## (to protect a cargo transport, or with the rules at Engage), our frigates against those rules on
## the Admiral's orders, or a captain who took them for raiders.
enum Cause { THEY_FIRED, ALLOWED, BREACH, INCIDENT }

const FRIGATE_HULL := Ship.FULL_HULL
const RAIDER_HULL := 6.0
const MAX_ROUNDS := 16
## Torpedoes in a salvo, for frigates and raiders, and the salvos a raider carries into
## a fight.
const SALVO: Array[int] = [2, 1]
const RAIDER_SALVOS := 1
## Torpedo damage for frigates and raiders.
const TORPEDO_DAMAGE: Array[float] = [1.5, 2.0]
## The chance one ship's point defense stops a torpedo, and how many it can engage in a
## round. Ships on the same side cover each other.
const PDC_STOP := 0.6
const PDC_CAPACITY := 2
## Railgun hits at medium and close range.
const RAILGUN_HIT: Array[float] = [0.75, 0.32]
## A railgun hit passes through critical systems this often. Otherwise it passes clean
## through.
const RAILGUN_CRITICAL := 0.35
## Railgun damage, critical and clean, for frigates and raiders.
const RAILGUN_DAMAGE: Array[Array] = [[4.0, 1.0], [3.5, 1.0]]
## Point-defense fire at close range. Frigates carry heavier batteries than raiders.
const PDC_HIT := 0.6
const PDC_DAMAGE: Array[float] = [1.5, 1.0]
## The chance a hit also knocks out a system, by weapon.
const SYSTEM_CHANCE: Array[float] = [0.35, 0.5, 0.15]
## Chance that a side breaking off gets away in a round, at each range.
const ESCAPE: Array[float] = [0.35, 0.6, 0.6]
## A side with a knocked-out drive gets away and keeps its distance less well.
const DRIVE_ESCAPE := 0.3
const DRIVE_EDGE := 0.1
## Each point of skill above or below 2 changes the chance to hit by this much.
const HIT_PER_SKILL := 0.05
const STOP_PER_SKILL := 0.03
## A frigate fighting with its squadron, under a leader of high enough rank, aims and
## defends as if it had this much more skill.
const SQUADRON_DRILL := 2
## The same in a group of squadrons under a Commodore. A fleet adds nothing more.
const GROUP_DRILL := 4
## Hunters are harder to shake off.
const PURSUIT := 0.25
## Raiders run once they have lost this share of their hulls.
const RAIDER_NERVE := 0.5
## A Glory-seeker whose medals have earned them this much reputation risks more of the hulls.
const PROUD := 3.0
const PROUD_LIMIT := 0.05
const RANGE_NAMES: Array[String] = ["Close range", "Medium range", "Long range"]
const WEAPON_NAMES: Array[String] = ["point defense", "railguns", "torpedoes"]
const SYSTEM_NAMES: Array[String] = ["drive", "point defense"]


## A ship in the fight.
class Unit:
	var name: String
	var ours: bool
	## Built as a frigate, as ours and rival warships are, rather than a raider.
	var frigate := false
	## One of our corvettes, or null.
	var corvette: Corvettes.Corvette
	## Id of one of our ships, or -1.
	var ship := -1
	## Who commands it, or null for a first officer or a raider.
	var captain: Officer
	var skill := 1
	## Skill it gains from fighting with its squadron.
	var drill := 0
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
	## Why it asks, for example "with 40% of the hull left".
	var ask_reason := ""
	var sent_home := false
	## Where it went to be repaired.
	var yard := 0
	var salvos := Ship.FULL_SALVOS
	var salvos_before := Ship.FULL_SALVOS
	var drive_ok := true
	var pdc_ok := true
	## Systems knocked out in this fight.
	var lost_systems: Array[System] = []
	# Torpedoes its point defense can still engage this round.
	var capacity := 0


class Event:
	var round_number: int
	var act: Act
	var unit: Unit
	var target: Unit
	var damage := 0.0
	## 0 close, 1 medium, 2 long.
	var distance := 2
	var weapon := Weapon.RAILGUN
	## A railgun hit that went through critical systems.
	var critical := false
	## The system it knocked out.
	var system := System.NONE
	## A torpedo stopped by this ship's point defense.
	var stopped_by: Unit
	## For a change of range: who made it, whether our side did, the range before it, and why.
	var mover := ""
	## The side that made it had one ship left.
	var alone := false
	var by_us := false
	var before := 2
	var why := ""


var star: StarSystem
var day := 0
## When the news reached headquarters.
var heard := 0.0
var clan: Raider
## The rival state whose warships fought, or null in a fight with raiders.
var rival: Rival
## How the fight started, for a fight with a rival.
var cause := Cause.THEY_FIRED
## For an incident, the frigate whose captain opened fire.
var instigator: Ship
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
## How our side means to fight.
var posture := Ship.Posture.DEFENSIVE
## The player has seen how it ended.
var seen := false
## Who led whom before and after (ship id -> id of the ship it follows, or -1).
var leaders_before := {}
var leaders_after := {}

## Rounds before both sides break off.
var max_rounds := MAX_ROUNDS
## The share of hulls the other side loses before it tries to get away.
var enemy_nerve := RAIDER_NERVE

## The share of hulls we may lose before breaking off.
var _limit := 0.5
# The range has opened again in this fight.
var _reopened := false
var _hits := {true: 0, false: 0}
var _expected := {true: 0.0, false: 0.0}


## Everyone on our side: frigates and corvettes.
func our_side() -> Array[Unit]:
	return units.filter(func(u: Unit) -> bool: return u.ours)


func corvettes() -> Array[Unit]:
	return units.filter(func(u: Unit) -> bool: return u.corvette != null)


# What to call our side.
func _our_name() -> String:
	return "the corvettes" if ours().is_empty() else "the frigates" if corvettes().is_empty() else "our ships"


## The frigates that survived and those that didn't. Corvettes aren't among them.
func ours(only_destroyed := false) -> Array[Unit]:
	return units.filter(func(u: Unit) -> bool: return u.ours and u.corvette == null and (u.destroyed or not only_destroyed))


func raiders_left() -> int:
	return units.filter(func(u: Unit) -> bool: return not u.ours and not u.destroyed).size()


## The raiders that got away are in poor shape.
func raiders_damaged() -> bool:
	var left := units.filter(func(u: Unit) -> bool: return not u.ours and not u.destroyed)
	var hull := 0.0
	var full := 0.0
	for unit: Unit in left:
		hull += unit.hull
		full += unit.full
	return not left.is_empty() and hull < full * Raider.DAMAGED


func raiders_met() -> int:
	return units.filter(func(u: Unit) -> bool: return not u.ours).size()


func is_won() -> bool:
	return outcome in [Outcome.DESTROYED, Outcome.DROVE_OFF]


## The enemy's hulls against ours as the fight began.
func odds() -> float:
	var hulls := {true: 0.0, false: 0.0}
	for unit in units:
		hulls[unit.ours] += unit.before
	return hulls[false] / maxf(hulls[true], 0.1)


func add_frigate(ship: Ship, captain: Officer, as_known := false, drill := 0) -> void:
	var unit := Unit.new()
	unit.name = ship.name
	unit.ours = true
	unit.frigate = true
	unit.ship = ship.id
	unit.captain = captain
	unit.skill = captain.skills[Officer.Skill.TACTICS] if captain else 1
	unit.drill = drill
	unit.full = FRIGATE_HULL
	unit.hull = ship.known_hull if as_known else ship.hull
	unit.before = unit.hull
	unit.salvos = ship.known_salvos if as_known else ship.salvos
	unit.salvos_before = unit.salvos
	unit.drive_ok = not (ship.known_drive_hit if as_known else ship.drive_hit)
	unit.pdc_ok = not (ship.known_pdc_hit if as_known else ship.pdc_hit)
	units.append(unit)


## They fight with a raider's weapons, but more torpedoes.
func add_corvette(corvette: Corvettes.Corvette) -> void:
	var unit := Unit.new()
	unit.name = corvette.name
	unit.ours = true
	unit.corvette = corvette
	unit.skill = Corvettes.SKILL
	unit.full = Corvettes.FULL_HULL
	unit.hull = corvette.hull
	unit.before = unit.hull
	unit.salvos = corvette.salvos
	unit.salvos_before = unit.salvos
	units.append(unit)


## One of a rival's warships: a frigate of its own make, with its own crews' skill.
func add_warship(hull: float, skill: int) -> void:
	var unit := Unit.new()
	unit.name = "%s warship %d" % [rival.tag, raiders_met() + 1]
	unit.frigate = true
	unit.skill = skill
	unit.full = FRIGATE_HULL
	unit.hull = hull
	unit.before = hull
	units.append(unit)


## What our side met, for example "3 raider ships" or "2 warships of the Vel Compact".
func enemy_text(count := -1) -> String:
	var n := raiders_met() if count < 0 else count
	if rival:
		return "%d warship%s of %s" % [n, "" if n == 1 else "s", rival.name]
	return "%d raider ship%s" % [n, "" if n == 1 else "s"]


## The other side in a few words: "the raiders" or "the VEL warships".
func enemy_name() -> String:
	return "the %s warships" % rival.tag if rival else "the raiders"


func add_raider(hull: float, skill: int) -> void:
	var unit := Unit.new()
	unit.name = "Raider %d" % (raiders_met() + 1)
	unit.skill = skill
	unit.full = RAIDER_HULL
	unit.hull = hull
	unit.before = hull
	unit.salvos = RAIDER_SALVOS
	unit.salvos_before = RAIDER_SALVOS
	units.append(unit)


## Fights it out. The limit is the share of hulls our side is told to lose at most; the
## commander's character bends it. With as_known, only by the traits the player can see.
func fight(rng: SimRng, limit: float, as_known := false) -> void:
	commander = _senior()
	_limit = limit
	# Frigates keep their distance and use torpedoes; an aggressive posture closes in.
	var wanted := 0 if posture == Ship.Posture.AGGRESSIVE else 2
	if commander:
		for i in commander.traits_known if as_known else commander.traits.size():
			match commander.traits[i]:
				Officer.Trait.BOLD, Officer.Trait.GLORY_SEEKER:
					_limit += 0.15
					wanted = maxi(0, wanted - 1)
					if commander.traits[i] == Officer.Trait.GLORY_SEEKER and commander.reputation() >= PROUD:
						_limit += PROUD_LIMIT
				Officer.Trait.CAUTIOUS:
					_limit -= 0.15
					wanted = mini(2, wanted + 1)
				Officer.Trait.MAVERICK:
					_limit += (rng.next() - 0.5) * 0.4
	else:
		# A first officer may lose their nerve, or hang on too long.
		_limit += (rng.next() - 0.5) * 0.5
	var distance := 2
	_note(0, Act.RANGE, null, null, 0.0, distance)
	for round_number in range(1, max_rounds + 1):
		# Whoever has torpedoes uses them first, before anyone can close in.
		if round_number > 1 or not units.any(func(u: Unit) -> bool: return u.salvos > 0):
			distance = _maneuver(rng, round_number, distance, wanted)
		_exchange_fire(rng, round_number, distance)
		if _active(false).is_empty():
			outcome = Outcome.DESTROYED
			break
		if _active(true).is_empty():
			outcome = Outcome.LOST
			break
		if _lost_share(false) >= enemy_nerve and rng.next() < _escape(false, distance) - (PURSUIT if pursuing else 0.0):
			_leave(round_number, false)
			outcome = Outcome.DROVE_OFF
			break
		if _lost_share(true) >= _limit and rng.next() < _escape(true, distance):
			_leave(round_number, true)
			outcome = Outcome.WITHDREW
			break
		if round_number == max_rounds:
			var held := _lost_share(true) <= _lost_share(false)
			outcome = Outcome.DROVE_OFF if held else Outcome.WITHDREW
			_leave(round_number, not held)
	_settle_fates(rng)
	_find_reason()


# The side that wins the maneuver brings the fight one step closer to the range it wants. The
# other side always wants railgun range, and so do frigates without torpedoes.
func _maneuver(rng: SimRng, round_number: int, distance: int, wanted: int) -> int:
	var armed := _active(true).any(func(u: Unit) -> bool: return u.salvos > 0)
	var edge := 0.5 + 0.06 * (_skill(true) - _skill(false)) - DRIVE_EDGE * (_drives_hit(true) - _drives_hit(false))
	var by_us := rng.next() < edge
	var goal := (wanted if armed else mini(wanted, 1)) if by_us else 1
	if goal == distance or goal > distance and (not by_us or not armed or _reopened):
		return distance
	var event := _note(round_number, Act.RANGE, null, null, 0.0, distance + signi(goal - distance))
	event.by_us = by_us
	event.before = distance
	if goal > distance:
		_reopened = true
		event.why = "to use its remaining torpedoes" if _active(true).size() == 1 else "to use their remaining torpedoes"
	elif by_us and not armed:
		event.why = "with no torpedoes left"
	elif event.distance == 0:
		event.why = "for point-blank fire"
	else:
		event.why = "to use railguns"
	event.mover = _mover(by_us)
	event.alone = _active(by_us).size() == 1
	return event.distance


# Who made a change of range: a ship on its own, or a side.
func _mover(by_us: bool) -> String:
	var movers := _active(by_us)
	if movers.size() == 1:
		return movers[0].name if by_us else "the %s warship" % rival.tag if rival else "the raider"
	return _our_name() if by_us else enemy_name()


## A change of range in words, as it happens: "The raiders close in to medium range, to use railguns."
static func range_text(event: Event) -> String:
	return Rivals._capitalized("%s %s to %s, %s." % [event.mover, ["closes in", "opens out"][int(event.distance > event.before)]
			if event.alone else ["close in", "open out"][int(event.distance > event.before)],
			RANGE_NAMES[event.distance].to_lower(), event.why])


## Afterwards, how the range changed and why, or that it never did.
func range_story() -> String:
	var parts: Array[String] = []
	for event in events:
		if event.act == Act.RANGE and event.round_number > 0:
			parts.append("in round %d %s %s to %s %s" % [event.round_number, event.mover,
					"opened out" if event.distance > event.before else "closed in",
					RANGE_NAMES[event.distance].to_lower(), event.why])
	if parts.is_empty():
		return "They fought at long range throughout."
	return "They began at long range; %s." % "; ".join(parts)


func _exchange_fire(rng: SimRng, round_number: int, distance: int) -> void:
	# Everyone fires at once, so a ship destroyed this round still gets its shot.
	var shots: Array[Event] = []
	var torpedoes: Array[Event] = []
	for unit in units:
		unit.capacity = PDC_CAPACITY if unit.active and unit.pdc_ok else 0
	for unit in units:
		if not unit.active:
			continue
		var target := _pick_target(rng, unit)
		if distance == 2:
			if unit.salvos <= 0:
				continue
			unit.salvos -= 1
			for i in SALVO[0 if unit.frigate else 1]:
				var torpedo := _note(round_number, Act.HIT, unit, target, 0.0, distance)
				torpedo.weapon = Weapon.TORPEDO
				torpedoes.append(torpedo)
			continue
		shots.append(_fire_railgun(rng, round_number, unit, target, distance))
		if distance == 0 and unit.pdc_ok:
			var chance := _aim(unit, PDC_HIT)
			var shot := _shot(rng, round_number, unit, target, distance, Weapon.PDC, chance)
			shot.damage = PDC_DAMAGE[0 if unit.frigate else 1] if shot.act == Act.HIT else 0.0
			shots.append(shot)
	for torpedo in torpedoes:
		_defend(rng, torpedo)
		shots.append(torpedo)
	for shot in shots:
		shot.target.hull -= shot.damage
		if shot.act == Act.HIT and shot.target.hull > 0.0 and rng.next() < SYSTEM_CHANCE[shot.weapon]:
			_knock_out(rng, shot)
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


func _pick_target(rng: SimRng, unit: Unit) -> Unit:
	var targets := _active(not unit.ours)
	var target: Unit = targets[rng.index(targets.size())]
	# Half the time, go for the weakest.
	if rng.next() < 0.5:
		for other in targets:
			if other.hull < target.hull:
				target = other
	return target


# The chance to hit with a gun: skill, the commander's leadership and the ship's damage.
func _aim(unit: Unit, base: float) -> float:
	var chance := base + (unit.skill + unit.drill - 2) * HIT_PER_SKILL
	if unit.ours and commander:
		chance += (commander.skills[Officer.Skill.LEADERSHIP] - 2) * 0.015
	return chance * firepower(unit.hull, unit.full)


func _shot(rng: SimRng, round_number: int, unit: Unit, target: Unit, distance: int, weapon: Weapon,
		chance: float) -> Event:
	_expected[unit.ours] += chance
	var hit := rng.next() < chance
	_hits[unit.ours] += int(hit)
	var shot := _note(round_number, Act.HIT if hit else Act.MISS, unit, target, 0.0, distance)
	shot.weapon = weapon
	return shot


# A railgun slug can be dodged at medium range. A hit either passes through critical
# systems or clean through.
func _fire_railgun(rng: SimRng, round_number: int, unit: Unit, target: Unit, distance: int) -> Event:
	var shot := _shot(rng, round_number, unit, target, distance, Weapon.RAILGUN, _aim(unit, RAILGUN_HIT[distance]))
	if shot.act == Act.HIT:
		shot.critical = rng.next() < RAILGUN_CRITICAL
		shot.damage = RAILGUN_DAMAGE[0 if unit.frigate else 1][0 if shot.critical else 1]
	return shot


# The target's side tries to stop a torpedo. Each ship's point defense can engage a few
# torpedoes a round, so a big salvo gets through.
func _defend(rng: SimRng, torpedo: Event) -> void:
	var through := 1.0
	for unit in units:
		if unit.ours != torpedo.target.ours or unit.capacity <= 0:
			continue
		unit.capacity -= 1
		var chance := (PDC_STOP + (unit.skill + unit.drill - 2) * STOP_PER_SKILL) * firepower(unit.hull, unit.full)
		through *= 1.0 - chance
		if rng.next() < chance:
			torpedo.act = Act.MISS
			torpedo.stopped_by = unit
			break
	_expected[torpedo.unit.ours] += through
	if torpedo.act == Act.HIT:
		_hits[torpedo.unit.ours] += 1
		torpedo.damage = TORPEDO_DAMAGE[0 if torpedo.unit.frigate else 1]


func _knock_out(rng: SimRng, shot: Event) -> void:
	var target := shot.target
	var working: Array[System] = []
	if target.drive_ok:
		working.append(System.DRIVE)
	if target.pdc_ok:
		working.append(System.PDC)
	if working.is_empty():
		return
	shot.system = working[rng.index(working.size())]
	if shot.system == System.DRIVE:
		target.drive_ok = false
	else:
		target.pdc_ok = false
	target.lost_systems.append(shot.system)


func _drives_hit(our_side: bool) -> int:
	return _active(our_side).filter(func(u: Unit) -> bool: return not u.drive_ok).size()


# A side waits for its slowest ship.
func _escape(our_side: bool, distance: int) -> float:
	return ESCAPE[distance] - (DRIVE_ESCAPE if _drives_hit(our_side) > 0 else 0.0)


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
	var mates := our_side().filter(func(u: Unit) -> bool: return not u.destroyed).size()
	for unit in our_side():
		if not unit.destroyed and not unit.active and not is_won() and rng.next() < 0.5:
			unit.destroyed = true
			unit.hull = 0.0
			_note(events.back().round_number, Act.DESTROYED, unit, null, 0.0, 2)
		if unit.destroyed and unit.captain:
			unit.captain_saved = is_won() and mates > 0 and rng.next() < 0.6


func _find_reason() -> void:
	var count := our_side().size()
	var met := raiders_met()
	var won := is_won()
	var skill_gap := _skill(true, true) - _skill(false, true)
	var luck: float = (_hits[true] - _expected[true]) - (_hits[false] - _expected[false])
	var worn := our_side().any(func(u: Unit) -> bool: return u.before < u.full * 0.7)
	if won and count > met or not won and met > count:
		reason = "numbers"
	elif not won and worn:
		reason = _our_name() + " went in already damaged"
	elif not won and our_side().all(func(u: Unit) -> bool: return u.salvos_before == 0):
		reason = _our_name() + " had no torpedoes left"
	elif not won and commander == null and not ours().is_empty():
		reason = "no commanding officer was aboard to lead the fight"
	elif won and skill_gap >= 1.0:
		reason = "%s's handling of the fight" % commander.titled_name() if commander else "better gunnery"
	elif not won and skill_gap <= -1.0:
		reason = "%s were better at this" % enemy_name()
	elif won and luck >= 1.5 or not won and luck <= -1.5:
		reason = "good luck" if won else "bad luck"
	elif rival:
		reason = _our_name() + " held their nerve" if won else "%s pressed harder" % enemy_name()
	else:
		reason = ("frigates are tougher than raiders" if corvettes().is_empty() else _our_name() + " held their nerve") if won else "the raiders pressed harder"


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
