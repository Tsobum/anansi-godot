extends ArmoryParts
## Armory: a hall under a bowed roof with horns, open to the front and the right beneath patched sailcloth, a round chimney tower through its slates.

const L := -5.0
const R := 2.4
const B := -5.2
const F := 3.2
const MID := -1.3
const E := 5.0
const LINE := [Vector2(4.75, 4.55), Vector2(4.05, 6.4), Vector2(2.75, 9.5), Vector2(1.4, 11.3), Vector2(0, 12.1)]
const G := Color(0.84, 0.83, 0.82)
const TOWER := Vector2(2.1, -0.2)


func layout() -> void:
	begin_keeps()
	board_floor(L, 6.0, B, F, 0.45)
	_hall()
	_tower()
	_awnings()
	_backs()
	if lod < 2:
		_porch()
		_things()


func _hall() -> void:
	bowed(LINE, MID, B - 0.7, F + 0.8, false, OLD_SLATE, "granarysolid", 4.6)
	var w := room(L, R, B, F)
	for i: int in [0, 2]:
		under_bow(ROUND_GABLE, "granarysolid", w[i], LINE, E, 0.35)
	var low := storey(L, R, B, F, 0.0, E, ["", "", "BBB", "BBB"])
	for i: int in [2, 3]:
		poly("", "plain", [P(low[i], 0, ROOT, 0), P(low[i], low[i].len, ROOT, 0), P(low[i], low[i].len, 0, 0), P(low[i], 0, 0, 0)], low[i].n, Color("9b948a"))
	# Inside: boards
	var back := frame(Vector2(L, B + 0.15), Vector2(R, B + 0.15), Vector2(0, -9))
	var side := frame(Vector2(L + 0.15, F), Vector2(L + 0.15, B), Vector2(-9, 0))
	for f: Dictionary in [back, side]:
		face("wood" if lod < 2 else "plain", [P(f, 0, 0.4, 0), P(f, f.len, 0.4, 0), P(f, f.len, E, 0), P(f, 0, E, 0)], f.n, Color(0.80, 0.74, 0.68) if lod < 2 else TIMBER)
	poly("", "plain", [Vector3(L, E, F), Vector3(R, E, F), Vector3(R, E, B), Vector3(L, E, B)], Vector3.DOWN, OAK_B.darkened(0.35))
	for q: Array in [[R, F], [R, B], [L, F]]:
		foot_post(q[0], q[1], E, 0.55, 0.0)
	if lod == 2:
		return
	timber(Vector3(L - 0.7, E, F), Vector3(R + 0.7, E, F), 0.42, true)
	timber(Vector3(R, E, B - 0.7), Vector3(R, E, F + 0.7), 0.42, true)
	at_place(MID, F + 0.9, 0, func() -> void: horns(1.2), 12.2)
	at_place(MID, B - 0.8, 0, func() -> void: horns(1.2), 12.2)
	for s: float in [1.0, -1.0]:
		for k in 2:
			var a := lerpf(F + 0.4, B - 0.3, k / 2.0)
			var z := lerpf(F + 0.4, B - 0.3, (k + 1) / 2.0)
			g_(RIDGE_RAIL, [Vector3(MID, 12.15, a), Vector3(MID, 12.15, z), Vector3(MID, 13.05, z), Vector3(MID, 13.05, a)], Vector3(s, 0, 0))
	# A dormer on each slope, with a bowed roof of its own
	at_place(3.05, -3.0, 90, func() -> void: _dormer())
	at_place(-5.65, -1.0, 270, func() -> void: _dormer())
	hang_g(ARMOUR_SHELF, back, 5.4, 0.5, 2.6, 0.45)
	hang_g(APRONS, back, 2.4, 2.3, 3.0, 0.2)
	hang(HUNG_BLADES, side, 5.6, 1.8, 2.6, 0.12)


func _dormer() -> void:
	var line := [Vector2(1.75, 6.9), Vector2(1.45, 7.7), Vector2(0.85, 8.6), Vector2(0, 9.05)]
	bowed(line, 0.0, -3.0, 0.45, false, OLD_SLATE, "granarysolid", 3.4, Color.WHITE, SLATE_C, [1.0], 0.36)
	var w := room(-1.35, 1.35, -2.6, 0.0)
	var front := line.map(func(q: Vector2) -> Vector2: return q)
	under_bow(ARCH_LIGHT, "granarysolid", w[0], front, 5.3, 0.2)
	for i: int in [1, 3]:
		poly("", "plain", [P(w[i], 0, 5.0, 0), P(w[i], w[i].len, 5.0, 0), P(w[i], w[i].len, 7.3, 0), P(w[i], 0, 7.3, 0)], w[i].n, Color("a98660"))
	if lod == 0:
		horns_at(Vector3(0, 9.2, 0.5), 0.75)
		lamp(Vector3(0.0, 7.75, 0.75))


