class_name Simulation
extends RefCounted
## The game's rules. Knows nothing about the screen: the interface reads this
## object's state and calls order_ship() and advance().
##
## Time is measured in game days. News travels only by courier, so the truth
## (stars, tracks) and what headquarters knows (last_known, *_known) differ.

const JUMP_DAYS := 7.0
## Time always moves in steps of this size, whatever the frame rate, so the same
## orders always give the same result.
const TICK_DAYS := 1.0 / 16.0
const UNREACHABLE := 1 << 30
const REPEAT_CONTACT_DAYS := 45
const RAIDER_PLAN_DAYS := 4000.0
const STARTING_RAIDERS := 2
const MAX_LOG := 1000
## In days.
const JUST_BEFORE := 1e-4
## The share of its hull a survey ship loses in a mishap.
const MISHAP_DAMAGE := 0.6

const STARTING_SHIPS: Array[Array] = [
	["Kestrel", "survey"], ["Wren", "survey"], ["Resolute", "frigate"], ["Providence", "colony"],
]

enum Effect { NONE, SURVEY_KNOWN, OUTPOST_KNOWN, ORDER_ACKNOWLEDGED, RAIDER_SIGHTED, SHIP_LOST, BATTLE,
		RAIDERS_JOINED, RIVAL_SIGHTED, RIVAL_CLAIM, RIVAL_HARASSED, RIVAL_ATTACK, RIVAL_ULTIMATUM, RIVAL_BLOCKADE }


## A line in the message log.
class LogEntry:
	var time: float
	var text: String
	## "cmd", "rep", "hos" or "news".
	var type: String
	## The battle it is about, or null.
	var battle: Battle
	## An Alerts.Kind if it is important, or -1.
	var kind := -1


## News on its way to headquarters.
class Report:
	var arrives: float
	var text: String
	var type: String
	## Important enough that it may stop the clock, which goes by its kind.
	var pauses := false
	var kind := Alerts.Kind.DECISION
	## What headquarters learns when it arrives.
	var effect := Effect.NONE
	var star := -1
	var ship: Ship
	var order: CourierOrder
	var raider: Raider
	## The rival state it is about, and its ships that were seen.
	var rival: Rival
	var detachment: Rival.Detachment
	## The rival ships sighted had been identified.
	var identified := false
	## A clan seen joining the raider's.
	var joined: Raider
	var day := 0
	## How many raider ships were counted.
	var count := 0
	var battle: Battle
	## The ship turned for home to be repaired, at this yard.
	var went_home := false
	var yard := 0
	## The ship has been repaired.
	var repaired := false
	## Torpedo salvos it now has, or -1.
	var salvos := -1
	## The raiders seen looked damaged.
	var raider_damaged := false
	## Where a repaired frigate is returning to, or -1.
	var back_to := -1
	## Where a ship that was told to explore says it will be next, or -1.
	var next_star := -1
	var stopped_exploring := false
	## Anything else that happens when it arrives, in order. Add to it with then().
	var on_arrival: Array[Callable] = []
	## How the mission of the ship went, if that is news.
	var mishap := false
	var success := false
	## The ship is on its way home for repairs.
	var turned_back := false

	## Adds something to happen when it arrives. A saved game has to be able to name it, so it is a
	## method of a part of the game whose name starts with "heard_" or "_heard_", with everything
	## it needs bound to it, and never a function written on the spot.
	func then(effect: Callable) -> void:
		assert(SaveGame.can_keep(effect), "A saved game can't keep this: use a method named heard_...")
		on_arrival.append(effect)


## Latest position headquarters has heard for a ship.
class KnownPosition:
	var time: float
	var state: TrackState


## Planned timing for an order, from the last known position.
class Estimate:
	var courier_days: int
	var out_days: float
	var jumps: int
	var in_days: float
	var arrival_day: float
	var report_days: int
	## The trip's fuel, or null without an economy, and the days a stop to refuel adds.
	var fuel: Fuel.Course
	var refuel_days := 0.0


var seed_value: int
var era: Era
var now := 0.0
var stars: Array[StarSystem]
## For each star, the ids of the stars within jump range.
var lanes: Array[PackedInt32Array] = []
## Jumps from Sol to each star.
var hops: PackedInt64Array
var ships: Array[Ship] = []
var raiders: Array[Raider] = []
## Null when only the movement rules are wanted.
var economy: Economy
## Supply routes and convoys. Null when there is no economy.
var freight: Freight
## The ships' captains. Null when there is no economy.
var roster: Roster
## Squadrons and battles. Null when there is no economy.
var combat: Combat
## The council the player answers to. Null when there is no economy.
var government: Government
## Quarterly readiness reports. Null when there is no economy.
var readiness: Readiness
## The rival states at the sector's edge. Null when there is no economy.
var rivals: Rivals
## The Director of Fleet Intelligence and the yearly threat assessment. Null when there is no economy.
var intel: Intel
var war: War
var diplomacy: Diplomacy
var credibility: Credibility
## What the colonies think of Sol. Null when there is no economy.
var separatism: Separatism
var uprisings: Uprisings
var independence: Independence
## Winning back colonies that rivals took by force. Null when there is no economy.
var retaking: Retaking
## People of the Rush who live on without Sol. Null when there is no economy.
var lost_colonies: LostColonies
## Troops, and the worlds they took from rivals. Null when there is no economy.
var landings: Landings
var open_war: OpenWar
var weariness: Weariness
var overtures: Overtures
var opinion: Opinion
## Headlines from the capital. Null when there is no economy.
var news: News
## Where the state started on the Force/Diplomacy axis: a Government.Regime.
var starting_regime := Government.Regime.REPUBLIC
## Events and Admirals for the epilogue. Null when there is no economy.
var chronicle: Chronicle
## What raiders want from the colonies.
var demands: Demands
## Small warships that guard the colonies.
var corvettes: Corvettes
## The council's old frigates.
var reserve: Reserve
## What each ship and officer has done, or null without an economy.
var records: ServiceRecords
## Medals for officers.
var awards: Awards
## Deuterium for crossing systems. Null when there is no economy.
var fuel: Fuel
var depots: Depots
## Routine the staff see to without asking.
var standing := StandingOrders.new()
## The review of this year ends the game. 0 for a game with no end.
var term_years := 0
## The term has ended. Time stands still unless the player plays on.
var term_over := false
## Where raiders and rivals have seen the Admiral's frigates lately.
var watch: FleetWatch
## Newest first.
var log_entries: Array[LogEntry] = []
## Goes up whenever something headquarters can see changes.
var revision := 0

var _tick := 0
var _unspent_days := 0.0
var _last_detection_day := 0
var _reports: Array[Report] = []
var _known_cache := {}
# The kinds of important news that came in the last step.
var _heard_cache: Array[Alerts.Kind] = []
var _patrol_rng: SimRng


## prototype_sector builds the original prototype's 40-star sector whatever the era,
## for checking against the prototype; games use the era's own sector.
## `regime` is where the state starts on the Force/Diplomacy axis: a Government.Regime.
## `term` is how many years the game lasts, or 0 for no end.
## Like every class here, it can be made with no arguments: that gives an empty one for SaveGame to fill.
func _init(p_seed := 0, era_name := "", with_economy := true, prototype_sector := false,
		regime := Government.Regime.REPUBLIC, term := 0) -> void:
	if era_name == "":
		return
	seed_value = p_seed
	_patrol_rng = SimRng.new(seed_value * 61 + 7)
	era = Era.by_name(era_name)
	if prototype_sector:
		stars = SectorGenerator.generate(seed_value)
	else:
		stars = SectorGenerator.generate(seed_value, era.star_count, era.sector_radius)
	SystemGenerator.settle_mars(stars[0], era.name)
	for a in stars:
		var near := PackedInt32Array()
		for b in stars:
			if b != a and a.distance_to(b) <= era.jump_range:
				near.append(b.id)
		lanes.append(near)
	hops = count_hops([0])
	for i in STARTING_SHIPS.size():
		ships.append(Ship.new(i, STARTING_SHIPS[i][0], STARTING_SHIPS[i][1]))
	_place_raiders()
	if with_economy:
		ships.append(Ship.new(ships.size(), "Juno", "cargo"))
		economy = Economy.new(self)
		freight = Freight.new()
		roster = Roster.new(self)
		combat = Combat.new(self)
		starting_regime = regime
		government = Government.new(self)
		readiness = Readiness.new(self)
		rivals = Rivals.new(self)
		intel = Intel.new(self)
		war = War.new(self)
		diplomacy = Diplomacy.new(self)
		credibility = Credibility.new(self)
		separatism = Separatism.new()
		uprisings = Uprisings.new(self)
		independence = Independence.new(self)
		retaking = Retaking.new(self)
		lost_colonies = LostColonies.new(self)
		landings = Landings.new(self)
		open_war = OpenWar.new(self)
		weariness = Weariness.new(self)
		overtures = Overtures.new(self)
		opinion = Opinion.new(self)
		news = News.new(self)
		watch = FleetWatch.new(stars.size(), era)
		chronicle = Chronicle.new(self)
		demands = Demands.new(self)
		reserve = Reserve.new(self)
		corvettes = Corvettes.new(self)
		records = ServiceRecords.new(self)
		awards = Awards.new(self)
		fuel = Fuel.new(self)
		depots = Depots.new(self)
		term_years = term
		watch.start(self)
	add_log(0.0, ("Command established at Sol. Era: %s (%s drives, jump range %s ly).%s Select a ship, "
			+ "click a star, then send orders. Orders and reports travel by courier.")
			% [era.name, era.drive, str(era.jump_range).trim_suffix(".0"),
			(" Government: %s." % government.regime_name() if government else "")
			+ (" Term: %d years." % term_years if term_years else "")], "cmd")
	if rivals:
		var held: Array[String] = []
		for rival in rivals.list:
			held.append("%s, from %s" % [rival.name, stars[rival.home].full_name()])
		add_log(0.0, "Rival states: %s. Their ships and intentions are unknown." % "; ".join(held), "cmd")


