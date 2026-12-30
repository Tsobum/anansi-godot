extends TreeHouseParts
## Nursery: a plank cabin on a small deck in the arms of one great tree, with flowers all around its foot, a ladder and a swing.
## The house stands in front of the trunk (+X +Z); from behind the trunk and its three arms stand before the house.

const C := Vector2(-0.9, -0.9)
const F := 5.6           # the deck


func layout() -> void:
	if lod == 2:
		_far()
		return
	rng.seed = 14
	var fine := lod == 0
	glade([5.6, 6.2, 6.6, 6.0, 5.4, 6.0, 6.6, 6.1, 5.5, 6.1, 6.6, 5.9], 14)
	# One mighty trunk; at the deck it leans back and parts into three arms
	mossy([Vector3(C.x, DEEP, C.y), Vector3(C.x, 0.9, C.y), Vector3(C.x, 2.6, C.y), Vector3(C.x - 0.2, 4.4, C.y - 0.2), Vector3(C.x - 1.0, 6.2, C.y - 1.0)], [2.7, 2.2, 1.75, 1.75, 1.6], 9 if fine else 6, BROWN, 0.1)
	mossy([Vector3(-1.9, 5.9, -1.9), Vector3(-2.4, 8.4, -2.4), Vector3(-2.2, 11.6, -2.2)], [1.35, 0.95, 0.6], 7 if fine else 4, BROWN)
	roots_at(C, 9 if fine else 6, 2.1, 6.0, BROWN, 0.0)
	_crown()
	_cabin(fine)
	_low_limbs(fine)
	_flowers(fine)


func _crown() -> void:
	# The great dome of leaves stands behind and beside the house, so that the roof stays free
	var arms := [
		[Vector3(-2.0, 6.0, -1.4), Vector3(-4.0, 8.2, 0.6), Vector3(-4.6, 10.0, 1.8), 0.72, [[Vector3(0.0, 0.7, 0.3), 2.2, 1.7], [Vector3(-0.6, -0.9, 1.9), 1.7, 1.25], [Vector3(-0.8, 1.6, -2.1), 2.0, 1.5]]],
		[Vector3(-1.4, 6.0, -2.0), Vector3(0.6, 8.2, -4.0), Vector3(1.8, 10.0, -4.6), 0.72, [[Vector3(0.3, 0.7, 0.0), 2.2, 1.7], [Vector3(1.9, -0.9, -0.6), 1.7, 1.25], [Vector3(-2.1, 1.6, -0.8), 2.0, 1.5]]],
		[Vector3(-2.3, 9.0, -2.3), Vector3(-2.4, 10.8, -2.4), Vector3(-2.4, 12.6, -2.4), 0.5, [[Vector3(0.3, 0.8, 0.3), 2.7, 2.0]]],
		[Vector3(-2.3, 9.6, -2.4), Vector3(-3.2, 11.0, -3.2), Vector3(-3.7, 12.0, -3.7), 0.42, [[Vector3(-0.2, 0.7, -0.2), 2.1, 1.5]]]]
	for a: Array in arms:
		limb(a[0], a[1], a[2], a[3], BROWN, a[4])
	if lod > 0:
		return
	limb(Vector3(-2.2, 10.2, -2.2), Vector3(-1.4, 11.0, -0.6), Vector3(-1.2, 11.9, 0.4), 0.32, BROWN, [[Vector3(-0.2, 0.3, 0.0), 1.5, 1.1]])
	limb(Vector3(-2.2, 10.2, -2.2), Vector3(-0.6, 11.0, -1.4), Vector3(0.4, 11.9, -1.2), 0.32, BROWN, [[Vector3(0.0, 0.2, -0.2), 1.5, 1.1]])


