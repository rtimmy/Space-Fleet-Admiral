class_name Blockades
extends RefCounted
## What a rival does about a colony it demanded and was refused: its warships cut the colony
## off, and take it if the fleet doesn't drive them away in time.

enum Outcome { NONE, BROKEN, SEIZED, LIFTED }

## The chance a rival means what its ultimatum said, by intention: the rest are bluffing. It
## is less sure of itself against an Admiral it believes.
const MEANS_IT := {Rival.Intention.HOSTILE: 0.95, Rival.Intention.EXPANSIONIST: 0.8}
const BELIEVED := 50.0
const BELIEVED_DOUBT := 0.25
## The warships it sends: at least and at most this many, keeping this share of its fleet home.
const LEAST_SHIPS := 2
const MOST_SHIPS := 3
const HOME_SHARE := 0.3
## Days the fleet has to relieve a colony, by its stage, on top of the courier's time there and back.
const RELIEF_DAYS: Array[float] = [90.0, 120.0, 180.0]
const UNREST_PER_DAY := 5.0 / 30.0

## What each outcome does to Confidence, the review and the factions.
const BROKEN_CONFIDENCE := 4.0
const BROKEN_REVIEW := 6.0
const BROKEN_FEELINGS := {Councillor.Faction.HAWKS: 5.0, Councillor.Faction.INDUSTRIALISTS: 4.0}
## A colony taken: without a fight, and after frigates fought for it.
const LOST_CONFIDENCE: Array[float] = [10.0, 4.0]
const LOST_REVIEW: Array[float] = [-12.0, -5.0]
const LOST_HAWKS: Array[float] = [-10.0, -2.0]
const LOST_DOVES := -2.0
## The Industrialists mind the stopped trade: at the news, and each month after, up to a limit.
const NEWS_INDUSTRIALISTS := -2.0
const MONTH_INDUSTRIALISTS := -1.0
const MONTHS_COUNTED := 4


class Blockade:
	var rival: Rival
	var star: int
	var colony_name := ""
	var warships := 0
	## The day its warships arrive, and the day the colony falls.
	var begins := 0.0
	var falls := 0.0
	## When the warships were due home as sent: a recall changes it.
	var trip := 0.0
	var begun := false
	## Frigates have fought these warships at the colony.
	var fought := false
	var outcome := Outcome.NONE
	var ended := -1.0
	## When headquarters heard that it began, and that it ended; -1 if it hasn't.
	var heard := -1.0
	var ended_heard := -1.0
	var months := 0

	func is_active() -> bool:
		return outcome == Outcome.NONE

	func is_known() -> bool:
		return heard >= 0.0 and ended_heard < 0.0


## Every blockade a rival set out on, newest last.
var list: Array[Blockade] = []
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 67 + 41)


## The blockade that has a system cut off now, or null.
func at(star: int) -> Blockade:
	for blockade in list:
		if blockade.star == star and blockade.begun and (blockade.is_active()
				or blockade.outcome == Outcome.SEIZED and blockade.ended_heard < 0.0):
			return blockade
	return null


## The blockade of a system headquarters knows about, or null.
func known_at(star: int) -> Blockade:
	for blockade in list:
		if blockade.star == star and blockade.is_known():
			return blockade
	return null


## The blockade a rival is on its way to or keeping up, or null.
func of(rival: Rival) -> Blockade:
	for blockade in list:
		if blockade.rival == rival and blockade.is_active():
			return blockade
	return null


## The chance a rival carries out its threat to take a colony.
static func chance(rival: Rival) -> float:
	var usual: float = MEANS_IT.get(rival.intention, 0.0)
	return maxf(0.0, usual - (BELIEVED_DOUBT if rival.credibility >= BELIEVED else 0.0))


## A rival that demands a colony makes up its mind: it means it, or is bluffing.
func make_up_mind(ultimatum: Rivals.Ultimatum) -> void:
	ultimatum.threat = Rivals.Threat.MEANT if _rng.next() < chance(ultimatum.rival) else Rivals.Threat.BLUFF


## The Admiral refused to hand a colony over.
func refused(ultimatum: Rivals.Ultimatum) -> void:
	# In a game saved before rivals decided this when they issued it, it is still open.
	if ultimatum.threat == Rivals.Threat.UNDECIDED:
		make_up_mind(ultimatum)
	ultimatum.rival.blockade_star = ultimatum.star if ultimatum.threat == Rivals.Threat.MEANT else -1


# ---------- What a rival does ----------

