class_name Fuel
extends RefCounted
## Deuterium for the engines that take ships between orbit and the jump limit. Each full crossing
## burns one from a ship's tank, whatever the star. A ship jumping on through a system doesn't cross
## it, so any trip costs at most two: out, and in again. Two are therefore enough to reach fuel from
## anywhere, and commanding officers keep that much in reserve.
##
## What a ship has left follows from its track since it last filled up, so headquarters can know it as
## of the last report.
##
## Jumps burn iridium, which all comes from one stockpile at Sol. A ship draws enough for the trip there
## and back when it leaves Sol, so one already away can always come home. What it really used is settled
## at its next call.
##
## Sources refine a limited amount of deuterium a year. Amounts in store are in a frigate's crossings
## and a frigate's jumps.

## Who goes first when there isn't enough: warships with the troop transports they cover, cargo transports, survey
## ships, and colony and envoy ships.
enum Traffic { WARSHIPS, CARGO_TRANSPORTS, SURVEY, SETTLERS }

const TRAFFIC_NAMES: Array[String] = ["Warships, troops, tankers", "Cargo transports", "Survey ships", "Settlers and envoys"]
const TRAFFIC_OF := {"frigate": Traffic.WARSHIPS, "transport": Traffic.WARSHIPS, "tanker": Traffic.WARSHIPS, "cargo": Traffic.CARGO_TRANSPORTS,
		"survey": Traffic.SURVEY, "colony": Traffic.SETTLERS, "envoy": Traffic.SETTLERS}
## Each place further down the line leaves this much more of a full store for those ahead.
const HELD_BACK := 0.1
## What Sol makes in a year, by era.
const SOL_DEUTERIUM := {"Early": 15.0, "Middle": 60.0, "Late": 300.0}
const SOL_IRIDIUM := {"Early": 18.0, "Middle": 45.0, "Late": 170.0}
## What a colony makes next to Sol, by its stage.
const STAGE_DEUTERIUM: Array[float] = [0.05, 0.15, 0.35, 0.5]
const STAGE_IRIDIUM: Array[float] = [0.4, 0.7, 0.7, 0.7]
## Ice giants are easier to mine.
const ICE_GIANT_BONUS := 1.25
## A full store is this many years of what a place makes. Iridium has no limit, and this is only what
## places in line are measured by.
const STORED_YEARS := 2.0
## The share of belts rich in iridium, and how many there are at least within so many jumps of Sol.
const RICH_SHARE := 0.25
const RICH_WITHIN := {3: 1, 5: 2}
## Iridium a jump, next to a frigate. Jump drives come in three sizes, and the energy one stores grows in step
## with its width.
const JUMP_BURNS := {"survey": 0.7, "envoy": 0.7, "frigate": 1.0, "cargo": 1.0, "tanker": 1.0, "transport": 1.4, "colony": 1.4}
## The staff warn when a stock will last less than this many years.
const LOW_YEARS := 1.0
## Under a treaty with refueling rights, a rival's merchants take this part of what Sol refines.
const GUEST_SHARE := 0.1

## Crossings a full tank lasts, by the ship's role: for a tanker, with a full load. See tank.
const TANKS := {"survey": 24, "envoy": 16, "frigate": 12, "cargo": 12, "tanker": 12, "transport": 8, "colony": 8}
## How much each burns in a crossing, next to a frigate. It matters only when fuel changes hands. A tanker burns
## this when empty: see burn.
const BURNS := {"survey": 0.5, "envoy": 0.5, "frigate": 1.0, "cargo": 1.5, "tanker": 1.4, "transport": 2.0, "colony": 2.0}
## Out of a system and into the next.
const RESERVE := 2.0
## What a cargo transport sent with fuel can hand over, in a frigate's crossings.
const CARGO_TRANSPORT_LOAD := 36.0
## A stranded ship is sent at least this much, however little Sol has.
const LEAST_HELP := 6.0
## What a tanker carries for the ships it sails with, in the same measure.
const TANKER_LOAD := 48.0
## What a tanker burns in a crossing with all of that aboard.
const TANKER_FULL_BURN := 2.4
## Fuel to carry elsewhere is loaded only from what a place has beyond this share of a full store.
const KEPT_AT_HOME := 0.5
const EPS := 1e-3
## Fillings remembered for each ship, so that late reports still show what it had then.
const REMEMBERED := 20


## How a ship could make a trip.
class Course:
	## It hasn't the fuel to go.
	var stuck := false
	## It is at Sol and goes once there is enough of either fuel.
	var waits := false
	## Iridium drawn for the trip, if it starts at Sol.
	var iridium := 0.0
	## Where it has to refuel first, or -1.
	var via := -1
	## Crossings it burns on the way there, not counting a stop for fuel.
	var need := 0.0
	## Crossings left on arrival.
	var left := 0.0


## In store at Sol.
var deuterium := 0.0
var iridium := 0.0
## Who is served first. Cargo transports start there, as home and the mines depend on them.
var line: Array[int] = [Traffic.CARGO_TRANSPORTS, Traffic.WARSHIPS, Traffic.SETTLERS, Traffic.SURVEY]
## The day the stocks began, or -1 in a game saved before there were any.
var began := -1.0
# What was used of each in the last year, and iridium brought in, as (day, amount).
var _deuterium_used: Array[Vector2] = []
var _iridium_used: Array[Vector2] = []
var _iridium_brought: Array[Vector2] = []
# Iridium used by ships that called at a colony, as (the day Sol hears, amount).
var _owed: Array[Vector2] = []


# Like every part of the game, it can be made for a game saved before there was fuel.
func _init(sim: Simulation = null) -> void:
	if sim:
		begin(sim)


## Fills the stocks, and decides which belts are rich.
func begin(sim: Simulation) -> void:
	began = sim.now
	deuterium = SOL_DEUTERIUM[sim.era.name] * STORED_YEARS
	iridium = SOL_IRIDIUM[sim.era.name] * STORED_YEARS
	_place_iridium(sim)
	for ship in sim.ships:
		ship.iridium_since = sim.now
	for colony in sim.economy.colonies:
		colony.fuel = yearly(sim, colony.star.id) * STORED_YEARS


