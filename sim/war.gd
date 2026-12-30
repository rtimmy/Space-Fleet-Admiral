class_name War
extends RefCounted
## Votes for war. The Hawks move for war against a rival when they have a reason; the staff
## draft a war estimate (can the fleet win, at what cost) that the Admiral may shade, and the
## Admiral may enter a dissent. Then the council votes. A vote for war sets the
## rules of engagement to Engage, and the council judges how it went at the review. A second vote
## can make it an open war: see OpenWar.

enum Outlook { CANNOT_WIN, DOUBTFUL, COSTLY, CAN_WIN }
const OUTLOOK_NAMES: Array[String] = ["The fleet cannot win", "Doubtful", "Can win, at a heavy cost", "Can win"]
## What each outlook does to a councillor's vote.
const OUTLOOK_WEIGHT: Array[float] = [-0.8, -0.4, 0.2, 0.6]
## Our frigates for each warship the rival is thought to have, for each outlook.
const ODDS_FOR: Array[float] = [0.0, 0.75, 1.25, 2.0]
## Frigates the staff expect to lose for each rival warship, at even odds.
const LOSS_RATE := 0.7

## The Admiral has this many days before the vote; the Hawks wait this long between motions
## against one rival, and a reason must be this fresh.
const VOTE_DAYS := 30
const MOTION_GAP := 365.0
const REASON_DAYS := 365.0

## How each faction leans, and what moves a councillor: harassed shipping for Industrialists,
## the threat level sent, Confidence, and a dissent.
const FACTION_LEAN := {
	Councillor.Faction.HAWKS: 0.8,
	Councillor.Faction.DOVES: -0.8,
	Councillor.Faction.INDUSTRIALISTS: -0.3,
}
const SHIPPING_LEAN := 0.6
const THREAT_LEAN := 0.25
const CONFIDENCE_LEAN := 0.3
const DISSENT_TRUSTED := 0.8
const DISSENT_OTHERS := 0.3
## A dissent costs this with the Hawks at once.
const DISSENT_COST := 6.0
## A vote for war pleases the Hawks and dismays the Doves.
const WAR_FEELINGS := {Councillor.Faction.HAWKS: 4.0, Councillor.Faction.DOVES: -3.0}

## A war goes badly when the fleet loses at least this many frigates in a year, and more than
## it sinks. A shaded estimate that the war proves wrong is found out this often, and costs this.
const BADLY_LOSSES := 2
const FOUND_OUT_CHANCE := 0.5
const SHADING_POINTS := 6.0

# Suing for peace. Each quarter, once a war is half a year old, the council weighs its
# war-weariness against its resolve. Doves lean toward peace, and count frigates lost 1.5 times;
# Hawks lean against it; Industrialists feel shipping lost.
const PEACE_AFTER := 180.0
const PEACE_GAP := 365.0
const PEACE_LEAN := {
	Councillor.Faction.HAWKS: -0.8, Councillor.Faction.DOVES: 0.5, Councillor.Faction.INDUSTRIALISTS: 0.0,
}
const LOSS_WEARINESS := 0.25
const DOVE_LOSSES := 1.5
const SHIPPING_WEARINESS := 0.5
const RAID_WEARINESS := 0.3
## A war with no fighting for half a year has little left to fight for.
const QUIET_WEARINESS := 0.6
const YEAR_WEARINESS := 0.2
const VICTORY_RESOLVE := 0.25
## A world taken from the rival is something to bargain with.
const TAKEN_LEAN := 0.6
## A hostile rival, or one whose ultimatum was refused this year, wants something it can't be given.
const DEMAND_RESOLVE := 0.3
## Hawks, while iridium runs short: for war with a rival that holds a rich belt, and for a peace that would keep one.
const IRIDIUM_LEAN := 0.3
const BELT_WON_LEAN := 0.6

# The armistice: the Admiral's way out of a war. The two fleets stop fighting and nothing is
# settled. The Admiral may ask once a war is half a year old, at most twice a year; the council
# votes on the request, with the war estimate, after VOTE_DAYS; then a frigate carries it under a
# flag of truce to a system next to the rival's space.
const ARMISTICE_AFTER := 180.0
const ARMISTICE_GAP := 180.0
const TRUCE_DAYS := 180.0
## How each faction leans, with the fleet ahead, even and behind in the war as headquarters
## knows it; a grimmer outlook and a councillor who backs the Admiral lean it toward yes.
const ARMISTICE_LEAN := {
	Councillor.Faction.HAWKS: [-1.2, -0.6, -0.2],
	Councillor.Faction.DOVES: [0.8, 0.8, 0.8],
	Councillor.Faction.INDUSTRIALISTS: [-0.3, -0.3, -0.3],
}
const ARMISTICE_OUTLOOK := 0.5
const ARMISTICE_SHIPPING := 0.7
const ARMISTICE_TRUSTED := 0.3
## What asking costs with the Hawks and earns with the Doves, ahead, even and behind; more with
## the Hawks after a dissent against the war, less with the Doves after a rosier war estimate.
const ARMISTICE_HAWKS: Array[float] = [6.0, 3.0, 1.0]
const ARMISTICE_DOVES: Array[float] = [1.0, 3.0, 3.0]
const TOLD_YOU_SO := 3.0
const CHANGE_OF_HEART := 2.0
## The rival's answer: a base chance, more for each point the fleet is ahead and each year of
## war, times its Trust; a hostile rival is less willing. Refusing costs the Admiral with Hawks.
const ACCEPT_BASE := 0.4
const ACCEPT_EDGE := 0.15
const ACCEPT_YEARLY := 0.1
const ACCEPT_HOSTILE := 0.6
const REFUSED_COST := 2.0
## A clash in its first year ends it, and the war resumes. Each year it holds builds Trust.
const FRAGILE_DAYS := 365.0
const ARMISTICE_TRUST := 4.0

