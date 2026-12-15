class_name CourierOrder
extends RefCounted
## An order carried to a ship by courier.

var sent: float
var delivered: float
var dest: int
## The ship has received it.
var applied := false
## Headquarters has heard that the ship received it.
var acknowledged := false


func _init(p_sent: float, p_delivered: float, p_dest: int) -> void:
	sent = p_sent
	delivered = p_delivered
	dest = p_dest
