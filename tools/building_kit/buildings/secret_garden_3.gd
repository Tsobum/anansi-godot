extends TreeHouseParts
## Secret Garden: three old trees around a glade, with houses on two levels, a copper-roofed pavilion and rope bridges between them.
## The way in is at the front corner (+X +Z); the crowns stand to the sides, so that the houses show from the front and from behind.

const L := Vector2(-3.9, 3.7)
const R := Vector2(3.7, -3.9)
const B := Vector2(-3.8, -3.8)
const F1 := 5.2          # lower decks
const F2 := 10.8         # upper decks
const M := 7.0           # middle deck of the back tree
const F3 := 12.2         # its lookout
const COPPER := Color(1.0, 1.0, 1.0)


func layout() -> void:
	if lod == 2:
		_far()
		return
	rng.seed = 9
	glade([6.4, 5.6, 5.4, 6.4, 7.6, 7.8, 7.0, 7.4, 7.7, 7.0, 7.6, 7.8, 7.0, 5.8], 9)
	_trunks()
	_left_tree()
	_right_tree()
	_back_tree()
	_bridges()
	_crowns()
	if lod == 0:
		mushroom(Vector3(5.6, 0.05, -1.6), 1.4)
		mushroom(Vector3(6.1, 0.05, -1.1), 0.9)
		mushroom(Vector3(-6.6, 0.05, 1.3), 1.0)
		for q: Array in [[1.6, 3.0], [0.4, 0.9], [2.9, 2.0], [1.2, 4.6]]:     # stepping stones to the middle
			flat_disc(Vector2(q[0], q[1]), 0.42, 0.07, 5, true, SLATE.lightened(0.12), q[0] * 90.0)


func _trunks() -> void:
	var fine := lod == 0
	for t: Array in [[L, BROWN, 0.0], [R, BROWN, 40.0], [B, GREY_B, 20.0]]:
		var c: Vector2 = t[0]
		var top := F2 if c != B else F3
		var line := [Vector3(c.x, DEEP, c.y), Vector3(c.x, 0.8, c.y), Vector3(c.x + 0.1, 2.6, c.y), Vector3(c.x, F1 - 0.4, c.y), Vector3(c.x - 0.1, 7.6, c.y), Vector3(c.x, top - 0.2, c.y)]
		if fine:
			mossy(line, [1.95, 1.6, 1.15, 1.25, 1.0, 1.35], 7, t[1], 0.14)
		else:
			mossy([line[0], line[2], line[4], line[5]], [1.9, 1.15, 1.0, 1.3], 5, t[1])
		roots_at(c, 6 if fine else 4, 1.45, 3.4, t[1], t[2], 56.0 if c == R else -999.0)
		if fine:
			wood_().knot(at_(c, 60 + t[2], 1.2, 3.0), at_(Vector2.ZERO, 60 + t[2], 1, 0), 0.32, t[1])


## Lower house: a room on the deck with the trunk through its roof.
func _cottage(c: Vector2, mat: String, along_x: bool, doors: Array) -> void:
	var hx := 1.75 if along_x else 1.5
	var hz := 1.5 if along_x else 1.75
	var g := room(c.x - hx, c.x + hx, c.y - hz, c.y + hz)
	for i in 4:
		wall("plaster", g[i], F1, F1 + 1.9, Color(1.0, 0.97, 0.92))
		wall("fieldstone", g[i], F1, F1 + 0.45, Color.WHITE, 0.0, NAN, 0.03)
		if lod == 0:
			pole(P(g[i], 0, F1, 0), P(g[i], 0, F1 + 1.9, 0), 0.13, 0.13, 4, SHED)
		if i in doors:
			villa(ROUND_DOOR, g[i], g[i].len / 2 - 0.55, g[i].len / 2 + 0.55, F1, F1 + 1.75)
		else:
			for u: float in [0.3, 0.7]:
				villa(AMBER_WINDOW, g[i], g[i].len * u - 0.36, g[i].len * u + 0.36, F1 + 0.6, F1 + 1.5)
	swept_roof(c.x - hx, c.x + hx, c.y - hz, c.y + hz, F1 + 1.9, F1 + 3.5, along_x, mat, Color.WHITE, 0.4)
	for i: int in ([1, 3] if along_x else [0, 2]):
		gable(FRAME_GABLE, "hallsolid", g[i], F1 + 1.85, F1 + 3.45)
	# Roots of the upper trunk grip the roof
	if lod == 0:
		for a: float in [50.0, 130.0, 230.0, 310.0]:
			mossy([at_(c, a, 0.6, F1 + 4.1), at_(c, a, 1.15, F1 + 2.95), at_(c, a + 10.0, 1.75, F1 + 2.0)], [0.34, 0.24, 0.06], 3, BROWN)


