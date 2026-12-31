class_name LostColonies
extends RefCounted
## People of the Rush, cut off when their funding failed: no jump ships, no warships, and no way
## to call for help. A survey finds them. The Admiral can occupy their world with frigates, which
## is quick and leaves a wound, or win them over with aid, a pact and an offer to join, which is
## slow and leaves a friend. Left alone, a rival may take the world for itself.

enum Story { ABANDONED, SELF_MADE, FORGOTTEN }
const STORY_TEXT: Array[String] = [
	"The last ship left without them, and they remember it.",
	"They built all they have alone, and are proud of it.",
	"They never stopped listening for Sol.",
]
## Where their goodwill toward Sol starts.
const START: Array[Array] = [[15.0, 30.0], [30.0, 45.0], [45.0, 60.0]]

enum Order { NONE, OCCUPY, PACT, JOIN }
enum Fate { NONE, OCCUPIED, JOINED, TAKEN }

const HOW_MANY := {"Early": 2, "Middle": 3, "Late": 4}
const PEOPLE := {"Early": [2000.0, 20000.0], "Middle": [2000.0, 100000.0], "Late": [2000.0, 300000.0]}
## The first is this many jumps from Sol if it can be, and the others farther out.
const NEAR: Array[int] = [2, 3]
const FAR: Array[int] = [3, 7]

## Days after the news before the council says what it wants, and how long it gives.
const BRIEF_DAYS := 10.0
const DUE_YEARS := 3

## Frigates it takes to occupy one and days they must stay, at a settlement and a colony.
const FRIGATES: Array[int] = [2, 3]
const DAYS: Array[int] = [30, 60]
const DEAD := 0.05
const DEAD_BITTER := 0.15
const BITTER := 30.0
## What its stores are worth, once.
const STORES: Array[float] = [5.0, 10.0]
const OCCUPIED_LOYALTY := 15.0
## With troops ashore, one regiment for a settlement and two for a colony, and a frigate in orbit.
const REGIMENTS: Array[int] = [1, 2]
const TROOP_DAYS := 10
const TROOP_DEAD := 0.02
const TROOP_DEAD_BITTER := 0.06
const TROOP_LOYALTY := 20.0
const OCCUPIED_UNREST := 60.0
const OCCUPIED_FEELINGS := {Councillor.Faction.HAWKS: 5.0, Councillor.Faction.INDUSTRIALISTS: 3.0, Councillor.Faction.DOVES: -8.0}
## What others make of it: lost colonies, our own, and every rival.
const WORD_GOODWILL := -15.0
const WORD_LOYALTY := -5.0
const WORD_TRUST := -5.0
## Occupying a world under a pact.
const BROKEN_WORD := -6.0

const AID := 10.0
const LOADS_A_YEAR := 2
const PROTECTED := 5.0
const GUARD_DAYS := 60
const PACT_AT := 50.0
const JOIN_AT := 75.0
const TALKS_DAYS := 30
const PACT_YEARLY := 10.0
const NEGLECT := -15.0
const PACT_ENDS := 40.0
const PACT_REVENUE := 0.5
const PACT_FEELINGS := {Councillor.Faction.DOVES: 4.0, Councillor.Faction.INDUSTRIALISTS: 2.0}
const JOINED_FEELINGS := {Councillor.Faction.DOVES: 6.0, Councillor.Faction.INDUSTRIALISTS: 2.0, Councillor.Faction.HAWKS: 1.0}
const JOINED_LOYALTY := 75.0

## Each quarter, the chance that a rival this near makes ready to take one.
const COVET := 0.05
const COVET_JUMPS := 4
const QUARTER := 91
const COVETERS: Array[Rival.Intention] = [
	Rival.Intention.EXPANSIONIST, Rival.Intention.OPPORTUNIST, Rival.Intention.HOSTILE,
]
const TAKEN_CONFIDENCE := 3.0


