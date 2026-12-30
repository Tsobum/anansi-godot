extends ChapelParts
## Shrine: a stone chapel with a bell over its door, a stall for clothes, a store behind, a fire bowl and a well.


func layout() -> void:
	var fine := lod == 0
	yard(PackedVector2Array([Vector2(-6.6, 3.0), Vector2(-6.3, 5.6), Vector2(-4.2, 6.9), Vector2(-0.6, 6.6), Vector2(2.2, 7.1), Vector2(5.0, 6.4), Vector2(6.6, 4.6), Vector2(6.3, 1.2), Vector2(7.0, -2.0), Vector2(6.7, -5.2), Vector2(4.8, -6.9), Vector2(1.0, -7.3), Vector2(-3.4, -7.0), Vector2(-5.6, -6.0), Vector2(-6.3, -2.6), Vector2(-5.9, 0.4)]), 0.05, "plain", Color("b39a66"), Color("8d7650"))
	if fine:
		for q: Array in [[4.9, 4.4, 1.7], [-5.0, -4.4, 1.3], [5.4, -6.0 + 0.4, 1.1], [-4.9, 5.2, 1.4], [0.8, 6.0, 1.0]]:     # grass
			poly("", "plain", range(7).map(func(i: int) -> Vector3: return polar(Vector2(q[0], q[1]), float(q[2]) * (0.78 + 0.22 * (i % 2)), 51.4 * i, 0.08)), Vector3.UP, LAWN)
	# Chapel
	var w := room(-3.5, 2.1, -4.6, 3.5)
	var stone_ := Color(1.12, 1.07, 0.98)
	for i in 4:
		if i % 2 == 0:
			gable_end("fieldstone", w[i], DEEP, 4.0, 7.2, stone_)
		else:
			wall("fieldstone", w[i], DEEP, 4.0, stone_)
		for u: float in ([0.0, w[i].len] if lod < 2 else []):     # corner stones
			var s := 1.0 if u == 0.0 else -1.0
			quad("quoins", Rect2(0, 0, 1, 1), [P(w[i], u, 0.0, 0.04), P(w[i], u + 0.55 * s, 0.0, 0.04), P(w[i], u + 0.55 * s, 4.0, 0.04), P(w[i], u, 4.0, 0.04)], w[i].n, Color(0.86, 0.84, 0.80))
	ridged(-3.5, 2.1, -4.6, 3.5, 4.0, 7.2, false, CLAY_ROOF, 0.5, [-1.0, 1.0], LOG, 3)
	at_place(-0.7, 3.25, 0, func() -> void: bell_cote(2.3, 1.1, 3.3, CLAY_ROOF, "fieldstone", stone_, LOG), 5.9)
	rod(Vector3(-0.7, 10.15, 3.25), 3)
	# Front
	if lod < 2:
		arch_door(w[0], 2.8, 0.95, 0.1, 2.75, 0.0, 0.1)
		on_(DIAMONDS, w[0], 2.8, 0.85, 3.6, 5.2)
		block("plain", -1.8, 0.4, DEEP * 0.3, 0.3, 3.5, 4.3, CHALK.darkened(0.12), CHALK.lightened(0.1))
	else:
		on_(SMALL_DOOR, w[0], 2.8, 1.8, 0.1, 2.8)
	# Right: window, bed, stall
	on_(DIAMONDS, w[1], 1.7, 1.2, 1.3, 3.5)
	_shed(1.0, w[1], 4.0, 7.9, 2.4, WASHING)
	# Behind: the store under its own roof
	_shed(1.0, w[2], 0.9, 4.7, 1.7, STORE)
	on_(SLIM, w[2], 2.8, 0.75, 4.3, 5.6)
	# Left: side door, window, pipe
	on_(SMALL_DOOR, w[3], 4.0, 1.75, 0.05, 2.55)
	on_(DIAMONDS, w[3], 6.6, 0.95, 1.5, 3.3)
	_fences()
	if lod == 2:
		return
	bed(w[1], 0.9, 2.6)
	bed(w[3], 5.8, 7.4)
	# Fire bowl and well
	var o := Vector3(-5.2, 0.05, 5.1)
	for i in 3:
		pole(o + polar(O_C, 0.6, 120.0 * i), o + polar(O_C, 0.25, 120.0 * i, 0.7), 0.06, 0.06, 3, IRON.darkened(0.3))
	pole(o + Vector3(0, 0.55, 0), o + Vector3(0, 0.95, 0), 0.25, 0.72, 7, GILT.darkened(0.25), true)
	flame(o + Vector3(0, 0.85, 0), 0.3)
	var v := Vector2(5.5, -5.3)
	curve(v, 0.8, 0.0, 0.8, 0, 360, 8, CHALK.darkened(0.12))
	flat_ring(v, 0.52, 0.8, 0.8, 0, 360, 8, CHALK.lightened(0.12))
	flat_ring(v, 0, 0.55, 0.62, 0, 360, 8, Color(0.6, 0.75, 0.8), "water")
	if not fine:
		return
	pole(P(w[3], 1.6, 0.0, 0.14), P(w[3], 1.6, 3.4, 0.14), 0.08, 0.08, 3, COPPER)     # rain pipe
	pole(P(w[1], 0.35, 0.0, 0.14), P(w[1], 0.35, 3.4, 0.14), 0.08, 0.08, 3, COPPER)
	lamp(Vector3(0.75, 1.9, 3.75))
	lamp(Vector3(-2.2, 1.9, 3.75))
	pot(Vector3(1.6, 0.05, 4.2), 1.0)
	pot(Vector3(2.75, 0.05, 3.9), 0.85)
	pot(Vector3(-3.3, 0.05, 4.1), 0.9)
	pot(Vector3(-4.1, 0.05, -1.6), 0.9)
	barrel(Vector3(-4.2, 0.0, -4.0), 0.4, 0.95)
	flags(Vector3(2.35, 3.7, 3.0), Vector3(2.35, 3.7, -0.2))
	slabs([[-0.8, 4.9, 0.5], [-0.2, 5.7, 0.46], [-0.9, 6.3, 0.4], [-4.4, -0.6, 0.45], [-5.2, -0.9, 0.4]], 0.1)


