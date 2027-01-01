class_name CourierOrder
extends RefCounted
## An order carried to a ship by courier.

var sent: float
## The day it really reaches the ship, which depends on where that really is. Never shown.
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
## The order sends a frigate to patrol these systems.
var is_patrol := false
var patrol: Array[int] = []
## The order has a frigate survey the system it is sent to.
var is_investigate := false
## The order has a frigate win back the colony there from the rival that took it.
var is_retake := false
## The ship is not to stop for fuel on the way, even if it can't leave again.
var presses_on := false
## The order only changes how a frigate fights.
var is_stance := false
var posture := Ship.Posture.DEFENSIVE
var withdraw := Ship.Withdraw.HALF
var engage_rivals := false
## The order sends a ship home for repairs.
var is_repair := false
## The order tells a ship to carry on despite its damage.
var is_carry_on := false
## The order sends a frigate to join this one's formation, last known to be at or bound for dest.
var is_join := false
var join := -1
## When headquarters expects it there.
var join_day := 0.0
## Sent while a request to come home was waiting for an answer, so it refuses it.
var refuses := false
## Meant for the whole squadron, whoever leads it when the courier arrives.
var to_squadron := false
## The lead ship whose squadron this order takes the ship out of, or -1.
var leaves := -1
## Orders that leave the ship's course, squadron and duty as they are.
func keeps_course() -> bool:
	return is_stance or is_repair or is_carry_on


## Orders that compete with each other: a newer one makes an older one void.
func kind() -> int:
	return 0 if is_stance else 2 if is_repair or is_carry_on else 1


## The ship has received it.
var applied := false
## Headquarters has heard that the ship received it.
var acknowledged := false
## Where headquarters sent the courier, by what it knew of the ship that day, or -1.
var bound_for := -1
## When headquarters expects it to reach the ship, going by where that was last reported.
var expected := -1.0
## It was on the move as far as headquarters knew, so that day may be weeks off.
var is_rough := false
## When headquarters expects the ship at dest and word of that at Sol, by what it knew that day, or -1.
var arrives := -1.0
var word_due := -1.0


## When headquarters can expect an answer: the way back takes as long as the way out.
func answer_due() -> float:
	return expected + (expected - sent)


func _init(p_sent := 0.0, p_delivered := 0.0, p_dest := -1, p_body: SystemBody = null) -> void:
	sent = p_sent
	delivered = p_delivered
	dest = p_dest
	body = p_body