class Lost:
	extends RefCounted
	var star := -1
	var name := ""
	var story := Story.FORGOTTEN
	var people := 0.0
	var goodwill := 0.0
	## As headquarters last heard.
	var known_goodwill := 0.0
	## When headquarters learned of them, or -1.
	var heard := -1.0
	## A colony ship has met them.
	var met := false
	var briefed := false
	var mandate: Mandate
	var fate := Fate.NONE
	## Headquarters knows how it ended.
	var over := false
	var order := Order.NONE
	## When the order reaches the system.
	var arrives := INF
	## Days frigates have held orbit to occupy it.
	var days := 0
	## Days troops have been ashore with a frigate to cover them.
	var troop_days := 0
	## Whoever was asked to take it, as in Uprisings.Uprising: true if they refused.
	var asked := {}
	## Ships that were at Sol after an offer was made, by id: they carry it.
	var aboard := {}
	var talks_end := INF
	## The day of the pact, or -1, and whether headquarters has heard.
	var pact := -1.0
	var pact_heard := -1.0
	## Days of the loads that counted, and of the last of any.
	var loads: Array[float] = []
	var last_load := -INF
	var aid_known := false
	var guard_days := 0
	var protected := -INF
	## The rival making ready to take it, and when it will.
	var suitor: Rival
	var suitor_known := false
	var takes := INF

	func is_active() -> bool:
		return fate == Fate.NONE

	func size() -> int:
		return 1 if people >= Colony.STAGE_POPULATION[Colony.Stage.COLONY] else 0

	func stage() -> Colony.Stage:
		return Colony.Stage.COLONY if size() == 1 else Colony.Stage.SETTLEMENT


var list: Array[Lost] = []
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 89 + 59)
	# Not in the prototype's sector, nor in a game saved before there were any.
	if sim.now > 0.0 or sim.stars.size() <= SectorGenerator.STAR_COUNT:
		return
	var rng := SimRng.new(sim.seed_value * 97 + 61)
	for i in HOW_MANY[sim.era.name]:
		_place(sim, NEAR if i == 0 else FAR, rng)
	_ask_about_nearest(sim)


# The council gave its first orders before this was made. One of them to explore is about the nearest
# of these people, or else a councillor's own request is, so that they are found in good time.
func _ask_about_nearest(sim: Simulation) -> void:
	var lost := nearest_unfound(sim)
	if lost == null or sim.hops[lost.star] > Economy.REACH + 1:
		return
	var gov := sim.government
	for kind: Mandate.Kind in [Mandate.Kind.SURVEY_STAR, Mandate.Kind.SURVEY_COUNT]:
		for mandate in gov.mandates:
			if mandate.kind == kind:
				mandate.kind = Mandate.Kind.SURVEY_STAR
				mandate.star = lost.star
				mandate.goal = 1.0
				mandate.baseline = 0.0
				mandate.deadline_year = maxi(mandate.deadline_year, gov._deadline(sim, 1, gov._trip_days(sim, sim.stars[lost.star]) * 1.3))
				return
	for member in gov.councillors:
		if member.project and member.project.kind == Mandate.Kind.SURVEY_STAR:
			member.project.star = lost.star
			return


# ---------- Where they are ----------

func _place(sim: Simulation, jumps: Array[int], rng: SimRng) -> void:
	var fits := func(star: StarSystem) -> bool:
		return (star.id != 0 and star.world != "none" and star.main_body != null and star.rival < 0 and star.rival_claim < 0
				and not star.outpost and at(star.id) == null and sim.hops[star.id] < Simulation.UNREACHABLE
				and sim.rivals.list.all(func(r: Rival) -> bool: return r.reach[star.id] >= 2))
	var options := sim.stars.filter(fits)
	var within := options.filter(func(s: StarSystem) -> bool: return sim.hops[s.id] >= jumps[0] and sim.hops[s.id] <= jumps[1])
	if within.is_empty():
		# As near to that as there is.
		options.sort_custom(func(a: StarSystem, b: StarSystem) -> bool:
			return [absi(sim.hops[a.id] - jumps[0]), a.id] < [absi(sim.hops[b.id] - jumps[0]), b.id])
		within = options.slice(0, 1)
	var named := within.filter(func(s: StarSystem) -> bool: return s.claim != "")
	if not named.is_empty():
		within = named
	if within.is_empty():
		return
	var star: StarSystem = within[rng.index(within.size())]
	if star.claim == "":
		star.claim = _free_name(sim, rng)
	var lost := Lost.new()
	lost.star = star.id
	lost.name = star.short_name()
	lost.story = rng.index(Story.size()) as Story
	lost.goodwill = lerpf(START[lost.story][0], START[lost.story][1], rng.next())
	# Small ones are commoner than big ones.
	var people: Array = PEOPLE[sim.era.name]
	lost.people = minf(roundf(people[0] * pow(people[1] / people[0], rng.next()) / 100.0) * 100.0, star.main_body.capacity * 0.5e6)
	lost.people = maxf(lost.people, Colony.STAGE_POPULATION[Colony.Stage.SETTLEMENT])
	list.append(lost)


