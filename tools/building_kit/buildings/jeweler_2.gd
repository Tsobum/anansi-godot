extends JewelParts
## Ringmaker: a timbered house over a stone shop under steep blue slates, with a stall at its side.

const X0 := -6.2
const X1 := 0.8
const Z0 := -5.6
const Z1 := 2.4
const Y := 4.6
const E := 8.8
const TOP := 16.0
const M := (X0 + X1) / 2


func layout() -> void:
	free = true
	rng.seed = 42
	var g := room(X0 + 0.4, X1 - 0.4, Z0 + 0.4, Z1 - 0.4)
	for f in g:
		rough(f, 0.0, Y)
	var w := room(X0, X1, Z0, Z1)
	for i in 4:
		if lod == 2:
			poly("", "plain", [P(w[i], 0, Y, 0), P(w[i], w[i].len, Y, 0), P(w[i], w[i].len, E, 0), P(w[i], 0, E, 0)], w[i].n, Color("d3bd92"))
			continue
		for k in 2:
			on_m(BARE_FRAME, w[i], w[i].len * (0.25 + 0.5 * k), w[i].len / 2, Y, E, 0.0, true)
		if lod == 0:
			timber(P(w[i], -0.1, Y, 0.02), P(w[i], w[i].len + 0.1, Y, 0.02), 0.42)
			for k in 4:
				var u: float = 0.7 + (w[i].len - 1.4) * k / 3.0
				pole(P(w[i], u, Y - 0.85, -0.4), P(w[i], u, Y - 0.1, 0.0), 0.15, 0.15, 3, OAK_B)
	if lod == 0:
		poly("", "plain", [Vector3(X0, Y, Z1), Vector3(X1, Y, Z1), Vector3(X1, Y, Z0), Vector3(X0, Y, Z0)], Vector3.DOWN, LOG_D.darkened(0.2))
	var line := [Vector2(4.7, 7.9), Vector2(2.7, 11.2), Vector2(0, TOP)]
	bowed(line, M, Z0 - 0.9, Z1 + 0.9, false, OLD_SLATE, "granarysolid", 5.5, SLATE_TINT, Color("5f6f86"), [-1.0, 1.0], 0.36)
	for i: int in [0, 2]:
		under_bow(ROUND_GABLE, "granarysolid", w[i], line, E, 0.25)
	spike(Vector3(M, TOP, Z1 + 0.8), 2.0)
	stack(M + 1.5, -3.6, 9.5, 16.4, 0.72)
	clay_pots(M + 1.5, -3.6, 16.4)
	if lod < 2:
		at_place(X1 - 0.9, -1.0, 90, func() -> void: jewel_dormer(1.9, 10.2, 11.9, 13.2, 1.4))
		at_place(X0 + 0.9, -1.8, 270, func() -> void: jewel_dormer(1.9, 10.2, 11.9, 13.2, 1.4))
	_openings(g, w)
	_stall()
	_things()
	shrink(Vector2.ZERO, 0.495)


func _openings(g: Array[Dictionary], w: Array[Dictionary]) -> void:
	if lod == 2:
		return
	for u: float in [2.0, 5.0]:
		g_wall(ARCH_LIGHT, w[0], u, 1.5)
	g_wall(ARCH_LIGHT, w[1], 1.6, 1.4)
	for i: int in [2, 3]:
		for u: float in [0.28, 0.72]:
			g_wall(ARCH_LIGHT, w[i], w[i].len * u, 1.4)
	on_m(STRAP_DOOR, g[0], 1.45, 1.9, 0.0, 3.5, 0.08)
	shop(SHELVES, g[0], 4.5, 2.6, 1.5, 3.4, 0.05)
	on_m(STRAP_DOOR, g[2], 4.7, 1.8, 0.0, 3.4, 0.08)
	hang(LIT_SHUTTERS, g[2], 1.7, 1.4, 1.9)
	hang(LIT_SHUTTERS, g[3], 2.0, 1.4, 1.9)
	hang(LIT_SHUTTERS, g[3], 5.2, 1.4, 1.9)
	# Shop window: a board with trays below, striped cloth above
	var f := g[0]
	var a := 3.0
	var b_ := 6.0
	pic(TRAYS, [P(f, a, 1.45, 0.95), P(f, b_, 1.45, 0.95), P(f, b_, 1.45, 0.0), P(f, a, 1.45, 0.0)], Vector3.UP, false, "scribesolid")
	poly("", "plain", [P(f, a, 1.2, 0.95), P(f, b_, 1.2, 0.95), P(f, b_, 1.45, 0.95), P(f, a, 1.45, 0.95)], f.n, TIMBER)
	on_m_quad([P(f, a - 0.1, 3.0, 1.35), P(f, b_ + 0.1, 3.0, 1.35), P(f, b_ + 0.1, 4.0, 0.05), P(f, a - 0.1, 4.0, 0.05)], f.n + Vector3.UP)
	wall_lamp(g[0], 0.15, 2.6)
	ivy(w[0], w[0].len - 0.5, 4.8, 9.0, 0.6, 3, 0.0, w[0].len)
	ivy(g[1], 0.5, 0.0, 4.4, 0.5, 3, 0.0, 2.0)


