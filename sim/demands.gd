class_name Demands
extends RefCounted
## What raiders want from the colonies. A clan that finds a colony with too weak a guard names its
## price, leaves, and says when it will be back: late enough for the news to reach Sol, for an answer
## to return, and sometimes for help. The Admiral can pay, refuse or bluff. Left without an answer
## they rob the colony and make camp there.

## Saved games hold these by number.
enum Goods { SUPPLIES, MATERIALS, IRIDIUM }
enum Answer { NONE, PAY, REFUSE, BLUFF, IGNORED }
enum State { MADE, CAMPED, SETTLED }
## What a colony has been told to do about raiders.
enum Standing { ASK, PAY, REFUSE }

const STANDING_NAMES: Array[String] = ["Ask me", "Pay them", "Refuse them"]

## Days the Admiral has to answer once a demand is heard.
const TIME_TO_ANSWER := 60.0
## Beyond this many days after they said, they aren't coming back.
const LATEST := 180.0
## A clan makes no more than one demand in this many days, and a colony gets no other for as long
## after one is settled.
const GAP := 365.0
## The clan leaves a colony that paid alone for this long, and one it believed for this long.
const PAID_DAYS := 365.0
const BLUFFED_DAYS := 180.0
## What the clan asks for: this share of a full load of supplies, or of a year's output, and as much
## again for each of its ships.
const SHARE := 0.1
## Each time anyone paid within this many days adds this much to the next demand, up to a limit.
const PAID_BEFORE := 0.5
const DEAREST := 3.0
const REMEMBERED := 730.0
## What paying does to the Hawks.
const HAWKS := -3.0
## What they take from a colony that refuses, or whose bluff they call.
const ROBBED := 0.5
const BLUFF_CALLED := 0.75
## A colony that was robbed makes this much of its usual output for so many days.
const WRECKED := 0.5
const WRECKED_DAYS := 90.0
## How likely they are to believe that the fleet is coming: at least this, and more by the frigates
## they have seen there. Less for each bluff called within REMEMBERED days.
const BLUFF := 0.2
const BLUFF_WATCHED := 0.6
const BLUFF_WORN := 0.2
const BLUFF_LEAST := 0.05
## A camp breaks up by itself after this long. It takes as much as a robbery every so many days.
const CAMP_DAYS := 365.0
const CAMP_TAKES := 90.0
## The share of what they took that is won back when they are driven from their camp.
const WON_BACK := 0.5

## Until there are this many colonies, or one has grown past an outpost, clans stay this small.
const ENOUGH_COLONIES := 3
const SMALL_CLAN := 2


class Demand:
	extends RefCounted
	var raider: Raider
	var colony: Colony
	var star := -1
	var goods := Goods.SUPPLIES
	## Days of supplies, or units of materials or iridium.
	var amount := 0.0
	## Their ships, as they were counted.
	var count := 0
	var made := 0.0
	var heard := 0.0
	## The last day for an answer, and when they come back for it.
	var deadline := 0.0
	var returns := 0.0
	var answer := Answer.NONE
	## When the answer reaches the colony.
	var arrives := INF
	var state := State.MADE
	## When they made camp, and when headquarters hears of that.
	var camped := INF
	var camp_heard := INF
	## Supplies, materials and iridium they took.
	var taken: Array[float] = [0.0, 0.0, 0.0]
	## When headquarters hears how it ended.
	var settled_heard := INF

	func goods_text() -> String:
		match goods:
			Goods.SUPPLIES:
				return "supplies for %d days" % roundi(amount)
			Goods.IRIDIUM:
				return "%.1f iridium" % amount
		return "%.1f materials" % amount

	func who() -> String:
		return "%d raider ship%s" % [count, "" if count == 1 else "s"]


var list: Array[Demand] = []
## The day until which a clan leaves a system alone, by "clan/system", and the day until which no clan
## makes a demand in a system.
var _safe := {}
var _quiet := {}
# The days colonies paid, and bluffs were called.
var _paid: Array[float] = []
var _called: Array[float] = []
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim:
		_rng = SimRng.new(sim.seed_value * 61 + 37)


