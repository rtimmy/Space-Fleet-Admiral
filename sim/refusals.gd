class_name Refusals
extends RefCounted
## Orders the Admiral won't carry out. Only orders about force or talks can be refused, and only
## soon after they are given. The council votes on whether to stand behind the Admiral: if it
## does, the order is withdrawn; if not, it has failed. Either way the state moves away from it.

## An order to open a treaty comes only once the talks have begun, so it can't be refused.
const KINDS: Array[Mandate.Kind] = [
	Mandate.Kind.RETAKE, Mandate.Kind.SHOW_FLAG, Mandate.Kind.FRONTIER, Mandate.Kind.RED_LINE, Mandate.Kind.BASING,
	Mandate.Kind.CONTACT, Mandate.Kind.UPRISING, Mandate.Kind.LOST_COLONY,
	Mandate.Kind.TAKE_COLONY,
]
## Days after an order is given in which it can be refused, and between two refusals.
const DAYS := 60.0
const GAP := 365.0
## The council doesn't ask for the same kind of thing again for this long.
const REST := 730.0
## Refusals this recent make the council less patient.
const RECENT := 1095.0

const OWN_LEAN := -0.8
const OTHER_LEAN := 0.8
const INDUSTRIALIST_LEAN := -0.3
const LIKING_LEAN := 0.3
const CONFIDENCE_LEAN := 0.3
const REPEAT_LEAN := -0.3

## Not backed and backed: what the faction that gave the order and the one opposed to it feel.
const GIVER_FEELS: Array[float] = [-8.0, -4.0]
const OTHER_FEELS: Array[float] = [4.0, 2.0]
const CONFIDENCE := 4.0
const DRIFT := 3.0


class Refusal:
	extends RefCounted
	var day := 0.0
	var kind := Mandate.Kind.SHOW_FLAG
	var backed := false


var list: Array[Refusal] = []
## The current Admiral's refusals are those from this one on.
var since := 0


## Whether an order is of a kind that can be refused, and new enough.
static func is_open_to(sim: Simulation, mandate: Mandate) -> bool:
	return (mandate.kind in KINDS and mandate.state == Mandate.State.OPEN and sim.now - mandate.issued <= DAYS
			and sim.government.mandates.has(mandate) and sim.government.ending == "")


## Why it can't be refused now all the same, or "".
func bar(sim: Simulation, mandate: Mandate) -> String:
	if list.size() > since and sim.now - list[-1].day < GAP:
		return "You refused an order less than a year ago. You can refuse another from Day %d." % ceili(list[-1].day + GAP)
	var begun := false
	match mandate.kind:
		Mandate.Kind.RED_LINE:
			begun = sim.credibility.line_at(mandate.star) != null
		Mandate.Kind.BASING:
			begun = sim.economy.shipyards.has(mandate.star)
		Mandate.Kind.RETAKE, Mandate.Kind.TAKE_COLONY:
			begun = sim.ships.any(func(s: Ship) -> bool: return not s.gone and s.ordered_retaking == mandate.star)
		Mandate.Kind.CONTACT:
			var envoy := sim.diplomacy.active_envoy()
			begun = envoy != null and envoy.stage != Diplomacy.Stage.WAITING
		Mandate.Kind.LOST_COLONY:
			begun = sim.lost_colonies.has_begun(sim, mandate)
	return "You have already begun to carry it out." if begun else ""


func can_refuse(sim: Simulation, mandate: Mandate) -> bool:
	return is_open_to(sim, mandate) and bar(sim, mandate) == ""


## Whether the council leaves a kind of order alone for now, after one was refused.
func rests(kind: Mandate.Kind, day: float) -> bool:
	return list.any(func(r: Refusal) -> bool: return r.kind == kind and day - r.day < REST)


## How a councillor leans: above zero they stand behind the Admiral.
func lean(sim: Simulation, mandate: Mandate, member: Councillor) -> float:
	var result := OTHER_LEAN
	if member.faction == mandate.sponsor():
		result = OWN_LEAN
	elif member.faction == Councillor.Faction.INDUSTRIALISTS:
		result = INDUSTRIALIST_LEAN
	if member.band() >= 3:
		result += LIKING_LEAN
	elif member.band() <= 1:
		result -= LIKING_LEAN
	result += (sim.government.confidence - 50.0) / 50.0 * CONFIDENCE_LEAN
	for refusal in list.slice(since):
		if sim.now - refusal.day < RECENT:
			result += REPEAT_LEAN
	return result + sim.weariness.refusal_lean(sim, mandate)


## Who would stand behind the Admiral, in council order.
func votes(sim: Simulation, mandate: Mandate) -> Array[bool]:
	var result: Array[bool] = []
	for member in sim.government.councillors:
		result.append(lean(sim, mandate, member) > 0.0)
	return result


static func is_backed(cast: Array[bool]) -> bool:
	return cast.count(true) * 2 > cast.size()


func refuse(sim: Simulation, mandate: Mandate) -> void:
	if not can_refuse(sim, mandate):
		return
	var gov := sim.government
	var cast := votes(sim, mandate)
	var refusal := Refusal.new()
	refusal.day = sim.now
	refusal.kind = mandate.kind
	refusal.backed = is_backed(cast)
	list.append(refusal)
	mandate.refused = true
	var hawkish := mandate.sponsor() == Councillor.Faction.HAWKS
	gov.factions_feel({mandate.sponsor(): GIVER_FEELS[int(refusal.backed)],
			(Councillor.Faction.DOVES if hawkish else Councillor.Faction.HAWKS): OTHER_FEELS[int(refusal.backed)]})
	gov.drift.shift(DRIFT if hawkish else -DRIFT, sim.now, "refused a %s order" % ("Hawk" if hawkish else "Dove"))
	var yes := cast.count(true)
	var text := "REFUSED: you won't carry out the order “%s”. The council " % mandate.describe(sim)
	if refusal.backed:
		gov.mandates.erase(mandate)
		sim.send_report(sim.now, text + "stands behind you, %d votes to %d, and withdraws it." % [yes, cast.size() - yes], "cmd", false)
		return
	mandate.state = Mandate.State.FAILED
	mandate.settled = sim.now
	sim.send_report(sim.now, text + "votes against you, %d to %d. The mandate has failed." % [cast.size() - yes, yes], "hos", false)
	gov.lose_confidence(sim, sim.weariness.refusal_confidence(sim, mandate))


## A new Admiral answers only for their own refusals.
func start_afresh() -> void:
	since = list.size()
