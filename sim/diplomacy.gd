class_name Diplomacy
extends RefCounted
## Envoys, talks and treaties. The Doves ask the council to open contact with a rival, and the
## council appoints a civilian envoy. The Admiral embarks the envoy on a cargo transport or frigate
## at Sol and gets them to the border system, under escort rules the envoy sets. Every ten days
## the rival may answer: meet, refuse, stall or attack. A delegation comes to talk, the envoy
## negotiates, and the council ratifies whatever the envoy signs. The fleet then keeps it.

enum Trait { PROFESSIONAL, IDEALIST, HARD_BARGAINER, VAIN, TIMID }
const TRAIT_NAMES: Array[String] = ["Professional", "Idealist", "Hard bargainer", "Vain", "Timid"]
const TRAIT_TIPS: Array[String] = [
	"Takes what is on offer and no more. Accepts the escort you send.",
	"Trusts readily and gives away more. Wants no escort at all.",
	"Concedes little and walks out more often. Wants a show of strength, up to a point.",
	"Wants ceremony: complains if sent on a cargo transport.",
	"Settles fast to get home, and leaves at the first sign of the rival's warships.",
]
## The most escorting frigates each kind of envoy accepts, besides the ship that carries them.
const ESCORT_CAP: Array[int] = [2, 0, 3, 2, 2]

enum Stage { WAITING, SAILING, CONTACT, AWAITING, TALKS, RETURNING, DONE }
enum Outcome { NONE, AGREED, REFUSED, KILLED, ESCAPED, GAVE_UP, TREATY, NO_DEAL, WALKOUT, RECALLED }

## Days between the rival's chances to answer, how long a delegation takes to come, how long
## talks last and how often their reports go home, and how long the envoy waits for an answer.
const CHECK_DAYS := 10
const DELEGATION_DAYS: Array[int] = [20, 60]
const TALKS_DAYS: Array[int] = [30, 90]
const ROUND_DAYS := 15
const PATIENCE_DAYS: Array[int] = [60, 120]
const TIMID_PATIENCE := 40

## The chance in ten days the rival agrees to meet, refuses or attacks, by intention.
const AGREE := {
	Rival.Intention.EXPANSIONIST: 0.25, Rival.Intention.OPPORTUNIST: 0.2,
	Rival.Intention.DEFENSIVE: 0.35, Rival.Intention.HOSTILE: 0.1,
}
const REFUSE := {
	Rival.Intention.EXPANSIONIST: 0.2, Rival.Intention.OPPORTUNIST: 0.15,
	Rival.Intention.DEFENSIVE: 0.2, Rival.Intention.HOSTILE: 0.2,
}
const ATTACK := {
	Rival.Intention.EXPANSIONIST: 0.02, Rival.Intention.OPPORTUNIST: 0.05,
	Rival.Intention.DEFENSIVE: 0.0, Rival.Intention.HOSTILE: 0.06,
}
## A treaty at the end of talks, by intention, before the envoy's skill and trait.
const TREATY_CHANCE := {
	Rival.Intention.EXPANSIONIST: 0.4, Rival.Intention.OPPORTUNIST: 0.35,
	Rival.Intention.DEFENSIVE: 0.6, Rival.Intention.HOSTILE: 0.2,
}
## A cargo transport caught without escort gets away this often.
const CARGO_TRANSPORT_ESCAPE := 0.35
## An envoy ship is built to run, and gives the best chance of a meeting.
const ENVOY_SHIP_ESCAPE := 0.6
const ENVOY_SHIP_AGREE := 1.3
## After a mission carried by a frigate comes to nothing, the Doves may ask for an envoy ship.
const ENVOY_SHIP_ASK := 0.5

## What the fleet's choices cost. A complaint about the escort costs this with the Doves; a
## dissent, this; a violation of a treaty found out, this Confidence and relationship.
const COMPLAINT_COST := 4.0
const DISSENT_COST := 6.0
const VIOLATION_CONFIDENCE := 3.0
const VIOLATION_COST := 4.0
## After the council hears of a treaty, the fleet has this long to comply on top of the time an
## order takes to arrive and a frigate to leave. It has as long again after hearing a protest
## before the rival protests frigates in the zone again. The rival renounces a treaty the fleet
## has broken this many times.
const GRACE_DAYS := 30
const VIOLATIONS_TO_RENOUNCE := 2
## Frigates allowed near the rival under a frigate cap, and how near.
const CAP_JUMPS := 2

## Review points.
# Rival cheating. Each month a rival bound by a treaty may break it, more often when it values
# power or stimulation, far less when it values conformity or tradition, and more when the
# fleet looks weak. A breach lasts 30 to 90 days.
const CHEAT_CHANCE := {
	Rival.Intention.EXPANSIONIST: 0.05, Rival.Intention.OPPORTUNIST: 0.08,
	Rival.Intention.DEFENSIVE: 0.015, Rival.Intention.HOSTILE: 0.06,
}
const CHEAT_CHECK_DAYS := 30
const CHEAT_DAYS: Array[int] = [30, 90]
const BOLD_VALUES := 1.5
const LOYAL_VALUES := 0.3
const WEAK_FLEET := 1.5
## Ignored, a rival cheats twice as often for a year; protested, a third as often.
const EMBOLDENED := 2.0
const CHASTENED := 0.3
const AFTER_DAYS := 365
## A ship in the system sees a breach with this chance every five days, one next to it less.
const SEE_HERE := 0.4
const SEE_NEAR := 0.2
const SEEN_GAP := 20
## Ships near the zone sometimes mistake raiders or merchants for the rival's warships.
const FALSE_SIGHTING := 0.004
const FALSE_GAP := 90
## Unmarked warships stop a loaded cargo transport near the zone with this chance every five days.
const UNMARKED_STOP := 0.3
const EVIDENCE: Array[float] = [0.2, 0.5, 1.0]
const EVIDENCE_CAP := 2.5
# How a councillor leans toward acting on a report: by faction, by the evidence, and by trust.
const COUNCIL_LEAN := {
	Councillor.Faction.HAWKS: 0.5, Councillor.Faction.DOVES: -0.5, Councillor.Faction.INDUSTRIALISTS: -0.1,
}
const EVIDENCE_LEAN := 0.4
const TRUST_LEAN := 0.3
const PROTEST_AT := 0.15
const SUSPEND_AT := 0.7
## The council acted on a report that was wrong: found out half the time, months later.
const WRONG_FOUND := 0.5
const WRONG_DAYS: Array[int] = [60, 150]
const WRONG_CONFIDENCE := 3.0
const WRONG_SUSPEND_CONFIDENCE := 5.0
const WRONG_DOVES := 4.0
const SUSPEND_FEELINGS := {Councillor.Faction.HAWKS: 3.0, Councillor.Faction.DOVES: -3.0}

enum Breach { PATROL, BUILDUP, UNMARKED, CLAIM, CUT_OFF }
enum Decision { IGNORE, PROTEST, SUSPEND }
const DECISION_NAMES: Array[String] = ["take no action", "protest", "suspend the treaty"]
enum Heard { NEW, PENDING, SET_ASIDE, DECIDED }

# Recognized claims. The council recognizes some of the rival's claims, more readily with an
# idealist or timid envoy; the rival recognizes up to two empty sites next to its border that
# the council wants, more readily with a hard bargainer.
# Sharing fuel. A side with a rich belt sells iridium to one without: this part of what Sol makes in a year,
# for this part of the materials home needs. Each side may also let the other's ships refuel at a port.
const TRADE_CHANCE := 0.5
const PORT_CHANCE := 0.4
const SHARE_IDEALIST := 0.2
const SHARE_TRUST := 0.2
const TRADE_IRIDIUM := 0.2
const TRADE_MATERIALS := 0.05
const TRADE_DAYS := Economy.YEAR / 4.0
const SHARE_DOVES := 1.0
const TRADE_INDUSTRIALISTS := 3.0

const RECOGNIZE_THEIRS := 0.4
const RECOGNIZE_OURS := 0.4
const MOST_OURS := 2

# Peace. The edge is how the war has gone for the fleet: the rival's warships sunk less the
# frigates lost to it, from -3 to 3. A rival losing the war is readier to talk and gives more;
# one winning it asks more, and with an edge of -2 or worse it demands a colony.
const EDGE_MOST := 3
const EDGE_AGREE := 0.2
const EDGE_TERMS := 0.1
const PEACE_CHANCE := 0.1
## A rival grows readier to talk peace with each year of war, and seldom attacks an envoy sent
## to make it.
const PEACE_WEARINESS := 0.3
## One that has lost a world wants it back, and talking may be the way.
const TAKEN_AGREE := 1.5
const PEACE_ATTACK := 0.5
## Peace talks succeed more often for each year of war, up to three.
const PEACE_TALKS_YEARLY := 0.1
## A rival under an armistice that has held a year is this much readier to talk.
const ARMISTICE_TALKS := 1.3
const CEDE_EDGE := -2
const PEACE_FEELINGS := {Councillor.Faction.DOVES: 6.0, Councillor.Faction.HAWKS: -4.0}
const CEDED_HAWKS := -6.0
const CEDED_CONFIDENCE := 6.0

## A protest the fleet complies with for this long earns a little Trust.
const COMPLY_DAYS := 90

# An envoy the Admiral asks for. How each councillor leans toward it: agreed if above zero.
const ASK_LEAN := {
	Councillor.Faction.HAWKS: -0.8, Councillor.Faction.DOVES: 0.8, Councillor.Faction.INDUSTRIALISTS: 0.2,
}
const ASK_LIKING := 0.3
const ASK_CONFIDENCE := 0.3
const ASK_STRUCK := -0.4
const ASK_GAP := 365.0
## The council waits this long for an envoy who hasn't sailed.
const ASK_LAPSES := 180
const NOTHING_POINTS := -3.0
## A treaty made behind its back is easier to agree to than the mission was.
const SIGNED_LEAN := 0.4
const QUIET_CONFIDENCE := 4.0
const QUIET_FEELINGS := {Councillor.Faction.HAWKS: -6.0, Councillor.Faction.DOVES: 2.0}
const TURNED_DOWN_TRUST := -10.0

const KILLED_POINTS := -15.0
const ESCAPED_POINTS := -5.0
const VIOLATION_POINTS := -8.0
const HELD_POINTS := 4.0


## A civilian the council sends to talk to a rival.
class Envoy:
	var name: String
	var skill := 3
	var envoy_trait := Trait.PROFESSIONAL
	var rival: Rival
	## The system next to the rival's space where the envoy broadcasts.
	var border := -1
	## The ship carrying the envoy, or -1 while they wait at Sol.
	var ship := -1
	var stage := Stage.WAITING
	var outcome := Outcome.NONE
	var appointed := 0.0
	var dissent := false
	## The day the envoy reached the border, the day they stop waiting for an answer, the day
	## the delegation comes, and the day talks end.
	var arrived := -1.0
	var patience_until := -1.0
	var delegation_day := -1.0
	var talks_end := -1.0
	var next_round := -1.0
	var rounds := 0
	## Complaints sent to the council about the escort, by kind.
	var complained := {}
	## The latest news headquarters has of the mission, and when it came.
	var news := ""
	var news_day := 0.0
	## Headquarters has heard the rival's answer, the end of the mission, or the envoy's death.
	var answered := false
	var killed := false
	var escaped := false
	var ended_heard := -1.0
	## The fleet took the envoy away from the border before the talks were done.
	var fleet_fault := false
	## Sent to sue for peace in a war, rather than to open contact.
	var peace := false
	## The Admiral's own idea, with no mandate; and quiet if the council was against it.
	var requested := false
	var quiet := false
	var found_out := false

	func is_active() -> bool:
		return stage != Stage.DONE

	func title() -> String:
		return "%s (Diplomacy %d, %s)" % [name, skill, TRAIT_NAMES[envoy_trait].to_lower()]

	func rules_text(sim: Simulation) -> String:
		var cap: int = ESCORT_CAP[envoy_trait]
		var escort := "no escort" if cap == 0 else "an escort of at most %d frigate%s" % [cap, "" if cap == 1 else "s"]
		return "%s, none of them aggressive or hunting%s" % [escort,
				"; and not on a cargo transport" if envoy_trait == Trait.VAIN else ""]