# ---------- What others need to know ----------

## Whether a clan has promised to keep its hands off everything in a system.
func is_safe(raider: Raider, star: int, day: float) -> bool:
	return day < _safe.get(_promise(raider, star), -INF)


static func _promise(raider: Raider, star: int) -> String:
	return "%s/%d" % [raider.name, star]


## A clan that has named its price robs nobody there until it comes back for it.
func holds_off(raider: Raider, star: int, day: float) -> bool:
	return is_safe(raider, star, day) or list.any(func(d: Demand) -> bool:
		return d.raider == raider and d.star == star and d.state == State.MADE)


## Whether a clan has a demand to see to, or a camp.
func is_busy(raider: Raider) -> bool:
	return list.any(func(d: Demand) -> bool: return d.raider == raider and d.state != State.SETTLED)


func is_camped(star: int) -> bool:
	return list.any(func(d: Demand) -> bool: return d.star == star and d.state == State.CAMPED)


## The most ships a clan may have for now.
static func most_ships(sim: Simulation, otherwise: int) -> int:
	if sim.economy == null:
		return otherwise
	var colonies := sim.economy.colonies
	if colonies.size() >= ENOUGH_COLONIES or colonies.any(func(c: Colony) -> bool: return c.stage > Colony.Stage.OUTPOST):
		return otherwise
	return mini(otherwise, SMALL_CLAN)


# ---------- What headquarters knows ----------

## The demand headquarters knows of at a system, or null.
func known_at(sim: Simulation, star: int) -> Demand:
	for demand in list:
		if demand.star == star and demand.heard <= sim.now and demand.settled_heard > sim.now:
			return demand
	return null


## Whether headquarters has heard that they made camp.
static func known_camp(sim: Simulation, demand: Demand) -> bool:
	return demand.camp_heard <= sim.now


## Demands the Admiral can still answer.
func waiting(sim: Simulation) -> Array[Demand]:
	return list.filter(func(d: Demand) -> bool:
		if d.heard > sim.now or d.settled_heard <= sim.now:
			return false
		if known_camp(sim, d):
			return d.answer != Answer.PAY
		return d.answer == Answer.NONE and sim.now < d.deadline)


## The chance that they believe the fleet is coming.
func bluff_chance(sim: Simulation, demand: Demand) -> float:
	var called := _called.filter(func(day: float) -> bool: return sim.now - day < REMEMBERED).size()
	return maxf(BLUFF_LEAST, BLUFF + BLUFF_WATCHED * sim.watch.deters(demand.star, demand.count) - BLUFF_WORN * called)


# ---------- What the Admiral does ----------

## Answers a demand. Only paying helps once they have made camp.
func reply(sim: Simulation, demand: Demand, answer: Answer) -> void:
	if not waiting(sim).has(demand) or answer not in [Answer.PAY, Answer.REFUSE, Answer.BLUFF]:
		return
	if known_camp(sim, demand) and answer != Answer.PAY:
		return
	demand.answer = answer
	demand.arrives = sim.now + sim.courier_delay(demand.star, 0.0)
	match answer:
		Answer.PAY:
			sim.government.factions_feel({Councillor.Faction.HAWKS: HAWKS})
			sim.add_log(sim.now, "You tell %s to give the raiders what they want: %s." % [demand.colony.name, demand.goods_text()], "cmd")
		Answer.REFUSE:
			sim.add_log(sim.now, "You tell %s to give the raiders nothing." % demand.colony.name, "cmd")
		Answer.BLUFF:
			sim.add_log(sim.now, "You have the raiders at %s told that the fleet is on its way." % demand.colony.name, "cmd")


