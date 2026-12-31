class_name Rivals
extends RefCounted
## The sector's rival states: where they are, what they decide each quarter and each year, and
## what headquarters sees of the ships they send.
##
## Each quarter a rival weighs what provokes it against what deters it, and may climb a step
## on its ladder or step back down. Each step brings something it does: scouts probing the
## Admiral's systems, claims on empty systems, warships shadowing the Admiral's colonies.

const NAMES: Array[Array] = [
	["the Vel Compact", "VEL"], ["the Ardent Directorate", "ARD"], ["the Free Worlds of Talos", "TAL"],
	["the Ossian Hegemony", "OSS"], ["the Meridian Concord", "MER"], ["the Corvane League", "COR"],
	["the Iskander Protectorate", "ISK"], ["the Halden Union", "HAL"],
]
const COLORS: Array[Color] = [Color("b98cff"), Color("ff6fc8"), Color("ff9a4a"), Color("d8e06a"), Color("7fd6b0"), Color("e08a8a")]
const MOST := 3
## Jumps from Sol to a rival's home, tried in turn until one fits: a home lies from
## this many jumps out to HOME_BAND more. Homes are placed by distance from Sol, not at
## the sector's edge, so a larger sector leaves room behind a rival rather than between
## it and the Admiral. APART is the jumps kept between rivals.
const HOME_JUMPS: Array[int] = [4, 3, 2]
const HOME_BAND := 1
const APART := 4
## Warships it starts with: this many and up to two more. One rival always has at least STRONG.
const START_WARSHIPS := 2
const STRONG := 4
const MAX_WARSHIPS := 10
const BUILD_PER_YEAR := 0.35
## A state that has broken away from Sol starts with one armed ship and builds at half the pace.
## Frigates may be in its space for this long before it calls that an incursion.
const YOUNG_WARSHIPS := 1
const YOUNG_BUILD := 0.5
const YOUNG_GRACE := 150.0
## Jumps from its space that count as its border, and as within its reach.
const NEAR := 2
const REACH := 3
## A forward shipyard is worth a longer trip than a colony.
const SHIPYARD_REACH := 4
## How far from its own worlds its warships operate, and a hostile rival's at war. They need fuel as
## ours do, but nobody counts it: losing a world is what shortens their reach.
const RANGE := 4
const WAR_RANGE := 6
## Of the places it could strike, those that supply the fleet with fuel count as this many jumps nearer.
const FUEL_DRAW := 1
## How far its scouts go, and how long they look around.
const PROBE_JUMPS := 5
const PROBE_STAY: Array[float] = [15.0, 30.0]
## How long its warships hold station in the Admiral's system, and how many go.
const SHADOW_STAY: Array[float] = [60.0, 120.0]
const SHADOW_SHIPS := 2
## The most claims it holds: an expansionist wants more empty space than the others.
const MAX_CLAIMS := 3
const KEEN_MAX_CLAIMS := 5
## The chance of a claim each quarter: for an expansionist; for a hostile state, which wants
## one of the Admiral's systems rather than empty space; for an opportunist, which wants easy
## gains; and for a defensive state.
const KEEN_CLAIM_CHANCE := 0.35
const HOSTILE_CLAIM_CHANCE := 0.03
const OPPORTUNIST_CLAIM_CHANCE := 0.05
const CLAIM_CHANCE := 0.15
const MOST_CHANCE := 0.8
## A rival provoked by less than this more than it is deterred may step down anyway.
const CALM_BELOW := 0.15
const CALM_CHANCE := 0.1
## Each year: the chance a rival whose situation has changed changes its intention, and the
## chance any rival drifts to another; both are scaled by its drift.
const CHANGE_CHANCE := 0.5
const DRIFT_CHANCE := 0.04
const REPEAT_CONTACT_DAYS := 45

## Harassment: warships sent, how long they stay on a shipping lane, and how soon they try the
## same cargo transport again.
const HARASS_SHIPS := 2
const HARASS_STAY: Array[float] = [60.0, 120.0]
const RESTOP_DAYS := 30
## Border clashes: at most this many warships go, keeping this share of the rest at home, and
## they take this much from an outpost they raid.
const CLASH_SHIPS := 3
const CLASH_HOME_SHARE := 0.3
## In a border clash it means to make a point, not to fight to the end: it breaks off at
## this share of its usual nerve.
const CLASH_NERVE := 0.5
## A border clash is a brief exchange of fire: both sides break off after this many rounds.
const CLASH_ROUNDS := 3
## At the top of its ladder, the chance each quarter it goes looking for a fight rather than
## harassing shipping.
const CLASH_CHANCE := 0.4
## Frigates take on rival warships only at these odds or better: as many frigates as
## warships to attack them, one for every two to fight off harassers.
const ATTACK_ODDS := 1.0
const DEFEND_ODDS := 1.0
const CLASH_STAY: Array[float] = [45.0, 90.0]
const OUTPOST_TAKE := 2.0
const OUTPOST_UNREST := 15.0
## Days between fights for the same warships.
const REGROUP_DAYS := 10
## The share of its hulls it loses before it tries to get away, before its nerve.
const NERVE := 0.5
## Warships it loses in a year, before its loss tolerance, after which it steps down.
const LOSSES_TOLERATED := 2.0

## The chance each day that the fleet identifies ships it is watching, by era. A frigate's
## captain adds to it with Tactics; an outpost alone does half as well. Scouts are easier.
const IDENTIFY := {"Early": 0.12, "Middle": 0.2, "Late": 0.3}
const IDENTIFY_PER_TACTICS := 0.05
## The chance each day that a frigate on the hunt or aggressive goes after warships it has
## identified, when the rules or its orders allow.
const ENGAGE_CHANCE := 0.12
## The chance each day that a captain fires on unidentified ships, for each of Bold,
## Glory-seeker and Maverick, half again with an aggressive posture.
const INCIDENT_CHANCE := 0.02
## Provocation it takes from being fired on, before its grudge, and how fast it fades.
const FIRED_ON := 0.4
const STIR_FADE := 0.5
## Fired on, it may climb a step at once: this chance, times its aggression.
const SNAP_CHANCE := 0.5
## The council's rules toward a rival push its thinking: deterrence for those that weigh
## the odds, provocation for those that don't.
const ENGAGE_PRESSURE := 0.2

## Incidents: days the Admiral has to decide, and the chance a false report is found out,
## between these many days later.
const DECIDE_DAYS := 60
const EXPOSE_CHANCE := 0.5
const EXPOSE_DAYS: Array[float] = [30.0, 180.0]
## Council motions on the rules: how long after the last vote, how long without clashes before
## Doves want Defend back, and how long without trouble before Hawks want Hold fire lifted.
const MOTION_GAP := 30
const QUIET_FOR_DEFEND := 180.0
const QUIET_FOR_LIFT := 365.0

## Ultimatums: the days the Admiral has to answer once it arrives, the least time between
## two from the same rival, how long a promise to pull back lasts and how long the fleet has
## to get its frigates out, and how long a rival stays content after the Admiral gives in.
const ANSWER_DAYS := 90
const ULTIMATUM_GAP := 730.0
const PULLBACK_DAYS := 365.0
const PULLBACK_GRACE := 60.0
const CONTENT_DAYS := 1460.0
## After a refusal, for two years, it goes looking for a fight every quarter, with one more ship.
const REFUSED_DAYS := 730.0
# Showing the flag: frigates in a system a rival claims and the council doesn't recognize. It
# breaks no rule. Frigates there on average since the rival last weighed its course provoke an
# expansionist, defensive or hostile rival and deter an opportunist, by this much each, up to
# FLAG_MOST frigates.
const FLAG_PROVOKE := 0.3
const FLAG_DETER := 0.3
const FLAG_MOST := 2.0
## Frigates seen in a claim within this many days draw its warships there; a hostile rival
## at border clashes tests them with this chance.
const FLAG_RECENT := 30
const FLAG_TEST := 0.5
## A rival other than an opportunist that saw frigates in its claim within FLAG_ANSWER_DAYS
## answers, each time it weighs its course, with this chance by harassing shipping, from the
## claims step on rather than waiting to climb to harassment (a defensive state, which never
## climbs that far, too). It looks for shipping FLAG_REACH jumps farther than it usually would.
const FLAG_ANSWER_DAYS := 91
const FLAG_HARASS := 0.7
const FLAG_REACH := 1
## When headquarters hears of a claim, the chance for each Hawk seat that the Hawks ask for
## the flag to be shown there, and for how long.
const FLAG_ASK := 0.25
const FLAG_MANDATE_DAYS := 60.0
## The Doves object, once a mission or treaty, to the flag shown while talks are under way or
## a treaty is in force.
const FLAG_OBJECTION := 3.0
# An incursion: a frigate in a system the rival holds, short of war, breaks the rules of
# engagement. The rival protests and is stirred; the Doves and the council think less of it.
const INCURSION_STIR := 0.3
const INCURSION_DOVES := 3.0
const INCURSION_CONFIDENCE := 2.0

## A hostile or opportunist state sending warships to fight goes for a forward shipyard it
## could raid this often.
const SHIPYARD_RAID_CHANCE := 0.5
## A rival that could demand either a colony or that a shipyard be dismantled picks the
## shipyard this often. One this near its space provokes it, whoever it is.
const DISMANTLE_CHANCE := 0.5
## Sending warships to fight, it goes for a fuel depot this often if there is one to raid.
const DEPOT_RAID_CHANCE := 0.5
## Belts rich in iridium within this many jumps of Sol are no more tempting to claim than other systems.
const SOL_BELTS := 3

## Handing a colony over costs this much Confidence and this many points at the review, and
## neither when the staff say the fleet cannot win.
const HAND_OVER_CONFIDENCE := 8.0
const HAND_OVER_REVIEW := 10.0
const NO_CHOICE := 0.0
## What the Industrialists feel at the lost trade, by the colony's stage.
const HAND_OVER_TRADE: Array[float] = [-2.0, -4.0, -6.0, -8.0]
## How the factions take each answer to an ultimatum and to an incident.
const REFUSE_FEELINGS := {Councillor.Faction.HAWKS: 4.0, Councillor.Faction.DOVES: -4.0}
const GIVE_IN_FEELINGS := {
	Demand.HAND_OVER: {Councillor.Faction.HAWKS: -8.0, Councillor.Faction.DOVES: 3.0},
	Demand.DISMANTLE: {Councillor.Faction.HAWKS: -6.0, Councillor.Faction.DOVES: 3.0, Councillor.Faction.INDUSTRIALISTS: -2.0},
	Demand.PULL_BACK: {Councillor.Faction.HAWKS: -5.0, Councillor.Faction.DOVES: 3.0},
}
const CHOICE_FEELINGS := {
	Choice.STAND_BY: {Councillor.Faction.HAWKS: 3.0, Councillor.Faction.DOVES: -5.0},
	Choice.REPRIMAND: {Councillor.Faction.HAWKS: -2.0, Councillor.Faction.DOVES: 3.0},
	Choice.RELIEVE: {Councillor.Faction.HAWKS: -4.0, Councillor.Faction.DOVES: 5.0},
}

## Ships at Sol. If nobody can say whose they are after this many days, the council is alarmed. Each
## alarm costs this much with the Hawks: one unidentified ship, several, a rival's warships, and its
## scout. A frigate on guard halves it, as does a treaty with the rival or its good Trust, and either
## is answer enough for a scout. Unnamed ships and scouts, whoever sent them, alarm it once in half a
## year at most, and so do each rival's warships.
const ALARM_AFTER := 5
const ALARM_HAWKS := {"stranger": -2.0, "strangers": -3.0, "warships_home": -4.0, "scout_home": -1.0}
const ALARM_EASED := 0.5
const ALARM_GAP := 182

enum Demand { HAND_OVER, PULL_BACK, DISMANTLE }
## Whether a rival that demands a colony will try to take it if refused.
enum Threat { UNDECIDED, BLUFF, MEANT }
enum Answer { NONE, GIVE_IN, REFUSE }


