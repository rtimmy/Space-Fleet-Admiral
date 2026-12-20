class_name War
extends RefCounted
## Votes for war. The Hawks move for war against a rival when they have a reason; the staff
## draft a war estimate (can the fleet win, at what cost) that the Admiral may shade, and the
## Admiral may enter a dissent. Then the council votes. Open war isn't built yet: a vote for
## war sets the rules of engagement to Engage, and the council judges how it went at the
## review.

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
## A hostile rival, or one whose ultimatum was refused this year, wants something it can't be given.
const DEMAND_RESOLVE := 0.3

## A council motion for war against a rival.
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


func _init(sim: Simulation) -> void:
	_rng = SimRng.new(sim.seed_value * 31 + 11)


func open_motions() -> Array[Motion]:
	return motions.filter(func(m: Motion) -> bool: return m.is_open())


func last_motion(rival: Rival) -> Motion:
	for i in range(motions.size() - 1, -1, -1):
		if motions[i].rival == rival:
			return motions[i]
	return null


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
	result -= sunk_heard(rival, day - Economy.YEAR, day) * VICTORY_RESOLVE
	if rival.intention == Rival.Intention.HOSTILE or day - rival.refused_day <= Economy.YEAR:
		result -= DEMAND_RESOLVE
	return result


# Each quarter of a war half a year old, the council may vote to sue for peace.
func _consider_peace(sim: Simulation, rival: Rival, day: int) -> void:
	if not rival.at_war or sim.government.ending or day - rival.war_day < PEACE_AFTER:
		return
	if day - _last_peace.get(rival.id, -INF) < PEACE_GAP:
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
	var since := maxf(day - REASON_DAYS, last.raised if last else -INF)
	var reason := ""
	var sunk := sim.combat.frigates_lost_to(rival.id, since, day)
	if rival.envoy_killed_heard > since:
		reason = "after its warships killed the council's envoy"
	elif sunk > 0:
		reason = "after its warships sank %d of the fleet's frigates" % sunk
	elif rival.raided_heard > since:
		reason = "after its warships raided one of our colonies"
	elif rival.refused_day > since and rival.clashed_heard > since:
		reason = "after you refused its ultimatum and its warships kept firing on the fleet"
	if reason == "":
		return
	raise(sim, rival, reason, day)


## The Hawks move for war, and the staff draft the war estimate.
func raise(sim: Simulation, rival: Rival, reason: String, day: float) -> Motion:
	var motion := Motion.new()
	motion.rival = rival
	motion.reason = reason
	motion.raised = day
	motion.deadline = day + VOTE_DAYS
	motion.frigates = Mandate.frigates(sim)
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
	motions.append(motion)
	sim.send_report(day, "WAR MOTION: %s The council votes on Day %d. You can shade the estimate or enter a dissent before then." % [
			motion.text(), roundi(motion.deadline)], "hos", true)
	return motion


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
	var assessment := sim.intel.latest_sent()
	var estimate := assessment.estimate_for(rival) if assessment else null
	if estimate:
		result += (estimate.level - Intel.Level.MODERATE) * THREAT_LEAN
	result += OUTLOOK_WEIGHT[motion.outlook]
	result += (sim.government.confidence - 50.0) / 50.0 * CONFIDENCE_LEAN
	if motion.dissent:
		result -= DISSENT_TRUSTED if Government.backs_request(member) else DISSENT_OTHERS
	return result


## The council votes. A vote for war sets the rules of engagement to Engage.
func vote(sim: Simulation, motion: Motion, day: float) -> void:
	if not motion.is_open():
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
	motion.passed = motion.yes > motion.no
	var text := "COUNCIL: the vote on war against %s %s, %d votes to %d" % [rival.name,
			"passes" if motion.passed else "fails", maxi(motion.yes, motion.no), mini(motion.yes, motion.no)]
	if motion.dissent:
		text += ", over your dissent" if motion.passed else ", as you advised"
	if motion.passed:
		rival.at_war = true
		rival.war_losses_from = rival.losses
		rival.war_day = day
		rival.rules = Rival.Rules.ENGAGE
		rival.rules_day = roundi(day)
		rival.stirred += 2.0 * Rivals.FIRED_ON
		gov.factions_feel(WAR_FEELINGS)
		var treaty := sim.diplomacy.treaty_with(rival) if sim.diplomacy else null
		if treaty:
			sim.diplomacy.end_treaty(sim, treaty, "War ends the treaty with %s" % rival.name)
		text += ". The council declares war. %s" % Rival.RULES_TIPS[Rival.Rules.ENGAGE]
	else:
		text += "."
	sim.send_report(day, text, "hos" if motion.passed else "cmd", true)


## At the review ending on a day, the council judges each war it voted for: how it went, a
## dissent that proved right, and a shaded estimate the war proved wrong.
func judge(sim: Simulation, review: Review, day: int) -> void:
	_excused.clear()
	for motion in motions:
		if not motion.passed or motion.voted_day >= day:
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
			review.notes.append("The war against %s: %d frigate%s lost, %d of its warships sunk" % [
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


## Rivals whose losses count half at the review just judged: wars the Admiral dissented from,
## which went the way the Admiral warned.
func excused() -> Array[int]:
	var result: Array[int] = []
	for id: int in _excused:
		result.append(id)
	return result
