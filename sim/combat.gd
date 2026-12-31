class_name Combat
extends RefCounted
## Frigates and raiders: squadrons, who fights whom, hunting, and what headquarters
## hears about it. The fights themselves are settled by Battle.
##
## A squadron is a leading frigate and those that follow it. Orders go to the leader.
## As everywhere, what ships do (Ship.leader, hunting, posture) and what headquarters
## last heard or ordered (Ship.ordered_*) can differ for a while.

## Below this share of its hull a ship comes home whatever its orders.
const MUST_REPAIR := 0.25
## The share of the hull at which a captain asks to come home for repairs.
const ASK_HOME := 0.5
const ASK_HOME_BY_THE_BOOK := 0.75
const ASK_HOME_BOLD := 0.35
## How much a refused request hurts. By-the-book captains mind twice as much.
const REFUSAL_FEELING := 5.0
## A captain without an answer for this long, beyond the courier's trip both ways, may
## come home anyway. The chance is per day.
const NO_ANSWER_DAYS := 45.0
const COME_HOME_CHANCE := 0.03
const COME_HOME_CHANCE_MAVERICK := 0.1
## How long a raider clan remembers being faced down at a system.
const STANDOFF_DAYS := 90
## Chance a month that a clan sets out to join another within reach.
const JOIN_CHANCE := 0.08
const JOIN_JUMPS := 2
## Chance at the new year that a small clan that robbed someone, and was not beaten, in the
## last year takes on another ship.
const RECRUIT_CHANCE := 0.2
## A fresh frigate is worth about this many fresh raider ships.
const FRIGATE_STRENGTH := 1.6
## Frigates won't take on more than this many raider ships each.
const OUTMATCHED := 3
## The least time between two battles with the same clan.
const REGROUP_DAYS := 10
## Chance a day that a squadron looking for a fight corners a clan in the same system.
const CATCH_CHANCE := 0.12
## Days a raider ship needs to repair one point of hull.
const RAIDER_REPAIR_DAYS := 60
## Hunters look around a system for this long before moving on.
const SEARCH_DAYS := 4
## A trail is worth following for this long after raiders have left.
const TRAIL_DAYS := 120
## Without any news of raiders for this long, hunters wait at Sol, where news arrives first.
const PATIENCE := 180.0
## A lost frigate that had a captain costs this much Confidence. See also Roster.LOSS_COST.
const LOSS_COST := 5.0
const CLAN_REWARD := 4.0
const KEPT_BATTLES := 20
const FORECASTS := 300

## Battles headquarters has heard about, newest first.
var battles: Array[Battle] = []
## How often raiders risk a fight, for tests: 1 is normal, 0 never.
var boldness := 1.0

var _rng: SimRng
# When each clan last held back at a system: "name/star" -> day.
var _standoffs := {}
# When headquarters heard of clans destroyed and frigates lost in battle.
var _clans_beaten: Array[float] = []
var _frigates_lost: Array[float] = []
## [day heard, rival id or -1] for each frigate lost.
var _lost_to: Array = []
var _forecast_cache := {}


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 23 + 17)
	for raider in sim.raiders:
		fit_out(sim, raider)


## Gives a new clan its ships: one, sometimes two, rarely three.
func fit_out(sim: Simulation, raider: Raider) -> void:
	var roll := _rng.next()
	for i in Demands.most_ships(sim, 1 if roll < 0.5 else 2 if roll < 0.85 else 3):
		raider.hulls.append(Battle.RAIDER_HULL)
	raider.skill = 1 + _rng.index(3)


# ---------- Squadrons ----------

## Frigates sailing together are a squadron from this many on. Fewer are a section.
const SQUADRON_SIZE := 3
## The most frigates one squadron can hold.
const SQUADRON_MAX := 6
## A squadron fights better, and rates better in personnel, with a leader of this rank or above.
const SQUADRON_RANK := Officer.Rank.CAPTAIN
## Squadrons sailing together make a group from this many on, and one group holds at most
## GROUP_MAX. Two groups or more make a fleet.
const GROUP_SIZE := 3
const GROUP_MAX := 5
const FLEET_SIZE := 2
## A group needs a leader of this rank for its bonus; so does a fleet in personnel.
const GROUP_RANK := Officer.Rank.COMMODORE

## Ships that join away from Sol count toward a formation's drill only after this many days in it.
const FIELD_DRILL_DAYS := 30.0

## The rungs of the ladder. LOOSE is ships or squadrons sailing together that make no formation
## of their own, such as two squadrons, or a group and a squadron.
enum Level { LOOSE, SECTION, SQUADRON, GROUP, FLEET }
const LEVEL_NAMES: Array[String] = ["formation", "section", "squadron", "group", "fleet"]


## A part of a formation: a squadron (or section), a group of them, or what is above groups.
class Unit:
	var level := Level.LOOSE
	## 0 for a squadron, 1 for a group, 2 for what holds groups.
	var tier := 0
	## Every ship in it, the one that leads it first.
	var ships: Array[Ship] = []
	var parts: Array[Unit] = []
	var group_no := 0
	var squadron_no := 0
	## The name the Admiral gave a fleet.
	var given_name := ""

	func lead() -> Ship:
		return ships[0]

	## A squadron, group or fleet: a force element of its own.
	func is_formal() -> bool:
		return level >= Level.SQUADRON

	func name() -> String:
		if level == Level.FLEET and given_name != "":
			return given_name
		return "%s's %s" % [lead().name, LEVEL_NAMES[level]]

	## What best stands for the whole: a lone squadron is a squadron, not a group of one.
	func whole() -> Unit:
		if not is_formal() and parts.size() == 1:
			return parts[0].whole()
		return self

	## The unit of a tier that holds a ship, or null.
	func holding(ship: Ship, at_tier: int) -> Unit:
		if not ships.has(ship):
			return null
		if tier == at_tier:
			return self
		for part in parts:
			var found := part.holding(ship, at_tier)
			if found:
				return found
		return null

	## Its formal squadrons, groups and fleet, from the top down.
	func formal_units() -> Array[Unit]:
		var result: Array[Unit] = []
		if is_formal():
			result.append(self)
		for part in parts:
			result.append_array(part.formal_units())
		return result


## How a formation's ships are organized, from its members (the formation's lead ship first,
## where it is among them). Ships with the same group and squadron numbers are a squadron, or a
## section if there are fewer than three. Three squadrons in a group make it a group, and two
## groups a fleet. The lead ship leads every unit it is in; any other unit is led by its most
## senior captain.
static func organize(sim: Simulation, members: Array[Ship], head: Ship) -> Unit:
	var by_group := {}
	for ship in members:
		if not by_group.has(ship.group_no):
			by_group[ship.group_no] = {}
		var squadrons: Dictionary = by_group[ship.group_no]
		if not squadrons.has(ship.squadron_no):
			squadrons[ship.squadron_no] = [] as Array[Ship]
		squadrons[ship.squadron_no].append(ship)
	var groups: Array[Unit] = []
	for group_no: int in by_group:
		var group := Unit.new()
		group.tier = 1
		group.group_no = group_no
		var squadrons_in := 0
		for squadron_no: int in by_group[group_no]:
			var part := Unit.new()
			part.group_no = group_no
			part.squadron_no = squadron_no
			part.ships = _lead_first(sim, by_group[group_no][squadron_no], head)
			part.level = Level.SQUADRON if part.ships.size() >= SQUADRON_SIZE else Level.SECTION
			squadrons_in += int(part.level == Level.SQUADRON)
			group.parts.append(part)
			group.ships.append_array(part.ships)
		group.ships = _lead_first(sim, group.ships, head)
		group.level = Level.GROUP if squadrons_in >= GROUP_SIZE else Level.LOOSE
		groups.append(group)
	if groups.size() == 1:
		return groups[0]
	var top := Unit.new()
	top.tier = 2
	top.parts = groups
	for group in groups:
		top.ships.append_array(group.ships)
	top.ships = _lead_first(sim, top.ships, head)
	var formal := groups.filter(func(g: Unit) -> bool: return g.level == Level.GROUP).size()
	top.level = Level.FLEET if formal >= FLEET_SIZE else Level.LOOSE
	top.given_name = head.formation_name if head else ""
	return top


