extends CottageParts
## Cottage: honey-coloured stone under mossy slates, with a dormer, a porch, sage shutters, a tall chimney and roses all over.


func layout() -> void:
	yard(PackedVector2Array([Vector2(-3.7, -1.8), Vector2(-3.85, 1.6), Vector2(-3.4, 3.2), Vector2(-1.0, 3.75), Vector2(1.6, 3.7), Vector2(3.3, 2.9), Vector2(3.85, 0.8), Vector2(3.8, -1.8), Vector2(2.6, -3.3), Vector2(-0.4, -3.6), Vector2(-2.8, -3.2)]), 0.04, "plain", GARDEN, Color("8d7650"))
	var w := room(-3.0, 2.2, -2.7, 1.9)
	var mat := "fieldstone" if lod < 2 else "plain"
	var col := HONEY if lod < 2 else Color("cdb482")
	for i in 4:
		if i % 2:
			gable_end(mat, w[i], DEEP, 3.7, 7.7, col)
		else:
			wall(mat, w[i], DEEP, 3.7, col)
	ridged(-3.0, 2.2, -2.7, 1.9, 3.7, 7.7, true, HONEY_SLATE, 0.45, [-1.0, 1.0], LOG, 2, "cottagesolid", Color("a08f6c"))
	# Chimney on the gable
	for f in room(2.2, 2.85, -1.0, 0.2):
		wall(mat, f, DEEP, 3.2, col)
	chimney_stack(2.5, -0.4, 3.2, 8.7, 0.42, col if lod < 2 else Color(1.1, 1.0, 0.8), true)
	if lod < 2:
		k_(HONEY_SLATE, [Vector3(2.98, 3.1, 0.28), Vector3(2.98, 3.1, -1.08), Vector3(2.2, 3.95, -1.08), Vector3(2.2, 3.95, 0.28)], Vector3(1, 1, 0), true)
		for s: float in [-1.08, 0.28]:
			poly("", "plain", [Vector3(2.98, 3.1, s), Vector3(2.2, 3.95, s), Vector3(2.2, 3.1, s)], Vector3(0, 0, s + 0.4), Color("b59a68"))
	# Dormer
	var d := room(-2.35, -0.45, -0.2, 1.95)
	gable_end(mat, d[0], 3.4, 5.4, 6.7, col)
	for i: int in [1, 3]:
		wall(mat, d[i], 3.6, 5.4, col)
	ridged(-2.35, -0.45, -0.9, 1.95, 5.4, 6.7, false, HONEY_SLATE, 0.28, [1.0], LOG, 1, "cottagesolid", Color("a08f6c"))
	on_k(SAGE_SMALL, d[0], 0.95, 1.05, 4.05, 5.4)
	# Front
	var f: Dictionary = w[0]
	on_k(SAGE_WINDOW, f, 1.6, 2.35, 1.0, 2.75)
	on_k(SAGE_DOOR, f, 4.1, 1.15, 0.16, 2.15)
	at_place(1.1, 1.9, 0, func() -> void: ridged(-0.75, 0.75, 0.0, 0.85, 2.35, 3.25, false, HONEY_SLATE, 0.16, [1.0], Color("9fb59c"), 1, "cottagesolid", Color("a08f6c")))
	# Roses
	k_(ROSE_FALL, [P(f, -0.5, 1.5, 0.52), P(f, 4.0, 1.5, 0.52), P(f, 4.0, 3.95, 0.52), P(f, -0.5, 3.95, 0.52)], f.n)
	if lod == 2:
		return
	k_(ROSE_TREE, [P(w[1], 0.05, 0.0, 0.12), P(w[1], 1.65, 0.0, 0.12), P(w[1], 1.65, 3.5, 0.12), P(w[1], 0.05, 3.5, 0.12)], w[1].n)
	k_(ROSE_TREE, [P(w[3], w[3].len - 1.9, 0.0, 0.12), P(w[3], w[3].len + 0.1, 0.0, 0.12), P(w[3], w[3].len + 0.1, 4.0, 0.12), P(w[3], w[3].len - 1.9, 4.0, 0.12)], w[3].n)
	k_(ROSE_TREE, [P(d[0], 1.35, 3.5, 0.08), P(d[0], 2.05, 3.5, 0.08), P(d[0], 2.05, 5.6, 0.08), P(d[0], 1.35, 5.6, 0.08)], d[0].n)
	# Back: a stable door, windows, a small dormer's worth of light in the gables
	on_k(SAGE_DOOR, w[2], 1.2, 1.1, 0.05, 2.05)
	on_k(SAGE_WINDOW, w[2], 3.4, 2.2, 1.0, 2.7)
	on_k(SAGE_SMALL, w[3], 2.3, 1.05, 4.2, 5.5)
	on_k(CASEMENT, w[3], 1.1, 1.0, 1.0, 2.5)
	on_k(CASEMENT, w[1], 3.8, 0.9, 1.0, 2.4)
	ivy(w[2], 4.9, 0.0, 3.4, 0.5, 5)
	k_(ROSE_FALL, [P(w[2], -0.3, 1.9, 0.52), P(w[2], 3.0, 1.9, 0.52), P(w[2], 3.0, 3.8, 0.52), P(w[2], -0.3, 3.8, 0.52)], w[2].n)
	# Garden: hedge, bench, tubs
	_hedge(-3.45, -0.75, 3.0, 3.4)
	_hedge(-3.45, -3.05, 2.0, 3.0)
	k_(IRON_BENCH, [Vector3(-2.35, 0.04, 2.25), Vector3(-0.85, 0.04, 2.25), Vector3(-0.85, 1.05, 2.15), Vector3(-2.35, 1.05, 2.15)], Vector3(0, 0, 1), false, true)
	plant(BALL_TREE, Vector3(-0.2, 0.04, 2.75), 0.85, 1.3)
	plant(WHITE_TUB, Vector3(2.25, 0.04, 2.55), 1.15, 1.35)
	plant(WHITE_TUB, Vector3(-2.75, 0.04, 2.45), 0.9, 1.2)
	plant(BIG_FERN, Vector3(2.9, 0.04, -2.35), 1.4, 1.0)
	plant(BIG_FERN, Vector3(-3.05, 0.04, -2.6), 1.3, 1.0)
	border(EDGING, Vector2(2.9, 2.6), Vector2(3.6, 0.7), 0.36)
	border(EDGING, Vector2(3.6, 0.7), Vector2(3.55, -1.6), 0.36)
	border(LOW_FLOWERS, Vector2(3.05, 1.6), Vector2(3.3, -1.3), 0.62)
	if lod > 0:
		return
	box("", "plain", f, 3.4, 4.8, 0.0, 0.17, 0.0, 0.6, FLAGSTONE)
	poly("", "wood", [Vector3(-2.35, 0.45, 2.55), Vector3(-0.85, 0.45, 2.55), Vector3(-0.85, 0.45, 2.2), Vector3(-2.35, 0.45, 2.2)], Vector3.UP, Color(0.7, 0.72, 0.76))
	small_lamp(f, 4.1, 2.2)
	for x: float in [0.45, 1.75]:     # brackets of the porch
		pole(Vector3(x, 1.75, 1.95), Vector3(x, 2.35, 2.6), 0.07, 0.07, 3, LOG)
	pole(Vector3(1.45, 0.04, 3.1), Vector3(1.45, 0.42, 3.1), 0.17, 0.14, 5, STEEL, true)     # watering can
	pole(Vector3(1.32, 0.12, 3.15), Vector3(0.98, 0.45, 3.25), 0.05, 0.03, 3, STEEL)
	slabs([[0.9, 2.95, 0.42], [0.5, 3.4, 0.34], [1.6, 3.5, 0.3], [-1.8, -3.0, 0.34]], 0.07)


func _hedge(x0: float, x1: float, z0: float, z1: float) -> void:
	for f in room(x0, x1, z0, z1):
		k_(part_of(CLIPPED, 0.0, clampf(f.len / 2.7, 0.15, 1.0)), [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, 0.62, 0), P(f, 0, 0.62, 0)], f.n, true)
	k_(part_of(CLIPPED, 0.0, 0.5), [Vector3(x0, 0.62, z1), Vector3(x1, 0.62, z1), Vector3(x1, 0.62, z0), Vector3(x0, 0.62, z0)], Vector3.UP, true, false, Color(1.15, 1.15, 1.05))
