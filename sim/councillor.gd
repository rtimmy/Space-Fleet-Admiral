class_name Councillor
extends RefCounted
## One member of the governing council.

enum Faction { HAWKS, DOVES, INDUSTRIALISTS }
enum Trait { PRAGMATIST, HARDLINER, IDEALIST, CORRUPT, AMBITIOUS }

const FACTION_NAMES: Array[String] = ["Hawk", "Dove", "Industrialist"]
const FACTION_AIMS: Array[String] = [
	"Wants a strong fleet and safe lanes.", "Wants exploration, livable worlds and calm.",
	"Wants materials and new sources of them.",
]
const TRAIT_NAMES: Array[String] = ["Pragmatist", "Hardliner", "Idealist", "Corrupt", "Ambitious"]
const TRAIT_EFFECTS: Array[String] = [
	"Judges results; liking you matters little.", "Marks you down for every failed mandate.",
	"Cares most about what their own faction asked for.", "Will do a lot for whoever delivers their project.",
	"Backs Admirals who are winning and drops those who aren't.",
]
const BAND_NAMES: Array[String] = ["Hostile", "Wary", "Professional", "Loyal", "Devoted"]
const NEUTRAL := 50.0
## Doves count ships lost with their crews half again as much.
const DOVE_CREW_WEIGHT := 1.5

var name: String
var faction: Faction
var character: Trait
## From 0 (Hostile) to 100 (Devoted).
var relationship := NEUTRAL
## Something this councillor wants for their own reasons, or null for now.
var project: Mandate


func band() -> int:
	return clampi(floori(relationship / 20.0), 0, 4)


func feel(change: float) -> void:
	relationship = clampf(relationship + change, 0.0, 100.0)


## This councillor's score for the year, from 0 to 100. Objectives their own faction
## pushed for count for more.
func score(review: Review, confidence: float) -> float:
	var own := 3.0 if character == Trait.IDEALIST else 1.5
	var total := Review.ROUTINE_SCORE * Review.ROUTINE_WEIGHT
	var most := Review.ROUTINE_WEIGHT
	for mandate in review.settled:
		var weight := mandate.weight() * (own if mandate.sponsor() == faction else 1.0)
		most += weight
		# Getting most of the way there earns something.
		var credit: float = 1.0 if mandate.state == Mandate.State.MET else review.partial[mandate] * 0.4
		# With Procurement cut, the council takes half the blame for wanting ships it didn't fund.
		if mandate.state == Mandate.State.FAILED and review.cuts[Economy.Priority.PROCUREMENT] \
				and mandate.kind in [Mandate.Kind.FRIGATES, Mandate.Kind.SETTLE_WORLD, Mandate.Kind.SETTLE_RICH,
				Mandate.Kind.SETTLE_STAR, Mandate.Kind.FUEL_MINE, Mandate.Kind.FUEL_DEPOT]:
			credit = 1.0 - (1.0 - credit) / 2.0
		total += weight * credit
	var result := total / most * 100.0 + review.adjustment
	result += review.crew_losses * (DOVE_CREW_WEIGHT if faction == Faction.DOVES else 1.0)
	result += review.dove_double * (2.0 if faction == Faction.DOVES else 1.0)
	result += review.hawk_double * (2.0 if faction == Faction.HAWKS else 1.0)
	result += Conduct.points(review.conduct, faction)
	result += review.hawk_only if faction == Faction.HAWKS else 0.0
	result += review.industrialist_double * (2.0 if faction == Faction.INDUSTRIALISTS else 1.0)
	result -= Readiness.misreport_points(review.misreports) * (2.0 if faction == Faction.HAWKS else 1.0)
	result -= Readiness.broken_points(review.broken) * (2.0 if faction == Faction.INDUSTRIALISTS else 1.0)
	var liking := (relationship - NEUTRAL) * 0.3
	match character:
		Trait.PRAGMATIST:
			liking *= 0.3
		Trait.HARDLINER:
			result -= 8.0 * review.failed_count()
		Trait.CORRUPT:
			liking *= 1.5
		Trait.AMBITIOUS:
			result += 6.0 if confidence >= 60.0 else -6.0 if confidence < 40.0 else 0.0
	return clampf(result + liking, 0.0, 100.0)