enum Standing { AHEAD, EVEN, BEHIND }
const STANDING_NAMES: Array[String] = ["ahead", "even", "behind"]

## An armistice the council asked for: carried under a flag of truce, then in force or refused.
class Armistice:
	var rival: Rival
	var motion: Motion
	var deadline := 0.0
	## How the war stood, as headquarters knew it, when the council voted.
	var standing := Standing.EVEN
	var ship_name := ""
	var star := -1
	## The day the rival answered, and the day headquarters heard.
	var answered := -1.0
	var refused := false
	var signed := -1.0
	var heard := -1.0
	var lapsed := false
	var ended := -1.0
	var why_ended := ""
	## The war resumed after a clash broke it.
	var resumed := false
	var next_trust := -1.0
	var judged := false

	func is_pending() -> bool:
		return answered < 0.0 and not lapsed

	func in_force() -> bool:
		return signed >= 0.0 and ended < 0.0


## A council motion for war against a rival, or the Admiral's request for an armistice.
class Motion:
	var rival: Rival
	var reason: String
	var raised := 0.0
	var deadline := 0.0
	## What the staff knew: our frigates in service, and the rival's fleet.
	var frigates := 0
	var fleet_low := 0
	var fleet_high := 0
	var fleet_sure := Intel.Sure.LOW
	## The staff's outlook, the one the Admiral sends, and the frigates the staff expect to lose.
	var staff_outlook := Outlook.DOUBTFUL
	var outlook := Outlook.DOUBTFUL
	var losses_low := 0
	var losses_high := 0
	var dissent := false
	var voted := false
	var passed := false
	var yes := 0
	var no := 0
	var voted_day := -1.0
	## Shading found out at a review.
	var found_out := false
	var judged := false
	## The Admiral's request for an armistice rather than a motion for war.
	var armistice := false
	var war_days := 0
	## The Admiral asked for war, rather than the Hawks moving it.
	var requested := false
	## A motion to turn a war into open war.
	var open := false

	func is_open() -> bool:
		return not voted

	func shaded() -> int:
		return outlook - staff_outlook

	func fleet_text() -> String:
		var size := "%d warship%s" % [fleet_low, "" if fleet_low == 1 else "s"]
		if fleet_high > fleet_low:
			size = "%d to %d warships" % [fleet_low, fleet_high]
		return "%s (%s confidence)" % [size, Intel.SURE_NAMES[fleet_sure]]

	func losses_text() -> String:
		if losses_high <= 0:
			return "no frigates"
		if losses_high == losses_low:
			return "about %d frigate%s" % [losses_low, "" if losses_low == 1 else "s"]
		return "%d to %d frigates" % [losses_low, losses_high]

	## The estimate as the council will read it.
	func text() -> String:
		var result := "The Hawks move for war against %s, %s. Your staff's war estimate: %d frigates in service against %s. %s; expect to lose %s." % [
				rival.name, reason, frigates, fleet_text(), OUTLOOK_NAMES[outlook], losses_text()]
		if requested:
			result = "You ask the council to declare war on %s, %s. Your staff's war estimate: %d frigates in service against %s. %s; expect to lose %s." % [
					rival.name, reason, frigates, fleet_text(), OUTLOOK_NAMES[outlook], losses_text()]
		if open:
			result = "%s open war against %s, %s: the fleet could attack its home, and it would come for our colonies. Your staff's war estimate: %d frigates in service against %s. %s; expect to lose %s." % [
					"You ask the council for" if requested else "The Hawks move for", rival.name, reason, frigates, fleet_text(), OUTLOOK_NAMES[outlook], losses_text()]
		if armistice:
			result = "You ask the council to seek an armistice with %s, after %d days of war. Your staff's war estimate: %d frigates in service against %s. %s; going on would cost %s." % [
					rival.name, war_days, frigates, fleet_text(), OUTLOOK_NAMES[outlook].to_lower(), losses_text()]
		if shaded() != 0:
			result += " (Your staff said: %s.)" % OUTLOOK_NAMES[staff_outlook].to_lower()
		if dissent:
			result += " You have entered a dissent."
		return result