# The lead ship first if it is there, otherwise the ship of the most senior captain.
static func _lead_first(sim: Simulation, ships: Array, head: Ship) -> Array[Ship]:
	var result: Array[Ship] = []
	result.assign(ships)
	var lead: Ship = head if head and result.has(head) else null
	if lead == null:
		var best: Officer
		for ship in result:
			var captain := sim.roster.captain_of(ship)
			if captain and (best == null or captain.rank > best.rank
					or captain.rank == best.rank and captain.years_in_command > best.years_in_command):
				best = captain
				lead = ship
	if lead:
		result.erase(lead)
		result.push_front(lead)
	return result


## The groups of an organized formation, formal or not.
static func groups_of(top: Unit) -> Array[Unit]:
	if top.tier == 1:
		var one: Array[Unit] = [top]
		return one
	return top.parts.duplicate()


## Whether a unit's leader has the rank its level needs.
static func well_led(sim: Simulation, unit: Unit) -> bool:
	var captain := sim.roster.captain_of(unit.lead())
	return captain != null and captain.rank >= (SQUADRON_RANK if unit.level <= Level.SQUADRON else GROUP_RANK)


## A formation as it is (or as headquarters knows it), organized.
static func formation(sim: Simulation, ship: Ship, as_known := false) -> Unit:
	var members := known_squadron(sim, ship) if as_known else squadron(sim, ship)
	return organize(sim, members, members[0])


## The skill a frigate gains in a fight from its formation: something when at least three of
## its squadron are there, led by a Captain or above, and twice that when at least three such
## squadrons of its group are there, led by a Commodore. Newcomers don't count yet. With as_known,
## as headquarters sees it. The day is today unless given.
static func drill(sim: Simulation, ship: Ship, present: Array[Ship], as_known := false, day := -1.0) -> int:
	var today := sim.now if day < 0.0 else day
	var all := known_squadron(sim, ship) if as_known else squadron(sim, ship)
	var there: Array[Ship] = []
	there.assign(all.filter(func(s: Ship) -> bool: return present.has(s) and drilled_from(s, as_known) <= today))
	if not there.has(ship):
		return 0
	var top := organize(sim, there, all[0])
	var squadron_unit := top.holding(ship, 0)
	if squadron_unit.level != Level.SQUADRON or not well_led(sim, squadron_unit):
		return 0
	var group := top.holding(ship, 1)
	if group.level == Level.GROUP and well_led(sim, group):
		return Battle.GROUP_DRILL
	return Battle.SQUADRON_DRILL


## The day from which a ship counts toward its formation's drill, or -1 if it always has.
static func drilled_from(ship: Ship, as_known := false) -> float:
	var joined := ship.known_joined_day if as_known else ship.joined_day
	return joined + FIELD_DRILL_DAYS if joined >= 0.0 else -1.0


## The frigates that act together with this one, the leader first.
static func squadron(sim: Simulation, ship: Ship) -> Array[Ship]:
	var head := sim.ships[ship.leader] if ship.leader >= 0 else ship
	var result: Array[Ship] = [head]
	for other in sim.ships:
		if other.leader == head.id and other.alive:
			result.append(other)
	return result


## The same as far as headquarters knows.
static func known_squadron(sim: Simulation, ship: Ship) -> Array[Ship]:
	var head := sim.ships[ship.ordered_leader] if ship.ordered_leader >= 0 else ship
	var result: Array[Ship] = [head]
	for other in sim.ships:
		if other.ordered_leader == head.id and not other.gone:
			result.append(other)
	return result


## Squadrons are put together at Sol, where orders take effect at once. A frigate on its own
## joins the lead ship's squadron, if it has room.
static func can_join(sim: Simulation, ship: Ship, head: Ship) -> bool:
	return (_can_take(sim, ship, head) and known_squadron(sim, ship).size() == 1
			and _squadron_size(sim, head, head.group_no, head.squadron_no) < SQUADRON_MAX)


static func _can_take(sim: Simulation, ship: Ship, head: Ship) -> bool:
	return (ship != head and ship.role == "frigate" and head.role == "frigate" and head.ordered_leader < 0
			and sim.economy.can_lay_up(sim, ship) and sim.economy.can_lay_up(sim, head))


static func _squadron_size(sim: Simulation, head: Ship, group_no: int, squadron_no: int) -> int:
	return known_squadron(sim, head).filter(func(s: Ship) -> bool:
		return s.group_no == group_no and s.squadron_no == squadron_no).size()


## Puts a frigate under another's lead, in its squadron, or with null on its own again.
func join(sim: Simulation, ship: Ship, head: Ship) -> void:
	if head == null:
		if ship.ordered_leader >= 0 and sim.economy.can_lay_up(sim, ship):
			_leave(ship)
			sim.add_log(sim.now, "%s leaves its squadron." % ship.name, "cmd")
		return
	if not can_join(sim, ship, head):
		return
	_follow(sim, ship, head, head.group_no, head.squadron_no)
	sim.add_log(sim.now, "%s joins %s's squadron." % [ship.name, head.name], "cmd")


## Whether headquarters last heard of two ships side by side.
static func known_together(sim: Simulation, a: Ship, b: Ship) -> bool:
	return _together(sim.last_known(a).state, sim.last_known(b).state)


## Frigates told to leave a lead ship's formation that haven't confirmed it yet.
static func departing(sim: Simulation, head: Ship) -> Array[Ship]:
	var result: Array[Ship] = []
	for ship in sim.ships:
		if not ship.gone and leaving_order(sim, ship, head) != null:
			result.append(ship)
	return result


## The order still on its way that takes a ship out of a lead ship's formation, or null.
static func leaving_order(sim: Simulation, ship: Ship, head: Ship) -> CourierOrder:
	for order in ship.orders:
		if order.acknowledged or order.leaves < 0:
			continue
		var led_by := sim.ships[order.leaves]
		if led_by.ordered_leader >= 0:
			# Another ship has taken the lead since.
			led_by = sim.ships[led_by.ordered_leader]
		if led_by == head and ship != head and ship.ordered_leader != head.id:
			return order
	return null


## Whether a frigate that follows another can be told to leave: not while it is away for
## repairs, when it takes no orders.
static func can_take_out(sim: Simulation, ship: Ship) -> bool:
	return ship.ordered_leader >= 0 and not ship.gone and (sim.economy.can_lay_up(sim, ship) or not ship.damage_known)


## Takes a frigate out of its formation: at once at Sol, and elsewhere by a courier telling it to
## go on by itself to where the formation is bound, or to hold where it is.
func take_out(sim: Simulation, ship: Ship) -> void:
	if not can_take_out(sim, ship):
		return
	if sim.economy.can_lay_up(sim, ship):
		join(sim, ship, null)
		return
	var bound := sim.ships[ship.ordered_leader].ordered_star
	sim.order_ship(ship, bound if bound >= 0 else sim.last_known(ship).state.next_star())


## The lead can change hands at Sol, with the whole formation there and no orders on the way.
static func can_change_lead(sim: Simulation, head: Ship) -> bool:
	return head.ordered_leader < 0 and known_squadron(sim, head).all(func(s: Ship) -> bool:
		return sim.economy.can_lay_up(sim, s) and (s == head or s.leader == head.id))


## Another frigate of the formation becomes its lead ship. Each stays in its own squadron.
func change_lead(sim: Simulation, to: Ship) -> void:
	if to.ordered_leader < 0:
		return
	var from := sim.ships[to.ordered_leader]
	if not can_change_lead(sim, from):
		return
	_hand_over(sim, from, to)
	_hand_over_known(sim, from, to)
	to.engage_rivals = from.engage_rivals
	to.ordered_engage_rivals = from.ordered_engage_rivals
	sim.add_log(sim.now, "%s takes the lead from %s." % [to.name, from.name], "cmd")


static func _follow(sim: Simulation, ship: Ship, head: Ship, group_no: int, squadron_no: int) -> void:
	# The lead may have changed hands out there without headquarters hearing. At Sol its word goes, or
	# two ships could end up following each other.
	head.leader = -1
	for other in sim.ships:
		if other.leader == ship.id and other.ordered_leader != ship.id:
			other.leader = head.id if other.ordered_leader == head.id else -1
	ship.leader = head.id
	ship.ordered_leader = head.id
	ship.group_no = group_no
	ship.squadron_no = squadron_no
	_forget_joining(ship)
	ship.station = -1
	ship.ordered_star = -1


static func _leave(ship: Ship) -> void:
	ship.leader = -1
	ship.ordered_leader = -1
	ship.escort = -1
	ship.ordered_escort = -1
	ship.group_no = 0
	ship.squadron_no = 0
	_forget_joining(ship)