## Gives a new game its own luck. The seed has already set the sector, the rivals, the officers and
## the council; from here on accidents, battles and raiders' routes differ. Without this, the same
## seed and orders always give the same result, as tests need.
func vary_luck(luck: int) -> void:
	for stream in luck_streams():
		stream.vary(luck)
	# Raiders' routes are planned years ahead.
	for raider in raiders:
		var start := raider.track.legs[0].star
		raider.track.legs.clear()
		_wander(raider, start, -1, 0.0, RAIDER_PLAN_DAYS, _patrol_rng)


## Every source of random numbers used while the game runs.
func luck_streams() -> Array[SimRng]:
	var streams: Array[SimRng] = []
	for part: Object in [self, economy, freight, roster, combat, government, readiness, rivals,
			rivals.blockades if rivals else null, intel, war, diplomacy, credibility, watch, news, uprisings, independence, opinion,
			retaking, lost_colonies, landings, open_war, demands]:
		if part:
			for property in part.get_property_list():
				if property["class_name"] == &"SimRng":
					streams.append(part.get(property.name))
	return streams


# ---------- Commands and questions from the interface ----------

## Moves time forward. With stop_on_reports, stops early and returns true when an
## important report arrives, or only one of the kinds in stop_for if that is given.
func advance(days: float, stop_on_reports: bool, stop_for: Variant = null) -> bool:
	_unspent_days += days
	while _unspent_days >= TICK_DAYS:
		if term_over:
			_unspent_days = 0.0
			return true
		_unspent_days -= TICK_DAYS
		var important := tick()
		if term_over:
			# Before anything can be done that would change it.
			epilogue()
		if important and stop_on_reports and (stop_for == null
				or _heard_cache.any(func(kind: Alerts.Kind) -> bool: return kind in stop_for)):
			_unspent_days = 0.0
			return true
	return false


## True once the term has ended or the player's office has been abolished. The screen then stops the clock.
func is_over() -> bool:
	return term_over or government != null and government.ending != ""


## What the player leaves behind, or null while the game goes on. It is written once.
func epilogue() -> Epilogue:
	if not is_over():
		return null
	if chronicle.epilogue == null:
		chronicle.epilogue = Epilogue.write(self)
	return chronicle.epilogue


## Goes on after the end of the term, with no end.
func play_on() -> void:
	if not term_over or government.ending:
		return
	term_over = false
	term_years = 0
	chronicle.epilogue = null
	government.go_on(self)


## The first sentence of bad news still on its way, or "". Sightings are too common to be worth telling.
func news_to_come() -> String:
	for report in _reports:
		if report.pauses and report.arrives > now and report.type == "hos" and not report.text.begins_with("CONTACT"):
			var text := report.text.get_slice(". ", 0).trim_suffix(".") + "."
			if text.length() <= 160:
				return text
	return ""


## Moves time forward one step. Returns true if an important report arrived.
func tick() -> bool:
	_heard_cache.clear()
	_tick += 1
	var target := _tick * TICK_DAYS
	_apply_ship_events(target)
	for day in range(_last_detection_day + 1, int(target) + 1):
		_detect_raiders(day)
		if economy:
			watch.record(self, day)
			economy.run_day(self, day)
			depots.run_day(self, day)
			corvettes.run_day(self, day)
			fuel.run_day(self, day)
			combat.run_day(self, day)
			demands.run_day(self, day)
			reserve.run_day(self, day)
			roster.run_day(self, day)
			_investigate(day)
			# Before the review, so that what was found out counts.
			readiness.run_day(self, day)
			government.run_day(self, day)
			rivals.run_day(self, day)
			war.run_day(self, day)
			diplomacy.run_day(self, day)
			credibility.run_day(self, day)
			separatism.run_day(self, day)
			uprisings.run_day(self, day)
			independence.run_day(self, day)
			retaking.run_day(self, day)
			landings.run_day(self, day)
			open_war.run_day(self, day)
			lost_colonies.run_day(self, day)
			overtures.run_day(self, day)
			weariness.run_day(self, day)
			opinion.run_day(self, day)
			intel.run_day(self, day)
		_last_detection_day = day
	now = target
	_known_cache.clear()
	var important := _deliver_reports()
	if records and now == floorf(now):
		if records.announce(self):
			important = true
			log_entries[0].kind = Alerts.Kind.HONORS
			_heard_cache.append(Alerts.Kind.HONORS)
		awards.run_day(self, int(now))
		# Last, so that the staff act on the day's news.
		standing.run_day(self)
	return important


## Sends a courier with orders for a ship to go to a star. A colony ship can be
## told which body to settle. Cargo transports are given routes instead: see Freight. A ship told to press
## on doesn't stop for fuel.
func order_ship(ship: Ship, dest: int, body: SystemBody = null, investigate := false, retake := false, press_on := false) -> void:
	if ship.laid_up or ship.damage_known:
		return
	# Cargo transports run supply routes; only the one carrying the envoy takes a plain move order.
	if economy and ship.role == "cargo":
		if diplomacy and diplomacy.carrier(self) == ship:
			freight.send_direct(self, ship, dest)
		return
	if freight:
		freight.release_convoy(self, ship)
	send_move(ship, dest, body, investigate and can_investigate(ship, dest),
			retake and (retaking.can_order(self, ship, dest) or landings.can_order(self, ship, dest)
			or open_war.can_order(self, ship, dest)), press_on)


func send_move(ship: Ship, dest: int, body: SystemBody = null, investigate := false, retake := false, press_on := false) -> void:
	var plan := estimate(ship, dest, press_on)
	ship.ordered_star = dest
	ship.ordered_exploring = false
	ship.ordered_hunting = false
	ship.ordered_patrol = []
	var order := CourierOrder.new(now, _delivery_time(ship), dest, body)
	if plan:
		order.arrives = plan.arrival_day
		order.word_due = plan.arrival_day + courier_delay(dest, 0.0)
	order.is_investigate = investigate
	order.is_retake = retake
	order.presses_on = press_on
	_send_order(ship, order, "%s to %s %s%s" % [ship.name, "investigate" if investigate else "retake" if retake
			else "proceed to", stars[dest].full_name(), " without stopping for fuel" if press_on else ""])


## A frigate can survey a system too, but it takes months: this many days, less so many for each
## point of Exploration of the best explorer among the commanding officers there.
const INVESTIGATE_DAYS := 90
const INVESTIGATE_SKILL_DAYS := 10


## Can headquarters have this frigate investigate a system? It takes a commanding officer.
func can_investigate(ship: Ship, star_id: int) -> bool:
	return (ship.role == "frigate" and star_id != 0 and not stars[star_id].survey_known and not ship.gone
			and not ship.laid_up and not ship.damage_known and investigation_days(ship) > 0)


## How long a frigate and the ships that sail under it would take, or 0 without a commanding officer.
func investigation_days(ship: Ship) -> int:
	return _days_to_investigate([ship] as Array[Ship] if ship.ordered_leader >= 0 else Combat.known_squadron(self, ship))


func _days_to_investigate(present: Array[Ship]) -> int:
	var best := 0
	for ship in present:
		var officer := roster.captain_of(ship) if roster else null
		if officer:
			best = maxi(best, officer.skills[Officer.Skill.EXPLORATION])
	return INVESTIGATE_DAYS - INVESTIGATE_SKILL_DAYS * best if best > 0 else 0