func _left_tree() -> void:
	deck(L, 2.95, F1, [[-62, -28], [-120, -90]], ARCH_RAIL, 1.0)
	_cottage(L, "patina", false, [1])
	winding(L, 1.1, 2.6, 60, -60, 0.4, F1 - 0.3, 10, 1)
	vine(L, 1.32, 30, 110, 1.4, F1 - 0.6, 3)
	vine(L, 1.12, 10, 100, 9.0, 9.7, 2)
	# Pavilion
	deck(L, 2.95, F2, [[-105, -75]], ARCH_RAIL)
	var n := 8 if lod == 0 else 6
	for i in n:
		var a := 360.0 * i / n + 22.5
		pole(at_(L, a, 2.05, F2), at_(L, a, 2.05, F2 + 2.2), 0.13, 0.11, 4 if lod == 0 else 3, SHED)
		if lod == 0 and i not in [0, 6]:
			var u := at_(L, a, 2.05, F2)
			var v := at_(L, a + 45.0, 2.05, F2)
			pic(part_of(ARCH_RAIL, 0.0, 0.5), [u, v, v + Vector3(0, 0.75, 0), u + Vector3(0, 0.75, 0)], at_(Vector2.ZERO, a + 22.5, 1, 0), true, "villa")
	round_roof(L, [[2.85, F2 + 2.0], [1.75, F2 + 2.75], [1.25, F2 + 3.9], [0.0, F2 + 4.6]] if lod == 0 else [[2.85, F2 + 2.0], [1.6, F2 + 2.9], [0.0, F2 + 4.5]], n, PATINA, "villasolid", COPPER, 22.5)
	flat_disc(L, 2.8, F2 + 2.02, n, false, LOG_D.darkened(0.1), 22.5)
	_finial(at_(L, 0, 0, F2 + 4.5), 1.0)
	if lod == 0:
		mossy([at_(L, 0, 0, F2), at_(L, 0, 0.1, F2 + 2.2)], [0.75, 0.55], 6, BROWN)     # the trunk goes on inside
		lantern(at_(L, 40, 1.4, F2 + 2.1), 0.3, 0.9)
		block("wood", L.x + 0.6, L.x + 1.5, F2, F2 + 0.55, L.y - 1.6, L.y - 1.1, LOG, Color(1.2, 1.0, 0.7), "wood")
		pot(at_(L, -20, 2.4, F1), 0.8)