static func _forget_joining(ship: Ship) -> void:
	ship.joining = null
	ship.ordered_join = null
	ship.joined_day = -1.0
	ship.known_joined_day = -1.0


# ---------- Joining away from Sol ----------

## Whether a frigate on its own can be sent to join another, wherever the two are. When both are
## free at Sol there is no need: see can_join.
static func can_send_to_join(sim: Simulation, ship: Ship, head: Ship) -> bool:
	return (_can_go(sim, ship) and can_be_joined(sim, head) and ship != head
			and not (sim.economy.can_lay_up(sim, ship) and sim.economy.can_lay_up(sim, head))
			and (Convoys.can_lead(sim, head) and Convoys.known_lead(sim, ship) != head and Convoys.room(sim, head) > 0 if ship.role in Convoys.ROLES
			else _squadron_size(sim, head, head.group_no, head.squadron_no)
			+ incoming(sim, head).filter(func(s: Ship) -> bool: return s != ship and s.role == "frigate").size() < SQUADRON_MAX)
			and sim.estimate(ship, _meeting_place(sim, head)) != null)


static func _can_go(sim: Simulation, ship: Ship) -> bool:
	return ((ship.role == "frigate" or ship.role in Convoys.ROLES) and not ship.gone and not ship.laid_up and not ship.damage_known
			and Convoys.known(sim, ship).is_empty() and not ship.request_known and ship.ordered_leader < 0 and known_squadron(sim, ship).size() == 1
			and incoming(sim, ship).is_empty() and not (sim.diplomacy and sim.diplomacy.carrier(sim) == ship))


## Whether other frigates can be sent to join this one.
static func can_be_joined(sim: Simulation, head: Ship) -> bool:
	return (head.role == "frigate" and not head.gone and not head.laid_up and not head.damage_known
			and head.ordered_leader < 0 and head.ordered_join == null)


## Frigates on their way to join a lead ship, as far as headquarters knows.
static func incoming(sim: Simulation, head: Ship) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.ordered_join != null and s.ordered_join.join == head.id and not s.gone)


# Where headquarters expects to find a lead ship.
static func _meeting_place(sim: Simulation, head: Ship) -> int:
	return head.ordered_star if head.ordered_star >= 0 else sim.last_known(head).state.next_star()


## Sends a courier telling a frigate to join another where that was last known to be, or bound for.
func send_to_join(sim: Simulation, ship: Ship, head: Ship) -> void:
	if not can_send_to_join(sim, ship, head):
		return
	sim.freight.release_convoy(sim, ship)
	var order := CourierOrder.new(sim.now, sim.now + sim.report_delay(ship.track.state_at(sim.now)), _meeting_place(sim, head))
	order.is_join = true
	order.join = head.id
	order.join_day = sim.estimate(ship, order.dest).arrival_day
	ship.ordered_star = order.dest
	ship.ordered_hunting = false
	ship.ordered_patrol = []
	sim._send_order(ship, order, "%s to join %s at %s" % [ship.name, head.name, sim.stars[order.dest].full_name()])


## Calls off an order to join: the frigate holds where it is or is bound.
func stop_joining(sim: Simulation, ship: Ship) -> void:
	if ship.ordered_join == null:
		return
	if sim.economy.can_lay_up(sim, ship):
		_leave(ship)
		ship.ordered_star = -1
		sim.add_log(sim.now, "%s is no longer to join another ship." % ship.name, "cmd")
	else:
		sim.order_ship(ship, sim.last_known(ship).state.next_star())


# A frigate told to join another has reached a stop. It falls in if the lead ship is there, follows
# if that has moved on, and otherwise holds and says why.
func _seek_lead(sim: Simulation, ship: Ship, day: int) -> void:
	var state := ship.track.state_at(day)
	if ship.arrival_pending or ship.refuel_for >= 0 or state.kind != Leg.Kind.STAY:
		return
	var order := ship.joining
	var head := sim.ships[order.join]
	while head.leader >= 0:
		# Someone else has taken the lead since.
		head = sim.ships[head.leader]
	var here := sim.stars[state.star].full_name()
	var heard := day + sim.report_delay(state)
	if head == ship:
		ship.joining = null
		sim.send_report(heard, "%s has the lead itself." % ship.name, "rep", false).then(
				heard_join_failed.bind(ship, order, state.star))
	elif head.alive and _together(head.track.state_at(day), state):
		_fall_in(sim, ship, head, day)
		sim.send_report(heard, "%s has joined %s at %s (dated Day %d)." % [ship.name, head.name, here, day], "rep", true, Alerts.Kind.STATION).then(
				heard_joined.bind(sim, ship, order, head, ship.joined_day))
	elif not head.alive or head.damaged or head.laid_up:
		ship.joining = null
		ship.station = state.star
		var why := ("found no sign of %s at %s" if not head.alive else "could not join %s from %s, as it is going for repairs"
				if head.damaged else "could not join %s from %s, as it is laid up") % [head.name, here]
		sim.send_report(heard, "%s %s. It is holding there (dated Day %d)." % [ship.name, why, day], "rep", true, Alerts.Kind.SHIP).then(
				heard_join_failed.bind(ship, order, state.star))
	else:
		var last: Leg = head.track.legs.back()
		if last.star == state.star and absf(last.f0 - state.f) < 1e-6:
			# The lead ship is on its way here.
			return
		sim.replan(ship, day, last.star, last.f0)
		sim.send_report(heard, "%s is following %s from %s to %s (dated Day %d)." % [ship.name, head.name, here,
				sim.stars[last.star].full_name(), day], "rep", false).then(
				heard_following.bind(ship, order, last.star, ship.arrival_time))


# The frigate takes its place in the lead ship's squadron, or in a new one if that has filled up,
# and moves with it from now on. At Sol there is time to drill before they sail.
func _fall_in(sim: Simulation, ship: Ship, head: Ship, day: int) -> void:
	if ship.role in Convoys.ROLES:
		ship.escort = head.id
		ship.joining = null
		ship.station = -1
		_sail_with(ship, head, day)
		return
	var mates := squadron(sim, head)
	var numbered := mates.filter(func(s: Ship) -> bool:
		return s.group_no == head.group_no and s.squadron_no == head.squadron_no)
	ship.group_no = head.group_no
	ship.squadron_no = head.squadron_no
	if numbered.size() >= SQUADRON_MAX:
		for mate in mates:
			if mate.group_no == head.group_no:
				ship.squadron_no = maxi(ship.squadron_no, mate.squadron_no + 1)
	for other in sim.ships:
		if other.leader == ship.id:
			other.leader = head.id
	ship.leader = head.id
	ship.joining = null
	ship.station = -1
	ship.joined_day = -1.0 if head.track.state_at(day).star == 0 else float(day)
	_sail_with(ship, head, day)


# From now on it is wherever the lead ship is.
static func _sail_with(ship: Ship, head: Ship, day: int) -> void:
	ship.track.legs.resize(ship.track.leg_index_at(day) + 1)
	ship.track.legs.append_array(head.track.legs.slice(head.track.leg_index_at(day) + 1))
	ship.arrival_pending = head.arrival_pending
	ship.arrival_star = head.arrival_star
	ship.arrival_time = head.arrival_time
	Fuel.copy_plan(head, ship)


## Headquarters hears that a frigate has joined, unless it has given it other orders since.
func heard_joined(sim: Simulation, ship: Ship, order: CourierOrder, head: Ship, joined: float) -> void:
	if ship.ordered_join != order:
		return
	var lead := head
	while lead.ordered_leader >= 0:
		lead = sim.ships[lead.ordered_leader]
	ship.ordered_join = null
	ship.ordered_star = -1
	if ship.role in Convoys.ROLES:
		ship.ordered_escort = lead.id
		return
	ship.ordered_leader = lead.id
	ship.known_joined_day = joined


## Headquarters hears that a frigate couldn't join, and where it holds, or -1.
func heard_join_failed(ship: Ship, order: CourierOrder, star: int) -> void:
	if ship.ordered_join != order:
		return
	ship.ordered_join = null
	if star >= 0:
		ship.ordered_star = star


## Headquarters hears where a frigate is following the ship it is to join.
func heard_following(ship: Ship, order: CourierOrder, star: int, arrives: float) -> void:
	if ship.ordered_join == order:
		ship.ordered_star = star
		order.join_day = arrives


# ---------- Reorganizing ----------