## A rival at the top of its ladder demands a colony, that a forward shipyard be dismantled, or
## that the fleet keep its frigates away.
class Ultimatum:
	var rival: Rival
	var demand := Demand.PULL_BACK
	## The colony it wants handed over, or whose shipyard it wants gone.
	var star := -1
	var issued := 0.0
	## When headquarters received it, or -1 while it is on its way.
	var heard := -1.0
	var deadline := 0.0
	var answer := Answer.NONE
	## Decided when it is issued, for a colony only. Headquarters knows it only if agents found out.
	var threat := Threat.UNDECIDED
	var threat_known := false

	func is_open() -> bool:
		return heard >= 0.0 and answer == Answer.NONE

	## What agents say about the threat, or UNDECIDED if they don't know.
	func known_threat() -> Threat:
		return threat if threat_known and demand == Demand.HAND_OVER else Threat.UNDECIDED

	func text(sim: Simulation) -> String:
		if demand == Demand.HAND_OVER:
			var colony := sim.economy.colony_at(star)
			return "%s demands that you hand over %s%s, or it will take it." % [
					Rivals._capitalized(rival.name), colony.name if colony else sim.stars[star].full_name(),
					" and its iridium" if colony and Fuel.mines(colony) else ""]
		if demand == Demand.DISMANTLE:
			var host := sim.economy.colony_at(star)
			return "%s demands that you dismantle the forward shipyard at %s and build no other there for four years." % [
					Rivals._capitalized(rival.name), host.name if host else sim.stars[star].full_name()]
		return "%s demands that you keep your frigates out of every system within %d jumps of its space for a year." % [
				Rivals._capitalized(rival.name), Rivals.NEAR]


enum Choice { NONE, STAND_BY, REPRIMAND, RELIEVE, COVER_UP }
const CHOICE_NAMES: Array[String] = ["", "Stand by the officer", "Reprimand", "Relieve of command",
		"Report it as a raider fight"]


## A captain fired on a rival's ships, taking them for raiders. The Admiral decides what to
## do about it once the news arrives.
class Incident:
	var rival: Rival
	var ship: Ship
	var captain: Officer
	var battle: Battle
	var heard := 0.0
	var deadline := 0.0
	var choice := Choice.NONE
	## For a false report, the day it is found out, or -1 if it never is.
	var exposed_day := -1.0
	var exposed := false
	## Waiting for the ship to reach Sol to put the captain ashore.
	var relieve_pending := false
	## The council had asked for talks with the rival.
	var defied := false
	## The officer was given a medal within a year of it, and the council drew its conclusions.
	var decorated := false

	func is_open() -> bool:
		return choice == Choice.NONE

	func text() -> String:
		var who := captain.titled_name() if captain else "The first officer"
		return "%s of %s fired on %s at %s on Day %d, taking them for raiders." % [
				who, ship.name, battle.enemy_text(), battle.star.full_name(), battle.day]

var list: Array[Rival] = []
## Incidents headquarters has heard of, newest last.
var incidents: Array[Incident] = []
## Every ultimatum issued, newest last.
var ultimatums: Array[Ultimatum] = []
var _rng: SimRng
var _flag_rng: SimRng
var _yard_rng: SimRng
var _depot_rng: SimRng
var blockades: Blockades
# The last day the council was alarmed about ships at Sol: a rival's warships by its id, and any
# others by -1.
var _alarms := {}
# The system each frigate is in a rival's own space, so an incursion counts once a visit.
var _incursions := {}
# Missions and treaties the Doves have already objected to the flag under.
var _objected := {}
## Frigate-days showing the flag, incursions and Dove objections, for the record.
var flag_total := 0.0
var incursions := 0
## Harassment missions sent in answer to the flag, and cargo transports stopped on them; all
## cargo transports stopped.
var answers := 0
var answer_stops := 0
var stops := 0


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 13 + 5)
	_flag_rng = SimRng.new(sim.seed_value * 53 + 31)
	_yard_rng = SimRng.new(sim.seed_value * 59 + 37)
	_depot_rng = SimRng.new(sim.seed_value * 71 + 43)
	blockades = Blockades.new(sim)
	_place(sim)


func by_id(id: int) -> Rival:
	return list[id] if id >= 0 and id < list.size() else null


static func color(rival: Rival) -> Color:
	return COLORS[rival.id % COLORS.size()]


# ---------- Setup ----------

func _place(sim: Simulation) -> void:
	var names := NAMES.duplicate()
	for i in 1 + _rng.index(MOST):
		var home := _pick_home(sim)
		if home < 0:
			break
		var rival := Rival.new()
		rival.id = list.size()
		var picked: Array = names.pop_at(_rng.index(names.size()))
		rival.name = picked[0]
		rival.tag = picked[1]
		rival.home = home
		rival.systems.append(home)
		var around := Array(sim.lanes[home]).filter(func(id: int) -> bool:
			return id != 0 and sim.stars[id].rival < 0 and sim.hops[id] >= 2 and not _near_other(id, 1))
		for j in mini(1 + _rng.index(2), around.size()):
			rival.systems.append(around.pop_at(_rng.index(around.size())))
		for id in rival.systems:
			sim.stars[id].rival = rival.id
		rival.intention = _rng.index(Rival.Intention.size()) as Rival.Intention
		var first := _rng.index(Rival.Value.size())
		var second := _rng.index(Rival.Value.size() - 1)
		rival.values.assign([first, second + 1 if second >= first else second])
		rival.leading = _rng.index(2)
		rival.warships = START_WARSHIPS + _rng.index(3)
		if rival.values.has(Rival.Value.ACHIEVEMENT):
			rival.skill += 1
		rival.start_trust()
		rival.reach = sim.count_hops(rival.systems)
		rival.scout = _detachment(rival, Rival.Kind.SCOUT)
		rival.shadow = _detachment(rival, Rival.Kind.WARSHIPS)
		list.append(rival)
	if not list.is_empty():
		var strongest := list[0]
		for rival in list:
			if rival.warships > strongest.warships:
				strongest = rival
		strongest.warships = maxi(strongest.warships, STRONG)


# A star in the band of jumps from Sol, toward its outer side, and away from the other rivals.
func _pick_home(sim: Simulation) -> int:
	for jumps in HOME_JUMPS:
		var options := sim.stars.filter(func(s: StarSystem) -> bool:
			return (s.id != 0 and s.rival < 0 and sim.hops[s.id] >= jumps
					and sim.hops[s.id] <= jumps + HOME_BAND
					and sim.hops[s.id] < Simulation.UNREACHABLE and not _near_other(s.id, APART - 1)))
		if options.is_empty():
			continue
		options.sort_custom(func(a: StarSystem, b: StarSystem) -> bool:
			return a.x * a.x + a.y * a.y + a.z * a.z > b.x * b.x + b.y * b.y + b.z * b.z)
		var outer := maxi(1, options.size() / 3)
		return options[_rng.index(outer)].id
	return -1


func _near_other(star: int, jumps: int) -> bool:
	return list.any(func(r: Rival) -> bool: return r.reach[star] <= jumps)


func _detachment(rival: Rival, kind: Rival.Kind) -> Rival.Detachment:
	var detachment := Rival.Detachment.new()
	detachment.rival = rival
	detachment.kind = kind
	detachment.track.legs.append(Leg.stay(rival.home, 1.0, 0.0, Leg.FOREVER))
	return detachment


# ---------- As time passes ----------

func run_day(sim: Simulation, day: int) -> void:
	var in_year := day % Economy.YEAR
	if day > 0 and in_year == 0:
		for rival in list:
			_new_year(sim, rival, day)
	if day > 0 and (in_year == 0 or Readiness.QUARTER_DAYS.has(in_year)):
		for rival in list:
			weigh(sim, rival, day)
			_council_reconsiders(sim, rival, day)
	for rival in list:
		for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
			_on_station(sim, detachment, day)
	blockades.run_day(sim, day)
	_watch_frigates(sim, day)
	_detect(sim, day)
	for rival in list:
		for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
			if detachment.asked_by >= 0:
				_ask_about(sim, detachment, day)
	_follow_up_incidents(sim, day)
	_follow_up_ultimatums(sim, day)


## What provokes a rival and what deters it now, as x and y. It knows the Admiral's colonies
## within its reach, and judges the frigates there by how often it has seen them lately.
func pressure(sim: Simulation, rival: Rival, day: int) -> Vector2:
	var near_colonies := 0
	var open_colonies := 0
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if rival.reach[star] <= NEAR:
			near_colonies += 1
		if rival.reach[star] <= REACH and is_unguarded(sim, star):
			open_colonies += 1
	var near_frigates := 0.0
	var reach_frigates := 0.0
	for star in sim.stars.size():
		if rival.reach[star] <= NEAR:
			near_frigates += sim.watch.frigates(star)
		if rival.reach[star] <= REACH:
			reach_frigates += sim.watch.frigates(star)
	var laid_up := 0
	for ship in sim.ships:
		if ship.role == "frigate" and ship.alive and ship.laid_up and not ship.reserve:
			laid_up += 1
	var strength := float(maxi(1, rival.warships))
	var push: Vector2
	var weighs_odds := rival.intention in [Rival.Intention.EXPANSIONIST, Rival.Intention.OPPORTUNIST]
	match rival.intention:
		Rival.Intention.EXPANSIONIST:
			push = Vector2(0.2 + 0.25 * near_colonies + (0.15 if not claim_targets(sim, rival).is_empty() else 0.0),
					near_frigates / strength)
		Rival.Intention.OPPORTUNIST:
			push = Vector2(0.2 + 0.3 * open_colonies + 0.1 * laid_up, reach_frigates / strength)
		Rival.Intention.DEFENSIVE:
			push = Vector2(0.1 + 0.3 * near_frigates + 0.1 * near_colonies, 0.35)
		_:
			_choose_target(sim, rival)
			push = Vector2(0.4 + (0.2 if rival.target_star >= 0 else 0.0), near_frigates / strength)
	var flag := flag_shown(rival, day)
	if rival.intention == Rival.Intention.OPPORTUNIST:
		push.y += FLAG_DETER * flag
	else:
		push.x += FLAG_PROVOKE * flag
	push.x += rival.stirred
	if rival.rules >= Rival.Rules.ENGAGE:
		if weighs_odds:
			push.y += ENGAGE_PRESSURE
		else:
			push.x += ENGAGE_PRESSURE
	return push


## Frigates in its claims on average since it last weighed its course, up to FLAG_MOST.
static func flag_shown(rival: Rival, day: int) -> float:
	return minf(FLAG_MOST, rival.flag_days / maxf(1.0, day - rival.flag_since))


# A claim where its frigates are showing the flag now, if it saw them lately; -1 if none.
func _flagged(sim: Simulation, rival: Rival, day: int) -> int:
	if rival.flag_star < 0 or day - rival.flag_day > FLAG_RECENT or not rival.claims.has(rival.flag_star):
		return -1
	if _frigates_at(sim, rival.flag_star, day) == 0 or not _route_ok(sim, rival, rival.flag_star):
		return -1
	return rival.flag_star


func _frigates_at(sim: Simulation, star: int, day: int) -> int:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up and sim.economy.system_of(s, day) == star).size()


## Once a quarter a rival may climb a step or step back down, and then acts on where it stands.
func weigh(sim: Simulation, rival: Rival, day: int) -> void:
	var push := pressure(sim, rival, day)
	if sim.credibility:
		sim.credibility.flag_shown(sim, rival, rival.flag_days, day)
	if rival.flag_days >= Credibility.FLAG_PER_DAYS:
		if sim.government.drift.flag_shown(rival, day):
			sim.government.conduct.add(RegimeDrift.FLAG, day + sim.courier_delay(rival.flag_star, 0.0),
					"showed the flag in %s's claims" % rival.name, Conduct.wants_talks(sim, rival))
		sim.credibility.roll_tests(rival)
	rival.flag_days = 0.0
	rival.flag_since = day
	rival.deterred = rival.deterred + 1 if push.y > push.x else 0
	var climb := clampf((push.x - push.y) * rival.trait_of("aggression") * rival.climb_factor()
			* Credibility.climb_factor(rival), 0.0, MOST_CHANCE)
	# With little to provoke it, a rival slowly calms down.
	var calm := CALM_CHANCE if push.x - push.y < CALM_BELOW else 0.0
	var fall := clampf((push.y - push.x + calm) / rival.trait_of("grudge") * Credibility.fall_factor(rival),
			0.0, MOST_CHANCE)
	var top := available_top(sim, rival, day)
	# More losses than it tolerates in a year make it step back.
	var hurt := rival.year_losses >= ceili(LOSSES_TOLERATED * rival.trait_of("loss_tolerance"))
	if hurt:
		rival.deterred += 1
	var roll := _rng.next()
	if rival.step < top and roll < climb and not hurt:
		rival.set_step(rival.step + 1, day)
	elif rival.step > 0 and (roll < fall or rival.step > top or hurt):
		rival.set_step(rival.step - 1, day)
	rival.stirred *= maxf(0.0, 1.0 - STIR_FADE / rival.trait_of("grudge"))
	if rival.step >= Rival.Step.ULTIMATUM and day - rival.ultimatum_day >= ULTIMATUM_GAP and open_ultimatum(rival) == null:
		_issue_ultimatum(sim, rival, day)
	_act(sim, rival, day)


