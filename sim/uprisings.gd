class_name Uprisings
extends RefCounted
## A colony turned down too often takes its port into its own hands: nothing leaves it, and its
## shipyard stops. The council says what it wants done, in the manner of the state, but the
## Admiral picks the means. The choice travels by courier, and ships must be there to carry it out.

## A colony rises when it is working slowly, below this loyalty and at this unrest, and this long
## after it slowed down. One that was crushed stays quiet at least a year.
const LOYALTY := 30.0
const UNREST := 25.0
const SLOW_DAYS := 180.0
const QUIET_DAYS := 365.0

## Talks on a charter: how long they take, and the chance they succeed, which rises with loyalty.
const TALKS_DAYS := 30
const CHARTER_CHANCE := 0.3
const CHARTER_PER_LOYALTY := 1.0 / 50.0
const CHARTER_ENVOY_SHIP := 0.15
const CHARTER_LOYALTY := 25.0
## A chartered colony sends home only this share of what it makes.
const CHARTER_QUOTA := 0.5
const CHARTER_FEELINGS := {Councillor.Faction.HAWKS: -4.0, Councillor.Faction.DOVES: 4.0}

## Frigates that close the port for this long bring it to an answer. Its chance of giving in rises
## with its loyalty and with each frigate after the first.
const PRESSURE_DAYS := 60
const PRESSURE_PER_LOYALTY := 1.0 / 35.0
const PRESSURE_PER_FRIGATE := 0.1
const PRESSURE_COST := -5.0
const HARDENS := -10.0

## Force: what it does there, and at every other colony as the news arrives.
const KILLED := 0.15
const CRUSHED_LOYALTY := 5.0
const ELSEWHERE := -12.0
const FORCE_FEELINGS := {Councillor.Faction.HAWKS: 3.0, Councillor.Faction.DOVES: -8.0}

const CALM_UNREST := 40.0
## The chance that a captain refuses to fire on a colony.
const REFUSES := 0.1
const REFUSES_FIRST_OFFICER := 0.2
const REFUSES_TRAITS := {
	Officer.Trait.HUMANITARIAN: 0.45, Officer.Trait.CAUTIOUS: 0.25, Officer.Trait.BY_THE_BOOK: -0.05,
	Officer.Trait.BOLD: -0.05, Officer.Trait.GLORY_SEEKER: -0.1,
}
## Captains who have guarded the colony this long know its people.
const KNOWS_THEM_DAYS := 180
const REFUSES_FRIENDS := 0.25

## The council and the news media hear of an uprising this long after the Admiral, who may play it down
## until then: no mandate, no headline and time to talk. Each month people may talk, with this chance
## by regime: the first time there are rumors, and the second time it comes out. A frigate there, or on
## its way, makes talk likelier. It is certain to come out if force is used, or if the colony leaves.
const BRIEF_DAYS := 10.0
const TALK_DAYS := 30
const COMES_OUT: Array[float] = [0.06, 0.09, 0.15, 0.18, 0.21]
const FRIGATE_TALK := 1.5
## What telling the council late costs in Confidence. It isn't a misreport.
const LATE_CONFIDENCE := 2.0

## Days on the spot the council allows for when it sets a date.
const DAYS_THERE := 120.0

enum Choice { NONE, PROMISE, CHARTER, PRESSURE, FORCE, LET_GO }
enum Outcome { NONE, PROMISE, CHARTER, GAVE_IN, CRUSHED, LOST, INDEPENDENT }
const ORDERS: Array[String] = [
	"You have given no orders.",
	"You promised it %s. It gives back the port once that is there",
	"You offered a charter. Send an envoy ship or a frigate from Sol to carry the offer",
	"Frigates in orbit are to close the port until it gives in",
	"Frigates in orbit are to take the port by force",
	"You have told it that it may go its own way",
]