## Sends a rival's warships to blockade the colony it was refused, if it can and dares to.
func sail(sim: Simulation, rival: Rival, day: int) -> bool:
	var star := rival.blockade_star
	if star < 0 or rival.step < Rival.Step.CLASHES or not rival.shadow.is_home(day):
		return false
	if sim.overtures.is_tiring(rival) and not rival.open_war:
		return false
	var colony := sim.economy.colony_at(star)
	if colony == null or day - rival.refused_day > Rivals.REFUSED_DAYS:
		rival.blockade_star = -1
		return false
	if not _free_to_act(sim, rival, day) or colony.stage >= Colony.Stage.CORE_WORLD:
		return false
	if at(star) or not sim.rivals._can_sail(sim, rival, star) or sim.rivals._deterred(sim, rival, star):
		return false
	var spare := rival.free_warships() - ceili(rival.warships * HOME_SHARE * rival.trait_of("home_guard"))
	var going := mini(MOST_SHIPS, spare)
	if going < LEAST_SHIPS or sim.watch.frigates(star) >= going:
		return false
	launch(sim, rival, colony, going, day)
	rival.blockade_star = -1
	return true


## Its warships set out to cut a colony off.
func launch(sim: Simulation, rival: Rival, colony: Colony, going: int, day: int) -> void:
	var star := colony.star.id
	var detachment := rival.shadow
	detachment.mission = Rival.Mission.BLOCKADE
	detachment.count = going
	detachment.hulls.assign(range(going).map(func(_i: int) -> float: return Battle.FRIGATE_HULL))
	detachment.stopped.clear()
	detachment.raided = false
	detachment.answering = -1
	var courier := sim.courier_delay(star, 0.0)
	var held := RELIEF_DAYS[colony.stage] + 2.0 * courier
	# They stay until the news that the colony fell has reached Sol, when it changes hands.
	sim.rivals._dispatch(sim, detachment, day, star, held + courier + 2.0)
	var blockade := Blockade.new()
	blockade.rival = rival
	blockade.star = star
	blockade.colony_name = colony.name
	blockade.warships = going
	blockade.begins = day + (sim.find_route(rival.home, star).size() - 1) * Simulation.JUMP_DAYS
	blockade.falls = ceilf(blockade.begins + held)
	blockade.trip = detachment.home_by
	list.append(blockade)


func _free_to_act(sim: Simulation, rival: Rival, day: int) -> bool:
	if day < rival.content_until:
		return false
	if sim.diplomacy and (sim.diplomacy.treaty_with(rival) or sim.diplomacy.ceasefire_with(rival)):
		return false
	return sim.war == null or sim.war.armistice_with(rival) == null


## Its warships are at the colony: they cut it off, and fire on any frigates that come.
func on_station(sim: Simulation, detachment: Rival.Detachment, star: int, day: int) -> void:
	var blockade := of(detachment.rival)
	if blockade == null or blockade.star != star:
		return
	if not blockade.begun:
		_begin(sim, blockade, detachment, day)
	if day - detachment.fought < Rivals.REGROUP_DAYS:
		return
	var frigates := sim.rivals._frigates_in(sim, star, day)
	if frigates.is_empty():
		return
	blockade.fought = true
	var battle := sim.rivals.fight(sim, detachment, frigates, day, Battle.Cause.THEY_FIRED, true)
	if sim.credibility:
		sim.credibility.clashed(sim, detachment.rival, battle.is_won(), day)


func _begin(sim: Simulation, blockade: Blockade, detachment: Rival.Detachment, day: int) -> void:
	blockade.begun = true
	detachment.identified = true
	detachment.seen_star = blockade.star
	detachment.seen_day = day
	detachment.seen_trip = detachment.home_by
	var star := sim.stars[blockade.star]
	var report := sim.send_report(day + sim.courier_delay(star.id, 0.0), ("BLOCKADE: %s cut off %s on Day %d. No cargo transport "
			+ "gets in or out. Your staff expect the colony to fall on Day %d unless frigates drive them away.") % [
			detachment.what(), blockade.colony_name, day, roundi(blockade.falls)], "hos", true)
	Rivals._mark_sighting(report, detachment, star.id, day)
	report.effect = Simulation.Effect.RIVAL_BLOCKADE


func run_day(sim: Simulation, day: int) -> void:
	for blockade in list:
		if blockade.is_known() and blockade.months < MONTHS_COUNTED and day >= blockade.heard + 30.0 * (blockade.months + 1):
			blockade.months += 1
			sim.government.factions_feel({Councillor.Faction.INDUSTRIALISTS: MONTH_INDUSTRIALISTS})
		if not blockade.is_active():
			continue
		var detachment := blockade.rival.shadow
		var gone := detachment.hulls.is_empty() or detachment.home_by != blockade.trip
		var colony := sim.economy.colony_at(blockade.star)
		if colony == null:
			_end(blockade, Outcome.LIFTED, day)
			blockade.ended_heard = day
			sim.rivals._recall(sim, detachment, day)
		elif gone:
			_end(blockade, Outcome.BROKEN if detachment.fought == day else Outcome.LIFTED, day)
			if blockade.begun:
				_report_end(sim, blockade, day)
			if blockade.outcome == Outcome.BROKEN:
				if blockade.begun:
					sim.separatism.blockade_broken(sim, blockade.star)
				blockade.rival.set_step(mini(blockade.rival.step, Rival.Step.CLAIMS), day)
		elif blockade.begun and day >= blockade.falls:
			_end(blockade, Outcome.SEIZED, day)
			_report_end(sim, blockade, day)
		elif blockade.begun:
			_stop_work(sim, blockade.star, day)
			colony.attacked = day


