extends BarracksParts
## Militia Post: a thatched hut with a porch, and the training yard around it: weapon racks, targets, an anvil. No ground of its own.

const FLOOR_ := 1.0
const EAVE := 5.6
const PEAK := 10.4


func layout() -> void:
	free = true
	var fine := lod == 0
	# Stone foot under hut and porch
	var foot := room(-4.6, 3.6, -6.4, 1.0)
	for f in foot:
		if lod < 2:
			on_g(DRY_WALL, f, 0, f.len / 2, 0, FLOOR_)
			on_g(DRY_WALL, f, f.len / 2, f.len, 0, FLOOR_)
			poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, STONE_.darkened(0.12))
		else:
			poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, FLOOR_, 0), P(f, 0, FLOOR_, 0)], f.n, STONE_)
	poly("", "wood" if fine else "plain", [Vector3(-4.6, FLOOR_, 1.0), Vector3(3.6, FLOOR_, 1.0), Vector3(3.6, FLOOR_, -2.0), Vector3(-4.6, FLOOR_, -2.0)], Vector3.UP, Color(1.0, 0.86, 0.74) if fine else LOG, [Vector2(0, 0), Vector2(0, 2.4), Vector2(1, 2.4), Vector2(1, 0)])
	# Room behind the porch
	var w := room(-4.4, 3.4, -6.2, -1.7)
	for i in 4:
		if lod == 2:
			poly("", "plain", [P(w[i], 0, FLOOR_, 0), P(w[i], w[i].len, FLOOR_, 0), P(w[i], w[i].len, EAVE, 0), P(w[i], 0, EAVE, 0)], w[i].n, Color("c4b494"))
			continue
		var n := 3 if i % 2 == 0 else 2
		for k in n:
			on_m(BARE_FRAME, w[i], w[i].len * (k + 0.5) / n, w[i].len / n, FLOOR_, EAVE, 0.0, true)
	hall(PLANK_GATE, w[0], 2.7, 4.3, FLOOR_, 4.1, 0.08, true)
	hall(LIGHT, w[1], 1.6, 2.7, 2.6, 4.2, 0.08, true)
	hall(LIGHT, w[2], 1.6, 2.7, 2.6, 4.2, 0.08, true)
	hall(LIGHT, w[2], 5.2, 6.3, 2.6, 4.2, 0.08, true)
	hall(LIGHT, w[3], 1.7, 2.8, 2.6, 4.2, 0.08, true)
	# Porch
	for x: float in ([-4.3, -1.8, 0.8, 3.3] if lod < 2 else [-4.3, 3.3]):
		pole(Vector3(x, FLOOR_, 0.7), Vector3(x, EAVE, 0.7), 0.27, 0.27, 4 if fine else 3, LOG)
		if fine:
			for s: float in [-1.0, 1.0]:
				if absf(x + 0.9 * s + 0.5) < 3.9:
					pole(Vector3(x, EAVE - 1.2, 0.7), Vector3(x + 0.9 * s, EAVE - 0.1, 0.7), 0.12, 0.12, 3, LOG)
	if lod < 2:
		for x: float in [-4.3, 3.3]:
			pole(Vector3(x, 2.2, 0.7), Vector3(x, 2.2, -1.7), 0.14, 0.14, 3, LOG)
	# Gables: one wide triangle over room and porch
	var g := room(-4.4, 3.4, -6.4, 1.0)
	for i: int in [1, 3]:
		if lod < 2:
			gable(LIT_GABLE, "barrackssolid", g[i], EAVE, PEAK)
		else:
			poly("", "plain", [P(g[i], 0, EAVE, 0), P(g[i], g[i].len, EAVE, 0), P(g[i], g[i].len / 2, PEAK, 0)], g[i].n, Color("c4b494"))
	# Thatch
	ridged(-4.4, 3.4, -6.4, 1.0, EAVE, PEAK, true, WORN_THATCH, 0.75, [-1.0, 1.0], STRAW.darkened(0.2), 1, "barrackssolid", LOG)
	if lod < 2:
		pole(Vector3(-5.4, PEAK + 0.25, -2.7), Vector3(4.4, PEAK + 0.25, -2.7), 0.24, 0.24, 5 if fine else 3, LOG, true)
	if fine:
		var k := (PEAK - EAVE) / 3.7
		for i in 6:
			var x := -4.6 + i * 1.65
			for s: float in [-1.0, 1.0]:
				pole(Vector3(x, PEAK + 0.75, -2.7 - 0.35 * s), Vector3(x + 0.25, PEAK - k * 1.5 + 0.25, -2.7 + 1.5 * s), 0.09, 0.09, 3, LOG)
		for s: float in [-1.0, 1.0]:
			pole(Vector3(-5.2, PEAK - k * 1.25 + 0.28, -2.7 + 1.25 * s), Vector3(4.2, PEAK - k * 1.25 + 0.28, -2.7 + 1.25 * s), 0.1, 0.1, 3, LOG)
	stack(2.2, -4.0, 7.6, 12.0, 0.6)
	flag_(Vector3(-4.3, PEAK, -2.7), 4.6, FLAG_SLATE, 4.0)
	# Steps
	if lod < 2:
		block("stone", -2.7, 0.3, ROOT * 0.5, 0.66, 1.0, 1.7, Color(0.95, 0.94, 0.92), Color("c9c4b8"))
		block("stone", -2.7, 0.3, ROOT * 0.5, 0.33, 1.7, 2.4, Color(0.95, 0.94, 0.92), Color("c9c4b8"))
	if fine:
		crate(-3.4, -0.5, FLOOR_, 0.55)
		block("wood", 1.1, 2.6, FLOOR_, FLOOR_ + 0.95, -1.4, -0.5, LOG, LOG.lightened(0.1))
		lamp(Vector3(0.8, 3.6, 0.95))
	on_land(4, func() -> void:
		rack(SPEARS, -6.2, 4.4, 62, 3.2, 3.6)
		rack(AXES, -5.9, 1.2, 70, 2.6, 3.4)
		stump(Vector3(-3.4, 0, 6.6))
		anvil(Vector3(-3.7, 0, 4.0)))
	on_land(3, func() -> void:
		rack(BLADES, 0.4, 6.1, 20, 3.3, 2.5)
		crate(3.0, 6.9, -0.1, 0.6)
		crate(4.4, 6.6, -0.1, 0.6)
		if fine:
			crate(3.7, 6.7, 1.1, 0.5)
		barrel(Vector3(5.2, -0.2, 3.4), 0.65, 1.9)
		if fine:
			for q: Array in [[0.1, 0.1], [-0.2, 0.15], [0.05, -0.2]]:
				pole(Vector3(5.2 + q[0], 1.5, 3.4 + q[1]), Vector3(5.2 + q[0] * 3, 2.9, 3.4 + q[1] * 3), 0.05, 0.05, 3, LOG.lightened(0.3))
			pole(Vector3(6.9, -0.6, 3.0), Vector3(6.9, 1.4, 3.0), 0.13, 0.12, 4, LOG)
			pole(Vector3(6.9, -0.6, 6.4), Vector3(6.9, 1.4, 6.4), 0.13, 0.12, 4, LOG)
			pole(Vector3(6.9, 1.15, 2.7), Vector3(6.9, 1.15, 6.7), 0.1, 0.1, 3, LOG.lightened(0.08)))
	on_land(2, func() -> void:
		target(6.4, -0.6, 62)
		target(6.4, -3.6, 74)
		barrel(Vector3(4.6, -0.2, -5.2), 0.65, 1.8))
	on_land(1, func() -> void:
		barrel(Vector3(-5.4, -0.2, -5.4), 0.6, 1.8)
		if lod < 2:
			at_place(-6.2, -3.7, 90, func() -> void: pile(1.1, 0.6, 0.8), -0.1))