static func _free_name(sim: Simulation, rng: SimRng) -> String:
	var names := (SectorGenerator.CLAIMS + SectorGenerator.MORE_CLAIMS).filter(func(n: String) -> bool:
		return not sim.stars.any(func(s: StarSystem) -> bool: return s.claim == n))
	return "Landfall" if names.is_empty() else names[rng.index(names.size())]


## The people living at a system on their own, or null.
func at(star: int) -> Lost:
	for lost in list:
		if lost.star == star and lost.is_active():
			return lost
	return null


## Whether anyone else must keep off, as far as is known there: nobody settles or claims a world with
## people on it.
func holds(star: int) -> bool:
	return list.any(func(l: Lost) -> bool: return l.star == star and not l.over)


## A colony ship found them before a survey did.
func heard_of_people(star: int) -> void:
	for lost in list:
		if lost.star == star:
			lost.met = true


## Whether the Admiral has started on what the council asked for there.
func has_begun(sim: Simulation, mandate: Mandate) -> bool:
	var lost := known_at(mandate.star)
	if lost == null:
		return false
	if mandate.sponsor() == Councillor.Faction.HAWKS:
		return lost.order == Order.OCCUPY
	return lost.order in [Order.PACT, Order.JOIN] or lost.aid_known or loads_coming(sim, lost) > 0


## Those headquarters has found and not heard the end of.
func known() -> Array[Lost]:
	return list.filter(func(l: Lost) -> bool: return l.heard >= 0.0 and not l.over)


func known_at(star: int) -> Lost:
	for lost in known():
		if lost.star == star:
			return lost
	return null


## The nearest one that nobody has found yet, or null.
func nearest_unfound(sim: Simulation) -> Lost:
	var best: Lost
	for lost in list:
		if lost.heard < 0.0 and lost.is_active() and (best == null or sim.hops[lost.star] < sim.hops[best.star]):
			best = lost
	return best


## A year's money from pacts headquarters has heard of.
func revenue() -> float:
	var total := 0.0
	for lost in known():
		if lost.pact_heard >= 0.0:
			total += Economy.STAGE_REVENUE[lost.stage()] * PACT_REVENUE
	return total


# ---------- What the Admiral can do ----------

func can_choose(sim: Simulation, lost: Lost, order: Order) -> bool:
	if lost.heard < 0.0 or lost.over or lost.order == order or sim.government.ending:
		return false
	match order:
		Order.PACT:
			return lost.pact_heard < 0.0 and lost.known_goodwill >= PACT_AT
		Order.JOIN:
			return lost.pact_heard >= 0.0 and sim.now - lost.pact_heard >= Economy.YEAR and lost.known_goodwill >= JOIN_AT
	return true