enum Move { LEAVE, JOIN, MERGE, DETACH, FOLLOW }


## One way to reorganize a frigate's formation, as the ship card offers it.
class Option:
	var move := Move.JOIN
	var label := ""
	## The lead ship it would sail under, for JOIN, MERGE and FOLLOW.
	var head: Ship
	## Where it would go, for JOIN; a squadron_no of -1 is a new squadron.
	var group_no := 0
	var squadron_no := 0
	## The ships that leave together, for DETACH.
	var ships: Array[Ship] = []
	## Whether this is how things stand.
	var current := false


## The ways a frigate at Sol can be reorganized: on its own, into a squadron of another
## formation (or of its own), bringing its whole formation under another lead ship, or
## taking the squadron or group it leads off on its own. One on its own anywhere can be sent to
## join another.
func options(sim: Simulation, ship: Ship) -> Array[Option]:
	var result: Array[Option] = []
	if ship.role in Convoys.ROLES:
		return _convoy_options(sim, ship)
	if ship.role != "frigate":
		return result
	if not sim.economy.can_lay_up(sim, ship):
		if _can_go(sim, ship):
			result.append(_alone_option(ship, true))
			result.append_array(_follow_options(sim, ship))
		return result
	var own := known_squadron(sim, ship)
	var own_head := own[0]
	if own_head == ship and own.size() > 1:
		for head in _heads(sim, ship):
			result.append(_merge_option(sim, ship, head))
		return result
	result.append(_alone_option(ship, own.size() == 1))
	var heads := _heads(sim, ship)
	if own_head != ship:
		heads.assign([own_head])
	for head in heads:
		result.append_array(_join_options(sim, ship, head))
	if own_head != ship:
		var top := organize(sim, own, own_head)
		for tier in [0, 1]:
			var unit := top.holding(ship, tier)
			if unit and unit.lead() == ship and unit.ships.size() > 1 and not unit.ships.has(own_head):
				var detach := Option.new()
				detach.move = Move.DETACH
				detach.ships = unit.ships
				detach.label = "Takes %s off on its own" % ("its squadron" if tier == 0 else "its group")
				result.append(detach)
	if own.size() == 1:
		result.append_array(_follow_options(sim, ship))
	return result


# A transport's choice of convoy: lead ships at Sol, and those elsewhere it can be sent to join.
func _convoy_options(sim: Simulation, ship: Ship) -> Array[Option]:
	var own := Convoys.known_lead(sim, ship)
	var result: Array[Option] = [_alone_option(ship, own == null)]
	for head in sim.ships:
		if head != own and not Convoys.can_join(sim, ship, head):
			continue
		var option := Option.new()
		option.head = head
		option.current = head == own
		option.label = "In convoy with %s" % head.name
		result.append(option)
	result.append_array(_follow_options(sim, ship))
	return result


func _alone_option(ship: Ship, alone: bool) -> Option:
	var option := Option.new()
	option.move = Move.LEAVE
	option.label = "On its own"
	option.current = alone and ship.ordered_join == null
	return option


# The lead ships elsewhere that it could be sent to join, the quickest to reach first.
func _follow_options(sim: Simulation, ship: Ship) -> Array[Option]:
	var result: Array[Option] = []
	var days := {}
	var risk := ""
	if ship.captain < 0 and Roster.needs_captain(ship):
		risk = " · no CO"
	elif not Roster.overdue_to_leave(sim, ship).is_empty():
		risk = " · CO's tour is over"
	for head in sim.ships:
		var current := ship.ordered_join != null and ship.ordered_join.join == head.id
		if not current and not can_send_to_join(sim, ship, head):
			continue
		var option := Option.new()
		option.move = Move.FOLLOW
		option.head = head
		option.current = current
		if current:
			days[option] = -1.0
			option.label = "Joining %s" % head.name
		else:
			var place := _meeting_place(sim, head)
			days[option] = sim.estimate(ship, place).arrival_day
			option.label = "Join %s · %s, Day %d%s" % [head.name, sim.stars[place].short_name(), roundi(days[option]), risk]
		result.append(option)
	result.sort_custom(func(a: Option, b: Option) -> bool: return [days[a], a.head.id] < [days[b], b.head.id])
	return result


# Lead ships at Sol that could take this frigate or its formation.
func _heads(sim: Simulation, ship: Ship) -> Array[Ship]:
	var result: Array[Ship] = []
	for other in sim.ships:
		if _can_take(sim, ship, other) and other.ordered_leader < 0:
			result.append(other)
	return result


func _join_options(sim: Simulation, ship: Ship, head: Ship) -> Array[Option]:
	var result: Array[Option] = []
	var top := organize(sim, known_squadron(sim, head), head)
	var squadrons: Array[Unit] = []
	for group in groups_of(top):
		squadrons.append_array(group.parts)
	for unit in squadrons:
		var mine := unit.ships.has(ship)
		if unit.ships.size() >= SQUADRON_MAX and not mine:
			continue
		var option := Option.new()
		option.head = head
		option.group_no = unit.group_no
		option.squadron_no = unit.squadron_no
		option.current = mine
		option.label = "Sails with %s" % head.name
		if squadrons.size() > 1:
			option.label += " · %s's %s" % [unit.lead().name, LEVEL_NAMES[unit.level]]
		result.append(option)
	if top.ships.size() >= SQUADRON_SIZE:
		var room := _group_with_room(top, head)
		if room >= 0:
			var fresh := Option.new()
			fresh.head = head
			fresh.group_no = room
			fresh.squadron_no = -1
			fresh.label = "Sails with %s, in a new squadron" % head.name
			result.append(fresh)
	return result


# The group, the lead ship's first, with room for another squadron, or -1.
static func _group_with_room(top: Unit, head: Ship) -> int:
	var ordered := groups_of(top)
	ordered.sort_custom(func(a: Unit, b: Unit) -> bool: return a.ships.has(head) and not b.ships.has(head))
	for group: Unit in ordered:
		if group.parts.size() < GROUP_MAX:
			return group.group_no
	return -1


func _merge_option(sim: Simulation, ship: Ship, head: Ship) -> Option:
	var option := Option.new()
	option.move = Move.MERGE
	option.head = head
	var top := formation(sim, ship, true).whole()
	var what := ("its fleet" if top.level == Level.FLEET else "its group" if top.level == Level.GROUP
			else "its squadron" if top.level == Level.SQUADRON else "its section" if top.level == Level.SECTION
			else "its ships")
	option.label = "Brings %s under %s" % [what, head.name]
	return option


## Carries out one of options().
func reorganize(sim: Simulation, ship: Ship, option: Option) -> void:
	if option.current:
		return
	if option.move == Move.FOLLOW:
		send_to_join(sim, ship, option.head)
		return
	if option.move == Move.LEAVE and ship.ordered_join:
		stop_joining(sim, ship)
		return
	if ship.role in Convoys.ROLES:
		if option.move == Move.JOIN:
			Convoys.join(sim, ship, option.head)
		else:
			Convoys.leave(sim, ship)
		return
	if not sim.economy.can_lay_up(sim, ship):
		return
	match option.move:
		Move.LEAVE:
			join(sim, ship, null)
		Move.JOIN:
			if not _can_take(sim, ship, option.head):
				return
			var top := organize(sim, known_squadron(sim, option.head), option.head)
			var squadron_no := option.squadron_no
			if squadron_no < 0:
				squadron_no = _next_squadron_no(top, option.group_no)
			elif _squadron_size(sim, option.head, option.group_no, squadron_no) >= SQUADRON_MAX:
				return
			var was_here := ship.ordered_leader == option.head.id
			_follow(sim, ship, option.head, option.group_no, squadron_no)
			if was_here:
				sim.add_log(sim.now, "%s moves to another squadron under %s." % [ship.name, option.head.name], "cmd")
			else:
				sim.add_log(sim.now, "%s joins %s's formation." % [ship.name, option.head.name], "cmd")
		Move.MERGE:
			_merge(sim, ship, option.head)
		Move.DETACH:
			if ship.ordered_leader < 0:
				return
			var head := sim.ships[ship.ordered_leader]
			for other in option.ships:
				if other != ship:
					other.leader = ship.id
					other.ordered_leader = ship.id
			for other in sim.ships:
				# A convoy stays with the lead ship it sailed with.
				if other.escort >= 0 and option.ships.any(func(s: Ship) -> bool: return s.id == other.escort):
					other.escort = head.id
					other.ordered_escort = head.id
			ship.leader = -1
			ship.ordered_leader = -1
			ship.posture = head.posture
			ship.ordered_posture = head.ordered_posture
			ship.withdraw = head.withdraw
			ship.ordered_withdraw = head.ordered_withdraw
			sim.add_log(sim.now, "%s takes %d frigates off on their own, away from %s." % [
					ship.name, option.ships.size(), head.name], "cmd")