## An agreement with a rival, signed by the envoy and ratified by the council.
class Treaty:
	var rival: Rival
	## Made behind the council's back: it must agree before the treaty holds.
	var quiet := false
	var signed := 0.0
	## When headquarters heard of it; the fleet is bound from then, after a grace period.
	var heard := -1.0
	## Systems where neither side may keep warships.
	var demilitarized: Array[int] = []
	## The most frigates allowed within CAP_JUMPS of the rival's space, or -1.
	var cap := -1
	## A claim the rival gave up, or -1.
	var withdrawn := -1
	## The rival's claims the council recognizes, where the fleet's warships may not go, and
	## empty systems the rival recognizes as ours, which it may not claim.
	var recognized: Array[int] = []
	var ours: Array[int] = []
	## Iridium a year from the rival, or from us if negative, and the materials that go the other way.
	var iridium := 0.0
	var materials := 0.0
	var next_trade := -1.0
	## A system of the rival's where our ships may refuel, or -1. Its ships may at Sol.
	var port := -1
	## A peace ending a war, and the colony it hands over, or -1.
	var peace := false
	var ceded := -1
	## Worlds taken from the rival in the war that we keep, and that go back to it.
	var kept: Array[int] = []
	var returned: Array[int] = []
	var in_force := true
	var ended := -1.0
	var why_ended := ""
	## Days the rival protested a violation by the fleet, and days headquarters heard of them.
	var protested: Array[float] = []
	var violations_heard: Array[float] = []
	## When the treaty starts to bind, or -1 for GRACE_DAYS after it was heard of; until when
	## the rival waits for the fleet to heed its last protest; and the frigates that were in the
	## zone when the treaty was heard of and haven't left it yet, which may take their time.
	var bound_from := -1.0
	var comply_by := -1.0
	var leaving: Array[int] = []
	## The rival's own breaches, and what the fleet saw of them (and thought it saw).
	var cheats: Array[Cheat] = []
	var sightings: Array[Sighting] = []
	var emboldened_until := -1.0
	var last_false := -1000.0
	## When the rival next credits a year the treaty held, and how many protests the fleet has
	## since answered by complying.
	var next_held := -1.0
	var complied := 0
	var chastened_until := -1.0
	## The council's decisions on the Admiral's reports: [day, Decision, whether it was right].
	var decisions: Array = []

	func active_cheat(day: float) -> Cheat:
		for cheat in cheats:
			if cheat.start <= day and day < cheat.until:
				return cheat
		return null

	func heard_as(state: Heard) -> Array[Sighting]:
		return sightings.filter(func(it: Sighting) -> bool: return it.heard >= 0.0 and it.state == state)

	func binds(day: float) -> bool:
		return in_force and heard >= 0.0 and day >= bind_day()

	func bind_day() -> float:
		return bound_from if bound_from >= 0.0 else heard + GRACE_DAYS

	## Whether a frigate in a system can break the treaty by being there.
	func watches(star: int) -> bool:
		return star > 0 and (demilitarized.has(star) or recognized.has(star) or cap >= 0 and star != port and rival.reach[star] <= CAP_JUMPS)

	func covers(star: int) -> bool:
		return in_force and demilitarized.has(star)

	func terms(sim: Simulation) -> Array[String]:
		var result: Array[String] = ["a non-aggression pact: %s climbs no higher than claims, and the fleet starts no fights with it" % rival.name]
		if peace:
			result[0] = "peace: the war with %s ends, %s climbs no higher than claims, and the fleet starts no fights with it" % [
					rival.name, rival.name]
		if ceded >= 0:
			result.append("the colony at %s is handed over to %s, and its settlers taken home" % [
					sim.stars[ceded].full_name(), rival.name])
		if not kept.is_empty():
			result.append("%s gives up %s to Sol" % [rival.name, _names(sim, kept)])
		if not returned.is_empty():
			result.append("Sol gives %s back to %s" % [_names(sim, returned), rival.name])
		if not demilitarized.is_empty():
			var names: Array[String] = []
			for star in demilitarized:
				names.append(sim.stars[star].full_name())
			result.append("no warships of either side at %s" % ", ".join(names))
		if cap >= 0:
			result.append("no more than %d frigate%s within %d jumps of its space" % [cap, "" if cap == 1 else "s", CAP_JUMPS])
		if withdrawn >= 0:
			result.append("%s gives up its claim to %s" % [rival.name, sim.stars[withdrawn].full_name()])
		if not recognized.is_empty():
			result.append("the council recognizes %s's claim to %s, and keeps its warships out" % [rival.name, _names(sim, recognized)])
		if not ours.is_empty():
			result.append("%s recognizes our claim to %s, and will not claim it" % [rival.name, _names(sim, ours)])
		if iridium != 0.0:
			result.append(trade_text())
		if port >= 0:
			result.append("our ships may refuel at %s, and its merchants at Sol" % sim.stars[port].full_name())
		return result

	## What changes hands in a year.
	func trade_text() -> String:
		return ("%s sends %.1f iridium a year for %.1f materials" if iridium > 0.0
				else "%s gets %.1f iridium a year for %.1f materials") % [rival.name, absf(iridium), materials]

	## The rival has stopped the trade and shut its port.
	func is_cut_off(day: float) -> bool:
		var cheat := active_cheat(day)
		return cheat != null and cheat.kind == Breach.CUT_OFF

	static func _names(sim: Simulation, stars: Array[int]) -> String:
		return ", ".join(stars.map(func(star: int) -> String: return sim.stars[star].full_name()))


## A breach of a treaty by the rival.
class Cheat:
	var kind: Breach
	## Where its ships are: a demilitarized system, or for a buildup, a system of its own next to one.
	var star := -1
	var start := 0.0
	var until := 0.0
	var last_seen := -1000.0


## What one of the fleet's ships saw, and whether it was real.
class Sighting:
	var day := 0.0
	var star := -1
	var ship := ""
	var kind: Breach
	var sure: Intel.Sure
	var real := true
	var heard := -1.0
	var state := Heard.NEW
	var text := ""

	func line(sim: Simulation) -> String:
		return "Day %d, %s at %s: %s (%s confidence)" % [roundi(day), ship, sim.stars[star].full_name(), text,
				Intel.SURE_NAMES[sure]]


var envoys: Array[Envoy] = []
var treaties: Array[Treaty] = []
var _rng: SimRng
## Its own stream, so whether the Doves ask for an envoy ship doesn't shift other rolls.
var _ask_rng: SimRng
## The same for the terms about fuel.
var _share_rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 41 + 13)
	_ask_rng = SimRng.new(sim.seed_value * 47 + 29)
	_share_rng = SimRng.new(sim.seed_value * 59 + 17)


## The envoy on a mission now, or null.
func active_envoy() -> Envoy:
	for envoy in envoys:
		if envoy.is_active():
			return envoy
	return null


## The treaty in force with a rival, or null.
func treaty_with(rival: Rival) -> Treaty:
	for treaty in treaties:
		if treaty.rival == rival and treaty.in_force:
			return treaty
	return null


## Whether a rival at war has agreed to peace talks still going on: its warships keep their
## distance, and the fleet holds fire.
func ceasefire_with(rival: Rival) -> bool:
	if rival.offering:
		return true
	var envoy := active_envoy()
	return envoy != null and envoy.peace and envoy.rival == rival and envoy.stage in [Stage.AWAITING, Stage.TALKS]


## How the war with a rival has gone for the fleet: its warships sunk less frigates lost,
## and the worlds taken from it.
static func war_edge(sim: Simulation, rival: Rival, day: float) -> int:
	if not rival.at_war:
		return 0
	var lost := sim.combat.frigates_lost_to(rival.id, rival.war_day, day)
	var worlds := sim.landings.held(rival).size() if sim.landings else 0
	return clampi(rival.losses - rival.war_losses_from - lost + worlds * Landings.EDGE, -EDGE_MOST, EDGE_MOST)


## A treaty covering a system: no warships may stay there.
func demilitarized(star: int) -> Treaty:
	for treaty in treaties:
		if treaty.covers(star):
			return treaty
	return null


## A treaty under which the council recognizes a rival's claim to a system.
func recognized_theirs(star: int) -> Treaty:
	for treaty in treaties:
		if treaty.in_force and treaty.recognized.has(star):
			return treaty
	return null


## A treaty under which a rival recognizes a system as ours.
func recognized_ours(star: int, rival: Rival = null) -> Treaty:
	for treaty in treaties:
		if treaty.in_force and treaty.ours.has(star) and (rival == null or treaty.rival == rival):
			return treaty
	return null


# ---------- The Doves' mandate and the envoy ----------

## After the threat assessment goes in, the Doves may ask the council to open contact with the
## worst rival the fleet has no treaty with, more often when it is rated Substantial or worse.
func consider_mandate(sim: Simulation, assessment: Intel.Assessment) -> void:
	var current := active_envoy()
	if assessment == null or sim.government.refusals.rests(Mandate.Kind.CONTACT, sim.now) or current and current.stage != Stage.RETURNING or sim.government.ending:
		return
	if sim.government.mandates.any(func(m: Mandate) -> bool:
			return m.kind in [Mandate.Kind.CONTACT, Mandate.Kind.TREATY] and m.state == Mandate.State.OPEN):
		return
	if not RegimeRules.CONTACT_OPEN[sim.government.regime()]:
		return
	var worst: Intel.Estimate
	for estimate in assessment.estimates:
		if estimate.rival.at_war or treaty_with(estimate.rival):
			continue
		if worst == null or estimate.level > worst.level:
			worst = estimate
	if worst == null or worst.level < Intel.Level.MODERATE:
		return
	var chance := 0.35 + (0.3 if worst.level >= Intel.Level.SUBSTANTIAL else 0.0)
	chance *= sim.government.seats(Councillor.Faction.DOVES) / 2.0
	if _rng.next() >= chance:
		return
	var border := border_system(sim, worst.rival)
	if border < 0:
		return
	appoint(sim, worst.rival, border)


## Whether the Admiral can propose an envoy to a rival, with the council's agreement or without.
func can_propose(sim: Simulation, rival: Rival) -> bool:
	var current := active_envoy()
	return (sim.government.ending == "" and not rival.at_war and treaty_with(rival) == null
			and (current == null or current.stage == Stage.RETURNING)
			and not envoys.any(func(e: Envoy) -> bool: return e.rival == rival and sim.now - e.appointed < ASK_GAP)
			and border_system(sim, rival) >= 0)


## How a councillor leans toward sending an envoy, or toward a treaty made behind their back.
static func envoy_lean(sim: Simulation, rival: Rival, member: Councillor, treaty_signed := false) -> float:
	var result: float = ASK_LEAN[member.faction] + (SIGNED_LEAN if treaty_signed else 0.0)
	if member.band() >= 3:
		result += ASK_LIKING
	elif member.band() <= 1:
		result -= ASK_LIKING
	result += (sim.government.confidence - 50.0) / 50.0 * ASK_CONFIDENCE
	var struck: float = [rival.clashed_heard, rival.raided_heard, rival.blockaded_heard, rival.envoy_killed_heard].max()
	if sim.now - struck < Economy.YEAR:
		result += ASK_STRUCK
	return result


## Who would agree, in council order.
static func envoy_votes(sim: Simulation, rival: Rival, treaty_signed := false) -> Array[bool]:
	var result: Array[bool] = []
	for member in sim.government.councillors:
		result.append(envoy_lean(sim, rival, member, treaty_signed) > 0.0)
	return result


## Whether the council would send one. A Martial Hegemony never talks in peacetime.
static func council_agrees(sim: Simulation, rival: Rival) -> bool:
	return RegimeRules.CONTACT_OPEN[sim.government.regime()] and Refusals.is_backed(envoy_votes(sim, rival))


