class_name Raider
extends RefCounted
## A raider clan wandering the sector. It starts with one to three ships, grows on what it
## takes, and may join another clan to make a bigger band.

## A clan grows by a ship after this many robberies...
const GROW_PLUNDER := 4
## ...but not past this many ships on its own.
const MAX_GROWN := 4
## New hands bring a clan back up to this many ships; only plunder takes it further.
const RECRUITED := 3
## A clan bigger than RECRUITED loses a ship at the new year unless it robbed this many
## times in the year.
const UPKEEP_PLUNDER := 3
## Two clans join only if together they have no more than this.
const MAX_BAND := 5

var name: String
var track := Track.new()
## What is left of each of its ships.
var hulls: Array[float] = []
var skill := 2
var destroyed := false
## The day of its last battle, and whether it lost.
var fought := -1000
var beaten := false
## Robberies since it last grew, and in the year so far.
var plunder := 0
var year_plunder := 0
## The last day it raided a fuel depot.
var raided_depot := -1000
## The last day it made a demand of a colony: see Demands.
var demanded := -1000
## The clan it is on its way to join, and the day it gives up if they have not met.
var joining: Raider
var joining_until := 0.0
## The clan it joined. A clan that joined another is destroyed too, as far as the game goes.
var joined: Raider

## Latest sighting headquarters knows about: where, when, how many ships, and the day the
## news came in.
var known_star := -1
var known_day := 0
var known_count := 0
var known_heard := 0.0
var known_destroyed := false
## Headquarters heard it joined another clan.
var known_joined := false
## The last report said its ships looked damaged.
var known_damaged := false
## Latest sighting by anyone, used to avoid repeat reports.
var seen_star := -1
var seen_day := 0


## Headquarters has reason to think it is out there.
func is_known() -> bool:
	return known_star >= 0 and not known_destroyed and not known_joined


func sighted(star_id: int, day: int, heard: float, count: int, damaged := false) -> void:
	if known_star >= 0 and known_day >= day:
		return
	known_star = star_id
	known_day = day
	known_heard = heard
	known_count = count
	known_damaged = damaged


## The clan it is now part of, following any joins.
func band() -> Raider:
	return joined.band() if joined else self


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