static func _next_squadron_no(top: Unit, group_no: int) -> int:
	var highest := -1
	for ship in top.ships:
		if ship.group_no == group_no:
			highest = maxi(highest, ship.squadron_no)
	return highest + 1


# Brings a whole formation under another lead ship. Its groups come as groups; squadrons that
# make no group go into the lead ship's group while it has room, and then into a new one.
func _merge(sim: Simulation, from: Ship, into: Ship) -> void:
	if not _can_take(sim, from, into) or from.ordered_leader >= 0:
		return
	var incoming := known_squadron(sim, from)
	var top_in := organize(sim, incoming, from)
	var target := organize(sim, known_squadron(sim, into), into)
	var next_group := 0
	for ship in target.ships:
		next_group = maxi(next_group, ship.group_no + 1)
	var places := {}
	var groups_in := groups_of(top_in)
	var as_groups := top_in.level >= Level.GROUP
	var room := {}
	for group in groups_of(target):
		room[group.group_no] = GROUP_MAX - group.parts.size()
	var head_group := into.group_no
	for group in groups_in:
		if as_groups:
			for part in group.parts:
				places[Vector2i(group.group_no, part.squadron_no)] = Vector2i(next_group, part.squadron_no)
			next_group += 1
			continue
		for part in group.parts:
			var to_group := head_group if room.get(head_group, 0) > 0 else -1
			if to_group < 0:
				for g: int in room:
					if room[g] > 0:
						to_group = g
						break
			if to_group < 0:
				to_group = next_group
				room[to_group] = GROUP_MAX
				next_group += 1
			room[to_group] -= 1
			var number := _next_squadron_no(target, to_group)
			for placed: Vector2i in places.values():
				if placed.x == to_group:
					number = maxi(number, placed.y + 1)
			places[Vector2i(group.group_no, part.squadron_no)] = Vector2i(to_group, number)
	for ship in incoming:
		var place: Vector2i = places[Vector2i(ship.group_no, ship.squadron_no)]
		_follow(sim, ship, into, place.x, place.y)
	sim.add_log(sim.now, "%s brings %d frigates under %s's lead." % [from.name, incoming.size(), into.name], "cmd")


## A ship is taken out of service at Sol. Any squadron it led goes on without it.
func stand_down(sim: Simulation, ship: Ship) -> void:
	var others := squadron(sim, ship).filter(func(s: Ship) -> bool: return s != ship)
	if ship.leader < 0 and not others.is_empty():
		_hand_over(sim, ship, others[0])
		_hand_over_known(sim, ship, others[0])
	for other in sim.ships:
		if other.escort == ship.id:
			other.escort = -1
		if other.ordered_escort == ship.id:
			other.ordered_escort = -1
	_leave(ship)


## The followers that are right beside their leader at a moment, and so move when it moves.
static func beside(sim: Simulation, head: Ship, t: float) -> Array[Ship]:
	var result: Array[Ship] = []
	if head.role != "frigate":
		return result
	for other in sim.ships:
		if other.leader == head.id and other.alive and not other.damaged and not other.laid_up:
			if _together(head.track.state_at(t), other.track.state_at(t)):
				result.append(other)
	result.append_array(Convoys.moving(sim, head, t))
	return result


static func _together(a: TrackState, b: TrackState) -> bool:
	return (a.star == b.star and a.from_star == b.from_star and a.to_star == b.to_star
			and absf(a.f - b.f) < 1e-6 and (not a.is_jumping() or absf(a.progress - b.progress) < 1e-6))


# Passes the lead, with its orders, from one frigate to another that was following it.
func _hand_over(sim: Simulation, from: Ship, to: Ship) -> void:
	for other in sim.ships:
		if other.leader == from.id:
			other.leader = to.id
		if other.escort == from.id:
			other.escort = to.id
	from.leader = to.id
	to.leader = -1
	to.formation_name = from.formation_name
	to.duty = from.duty
	to.hunting = from.hunting
	to.hunting_since = from.hunting_since
	to.patrol = from.patrol
	to.patrol_left = from.patrol_left
	to.posture = from.posture
	to.withdraw = from.withdraw
	to.station = from.station
	to.investigating = from.investigating
	to.investigated_days = from.investigated_days
	to.investigated_star = from.investigated_star
	to.retaking = from.retaking
	to.presses_on = from.presses_on
	to.searched = from.searched.duplicate()
	if from.duty:
		for id in from.duty.convoy:
			if sim.ships[id].duty and sim.ships[id].duty.escort == from.id:
				sim.ships[id].duty = sim.ships[id].duty.with_escort(to.id)
	from.duty = null
	from.hunting = false
	from.patrol = []
	from.patrol_left = []
	from.station = -1
	from.investigating = -1
	from.retaking = -1


# The same once headquarters has heard.
func _hand_over_known(sim: Simulation, from: Ship, to: Ship) -> void:
	for other in sim.ships:
		if other.ordered_leader == from.id:
			other.ordered_leader = to.id
		if other.ordered_escort == from.id:
			other.ordered_escort = to.id
		if other.ordered_join and other.ordered_join.join == from.id:
			other.ordered_join.join = to.id
	from.ordered_leader = to.id
	to.ordered_leader = -1
	to.ordered_duty = from.ordered_duty
	to.ordered_hunting = from.ordered_hunting
	to.ordered_patrol = from.ordered_patrol
	to.ordered_posture = from.ordered_posture
	to.ordered_withdraw = from.ordered_withdraw
	to.ordered_star = from.ordered_star
	to.ordered_investigation = from.ordered_investigation
	to.ordered_retaking = from.ordered_retaking
	if from.ordered_duty:
		for id in from.ordered_duty.convoy:
			if sim.ships[id].ordered_duty and sim.ships[id].ordered_duty.escort == from.id:
				sim.ships[id].ordered_duty = sim.ships[id].ordered_duty.with_escort(to.id)
	from.ordered_duty = null
	from.ordered_hunting = false
	from.ordered_patrol = []
	from.ordered_star = -1
	from.ordered_investigation = -1
	from.ordered_retaking = -1


# ---------- Clans grow and join ----------

## A clan robbed someone: every few robberies buy it another ship. Fuel keeps its ships running, so for
## holding a big clan together it counts twice.
func plundered(sim: Simulation, raider: Raider, took_fuel := false) -> void:
	raider.plunder += 1
	raider.year_plunder += 2 if took_fuel else 1
	if raider.plunder >= Raider.GROW_PLUNDER and raider.hulls.size() < Demands.most_ships(sim, Raider.MAX_GROWN):
		raider.plunder = 0
		raider.hulls.append(Battle.RAIDER_HULL)


## At the new year, a big clan that took too little in the last one loses its most
## battered ship, and a small one that did well may take on a ship.
func new_year(sim: Simulation, day: int) -> void:
	for raider in sim.raiders:
		if raider.destroyed:
			continue
		if raider.hulls.size() > Raider.RECRUITED and raider.year_plunder < Raider.UPKEEP_PLUNDER:
			raider.hulls.sort()
			raider.hulls.pop_front()
		elif (raider.hulls.size() < Demands.most_ships(sim, Raider.RECRUITED) and raider.year_plunder > 0
				and not (raider.beaten and day - raider.fought < 365) and _rng.next() < RECRUIT_CHANCE):
			raider.hulls.append(Battle.RAIDER_HULL)
		raider.year_plunder = 0


## A clan on its way to join another, or waiting for one to join it, goes nowhere else.
static func is_gathering(sim: Simulation, raider: Raider) -> bool:
	return raider.joining != null or sim.raiders.any(func(r: Raider) -> bool: return r.joining == raider)