## Occupy it, offer a pact or ask it to join; or NONE to call that off.
func choose(sim: Simulation, lost: Lost, order: Order) -> void:
	if not can_choose(sim, lost, order):
		return
	lost.order = order
	lost.arrives = sim.now + sim.courier_delay(lost.star, 0.0)
	lost.days = 0
	lost.troop_days = 0
	lost.aboard.clear()
	lost.talks_end = INF
	if order in [Order.PACT, Order.JOIN]:
		_load_offer(sim, lost, sim.now)
	sim.add_log(sim.now, {
		Order.NONE: "Orders for %s are called off.",
		Order.OCCUPY: "Frigates in orbit at %s are to take it for Sol.",
		Order.PACT: "You offer %s a pact. Send an envoy ship or a frigate from Sol to carry the offer.",
		Order.JOIN: "You ask %s to join Sol. Send an envoy ship or a frigate from Sol to carry the offer.",
	}[order] % lost.name, "cmd")


## A cargo transport at Sol that can take a load to them: one without a route if there is any.
func aid_ship(sim: Simulation) -> Ship:
	var best: Ship
	for ship in sim.ships:
		if (ship.role == "cargo" and Roster.is_at_sol(sim, ship) and not ship.laid_up and not ship.damage_known
				and ship.unconfirmed_orders() == 0 and sim.diplomacy.carrier(sim) != ship
				and (best == null or best.ordered_duty != null and ship.ordered_duty == null)):
			best = ship
	return best


## Whether another load would still count this year, counting those on their way.
func wants_load(sim: Simulation, lost: Lost) -> bool:
	var delay := sim.courier_delay(lost.star, 0.0)
	return loads_coming(sim, lost) + lost.loads.filter(func(d: float) -> bool:
		return d + delay <= sim.now and sim.now - d < Economy.YEAR).size() < LOADS_A_YEAR


func loads_coming(sim: Simulation, lost: Lost) -> int:
	return sim.ships.filter(func(s: Ship) -> bool: return not s.gone and s.aid_star == lost.star).size()


func send_aid(sim: Simulation, lost: Lost, ship: Ship) -> void:
	if ship == null or lost.over or lost.heard < 0.0:
		return
	sim.depots.take_off(sim, ship)
	ship.has_supplies = true
	ship.aid_star = lost.star
	sim.freight.send_direct(sim, ship, lost.star)


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	for lost in list:
		if lost.heard < 0.0 and (lost.met or sim.stars[lost.star].survey_known):
			_found(sim, lost, day)
		if lost.heard < 0.0 or not lost.is_active():
			continue
		if not lost.briefed and day >= lost.heard + BRIEF_DAYS:
			_brief(sim, lost)
		_guard(sim, lost, day)
		match lost.order:
			Order.OCCUPY:
				_press(sim, lost, day)
			Order.PACT, Order.JOIN:
				_talk(sim, lost, day)
		if lost.is_active() and lost.pact >= 0.0 and roundi(day - lost.pact) % Economy.YEAR == 0 and day > lost.pact:
			_pact_year(sim, lost, day)
		if lost.is_active():
			_covet(sim, lost, day)


func _found(sim: Simulation, lost: Lost, day: int) -> void:
	lost.heard = day
	lost.known_goodwill = lost.goodwill
	sim.send_report(day, "LOST COLONY: about %s people live at %s, cut off since the Rush. %s They have no ships." % [
			Colony.people_text(lost.people), sim.stars[lost.star].full_name(), STORY_TEXT[lost.story]], "rep", true, Alerts.Kind.SURVEY)


func _brief(sim: Simulation, lost: Lost) -> void:
	lost.briefed = true
	var gov := sim.government
	if gov.ending or gov.refusals.rests(Mandate.Kind.LOST_COLONY, sim.now):
		return
	var mandate := gov.add_mandate(sim, Mandate.Kind.LOST_COLONY, lost.star, -1, "The council answers the news from %s" % lost.name)
	mandate.deadline_year = maxi(mandate.deadline_year, floori(sim.now / Economy.YEAR) + DUE_YEARS + 1)
	lost.mandate = mandate


# Whether the Doves asked for these people to be won over, and the Admiral hasn't refused.
static func _wants_talks(lost: Lost) -> bool:
	return lost.mandate != null and not lost.mandate.refused and lost.mandate.sponsor() == Councillor.Faction.DOVES


