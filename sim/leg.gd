class_name Leg
extends RefCounted
## One stretch of a ship's movement, between two points in time.
## Position inside a system is a fraction: 0 is in orbit, 1 is at the jump limit.

enum Kind { STAY, JUMP, CROSS }

const FOREVER := 1e9

var kind: Kind
var t0: float
var t1: float
## The system the ship is in (STAY and CROSS).
var star := -1
var f0 := 0.0
var f1 := 0.0
## The jump's end points (JUMP).
var from_star := -1
var to_star := -1
## Which neighboring star's side of the system the ship is on when it is away from
## orbit, at the start and end of the leg. -1 if it never left orbit. Only matters
## for drawing.
var gate_from := -1
var gate_to := -1


func with_gates(p_from: int, p_to: int) -> Leg:
	gate_from = p_from
	gate_to = p_to
	return self


## Position in the system at a time during this leg.
func f_at(t: float) -> float:
	return f0 + (f1 - f0) * minf(1.0, (t - t0) / (t1 - t0 if t1 > t0 else 1.0))


static func stay(p_star: int, f: float, p_t0: float, p_t1: float) -> Leg:
	return cross(p_star, f, f, p_t0, p_t1, Kind.STAY)


static func cross(p_star: int, p_f0: float, p_f1: float, p_t0: float, p_t1: float, p_kind := Kind.CROSS) -> Leg:
	var leg := Leg.new()
	leg.kind = p_kind
	leg.star = p_star
	leg.f0 = p_f0
	leg.f1 = p_f1
	leg.t0 = p_t0
	leg.t1 = p_t1
	return leg


static func jump(p_from: int, p_to: int, p_t0: float, p_t1: float) -> Leg:
	var leg := Leg.new()
	leg.kind = Kind.JUMP
	leg.from_star = p_from
	leg.to_star = p_to
	leg.t0 = p_t0
	leg.t1 = p_t1
	return leg
