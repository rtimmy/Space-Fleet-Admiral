class_name Economy
extends RefCounted
## The civilian economy: what the home world needs, what the colonies send, and
## the budget the fleet gets as a result. The player never manages this directly.
##
## Materials and money are in abstract units. The numbers here are starting points
## for playtesting.

enum Condition { CRISIS, SHORTAGES, STRAINED, STABLE, THRIVING }

const CONDITION_NAMES: Array[String] = ["Crisis", "Shortages", "Strained", "Stable", "Thriving"]
## Home is in this condition when its worst-met need is at least this well met.
const CONDITION_LEVELS: Array[float] = [0.0, 0.6, 0.8, 0.95, 1.15]
const BUDGET_SHARE: Array[float] = [0.65, 0.8, 1.0, 1.0, 1.2]
const YEAR := 365

## Cost to build, yearly upkeep, days to build and crew, not counting settlers.
const SHIP_TYPES := {
	"survey": {"cost": 3.0, "upkeep": 1.0, "days": 60, "crew": 12},
	"cargo": {"cost": 4.0, "upkeep": 1.0, "days": 90, "crew": 8},
	"frigate": {"cost": 6.0, "upkeep": 2.0, "days": 120, "crew": 40},
	"colony": {"cost": 8.0, "upkeep": 1.0, "days": 150, "crew": 30},
	"envoy": {"cost": 3.0, "upkeep": 1.0, "days": 60, "crew": 10},
	"transport": {"cost": 6.0, "upkeep": 2.0, "days": 120, "crew": 620},
	"tanker": {"cost": 5.0, "upkeep": 1.0, "days": 90, "crew": 12},
}
const SHIP_NAMES := {
	"survey": ["Sandpiper", "Heron", "Petrel", "Swift", "Plover", "Tern"],
	"cargo": ["Ceres", "Vesta", "Pallas", "Hestia", "Iris", "Flora", "Hygiea", "Davida"],
	"frigate": ["Steadfast", "Vigilant", "Dauntless", "Intrepid", "Valiant", "Constant"],
	"colony": ["Perseverance", "New Dawn", "Far Harbor", "Prospect", "Endeavour", "Good Hope"],
	"envoy": ["Concord", "Amity", "Parley", "Accord", "Covenant"],
	"transport": ["Bastion", "Rampart", "Citadel", "Bulwark", "Redoubt", "Garrison"],
	"tanker": ["Cascade", "Wellspring", "Oasis", "Reservoir", "Aquifer", "Fountain"],
}
## What settlers call a world that has only a catalog number, once it outgrows an outpost.
const COLONY_NAMES: Array[String] = [
	"Anchorage", "Arden", "Bellwether", "Brightwater", "Calder", "Candlewick", "Carrow", "Clearwater",
	"Coldharbor", "Dunmore", "Eastmark", "Eventide", "Fallow", "Firstlight", "Foundry", "Galen's Rest",
	"Harrow", "Hearthstone", "Highfield", "Holloway", "Isolde", "Juniper", "Kestrel's Rest", "Landfall",
	"Larkspur", "Longwatch", "Marisol", "Millrace", "Northmoor", "Oakhurst", "Palisade", "Quarry Hill",
	"Ravenna", "Rookery", "Saltmarsh", "Solace", "Sorrel", "Starling", "Summerland", "Tamsin's Landing",
	"Thistledown", "Umber", "Verity", "Westering", "Whitecap", "Wintergreen", "Yarrow", "Zenith",
]
const REACTIVATION_COST := 1.0
## A full repair costs this share of a ship's price, and takes this share of the time it took to build.
const REPAIR_COST_SHARE := 0.3
const REPAIR_TIME_SHARE := 1.0 / 3.0
## How fast the yard works on repairs, by home's condition.
const YARD_SPEED: Array[float] = [0.4, 0.55, 0.75, 1.0, 1.0]
## How fast a colony's orbital repair yard works, whatever home's condition.
const FIELD_YARD_SPEED := 0.6
## A forward shipyard at a Colony-stage world: what it costs (paid from the building funds until
## MILCON exists), how long it takes, its upkeep, and how fast it builds next to Sol. It builds
## only these kinds of ship, and repairs at Sol's full speed whatever home's condition.
const SHIPYARD_COST := 12.0
const SHIPYARD_DAYS := 365
const SHIPYARD_UPKEEP := 1.0
const FORWARD_BUILD_SPEED := 0.75
const FORWARD_ROLES: Array[String] = ["frigate", "cargo", "envoy"]
const SHIPYARD_REPAIR_SPEED := 1.0
## When a shipyard opens: the Industrialists like one at a world with exotic resources, and the
## Doves dislike one this near a rival's space, where the rival is stirred as by an incursion.
const SHIPYARD_INDUSTRIALISTS := 3.0
const SHIPYARD_DOVES := -2.0
const SHIPYARD_PROVOKES := 3
## A raid by a rival's warships stops all work at a shipyard for this many days, and takes this
## share of the hull off any ship docked there, down to a floor.
const RAID_CLOSES_DAYS := 90
const RAID_DAMAGE := 0.3
const RAID_HULL_FLOOR := 0.1
## What a frigate's torpedo salvo costs to replace.
const SALVO_COST := 0.05
const MINIMUM_BUDGET := 6.0
## The budget is split among priorities by the Admiral's annual readiness request, as
## the council amends it. MILCON and R&D join when yards are built and the tech tree arrives.
enum Priority { OM, PERSONNEL, PROCUREMENT }
const PRIORITY_NAMES: Array[String] = ["O&M", "Personnel", "Procurement"]
const PRIORITY_AIMS: Array[String] = [
	"Upkeep first, then repairs and torpedoes",
	"Recruits and their quality, officers' courses and patience ashore",
	"New ships",
]
## Shares move in steps of this many percent.
const SPLIT_STEP := 5
## The budget pays the fleet's people too. At the usual Personnel share of 20% the rest
## is the era's budget below.
const PAY_SCALE := 1.25

## Per era: yearly budget without the fleet's pay, enough for two or three new ships a year while the
## fleet is small and fewer as its upkeep grows; yearly growth of home's needs, millions more people who
## want to settle each year, days of supplies a
## cargo transport brings, and how much a cargo transport carries.
const ERA_NUMBERS := {
	"Early": {"budget": 20.0, "growth": 0.03, "settlers": 0.3, "supplies": 1100.0, "cargo": 12.0},
	"Middle": {"budget": 22.0, "growth": 0.05, "settlers": 0.4, "supplies": 600.0, "cargo": 9.0},
	"Late": {"budget": 23.0, "growth": 0.07, "settlers": 0.5, "supplies": 200.0, "cargo": 5.0},
}
## Materials the home system produces itself, and what it needs in year 1.
const HOME_PRODUCTION := 23.0
const HOME_NEEDS := 20.0
## Room for settlers, in millions, that home has itself.
const HOME_ROOM := 5.0
## Home has room to spare for the first years, giving time to found colonies.
const ROOM_GRACE_YEARS := 2.5

## By colony stage.
const STAGE_OUTPUT: Array[float] = [0.25, 0.6, 1.0, 1.5]
const STAGE_REVENUE: Array[float] = [0.0, 1.5, 4.0, 9.0]
## Share of a world's capacity that is open to settlers.
const STAGE_ROOM: Array[float] = [0.0, 0.1, 0.5, 1.0]
## How well a colony gets by without supply ships.
const STAGE_SELF_RELIANCE: Array[float] = [0.0, 0.4, 1.0, 1.0]
const TIER_VALUE := {"common": 1.0, "strategic": 1.5, "exotic": 2.5}
const WORLD_GROWTH := {"good": 1.0, "marginal": 0.65, "none": 0.5}
const GROWTH_PER_YEAR := 0.75

## Jumps from a hub (home or a Colony-stage world) before a holding is overstretched.
const REACH := 3
const RAID_CHANCE := 0.12
## How much likelier raiders are to go where there is fuel or iridium to take.
const FUEL_DRAW := 2.0
## Another raider clan turns up for every so many materials the colonies produce a year.
const OUTPUT_PER_RAIDER := 12.0
const MAX_RAIDERS := 6
## Chance a day that raiders slip away from a system with enough frigates to stop them.
const SLIP_AWAY_CHANCE := 0.12
## No new clan turns up for this long after one has been destroyed.
const QUIET_DAYS := 365