## Lean-to against a wall between u0 and u1: a picture in front, planks at the sides.
func _shed(_k: float, f: Dictionary, u0: float, u1: float, out: float, cell: Rect2) -> void:
	on_wall(cell, f, u0 + 0.1, u1 - 0.1, 0.0, 2.35, out - 0.25, "chapelsolid")
	for u: float in [u0 + 0.12, u1 - 0.12]:
		face("wood", [P(f, u, 0, 0), P(f, u, 0, out - 0.25), P(f, u, 2.35, out - 0.25), P(f, u, 3.3, 0)], f.u * (u - (u0 + u1) / 2), Color(1.1, 1.0, 0.9))
	var r := [P(f, u0 - 0.2, 2.2, out + 0.15), P(f, u1 + 0.2, 2.2, out + 0.15), P(f, u1 + 0.2, 3.45, 0), P(f, u0 - 0.2, 3.45, 0)]
	face("wood", r, f.n + Vector3.UP, Color(1.3, 1.12, 0.94))
	if lod == 0:
		poly("", "plain", r.map(func(q: Vector3) -> Vector3: return q - Vector3(0, 0.16, 0)), -f.n - Vector3.UP, LOG_D)
		for i: int in [0, 1, 3]:
			var p: Vector3 = r[i]
			var q: Vector3 = r[(i + 1) % 4]
			poly("", "plain", [p, q, q - Vector3(0, 0.16, 0), p - Vector3(0, 0.16, 0)], [f.n, f.u, f.n, -f.u][i], LOG)


func _fences() -> void:
	if lod == 2:
		return
	for l: Array in [[Vector2(-0.2, 7.0), Vector2(2.2, 7.0), Vector2(4.9, 6.3), Vector2(6.5, 4.6)], [Vector2(-6.4, 2.6), Vector2(-6.2, 5.5), Vector2(-4.2, 6.7)], [Vector2(6.8, -2.2), Vector2(6.6, -5.1), Vector2(4.8, -6.8)], [Vector2(-3.4, -6.9), Vector2(-5.5, -5.9), Vector2(-6.2, -2.8)]]:
		rail_fence(PackedVector2Array(l))
