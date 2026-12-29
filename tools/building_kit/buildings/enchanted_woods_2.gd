extends WoodsParts
## Spirit Woodlands: the full ring of old trees around a carved stone pedestal on a round step, with crystals and a soft light above it.


func layout() -> void:
	rng.seed = 78
	var fine := lod == 0
	grass_mound([7.75, 7.5, 7.4, 7.7, 7.6, 7.9, 8.3, 7.8, 7.6, 7.9, 8.4, 8.2, 7.7, 7.9, 8.4, 8.0], 0.8)
	_pedestal(fine)
	var big := [[Vector3(0, 0.2, 0), 2.1, 1.6], [Vector3(-1.6, -0.5, 1.5), 1.5, 1.1], [Vector3(1.5, -0.3, -1.6), 1.55, 1.15], [Vector3(1.4, -1.1, 1.2), 1.15, 0.85]]
	var mid := [[Vector3(0, 0, 0), 1.8, 1.4], [Vector3(1.2, -0.8, 0.5), 1.1, 0.85], [Vector3(-1.1, -0.9, -0.6), 1.1, 0.85]]
	var slim := [[Vector3(0, 0, 0), 1.6, 1.25], [Vector3(0.7, -1.1, -0.8), 1.0, 0.75]]
	for q: Array in [[133, 6.7, 7.6, 0.82, big, 0.9], [317, 6.7, 7.8, 0.82, big, 0.9], [103, 6.1, 6.2, 0.45, slim, 0.3], [162, 6.4, 7.2, 0.56, mid, 0.4], [186, 6.3, 7.9, 0.54, mid, 0.4], [206, 6.7, 7.0, 0.46, slim, 0.0], [246, 6.7, 7.3, 0.46, slim, 0.0], [266, 6.3, 8.0, 0.56, mid, 0.4], [290, 6.4, 7.0, 0.54, mid, 0.4], [347, 6.2, 6.1, 0.45, slim, 0.3]]:
		var c := polar(O_, q[1], q[0])
		old_oak(Vector2(c.x, c.z), grass_at(c.x, c.z), q[2], q[3], -polar(O_, q[5], q[0]), q[4], BROWN if int(q[0]) % 3 else GREY_B)
	crystals(up_on(82, 5.3), 2.0, [3, 2, 0, 1])
	crystals(up_on(146, 5.0), 2.3, [0, 1, 3])
	crystals(up_on(304, 5.0), 2.3, [3, 2, 0])
	crystals(up_on(226, 5.7), 1.9, [1, 0, 3])
	if lod == 2:
		return
	for q: Array in [[118, 6.0, 1.6], [172, 6.9, 1.5], [330, 6.0, 1.6], [255, 5.4, 1.5], [12, 5.8, 1.5], [68, 6.6, 1.4]]:
		fern(up_on(q[0], q[1]), q[2], q[0])
	for q: Array in [[28, 5.6], [58, 5.0], [94, 4.6], [195, 5.2], [238, 6.6], [280, 5.0], [352, 4.8]]:
		posy(up_on(q[0], q[1]), 1.4, 0.8, q[0])
	for q: Array in [[112, 5.0, 0.55], [22, 6.4, 0.5], [215, 4.9, 0.42], [340, 5.0, 0.45]]:
		boulder(up_on(q[0], q[1]), q[2])
	if not fine:
		return
	leaf = 1.0
	for q: Array in [[133.0, 5.3], [317.0, 5.3], [250.0, 5.7]]:     # hanging vines
		var c := polar(O_, q[1], q[0], 7.0)
		var s := polar(O_, 1.4, float(q[0]) + 90.0)
		w_(LOOPS, [c - s - Vector3(0, 2.0, 0), c + s - Vector3(0, 2.0, 0), c + s, c - s], polar(O_, 1.0, q[0]), true)
	leaf = 0.0
	for q: Array in [[36, 5.0, 0.9], [40, 5.35, 0.6], [128, 4.3, 0.8], [222, 6.5, 0.8], [288, 4.3, 0.7]]:
		mushroom(up_on(q[0], q[1]), q[2])
	for i in 4:
		var p := up_on(45.0 + 5.0 * (i % 2), 4.2 + 0.8 * i)
		poly("", "plain", range(6).map(func(k: int) -> Vector3: return Vector3(p.x, p.y + 0.06, p.z) + polar(O_, 0.42 * (0.85 + 0.18 * (k % 2)), 60.0 * k)), Vector3.UP, ROCK_.lightened(0.18))