func _tell(sim: Simulation, lost: Lost, day: float, text: String, type := "rep") -> Simulation.Report:
	# Bad news asks for an answer.
	var kind := Alerts.Kind.DECISION if type == "hos" else Alerts.Kind.COLONY
	var report := sim.send_report(day + sim.courier_delay(lost.star, 0.0), "%s (Dated Day %d.)" % [text, roundi(day)], type, true, kind)
	report.then(_heard_goodwill.bind(lost, lost.goodwill))
	return report


func _heard_goodwill(lost: Lost, goodwill: float) -> void:
	lost.known_goodwill = goodwill


func _move(lost: Lost, amount: float) -> void:
	lost.goodwill = clampf(lost.goodwill + amount, 0.0, 100.0)


# ---------- Aid and protection ----------

## A cargo transport sent with aid has arrived. It goes home by itself.
func aid_arrived(sim: Simulation, ship: Ship, day: float) -> void:
	var lost := at(ship.aid_star)
	var star := ship.aid_star
	if lost == null or not ship.has_supplies:
		sim.send_report(day + sim.courier_delay(star, 0.0), "%s delivered no aid at %s, and is coming home." % [ship.name,
				sim.stars[star].full_name()], "hos", false).then(_heard_unloaded.bind(ship, star))
		return
	ship.has_supplies = false
	lost.last_load = day
	lost.loads = lost.loads.filter(func(d: float) -> bool: return day - d < Economy.YEAR)
	var counts := lost.loads.size() < LOADS_A_YEAR
	if counts:
		lost.loads.append(day)
		_move(lost, AID)
	var report := _tell(sim, lost, day, "%s brought supplies to %s. %s" % [ship.name, lost.name,
			"Its people think better of Sol." if counts else "It already has all it can use this year."])
	report.then(_heard_unloaded.bind(ship, star))
	report.then(_heard_aid.bind(sim, lost))


func _heard_unloaded(ship: Ship, star: int) -> void:
	if ship.aid_star == star:
		ship.aid_star = -1
	if ship.ordered_star == star:
		ship.ordered_star = 0


func _heard_aid(sim: Simulation, lost: Lost) -> void:
	if lost.aid_known:
		return
	lost.aid_known = true
	_act(sim, RegimeDrift.AID, "sent aid to a lost colony")


func _guard(sim: Simulation, lost: Lost, day: int) -> void:
	if lost.order == Order.OCCUPY or Combat.defenders(sim, lost.star, day).is_empty():
		lost.guard_days = 0
		return
	lost.guard_days += 1
	if lost.guard_days >= GUARD_DAYS and day - lost.protected >= Economy.YEAR:
		lost.protected = day
		_move(lost, PROTECTED)
		_tell(sim, lost, day, "The people of %s are glad of the frigate in their sky." % lost.name)


# ---------- A pact, and joining ----------

func _load_offer(sim: Simulation, lost: Lost, day: float) -> void:
	for ship in sim.ships:
		if ship.alive and not ship.laid_up and ship.role in ["envoy", "frigate"] and Uprisings._in_orbit(ship, 0, day):
			lost.aboard[ship.id] = true


func _talk(sim: Simulation, lost: Lost, day: int) -> void:
	if day >= lost.talks_end:
		_settle(sim, lost, day)
		return
	if lost.talks_end < INF:
		return
	_load_offer(sim, lost, day)
	for id: int in lost.aboard:
		var ship := sim.ships[id]
		if ship.alive and Uprisings._in_orbit(ship, lost.star, day):
			lost.talks_end = day + TALKS_DAYS
			_tell(sim, lost, day, "%s has brought your offer to %s. Talks have begun." % [ship.name, lost.name])
			return