var motions: Array[Motion] = []
## [day heard, rival id, warships sunk] for each fight with a rival.
var _sunk: Array = []
## Rivals whose losses count half at the review on a day, after a dissent proved right.
var _excused := {}
var _rng: SimRng
## The council's votes on suing for peace: [day, rival, yes, no, passed].
var peace_votes: Array = []
var _last_peace := {}
var armistices: Array[Armistice] = []


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 31 + 11)


func open_motions() -> Array[Motion]:
	return motions.filter(func(m: Motion) -> bool: return m.is_open())


## The latest motion for war against a rival, or armistice request when armistice is true.
func last_motion(rival: Rival, armistice := false) -> Motion:
	for i in range(motions.size() - 1, -1, -1):
		if motions[i].rival == rival and motions[i].armistice == armistice and not motions[i].open:
			return motions[i]
	return null


## The latest motion to turn a war with a rival into open war, or null.
func last_open_motion(rival: Rival) -> Motion:
	for i in range(motions.size() - 1, -1, -1):
		if motions[i].rival == rival and motions[i].open and motions[i].raised >= rival.war_day:
			return motions[i]
	return null


## The armistice in force with a rival, or null.
func armistice_with(rival: Rival) -> Armistice:
	for armistice in armistices:
		if armistice.rival == rival and armistice.in_force():
			return armistice
	return null


## An armistice the council approved that still waits for a frigate to carry it, or null.
func pending_armistice(rival: Rival) -> Armistice:
	for armistice in armistices:
		if armistice.rival == rival and armistice.is_pending():
			return armistice
	return null


## How the war with a rival stands, as headquarters knows it.
func standing(sim: Simulation, rival: Rival, day: float) -> Standing:
	var edge := sunk_heard(rival, rival.war_day, day) - sim.combat.frigates_lost_to(rival.id, rival.war_day, day)
	return Standing.AHEAD if edge >= 1 else Standing.BEHIND if edge <= -1 else Standing.EVEN


## Headquarters heard of a fight with a rival in which some of its warships were sunk.
func note_sunk(rival: Rival, day: float, sunk: int) -> void:
	if sunk > 0:
		_sunk.append([day, rival.id, sunk])


func sunk_heard(rival: Rival, after: float, until: float) -> int:
	var total := 0
	for item: Array in _sunk:
		if item[1] == rival.id and item[0] > after and item[0] <= until:
			total += item[2]
	return total


func run_day(sim: Simulation, day: int) -> void:
	var in_year := day % Economy.YEAR
	if day > 0 and (in_year == 0 or Readiness.QUARTER_DAYS.has(in_year)):
		for rival in sim.rivals.list:
			_consider(sim, rival, day)
			_consider_peace(sim, rival, day)
	for motion in open_motions():
		if day >= motion.deadline:
			vote(sim, motion, day)
	for armistice in armistices:
		if armistice.is_pending():
			_carry_truce(sim, armistice, day)
		elif armistice.in_force() and armistice.heard >= 0.0 and day >= armistice.next_trust:
			armistice.next_trust += Economy.YEAR
			armistice.rival.change_trust(ARMISTICE_TRUST, day)


## How far a councillor leans toward suing for peace: war-weariness less resolve.
func peace_lean(sim: Simulation, rival: Rival, member: Councillor, day: float) -> float:
	var result: float = PEACE_LEAN[member.faction]
	var lost := sim.combat.frigates_lost_to(rival.id, rival.war_day, day)
	result += lost * LOSS_WEARINESS * (DOVE_LOSSES if member.faction == Councillor.Faction.DOVES else 1.0)
	if member.faction == Councillor.Faction.INDUSTRIALISTS and day - rival.harassed_heard <= Economy.YEAR:
		result += SHIPPING_WEARINESS
	if day - rival.raided_heard <= Economy.YEAR:
		result += RAID_WEARINESS
	if day - rival.clashed_heard > Rivals.QUIET_FOR_DEFEND:
		result += QUIET_WEARINESS
	result += (day - rival.war_day) / Economy.YEAR * YEAR_WEARINESS
	result -= sim.opinion.war_lean(sim)
	result -= sunk_heard(rival, day - Economy.YEAR, day) * VICTORY_RESOLVE
	if not sim.landings.held(rival).is_empty():
		result += TAKEN_LEAN
	if rival.intention == Rival.Intention.HOSTILE or day - rival.refused_day <= Economy.YEAR:
		result -= DEMAND_RESOLVE
	if member.faction == Councillor.Faction.HAWKS and wants_iridium(sim) and sim.landings.held(rival).any(func(w: Landings.World) -> bool:
			return w.colony != null and Fuel.mines(w.colony)):
		result += BELT_WON_LEAN
	return result


static func wants_iridium(sim: Simulation) -> bool:
	return sim.fuel != null and sim.fuel.is_short(sim)


