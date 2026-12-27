class_name Conduct
extends RefCounted
## How the Admiral did the job, apart from what the mandates asked for. Each of the Admiral's own
## acts of force or diplomacy counts at the review after the council hears of it. Hawks like
## force, Doves like diplomacy and Industrialists don't mind, so the seats decide what a year of
## either is worth.

## Points for each point an act moves the state, and the most either way for each councillor.
const POINTS := 1.5
const MOST := 15.0
## Doing the opposite of what the council asked for counts this much more.
const DEFIED := 2.0


class Act:
	extends RefCounted
	## Below zero for force, above for diplomacy, as in RegimeDrift.
	var weight := 0.0
	var heard := 0.0
	var text := ""
	## Force that failed earns nothing from the Hawks.
	var failed := false


## Acts since the last review, and those the council hasn't heard of yet.
var acts: Array[Act] = []


func add(weight: float, heard: float, text: String, defied := false, failed := false) -> Act:
	var act := Act.new()
	act.weight = weight * (DEFIED if defied else 1.0)
	act.heard = heard
	act.text = text
	if defied:
		act.text += " when the council wanted talks" if weight < 0.0 else " when the council wanted force"
	act.failed = failed
	acts.append(act)
	return act


## Takes out what the council has heard of by a day, for its review.
func take(day: float) -> Array[Act]:
	var heard := acts.filter(func(a: Act) -> bool: return a.heard <= day)
	acts = acts.filter(func(a: Act) -> bool: return a.heard > day)
	return heard


## What some acts are worth to a councillor of a faction, before the limit.
static func worth(of: Array[Act], faction: Councillor.Faction) -> float:
	var total := 0.0
	for act in of:
		match faction:
			Councillor.Faction.HAWKS:
				total -= 0.0 if act.failed and act.weight < 0.0 else act.weight
			Councillor.Faction.DOVES:
				total += act.weight
	return total * POINTS


static func points(of: Array[Act], faction: Councillor.Faction) -> float:
	return clampf(worth(of, faction), -MOST, MOST)


static func line(act: Act) -> String:
	var one: Array[Act] = [act]
	return "Conduct: %s (Hawks %s, Doves %s)" % [act.text, signed(worth(one, Councillor.Faction.HAWKS)),
			signed(worth(one, Councillor.Faction.DOVES))]


static func signed(value: float) -> String:
	var whole := roundi(absf(value))
	return "0" if whole == 0 else ("+%d" if value > 0.0 else "−%d") % whole


## Whether the council has asked for talks with a rival.
static func wants_talks(sim: Simulation, rival: Rival) -> bool:
	return sim.government.mandates.any(func(m: Mandate) -> bool:
		return (m.kind in [Mandate.Kind.CONTACT, Mandate.Kind.TREATY] and m.rival_id == rival.id
				and m.state == Mandate.State.OPEN))