# A day's work by every frigate that is investigating the system it is in. If it has to leave for
# repairs, it takes the work up again when it returns.
func _investigate(day: int) -> void:
	for ship in ships:
		if ship.investigating < 0 or not ship.alive or ship.laid_up or ship.damaged or ship.leader >= 0:
			continue
		var star := stars[ship.investigating]
		var state := ship.track.state_at(day)
		if state.kind != Leg.Kind.STAY or state.star != star.id or state.f > 0.0:
			continue
		if star.surveyed:
			ship.investigating = -1
			continue
		var needed := _days_to_investigate([ship] as Array[Ship] + Combat.beside(self, ship, day))
		if needed == 0:
			continue
		if ship.investigated_star != star.id:
			ship.investigated_star = star.id
			ship.investigated_days = 0
		ship.investigated_days += 1
		if ship.investigated_days >= needed:
			ship.investigating = -1
			_report_survey(ship, star, day, day + courier_delay(star.id, 0.0))


func _report_survey(ship: Ship, star: StarSystem, day: int, heard: float) -> Report:
	star.surveyed = true
	var found := "; found " + star.find if star.find else ""
	if star.rich_belt():
		found += "; a belt rich in iridium"
	var report := send_report(heard,
			"Survey report from %s (dated Day %d): %s has %d planets; best world %s; %s resources%s."
			% [ship.name, day, star.full_name(), star.planets, star.best_world(), star.resources, found],
			"rep", true, Alerts.Kind.SURVEY)
	report.effect = Effect.SURVEY_KNOWN
	report.star = star.id
	if records:
		records.note(ServiceRecords.Kind.SURVEY, ship, star.id, day, heard)
	return report


## Sends a courier with a new supply route or escort duty, or null to end it.
func send_duty(ship: Ship, duty: Duty, what: String) -> void:
	var order := CourierOrder.new(now, _delivery_time(ship), -1)
	order.is_duty = true
	order.duty = duty
	ship.ordered_star = -1
	ship.ordered_hunting = false
	ship.ordered_patrol = []
	ship.ordered_duty = duty
	_send_order(ship, order, what)


## Tells a survey ship to choose its own targets from now on, or to hold once it has
## surveyed the next one.
func set_exploring(ship: Ship, on: bool) -> void:
	if ship.role != "survey" or ship.laid_up or ship.damage_known or ship.ordered_exploring == on:
		return
	var order := CourierOrder.new(now, _delivery_time(ship), -1)
	order.is_explore = true
	order.explore = on
	ship.ordered_exploring = on
	_send_order(ship, order, "%s to explore on its own" % ship.name if on
			else "%s to stop exploring and hold at its next stop" % ship.name)


## Tells a frigate and its squadron to chase raiders on their own, or to hold where they are.
func set_hunting(ship: Ship, on: bool) -> void:
	if (ship.role != "frigate" or ship.laid_up or ship.damage_known or ship.ordered_leader >= 0
			or ship.ordered_hunting == on or on and not Convoys.known(self, ship).is_empty()):
		return
	freight.release_convoy(self, ship)
	var order := CourierOrder.new(now, _delivery_time(ship), -1)
	order.is_hunt = true
	order.hunt = on
	ship.ordered_hunting = on
	ship.ordered_patrol = []
	ship.ordered_star = -1
	_send_order(ship, order, "%s to hunt raiders" % ship.name if on
			else "%s to stop hunting and hold where it is" % ship.name)


## Fewest and most systems a patrol can cover.
const PATROL_MIN := 2
const PATROL_MAX := 4
## Days a patrol stays at each system, at least and at most.
const PATROL_STAY: Array[float] = [20.0, 40.0]


## Can headquarters send this frigate on patrol?
func can_patrol(ship: Ship) -> bool:
	return (ship.role == "frigate" and not ship.gone and not ship.laid_up and not ship.damage_known
			and ship.ordered_leader < 0 and combat != null and Convoys.known(self, ship).is_empty())


## Tells a frigate and its squadron to patrol some systems, in a new random order each
## circuit, so that raiders and rivals learn how often it is at each but not when.
func set_patrol(ship: Ship, systems: Array[int]) -> void:
	if not can_patrol(ship) or systems.size() < PATROL_MIN or systems.size() > PATROL_MAX:
		return
	freight.release_convoy(self, ship)
	var order := CourierOrder.new(now, _delivery_time(ship), -1)
	order.is_patrol = true
	order.patrol = systems.duplicate()
	ship.ordered_patrol = systems.duplicate()
	ship.ordered_hunting = false
	ship.ordered_star = -1
	ship.patrol_draft = []
	_send_order(ship, order, "%s to patrol %s" % [ship.name, patrol_names(systems)])


## For example "Halcyon, GJ 1061 and Wolf 359".
func patrol_names(systems: Array[int]) -> String:
	var names: Array[String] = []
	for id in systems:
		names.append(stars[id].full_name())
	if names.size() < 2:
		return "".join(names)
	return ", ".join(names.slice(0, -1)) + " and " + names[-1]


# A patroller goes on to its next system: on arrival after a stay, otherwise at once.
# Each circuit visits every system once, in a new random order; the first stop is the nearest.
func _patrol_next(ship: Ship, t: float, arrived: bool) -> void:
	var here := ship.track.state_at(t).next_star()
	ship.patrol_left.erase(here)
	if ship.patrol_left.is_empty():
		ship.patrol_left = ship.patrol.filter(func(id: int) -> bool: return id != here)
		if not arrived and here not in ship.patrol:
			ship.patrol_left = ship.patrol.duplicate()
	if ship.patrol_left.is_empty():
		return
	var next: int
	if arrived:
		next = ship.patrol_left[_patrol_rng.index(ship.patrol_left.size())]
	else:
		next = ship.patrol_left[0]
		for id in ship.patrol_left:
			if jumps(here, id) < jumps(here, next):
				next = id
	var leave := t
	if arrived:
		leave += PATROL_STAY[0] + _patrol_rng.next() * (PATROL_STAY[1] - PATROL_STAY[0])
	replan(ship, leave, next)


## Tells a frigate and its squadron how to behave around raiders.
func set_stance(ship: Ship, posture: Ship.Posture, withdraw: Ship.Withdraw, engage := -1) -> void:
	var engage_rivals := ship.ordered_engage_rivals if engage < 0 else engage == 1
	if (ship.role != "frigate" or ship.ordered_leader >= 0 or ship.ordered_posture == posture
			and ship.ordered_withdraw == withdraw and ship.ordered_engage_rivals == engage_rivals):
		return
	var order := CourierOrder.new(now, _delivery_time(ship), -1)
	order.is_stance = true
	order.posture = posture
	order.withdraw = withdraw
	order.engage_rivals = engage_rivals
	var what := "%s to be %s and %s" % [ship.name, Ship.POSTURE_NAMES[posture].to_lower(),
			Ship.WITHDRAW_NAMES[withdraw].to_lower()]
	if engage_rivals != ship.ordered_engage_rivals:
		what = ("%s to fire on rival warships it identifies" if engage_rivals
				else "%s to fire on rival warships only as the council's rules allow") % ship.name
	ship.ordered_posture = posture
	ship.ordered_withdraw = withdraw
	ship.ordered_engage_rivals = engage_rivals
	_send_order(ship, order, what)


## Sends a damaged frigate home for repairs, granting its captain's request if there is one.
func send_home(ship: Ship) -> void:
	if not can_send_home(ship):
		return
	var yard := yard_for(ship, last_known(ship).state.next_star(), true)
	var order := CourierOrder.new(now, _delivery_time(ship), yard)
	order.is_repair = true
	ship.request_known = false
	ship.damage_known = true
	ship.ordered_star = yard
	combat.hand_over_known(self, ship)
	_send_order(ship, order, "%s to go %s for repairs" % [ship.name, yard_name(yard)])


func can_send_home(ship: Ship) -> bool:
	if (combat == null or ship.role != "frigate" or ship.gone or ship.laid_up or ship.damage_known
			or not (ship.known_needs_repair() or ship.known_salvos < Ship.FULL_SALVOS or ship.request_known)):
		return false
	# Not when it is in orbit at a yard already.
	var state := last_known(ship).state
	return not (state.kind == Leg.Kind.STAY and state.f == 0.0 and is_known_yard(state.star))


## The yard fewest jumps away: Sol, or a colony with an orbital repair yard. With as_known,
## as far as headquarters knows.
func nearest_yard(from_star: int, as_known := false) -> int:
	var best := 0
	var best_jumps := jumps(from_star, 0)
	for colony in economy.colonies:
		if not (is_known_yard(colony.star.id) if as_known else economy.has_yard(colony.star.id)):
			continue
		var count := jumps(from_star, colony.star.id)
		if count < best_jumps:
			best = colony.star.id
			best_jumps = count
	return best


