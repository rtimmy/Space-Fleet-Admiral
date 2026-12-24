class_name SimRng
extends RefCounted
## Seeded random numbers (mulberry32). Produces exactly the same sequence as the
## web prototype, so a seed gives the same sector in both versions.

const MASK := 0xFFFFFFFF

var _state: int


func _init(seed_value: int) -> void:
	_state = seed_value & MASK


## Moves to another sequence.
func vary(luck: int) -> void:
	_state = (_state ^ luck) & MASK


## Next number in [0, 1).
func next() -> float:
	_state = (_state + 0x6D2B79F5) & MASK
	var t := _mul(_state ^ (_state >> 15), 1 | _state)
	t = ((t + _mul(t ^ (t >> 7), 61 | t)) & MASK) ^ t
	return float(t ^ (t >> 14)) / 4294967296.0


## Random index into a list of the given size.
func index(size: int) -> int:
	return int(next() * size)


# 32-bit multiply. The 64-bit product may wrap, but its low 32 bits are still right.
static func _mul(a: int, b: int) -> int:
	return (a * b) & MASK
