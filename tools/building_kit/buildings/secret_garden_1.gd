extends TreeHouseParts
## Nursery: one old tree that carries a half-timbered house with two decks and, higher up, a thatched lookout.

const C := Vector2(-0.3, -0.2)
const F := 6.3           # floor of the house
const NEST := Vector2(-0.5, -2.7)
const N := 12.7          # floor of the lookout


func layout() -> void:
	if lod == 2:
		_far()
		return
	rng.seed = 5
	var fine := lod == 0
	glade([6.2, 6.9, 7.4, 6.6, 6.0, 6.8, 7.3, 6.5, 5.9, 6.6, 7.2, 6.7, 6.1, 6.6], 5)
	# The tree
	var trunk := [Vector3(C.x, DEEP, C.y), Vector3(C.x, 0.9, C.y), Vector3(C.x - 0.1, 2.8, C.y), Vector3(C.x, 4.6, C.y - 0.1), Vector3(C.x, 6.2, C.y - 0.3)]
	mossy(trunk, [2.6, 2.15, 1.65, 1.6, 2.1], 9 if fine else 6, BROWN, 0.12)
	mossy([Vector3(C.x, 5.8, -1.0), Vector3(-0.6, 9.2, -2.3), Vector3(NEST.x, N - 0.2, NEST.y)], [1.3, 1.05, 1.15], 7 if fine else 4, BROWN)
	roots_at(C, 8 if fine else 5, 2.0, 6.3, BROWN, 10.0, 52.0)
	_limbs()
	_house(fine)
	_lookout(fine)
	_way_up(fine)
	if not fine:
		return
	wood_().knot(at_(C, 78, 1.62, 3.9), at_(Vector2.ZERO, 78, 1, 0), 0.45, BROWN)
	wood_().knot(at_(C, 236, 1.66, 3.4), at_(Vector2.ZERO, 236, 1, 0), 0.4, BROWN)
	for m: Array in [[10.0, 3.4, 0.5], [16.0, 2.8, 0.4], [196.0, 2.9, 0.5], [204.0, 3.5, 0.38]]:     # shelf mushrooms
		var p := at_(C, m[0], 1.75, m[1])
		pole(p, p + Vector3(0, 0.16, 0), m[2], m[2] * 0.6, 6, Color("d39a6c"), true)
	mushroom(Vector3(-4.7, 0.05, 2.7), 1.5)
	mushroom(Vector3(-4.1, 0.05, 3.2), 0.9)
	mushroom(Vector3(3.9, 0.05, -4.1), 1.2)
	pot(Vector3(2.0, 0.05, 4.6), 1.0, Color("8f6fb0"))
	pot(Vector3(2.7, 0.05, 5.0), 0.8)


func _limbs() -> void:
	# Left and right as seen from the front corner; the view along the house stays open on both sides
	limb(at_(C, 135, 1.0, 4.6), at_(C, 135, 4.2, 5.7), at_(C, 137, 5.9, 8.0), 0.85, BROWN, [[Vector3(0, 0.5, 0), 1.95, 1.5], [Vector3(-1.2, -0.7, -1.3), 1.25, 0.95]])
	limb(at_(C, 318, 1.0, 4.6), at_(C, 316, 4.4, 5.6), at_(C, 314, 6.1, 7.4), 0.85, BROWN, [[Vector3(0, 0.4, 0), 1.75, 1.3], [Vector3(0.5, -0.6, 1.6), 1.1, 0.85]])
	limb(Vector3(-0.6, 9.4, -2.2), Vector3(-3.4, 10.9, 0.2), Vector3(-4.4, 13.2, 1.4), 0.75, BROWN, [[Vector3(-0.2, 0.7, 0.2), 2.5, 1.9], [Vector3(0.9, -0.5, 2.0), 1.6, 1.2], [Vector3(-1.6, -0.9, -1.9), 1.7, 1.25]])
	limb(Vector3(-0.4, 9.8, -2.4), Vector3(2.4, 10.6, -4.0), Vector3(4.2, 12.2, -4.7), 0.62, BROWN, [[Vector3(0.1, 0.5, 0), 2.05, 1.55], [Vector3(1.5, -0.6, 1.5), 1.45, 1.1]])
	if lod == 0:
		limb(Vector3(-0.7, 10.6, -2.6), Vector3(-2.2, 11.4, -4.4), Vector3(-3.0, 12.4, -5.6), 0.4, BROWN, [[Vector3(0, 0.3, 0), 1.35, 1.0]])
	hanging(WISTERIA, at_(C, 141, 6.7, 7.4), 1.5, 2.1)
	hanging(WISTERIA_2, at_(C, 309, 6.9, 7.0), 1.4, 1.9)
	hanging(WISTERIA, Vector3(-5.4, 12.2, -0.4), 1.4, 2.0)
	lantern(at_(C, 131, 5.5, 7.2), 1.0, 1.1)
	bucket(at_(C, 136, 4.9, 6.1), 1.9, Color("4f7f9a"))
	bucket(at_(C, 316, 5.5, 6.2), 1.7, Color("5b7d3b"))
	lantern(Vector3(-3.7, 11.3, 0.5), 0.9, 1.3)
	lantern(Vector3(3.2, 11.2, -4.2), 0.7, 0.9, true)
	lantern(Vector3(-2.8, 10.4, -0.4), 0.7, 0.8, true)
	# Rope ladder and hammock under the right limb
	var l := at_(C, 316, 6.0, 6.7)
	var s := Vector3(0.45, 0, 0.45)
	pic(ROPE_LADDER, [Vector3(l.x, 0.1, l.z) - s, Vector3(l.x, 0.1, l.z) + s, l + s, l - s], Vector3(1, 0, -1), true, "villa")
	var h0 := at_(C, 306, 1.9, 4.5)
	var h1 := at_(C, 312, 5.0, 5.6)
	pic(HAMMOCK, [h0 - Vector3(0, 1.9, 0), h1 - Vector3(0, 1.9, 0), h1, h0], (h1 - h0).cross(Vector3.UP), true, "villa")