class Construction:
	var role: String
	var ship_name: String
	var ready_day: int
	## Where it is being built: Sol, or a forward shipyard.
	var yard := 0
	## How long it takes to build.
	var days := 1
	## Days lost to a raid that headquarters has not heard of. ready_day is what it expects.
	var unheard := 0

	## Share of the work done, 0 to 1.
	func progress(now: float) -> float:
		return clampf(1.0 - (ready_day - now) / days, 0.0, 1.0)

	## For example "42 days".
	func time_left(now: float) -> String:
		var days := maxi(1, ceili(ready_day - now))
		return "1 day" if days == 1 else "%d days" % days


var condition := Condition.STABLE
## Whether colonies draw new raider clans. Tests of supply and convoys turn it off.
var draws_raiders := true
## The state's regime, which changes what ships cost and how colonies do: see RegimeRules.
var regime := Government.Regime.REPUBLIC
var colonies: Array[Colony] = []
var construction: Array[Construction] = []

## This year's budget and upkeep, and what is left to build with.
var budget := 0.0
var upkeep := 0.0
var funds := 0.0
## Upkeep the budget couldn't cover. The player has to choose how to deal with it.
var shortfall := 0.0
## This year's split of the budget, in percent by Priority, as the council enacted it.
var split: Array[int] = [40, 20, 40]
## The Admiral's request for next year. Starts each year as this year's split.
var request: Array[int] = [40, 20, 40]
## What is left of the O&M money this year, for repairs, torpedoes and reactivations.
## What is left to build with is funds: the Procurement money and the savings.
var om_funds := 0.0
## Advance from the council, taken out of next year's budget.
var owed := 0.0

## Where each year's money came from and went, oldest first. The last is this year.
var ledger: Array[Year] = []
## Ships the Admiral plans to build, the earliest first.
var plans: Array[Plan] = []

## Materials brought home since the start.
var total_delivered := 0.0
## Money spent on repairs since the start.
var spent_on_repairs := 0.0

## Jumps from each star to the nearest hub.
var hub_jumps: PackedInt64Array

var _numbers: Dictionary
var _rng: SimRng
# Names have their own, so that choosing one changes nothing else.
var _name_rng: SimRng
# Colony names not yet taken, and how many times the list has been used up.
var _names_left: Array[String] = []
var _name_rounds := 0
## Day and amount of each delivery to the home world.
var _deliveries: Array[Vector2] = []
# Materials that changed hands under a treaty: ours to them if negative.
var _traded: Array[Vector2] = []
# When news of each robbery reaches headquarters.
var _raid_news: Array[float] = []
# When news of the last robbery reaches headquarters.
var _last_raid_news := INF
var _last_raid_colony := ""
var _ships_named := {}


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_numbers = ERA_NUMBERS[sim.era.name]
	_rng = SimRng.new(sim.seed_value * 13 + 5)
	_name_rng = SimRng.new(sim.seed_value * 61 + 41)
	hub_jumps = sim.hops
	budget = _numbers.budget * PAY_SCALE
	upkeep = total_upkeep(sim)


## The first year, with the split the council prefers.
func open_first_year(sim: Simulation, first_split: Array[int]) -> void:
	split = first_split.duplicate()
	request = split.duplicate()
	_fill_pots(0.0)
	_open_ledger(sim, 1, 0.0, 0.0, 0.0, split)


## One year of the fleet's money. What came in always equals what went out and what is
## left, less any upkeep still unpaid:
## carried + budget + grants + covered
##     = upkeep + personnel + ships + repairs + other + intelligence + om_left + left - unpaid.
class Year:
	var year: int
	## True for a year that hasn't started: only budget and upkeep are filled in.
	var projected := false
	## The council's budget for the year, after any advance was taken out of it.
	var budget := 0.0
	## Advances from last year taken out of the budget.
	var repaid := 0.0
	## Savings from last year that the fleet kept, and those over the limit it had to give back.
	var carried := 0.0
	var lapsed := 0.0
	## Upkeep by kind: a ship role, or "holding" for colonies held.
	var upkeep := {}
	## Money spent on new ships, by role.
	var ships := {}
	## Repairs and torpedoes.
	var repairs := 0.0
	## Bringing laid-up ships back into service.
	var other := 0.0
	## Forward shipyards begun.
	var shipyards := 0.0
	## Corvettes begun.
	var corvettes := 0.0
	## Fuel depots begun.
	var depots := 0.0
	## Agents abroad, paid out of the money to build with.
	var intelligence := 0.0
	## The council's threat supplement, split like the budget.
	var supplement := 0.0
	## Granted on readiness reports, and the shortfall the council covered.
	var grants := 0.0
	var covered := 0.0
	## The split of the budget, and what the Admiral asked for, in percent by Priority.
	var split: Array[int] = []
	var asked: Array[int] = []
	## The Personnel share of the budget: paid out at the start of the year.
	var personnel := 0.0
	## Left at the end of the year: to build with, and of the O&M money. While the year
	## runs, see Economy.funds and Economy.om_funds.
	var left := 0.0
	var om_left := 0.0
	## Ships in service by role at the end of the year, as headquarters knows. While the
	## year runs, see Economy.fleet_by_role.
	var fleet := {}

	func total_upkeep() -> float:
		var total := 0.0
		for value: float in upkeep.values():
			total += value
		return total

	func total_ships() -> float:
		var total := 0.0
		for value: float in ships.values():
			total += value
		return total

	## Everything the fleet had to spend.
	func money_in() -> float:
		return carried + budget + supplement + grants + covered

	## Everything spent: upkeep, pay, ships, repairs and torpedoes, and the rest.
	func spent() -> float:
		return total_upkeep() + personnel + total_ships() + repairs + other + shipyards + depots + corvettes + intelligence


## A ship the Admiral plans to build. It is ordered on its day, or as soon after as
## there is money for it.
class Plan:
	var role: String
	var day: int
	## The Admiral has been told it is waiting for money.
	var waiting := false


## Kinds of upkeep, in the order they are shown.
const UPKEEP_KINDS: Array[String] = ["frigate", "cargo", "survey", "colony", "holding", "envoy", "transport", "tanker", "depot", "corvette"]
## Ordering an envoy ship: Hawks see upkeep doing nothing, Doves a fleet that takes diplomacy seriously.
const ENVOY_SHIP_FEELINGS := {Councillor.Faction.HAWKS: -2.0, Councillor.Faction.DOVES: 2.0}


func this_year() -> Year:
	return ledger.back()


## Upkeep by kind for the fleet in service now, with ships being built when with_orders.
func upkeep_by_kind(sim: Simulation, with_orders: bool) -> Dictionary:
	var result := {}
	for kind in UPKEEP_KINDS:
		result[kind] = 0.0
	for ship in sim.ships:
		if ship.alive and not ship.laid_up and not ship.reserve:
			result[ship.role] += SHIP_TYPES[ship.role].upkeep
	if with_orders:
		for order in construction:
			result[order.role] += SHIP_TYPES[order.role].upkeep
	for colony in known_colonies(sim.now):
		result["holding"] += holding_upkeep(colony)
	if sim.depots:
		result["depot"] = sim.depots.upkeep(sim)
	if sim.corvettes:
		result["corvette"] = sim.corvettes.upkeep(sim, with_orders)
	return result


## Ships in service by role, as headquarters knows, with ships being built when with_orders.
func fleet_by_role(sim: Simulation, with_orders: bool) -> Dictionary:
	var result := {}
	for role in SHIP_TYPES:
		result[role] = 0
	for ship in sim.ships:
		if not ship.gone and not ship.laid_up:
			result[ship.role] += 1
	if with_orders:
		for order in construction:
			result[order.role] += 1
	return result