## Sends an envoy the Admiral proposed: openly if the council agrees, quietly if it doesn't.
func propose(sim: Simulation, rival: Rival) -> Envoy:
	if not can_propose(sim, rival):
		return null
	return appoint(sim, rival, border_system(sim, rival), false, true, not council_agrees(sim, rival))


## The system nearest Sol next to a rival's space, which it doesn't hold.
static func border_system(sim: Simulation, rival: Rival) -> int:
	var hops := sim.count_hops([0])
	var best := -1
	for star in sim.stars:
		if star.id != 0 and star.rival < 0 and rival.reach[star.id] == 1 and (best < 0 or hops[star.id] < hops[best]):
			best = star.id
	return best


## The council appoints an envoy, and the Doves' mandate goes out.
func appoint(sim: Simulation, rival: Rival, border: int, peace := false, requested := false, quiet := false) -> Envoy:
	# An envoy still waiting to be brought home makes their own way back.
	var current := active_envoy()
	if current:
		current.stage = Stage.DONE
	var envoy := Envoy.new()
	envoy.name = "%s %s" % [Government.FIRST_NAMES[_rng.index(Government.FIRST_NAMES.size())],
			Roster.LAST_NAMES[_rng.index(Roster.LAST_NAMES.size())]]
	envoy.skill = clampi(1 + _rng.index(3) + _rng.index(3), 1, 5)
	envoy.envoy_trait = _rng.index(Trait.size()) as Trait
	envoy.rival = rival
	envoy.border = border
	envoy.appointed = sim.now
	envoy.peace = peace
	envoy.requested = requested
	envoy.quiet = quiet
	envoys.append(envoy)
	_heard_from(envoy, sim.now, "Waiting at Sol for a ship to %s." % sim.stars[border].full_name())
	if requested:
		sim.send_report(sim.now, ("ENVOY: %s will go to %s%s. Embark them on a cargo transport or frigate at Sol and send it to %s "
				+ "within %d days. Their rules: %s.") % [envoy.title(), rival.name,
				" without the council's knowledge" if quiet else ", as you asked the council", sim.stars[border].full_name(),
				ASK_LAPSES, envoy.rules_text(sim)], "cmd", false)
		return envoy
	var mandate := sim.government.add_mandate(sim, Mandate.Kind.CONTACT, border, rival.id,
			"The council sues for peace with %s" % rival.name if peace else
			"The Doves ask the council to open contact with %s" % rival.name, PATIENCE_DAYS[0])
	mandate.peace = peace
	sim.send_report(sim.now, ("ENVOY: the council appoints %s as envoy to %s%s. Embark them on a cargo transport or frigate at "
			+ "Sol and send it to %s. Their rules: %s.") % [envoy.title(), rival.name, " to sue for peace" if peace else "",
			sim.stars[border].full_name(), envoy.rules_text(sim)], "rep", true)
	return envoy


## The council sues for peace: an envoy goes to the border, and the war goes on until a peace
## is signed and heard.
func sue_for_peace(sim: Simulation, rival: Rival, day: int) -> Envoy:
	var border := border_system(sim, rival)
	if border < 0:
		return null
	for mandate: Mandate in sim.government.mandates.duplicate():
		if mandate.kind in [Mandate.Kind.CONTACT, Mandate.Kind.TREATY] and mandate.state == Mandate.State.OPEN:
			sim.government.withdraw(sim, mandate, "The council sends its envoy to make peace with %s instead." % rival.name)
	return appoint(sim, rival, border, true)


## Whether a ship can take the envoy aboard now.
func can_embark(sim: Simulation, ship: Ship) -> bool:
	var envoy := active_envoy()
	return (envoy != null and envoy.stage == Stage.WAITING and Roster.is_at_sol(sim, ship) and not ship.laid_up
			and not ship.damage_known and (ship.role in ["frigate", "envoy"] or ship.role == "cargo" and ship.ordered_duty == null))


func embark(sim: Simulation, ship: Ship) -> void:
	if not can_embark(sim, ship):
		return
	var envoy := active_envoy()
	sim.depots.take_off(sim, ship)
	envoy.ship = ship.id
	envoy.stage = Stage.SAILING
	if envoy.peace:
		sim.landings.instruct(sim, envoy.rival)
	_heard_from(envoy, sim.now, "Aboard %s, bound for %s." % [ship.name, sim.stars[envoy.border].full_name()])
	sim.add_log(sim.now, "The envoy %s goes aboard %s." % [envoy.name, ship.name], "cmd")
	if envoy.envoy_trait == Trait.VAIN and ship.role == "cargo":
		_complain(sim, envoy, "cargo", sim.now, "being sent to %s on a cargo transport" % envoy.rival.name)


## The ship carrying the envoy, or null.
func carrier(sim: Simulation) -> Ship:
	var envoy := active_envoy()
	return sim.ships[envoy.ship] if envoy and envoy.ship >= 0 else null


## The Admiral puts on record advice against the mission before the envoy sails.
func enter_dissent(sim: Simulation) -> void:
	var envoy := active_envoy()
	if envoy == null or envoy.dissent or envoy.requested or envoy.stage != Stage.WAITING:
		return
	envoy.dissent = true
	sim.government.factions_feel({Councillor.Faction.DOVES: -DISSENT_COST})
	sim.add_log(sim.now, "You enter a dissent against sending %s to %s." % [envoy.name, envoy.rival.name], "cmd")


# ---------- Each day ----------

func run_day(sim: Simulation, day: int) -> void:
	var envoy := active_envoy()
	if envoy:
		_follow(sim, envoy, day)
	for treaty in treaties:
		if treaty.in_force:
			_credit_treaty(sim, treaty, day)
			_trade(sim, treaty, day)
			_watch_treaty(sim, treaty, day)
		if treaty.in_force:
			_cheat(sim, treaty, day)
		if treaty.in_force and day % 5 == 0:
			_observe(sim, treaty, day)


func _follow(sim: Simulation, envoy: Envoy, day: int) -> void:
	if envoy.stage == Stage.WAITING and envoy.requested:
		if day >= envoy.appointed + ASK_LAPSES:
			envoy.stage = Stage.DONE
			envoy.outcome = Outcome.RECALLED
			envoy.ended_heard = day
			_heard_from(envoy, day, "Never sailed, and has gone home.")
			_came_to_nothing(sim, envoy)
		return
	if envoy.stage == Stage.WAITING:
		# The council recalls an envoy who never sailed once the mandate lapses.
		if not sim.government.mandates.any(func(m: Mandate) -> bool:
				return m.kind == Mandate.Kind.CONTACT and m.state == Mandate.State.OPEN):
			envoy.stage = Stage.DONE
			envoy.outcome = Outcome.RECALLED
			envoy.ended_heard = day
			_heard_from(envoy, day, "Recalled by the council before sailing.")
		return
	var ship := sim.ships[envoy.ship]
	if ship.gone or not ship.alive:
		if not envoy.killed and envoy.stage != Stage.DONE:
			_end(sim, envoy, day, Outcome.KILLED, "The envoy was lost with %s." % ship.name)
		return
	var at := sim.economy.system_of(ship, day)
	match envoy.stage:
		Stage.SAILING:
			if at == envoy.border:
				envoy.stage = Stage.CONTACT
				envoy.arrived = day
				var patience := TIMID_PATIENCE if envoy.envoy_trait == Trait.TIMID else \
						DELEGATION_DAYS[0] + PATIENCE_DAYS[0] + _rng.index(PATIENCE_DAYS[1] - PATIENCE_DAYS[0])
				envoy.patience_until = day + patience
				_report(sim, envoy, day, "%s reached %s aboard %s and is broadcasting to %s." % [envoy.name,
						sim.stars[envoy.border].full_name(), ship.name, envoy.rival.name], "rep")
				_check_escort(sim, envoy, day)
		Stage.CONTACT:
			if at != envoy.border:
				envoy.stage = Stage.SAILING
				_report(sim, envoy, day, "%s left %s before %s answered; the envoy stops broadcasting." % [ship.name,
						sim.stars[envoy.border].full_name(), envoy.rival.name], "hos")
				return
			if _timid_flees(sim, envoy, day):
				return
			if (day - roundi(envoy.arrived)) % CHECK_DAYS == 0:
				_check_escort(sim, envoy, day)
				_answer(sim, envoy, day)
			if envoy.stage == Stage.CONTACT and day >= envoy.patience_until:
				_end(sim, envoy, day, Outcome.GAVE_UP, "%s never answered, and %s gives up waiting at %s." % [
						_capitalized(envoy.rival.name), envoy.name, sim.stars[envoy.border].full_name()])
		Stage.AWAITING, Stage.TALKS:
			if at != envoy.border:
				envoy.fleet_fault = true
				_end(sim, envoy, day, Outcome.WALKOUT, "%s took the envoy away from %s %s, and %s's delegation went home." % [
						ship.name, sim.stars[envoy.border].full_name(),
						"before the delegation came" if envoy.stage == Stage.AWAITING else "in the middle of the talks",
						envoy.rival.name])
				return
			if _timid_flees(sim, envoy, day):
				return
			if envoy.stage == Stage.AWAITING and day >= envoy.delegation_day:
				envoy.stage = Stage.TALKS
				sim.government.drift.shift(RegimeDrift.TALKS, day, "held talks with %s" % envoy.rival.name)
				sim.government.conduct.add(RegimeDrift.TALKS, day + sim.courier_delay(envoy.border, 0.0),
						"held talks with %s" % envoy.rival.name)
				envoy.talks_end = day + _between(TALKS_DAYS) / RegimeRules.DIPLOMACY_SPEED[sim.government.regime()]
				envoy.next_round = day + ROUND_DAYS
				_report(sim, envoy, day, "%s's delegation reached %s, and talks begin." % [
						_capitalized(envoy.rival.name), sim.stars[envoy.border].full_name()], "rep").then(_heard_talks.bind(sim, envoy))
			elif envoy.stage == Stage.TALKS:
				if day >= envoy.talks_end:
					_conclude(sim, envoy, day)
				elif day >= envoy.next_round:
					envoy.rounds += 1
					envoy.next_round = day + ROUND_DAYS
					_report(sim, envoy, day, "Talks with %s, round %d: %s" % [envoy.rival.name, envoy.rounds,
							_round_text(envoy)], "rep", false)
		Stage.RETURNING:
			if at == 0 and Roster.is_at_sol(sim, ship):
				envoy.stage = Stage.DONE
				sim.add_log(day, "The envoy %s goes ashore at Sol." % envoy.name, "cmd")


# The envoy may lose heart at the sight of the rival's warships.
func _timid_flees(sim: Simulation, envoy: Envoy, day: int) -> bool:
	if envoy.envoy_trait != Trait.TIMID:
		return false
	for detachment: Rival.Detachment in [envoy.rival.shadow]:
		if detachment.kind == Rival.Kind.WARSHIPS and not detachment.is_home(day) and \
				detachment.track.state_at(day).star == envoy.border:
			_end(sim, envoy, day, Outcome.GAVE_UP, "%s saw %s's warships at %s and asked to go home at once." % [
					envoy.name, envoy.rival.name, sim.stars[envoy.border].full_name()])
			return true
	return false


# Frigates at the border besides the one carrying the envoy, and whether any is set to fight.
func _escort(sim: Simulation, envoy: Envoy, day: int) -> Array[Ship]:
	return sim.ships.filter(func(s: Ship) -> bool:
		return (s.role == "frigate" and s.alive and not s.laid_up and s.id != envoy.ship
				and sim.economy.system_of(s, day) == envoy.border))


func _check_escort(sim: Simulation, envoy: Envoy, day: int) -> void:
	var escort := _escort(sim, envoy, day)
	if escort.size() > ESCORT_CAP[envoy.envoy_trait]:
		_complain(sim, envoy, "size", day, "an escort of %d frigates at %s" % [escort.size(),
				sim.stars[envoy.border].full_name()])
	var ships := escort.duplicate()
	ships.append(sim.ships[envoy.ship])
	for ship: Ship in ships:
		var head := Combat._head(sim, ship)
		if ship.role == "frigate" and (head.hunting or head.posture == Ship.Posture.AGGRESSIVE):
			_complain(sim, envoy, "posture", day, "%s at %s, set to fight" % [ship.name, sim.stars[envoy.border].full_name()])
			break