func _cabin(fine: bool) -> void:
	# Deck around the front corner, on slanting props
	var d0 := -1.9
	var d1 := 4.3
	block("plain", d0, d1, F - 0.35, F, d0, d1, LOG_D.lightened(0.12), Color(1.18, 1.10, 1.0), "wood")
	poly("", "plain", [Vector3(d0, F - 0.35, d1), Vector3(d1, F - 0.35, d1), Vector3(d1, F - 0.35, d0), Vector3(d0, F - 0.35, d0)], Vector3.DOWN, LOG_D.darkened(0.2))
	for r: Array in [[Vector2(-1.85, 4.25), Vector2(-0.6, 4.25)], [Vector2(0.7, 4.25), Vector2(4.25, 4.25)], [Vector2(4.25, 4.25), Vector2(4.25, 2.7)], [Vector2(4.25, 1.2), Vector2(4.25, -1.85)], [Vector2(4.25, -1.85), Vector2(2.9, -1.85)], [Vector2(-1.85, 2.9), Vector2(-1.85, 4.25)]]:
		var f := frame(r[0], r[1], Vector2(1.2, 1.2))
		bars(P(f, 0, F, 0), P(f, f.len, F, 0), f.n, 1.0)
		if fine:
			for u: float in [0.0, f.len]:
				pole(P(f, u, F, 0), P(f, u, F + 1.15, 0), 0.13, 0.12, 4, SHED, true)
	for q: Array in [[3.7, 3.7], [3.8, -0.9], [-0.9, 3.8]]:
		pole(Vector3(q[0] * 0.3 - 0.3, F - 2.7, q[1] * 0.3 - 0.3), Vector3(q[0], F - 0.3, q[1]), 0.18, 0.18, 4 if fine else 3, LOG)
	# Cabin of planks, its gable with the door to the right
	var x0 := -1.4
	var x1 := 2.7
	var z0 := -1.2
	var z1 := 2.4
	var e := F + 2.35
	var top := e + 2.2
	var g := room(x0, x1, z0, z1)
	for f in g:
		for k in 2:     # light boards
			var u: float = f.len * k / 2.0
			on_wall(BOARDS, f, u, u + f.len / 2.0, F, e, 0.0, "villasolid")
		if fine:
			pole(P(f, 0, F, 0), P(f, 0, e, 0), 0.13, 0.13, 4, SHED)
	pitched(x0, x1, z0, z1, e, top, true, "shingles", Color(1.0, 0.94, 0.88), 0.45, [-1.0, 1.0], SHED)
	for i: int in [1, 3]:
		var f: Dictionary = g[i]
		poly("", "villasolid", [P(f, 0, e - 0.05, 0), P(f, f.len, e - 0.05, 0), P(f, f.len / 2, top, 0)], f.n, Color(0.95, 0.92, 0.88), [Vector2(162, 178) / 512, Vector2(162, 302) / 512, Vector2(250, 240) / 512])     # upright boards
		window(f, f.len / 2 - 0.42, f.len / 2 + 0.42, e + 0.3, e + 1.1)
	# Front gable: door and a window with a box. Side: window with shutters. Behind: a window as well
	on_wall(part_of(PLANK_GATE, 0.0, 0.5), g[1], 0.75, 1.75, F, F + 1.95, 0.07, "hallsolid")
	window(g[1], 2.3, 3.2, F + 0.85, F + 1.75)
	flower_box(g[1], 2.2, 3.3, F + 0.5)
	window(g[0], 1.5, 2.6, F + 0.8, F + 1.8)
	flower_box(g[0], 1.35, 2.75, F + 0.45)
	for u: float in [1.02, 2.63]:
		wall("wood", g[0], F + 0.8, F + 1.8, Color(0.92, 0.80, 0.68), u, u + 0.45, 0.1)
	window(g[2], 0.6, 1.5, F + 0.85, F + 1.75)
	# Stove pipe on the front slope
	pole(Vector3(0.0, e + 0.6, 1.9), Vector3(0.0, F + 4.35, 1.9), 0.2, 0.2, 5 if fine else 4, IRON.lightened(0.1))
	pole(Vector3(0.0, F + 4.4, 1.9), Vector3(0.0, F + 4.7, 1.9), 0.34, 0.0, 5 if fine else 4, IRON)
	# Ladder to the gap in the rail
	var foot := Vector3(-0.35, 0.05, 6.3)
	var head := Vector3(0.05, F + 0.75, 4.4)
	var s := Vector3(0.5, 0, 0)
	pic(LADDER, [foot - s, foot + s, head + s, head - s], Vector3(0, 0.3, 1), true)
	if not fine:
		return
	for k: float in [-1.0, 1.0]:
		pole(foot + s * k * 0.86 - Vector3(0, 0.3, 0), head + s * k * 0.86, 0.09, 0.09, 3, LOG)
	lantern(P(g[1], 0.4, F + 2.2, 0.35), 0.08, 0.95)
	pot(Vector3(3.6, F, 3.6), 1.15, Color("d07a90"))
	pot(Vector3(3.7, F, -1.2), 1.25, Color("6c9444"))
	barrel(Vector3(-1.4, F, 3.5), 0.32, 0.75)
	vine(Vector2(1.7, 2.4), 1.05, 90, 88, F + 0.4, F + 0.5, 1)
	for m: Array in [[1.5, 0.9, 0.7], [0.6, 1.5, 0.5]]:     # moss on the shingles
		var o := Vector3(m[0], lerpf(top, e, absf(m[1] - 0.6) / 1.8) + 0.06, m[1])
		var q := Vector3(0, -1.22, 1).normalized() * float(m[2])
		poly("", "plain", [o - q, o + Vector3(m[2], 0, 0), o + q, o - Vector3(m[2] * 0.8, 0, 0)], Vector3(0, 1, 1), MOSS.darkened(0.18))


func window(f: Dictionary, u0: float, u1: float, y0: float, y1: float) -> void:
	on_wall(SHUTTERS, f, u0, u1, y0, y1, 0.07, "cropsolid")


