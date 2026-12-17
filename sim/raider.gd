class_name Raider
extends RefCounted
## A raider clan wandering the sector with up to three ships.

var name: String
var track := Track.new()
## What is left of each of its ships.
var hulls: Array[float] = []
var skill := 2
var destroyed := false
## The day of its last battle, and whether it lost.
var fought := -1000
var beaten := false

## Latest sighting headquarters knows about: where, when, how many ships, and the day the
## news came in.
var known_star := -1
var known_day := 0
var known_count := 0
var known_heard := 0.0
var known_destroyed := false
## The last report said its ships looked damaged.
var known_damaged := false
## Latest sighting by anyone, used to avoid repeat reports.
var seen_star := -1
var seen_day := 0


## Headquarters has reason to think it is out there.
func is_known() -> bool:
	return known_star >= 0 and not known_destroyed


func sighted(star_id: int, day: int, heard: float, count: int, damaged := false) -> void:
	if known_star >= 0 and known_day >= day:
		return
	known_star = star_id
	known_day = day
	known_heard = heard
	known_count = count
	known_damaged = damaged


## Its ships have less than this share of their hulls left on average.
const DAMAGED := 0.75


func is_damaged() -> bool:
	var total := 0.0
	for hull in hulls:
		total += hull
	return not hulls.is_empty() and total < hulls.size() * Battle.RAIDER_HULL * DAMAGED


## Its fighting power, where a fresh ship counts as one.
func strength() -> float:
	var total := 0.0
	for hull in hulls:
		total += hull / Battle.RAIDER_HULL
	return total * (0.85 + 0.075 * skill)