func _complain(sim: Simulation, envoy: Envoy, kind: String, day: float, about: String) -> void:
	if envoy.complained.has(kind):
		return
	envoy.complained[kind] = day
	var delay := 0.0 if envoy.stage in [Stage.WAITING, Stage.SAILING] else sim.courier_delay(envoy.border, 0.0)
	var report := sim.send_report(day + delay, "ENVOY: %s complains to the council about %s, against their rules." % [
			envoy.name, about], "hos", false)
	report.then(sim.government.heard_feelings.bind({Councillor.Faction.DOVES: -COMPLAINT_COST}))


# The rival's answer, if it gives one this time.
func _answer(sim: Simulation, envoy: Envoy, day: int) -> void:
	var rival := envoy.rival
	var on_frigate := sim.ships[envoy.ship].role == "frigate"
	var frigates := _escort(sim, envoy, day).size() + int(on_frigate)
	var strength := frigates / maxf(1.0, rival.warships / 2.0)
	var stance := sim.landings.stance(rival) if envoy.peace else rival.intention
	var agree: float = AGREE[stance] * (0.8 + 0.1 * envoy.skill) * RegimeRules.AGREE[sim.government.regime()]
	var refuse: float = REFUSE[stance]
	var attack: float = ATTACK[stance]
	agree *= rival.trust_factor()
	# An armistice that has held a year makes it readier to talk.
	var armistice := sim.war.armistice_with(rival) if sim.war else null
	if armistice and armistice.heard >= 0.0 and day - armistice.signed >= Economy.YEAR:
		agree *= ARMISTICE_TALKS
	# At war, how high it climbed says nothing: it tires of the war, and a winner is less keen.
	var over := maxi(0, rival.step - Rival.Step.CLAIMS)
	if envoy.peace:
		over = 0
		agree *= clampf(1.0 + EDGE_AGREE * war_edge(sim, rival, day), 0.4, 1.6)
		agree *= 1.0 + PEACE_WEARINESS * (day - rival.war_day) / Economy.YEAR
		attack *= PEACE_ATTACK
		if not sim.landings.held(rival).is_empty():
			agree *= TAKEN_AGREE
	if on_frigate:
		agree *= 0.7
	elif sim.ships[envoy.ship].role == "envoy":
		agree *= ENVOY_SHIP_AGREE
	if not envoy.complained.is_empty():
		agree *= 0.7
		refuse *= 1.3
	if rival.intention == Rival.Intention.DEFENSIVE and strength >= 1.0:
		refuse += 0.2
	attack *= 2.0 if strength < 0.5 else 0.3 if strength >= 1.0 else 1.0
	attack *= 1.0 + rival.stirred + 0.3 * over
	agree *= 1.0 - 0.1 * over
	for value in rival.active_values():
		if value in [Rival.Value.BENEVOLENCE, Rival.Value.UNIVERSALISM, Rival.Value.CONFORMITY]:
			agree *= 1.3
		elif value in [Rival.Value.POWER, Rival.Value.ACHIEVEMENT]:
			attack *= 1.3
	if rival.warships == 0:
		attack = 0.0
	var roll := _rng.next()
	if roll < attack:
		_attack(sim, envoy, day)
	elif roll < attack + agree:
		envoy.stage = Stage.AWAITING
		envoy.outcome = Outcome.AGREED
		envoy.delegation_day = day + _between(DELEGATION_DAYS) / RegimeRules.DIPLOMACY_SPEED[sim.government.regime()]
		# Agreeing to peace talks, it calls its warships home; its scouts and shadows go on.
		if envoy.peace:
			rival.set_step(mini(rival.step, Rival.Step.SHADOWING), day)
			sim.rivals.cease_fire(sim, rival, day)
		var report := _report(sim, envoy, day, "%s answers %s at %s: it will send a delegation, due in about %d days." % [
				_capitalized(rival.name), envoy.name, sim.stars[envoy.border].full_name(),
				roundi(envoy.delegation_day - day)], "rep", true, Alerts.Kind.POLITICS)
		report.then(_heard_agreement.bind(sim, envoy))
	elif roll < attack + agree + refuse:
		var report := _end(sim, envoy, day, Outcome.REFUSED, "%s answers %s at %s: it will not talk. The envoy can try again next year." % [
				_capitalized(rival.name), envoy.name, sim.stars[envoy.border].full_name()])
		report.then(_heard_refusal.bind(sim, envoy))


# Warships jump in and go for the envoy's ship. Frigates there fight them off if they can;
# otherwise a cargo transport may get away, and a frigate fights alone.
func _attack(sim: Simulation, envoy: Envoy, day: int) -> void:
	var rival := envoy.rival
	var ship := sim.ships[envoy.ship]
	var detachment := Rival.Detachment.new()
	detachment.rival = rival
	detachment.kind = Rival.Kind.WARSHIPS
	detachment.mission = Rival.Mission.CLASH
	detachment.count = clampi(rival.warships / 2, 1, 3)
	for i in detachment.count:
		detachment.hulls.append(Ship.FULL_HULL)
	detachment.track.legs.assign([Leg.stay(envoy.border, 1.0, day, Leg.FOREVER)])
	detachment.identified = true
	var frigates := Combat.defenders(sim, envoy.border, day)
	if ship.role == "frigate" and not frigates.has(ship) and not ship.damaged:
		frigates.append(ship)
	var safe := false
	if not frigates.is_empty():
		var battle := sim.rivals.fight(sim, detachment, frigates, day, Battle.Cause.THEY_FIRED)
		var carried := battle.units.filter(func(u: Battle.Unit) -> bool: return u.ours and u.ship == ship.id)
		if ship.role == "frigate":
			safe = carried.is_empty() or not carried[0].destroyed
		else:
			safe = battle.is_won() or _rng.next() < _escape_chance(ship)
	else:
		safe = ship.role != "frigate" and _rng.next() < _escape_chance(ship)
	if safe:
		var report := _end(sim, envoy, day, Outcome.ESCAPED, "%s's warships attacked %s at %s. The envoy %s escaped." % [
				_capitalized(rival.name), ship.name, sim.stars[envoy.border].full_name(), envoy.name])
		report.then(_heard_escape.bind(envoy))
	else:
		var report := _end(sim, envoy, day, Outcome.KILLED, "%s's warships attacked %s at %s. The envoy %s was killed." % [
				_capitalized(rival.name), ship.name, sim.stars[envoy.border].full_name(), envoy.name])
		report.then(_heard_killed.bind(sim, envoy))


# The council hears of talks it was against.
func _heard_talks(sim: Simulation, envoy: Envoy) -> void:
	if not envoy.quiet or envoy.found_out:
		return
	envoy.found_out = true
	var gov := sim.government
	gov.factions_feel(QUIET_FEELINGS)
	sim.add_log(sim.now, "COUNCIL: the council learns that you sent an envoy to %s behind its back." % envoy.rival.name, "hos")
	gov.lose_confidence(sim, QUIET_CONFIDENCE * RegimeRules.QUIET_ENVOY[gov.regime()])


# A mission the Admiral asked the council for that achieved nothing.
func _came_to_nothing(sim: Simulation, envoy: Envoy) -> void:
	if envoy.requested and not envoy.quiet:
		sim.government.add_rival_note("The envoy you asked for came back from %s with nothing" % envoy.rival.name
				if envoy.ship >= 0 else "The envoy you asked for never sailed", NOTHING_POINTS)


func _heard_refusal(sim: Simulation, envoy: Envoy) -> void:
	envoy.answered = true
	_came_to_nothing(sim, envoy)
	_settle_contact(sim, envoy)


func _heard_escape(envoy: Envoy) -> void:
	envoy.escaped = true


func _heard_killed(sim: Simulation, envoy: Envoy) -> void:
	envoy.killed = true
	envoy.rival.envoy_killed_heard = sim.now
	_heard_talks(sim, envoy)
	_fail_contact(sim, envoy)


static func _escape_chance(ship: Ship) -> float:
	return ENVOY_SHIP_ESCAPE if ship.role == "envoy" else CARGO_TRANSPORT_ESCAPE


# The talks end: a treaty, no deal, or a walkout.
func _conclude(sim: Simulation, envoy: Envoy, day: int) -> void:
	var rival := envoy.rival
	var chance: float = TREATY_CHANCE[sim.landings.stance(rival) if envoy.peace else rival.intention] + 0.08 * (envoy.skill - 3)
	match envoy.envoy_trait:
		Trait.IDEALIST:
			chance += 0.15
		Trait.TIMID:
			chance += 0.1
		Trait.HARD_BARGAINER:
			chance -= 0.1
	if not envoy.complained.is_empty():
		chance -= 0.1
	if envoy.peace:
		chance += PEACE_CHANCE + PEACE_TALKS_YEARLY * minf(3.0, (day - rival.war_day) / Economy.YEAR)
		# Worlds taken since the envoy left are settled now.
		sim.landings.instruct(sim, rival)
		if sim.landings.is_decided(rival, Landings.Advice.GIVE_BACK):
			chance *= Landings.GIVE_BACK_CHANCE
		if sim.landings.is_decided(rival, Landings.Advice.KEEP) and _peace_edge(sim, envoy, day) < Landings.KEEP_EDGE:
			chance = 0.0
	chance *= rival.trust_factor()
	var walkout := 0.25 if envoy.envoy_trait == Trait.HARD_BARGAINER else 0.1
	var roll := _rng.next()
	if roll < chance:
		var treaty := _draft_treaty(sim, envoy, day)
		treaty.quiet = envoy.quiet
		rival.change_trust(Rival.TRUST_TREATY, day)
		var report := _end(sim, envoy, day, Outcome.TREATY, "%s signs a %s with %s at %s: %s." % [envoy.name,
				"peace" if envoy.peace else "treaty", rival.name, sim.stars[envoy.border].full_name(),
				"; ".join(treaty.terms(sim))])
		report.then(_heard_treaty.bind(sim, treaty))
	elif roll < chance + walkout:
		_end(sim, envoy, day, Outcome.WALKOUT, "The talks with %s at %s end in a walkout." % [rival.name,
				sim.stars[envoy.border].full_name()])
	else:
		_end(sim, envoy, day, Outcome.NO_DEAL, "The talks with %s at %s end without a deal." % [rival.name,
				sim.stars[envoy.border].full_name()])


# How the war went, with what the envoy makes of it.
static func _peace_edge(sim: Simulation, envoy: Envoy, day: int) -> float:
	return war_edge(sim, envoy.rival, day) + (1 if envoy.envoy_trait == Trait.HARD_BARGAINER else
			-1 if envoy.envoy_trait in [Trait.IDEALIST, Trait.TIMID] else 0)


