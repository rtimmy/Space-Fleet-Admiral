class_name Corvettes
extends RefCounted
## Small warships without a jump drive, which guard one colony so that frigates are free for other
## work. They are ordered for a colony two at a time. A cargo transport carries them there, and they stay.
## Lieutenants command them, so they take nobody from the roster.

const NAMES: Array[String] = ["Kite", "Merlin", "Harrier", "Osprey", "Hobby", "Goshawk", "Buzzard", "Shrike"]
## What each costs to build, in days, money and money a year.
const BUILD_DAYS := 60
const COST := 2.0
const UPKEEP := 0.5
## They are ordered and carried two at a time, and a colony can berth this many.
const PAIR := 2
const MOST := 4
const FULL_HULL := 5.0
const FULL_SALVOS := 2
const SKILL := 2
## Raiders count each as this much of a frigate.
const WORTH := 0.5
## One this badly damaged stays out of a fight.
const LEAST_HULL := 0.5
## Days to mend a wreck at a colony and at Sol, which their upkeep pays for, and days for each salvo.
const MEND_DAYS := 180.0
const SOL_MEND_DAYS := 45.0
const REARM_DAYS := 30


class Corvette:
	extends RefCounted
	var name := ""
	## Where it is: 0 for Sol, or a colony. Aboard a cargo transport it is where that set out from.
	var star := 0
	## The cargo transport it is aboard, or -1.
	var carrier := -1
	## The colony it was ordered for, 0 to come home, or -1 to wait at Sol.
	var bound := -1
	var ready_day := 0
	var hull := FULL_HULL
	var known_hull := FULL_HULL
	var salvos := FULL_SALVOS
	var alive := true
	## When headquarters hears that it has reached its post, that it is lost, and how its last battle went.
	var posted_heard := 0.0
	var lost_heard := INF
	var battle_heard := 0.0

	func is_ready(day: float) -> bool:
		return alive and day >= ready_day

	## On guard and fit to fight.
	func can_fight(day: float) -> bool:
		return is_ready(day) and carrier < 0 and star != 0 and hull >= FULL_HULL * LEAST_HULL

	## Headquarters believes it still exists.
	func is_known(now: float) -> bool:
		return alive or lost_heard > now


var list: Array[Corvette] = []
var _named := 0


func _init(_sim: Simulation = null) -> void:
	pass


# ---------- What there is ----------

## Those on guard in a system and fit to fight.
func guarding(star: int, day: float) -> Array[Corvette]:
	return list.filter(func(c: Corvette) -> bool: return c.star == star and c.can_fight(day))


## A colony with a pair fit to fight counts as guarded.
func is_guarded(star: int, day: float) -> bool:
	return guarding(star, day).size() >= PAIR


## Those headquarters believes to be at a colony.
func known_at(sim: Simulation, star: int) -> Array[Corvette]:
	return list.filter(func(c: Corvette) -> bool:
		return (star != 0 and c.star == star and c.carrier < 0 and sim.now >= c.ready_day and c.posted_heard <= sim.now
				and c.is_known(sim.now)))


## The same, but only those it believes fit to fight.
func known_guard(sim: Simulation, star: int) -> Array[Corvette]:
	return known_at(sim, star).filter(func(c: Corvette) -> bool: return c.known_hull >= FULL_HULL * LEAST_HULL)


## Those ordered for a colony that headquarters hasn't heard are there.
func coming(sim: Simulation, star: int) -> Array[Corvette]:
	return list.filter(func(c: Corvette) -> bool:
		return (c.bound == star and c.is_known(sim.now)
				and (c.star != star or c.carrier >= 0 or c.posted_heard > sim.now or sim.now < c.ready_day)))


## Those at Sol with nowhere to go.
func idle(sim: Simulation) -> Array[Corvette]:
	return list.filter(func(c: Corvette) -> bool:
		return c.star == 0 and c.carrier < 0 and c.bound < 0 and c.is_ready(sim.now))


## Those built at Sol that wait for a cargo transport to take them to a colony.
func waiting(sim: Simulation, star: int) -> Array[Corvette]:
	return list.filter(func(c: Corvette) -> bool:
		return c.star == 0 and c.carrier < 0 and c.bound == star and star > 0 and c.is_ready(sim.now))


func aboard(ship: Ship) -> Array[Corvette]:
	return list.filter(func(c: Corvette) -> bool: return c.alive and c.carrier == ship.id)