## Tells a colony what to do the next time raiders want something. The order goes by courier.
func set_standing(sim: Simulation, colony: Colony, standing: Standing) -> void:
	if colony.raid_orders_new == standing:
		return
	if sim.now >= colony.raid_orders_from:
		colony.raid_orders = colony.raid_orders_new
	colony.raid_orders_new = standing
	colony.raid_orders_from = sim.now + sim.courier_delay(colony.star.id, 0.0)
	sim.add_log(sim.now, "Courier dispatched: if raiders make demands, %s is to %s. Delivery expected about Day %d." % [
			colony.name, ["ask you", "pay", "refuse"][standing], roundi(colony.raid_orders_from)], "cmd")


static func _standing_at(colony: Colony, day: float) -> Standing:
	return (colony.raid_orders_new if day >= colony.raid_orders_from else colony.raid_orders) as Standing


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	for demand in list:
		if demand.state != State.SETTLED:
			_follow(sim, demand, day)
	for raider in sim.raiders:
		_look_around(sim, raider, day)


# A clan at a colony with too weak a guard names its price.
func _look_around(sim: Simulation, raider: Raider, day: int) -> void:
	if (raider.destroyed or raider.hulls.is_empty() or day - raider.demanded < GAP
			or day - raider.fought < Combat.REGROUP_DAYS or Combat.is_gathering(sim, raider) or is_busy(raider)):
		return
	var place := raider.track.state_at(day)
	if place.is_jumping():
		return
	var colony := sim.economy.colony_at(place.star)
	if (colony == null or not colony.is_known(day) or day < _quiet.get(place.star, -INF) or is_safe(raider, place.star, day)
			or Combat.is_deterred(sim, raider, place.star, day)
			or list.any(func(d: Demand) -> bool: return d.star == place.star and d.state != State.SETTLED)
			or sim.rivals and sim.rivals.blockades.at(place.star) or sim.uprisings and sim.uprisings.at(place.star)):
		return
	_demand(sim, raider, colony, day)


func _demand(sim: Simulation, raider: Raider, colony: Colony, day: int) -> void:
	var demand := Demand.new()
	demand.raider = raider
	demand.colony = colony
	demand.star = colony.star.id
	demand.count = sim.combat.count_raiders(raider)
	demand.made = day
	_name_price(sim, demand, day)
	var delay := sim.courier_delay(demand.star, 0.0)
	demand.heard = day + delay
	demand.deadline = demand.heard + TIME_TO_ANSWER
	demand.returns = demand.deadline + delay
	raider.demanded = day
	list.append(demand)
	var opening := "DEMAND: %s at %s on Day %d want %s." % [demand.who(), colony.name, day, demand.goods_text()]
	match _standing_at(colony, day):
		Standing.PAY:
			demand.answer = Answer.PAY
			_hand_over(sim, demand, day, opening + " The colony paid, as you ordered, and they are gone.")
			return
		Standing.REFUSE:
			demand.answer = Answer.REFUSE
			opening += " The colony refused, as you ordered."
	_send(sim, demand, day, opening + " They will be back about Day %d." % roundi(demand.returns)).kind = Alerts.Kind.DECISION
	sim.send_raider(raider, day, -1, _rng)


## How much more than usual they ask for now: 1 if nobody has paid lately.
func price(day: float) -> float:
	var paid := _paid.filter(func(d: float) -> bool: return day - d < REMEMBERED).size()
	return minf(DEAREST, 1.0 + PAID_BEFORE * paid)


func _name_price(sim: Simulation, demand: Demand, day: int) -> void:
	var colony := demand.colony
	var share := SHARE * (1 + demand.raider.hulls.size())
	share *= price(day)
	if colony.iridium >= 1.0:
		demand.goods = Goods.IRIDIUM
		demand.amount = colony.iridium * minf(1.0, share * 2.0)
	elif colony.stage < Colony.Stage.COLONY and colony.supplies >= sim.economy.full_supplies() * SHARE:
		demand.goods = Goods.SUPPLIES
		demand.amount = minf(colony.supplies, sim.economy.full_supplies() * share)
	else:
		demand.goods = Goods.MATERIALS
		demand.amount = maxf(0.1, colony.output * share)