func _house(fine: bool) -> void:
	var x0 := -2.4
	var x1 := 1.9
	var z0 := -2.9
	var z1 := 2.9
	# Decks: a wide one on the right, a narrow one on the left; boards all the way under the house
	block("plain", -4.5, 4.5, F - 0.35, F, z0 - 0.1, z1 + 0.1, LOG_D.lightened(0.1), Color(1.12, 1.06, 0.98), "wood")
	poly("", "plain", [Vector3(-4.5, F - 0.35, z1), Vector3(4.5, F - 0.35, z1), Vector3(4.5, F - 0.35, z0), Vector3(-4.5, F - 0.35, z0)], Vector3.DOWN, LOG_D.darkened(0.2))
	for r: Array in [[Vector2(1.95, 2.95), Vector2(4.45, 2.95)], [Vector2(4.45, 2.95), Vector2(4.45, -2.95)], [Vector2(4.45, -2.95), Vector2(1.95, -2.95)], [Vector2(-2.45, -2.95), Vector2(-4.45, -2.95)], [Vector2(-4.45, -2.95), Vector2(-4.45, 2.95)], [Vector2(-4.45, 2.95), Vector2(-2.45, 2.95)]]:
		var f := frame(r[0], r[1], Vector2.ZERO)
		bars(P(f, 0, F, 0), P(f, f.len, F, 0), f.n, 1.0)
		if fine:
			pole(v3(r[0], F), v3(r[0], F + 1.15), 0.12, 0.11, 4, SHED, true)
	if fine:
		for q: Array in [[4.0, 2.4], [4.0, -2.4], [-4.0, 2.4], [-4.0, -2.4], [0.4, 2.7], [0.4, -2.8]]:
			pole(Vector3(q[0] * 0.38, F - 2.3, q[1] * 0.38), Vector3(q[0], F - 0.3, q[1]), 0.16, 0.16, 3, LOG_D)
	var g := room(x0, x1, z0, z1)
	timbered(x0, x1, z0, z1, F, F + 2.7, ["pp", "ppp", "pp", "ppp"])
	var e := F + 2.7
	var top := e + 3.3
	pitched(x0, x1, z0, z1, e, top, false, "shingles", Color.WHITE, 0.5)
	for i: int in [0, 2]:
		gable(FRAME_GABLE, "hallsolid", g[i], e - 0.05, top)
	# Front: great coloured window with a flower box, a small rose above. Right: round door between two round windows
	villa(ROSE_WINDOW, g[0], 1.15, 3.15, F + 0.55, F + 2.55)
	villa(ROSE_WINDOW, g[0], 1.7, 2.6, e + 0.55, e + 1.45, 0.08)
	_flower_box(g[0], 1.2, 3.1, F + 0.35)
	villa(ROUND_DOOR, g[1], 2.2, 3.6, F, F + 2.2)
	for u: float in [0.8, 4.1]:
		villa(ROSE_WINDOW, g[1], u, u + 0.95, F + 0.9, F + 1.85)
	# Behind: a plain window; left: lean-to with a water barrel
	hall(LIGHT, g[2], 1.5, 2.8, F + 0.7, F + 2.1, 0.06, true)
	var k := room(-3.9, x0, -1.9, 0.9)
	for i: int in [0, 2, 3]:
		hall(FRAME_WALL if i != 3 else FRAME_WINDOW, k[i], 0, k[i].len, F, F + 1.6, 0.0, true)
	face("shingles", [Vector3(-4.2, F + 1.4, -2.2), Vector3(-4.2, F + 1.4, 1.2), Vector3(x0, F + 2.75, 1.2), Vector3(x0, F + 2.75, -2.2)], Vector3(-1, 1, 0), Color(0.95, 0.92, 0.9))
	for i: int in [0, 2]:
		var z := 0.9 if i == 0 else -1.9
		poly("", "plaster", [Vector3(-3.9, F + 1.5, z), Vector3(x0, F + 1.5, z), Vector3(x0, F + 2.6, z)], Vector3(0, 0, z), Color.WHITE)
	villa(AMBER_WINDOW, g[3], 4.6, 5.4, F + 0.8, F + 1.9)
	# Dormers on both slopes, stove pipe
	for s: float in [1.0, -1.0]:
		var cx := (x0 + x1) / 2.0
		var d := room(cx, cx + 1.75, 0.0, 1.5) if s > 0 else room(cx - 1.75, cx, -1.0, 0.5)
		var w: Dictionary = d[1] if s > 0 else d[3]
		var mid := 0.75 if s > 0 else -0.25
		villa(STAINED, w, 0.3, 1.2, e + 0.55, e + 1.75, 0.05)
		wall("plaster", w, e + 0.4, e + 1.7)
		gable(FRAME_GABLE, "hallsolid", w, e + 1.65, e + 2.5)
		for i: int in [0, 2]:
			poly("", "plaster", [Vector3(cx + 1.75 * s, e + 0.4, mid + (0.75 if i == 0 else -0.75)), Vector3(cx + 1.75 * s, e + 1.7, mid + (0.75 if i == 0 else -0.75)), Vector3(cx + 0.95 * s, e + 1.7, mid + (0.75 if i == 0 else -0.75))], Vector3(0, 0, 1 if i == 0 else -1), Color.WHITE)
		pitched(minf(cx + 0.3 * s, cx + 1.75 * s), maxf(cx + 0.3 * s, cx + 1.75 * s), mid - 0.75, mid + 0.75, e + 1.7, e + 2.5, true, "shingles", Color(1.05, 0.98, 0.96), 0.22, [s])
	pole(Vector3(0.75, e + 1.2, 2.0), Vector3(0.75, top + 0.3, 2.0), 0.2, 0.2, 5 if fine else 4, IRON)
	pole(Vector3(0.75, top + 0.35, 2.0), Vector3(0.75, top + 0.75, 2.0), 0.36, 0.0, 5 if fine else 4, IRON.darkened(0.15))
	vine(C, 2.05, 88, 60, 2.2, F - 0.3, 3)
	pic(VINE, [Vector3(1.55, F + 0.1, 2.98), Vector3(1.55, F + 2.6, 2.98), Vector3(1.0, F + 2.6, 2.98), Vector3(1.0, F + 0.1, 2.98)], Vector3.BACK, false, "villa")
	if not fine:
		return
	barrel(Vector3(-3.2, F, 1.75), 0.42, 1.05)
	pot(Vector3(2.45, F, -1.6), 1.15, Color("5f8a45"))
	pot(Vector3(2.4, F, -0.7), 0.8)
	for m: Array in [[0.9, 0.9, 0.7], [-1.2, 2.2, 0.6], [0.6, -2.0, 0.8], [-1.4, -2.3, 0.7]]:     # moss on the tiles
		var side: float = signf(m[0] + 0.25)
		var t: float = absf(m[0] + 0.25) / 2.15
		var y: float = lerpf(top, e, t) + 0.06
		var q: Vector3 = Vector3(side, -3.3 / 2.15, 0).normalized() * float(m[2])
		var o := Vector3(m[0], y, m[1])
		poly("", "plain", [o - q, o + Vector3(0, 0, m[2] * 0.9), o + q * 1.2, o - Vector3(0, 0, m[2] * 0.7)], Vector3(side, 0.6, 0), MOSS)


