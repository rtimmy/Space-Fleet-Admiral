class_name Ship
extends RefCounted
## One of the player's ships.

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