## The highest step it can act out now: each needs something of the Admiral's within reach.
func available_top(sim: Simulation, rival: Rival, day: int) -> int:
	var top := rival.top_step()
	if day < rival.content_until or sim.diplomacy and sim.diplomacy.treaty_with(rival):
		top = mini(top, Rival.Step.CLAIMS)
	# Under a ceasefire or an armistice it keeps its ships about, but fires on nobody.
	if sim.diplomacy and sim.diplomacy.ceasefire_with(rival) or sim.war and sim.war.armistice_with(rival):
		top = mini(top, Rival.Step.SHADOWING)
	if top >= Rival.Step.ULTIMATUM and clash_target(sim, rival, day) < 0:
		top = Rival.Step.CLASHES
	if top >= Rival.Step.CLASHES and clash_target(sim, rival, day) < 0 and shipyard_target(sim, rival, day) < 0 and depot_target(sim, rival, day) < 0:
		top = Rival.Step.HARASSMENT
	if top >= Rival.Step.HARASSMENT and harass_target(sim, rival) < 0:
		top = Rival.Step.SHADOWING
	if top >= Rival.Step.SHADOWING and shadow_target(sim, rival, day) < 0:
		top = Rival.Step.CLAIMS
	return top


func _act(sim: Simulation, rival: Rival, day: int) -> void:
	if rival.step >= Rival.Step.PROBES and rival.scout.is_home(day):
		var targets := probe_targets(sim, rival)
		if not targets.is_empty():
			_dispatch(sim, rival.scout, day, targets[_rng.index(targets.size())],
					lerpf(PROBE_STAY[0], PROBE_STAY[1], _rng.next()))
	elif rival.step < Rival.Step.PROBES:
		_recall(sim, rival.scout, day)
	if rival.step >= Rival.Step.CLAIMS and rival.claims.size() < max_claims(rival):
		var chance := CLAIM_CHANCE
		match rival.intention:
			Rival.Intention.EXPANSIONIST:
				chance = KEEN_CLAIM_CHANCE
			Rival.Intention.HOSTILE:
				chance = HOSTILE_CLAIM_CHANCE
			Rival.Intention.OPPORTUNIST:
				chance = OPPORTUNIST_CLAIM_CHANCE
		if _rng.next() < chance:
			_claim(sim, rival, day)
	var answer := answers_flag(sim, rival, day) and _flag_rng.next() < FLAG_HARASS
	# Refused a colony it means to have, it goes to take it, and stays until it has.
	if blockades.of(rival) or sim.retaking and (sim.retaking.is_countering(rival) or sim.landings.is_countering(rival)) or sim.open_war and sim.open_war.campaign(sim, rival, day) or blockades.sail(sim, rival, day):
		return
	if (rival.step >= Rival.Step.SHADOWING or answer) and rival.shadow.is_home(day):
		_send_warships(sim, rival, day, answer)
	elif rival.step < Rival.Step.SHADOWING and not answer:
		_recall(sim, rival.shadow, day)


## Whether a rival may answer frigates showing the flag in its claims by harassing shipping
## now: not an opportunist, at claims or above, the flag seen lately, nothing holding it
## back, and a lane within its reach and one jump farther.
func answers_flag(sim: Simulation, rival: Rival, day: int) -> bool:
	if rival.intention == Rival.Intention.OPPORTUNIST or rival.step < Rival.Step.CLAIMS:
		return false
	if rival.flag_star < 0 or day - rival.flag_day > FLAG_ANSWER_DAYS:
		return false
	if day < rival.content_until or rival.at_war:
		return false
	if sim.diplomacy and (sim.diplomacy.treaty_with(rival) or sim.diplomacy.ceasefire_with(rival)):
		return false
	if sim.war and sim.war.armistice_with(rival):
		return false
	return harass_target(sim, rival, REACH + FLAG_REACH) >= 0


# Sends warships out on the mission its step calls for, or to harass shipping in answer to
# the flag shown in its claims.
func _send_warships(sim: Simulation, rival: Rival, day: int, answer := false) -> void:
	var guard := rival.trait_of("home_guard")
	var mission := Rival.Mission.SHADOW
	var target := -1
	var most := SHADOW_SHIPS
	var share := 0.5
	var stay := SHADOW_STAY
	var angry := day - rival.refused_day < REFUSED_DAYS
	if rival.step >= Rival.Step.CLASHES and (angry or _rng.next() < CLASH_CHANCE):
		target = clash_target(sim, rival, day)
		var yard := shipyard_target(sim, rival, day)
		if yard >= 0 and (target < 0 or _yard_rng.next() < SHIPYARD_RAID_CHANCE):
			target = yard
		var depot := depot_target(sim, rival, day)
		if depot >= 0 and (target < 0 or _depot_rng.next() < DEPOT_RAID_CHANCE):
			target = depot
		if target >= 0:
			mission = Rival.Mission.CLASH
			most = CLASH_SHIPS + int(angry)
			share = CLASH_HOME_SHARE
			stay = CLASH_STAY
	var answering := -1
	if target < 0 and (rival.step >= Rival.Step.HARASSMENT or answer):
		target = harass_target(sim, rival, REACH + FLAG_REACH if answer else REACH)
		if target >= 0:
			mission = Rival.Mission.HARASS
			most = HARASS_SHIPS
			stay = HARASS_STAY
			if answer:
				answering = rival.flag_star
				answers += 1
	if target < 0:
		target = shadow_target(sim, rival, day)
	var going := mini(most, rival.free_warships() - ceili(rival.warships * share * guard))
	if going <= 0 or target < 0:
		return
	var detachment := rival.shadow
	detachment.mission = mission
	detachment.count = going
	detachment.hulls.assign(range(going).map(func(_i: int) -> float: return Battle.FRIGATE_HULL))
	detachment.stopped.clear()
	detachment.raided = false
	detachment.answering = answering
	_dispatch(sim, detachment, day, target, lerpf(stay[0], stay[1], _rng.next()))


## A colony that has left Sol becomes a state with one system. It only wants to be left alone, until
## it is given reason to think otherwise.
func found_state(sim: Simulation, colony: Colony, rng: SimRng, name: String) -> Rival:
	var star := colony.star
	if star.rival_claim >= 0 and by_id(star.rival_claim):
		by_id(star.rival_claim).claims.erase(star.id)
	star.rival_claim = -1
	star.rival_claim_known = -1
	var state := Rival.new()
	state.id = list.size()
	state.name = name
	state.tag = _free_tag(colony.name)
	state.home = star.id
	state.systems.append(star.id)
	state.founded = sim.now
	star.rival = state.id
	state.intention = Rival.Intention.DEFENSIVE
	state.values.assign([Rival.Value.SELF_DIRECTION, 1 + rng.index(Rival.Value.size() - 1)])
	state.warships = YOUNG_WARSHIPS
	state.start_trust()
	state.reach = sim.count_hops(state.systems)
	state.scout = _detachment(state, Rival.Kind.SCOUT)
	state.shadow = _detachment(state, Rival.Kind.WARSHIPS)
	list.append(state)
	if sim.credibility:
		sim.credibility.meet(state)
	return state


# Three letters for the map that no other state uses.
func _free_tag(place: String) -> String:
	var letters := ""
	for letter in place.to_upper():
		if letter >= "A" and letter <= "Z":
			letters += letter
	letters += "FREE"
	for last in range(2, letters.length()):
		var tag := letters.left(2) + letters[last]
		if not list.any(func(r: Rival) -> bool: return r.tag == tag):
			return tag
	return "F%02d" % list.size()


func _new_year(sim: Simulation, rival: Rival, day: int) -> void:
	rival.year_losses = 0
	rival.building += (BUILD_PER_YEAR * rival.trait_of("arms") * (YOUNG_BUILD if rival.founded > -INF else 1.0)
			* (OpenWar.BUILD if rival.open_war else 1.0) * (Overtures.BUILD if sim.overtures.is_tiring(rival) else 1.0) * maxf(0.0, 1.0 - float(rival.closed_days) / Economy.YEAR))
	rival.closed_days = 0
	var most := OpenWar.LIMIT_SHIPS if day < rival.limit_until else MAX_WARSHIPS
	while rival.building >= 1.0:
		rival.building -= 1.0
		rival.warships = maxi(rival.warships, mini(most, rival.warships + 1))
	if rival.is_divided() and _rng.next() < 0.5:
		rival.leading = 1 - rival.leading
	var drift := rival.trait_of("drift")
	var frigates := sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up).size()
	var to := -1
	match rival.intention:
		Rival.Intention.DEFENSIVE:
			if rival.warships > frigates * 1.3 + 1.0:
				to = Rival.Intention.OPPORTUNIST
		Rival.Intention.EXPANSIONIST:
			if claim_targets(sim, rival).is_empty():
				to = Rival.Intention.HOSTILE
		Rival.Intention.OPPORTUNIST:
			if rival.deterred >= 3:
				to = Rival.Intention.DEFENSIVE
	if to >= 0 and _rng.next() < CHANGE_CHANCE * drift:
		rival.set_intention(to, day)
		return
	if _rng.next() < DRIFT_CHANCE * drift:
		var active := rival.active_values()
		to = _rng.index(Rival.Intention.size())
		if active.has(Rival.Value.POWER):
			to = Rival.Intention.OPPORTUNIST
		elif active.has(Rival.Value.SECURITY):
			to = Rival.Intention.DEFENSIVE
		rival.set_intention(to, day)


# ---------- Where it goes ----------

static func max_claims(rival: Rival) -> int:
	return KEEN_MAX_CLAIMS if rival.intention == Rival.Intention.EXPANSIONIST else MAX_CLAIMS


## Systems the Admiral holds that its scouts can reach: Sol and the colonies.
func probe_targets(sim: Simulation, rival: Rival) -> Array[int]:
	var result: Array[int] = []
	if rival.reach[0] <= PROBE_JUMPS:
		result.append(0)
	for colony in sim.economy.colonies:
		if rival.reach[colony.star.id] <= PROBE_JUMPS and _route_ok(sim, rival, colony.star.id):
			result.append(colony.star.id)
	return result


## Empty systems worth claiming next to its space or its earlier claims, so it spreads one
## jump at a time. A rival that values tradition wants the ones with Rush-era claim names first.
func claim_targets(sim: Simulation, rival: Rival) -> Array[int]:
	var result: Array[int] = []
	var from := sim.count_hops(Array(rival.systems + rival.claims, TYPE_INT, "", null))
	for star in sim.stars:
		if (star.id != 0 and not star.outpost and star.rival < 0 and star.rival_claim < 0
				and not (sim.depots and sim.depots.at(star.id))
				and not (sim.lost_colonies and sim.lost_colonies.holds(star.id))
				and star.main_body != null and from[star.id] == 1
				and not (sim.diplomacy and sim.diplomacy.recognized_ours(star.id, rival))):
			result.append(star.id)
	if rival.active_values().has(Rival.Value.TRADITION):
		var named := result.filter(func(id: int) -> bool: return sim.stars[id].claim != "")
		if not named.is_empty():
			result.assign(named)
	return result


## The Admiral's system its warships would shadow: the colony it wants if it is hostile; any
## colony within reach for an expansionist, which patrols its whole frontier; otherwise the
## nearest colony within reach; failing those, a system near its border where the Admiral's
## frigates are, or a fuel depot. -1 if there is none.
func shadow_target(sim: Simulation, rival: Rival, day: int) -> int:
	# Frigates showing the flag in its claim draw all but an opportunist there.
	var flagged := _flagged(sim, rival, day)
	if flagged >= 0 and rival.intention != Rival.Intention.OPPORTUNIST:
		return flagged
	if rival.intention == Rival.Intention.HOSTILE:
		_choose_target(sim, rival)
		if rival.target_star >= 0 and _can_sail(sim, rival, rival.target_star):
			return rival.target_star
	var best := -1
	var frontier: Array[int] = []
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if rival.reach[star] <= REACH and _route_ok(sim, rival, star):
			frontier.append(star)
			if best < 0 or rival.reach[star] < rival.reach[best]:
				best = star
	if rival.intention == Rival.Intention.EXPANSIONIST and not frontier.is_empty():
		return frontier[_rng.index(frontier.size())]
	if rival.intention == Rival.Intention.OPPORTUNIST:
		var open := unguarded(sim, rival, day, REACH)
		if not open.is_empty():
			return open[_rng.index(open.size())]
	if best >= 0:
		return best
	for ship in sim.ships:
		if ship.role == "frigate" and ship.alive and not ship.laid_up:
			var star := sim.economy.system_of(ship, day)
			if star > 0 and rival.reach[star] <= NEAR and sim.stars[star].rival < 0 and _route_ok(sim, rival, star):
				return star
	return depot_target(sim, rival, day)


