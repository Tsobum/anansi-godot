extends ThiefParts
## House: the old corner rebuilt as a small mansion on a stone terrace, with stairs, two storeys of arches, a turret on a corbel and a tower.

const T := 3.4          # height of the terrace
const LM: Array[Vector2] = [Vector2(4.1, 10.6), Vector2(2.2, 13.4), Vector2(0, 17.2)]
const LR: Array[Vector2] = [Vector2(3.3, 10.6), Vector2(1.8, 12.8), Vector2(0, 15.6)]
const LL: Array[Vector2] = [Vector2(2.4, 8.7), Vector2(1.3, 10.4), Vector2(0, 12.6)]
const M_MID := -1.1
const R_MID := -3.1
const L_MID := -5.3
const RED_T := Color(0.98, 0.84, 0.76)
const RED_F := Color("a85c42")


func layout() -> void:
	free = true
	_terrace()
	_main()
	_arches()
	_left()
	_towers()
	_yard()
	shrink(Vector2.ZERO, 0.495)


func _terrace() -> void:
	var t := room(-1.4, 6.4, -5.4, 5.4)
	walls_(t, 0.0, T, 2)
	poly("", "plain", [Vector3(-1.4, T, 5.4), Vector3(6.4, T, 5.4), Vector3(6.4, T, -5.4), Vector3(-1.4, T, -5.4)], Vector3.UP, Color("b5b0a4"))
	if lod < 2:
		for f: Dictionary in [t[0], t[1], t[2]]:
			poly("", "plain", [P(f, -0.12, T - 0.4, 0.12), P(f, f.len + 0.12, T - 0.4, 0.12), P(f, f.len + 0.12, T, 0.12), P(f, -0.12, T, 0.12)], f.n, Color("c4bfb2"))
	on_m(STRAP_DOOR, t[0], 1.5, 1.8, 0.0, 2.8, 0.09)
	if lod < 2:
		on_wall(ARCH_LIGHT, t[0], 4.4, 5.7, 0.7, 2.8, 0.07, "granary")
		for u: float in [2.2, 5.0, 8.2]:
			on_wall(ARCH_LIGHT, t[1], u, u + 1.2, 0.7, 2.8, 0.07, "granary")
			on_wall(ARCH_LIGHT, t[2], u * 0.7, u * 0.7 + 1.2, 0.7, 2.8, 0.07, "granary")
		poly("", "wood", [Vector3(-1.2, 3.1, 6.6), Vector3(1.5, 3.1, 6.6), Vector3(1.5, T + 0.02, 5.4), Vector3(-1.2, T + 0.02, 5.4)], Vector3(0, 1, 0.3), TIMBER_L, [Vector2(0, 0), Vector2(0, 0.6), Vector2(0.3, 0.6), Vector2(0.3, 0)])      # board roof over the door
	# Railing between stone posts
	var line := [Vector2(1.6, 5.1), Vector2(6.1, 5.1), Vector2(6.1, 2.2), Vector2(6.1, -0.4)]
	for i in 4:
		stone_post(line[i].x, line[i].y, T, 1.5)
		if i < 3:
			carved_rail(v3(line[i], T), v3(line[i + 1], T))
	# Stairs up from the left
	var n := [7, 3, 1][lod] as int
	var z1 := 7.3
	var x0 := -3.6
	var x1 := -1.4
	var run := 5.2
	for k in n:
		var y := T * (k + 1) / n
		var z := z1 - run * k / n
		poly("", "plain", [Vector3(x0, y, z), Vector3(x1, y, z), Vector3(x1, y, z - run / n), Vector3(x0, y, z - run / n)], Vector3.UP, Color("bab5a8"))
		poly("", "plain", [Vector3(x0, y - T / n - (0.8 if k == 0 else 0.0), z), Vector3(x1, y - T / n - (0.8 if k == 0 else 0.0), z), Vector3(x1, y, z), Vector3(x0, y, z)], Vector3(0, 0, 1), Color("928d82"))
	for x: float in [x0, x1]:
		var s := -1.0 if x == x0 else 1.0
		poly("", "plain", [Vector3(x, ROOT, z1), Vector3(x, ROOT, z1 - run), Vector3(x, T, z1 - run), Vector3(x, T / n, z1)], Vector3(s, 0, 0), Color("8f8a7f"))
		if lod == 0:
			timber(Vector3(x, 1.7, z1 - 0.1), Vector3(x, T + 1.4, z1 - run), 0.3)
			block("wood", x - 0.26, x + 0.26, -0.6, 2.0, z1 - 0.4, z1 + 0.1, TIMBER_L, TIMBER_L)
			for k in 3:
				var q := 0.25 * (k + 1)
				pole(Vector3(x, T * q, z1 - run * q), Vector3(x, T * q + 1.4, z1 - run * q), 0.1, 0.1, 3, TIMBER)