func _settle(sim: Simulation, lost: Lost, day: int) -> void:
	var joining := lost.order == Order.JOIN
	lost.order = Order.NONE
	lost.talks_end = INF
	if lost.goodwill < (JOIN_AT if joining else PACT_AT):
		_tell(sim, lost, day, "%s has turned your offer down. It doesn't trust Sol enough." % lost.name, "hos")
		return
	if not joining:
		lost.pact = day
		lost.last_load = maxf(lost.last_load, day - Economy.YEAR / 2.0)
		_tell(sim, lost, day, "PACT: %s and Sol sign a pact. Its trade brings the fleet money each year. It counts on a load of supplies a year." %
				lost.name).then(_heard_pact.bind(sim, lost))
		return
	lost.fate = Fate.JOINED
	var colony := _annex(sim, lost, day)
	colony.loyalty = JOINED_LOYALTY
	colony.unrest = 10.0
	colony.has_say = true
	colony.quota = Uprisings.CHARTER_QUOTA
	colony.record(day)
	_tell(sim, lost, day, "JOINED: %s joins Sol of its own will. It keeps half of what it makes, and has a say in the council." %
			lost.name).then(_heard_joined.bind(sim, lost))


func _heard_pact(sim: Simulation, lost: Lost) -> void:
	lost.pact_heard = sim.now
	sim.government.factions_feel(PACT_FEELINGS)
	_act(sim, RegimeDrift.PACT, "made a pact with %s" % lost.name)
	Chronicle.note(sim, Chronicle.Kind.LOST_COLONY, "%s made a pact with Sol." % lost.name)


func _heard_joined(sim: Simulation, lost: Lost) -> void:
	_heard_ours(sim, lost)
	sim.government.factions_feel(JOINED_FEELINGS)
	_act(sim, RegimeDrift.JOINED, "won over a lost colony")
	sim.news.post(sim, "won_over", null, lost.star)
	Chronicle.note(sim, Chronicle.Kind.LOST_COLONY, "%s, lost since the Rush, chose to join Sol." % lost.name)


# Each anniversary: kept, they think better of Sol; forgotten, worse.
func _pact_year(sim: Simulation, lost: Lost, day: int) -> void:
	if day - lost.last_load < Economy.YEAR:
		_move(lost, PACT_YEARLY)
		_tell(sim, lost, day, "The pact with %s has held another year." % lost.name)
		return
	_move(lost, NEGLECT)
	if lost.goodwill >= PACT_ENDS:
		_tell(sim, lost, day, "%s has had no supplies from Sol in a year, whatever the pact says." % lost.name, "hos")
		return
	lost.pact = -1.0
	if lost.order == Order.JOIN:
		lost.order = Order.NONE
	_tell(sim, lost, day, "PACT ENDED: %s has had no supplies from Sol in a year, and calls the pact dead." % lost.name, "hos").then(
			_heard_pact_ended.bind(lost))


func _heard_pact_ended(lost: Lost) -> void:
	lost.pact_heard = -1.0


# ---------- Occupation ----------

# Frigates whose commanding officers will do it must hold orbit long enough.
func _press(sim: Simulation, lost: Lost, day: int) -> void:
	if day < lost.arrives:
		return
	var willing := 0
	var first: Ship
	for ship in sim.uprisings._frigates(sim, lost.star, day):
		var who := ship.captain if ship.captain >= 0 else -1 - ship.id
		if not lost.asked.has(who):
			var captain := sim.roster.captain_of(ship)
			lost.asked[who] = _rng.next() < Uprisings.refuse_chance(captain, null)
			if lost.asked[who]:
				_tell(sim, lost, day, "REFUSED: %s of %s will not take %s from its people. Another ship must do it, or you must find another way." % [
						captain.name if captain else "the first officer", ship.name, lost.name], "hos").then(
						_heard_refused.bind(sim, lost, ship.name))
		if not lost.asked[who]:
			willing += 1
			if first == null:
				first = ship
	lost.troop_days = lost.troop_days + 1 if willing > 0 and Landings.regiments(sim, lost.star, day).size() >= REGIMENTS[lost.size()] else 0
	if lost.troop_days >= TROOP_DAYS:
		_occupy(sim, lost, first, day, true)
		return
	lost.days = lost.days + 1 if willing >= FRIGATES[lost.size()] else 0
	if lost.days >= DAYS[lost.size()]:
		_occupy(sim, lost, first, day)


func _heard_refused(sim: Simulation, lost: Lost, ship_name: String) -> void:
	sim.news.post(sim, "refused_fire", null, lost.star, {"ship": ship_name})