## Round pedestal: wide foot, a swelling ring of lobes, a fluted shaft, a frieze of garlands and a flat top.
func _pedestal(fine: bool) -> void:
	var n := 16 if fine else 10 if lod == 1 else 6
	var stone_ := Color("b9b19a")
	var y := glade_high
	# Two round steps of rough stone
	round_band(3.5, y - 0.1, 3.4, y + 0.28, n, MENHIR, "woodssolid", Color(1.05, 1.03, 0.98), 2)
	flat_ring(O_, 2.6, 3.4, y + 0.28, 0, 360, n, ROCK_.lightened(0.16))
	round_band(2.6, y + 0.28, 2.5, y + 0.55, n, Rect2(), "plain", ROCK_.lightened(0.02))
	flat_ring(O_, 0.0, 2.5, y + 0.55, 0, 360, n, ROCK_.lightened(0.24))
	var b_ := y + 0.55
	if lod == 2:
		round_band(1.5, b_, 1.0, b_ + 0.8, n, Rect2(), "plain", stone_)
		round_band(0.95, b_ + 0.8, 0.95, b_ + 3.0, n, Rect2(), "plain", stone_.darkened(0.08))
		round_band(1.0, b_ + 3.0, 1.5, b_ + 3.6, n, Rect2(), "plain", stone_)
		flat_ring(O_, 0.0, 1.5, b_ + 3.6, 0, 360, n, stone_.lightened(0.15))
		return
	round_band(1.65, b_, 1.65, b_ + 0.25, n, Rect2(), "plain", stone_)
	round_band(1.65, b_ + 0.25, 1.35, b_ + 0.34, n, Rect2(), "plain", stone_.lightened(0.14))
	round_band(1.35, b_ + 0.34, 1.12, b_ + 0.62, n, Rect2(), "plain", stone_.darkened(0.06))
	round_band(1.12, b_ + 0.62, 1.28, b_ + 0.82, n, LOBES, "woodssolid", Color(0.9, 0.9, 0.9), 4)
	round_band(1.28, b_ + 0.82, 1.08, b_ + 1.12, n, LOBES, "woodssolid", Color.WHITE, 4)
	round_band(0.98, b_ + 1.1, 0.92, b_ + 2.75, n, FLUTES, "villasolid", Color(0.94, 0.93, 0.88), 2)
	round_band(1.0, b_ + 2.72, 1.32, b_ + 3.32, n, GARLANDS, "woodssolid", Color.WHITE, 4)
	round_band(1.55, b_ + 3.32, 1.62, b_ + 3.58, n, Rect2(), "plain", stone_.lightened(0.06))
	flat_ring(O_, 1.3, 1.55, b_ + 3.32, 0, 360, n, stone_.darkened(0.3))
	flat_ring(O_, 0.0, 1.62, b_ + 3.58, 0, 360, n, stone_.lightened(0.18))
	if fine:
		flat_ring(O_, 1.25, 1.35, b_ + 3.60, 0, 360, n, stone_.darkened(0.12))
		for q: Array in [[20, 2.9], [150, 3.0], [262, 2.8]]:     # small crystals on the step
			crystal(polar(O_, q[1], q[0], y + 0.28), 0.75, 0.15, int(q[0]) % 3, Vector3(0.1, 0, 0.05))