func upkeep(sim: Simulation, with_orders := false) -> float:
	return UPKEEP * list.filter(func(c: Corvette) -> bool:
		return c.is_known(sim.now) and (with_orders or sim.now >= c.ready_day)).size()


# ---------- What the Admiral does ----------

## What two more at a colony would cost: less if some wait at Sol.
func price(sim: Simulation) -> float:
	return COST * (PAIR - mini(PAIR, idle(sim).size()))


## Why no more can be ordered for a colony now, or "".
func problem(sim: Simulation, star: int) -> String:
	if known_at(sim, star).size() + coming(sim, star).size() + PAIR > MOST:
		return "%d is the most it can berth" % MOST
	if sim.rivals and sim.rivals.blockades.known_at(star):
		return "cut off by a blockade"
	if price(sim) > 0.0:
		if sim.economy.shortfall > 0.0:
			return "upkeep is unpaid"
		if sim.economy.funds < price(sim):
			return "%.1f left to build with" % sim.economy.funds
	return ""


## Orders two for a colony. Those waiting at Sol go first, and the rest are built: at the colony's own
## shipyard if it has one, or else at Sol.
func order(sim: Simulation, colony: Colony) -> void:
	var star := colony.star.id
	if not colony.is_known(sim.now) or problem(sim, star) != "":
		return
	var cost := price(sim)
	var pair: Array[Corvette] = []
	for corvette in idle(sim).slice(0, PAIR):
		corvette.bound = star
		pair.append(corvette)
	var yard := star if sim.economy.known_shipyard(sim, star) else 0
	sim.economy.funds -= cost
	sim.economy.this_year().corvettes += cost
	var built := 0
	while pair.size() < PAIR:
		var corvette := Corvette.new()
		corvette.name = NAMES[_named % NAMES.size()] + ("" if _named < NAMES.size() else " %d" % (floori(float(_named) / NAMES.size()) + 1))
		_named += 1
		corvette.star = yard
		corvette.bound = star
		corvette.ready_day = ceili(sim.now) + BUILD_DAYS
		corvette.posted_heard = corvette.ready_day + sim.courier_delay(yard, 0.0) if yard else INF
		list.append(corvette)
		pair.append(corvette)
		built += 1
	sim.add_log(sim.now, "The corvettes %s are to guard %s.%s%s" % [Combat.names(pair), colony.name,
			" %s built at %s by Day %d." % ["They will be" if built == PAIR else "One will be", "its shipyard" if yard else "Sol",
			ceili(sim.now) + BUILD_DAYS] if built else "", "" if yard else " A cargo transport takes them there."], "cmd")


## Whether there are any at a colony to bring home.
func can_recall(sim: Simulation, star: int) -> bool:
	return known_at(sim, star).any(func(c: Corvette) -> bool: return c.bound != 0)


func recall(sim: Simulation, star: int) -> void:
	if not can_recall(sim, star):
		return
	for corvette in known_at(sim, star):
		corvette.bound = 0
	sim.add_log(sim.now, "The corvettes at %s are to come home. A cargo transport without a route fetches them." % sim.stars[star].full_name(), "cmd")


# ---------- Cargo transports ----------

# One leaves Sol empty for a colony, or with up to two for it.
func _send_out(sim: Simulation, ship: Ship, star: int, day: int) -> void:
	_load(ship, waiting(sim, star))
	ship.has_supplies = false
	ship.corvette_run = star
	ship.ordered_star = star
	sim.replan(ship, day, star)


static func _load(ship: Ship, corvettes: Array[Corvette]) -> void:
	for corvette: Corvette in corvettes.slice(0, PAIR):
		corvette.carrier = ship.id


## A cargo transport that serves a colony from Sol takes corvettes that wait for it in place of supplies.
func load_route(sim: Simulation, ship: Ship) -> void:
	if ship.duty == null or ship.duty.from != 0 or waiting(sim, ship.duty.to).is_empty():
		return
	_load(ship, waiting(sim, ship.duty.to))
	ship.has_supplies = false


