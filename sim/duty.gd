class_name Duty
extends RefCounted
## A standing supply route: a cargo transport runs it, or a frigate escorts others along it.
## Other ships are named by id.

## Where supplies are loaded and materials are brought.
var from: int
## The colony being served.
var to: int
## For a cargo transport: the frigate it travels with, or -1.
var escort := -1
## For a frigate: the cargo transports it protects.
var convoy := PackedInt32Array()


func _init(p_from := 0, p_to := 0) -> void:
	from = p_from
	to = p_to


func is_same_route(other: Duty) -> bool:
	return other != null and from == other.from and to == other.to


func other_end(star_id: int) -> int:
	return to if star_id == from else from


## The same route for a cargo transport with another escort, or with none (-1).
func with_escort(ship_id: int) -> Duty:
	var copy := Duty.new(from, to)
	copy.escort = ship_id
	return copy


## The same route for a frigate with another list of cargo transports.
func with_convoy(ship_ids: PackedInt32Array) -> Duty:
	var copy := Duty.new(from, to)
	copy.convoy = ship_ids
	return copy
