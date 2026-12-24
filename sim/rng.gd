class_name SimRng
extends RefCounted
## mulberry32, bit-identical to the HTML build (tests/parity/run.js), so seeded fights can be compared.

const MASK := 0xFFFFFFFF
var state: int

func _init(seed_value: int = 1) -> void:
	state = seed_value & MASK

func next() -> float:
	state = (state + 0x6D2B79F5) & MASK
	var t := state
	t = ((t ^ (t >> 15)) * (t | 1)) & MASK
	t = t ^ ((t + (((t ^ (t >> 7)) * (t | 61)) & MASK)) & MASK)
	return float((t ^ (t >> 14)) & MASK) / 4294967296.0

func range_i(lo: int, hi: int) -> int:
	return lo + int(next() * (hi - lo + 1))

func range_f(lo: float, hi: float) -> float:
	return lo + next() * (hi - lo)