# Decides which belts are rich. Each has its own luck, so nothing else about a sector changes.
static func _place_iridium(sim: Simulation) -> void:
	var others: Array[StarSystem] = []
	for star in sim.stars:
		var belts := star.bodies.filter(func(b: SystemBody) -> bool: return b.is_belt())
		if star.id == 0 or belts.is_empty():
			continue
		if SimRng.new(sim.seed_value * 1013 + star.id * 37 + 191).next() < RICH_SHARE:
			belts[0].iridium = true
		elif star.rival < 0:
			others.append(star)
	others.sort_custom(func(a: StarSystem, b: StarSystem) -> bool: return [sim.hops[a.id], a.id] < [sim.hops[b.id], b.id])
	for hops: int in RICH_WITHIN:
		var there := sim.stars.filter(func(s: StarSystem) -> bool:
			return s.id != 0 and sim.hops[s.id] <= hops and s.rival < 0 and s.rich_belt() != null).size()
		while there < RICH_WITHIN[hops] and not others.is_empty():
			var star: StarSystem = others.pop_front()
			for body in star.bodies:
				if body.is_belt():
					body.iridium = true
			there += 1


# ---------- Stocks ----------

## Deuterium refined in a year at Sol or a colony.
static func yearly(sim: Simulation, star: int) -> float:
	var sol: float = SOL_DEUTERIUM[sim.era.name]
	if star == 0:
		return sol
	var colony := sim.economy.colony_at(star)
	return sol * _share(colony, colony.stage, colony.supplies, colony.unrest) if colony else 0.0


static func _share(colony: Colony, stage: Colony.Stage, supplies: float, unrest: float) -> float:
	if not has_giant(colony.star):
		return 0.0
	var ice := colony.star.bodies.any(func(b: SystemBody) -> bool: return b.kind == SystemBody.Kind.ICE_GIANT)
	return STAGE_DEUTERIUM[stage] * (ICE_GIANT_BONUS if ice else 1.0) * _at_work(stage, supplies, unrest)


## Iridium mined in a year by a colony on a rich belt.
static func mined(sim: Simulation, colony: Colony) -> float:
	return (SOL_IRIDIUM[sim.era.name] * STAGE_IRIDIUM[colony.stage] * _at_work(colony.stage, colony.supplies, colony.unrest)
			if mines(colony) else 0.0)


## Whether a colony mines iridium.
static func mines(colony: Colony) -> bool:
	return colony.body.iridium or colony.digs_belt


# How much of its work a colony gets done.
static func _at_work(stage: Colony.Stage, supplies: float, unrest: float) -> float:
	return (1.0 if supplies > 0.0 else Economy.STAGE_SELF_RELIANCE[stage]) * (1.0 - unrest / 150.0)


func _stock(sim: Simulation, star: int) -> float:
	if star == 0:
		return deuterium
	# A rival's port has all a ship can take.
	if _is_port(sim, star):
		return INF
	return _refined(sim, star) + _in_depot(sim, star)


# What a colony there has refined and can hand out.
static func _refined(sim: Simulation, star: int) -> float:
	return sim.economy.colony_at(star).fuel if _is_refinery(sim, star) else 0.0


static func _in_depot(sim: Simulation, star: int) -> float:
	var depot := sim.depots.open_at(sim, star, sim.now) if sim.depots else null
	return depot.fuel() if depot else 0.0


## What a place can spare for a cargo transport or tanker to carry elsewhere. A depot spares nothing.
func spare(sim: Simulation, star: int) -> float:
	return maxf(0.0, (deuterium if star == 0 else _refined(sim, star)) - KEPT_AT_HOME * STORED_YEARS * yearly(sim, star))


## Loads a cargo transport or tanker at Sol.
func load_up(ship: Ship, t: float, amount: float) -> void:
	deuterium -= amount
	_deuterium_used.append(Vector2(t, amount))
	_set_carried(ship, t, carried(ship, t) + amount)


# A tanker loads what the place can spare, but not a trickle every day.
func _fill_load(sim: Simulation, ship: Ship, star: int, t: float) -> void:
	var wanted := TANKER_LOAD - carried(ship, t)
	var given := minf(wanted, spare(sim, star))
	if given <= EPS or given < minf(wanted, TANKER_LOAD / 8.0) - EPS:
		return
	if star == 0:
		load_up(ship, t, given)
	else:
		sim.economy.colony_at(star).fuel -= given
		_set_carried(ship, t, carried(ship, t) + given)


## A ship's place in line, from 0. Taking fuel to a stranded ship comes before everything, and
## cargo transports with an escort go as cargo transports.
func place(ships: Array[Ship]) -> int:
	if ships.any(func(s: Ship) -> bool: return s.fuel_run >= 0 and not s.hauls):
		return 0
	var traffic: int = TRAFFIC_OF[ships[0].role]
	if ships.any(func(s: Ship) -> bool: return s.role == "cargo"):
		traffic = Traffic.CARGO_TRANSPORTS
	return line.find(traffic)


## What must stay in a store of this size after a ship at this place in line is served.
static func _held_back(its_place: int, a_year: float) -> float:
	return its_place * HELD_BACK * a_year * STORED_YEARS


## Moves a kind of traffic one place up the line.
func move_up(traffic: Traffic) -> void:
	var at := line.find(traffic)
	if at > 0:
		line[at] = line[at - 1]
		line[at - 1] = traffic


# Fills a ship's tank as far as the stock and its place in line allow.
func _fill(sim: Simulation, ship: Ship, star: int, t: float) -> void:
	var burns := burn(ship, t)
	var wanted := (tank(ship, t) - left(ship, t)) * burns
	if wanted <= EPS:
		return
	var given := minf(wanted, _stock(sim, star) - _held_back(place([ship] as Array[Ship]), yearly(sim, star)))
	# Not a trickle every day.
	if given < minf(wanted, burns) - EPS:
		return
	if star == 0:
		deuterium -= given
		_deuterium_used.append(Vector2(t, given))
	elif not _is_port(sim, star):
		var from_depot := maxf(0.0, given - maxf(0.0, _refined(sim, star)))
		if from_depot > 0.0:
			sim.depots.at(star).set_fuel(t, sim.depots.at(star).fuel() - from_depot)
		if given > from_depot:
			sim.economy.colony_at(star).fuel -= given - from_depot
	_set_left(ship, t, left(ship, t) + given / burns)