## A cargo transport has reached orbit. Any corvettes for the colony there go on guard. Returns whether it
## came only for that, and so turns for home.
func arrived(sim: Simulation, ship: Ship, star: int, t: float) -> bool:
	if star == 0:
		return false
	var cut_off := sim.economy.colony_at(star) == null or sim.rivals and sim.rivals.blockades.at(star) != null
	var delay := sim.courier_delay(star, 0.0)
	var landed: Array[Corvette] = []
	for corvette in aboard(ship):
		if corvette.bound == star and not cut_off:
			corvette.carrier = -1
			corvette.star = star
			corvette.posted_heard = t + delay
			landed.append(corvette)
	var report: Simulation.Report
	if not landed.is_empty():
		report = sim.send_report(t + delay, "The corvettes %s are on guard at %s (dated Day %d)." % [Combat.names(landed),
				sim.stars[star].full_name(), roundi(t)], "rep", false)
	if ship.corvette_run != star:
		return false
	ship.corvette_run = -1
	if not cut_off:
		_load(ship, list.filter(func(c: Corvette) -> bool: return c.star == star and c.bound == 0 and c.alive and c.carrier < 0))
	if report == null:
		report = sim.send_report(t + delay, "%s is on its way home from %s%s (dated Day %d)." % [ship.name, sim.stars[star].full_name(),
				": nothing gets through" if cut_off else " with the corvettes" if not aboard(ship).is_empty() else "", roundi(t)], "rep", false)
	report.then(sim.fuel._heard_delivered.bind(ship, star))
	sim.replan(ship, t, 0)
	return true


## A cargo transport is at Sol: whatever it has aboard comes off.
func unload(ship: Ship) -> void:
	ship.corvette_run = -1
	for corvette in aboard(ship):
		corvette.carrier = -1
		corvette.star = 0
		if corvette.bound == 0:
			corvette.bound = -1


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	for corvette in list:
		if corvette.alive:
			_live(sim, corvette, day)
	for colony in sim.economy.known_colonies(day):
		var star := colony.star.id
		var built := waiting(sim, star).filter(func(c: Corvette) -> bool: return c.ready_day == day)
		if not built.is_empty():
			sim.send_report(day, "The corvette%s %s %s complete at Sol, for %s. A cargo transport takes them there." % ["" if built.size() == 1 else "s",
					Combat.names(built), "is" if built.size() == 1 else "are", sim.stars[star].full_name()], "rep", false)
		if sim.rivals and sim.rivals.blockades.known_at(star):
			continue
		var leaving := known_at(sim, star).any(func(c: Corvette) -> bool: return c.bound == 0)
		if waiting(sim, star).is_empty() and (not leaving or sim.ships.any(func(s: Ship) -> bool: return s.corvette_run == star and s.alive)):
			continue
		var ship := sim.fuel.carrier(sim)
		if ship:
			_send_out(sim, ship, star, day)
	# Nobody needs the lost ones any more.
	list = list.filter(func(c: Corvette) -> bool: return c.is_known(day))


func _live(sim: Simulation, corvette: Corvette, day: int) -> void:
	if corvette.carrier >= 0:
		if not sim.ships[corvette.carrier].alive:
			_lose(corvette, day)
		return
	if corvette.star != 0 and sim.economy.colony_at(corvette.star) == null:
		_lose(corvette, day + sim.courier_delay(corvette.star, 0.0))
		sim.send_report(corvette.lost_heard, "The corvette %s is lost with the colony at %s." % [corvette.name,
				sim.stars[corvette.star].full_name()], "hos", false)
		return
	if corvette.star == 0 and corvette.bound > 0 and sim.economy.colony_at(corvette.bound) == null:
		corvette.bound = -1
	if day < corvette.ready_day:
		return
	if corvette.star != 0 and (sim.rivals and sim.rivals.blockades.at(corvette.star) or sim.demands.is_camped(corvette.star)):
		return
	corvette.hull = minf(FULL_HULL, corvette.hull + FULL_HULL / (SOL_MEND_DAYS if corvette.star == 0 else MEND_DAYS))
	if day % REARM_DAYS == 0:
		corvette.salvos = mini(FULL_SALVOS, corvette.salvos + 1)
	if day >= corvette.battle_heard:
		corvette.known_hull = corvette.hull


static func _lose(corvette: Corvette, heard: float) -> void:
	corvette.alive = false
	corvette.lost_heard = heard


## What a battle did to them, and when headquarters hears of it.
func fought(battle: Battle, heard: float) -> void:
	for unit in battle.corvettes():
		unit.corvette.hull = unit.hull
		unit.corvette.salvos = unit.salvos
		unit.corvette.battle_heard = heard
		if unit.destroyed:
			_lose(unit.corvette, heard)