func _occupy(sim: Simulation, lost: Lost, ship: Ship, day: int, with_troops := false) -> void:
	var bitter := lost.goodwill < BITTER
	var dead := lost.people * ((TROOP_DEAD_BITTER if bitter else TROOP_DEAD) if with_troops else DEAD_BITTER if bitter else DEAD)
	lost.people -= dead
	lost.fate = Fate.OCCUPIED
	if with_troops:
		sim.records.note_all(ServiceRecords.Kind.LANDING, Landings.regiments(sim, lost.star, day), lost.star, day,
				day + sim.courier_delay(lost.star, 0.0))
	sim.records.note_campaign("Occupation of " + lost.name, ServiceRecords.present(sim, lost.star, day), lost.star, day,
			day + sim.courier_delay(lost.star, 0.0))
	var colony := _annex(sim, lost, day)
	colony.loyalty = TROOP_LOYALTY if with_troops else OCCUPIED_LOYALTY
	colony.unrest = OCCUPIED_UNREST
	colony.occupied = day
	colony.petitioned = day
	colony.record(day)
	_tell(sim, lost, day, "OCCUPIED: %s have taken %s for Sol. About %s people are dead. Without a frigate or troops on guard it won't stay quiet." % [
			("troops covered by %s" if with_troops else "%s and the frigates with it") % ship.name, lost.name, Colony.people_text(dead)], "hos").then(_heard_occupied.bind(sim, lost, lost.pact >= 0.0))


func _heard_occupied(sim: Simulation, lost: Lost, betrayed: bool) -> void:
	_heard_ours(sim, lost)
	var gov := sim.government
	gov.factions_feel(OCCUPIED_FEELINGS)
	sim.economy.windfall(STORES[lost.size()])
	gov.drift.shift(RegimeDrift.OCCUPIED, sim.now, "occupied a lost colony")
	gov.conduct.add(RegimeDrift.OCCUPIED, sim.now, "occupied %s" % lost.name, betrayed or _wants_talks(lost))
	for other in list:
		if other.is_active():
			_move(other, WORD_GOODWILL)
			other.known_goodwill = maxf(0.0, other.known_goodwill + WORD_GOODWILL)
	for colony in sim.economy.colonies:
		if colony.star.id != lost.star:
			sim.uprisings.shock(sim, colony, WORD_LOYALTY)
	for rival in sim.rivals.list:
		rival.change_trust(WORD_TRUST, sim.now)
		if betrayed:
			rival.credibility = clampf(rival.credibility + BROKEN_WORD, 0.0, 100.0)
	if betrayed:
		sim.credibility.changes.append([sim.now, -1, BROKEN_WORD, "occupied a world under a pact"])
	sim.news.post(sim, "occupied", null, lost.star)
	Chronicle.note(sim, Chronicle.Kind.LOST_COLONY, "The fleet took %s by force." % lost.name)


# The world becomes one of ours, with the people it has.
func _annex(sim: Simulation, lost: Lost, day: int) -> Colony:
	var star := sim.stars[lost.star]
	star.outpost = true
	var colony := sim.economy.found_colony(sim, star, star.main_body, day)
	colony.population = lost.people
	colony.stage = lost.stage()
	sim.economy._update_hubs(sim)
	return colony


func _heard_ours(sim: Simulation, lost: Lost) -> void:
	lost.over = true
	sim.stars[lost.star].outpost_known = true


func _act(sim: Simulation, weight: float, what: String) -> void:
	sim.government.drift.shift(weight, sim.now, what)
	sim.government.conduct.add(weight, sim.now, what)


# ---------- Rivals ----------