func _right_tree() -> void:
	deck(R, 2.95, F1, [[118, 152], [180, 210], [60, 90]], RAILING, 1.0)
	_cottage(R, "scales", true, [0])
	# Little coloured bay on the right side
	var w := frame(Vector2(R.x + 1.98, R.y + 0.65), Vector2(R.x + 1.98, R.y - 0.65), R)
	wall("plaster", w, F1, F1 + 1.75)
	villa(STAINED, w, 0.2, 1.1, F1 + 0.4, F1 + 1.7)
	face("scales", [P(w, -0.15, F1 + 1.6, 0.25), P(w, 1.45, F1 + 1.6, 0.25), P(w, 1.3, F1 + 2.4, -0.7), P(w, 0.0, F1 + 2.4, -0.7)], w.n + Vector3.UP)
	# Door in the trunk, steps, stairs around
	var d := frame(Vector2(at_(R, 78, 1.42, 0).x, at_(R, 78, 1.42, 0).z), Vector2(at_(R, 32, 1.42, 0).x, at_(R, 32, 1.42, 0).z), R)
	arch_door(d, d.len / 2, 0.55, 1.0, 1.75, 0.3, 0.05)
	villa(ROUND_DOOR, d, d.len / 2 - 0.5, d.len / 2 + 0.5, 1.0, 2.65, 0.1)
	for i in 3:
		var a := lerpf(28, 92, i / 3.0)
		var z := lerpf(28, 92, (i + 1) / 3.0)
		poly("", "wood", [at_(R, a, 1.1, 1.0), at_(R, z, 1.1, 1.0), at_(R, z, 2.6, 1.0), at_(R, a, 2.6, 1.0)], Vector3.UP, Color(1.15, 1.08, 1.0))
		poly("", "plain", [at_(R, a, 2.6, 0.7), at_(R, z, 2.6, 0.7), at_(R, z, 2.6, 1.0), at_(R, a, 2.6, 1.0)], at_(Vector2.ZERO, (a + z) / 2, 1, 0), LOG_D)
	steps_down(at_(R, 56, 2.5, 1.0), at_(Vector2.ZERO, 56, 1, 0), 1.3, 1.0, 4)
	winding(R, 1.1, 2.6, 28, -170, 1.0, F1 - 0.3, 13, 2)
	# Upper house
	deck(R, 2.95, F2, [[165, 195]], RAILING)
	var g := room(R.x - 1.6, R.x + 1.8, R.y - 1.55, R.y + 1.55)
	timbered(R.x - 1.6, R.x + 1.8, R.y - 1.55, R.y + 1.55, F2, F2 + 2.1, ["pp", "pp", "pp", "pp"])
	swept_roof(R.x - 1.6, R.x + 1.8, R.y - 1.55, R.y + 1.55, F2 + 2.1, F2 + 4.5, false, "scales", Color(0.94, 0.98, 1.0), 0.45)
	for i: int in [0, 2]:
		gable(FRAME_GABLE, "hallsolid", g[i], F2 + 2.05, F2 + 4.4)
		villa(ROSE_WINDOW, g[i], 1.3, 2.1, F2 + 2.4, F2 + 3.2, 0.08)
	villa(ROUND_DOOR, g[0], 1.15, 2.25, F2, F2 + 1.8, 0.07)
	for u: float in [0.25, 2.55]:
		villa(AMBER_WINDOW, g[0], u, u + 0.6, F2 + 0.6, F2 + 1.4, 0.07)
	villa(ROUND_DOOR, g[2], 1.15, 2.25, F2, F2 + 1.8, 0.07)
	for i: int in [1, 3]:
		villa(STAINED, g[i], 1.05, 2.05, F2 + 0.45, F2 + 1.75, 0.07)
	stack(R.x - 1.0, R.y + 0.9, F2 + 2.8, F2 + 4.9, 0.3)
	if lod > 0:
		return
	pot(at_(R, 70, 2.3, F2), 0.8, Color("5f8a45"))
	pot(at_(R, 105, 2.4, F1), 0.8, Color("9a74b8"))
	barrel(at_(R, -120, 2.4, F2), 0.3, 0.75)
	lantern(at_(R, 85, 1.75, 2.9), 0.1, 0.6)
	lantern(at_(R, 24, 1.75, 2.9), 0.1, 0.6)
	flags(at_(R, 0, 2.6, F2 - 0.4), at_(R, -60, 2.8, F2 - 1.6))


