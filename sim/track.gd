class_name Track
extends RefCounted
## A ship's past and planned movement, as a list of legs in time order.

var legs: Array[Leg] = []


## Index of the leg that covers time t. Legs follow each other without gaps, so
## that is the last one to have started.
func leg_index_at(t: float) -> int:
	for i in range(legs.size() - 1, 0, -1):
		if legs[i].t0 <= t:
			return i
	return 0


func state_at(t: float) -> TrackState:
	var leg := legs[leg_index_at(t)]
	var state := TrackState.new()
	state.kind = leg.kind
	match leg.kind:
		Leg.Kind.JUMP:
			state.from_star = leg.from_star
			state.to_star = leg.to_star
			state.progress = (t - leg.t0) / (leg.t1 - leg.t0)
			state.gate_from = leg.from_star
			state.gate_to = leg.from_star
		Leg.Kind.CROSS:
			var length := leg.t1 - leg.t0
			state.star = leg.star
			state.progress = minf(1.0, (t - leg.t0) / (length if length > 0.0 else 1.0))
			state.f = leg.f0 + (leg.f1 - leg.f0) * state.progress
			state.gate_from = leg.gate_from
			state.gate_to = leg.gate_to
			state.heading = leg.f1
		Leg.Kind.STAY:
			state.star = leg.star
			state.f = leg.f0
			state.heading = leg.f0
			state.gate_from = leg.gate_from
			state.gate_to = leg.gate_to
	return state