func _flower_box(f: Dictionary, u0: float, u1: float, y: float) -> void:
	for d: Array in [[0.42, f.n]]:
		poly("", "wood", [P(f, u0, y, d[0]), P(f, u1, y, d[0]), P(f, u1, y + 0.35, d[0]), P(f, u0, y + 0.35, d[0])], d[1], Color.WHITE)
	pic(ROSES if lod > 0 else ROSES, [P(f, u0 - 0.05, y + 0.05, 0.5), P(f, u1 + 0.05, y + 0.05, 0.5), P(f, u1, y + 0.65, 0.3), P(f, u0, y + 0.65, 0.3)], f.n + Vector3.UP, false, "hall")


func _lookout(fine: bool) -> void:
	deck(NEST, 2.75, N, [[108, 150]], RAILING)
	var sides := 6
	var r := 1.75
	var h := 2.0
	for i in sides:
		var a := 60.0 * i
		var f := frame(Vector2(at_(NEST, a, r, 0).x, at_(NEST, a, r, 0).z), Vector2(at_(NEST, a + 60, r, 0).x, at_(NEST, a + 60, r, 0).z), NEST)
		if i % 2 == 0:     # open arch over a counter
			wall("wood", f, N, N + 0.8, Color(1.15, 1.08, 1.0))
			poly("", "plain", [P(f, 0, N + 1.65, 0), P(f, f.len, N + 1.65, 0), P(f, f.len, N + h, 0), P(f, 0, N + h, 0)], f.n, LOG)
		else:
			hall(FRAME_WALL, f, 0, f.len, N, N + h, 0.0, true)
			villa(STAINED, f, f.len / 2 - 0.4, f.len / 2 + 0.4, N + 0.75, N + 1.85)
		pole(at_(NEST, a, r, N), at_(NEST, a, r, N + h), 0.13, 0.13, 4 if fine else 3, SHED)
	flat_disc(NEST, r, N + 0.75, 6, true, LOG_D.darkened(0.35))
	# Thatch in two skirts, leaves on top, a tied tip
	round_roof(NEST, [[2.65, N + 1.6], [1.55, N + 2.9], [0.3, N + 4.4]], 8 if fine else 6, part_of(THATCH, 0.0, 0.4), "extras")
	for i in 8 if fine else 6:
		var a := 360.0 * i / (8 if fine else 6)
		var z := 360.0 * (i + 1) / (8 if fine else 6)
		poly("", "plain", [at_(NEST, a, 2.35, N + 1.78), at_(NEST, z, 2.35, N + 1.78), at_(NEST, 0, 0.0, N + 4.2)], at_(Vector2.ZERO, (a + z) / 2, 1, 0.7), STRAW.darkened(0.12))
	flat_disc(NEST, 2.35, N + 1.75, 6, false, STRAW.darkened(0.45))
	pole(at_(NEST, 0, 0, N + 4.2), at_(NEST, 0, 0, N + 4.8), 0.32, 0.18, 5, LOG_D)
	pole(at_(NEST, 0, 0, N + 4.8), at_(NEST, 0, 0, N + 5.4), 0.16, 0.4, 5, STRAW, true)
	leaf = 1.0
	for i in 12 if fine else 6:
		var a := 137.5 * i
		var q: float = 0.35 + 0.1 * i if fine else 0.6
		var y := N + 4.88 - q * 1.2
		var o := at_(Vector2.ZERO, a, 1.0, 0.0)
		var s := Vector3(-o.z, 0, o.x) * 0.24
		var p := at_(NEST, a, q, y)
		var e := o * 0.75 + Vector3(0, -0.75, 0)
		poly("", "plain", [p, p + e * 0.5 + s, p + e, p + e * 0.5 - s], o + Vector3(0, 0.8, 0), Color("7fa044") if i % 2 == 0 else Color("6a8f3c"))
	leaf = 0.0
	if fine:
		for a: float in [30.0, 150.0, 270.0]:
			lantern(at_(NEST, a, 2.35, N + 1.75), 0.15, 0.75)
		# Spyglass
		var t := at_(NEST, 28, 2.15, N)
		for a: float in [0.0, 120.0, 240.0]:
			pole(t + at_(Vector2.ZERO, a, 0.32, 0), t + Vector3(0, 1.0, 0), 0.04, 0.04, 3, LOG_D)
		pole(t + Vector3(-0.35, 0.85, 0.0), t + Vector3(0.55, 1.4, 0.35), 0.1, 0.17, 6, BRASS.lightened(0.1), true)
	# Rope bridge to the big left limb
	bridge(at_(NEST, 129, 2.7, N), Vector3(-3.7, N - 0.1, 1.2), 0.9, 0.3)


