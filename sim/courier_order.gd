class_name CourierOrder
extends RefCounted
## An order carried to a ship by courier.

var sent: float
var delivered: float
var dest: int
## What a colony ship should settle, or null to use its own judgment.
var body: SystemBody
## The order sets the ship's duty instead of sending it to dest. The duty may be null.
var is_duty := false
var duty: Duty
## The order starts or stops exploring instead of sending the ship to dest.
var is_explore := false
var explore := false
## The order sends a frigate hunting, or ends it.
var is_hunt := false
var hunt := false
## The order only changes how a frigate fights.
var is_stance := false
var posture := Ship.Posture.DEFENSIVE
var withdraw := Ship.Withdraw.HALF
## Meant for the whole squadron, whoever leads it when the courier arrives.
var to_squadron := false
## The ship has received it.
var applied := false
## Headquarters has heard that the ship received it.
var acknowledged := false


func _init(p_sent: float, p_delivered: float, p_dest: int, p_body: SystemBody = null) -> void:
	sent = p_sent
	delivered = p_delivered
	dest = p_dest
	body = p_body