## Now and then a clan sets out to join a bigger one nearby, which waits for it.
func gather_clans(sim: Simulation, day: int) -> void:
	for small in sim.raiders:
		var here := small.track.state_at(day)
		if small.destroyed or here.is_jumping() or is_gathering(sim, small) or sim.demands.is_busy(small):
			continue
		for big in sim.raiders:
			var there := big.track.state_at(day)
			if (big == small or big.destroyed or there.is_jumping() or is_gathering(sim, big)
					or big.hulls.size() < small.hulls.size() or sim.demands.is_busy(big)
					or big.hulls.size() + small.hulls.size() > Demands.most_ships(sim, Raider.MAX_BAND)):
				continue
			var jumps := sim.jumps(here.star, there.star)
			if jumps > JOIN_JUMPS or _rng.next() >= JOIN_CHANCE:
				continue
			var arrives := day + jumps * Simulation.JUMP_DAYS
			if jumps > 0:
				sim.send_raider(small, day, there.star, _rng)
			sim.hold_raider(big, day, arrives + 5.0, _rng)
			small.joining = big
			small.joining_until = arrives + 10.0
			break


# Clans that meet as planned become one band. Lookouts in the system report it.
func _join_up(sim: Simulation, day: int) -> void:
	for small in sim.raiders:
		var big := small.joining
		if big == null:
			continue
		if small.destroyed or big.destroyed or day > small.joining_until:
			small.joining = null
			continue
		var a := small.track.state_at(day)
		var b := big.track.state_at(day)
		if a.is_jumping() or b.is_jumping() or a.star != b.star:
			continue
		big.hulls.append_array(small.hulls)
		big.skill = maxi(big.skill, small.skill)
		big.plunder += small.plunder
		small.hulls.clear()
		small.destroyed = true
		small.joined = big
		small.joining = null
		var seen := sim.lookout(a.star, day)
		if seen[0] == INF:
			continue
		var count := count_raiders(big)
		var report := sim.send_report(day + seen[0],
				"CONTACT: two raider clans joined forces at %s on Day %d: one band of %d ships now%s." % [
				sim.stars[a.star].full_name(), day, count, seen[1]], "hos", true, Alerts.Kind.SIGHTING)
		report.effect = Simulation.Effect.RAIDERS_JOINED
		report.raider = big
		report.joined = small
		report.star = a.star
		report.day = day
		report.count = count
		report.raider_damaged = big.is_damaged()


# ---------- Who fights ----------

## How many ships a lookout makes out. One time in four the count is off by one.
func count_raiders(raider: Raider) -> int:
	if _rng.next() < 0.75:
		return raider.hulls.size()
	return maxi(1, raider.hulls.size() + (1 if _rng.next() < 0.5 else -1))


## Frigates in a system that are ready to fight.
static func defenders(sim: Simulation, star_id: int, day: float) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return (s.role == "frigate" and s.alive and not s.laid_up and not s.damaged
				and (_head(sim, s).hunting or _head(sim, s).posture != Ship.Posture.PEACEFUL)
				and sim.economy.system_of(s, day) == star_id))


# The ship whose orders a frigate follows.
static func _head(sim: Simulation, ship: Ship) -> Ship:
	return sim.ships[ship.leader] if ship.leader >= 0 else ship


## Too few frigates to take this clan on: they stand aside rather than be destroyed.
static func is_outmatched(raider: Raider, frigates: float) -> bool:
	return raider.hulls.size() > frigates * OUTMATCHED


## Enough frigates that this clan would rather go elsewhere.
static func is_deterred(sim: Simulation, raider: Raider, star_id: int, day: float) -> bool:
	var count := guard_strength(sim, star_id, day)
	return count > 0.0 and count >= raider.hulls.size()


## The guard in a system as raiders count it, in frigates.
static func guard_strength(sim: Simulation, star_id: int, day: float) -> float:
	return defenders(sim, star_id, day).size() + sim.corvettes.guarding(star_id, day).size() * Corvettes.WORTH


## A clan wants to rob a cargo transport, or a colony, where frigates are on hand. Returns true if they
## keep it safe, by facing the raiders down or by beating them.
func protects(sim: Simulation, raider: Raider, star_id: int, day: int, what := "a cargo transport") -> bool:
	var frigates := defenders(sim, star_id, day)
	var strength := guard_strength(sim, star_id, day)
	if strength <= 0.0:
		return false
	var guard: Array = frigates if not frigates.is_empty() else sim.corvettes.guarding(star_id, day)
	var delay := sim.courier_delay(star_id, 0.0) if frigates.is_empty() else sim.report_delay(frigates[0].track.state_at(day))
	if day - raider.fought < REGROUP_DAYS:
		return raider.beaten
	var key := "%s/%d" % [raider.name, star_id]
	if day - _standoffs.get(key, -1000) <= STANDOFF_DAYS:
		return true
	if is_outmatched(raider, strength):
		if day - _standoffs.get(key + "/aside", -1000) > STANDOFF_DAYS:
			_standoffs[key + "/aside"] = day
			var aside := sim.send_report(day + delay,
					"%s stood aside at %s on Day %d: %d raider ships were too many to fight." % [
					names(guard), sim.stars[star_id].full_name(), day, raider.hulls.size()], "rep", false)
			aside.ship = frigates[0] if not frigates.is_empty() else null
		return false
	var ratio := raider.strength() / (strength * FRIGATE_STRENGTH)
	if _rng.next() < clampf((ratio - 0.4) * 1.1, 0.05, 0.9) * boldness:
		return _fight(sim, raider, frigates, day, false).is_won()
	_standoffs[key] = day
	var report := sim.send_report(day + delay,
			"%s kept raiders away from %s at %s on Day %d." % [
			frigates[0].name if not frigates.is_empty() else names(guard), what, sim.stars[star_id].full_name(), day], "rep", false)
	if not frigates.is_empty():
		report.ship = frigates[0]
		report.success = true
	return true


func run_day(sim: Simulation, day: int) -> void:
	_join_up(sim, day)
	for raider in sim.raiders:
		if raider.destroyed:
			continue
		if day % RAIDER_REPAIR_DAYS == 0:
			for i in raider.hulls.size():
				raider.hulls[i] = minf(Battle.RAIDER_HULL, raider.hulls[i] + 1.0)
		_seek_battle(sim, raider, day)
	for ship in sim.ships:
		if ship.role in Convoys.ROLES and ship.alive and not ship.laid_up:
			if ship.joining:
				_seek_lead(sim, ship, day)
			elif ship.escort >= 0:
				Convoys.catch_up(sim, ship, day)
		if ship.role != "frigate" or not ship.alive or ship.damaged or ship.laid_up:
			continue
		if ship.asked:
			_await_answer(sim, ship, day)
			if ship.damaged:
				continue
		if ship.joining:
			_seek_lead(sim, ship, day)
		elif ship.leader >= 0:
			_catch_up(sim, ship, day)
		elif ship.hunting:
			_hunt(sim, ship, day)


# A captain whose request goes unanswered may come home anyway.
func _await_answer(sim: Simulation, ship: Ship, day: int) -> void:
	var state := ship.track.state_at(day)
	if day - ship.asked_day < NO_ANSWER_DAYS + 2.0 * sim.report_delay(state):
		return
	var captain := sim.roster.captain_of(ship)
	var maverick := captain and captain.traits.has(Officer.Trait.MAVERICK)
	if _rng.next() >= (COME_HOME_CHANCE_MAVERICK if maverick else COME_HOME_CHANCE):
		return
	go_home(sim, ship, day)
	var report := sim.send_report(day + sim.report_delay(state),
			"%s had no answer to its request and is going %s for repairs without orders." % [
			ship.name, sim.yard_name(ship.yard)], "hos", true)
	report.ship = ship
	report.went_home = true
	report.yard = ship.yard


# Aggressive squadrons and hunters go after any clan they share a system with.
func _seek_battle(sim: Simulation, raider: Raider, day: int) -> void:
	var place := raider.track.state_at(day)
	if place.is_jumping() or place.star == 0 or day - raider.fought < REGROUP_DAYS:
		return
	var frigates := defenders(sim, place.star, day)
	var best := 0
	for ship in frigates:
		var head := _head(sim, ship)
		if head.hunting or head.posture == Ship.Posture.AGGRESSIVE:
			var captain := sim.roster.captain_of(ship)
			best = maxi(best, captain.skills[Officer.Skill.TACTICS] if captain else 1)
	if best and not is_outmatched(raider, guard_strength(sim, place.star, day)) and _rng.next() < CATCH_CHANCE * (0.7 + 0.15 * best):
		_fight(sim, raider, frigates, day, true)