## A cargo transport has brought iridium to Sol.
func receive(ship: Ship, day: float) -> void:
	if ship.iridium_cargo > 0.0:
		iridium += ship.iridium_cargo
		_iridium_brought.append(Vector2(day, ship.iridium_cargo))
	ship.iridium_cargo = 0.0


## For example "3.1 materials and 2.0 iridium".
static func cargo_text(ship: Ship) -> String:
	var parts: Array[String] = []
	if ship.cargo > 0.0 or ship.iridium_cargo <= 0.0:
		parts.append("%.1f materials" % ship.cargo)
	if ship.iridium_cargo > 0.0:
		parts.append("%.1f iridium" % ship.iridium_cargo)
	return " and ".join(parts)


## Whether a cargo transport or tanker has anything aboard worth taking.
static func has_loot(ship: Ship, t: float) -> bool:
	return ship.cargo > 0.0 or ship.iridium_cargo > 0.0 or ship.has_supplies or carried(ship, t) > EPS


## What robbers find aboard, for example "the supplies" or "fuel for 36 crossings".
static func loot_text(ship: Ship, t: float) -> String:
	if ship.has_supplies:
		return "the supplies"
	return "fuel for %d crossings" % roundi(carried(ship, t)) if carried(ship, t) > EPS else cargo_text(ship)


## Robbers take all of it.
static func strip(ship: Ship, t: float) -> void:
	ship.cargo = 0.0
	ship.iridium_cargo = 0.0
	ship.has_supplies = false
	if carried(ship, t) > EPS:
		_set_carried(ship, t, 0.0)


# ---------- Drawing iridium ----------

static func _iridium_for(sim: Simulation, ship: Ship, dest: int) -> float:
	var jumps := maxi(0, sim.ship_route(ship, 0, dest).size() - 1)
	# Settlers don't come back.
	return JUMP_BURNS[ship.role] * jumps * (1.0 if ship.role == "colony" else 2.0)


static func _iridium_for_all(sim: Simulation, ships: Array[Ship], dest: int) -> float:
	var need := 0.0
	for ship in ships:
		need += _iridium_for(sim, ship, dest)
	return need


func _has_iridium(sim: Simulation, ships: Array[Ship], need: float) -> bool:
	return need <= EPS or iridium - need >= _held_back(place(ships), SOL_IRIDIUM[sim.era.name]) - EPS


## Ships want to leave together, the lead ship first. From orbit at Sol they draw iridium for the trip, or
## stay if there isn't enough. Anywhere else they may always go.
func leaves(sim: Simulation, ships: Array[Ship], t: float, dest: int) -> bool:
	var state := ships[0].track.state_at(t)
	if dest == 0 or state.star != 0 or not _is_in_orbit(state):
		return true
	for ship in ships:
		_settle(sim, ship, 0, t)
	var need := _iridium_for_all(sim, ships, dest)
	if not _has_iridium(sim, ships, need):
		return false
	iridium -= need
	_iridium_used.append(Vector2(t, need))
	for ship in ships:
		ship.iridium_held = _iridium_for(sim, ship, dest)
	return true


## The same for a convoy with an escort, which needs enough of both fuels for every ship.
func convoy_leaves(sim: Simulation, frigate: Ship, ships: Array[Ship], day: int, dest: int) -> bool:
	var course := plot(sim, frigate, ships, day, dest, 0.0)
	var goes := not course.stuck and leaves(sim, ships, day, dest)
	for ship in ships:
		ship.refuel_for = -1 if goes else dest
	return goes


static func _jumps_made(track: Track, from: float, to: float) -> int:
	var made := 0
	for i in range(track.leg_index_at(to), -1, -1):
		var leg := track.legs[i]
		if leg.t0 < from:
			break
		made += int(leg.kind == Leg.Kind.JUMP and leg.t0 < to)
	return made


# What a ship used is set against what it drew. At Sol the rest goes back; a colony sends word of a debt.
func _settle(sim: Simulation, ship: Ship, star: int, t: float) -> void:
	var over: float = JUMP_BURNS[ship.role] * _jumps_made(ship.track, ship.iridium_since, t) - ship.iridium_held
	if star == 0:
		_charge(t, over)
	elif over > EPS:
		_owed.append(Vector2(t + sim.courier_delay(star, 0.0), over))
	else:
		return
	ship.iridium_held = 0.0
	ship.iridium_since = t


func _charge(day: float, amount: float) -> void:
	if absf(amount) > EPS:
		iridium -= amount
		_iridium_used.append(Vector2(day, amount))


# ---------- What the staff can tell ----------

## Years a stock lasts at the rate of the last year, or INF if it isn't shrinking.
func years_left(sim: Simulation, of_iridium: bool) -> float:
	var over := clampf(sim.now - began, 90.0, Economy.YEAR)
	var used := _sum(_iridium_used if of_iridium else _deuterium_used, sim.now - over)
	var made: float = SOL_IRIDIUM[sim.era.name] if of_iridium else _sol_refines(sim)
	var brought := _sum(_iridium_brought, sim.now - over) if of_iridium else 0.0
	var shrinks := (used - brought) * Economy.YEAR / over - made
	return maxf(0.0, iridium if of_iridium else deuterium) / shrinks if shrinks > EPS else INF


## Iridium runs out within a year at this rate.
func is_short(sim: Simulation) -> bool:
	return years_left(sim, true) < LOW_YEARS


func used_in_year(sim: Simulation) -> float:
	return _sum(_iridium_used, sim.now - Economy.YEAR)


## Colonies that mine iridium, as far as headquarters has heard.
static func known_mines(sim: Simulation) -> int:
	return sim.economy.known_colonies(sim.now).filter(func(c: Colony) -> bool: return mines(c)).size()