func _draft_treaty(sim: Simulation, envoy: Envoy, day: int) -> Treaty:
	var rival := envoy.rival
	var treaty := Treaty.new()
	treaty.rival = rival
	treaty.signed = day
	treaty.peace = envoy.peace
	# In a peace, how the war went shifts every term.
	var edge := 0.0
	if envoy.peace:
		edge = _peace_edge(sim, envoy, day)
		for world in sim.landings.held(rival):
			(treaty.kept if world.decided == Landings.Advice.KEEP else treaty.returned).append(world.star)
	var shift := EDGE_TERMS * edge
	treaty.demilitarized.append(envoy.border)
	for star in rival.claims:
		if not treaty.demilitarized.has(star):
			treaty.demilitarized.append(star)
	var giving := envoy.envoy_trait in [Trait.IDEALIST, Trait.TIMID]
	if _rng.next() < (0.7 if giving else 0.4) - shift:
		treaty.cap = 2 if envoy.envoy_trait == Trait.HARD_BARGAINER else 1
	var hard := envoy.envoy_trait == Trait.HARD_BARGAINER
	if not rival.claims.is_empty() and _rng.next() < 0.2 + 0.1 * (envoy.skill - 3) + (0.2 if hard else 0.0) + shift:
		treaty.withdrawn = rival.claims[_rng.index(rival.claims.size())]
		var star := sim.stars[treaty.withdrawn]
		star.rival_claim = -1
		rival.claims.erase(star.id)
		# The border stays demilitarized, claimed or not.
		if star.id != envoy.border:
			treaty.demilitarized.erase(star.id)
	# Recognized claims, each way.
	var mild := envoy.envoy_trait in [Trait.IDEALIST, Trait.TIMID]
	for star in rival.claims:
		if star != envoy.border and _rng.next() < RECOGNIZE_THEIRS + (0.25 if mild else -0.2 if hard else 0.0) - shift:
			treaty.recognized.append(star)
			treaty.demilitarized.erase(star)
	for star in sim.rivals.claim_targets(sim, rival):
		if treaty.ours.size() < MOST_OURS and sim.government._is_site(sim, sim.stars[star]) \
				and _rng.next() < RECOGNIZE_OURS + (0.3 if hard else -0.2 if envoy.envoy_trait == Trait.TIMID else 0.0) + shift:
			treaty.ours.append(star)
	# A rival that won the war takes a colony.
	if envoy.peace and edge <= CEDE_EDGE:
		treaty.ceded = sim.rivals.wanted_colony(sim, rival)
		if treaty.ceded in treaty.kept or treaty.ceded in treaty.returned:
			treaty.ceded = -1
		treaty.ours.erase(treaty.ceded)
	# A rival that trusts the fleet gives one term more.
	if rival.trust >= Rival.TRUST_DEEP:
		if treaty.withdrawn < 0 and not rival.claims.is_empty():
			treaty.withdrawn = rival.claims[0]
			sim.stars[treaty.withdrawn].rival_claim = -1
			rival.claims.erase(treaty.withdrawn)
			if treaty.withdrawn != envoy.border:
				treaty.demilitarized.erase(treaty.withdrawn)
		elif treaty.cap < 0:
			treaty.cap = 2
	_share_fuel(sim, envoy, treaty, edge)
	treaties.append(treaty)
	return treaty


# Terms about fuel: iridium for materials, and a port where our ships may refuel. A side that lost a war gets less.
func _share_fuel(sim: Simulation, envoy: Envoy, treaty: Treaty, edge: float) -> void:
	if sim.fuel == null:
		return
	var rival := treaty.rival
	var more := (SHARE_IDEALIST if envoy.envoy_trait == Trait.IDEALIST else 0.0) + (SHARE_TRUST if rival.trust >= Rival.TRUST_DEEP else 0.0) \
			- (SHARE_TRUST if edge < 0.0 else 0.0)
	var trades := _share_rng.next() < TRADE_CHANCE + more
	var opens := _share_rng.next() < PORT_CHANCE + more
	var theirs := rival.systems.any(func(star: int) -> bool: return sim.stars[star].rich_belt() != null)
	if trades and (theirs or Fuel.known_mines(sim) > 0):
		treaty.iridium = Fuel.SOL_IRIDIUM[sim.era.name] * TRADE_IRIDIUM * (1.0 if theirs else -1.0)
		treaty.materials = sim.economy.materials_needed(sim.now) * TRADE_MATERIALS
	if opens:
		# The nearest of its systems where our ships may be.
		for star in rival.systems:
			if (not treaty.demilitarized.has(star) and not treaty.returned.has(star) and not treaty.kept.has(star) and sim.hops[star] < Simulation.UNREACHABLE
					and (treaty.port < 0 or sim.hops[star] < sim.hops[treaty.port])):
				treaty.port = star


# Each quarter iridium and materials change hands, unless the rival has cut them off.
func _trade(sim: Simulation, treaty: Treaty, day: int) -> void:
	if treaty.iridium == 0.0 or not treaty.binds(day):
		return
	if treaty.next_trade < 0.0:
		treaty.next_trade = treaty.bind_day() + TRADE_DAYS
	if day < treaty.next_trade:
		return
	treaty.next_trade += TRADE_DAYS
	if treaty.is_cut_off(day):
		return
	var part := TRADE_DAYS / Economy.YEAR
	if sim.fuel.trade(day, treaty.iridium * part):
		sim.economy.trade(day, treaty.materials * part * -signf(treaty.iridium))
	else:
		sim.send_report(day, "TREATY: there isn't enough iridium at Sol to send %s its share this quarter, and it sends no materials." % treaty.rival.name,
				"hos", false)


## The treaty that opens a rival's system to our ships on a day, or null.
func port_at(star: int, day: float) -> Treaty:
	for treaty in treaties:
		if treaty.port == star and star > 0 and treaty.binds(day) and treaty.rival.systems.has(star) and not treaty.is_cut_off(day):
			return treaty
	return null


## Treaties under which a rival's merchants refuel at Sol.
func open_ports(day: float) -> int:
	return treaties.filter(func(t: Treaty) -> bool: return t.port >= 0 and t.binds(day)).size()


## Trade in iridium under treaties in force, a line for each, or "".
func trade_text() -> String:
	var lines: Array[String] = []
	for treaty in treaties:
		if treaty.in_force and treaty.heard >= 0.0 and treaty.iridium != 0.0:
			lines.append("By treaty, %s." % treaty.trade_text())
	return "\n".join(lines)


static func _round_text(envoy: Envoy) -> String:
	var lines: Array[String] = [
		"the delegation sets out its grievances, and %s listens." % envoy.name,
		"the two sides trade drafts on where warships may go.",
		"the delegation asks the fleet to keep its distance from the border.",
		"%s presses for a pledge that neither side will start a fight." % envoy.name,
		"the talks stall over claims, and resume the next day.",
	]
	return lines[envoy.rounds % lines.size()]


# ---------- What headquarters hears ----------

func _report(sim: Simulation, envoy: Envoy, day: float, text: String, type: String, pauses := false,
		kind := Alerts.Kind.DECISION) -> Simulation.Report:
	var report := sim.send_report(day + sim.courier_delay(envoy.border, 0.0), "ENVOY: " + text, type, pauses, kind)
	report.then(_heard_from.bind(envoy, report.arrives, text))
	return report


func _heard_from(envoy: Envoy, day: float, text: String) -> void:
	envoy.news = text
	envoy.news_day = day


# The mission ends where the envoy is: they wait to be brought home.
func _end(sim: Simulation, envoy: Envoy, day: float, outcome: Outcome, text: String) -> Simulation.Report:
	envoy.outcome = outcome
	envoy.stage = Stage.DONE if outcome == Outcome.KILLED else Stage.RETURNING
	var report := _report(sim, envoy, day, text + ("" if outcome == Outcome.KILLED else " Send %s home to Sol." %
			sim.ships[envoy.ship].name), "hos" if outcome in [Outcome.KILLED, Outcome.ESCAPED] else "rep", true)
	report.then(_heard_mission_ended.bind(sim, envoy))
	sim.records.note(ServiceRecords.Kind.MISSION, sim.ships[envoy.ship], envoy.border, day, report.arrives,
			outcome == Outcome.TREATY, envoy.rival.name)
	sim.records.note_war(envoy.rival, [sim.ships[envoy.ship]] as Array[Ship], envoy.border, day, report.arrives)
	if envoy.peace and outcome != Outcome.TREATY:
		sim.landings.forget_instructions(envoy.rival)
	if outcome in [Outcome.GAVE_UP, Outcome.WALKOUT, Outcome.NO_DEAL]:
		report.then(_heard_failure.bind(sim, envoy))
	if outcome != Outcome.TREATY and sim.ships[envoy.ship].role == "frigate":
		report.then(_heard_need_for_envoy_ship.bind(sim))
	return report


## A war that ended on one side's terms leaves nothing to talk about.
func call_off(sim: Simulation, rival: Rival) -> void:
	for mandate: Mandate in sim.government.mandates.duplicate():
		if mandate.kind in [Mandate.Kind.CONTACT, Mandate.Kind.TREATY] and mandate.rival_id == rival.id:
			sim.government.withdraw(sim, mandate, "The war with %s is over." % rival.name)
	var envoy := active_envoy()
	if envoy == null or envoy.rival != rival or envoy.stage in [Stage.RETURNING, Stage.DONE]:
		return
	if envoy.stage == Stage.WAITING:
		envoy.stage = Stage.DONE
		envoy.outcome = Outcome.RECALLED
		envoy.ended_heard = sim.now
		_heard_from(envoy, sim.now, "Recalled by the council before sailing.")
	else:
		_end(sim, envoy, sim.now, Outcome.RECALLED, "The war is over, and %s has nothing left to settle." % envoy.name)


func _heard_mission_ended(sim: Simulation, envoy: Envoy) -> void:
	envoy.ended_heard = sim.now


# A mission carried by a frigate came to nothing: the Doves may ask the fleet for a proper
# envoy ship, if it has none in service or building.
func _heard_need_for_envoy_ship(sim: Simulation) -> void:
	var gov := sim.government
	if gov.ending or gov.seats(Councillor.Faction.DOVES) == 0 or Mandate.envoy_ships(sim) > 0:
		return
	if sim.economy.construction.any(func(o: Economy.Construction) -> bool: return o.role == "envoy"):
		return
	if gov.mandates.any(func(m: Mandate) -> bool: return m.kind == Mandate.Kind.ENVOY_SHIP and m.state == Mandate.State.OPEN):
		return
	if _ask_rng.next() >= ENVOY_SHIP_ASK:
		return
	var mandate := gov.add_mandate(sim, Mandate.Kind.ENVOY_SHIP, 0, -1,
			"The Doves ask why the envoy went on a warship", Economy.SHIP_TYPES.envoy.days)
	mandate.star = -1


func _heard_agreement(sim: Simulation, envoy: Envoy) -> void:
	envoy.answered = true
	_settle_contact(sim, envoy)
	envoy.rival.rules = Rival.Rules.HOLD_FIRE
	envoy.rival.rules_day = roundi(sim.now)
	if envoy.requested:
		sim.add_log(sim.now, "While talks with %s go on, the fleet is to hold fire toward it. %s" % [envoy.rival.name,
				Rival.RULES_TIPS[Rival.Rules.HOLD_FIRE]], "cmd")
		return
	var mandate := sim.government.add_mandate(sim, Mandate.Kind.TREATY, envoy.border, envoy.rival.id,
			"The council asks for peace with %s" % envoy.rival.name if envoy.peace else
			"The Doves ask the council to conclude a treaty with %s" % envoy.rival.name,
			DELEGATION_DAYS[1] + TALKS_DAYS[1] - sim.courier_delay(envoy.border, 0.0))
	mandate.peace = envoy.peace
	sim.add_log(sim.now, "COUNCIL: while talks with %s go on, %s %s" % [envoy.rival.name,
			"a ceasefire holds and the fleet is to hold fire toward it." if envoy.peace else "the fleet is to hold fire toward it.",
			Rival.RULES_TIPS[Rival.Rules.HOLD_FIRE]], "cmd")


# Talks that came to nothing: the council withdraws its mandates, unless the fleet took the
# envoy away, which is the fleet's failure.
func _heard_failure(sim: Simulation, envoy: Envoy) -> void:
	_came_to_nothing(sim, envoy)
	if envoy.rival.rules == Rival.Rules.HOLD_FIRE and envoy.delegation_day >= 0.0 and treaty_with(envoy.rival) == null:
		envoy.rival.rules = (Rival.Rules.WAR if envoy.rival.open_war else Rival.Rules.ENGAGE if envoy.rival.at_war
				else Rival.Rules.DEFEND)
		envoy.rival.rules_day = roundi(sim.now)
		if envoy.rival.at_war:
			sim.add_log(sim.now, "COUNCIL: the ceasefire with %s is over, and the war goes on. %s" % [
					envoy.rival.name, Rival.RULES_TIPS[envoy.rival.rules]], "cmd")
	for mandate: Mandate in sim.government.mandates.duplicate():
		if mandate.kind in [Mandate.Kind.CONTACT, Mandate.Kind.TREATY] and mandate.rival_id == envoy.rival.id \
				and mandate.state == Mandate.State.OPEN:
			if envoy.fleet_fault:
				_fail(sim, mandate)
			else:
				sim.government.withdraw(sim, mandate, "%s and %s came to nothing; the fleet is not to blame." % [
						envoy.name, envoy.rival.name])