class Uprising:
	extends RefCounted
	var colony: Colony
	var star: int
	var demand: Separatism.Demand
	var began: float
	var heard: float
	var choice := Choice.NONE
	var sent := 0.0
	## When the choice reaches the colony.
	var arrives := INF
	## Ships that were at Sol after a charter was offered, by id: they carry the offer.
	var aboard := {}
	var talks_end := INF
	var envoy_ship := false
	## The colony has turned the offer down, whether or not headquarters has heard.
	var turned_away := false
	## Days the port has been closed, or the colony guarded as promised.
	var days := 0
	## Whoever was asked to use force, by officer id, or by −1 − the ship's id for a first officer:
	## true if they refused. Nobody is asked twice.
	var asked := {}
	var outcome := Outcome.NONE
	var ended_heard := INF
	var mandate: Mandate
	## The council knows of it; or the Admiral told the council it was a small dispute.
	var briefed := false
	var played_down := false
	## People have begun to talk about it.
	var rumored := false
	## The day it warned that it would leave, and whether headquarters has heard.
	var warned := INF
	var warning_heard := false
	## The day it declared independence, and whether the Admiral had let it go.
	var declared := INF
	var let_go := false
	## Frigates have closed its port.
	var pressed := false
	## Goes up with each piece of news, so that its card is redrawn.
	var news := 0

	func is_active() -> bool:
		return outcome == Outcome.NONE


var list: Array[Uprising] = []
## Loyalty that other colonies will lose when word reaches them: [day, colony, amount].
var _shocks: Array = []
var _rng: SimRng
## Its own stream, so that playing an uprising down changes nothing else.
var _council_rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 71 + 41)
	_council_rng = SimRng.new(sim.seed_value * 83 + 53)


func at(star: int) -> Uprising:
	for uprising in list:
		if uprising.star == star and uprising.is_active():
			return uprising
	return null


## The uprisings going on as far as headquarters has heard.
func known(sim: Simulation) -> Array[Uprising]:
	return list.filter(func(u: Uprising) -> bool: return sim.now >= u.heard and sim.now < u.ended_heard)


func known_at(sim: Simulation, star: int) -> Uprising:
	for uprising in known(sim):
		if uprising.star == star:
			return uprising
	return null


## Whether a colony has reached the point of taking its port. At most one is in revolt at a time.
func consider(sim: Simulation, colony: Colony, day: int) -> void:
	if (not colony.slowdown or colony.turned_down == 0 or colony.loyalty >= LOYALTY or colony.unrest < UNREST
			or day < colony.slowed + SLOW_DAYS or day < colony.crushed + QUIET_DAYS
			or sim.rivals.blockades.at(colony.star.id) != null
			or list.any(func(u: Uprising) -> bool: return u.is_active())):
		return
	rise(sim, colony, day)


func rise(sim: Simulation, colony: Colony, day: int) -> Uprising:
	var uprising := Uprising.new()
	uprising.colony = colony
	uprising.star = colony.star.id
	uprising.demand = colony.last_demand as Separatism.Demand
	uprising.began = day
	uprising.heard = day + sim.courier_delay(uprising.star, 0.0)
	list.append(uprising)
	colony.unrest = 100.0
	_tell(sim, uprising, day, "UPRISING at %s: its people have taken the port. Nothing leaves it until they are heard. They want %s." % [
			colony.name, demand_text(uprising)], "hos").then(_heard_uprising.bind(sim, uprising))
	return uprising


func _heard_uprising(sim: Simulation, uprising: Uprising) -> void:
	uprising.heard = sim.now


# The council and the news media learn of an uprising, and the council says what it wants.
func _brief(sim: Simulation, uprising: Uprising) -> void:
	uprising.briefed = true
	uprising.news += 1
	sim.news.post(sim, "uprising", null, uprising.star)
	if sim.government.refusals.rests(Mandate.Kind.UPRISING, sim.now):
		return
	uprising.mandate = sim.government.add_mandate(sim, Mandate.Kind.UPRISING, uprising.star, -1, "The council answers the uprising", DAYS_THERE)


## Whether the Admiral can still tell the council that it is a small dispute.
static func can_play_down(uprising: Uprising) -> bool:
	return not uprising.briefed and not uprising.played_down


func play_down(sim: Simulation, uprising: Uprising) -> void:
	if not can_play_down(uprising):
		return
	uprising.played_down = true
	sim.add_log(sim.now, "You tell the council there is a small dispute over the port at %s." % uprising.colony.name, "cmd")