## Systems with a rich belt that could be settled, as far as headquarters knows.
static func free_belts(sim: Simulation) -> Array[StarSystem]:
	return sim.stars.filter(func(s: StarSystem) -> bool:
		return (s.id != 0 and s.known_rich_belt() and not s.outpost_known and s.rival < 0 and not sim.rivals.bars_claim(sim, s.id, true)
				and sim.hops[s.id] < Simulation.UNREACHABLE and (sim.lost_colonies == null or sim.lost_colonies.known_at(s.id) == null)))


## For example "8 months".
static func duration(years: float) -> String:
	var months := maxi(1, ceili(years * 12.0))
	return "%.1f years" % years if years >= 1.5 else "%d month%s" % [months, "" if months == 1 else "s"]


## Iridium changes hands under a treaty: to us, or from us if it is negative. Returns false if there isn't enough to send.
func trade(day: float, amount: float) -> bool:
	if amount < 0.0 and iridium < -amount:
		return false
	iridium += amount
	(_iridium_brought if amount > 0.0 else _iridium_used).append(Vector2(day, absf(amount)))
	return true


## What would help against a shortage.
static func remedy(sim: Simulation, of_iridium: bool) -> String:
	if not of_iridium:
		return "settle systems with a giant, or send fewer ships out"
	return "settle a belt rich in it, or send fewer ships out" if not free_belts(sim).is_empty() else "survey for a belt rich in it, or send fewer ships out"


static func _sum(entries: Array[Vector2], after: float) -> float:
	var total := 0.0
	for entry in entries:
		if entry.x > after:
			total += entry.y
	return total


## Ships in orbit at Sol that would have left if there were enough fuel.
func waiting(sim: Simulation) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.alive and not s.laid_up and not s.damaged and s.refuel_for > 0 and not s.arrival_pending and _is_at_sol(s, sim.now))


## What a ship waiting at Sol waits for.
func lacks(sim: Simulation, ship: Ship) -> String:
	return "iridium" if left(ship, sim.now) >= 2.0 * RESERVE - EPS else "deuterium"


static func _is_at_sol(ship: Ship, t: float) -> bool:
	var state := ship.track.state_at(t)
	return state.star == 0 and _is_in_orbit(state)


# ---------- The tank ----------

## Crossings a full tank lasts a ship at a moment.
static func tank(ship: Ship, t := INF) -> float:
	return tank_with(ship.role, carried(ship, t))


## The same as headquarters last heard.
static func known_tank(sim: Simulation, ship: Ship) -> float:
	return tank(ship, sim.last_known(ship).time)


## A tank holds as much deuterium whatever a tanker carries, but it lasts longer once the load is gone.
static func tank_with(role: String, load_aboard: float) -> float:
	return TANKS[role] * (TANKER_FULL_BURN / burn_with(role, load_aboard) if role == "tanker" else 1.0)


## What a ship burns in a crossing at a moment, next to a frigate.
static func burn(ship: Ship, t := INF) -> float:
	return burn_with(ship.role, carried(ship, t))


## Fuel follows mass, and a tanker's load weighs nearly as much as the tanker.
static func burn_with(role: String, load_aboard: float) -> float:
	return lerpf(BURNS[role], TANKER_FULL_BURN, load_aboard / TANKER_LOAD) if role == "tanker" else BURNS[role]


## Crossings left in a ship's tank at a moment, which may be in the past or in its plans.
static func left(ship: Ship, t: float) -> float:
	var filled := ship.fuel_days.size() - 1
	while filled >= 0 and ship.fuel_days[filled] > t + EPS:
		filled -= 1
	if filled < 0:
		return tank(ship, t)
	return maxf(0.0, ship.fuel_levels[filled] - _burnt(ship.track, ship.fuel_days[filled], t))


static func _burnt(track: Track, from: float, to: float) -> float:
	var total := 0.0
	var last := track.leg_index_at(to)
	for i in range(last, -1, -1):
		var leg := track.legs[i]
		var end := to if i == last else track.legs[i + 1].t0
		if end <= from:
			break
		if leg.kind == Leg.Kind.CROSS:
			total += absf(leg.f_at(end) - leg.f_at(maxf(leg.t0, from)))
	return total


## Fuel a cargo transport or tanker carries for others at a moment, in a frigate's crossings.
static func carried(ship: Ship, t: float) -> float:
	for i in range(ship.load_days.size() - 1, -1, -1):
		if ship.load_days[i] <= t + EPS:
			return ship.load_levels[i]
	return 0.0


## The same as headquarters last heard.
static func known_carried(sim: Simulation, ship: Ship) -> float:
	return carried(ship, sim.last_known(ship).time)


# What is in a tanker's own tank stays the same, but takes it farther the lighter it is.
static func _set_carried(ship: Ship, t: float, amount: float) -> void:
	var in_tank := left(ship, t) * burn(ship, t)
	ship.load_days.append(t)
	ship.load_levels.append(amount)
	if ship.load_days.size() > REMEMBERED:
		ship.load_days.remove_at(0)
		ship.load_levels.remove_at(0)
	if ship.role == "tanker":
		_set_left(ship, t, in_tank / burn(ship, t))


## The same as headquarters last heard.
static func known_left(sim: Simulation, ship: Ship) -> float:
	return left(ship, sim.last_known(ship).time)


static func _set_left(ship: Ship, t: float, level: float) -> void:
	ship.fuel_days.append(t)
	ship.fuel_levels.append(level)
	if ship.fuel_days.size() > REMEMBERED:
		ship.fuel_days.remove_at(0)
		ship.fuel_levels.remove_at(0)


## In orbit without the fuel to reach another system, as far as headquarters knows.
static func known_dry(sim: Simulation, ship: Ship) -> bool:
	var state := sim.last_known(ship).state
	return (sim.fuel != null and not ship.gone and not ship.laid_up and _is_in_orbit(state) and known_left(sim, ship) < RESERVE - EPS
			and state.star != 0)