## Budget and upkeep for the years ahead, if the ships being built join the fleet, the
## colonies pay what they pay now, and home keeps moving toward the condition it is
## heading for, one step a year. Next year's budget also repays any advance, and minds the latest poll.
func projection(sim: Simulation, years: int) -> Array[Year]:
	var result: Array[Year] = []
	var ahead := condition_ahead(sim.now)
	var heading := condition
	var revenue := 0.0
	for colony in known_colonies(sim.now):
		var known := colony.last_known(sim.now)
		revenue += STAGE_REVENUE[known.stage] * (1.0 - known.unrest / 100.0) * RegimeRules.COLONY_REVENUE[regime] * colony.revenue_share
	revenue += sim.lost_colonies.revenue() * RegimeRules.COLONY_REVENUE[regime]
	var kinds := upkeep_by_kind(sim, true)
	var fleet := fleet_by_role(sim, true)
	for i in years:
		heading = (heading + signi(ahead - heading)) as Condition
		var year := Year.new()
		year.year = this_year().year + i + 1
		year.projected = true
		var start := (year.year - 1) * YEAR
		var from_sol: float = _numbers.budget * PAY_SCALE * BUDGET_SHARE[heading]
		# Opinion changes too much to count on for longer.
		if i == 0:
			from_sol *= 1.0 + sim.opinion.budget_share(sim)
		var gross := from_sol + revenue + sim.open_war.payments(sim, start)
		year.budget = maxf(MINIMUM_BUDGET, gross - (owed + shortfall if i == 0 else 0.0))
		year.repaid = maxf(0.0, gross - year.budget)
		year.upkeep = kinds.duplicate()
		year.fleet = fleet.duplicate()
		year.split = request.duplicate()
		year.asked = request.duplicate()
		year.personnel = year.budget * request[Priority.PERSONNEL] / 100.0
		year.intelligence = sim.intel.asked_cost(sim, year.budget) if sim.intel else 0.0
		for role in SHIP_TYPES:
			year.ships[role] = 0.0
		# Planned ships count once they would be ready, and cost money the year they are ordered.
		for plan in plans:
			if plan.day + build_days(plan.role) <= start:
				year.upkeep[plan.role] += SHIP_TYPES[plan.role].upkeep
				year.fleet[plan.role] += 1
			if plan.day >= start and plan.day < start + YEAR:
				year.ships[plan.role] += cost(plan.role)
		result.append(year)
	return result


# ---------- Planned builds ----------

func plan_build(sim: Simulation, role: String, day: float) -> Plan:
	var plan := Plan.new()
	plan.role = role
	plan.day = maxi(ceili(sim.now), roundi(day))
	plans.append(plan)
	_sort_plans()
	return plan


## Moves a plan to another day, never before today.
func move_plan(sim: Simulation, plan: Plan, day: float) -> void:
	plan.day = maxi(ceili(sim.now), roundi(day))
	plan.waiting = false
	_sort_plans()


## Money planned for new ships later this year, by role.
func planned_this_year() -> Dictionary:
	var result := {}
	for role in SHIP_TYPES:
		result[role] = 0.0
	for plan in plans:
		if plan.day < this_year().year * YEAR:
			result[plan.role] += cost(plan.role)
	return result


func cancel_plan(plan: Plan) -> void:
	plans.erase(plan)


func _sort_plans() -> void:
	plans.sort_custom(func(a: Plan, b: Plan) -> bool: return a.day < b.day)


## How short of money each plan would be on its day, as far as the staff can see: 0 if
## there will be enough. A plan in a year beyond the projection is left out.
func plan_gaps(sim: Simulation, years: int) -> Dictionary:
	var result := {}
	var ahead := projection(sim, years)
	var money := 0.0 if shortfall > 0.0 else funds
	var om_left := om_funds
	var waiting: Array[Plan] = []
	for i in years + 1:
		var finish := (this_year().year + i) * YEAR
		if i > 0:
			# Next year's money to build with: its Procurement share and the savings, less
			# any upkeep the O&M share doesn't cover. Assumes O&M money is not all spent.
			var year := ahead[i - 1]
			var savings := minf(maxf(money, 0.0) + om_left, year.budget)
			var om := year.budget * year.split[Priority.OM] / 100.0 - year.total_upkeep()
			om_left = maxf(om, 0.0)
			money = year.budget * year.split[Priority.PROCUREMENT] / 100.0 + savings + minf(om, 0.0) - year.intelligence
		var due: Array[Plan] = waiting.duplicate()
		due.append_array(plans.filter(func(p: Plan) -> bool:
			return p.day < finish and p.day >= finish - YEAR or i == 0 and p.day < finish))
		waiting.clear()
		for plan in due:
			var cost: float = cost(plan.role)
			if money >= cost:
				money -= cost
				if not result.has(plan):
					result[plan] = 0.0
			else:
				if not result.has(plan):
					result[plan] = cost - maxf(money, 0.0)
				waiting.append(plan)
	return result


# Orders each plan whose day has come, if there is money; otherwise tells the Admiral once.
func _order_plans(sim: Simulation, day: int) -> void:
	for plan: Plan in plans.duplicate():
		if plan.day > day:
			break
		if can_build(plan.role):
			plans.erase(plan)
			sim.add_log(day, "As planned, the yard at Sol starts a new %s." % Ship.type_name(plan.role), "cmd")
			build(sim, plan.role, day)
		elif not plan.waiting:
			plan.waiting = true
			sim.send_report(day, "A planned %s can't be started: %s. It waits until there is money." % [Ship.type_name(plan.role),
					"upkeep is unpaid" if shortfall > 0.0 else "%.1f left of the %.1f it costs" % [
					funds, cost(plan.role)]], "hos", false)


func _open_ledger(sim: Simulation, number: int, carried: float, lapsed: float, repaid: float,
		asked: Array[int]) -> void:
	var year := Year.new()
	year.year = number
	year.budget = budget
	year.repaid = repaid
	year.upkeep = upkeep_by_kind(sim, false)
	for role in SHIP_TYPES:
		year.ships[role] = 0.0
	year.split = split.duplicate()
	year.asked = asked.duplicate()
	year.personnel = budget * split[Priority.PERSONNEL] / 100.0
	year.carried = carried
	year.lapsed = lapsed
	ledger.append(year)


# Splits the budget into pots. Upkeep comes out of O&M first, then out of the savings and
# the Procurement money; what is still unpaid is a shortfall. The savings join the money
# to build with.
func _fill_pots(savings: float) -> void:
	var om := budget * split[Priority.OM] / 100.0 - upkeep
	funds = budget * split[Priority.PROCUREMENT] / 100.0 + savings + minf(om, 0.0)
	om_funds = maxf(om, 0.0)
	shortfall = 0.0
	if funds < 0.0:
		shortfall = -funds
		funds = 0.0


## The smallest O&M share, in steps, that pays a year's upkeep out of a budget and keeps
## one step more for repairs and torpedoes.
static func om_floor(year_budget: float, year_upkeep: float) -> int:
	if year_budget <= 0.0:
		return 100
	return mini(100, (ceili(year_upkeep / year_budget * 100.0 / SPLIT_STEP - 1e-6) + 1) * SPLIT_STEP)


## Splits this year's budget the way the council enacted it. The pots grow or shrink by
## the change in their shares; money already spent stays spent, and a pot spent past its
## new share is made up from the other, then counts as unpaid.
func enact(sim: Simulation, enacted: Array[int], asked: Array[int]) -> void:
	var year := this_year()
	om_funds += budget * (enacted[Priority.OM] - split[Priority.OM]) / 100.0
	funds += budget * (enacted[Priority.PROCUREMENT] - split[Priority.PROCUREMENT]) / 100.0
	year.personnel += budget * (enacted[Priority.PERSONNEL] - split[Priority.PERSONNEL]) / 100.0
	var before := split[Priority.PERSONNEL]
	split = enacted.duplicate()
	request = enacted.duplicate()
	year.split = enacted.duplicate()
	year.asked = asked.duplicate()
	if om_funds < 0.0:
		funds += om_funds
		om_funds = 0.0
	if funds < 0.0:
		shortfall -= funds
		funds = 0.0
	sim.roster.personnel_changed(before, split[Priority.PERSONNEL])


## Sets a share of next year's request, keeping the total at 100: the difference is taken
## from or given to the other shares, Procurement first, then Personnel, then O&M.
## O&M is never set, or drawn on, below the floor.
func set_request(priority: Priority, share: int, floor := 0) -> void:
	share = roundi(share / float(SPLIT_STEP)) * SPLIT_STEP
	share = clampi(share, floor, 100) if priority == Priority.OM else clampi(share, 0, 100 - floor)
	var change := share - request[priority]
	request[priority] = share
	for other in [Priority.PROCUREMENT, Priority.PERSONNEL, Priority.OM]:
		if other == priority or change == 0:
			continue
		var take := clampi(change, request[other] - 100, maxi(0, request[other] - (floor if other == Priority.OM else 0)))
		request[other] -= take
		change -= take


