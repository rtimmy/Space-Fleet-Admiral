class_name Ship
extends RefCounted
## One of the player's ships.

## Peaceful frigates avoid fights, Defensive ones protect colonies and freighters, and
## Aggressive ones attack raiders on sight.
enum Posture { PEACEFUL, DEFENSIVE, AGGRESSIVE }
enum Withdraw { EARLY, HALF, NEVER }

const POSTURE_NAMES: Array[String] = ["Peaceful", "Defensive", "Aggressive"]
const WITHDRAW_NAMES: Array[String] = ["Break off early", "Break off at half strength", "Fight to the end"]
## The share of hulls a squadron may lose before it breaks off.
const WITHDRAW_LIMITS: Array[float] = [0.25, 0.5, 2.0]

var id: int
var name: String
## "survey", "frigate", "freighter" or "colony".
var role: String
var track := Track.new()
var orders: Array[CourierOrder] = []

## Next arrival in orbit, if the ship is under way.
var arrival_star := -1
var arrival_time := 0.0
var arrival_pending := false

## Laid up at Sol: costs nothing and takes no orders.
var laid_up := false
## What a colony ship has been told to settle.
var target_body: SystemBody
## The supply route it is working on, or null.
var duty: Duty
## The supply route headquarters last ordered, or null.
var ordered_duty: Duty
## A survey ship that picks its own targets, and whether headquarters has told it to.
var exploring := false
var ordered_exploring := false
## Materials a freighter is carrying, and where they came from.
var cargo := 0.0
var cargo_from := ""
## A freighter carries supplies on the way out.
var has_supplies := true

## The officer in command, or -1 when the first officer has to do it.
var captain := -1
## When it last left Sol without a captain, or -1.
var alone_since := -1.0
## After a mishap the ship takes no orders until it is back at Sol.
var damaged := false
## True once headquarters has heard about that.
var damage_known := false

## How battered the ship is, and what headquarters has heard. Frigates are patched up at Sol.
var hull := Battle.FRIGATE_HULL
var known_hull := Battle.FRIGATE_HULL
## How a frigate behaves around raiders, and what headquarters last ordered.
var posture := Posture.DEFENSIVE
var ordered_posture := Posture.DEFENSIVE
## When it breaks off a fight.
var withdraw := Withdraw.HALF
var ordered_withdraw := Withdraw.HALF
## A frigate that chases raiders on its own, and whether headquarters has told it to.
var hunting := false
var ordered_hunting := false
var hunting_since := 0.0
## When a hunter last looked for raiders in each system.
var searched := {}
## The frigate this one sails with, or -1 if it leads or is alone.
var leader := -1
var ordered_leader := -1
## Where a frigate has been told to stand guard, or -1. It returns there after repairs.
var station := -1

## False once a colony ship has become an outpost.
var alive := true
## True once headquarters has heard about that.
var gone := false
## Last destination headquarters ordered, or -1.
var ordered_star := -1


func _init(p_id: int, p_name: String, p_role: String) -> void:
	id = p_id
	name = p_name
	role = p_role
	track.legs.append(Leg.stay(0, 0.0, 0.0, Leg.FOREVER))


func unconfirmed_orders() -> int:
	var count := 0
	for order in orders:
		if not order.acknowledged:
			count += 1
	return count