## A rival holds a belt rich in iridium, as far as headquarters knows.
static func holds_belt(sim: Simulation, rival: Rival) -> bool:
	return rival.systems.any(func(star: int) -> bool: return sim.stars[star].known_rich_belt())


# Each quarter of a war half a year old, the council may vote to sue for peace.
func _consider_peace(sim: Simulation, rival: Rival, day: int) -> void:
	if not rival.at_war or sim.government.ending or day - rival.war_day < PEACE_AFTER:
		return
	# The Admiral refused the last peace envoy, and the council doesn't ask again so soon.
	if sim.government.refusals.rests(Mandate.Kind.CONTACT, day) and sim.landings.held(rival).is_empty():
		return
	# Nothing to sue for: it has offered peace itself.
	if rival.offering:
		return
	if day - _last_peace.get(rival.id, -INF) < PEACE_GAP or pending_armistice(rival) or rival.open_war and not sim.open_war.is_fought(sim, rival):
		return
	# Not while an envoy is already suing for peace, or out on talks the council won't cut short.
	var envoy := sim.diplomacy.active_envoy() if sim.diplomacy else null
	if envoy and envoy.stage != Diplomacy.Stage.RETURNING and (envoy.peace or envoy.stage != Diplomacy.Stage.WAITING):
		return
	_last_peace[rival.id] = day
	var yes := 0
	for member in sim.government.councillors:
		if peace_lean(sim, rival, member, day) > 0.0:
			yes += 1
	var no := sim.government.councillors.size() - yes
	var passed := yes > no
	peace_votes.append([day, rival, yes, no, passed])
	var lost := sim.combat.frigates_lost_to(rival.id, rival.war_day, day)
	var days := day - roundi(rival.war_day)
	sim.send_report(day, "COUNCIL: the Doves move to sue for peace with %s, after %d days of war and %d frigate%s lost to it. The motion %s, %d votes to %d." % [
			rival.name, days, lost, "" if lost == 1 else "s", "passed" if passed else "failed", maxi(yes, no), mini(yes, no)],
			"cmd", passed)
	if passed and sim.diplomacy:
		sim.diplomacy.sue_for_peace(sim, rival, day)


# Each quarter the Hawks look for a reason to move for war.
func _consider(sim: Simulation, rival: Rival, day: int) -> void:
	if rival.at_war or sim.government.ending or sim.government.seats(Councillor.Faction.HAWKS) == 0:
		return
	var last := last_motion(rival)
	if last and (last.is_open() or day - last.raised < MOTION_GAP):
		return
	if last and last.voted and not last.passed and day - last.voted_day < RegimeRules.FAILED_MOTION_GAP:
		return
	if pending_armistice(rival):
		return
	var since := maxf(day - REASON_DAYS, last.raised if last else -INF)
	var reason := ""
	var sunk := sim.combat.frigates_lost_to(rival.id, since, day)
	if rival.envoy_killed_heard > since:
		reason = "after its warships killed the council's envoy"
	elif sunk > 0:
		reason = "after its warships destroyed %d of the fleet's frigates" % sunk
	elif rival.blockaded_heard > since:
		reason = "after its warships blockaded one of our colonies"
	elif rival.raided_heard > since:
		reason = "after its warships raided one of our colonies"
	elif rival.refused_day > since and rival.clashed_heard > since:
		reason = "after you refused its ultimatum and its warships kept firing on the fleet"
	if reason == "":
		return
	raise(sim, rival, reason, day)


## The Hawks move for war, and the staff draft the war estimate.
func raise(sim: Simulation, rival: Rival, reason: String, day: float, requested := false,
		open := false) -> Motion:
	var motion := Motion.new()
	motion.open = open
	motion.rival = rival
	motion.reason = reason
	motion.requested = requested
	_estimate(sim, motion, day)
	motions.append(motion)
	sim.send_report(day, "WAR MOTION: %s The council votes on Day %d. You can shade the estimate or enter a dissent before then." % [
			motion.text(), roundi(motion.deadline)], "hos", true)
	return motion


## Whether the Admiral may ask the council to declare war on a rival now.
func can_ask_for_war(sim: Simulation, rival: Rival) -> bool:
	if rival.at_war or sim.government.ending or pending_armistice(rival):
		return false
	var last := last_motion(rival)
	return last == null or not last.is_open()


## The Admiral asks the council for war, and the staff draft the war estimate.
func ask_for_war(sim: Simulation, rival: Rival, reason: String, day := -1.0) -> Motion:
	day = sim.now if day < 0.0 else day
	if not can_ask_for_war(sim, rival):
		return null
	if sim.credibility:
		sim.credibility.asked_for_war(rival, day)
	return raise(sim, rival, reason, day, true)


## Whether the Admiral may ask the council for an armistice with a rival now.
func can_request_armistice(sim: Simulation, rival: Rival, day: float) -> bool:
	if not rival.at_war or sim.government.ending or day - rival.war_day < ARMISTICE_AFTER:
		return false
	if pending_armistice(rival) or sim.diplomacy and sim.diplomacy.ceasefire_with(rival):
		return false
	var last := last_motion(rival, true)
	return last == null or not last.is_open() and day - last.raised >= ARMISTICE_GAP