func horns_at(at: Vector3, k: float) -> void:
	at_place(at.x, at.z, 0, func() -> void: horns(k), at.y)


func _tower() -> void:
	# A brick oven on the ground; its chimney goes through the roof as a plastered shaft with a wooden lantern
	var n := [8, 6, 4][lod] as int
	if lod < 2:
		kiln(TOWER, 1.25, 4.0, 45, 5.0)
	for q: Array in [[4.6, 8.0, 1.55, 1.26, OLD_PLASTER], [8.0, 11.6, 1.26, 1.02, OLD_PLASTER]]:
		for i in n:
			var a := 360.0 * i / n
			var z := 360.0 * (i + 1) / n
			var out := polar(O_C, 1.0, (a + z) / 2)
			var p := [polar(TOWER, q[2], z, q[0]), polar(TOWER, q[2], a, q[0]), polar(TOWER, q[3], a, q[1]), polar(TOWER, q[3], z, q[1])]
			if lod == 2:
				poly("", "plain", p, out, Color("cfc0a2"))
			elif q[0] < 5.0:
				face("fieldstone", p, out, Color(1.04, 1.0, 0.92))
			else:
				e_(part_of(OLD_PLASTER, (i % 4) / 4.0, (i % 4 + 1) / 4.0), p, out, true)
	hoop(TOWER, 1.02, 11.6, 1.02, 13.6, n, Rect2(), 1, true, Color("d8c8a6"))
	if lod < 2:
		hoop(TOWER, 1.02, 13.6, 1.02, 14.3, n, Rect2(), 1, true, Color("3d322d"))
		for y: float in [11.55, 13.4]:
			hoop(TOWER, 1.12, y, 1.12, y + 0.28, n, Rect2(), 1, true, TIMBER_L)
	if lod == 0:
		for i in n:
			var a := 360.0 * i / n
			pole(polar(TOWER, 1.04, a, 11.7), polar(TOWER, 1.04, a, 13.5), 0.09, 0.09, 3, TIMBER)
			pole(polar(TOWER, 1.04, a, 13.6), polar(TOWER, 1.5, a, 14.35), 0.09, 0.09, 3, TIMBER)
	round_roof(TOWER, [[1.85, 14.2], [0.95, 15.3], [0.0, 16.9]], n, OLD_SLATE, "granarysolid") if lod < 2 else cone(TOWER, 1.85, 0.0, 14.2, 16.9, 4, SLATE_C)
	if lod < 2:
		hoop(TOWER, 1.85, 14.2, 0.9, 14.15, n, Rect2(), 1, true, OAK_B.darkened(0.3))
		pole(Vector3(TOWER.x, 16.6, TOWER.y), Vector3(TOWER.x, 18.0, TOWER.y), 0.17, 0.0, 5 if lod == 0 else 3, Color("6d7078"))


func _awnings() -> void:
	# Right: three cloths from the hall to the outer posts
	var x1 := 6.2
	for k in 3:
		var z0 := F + 0.3 - 2.95 * k
		var z1 := z0 - 2.95
		sail([Vector3(x1 + 0.4, 3.75, z0), Vector3(x1 + 0.4, 3.75, z1), Vector3(R + 0.2, 5.5, z1), Vector3(R + 0.2, 5.5, z0)], 0.16, [0.0, 0.42, 0.1][k], [0.55, 1.0, 0.7][k])
	for z: float in [F, B]:
		foot_post(x1, z, 3.9)
	timber(Vector3(x1, 3.85, B - 0.7), Vector3(x1, 3.85, F + 0.8), 0.32, true)
	# Front left: one more
	sail([Vector3(-7.0, 3.9, 6.5), Vector3(-3.0, 3.9, 6.5), Vector3(-2.6, 5.3, F + 0.2), Vector3(-6.0, 5.3, F + 0.2)], 0.18)
	foot_post(-6.7, 6.2, 4.0)
	if lod == 2:
		return
	for z: float in [F, B]:
		timber(Vector3(R, 3.95, z), Vector3(x1 + 0.6, 3.95, z), 0.28, true)
	timber(Vector3(-7.1, 4.0, 6.2), Vector3(-2.9, 4.0, 6.2), 0.28, true)
	timber(Vector3(-6.7, 4.0, 6.4), Vector3(-5.2, 5.0, F), 0.24)
	if lod == 0:
		for s: Array in [[Vector3(x1, 2.6, F), Vector3(x1 - 1.1, 3.8, F)], [Vector3(x1, 2.6, F), Vector3(x1, 3.8, F - 1.2)], [Vector3(x1, 2.6, B), Vector3(x1, 3.8, B + 1.2)], [Vector3(-6.7, 2.7, 6.2), Vector3(-5.6, 3.9, 6.2)], [Vector3(R, 3.6, F), Vector3(R + 1.2, 4.9, F)]]:
			timber(s[0], s[1], 0.2)
		lamp(Vector3(x1 + 0.5, 3.05, F))
		lamp(Vector3(x1, 3.05, B - 0.6))
		ivy(frame(Vector2(x1 - 0.3, F + 0.22), Vector2(x1 + 0.3, F + 0.22), Vector2(0, 0)), 0.3, 0.0, 3.6, 0.35, 5)