func _back_tree() -> void:
	deck(B, 2.7, M, [[0, 30], [60, 90]], RAILING, 0.8)
	# Hollow with a door towards the glade
	var d := frame(Vector2(at_(B, 72, 1.28, 0).x, at_(B, 72, 1.28, 0).z), Vector2(at_(B, 18, 1.28, 0).x, at_(B, 18, 1.28, 0).z), B)
	arch_door(d, d.len / 2, 0.55, M, 1.85, 0.3, 0.05)
	villa(ROUND_DOOR, d, d.len / 2 - 0.5, d.len / 2 + 0.5, M, M + 1.7, 0.1)
	winding(B, 0.95, 2.2, 110, 330, M, F3 - 0.2, 14)
	vine(B, 1.2, 60, -30, M + 2.0, F3 - 1.0, 3)
	# Lookout under a copper dome
	deck(B, 2.35, F3, [[0, 30], [60, 90], [-40, -20]], RAILING)
	var n := 8 if lod == 0 else 6
	for i in n:
		var a := 360.0 * i / n
		var u := at_(B, a, 1.35, 0)
		var v := at_(B, a + 360.0 / n, 1.35, 0)
		var f := frame(Vector2(u.x, u.z), Vector2(v.x, v.z), B)
		wall("plaster", f, F3, F3 + 1.7, Color(0.98, 0.95, 0.9))
		if i == 1 or i == n / 2 + 1:
			villa(ROUND_DOOR, f, f.len / 2 - 0.45, f.len / 2 + 0.45, F3, F3 + 1.5)
		else:
			villa(AMBER_WINDOW, f, f.len / 2 - 0.28, f.len / 2 + 0.28, F3 + 0.55, F3 + 1.3)
		if lod == 0:
			pole(at_(B, a, 1.37, F3), at_(B, a, 1.37, F3 + 1.7), 0.09, 0.09, 3, SHED)
	round_roof(B, [[1.85, F3 + 1.55], [1.3, F3 + 2.05], [1.0, F3 + 2.9], [0.0, F3 + 3.5]] if lod == 0 else [[1.85, F3 + 1.55], [1.2, F3 + 2.3], [0.0, F3 + 3.4]], n, PATINA, "villasolid", COPPER)
	flat_disc(B, 1.8, F3 + 1.57, n, false, LOG_D.darkened(0.1))
	_finial(at_(B, 0, 0, F3 + 3.4), 0.8)
	if lod == 0:
		pot(at_(B, 82, 1.9, M), 0.8, Color("b8663c"))
		lantern(at_(B, 85, 1.5, M + 1.9), 0.1, 0.6)


func _finial(at: Vector3, k: float) -> void:
	pole(at, at + Vector3(0, 0.25, 0) * k, 0.34 * k, 0.16 * k, 6 if lod == 0 else 4, BRASS)
	pole(at + Vector3(0, 0.25, 0) * k, at + Vector3(0, 0.55, 0) * k, 0.1 * k, 0.22 * k, 5 if lod == 0 else 3, BRASS.lightened(0.1))
	pole(at + Vector3(0, 0.55, 0) * k, at + Vector3(0, 1.4, 0) * k, 0.22 * k, 0.0, 5 if lod == 0 else 3, BRASS.lightened(0.1))


func _bridges() -> void:
	bridge(at_(L, -45, 2.9, F1), at_(R, 135, 2.9, F1), 1.1, 0.75)
	bridge(at_(B, 75, 2.65, M), at_(L, -105, 2.9, F1), 0.95, 0.12)
	bridge(at_(B, 15, 2.65, M), at_(R, 195, 2.9, F1), 0.95, 0.12)
	bridge(at_(B, 75, 2.3, F3), at_(L, -90, 2.9, F2), 0.9, 0.2)
	bridge(at_(B, 15, 2.3, F3), at_(R, 180, 2.9, F2), 0.9, 0.2)