## The council finds out how bad it was. While it goes on, the council then gives its mandate.
func come_out(sim: Simulation, uprising: Uprising, how: String, goes_on := true) -> void:
	if not uprising.played_down or uprising.briefed:
		return
	sim.readiness.misled(sim, sim.now, "%s You had told the council it was a small dispute." % how)
	sim.opinion.move(sim, Opinion.LIED, 0.0, "played down an uprising")
	if goes_on:
		_brief(sim, uprising)
	uprising.briefed = true


# The council's side of an uprising that headquarters knows of.
func _tell_council(sim: Simulation, uprising: Uprising, day: int) -> void:
	if uprising.briefed:
		return
	if not uprising.played_down:
		if day >= uprising.heard + BRIEF_DAYS:
			_brief(sim, uprising)
	elif day > uprising.heard and (day - ceili(uprising.heard)) % TALK_DAYS == 0 and _council_rng.next() < talk_chance(sim, uprising):
		if not uprising.rumored:
			uprising.rumored = true
			uprising.news += 1
			sim.send_report(day, "RUMORS: journalists hear that something is wrong at %s%s. Next time the council will know." % [
					uprising.colony.name, ", and ask why a frigate was sent there" if _frigate_sent(sim, uprising) else ""], "hos", true)
			return
		come_out(sim, uprising, "Travelers from %s say its people have held the port for %d days." % [
				uprising.colony.name, roundi(sim.now - uprising.began)])


## The chance each month that people talk about an uprising the Admiral has played down.
func talk_chance(sim: Simulation, uprising: Uprising) -> float:
	return COMES_OUT[sim.government.regime()] * (FRIGATE_TALK if _frigate_sent(sim, uprising) else 1.0)


## Days until people may next talk about it.
static func next_talk(uprising: Uprising, now: float) -> int:
	return TALK_DAYS - posmod(floori(now) - ceili(uprising.heard), TALK_DAYS)


static func _frigate_sent(sim: Simulation, uprising: Uprising) -> bool:
	return sim.ships.any(func(s: Ship) -> bool: return s.role == "frigate" and not s.gone and s.ordered_star == uprising.star)


static func can_own_up(uprising: Uprising) -> bool:
	return uprising.played_down and not uprising.briefed


## The Admiral tells the council after all, before it finds out.
func own_up(sim: Simulation, uprising: Uprising) -> void:
	if not can_own_up(uprising):
		return
	sim.add_log(sim.now, "You tell the council that the dispute at %s is an uprising. It asks why it hears so late." % uprising.colony.name, "cmd")
	sim.government.lose_confidence(sim, minf(LATE_CONFIDENCE, maxf(0.0, sim.government.confidence - 1.0)))
	_brief(sim, uprising)


static func demand_text(uprising: Uprising) -> String:
	return Separatism.PROMISES[uprising.demand] if can_promise(uprising) else "to govern themselves"


## Supplies and a guard can still be promised. A colony that asked for more now wants a charter.
static func can_promise(uprising: Uprising) -> bool:
	return uprising.demand in [Separatism.Demand.SUPPLIES, Separatism.Demand.PROTECTION]


## The Admiral picks the means, or changes them.
func choose(sim: Simulation, uprising: Uprising, choice: Choice) -> void:
	# It may be over already: headquarters can only go by what it has heard.
	if sim.now >= uprising.ended_heard or uprising.choice == choice or choice == Choice.PROMISE and not can_promise(uprising):
		return
	uprising.choice = choice
	uprising.sent = sim.now
	uprising.arrives = sim.now + sim.courier_delay(uprising.star, 0.0)
	uprising.aboard.clear()
	uprising.talks_end = INF
	uprising.turned_away = false
	uprising.days = 0
	if choice == Choice.CHARTER:
		_load_offer(sim, uprising, sim.now)
	sim.add_log(sim.now, "%s: %s." % [uprising.colony.name, orders_text(uprising).trim_suffix(".")], "cmd")


static func orders_text(uprising: Uprising) -> String:
	var text := ORDERS[uprising.choice]
	if uprising.choice == Choice.NONE:
		return text
	if uprising.choice == Choice.PROMISE:
		text = text % Separatism.PROMISES[uprising.demand]
	return "%s. Word reaches it on Day %d." % [text, roundi(uprising.arrives)]


