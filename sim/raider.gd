class_name Raider
extends RefCounted
## A raider ship wandering the sector.

var name: String
var track := Track.new()

## Latest sighting headquarters knows about.
var known_star := -1
var known_day := 0
## Latest sighting by anyone, used to avoid repeat reports.
var seen_star := -1
var seen_day := 0


func is_known() -> bool:
	return known_star >= 0