func on_m_quad(p: Array, out: Vector3) -> void:
	pic(STRIPED_CLOTH, p, out, true, "barracks")


func g_wall(cell: Rect2, f: Dictionary, u: float, w: float) -> void:
	on_wall(cell, f, u - w / 2, u + w / 2, Y + 0.7, Y + 0.7 + w * 2.0, 0.06, "granary")


## The stall: its gable looks to the right, over an open counter.
func _stall() -> void:
	var x0 := X1 - 0.6
	var x1 := 5.0
	var z0 := -3.4
	var z1 := 1.2
	var e := 4.5
	var line := [Vector2(3.0, 4.0), Vector2(1.7, 5.7), Vector2(0, 8.0)]
	bowed(line, (z0 + z1) / 2, x0, x1 + 0.7, true, OLD_SLATE, "granarysolid", 4.6, SLATE_TINT, Color("5f6f86"), [1.0], 0.3)
	var w := room(x0, x1, z0, z1)
	under_bow(LIT_GABLE, "barrackssolid", w[1], line, e, 0.2, Color.WHITE, Color("d3bd92"))
	for i: int in [0, 1, 2]:
		var f := w[i]
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, STONE_J)
		if lod == 2:
			poly("", "plain", [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, e, 0), P(f, 0, e, 0)], f.n, WINE if i == 1 else Color("d3bd92"))
		elif i == 1:
			pic(VELVET, [P(f, 0, 0.4, 0), P(f, f.len, 0.4, 0), P(f, f.len, e, 0), P(f, 0, e, 0)], f.n, false, "scribesolid")
		else:
			on_m(BARE_FRAME, f, f.len / 2, f.len, 0.0, e, 0.0, true)
	if lod == 2:
		return
	for q: Vector2 in [Vector2(x1, z0), Vector2(x1, z1)]:
		timber(Vector3(q.x, -1.0, q.y), Vector3(q.x, e, q.y), 0.42)
	timber(P(w[1], -0.3, e, 0.05), P(w[1], w[1].len + 0.3, e, 0.05), 0.42)
	necklaces(P(w[0], 0.9, 3.7, 0.25), P(w[0], w[0].len - 0.2, 3.7, 0.25), 1.6)
	# Cloth over the counter
	var c := [Vector3(7.5, 3.1, z1 + 0.1), Vector3(7.5, 3.1, z0 - 0.1), Vector3(x1, 4.5, z0 - 0.1), Vector3(x1, 4.5, z1 + 0.1)]
	var n := 3 if lod == 0 else 1
	for i in n:
		var l := float(i) / n
		var r := float(i + 1) / n
		var low := func(t: float, k: float) -> Vector3: return Vector3(0, -k * sin(PI * t), 0)
		var p := [c[0].lerp(c[1], l) + low.call(l, 0.4), c[0].lerp(c[1], r) + low.call(r, 0.4), c[3].lerp(c[2], r), c[3].lerp(c[2], l)]
		poly("", "plain", p, Vector3(0.4, 1, 0), TEAL_C.lightened(0.05 * (i % 2)))
		poly("", "plain", p, Vector3(-0.4, -1, 0), TEAL_C.darkened(0.35))
		if lod == 0:
			for s: float in [1.0, -1.0]:
				poly("", "plain", [p[0], p[1], p[0].lerp(p[1], 0.5) - Vector3(0, 0.55, 0)], Vector3(s, 0, 0), TEAL_C.darkened(0.08))
	if lod == 0:
		for z: float in [z0, z1]:
			timber(Vector3(x1, 2.4, z), Vector3(7.5, 3.1, z), 0.16)
	at_place(6.3, (z0 + z1) / 2, 90, func() -> void:
		ware_table(4.2, 1.7, 1.6, WINE)
		bust_(Vector3(-0.5, 1.62, -0.3), 1.3)
		bust_(Vector3(0.6, 1.62, -0.4), 1.3))


func _things() -> void:
	on_land(3, func() -> void:
		at_place(3.1, 3.3, 0, func() -> void:
			ware_table(3.6, 1.8, 1.7, NAVY, true)
			geode(Vector3(0.1, 1.72, -0.2), 1.15)
			if lod == 0:
				block("plain", -1.5, -0.4, 1.7, 1.95, -0.6, 0.2, TIMBER, TIMBER_L))
		gem_basket(Vector3(5.7, 0, 3.4), 0.68, 1.1)
		gem_basket(Vector3(4.9, 0, 5.2), 0.62, 0.9)
		barrel(Vector3(0.6, -0.2, 3.6), 0.55, 1.6))
	on_land(4, func() -> void:
		at_place(-6.0, 4.4, 15, func() -> void: chest(2.0, 1.2, 0.95))
		shrub(Vector3(-7.0, 0, 2.6), 1.0)
		gem_basket(Vector3(-2.2, 0, 3.6), 0.62, 0.8))