func _crowns() -> void:
	# Left tree: to the left, on three levels
	limb(at_(L, 140, 0.7, 8.6), at_(L, 138, 2.9, 10.2), at_(L, 137, 3.6, 13.6), 0.5, BROWN, [[Vector3(-0.2, 2.5, 0.2), 2.3, 1.8], [Vector3(2.8, 2.0, 0.9), 1.6, 1.25], [Vector3(-0.8, 2.2, -2.8), 1.65, 1.3], [Vector3(-0.4, -0.9, 0.9), 1.3, 0.95]])
	limb(at_(L, 170, 0.8, 7.6), at_(L, 172, 2.6, 8.0), at_(L, 175, 3.4, 9.0), 0.4, BROWN, [[Vector3(0, 0.3, 0), 1.3, 0.95]])
	limb(at_(L, 100, 0.8, 3.0), at_(L, 98, 2.4, 3.6), at_(L, 95, 3.2, 4.4), 0.42, BROWN, [[Vector3(0, 0.3, 0), 1.2, 0.9]])
	# Right tree: to the right
	limb(at_(R, 312, 0.7, 8.6), at_(R, 314, 2.9, 10.2), at_(R, 315, 3.6, 13.6), 0.5, BROWN, [[Vector3(0.2, 2.4, -0.2), 2.25, 1.75], [Vector3(0.9, 1.9, 2.7), 1.55, 1.2], [Vector3(-2.8, 2.1, -0.8), 1.65, 1.3], [Vector3(0.9, -0.9, -0.4), 1.3, 0.95]])
	limb(at_(R, 280, 0.8, 7.6), at_(R, 278, 2.6, 8.0), at_(R, 275, 3.4, 9.0), 0.4, BROWN, [[Vector3(0, 0.3, 0), 1.3, 0.95]])
	limb(at_(R, 0, 0.8, 3.4), at_(R, -2, 2.4, 3.8), at_(R, -5, 3.2, 4.5), 0.42, BROWN, [[Vector3(0, 0.2, 0), 1.2, 0.9]])
	# Back tree: behind and above
	limb(at_(B, 225, 0.6, 11.0), at_(B, 225, 2.4, 12.6), at_(B, 225, 2.6, 15.4), 0.5, GREY_B, [[Vector3(-0.3, 1.2, -0.3), 2.5, 1.9], [Vector3(-1.4, 0.2, 2.3), 1.7, 1.3], [Vector3(2.3, 0.2, -1.4), 1.7, 1.3]])
	limb(at_(B, 140, 0.7, 9.8), at_(B, 142, 2.6, 11.4), at_(B, 145, 3.0, 13.6), 0.36, GREY_B, [[Vector3(0, 0.4, 0), 1.5, 1.15]])
	limb(at_(B, 300, 0.7, 9.8), at_(B, 302, 2.6, 11.4), at_(B, 305, 3.0, 13.6), 0.36, GREY_B, [[Vector3(0, 0.4, 0), 1.5, 1.15]])
	# Flowers, lanterns and baskets on the limbs
	for q: Array in [[at_(L, 150, 3.4, 13.0), WISTERIA], [at_(L, 175, 3.5, 8.9), WISTERIA_2], [at_(L, 95, 3.2, 4.3), WISTERIA], [at_(R, 325, 3.4, 13.0), WISTERIA_2], [at_(R, 275, 3.5, 8.9), WISTERIA], [at_(R, -5, 3.2, 4.4), WISTERIA_2], [at_(B, 145, 3.0, 13.4), WISTERIA]]:
		hanging(q[1], q[0], 1.2, 1.7)
	lantern(at_(L, 130, 3.0, 10.8), 0.8, 1.2)
	lantern(at_(R, 306, 3.0, 10.8), 0.8, 1.2, true)
	lantern(at_(R, 0, 2.6, 3.9), 0.5, 0.9)
	lantern(Vector3(0.2, F1 - 0.75, 0.2), 0.3, 0.9, true)
	bucket(at_(L, 172, 2.7, 8.0), 1.2, Color("4f7f9a"))
	bucket(at_(R, 279, 2.7, 8.0), 1.2, Color("5b7d3b"))
	if lod == 0:
		var l := at_(R, -3, 2.9, 4.1)
		pic(ROPE_LADDER, [Vector3(l.x, 0.1, l.z - 0.35), Vector3(l.x, 0.1, l.z + 0.35), l + Vector3(0, 0, 0.35), l - Vector3(0, 0, 0.35)], Vector3.RIGHT, true, "villa")
		flags(at_(L, 160, 2.6, F2 - 0.4), at_(L, 110, 2.9, F2 - 1.2))