## Headquarters knows the system has a yard.
func is_known_yard(star_id: int) -> bool:
	var colony := economy.colony_at(star_id) if economy else null
	return star_id == 0 or (colony != null and colony.is_known(now)
			and colony.last_known(now).stage >= Colony.Stage.COLONY)


## For example "home" or "to Halcyon".
func yard_name(star_id: int) -> String:
	return "home" if star_id == 0 else "to " + stars[star_id].full_name()


## Jumps on the shortest route between two systems, or a very large number if there is none.
func jumps(from: int, to: int) -> int:
	if from == to:
		return 0
	var route := find_route(from, to)
	return route.size() - 1 if not route.is_empty() else 1 << 20


## Where a damaged ship goes to be repaired. Ships without a captain go to Sol, where one
## can be put aboard.
func yard_for(ship: Ship, from_star: int, as_known := false) -> int:
	if ship.captain < 0 and Roster.needs_captain(ship):
		return 0
	return nearest_yard(from_star, as_known)


## Sends a damaged ship to its yard. It may be there already.
func send_to_yard(ship: Ship, t: float) -> void:
	var state := ship.track.state_at(t)
	ship.yard = yard_for(ship, state.next_star())
	# At a yard without fuel it could end up unable to leave. Sol has both.
	if ship.yard != 0 and not Fuel.can_count_on(self, ship.yard, ship) and Fuel.left(ship, t) < 2.0 * Fuel.RESERVE:
		ship.yard = 0
	if state.kind == Leg.Kind.STAY and state.star == ship.yard and state.f == 0.0:
		ship.track.legs.resize(ship.track.leg_index_at(t) + 1)
		ship.arrival_pending = false
		_at_yard(ship, t)
	else:
		replan(ship, t, ship.yard)


# A damaged ship has reached a yard.
func _at_yard(ship: Ship, t: float) -> void:
	economy.rearm(self, ship, ship.yard, floori(t))
	if ship.repair_needed() <= 0.0:
		finish_repairs(ship, t)
		return
	var star := stars[ship.yard]
	send_report(t + courier_delay(star.id, 0.0), "%s is at %s for repairs, which should take about %d days." % [
			ship.name, "Sol" if star.id == 0 else star.full_name(), economy.repair_days_left(ship)], "rep", false)


## Refuses a captain's request to come home: the ship is to carry on as it is.
func carry_on(ship: Ship) -> void:
	if not ship.request_known:
		return
	var order := CourierOrder.new(now, _delivery_time(ship), -1)
	order.is_carry_on = true
	_send_order(ship, order, "%s to carry on despite its damage" % ship.name)


func _delivery_time(ship: Ship) -> float:
	return now + report_delay(ship.track.state_at(now))


func _send_order(ship: Ship, order: CourierOrder, what: String) -> void:
	var known := last_known(ship).state
	order.bound_for = known.next_star()
	order.expected = now + report_delay(known)
	var before := _latest_move(ship)
	order.is_rough = known.kind != Leg.Kind.STAY or before != null and (not before.acknowledged or before.is_patrol
			or before.explore or before.hunt or before.duty != null)
	ship.orders.append(order)
	if ship.request_known and not order.is_stance and not order.is_repair:
		# Any other orders refuse the captain's request.
		order.refuses = true
		ship.request_known = false
		ship.refused = true
		Combat.refusal_hurts(roster.captain_of(ship))
	if order.is_repair or order.is_carry_on:
		add_log(now, "Courier dispatched: %s. Delivery expected about Day %d." % [what, roundi(order.expected)], "cmd")
		return
	# A ship on its way to join another may be under its lead by now, so its orders are its own.
	order.to_squadron = (order.is_stance or ship.ordered_leader < 0) and ship.ordered_join == null and not order.is_join
	if not order.is_stance:
		ship.ordered_investigation = order.dest if order.is_investigate else -1
		ship.ordered_retaking = order.dest if order.is_retake else -1
		ship.ordered_join = order if order.is_join else null
		if ship.ordered_leader >= 0:
			ship.known_joined_day = -1.0
		# Given orders of its own, a frigate leaves its squadron.
		order.leaves = ship.ordered_leader
		ship.ordered_leader = -1
		ship.ordered_escort = -1
		if roster:
			for mate in Combat.known_squadron(self, ship):
				roster.order_given(self, mate)
	add_log(now, "Courier dispatched: %s. Delivery expected about Day %d." % [what, roundi(order.expected)], "cmd")


## The newest position headquarters can know: the latest moment whose report has
## had time to arrive.
func last_known(ship: Ship) -> KnownPosition:
	if _known_cache.has(ship.id):
		return _known_cache[ship.id]
	var known := KnownPosition.new()
	# News from the next leg of a trip may not have arrived when the last of this one has. The
	# ship was then last heard of just before it began that leg.
	var latest := _latest_reported_time(ship.track)
	for time: float in [latest, latest - JUST_BEFORE]:
		var state := ship.track.state_at(maxf(time, 0.0))
		if time >= 0.0 and time + report_delay(state) <= now + 1e-6:
			known.time = time
			known.state = state
			break
	if known.state == null:
		known.time = 0.0
		known.state = ship.track.state_at(0.0)
	_known_cache[ship.id] = known
	return known


# Works back through the legs. Within a leg the reporting delay changes steadily,
# so the moment whose report is arriving now can be calculated.
func _latest_reported_time(track: Track) -> float:
	for i in range(track.leg_index_at(now), -1, -1):
		var leg := track.legs[i]
		var end := now if i == track.legs.size() - 1 else minf(now, track.legs[i + 1].t0)
		var first_report := leg.t0 + _leg_delay(leg, leg.t0)
		var last_report := end + _leg_delay(leg, end)
		if last_report <= now:
			return end
		if first_report <= now and last_report > first_report:
			return lerpf(leg.t0, end, (now - first_report) / (last_report - first_report))
	return 0.0


func _leg_delay(leg: Leg, t: float) -> float:
	if leg.kind == Leg.Kind.JUMP:
		return courier_delay(leg.from_star, 1.0)
	return courier_delay(leg.star, leg.f_at(t))


## Expected timing if a ship were ordered to dest now, or null if there is no route.
func estimate(ship: Ship, dest: int, press_on := false) -> Estimate:
	var state := last_known(ship).state
	var route := ship_route(ship, state.next_star(), dest)
	if route.is_empty():
		return null
	var result := Estimate.new()
	result.courier_days = roundi(report_delay(state))
	result.jumps = route.size() - 1
	result.out_days = (1.0 - state.next_f()) * crossing_days(state.next_star()) if result.jumps else 0.0
	result.in_days = crossing_days(dest) * (1.0 if result.jumps else state.next_f())
	result.arrival_day = (now + result.courier_days + result.out_days
			+ result.jumps * JUMP_DAYS + result.in_days)
	result.report_days = roundi(courier_delay(dest, 0.0))
	if fuel:
		result.fuel = Fuel.forecast(self, ship, dest, press_on)
		var stop := result.fuel.via
		if stop >= 0:
			var there := ship_route(ship, state.next_star(), stop).size() - 1
			var on := ship_route(ship, stop, dest).size() - 1
			var days := ((1.0 - state.next_f()) * crossing_days(state.next_star()) + crossing_days(stop) if there
					else state.next_f() * crossing_days(stop))
			if on:
				days += crossing_days(stop) + crossing_days(dest)
			result.refuel_days = days + (there + on) * JUMP_DAYS - result.out_days - result.jumps * JUMP_DAYS - result.in_days
			result.arrival_day += result.refuel_days
	return result


## Shortest route by number of jumps, including both ends. Empty if there is none.
func find_route(from: int, to: int, avoid := {}) -> PackedInt32Array:
	var previous := {from: -1}
	var queue: Array[int] = [from]
	while not queue.is_empty() and not previous.has(to):
		var here: int = queue.pop_front()
		for next in lanes[here]:
			if not previous.has(next) and not avoid.has(next):
				previous[next] = here
				queue.append(next)
	var route := PackedInt32Array()
	if previous.has(to):
		var step := to
		while step >= 0:
			route.append(step)
			step = previous[step]
		route.reverse()
	return route


## The route a ship takes. A frigate goes around a rival's own systems short of war, unless it
## starts or ends there or there is no other way.
func ship_route(ship: Ship, from: int, to: int) -> PackedInt32Array:
	if ship.role != "frigate" or rivals == null:
		return find_route(from, to)
	var avoid := {}
	for rival in rivals.list:
		if not rival.at_war:
			for star in rival.systems:
				if star != from and star != to:
					avoid[star] = true
	var route := find_route(from, to, avoid) if not avoid.is_empty() else PackedInt32Array()
	return route if not route.is_empty() else find_route(from, to)