func _fight(sim: Simulation, raider: Raider, frigates: Array[Ship], day: int, pursuing: bool) -> Battle:
	var battle := Battle.new()
	battle.star = sim.stars[raider.track.state_at(day).star]
	battle.day = day
	battle.clan = raider
	battle.pursuing = pursuing
	for ship in frigates:
		battle.add_frigate(ship, sim.roster.captain_of(ship), false, drill(sim, ship, frigates, false, day))
		for mate in squadron(sim, ship):
			battle.leaders_before[mate.id] = mate.leader
	for corvette in sim.corvettes.guarding(battle.star.id, day):
		battle.add_corvette(corvette)
	for hull in raider.hulls:
		battle.add_raider(hull, raider.skill)
	var head: Ship = null if frigates.is_empty() else _head(sim, frigates[0])
	battle.posture = head.posture if head else Ship.Posture.DEFENSIVE
	battle.fight(_rng, Ship.WITHDRAW_LIMITS[head.withdraw if head else Ship.Withdraw.HALF])

	raider.hulls.clear()
	for unit in battle.units:
		if not unit.ours and not unit.destroyed:
			raider.hulls.append(unit.hull)
	raider.fought = day
	raider.beaten = battle.is_won()
	var delay := INF if not frigates.is_empty() else sim.courier_delay(battle.star.id, 0.0)
	for ship in frigates:
		delay = minf(delay, sim.report_delay(ship.track.state_at(day)))
	if raider.hulls.is_empty():
		raider.destroyed = true
		raider.track.legs.resize(raider.track.leg_index_at(day) + 1)
	elif battle.is_won():
		sim.send_raider(raider, day, -1, _rng)
	_apply_damage(sim, battle, day)
	for id: int in battle.leaders_before:
		battle.leaders_after[id] = sim.ships[id].leader
	battle.text = describe(sim, battle)
	var report := sim.send_report(day + delay, battle.text, "rep" if battle.is_won() else "hos", true, Alerts.Kind.BATTLE)
	report.effect = Simulation.Effect.BATTLE
	report.battle = battle
	sim.corvettes.fought(battle, report.arrives)
	sim.records.note_battle(sim, battle, report.arrives)
	return battle


func _apply_damage(sim: Simulation, battle: Battle, day: int) -> void:
	# Hunters who had to break off go home together rather than try again at once.
	var called_off := battle.pursuing and battle.outcome == Battle.Outcome.WITHDREW
	for unit in battle.ours():
		var ship := sim.ships[unit.ship]
		ship.hull = unit.hull
		ship.salvos = unit.salvos
		ship.drive_hit = not unit.drive_ok
		ship.pdc_hit = not unit.pdc_ok
		ship.system_work += Ship.SYSTEM_WORK * unit.lost_systems.size()
		if ship.captain < 0:
			ship.alone_since = day
		if unit.destroyed:
			ship.alive = false
			ship.arrival_pending = false
		else:
			var share := ship.hull / ship.full_hull()
			if share < MUST_REPAIR or called_off and share < 1.0:
				ship.damaged = true
				ship.asked = false
				unit.sent_home = true
			elif not ship.asked:
				# Captains also want a yard for knocked-out systems or empty magazines, unless
				# headquarters has already told them to carry on.
				if share < minf(ship.ask_again_below, asks_home_at(unit.captain)):
					unit.ask_reason = "with %d%% of the hull left" % roundi(share * 100.0)
				elif not ship.refused and ship.pdc_hit:
					unit.ask_reason = "with its point defense out"
				elif not ship.refused and ship.drive_hit:
					unit.ask_reason = "with its drive damaged"
				elif not ship.refused and ship.salvos == 0:
					unit.ask_reason = "to rearm, with no torpedoes left"
				if unit.ask_reason != "":
					ship.asked = true
					ship.asked_day = day
					unit.asks_home = true
	# Someone fit to fight takes over from a leader that is lost or has to go home. Failing
	# that, a survivor takes over from one that is lost.
	for unit in battle.ours():
		var ship := sim.ships[unit.ship]
		if ship.leader >= 0 or ship.alive and not ship.damaged:
			continue
		var mates := squadron(sim, ship).filter(func(s: Ship) -> bool: return s != ship)
		var fit := mates.filter(func(s: Ship) -> bool: return not s.damaged)
		if not fit.is_empty():
			_hand_over(sim, ship, fit[0])
		elif not ship.alive and not mates.is_empty():
			_hand_over(sim, ship, mates[0])
	for unit in battle.ours():
		var ship := sim.ships[unit.ship]
		if ship.alive and ship.damaged:
			sim.send_to_yard(ship, day)
			unit.yard = ship.yard
	Convoys.scatter(sim, battle, day)


## The share of its hull at which a ship's commander asks to come home. A first officer
## is unpredictable.
func asks_home_at(captain: Officer) -> float:
	if captain == null:
		return 0.25 + 0.5 * _rng.next()
	if captain.traits.has(Officer.Trait.BOLD) or captain.traits.has(Officer.Trait.GLORY_SEEKER):
		return ASK_HOME_BOLD
	if captain.traits.has(Officer.Trait.BY_THE_BOOK):
		return ASK_HOME_BY_THE_BOOK
	return ASK_HOME


## A ship turns for home to be repaired. If it led a squadron, a fit frigate takes over.
func go_home(sim: Simulation, ship: Ship, t: float) -> void:
	ship.damaged = true
	ship.asked = false
	if ship.leader < 0:
		var fit := squadron(sim, ship).filter(func(s: Ship) -> bool: return s != ship and not s.damaged)
		if not fit.is_empty():
			_hand_over(sim, ship, fit[0])
	sim.send_to_yard(ship, t)


## Headquarters tells a squadron's leader to go home: the next in line takes over.
func hand_over_known(sim: Simulation, ship: Ship) -> void:
	if ship.ordered_leader >= 0:
		return
	var fit := known_squadron(sim, ship).filter(func(s: Ship) -> bool: return s != ship and not s.damage_known)
	if not fit.is_empty():
		_hand_over_known(sim, ship, fit[0])


## A refused request costs the captain's goodwill.
static func refusal_hurts(captain: Officer) -> void:
	if captain:
		captain.feel(-REFUSAL_FEELING * (2.0 if captain.traits.has(Officer.Trait.BY_THE_BOOK) else 1.0))


func describe(sim: Simulation, battle: Battle) -> String:
	var mine := battle.our_side()
	var met := battle.raiders_met()
	var text := "BATTLE: %s met %s at %s on Day %d" % [
			names(mine), battle.enemy_text(), battle.star.full_name(), battle.day]
	var sunk := met - battle.raiders_left()
	match battle.outcome:
		Battle.Outcome.DESTROYED:
			text += " and destroyed them all." if battle.rival else " and destroyed the clan."
		Battle.Outcome.DROVE_OFF:
			text += " and drove them off%s." % (", destroying %d" % sunk if sunk else "")
		Battle.Outcome.WITHDREW:
			text += " and had to withdraw%s." % (" after destroying %d" % sunk if sunk else "")
		Battle.Outcome.LOST:
			text += " and %s beaten." % ("was" if mine.size() == 1 else "were")
	for unit in battle.ours(true):
		var fate := " under its first officer"
		if unit.captain:
			fate = ("; %s was rescued" if unit.captain_saved else " with %s") % unit.captain.titled_name()
		text += " %s was lost%s." % [unit.name, fate]
	for unit in battle.corvettes():
		if unit.destroyed:
			text += " The corvette %s was lost." % unit.name
	for unit in battle.ours():
		if unit.destroyed:
			continue
		if Battle.System.PDC in unit.lost_systems:
			text += " %s lost a point-defense mount." % unit.name
		if Battle.System.DRIVE in unit.lost_systems:
			text += " %s's drive was damaged." % unit.name
		if unit.salvos == 0 and unit.salvos_before > 0:
			text += " %s has used all its torpedoes." % unit.name
	for unit in mine:
		if unit.sent_home:
			text += " %s is going %s for repairs." % [unit.name, sim.yard_name(unit.yard)]
	for unit in mine:
		if unit.asks_home:
			text += " %s asks to bring %s home %s." % [
					unit.captain.titled_name() if unit.captain else "The first officer", unit.name,
					unit.ask_reason if unit.ask_reason.begins_with("to ") else "for repairs, " + unit.ask_reason]
	if battle.raiders_left() and battle.raiders_damaged():
		text += " %s that got away are badly damaged." % Rivals._capitalized(battle.enemy_name())
	return text + " What decided it: %s." % battle.reason