func _low_limbs(fine: bool) -> void:
	# Left: mossy, with flowers. Right: with the swing
	limb(at_(C, 128, 1.2, 3.4), at_(C, 124, 4.4, 3.9), at_(C, 122, 6.2, 5.2), 0.72, BROWN, [[Vector3(-0.3, 0.5, 0), 1.55, 1.15], [Vector3(-1.7, -0.4, -0.7), 1.15, 0.85]])
	limb(at_(C, 322, 1.2, 3.4), at_(C, 326, 4.6, 4.2), at_(C, 328, 6.4, 5.2), 0.72, BROWN, [[Vector3(0, 0.5, -0.3), 1.55, 1.15], [Vector3(-0.7, -0.4, -1.7), 1.15, 0.85]])
	swing(at_(C, 325, 3.5, 4.0), at_(C, 325.5, 4.9, 4.4), 1.35)
	hanging(VINE, at_(C, 124, 4.2, 3.7), 1.5, 0.9)
	if not fine:
		return
	posy(at_(C, 125, 3.4, 4.2), 1.1, 0.5, 124)
	mushroom(at_(C, 124, 2.7, 4.3), 0.6)
	for q: Array in [[at_(C, 350, 1.7, 2.6), 0.5], [at_(C, 354, 1.75, 2.1), 0.4], [at_(C, 110, 1.75, 2.0), 0.36], [at_(C, 236, 1.75, 2.4), 0.5], [at_(C, 243, 1.75, 1.9), 0.4]]:
		pole(q[0], q[0] + Vector3(0, 0.15, 0), q[1], float(q[1]) * 0.6, 6, Color("d9a57a"), true)
	wood_().knot(at_(C, 200, 1.72, 3.4), at_(Vector2.ZERO, 200, 1, 0), 0.36, BROWN)


func _flowers(fine: bool) -> void:
	# Vines up both sides of the trunk, tufts between the roots, pots on the bark
	vine(C, 1.92, 40, 70, 1.3, 4.6, 3, 1.0)
	vine(C, 1.92, 250, 215, 1.2, 4.8, 3, 1.0)
	var n := 13 if fine else 6
	for i in n:
		var a := 360.0 * i / n + 12.0
		posy(at_(C, a, 2.9 + 0.8 * (i % 3), 0.05), 2.1, 1.05 + 0.2 * (i % 2), a + 90.0)
	if not fine:
		return
	for q: Array in [[25.0, 2.6, Color("e0b23e")], [68.0, 1.9, Color("c674b0")], [205.0, 2.5, Color("e0b23e")], [262.0, 1.8, Color("d8683f")]]:
		pot(at_(C, q[0], 2.0, q[1]), 0.85, q[2])
	pot(at_(C, 48, 5.4, 0.05), 1.0, Color("5b6fc0"))
	pot(at_(C, 228, 4.6, 0.05), 1.0, Color("5b6fc0"))
	mushroom(Vector3(-4.6, 0.05, 3.0), 1.4)
	mushroom(Vector3(-4.0, 0.05, 3.5), 0.8)
	mushroom(Vector3(4.2, 0.05, -3.4), 1.1)


func _far() -> void:
	var t := wood_()
	t.wood([Vector3(C.x, DEEP, C.y), Vector3(C.x, 2.8, C.y), Vector3(-1.9, 6.0, -1.9), Vector3(-2.3, 12.0, -2.3)], [3.2, 1.9, 1.6, 0.6], 5, BROWN)
	for i in 5:
		t.wood([at_(C, 72.0 * i + 8, 1.4, 1.4), at_(C, 72.0 * i + 8, 5.4, -0.2)], [0.9, 0.1], 3, BROWN)
	block("plain", -1.9, 4.3, F - 0.4, F + 0.45, -1.9, 4.3, LOG, LOG.lightened(0.15))
	block("plain", -1.4, 2.7, F, F + 2.35, -1.2, 2.4, Color("b98f62"), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-1.85, F + 1.8, 0.6 + 2.25 * s), Vector3(3.15, F + 1.8, 0.6 + 2.25 * s), Vector3(3.15, F + 4.55, 0.6), Vector3(-1.85, F + 4.55, 0.6)], Vector3(0, 1, s), Color("b2623a"))
	for x: float in [-1.42, 2.72]:
		poly("", "plain", [Vector3(x, F + 2.3, -1.2), Vector3(x, F + 2.3, 2.4), Vector3(x, F + 4.5, 0.6)], Vector3(x - 0.6, 0, 0), Color("b98f62"))
	for q: Array in [[Vector3(-4.6, 10.9, 2.0), 2.7], [Vector3(2.0, 10.9, -4.6), 2.7], [Vector3(-2.2, 13.2, -2.2), 3.2], [Vector3(-4.0, 12.4, -4.0), 2.5], [at_(C, 122, 6.0, 5.6), 1.7], [at_(C, 328, 6.0, 5.6), 1.7]]:
		var room_ := 7.9 - float(q[1])
		ball(Vector3(clampf(q[0].x, -room_, room_), q[0].y, clampf(q[0].z, -room_, room_)), q[1])
	for i in 5:     # a hint of the flowers
		pole(at_(C, 72.0 * i + 44, 3.2, 0.0), at_(C, 72.0 * i + 44, 3.2, 0.7), 0.7, 0.2, 3, [Color("d9a43c"), Color("c8697e"), Color("7a80c4")][i % 3], true)