## Whether a frigate's route passes through a rival's own space short of war.
func crosses_rival(ship: Ship, from: int, to: int) -> bool:
	if ship.role != "frigate" or rivals == null:
		return false
	var route := ship_route(ship, from, to)
	for i in range(1, route.size()):
		var owner := stars[route[i]].rival
		if owner >= 0 and not rivals.by_id(owner).at_war:
			return true
	return false


## Days for a ship to cross between a star's jump limit and orbit.
func crossing_days(star: int) -> float:
	return era.cross_days * stars[star].crossing


## Days for a courier between headquarters and a point in a system.
func courier_delay(star: int, f: float) -> float:
	if star == 0:
		return f * era.courier_days
	return (1.0 - f) * era.courier_days * stars[star].crossing + hops[star] * JUMP_DAYS + era.courier_days


func report_delay(state: TrackState) -> float:
	if state.is_jumping():
		return courier_delay(state.from_star, 1.0)
	return courier_delay(state.star, state.f)


## How far a raider could have travelled since it was last seen, in light-years.
func raider_reach(raider: Raider) -> float:
	var age := roundi(now - raider.known_day)
	return minf(floorf(age / 27.0) * era.jump_range, 30.0)


# ---------- Setup ----------

## Jumps from each star to the nearest of the given stars.
func count_hops(from: Array[int]) -> PackedInt64Array:
	var result := PackedInt64Array()
	result.resize(stars.size())
	result.fill(UNREACHABLE)
	for star in from:
		result[star] = 0
	var queue := from.duplicate()
	while not queue.is_empty():
		var here: int = queue.pop_front()
		for next in lanes[here]:
			if result[next] == UNREACHABLE:
				result[next] = result[here] + 1
				queue.append(next)
	return result


func _place_raiders() -> void:
	var rng := SimRng.new(seed_value * 7 + 1)
	for i in STARTING_RAIDERS:
		add_raider(0.0, rng)


## Adds a raider clan at a random system well away from Sol, without a colony.
func add_raider(t: float, rng: SimRng) -> void:
	var far := stars.filter(func(s: StarSystem) -> bool: return hops[s.id] >= 3 and not s.outpost)
	var pick := rng.index(far.size())
	var here: int = far[pick].id if not far.is_empty() else stars.back().id
	var raider := Raider.new()
	raider.name = "Raider clan contact " + char(65 + raiders.size())
	_wander(raider, here, -1, t, t + RAIDER_PLAN_DAYS, rng)
	raiders.append(raider)


# Adds legs that take a raider from system to system at random until a given day.
func _wander(raider: Raider, here: int, gate: int, t: float, until: float, rng: SimRng) -> void:
	while t < until:
		var wait := 20.0 + rng.next() * 40.0
		raider.track.legs.append(Leg.stay(here, 1.0, t, t + wait).with_gates(gate, gate))
		t += wait
		gate = here
		here = _random_neighbor(here, rng)
		raider.track.legs.append(Leg.jump(gate, here, t, t + JUMP_DAYS))
		t += JUMP_DAYS
	raider.track.legs.append(Leg.stay(here, 1.0, t, Leg.FOREVER).with_gates(gate, gate))


func _random_neighbor(star: int, rng: SimRng) -> int:
	var options := Array(lanes[star]).filter(func(id: int) -> bool: return id != 0)
	return options[rng.index(options.size())] if not options.is_empty() else star


## Keeps a waiting raider where it is until a day, then lets it wander again.
func hold_raider(raider: Raider, t: float, until: float, rng: SimRng) -> void:
	var i := raider.track.leg_index_at(t)
	var leg: Leg = raider.track.legs[i]
	if leg.kind == Leg.Kind.JUMP:
		return
	raider.track.legs.resize(i)
	raider.track.legs.append(Leg.stay(leg.star, 1.0, leg.t0, until).with_gates(leg.gate_from, leg.gate_to))
	_wander(raider, leg.star, leg.gate_to, until, until + RAIDER_PLAN_DAYS, rng)


## Keeps a raider wandering until a later day.
func extend_raider(raider: Raider, until: float, rng: SimRng) -> void:
	var last: Leg = raider.track.legs.pop_back()
	_wander(raider, last.star, last.gate_to, last.t0, until, rng)


## Sends a waiting raider to a star, or to any neighbor if dest is -1, after which
## it goes back to wandering. Raiders never pass through Sol.
func send_raider(raider: Raider, t: float, dest: int, rng: SimRng) -> void:
	var here := raider.track.state_at(t).star
	var route := PackedInt32Array([here, _random_neighbor(here, rng)]) if dest < 0 else find_route(here, dest)
	if route.size() < 2 or route.has(0):
		return
	raider.track.legs.resize(raider.track.leg_index_at(t) + 1)
	for i in range(1, route.size()):
		raider.track.legs.append(Leg.jump(route[i - 1], route[i], t, t + JUMP_DAYS))
		t += JUMP_DAYS
	_wander(raider, route[-1], route[-2], t, t + RAIDER_PLAN_DAYS, rng)


# ---------- What happens as time passes ----------

# Applies order deliveries and arrivals up to the target time, earliest first.
func _apply_ship_events(target: float) -> void:
	while true:
		var best_time := INF
		var best_ship: Ship
		var best_order: CourierOrder
		for ship in ships:
			for order in ship.orders:
				if not order.applied and order.delivered <= target and order.delivered < best_time:
					best_time = order.delivered
					best_ship = ship
					best_order = order
			if (ship.alive and ship.arrival_pending and ship.arrival_time <= target
					and ship.arrival_time < best_time):
				best_time = ship.arrival_time
				best_ship = ship
				best_order = null
		if best_ship == null:
			return
		if best_order:
			_receive_order(best_ship, best_order)
		else:
			best_ship.arrival_pending = false
			_arrive(best_ship)


func _receive_order(ship: Ship, order: CourierOrder) -> void:
	order.applied = true
	if order.refuses and ship.asked:
		ship.asked = false
		ship.ask_again_below = ship.hull / ship.full_hull() - 0.1
	if order.to_squadron and ship.leader >= 0:
		# Someone else leads the squadron now.
		ship = ships[ship.leader]
	if not ship.alive:
		return
	if economy and ship.orders.any(func(o: CourierOrder) -> bool:
			return o.applied and o.sent > order.sent and o.kind() == order.kind()):
		# A newer order overtook this one.
		order.acknowledged = true
		return
	if ship.damaged and order.is_repair:
		order.acknowledged = true
		return
	if ship.damaged and not order.is_stance:
		ship.exploring = order.is_explore and order.explore
		if not order.is_carry_on:
			ship.joining = null
		var refusal := send_report(order.delivered + report_delay(ship.track.state_at(order.delivered)),
				"%s is damaged and can't follow its new orders. It is still on its way to Sol." % ship.name, "hos", false)
		refusal.effect = Effect.ORDER_ACKNOWLEDGED
		refusal.order = order
		if order.is_join:
			refusal.then(combat.heard_join_failed.bind(ship, order, -1))
		_turn_back(refusal, ship)
		return
	var what := "new orders"
	var heading := ""
	if not order.to_squadron and not order.keeps_course():
		ship.leader = -1
		ship.joined_day = -1.0
	if not order.keeps_course():
		ship.escort = -1
		ship.joining = order if order.is_join else null
		ship.hunting = order.is_hunt and order.hunt
		ship.patrol = order.patrol.duplicate() if order.is_patrol else ([] as Array[int])
		ship.patrol_left = []
		ship.station = -1
		ship.investigating = order.dest if order.is_investigate else -1
		ship.retaking = order.dest if order.is_retake else -1
		ship.presses_on = order.presses_on
	if order.is_stance:
		ship.posture = order.posture
		ship.withdraw = order.withdraw
		ship.engage_rivals = order.engage_rivals
	elif order.is_repair:
		combat.go_home(self, ship, order.delivered)
		what = "orders to come home for repairs"
	elif order.is_carry_on:
		what = "orders to carry on"
	elif order.is_hunt:
		ship.duty = null
		ship.hunting_since = order.delivered
		if not ship.hunting:
			_hold(ship, order.delivered)
	elif order.is_patrol:
		ship.duty = null
		_patrol_next(ship, order.delivered, false)
		what = "orders to patrol " + patrol_names(ship.patrol)
	elif order.is_explore:
		ship.exploring = order.explore
		if ship.exploring:
			heading = _explore_next(ship, order.delivered)
	elif order.is_join:
		ship.duty = null
		replan(ship, order.delivered, order.dest)
		what = "orders to join %s" % ships[order.join].name
	elif order.is_duty:
		freight.duty_received(self, ship, order.duty, order.delivered)
	else:
		ship.duty = null
		ship.exploring = false
		ship.target_body = order.body
		ship.station = order.dest
		replan(ship, order.delivered, order.dest)
		what = ("orders to investigate " if order.is_investigate else "orders to retake " if order.is_retake
				else "orders for ") + stars[order.dest].full_name()
	if fuel and not order.keeps_course():
		heading += fuel.note_on_orders(self, ship, order.delivered, -1 if order.is_duty or order.is_patrol or order.is_explore or order.is_hunt else order.dest)
	var heard := order.delivered + report_delay(ship.track.state_at(order.delivered))
	var report := send_report(heard, "%s acknowledges %s (received Day %d).%s"
			% [ship.name, what, roundi(order.delivered), heading], "cmd", false)
	report.effect = Effect.ORDER_ACKNOWLEDGED
	report.order = order
	if order.is_explore:
		_add_plan(report, ship)