## The Admiral asks the council for an armistice; the staff draft the war estimate.
func request_armistice(sim: Simulation, rival: Rival, day: float) -> Motion:
	if not can_request_armistice(sim, rival, day):
		return null
	var motion := Motion.new()
	motion.rival = rival
	motion.armistice = true
	motion.war_days = roundi(day - rival.war_day)
	motion.reason = "to stop the fighting"
	_estimate(sim, motion, day)
	motions.append(motion)
	sim.send_report(day, "ARMISTICE REQUEST: %s The council votes on Day %d. You can shade the estimate before then." % [
			motion.text(), roundi(motion.deadline)], "cmd", false)
	return motion


## How the staff think the fleet would fare against a rival now.
func staff_outlook(sim: Simulation, rival: Rival, day: float) -> Outlook:
	var motion := Motion.new()
	motion.rival = rival
	_estimate(sim, motion, day)
	return motion.staff_outlook


func _estimate(sim: Simulation, motion: Motion, day: float) -> void:
	motion.raised = day
	motion.deadline = day + VOTE_DAYS
	motion.frigates = Mandate.frigates(sim)
	var rival := motion.rival
	var fleet := sim.intel.fleet_estimate(rival, roundi(day))
	motion.fleet_low = fleet.fleet_low
	motion.fleet_high = fleet.fleet_high
	motion.fleet_sure = fleet.fleet_sure
	# Unsure of the count, the staff plan for the worst.
	var count := float(fleet.fleet_high) if fleet.fleet_sure == Intel.Sure.LOW else (fleet.fleet_low + fleet.fleet_high) / 2.0
	var odds := motion.frigates / maxf(0.5, count)
	motion.staff_outlook = Outlook.CANNOT_WIN
	for outlook in range(Outlook.CAN_WIN, Outlook.CANNOT_WIN, -1):
		if odds >= ODDS_FOR[outlook]:
			motion.staff_outlook = outlook as Outlook
			break
	motion.outlook = motion.staff_outlook
	var losses := ceili(count * LOSS_RATE / maxf(odds, 0.5))
	motion.losses_low = mini(motion.frigates, maxi(0, losses - 1))
	motion.losses_high = mini(motion.frigates, losses + 1)


## Sends the estimate one step rosier or grimmer than the staff's, before the vote.
func shade(motion: Motion, change: int) -> void:
	if not motion.is_open():
		return
	motion.outlook = clampi(motion.outlook + change, maxi(Outlook.CANNOT_WIN, motion.staff_outlook - 1),
			mini(Outlook.CAN_WIN, motion.staff_outlook + 1)) as Outlook


## Enters or withdraws a dissent. It costs relationship with the Hawks when the vote is held.
func set_dissent(motion: Motion, dissent: bool) -> void:
	if motion.is_open():
		motion.dissent = dissent


## How a councillor leans: above zero votes for war.
func lean(sim: Simulation, motion: Motion, member: Councillor, day: float) -> float:
	var rival := motion.rival
	var result: float = FACTION_LEAN[member.faction]
	if member.faction == Councillor.Faction.INDUSTRIALISTS and day - rival.harassed_heard <= Economy.YEAR:
		result += SHIPPING_LEAN
	if member.faction == Councillor.Faction.HAWKS and wants_iridium(sim) and holds_belt(sim, rival):
		result += IRIDIUM_LEAN
	var assessment := sim.intel.latest_sent()
	var estimate := assessment.estimate_for(rival) if assessment else null
	if estimate:
		result += (estimate.level - Intel.Level.MODERATE) * THREAT_LEAN
	result += OUTLOOK_WEIGHT[motion.outlook]
	result += (sim.government.confidence - 50.0) / 50.0 * CONFIDENCE_LEAN
	result += sim.opinion.war_lean(sim)
	if motion.open:
		result += OpenWar.lean(sim, member)
	if motion.dissent:
		result -= DISSENT_TRUSTED if Government.backs_request(member) else DISSENT_OTHERS
	return result