func run_day(sim: Simulation, day: int) -> void:
	for shock: Array in _shocks:
		if day >= shock[0]:
			sim.separatism.move(shock[1], shock[2])
	_shocks = _shocks.filter(func(s: Array) -> bool: return day < s[0])
	for uprising in known(sim):
		_tell_council(sim, uprising, day)
	for uprising in list:
		if uprising.is_active():
			_run(sim, uprising, day)


## Another colony hears of something that costs its loyalty, once a courier gets there.
func shock(sim: Simulation, colony: Colony, amount: float) -> void:
	_shocks.append([sim.now + sim.courier_delay(colony.star.id, 0.0), colony, amount])


func _run(sim: Simulation, uprising: Uprising, day: int) -> void:
	var colony := uprising.colony
	if not sim.economy.colonies.has(colony):
		uprising.outcome = Outcome.LOST
		uprising.ended_heard = day
		return
	colony.unrest = 100.0
	sim.rivals.blockades._stop_work(sim, uprising.star, day)
	# It has left, though Sol hasn't heard: nothing the Admiral sends changes that.
	if uprising.declared < INF:
		return
	sim.independence.consider(sim, uprising,
			uprising.talks_end < INF and not uprising.turned_away or not _frigates(sim, uprising.star, day).is_empty(), day)
	if uprising.declared < INF:
		return
	if uprising.choice == Choice.CHARTER:
		if not uprising.turned_away:
			_carry_charter(sim, uprising, day)
		return
	if day < uprising.arrives:
		return
	match uprising.choice:
		Choice.PROMISE:
			if uprising.demand == Separatism.Demand.SUPPLIES:
				if colony.supplies > 0.0:
					_kept_promise(sim, uprising, day)
			elif not Combat.defenders(sim, uprising.star, day).is_empty():
				uprising.days += 1
				if uprising.days >= Separatism.GUARD_DAYS:
					_kept_promise(sim, uprising, day)
		Choice.PRESSURE:
			var frigates := _frigates(sim, uprising.star, day)
			if not frigates.is_empty():
				uprising.days += 1
				uprising.pressed = true
				if uprising.days >= PRESSURE_DAYS:
					_answer_pressure(sim, uprising, frigates.size(), day)
		Choice.FORCE:
			_use_force(sim, uprising, day)
		Choice.LET_GO:
			sim.independence.declare(sim, uprising, day, true)


# Fit frigates in orbit there.
func _frigates(sim: Simulation, star: int, day: int) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up and not s.damaged and _in_orbit(s, star, day))


static func _in_orbit(ship: Ship, star: int, day: float) -> bool:
	var state := ship.track.state_at(day)
	return state.kind == Leg.Kind.STAY and state.star == star and state.f <= 0.0


# ---------- A promise ----------

# Other colonies see that taking the port works: any with a grievance may ask again at once.
func _kept_promise(sim: Simulation, uprising: Uprising, day: int) -> void:
	_calm(uprising.colony)
	sim.separatism.move(uprising.colony, Separatism.GRANTED)
	for other in sim.economy.colonies:
		if other != uprising.colony:
			other.petitioned = -INF
	_end(sim, uprising, Outcome.PROMISE, day, "%s has %s, and has given back the port. Other colonies take note." % [
			uprising.colony.name, Separatism.PROMISES[uprising.demand]], "calmed")


# ---------- A charter ----------

func _carry_charter(sim: Simulation, uprising: Uprising, day: int) -> void:
	if day >= uprising.talks_end:
		_settle_charter(sim, uprising, day)
		return
	if uprising.talks_end < INF:
		return
	_load_offer(sim, uprising, day)
	for id: int in uprising.aboard:
		var ship := sim.ships[id]
		if ship.alive and _in_orbit(ship, uprising.star, day):
			uprising.talks_end = day + TALKS_DAYS
			uprising.envoy_ship = ship.role == "envoy"
			_tell(sim, uprising, day, "%s has brought the offer of a charter to %s. Talks have begun." % [ship.name, uprising.colony.name], "rep")
			return