# A hunter told to stop goes into orbit in the system it is in or jumping to.
func _hold(ship: Ship, t: float) -> void:
	ship.station = ship.track.state_at(t).next_star()
	replan(ship, t, ship.station)


# Sends an exploring ship to the unsurveyed system that is quickest to reach, leaning
# toward those near Sol, and says where it is going. Ships don't pick the same one.
# With nothing left to survey it goes home.
func _explore_next(ship: Ship, t: float) -> String:
	if ship.arrival_pending and not stars[ship.arrival_star].surveyed and ship.arrival_star != 0:
		return " Heading for %s." % stars[ship.arrival_star].full_name()
	var state := ship.track.state_at(t)
	var here := state.next_star()
	var jumps := count_hops([here])
	var best := -1
	var best_days := INF
	for star in stars:
		if star.id == 0 or star.surveyed or jumps[star.id] == UNREACHABLE or _is_being_surveyed(star.id, ship):
			continue
		var days := jumps[star.id] * JUMP_DAYS + crossing_days(star.id)
		if star.id == here:
			days = state.next_f() * crossing_days(here)
		days += hops[star.id] * JUMP_DAYS * 2.0
		if days < best_days:
			best_days = days
			best = star.id
	if best < 0:
		ship.exploring = false
		replan(ship, t, 0)
		return " Nothing is left to survey, so it is returning to Sol."
	replan(ship, t, best)
	if fuel and ship.refuel_for >= 0:
		return fuel.note_on_orders(self, ship, t)
	return " Heading for %s." % stars[best].full_name()


func _is_being_surveyed(star_id: int, by_other_than: Ship) -> bool:
	return ships.any(func(s: Ship) -> bool:
		return s != by_other_than and s.role == "survey" and (s.arrival_pending and s.arrival_star == star_id or s.refuel_for == star_id))


# Headquarters learns from a report where an exploring ship is going, so the map can show it.
func _add_plan(report: Report, ship: Ship) -> void:
	report.ship = ship
	report.next_star = ship.arrival_star if ship.arrival_pending else ship.track.legs.back().star
	report.stopped_exploring = not ship.exploring


func _turn_back(report: Report, ship: Ship) -> void:
	_add_plan(report, ship)
	report.turned_back = true


## A ship is destroyed. Headquarters learns of it when a distress buoy's message arrives.
func lose_ship(ship: Ship, star: StarSystem, t: float) -> void:
	ship.alive = false
	ship.arrival_pending = false
	var aboard := " and all its settlers" if ship.role == "colony" else ""
	var report := send_report(t + report_delay(ship.track.state_at(t)),
			"LOST: %s%s were lost at %s on Day %d, under the first officer. Only a distress buoy got home."
			% [ship.name, aboard, star.full_name(), roundi(t)], "hos", true)
	if aboard == "":
		report.text = report.text.replace(" were lost", " was lost with all hands")
	report.effect = Effect.SHIP_LOST
	report.ship = ship
	report.star = star.id
	records.note(ServiceRecords.Kind.LOST, ship, star.id, roundf(t), report.arrives, false, "in an accident")


# The survey fails and the ship has to go home for repairs.
func _limp_home(ship: Ship, star: StarSystem, heard: float) -> void:
	var day := roundi(ship.arrival_time)
	ship.damaged = true
	ship.hull = ship.full_hull() * (1.0 - MISHAP_DAMAGE)
	# With a captain aboard it carries on exploring after repairs. Otherwise it waits at Sol.
	ship.exploring = ship.exploring and ship.captain >= 0
	send_to_yard(ship, ship.arrival_time)
	var report := send_report(heard, ("MISHAP: %s was damaged at %s on Day %d%s. The survey failed and the ship is "
			+ "limping %s for repairs.") % [ship.name, star.full_name(), day,
			"" if ship.captain >= 0 else " under its first officer", yard_name(ship.yard)], "hos", true, Alerts.Kind.SHIP)
	report.mishap = true
	report.star = star.id
	records.note(ServiceRecords.Kind.SURVEY, ship, star.id, day, heard, false)
	_turn_back(report, ship)


## Replaces a ship's plan from time t on. A ship in mid-jump finishes the jump first. It
## stops in orbit, or with stop_at 1 at the jump limit. Followers move with their leader. If any of them,
## or of the company it keeps, would be left short of fuel, it goes to refuel first. At Sol it waits, until
## there is iridium for its jumps too. A convoy cleared to leave has drawn that already.
func replan(ship: Ship, t: float, dest: int, stop_at := 0.0, company: Array[Ship] = [], cleared := false) -> void:
	var followers := Combat.beside(self, ship, t)
	var kept := ship.track.leg_index_at(t) + 1
	ship.refuel_for = -1
	if fuel:
		var course := Fuel.plot(self, ship, followers + company, t, dest, stop_at)
		if course.stuck or course.via >= 0:
			ship.refuel_for = dest
			ship.refuel_stop_at = stop_at
			ship.refuel_told = false
		if course.stuck:
			if ship.track.state_at(t).kind == Leg.Kind.STAY:
				ship.track.legs.resize(kept)
				ship.arrival_pending = false
			else:
				# It can only finish the trip it is on.
				ship.refuel_for = -1
			return
		if course.via >= 0:
			dest = course.via
			stop_at = 0.0
		var need := Fuel._cost(ship.track.state_at(t).next_star(), ship.track.state_at(t).next_f(), dest, stop_at)
		followers = followers.filter(func(s: Ship) -> bool: return Fuel.can_follow(s, t, need))
		if not cleared and not fuel.leaves(self, [ship] as Array[Ship] + followers, t, dest):
			ship.refuel_for = dest
			ship.refuel_stop_at = stop_at
			ship.track.legs.resize(kept)
			ship.arrival_pending = false
			return
	_plan_legs(ship, t, dest, stop_at)
	for follower in followers:
		follower.track.legs.resize(follower.track.leg_index_at(t) + 1)
		follower.track.legs.append_array(ship.track.legs.slice(kept))
		follower.arrival_pending = ship.arrival_pending
		follower.arrival_star = ship.arrival_star
		follower.arrival_time = ship.arrival_time
		Fuel.copy_plan(ship, follower)


func _plan_legs(ship: Ship, t: float, dest: int, stop_at: float) -> void:
	var legs := ship.track.legs
	var current := ship.track.leg_index_at(t)
	var state := ship.track.state_at(t)
	# The interrupted leg keeps its planned end, so the ship's past stays as it was.
	# The next leg's start time is what cuts it short.
	legs.resize(current + 1)
	if state.is_jumping():
		t = legs[current].t1
	var star := state.next_star()
	var f := state.next_f()
	var gate := state.gate_to
	var route := ship_route(ship, star, dest)
	ship.arrival_pending = not route.is_empty()
	if route.is_empty():
		legs.append(Leg.stay(star, f, t, Leg.FOREVER).with_gates(gate, gate))
		return
	if star != dest:
		var out := (1.0 - f) * crossing_days(star)
		legs.append(Leg.cross(star, f, 1.0, t, t + out).with_gates(gate if f > 0.0 else route[1], route[1]))
		t += out
		f = 1.0
		for i in range(1, route.size()):
			legs.append(Leg.jump(route[i - 1], route[i], t, t + JUMP_DAYS))
			t += JUMP_DAYS
		gate = route[-2]
	if stop_at > 0.0:
		if gate < 0:
			gate = lanes[dest][0]
		if f < stop_at:
			var outbound := (stop_at - f) * crossing_days(dest)
			legs.append(Leg.cross(dest, f, stop_at, t, t + outbound).with_gates(gate, gate))
			t += outbound
		legs.append(Leg.stay(dest, stop_at, t, Leg.FOREVER).with_gates(gate, gate))
	else:
		var inbound := f * crossing_days(dest)
		legs.append(Leg.cross(dest, f, 0.0, t, t + inbound).with_gates(gate, gate))
		t += inbound
		legs.append(Leg.stay(dest, 0.0, t, Leg.FOREVER))
	ship.arrival_star = dest
	ship.arrival_time = t