func _porch() -> void:
	# Entrance on the front, under a small bowed roof
	board_floor(-2.7, 0.9, F, 6.6, 0.45)
	var line := [Vector2(2.1, 3.1), Vector2(1.7, 3.9), Vector2(0.95, 4.8), Vector2(0, 5.2)]
	bowed(line, -0.9, F, 7.0, false, OLD_SLATE, "granarysolid", 3.6, Color.WHITE, SLATE_C, [1.0], 0.4)
	for q: Array in [[-2.5, 6.4], [0.7, 6.4]]:
		foot_post(q[0], q[1], 3.4, 0.34, 0.75)
	if lod == 0:
		at_place(-0.9, 7.1, 0, func() -> void: horns(0.8), 5.4)
		for s: float in [-1.0, 1.0]:      # arch of the entrance
			timber(Vector3(-0.9 + 1.6 * s, 3.0, 6.4), Vector3(-0.9 + 0.9 * s, 4.1, 6.4), 0.24)
			timber(Vector3(-0.9 + 0.9 * s, 4.1, 6.4), Vector3(-0.9, 4.5, 6.4), 0.24)
	# The door stands in a short wall
	var d := frame(Vector2(-2.7, F - 0.1), Vector2(-0.3, F - 0.1), Vector2(-1, -9))
	on_m(BARE_FRAME, d, 1.2, 2.4, 0.45, E, 0.0, true, true)
	on_m(STRAP_DOOR, d, 1.2, 1.7, 0.45, 3.2, 0.07)
	on_land(4, func() -> void: block("wood", -2.2, 0.4, -0.5, 0.22, 6.6, 7.4, TIMBER, TIMBER_L, "wood"))
	on_land(3, func() -> void: block("wood", 6.0, 6.9, -0.5, 0.22, -2.6, 1.4, TIMBER, TIMBER_L, "wood"))


