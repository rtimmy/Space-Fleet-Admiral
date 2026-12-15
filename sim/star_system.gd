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
var planets := 0
var world := "none"
var resources := "common"
var find := ""

var surveyed := false
var survey_known := false
var outpost := false
var outpost_known := false


func distance_to(other: StarSystem) -> float:
	var dx := x - other.x
	var dy := y - other.y
	var dz := z - other.z
	return sqrt(dx * dx + dy * dy + dz * dz)


func full_name() -> String:
	return "%s “%s”" % [name, claim] if claim and id != 0 else name


func short_name() -> String:
	return claim if claim and id != 0 else name