func _way_up(fine: bool) -> void:
	# Door in the trunk, a small porch, steps down to the front; stairs wind up to the left and round the back
	var f := frame(Vector2(at_(C, 64, 2.02, 0).x, at_(C, 64, 2.02, 0).z), Vector2(at_(C, 26, 2.02, 0).x, at_(C, 26, 2.02, 0).z), C)
	arch_door(f, f.len / 2, 0.72, 1.3, 2.2, 0.4, 0.06)
	villa(ROUND_DOOR, f, f.len / 2 - 0.62, f.len / 2 + 0.62, 1.3, 3.35, 0.12)
	var n := 5 if fine else 3
	for i in n:
		var a := lerpf(18, 88, float(i) / n)
		var z := lerpf(18, 88, float(i + 1) / n)
		poly("", "wood", [at_(C, a, 1.7, 1.3), at_(C, z, 1.7, 1.3), at_(C, z, 3.5, 1.3), at_(C, a, 3.5, 1.3)], Vector3.UP, Color(1.15, 1.08, 1.0))
		poly("", "plain", [at_(C, a, 3.5, 1.0), at_(C, z, 3.5, 1.0), at_(C, z, 3.5, 1.3), at_(C, a, 3.5, 1.3)], at_(Vector2.ZERO, (a + z) / 2, 1, 0), LOG_D)
	for a: float in [24.0, 82.0]:
		pole(at_(C, a, 3.3, DEEP * 0.5), at_(C, a, 3.3, 1.3), 0.13, 0.13, 3, SHED)
	steps_down(at_(C, 40, 3.4, 1.3), at_(Vector2.ZERO, 40, 1, 0), 1.5, 1.3, 4)
	winding(C, 1.6, 3.4, 88, 168, 1.3, 3.5, 7, 2)
	winding(C, 1.6, 3.3, 168, 262, 3.5, F - 0.4, 8, 1)
	if fine:
		lantern(at_(C, 72, 2.3, 3.5), 0.1, 0.8)
		var l := at_(C, 160, 3.5, 3.4)
		var o := at_(Vector2.ZERO, 160, 1, 0)
		var s := Vector3(-o.z, 0, o.x) * 0.4
		var foot := Vector3(l.x, 0, l.z) + o * 1.0
		pic(LADDER, [foot + s, foot - s, l - s, l + s], o, true)
	flags(at_(C, 330, 3.4, 5.6), at_(C, 316, 5.2, 6.2))