func _main() -> void:
	var g := room(-3.8, 1.6, -5.6, 1.6)
	walls_(g, 0.0, 7.0, 2)
	var w := room(-4.1, 1.9, -5.9, 1.9)
	walls_(w, 7.0, 11.4, 1)
	jetty(w, 7.0, 4)
	if lod == 0:
		poly("", "plain", [P(w[0], 0, 7, 0), P(w[0], w[0].len, 7, 0), P(w[2], 0, 7, 0), P(w[2], w[2].len, 7, 0)], Vector3.DOWN, LOG_D.darkened(0.25))
	old_roof(LM, M_MID, -6.5, 2.8, false, RED_T, RED_F)
	for i: int in [0, 2]:
		under_bow(ROUND_GABLE, "granarysolid", w[i], LM, 11.4, 0.25, AGED, PLASTER_F)
	on_m(STRAP_DOOR, g[0], 2.2, 1.9, T, T + 3.0, 0.08)
	hang(LIT_SHUTTERS, w[0], 3.0, 8.1, 2.7, 0.10)
	hang(LIT_SHUTTERS, w[2], 3.0, 8.1, 2.6, 0.10)
	hang(LIT_SHUTTERS, w[3], 2.0, 8.1, 2.4, 0.10)
	if lod < 2:
		on_wall(ARCH_LIGHT, g[0], 4.0, 4.9, T + 1.0, T + 2.7, 0.07, "granary")
		for u: float in [1.0, 3.6]:
			on_wall(ARCH_LIGHT, g[2], u, u + 1.1, 4.2, 6.2, 0.07, "granary")
	on_roof(MOSS_CUT, LM, M_MID, false, 1.0, 0, 0.6, 0.35, 2.8)
	on_roof(MOSS_CUT, LM, M_MID, false, -1.0, 0, -1.0, 0.4, 3.0)
	on_roof(MOSS_CUT, LM, M_MID, false, -1.0, 1, -4.0, 0.4, 2.6)
	# Weathervane
	if lod == 0:
		var p := Vector3(M_MID, 17.2, 2.6)
		pole(p, p + Vector3(0, 2.6, 0), 0.11, 0.02, 3, IRON)
		pole(p + Vector3(-0.8, 1.7, 0), p + Vector3(0.8, 1.7, 0), 0.05, 0.05, 3, IRON)
		pole(p + Vector3(0.7, 1.7, 0), p + Vector3(1.2, 1.7, 0), 0.2, 0.0, 3, IRON)
		pole(p + Vector3(-1.1, 1.7, 0), p + Vector3(-0.7, 1.7, 0), 0.2, 0.05, 3, IRON)


## The wing at the right: two storeys of open arches.
func _arches() -> void:
	var w := room(1.6, 5.4, -5.5, -0.7)
	var y := [T, 7.0, 10.9]
	for j in 2:
		for i: int in [0, 1, 2]:
			var f := w[i]
			if lod == 2:
				poly("", "plain", [P(f, 0, y[j], 0), P(f, f.len, y[j], 0), P(f, f.len, y[j + 1], 0), P(f, 0, y[j + 1], 0)], f.n, Color("8d887d"))
				continue
			# Dark room behind, then the arch as a wall with an opening
			poly("", "plain", [P(f, 0, y[j], -0.9), P(f, f.len, y[j], -0.9), P(f, f.len, y[j + 1], -0.9), P(f, 0, y[j + 1], -0.9)], f.n, Color("5f564e"))
			_arch(f, y[j], y[j + 1] - 0.3)
			on_m(STRAP_DOOR, f, f.len / 2, 1.5, y[j], y[j] + 2.5, -0.8)
			if j == 1:
				carved_rail(P(f, 0.5, y[j], 0.0), P(f, f.len - 0.5, y[j], 0.0), 1.2)
			if lod == 0:
				timber(P(f, -0.15, y[j + 1] - 0.15, 0.06), P(f, f.len + 0.15, y[j + 1] - 0.15, 0.06), 0.4)
				poly("", "plain", [P(f, 0, y[j] + 0.02, 0), P(f, f.len, y[j] + 0.02, 0), P(f, f.len, y[j] + 0.02, -0.9), P(f, 0, y[j] + 0.02, -0.9)], Vector3.UP, Color("8a7a68"))
	old_roof(LR, R_MID, 0.6, 6.3, true, RED_T, RED_F, [1.0])
	under_bow(ROUND_GABLE, "granarysolid", w[1], LR, 10.9, 0.25, AGED, PLASTER_F)
	on_roof(MOSS_CUT, LR, R_MID, true, 1.0, 0, 5.0, 0.4, 2.4)
	on_roof(MOSS_CUT, LR, R_MID, true, -1.0, 0, 4.0, 0.4, 2.6)
	if lod == 0:
		at_place(4.0, -1.0, 0, func() -> void: jewel_dormer(1.4, 11.8, 13.0, 14.0, 1.2, RED_CLAY, "shingles", 8.0, RED_T, RED_F))


