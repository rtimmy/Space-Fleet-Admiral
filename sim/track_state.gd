class_name TrackState
extends RefCounted
## Where a ship is at one moment.

var kind: Leg.Kind
## System the ship is in (STAY and CROSS).
var star := -1
## 0 in orbit, 1 at the jump limit.
var f := 0.0
## Where a crossing ends: 0 for inbound, 1 for outbound.
var heading := 0.0
## The jump's end points (JUMP).
var from_star := -1
var to_star := -1
## How much of the current leg is done, from 0 to 1.
var progress := 0.0
## See Leg.gate_from.
var gate_from := -1
var gate_to := -1


func is_jumping() -> bool:
	return kind == Leg.Kind.JUMP


## The system a route from here starts in.
func next_star() -> int:
	return to_star if is_jumping() else star


## The position in that system a route from here starts at.
func next_f() -> float:
	return 1.0 if is_jumping() else f