static func _end(blockade: Blockade, outcome: Outcome, day: int) -> void:
	blockade.outcome = outcome
	blockade.ended = day


# Nothing is built or repaired in a shipyard while its colony is cut off.
static func _stop_work(sim: Simulation, star: int, day: int) -> void:
	var yard: Economy.Shipyard = sim.economy.shipyards.get(star)
	if yard == null:
		return
	if not yard.is_ready(day):
		yard.unheard += 1
	yard.closed_until = maxi(yard.closed_until, day + 1)
	for order in sim.economy.construction:
		if order.yard == star:
			order.unheard += 1


# ---------- What headquarters hears ----------

func _report_end(sim: Simulation, blockade: Blockade, day: int) -> void:
	var who := blockade.rival.name
	var text := ""
	match blockade.outcome:
		Outcome.BROKEN:
			text = "BLOCKADE BROKEN: the fleet drove the warships of %s away from %s on Day %d. The colony is saved." % [
					who, blockade.colony_name, day]
		Outcome.SEIZED:
			text = "COLONY LOST: %s took %s on Day %d%s. Its settlers live under occupation. You can ask the council for leave to retake it." % [who, blockade.colony_name, day,
					", though the fleet fought for it" if blockade.fought else ". No frigate fought for it"]
		_:
			text = "The warships of %s have left %s, and the blockade is over." % [who, blockade.colony_name]
	var report := sim.send_report(day + sim.courier_delay(blockade.star, 0.0), text,
			"hos" if blockade.outcome == Outcome.SEIZED else "rep", true)
	report.then(heard_end.bind(sim, blockade))


## News of a blockade reached headquarters.
func heard_start(sim: Simulation, rival: Rival, star: int, day: float) -> void:
	for blockade in list:
		if blockade.rival == rival and blockade.star == star and blockade.begun and blockade.heard < 0.0:
			blockade.heard = day
	if sim.credibility:
		sim.credibility.heard_of(sim, rival, Credibility.Kind.RAID, star, day)
	rival.clashed_heard = day
	rival.raided_heard = day
	rival.blockaded_heard = day
	# Stopped trade weighs on the Industrialists as harassed shipping does.
	rival.harassed_heard = day
	sim.government.factions_feel({Councillor.Faction.INDUSTRIALISTS: NEWS_INDUSTRIALISTS})
	if rival.rules == Rival.Rules.HOLD_FIRE:
		sim.rivals.motion(sim, rival, Rival.Rules.DEFEND, Councillor.Faction.HAWKS,
				"after its warships blockaded a colony the fleet was not allowed to defend", roundi(day))


## News that a blockade ended reached headquarters. A colony that fell changes hands now.
func heard_end(sim: Simulation, blockade: Blockade) -> void:
	var day := sim.now
	var gov := sim.government
	var rival := blockade.rival
	blockade.ended_heard = day
	_hear_of_work(sim, blockade.star)
	if blockade.outcome == Outcome.BROKEN:
		gov.confidence = minf(100.0, gov.confidence + BROKEN_CONFIDENCE)
		gov.factions_feel(BROKEN_FEELINGS)
		gov.add_rival_note("Broke %s's blockade of %s" % [rival.name, blockade.colony_name], BROKEN_REVIEW)
	elif blockade.outcome == Outcome.SEIZED and sim.economy.colony_at(blockade.star):
		var how := int(blockade.fought)
		var colony := sim.rivals.cede(sim, rival, blockade.star)
		if sim.retaking:
			sim.retaking.seized(sim, rival, colony, day)
		gov.factions_feel({Councillor.Faction.HAWKS: LOST_HAWKS[how], Councillor.Faction.DOVES: LOST_DOVES,
				Councillor.Faction.INDUSTRIALISTS: Rivals.HAND_OVER_TRADE[colony.stage]})
		gov.lose_confidence(sim, LOST_CONFIDENCE[how])
		gov.add_rival_note("Lost %s to %s%s" % [colony.name, rival.name,
				" after fighting for it" if blockade.fought else " without a fight"], LOST_REVIEW[how])
		if sim.credibility and not blockade.fought:
			sim.credibility.gave_in(sim, rival, day, "let it take a colony without a fight")
		sim.intel.note(rival, day, roundi(blockade.ended), Rival.Step.CLASHES, 0, "blockade", blockade.star)


# Headquarters learns how much building time the shipyard lost.
static func _hear_of_work(sim: Simulation, star: int) -> void:
	var yard: Economy.Shipyard = sim.economy.shipyards.get(star)
	if yard == null:
		return
	yard.known_closed_until = maxi(yard.known_closed_until, yard.closed_until)
	yard.ready_day += yard.unheard
	yard.unheard = 0
	for order in sim.economy.construction:
		if order.yard == star:
			order.ready_day += order.unheard
			order.days += order.unheard
			order.unheard = 0