## The council votes. A vote for war sets the rules of engagement to Engage.
func vote(sim: Simulation, motion: Motion, day: float) -> void:
	if not motion.is_open():
		return
	if motion.armistice:
		_vote_armistice(sim, motion, day)
		return
	var gov := sim.government
	var rival := motion.rival
	motion.voted = true
	motion.voted_day = day
	if motion.dissent:
		gov.factions_feel({Councillor.Faction.HAWKS: -DISSENT_COST})
	for member in gov.councillors:
		if lean(sim, motion, member, day) > 0.0:
			motion.yes += 1
		else:
			motion.no += 1
	var needed := RegimeRules.war_votes(gov.regime(), rival, day)
	motion.passed = motion.yes >= needed if needed > 0 else motion.yes > motion.no
	if motion.open:
		_tell_open_vote(sim, motion, needed, day)
		return
	var text := "COUNCIL: the vote on war against %s %s, %d votes to %d" % [rival.name,
			"passes" if motion.passed else "fails", maxi(motion.yes, motion.no), mini(motion.yes, motion.no)]
	if needed > 0 and not motion.passed and motion.yes > motion.no:
		text = "COUNCIL: the vote on war against %s fails: %d votes to %d, short of the %d that %s needs for a war on a rival that hasn't struck us" % [
				rival.name, motion.yes, motion.no, needed, gov.government_name()]
	if motion.dissent:
		text += ", over your dissent" if motion.passed else ", as you advised"
	if not motion.passed:
		sim.government.drift.voted_down(rival, day)
		sim.news.post(sim, "war_refused", rival)
	if motion.passed:
		sim.government.drift.shift(RegimeDrift.WAR, day, "went to war with %s" % rival.name)
		if motion.requested:
			gov.conduct.add(RegimeDrift.WAR, day, "asked for the war with %s" % rival.name, Conduct.wants_talks(sim, rival))
		sim.news.post(sim, "war", rival)
		Chronicle.note(sim, Chronicle.Kind.WAR, "The council voted for war with %s." % rival.name)
		var inquiry := RegimeRules.INQUIRY_CONFIDENCE[gov.regime()]
		if inquiry > 0.0:
			var provoked := RegimeRules.provoked(rival, day)
			gov.lose_confidence(sim, inquiry if provoked else 2.0 * inquiry)
			sim.send_report(day, ("INQUIRY: %s opens an inquiry into the war with %s%s. The Admiral must answer for "
					+ "every order that led to it.") % [gov.government_name().left(1).to_upper() + gov.government_name().substr(1),
					rival.name, "" if provoked else ", which it did not start"], "hos", false)
		rival.at_war = true
		rival.wars += 1
		rival.war_losses_from = rival.losses
		rival.war_day = day
		rival.rules = Rival.Rules.ENGAGE
		rival.rules_day = roundi(day)
		rival.stirred += 2.0 * Rivals.FIRED_ON
		gov.factions_feel(WAR_FEELINGS)
		var treaty := sim.diplomacy.treaty_with(rival) if sim.diplomacy else null
		if treaty:
			sim.diplomacy.end_treaty(sim, treaty, "War ends the treaty with %s" % rival.name)
		var armistice := armistice_with(rival)
		if armistice:
			armistice.ended = day
			armistice.why_ended = "The council declared war again."
		text += ". The council declares war. %s" % Rival.RULES_TIPS[Rival.Rules.ENGAGE]
	else:
		text += "."
	sim.send_report(day, text, "hos" if motion.passed else "cmd", true)


func _tell_open_vote(sim: Simulation, motion: Motion, needed: int, day: float) -> void:
	# The war may have ended, or its own side may have gone this far already.
	if not motion.rival.at_war or motion.rival.open_war:
		motion.passed = false
		sim.add_log(day, "COUNCIL: the motion for open war with %s is dropped." % motion.rival.name, "cmd")
		return
	var text := "COUNCIL: the vote on open war with %s %s, %d votes to %d" % [motion.rival.name, "passes" if motion.passed else "fails",
			maxi(motion.yes, motion.no), mini(motion.yes, motion.no)]
	if needed > 0 and not motion.passed and motion.yes > motion.no:
		text = "COUNCIL: the vote on open war with %s fails: %d votes to %d, short of the %d it needs" % [motion.rival.name, motion.yes, motion.no, needed]
	if motion.dissent:
		text += ", over your dissent" if motion.passed else ", as you advised"
	if motion.passed:
		sim.open_war.voted(sim, motion, day)
	sim.send_report(day, text + "." + (" " + Rival.RULES_TIPS[Rival.Rules.WAR] if motion.passed else ""), "hos" if motion.passed else "cmd", true)


## How a councillor leans on the Admiral's request for an armistice: above zero votes yes.
func armistice_lean(sim: Simulation, motion: Motion, member: Councillor, day: float) -> float:
	var rival := motion.rival
	var result: float = ARMISTICE_LEAN[member.faction][standing(sim, rival, day)]
	if member.faction == Councillor.Faction.INDUSTRIALISTS and day - rival.harassed_heard <= Economy.YEAR:
		result += ARMISTICE_SHIPPING
	result -= OUTLOOK_WEIGHT[motion.outlook] * ARMISTICE_OUTLOOK
	result -= sim.opinion.war_lean(sim)
	if Government.backs_request(member):
		result += ARMISTICE_TRUSTED
	return result


# The war motion that started the war with a rival now.
func _war_motion(rival: Rival) -> Motion:
	for i in range(motions.size() - 1, -1, -1):
		var motion := motions[i]
		if motion.rival == rival and not motion.armistice and not motion.open and motion.passed:
			return motion
	return null


