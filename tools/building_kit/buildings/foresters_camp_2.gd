extends CampParts
## Timber Lodge: a log cabin with a porch, a wood shed, heaps of trunks, sawhorse, planks and a hand cart.

const X0 := -3.6
const X1 := 1.0
const Z0 := -4.4
const Z1 := 1.2
const E := 3.5
const TOP := 6.9


func layout() -> void:
	free = true
	rng.seed = 32
	_cabin()
	around_camp(1.45)
	on_land(2, func() -> void: at_place(4.7, -1.4, 45, func() -> void: wood_shed(1.7, 1.2, 3.0)))
	on_land(4, func() -> void: at_place(-4.8, 3.4, 0, func() -> void: log_heap(1.6, 0.42, 3)))
	on_land(3, func() -> void:
		at_place(1.2, 5.4, 90, func() -> void: log_heap(1.9, 0.50, 3))
		_yard())
	shrink(Vector2.ZERO, 0.495)


func _cabin() -> void:
	var line := [Vector2(2.95, 2.95), Vector2(0, TOP)]
	var m := (X0 + X1) / 2
	bowed(line, m, Z0 - 0.5, Z1 + 0.6, false, WOOD_TILES, "minesolid", 4.4, Color(1.0, 0.95, 0.88), Color("96734f"), [-1.0, 1.0], 0.3)
	var w := log_walls(X0, X1, Z0, Z1, 0.7, E)
	for i: int in [0, 2]:
		under_bow(ROUND_GABLE, "granarysolid", w[i], line, E, 0.2)
	stack(m + 0.9, -3.0, 5.0, 8.4, 0.5)
	if lod == 2:
		return
	on_m(STRAP_DOOR, w[1], 1.9, 1.4, 0.35, 2.75, 0.12)
	on_m(BARRED_WINDOW, w[1], 4.2, 1.1, 1.2, 2.6, 0.08)
	hang(LIT_SHUTTERS, w[0], 3.6, 1.2, 1.5, 0.10)
	hang(LIT_SHUTTERS, w[2], 2.3, 1.2, 1.7, 0.10)
	hang(LIT_SHUTTERS, w[3], 2.8, 1.2, 1.7, 0.10)
	# Porch
	var p := [Vector3(-4.0, 2.55, 3.1), Vector3(-1.2, 2.55, 3.1), Vector3(-1.2, 3.6, Z1), Vector3(-4.0, 3.6, Z1)]
	m__(Rect2(WOOD_TILES.position, Vector2(96, 64)), p, Vector3(0, 1, 0.5), true, false, Color(1.0, 0.95, 0.88))
	poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.14, 0)), Vector3.DOWN, OAK_B.darkened(0.3))
	block("wood", -3.8, -1.3, -0.8, 0.4, Z1, 2.9, TIMBER, TIMBER_L, "wood")
	for x: float in [-3.7, -1.4]:
		timber(Vector3(x, 0.3, 2.8), Vector3(x, 2.6, 2.8), 0.22)
	on_m(STRAP_DOOR, w[0], 1.2, 1.3, 0.4, 2.6, 0.10)
	if lod == 0:
		block("plain", X1, X1 + 0.8, -0.8, 0.25, -1.6, 0.2, GREY_TRIM.darkened(0.1), GREY_TRIM)
		lamp(Vector3(X1 + 0.4, 2.0, 0.6))
	barrel(Vector3(1.7, -0.2, -3.7), 0.48, 1.4)
	if lod == 0:
		crate(1.75, -2.5, 0.0, 0.42)


func _yard() -> void:
	if lod == 2:
		return
	# Planks
	at_place(3.6, 3.2, 0, func() -> void: pile(1.3, 0.75, 0.6))
	# Sawhorse with a trunk
	at_place(5.2, 1.4, 45, func() -> void:
		log_(Vector3(-1.2, 1.25, 0), Vector3(1.2, 1.25, 0), 0.32)
		if lod == 0:
			for x: float in [-0.7, 0.7]:
				for s: float in [-1.0, 1.0]:
					pole(Vector3(x, -0.3, 0.6 * s), Vector3(x, 1.5, -0.4 * s), 0.09, 0.09, 3, TIMBER))
	stump(Vector3(6.4, 0, 3.6), 0.5)
	block_seat(Vector3(3.6, 0, 7.0), 0.6, 0.8)
	# Hand cart with logs
	at_place(4.6, 5.4, 20, func() -> void:
		for f in room(-0.95, 0.95, -0.6, 0.6):
			face("wood", [P(f, 0, 0.6, 0), P(f, f.len, 0.6, 0), P(f, f.len, 1.2, 0), P(f, 0, 1.2, 0)], f.n, TIMBER_L)
		for s: float in [-1.0, 1.0]:
			crop(WHEEL, [Vector3(-0.6 * s, -0.05, 0.68 * s), Vector3(0.6 * s, -0.05, 0.68 * s), Vector3(0.6 * s, 1.15, 0.68 * s), Vector3(-0.6 * s, 1.15, 0.68 * s)], Vector3(0, 0, s), true)
			if lod == 0:
				pole(Vector3(-0.9, 0.7, 0.4 * s), Vector3(-2.2, 0.1, 0.4 * s), 0.07, 0.06, 3, TIMBER)
		for z: float in [-0.3, 0.3] if lod == 0 else [0.0]:
			log_(Vector3(-1.0, 1.25, z), Vector3(1.05, 1.25, z), 0.3))
	if lod == 0:
		boulder(Vector3(7.1, 0, -0.2), 0.55)
		boulder(Vector3(-2.2, 0, 7.1), 0.6)
		fern(Vector3(-3.4, 0, 6.6), 1.6, 20)