## A system on the Admiral's shipping lanes within some jumps of its space, nearest it, where its
## warships can stop cargo transports: for a hostile state, on a lane serving the colony it wants,
## nearest that colony; for an expansionist, next to its claims if it can. -1 if there is none.
func harass_target(sim: Simulation, rival: Rival, reach := REACH) -> int:
	var lanes := _lanes(sim)
	if rival.intention == Rival.Intention.HOSTILE:
		_choose_target(sim, rival)
		var wanted := rival.target_star
		var closest := -1
		var gap := sim.count_hops([wanted]) if wanted >= 0 else PackedInt64Array()
		for lane in lanes:
			if wanted < 0 or wanted not in [lane.x, lane.y]:
				continue
			for star in sim.find_route(lane.x, lane.y):
				if (star != 0 and sim.stars[star].rival < 0 and rival.reach[star] <= reach
						and (closest < 0 or gap[star] < gap[closest]) and _can_sail(sim, rival, star)
						and not _deterred(sim, rival, star)):
					closest = star
		if closest >= 0:
			return closest
	if rival.intention == Rival.Intention.EXPANSIONIST and not rival.claims.is_empty():
		var near_claims := sim.count_hops(Array(rival.claims, TYPE_INT, "", null))
		var nearest := -1
		for lane in lanes:
			for star in sim.find_route(lane.x, lane.y):
				if (star != 0 and sim.stars[star].rival < 0 and rival.reach[star] <= reach and near_claims[star] <= 1
						and (nearest < 0 or near_claims[star] < near_claims[nearest]) and _can_sail(sim, rival, star)
						and not _deterred(sim, rival, star)):
					nearest = star
		if nearest >= 0:
			return nearest
	var best := -1
	for lane in lanes:
		for star in sim.find_route(lane.x, lane.y):
			if (star != 0 and sim.stars[star].rival < 0 and rival.reach[star] <= reach
					and (best < 0 or _distance(sim, rival, star) < _distance(sim, rival, best)) and _can_sail(sim, rival, star)
						and not _deterred(sim, rival, star)):
				best = star
	return best


# The two ends of each lane that cargo transports run: supply routes, and the way to the fuel depots.
func _lanes(sim: Simulation) -> Array[Vector2i]:
	var lanes: Array[Vector2i] = []
	for ship in sim.ships:
		if ship.role != "cargo" or not ship.alive or ship.laid_up:
			continue
		if ship.duty:
			lanes.append(Vector2i(ship.duty.from, ship.duty.to))
		elif ship.fuel_run > 0:
			lanes.append(Vector2i(0, ship.fuel_run))
		elif ship.hauls:
			for depot in sim.depots.list:
				if depot.is_open(sim.now):
					lanes.append(Vector2i(0, depot.star))
	return lanes


## Where its warships would go looking for a fight: a system near its border where the
## Admiral's frigates are, otherwise a colony near its border to raid. A hostile state goes
## for the colony it wants, or frigates next to it, from farther away. -1 if there is none.
func clash_target(sim: Simulation, rival: Rival, day: int) -> int:
	if rival.intention == Rival.Intention.HOSTILE:
		# A hostile state may test the frigates sent to show the flag.
		var flagged := _flagged(sim, rival, day)
		if flagged >= 0 and _flag_rng.next() < FLAG_TEST:
			return flagged
		_choose_target(sim, rival)
		var wanted := rival.target_star
		if wanted >= 0 and rival.reach[wanted] <= REACH and _can_sail(sim, rival, wanted) and not _deterred(sim, rival, wanted):
			return wanted
	# An opportunist goes for a colony with no frigate on guard, nearest first.
	if rival.intention == Rival.Intention.OPPORTUNIST:
		var open := unguarded(sim, rival, day, REACH).filter(func(s: int) -> bool: return not _deterred(sim, rival, s))
		if not open.is_empty():
			open.sort_custom(func(a: int, b: int) -> bool: return _distance(sim, rival, a) < _distance(sim, rival, b))
			return open[0]
	var best := -1
	for ship in sim.ships:
		if ship.role == "frigate" and ship.alive and not ship.laid_up:
			var star := sim.economy.system_of(ship, day)
			if (star > 0 and sim.stars[star].rival < 0 and rival.reach[star] <= NEAR
					and (best < 0 or rival.reach[star] < rival.reach[best]) and _route_ok(sim, rival, star)
					and not _deterred(sim, rival, star)):
				best = star
	if best >= 0:
		return best
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if (rival.reach[star] <= NEAR and (best < 0 or _distance(sim, rival, star) < _distance(sim, rival, best)) and _can_sail(sim, rival, star)
				and not _deterred(sim, rival, star)):
			best = star
	return best


## The working forward shipyard nearest its space and within its reach that a rival would raid,
## or -1. A hostile state goes for any, an opportunist only for one it counts as unguarded.
func shipyard_target(sim: Simulation, rival: Rival, day: int) -> int:
	if not raids_shipyards(rival):
		return -1
	var best := -1
	for star: int in sim.economy.shipyards:
		if rival.intention == Rival.Intention.OPPORTUNIST and not is_unguarded(sim, star):
			continue
		if (sim.economy.shipyards[star].is_working(day) and rival.reach[star] <= SHIPYARD_REACH
				and (best < 0 or rival.reach[star] < rival.reach[best]) and _route_ok(sim, rival, star)
				and not _deterred(sim, rival, star)):
			best = star
	return best


## The fuel depot nearest its space, open and not empty, that its warships would wreck, or -1. An opportunist only goes for
## one it counts as unguarded.
func depot_target(sim: Simulation, rival: Rival, day: int) -> int:
	var best := -1
	for depot in sim.depots.list if sim.depots else []:
		var star: int = depot.star
		if (depot.is_open(day) and depot.fuel() >= 1.0 and (best < 0 or rival.reach[star] < rival.reach[best]) and _can_sail(sim, rival, star)
				and not (rival.intention == Rival.Intention.OPPORTUNIST and not is_unguarded(sim, star))
				and not _deterred(sim, rival, star)):
			best = star
	return best


static func raids_shipyards(rival: Rival) -> bool:
	return rival.intention in [Rival.Intention.HOSTILE, Rival.Intention.OPPORTUNIST]


## A colony counts as unguarded when a frigate has been there less than this share of the
## time lately, as far as the rival knows.
const UNGUARDED := 0.25


static func is_unguarded(sim: Simulation, star: int) -> bool:
	return sim.watch.level(star) < UNGUARDED


## The Admiral's colonies within some jumps of its space, on a route it can take, that it
## counts as unguarded.
func unguarded(sim: Simulation, rival: Rival, day: int, jumps: int) -> Array[int]:
	var result: Array[int] = []
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if rival.reach[star] <= jumps and is_unguarded(sim, star) and _can_sail(sim, rival, star):
			result.append(star)
	return result


# A hostile rival wants the Admiral's colony nearest its space, of those its warships can reach.
func _choose_target(sim: Simulation, rival: Rival) -> void:
	if rival.target_star >= 0 and sim.stars[rival.target_star].outpost and in_range(rival, rival.target_star):
		return
	rival.target_star = -1
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if in_range(rival, star) and (rival.target_star < 0 or _distance(sim, rival, star) < _distance(sim, rival, rival.target_star)):
			rival.target_star = star


## How many jumps from its own worlds its warships operate.
static func range_of(rival: Rival) -> int:
	return WAR_RANGE if rival.at_war and rival.intention == Rival.Intention.HOSTILE else RANGE


static func in_range(rival: Rival, star: int) -> bool:
	return rival.reach[star] <= range_of(rival)


# Whether its warships can be sent to a system.
func _can_sail(sim: Simulation, rival: Rival, dest: int) -> bool:
	return in_range(rival, dest) and _route_ok(sim, rival, dest)


# How far a system is from its space, for picking where to strike.
static func _distance(sim: Simulation, rival: Rival, star: int) -> int:
	return rival.reach[star] - (FUEL_DRAW if Fuel.is_worth_raiding(sim, star, sim.now) else 0)


# Its ships never pass through Sol on the way somewhere else.
func _route_ok(sim: Simulation, rival: Rival, dest: int) -> bool:
	var route := sim.find_route(rival.home, dest)
	if route.size() < 2:
		return false
	for i in range(1, route.size() - 1):
		if route[i] == 0:
			return false
	return true


func _claim(sim: Simulation, rival: Rival, day: int) -> void:
	var targets := claim_targets(sim, rival)
	# Belts rich in iridium go first, but it doesn't race the Admiral for those near Sol.
	var rich := targets.filter(func(id: int) -> bool: return sim.stars[id].rich_belt() != null and sim.hops[id] > SOL_BELTS)
	if not rich.is_empty():
		targets.assign(rich)
	if targets.is_empty():
		return
	claim_star(sim, rival, sim.stars[targets[_rng.index(targets.size())]], day)


## Whether a rival's claim keeps settlers and fuel depots out of a system, or would as far as headquarters
## knows. In a war with it, its claims count for nothing.
func bars_claim(sim: Simulation, star: int, as_known := false) -> bool:
	var claim := sim.stars[star].rival_claim_known if as_known else sim.stars[star].rival_claim
	var claimant := by_id(claim)
	return claim >= 0 and not (claimant and claimant.at_war and not (sim.war and sim.war.armistice_with(claimant)))


## A claim is over: someone else holds the system.
func drop_claim(star: StarSystem) -> void:
	if by_id(star.rival_claim):
		by_id(star.rival_claim).claims.erase(star.id)
	star.rival_claim = -1


## Headquarters hears that nobody claims it any more.
func heard_claim_dropped(star: StarSystem) -> void:
	if star.rival_claim < 0:
		star.rival_claim_known = -1


## It claims a system and broadcasts the claim.
func claim_star(sim: Simulation, rival: Rival, star: StarSystem, day: int) -> void:
	star.rival_claim = rival.id
	rival.claims.append(star.id)
	var report := sim.send_report(day + sim.courier_delay(star.id, 0.0),
			"CLAIM: %s claims %s and warns other ships away (broadcast on Day %d)." % [
			_capitalized(rival.name), star.full_name(), day], "hos", true, Alerts.Kind.POLITICS)
	report.effect = Simulation.Effect.RIVAL_CLAIM
	report.day = day
	report.star = star.id
	report.rival = rival
	report.then(_heard_claim.bind(sim, rival, star.id))


# The Hawks may answer a claim by asking for the flag to be shown there.
func _heard_claim(sim: Simulation, rival: Rival, star: int) -> void:
	var gov := sim.government
	var hawks := gov.seats(Councillor.Faction.HAWKS)
	if hawks == 0 or gov.ending or gov.refusals.rests(Mandate.Kind.SHOW_FLAG, sim.now) or not rival.claims.has(star) or rival.at_war:
		return
	if gov.mandates.any(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.SHOW_FLAG and m.state == Mandate.State.OPEN):
		return
	if sim.diplomacy and (sim.diplomacy.treaty_with(rival) or sim.diplomacy.recognized_theirs(star)):
		return
	if _flag_rng.next() >= FLAG_ASK * hawks:
		return
	gov.add_mandate(sim, Mandate.Kind.SHOW_FLAG, star, rival.id, "The Hawks answer the claim of %s to %s" % [
			rival.name, sim.stars[star].full_name()], FLAG_MANDATE_DAYS)


# Each day: frigates in a rival's claims show the flag; in its own systems, short of war,
# they are an incursion.
func _watch_frigates(sim: Simulation, day: int) -> void:
	for ship in sim.ships:
		var star := -1
		if ship.role == "frigate" and ship.alive and not ship.laid_up:
			star = sim.economy.system_of(ship, day)
		if star <= 0:
			_incursions.erase(ship.id)
			continue
		var system := sim.stars[star]
		if system.rival >= 0:
			if (sim.retaking and sim.retaking.covers(sim, ship, star, day)
					or sim.landings and sim.landings.is_leaving(star, day)):
				_incursions.erase(ship.id)
				continue
			# A port the treaty opens to our ships. One still there when the treaty ends isn't taken for a raid.
			if sim.diplomacy and sim.diplomacy.port_at(star, day):
				_incursions[ship.id] = star
				continue
			if _incursions.get(ship.id, -1) != star:
				_incursions[ship.id] = star
				var owner := by_id(system.rival)
				if day < owner.founded + YOUNG_GRACE:
					_incursions.erase(ship.id)
				elif not owner.at_war:
					_incursion(sim, owner, ship, star, day)
			continue
		_incursions.erase(ship.id)
		if system.rival_claim < 0 or sim.diplomacy and sim.diplomacy.recognized_theirs(star):
			continue
		var rival := by_id(system.rival_claim)
		rival.flag_days += 1.0
		flag_total += 1.0
		rival.flag_star = star
		rival.flag_day = day
		_doves_object(sim, rival, ship, star, day)