## Wall of rough stone with one round arch cut out.
func _arch(f: Dictionary, y0: float, y1: float) -> void:
	var m: float = f.len / 2.0
	var r := m - 0.62
	var s := y1 - 0.45 - r
	if s < y0 + 0.6:
		r = y1 - 0.45 - y0 - 0.6
		s = y0 + 0.6
	var n := 6 if lod == 0 else 4
	var pts: Array[Vector2] = [Vector2(m - r, y0)]
	for i in n + 1:
		pts.append(Vector2(m - cos(PI * i / n) * r, s + sin(PI * i / n) * r))
	pts.append(Vector2(m + r, y0))
	var put := func(q: Array) -> void:
		poly("", "fieldstone", q.map(func(v: Vector2) -> Vector3: return P(f, v.x, v.y, 0)), f.n, Color.WHITE, q.map(func(v: Vector2) -> Vector2: return Vector2(v.x, -v.y) / float(PER["fieldstone"])))
	put.call([Vector2(0, y0), pts[0], pts[1], Vector2(0, s)])
	put.call([pts[-1], Vector2(f.len, y0), Vector2(f.len, s), pts[-2]])
	for i in range(1, n + 1):
		var a := pts[i]
		var b_ := pts[i + 1]
		put.call([a, b_, Vector2(b_.x if i < n else f.len, y1), Vector2(a.x if i > 1 else 0.0, y1)])
	put.call([Vector2(0, s), pts[1], Vector2(0, y1)])
	put.call([pts[n + 1], Vector2(f.len, s), Vector2(f.len, y1)])
	if lod == 0:
		for i in pts.size() - 1:      # thickness, and a pale ring of stones
			var a := pts[i]
			var b_ := pts[i + 1]
			var o: Vector3 = Vector3.DOWN if i > 0 and i < pts.size() - 2 else (f.u if i == 0 else -f.u)
			poly("", "plain", [P(f, a.x, a.y, 0), P(f, b_.x, b_.y, 0), P(f, b_.x, b_.y, -0.45), P(f, a.x, a.y, -0.45)], o, Color("8f8a7f"))
			if i > 0 and i < pts.size() - 2:
				var c := Vector2(m, s)
				var k := 1.0 + 0.32 / r
				poly("", "plain", [P(f, a.x, a.y, 0.05), P(f, b_.x, b_.y, 0.05), P(f, (c + (b_ - c) * k).x, (c + (b_ - c) * k).y, 0.05), P(f, (c + (a - c) * k).x, (c + (a - c) * k).y, 0.05)], f.n, Color("bdb8aa") if i % 2 else Color("aaa598"))