func _vote_armistice(sim: Simulation, motion: Motion, day: float) -> void:
	var gov := sim.government
	var rival := motion.rival
	motion.voted = true
	motion.voted_day = day
	var stand := standing(sim, rival, day)
	# The asking alone moves the factions, whatever the vote.
	var hawks := ARMISTICE_HAWKS[stand]
	var doves := ARMISTICE_DOVES[stand]
	var war_motion := _war_motion(rival)
	if war_motion and war_motion.dissent:
		hawks += TOLD_YOU_SO
	if war_motion and war_motion.shaded() > 0:
		doves -= CHANGE_OF_HEART
	gov.factions_feel({Councillor.Faction.HAWKS: -hawks, Councillor.Faction.DOVES: doves})
	for member in gov.councillors:
		if armistice_lean(sim, motion, member, day) > 0.0:
			motion.yes += 1
		else:
			motion.no += 1
	motion.passed = motion.yes > motion.no
	var text := "COUNCIL: with the fleet %s in the war, your request for an armistice with %s %s, %d votes to %d." % [
			STANDING_NAMES[stand], rival.name, "passes" if motion.passed else "fails",
			maxi(motion.yes, motion.no), mini(motion.yes, motion.no)]
	if motion.passed:
		var armistice := Armistice.new()
		armistice.rival = rival
		armistice.motion = motion
		armistice.standing = stand
		armistice.deadline = day + TRUCE_DAYS
		armistices.append(armistice)
		text += " Send any frigate to a system next to %s's space to carry it under a flag of truce, by Day %d." % [
				rival.name, roundi(armistice.deadline)]
	sim.send_report(day, text, "cmd", true)


# Waiting for a frigate at the border to carry the request. The rival answers at once.
func _carry_truce(sim: Simulation, armistice: Armistice, day: int) -> void:
	var rival := armistice.rival
	if day > armistice.deadline or not rival.at_war:
		armistice.lapsed = true
		sim.send_report(day, "ARMISTICE: no frigate carried the council's request to %s by Day %d, and it lapses." % [
				rival.name, roundi(armistice.deadline)], "cmd", false)
		return
	for ship in sim.ships:
		if ship.role != "frigate" or not ship.alive or ship.laid_up:
			continue
		var star := sim.economy.system_of(ship, day)
		if star < 0 or star == 0 or rival.reach[star] != 1:
			continue
		armistice.ship_name = ship.name
		armistice.star = star
		armistice.answered = day
		if sim.credibility:
			sim.credibility.armistice_asked(sim, rival, armistice.standing == Standing.AHEAD, day)
		var years := (day - rival.war_day) / Economy.YEAR
		var chance := (ACCEPT_BASE + ACCEPT_EDGE * Diplomacy.war_edge(sim, rival, day) + ACCEPT_YEARLY * years) \
				* rival.trust_factor()
		if rival.intention == Rival.Intention.HOSTILE:
			chance *= ACCEPT_HOSTILE
		if sim.landings.would_give_back(sim, rival):
			chance *= Landings.GIVE_BACK_CHANCE
		var delay := sim.courier_delay(star, 0.0)
		if _rng.next() < clampf(chance, 0.05, 0.95):
			armistice.signed = day
			rival.set_step(mini(rival.step, Rival.Step.SHADOWING), day)
			sim.rivals.cease_fire(sim, rival, day)
			var report := sim.send_report(day + delay, ("ARMISTICE: %s accepts the armistice %s carried under a flag of truce "
					+ "to %s on Day %d. The fighting stops; claims, colonies and trade stay as they are.") % [
					_capitalized(rival.name), ship.name, sim.stars[star].full_name(), day], "rep", true)
			report.then(_heard_armistice.bind(sim, armistice))
		else:
			armistice.refused = true
			var report := sim.send_report(day + delay, "ARMISTICE: %s refuses the armistice %s carried to %s on Day %d. The war goes on." % [
					_capitalized(rival.name), ship.name, sim.stars[star].full_name(), day], "hos", true)
			report.then(sim.government.heard_feelings.bind({Councillor.Faction.HAWKS: -REFUSED_COST}))
		return


func _heard_armistice(sim: Simulation, armistice: Armistice) -> void:
	var rival := armistice.rival
	armistice.heard = sim.now
	armistice.next_trust = sim.now + Economy.YEAR
	if armistice.ended >= 0.0:
		return
	rival.at_war = false
	rival.war_ended = sim.now
	rival.rules = Rival.Rules.DEFEND
	rival.rules_day = roundi(sim.now)
	sim.government.drift.shift(RegimeDrift.ARMISTICE, sim.now, "made an armistice with %s" % rival.name)
	sim.government.conduct.add(RegimeDrift.ARMISTICE, sim.now, "made an armistice with %s" % rival.name)
	sim.news.post(sim, "armistice", rival)
	Chronicle.note(sim, Chronicle.Kind.WAR, "The war with %s ended in an armistice." % rival.name)
	sim.add_log(sim.now, "COUNCIL: the war with %s ends in an armistice. %s" % [rival.name,
			Rival.RULES_TIPS[Rival.Rules.DEFEND]], "cmd")