# A rival nearby may make ready to take the world, and does a quarter later. A pact or a frigate
# in orbit stops it.
func _covet(sim: Simulation, lost: Lost, day: int) -> void:
	if lost.suitor:
		if lost.pact >= 0.0 or not Combat.defenders(sim, lost.star, day).is_empty() or not _may_covet(sim, lost.suitor, lost.star):
			_tell(sim, lost, day, "%s has given up on %s." % [Rivals._capitalized(lost.suitor.name), lost.name]).then(_heard_safe.bind(lost))
			lost.suitor = null
			lost.takes = INF
		elif day >= lost.takes:
			lost.fate = Fate.TAKEN
			_tell(sim, lost, day, "TAKEN: %s has landed at %s and calls it its own." % [Rivals._capitalized(lost.suitor.name), lost.name],
					"hos").then(_heard_taken.bind(sim, lost, lost.suitor))
		return
	if day % QUARTER != 0 or lost.pact >= 0.0 or _rng.next() >= COVET or not Combat.defenders(sim, lost.star, day).is_empty():
		return
	for rival in sim.rivals.list:
		if _may_covet(sim, rival, lost.star) and (lost.suitor == null or rival.reach[lost.star] < lost.suitor.reach[lost.star]):
			lost.suitor = rival
	if lost.suitor:
		lost.takes = day + QUARTER
		_tell(sim, lost, day, "WARNING: ships of %s circle %s. It means to take it by about Day %d. A frigate in orbit or a pact would stop it." % [
				lost.suitor.name, lost.name, roundi(lost.takes)], "hos").then(_heard_suitor.bind(lost))


static func _may_covet(sim: Simulation, rival: Rival, star: int) -> bool:
	return rival.intention in COVETERS and rival.reach[star] <= COVET_JUMPS and sim.diplomacy.treaty_with(rival) == null


func _heard_suitor(lost: Lost) -> void:
	lost.suitor_known = true


func _heard_safe(lost: Lost) -> void:
	lost.suitor_known = false


func _heard_taken(sim: Simulation, lost: Lost, rival: Rival) -> void:
	lost.over = true
	Chronicle.note(sim, Chronicle.Kind.LOST_COLONY, "%s landed at %s before Sol could." % [rival.name, lost.name])
	var star := sim.stars[lost.star]
	star.rival = rival.id
	if star.rival_claim >= 0:
		sim.rivals.by_id(star.rival_claim).claims.erase(star.id)
	star.rival_claim = -1
	star.rival_claim_known = -1
	rival.systems.append(star.id)
	rival.reach = sim.count_hops(rival.systems)
	sim.government.withdraw_for(sim, star.id, "%s has taken it." % Rivals._capitalized(rival.name))
	sim.government.lose_confidence(sim, TAKEN_CONFIDENCE)


# ---------- What the screens say ----------

static func goodwill_word(goodwill: float) -> String:
	return "Bitter" if goodwill < BITTER else "Wary" if goodwill < PACT_AT else "Friendly" if goodwill < JOIN_AT else "Ready to join"


func text(sim: Simulation, lost: Lost) -> String:
	var lines: Array[String] = ["About %s people, cut off since the Rush. %s" % [Colony.people_text(lost.people), STORY_TEXT[lost.story]],
		"Toward Sol, when last heard from: %s (%d of 100)." % [goodwill_word(lost.known_goodwill).to_lower(), roundi(lost.known_goodwill)]]
	if lost.pact_heard >= 0.0:
		lines.append("Under a pact since Day %d. It counts on a load of supplies a year." % roundi(lost.pact_heard))
	var coming := loads_coming(sim, lost)
	if coming:
		lines.append("%d load%s of aid on the way." % [coming, "" if coming == 1 else "s"])
	match lost.order:
		Order.OCCUPY:
			lines.append("Ordered: occupy it. That takes %d frigates in orbit for %d days, or %d troop transport%s and a frigate for %d." % [FRIGATES[lost.size()], DAYS[lost.size()],
					REGIMENTS[lost.size()], "" if REGIMENTS[lost.size()] == 1 else "s", TROOP_DAYS])
		Order.PACT, Order.JOIN:
			lines.append("Offered: %s. An envoy ship or a frigate must carry the offer from Sol." % (
					"a pact" if lost.order == Order.PACT else "a place among Sol's worlds"))
	if lost.suitor_known:
		lines.append("A rival means to take it. A frigate in orbit or a pact would stop that.")
	return "\n".join(lines)