func _follow(sim: Simulation, demand: Demand, day: int) -> void:
	var raider := demand.raider
	if not sim.economy.colonies.has(demand.colony):
		_settle(sim, demand, day)
		return
	if demand.state == State.CAMPED:
		_run_camp(sim, demand, day)
		return
	if raider.destroyed or raider.beaten and raider.fought > demand.made:
		# The battle report has told it all.
		_settle(sim, demand, day)
		return
	if demand.answer == Answer.NONE and day >= demand.deadline:
		demand.answer = Answer.IGNORED
	if day > demand.returns + LATEST:
		_send(sim, demand, day, "The raiders who made demands of %s never came back." % demand.colony.name, "rep", false)
		_settle(sim, demand, day)
		return
	var place := raider.track.state_at(day)
	if place.is_jumping():
		return
	if place.star != demand.star:
		if day >= demand.returns - sim.jumps(place.star, demand.star) * Simulation.JUMP_DAYS:
			sim.send_raider(raider, day, demand.star, _rng)
	elif day < demand.returns:
		if day >= demand.returns - 2.0 * Simulation.JUMP_DAYS:
			sim.hold_raider(raider, day, demand.returns + 2.0, _rng)
	else:
		_come_back(sim, demand, day)


# They are back for their answer.
func _come_back(sim: Simulation, demand: Demand, day: int) -> void:
	var raider := demand.raider
	var name := demand.colony.name
	if Combat.is_deterred(sim, raider, demand.star, day):
		_send(sim, demand, day, "Raiders came back to %s, saw the guard there and left with nothing." % name, "rep")
		_leave(sim, demand, day)
	elif demand.answer == Answer.PAY:
		_hand_over(sim, demand, day, "%s gave the raiders %s, and they are gone." % [name, demand.goods_text()])
	elif demand.answer == Answer.BLUFF and _rng.next() < bluff_chance(sim, demand):
		_send(sim, demand, day, "The raiders at %s believed that the fleet was coming, and left with nothing." % name, "rep")
		_safe[_promise(raider, demand.star)] = day + BLUFFED_DAYS
		_leave(sim, demand, day)
	elif sim.combat.protects(sim, raider, demand.star, day, name):
		_settle(sim, demand, day)
	elif not raider.destroyed:
		if demand.answer == Answer.BLUFF:
			_called.append(float(day))
		_rob(sim, demand, BLUFF_CALLED if demand.answer == Answer.BLUFF else ROBBED)
		var text := "RAID: raiders robbed %s on Day %d. They took %s, and it will make half of what it should until Day %d." % [
				name, day, _loot_text(demand.taken), roundi(day + WRECKED_DAYS)]
		if demand.answer == Answer.BLUFF:
			text = "They didn't believe you. " + text
		if demand.answer == Answer.IGNORED:
			_make_camp(sim, demand, day, text)
		else:
			_send(sim, demand, day, text)
			_leave(sim, demand, day)


# Gives them what they asked for.
func _hand_over(sim: Simulation, demand: Demand, day: int, text: String) -> void:
	var colony := demand.colony
	match demand.goods:
		Goods.SUPPLIES:
			colony.supplies = maxf(0.0, colony.supplies - demand.amount)
		Goods.MATERIALS:
			# What isn't there yet comes out of what it makes next.
			colony.owes += maxf(0.0, demand.amount - colony.stock)
			colony.stock = maxf(0.0, colony.stock - demand.amount)
		Goods.IRIDIUM:
			colony.iridium = maxf(0.0, colony.iridium - demand.amount)
	_paid.append(float(day))
	sim.combat.plundered(sim, demand.raider)
	var report := _send(sim, demand, day, text)
	if demand.arrives == INF:
		# On standing orders: the Hawks hear of it with everyone else.
		report.then(sim.government.heard_feelings.bind({Councillor.Faction.HAWKS: HAWKS}))
	_safe[_promise(demand.raider, demand.star)] = day + PAID_DAYS
	_leave(sim, demand, day)