# A treaty made behind the council's back goes to a vote. Returns whether it stands.
func _is_accepted(sim: Simulation, treaty: Treaty) -> bool:
	var cast := envoy_votes(sim, treaty.rival, true)
	var yes := cast.count(true)
	if Refusals.is_backed(cast):
		sim.add_log(sim.now, "COUNCIL: it accepts the treaty you made with %s without it, %d votes to %d." % [
				treaty.rival.name, yes, cast.size() - yes], "cmd")
		return true
	if treaty.withdrawn >= 0:
		var star := sim.stars[treaty.withdrawn]
		if star.rival < 0 and star.rival_claim < 0 and not star.outpost:
			star.rival_claim = treaty.rival.id
			treaty.rival.claims.append(star.id)
	treaty.rival.change_trust(TURNED_DOWN_TRUST, sim.now)
	end_treaty(sim, treaty, "The council turns down the treaty you made with %s without it, %d votes to %d" % [
			treaty.rival.name, cast.size() - yes, yes])
	return false


func _heard_treaty(sim: Simulation, treaty: Treaty) -> void:
	if treaty.quiet and not _is_accepted(sim, treaty):
		return
	treaty.heard = sim.now
	treaty.bound_from = ceilf(sim.now + _time_to_comply(sim, treaty))
	# The Doves want fuel shared, and the Industrialists want the trade.
	if treaty.iridium != 0.0:
		sim.government.factions_feel({Councillor.Faction.DOVES: SHARE_DOVES, Councillor.Faction.INDUSTRIALISTS: TRADE_INDUSTRIALISTS})
	if treaty.port >= 0:
		sim.government.factions_feel({Councillor.Faction.DOVES: SHARE_DOVES})
	for ship in sim.ships:
		if ship.role == "frigate" and ship.alive and not ship.laid_up and treaty.watches(sim.economy.system_of(ship, sim.now)):
			treaty.leaving.append(ship.id)
	var rival := treaty.rival
	if sim.war:
		sim.war.end_armistice(rival, sim.now, "The %s with %s took its place." % ["peace" if treaty.peace else "treaty", rival.name])
	if treaty.peace:
		sim.government.drift.shift(RegimeDrift.PEACE, sim.now, "made peace with %s" % rival.name)
		sim.government.conduct.add(RegimeDrift.PEACE, sim.now, "made peace with %s" % rival.name)
		sim.news.post(sim, "peace", rival)
		Chronicle.note(sim, Chronicle.Kind.WAR, "The war with %s ended in peace." % rival.name)
		_heard_peace(sim, treaty)
		return
	sim.landings.settle(sim, treaty)
	sim.government.drift.shift(RegimeDrift.TREATY, sim.now, "signed a treaty with %s" % rival.name)
	sim.government.conduct.add(RegimeDrift.TREATY, sim.now, "signed a treaty with %s" % rival.name)
	sim.news.post(sim, "treaty", rival)
	Chronicle.note(sim, Chronicle.Kind.TREATY, "%s signed a treaty with Sol." % rival.name)
	if not treaty.recognized.is_empty():
		sim.government.drift.shift(RegimeDrift.RECOGNIZED, sim.now, "recognized claims of %s" % rival.name)
		sim.government.conduct.add(RegimeDrift.RECOGNIZED, sim.now, "recognized claims of %s" % rival.name)
	rival.rules = Rival.Rules.HOLD_FIRE
	rival.rules_day = roundi(sim.now)
	if rival.step > Rival.Step.CLAIMS:
		rival.set_step(Rival.Step.CLAIMS, roundi(sim.now))
	sim.rivals.recall_warships(sim, rival, roundi(sim.now))
	for mandate in sim.government.mandates:
		if mandate.kind == Mandate.Kind.TREATY and mandate.rival_id == rival.id and mandate.state == Mandate.State.OPEN:
			mandate.state = Mandate.State.MET
			mandate.settled = sim.now
	var regime := sim.government.regime()
	sim.government.factions_feel({Councillor.Faction.DOVES: 6.0, Councillor.Faction.HAWKS: -2.0 - RegimeRules.TREATY_HAWKS[regime]})
	sim.government.confidence = minf(100.0, sim.government.confidence + 3.0)
	var cost := ""
	if RegimeRules.TREATY_CONFIDENCE[regime] > 0.0:
		sim.government.lose_confidence(sim, RegimeRules.TREATY_CONFIDENCE[regime])
		cost = " In %s it costs you: the Hawks call it weakness." % sim.government.government_name()
	sim.send_report(sim.now, ("TREATY: the council ratifies the treaty with %s. From Day %d the fleet is bound by it: %s. "
			+ "Frigates there now have until then to leave. The fleet is to hold fire toward it.%s") % [rival.name, roundi(treaty.bind_day()),
			"; ".join(treaty.terms(sim)), cost], "rep", true)


# The council ratifies a peace: the war ends, and a colony the rival won is handed over.
func _heard_peace(sim: Simulation, treaty: Treaty) -> void:
	var rival := treaty.rival
	rival.at_war = false
	rival.war_ended = sim.now
	rival.rules = Rival.Rules.HOLD_FIRE
	rival.rules_day = roundi(sim.now)
	if rival.step > Rival.Step.CLAIMS:
		rival.set_step(Rival.Step.CLAIMS, roundi(sim.now))
	sim.rivals.recall_warships(sim, rival, roundi(sim.now))
	for mandate in sim.government.mandates:
		if mandate.kind == Mandate.Kind.TREATY and mandate.rival_id == rival.id and mandate.state == Mandate.State.OPEN:
			mandate.state = Mandate.State.MET
			mandate.settled = sim.now
	sim.government.factions_feel(PEACE_FEELINGS)
	var handed := ""
	if treaty.ceded >= 0 and sim.economy.colony_at(treaty.ceded):
		var colony := sim.rivals.cede(sim, rival, treaty.ceded)
		handed = " %s now belongs to %s; its settlers are coming home." % [colony.name, rival.name]
		sim.government.factions_feel({Councillor.Faction.HAWKS: CEDED_HAWKS,
				Councillor.Faction.INDUSTRIALISTS: Rivals.HAND_OVER_TRADE[colony.stage]})
		sim.government.lose_confidence(sim, CEDED_CONFIDENCE)
		sim.government.add_rival_note("Lost %s to %s in the peace" % [colony.name, rival.name], -10.0)
	else:
		treaty.ceded = -1
		sim.government.confidence = minf(100.0, sim.government.confidence + 3.0)
	handed += sim.landings.settle(sim, treaty)
	sim.send_report(sim.now, ("PEACE: the council ratifies the peace with %s, and the war is over.%s From Day %d the fleet "
			+ "is bound by it: %s. Frigates there now have until then to leave. The fleet is to hold fire toward it.") % [rival.name, handed,
			roundi(treaty.bind_day()), "; ".join(treaty.terms(sim))], "rep", true)


func _settle_contact(sim: Simulation, envoy: Envoy) -> void:
	for mandate in sim.government.mandates:
		if mandate.kind == Mandate.Kind.CONTACT and mandate.rival_id == envoy.rival.id and mandate.state == Mandate.State.OPEN:
			mandate.state = Mandate.State.MET
			mandate.settled = sim.now


func _fail_contact(sim: Simulation, envoy: Envoy) -> void:
	for mandate in sim.government.mandates:
		if mandate.kind in [Mandate.Kind.CONTACT, Mandate.Kind.TREATY] and mandate.rival_id == envoy.rival.id \
				and mandate.state == Mandate.State.OPEN:
			_fail(sim, mandate)


static func _fail(sim: Simulation, mandate: Mandate) -> void:
	mandate.state = Mandate.State.FAILED
	mandate.settled = sim.now


# ---------- Keeping a treaty ----------

# Days for an order to reach the farthest system the treaty covers and a frigate there to leave
# it, with GRACE_DAYS to spare. A frigate cap also covers wherever headquarters has frigates near.
func _time_to_comply(sim: Simulation, treaty: Treaty) -> float:
	var stars := treaty.demilitarized + treaty.recognized
	if treaty.cap >= 0:
		for ship in sim.ships:
			if ship.role == "frigate" and ship.alive and not ship.laid_up:
				var star := sim.last_known(ship).state.next_star()
				if treaty.watches(star):
					stars.append(star)
	var longest := 0.0
	for star in stars:
		longest = maxf(longest, sim.courier_delay(star, 0.0) + sim.crossing_days(star))
	return longest + GRACE_DAYS


# Whether a frigate that was in the zone when the treaty was heard of is on its way out, or
# the order to leave is on its way to it.
func _is_leaving(sim: Simulation, treaty: Treaty, ship: Ship, star: int) -> bool:
	if not treaty.leaving.has(ship.id):
		return false
	if ship.arrival_star >= 0 and ship.arrival_star != star and not treaty.watches(ship.arrival_star):
		return true
	var orders := ship.orders + (sim.ships[ship.leader].orders if ship.leader >= 0 else ([] as Array[CourierOrder]))
	return orders.any(func(order: CourierOrder) -> bool:
		return not order.applied and (order.is_repair or order.kind() == 1 and order.dest >= 0 and not treaty.watches(order.dest)))


# The rival's Trust grows with each year the treaty holds, and each protest the fleet heeds.
func _credit_treaty(sim: Simulation, treaty: Treaty, day: int) -> void:
	if not treaty.binds(day):
		return
	if treaty.next_held < 0.0:
		treaty.next_held = treaty.heard + Economy.YEAR
	if day >= treaty.next_held:
		treaty.next_held += Economy.YEAR
		if treaty.protested.is_empty() or day - treaty.protested.back() > Economy.YEAR:
			treaty.rival.change_trust(Rival.TRUST_HELD, day)
	if treaty.complied < treaty.protested.size() and day - treaty.protested.back() >= COMPLY_DAYS \
			and _breach(sim, treaty, day) == "":
		treaty.complied = treaty.protested.size()
		treaty.rival.change_trust(Rival.TRUST_COMPLIED, day)


# The rival watches for the fleet breaking the treaty: frigates in a demilitarized system, or
# more than the cap near its space. It protests, and renounces a treaty broken too often.
# It protests again only once headquarters has heard the last protest and had time to act on it.
func _watch_treaty(sim: Simulation, treaty: Treaty, day: int) -> void:
	treaty.leaving.assign(treaty.leaving.filter(func(id: int) -> bool:
		var star := sim.economy.system_of(sim.ships[id], day)
		return star < 0 or treaty.watches(star)))
	if not treaty.binds(day) or day < treaty.comply_by:
		return
	var what := _breach(sim, treaty, day)
	if what != "":
		fleet_violated(sim, treaty, day, what)


# How frigates break the treaty by where they are, or "".
func _breach(sim: Simulation, treaty: Treaty, day: int) -> String:
	var rival := treaty.rival
	var near := 0
	var where := ""
	for ship in sim.ships:
		if ship.role != "frigate" or not ship.alive or ship.laid_up:
			continue
		var star := sim.economy.system_of(ship, day)
		if star <= 0 or _is_leaving(sim, treaty, ship, star):
			continue
		if treaty.demilitarized.has(star):
			where = "%s was at %s, which the treaty demilitarized" % [ship.name, sim.stars[star].full_name()]
			break
		if treaty.recognized.has(star):
			where = "%s was at %s, which the treaty recognizes as its own" % [ship.name, sim.stars[star].full_name()]
			break
		if star != treaty.port and rival.reach[star] <= CAP_JUMPS:
			near += 1
	if where == "" and treaty.cap >= 0 and near > treaty.cap:
		where = "%d frigates were within %d jumps of its space, more than the treaty allows" % [near, CAP_JUMPS]
	return where