# ---------- What home needs ----------

func materials_needed(day: float) -> float:
	return HOME_NEEDS * (1.0 + _numbers.growth) ** (day / YEAR)


## Materials per year reaching home from the colonies, averaged over two years
## because cargo transports arrive in lumps.
func materials_delivered(day: float) -> float:
	var total := 0.0
	for delivery: Vector2 in _deliveries + _traded:
		if delivery.x > day - YEAR * 2:
			total += delivery.y
	return total / 2.0


## 1 means the need is exactly met.
func materials_ratio(day: float) -> float:
	return (HOME_PRODUCTION + materials_delivered(day)) / materials_needed(day)


func room_ratio(day: float) -> float:
	var room := HOME_ROOM
	for colony in known_colonies(day):
		room += colony.body.capacity * STAGE_ROOM[colony.last_known(day).stage]
	return room / (HOME_ROOM + _numbers.settlers * maxf(0.0, day / YEAR - ROOM_GRACE_YEARS))


## The condition home is heading toward.
func condition_ahead(day: float) -> Condition:
	var worst := minf(materials_ratio(day), room_ratio(day))
	for level in range(Condition.THRIVING, Condition.CRISIS, -1):
		if worst >= CONDITION_LEVELS[level]:
			return level as Condition
	return Condition.CRISIS


## The main reason for home's condition, in a few words.
func condition_reason(day: float) -> String:
	var materials := materials_ratio(day)
	var room := room_ratio(day)
	if minf(materials, room) >= CONDITION_LEVELS[Condition.STABLE]:
		return "Needs are met."
	if room < materials:
		return "Overcrowding: settlers are waiting for livable worlds."
	if day >= _last_raid_news and day - _last_raid_news < YEAR:
		return "Materials are short; raiders took a shipment from %s." % _last_raid_colony
	return "Materials are short: home gets %d%% of what it needs." % floori(materials * 100.0)


# ---------- The fleet budget ----------

func total_upkeep(sim: Simulation) -> float:
	var total := 0.0
	for ship in sim.ships:
		if ship.alive and not ship.laid_up and not ship.reserve:
			total += SHIP_TYPES[ship.role].upkeep
	for colony in known_colonies(sim.now):
		total += holding_upkeep(colony)
	return total + (sim.depots.upkeep(sim) if sim.depots else 0.0) + (sim.corvettes.upkeep(sim) if sim.corvettes else 0.0)


## Upkeep once everything now being built is in service.
func upkeep_ahead(sim: Simulation) -> float:
	var total := total_upkeep(sim)
	for order in construction:
		total += SHIP_TYPES[order.role].upkeep
	if sim.corvettes:
		total += sim.corvettes.upkeep(sim, true) - sim.corvettes.upkeep(sim)
	return total


## What it costs the fleet to hold a colony. Rises with distance from a hub, and
## steeply once it is out of reach.
func holding_upkeep(colony: Colony) -> float:
	var yard := SHIPYARD_UPKEEP if shipyards.has(colony.star.id) else 0.0
	if colony.is_hub():
		return 0.5 + yard
	var jumps := hub_jumps[colony.star.id]
	return 0.5 + 0.25 * jumps + 0.75 * maxi(0, jumps - REACH) + yard


func is_overstretched(colony: Colony) -> bool:
	return hub_jumps[colony.star.id] > REACH


func can_build(role: String) -> bool:
	return shortfall <= 0.0 and funds >= cost(role)


## What a ship costs to build under the state's regime.
func cost(role: String) -> float:
	return SHIP_TYPES[role].cost * (RegimeRules.FRIGATE_COST[regime] if role == "frigate" else 1.0)


## How much longer ships begun now take because Sol is worn out by war: any ship at Sol's own
## yards when they strike, and frigates anywhere when nobody signs up.
var strikes := 1.0
var crews := 1.0


## How long a ship takes to build under the state's regime.
func build_days(role: String, yard := 0) -> int:
	return roundi(SHIP_TYPES[role].days * (RegimeRules.FRIGATE_DAYS[regime] * crews if role == "frigate" else 1.0)
			* (strikes if yard == 0 else 1.0))


## Ships under construction, the next to be finished first.
func building() -> Array[Construction]:
	var orders := construction.duplicate()
	orders.sort_custom(func(a: Construction, b: Construction) -> bool:
		return [a.ready_day, construction.find(a)] < [b.ready_day, construction.find(b)])
	return orders


func build(sim: Simulation, role: String, day := -1.0, yard := 0) -> void:
	if not can_build(role):
		return
	if day < 0.0:
		day = sim.now
	funds -= cost(role)
	this_year().ships[role] = this_year().ships.get(role, 0.0) + cost(role)
	var order := Construction.new()
	order.role = role
	order.ship_name = _next_name(role)
	order.yard = yard
	order.days = build_days(role) if yard == 0 else ceili(build_days(role, yard) / FORWARD_BUILD_SPEED)
	order.ready_day = ceili(day) + order.days
	# Ordered before word came that the shipyard is shut: it waits.
	if shipyards.has(yard):
		order.unheard = maxi(0, shipyards[yard].closed_until - ceili(day))
	construction.append(order)
	sim.add_log(day, "Construction of %s (%s) has begun at %s. Ready on Day %d." % [order.ship_name,
			Ship.type_name(role),
			"Sol" if yard == 0 else "the forward shipyard at %s" % sim.stars[yard].short_name(), order.ready_day], "cmd")
	if role == "envoy" and sim.government:
		sim.government.factions_feel(ENVOY_SHIP_FEELINGS)
	elif role == "transport" and sim.government:
		sim.government.factions_feel(Landings.TRANSPORT_FEELINGS)


## Ships can be laid up only at home, where the order takes effect at once.
func can_lay_up(sim: Simulation, ship: Ship) -> bool:
	var state := ship.track.state_at(sim.now)
	return (ship.alive and not ship.laid_up and ship.ordered_duty == null and not ship.ordered_exploring
			and not ship.ordered_hunting
			and state.kind == Leg.Kind.STAY
			and state.star == 0 and state.f == 0.0 and ship.unconfirmed_orders() == 0)


func lay_up(sim: Simulation, ship: Ship) -> void:
	if not can_lay_up(sim, ship) or ship.reserve:
		return
	sim.depots.release(sim, ship)
	ship.laid_up = true
	sim.combat.stand_down(sim, ship)
	sim.roster.laid_up(ship, sim.now)
	var before := shortfall
	shortfall = maxf(0.0, shortfall - SHIP_TYPES[ship.role].upkeep)
	# Upkeep no longer owed this year.
	this_year().upkeep[ship.role] = this_year().upkeep.get(ship.role, 0.0) - before + shortfall
	sim.add_log(sim.now, "%s is laid up at Sol and costs nothing to keep." % ship.name, "cmd")


func can_reactivate(ship: Ship) -> bool:
	return ship.laid_up and not ship.reserve and shortfall <= 0.0 and om_funds >= REACTIVATION_COST


func reactivate(sim: Simulation, ship: Ship) -> void:
	if not can_reactivate(ship):
		return
	om_funds -= REACTIVATION_COST
	this_year().other += REACTIVATION_COST
	ship.laid_up = false
	sim.add_log(sim.now, "%s is back in service." % ship.name, "cmd")


## The council adds a threat supplement to this year's budget, split the way the budget is.
func add_supplement(amount: float) -> void:
	var year := this_year()
	year.supplement += amount
	om_funds += amount * split[Priority.OM] / 100.0
	funds += amount * split[Priority.PROCUREMENT] / 100.0
	year.personnel += amount * split[Priority.PERSONNEL] / 100.0
	# Money that comes in while upkeep is unpaid pays it first.
	if shortfall > 0.0:
		var paid := minf(shortfall, funds)
		funds -= paid
		shortfall -= paid


func buy_intelligence(amount: float) -> void:
	funds -= amount
	this_year().intelligence += amount


## Money for building that needn't be paid back.
func windfall(amount: float) -> void:
	funds += amount
	this_year().grants += amount


## Money the council granted for a readiness fix, taken out of next year's budget. It
## goes to the O&M money, or with to_build, to the money to build with.
func grant(amount: float, to_build := false) -> void:
	if to_build:
		funds += amount
	else:
		om_funds += amount
	owed += amount
	this_year().grants += amount


