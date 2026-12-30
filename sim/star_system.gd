class_name StarSystem
extends RefCounted
## One star and what is there. "known" fields are what headquarters has been told;
## the others are the truth.

var id: int
var name: String
## Spectral class: M, K, G, F, A or D.
var type: String
## Position in light-years, with Sol at the origin. Separate floats because
## Vector3 only has 32-bit precision.
var x: float
var y: float
var z: float

## Name given by Rush-era claimants, or "" if never claimed.
var claim := ""
## Name its settlers gave it, once headquarters has heard, or "". Only given where there is no claim.
var settled_name := ""
var planets := 0
var world := "none"
var resources := "common"
var find := ""

## Planets and belts, from the star outward.
var bodies: Array[SystemBody] = []
## Where ships orbit and outposts are founded.
var main_body: SystemBody
## Compared with the Sun.
var mass := 1.0
## Middle of the habitable zone, in AU.
var habitable_au := 1.0
## Ships can't jump closer to the star than this, in AU, in any direction.
var jump_limit_au := 1.0
## How long it takes to cross between the jump limit and orbit, compared with Sol.
var crossing := 1.0

var surveyed := false
var survey_known := false
## When headquarters heard the results.
var survey_known_day := 0.0
var outpost := false
var outpost_known := false
## The rival state that holds it, or that has claimed it, or -1. Headquarters knows who holds
## each system from the start, and hears of a claim when the broadcast reaches Sol.
var rival := -1
var rival_claim := -1
var rival_claim_known := -1


## The planets and belts headquarters knows about. A survey reveals them all; an
## outpost reveals only the body it stands on.
func known_bodies() -> Array[SystemBody]:
	if survey_known:
		return bodies
	var known: Array[SystemBody] = []
	if outpost_known:
		known.append(main_body)
	return known


## Whether headquarters knows of a belt rich in iridium here.
func known_rich_belt() -> bool:
	return survey_known and rich_belt() != null


## The belt a colony could mine iridium from, or null.
func rich_belt() -> SystemBody:
	for body in bodies:
		if body.iridium:
			return body
	return null


## The best world in words. A barren one can still be mined from sealed habitats.
func best_world() -> String:
	if world != "none":
		return world
	if planets > 0:
		return "barren"
	return "none" if bodies.is_empty() else "none, only an asteroid belt"


func distance_to(other: StarSystem) -> float:
	var dx := x - other.x
	var dy := y - other.y
	var dz := z - other.z
	return sqrt(dx * dx + dy * dy + dz * dz)


func full_name() -> String:
	return "%s “%s”" % [name, short_name()] if short_name() != name else name


func short_name() -> String:
	return settled_name if settled_name else claim if claim and id != 0 else name
