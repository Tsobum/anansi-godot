extends CampParts
## Warden's Grove: a log hut, a hut of moss and a timbered one around a paved circle with a fire, fenced in front, under tall old trees.


func layout() -> void:
	free = true
	rng.seed = 33
	around_camp(2.05)
	on_land(4, func() -> void: at_place(-3.2, 3.0, 90, func() -> void: _log_hut()))
	on_land(1, func() -> void: at_place(-2.5, -2.5, 45, func() -> void: _moss_hut()))
	on_land(2, func() -> void: at_place(3.2, -3.0, 0, func() -> void: _timber_hut()))
	on_land(3, func() -> void:
		_circle()
		_yard())
	shrink(Vector2.ZERO, 0.495)


## Door towards local +z, ridge along x.
func _log_hut() -> void:
	var line := [Vector2(2.0, 2.05), Vector2(0, 4.5)]
	bowed(line, 0.0, -2.1, 2.1, true, WOOD_TILES, "minesolid", 3.8, Color(1.0, 0.95, 0.88), Color("96734f"), [-1.0, 1.0], 0.26)
	var w := log_walls(-1.7, 1.7, -1.5, 1.5, 0.4, 2.4)
	for i: int in [1, 3]:
		under_bow(PLANKS_, "millsolid", w[i], line, 2.4, 0.15, Color.WHITE, TIMBER)
	stack(-0.9, -0.9, 3.0, 5.4, 0.34)
	if lod == 2:
		return
	on_m(STRAP_DOOR, w[0], 2.3, 1.0, 0.3, 2.1, 0.12)
	hang(LIT_SHUTTERS, w[0], 0.95, 0.95, 1.1, 0.12)
	hang(LIT_SHUTTERS, w[1], 1.5, 0.95, 1.2, 0.12)
	hang(LIT_SHUTTERS, w[2], 1.7, 0.95, 1.2, 0.12)
	hang(LIT_SHUTTERS, w[3], 1.5, 0.95, 1.2, 0.12)
	if lod == 0:
		block("wood", 0.0, 1.2, -0.5, 0.25, 1.6, 2.2, TIMBER, TIMBER_L, "wood")


func _moss_hut() -> void:
	var line := [Vector2(2.35, 0.7), Vector2(1.7, 2.4), Vector2(0.8, 3.9), Vector2(0, 4.4)]
	bowed(line, 0.0, -2.2, 1.9, false, MOSS_ROOF, "keepsolid", 4.0, Color.WHITE, Color("7d8848"), [1.0], 0.34)
	for q: Array in [[1.5, 1.0], [-2.1, -1.0]]:
		var f := frame(Vector2(-2.05 * q[1], q[0]), Vector2(2.05 * q[1], q[0]), Vector2(0, 0))
		under_bow(MOSS_ROOF, "keepsolid", f, line, 0.0, 0.15, Color(0.82, 0.86, 0.80), Color("66733f"))
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, Color("66733f"))
		if q[1] > 0.0 and lod < 2:
			on_m(STRAP_DOOR, f, 2.05, 1.35, 0.0, 2.6, 0.12)
	if lod == 0:
		leaf = 1.0
		for x: float in [-1.5, 1.5]:      # leaves that hang over its edge
			pic(FERN, [Vector3(x - 0.8, 0, 1.9), Vector3(x + 0.8, 0, 1.9), Vector3(x + 0.8, 1.2, 1.75), Vector3(x - 0.8, 1.2, 1.75)], Vector3(0, 0, 1), true, "woods")
		leaf = 0.0
		block("wood", 1.9, 2.7, 0.4, 0.55, 2.0, 2.5, TIMBER, TIMBER_L, "wood")


