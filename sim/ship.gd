class_name Ship
extends RefCounted
## One of the player's ships.

var id: int
var name: String
## "survey", "frigate" or "colony".
var role: String
var track := Track.new()
var orders: Array[CourierOrder] = []

## Next arrival in orbit, if the ship is under way.
var arrival_star := -1
var arrival_time := 0.0
var arrival_pending := false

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