# The Doves object once a mission, or once a treaty, to the flag shown in the rival's claim.
func _doves_object(sim: Simulation, rival: Rival, ship: Ship, star: int, day: int) -> void:
	if sim.diplomacy == null:
		return
	var about: Object = null
	var what := ""
	var envoy := sim.diplomacy.active_envoy()
	var treaty := sim.diplomacy.treaty_with(rival)
	if envoy and envoy.rival == rival and envoy.stage in [Diplomacy.Stage.CONTACT, Diplomacy.Stage.AWAITING, Diplomacy.Stage.TALKS]:
		about = envoy
		what = "while the envoy %s seeks talks with it" % envoy.name
	elif treaty and treaty.heard >= 0.0:
		about = treaty
		what = "while the treaty with it is in force"
	if about == null or _objected.has(about):
		return
	_objected[about] = true
	var report := sim.send_report(day + sim.courier_delay(star, 0.0),
			"DOVES OBJECT: %s showed the flag at %s, which %s claims, on Day %d, %s." % [
			ship.name, sim.stars[star].full_name(), rival.name, day, what], "hos", false)
	report.then(sim.government.heard_feelings.bind({Councillor.Faction.DOVES: -FLAG_OBJECTION}))


# A frigate entered the rival's own space short of war. Under a treaty it is a violation.
func _incursion(sim: Simulation, rival: Rival, ship: Ship, star: int, day: int) -> void:
	incursions += 1
	rival.stirred += INCURSION_STIR
	sim.government.drift.shift(RegimeDrift.INCURSION, day, "sent frigates into %s's space" % rival.name)
	var treaty := sim.diplomacy.treaty_with(rival) if sim.diplomacy else null
	var what := "%s entered %s, its own space" % [ship.name, sim.stars[star].full_name()]
	if treaty and treaty.heard >= 0.0:
		sim.diplomacy.fleet_violated(sim, treaty, day, what, Rival.TRUST_INCURSION)
		return
	# A violation has points of its own.
	sim.government.conduct.add(RegimeDrift.INCURSION, day + sim.courier_delay(star, 0.0),
			"sent %s into %s's space" % [ship.name, rival.name], Conduct.wants_talks(sim, rival))
	rival.change_trust(Rival.TRUST_INCURSION, day)
	var report := sim.send_report(day + sim.courier_delay(rival.home, 0.0),
			"INCURSION: %s protests that on Day %d %s. Short of war, the rules of engagement keep our warships out of a rival's space." % [
			_capitalized(rival.name), day, what], "hos", true)
	report.then(sim.government.heard_feelings.bind({Councillor.Faction.DOVES: -INCURSION_DOVES}))
	report.then(sim.government.heard_lost_confidence.bind(sim, INCURSION_CONFIDENCE))