static func _is_in_orbit(state: TrackState) -> bool:
	return state.kind == Leg.Kind.STAY and state.f <= 0.0


# ---------- Where there is fuel ----------

static func has_giant(star: StarSystem) -> bool:
	return star.bodies.any(func(b: SystemBody) -> bool:
		return b.kind == SystemBody.Kind.GAS_GIANT or b.kind == SystemBody.Kind.ICE_GIANT)


## Ships can fill up at Sol, at any colony in a system with a giant, and at a depot, unless warships cut
## it off, and at a port a treaty opens to them. A colony in revolt gives nothing.
static func is_source(sim: Simulation, star: int) -> bool:
	return star == 0 or _is_refinery(sim, star) or _in_depot(sim, star) > 0.0 or _is_port(sim, star)


static func _is_port(sim: Simulation, star: int) -> bool:
	return sim.diplomacy != null and sim.diplomacy.port_at(star, sim.now) != null


## A rival's port that a treaty opens to our ships, as far as headquarters has heard.
static func is_known_port(sim: Simulation, star: int) -> bool:
	return sim.diplomacy != null and star > 0 and sim.diplomacy.port_at(star, sim.now - sim.courier_delay(star, 0.0)) != null


static func _is_refinery(sim: Simulation, star: int) -> bool:
	return (has_giant(sim.stars[star]) and sim.economy.colony_at(star) != null and sim.rivals.blockades.at(star) == null
			and sim.uprisings.at(star) == null)


## The same as far as headquarters has heard. Commanding officers go by this too.
static func is_known_source(sim: Simulation, star: int) -> bool:
	return star == 0 or refines(sim, star) or sim.depots != null and sim.depots.known_open(sim, star) != null or is_known_port(sim, star)


## Places others would strike to hurt the fleet: open depots, and colonies that refine deuterium or mine iridium.
static func is_worth_raiding(sim: Simulation, star: int, day: float) -> bool:
	var colony := sim.economy.colony_at(star)
	if colony and (has_giant(colony.star) or mines(colony)):
		return true
	return sim.depots != null and sim.depots.at(star) != null and sim.depots.at(star).is_open(day)


## A colony that refines fuel for ships, as far as headquarters has heard.
static func refines(sim: Simulation, star: int) -> bool:
	var colony := sim.economy.colony_at(star)
	return (colony != null and colony.is_known(sim.now) and has_giant(sim.stars[star])
			and sim.rivals.blockades.known_at(star) == null and sim.uprisings.known_at(sim, star) == null)


## Whether there should be enough for so many ships like this to refuel there and leave again. Sol always counts: there
## is nowhere better to wait.
static func can_count_on(sim: Simulation, star: int, ship: Ship, ships := 1) -> bool:
	if star == 0 or not is_known_source(sim, star):
		return star == 0
	if is_known_port(sim, star):
		return true
	var there := 0.0
	if refines(sim, star):
		var colony := sim.economy.colony_at(star)
		var known := colony.last_known(sim.now)
		var made: float = SOL_DEUTERIUM[sim.era.name] * _share(colony, known.stage, known.supplies, known.unrest)
		there = known.fuel - _held_back(sim.fuel.place([ship] as Array[Ship]), made)
	var depot := sim.depots.known_open(sim, star) if sim.depots else null
	if depot:
		there += depot.known_fuel(sim)
	return there >= 2.0 * RESERVE * burn_with(ship.role, TANKER_LOAD) * ships


# The place to refuel that makes the trip shortest.
static func _best_stop(sim: Simulation, ship: Ship, ships: int, here: int, in_orbit: bool, dest: int) -> int:
	var from_here := sim.count_hops([here])
	var from_dest := sim.count_hops([dest])
	var best := 0
	var least := INF
	var stops: Array[int] = [0]
	for colony in sim.economy.colonies:
		if can_count_on(sim, colony.star.id, ship, ships):
			stops.append(colony.star.id)
	for depot in (sim.depots.list if sim.depots else ([] as Array[Depots.Depot])):
		if not stops.has(depot.star) and can_count_on(sim, depot.star, ship, ships):
			stops.append(depot.star)
	for treaty in (sim.diplomacy.treaties if sim.diplomacy else ([] as Array[Diplomacy.Treaty])):
		if treaty.port >= 0 and is_known_port(sim, treaty.port):
			stops.append(treaty.port)
	for star in stops:
		# If there were enough fuel here, it would have some.
		if star == here and in_orbit:
			continue
		var hops := float(from_here[star] + from_dest[star])
		if hops < least:
			least = hops
			best = star
	return best


# ---------- Planning a trip ----------

# Crossings from a point in one system to orbit in another, or to its jump limit with stop_at 1.
static func _cost(here: int, f: float, dest: int, stop_at: float) -> float:
	return absf(f - stop_at) if here == dest else 1.0 - f + 1.0 - stop_at


# What each ship has after tankers have shared out their load: first enough for each to leave again, then
# full tanks, and always the same part of what each lacks. carries is what each had for the others on arrival.
static func _shared_out(ships: Array[Ship], levels: Array[float], carries: Array[float], fuel: float) -> Array[float]:
	var result := levels.duplicate()
	for goal: float in [RESERVE, INF]:
		var wanted := 0.0
		for i in ships.size():
			wanted += maxf(0.0, minf(goal, tank_with(ships[i].role, carries[i])) - result[i]) * burn_with(ships[i].role, carries[i])
		if wanted <= EPS:
			continue
		var part := minf(1.0, fuel / wanted)
		for i in ships.size():
			result[i] += maxf(0.0, minf(goal, tank_with(ships[i].role, carries[i])) - result[i]) * part
		fuel -= wanted * part
	return result