func _arrive(ship: Ship) -> void:
	var star := stars[ship.arrival_star]
	var day := roundi(ship.arrival_time)
	var heard := ship.arrival_time + courier_delay(star.id, 0.0)
	if ship.track.legs.back().f0 > 0.0:
		# Hunters stopping at a jump limit don't report it.
		return
	if fuel:
		fuel.fill_up(self, ship, ship.arrival_time)
	if roster and star.id == 0:
		roster.back_at_sol(self, ship, ship.arrival_time)
		ship.learn()
	if roster and ship.damaged and economy.has_yard(star.id):
		ship.yard = star.id
		_at_yard(ship, ship.arrival_time)
		return
	if fuel and fuel.goes_on(self, ship, star.id, ship.arrival_time):
		return
	if economy and ship.role == "cargo":
		freight.cargo_transport_arrived(self, ship, star.id, ship.arrival_time)
		return
	if ship.duty or ship.leader >= 0 or ship.escort >= 0 or ship.joining:
		# An escort doesn't report every stop, a squadron's leader reports for all, and a ship
		# joining another reports once it has found it, or hasn't.
		return
	if not ship.patrol.is_empty():
		# A patrol reports only when something happens.
		_patrol_next(ship, ship.arrival_time, true)
		return
	if ship.hunting:
		send_report(heard, "%s has lost the raiders' trail and waits at Sol for a new sighting." % ship.name, "rep", false)
		return
	if economy and ship.role == "colony":
		_settle(ship, star, heard)
		return
	if economy and ship.role == "survey" and star.id == 0:
		send_report(heard, "%s is back at Sol (dated Day %d)." % [ship.name, day], "rep", true, Alerts.Kind.SHIP)
		return
	if roster and ship.role == "survey" and not star.surveyed and roster.has_mishap(ship, ship.arrival_time):
		if roster.is_fatal(ship):
			lose_ship(ship, star, ship.arrival_time)
		else:
			_limp_home(ship, star, heard)
		return
	match ship.role:
		"survey":
			var report := _report_survey(ship, star, day, heard)
			if ship.exploring:
				report.text += _explore_next(ship, ship.arrival_time)
				# Only news worth acting on stops the clock.
				report.pauses = (star.world == "good" or star.resources == "exotic" or star.find != ""
						or not ship.exploring)
			_add_plan(report, ship)
		"colony":
			if star.world != "none" and not star.outpost:
				star.outpost = true
				ship.alive = false
				var report := send_report(heard, "%s reports an outpost founded at %s on Day %d."
						% [ship.name, star.full_name(), day], "rep", true, Alerts.Kind.COLONY)
				report.effect = Effect.OUTPOST_KNOWN
				report.star = star.id
				report.ship = ship
			else:
				send_report(heard, "%s reports no suitable world at %s (dated Day %d). Awaiting orders."
						% [ship.name, star.full_name(), day], "rep", true, Alerts.Kind.SHIP)
		_:
			var working := ship.investigating == star.id and not star.surveyed
			var text := "%s on station at %s (dated Day %d)." % [ship.name, star.full_name(), day]
			if working:
				var needed := _days_to_investigate([ship] as Array[Ship] + Combat.beside(self, ship, ship.arrival_time))
				var done := ship.investigated_days if ship.investigated_star == star.id else 0
				text += (" It is investigating the system and expects to be done about Day %d." % (day + maxi(1, needed - done)) if needed > 0
						else " It can't investigate the system without a commanding officer.")
			send_report(heard, text, "rep", true, Alerts.Kind.STATION)


## A ship sent home for repairs is fit again and goes back to what it was doing.
func finish_repairs(ship: Ship, t: float) -> void:
	ship.damaged = false
	ship.asked = false
	ship.ask_again_below = 2.0
	var star := stars[ship.yard]
	var report := send_report(t + courier_delay(star.id, 0.0), "%s has been repaired at %s." % [
			ship.name, "Sol" if star.id == 0 else star.full_name()], "rep", not ship.exploring, Alerts.Kind.SHIP)
	report.repaired = true
	report.ship = ship
	report.salvos = ship.salvos
	if ship.exploring:
		report.text += _explore_next(ship, t)
	elif ship.role == "frigate":
		report.text += _resume(ship, t)
		report.pauses = ship.leader < 0 and ship.joining == null and not ship.hunting and ship.duty == null and ship.station <= 0
		report.back_to = ship.station
		report.ship = ship
		return
	_add_plan(report, ship)


# A repaired frigate goes back to what it was doing. Returns what to tell headquarters.
func _resume(ship: Ship, t: float) -> String:
	if ship.captain < 0:
		ship.alone_since = t
	if ship.leader >= 0:
		return " It is rejoining its squadron."
	if ship.joining:
		return " It is going on to join %s." % ships[ship.joining.join].name
	if ship.hunting:
		return " It is resuming the hunt."
	if not ship.patrol.is_empty():
		_patrol_next(ship, t, false)
		return " It is resuming its patrol."
	if ship.duty:
		replan(ship, t, ship.duty.from)
		return " It is returning to its convoy."
	if ship.station > 0:
		replan(ship, t, ship.station)
		return " It is returning to %s." % stars[ship.station].full_name()
	return ""


func _settle(ship: Ship, star: StarSystem, heard: float) -> void:
	var day := roundi(ship.arrival_time)
	var body := ship.target_body
	if body == null and star.world != "none":
		body = star.main_body
	if star.id == 0:
		# Earth is full, and Mars has long been settled and is governed from Earth.
		send_report(heard, "%s is back at Sol with its settlers still aboard (dated Day %d). Awaiting orders."
				% [ship.name, day], "rep", true, Alerts.Kind.SHIP)
	elif lost_colonies.holds(star.id):
		send_report(heard, "%s finds people already living at %s, and the settlers won't land (dated Day %d). Awaiting orders."
				% [ship.name, star.full_name(), day], "rep", true, Alerts.Kind.SHIP).then(lost_colonies.heard_of_people.bind(star.id))
	elif star.outpost:
		send_report(heard, "%s finds %s already settled (dated Day %d). Awaiting orders."
				% [ship.name, star.full_name(), day], "rep", true, Alerts.Kind.SHIP)
	elif star.rival >= 0 or rivals.bars_claim(self, star.id):
		var rival := rivals.by_id(star.rival if star.rival >= 0 else star.rival_claim)
		send_report(heard, "%s finds %s %s by %s, and the settlers won't land (dated Day %d). Awaiting orders."
				% [ship.name, star.full_name(), "held" if star.rival >= 0 else "claimed", rival.name, day], "hos", true, Alerts.Kind.SHIP)
		if star.rival_claim >= 0:
			star.rival_claim_known = star.rival_claim
	elif body == null:
		send_report(heard, ("%s reports no livable world at %s (dated Day %d). To found a mining outpost, "
				+ "pick a planet or belt in the system view.") % [ship.name, star.full_name(), day], "rep", true, Alerts.Kind.SHIP)
	else:
		var hard_landing := roster.has_mishap(ship, ship.arrival_time)
		if hard_landing and roster.is_fatal(ship):
			lose_ship(ship, star, ship.arrival_time)
			return
		star.outpost = true
		rivals.drop_claim(star)
		ship.alive = false
		var colony := economy.found_colony(self, star, body, ship.arrival_time, 0.5 if hard_landing else 1.0)
		var report := send_report(heard, "%s founded an outpost at %s on Day %d. It has supplies until about Day %d."
				% [ship.name, body.name, day, roundi(ship.arrival_time + colony.supplies)], "rep", true, Alerts.Kind.COLONY)
		if hard_landing:
			report.text = "MISHAP: %s came down hard at %s on Day %d%s. Half the settlers and supplies were lost." % [
					ship.name, body.name, day, "" if ship.captain >= 0 else " under its first officer"]
			report.type = "hos"
		records.note(ServiceRecords.Kind.SETTLED, ship, star.id, day, heard, not hard_landing, body.name)
		report.mishap = hard_landing
		report.success = not hard_landing
		report.effect = Effect.OUTPOST_KNOWN
		report.star = star.id
		report.ship = ship
		report.then(rivals.heard_claim_dropped.bind(star))


## Who could see what happens in a system on a day, and how soon headquarters would know:
## [days, " (sighted by ...)", seen by a hunting or squadron ship]. Days are INF if nobody.
func lookout(star_id: int, day: float) -> Array:
	var delay := INF
	var source := ""
	var by_hunter := false
	if star_id == 0:
		delay = 0.0
		source = " (home sensors)"
	for ship in ships:
		if not ship.alive:
			continue
		var ship_state := ship.track.state_at(day)
		if (not ship_state.is_jumping() and ship_state.star == star_id
				and report_delay(ship_state) < delay):
			delay = report_delay(ship_state)
			source = " (sighted by %s)" % ship.name
			by_hunter = ship.hunting or ship.leader >= 0
	var star := stars[star_id]
	if star.outpost and star.id != 0 and courier_delay(star.id, 0.0) < delay:
		delay = courier_delay(star.id, 0.0)
		source = " (sighted by outpost at %s)" % star.name
	return [delay, source, by_hunter]