func ask_council(sim: Simulation) -> void:
	owed += shortfall
	this_year().covered += shortfall
	sim.add_log(sim.now, "The council covers the shortfall of %.1f. It comes out of next year's budget."
			% shortfall, "cmd")
	shortfall = 0.0
	sim.government.bailed_out(sim)


func _next_name(role: String) -> String:
	var names: Array = SHIP_NAMES[role]
	var count: int = _ships_named.get(role, 0)
	_ships_named[role] = count + 1
	var round_number := floori(float(count) / names.size()) + 1
	return names[count % names.size()] + ("" if round_number == 1 else " %d" % round_number)


# ---------- Each day ----------

## The day the economy has got to.
func today() -> int:
	return _today


func run_day(sim: Simulation, day: int) -> void:
	_today = day
	for colony in colonies:
		_run_colony(sim, colony, day)
	_finish_construction(sim, day)
	_repair_ships(sim, day)
	sim.freight.run_convoys(sim, day)
	_rob_cargo_transports(sim, day)
	_rob_depots(sim, day)
	if day % 30 == 0:
		_direct_raiders(sim, day)
		sim.combat.gather_clans(sim, day)
	if day % YEAR == 0:
		_start_year(sim, day)
		sim.combat.new_year(sim, day)
	elif day % YEAR == floori(YEAR / 2.0):
		if draws_raiders:
			_attract_raiders(sim, day)
	if not plans.is_empty():
		_order_plans(sim, day)


## A name no colony has had yet. Once the list runs out it starts again as "New Arden" and so on.
func next_colony_name() -> String:
	if _names_left.is_empty():
		_names_left = COLONY_NAMES.duplicate()
		_name_rounds += 1
	var picked: String = _names_left.pop_at(_name_rng.index(_names_left.size()))
	match _name_rounds:
		1:
			return picked
		2:
			return "New " + picked
	return "%s %d" % [picked, _name_rounds - 1]


func _run_colony(sim: Simulation, colony: Colony, day: int) -> void:
	colony.hear_name(day)
	var supplied := colony.supplies > 0.0
	colony.supplies = maxf(0.0, colony.supplies - 1.0)
	var support := 1.0 if supplied else STAGE_SELF_RELIANCE[colony.stage]
	var cut_off := (sim.rivals != null and sim.rivals.blockades.at(colony.star.id) != null
			or sim.demands.is_camped(colony.star.id))
	var far := is_overstretched(colony)

	if support > 0.0:
		var rate: float = (GROWTH_PER_YEAR * WORLD_GROWTH[colony.body.world] * support * RegimeRules.COLONY_GROWTH[regime]
				* (0.5 if far else 1.0) * (1.0 - colony.unrest / 100.0))
		var full := colony.population / (colony.body.capacity * 1e6)
		if not cut_off:
			colony.population += colony.population * rate * maxf(0.0, 1.0 - full) / YEAR
	else:
		colony.population = maxf(50.0, colony.population * (1.0 - 0.5 / YEAR))

	var unrest_goal := maxf((40.0 if far else 0.0) + 50.0 * (1.0 - support), RegimeRules.UNREST_FLOOR[regime])
	if cut_off:
		colony.unrest = minf(100.0, colony.unrest + Blockades.UNREST_PER_DAY)
	else:
		colony.unrest = move_toward(colony.unrest, unrest_goal, 30.0 / YEAR)

	colony.output = (colony.body.output * TIER_VALUE[colony.body.resources] * STAGE_OUTPUT[colony.stage]
			* support * (1.0 - colony.unrest / 150.0) * colony.quota * colony.revenue_share * (Separatism.SLOW_OUTPUT if colony.slowdown else 1.0)
			* (Demands.WRECKED if day < colony.wrecked_until else 1.0))
	var made := colony.output / YEAR
	var owed := minf(colony.owes, made)
	colony.owes -= owed
	colony.stock += made - owed

	if (colony.stage < Colony.Stage.CORE_WORLD
			and colony.population >= Colony.STAGE_POPULATION[colony.stage + 1]):
		colony.stage = (colony.stage + 1) as Colony.Stage
		var named := ""
		if colony.stage == Colony.Stage.SETTLEMENT and not colony.star.claim and not colony.star.settled_name:
			colony.chosen_name = next_colony_name()
			colony.chosen_heard = day + sim.courier_delay(colony.star.id, 0.0)
			named = " Its people have named it %s." % colony.chosen_name
		tell(sim, colony, day, "%s has grown into a %s.%s" % [
				colony.name, Colony.STAGE_NAMES[colony.stage].to_lower(), named], "rep", "grown")
		if colony.stage == Colony.Stage.COLONY:
			_update_hubs(sim)
	_send_warnings(sim, colony, day)
	if day % 10 == 0:
		colony.record(day)


func _send_warnings(sim: Simulation, colony: Colony, day: int) -> void:
	if (not colony.supply_warning_sent and colony.stage < Colony.Stage.COLONY
			and colony.supplies < _numbers.supplies * 0.25):
		colony.supply_warning_sent = true
		tell(sim, colony, day, "%s is running low on supplies." % colony.name, "hos")
	if colony.unrest >= 25.0 and not colony.unrest_warning_sent:
		colony.unrest_warning_sent = true
		tell(sim, colony, day, "Unrest at %s: %s." % [colony.name,
				"it is too far from any hub to govern well" if is_overstretched(colony)
				else "the blockade frightens people" if sim.rivals and sim.rivals.blockades.at(colony.star.id)
				else "raiders are camped there" if sim.demands.is_camped(colony.star.id)
				else "people feel abandoned without supplies"], "hos", "unrest")
	elif colony.unrest < 10.0:
		colony.unrest_warning_sent = false


## Sends news from a colony to headquarters. The kind of headline it makes, if any, is in the
## news once the report arrives, unless the Admiral is keeping an uprising there quiet.
func tell(sim: Simulation, colony: Colony, day: float, text: String, type: String, news := "",
		kind := Alerts.Kind.COLONY) -> void:
	var report := sim.send_report(day + sim.courier_delay(colony.star.id, 0.0), "%s (Dated Day %d.)" % [text, roundi(day)], type, true, kind)
	if news:
		report.then(_heard_news.bind(sim, colony.star.id, news))


func _heard_news(sim: Simulation, star: int, news: String) -> void:
	var uprising := sim.uprisings.known_at(sim, star)
	if uprising == null or uprising.briefed:
		sim.news.post(sim, news, null, star)


## Sol has the fleet's yard. Colonies that have reached the Colony stage have an orbital
## repair yard.
func has_yard(star_id: int) -> bool:
	var colony := colony_at(star_id)
	return star_id == 0 or colony != null and colony.stage >= Colony.Stage.COLONY


## Hull points a yard restores to a ship in a day.
func repair_rate(ship: Ship, star_id := 0) -> float:
	var speed := (YARD_SPEED[condition] if star_id == 0
			else SHIPYARD_REPAIR_SPEED if shipyards.has(star_id) and shipyards[star_id].is_working(_today)
			else FIELD_YARD_SPEED)
	return Ship.FULL_HULL / (SHIP_TYPES[ship.role].days * REPAIR_TIME_SHARE) * speed


func repair_days_left(ship: Ship) -> int:
	return maxi(1, ceili(ship.repair_needed() / repair_rate(ship, ship.yard) - 1e-6))