func _backs() -> void:
	# Two lean-tos behind, on stone feet
	var a := room(-7.5, L, -4.9, 2.6)
	var b_ := room(-4.4, 1.6, -7.5, B)
	for r: Array in [[a, [3, 0, 2], 3], [b_, [2, 1, 3], 2]]:
		for i: int in r[1]:
			var f: Dictionary = r[0][i]
			mason(f, 0, 1.1, G)
			if i == r[2]:
				if lod < 2:
					for k in 3:
						on_m(BARE_FRAME, f, f.len * (k + 0.5) / 3, f.len / 3, 1.1, 3.3, 0.0, true)
				else:
					poly("", "plain", [P(f, 0, 1.1, 0), P(f, f.len, 1.1, 0), P(f, f.len, 3.3, 0), P(f, 0, 3.3, 0)], f.n, Color("c4ab86"))
				continue
			var up: float = 5.0      # side walls rise towards the hall
			var left := f.o as Vector3
			var hall_left := absf(left.x - L) < 0.1 if r[2] == 3 else absf(left.z - B) < 0.1
			poly("", "plain", [P(f, 0, 1.1, 0), P(f, f.len, 1.1, 0), P(f, f.len, 3.3 if hall_left else up, 0), P(f, 0, up if hall_left else 3.3, 0)], f.n, Color("dccba6"))
			if lod == 0:
				timber(P(f, 0, 3.0, 0.04), P(f, f.len, 3.0, 0.04), 0.2)
				hang_g(STONE_LIGHT, f, f.len / 2, 1.2, 1.1)
	for p: Array in [[Vector3(-8.0, 2.95, -5.3), Vector3(-8.0, 2.95, 3.0), Vector3(L, 5.4, 3.0), Vector3(L, 5.4, -5.3)], [Vector3(2.0, 2.95, -8.0), Vector3(-4.8, 2.95, -8.0), Vector3(-4.8, 5.4, B), Vector3(2.0, 5.4, B)]]:
		var o: Vector3 = (p[0] - p[3]) * Vector3(1, 0, 1)
		laid(OLD_SLATE, "granarysolid", p, o.normalized() + Vector3.UP, 4.4, Color.WHITE, SLATE_C)
		if lod == 0:
			var d := Vector3(0, -0.22, 0)
			poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), Vector3.DOWN, OAK_B.darkened(0.3))
			poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], o, SLATE_C.darkened(0.25))
			for q: Array in [[p[0], p[3], p[0] - p[1]], [p[1], p[2], p[1] - p[0]]]:
				poly("", "plain", [q[0] + d * 1.6, q[1] + d * 1.6, q[1], q[0]], q[2], HORN_C)
	if lod == 2:
		return
	on_m(STRAP_DOOR, a[3], 2.4, 1.8, 0.2, 3.0, 0.07)
	hang(LIT_SHUTTERS, a[3], 5.2, 1.3, 1.9, 0.07)
	hang(LIT_SHUTTERS, b_[2], 3.0, 1.3, 1.9, 0.07)
	on_land(1, func() -> void:
		logs(b_[3], 1.2, 2.0, 1.6, 1.3)
		var f := frame(Vector2(-6.9, B - 0.1), Vector2(-4.5, B - 0.1), Vector2(-5, 0))
		board_roof(f, 0.0, 2.4, 3.1, 1.9, 0.7)
		timber(P(f, 0.2, -2.0, 1.7), P(f, 0.2, 2.45, 1.7), 0.2)
		if lod == 0:
			block("plain", -7.9, -7.5, -0.7, 0.18, -3.6, -1.6, GREY_TRIM.darkened(0.1), GREY_TRIM))
	on_land(2, func() -> void:
		barrel(Vector3(2.5, -0.2, -6.9), 0.62, 1.7)
		barrel(Vector3(4.0, -0.2, -6.6), 0.55, 1.4))


func _things() -> void:
	# On the floor of the hall
	at_place(4.6, -2.6, 90, func() -> void: work_table(3.2, 1.5), 0.45)
	at_place(4.4, 1.4, 60, func() -> void: big_anvil(1.05), 0.45)
	at_place(3.0, -4.4, 45, func() -> void: suit(JERKIN, false, 0.95), 0.45)
	at_place(1.4, 2.6, 60, func() -> void: suit(PLATE_SUIT, true, 0.95), 0.45)
	# Outside
	on_land(4, func() -> void:
		at_place(-5.0, 4.8, 20, func() -> void: suit(PLATE_SUIT, true, 1.05))
		barrel(Vector3(-7.2, -0.2, 4.6), 0.6, 1.6))
	on_land(3, func() -> void:
		var wall_ := room(1.5, 5.6, 4.6, 5.1)      # low wall with helmets on it
		for i in 4:
			mason(wall_[i], 0, 0.95, G)
		block("wood", 1.4, 5.7, 0.95, 1.1, 4.5, 5.2, TIMBER, TIMBER_L, "wood")
		hang(HELMETS, frame(Vector2(1.5, 4.9), Vector2(5.6, 4.9), Vector2(0, 0)), 2.0, 1.0, 2.6, 0.0)
		shield(3, wall_[0], 0.8, 0.05, 1.35, 0.3)
		shield(1, wall_[0], 3.4, 0.05, 1.35, 0.3)
		at_place(3.4, 6.6, 15, func() -> void: mail_box(0.7))
		g_(STEEL_PLATES, [Vector3(6.9, 0, 3.9), Vector3(6.9, 0, 2.1), Vector3(6.45, 1.7, 2.1), Vector3(6.45, 1.7, 3.9)], Vector3(1, 0.2, 0), false, true)
		if lod == 0:
			crate(5.9, 6.5, 0.0, 0.55))
	on_land(2, func() -> void:
		g_(STEEL_PLATES, [Vector3(6.9, 0, -3.0), Vector3(6.9, 0, -4.8), Vector3(6.45, 1.7, -4.8), Vector3(6.45, 1.7, -3.0)], Vector3(1, 0.2, 0), false, true)
		barrel(Vector3(7.1, -0.2, -5.9), 0.6, 1.6))