# Once a day, each raider in a system with one of our ships or outposts is reported.
func _detect_raiders(day: int) -> void:
	for raider in raiders:
		var state := raider.track.state_at(day)
		if state.is_jumping() or raider.destroyed:
			continue
		var seen := lookout(state.star, day)
		var delay: float = seen[0]
		var source: String = seen[1]
		var by_hunter: bool = seen[2]
		var star := stars[state.star]
		if delay == INF:
			continue
		if raider.seen_star == star.id and day - raider.seen_day < REPEAT_CONTACT_DAYS:
			continue
		raider.seen_star = star.id
		raider.seen_day = day
		var report := send_report(day + delay,
				"CONTACT: unidentified armed ship, probable raider, at %s on Day %d%s."
				% [star.full_name(), day, source], "hos", true, Alerts.Kind.SIGHTING)
		report.effect = Effect.RAIDER_SIGHTED
		report.raider = raider
		report.star = star.id
		report.day = day
		if combat:
			report.count = combat.count_raiders(raider)
			report.raider_damaged = raider.is_damaged()
			report.text = "CONTACT: raiders, %d ship%s%s, at %s on Day %d%s." % [
					report.count, "" if report.count == 1 else "s", ", damaged" if report.raider_damaged else "",
					star.full_name(), day, source]
			report.pauses = not by_hunter


# ---------- Reports and the log ----------

func send_report(arrives: float, text: String, type: String, pauses: bool, kind := Alerts.Kind.DECISION) -> Report:
	var report := Report.new()
	report.arrives = arrives
	report.text = text
	report.type = type
	report.pauses = pauses
	report.kind = kind
	# Keep the queue in arrival order; reports due at the same time stay in the order sent.
	var i := _reports.size()
	while i > 0 and _reports[i - 1].arrives > arrives:
		i -= 1
	_reports.insert(i, report)
	return report


func _deliver_reports() -> bool:
	var important := false
	while not _reports.is_empty() and _reports[0].arrives <= now:
		var report: Report = _reports.pop_front()
		match report.effect:
			Effect.SURVEY_KNOWN:
				for ship in ships:
					if ship.ordered_investigation == report.star:
						ship.ordered_investigation = -1
				if not stars[report.star].survey_known:
					if news and stars[report.star].claim:
						news.post(self, "found", null, report.star)
					stars[report.star].survey_known = true
					stars[report.star].survey_known_day = report.arrives
			Effect.OUTPOST_KNOWN:
				stars[report.star].outpost_known = true
				report.ship.gone = true
				if chronicle and not chronicle.has(Chronicle.Kind.FOUNDED) and economy.colony_at(report.star):
					Chronicle.note(self, Chronicle.Kind.FOUNDED, Chronicle.FIRST_COLONY % economy.colony_at(report.star).name)
					chronicle.events[-1].star = report.star
				report.ship.gone_day = report.arrives
				if roster:
					if report.mishap:
						roster.heard_of_mishap(report.ship, report.arrives)
					roster.ship_used_up(report.ship, report.arrives)
			Effect.ORDER_ACKNOWLEDGED:
				report.order.acknowledged = true
			Effect.SHIP_LOST:
				report.ship.gone = true
				report.ship.gone_day = report.arrives
				roster.heard_of_loss(self, report.ship, report.arrives)
				readiness.heard_of_loss(self, report.ship, report.arrives, "at " + stars[report.star].full_name())
			Effect.RAIDER_SIGHTED:
				report.raider.sighted(report.star, report.day, report.arrives, report.count, report.raider_damaged)
			Effect.RAIDERS_JOINED:
				report.joined.known_joined = true
				report.raider.sighted(report.star, report.day, report.arrives, report.count, report.raider_damaged)
			Effect.BATTLE:
				combat.heard(self, report.battle, report.arrives)
			Effect.RIVAL_SIGHTED:
				Rivals.sighted(report.detachment, report.star, report.day, report.arrives, report.identified, report.count)
				if report.identified:
					var scouting := report.detachment.kind == Rival.Kind.SCOUT
					intel.note(report.rival, report.arrives, report.day,
							Rival.Step.PROBES if scouting else Rival.Step.SHADOWING, 0 if scouting else report.detachment.count,
							null, report.star)
			Effect.RIVAL_HARASSED:
				Rivals.sighted(report.detachment, report.star, report.day, report.arrives, true, report.count)
				rivals.heard_of_harassment(self, report.rival, report.star, report.arrives)
				intel.note(report.rival, report.arrives, report.day, Rival.Step.HARASSMENT, report.detachment.count, null,
						report.star)
			Effect.RIVAL_ULTIMATUM:
				rivals.heard_ultimatum(self, report.rival, report.arrives)
				var demand := rivals.open_ultimatum(report.rival)
				intel.note(report.rival, report.arrives, report.day, Rival.Step.ULTIMATUM, 0,
						demand.demand if demand else Rivals.Demand.PULL_BACK, demand.star if demand else -1)
			Effect.RIVAL_ATTACK:
				Rivals.sighted(report.detachment, report.star, report.day, report.arrives, true, report.count)
				rivals.heard_of_attack(self, report.rival, report.star, report.arrives)
				intel.note(report.rival, report.arrives, report.day, Rival.Step.CLASHES, report.detachment.count,
						"raid", report.star)
			Effect.RIVAL_BLOCKADE:
				Rivals.sighted(report.detachment, report.star, report.day, report.arrives, true, report.count)
				rivals.blockades.heard_start(self, report.rival, report.star, report.arrives)
				intel.note(report.rival, report.arrives, report.day, Rival.Step.CLASHES, report.detachment.count,
						"blockade", report.star)
			Effect.RIVAL_CLAIM:
				stars[report.star].rival_claim_known = report.rival.id
				intel.note(report.rival, report.arrives, report.day, Rival.Step.CLAIMS, 0, null, report.star)
		for effect in report.on_arrival:
			effect.call()
		if report.effect != Effect.OUTPOST_KNOWN and report.mishap:
			roster.heard_of_mishap(report.ship, report.arrives)
		elif report.effect != Effect.OUTPOST_KNOWN and report.success:
			roster.heard_of_success(report.ship)
		if report.turned_back and report.ship.damaged:
			if report.mishap and readiness:
				readiness.heard_of_damage(self, report.ship, report.arrives, Ship.FULL_HULL * Simulation.MISHAP_DAMAGE,
						"in a mishap at " + stars[report.star].full_name(), not report.ship.damage_known)
			report.ship.damage_known = true
		if report.went_home:
			report.ship.request_known = false
			report.ship.damage_known = report.ship.damaged
			report.ship.ordered_star = report.yard
		if report.repaired:
			readiness.repaired(report.ship)
			report.ship.damage_known = false
			report.ship.request_known = false
			report.ship.refused = false
			report.ship.known_hull = report.ship.full_hull()
			report.ship.known_drive_hit = false
			report.ship.known_pdc_hit = false
		if report.salvos >= 0:
			report.ship.known_salvos = report.salvos
		if report.back_to > 0 and _has_no_orders_coming(report.ship):
			report.ship.ordered_star = report.back_to
		# News from before the latest order says nothing about how the ship is following it.
		var latest := _latest_move(report.ship) if report.next_star >= 0 else null
		if latest and latest.acknowledged and (report.turned_back or latest.is_explore):
			report.ship.ordered_star = report.next_star
			if report.stopped_exploring:
				report.ship.ordered_exploring = false
		add_log(report.arrives, report.text, report.type)
		log_entries[0].battle = report.battle
		if report.pauses:
			important = true
			log_entries[0].kind = report.kind
			_heard_cache.append(report.kind)
		if news:
			news.heard(self, report)
	if news:
		news.print_due(self)
	return important


static func _has_no_orders_coming(ship: Ship) -> bool:
	var latest := _latest_move(ship)
	return latest == null or latest.acknowledged


# The last order sent to a ship about where to go, or null.
static func _latest_move(ship: Ship) -> CourierOrder:
	for i in range(ship.orders.size() - 1, -1, -1):
		if not ship.orders[i].is_stance and not ship.orders[i].is_carry_on:
			return ship.orders[i]
	return null


func add_log(time: float, text: String, type: String) -> void:
	var entry := LogEntry.new()
	entry.time = time
	entry.text = text
	entry.type = type
	log_entries.push_front(entry)
	if log_entries.size() > MAX_LOG:
		log_entries.pop_back()
	revision += 1