# levels is what each ship going has left, the lead ship first, and carries what each has for the others.
# Those that can't make the trip at all don't hold the others back.
static func _choose(sim: Simulation, going: Array[Ship], levels: Array[float], carries: Array[float], here: int, f: float, dest: int, stop_at: float, presses_on: bool) -> Course:
	var ship := going[0]
	var course := Course.new()
	course.need = _cost(here, f, dest, stop_at)
	course.left = levels[0] - course.need
	if course.need <= EPS:
		return course
	var at_sol := here == 0 and f <= 0.0
	if course.left < -EPS:
		course.stuck = true
		course.waits = at_sol
		return course
	var able: Array[Ship] = []
	var after: Array[float] = []
	var loads: Array[float] = []
	var brought := 0.0
	for i in going.size():
		# Nobody is left behind at Sol: they wait for each other.
		if at_sol or levels[i] >= course.need - EPS:
			able.append(going[i])
			after.append(levels[i] - course.need)
			loads.append(carries[i])
			brought += carries[i]
	if brought > EPS and stop_at <= 0.0:
		after = _shared_out(able, after, loads, brought)
	course.left = after[0]
	var least: float = after.min()
	var keep := 0.0 if stop_at <= 0.0 and can_count_on(sim, dest, ship, levels.size()) else RESERVE - stop_at
	if presses_on or least >= keep - EPS:
		return course
	if at_sol:
		course.stuck = true
		course.waits = true
		return course
	var stop := _best_stop(sim, ship, levels.size(), here, f <= 0.0, dest)
	if levels[0] < _cost(here, f, stop, 0.0) - EPS:
		# Too late to go for fuel. It can still go into orbit where it is.
		course.stuck = here != dest
		return course
	course.via = stop
	return course


## How a ship and those with it would go from where they are to a system.
static func plot(sim: Simulation, ship: Ship, company: Array[Ship], t: float, dest: int, stop_at: float) -> Course:
	var state := ship.track.state_at(t)
	var going: Array[Ship] = [ship]
	var levels: Array[float] = [left(ship, t)]
	var carries: Array[float] = [carried(ship, t) if ship.role == "tanker" else 0.0]
	for other in company:
		if other != ship:
			going.append(other)
			levels.append(left(other, t))
			carries.append(carried(other, t) if other.role == "tanker" else 0.0)
	return _choose(sim, going, levels, carries, state.next_star(), state.next_f(), dest, stop_at, ship.presses_on or ship.damaged)


## The same as far as headquarters can tell, for the order form. On arrival by way of fuel, left counts
## from a full tank.
static func forecast(sim: Simulation, ship: Ship, dest: int, presses_on := false) -> Course:
	var state := sim.last_known(ship).state
	var levels: Array[float] = [known_left(sim, ship)]
	var going: Array[Ship] = [ship]
	var carries: Array[float] = [known_carried(sim, ship) if ship.role == "tanker" else 0.0]
	if ship.ordered_leader < 0 and ship.role == "frigate":
		for other in Combat.known_squadron(sim, ship) + Convoys.known(sim, ship):
			if other != ship and Combat.known_together(sim, other, ship):
				levels.append(known_left(sim, other))
				going.append(other)
				carries.append(known_carried(sim, other) if other.role == "tanker" else 0.0)
	var course := _choose(sim, going, levels, carries, state.next_star(), state.next_f(), dest, 0.0, presses_on)
	if dest != 0 and state.star == 0 and _is_in_orbit(state):
		course.iridium = _iridium_for_all(sim, going, dest)
		if not sim.fuel._has_iridium(sim, going, course.iridium):
			course.waits = true
	if can_count_on(sim, dest, ship):
		course.left = known_tank(sim, ship)
	elif course.via >= 0:
		course.left = known_tank(sim, ship) - RESERVE
	return course


## Whether a ship has the fuel for what is left of a trip from a moment on.
static func can_follow(ship: Ship, t: float, need: float) -> bool:
	return left(ship, t) >= need - EPS


## The ship makes the same stops as its lead ship.
static func copy_plan(from: Ship, to: Ship) -> void:
	to.refuel_for = from.refuel_for
	to.refuel_stop_at = from.refuel_stop_at
	to.refuel_told = true


## What to add to a ship's answer to its orders, if fuel changes how it carries them out.
func note_on_orders(sim: Simulation, ship: Ship, t: float, dest := -1) -> String:
	if ship.refuel_for >= 0 and ship.arrival_pending:
		ship.refuel_told = true
		return " It will refuel at %s first." % sim.stars[ship.arrival_star].full_name()
	var state := ship.track.state_at(t)
	if ship.refuel_for >= 0 and _is_at_sol(ship, t):
		return " It will leave once there is enough %s." % lacks(sim, ship)
	if ship.refuel_for >= 0 and _is_in_orbit(state):
		return " It has too little fuel to leave %s." % sim.stars[state.star].full_name()
	if dest >= 0 and ship.arrival_pending and ship.arrival_star != dest:
		return " It has too little fuel to change course, and goes on to %s." % sim.stars[ship.arrival_star].full_name()
	return ""


# ---------- What happens as time passes ----------

## A ship has reached orbit: it fills up if it can, with those beside it.
func fill_up(sim: Simulation, ship: Ship, t: float) -> void:
	var star := ship.track.state_at(t).star
	var together: Array[Ship] = [ship] as Array[Ship] + Combat.beside(sim, ship, t)
	if star == 0 or sim.economy.colony_at(star):
		for one in together:
			_settle(sim, one, star, t)
	if is_source(sim, star):
		for one in together:
			_fill(sim, one, star, t)
			if one.role == "tanker":
				_fill_load(sim, one, star, t)
	_share_load(together, star, t)


# Tankers top up the ships beside them, and themselves. At Sol there is no need.
func _share_load(together: Array[Ship], star: int, t: float) -> void:
	var brought := 0.0
	var levels: Array[float] = []
	var loads: Array[float] = []
	for ship in together:
		levels.append(left(ship, t))
		loads.append(carried(ship, t) if ship.role == "tanker" else 0.0)
		brought += loads.back()
	if star == 0 or brought <= EPS:
		return
	var after := _shared_out(together, levels, loads, brought)
	var used := 0.0
	for i in together.size():
		if after[i] > levels[i] + EPS:
			used += (after[i] - levels[i]) * burn_with(together[i].role, loads[i])
			_set_left(together[i], t, after[i])
	if used <= EPS:
		return
	for ship in together:
		if ship.role == "tanker" and carried(ship, t) > 0.0:
			_set_carried(ship, t, maxf(0.0, carried(ship, t) * (1.0 - used / brought)))