func _rob(sim: Simulation, demand: Demand, share: float) -> void:
	var colony := demand.colony
	demand.taken[0] += colony.supplies * share
	demand.taken[1] += colony.stock * share
	demand.taken[2] += colony.iridium * share
	colony.supplies *= 1.0 - share
	colony.stock *= 1.0 - share
	colony.iridium *= 1.0 - share
	colony.wrecked_until = sim.economy.today() + WRECKED_DAYS
	sim.combat.plundered(sim, demand.raider)


static func _loot_text(taken: Array[float]) -> String:
	var parts: Array[String] = []
	if taken[0] >= 1.0:
		parts.append("supplies for %d days" % roundi(taken[0]))
	if taken[1] >= 0.05:
		parts.append("%.1f materials" % taken[1])
	if taken[2] >= 0.05:
		parts.append("%.1f iridium" % taken[2])
	return " and ".join(parts) if not parts.is_empty() else "what little there was"


# ---------- Camps ----------

func _make_camp(sim: Simulation, demand: Demand, day: int, text: String) -> void:
	demand.state = State.CAMPED
	demand.camped = day
	demand.camp_heard = day + sim.courier_delay(demand.star, 0.0)
	_send(sim, demand, day, text + " Nobody answered them, and they have made camp there.")
	sim.hold_raider(demand.raider, day, day + 15.0, _rng)


func _run_camp(sim: Simulation, demand: Demand, day: int) -> void:
	var raider := demand.raider
	var place := raider.track.state_at(day)
	if raider.destroyed or place.is_jumping() or place.star != demand.star:
		demand.colony.supplies += demand.taken[0] * WON_BACK
		demand.colony.stock += demand.taken[1] * WON_BACK
		demand.colony.iridium += demand.taken[2] * WON_BACK
		_send(sim, demand, day, "The raiders' camp at %s is gone. The colony got back half of what they took." % demand.colony.name, "rep")
		_settle(sim, demand, day)
	elif demand.answer == Answer.PAY and day >= demand.arrives:
		_hand_over(sim, demand, day, "%s gave the raiders %s. They have broken camp and left." % [demand.colony.name, demand.goods_text()])
	elif day >= demand.camped + CAMP_DAYS:
		_send(sim, demand, day, "The raiders have left their camp at %s, with everything they took." % demand.colony.name, "rep")
		_leave(sim, demand, day)
	else:
		if fmod(day - demand.camped, CAMP_TAKES) == 0.0 and day > demand.camped:
			_rob(sim, demand, ROBBED)
		if not Combat.is_deterred(sim, raider, demand.star, day) and int(day - demand.camped) % 5 == 0:
			sim.hold_raider(raider, day, day + 15.0, _rng)


# ---------- Ending ----------

func _leave(sim: Simulation, demand: Demand, day: int) -> void:
	_settle(sim, demand, day)
	sim.send_raider(demand.raider, day, -1, _rng)


func _settle(sim: Simulation, demand: Demand, day: int) -> void:
	demand.state = State.SETTLED
	demand.settled_heard = day + sim.courier_delay(demand.star, 0.0)
	_quiet[demand.star] = day + GAP


# News from the colony, which saw the clan there.
func _send(sim: Simulation, demand: Demand, day: int, text: String, type := "hos", seen := true) -> Simulation.Report:
	var report := sim.send_report(day + sim.courier_delay(demand.star, 0.0), text, type, true, Alerts.Kind.RAID)
	if text.contains("RAID:"):
		report.then(sim.news.heard_headline.bind(sim, "raid", demand.star))
	if seen and not demand.raider.destroyed:
		report.effect = Simulation.Effect.RAIDER_SIGHTED
		report.raider = demand.raider
		report.star = demand.star
		report.day = day
		report.count = demand.count
		report.raider_damaged = demand.raider.is_damaged()
	return report