func _far() -> void:
	var t := wood_()
	glade([6.2, 5.8, 7.6, 7.2, 7.6, 7.4, 7.6, 5.8], 9)
	for q: Array in [[L, BROWN, F2], [R, BROWN, F2], [B, GREY_B, F3]]:
		var c: Vector2 = q[0]
		t.wood([Vector3(c.x, DEEP, c.y), Vector3(c.x, 2.6, c.y), Vector3(c.x, q[2], c.y)], [2.3, 1.2, 1.2], 4, q[1])
		pole(at_(c, 0, 0, q[2] - 0.3), at_(c, 0, 0, q[2] + 0.5), 2.7, 2.7, 6, LOG, true)
		var y: float = M if c == B else F1
		pole(at_(c, 0, 0, y - 0.3), at_(c, 0, 0, y + 0.5), 2.7, 2.7, 6, LOG, true)
	var cop := Color("7fb8a4")
	var green := Color("5f9079")
	pole(at_(L, 0, 0, F2 + 0.5), at_(L, 0, 0, F2 + 2.1), 1.9, 1.9, 5, LOG_D)
	pole(at_(L, 0, 0, F2 + 1.9), at_(L, 0, 0, F2 + 4.8), 2.8, 0.1, 6, cop)
	pole(at_(B, 0, 0, F3), at_(B, 0, 0, F3 + 1.7), 1.35, 1.35, 5, Color("d6c8aa"))
	pole(at_(B, 0, 0, F3 + 1.5), at_(B, 0, 0, F3 + 3.7), 1.8, 0.1, 5, cop)
	for q: Array in [[L, F1, 1.9, 3.5, 1.5, 1.75, cop], [R, F1, 1.9, 3.5, 1.5, 1.75, green], [R, F2, 2.1, 4.5, 1.7, 1.55, green]]:
		var c: Vector2 = q[0]
		block("plain", c.x - q[4], c.x + q[4], q[1], q[1] + q[2], c.y - q[5], c.y + q[5], Color("d6c8aa"), LOG)
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(c.x + (q[4] + 0.45) * s, q[1] + q[2] - 0.3, c.y + q[5] + 0.4), Vector3(c.x + (q[4] + 0.45) * s, q[1] + q[2] - 0.3, c.y - q[5] - 0.4), Vector3(c.x, q[1] + q[3], c.y - q[5] - 0.4), Vector3(c.x, q[1] + q[3], c.y + q[5] + 0.4)], Vector3(s, 1, 0), q[6])
			poly("", "plain", [Vector3(c.x - q[4], q[1] + q[2], c.y + q[5] * s), Vector3(c.x + q[4], q[1] + q[2], c.y + q[5] * s), Vector3(c.x, q[1] + q[3] - 0.1, c.y + q[5] * s)], Vector3(0, 0, s), Color("d6c8aa"))
	for q: Array in [[at_(L, -45, 2.7, F1), at_(R, 135, 2.7, F1)], [at_(B, 75, 2.3, F3), at_(L, -90, 2.7, F2)], [at_(B, 15, 2.3, F3), at_(R, 180, 2.7, F2)]]:
		var s: Vector3 = (q[1] - q[0]).cross(Vector3.UP).normalized() * 0.55
		poly("", "plain", [q[0] - s, q[1] - s, q[1] + s, q[0] + s], Vector3.UP, LOG.lightened(0.1))
	for c: Array in [[at_(L, 137, 3.4, 14.8), 2.3], [Vector3(-6.2, 15.4, 3.6), 1.7], [at_(R, 315, 3.4, 14.6), 2.3], [Vector3(3.6, 15.3, -6.2), 1.7], [at_(B, 225, 2.6, 16.4), 2.4], [at_(L, 175, 3.0, 9.3), 1.3], [at_(R, 275, 3.0, 9.3), 1.3]]:
		var room_ := 7.9 - float(c[1])
		ball(Vector3(clampf(c[0].x, -room_, room_), c[0].y, clampf(c[0].z, -room_, room_)), c[1])