## Gable with the door towards local +z.
func _timber_hut() -> void:
	var line := [Vector2(2.0, 1.9), Vector2(0, 4.7)]
	bowed(line, 0.0, -2.0, 2.0, false, MOSS_ROOF, "keepsolid", 4.0, Color.WHITE, Color("7d8848"), [-1.0, 1.0], 0.26)
	var w := room(-1.5, 1.5, -1.6, 1.6)
	for i in 4:
		poly("", "plain", [P(w[i], 0, ROOT, 0), P(w[i], w[i].len, ROOT, 0), P(w[i], w[i].len, 0, 0), P(w[i], 0, 0, 0)], w[i].n, Color("9b948a"))
		if lod == 2:
			poly("", "plain", [P(w[i], 0, 0, 0), P(w[i], w[i].len, 0, 0), P(w[i], w[i].len, 2.4, 0), P(w[i], 0, 2.4, 0)], w[i].n, Color("c4ab86"))
		else:
			on_m(BARE_FRAME, w[i], w[i].len / 2, w[i].len, 0.0, 2.4, 0.0, true)
	for i: int in [0, 2]:
		under_bow(ROUND_GABLE, "granarysolid", w[i], line, 2.4, 0.15)
	if lod == 2:
		return
	on_m(STRAP_DOOR, w[0], 0.95, 1.1, 0.1, 2.1, 0.07)
	hang(LIT_SHUTTERS, w[0], 2.3, 0.95, 0.95, 0.07)
	hang(LIT_SHUTTERS, w[1], 1.6, 0.95, 1.1, 0.07)
	hang(LIT_SHUTTERS, w[3], 1.6, 0.95, 1.1, 0.07)


func _circle() -> void:
	var c := Vector2(2.6, 2.6)
	var n := [14, 10, 6][lod] as int
	var m := RING_STONES.get_center()
	var at := range(n).map(func(i: int) -> Vector3: return polar(c, 2.75, 360.0 * i / n, 0.10))
	if lod < 2:
		poly("", "keepsolid", at, Vector3.UP, Color.WHITE, range(n).map(func(i: int) -> Vector2: return (m + Vector2.from_angle(TAU * i / n) * 46.0) / 512.0))
	else:
		poly("", "plain", at, Vector3.UP, Color("a9a496"))
	for i in n:
		poly("", "plain", [at[i] - Vector3(0, 0.6, 0), at[(i + 1) % n] - Vector3(0, 0.6, 0), at[(i + 1) % n], at[i]], polar(O_C, 1.0, 360.0 * (i + 0.5) / n), Color("8c867a"))
	at_place(c.x, c.y, 0, func() -> void: campfire(0.95), 0.1)
	for i in 8:
		var p := polar(c, 2.05, 45.0 * i + 22.0, 0.1)
		if lod == 0 or i % 2 == 0:
			block_seat(p, 0.32, 0.6)


func _yard() -> void:
	pole_fence([Vector2(-3.4, 7.6), Vector2(0.4, 7.6), Vector2(3.6, 7.3)])
	pole_fence([Vector2(7.3, 3.6), Vector2(7.6, 0.4), Vector2(7.6, -2.2)])
	if lod == 2:
		return
	barrel(Vector3(-2.6, -0.2, 6.6), 0.5, 1.5)
	barrel(Vector3(-1.4, -0.2, 6.8), 0.42, 1.1)
	at_place(6.4, 6.0, 45, func() -> void: work_table(1.9, 0.9, 0.95))
	if lod == 0:
		barrel(Vector3(-2.6, 1.3, 6.6), 0.36, 0.95)
		lamp(Vector3(6.8, 1.0, 5.6))
		crate(5.2, 0.0 - 0.5, 0.0, 0.36)
		boulder(Vector3(5.2, 0, 7.2), 0.5)
		fern(Vector3(-4.8, 0, 7.2), 1.3, 20)
	# Washing on a line between the huts
	if lod == 0:
		var a := Vector3(-0.2, 0, -2.4)
		var z := Vector3(1.2, 0, -4.6)
		for q: Vector3 in [a, z]:
			pole(q - Vector3(0, 0.8, 0), q + Vector3(0, 2.9, 0), 0.09, 0.08, 3, TIMBER)
		strand(a + Vector3(0, 2.8, 0), z + Vector3(0, 2.8, 0))
		for k: float in [0.2, 0.58]:
			var p := a.lerp(z, k) + Vector3(0, 2.75, 0)
			var q := a.lerp(z, k + 0.24) + Vector3(0, 2.75, 0)
			for s: float in [1.0, -1.0]:
				poly("", "plain", [p - Vector3(0, 1.2, 0), q - Vector3(0, 1.2, 0), q, p], (q - p).cross(Vector3.UP) * s, CLOTH_C)