## A ship that stopped only for fuel, or brings some, goes on. Returns false if it came for something else.
func goes_on(sim: Simulation, ship: Ship, star: int, t: float) -> bool:
	if ship.role == "cargo" and ship.refuel_for < 0 and sim.corvettes.arrived(sim, ship, star, t):
		return true
	if ship.depot_run >= 0 and ship.refuel_for < 0 and sim.depots.arrived(sim, ship, star, t):
		return true
	if ship.fuel_run >= 0 and ship.refuel_for < 0:
		var bound := ship.fuel_run
		ship.fuel_run = -1
		if star == bound:
			_deliver(sim, ship, star, t)
			return true
	if ship.refuel_for < 0:
		return false
	_resume(sim, ship, t)
	return true


# It carries on with what it was doing before it needed fuel. A ship that sails with another leaves that to it.
func _resume(sim: Simulation, ship: Ship, t: float) -> void:
	var dest := ship.refuel_for
	var stop_at := ship.refuel_stop_at
	ship.refuel_for = -1
	var head := sim.ships[ship.leader] if ship.leader >= 0 else Convoys.lead(sim, ship)
	if head and head.alive and Combat._together(head.track.state_at(t), ship.track.state_at(t)):
		return
	if ship.exploring and not ship.damaged:
		var star := sim.stars[ship.track.state_at(t).star]
		var report := sim.send_report(t + sim.courier_delay(star.id, 0.0), "%s has refueled at %s." % [ship.name, star.full_name()], "rep", false)
		report.text += sim._explore_next(ship, t)
		sim._add_plan(report, ship)
		return
	sim.replan(ship, t, dest, stop_at)


# A day's refining and mining. Old entries are only needed for a year.
# What Sol refines in a year for our own ships.
static func _sol_refines(sim: Simulation) -> float:
	var guests := sim.diplomacy.open_ports(sim.now) if sim.diplomacy else 0
	return SOL_DEUTERIUM[sim.era.name] * maxf(0.0, 1.0 - GUEST_SHARE * guests)


func _make(sim: Simulation, day: int) -> void:
	deuterium = maxf(deuterium, minf(deuterium + _sol_refines(sim) / Economy.YEAR, SOL_DEUTERIUM[sim.era.name] * STORED_YEARS))
	iridium += SOL_IRIDIUM[sim.era.name] / Economy.YEAR
	for colony in sim.economy.colonies:
		var a_year := yearly(sim, colony.star.id)
		colony.fuel = maxf(colony.fuel, minf(colony.fuel + a_year / Economy.YEAR, a_year * STORED_YEARS))
		colony.iridium += mined(sim, colony) / Economy.YEAR
	for debt: Vector2 in _owed.duplicate():
		if debt.x <= day:
			_owed.erase(debt)
			_charge(day, debt.y)
	for entries: Array[Vector2] in [_deuterium_used, _iridium_used, _iridium_brought]:
		while not entries.is_empty() and entries[0].x < day - Economy.YEAR:
			entries.pop_front()


# Every ship in service, those that go first in line before the others.
func _in_line(sim: Simulation) -> Array[Ship]:
	var places: Array[Array] = [[], [], [], []]
	for ship in sim.ships:
		if ship.alive and not ship.laid_up:
			places[place([ship] as Array[Ship])].append(ship)
	var result: Array[Ship] = []
	for ships in places:
		result.append_array(ships)
	return result


func run_day(sim: Simulation, day: int) -> void:
	if began < 0.0:
		begin(sim)
	_make(sim, day)
	var dry := {}
	var still: Array[Ship] = []
	for ship in _in_line(sim):
		if ship.fuel_days.is_empty():
			# From a game saved before there was fuel.
			_set_left(ship, day, tank(ship, day))
		var state := ship.track.state_at(day)
		if not _is_in_orbit(state):
			_tell_of_stop(sim, ship, state, day)
			continue
		# A colony may have been founded, or its blockade broken, since the ship arrived.
		if state.star == 0 and ship.track.legs[ship.track.leg_index_at(day)].t0 > ship.iridium_since:
			_settle(sim, ship, 0, day)
		if left(ship, day) < tank(ship, day) - EPS and is_source(sim, state.star):
			_fill(sim, ship, state.star, day)
		if ship.role == "tanker":
			if is_source(sim, state.star):
				_fill_load(sim, ship, state.star, day)
			var head := Convoys.lead(sim, ship)
			if head and head.alive and Combat._together(head.track.state_at(day), state):
				_share_load([head] as Array[Ship] + Combat.beside(sim, head, day), state.star, day)
			else:
				_share_load([ship] as Array[Ship], state.star, day)
		still.append(ship)
	for ship in still:
		var state := ship.track.state_at(day)
		if state.star != 0 and left(ship, day) < RESERVE - EPS and not _is_given_some(sim, ship, state.star, day):
			if not ship.stranded:
				ship.stranded = true
				dry.get_or_add(state.star, []).append(ship)
			continue
		ship.stranded = false
		if ship.refuel_for >= 0 and not ship.arrival_pending:
			_try_again(sim, ship, day)
	for star: int in dry:
		var one: bool = dry[star].size() == 1
		sim.send_report(day + sim.courier_delay(star, 0.0), ("OUT OF FUEL: %s %s too little fuel to leave %s (dated Day %d). "
				+ "Any ship with some to spare can help, or a cargo transport can bring it from Sol.") % [Combat.names(dry[star]),
				"has" if one else "have", sim.stars[star].full_name(), day], "hos", true)


# A ship that couldn't leave yesterday may have the fuel today. Convoys with an escort see to it themselves.
func _try_again(sim: Simulation, ship: Ship, day: int) -> void:
	var star := ship.track.state_at(day).star
	if ship.duty and star == ship.duty.from and (ship.role == "frigate" or ship.duty.escort >= 0):
		return
	var head := sim.ships[ship.leader] if ship.leader >= 0 else Convoys.lead(sim, ship)
	if head and head.alive and Combat._together(head.track.state_at(day), ship.track.state_at(day)):
		ship.refuel_for = -1
		return
	sim.replan(ship, day, ship.refuel_for, ship.refuel_stop_at)