## The low house at the left.
func _left() -> void:
	var g := room(-7.2, -3.8, -3.8, 2.4)
	walls_(g, 0.0, T, 0)
	for f in g:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, STONE_J)
	var w := room(-7.4, -3.6, -4.0, 2.7)
	walls_(w, T, 9.2, 1)
	jetty([w[0], w[2], w[3]] as Array[Dictionary], T, 3)
	old_roof(LL, L_MID - 0.2, -4.7, 3.5, false, RED_T, RED_F)
	for i: int in [0, 2]:
		under_bow(LIT_GABLE, "barrackssolid", w[i], LL, 9.2, 0.22, AGED, PLASTER_F)
	spike(Vector3(L_MID - 0.2, 12.6, 3.3), 1.6)
	stack(-6.2, -2.6, 9.5, 14.2, 0.5)
	clay_pots(-6.2, -2.6, 14.2)
	on_m(STRAP_DOOR, g[0], 1.7, 1.7, 0.0, 2.9, 0.08)
	wall_lamp(g[0], 0.4, 1.7)
	kp(BOARD_SQ, g[3], 3.2, 1.3, 0.8, 2.8)
	hang(LIT_SHUTTERS, w[2], 1.9, 6.2, 1.9, 0.1)
	hang(LIT_SHUTTERS, w[3], 3.3, 6.2, 1.9, 0.1)
	if lod == 2:
		return
	# Bay with a lean roof
	at_place(-5.5, 2.7, 0, func() -> void:
		var r := room(-1.3, 1.3, 0.0, 0.7)
		for i: int in [0, 1, 3]:
			pic(BARE_FRAME, [P(r[i], 0, 3.8, 0), P(r[i], r[i].len, 3.8, 0), P(r[i], r[i].len, 6.3, 0), P(r[i], 0, 6.3, 0)], r[i].n, false, "barrackssolid", AGED)
		for x: float in [-0.75, 0.0, 0.75]:
			on_wall(ARCH_LIGHT, r[0], 1.3 + x - 0.36, 1.3 + x + 0.36, 4.3, 6.0, 0.05, "granary")
		poly("", "shingles", [Vector3(-1.6, 6.0, 1.15), Vector3(1.6, 6.0, 1.15), Vector3(1.4, 7.4, 0.0), Vector3(-1.4, 7.4, 0.0)], Vector3(0, 1, 1), RED_T, [Vector2(0, 0.22), Vector2(0.4, 0.22), Vector2(0.38, 0), Vector2(0.02, 0)])
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(1.6 * s, 6.0, 1.15), Vector3(1.5 * s, 6.0, 0), Vector3(1.4 * s, 7.4, 0)], Vector3(s, 0, 0), OLD_WOOD)
		poly("", "plain", [Vector3(-1.3, 3.8, 0.7), Vector3(1.3, 3.8, 0.7), Vector3(1.3, 3.8, 0), Vector3(-1.3, 3.8, 0)], Vector3.DOWN, OAK_B.darkened(0.2)))


func _towers() -> void:
	# Turret on a corbel at the front corner
	var c := Vector2(1.9, 1.7)
	tower_drum(c, 0.25, 8.4, 10.2, true, 4.6, STONE_J)
	tower_drum(c, 1.15, 10.2, 17.6, true, 1.0, STONE_J)
	if lod == 0:
		tower_drum(c, 1.32, 14.2, 14.7, true)
	_slits(c, 1.09, 15.1, 16.9)
	spire(c, 1.75, 17.4, 5.6, RED_T, RED_F)
	# The tower behind
	var d := Vector2(3.2, -4.6)
	tower_drum(d, 1.7, 10.0, 19.0, false)
	if lod == 0:
		tower_drum(d, 1.85, 16.2, 16.6, true)
	_slits(d, 1.62, 16.9, 18.5)
	spire(d, 2.4, 18.8, 6.6, RED_T, RED_F)
	if lod == 0:
		pole(Vector3(4.6, 18.5, -5.6), Vector3(4.9, 22.2, -5.9), 0.24, 0.2, 5, Color("b08a70"))
		pole(Vector3(4.9, 22.4, -5.9), Vector3(4.9, 23.0, -5.9), 0.4, 0.0, 5, Color("8a5040"))


func _slits(c: Vector2, r: float, y0: float, y1: float) -> void:
	if lod == 2:
		return
	for a: float in [0.0, 45.0, 90.0, 180.0, 270.0]:
		var m := polar(c, r, a)
		var u := Vector3(sin(deg_to_rad(a)), 0, -cos(deg_to_rad(a))) * 0.36
		pic(ARCH_LIGHT, [m - u + Vector3(0, y0, 0), m + u + Vector3(0, y0, 0), m + u + Vector3(0, y1, 0), m - u + Vector3(0, y1, 0)], polar(O_C, 1.0, a), false, "granary")


func _yard() -> void:
	on_land(4, func() -> void:
		street_lamp(-7.0, 6.4, 5.8, Vector3(-0.2, 0, 0.7))
		tuft(-6.5, 0, 6.9, 1.2)
		if lod == 0:
			crate(-6.6, 3.9, 0.0, 0.5))
	on_land(3, func() -> void:
		barrel(Vector3(2.4, -0.2, 6.3), 0.55, 1.6)
		at_place(4.6, 7.0, 0, func() -> void: ruin(2.4, 1.5, 3))
		if lod == 0:
			crate(3.7, 6.3, 0.0, 0.5)
			timber(Vector3(7.2, 0.0, 3.6), Vector3(6.5, 2.6, 3.4), 0.32)
			timber(Vector3(7.2, 0.0, 2.7), Vector3(6.5, 2.1, 2.9), 0.3)
		tuft(7.1, 0, 5.0, 1.2))
	on_land(2, func() -> void:
		at_place(6.8, -2.6, 90, func() -> void: ruin(2.6, 2.0, 3)))