func _far() -> void:
	var t := wood_()
	t.wood([Vector3(C.x, DEEP, C.y), Vector3(C.x, 2.6, C.y), Vector3(C.x, 6.2, C.y)], [3.0, 1.8, 1.9], 5, BROWN)
	t.wood([Vector3(C.x, 6.0, -1.0), Vector3(NEST.x, N, NEST.y)], [1.4, 1.1], 3, BROWN)
	for i in 5:
		t.wood([at_(C, 72.0 * i + 20, 1.4, 1.4), at_(C, 72.0 * i + 20, 5.6, -0.2)], [0.9, 0.1], 3, BROWN)
	block("plain", -4.5, 4.5, F - 0.4, F + 0.5, -3.0, 3.0, LOG, LOG.lightened(0.15))
	block("plain", -2.4, 1.9, F, F + 2.7, -2.9, 2.9, Color("cbb794"), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-0.25 + 2.65 * s, F + 1.95, 3.4), Vector3(-0.25 + 2.65 * s, F + 1.95, -3.4), Vector3(-0.25, F + 6.0, -3.4), Vector3(-0.25, F + 6.0, 3.4)], Vector3(s, 1, 0), Color("b2583a"))
		poly("", "plain", [Vector3(-2.4, F + 2.6, 2.92 * s), Vector3(1.9, F + 2.6, 2.92 * s), Vector3(-0.25, F + 5.9, 2.92 * s)], Vector3(0, 0, s), Color("cbb794"))
	pole(at_(NEST, 0, 0, N - 0.2), at_(NEST, 0, 0, N + 0.7), 2.7, 2.7, 6, LOG, true)
	pole(at_(NEST, 0, 0, N + 0.5), at_(NEST, 0, 0, N + 2.0), 1.7, 1.7, 5, Color("cbb794"))
	pole(at_(NEST, 0, 0, N + 1.6), at_(NEST, 0, 0, N + 5.0), 2.6, 0.1, 6, STRAW)
	winding(C, 1.6, 3.4, 60, 200, 0.6, 4.0, 4)
	for c: Array in [[at_(C, 137, 5.9, 8.4), 2.2], [at_(C, 314, 6.0, 7.7), 2.0], [Vector3(-4.4, 13.7, 1.3), 2.9], [Vector3(4.4, 12.5, -4.4), 2.4]]:
		ball(c[0], c[1])
		t.wood([Vector3(-0.4, c[0].y - 3.0, -1.2), c[0]], [0.6, 0.2], 3, BROWN)
