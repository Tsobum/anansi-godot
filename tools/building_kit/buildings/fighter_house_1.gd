extends HallParts
## Residence: a thatched hut patched with hides, a small forge under a lean-to and a fenced practice yard.


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	yard(PackedVector2Array([Vector2(-3.8, 0.8), Vector2(-3.6, 3.3), Vector2(-1.6, 3.85), Vector2(1.2, 3.7), Vector2(3.2, 2.7), Vector2(3.85, 0.6), Vector2(3.5, -2.0), Vector2(2.0, -3.4), Vector2(-1.0, -3.8), Vector2(-3.4, -3.4)]), 0.07, "soil", Color(1.06, 1.0, 0.86), Color("8a6f50"))
	# Hut
	var g := room(-3.0, 0.7, -3.0, 0.9)
	for f in g:
		wall("fieldstone", f, DEEP, 0.75, Color(0.92, 0.90, 0.90))
		wall("plaster", f, 0.7, 2.7, Color(0.90, 0.87, 0.82))
		if fine:
			for u: float in [0.12, f.len - 0.12]:
				pole(P(f, u, 0.0, 0.0), P(f, u, 2.7, 0.0), 0.17, 0.15, 4, SHED)
	gable_roof(-3.0, 0.7, -3.0, 0.9, 2.7, 5.9, false, true, 0.5)
	for i: int in [0, 2]:
		gable(Rect2(192, 0, 128, 256), "wood", g[i], 2.65, 5.8, 0.0, PLANK)
	pole(Vector3(-1.15, 6.0, -3.75), Vector3(-1.15, 6.0, 1.6), 0.2, 0.17, 5 if fine else 3, SHED, true)
	hall(PLANK_GATE, g[1], 1.2, 2.3, 0.05, 2.15, 0.07, true)
	hall(LIGHT, g[1], 2.7, 3.4, 1.1, 2.1, 0.06, true)
	hall(LIGHT, g[2], 0.6, 1.4, 1.1, 2.1, 0.06, true)
	hall(LIGHT, g[3], 1.0, 1.8, 1.1, 2.1, 0.06, true)
	hall(POLEARMS, g[2], 1.9, 3.3, 0.1, 2.2, 0.1)
	hall(STEEL_SHIELD, g[3], 2.6, 3.4, 1.1, 1.9, 0.08)
	_hide(HIDE, 1.0, 0.15, 0.32, 1.7, 1.75)
	_hide(HIDE, 1.0, -2.0, 0.85, 1.3, 1.3)
	_hide(HIDE_2, -1.0, -0.3, 0.7, 1.9, 2.0)
	# Smoke pipe with a lightning rod
	pole(Vector3(-0.35, 4.3, 0.1), Vector3(-0.35, 6.3, 0.1), 0.24, 0.24, 5 if fine else 3, BRASS.darkened(0.35))
	rod(Vector3(-0.35, 6.25, 0.1), 1)
	# Forge under planks, in front
	var r := [Vector3(-3.4, 1.85, 3.3), Vector3(0.2, 1.85, 3.3), Vector3(0.2, 2.75, 0.8), Vector3(-3.4, 2.75, 0.8)]
	face("wood", [r[1], r[2], r[3], r[0]], Vector3(0, 1, 1), PLANK)
	poly("", "plain", r.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.12, 0)), Vector3(0, -1, -1), LOG_D)
	for x: float in [-3.2, 0.0]:
		pole(Vector3(x, DEEP * 0.5, 3.1), Vector3(x, 1.9, 3.1), 0.15, 0.13, 4, SHED)
	pole(Vector3(-2.3, DEEP * 0.4, 2.0), Vector3(-2.3, 0.75, 2.0), 0.75, 0.66, 7 if fine else 4, SLATE, true)
	flame(Vector3(-2.3, 0.72, 2.0), 0.34)
	# Yard: fence, dummy, anvil, weapons
	rail_fence(PackedVector2Array([Vector2(0.9, 3.6), Vector2(2.0, 3.25), Vector2(3.05, 2.6), Vector2(3.55, 1.5)]))
	rail_fence(PackedVector2Array([Vector2(3.6, -0.5), Vector2(3.35, -1.95), Vector2(2.0, -3.2), Vector2(0.7, -3.55)]))
	var k := frame(Vector2(2.1, -1.5), Vector2(3.05, -0.6), Vector2(4, -4))
	hall(POLEARMS, k, 0, k.len, 0.05, 1.6, 0.0, false, true)
	if not fine:
		return
	rail_fence(PackedVector2Array([Vector2(-3.55, -2.6), Vector2(-3.65, 0.6)]))
	dummy(Vector3(1.6, 0.05, 1.9))
	pole(Vector3(-0.75, 0.05, 2.3), Vector3(-0.75, 0.5, 2.3), 0.3, 0.3, 5, LOG, true)
	block("plain", -1.1, -0.4, 0.5, 0.72, 2.18, 2.42, IRON.darkened(0.15), IRON)
	lamp(Vector3(1.05, 1.6, 0.85))
	for i in 2:
		poly("", "plain", [Vector3(1.0 + i * 0.6, 0.1, -0.7), Vector3(1.5 + i * 0.6, 0.1, -0.6), Vector3(1.45 + i * 0.6, 0.1, -1.1), Vector3(1.05 + i * 0.6, 0.1, -1.15)], Vector3.UP, SLATE)
	for z: float in [-2.7, 0.55]:     # sticks that hold the straw down
		for s: float in [-1.0, 1.0]:
			pole(Vector3(-1.15 - 0.45 * s, 6.35, z), Vector3(-1.15 + 1.9 * s, 2.98, z), 0.1, 0.1, 3, SHED)