# Every envoy ship and frigate at Sol takes a copy of the offer, so whichever is sent carries it.
func _load_offer(sim: Simulation, uprising: Uprising, day: float) -> void:
	for ship in sim.ships:
		if ship.alive and not ship.laid_up and ship.role in ["envoy", "frigate"] and _in_orbit(ship, 0, day):
			uprising.aboard[ship.id] = true


static func charter_chance(loyalty: float, envoy_ship: bool) -> float:
	return clampf(CHARTER_CHANCE + loyalty * CHARTER_PER_LOYALTY + (CHARTER_ENVOY_SHIP if envoy_ship else 0.0), 0.0, 0.95)


func _settle_charter(sim: Simulation, uprising: Uprising, day: int) -> void:
	var colony := uprising.colony
	if _rng.next() >= charter_chance(colony.loyalty, uprising.envoy_ship):
		uprising.turned_away = true
		_tell(sim, uprising, day, "%s has turned down the charter. The port stays shut. You can offer again." % colony.name, "hos").then(
				_heard_refusal.bind(uprising))
		return
	_calm(colony)
	colony.has_say = true
	colony.quota = CHARTER_QUOTA
	sim.separatism.move(colony, CHARTER_LOYALTY)
	_end(sim, uprising, Outcome.CHARTER, day, "%s has accepted a charter. It governs itself from now on, and sends home half of what it makes." % colony.name,
			"charter").then(_heard_charter.bind(sim, uprising))


func _heard_refusal(uprising: Uprising) -> void:
	if uprising.turned_away:
		uprising.choice = Choice.NONE


func _heard_charter(sim: Simulation, uprising: Uprising = null) -> void:
	sim.government.factions_feel(CHARTER_FEELINGS)
	sim.government.drift.shift(RegimeDrift.CHARTER, sim.now, "gave a colony a charter")
	sim.government.conduct.add(RegimeDrift.CHARTER, sim.now, "gave %s a charter" % (uprising.colony.name if uprising else "a colony"),
			_wanted_by(uprising, Councillor.Faction.HAWKS))


# Whether the council, and which side of it, told the Admiral how to end an uprising.
static func _wanted_by(uprising: Uprising, faction: Councillor.Faction) -> bool:
	return uprising != null and uprising.mandate != null and not uprising.mandate.refused and uprising.mandate.sponsor() == faction


# ---------- A show of force ----------

static func pressure_chance(loyalty: float, frigates: int) -> float:
	return clampf(loyalty * PRESSURE_PER_LOYALTY + (frigates - 1) * PRESSURE_PER_FRIGATE, 0.0, 0.95)


func _answer_pressure(sim: Simulation, uprising: Uprising, frigates: int, day: int) -> void:
	var colony := uprising.colony
	if _rng.next() >= pressure_chance(colony.loyalty, frigates):
		uprising.days = 0
		sim.separatism.move(colony, HARDENS)
		_tell(sim, uprising, day, "%s holds out with its port closed, and feeling against Sol grows." % colony.name, "hos")
		return
	_calm(colony)
	sim.separatism.move(colony, PRESSURE_COST)
	_end(sim, uprising, Outcome.GAVE_IN, day, "%s has given in and opened its port. Nothing it asked for has been settled." % colony.name, "calmed")


# ---------- Force ----------

## The chance that whoever commands a ship refuses to fire on a colony.
static func refuse_chance(captain: Officer, colony: Colony) -> float:
	if captain == null:
		return REFUSES_FIRST_OFFICER
	var chance := REFUSES
	for its_trait: Officer.Trait in REFUSES_TRAITS:
		if captain.traits.has(its_trait):
			chance += REFUSES_TRAITS[its_trait]
	if colony and colony.guards.get(captain, 0) >= KNOWS_THEM_DAYS:
		chance += REFUSES_FRIENDS
	return clampf(chance, 0.0, 0.95)


