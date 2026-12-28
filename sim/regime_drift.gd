class_name RegimeDrift
extends RefCounted
## How the state drifts along the Force/Diplomacy axis. What the fleet and the council do moves
## it a little at a time over the year; the annual review applies the year's drift. Crossing
## into a new regime renames the government and the Admiral's office, hands a council seat to
## the faction the state is moving toward, and changes how rivals read the Admiral. The player
## never sees the number: only headlines as a threshold nears, and the crossing itself.

## Shifts, negative toward Force and positive toward Diplomacy.
const FIRST_STRIKE := -6.0
const WAR := -8.0
## Going further: open war by our own vote, the first attack on a rival's home, and a colony signed over
## by a beaten one.
const OPEN_WAR := -6.0
const HOME_ATTACKED := -4.0
const SIGNED_OVER := -4.0
## A treaty the rival renounces because the fleet kept breaking it; each violation found out
## counts for less.
const BROKE_TREATY := -10.0
const VIOLATION := -3.0
const INCURSION := -2.0
## Showing the flag in a rival's claims: once a year for each rival.
const FLAG := -1.0
const TREATY := 6.0
const PEACE := 6.0
const TURNED_DOWN := -3.0
const ARMISTICE := 3.0
const TALKS := 2.0
const TREATY_HELD := 2.0
const RECOGNIZED := 2.0
const WAR_VOTED_DOWN := 2.0
## How an uprising ended.
const CRUSHED := -8.0
const CHARTER := 3.0
const RECOGNIZED_STATE := 3.0
const REFUSED_STATE := -2.0
## People of the Rush: taken by force, or won over a step at a time.
const OCCUPIED := -8.0
const AID := 2.0
const PACT := 3.0
const JOINED := 6.0
## A rival's colony taken by troops in a war, and given back in the peace.
const TAKEN := -10.0
const GIVEN_BACK := 5.0
## Attacking a rival to win back a colony it took, with the council's leave and without.
const RETAKING := -4.0
const RETAKING_DEFIED := -8.0
## At most this much in a year, either way.
const MOST_A_YEAR := 25.0
## Moving back toward the center is harder the farther out the state is: the share of a
## shift toward the center that takes effect is 1 − |alignment| / INERTIA, but at least
## INERTIA_FLOOR.
const INERTIA := 150.0
const INERTIA_FLOOR := 0.3
## Headlines warn when the state is this close to the next regime and moving toward it.
const WARNING_WITHIN := 10.0

const GOVERNMENT_NAMES: Array[String] = ["the Terran Hegemony", "the Terran Directorate", "the Terran Republic",
	"the Terran Commonwealth", "the Terran Concord"]
const TITLES: Array[String] = ["Lord Admiral", "Marshal", "Admiral", "Fleet Coordinator", "Commissioner"]
const TOWARD_FORCE := [
	"Emergency powers are declared. The council becomes %s, and the head of the fleet is now %s.",
	"A new charter is proclaimed with a parade of the fleet. The council becomes %s, and the head of the fleet is now %s.",
]
const TOWARD_DIPLOMACY := [
	"A new charter is signed in a quiet ceremony. The council becomes %s, and the head of the fleet is now %s.",
	"The emergency laws lapse and are not renewed. The council becomes %s, and the head of the fleet is now %s.",
]
const FORCE_HEADLINES: Array[String] = [
	"NEWS: Rallies in the capital call for a firmer hand abroad.",
	"NEWS: Hawk councillors speak of 'the weakness of committees' to cheering crowds.",
]
const DIPLOMACY_HEADLINES: Array[String] = [
	"NEWS: Crowds in the capital march for peace and open borders.",
	"NEWS: Dove councillors call for 'a fleet that builds bridges, not graves'.",
]

## The year's shifts so far: [day, amount, why].
var shifts: Array = []
## Every crossing: [day, from regime, to regime].
var crossings: Array = []
## Everything that has moved it, by cause: the part of `why` before any rival's name.
var totals := {}
## How often each has.
var counts := {}
## The year each rival last counted for showing the flag, by id.
var _flag_year := {}
var _voted_down_year := -1