## The fleet broke a treaty, and the rival saw it.
func fleet_violated(sim: Simulation, treaty: Treaty, day: float, what: String, trust := Rival.TRUST_VIOLATION) -> void:
	treaty.protested.append(day)
	treaty.rival.change_trust(trust, day)
	var arrives := day + sim.courier_delay(treaty.rival.home, 0.0)
	treaty.comply_by = arrives + _time_to_comply(sim, treaty)
	var warning := "" if treaty.protested.size() >= VIOLATIONS_TO_RENOUNCE else \
			" Put it right by Day %d: another violation ends the treaty." % floori(treaty.comply_by)
	var report := sim.send_report(arrives,
			"TREATY VIOLATION: %s protests to the council that on Day %d %s.%s" % [_capitalized(treaty.rival.name), roundi(day),
			what, warning], "hos", true)
	report.then(_heard_violation.bind(sim, treaty))


func _heard_violation(sim: Simulation, treaty: Treaty) -> void:
	treaty.violations_heard.append(sim.now)
	sim.news.post(sim, "violation", treaty.rival)
	sim.government.drift.shift(RegimeDrift.VIOLATION, sim.now, "violated the treaty with %s" % treaty.rival.name)
	sim.government.factions_feel({Councillor.Faction.DOVES: -VIOLATION_COST})
	sim.government.lose_confidence(sim, VIOLATION_CONFIDENCE)
	if treaty.violations_heard.size() >= VIOLATIONS_TO_RENOUNCE and treaty.in_force:
		sim.government.drift.shift(RegimeDrift.BROKE_TREATY, sim.now, "broke the treaty with %s" % treaty.rival.name)
		end_treaty(sim, treaty, "%s renounces the treaty: the fleet has broken it too often" % _capitalized(treaty.rival.name))


## The fleet fired on the rival's warships first while a treaty was in force.
func fired_on(sim: Simulation, rival: Rival, day: float, star: int) -> void:
	var treaty := treaty_with(rival)
	if treaty and treaty.binds(day):
		# Firing first already cost its Trust when it happened.
		fleet_violated(sim, treaty, day, "the fleet fired first on its warships at %s" % sim.stars[star].full_name(), 0.0)


func end_treaty(sim: Simulation, treaty: Treaty, why: String) -> void:
	if not treaty.in_force:
		return
	treaty.in_force = false
	treaty.ended = sim.now
	treaty.why_ended = why
	if treaty.rival.rules == Rival.Rules.HOLD_FIRE:
		treaty.rival.rules = Rival.Rules.DEFEND
		treaty.rival.rules_day = roundi(sim.now)
	sim.send_report(sim.now, "TREATY: %s. %s" % [why, Rival.RULES_TIPS[treaty.rival.rules]], "hos", true)


# ---------- Warnings on the order form ----------

## What sending a ship to a star would break, as headquarters can tell: a treaty's
## demilitarized systems or frigate cap, a promise to keep frigates away, or the envoy's talks.
## The order form shows these, but sends the order all the same.
func order_warnings(sim: Simulation, ship: Ship, dest: int) -> Array[String]:
	var result: Array[String] = []
	var route := sim.ship_route(ship, sim.last_known(ship).state.next_star(), dest)
	if route.is_empty():
		return result
	var passes: Array[int] = []
	for i in range(1, route.size()):
		passes.append(route[i])
	if ship.role == "frigate":
		for treaty in treaties:
			if not treaty.in_force or treaty.heard < 0.0:
				continue
			var rival := treaty.rival
			var crossed: Array[String] = []
			for star in passes:
				if treaty.demilitarized.has(star):
					crossed.append(sim.stars[star].full_name() + ("" if star == dest else " (on the way)"))
			if not crossed.is_empty():
				result.append(("This breaks the treaty with %s: no warships at %s. If %s sees it, it protests; the Doves "
						+ "lose patience, its trust falls, and a second protest ends the treaty.") % [rival.name,
						", ".join(crossed), rival.name])
			var theirs: Array[String] = []
			for star in passes:
				if treaty.recognized.has(star):
					theirs.append(sim.stars[star].full_name() + ("" if star == dest else " (on the way)"))
			if not theirs.is_empty():
				result.append("This breaks the treaty with %s: the council recognizes %s as its own, and our warships keep out." % [
						rival.name, ", ".join(theirs)])
			if treaty.cap >= 0 and dest != treaty.port and rival.reach[dest] <= CAP_JUMPS:
				var near := _frigates_near(sim, treaty, ship)
				if near + 1 > treaty.cap:
					result.append("This breaks the treaty with %s: it would put %d frigates within %d jumps of its space, and the treaty allows %d." % [
							rival.name, near + 1, CAP_JUMPS, treaty.cap])
		for rival in sim.rivals.list:
			if rival.pullback_until <= sim.now:
				continue
			var inside := passes.filter(func(star: int) -> bool: return star > 0 and rival.reach[star] <= Rivals.NEAR)
			if not inside.is_empty():
				result.append(("This breaks your promise to %s to keep frigates at least %d jumps from its space until "
						+ "Day %d (%s). If it finds a frigate there, it takes the promise as void and its ultimatum as refused.") % [
						rival.name, Rivals.NEAR + 1, roundi(rival.pullback_until),
						", ".join(inside.map(func(star: int) -> String: return sim.stars[star].full_name()))])
		var held: Array[String] = []
		for star in passes:
			var owner := sim.stars[star].rival
			if owner >= 0 and not sim.rivals.by_id(owner).at_war and not Fuel.is_known_port(sim, star) and not (sim.retaking and sim.retaking.is_allowed(sim, star)):
				held.append("%s (%s)" % [sim.stars[star].full_name(), sim.rivals.by_id(owner).name])
		if not held.is_empty():
			result.append(("This breaks the rules of engagement: short of war, our warships keep out of a rival's own "
					+ "space (%s). It protests, its trust falls, and the Doves and the council think less of you.") % ", ".join(held))
		var claimant := sim.stars[dest].rival_claim_known
		if claimant >= 0 and recognized_theirs(dest) == null:
			var rival := sim.rivals.by_id(claimant)
			var talking := active_envoy() != null and active_envoy().rival == rival and active_envoy().stage in [Stage.CONTACT, Stage.AWAITING, Stage.TALKS]
			if talking or treaty_with(rival):
				result.append("Showing the flag at %s, which %s claims, breaks no rule, but the Doves object %s." % [
						sim.stars[dest].full_name(), rival.name, "while talks are under way" if talking else "while the treaty is in force"])
	var envoy := active_envoy()
	if envoy and envoy.ship == ship.id and envoy.stage != Stage.WAITING and envoy.ended_heard < 0.0 and dest != envoy.border:
		result.append(("%s carries the envoy %s, whose mission is at %s. Sending it elsewhere takes the envoy away: before "
				+ "%s answers, the broadcast stops; once its delegation is on the way or talking, the talks end in a "
				+ "walkout and the fleet is blamed.") % [ship.name, envoy.name, sim.stars[envoy.border].full_name(),
				envoy.rival.name])
	return result


# Frigates headquarters believes are, or are headed, within CAP_JUMPS of a rival's space.
func _frigates_near(sim: Simulation, treaty: Treaty, except: Ship) -> int:
	var count := 0
	for other in sim.ships:
		if other == except or other.role != "frigate" or not other.alive or other.laid_up:
			continue
		var star := other.ordered_star if other.ordered_star >= 0 else sim.last_known(other).state.next_star()
		if star > 0 and star != treaty.port and treaty.rival.reach[star] <= CAP_JUMPS:
			count += 1
	return count


# ---------- The rival's breaches ----------

## The chance this month that the rival breaks the treaty.
func cheat_chance(sim: Simulation, treaty: Treaty, day: float) -> float:
	var rival := treaty.rival
	var chance: float = CHEAT_CHANCE[rival.intention]
	for value in [Rival.Value.POWER, Rival.Value.STIMULATION]:
		if rival.values.has(value):
			chance *= BOLD_VALUES
	for value in [Rival.Value.CONFORMITY, Rival.Value.TRADITION]:
		if rival.values.has(value):
			chance *= LOYAL_VALUES
	if Mandate.frigates(sim) < rival.warships:
		chance *= WEAK_FLEET * (2.0 if rival.intention == Rival.Intention.OPPORTUNIST else 1.0)
	if day < treaty.emboldened_until:
		chance *= EMBOLDENED
	if day < treaty.chastened_until:
		chance *= CHASTENED
	return chance * (1.5 - rival.trust / 100.0)


func _cheat(sim: Simulation, treaty: Treaty, day: int) -> void:
	if not treaty.binds(day):
		return
	var active := treaty.active_cheat(day)
	if active == null and day % CHEAT_CHECK_DAYS == 0 and _rng.next() < cheat_chance(sim, treaty, day):
		start_cheat(sim, treaty, day)
	elif active and active.kind == Breach.UNMARKED and day % 5 == 0:
		_unmarked_stops(sim, treaty, active, day)


## The rival starts a breach: warships in a demilitarized system, a buildup next to the zone,
## or unmarked ships stopping cargo transports near it.
func start_cheat(sim: Simulation, treaty: Treaty, day: float, kind := -1) -> Cheat:
	var rival := treaty.rival
	var outside: Array[int] = []
	for star in treaty.demilitarized:
		for next in sim.lanes[star]:
			if rival.reach[next] == 0 and not outside.has(next):
				outside.append(next)
	var kinds: Array[Breach] = [Breach.PATROL, Breach.UNMARKED]
	if not outside.is_empty():
		kinds.append(Breach.BUILDUP)
	var open_ours := treaty.ours.filter(func(star: int) -> bool:
		return sim.stars[star].rival_claim < 0 and not sim.stars[star].outpost)
	if not open_ours.is_empty():
		kinds.append(Breach.CLAIM)
	var shares := treaty.iridium != 0.0 or treaty.port >= 0
	if shares:
		kinds.append(Breach.CUT_OFF)
	var cheat := Cheat.new()
	cheat.kind = kinds[_rng.index(kinds.size())] if kind < 0 else kind as Breach
	# A suspicious rival mostly hedges: it masses warships outside the zone.
	if kind < 0 and rival.trust < Rival.TRUST_LOW and not outside.is_empty() and _rng.next() < 0.7:
		cheat.kind = Breach.BUILDUP
	if cheat.kind == Breach.BUILDUP and outside.is_empty() or cheat.kind == Breach.CLAIM and open_ours.is_empty() or cheat.kind == Breach.CUT_OFF and not shares:
		cheat.kind = Breach.PATROL
	var zone: Array[int] = []
	zone.assign(treaty.demilitarized if not treaty.demilitarized.is_empty() else [rival.home])
	cheat.star = outside[_rng.index(outside.size())] if cheat.kind == Breach.BUILDUP else zone[_rng.index(zone.size())]
	cheat.start = day
	cheat.until = day + _between(CHEAT_DAYS)
	if cheat.kind == Breach.CLAIM:
		cheat.star = open_ours[_rng.index(open_ours.size())]
	if cheat.kind == Breach.CUT_OFF:
		cheat.star = treaty.port if treaty.port >= 0 else rival.home
	if cheat.kind == Breach.BUILDUP:
		rival.warships += 1
	treaty.cheats.append(cheat)
	# Nobody can miss this one.
	if cheat.kind == Breach.CUT_OFF:
		var stopped: Array[String] = []
		if treaty.iridium != 0.0:
			stopped.append("stopped the trade in iridium")
		if treaty.port >= 0:
			stopped.append("shut its port to our ships")
		_sighting(sim, treaty, true, Breach.CUT_OFF, cheat.star, null, Intel.Sure.HIGH, day,
				"%s has %s, though the treaty promises it" % [rival.name, " and ".join(stopped)])
	# A claim is broadcast: headquarters hears it for certain, and the claim stands.
	if cheat.kind == Breach.CLAIM:
		sim.rivals.claim_star(sim, rival, sim.stars[cheat.star], roundi(day))
		_sighting(sim, treaty, true, Breach.CLAIM, cheat.star, null, Intel.Sure.HIGH, day,
				"%s claimed it, though the treaty recognizes it as ours" % rival.name)
	return cheat