# Each captain there is asked once. The first who doesn't refuse takes the port.
func _use_force(sim: Simulation, uprising: Uprising, day: int) -> void:
	for ship in _frigates(sim, uprising.star, day):
		var who := ship.captain if ship.captain >= 0 else -1 - ship.id
		if uprising.asked.has(who):
			continue
		var captain := sim.roster.captain_of(ship)
		var refuses := _rng.next() < refuse_chance(captain, uprising.colony)
		uprising.asked[who] = refuses
		if not refuses:
			_crush(sim, uprising, ship, day)
			return
		_tell(sim, uprising, day, "REFUSED: %s of %s will not fire on the people of %s. Another ship must do it, or you must find another way." % [
				captain.name if captain else "the first officer", ship.name, uprising.colony.name], "hos").then(
				_heard_refused_fire.bind(sim, uprising, ship.name))


func _heard_refused_fire(sim: Simulation, uprising: Uprising, ship_name: String) -> void:
	come_out(sim, uprising, "An officer at %s refused to fire on its people." % uprising.colony.name)
	sim.news.post(sim, "refused_fire", null, uprising.star, {"ship": ship_name})


func _crush(sim: Simulation, uprising: Uprising, ship: Ship, day: int) -> void:
	var colony := uprising.colony
	var dead := colony.population * KILLED
	colony.population -= dead
	colony.unrest = 0.0
	colony.loyalty = minf(colony.loyalty, CRUSHED_LOYALTY)
	colony.slowdown = false
	colony.turned_down = 0
	colony.crushed = day
	colony.petitioned = day
	sim.records.note_campaign("Pacification of " + colony.name, ServiceRecords.present(sim, uprising.star, day),
			uprising.star, day, day + sim.courier_delay(uprising.star, 0.0))
	_end(sim, uprising, Outcome.CRUSHED, day, "%s has taken the port of %s by force. About %s people are dead. The port is open." % [
			ship.name, colony.name, Colony.people_text(dead)], "crushed").then(_heard_crushed.bind(sim, colony))


func _heard_crushed(sim: Simulation, colony: Colony) -> void:
	sim.government.factions_feel(FORCE_FEELINGS)
	sim.government.drift.shift(RegimeDrift.CRUSHED, sim.now, "crushed an uprising")
	var over := list.filter(func(u: Uprising) -> bool: return u.colony == colony)
	sim.government.conduct.add(RegimeDrift.CRUSHED, sim.now, "took the port of %s by force" % colony.name,
			_wanted_by(over.back() if over else null, Councillor.Faction.DOVES))
	for other in sim.economy.colonies:
		if other != colony:
			shock(sim, other, ELSEWHERE)


# ---------- How it ends ----------

static func _calm(colony: Colony) -> void:
	colony.unrest = CALM_UNREST
	colony.turned_down = 0


func _end(sim: Simulation, uprising: Uprising, outcome: Outcome, day: int, text: String, headline: String) -> Simulation.Report:
	uprising.outcome = outcome
	uprising.colony.petitioned = maxf(uprising.colony.petitioned, day)
	uprising.colony.record(day)
	uprising.ended_heard = day + sim.courier_delay(uprising.star, 0.0)
	var report := _tell(sim, uprising, day, text, "hos" if outcome == Outcome.CRUSHED else "rep")
	report.then(_heard_end.bind(sim, uprising, outcome, headline))
	return report


func _heard_end(sim: Simulation, uprising: Uprising, outcome: Outcome, headline: String) -> void:
	if outcome == Outcome.CRUSHED:
		Chronicle.note(sim, Chronicle.Kind.REVOLT, "The fleet crushed the uprising at %s." % uprising.colony.name)
	elif outcome == Outcome.CHARTER:
		Chronicle.note(sim, Chronicle.Kind.REVOLT, "%s was given a charter after its uprising." % uprising.colony.name)
	if outcome == Outcome.CRUSHED:
		come_out(sim, uprising, "The fleet fired on %s." % uprising.colony.name, false)
	# What nobody heard of can't be over.
	if uprising.briefed or headline == "charter":
		sim.news.post(sim, headline, null, uprising.star)


# News from the colony, by courier.
func _tell(sim: Simulation, uprising: Uprising, day: float, text: String, type: String) -> Simulation.Report:
	var report := sim.send_report(day + sim.courier_delay(uprising.star, 0.0), "%s (Dated Day %d.)" % [text, roundi(day)], type, true)
	report.then(_heard_more.bind(uprising))
	return report


func _heard_more(uprising: Uprising) -> void:
	uprising.news += 1