# Headquarters hears why a ship isn't where it was sent.
func _tell_of_stop(sim: Simulation, ship: Ship, state: TrackState, day: int) -> void:
	if ship.refuel_told or ship.refuel_for < 0 or state.kind == Leg.Kind.STAY:
		return
	ship.refuel_told = true
	if ship.leader >= 0 or ship.escort >= 0 or ship.role == "cargo" and ship.duty and ship.duty.escort >= 0:
		return
	sim.send_report(day + sim.report_delay(state), "%s is low on fuel and will refuel at %s%s (dated Day %d)." % [ship.name,
			sim.stars[ship.arrival_star].full_name(),
			" before going on to " + sim.stars[ship.refuel_for].full_name() if ship.refuel_for != ship.arrival_star else "", day], "rep", false)


# A ship that can't leave gets enough to reach the nearest fuel from others in orbit that have more than they need.
func _is_given_some(sim: Simulation, ship: Ship, star: int, day: int) -> bool:
	var wanted := (RESERVE - left(ship, day)) * burn(ship, day)
	for other in sim.ships:
		if other.role == "tanker" and other.alive and not other.laid_up and carried(other, day) >= wanted - EPS:
			var there := other.track.state_at(day)
			if _is_in_orbit(there) and there.star == star:
				_set_left(ship, day, RESERVE)
				_set_carried(other, day, maxf(0.0, carried(other, day) - wanted))
				return true
	var givers: Array[Ship] = []
	var spare := 0.0
	for other in sim.ships:
		if other == ship or not other.alive or other.laid_up:
			continue
		var state := other.track.state_at(day)
		if _is_in_orbit(state) and state.star == star and left(other, day) > RESERVE + EPS:
			givers.append(other)
			spare += (left(other, day) - RESERVE) * burn(other, day)
	if spare < wanted - EPS:
		return false
	# Each gives the same share of what it can spare.
	var share := wanted / spare
	for other in givers:
		_set_left(other, day, left(other, day) - (left(other, day) - RESERVE) * share)
	_set_left(ship, day, RESERVE)
	return true


# ---------- Bringing fuel to a ship ----------

## A cargo transport at Sol that could take fuel to a stranded ship, or null. One that fills depots comes last.
func carrier(sim: Simulation) -> Ship:
	var hauler: Ship
	for ship in sim.ships:
		if (ship.role == "cargo" and sim.economy.can_lay_up(sim, ship) and ship.aid_star < 0 and ship.fuel_run < 0
				and ship.depot_run < 0 and ship.corvette_run < 0 and sim.diplomacy.carrier(sim) != ship):
			if not ship.hauls:
				return ship
			hauler = ship
	return hauler


## A cargo transport that is on its way to a system with fuel, or null.
func incoming(sim: Simulation, star: int) -> Ship:
	for ship in sim.ships:
		if ship.fuel_run == star and not ship.gone:
			return ship
	return null


func send_fuel(sim: Simulation, ship: Ship) -> void:
	var star := sim.last_known(ship).state.star
	var cargo_transport := carrier(sim)
	if cargo_transport == null or not known_dry(sim, ship) or incoming(sim, star):
		return
	# What it doesn't use comes back.
	load_up(cargo_transport, sim.now, clampf(deuterium, LEAST_HELP, CARGO_TRANSPORT_LOAD))
	deuterium = maxf(0.0, deuterium)
	cargo_transport.fuel_run = star
	sim.freight.send_direct(sim, cargo_transport, star)


func _deliver(sim: Simulation, cargo_transport: Ship, star: int, t: float) -> void:
	# In a game saved before loads were counted, it carries a full one.
	var load_left := carried(cargo_transport, t) if not cargo_transport.load_days.is_empty() else CARGO_TRANSPORT_LOAD
	var robbed := load_left <= EPS
	var place := sim.stars[star].full_name()
	var depot := sim.depots.open_at(sim, star, t)
	var stored := 0.0
	if depot:
		stored = minf(load_left, Depots.CAPACITY - depot.fuel())
		depot.set_fuel(t, depot.fuel() + stored)
		load_left -= stored
	var helped: Array[Ship] = []
	var here := sim.ships.filter(func(s: Ship) -> bool:
		return s != cargo_transport and s.alive and not s.laid_up and s.track.state_at(t).star == star and _is_in_orbit(s.track.state_at(t)))
	here.sort_custom(func(a: Ship, b: Ship) -> bool:
		return [left(a, t), a.id] < [left(b, t), b.id])
	for ship: Ship in here:
		var given := minf(load_left, (tank(ship, t) - left(ship, t)) * burn(ship, t))
		if given > EPS:
			_set_left(ship, t, left(ship, t) + given / burn(ship, t))
			load_left -= given
			helped.append(ship)
	_set_carried(cargo_transport, t, load_left)
	var text := "" if helped.is_empty() else "%s refueled %s at %s on Day %d and is on its way home." % [cargo_transport.name, Combat.names(helped), place, roundi(t)]
	if stored > EPS:
		text = "%s brought fuel for %d crossings to the depot at %s on Day %d and is on its way home." % [cargo_transport.name, roundi(stored), place, roundi(t)]
	elif robbed:
		text = "%s reached %s on Day %d with no fuel left to give, and is on its way home." % [cargo_transport.name, place, roundi(t)]
	elif helped.is_empty():
		text = "%s found nobody in need of fuel at %s on Day %d and is on its way home." % [cargo_transport.name, place, roundi(t)]
	sim.send_report(t + sim.courier_delay(star, 0.0), text, "rep", stored <= EPS, Alerts.Kind.SHIP).then(_heard_delivered.bind(cargo_transport, star))
	sim.replan(cargo_transport, t, 0)


func _heard_delivered(cargo_transport: Ship, star: int) -> void:
	if cargo_transport.ordered_star == star:
		cargo_transport.ordered_star = 0