# Ships in orbit at a yard are rearmed and repaired a little each day, as long as there is
# money.
func _repair_ships(sim: Simulation, day: int) -> void:
	for ship in sim.ships:
		if not ship.alive or ship.laid_up or ship.repair_needed() <= 0.0 and ship.salvos >= Ship.FULL_SALVOS:
			continue
		var state := ship.track.state_at(day)
		if state.kind != Leg.Kind.STAY or state.f > 0.0 or not has_yard(state.star):
			continue
		ship.yard = state.star
		rearm(sim, ship, state.star, day)
		if ship.repair_needed() <= 0.0:
			continue
		var points := minf(repair_rate(ship, state.star), ship.repair_needed())
		var cost: float = (points / Ship.FULL_HULL * SHIP_TYPES[ship.role].cost * REPAIR_COST_SHARE
				* RegimeRules.REPAIR_COST[regime])
		if om_funds < cost:
			if not ship.repair_stalled:
				sim.add_log(day, "Repairs to %s have stopped: the O&M money has run out." % ship.name, "hos")
			ship.repair_stalled = true
			continue
		ship.repair_stalled = false
		om_funds -= cost
		spent_on_repairs += cost
		this_year().repairs += cost
		# The hull first, then any knocked-out systems.
		var to_hull := minf(points, ship.full_hull() - ship.hull)
		ship.hull = minf(ship.full_hull(), ship.hull + to_hull)
		if ship.full_hull() - ship.hull < 1e-6:
			ship.hull = ship.full_hull()
		ship.system_work = maxf(0.0, ship.system_work - (points - to_hull))
		if ship.hull >= ship.full_hull() and ship.system_work < 1e-6:
			ship.system_work = 0.0
			ship.drive_hit = false
			ship.pdc_hit = false
		if state.star == 0:
			# Headquarters sees what happens at Sol. News from colonies comes by courier.
			ship.learn()
		if ship.repair_needed() <= 0.0 and ship.damaged:
			sim.finish_repairs(ship, day)


## A frigate at a yard restocks its torpedoes, if there is money for them.
func rearm(sim: Simulation, ship: Ship, star_id: int, day: int) -> void:
	var missing := Ship.FULL_SALVOS - ship.salvos
	if missing <= 0 or om_funds < missing * SALVO_COST:
		return
	om_funds -= missing * SALVO_COST
	spent_on_repairs += missing * SALVO_COST
	this_year().repairs += missing * SALVO_COST
	ship.salvos = Ship.FULL_SALVOS
	if star_id == 0:
		ship.known_salvos = ship.salvos
	elif not ship.damaged:
		# A ship being repaired says so when it is done.
		var report := sim.send_report(day + sim.courier_delay(star_id, 0.0), "%s has restocked its torpedoes at %s." % [
				ship.name, sim.stars[star_id].full_name()], "rep", false)
		report.ship = ship
		report.salvos = ship.salvos


func _finish_construction(sim: Simulation, day: int) -> void:
	for order: Construction in construction.duplicate():
		if order.ready_day + order.unheard <= day:
			construction.erase(order)
			var ship := Ship.new(sim.ships.size(), order.ship_name, order.role)
			ship.ordered_day = order.ready_day - order.days
			ship.ready_day = order.ready_day + order.unheard
			if order.yard != 0:
				ship.track.legs[0] = Leg.stay(order.yard, 0.0, 0.0, Leg.FOREVER)
			sim.ships.append(ship)
			var where := "Sol" if order.yard == 0 else "the shipyard at %s" % sim.stars[order.yard].short_name()
			sim.send_report(day + sim.courier_delay(order.yard, 0.0), "%s (%s) is complete and waiting at %s%s." % [
					order.ship_name, Ship.type_name(order.role), where, " for a supply route" if order.role == "cargo" else ""],
					"rep", true, Alerts.Kind.SHIP)
	for star: int in shipyards:
		var yard: Shipyard = shipyards[star]
		if yard.ready_day + yard.unheard == day:
			_shipyard_opens(sim, yard, day)


# ---------- Forward shipyards ----------

class Shipyard:
	var star: int
	var begun: int
	var ready_day: int
	## Days of building lost to a raid that headquarters has not heard of.
	var unheard := 0
	## Raided: no work until this day, and the day headquarters knows of.
	var closed_until := 0
	var known_closed_until := 0
	var raids := 0

	func is_ready(day: float) -> bool:
		return day >= ready_day + unheard

	## Built, and not shut by a raid.
	func is_working(day: float) -> bool:
		return is_ready(day) and day >= closed_until


## Forward shipyards by system, finished or being built.
var shipyards := {}
# The day being run, for what depends on whether a shipyard is open yet.
var _today := 0.0


## A Colony-stage world without one, if the building funds cover it.
func can_build_shipyard(sim: Simulation, star: int) -> bool:
	var colony := colony_at(star)
	return (star != 0 and colony != null and colony.is_known(sim.now)
			and colony.last_known(sim.now).stage >= Colony.Stage.COLONY
			and not shipyards.has(star) and shortfall <= 0.0 and funds >= SHIPYARD_COST
			and (sim.rivals == null or sim.rivals.shipyard_barred_until(star, sim.now) < 0.0))


func build_shipyard(sim: Simulation, star: int) -> void:
	if not can_build_shipyard(sim, star):
		return
	funds -= SHIPYARD_COST
	this_year().shipyards += SHIPYARD_COST
	var yard := Shipyard.new()
	yard.star = star
	yard.begun = ceili(sim.now)
	yard.ready_day = ceili(sim.now) + SHIPYARD_DAYS
	shipyards[star] = yard
	sim.add_log(sim.now, "Work begins on a forward shipyard at %s. Ready about Day %d." % [
			sim.stars[star].full_name(), yard.ready_day], "cmd")


## A finished forward shipyard at a system.
func shipyard_at(star: int, day: float) -> Shipyard:
	var yard: Shipyard = shipyards.get(star)
	return yard if yard and yard.is_ready(day) else null


## Ready shipyards as headquarters knows of them: news of the opening comes by courier.
func known_shipyard(sim: Simulation, star: int) -> Shipyard:
	var yard: Shipyard = shipyards.get(star)
	return yard if yard and sim.now >= yard.ready_day + yard.unheard + sim.courier_delay(star, 0.0) else null


## Where a ship of this kind can be built now: Sol, or a forward shipyard headquarters knows is open.
func can_build_at(sim: Simulation, role: String, star: int) -> bool:
	if star == 0:
		return can_build(role)
	var yard := known_shipyard(sim, star)
	return can_build(role) and FORWARD_ROLES.has(role) and yard != null and sim.now >= yard.known_closed_until \
			and (sim.rivals == null or sim.rivals.blockades.known_at(star) == null)


func build_at(sim: Simulation, role: String, star: int) -> void:
	if star == 0:
		build(sim, role)
	elif can_build_at(sim, role, star):
		build(sim, role, -1.0, star)


func _shipyard_opens(sim: Simulation, yard: Shipyard, day: int) -> void:
	var star := sim.stars[yard.star]
	sim.send_report(day + sim.courier_delay(yard.star, 0.0), "The forward shipyard at %s is open. (Dated Day %d.)" % [
			star.full_name(), day], "rep", true, Alerts.Kind.COLONY)
	if sim.government:
		var feelings := {}
		var colony := colony_at(yard.star)
		if colony and colony.body.resources == "exotic":
			feelings[Councillor.Faction.INDUSTRIALISTS] = SHIPYARD_INDUSTRIALISTS
		var near := false
		if sim.rivals:
			for rival in sim.rivals.list:
				if rival.reach[yard.star] <= SHIPYARD_PROVOKES:
					near = true
					rival.stirred += Rivals.INCURSION_STIR
		if near:
			feelings[Councillor.Faction.DOVES] = SHIPYARD_DOVES
		if not feelings.is_empty():
			sim.government.factions_feel(feelings)


## A rival's warships raid the shipyard at a system: work stops and ships docked there are
## damaged. Returns what to add to the report of the attack, and what to do when it arrives.
func raid_shipyard(sim: Simulation, star: int, day: int) -> Array:
	var yard: Shipyard = shipyards[star]
	var closed_until := day + RAID_CLOSES_DAYS
	var lost := closed_until - maxi(day, yard.closed_until)
	var finished := yard.is_ready(day)
	yard.closed_until = closed_until
	yard.raids += 1
	if not finished:
		yard.unheard += lost
	for order in construction:
		if order.yard == star:
			order.unheard += lost
	var hit: Array[Ship] = []
	var hulls: Array[float] = []
	for ship in sim.ships:
		var state := ship.track.state_at(day)
		if (not ship.alive or ship.laid_up or state.kind != Leg.Kind.STAY or state.f > 0.0 or state.star != star):
			continue
		ship.hull = minf(ship.hull, maxf(Ship.FULL_HULL * RAID_HULL_FLOOR, ship.hull - Ship.FULL_HULL * RAID_DAMAGE))
		hit.append(ship)
		hulls.append(ship.hull)
	var text := " They wrecked the %s: no work there until Day %d." % [
			"forward shipyard" if finished else "half-built shipyard", closed_until]
	if not hit.is_empty():
		text += " Damaged in the yard: %s." % ", ".join(hit.map(func(s: Ship) -> String: return s.name))
	return [text, _heard_shipyard_raid.bind(yard, star, closed_until, hit, hulls)]