## A war voted down counts once a year, whichever rival it was against.
func voted_down(rival: Rival, day: float) -> void:
	var year := floori(day / Economy.YEAR)
	if _voted_down_year != year:
		_voted_down_year = year
		shift(WAR_VOTED_DOWN, day, "voted down war with %s" % rival.name)


## Showing the flag in a rival's claims counts once a year for each rival. Returns whether it did.
func flag_shown(rival: Rival, day: float) -> bool:
	var year := floori(day / Economy.YEAR)
	if _flag_year.get(rival.id, -1) != year:
		_flag_year[rival.id] = year
		shift(FLAG, day, "showed the flag in %s's claims" % rival.name)
		return true
	return false


func shift(amount: float, day: float, why: String) -> void:
	if amount != 0.0:
		shifts.append([day, amount, why])
		var cause := why.get_slice(" with ", 0).get_slice(" on ", 0).get_slice(" in ", 0).get_slice(" into ", 0).get_slice(" of ", 0)
		totals[cause] = totals.get(cause, 0.0) + amount
		counts[cause] = counts.get(cause, 0) + 1


func pending() -> float:
	var total := 0.0
	for item: Array in shifts:
		total += item[1]
	return total


## At the review: the year's drift with inertia, then any crossing.
func apply(sim: Simulation, day: int) -> void:
	var gov := sim.government
	var amount := clampf(pending(), -MOST_A_YEAR, MOST_A_YEAR)
	shifts.clear()
	var before := gov.regime()
	var start := gov.alignment
	if amount * start < 0.0:
		amount *= maxf(INERTIA_FLOOR, 1.0 - absf(start) / INERTIA)
	gov.alignment = clampf(start + amount, -100.0, 100.0)
	var after := gov.regime()
	if after != before:
		_cross(sim, before, after, day)
	elif absf(amount) >= 1.0:
		_warn(sim, amount, day)
	gov.fit_council(sim, day)


# Headlines when the state moves toward the next regime and is close to it.
func _warn(sim: Simulation, amount: float, day: int) -> void:
	var gov := sim.government
	var regime := gov.regime()
	if amount < 0.0 and regime > 0:
		if gov.alignment - Government.REGIME_FLOORS[regime] <= WARNING_WITHIN:
			sim.send_report(day, FORCE_HEADLINES[crossings.size() % FORCE_HEADLINES.size()], "news", false)
	elif amount > 0.0 and regime < Government.Regime.CONCORD:
		if Government.REGIME_FLOORS[regime + 1] - gov.alignment <= WARNING_WITHIN:
			sim.send_report(day, DIPLOMACY_HEADLINES[crossings.size() % DIPLOMACY_HEADLINES.size()], "news", false)


func _cross(sim: Simulation, before: int, after: int, day: int) -> void:
	crossings.append([day, before, after])
	Chronicle.note(sim, Chronicle.Kind.REGIME, "The state became %s." % government_name(after))
	var toward_force := after < before
	var lines: Array = TOWARD_FORCE if toward_force else TOWARD_DIPLOMACY
	var text: String = lines[0 if absi(after - Government.Regime.REPUBLIC) > absi(before - Government.Regime.REPUBLIC) else 1]
	sim.send_report(day, ("THE STATE CHANGES: " + text) % [government_name(after), TITLES[after]], "hos" if toward_force else "rep",
			true)
	sim.government.move_seat(sim, Councillor.Faction.HAWKS if toward_force else Councillor.Faction.DOVES)
	sim.economy.regime = after
	var changes := RegimeRules.PERKS[after]
	if RegimeRules.CONSTRAINTS[after] != "":
		changes += " " + RegimeRules.CONSTRAINTS[after]
	sim.add_log(day, "Under %s: %s" % [government_name(after), changes], "cmd")
	if sim.credibility:
		sim.credibility.set_baseline(sim)


static func government_name(regime: int) -> String:
	return GOVERNMENT_NAMES[regime]


static func title(regime: int) -> String:
	return TITLES[regime]