# Unmarked warships stop loaded cargo transports in or next to the zone.
func _unmarked_stops(sim: Simulation, treaty: Treaty, cheat: Cheat, day: int) -> void:
	var near := Array(sim.lanes[cheat.star]) + [cheat.star]
	for ship in sim.ships:
		if ship.role != "cargo" or not ship.alive or (ship.cargo <= 0.0 and not ship.has_supplies):
			continue
		var star := sim.economy.system_of(ship, day)
		if star <= 0 or not near.has(star) or treaty.rival.systems.has(star) or _rng.next() >= UNMARKED_STOP:
			continue
		var what := "the supplies" if ship.has_supplies else "%.1f materials" % ship.cargo
		ship.cargo = 0.0
		ship.has_supplies = false
		cheat.last_seen = day
		_sighting(sim, treaty, true, Breach.UNMARKED, star, ship, Intel.Sure.LOW, day,
				"warships flying no colors stopped it and impounded %s; the crew thinks they came from %s" % [what,
				treaty.rival.name])


# Every five days, ships in or next to a breach may see it. With no breach, ships near the
# zone now and then take raiders or merchants for the rival's warships.
func _observe(sim: Simulation, treaty: Treaty, day: int) -> void:
	if not treaty.binds(day):
		return
	var cheat := treaty.active_cheat(day)
	for ship in sim.ships:
		if not ship.alive or ship.laid_up:
			continue
		var star := sim.economy.system_of(ship, day)
		if star < 0:
			continue
		if cheat == null:
			var watching := treaty.demilitarized.has(star) or treaty.demilitarized.any(func(z: int) -> bool:
				return sim.lanes[z].has(star))
			if watching and day - treaty.last_false >= FALSE_GAP and _rng.next() < FALSE_SIGHTING:
				treaty.last_false = day
				var zone: int = star if treaty.demilitarized.has(star) else treaty.demilitarized.filter(func(z: int) -> bool:
					return sim.lanes[z].has(star))[0]
				_sighting(sim, treaty, false, Breach.PATROL, zone, ship, Intel.Sure.LOW, day,
						"unidentified warships, perhaps from %s" % treaty.rival.name)
			continue
		if cheat.kind in [Breach.UNMARKED, Breach.CLAIM, Breach.CUT_OFF] or day - cheat.last_seen < SEEN_GAP:
			continue
		var here := star == cheat.star
		if not here and not sim.lanes[cheat.star].has(star):
			continue
		if _rng.next() >= (SEE_HERE if here else SEE_NEAR):
			continue
		var eyes := ship.role in ["survey", "frigate"]
		var sure := (Intel.Sure.HIGH if eyes else Intel.Sure.MODERATE) if here else \
				(Intel.Sure.MODERATE if ship.role == "survey" else Intel.Sure.LOW)
		cheat.last_seen = day
		var text := ("warships of %s in a system the treaty demilitarized" % treaty.rival.name if cheat.kind == Breach.PATROL
				else "%s massing warships just outside the zone" % treaty.rival.name)
		if not here:
			text += ", seen from %s" % sim.stars[star].full_name()
		_sighting(sim, treaty, true, cheat.kind, cheat.star, ship, sure, day, text)


# A sighting by one of the fleet's ships, or with no ship, the rival's own broadcast.
func _sighting(sim: Simulation, treaty: Treaty, real: bool, kind: Breach, star: int, ship: Ship, sure: Intel.Sure,
		day: float, text: String) -> Sighting:
	var sighting := Sighting.new()
	sighting.day = day
	sighting.star = star
	sighting.ship = ship.name if ship else "its broadcast"
	sighting.kind = kind
	sighting.sure = sure
	sighting.real = real
	sighting.text = text
	treaty.sightings.append(sighting)
	var delay := sim.report_delay(ship.track.state_at(day)) if ship else sim.courier_delay(star, 0.0)
	var report := sim.send_report(day + delay, "TREATY WATCH: %s. You can report it to the council." %
			_capitalized(sighting.line(sim)), "hos", true)
	report.then(_heard_sighting.bind(sim, sighting))
	return sighting


func _heard_sighting(sim: Simulation, sighting: Sighting) -> void:
	sighting.heard = sim.now


# ---------- The Admiral's report and the council's decision ----------

## The Admiral puts what the fleet saw in the next quarterly report.
func report_sightings(treaty: Treaty) -> void:
	for sighting in treaty.heard_as(Heard.NEW):
		sighting.state = Heard.PENDING


func set_aside(treaty: Treaty) -> void:
	for sighting in treaty.heard_as(Heard.NEW):
		sighting.state = Heard.SET_ASIDE


## How much the sightings in a report weigh with the council.
static func evidence(sightings: Array[Sighting]) -> float:
	var total := 0.0
	for sighting in sightings:
		total += EVIDENCE[sighting.sure]
	return minf(EVIDENCE_CAP, total)


## How far a councillor leans toward acting on a report: below PROTEST_AT they would let it go,
## above SUSPEND_AT they would suspend the treaty.
func council_lean(sim: Simulation, member: Councillor, weight: float) -> float:
	var result: float = COUNCIL_LEAN[member.faction] + weight * EVIDENCE_LEAN
	result += (member.relationship - 50.0) / 50.0 * TRUST_LEAN
	if sim.government.confidence < 40.0:
		result -= 0.2
	return result


## With the quarterly report, the council hears the Admiral's report of the rival's breaches,
## and decides: protest, suspend the treaty, or let it go.
func council_decides(sim: Simulation, day: float) -> void:
	for treaty in treaties:
		var pending := treaty.heard_as(Heard.PENDING)
		if pending.is_empty():
			continue
		for sighting in pending:
			sighting.state = Heard.DECIDED
		if treaty.in_force:
			_decide(sim, treaty, pending, day)


func _decide(sim: Simulation, treaty: Treaty, pending: Array[Sighting], day: float) -> void:
	var rival := treaty.rival
	var weight := evidence(pending)
	var real := pending.any(func(it: Sighting) -> bool: return it.real)
	var votes := [0, 0, 0]
	for member in sim.government.councillors:
		var lean := council_lean(sim, member, weight)
		votes[Decision.SUSPEND if lean >= SUSPEND_AT else (Decision.PROTEST if lean >= PROTEST_AT else Decision.IGNORE)] += 1
	var decision := Decision.IGNORE
	if votes[Decision.PROTEST] + votes[Decision.SUSPEND] > votes[Decision.IGNORE]:
		decision = Decision.SUSPEND if votes[Decision.SUSPEND] > votes[Decision.PROTEST] else Decision.PROTEST
	treaty.decisions.append([day, decision, real])
	var count := "%d sighting%s" % [pending.size(), "" if pending.size() == 1 else "s"]
	match decision:
		Decision.IGNORE:
			var why := ("The Doves will not risk their treaty on %s." % ("a low-confidence sighting" if weight < 0.5 else "this")
					if sim.government.seats(Councillor.Faction.DOVES) > 0 else "It finds the evidence too thin.")
			sim.send_report(day, "TREATY: the council hears your report that %s broke the treaty (%s) and takes no action. %s The treaty still binds the fleet." % [
					rival.name, count, why], "rep", false)
			if real:
				treaty.emboldened_until = day + AFTER_DAYS
		Decision.PROTEST:
			sim.send_report(day, "TREATY: on your report (%s), the council protests to %s that it broke the treaty." % [
					count, rival.name], "rep", false)
			var reply := "%s denies everything, but its ships are not seen near the zone for a while." % _capitalized(rival.name)
			if real:
				var cheat := treaty.active_cheat(day)
				if cheat:
					cheat.until = day
					if cheat.kind == Breach.CUT_OFF:
						reply = "%s calls it a misunderstanding, and keeps to its word on fuel again." % _capitalized(rival.name)
				treaty.chastened_until = day + AFTER_DAYS
				var taken := treaty.ours.filter(func(star: int) -> bool: return sim.stars[star].rival_claim == rival.id)
				if not taken.is_empty():
					reply = "%s withdraws its claim to %s, calling it a clerical error." % [_capitalized(rival.name),
							Treaty._names(sim, taken)]
					for star: int in taken:
						sim.stars[star].rival_claim = -1
						rival.claims.erase(star)
			else:
				reply = "%s denies it indignantly." % _capitalized(rival.name)
				rival.stirred += Rivals.FIRED_ON / 2.0
				rival.change_trust(Rival.TRUST_FALSE_PROTEST, day)
				_maybe_found_wrong(sim, treaty, day, WRONG_CONFIDENCE)
			var answer := sim.send_report(day + 2.0 * sim.courier_delay(rival.home, 0.0), "TREATY: " + reply, "rep", false)
			answer.then(_heard_claims_dropped.bind(sim, treaty))
		Decision.SUSPEND:
			sim.government.factions_feel(SUSPEND_FEELINGS)
			rival.change_trust(Rival.TRUST_SUSPENDED if real else Rival.TRUST_SUSPENDED_FALSE, day)
			end_treaty(sim, treaty, "On your report (%s), the council suspends the treaty with %s" % [count, rival.name])
			if not real:
				rival.stirred += Rivals.FIRED_ON
				_maybe_found_wrong(sim, treaty, day, WRONG_SUSPEND_CONFIDENCE)


func _heard_claims_dropped(sim: Simulation, treaty: Treaty) -> void:
	for star in treaty.ours:
		if sim.stars[star].rival_claim < 0 and sim.stars[star].rival_claim_known == treaty.rival.id:
			sim.stars[star].rival_claim_known = -1


# The council acted on sightings that were wrong; half the time it comes out months later.
func _maybe_found_wrong(sim: Simulation, treaty: Treaty, day: float, cost: float) -> void:
	if _rng.next() >= WRONG_FOUND:
		return
	var report := sim.send_report(day + _between(WRONG_DAYS),
			"TREATY: it now seems the ships reported near the zone were not from %s. The council acted on the fleet's word, and the Doves remember it." % [
			treaty.rival.name], "rep", true, Alerts.Kind.POLITICS)
	report.then(sim.government.heard_feelings.bind({Councillor.Faction.DOVES: -WRONG_DOVES}))
	report.then(sim.government.heard_lost_confidence.bind(sim, cost))


# ---------- At the review ----------

## The review weighs the year's diplomacy: an envoy killed or attacked (half with a dissent on
## record), violations by the fleet found out, and treaties that held all year.
func judge(sim: Simulation, review: Review, day: int) -> void:
	var after := day - Economy.YEAR
	for envoy in envoys:
		if envoy.ended_heard <= after or envoy.ended_heard > day:
			continue
		var share := 0.5 if envoy.dissent else 1.0
		var why := "; you had dissented, so it counts half" if envoy.dissent else ""
		if envoy.killed:
			review.add_dove_note("The envoy %s was killed on the way to talks with %s%s" % [envoy.name, envoy.rival.name, why],
					KILLED_POINTS * share)
		elif envoy.escaped:
			review.add_note("The envoy %s was attacked on the way to talks with %s%s" % [envoy.name, envoy.rival.name, why],
					ESCAPED_POINTS * share)
	for treaty in treaties:
		var found := treaty.violations_heard.filter(func(t: float) -> bool: return t > after and t <= day).size()
		if found:
			review.add_dove_note("The fleet broke the treaty with %s %s" % [treaty.rival.name,
					"once" if found == 1 else "%d times" % found], VIOLATION_POINTS * found)
		elif treaty.in_force and treaty.heard >= 0.0 and treaty.heard <= after:
			review.add_note("The treaty with %s held all year" % treaty.rival.name, HELD_POINTS)
			sim.government.drift.shift(RegimeDrift.TREATY_HELD, day, "kept the treaty with %s all year" % treaty.rival.name)


func _between(range_days: Array[int]) -> int:
	return range_days[0] + _rng.index(range_days[1] - range_days[0] + 1)


static func _capitalized(text: String) -> String:
	return text.substr(0, 1).to_upper() + text.substr(1)