func _heard_shipyard_raid(yard: Shipyard, star: int, closed_until: int, hit: Array[Ship], hulls: Array[float]) -> void:
	yard.known_closed_until = maxi(yard.known_closed_until, closed_until)
	yard.ready_day += yard.unheard
	yard.unheard = 0
	for order in construction:
		if order.yard == star:
			order.ready_day += order.unheard
			order.days += order.unheard
			order.unheard = 0
	for i in hit.size():
		hit[i].known_hull = hulls[i]


func _lose_shipyard(sim: Simulation, star: int) -> void:
	if not shipyards.has(star):
		return
	_remove_shipyard(sim, star, sim.now)
	sim.add_log(sim.now, "The forward shipyard at %s is lost with its colony." % sim.stars[star].full_name(), "hos")


## The Admiral has a shipyard taken down. Nothing spent on it comes back.
func dismantle_shipyard(sim: Simulation, star: int, day: float) -> void:
	if shipyards.has(star):
		_remove_shipyard(sim, star, day)


# Any ship being built there goes with it.
func _remove_shipyard(sim: Simulation, star: int, day: float) -> void:
	shipyards.erase(star)
	for order: Construction in construction.duplicate():
		if order.yard == star:
			construction.erase(order)
			sim.add_log(day, "%s, being built at %s, is broken up on the slip." % [
					order.ship_name, sim.stars[star].full_name()], "hos")


# Once a year: home's condition moves one step, and the fleet gets a new budget.
func _start_year(sim: Simulation, day: int) -> void:
	var before := condition
	condition = (condition + signi(condition_ahead(day) - condition)) as Condition
	_deliveries = _deliveries.filter(func(d: Vector2) -> bool: return d.x > day - YEAR * 2)
	_traded = _traded.filter(func(d: Vector2) -> bool: return d.x > day - YEAR * 2)

	# A shortfall nobody dealt with is settled by the council.
	if shortfall > 0.0:
		sim.government.bailed_out(sim)
	owed += shortfall
	this_year().covered += shortfall
	shortfall = 0.0
	this_year().left = funds
	this_year().om_left = om_funds
	this_year().fleet = fleet_by_role(sim, false)
	var saved := funds + om_funds
	budget = _numbers.budget * PAY_SCALE * BUDGET_SHARE[condition]
	var swayed := budget * sim.opinion.budget_share(sim)
	budget += swayed
	for colony in known_colonies(day):
		var known := colony.last_known(day)
		budget += STAGE_REVENUE[known.stage] * (1.0 - known.unrest / 100.0) * RegimeRules.COLONY_REVENUE[regime] * colony.revenue_share
	budget += sim.lost_colonies.revenue() * RegimeRules.COLONY_REVENUE[regime] + sim.open_war.payments(sim, day)
	var gross := budget
	budget = maxf(MINIMUM_BUDGET, budget - owed)
	var repaid := maxf(0.0, gross - budget)
	owed = 0.0
	upkeep = total_upkeep(sim)
	# Last year's split stands until the council answers the readiness request that goes
	# in with the fourth-quarter report.
	# The council lets the fleet save up to one year's budget.
	var carried := minf(saved, budget)
	var lapsed := saved - carried
	_fill_pots(carried)
	_open_ledger(sim, floori(float(day) / YEAR) + 1, carried, lapsed, repaid, split)

	var text := "Year %d begins. Home is %s" % [floori(float(day) / YEAR) + 1, _describe_change(before)]
	text += ". %s Upkeep takes %d%% of this year's budget." % [condition_reason(day), roundi(upkeep / budget * 100.0)]
	if shortfall > 0.0:
		text += " The fleet is %.1f short: lay up ships or ask the council." % shortfall
	if absf(swayed) >= 0.1:
		text += " Public %s the fleet %s it %.1f." % ["support for" if swayed > 0.0 else "doubt about",
				"wins" if swayed > 0.0 else "costs", absf(swayed)]
	var wanted := sim.freight.total_wanted(sim)
	var have := sim.freight.in_service(sim).size()
	if have < wanted:
		text += " The colonies need about %d cargo transports and the fleet has %d." % [wanted, have]
	sim.send_report(day, text, "hos" if condition < before or shortfall > 0.0 else "rep", true)
	if condition != before:
		sim.news.post(sim, "home_worse" if condition < before else "home_better", null, -1,
				{"home": CONDITION_NAMES[condition].to_lower()})


func _describe_change(before: Condition) -> String:
	var now_name := CONDITION_NAMES[condition]
	if condition == before:
		return "still " + now_name if condition != Condition.STABLE else now_name
	return "%s, %s from %s" % [now_name, "up" if condition > before else "down", CONDITION_NAMES[before]]


# ---------- Colonies ----------

## Colonies headquarters has heard about.
func known_colonies(now: float) -> Array[Colony]:
	return colonies.filter(func(c: Colony) -> bool: return c.is_known(now))


func colony_at(star_id: int) -> Colony:
	for colony in colonies:
		if colony.star.id == star_id:
			return colony
	return null


## Starts a colony. After a hard landing only a share of the settlers and supplies is left.
func found_colony(sim: Simulation, star: StarSystem, body: SystemBody, day: float, share := 1.0) -> Colony:
	star.main_body = body
	var colony := Colony.new(star, body, day, _numbers.supplies * share, sim.courier_delay(star.id, 0.0))
	colony.population *= share
	colonies.append(colony)
	_update_hubs(sim)
	return colony


## The Admiral hands a colony over to a rival. Supply routes that serve it or start from it
## end, and the cargo transports on them come home.
func cede_colony(sim: Simulation, colony: Colony) -> void:
	var star := colony.star.id
	var touches := func(duty: Duty) -> bool: return duty != null and (duty.from == star or duty.to == star)
	for ship in sim.ships:
		if ship.role == "cargo" and touches.call(ship.ordered_duty):
			sim.freight.end_route(sim, ship)
	for ship in sim.ships:
		if touches.call(ship.ordered_duty):
			sim.send_duty(ship, null, "%s to end its escort and hold at its next stop" % ship.name)
		if touches.call(ship.duty):
			ship.duty = null
	_lose_shipyard(sim, star)
	colonies.erase(colony)
	colony.star.outpost = false
	colony.star.outpost_known = false
	_update_hubs(sim)


## A colony a rival took is won back.
func reclaim_colony(sim: Simulation, colony: Colony) -> void:
	colonies.append(colony)
	colony.star.outpost = true
	colony.star.outpost_known = true
	_update_hubs(sim)


func cargo_transport_capacity() -> float:
	return _numbers.cargo


func full_supplies() -> float:
	return _numbers.supplies


## Materials change hands under a treaty: to us, or from us if negative. They don't count as shipments.
func trade(day: float, materials: float) -> void:
	_traded.append(Vector2(day, materials))


## A cargo transport has brought materials to the home world.
func receive_materials(sim: Simulation, ship: Ship, day: float) -> void:
	if ship.cargo > 0.0:
		_deliveries.append(Vector2(day, ship.cargo))
		total_delivered += ship.cargo
	if ship.cargo > 0.0 or ship.iridium_cargo > 0.0:
		sim.send_report(day, "%s delivered %s from %s." % [ship.name, Fuel.cargo_text(ship), ship.cargo_from], "cmd", false)
	ship.cargo = 0.0
	if sim.fuel:
		sim.fuel.receive(ship, day)


func _update_hubs(sim: Simulation) -> void:
	var hubs: Array[int] = [0]
	for colony in colonies:
		if colony.is_hub():
			hubs.append(colony.star.id)
	hub_jumps = sim.count_hops(hubs)


# ---------- Raiders ----------

## Shipments that reached home after a day. Goes back two years at most.
func deliveries_since(day: float) -> int:
	return _deliveries.filter(func(d: Vector2) -> bool: return d.x > day).size()


## Robberies headquarters heard about between two days.
func raids_heard(after: float, until: float) -> int:
	return _raid_news.filter(func(t: float) -> bool: return t > after and t <= until).size()


## How many raider clans the colonies' wealth attracts.
func raiders_attracted() -> int:
	var output := 0.0
	for colony in colonies:
		output += colony.output
	return mini(MAX_RAIDERS, Simulation.STARTING_RAIDERS + floori(output / OUTPUT_PER_RAIDER))