## For example "Resolute, Dauntless and Vigilant".
static func names(units: Array) -> String:
	var list := units.map(func(it: Variant) -> String: return it.name)
	if list.size() == 1:
		return list[0]
	return ", ".join(list.slice(0, -1)) + " and " + list[-1]


# ---------- Hunting ----------

# A hunter keeps to the jump limits, where raiders lurk. It follows a fresh trail if its
# captain can read it, and otherwise goes to the latest sighting it has been told about.
func _hunt(sim: Simulation, ship: Ship, day: int) -> void:
	var state := ship.track.state_at(day)
	if state.kind != Leg.Kind.STAY:
		return
	for raider in sim.raiders:
		var there := raider.track.state_at(day)
		if not raider.destroyed and not there.is_jumping() and there.star == state.star:
			return
	var arrived: float = ship.track.legs.back().t0
	if state.f >= 1.0 and day - arrived < SEARCH_DAYS:
		return
	var next := -1
	if state.f >= 1.0 and ship.searched.get(state.star, -1.0) < arrived:
		next = _read_trail(sim, ship, state.star, day)
		ship.searched[state.star] = float(day)
		# A captain won't follow a trail into a rival's space short of war.
		if next >= 0 and sim.crosses_rival(ship, state.star, next):
			next = -1
	if next < 0:
		next = _latest_sighting(sim, ship, state, day)
	if next >= 0:
		sim.replan(ship, day, next, 1.0)
		return
	if state.star == 0:
		return
	var latest := maxf(ship.hunting_since, arrived)
	for raider in sim.raiders:
		latest = maxf(latest, raider.known_day)
	if day - latest > PATIENCE:
		sim.replan(ship, day, 0)


# Where the clan that left here last went, or -1 if there is no trail or it can't be read.
func _read_trail(sim: Simulation, ship: Ship, star_id: int, day: int) -> int:
	var latest := float(day - TRAIL_DAYS)
	var next := -1
	for raider in sim.raiders:
		if raider.destroyed:
			continue
		for i in range(raider.track.leg_index_at(day), -1, -1):
			var leg := raider.track.legs[i]
			if leg.t0 <= latest:
				break
			if leg.kind == Leg.Kind.JUMP and leg.from_star == star_id:
				latest = leg.t0
				next = leg.to_star
				break
	var captain := sim.roster.captain_of(ship)
	var skill := captain.skills[Officer.Skill.EXPLORATION] if captain else 1
	return next if _rng.next() < 0.4 + 0.12 * skill else -1


# The newest sighting that word has reached the ship about and that it hasn't checked yet.
func _latest_sighting(sim: Simulation, ship: Ship, state: TrackState, day: int) -> int:
	var best := -1
	var best_day := -1
	for raider in sim.raiders:
		if (raider.is_known() and raider.known_day > best_day and raider.known_star != 0
				and raider.known_heard + sim.report_delay(state) <= day
				and raider.known_day > ship.searched.get(raider.known_star, -1.0)
				and not sim.find_route(state.star, raider.known_star).is_empty()
				and not sim.crosses_rival(ship, state.star, raider.known_star)):
			best = raider.known_star
			best_day = raider.known_day
	return best if best != state.star or state.f < 1.0 else -1


# A frigate that was separated from its squadron, usually for repairs, rejoins it.
func _catch_up(sim: Simulation, ship: Ship, day: int) -> void:
	var head := sim.ships[ship.leader]
	if not head.alive:
		ship.leader = -1
		return
	var state := ship.track.state_at(day)
	if state.kind != Leg.Kind.STAY or head.damaged or _together(head.track.state_at(day), state):
		return
	var last: Leg = head.track.legs.back()
	if last.star != state.star or absf(last.f0 - state.f) > 1e-6:
		sim.replan(ship, day, last.star, last.f0)


# ---------- News at headquarters ----------

func heard(sim: Simulation, battle: Battle, day: float) -> void:
	battle.heard = day
	battles.push_front(battle)
	if battles.size() > KEPT_BATTLES:
		battles.pop_back()
	if battle.rival:
		sim.rivals.heard_of_battle(sim, battle, day)
	elif battle.raiders_left() == 0:
		battle.clan.known_destroyed = true
		_clans_beaten.append(day)
		sim.government.clan_destroyed()
	else:
		battle.clan.sighted(battle.star.id, battle.day, day, battle.raiders_left(), battle.raiders_damaged())
	sim.readiness.heard_of_battle(sim, battle, day)
	for unit in battle.ours():
		var ship := sim.ships[unit.ship]
		ship.known_hull = maxf(1.0, unit.hull)
		ship.known_salvos = unit.salvos
		ship.known_drive_hit = not unit.drive_ok
		ship.known_pdc_hit = not unit.pdc_ok
		if unit.destroyed:
			ship.gone = true
			ship.gone_day = day
			_frigates_lost.append(day)
			_lost_to.append([day, battle.rival.id if battle.rival else -1])
			sim.roster.heard_of_battle_loss(sim, ship, unit, day)
		else:
			if unit.sent_home:
				ship.damage_known = true
				ship.request_known = false
				ship.ordered_star = unit.yard
			elif unit.asks_home:
				ship.request_known = true
			if unit.captain:
				sim.roster.tested_in_battle(unit.captain, battle.is_won())
	if not battle.ours(true).is_empty():
		sim.roster.mourn()
	_learn_new_leaders(sim, battle)
	for unit in battle.ours(true):
		sim.freight.release_convoy(sim, sim.ships[unit.ship])
		# Ship.leader stays, so that orders already on their way reach whoever took over.
		sim.ships[unit.ship].ordered_leader = -1


# Headquarters catches up with any change of leader, unless it has reorganized them since.
func _learn_new_leaders(sim: Simulation, battle: Battle) -> void:
	for id: int in battle.leaders_after:
		var ship := sim.ships[id]
		if battle.leaders_before[id] < 0 or battle.leaders_after[id] >= 0 or ship.gone:
			continue
		if ship.ordered_leader == battle.leaders_before[id]:
			_hand_over_known(sim, sim.ships[ship.ordered_leader], ship)


func clans_beaten(after: float, until: float) -> int:
	return _clans_beaten.filter(func(t: float) -> bool: return t > after and t <= until).size()


## Frigates headquarters heard were lost to a rival between two days.
func frigates_lost_to(rival_id: int, after: float, until: float) -> int:
	return _lost_to.filter(func(e: Array) -> bool: return e[1] == rival_id and e[0] > after and e[0] <= until).size()


func frigates_lost(after: float, until: float) -> int:
	return _frigates_lost.filter(func(t: float) -> bool: return t > after and t <= until).size()


## What to expect if these frigates met a number of raiders, as far as headquarters can
## tell: the chances of winning and of losing at least one frigate, from 0 to 1.
func forecast(sim: Simulation, ships: Array[Ship], raiders: int, rival: Rival = null) -> Vector2:
	var limit := Ship.WITHDRAW_LIMITS[ships[0].ordered_withdraw]
	var key := [raiders, limit, ships[0].ordered_posture]
	if rival:
		key.append(rival.name)
	for ship in ships:
		var captain := sim.roster.captain_of(ship)
		key.append_array([ship.id, ship.known_hull, ship.known_salvos, ship.known_drive_hit, ship.known_pdc_hit,
				drill(sim, ship, ships, true)])
		if captain:
			key.append_array([captain.id, captain.skills[Officer.Skill.TACTICS],
					captain.skills[Officer.Skill.LEADERSHIP], captain.traits_known, captain.rank])
	if _forecast_cache.has(key):
		return _forecast_cache[key]
	# A stream of its own, so that looking at a forecast never changes the game.
	var rng := SimRng.new(hash(key) & 0xffffff)
	var won := 0
	var lost := 0
	for i in FORECASTS:
		var battle := Battle.new()
		battle.rival = rival
		for ship in ships:
			battle.add_frigate(ship, sim.roster.captain_of(ship), true, drill(sim, ship, ships, true))
		for j in raiders:
			if rival:
				battle.add_warship(Battle.FRIGATE_HULL, 1 + rng.index(3))
			else:
				battle.add_raider(Battle.RAIDER_HULL, 1 + rng.index(3))
		battle.posture = ships[0].ordered_posture
		battle.fight(rng, limit, true)
		won += int(battle.is_won())
		lost += int(not battle.ours(true).is_empty())
	if _forecast_cache.size() > 200:
		_forecast_cache.clear()
	_forecast_cache[key] = Vector2(won, lost) / FORECASTS
	return _forecast_cache[key]