## A fight with a rival under an armistice: in its first year it ends the armistice, and the
## war resumes without a vote.
func clashed(sim: Simulation, rival: Rival, day: int, star: int) -> void:
	var armistice := armistice_with(rival)
	if armistice == null or day - armistice.signed >= FRAGILE_DAYS:
		return
	armistice.ended = day
	armistice.why_ended = "A clash at %s on Day %d broke it." % [sim.stars[star].full_name(), day]
	armistice.resumed = true
	Chronicle.note(sim, Chronicle.Kind.WAR, "The armistice with %s broke, and the war went on." % rival.name)
	rival.at_war = true
	rival.war_day = day
	rival.war_losses_from = rival.losses
	rival.rules = Rival.Rules.ENGAGE
	rival.rules_day = day
	sim.send_report(day + sim.courier_delay(star, 0.0), "ARMISTICE BROKEN: a clash with %s at %s on Day %d ends the armistice, and the war resumes. %s" % [
			rival.name, sim.stars[star].full_name(), day, Rival.RULES_TIPS[Rival.Rules.ENGAGE]], "hos", true)


## A treaty with a rival takes the place of an armistice.
func end_armistice(rival: Rival, day: float, why: String) -> void:
	var armistice := armistice_with(rival)
	if armistice:
		armistice.ended = day
		armistice.why_ended = why


static func _capitalized(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


## At the review ending on a day, the council judges each war it voted for: how it went, a
## dissent that proved right, and a shaded estimate the war proved wrong.
func judge(sim: Simulation, review: Review, day: int) -> void:
	_excused.clear()
	for motion in motions:
		if not motion.passed or motion.voted_day >= day or motion.armistice:
			continue
		var rival := motion.rival
		var since := maxf(motion.voted_day, day - Economy.YEAR)
		# Only the war this vote started, and only the years it lasted.
		if motions.any(func(m: Motion) -> bool:
				return m.rival == rival and m.passed and m.voted_day > motion.voted_day and m.voted_day < day):
			continue
		if not rival.at_war and rival.war_ended <= since:
			continue
		var lost := sim.combat.frigates_lost_to(rival.id, since, day)
		var sunk := sunk_heard(rival, since, day)
		var badly := lost >= BADLY_LOSSES and lost > sunk
		var well := sunk >= BADLY_LOSSES and sunk > lost
		if lost + sunk > 0:
			review.notes.append("The war against %s: %d frigate%s lost, %d of its warships destroyed" % [
					rival.name, lost, "" if lost == 1 else "s", sunk])
		if badly and motion.dissent:
			_excused[rival.id] = true
		if motion.judged or motion.shaded() == 0:
			continue
		if motion.shaded() > 0 and badly:
			motion.judged = true
			if _rng.next() < FOUND_OUT_CHANCE:
				motion.found_out = true
				review.add_dove_note("Sent the council a rosier war estimate for %s than the staff's" % rival.name,
						-SHADING_POINTS)
		elif motion.shaded() < 0 and well:
			motion.judged = true
			if _rng.next() < FOUND_OUT_CHANCE:
				motion.found_out = true
				review.add_hawk_note("Sent the council a grimmer war estimate for %s than the staff's" % rival.name,
						-SHADING_POINTS)
	_judge_armistices(sim, review, day)


# A grimmer estimate is found out when the fleet was ahead as the armistice was signed; a rosier
# one, when the war resumes and goes badly.
func _judge_armistices(sim: Simulation, review: Review, day: int) -> void:
	for armistice in armistices:
		var motion := armistice.motion
		if armistice.judged or armistice.heard < 0.0 or armistice.heard >= day or motion.shaded() == 0:
			continue
		var rival := armistice.rival
		if motion.shaded() < 0:
			armistice.judged = true
			if armistice.standing == Standing.AHEAD and _rng.next() < FOUND_OUT_CHANCE:
				motion.found_out = true
				review.add_hawk_note("Sent the council a grimmer estimate to win an armistice with %s" % rival.name,
						-SHADING_POINTS)
		elif armistice.resumed:
			var lost := sim.combat.frigates_lost_to(rival.id, armistice.ended, day)
			var sunk := sunk_heard(rival, armistice.ended, day)
			if lost >= BADLY_LOSSES and lost > sunk:
				armistice.judged = true
				if _rng.next() < FOUND_OUT_CHANCE:
					motion.found_out = true
					review.add_dove_note("Sent the council a rosier estimate with the armistice for %s, and the war resumed badly"
							% rival.name, -SHADING_POINTS)


## Rivals whose losses count half at the review just judged: wars the Admiral dissented from,
## which went the way the Admiral warned.
func excused() -> Array[int]:
	var result: Array[int] = []
	for id: int in _excused:
		result.append(id)
	return result