static func _capitalized(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


# Sends a scout or warships from home to a star, to stay a while and come home.
func _dispatch(sim: Simulation, detachment: Rival.Detachment, day: int, target: int, stay: float) -> void:
	var home := detachment.rival.home
	var route := sim.find_route(home, target)
	if route.size() < 2:
		return
	var legs := detachment.track.legs
	var i := detachment.track.leg_index_at(day)
	var waiting: Leg = legs[i]
	legs.resize(i)
	legs.append(Leg.stay(home, 1.0, waiting.t0, day))
	var t := float(day)
	for k in range(1, route.size()):
		legs.append(Leg.jump(route[k - 1], route[k], t, t + Simulation.JUMP_DAYS))
		t += Simulation.JUMP_DAYS
	legs.append(Leg.stay(target, 1.0, t, t + stay))
	t += stay
	for k in range(route.size() - 1, 0, -1):
		legs.append(Leg.jump(route[k], route[k - 1], t, t + Simulation.JUMP_DAYS))
		t += Simulation.JUMP_DAYS
	legs.append(Leg.stay(home, 1.0, t, Leg.FOREVER))
	detachment.target = target
	detachment.home_by = t
	detachment.identified = false


# Turns a detachment for home from wherever it is.
## Calls a rival's scout and warships home, as when it signs a treaty.
## Agreeing to peace talks, a rival calls home warships sent to fight; it keeps its scouts out.
func cease_fire(sim: Simulation, rival: Rival, day: int) -> void:
	if rival.shadow.kind == Rival.Kind.WARSHIPS and rival.shadow.mission != Rival.Mission.SHADOW:
		_recall(sim, rival.shadow, day)


func recall_warships(sim: Simulation, rival: Rival, day: int) -> void:
	for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
		_recall(sim, detachment, day)


func _recall(sim: Simulation, detachment: Rival.Detachment, day: int) -> void:
	if detachment.home_by <= day:
		return
	var legs := detachment.track.legs
	var i := detachment.track.leg_index_at(day)
	var leg: Leg = legs[i]
	var from: int
	var t: float
	if leg.kind == Leg.Kind.JUMP:
		legs.resize(i + 1)
		from = leg.to_star
		t = leg.t1
	else:
		legs.resize(i)
		legs.append(Leg.stay(leg.star, 1.0, leg.t0, day))
		from = leg.star
		t = day
	var route := sim.find_route(from, detachment.rival.home)
	for k in range(1, route.size()):
		legs.append(Leg.jump(route[k - 1], route[k], t, t + Simulation.JUMP_DAYS))
		t += Simulation.JUMP_DAYS
	legs.append(Leg.stay(detachment.rival.home, 1.0, t, Leg.FOREVER))
	detachment.home_by = t


# ---------- On station ----------

# Each day its ships away from home may be identified, do what they were sent to do, and be
# fired on.
func _on_station(sim: Simulation, detachment: Rival.Detachment, day: int) -> void:
	if detachment.is_home(day):
		return
	var state := detachment.track.state_at(day)
	if state.is_jumping():
		return
	var star := state.star
	_identify(sim, detachment, star, day)
	if detachment.kind == Rival.Kind.SCOUT or detachment.hulls.is_empty():
		return
	if star == detachment.target:
		match detachment.mission:
			Rival.Mission.HARASS:
				_harass(sim, detachment, star, day)
			Rival.Mission.CLASH:
				_clash(sim, detachment, star, day)
			Rival.Mission.BLOCKADE:
				blockades.on_station(sim, detachment, star, day)
			Rival.Mission.COUNTERATTACK:
				sim.retaking.on_station(sim, detachment, star, day)
				sim.landings.on_station(sim, detachment, star, day)
			_:
				_warn_off(sim, detachment, star, day)
	if not detachment.hulls.is_empty() and not detachment.is_home(day):
		_fleet_fires(sim, detachment, star, day)


# The fleet may work out whose ships these are. Frigates do better with a good tactician
# aboard, outposts alone half as well.
func _identify(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	if detachment.identified:
		return
	var seen := sim.lookout(star, day)
	if seen[0] == INF:
		return
	var chance: float = IDENTIFY.get(sim.era.name, 0.2)
	var frigates := _frigates_in(sim, star, day)
	if frigates.is_empty():
		chance *= 0.5
	else:
		var best := 1
		for ship in frigates:
			var captain := sim.roster.captain_of(ship)
			best = maxi(best, captain.skills[Officer.Skill.TACTICS] if captain else 1)
		chance += IDENTIFY_PER_TACTICS * (best - 2)
	if detachment.kind == Rival.Kind.SCOUT:
		chance *= 2.0
	if _rng.next() >= chance:
		return
	detachment.identified = true
	# Ships already reported as unknown are reported again once identified.
	if detachment.seen_star == star and detachment.seen_trip == detachment.home_by:
		var report := sim.send_report(day + seen[0], "IDENTIFIED: the %s at %s %s %s, on Day %d%s." % [
				"ship" if detachment.count == 1 else "ships", sim.stars[star].full_name(),
				"is" if detachment.count == 1 else "are", detachment.what(), day, seen[1]], "hos", false)
		if star == 0 and detachment.kind == Rival.Kind.SCOUT and not frigates.is_empty() and _may_alarm(-1, day):
			report.text += " With %s on guard, the council is calm." % Combat.names(frigates)
		_mark_sighting(report, detachment, star, day)


func _frigates_in(sim: Simulation, star: int, day: int) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return (s.role == "frigate" and s.alive and not s.laid_up and not s.damaged
				and sim.economy.system_of(s, day) == star))


# Harassment: its warships stop the Admiral's cargo transports and impound their cargo. Frigates
# on hand may face them down, or fight if the council's rules allow.
func _harass(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	var rival := detachment.rival
	for ship in sim.ships:
		if ship.role not in ["cargo", "tanker"] or not Fuel.has_loot(ship, day):
			continue
		if sim.economy.system_of(ship, day) != star or day - detachment.stopped.get(ship.id, -1000) < RESTOP_DAYS:
			continue
		var state := ship.track.state_at(day)
		if not state.is_jumping() and state.f <= 0.0:
			continue
		if detachment.hulls.is_empty():
			return
		detachment.stopped[ship.id] = day
		detachment.identified = true
		var frigates := Combat.defenders(sim, star, day)
		var delay := sim.report_delay(state)
		if not frigates.is_empty():
			delay = minf(delay, sim.report_delay(frigates[0].track.state_at(day)))
			if _rng.next() < _backs_off(rival, detachment, frigates.size()):
				var faced := sim.send_report(day + delay, "%s faced down %s at %s on Day %d, and they let %s pass." % [
						Combat.names(frigates), detachment.what(), sim.stars[star].full_name(), day, ship.name],
						"rep", false)
				_mark_sighting(faced, detachment, star, day)
				faced.ship = frigates[0]
				faced.success = true
				if sim.credibility:
					sim.credibility.faced_down(sim, rival, day)
				continue
			if rival.rules >= Rival.Rules.DEFEND and frigates.size() >= DEFEND_ODDS * detachment.hulls.size():
				if fight(sim, detachment, frigates, day, Battle.Cause.ALLOWED).is_won():
					if sim.credibility:
						sim.credibility.faced_down(sim, rival, day)
					continue
		stops += 1
		if detachment.answering >= 0:
			answer_stops += 1
		var what := Fuel.loot_text(ship, day)
		Fuel.strip(ship, day)
		var why := ""
		if not frigates.is_empty() and rival.rules == Rival.Rules.HOLD_FIRE:
			why = " %s could not fire: the council's rules toward %s are to hold fire." % [
					Combat.names(frigates), rival.name]
		elif not frigates.is_empty() and frigates.size() < DEFEND_ODDS * detachment.hulls.size():
			why = " %s stood aside: %d warship%s were too many to fight." % [Combat.names(frigates),
					detachment.hulls.size(), "" if detachment.hulls.size() == 1 else "s"]
		elif frigates.is_empty():
			why = " It had no frigate to protect it."
		if detachment.answering >= 0:
			why += " Its commanding officer said it answers our frigates at %s, in space %s claims." % [
					sim.stars[detachment.answering].full_name(), rival.name]
		var report := sim.send_report(day + delay, "HARASSED: %s stopped %s at %s on Day %d and impounded %s.%s" % [
				_capitalized(detachment.what()), ship.name, sim.stars[star].full_name(), day, what, why], "hos", true, Alerts.Kind.RAID)
		_mark_sighting(report, detachment, star, day)
		report.effect = Simulation.Effect.RIVAL_HARASSED


# The chance its warships back off from this many frigates rather than press on.
static func _backs_off(rival: Rival, detachment: Rival.Detachment, frigates: int) -> float:
	return clampf(0.5 * frigates / maxf(1.0, detachment.hulls.size()) / rival.trait_of("nerve"), 0.1, 0.9)


# Border clashes: once a trip its warships fire on the Admiral's frigates, or raid an outpost
# with none, and then go home.
func _clash(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	if detachment.raided:
		return
	var frigates := _frigates_in(sim, star, day)
	if not frigates.is_empty():
		detachment.raided = true
		var battle := fight(sim, detachment, frigates, day, Battle.Cause.THEY_FIRED)
		if sim.credibility:
			sim.credibility.clashed(sim, detachment.rival, battle.is_won(), day)
		if not detachment.hulls.is_empty():
			_recall(sim, detachment, day)
		return
	var colony := sim.economy.colony_at(star)
	var depot := sim.depots.at(star) if sim.depots else null
	if depot and not depot.is_open(day):
		depot = null
	if colony == null and depot == null:
		return
	detachment.raided = true
	detachment.identified = true
	var wrecked := sim.depots.wreck(depot, day) if depot else ""
	if colony == null:
		var news := sim.send_report(day + sim.courier_delay(star, 0.0), "ATTACK: %s at %s %s. (Day %d.)" % [
				detachment.what(), sim.stars[star].full_name(), wrecked, day], "hos", true)
		_mark_sighting(news, detachment, star, day)
		news.effect = Simulation.Effect.RIVAL_ATTACK
		return
	var taken := minf(colony.stock, OUTPOST_TAKE)
	colony.stock -= taken
	colony.unrest = minf(100.0, colony.unrest + OUTPOST_UNREST)
	colony.attacked = day
	# A hostile state or an opportunist goes for the shipyard as well.
	var raid := []
	if raids_shipyards(detachment.rival) and sim.economy.shipyards.has(star):
		raid = sim.economy.raid_shipyard(sim, star, day)
	var report := sim.send_report(day + sim.courier_delay(star, 0.0),
			"ATTACK: %s fired on %s on Day %d%s. The settlers are frightened.%s" % [
			detachment.what(), colony.name, day, ", and took %.1f materials" % taken if taken > 0.05 else "",
			(raid[0] if raid else "") + (" They %s." % wrecked if depot else "")], "hos", true)
	if raid:
		report.then(raid[1])
	_mark_sighting(report, detachment, star, day)
	report.effect = Simulation.Effect.RIVAL_ATTACK


# Shadowing warships in one of the Admiral's systems may be warned off by frigates when the
# rules allow defending it. They leave, or stay, and an aggressive frigate may then open fire.
func _warn_off(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	var rival := detachment.rival
	if rival.rules < Rival.Rules.DEFEND or not detachment.identified or detachment.stopped.has(-1):
		return
	if star != 0 and sim.economy.colony_at(star) == null:
		return
	var frigates := Combat.defenders(sim, star, day)
	if frigates.is_empty():
		return
	detachment.stopped[-1] = day
	var delay := sim.report_delay(frigates[0].track.state_at(day))
	if _rng.next() < _backs_off(rival, detachment, frigates.size()):
		_recall(sim, detachment, day)
		var left := sim.send_report(day + delay, "%s warned off %s at %s on Day %d, and they left." % [
				Combat.names(frigates), detachment.what(), sim.stars[star].full_name(), day], "rep", false)
		_mark_sighting(left, detachment, star, day)
		left.ship = frigates[0]
		left.success = true
		return
	var aggressive := frigates.filter(func(s: Ship) -> bool:
		return Combat._head(sim, s).posture == Ship.Posture.AGGRESSIVE)
	var stayed := sim.send_report(day + delay, "%s warned off %s at %s on Day %d. They refused to leave%s." % [
			Combat.names(frigates), detachment.what(), sim.stars[star].full_name(), day,
			", so the frigates opened fire" if not aggressive.is_empty() else ""], "hos", true, Alerts.Kind.SIGHTING)
	_mark_sighting(stayed, detachment, star, day)
	if not aggressive.is_empty():
		fight(sim, detachment, frigates, day, Battle.Cause.ALLOWED)


# The fleet may open fire: frigates on the hunt or aggressive go after identified warships
# when the rules are Engage or the Admiral has told them to; a hot-headed captain may fire on
# ships nobody has identified, taking them for raiders.
func _fleet_fires(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	var rival := detachment.rival
	if day - detachment.fought < REGROUP_DAYS or sim.stars[star].rival == rival.id:
		return
	var frigates := Combat.defenders(sim, star, day)
	if frigates.is_empty():
		return
	var keen := frigates.filter(func(s: Ship) -> bool:
		var head := Combat._head(sim, s)
		return head.hunting or head.posture == Ship.Posture.AGGRESSIVE)
	if keen.is_empty():
		return
	var best := 1
	for ship in keen:
		var captain := sim.roster.captain_of(ship)
		best = maxi(best, captain.skills[Officer.Skill.TACTICS] if captain else 1)
	var catch := ENGAGE_CHANCE * (0.7 + 0.15 * best)
	if frigates.size() < ATTACK_ODDS * detachment.hulls.size():
		# Too few to take them on, though a hot-headed captain may not stop to count raiders.
		if detachment.identified or frigates.size() * Combat.OUTMATCHED < detachment.hulls.size():
			return
	if detachment.identified:
		var ordered := keen.filter(func(s: Ship) -> bool: return Combat._head(sim, s).engage_rivals)
		if rival.rules >= Rival.Rules.ENGAGE and _rng.next() < catch:
			fight(sim, detachment, frigates, day, Battle.Cause.ALLOWED)
		elif not ordered.is_empty() and _rng.next() < catch:
			fight(sim, detachment, frigates, day, Battle.Cause.BREACH)
		return
	for ship in keen:
		var captain := sim.roster.captain_of(ship)
		if captain == null:
			continue
		var hot := 0
		for item in [Officer.Trait.BOLD, Officer.Trait.GLORY_SEEKER, Officer.Trait.MAVERICK]:
			hot += int(captain.traits.has(item))
		var chance := INCIDENT_CHANCE * hot * (1.5 if Combat._head(sim, ship).posture == Ship.Posture.AGGRESSIVE else 1.0)
		if hot > 0 and _rng.next() < chance:
			var cause := Battle.Cause.ALLOWED if rival.rules >= Rival.Rules.ENGAGE else Battle.Cause.INCIDENT
			var battle := fight(sim, detachment, frigates, day, cause)
			battle.instigator = ship
			return


## A fight between the Admiral's frigates and a rival's warships. Warships that open fire only
## mean to make a point, unless they are there to hold a colony.
func fight(sim: Simulation, detachment: Rival.Detachment, frigates: Array[Ship], day: int,
		cause: Battle.Cause, in_earnest := false) -> Battle:
	var rival := detachment.rival
	var battle := Battle.new()
	battle.rival = rival
	battle.cause = cause
	battle.star = sim.stars[detachment.track.state_at(day).star]
	battle.day = day
	battle.pursuing = cause != Battle.Cause.THEY_FIRED
	battle.enemy_nerve = NERVE * rival.trait_of("nerve") * (CLASH_NERVE if cause == Battle.Cause.THEY_FIRED and not in_earnest else 1.0)
	if cause == Battle.Cause.THEY_FIRED and not in_earnest:
		battle.max_rounds = CLASH_ROUNDS
	for ship in frigates:
		battle.add_frigate(ship, sim.roster.captain_of(ship), false, Combat.drill(sim, ship, frigates, false, day))
		for mate in Combat.squadron(sim, ship):
			battle.leaders_before[mate.id] = mate.leader
	for hull in detachment.hulls:
		battle.add_warship(hull, rival.skill)
	var head := Combat._head(sim, frigates[0])
	battle.posture = head.posture
	battle.fight(_rng, Ship.WITHDRAW_LIMITS[head.withdraw])

	detachment.hulls.clear()
	for unit in battle.units:
		if not unit.ours and not unit.destroyed:
			detachment.hulls.append(unit.hull)
	var sunk := battle.raiders_met() - detachment.hulls.size()
	rival.warships = maxi(0, rival.warships - sunk)
	rival.losses += sunk
	rival.year_losses += sunk
	detachment.count = detachment.hulls.size()
	detachment.fought = day
	detachment.identified = true
	if detachment.hulls.is_empty():
		detachment.track.legs.assign([Leg.stay(rival.home, 1.0, day, Leg.FOREVER)])
		detachment.home_by = day
	elif battle.is_won():
		_recall(sim, detachment, day)
	var delay := INF
	for ship in frigates:
		delay = minf(delay, sim.report_delay(ship.track.state_at(day)))
	sim.combat._apply_damage(sim, battle, day)
	for id: int in battle.leaders_before:
		battle.leaders_after[id] = sim.ships[id].leader
	battle.text = sim.combat.describe(sim, battle) + _cause_text(sim, battle)
	var report := sim.send_report(day + delay, battle.text, "rep" if battle.is_won() else "hos", true, Alerts.Kind.BATTLE)
	report.effect = Simulation.Effect.BATTLE
	report.battle = battle
	sim.records.note_battle(sim, battle, report.arrives)
	if sim.war:
		sim.war.clashed(sim, rival, day, battle.star.id)
	if sim.credibility:
		sim.credibility.fought(rival, day)
	# Being fired on provokes it, and it may climb a step at once.
	if cause != Battle.Cause.THEY_FIRED:
		rival.stirred += FIRED_ON * rival.trait_of("grudge")
		if rival.step < available_top(sim, rival, day) and _rng.next() < SNAP_CHANCE * rival.trait_of("aggression"):
			rival.set_step(rival.step + 1, day)
	if cause in [Battle.Cause.BREACH, Battle.Cause.INCIDENT]:
		rival.change_trust(Rival.TRUST_FIRED, day)
		sim.send_report(day + sim.courier_delay(rival.home, 0.0), "PROTEST: %s protests that the fleet fired on its "
				% _capitalized(rival.name) + "warships at %s on Day %d without cause, and warns that it will answer." % [
				battle.star.full_name(), day], "hos", false)
	return battle


static func _cause_text(sim: Simulation, battle: Battle) -> String:
	match battle.cause:
		Battle.Cause.THEY_FIRED:
			return " They fired first."
		Battle.Cause.BREACH:
			return " The frigates fired first, on your orders, against the council's rules (%s)." % \
					Rival.RULES_NAMES[battle.rival.rules].to_lower()
	return ""


# ---------- Ultimatums ----------

## Its ultimatum still on the way or waiting for an answer, or null.
func open_ultimatum(rival: Rival) -> Ultimatum:
	for ultimatum in ultimatums:
		if ultimatum.rival == rival and ultimatum.answer == Answer.NONE:
			return ultimatum
	return null


## Ultimatums waiting for the Admiral's answer.
func open_ultimatums() -> Array[Ultimatum]:
	return ultimatums.filter(func(u: Ultimatum) -> bool: return u.is_open())


# It demands a small colony near its border if there is one, otherwise that the fleet keep away.
## The colony a rival would demand, or -1. A hostile state wants its target, however big; the
## others, a small colony near their border, or a jump farther off if it mines iridium.
func wanted_colony(sim: Simulation, rival: Rival) -> int:
	var wanted := -1
	if rival.intention == Rival.Intention.HOSTILE:
		_choose_target(sim, rival)
		if (rival.target_star >= 0 and sim.economy.colony_at(rival.target_star) and not _deterred(sim, rival, rival.target_star)
				and not _spared(sim, rival.target_star)):
			return rival.target_star
	for colony in sim.economy.colonies:
		var star := colony.star.id
		if (rival.reach[star] <= NEAR + int(Fuel.mines(colony)) and colony.stage <= Colony.Stage.SETTLEMENT and not colony.is_hub()
				and (wanted < 0 or _distance(sim, rival, star) < _distance(sim, rival, wanted)) and not _deterred(sim, rival, star)
				and not _spared(sim, star)):
			wanted = star
	# Doubting the Admiral will answer, it asks for a bigger colony, or one farther off.
	if wanted < 0 and rival.credibility < Credibility.BOLD_DEMANDS:
		for colony in sim.economy.colonies:
			var star := colony.star.id
			if (rival.reach[star] <= REACH and not colony.is_hub() and (wanted < 0 or _distance(sim, rival, star) < _distance(sim, rival, wanted))
					and not _deterred(sim, rival, star) and not _spared(sim, star)):
				wanted = star
	return wanted


# A colony lately won back is not demanded again for a while.
static func _spared(sim: Simulation, star: int) -> bool:
	return sim.retaking != null and sim.retaking.is_spared(star, sim.now)


## The finished forward shipyard nearest a rival's space, near enough to provoke it, or -1.
func unwelcome_shipyard(sim: Simulation, rival: Rival, day: float) -> int:
	var best := -1
	for star: int in sim.economy.shipyards:
		if (sim.economy.shipyard_at(star, day) and rival.reach[star] <= Economy.SHIPYARD_PROVOKES
				and (best < 0 or rival.reach[star] < rival.reach[best]) and not _deterred(sim, rival, star)):
			best = star
	return best


## Whether the Admiral has promised a rival not to build a forward shipyard at a system: until
## the day given, or -1.
func shipyard_barred_until(star: int, day: float) -> float:
	var until := -1.0
	for rival in list:
		if rival.no_shipyards.has(star) and day < rival.content_until and not rival.at_war:
			until = maxf(until, rival.content_until)
	return until


# A red line it believes the Admiral will hold keeps it from striking there.
func _deterred(sim: Simulation, rival: Rival, star: int) -> bool:
	return sim.credibility != null and sim.credibility.deters(rival, star)


func _issue_ultimatum(sim: Simulation, rival: Rival, day: int) -> void:
	var ultimatum := Ultimatum.new()
	ultimatum.rival = rival
	ultimatum.issued = day
	var wanted := wanted_colony(sim, rival)
	if wanted >= 0:
		ultimatum.demand = Demand.HAND_OVER
		ultimatum.star = wanted
	var yard := unwelcome_shipyard(sim, rival, day)
	if yard >= 0 and (wanted < 0 or _yard_rng.next() < DISMANTLE_CHANCE):
		ultimatum.demand = Demand.DISMANTLE
		ultimatum.star = yard
	if ultimatum.demand == Demand.HAND_OVER:
		blockades.make_up_mind(ultimatum)
	ultimatums.append(ultimatum)
	rival.ultimatum_day = day
	var report := sim.send_report(day + sim.courier_delay(rival.home, 0.0), "ULTIMATUM: " + ultimatum.text(sim), "hos", true)
	report.effect = Simulation.Effect.RIVAL_ULTIMATUM
	report.rival = rival
	report.day = day


## Headquarters received an ultimatum: the Admiral has a while to answer.
func heard_ultimatum(sim: Simulation, rival: Rival, day: float) -> void:
	var ultimatum := open_ultimatum(rival)
	if ultimatum == null or ultimatum.heard >= 0.0:
		return
	ultimatum.heard = day
	ultimatum.deadline = day + ANSWER_DAYS
	_drop_moot_demand(sim, ultimatum)
	if ultimatum.demand == Demand.HAND_OVER:
		sim.intel.look_into_threat(sim, ultimatum)
	if sim.credibility and ultimatum.demand != Demand.PULL_BACK:
		sim.credibility.heard_ultimatum(sim, rival, ultimatum.star, day, ultimatum.demand == Demand.DISMANTLE)


# A colony or a shipyard that is no longer there is a demand to keep away instead.
func _drop_moot_demand(sim: Simulation, ultimatum: Ultimatum) -> void:
	if (ultimatum.demand == Demand.HAND_OVER and sim.economy.colony_at(ultimatum.star) == null
			or ultimatum.demand == Demand.DISMANTLE and not sim.economy.shipyards.has(ultimatum.star)):
		ultimatum.demand = Demand.PULL_BACK
		ultimatum.star = -1


## The Admiral answers an ultimatum, today unless another day is given.
func answer(sim: Simulation, ultimatum: Ultimatum, given: Answer, on := -1.0) -> void:
	if not ultimatum.is_open() or given == Answer.NONE:
		return
	ultimatum.answer = given
	var rival := ultimatum.rival
	var gov := sim.government
	var day := on if on >= 0.0 else sim.now
	if given == Answer.REFUSE and ultimatum.demand == Demand.HAND_OVER:
		blockades.refused(ultimatum)
	if sim.credibility:
		if given == Answer.REFUSE:
			sim.credibility.refused_ultimatum(sim, rival, day)
		else:
			sim.credibility.gave_in(sim, rival, day)
	if given == Answer.REFUSE:
		rival.refused_day = day
		rival.stirred += FIRED_ON
		gov.factions_feel(REFUSE_FEELINGS)
		sim.add_log(day, "You refuse the ultimatum from %s." % rival.name, "cmd")
		return
	_drop_moot_demand(sim, ultimatum)
	if ultimatum.demand == Demand.HAND_OVER:
		var helpless := fleet_helpless(sim, rival, day)
		var share := NO_CHOICE if helpless else 1.0
		var colony := cede(sim, rival, ultimatum.star)
		gov.factions_feel(give_in_feelings(ultimatum.demand, colony.stage))
		gov.lose_confidence(sim, HAND_OVER_CONFIDENCE * share)
		if share > 0.0:
			gov.add_rival_note("Handed %s over to %s" % [colony.name, rival.name], -HAND_OVER_REVIEW * share)
		sim.add_log(day, "You give in to %s and hand over %s. The settlers are taken home." % [
				rival.name, colony.name], "hos")
	elif ultimatum.demand == Demand.DISMANTLE:
		var place := sim.stars[ultimatum.star].full_name()
		sim.economy.dismantle_shipyard(sim, ultimatum.star, day)
		rival.no_shipyards.append(ultimatum.star)
		gov.withdraw_basing(sim, ultimatum.star, "You promised %s not to build one there." % rival.name)
		gov.factions_feel(give_in_feelings(ultimatum.demand))
		gov.lose_confidence(sim, 6.0)
		gov.add_rival_note("Dismantled the shipyard at %s for %s" % [place, rival.name], -7.0)
		sim.add_log(day, ("You give in to %s and dismantle the forward shipyard at %s. None may be built there "
				+ "until Day %d.") % [rival.name, place, roundi(day + CONTENT_DAYS)], "hos")
	else:
		rival.pullback_from = day + PULLBACK_GRACE
		rival.pullback_until = day + PULLBACK_DAYS
		gov.factions_feel(give_in_feelings(ultimatum.demand))
		gov.lose_confidence(sim, 4.0)
		gov.add_rival_note("Gave in to %s and pulled the fleet back from its border" % rival.name, -5.0)
		sim.add_log(day, ("You give in to %s. Frigates must be out of every system within %d jumps of its space "
				+ "by Day %d, and stay out until Day %d.") % [rival.name, NEAR, roundi(rival.pullback_from),
				roundi(rival.pullback_until)], "hos")
	rival.content_until = day + CONTENT_DAYS
	rival.stirred = 0.0
	rival.set_step(mini(rival.step, Rival.Step.CLAIMS), roundi(day))
	_recall(sim, rival.shadow, roundi(day))


## How the factions take giving in to a demand. The bigger a colony, the more the Industrialists mind.
static func give_in_feelings(demand: Demand, stage := Colony.Stage.OUTPOST) -> Dictionary:
	var feelings: Dictionary = GIVE_IN_FEELINGS[demand].duplicate()
	if demand == Demand.HAND_OVER:
		feelings[Councillor.Faction.INDUSTRIALISTS] = HAND_OVER_TRADE[stage]
	return feelings


## Whether the staff say the fleet cannot win against a rival: the council then goes easier on
## handing a colony over.
func fleet_helpless(sim: Simulation, rival: Rival, day: float) -> bool:
	return sim.war != null and sim.war.staff_outlook(sim, rival, day) == War.Outlook.CANNOT_WIN


## Hands one of the Admiral's colonies over to a rival: its settlers are taken home.
func cede(sim: Simulation, rival: Rival, star_id: int, story := "") -> Colony:
	var colony := sim.economy.colony_at(star_id)
	var star := sim.stars[star_id]
	Chronicle.note(sim, Chronicle.Kind.COLONY, story if story else "%s passed to %s." % [colony.name, rival.name], colony.name)
	if sim.landings:
		sim.landings.people[star_id] = colony.population
	sim.economy.cede_colony(sim, colony)
	star.rival = rival.id
	star.rival_claim = -1
	star.rival_claim_known = -1
	rival.claims.erase(star.id)
	rival.systems.append(star.id)
	rival.reach = sim.count_hops(rival.systems)
	sim.government.withdraw_for(sim, star.id, "%s now belongs to %s." % [colony.name, rival.name])
	return colony


func _follow_up_ultimatums(sim: Simulation, day: int) -> void:
	for ultimatum in ultimatums:
		if ultimatum.is_open() and day >= ultimatum.deadline:
			sim.send_report(day, "No answer went to %s, so it takes your silence as a refusal." % ultimatum.rival.name,
					"hos", true)
			answer(sim, ultimatum, Answer.REFUSE, day)
	# A promise to pull back is broken if it finds frigates near its space.
	for rival in list:
		if not rival.pulled_back(day):
			continue
		for ship in sim.ships:
			if ship.role != "frigate" or not ship.alive or ship.laid_up:
				continue
			var star := sim.economy.system_of(ship, day)
			if star > 0 and rival.reach[star] <= NEAR:
				rival.pullback_until = -1.0
				rival.content_until = -1.0
				rival.refused_day = day
				rival.stirred += FIRED_ON
				sim.send_report(day + sim.courier_delay(rival.home, 0.0), ("BROKEN PROMISE: %s says %s was at %s on Day %d, "
						+ "though you promised to keep your frigates away. It considers the agreement void.") % [
						_capitalized(rival.name), ship.name, sim.stars[star].full_name(), day], "hos", true)
				break


# ---------- Incidents ----------

func _follow_up_incidents(sim: Simulation, day: int) -> void:
	for incident in incidents:
		if incident.is_open() and day >= incident.deadline:
			sim.send_report(day, "No word came from headquarters about the incident at %s, so the fleet takes "
					% incident.battle.star.full_name() + "your silence as standing by the officer.", "hos", false)
			decide(sim, incident, Choice.STAND_BY)
		if incident.choice == Choice.COVER_UP and not incident.exposed and incident.exposed_day >= 0 \
				and day >= incident.exposed_day:
			_expose(sim, incident, day)
		if incident.relieve_pending and Roster.is_at_sol(sim, incident.ship):
			incident.relieve_pending = false
			if incident.captain and incident.captain.ship == incident.ship.id:
				sim.roster.relieve(sim, incident.captain)


## The incidents waiting for the Admiral's decision.
func open_incidents() -> Array[Incident]:
	return incidents.filter(func(i: Incident) -> bool: return i.is_open())


## What the Admiral does about a captain who fired on a rival's ships.
func decide(sim: Simulation, incident: Incident, choice: Choice) -> void:
	if not incident.is_open() or choice == Choice.NONE:
		return
	incident.choice = choice
	var rival := incident.rival
	var captain := incident.captain
	var gov := sim.government
	match choice:
		Choice.STAND_BY:
			_stood_by(sim, incident, "stood by an officer who fired first on %s" % rival.name)
			if captain:
				captain.feel(5.0)
		Choice.REPRIMAND, Choice.RELIEVE:
			var relieve := choice == Choice.RELIEVE
			gov.factions_feel(CHOICE_FEELINGS[choice])
			if rival.step > 0 and _rng.next() < (0.5 if relieve else 0.3):
				rival.set_step(rival.step - 1, sim.now)
			if captain:
				captain.feel(-12.0 if relieve else -8.0)
				var proud := captain.traits.has(Officer.Trait.BOLD) or captain.traits.has(Officer.Trait.GLORY_SEEKER)
				if proud and _rng.next() < 0.3:
					sim.roster.leave_service(sim, captain)
					sim.add_log(sim.now, "%s resigns from the fleet rather than accept the %s." % [
							captain.titled_name(), "dismissal" if relieve else "reprimand"], "hos")
				elif relieve:
					incident.relieve_pending = true
		Choice.COVER_UP:
			if _rng.next() < EXPOSE_CHANCE:
				incident.exposed_day = sim.now + lerpf(EXPOSE_DAYS[0], EXPOSE_DAYS[1], _rng.next())
	sim.add_log(sim.now, "Incident at %s: %s." % [incident.battle.star.full_name(),
			CHOICE_NAMES[choice].to_lower()], "cmd")


func _stood_by(sim: Simulation, incident: Incident, what: String) -> void:
	sim.government.factions_feel(CHOICE_FEELINGS[Choice.STAND_BY])
	sim.government.conduct.add(RegimeDrift.FIRST_STRIKE, sim.now, what, incident.defied, not incident.battle.ours(true).is_empty())
	incident.rival.stirred += 0.5 * FIRED_ON * incident.rival.trait_of("grudge")


## An incident of the past year for which giving this officer a medal would count as standing by them,
## or null. Not if the Admiral has stood by them already, or the council doesn't know who fired first.
func incident_to_answer(officer: Officer, now: float) -> Incident:
	for incident in incidents:
		if (incident.captain == officer and not incident.decorated and now - incident.heard < Economy.YEAR
				and incident.choice != Choice.STAND_BY and (incident.choice != Choice.COVER_UP or incident.exposed)):
			return incident
	return null


## An officer was given a medal.
func decorated(sim: Simulation, officer: Officer) -> void:
	var incident := incident_to_answer(officer, sim.now)
	if incident == null:
		return
	incident.decorated = true
	if incident.is_open():
		decide(sim, incident, Choice.STAND_BY)
		return
	_stood_by(sim, incident, "decorated an officer who fired first on %s" % incident.rival.name)
	sim.add_log(sim.now, "The council takes the medal for %s, who fired first on %s, as standing by them." % [
			officer.titled_name(), incident.rival.name], "hos")


func _expose(sim: Simulation, incident: Incident, day: int) -> void:
	incident.exposed = true
	var gov := sim.government
	gov.factions_feel({Councillor.Faction.HAWKS: -3.0, Councillor.Faction.INDUSTRIALISTS: -3.0,
			Councillor.Faction.DOVES: -6.0})
	gov.lose_confidence(sim, 5.0)
	sim.opinion.move(sim, Opinion.LIED, 0.0, "cover-up")
	gov.add_rival_note("Reported the attack on %s's ships at %s as a raider fight" % [
			incident.rival.name, incident.battle.star.short_name()], -6.0, true)
	sim.send_report(day, "EXPOSED: %s has published its own account of the attack at %s. The council now knows "
			% [_capitalized(incident.rival.name), incident.battle.star.full_name()]
			+ "you reported it as a fight with raiders.", "hos", true)


# ---------- The council and its rules ----------

## News of a fight with a rival reached headquarters.
func heard_of_battle(sim: Simulation, battle: Battle, day: float) -> void:
	var rival := battle.rival
	var gov := sim.government
	var lost := not battle.ours(true).is_empty()
	# Asked now, as firing on a rival can end the talks.
	var defied := Conduct.wants_talks(sim, rival)
	# Who fired first matters to the Director: a clash, or only warships where ours found them.
	var opened := battle.cause == Battle.Cause.THEY_FIRED
	sim.intel.note(rival, day, battle.day, Rival.Step.CLASHES if opened else Rival.Step.SHADOWING,
			battle.raiders_met(), "border" if opened and rival.reach[battle.star.id] <= 1 else "fired", battle.star.id)
	if sim.war:
		sim.war.note_sunk(rival, day, battle.raiders_met() - battle.raiders_left())
	match battle.cause:
		Battle.Cause.THEY_FIRED:
			rival.clashed_heard = day
			if sim.credibility:
				sim.credibility.heard_of(sim, rival, Credibility.Kind.CLASH, battle.star.id, day)
			motion(sim, rival, Rival.Rules.ENGAGE, Councillor.Faction.HAWKS,
					"after its warships fired on the fleet at %s" % battle.star.short_name(), roundi(day))
		Battle.Cause.BREACH:
			rival.breach_heard = day
			gov.conduct.add(RegimeDrift.FIRST_STRIKE, day, "fired first on %s's warships" % rival.name, defied, lost)
			gov.drift.shift(RegimeDrift.FIRST_STRIKE, day, "fired first on %s's warships" % rival.name)
			if sim.diplomacy:
				sim.diplomacy.fired_on(sim, rival, battle.day, battle.star.id)
			var won := battle.is_won() and not lost
			gov.factions_feel({Councillor.Faction.HAWKS: 4.0 if won else -4.0 if lost else -2.0,
					Councillor.Faction.DOVES: -8.0, Councillor.Faction.INDUSTRIALISTS: -2.0 if not lost else -4.0})
			gov.lose_confidence(sim, 2.0 if won else 6.0 if lost else 3.0)
			gov.add_rival_note("Fired on %s's warships against the council's rules%s" % [
					rival.name, ", and lost ships" if lost else ""], -8.0 if lost else -3.0 if won else -4.0)
			if lost:
				motion(sim, rival, Rival.Rules.HOLD_FIRE, Councillor.Faction.DOVES,
						"after the fleet fired on its warships against the rules and lost ships", roundi(day))
		Battle.Cause.INCIDENT:
			gov.drift.shift(RegimeDrift.FIRST_STRIKE, day, "fired first on %s's warships" % rival.name)
			if sim.diplomacy:
				sim.diplomacy.fired_on(sim, rival, battle.day, battle.star.id)
			var incident := Incident.new()
			incident.rival = rival
			incident.defied = defied
			incident.ship = sim.ships[battle.instigator.id] if battle.instigator else sim.ships[battle.ours()[0].ship]
			incident.captain = sim.roster.captain_of(incident.ship)
			for unit in battle.ours():
				if unit.ship == incident.ship.id and unit.captain:
					incident.captain = unit.captain
			incident.battle = battle
			incident.heard = day
			incident.deadline = day + DECIDE_DAYS
			incidents.append(incident)
			sim.send_report(day, "INCIDENT: %s Decide what to do about it." % incident.text(), "hos", true)


## Headquarters heard that a rival's warships stopped a cargo transport.
func heard_of_harassment(sim: Simulation, rival: Rival, star: int, day: float) -> void:
	rival.harassed_heard = day
	if sim.credibility:
		sim.credibility.heard_of(sim, rival, Credibility.Kind.STOP, star, day)
	if rival.rules == Rival.Rules.HOLD_FIRE:
		motion(sim, rival, Rival.Rules.DEFEND, Councillor.Faction.HAWKS,
				"after its warships stopped a cargo transport the fleet was not allowed to defend", roundi(day))


## Headquarters heard that a rival's warships attacked an outpost.
func heard_of_attack(sim: Simulation, rival: Rival, star: int, day: float) -> void:
	if sim.credibility:
		sim.credibility.heard_of(sim, rival, Credibility.Kind.RAID, star, day)
	rival.clashed_heard = day
	rival.raided_heard = day
	motion(sim, rival, Rival.Rules.ENGAGE, Councillor.Faction.HAWKS,
			"after its warships attacked the %s at %s" % ["shipyard" if rival.intention == Rival.Intention.HOSTILE
			and sim.economy.shipyards.has(star) else "outpost" if sim.economy.colony_at(star) else "fuel depot", sim.stars[star].short_name()], roundi(day))


## A faction moves to change the rules of engagement toward a rival, and the council votes.
func motion(sim: Simulation, rival: Rival, rules: Rival.Rules, mover: Councillor.Faction, why: String,
		day: int) -> bool:
	var gov := sim.government
	if rival.rules == rules or rival.rules == Rival.Rules.WAR or gov.ending or day - rival.rules_day < MOTION_GAP:
		return false
	var raising := rules > rival.rules
	var harassed: bool = day - rival.harassed_heard <= (Economy.YEAR if raising else QUIET_FOR_DEFEND)
	var yes := 0
	for member in gov.councillors:
		match member.faction:
			Councillor.Faction.HAWKS:
				yes += int(raising)
			Councillor.Faction.DOVES:
				yes += int(not raising)
			_:
				yes += int(harassed == raising)
	var no := gov.councillors.size() - yes
	var passed := yes > no
	var ends_war := passed and rival.at_war and rules < Rival.Rules.ENGAGE
	if passed:
		rival.rules = rules
		rival.rules_day = day
		if ends_war:
			rival.at_war = false
			rival.war_ended = day
	else:
		rival.rules_day = day
	sim.send_report(day, "COUNCIL: the %ss moved to set the rules of engagement toward %s to %s, %s. The motion %s, %d votes to %d.%s" % [
			Councillor.FACTION_NAMES[mover], rival.name, Rival.RULES_NAMES[rules].to_lower(), why,
			"passed" if passed else "failed", maxi(yes, no), mini(yes, no),
			(" The war is over." if ends_war else "") + (" " + Rival.RULES_TIPS[rules] if passed else "")], "cmd", passed)
	return passed


# Each quarter the council may relax rules it tightened or raised, once things are quiet.
func _council_reconsiders(sim: Simulation, rival: Rival, day: int) -> void:
	# A war ends only in peace.
	if (rival.rules == Rival.Rules.ENGAGE and day - rival.clashed_heard > QUIET_FOR_DEFEND
			and not rival.at_war):
		motion(sim, rival, Rival.Rules.DEFEND, Councillor.Faction.DOVES,
				"since its warships have not fired on the fleet for half a year", day)
	elif rival.rules == Rival.Rules.HOLD_FIRE and day - maxf(rival.breach_heard, rival.rules_day) > QUIET_FOR_LIFT:
		motion(sim, rival, Rival.Rules.DEFEND, Councillor.Faction.HAWKS,
				"since a year has passed without trouble", day)


# ---------- What headquarters sees ----------

# Once a day, each rival scout or warship in a system with one of the Admiral's ships or
# outposts is reported.
func _detect(sim: Simulation, day: int) -> void:
	for rival in list:
		for detachment: Rival.Detachment in [rival.scout, rival.shadow]:
			if detachment.is_home(day):
				continue
			var state := detachment.track.state_at(day)
			if state.is_jumping():
				continue
			var seen := sim.lookout(state.star, day)
			if seen[0] == INF:
				continue
			# Once a trip for each system it stops in, and not again soon after.
			if detachment.seen_star == state.star and (detachment.seen_trip == detachment.home_by
					or day - detachment.seen_day < REPEAT_CONTACT_DAYS):
				continue
			detachment.seen_trip = detachment.home_by
			var first := detachment.seen_day < 0
			detachment.seen_star = state.star
			detachment.seen_day = day
			var star := sim.stars[state.star]
			var holding := state.star == detachment.target
			var who := detachment.what()
			if not detachment.identified:
				who = "%s unidentified ship%s" % ["an" if detachment.count == 1 else str(detachment.count),
						"" if detachment.count == 1 else "s"]
			var text := "CONTACT: %s at %s on Day %d%s" % [who, star.full_name(), day, seen[1]]
			if detachment.kind == Rival.Kind.WARSHIPS or not detachment.identified:
				text += ", holding station" if holding else ", passing through"
			text += "."
			var kind := Alerts.Kind.SIGHTING if detachment.kind == Rival.Kind.WARSHIPS and detachment.identified else Alerts.Kind.CONTACT
			if state.star == 0:
				detachment.asked_by = day + ALARM_AFTER
				if not detachment.identified and _may_alarm(-1, day):
					# There is a time limit.
					kind = Alerts.Kind.SIGHTING
					text += " The council wants to know whose %s within %d days." % [
							"it is" if detachment.count == 1 else "they are", ALARM_AFTER]
			var report := sim.send_report(day + seen[0], text, "hos",
					detachment.kind == Rival.Kind.WARSHIPS or first or not detachment.identified, kind)
			_mark_sighting(report, detachment, state.star, day)


func _may_alarm(whose: int, day: int) -> bool:
	return day - _alarms.get(whose, -ALARM_GAP) >= ALARM_GAP


# The council judges ships seen at Sol once headquarters knows whose they are, or when it has waited
# long enough to be told. It goes by what headquarters has heard, so ships nobody has named alarm it
# whoever sent them.
func _ask_about(sim: Simulation, detachment: Rival.Detachment, day: int) -> void:
	var known := detachment.known_identified
	if not known and day < detachment.asked_by:
		return
	detachment.asked_by = -1
	var rival := detachment.rival
	var scouting := known and detachment.kind == Rival.Kind.SCOUT
	var whose := rival.id if known and not scouting else -1
	if sim.government.ending or not _may_alarm(whose, day):
		return
	var guards := _frigates_in(sim, 0, day)
	var friendly := known and not rival.at_war and (rival.trust >= Rival.TRUST_DEEP
			or sim.diplomacy != null and sim.diplomacy.treaty_with(rival) != null)
	if scouting and (friendly or not guards.is_empty()):
		return
	_alarms[whose] = day
	var several := detachment.count > 1
	var kind := "scout_home" if scouting else "warships_home" if known else "strangers" if several else "stranger"
	var share := (1.0 if guards.is_empty() else ALARM_EASED) * (ALARM_EASED if friendly else 1.0)
	sim.government.factions_feel({Councillor.Faction.HAWKS: ALARM_HAWKS[kind] * share})
	if sim.news:
		sim.news.post(sim, kind, rival if known else null, -1, {}, null, share)
	var text := "ALARM: %s at Sol. " % _capitalized(detachment.what())
	if not known:
		text = "ALARM: after %d days nobody can say whose ship%s came to Sol. " % [ALARM_AFTER, "s" if several else ""]
	text += "The Hawks think less of you for it, and the public is uneasy."
	if scouting:
		text = "ALARM: %s looked over Sol, and the Hawks ask why no frigate was on guard there." % detachment.what()
	elif not guards.is_empty():
		text += " %s on guard there calmed some of them." % Combat.names(guards)
	if guards.is_empty():
		text += " A frigate at Sol identifies ships sooner%s, and calms the council." % [
				"" if scouting else ", most of all under a commanding officer good at tactics"]
	elif not known:
		text += " A commanding officer better at tactics identifies ships sooner."
	sim.send_report(day, text, "hos", false)


# The report carries a sighting of these ships, as they were known when it was sent.
static func _mark_sighting(report: Simulation.Report, detachment: Rival.Detachment, star: int, day: int) -> void:
	report.effect = Simulation.Effect.RIVAL_SIGHTED
	report.detachment = detachment
	report.rival = detachment.rival
	report.star = star
	report.day = day
	report.count = detachment.count
	report.identified = detachment.identified


## News of a rival's ships reached headquarters.
static func sighted(detachment: Rival.Detachment, star: int, day: int, heard: float, identified := true, count := 0) -> void:
	if detachment.known_star >= 0 and (detachment.known_day > day or detachment.known_day == day
			and (detachment.known_identified or not identified)):
		return
	detachment.known_star = star
	detachment.known_day = day
	detachment.known_heard = heard
	detachment.known_count = count
	detachment.known_identified = identified