# Halfway through each year, at most one new clan arrives. None come for a while after a
# clan has been destroyed, and none without colonies to rob.
func _attract_raiders(sim: Simulation, day: int) -> void:
	# A clan that joined another still counts while its band is out there.
	var active := sim.raiders.filter(func(r: Raider) -> bool: return not r.band().destroyed)
	if (active.size() >= raiders_attracted() or colonies.is_empty()
			or sim.raiders.any(func(r: Raider) -> bool:
				return r.destroyed and r.joined == null and day - r.fought < QUIET_DAYS)):
		return
	sim.add_raider(day, _rng)
	sim.combat.fit_out(sim, sim.raiders.back())
	sim.send_report(day, "Word of rich colonies is spreading. Another raider clan is active in the sector; "
			+ "unguarded worlds and lone cargo transports are at greater risk.", "hos", true, Alerts.Kind.SIGHTING)


## The system a ship is in, or jumped through since yesterday, or -1.
func system_of(ship: Ship, day: float) -> int:
	var i := ship.track.leg_index_at(day)
	var leg := ship.track.legs[i]
	if leg.kind != Leg.Kind.JUMP:
		return leg.star
	if i > 0 and ship.track.legs[i - 1].kind == Leg.Kind.JUMP and leg.t0 > day - 1.0:
		return leg.from_star
	return -1


# Raiders take the load of any cargo transport they catch away from orbit, whether it is
# crossing a system or passing through between jumps, unless a frigate is there too. A tanker's
# load of fuel is as good to them as a cargo transport's.
func _rob_cargo_transports(sim: Simulation, day: int) -> void:
	for raider in sim.raiders:
		var place := raider.track.state_at(day)
		if place.is_jumping() or place.star == 0 or raider.destroyed:
			continue
		for ship in sim.ships:
			if (ship.role not in ["cargo", "tanker"] or not Fuel.has_loot(ship, day)
					or sim.demands.holds_off(raider, place.star, day)):
				continue
			if system_of(ship, day) != place.star:
				continue
			var state := ship.track.state_at(day)
			if not state.is_jumping() and state.f <= 0.0:
				continue
			var guarded := not Combat.defenders(sim, place.star, day).is_empty()
			var watched := not sim.corvettes.guarding(place.star, day).is_empty()
			if sim.combat.protects(sim, raider, place.star, day):
				continue
			var colony := colony_at(ship.duty.to) if ship.duty else null
			var fuel := Fuel.carried(ship, day)
			sim.combat.plundered(sim, raider, fuel > 0.0)
			var heard := day + sim.report_delay(state)
			_raid_news.append(heard)
			if fuel <= 0.0:
				_last_raid_news = heard
				_last_raid_colony = colony.name if colony else sim.stars[place.star].short_name()
			var report := sim.send_report(heard,
					"RAID: raiders took %s from %s at %s on Day %d. %s"
					% [Fuel.loot_text(ship, day), ship.name,
					sim.stars[place.star].full_name(), day, "Its frigate could not stop them." if guarded
					else "The corvettes there could not stop them." if watched else "It had no frigate to protect it."], "hos", true, Alerts.Kind.RAID)
			_name_raiders(sim, report, raider, place.star, day)
			Fuel.strip(ship, day)


# A clan helps itself at a fuel depot that no frigate guards.
func _rob_depots(sim: Simulation, day: int) -> void:
	for raider in sim.raiders:
		var place := raider.track.state_at(day)
		if place.is_jumping() or place.star == 0 or raider.destroyed or day - raider.raided_depot < Depots.RAID_GAP:
			continue
		var depot := sim.depots.at(place.star)
		if (depot == null or not depot.is_open(day) or depot.fuel() < 1.0
				or not Combat.defenders(sim, place.star, day).is_empty()):
			continue
		raider.raided_depot = day
		sim.combat.plundered(sim, raider, true)
		var taken := sim.depots.raid(depot, day)
		var heard := day + sim.courier_delay(place.star, 0.0)
		_raid_news.append(heard)
		_name_raiders(sim, sim.send_report(heard, "RAID: raiders took fuel for %d crossings from the depot at %s on Day %d. It had no frigate to guard it."
				% [roundi(taken), sim.stars[place.star].full_name(), day], "hos", true, Alerts.Kind.RAID), raider, place.star, day)


# News of a raid tells headquarters where the clan was and how many ships it has.
static func _name_raiders(sim: Simulation, report: Simulation.Report, raider: Raider, star: int, day: int) -> void:
	report.then(sim.news.heard_headline.bind(sim, "raid", star))
	report.effect = Simulation.Effect.RAIDER_SIGHTED
	report.raider = raider
	report.star = star
	report.day = day
	report.count = sim.combat.count_raiders(raider)
	report.raider_damaged = raider.is_damaged()


# A target picked at random, each as likely as it is unwatched: one with watch 0.5 half as
# likely as one nobody guards. Places in rich, where there is fuel or iridium, are likelier still.
func _least_watched(sim: Simulation, targets: Array[int], band: int, rich := {}) -> int:
	var total := 0.0
	for id in targets:
		total += (1.0 - sim.watch.deters(id, band)) * (FUEL_DRAW if rich.has(id) else 1.0)
	var pick := _rng.next() * total
	for id in targets:
		pick -= (1.0 - sim.watch.deters(id, band)) * (FUEL_DRAW if rich.has(id) else 1.0)
		if pick < 0.0:
			return id
	return targets.back()


# Where raiders could rob someone: colonies, and the systems that cargo transports without an
# escort pass through; and fuel depots.
func _raid_targets(sim: Simulation) -> Array[int]:
	var places := PackedInt32Array()
	for colony in colonies:
		places.append(colony.star.id)
	for ship in sim.ships:
		if ship.role == "cargo" and ship.duty and ship.duty.escort < 0:
			places.append_array(sim.find_route(ship.duty.from, ship.duty.to))
	places.append_array(PackedInt32Array(_fuel_places(sim).keys()))
	var targets: Array[int] = []
	for star_id in places:
		if star_id != 0 and not targets.has(star_id):
			targets.append(star_id)
	return targets


# Where there is fuel or iridium to take: depots with some in store, the way there of cargo transports that
# carry it, and mines.
func _fuel_places(sim: Simulation) -> Dictionary:
	var places := {}
	for depot in sim.depots.list:
		if depot.is_open(sim.now) and depot.fuel() >= 1.0:
			places[depot.star] = true
	for ship in sim.ships:
		if ship.role == "cargo" and ship.alive and ship.fuel_run > 0 and Fuel.carried(ship, sim.now) > 0.0:
			for star in sim.find_route(0, ship.fuel_run):
				places[star] = true
	for colony in colonies:
		if Fuel.mines(colony):
			places[colony.star.id] = true
	places.erase(0)
	return places


# Raiders are drawn to easy targets, and leave where there are enough frigates to stop them.
# They choose where to go by how often they have heard of frigates there lately, not by
# where the frigates are now, so a patrol may surprise them and a gap may tempt them.
func _direct_raiders(sim: Simulation, day: int) -> void:
	var all_targets := _raid_targets(sim)
	var rich := _fuel_places(sim)
	for raider in sim.raiders:
		if raider.destroyed:
			continue
		if raider.track.legs.back().t0 < day + 100:
			sim.extend_raider(raider, day + Simulation.RAIDER_PLAN_DAYS, _rng)
		var place := raider.track.state_at(day)
		var roll := _rng.next()
		if place.is_jumping() or Combat.is_gathering(sim, raider):
			continue
		var band := raider.hulls.size()
		var targets := all_targets.filter(func(id: int) -> bool:
			return id != place.star and sim.watch.deters(id, band) < 1.0 and not sim.demands.is_safe(raider, id, day))
		if Combat.is_deterred(sim, raider, place.star, day):
			# They don't notice at once, which gives hunters a chance to catch them.
			if roll < SLIP_AWAY_CHANCE:
				sim.send_raider(raider, day, -1, _rng)
		elif not targets.is_empty() and colony_at(place.star) == null and not sim.demands.is_busy(raider) and roll < RAID_CHANCE:
			sim.send_raider(raider, day, _least_watched(sim, targets, band, rich), _rng)