## A hide on the roof: side 1 = right slope. z, share of the slope from the ridge, width, length.
func _hide(cell: Rect2, side: float, z: float, down: float, w: float, l: float) -> void:
	var d := Vector3(1.85 * side, -3.2, 0).normalized()
	var o := Vector3(-1.15, 5.98, z) + d * down + Vector3(side * 0.10, 0.12, 0)
	var u := Vector3(0, 0, -w / 2.0 * side)
	pic(cell, [o + d * l - u, o + d * l + u, o + u, o - u], Vector3(side, 0.6, 0), false, "hall")


func _far() -> void:
	block("plain", -3.0, 0.7, DEEP, 2.7, -3.0, 0.9, Color("b09c7c"), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-1.15 + 2.3 * s, 1.95, 1.4), Vector3(-1.15 + 2.3 * s, 1.95, -3.5), Vector3(-1.15, 6.1, -3.5), Vector3(-1.15, 6.1, 1.4)], Vector3(s, 1, 0), STRAW.darkened(0.05))
		poly("", "plain", [Vector3(-3.0, 2.6, -1.05 + 1.97 * s), Vector3(0.7, 2.6, -1.05 + 1.97 * s), Vector3(-1.15, 5.8, -1.05 + 1.97 * s)], Vector3(0, 0, s), SHED)
	poly("", "plain", [Vector3(-3.4, 1.85, 3.3), Vector3(0.2, 1.85, 3.3), Vector3(0.2, 2.75, 0.8), Vector3(-3.4, 2.75, 0.8)], Vector3(0, 1, 1), SHED)
	block("plain", -3.2, 0.0, DEEP, 0.6, 0.9, 3.1, LOG_D, SLATE)
	for q: Array in [[0.9, 3.6, 3.3, 2.2], [3.5, -1.5, 0.9, -3.4]]:
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(q[0], DEEP, q[1]), Vector3(q[2], DEEP, q[3]), Vector3(q[2], 0.8, q[3]), Vector3(q[0], 0.8, q[1])], Vector3(s, 0, s if q[3] > 0 else -s), SHED)
