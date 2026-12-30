extends InnParts
## Inn: a tall house with a wing to the right and a low one to the left, an open pavilion with tables, a bar under an awning,
## and stone steps up to the door.

const EAVE := 8.8
const TOP := 14.9


func layout() -> void:
	var fine := lod == 0
	cobbles(PackedVector2Array([Vector2(-7.7, 0.2), Vector2(-7.75, 4.6), Vector2(-6.4, 6.6), Vector2(-2.6, 7.2), Vector2(1.4, 7.6), Vector2(4.6, 6.4), Vector2(7.0, 3.6), Vector2(7.8, 0.4), Vector2(7.8, -4.8), Vector2(6.4, -6.8), Vector2(2.6, -7.6), Vector2(-2.4, -7.6), Vector2(-6.2, -6.6), Vector2(-7.5, -3.8)]))
	# Main house, gable to the front
	var g := stone_room(-2.4, 2.2, -6.0, 3.0, 4.9)
	var w := framed(-2.7, 2.5, -6.3, 3.3, 4.9, EAVE, ["psP", "wqqq" if fine else "wq", "psP", "qqwq"])
	for i: int in [0, 2]:
		gable(BLUE_GABLE, "innsolid", w[i], EAVE, TOP)
	slate_roof(-2.7, 2.5, -6.3, 3.3, EAVE, TOP, false, [-1.0, 1.0], 4, 0.6)
	at_place(2.05, 1.0, 90, func() -> void: dormer(1.7, 9.9, 11.4, 12.6, 1.5))
	at_place(-2.25, 0.6, 270, func() -> void: dormer(1.7, 9.9, 11.4, 12.6, 1.5))
	# Wing to the right
	var r := stone_room(2.2, 5.6, -5.0, -1.0, 4.4, GREY_STONE, [0, 1, 2])
	var rw := framed(2.5, 5.9, -5.2, -0.8, 4.4, 8.2, ["q", "pwP", "wq", ""])
	gable(BLUE_GABLE, "innsolid", rw[1], 8.2, 12.6)
	slate_roof(0.2, 5.9, -5.2, -0.8, 8.2, 12.6, true, [1.0], 2, 0.55)
	# Corner between them, under one long slope
	var c := stone_room(2.2, 4.4, -1.0, 2.2, 3.5, GREY_STONE, [0, 1])
	var cw := framed(2.5, 4.7, -0.8, 2.5, 3.5, 6.2, ["q", "wq", "", ""], fine)
	poly("", "plain", [P(cw[0], 0, 6.2, 0), P(cw[0], cw[0].len, 6.2, 0), P(cw[0], 0, 9.0, 0)], cw[0].n, LIME_WALL)
	lean(BLUE_SLATE, Vector3(5.1, 5.85, 2.9), Vector3(5.1, 5.85, -0.8), Vector3(2.45, 9.1, -0.8), Vector3(2.45, 9.1, 2.9), BLUE_BEAM, "innsolid", 2)
	# Low wing to the left
	var l := stone_room(-6.4, -2.4, -5.4, -1.2, 3.8, GREY_STONE, [0, 2, 3])
	var lw := framed(-6.6, -2.7, -5.6, -1.0, 3.8, 7.0, ["qw", "", "wq", "pwP"])
	gable(BLUE_GABLE, "innsolid", lw[3], 7.0, 11.2)
	slate_roof(-6.6, -1.0, -5.6, -1.0, 7.0, 11.2, true, [-1.0], 2, 0.5)
	at_place(-4.7, -1.45, 0, func() -> void: dormer(1.7, 7.7, 9.0, 10.0, 1.3))
	chimney_stack(0.9, -3.0, 11.6, 16.2, 0.75, GREY_STONE if lod < 2 else Color.WHITE)
	if lod < 2:
		for x: float in [0.6, 1.2]:
			pole(Vector3(x, 16.2, -3.0), Vector3(x, 17.0, -3.0), 0.26, 0.2, 5 if fine else 4, TERRA, true)
	_entrance(g[0])
	_pavilion(fine)
	_bar(r[1], fine)
	# Windows and doors of the stone floor
	on_n(LIT_ARCH, c[0], 1.1, 1.2, 1.1, 2.9)
	on_n(LIT_ARCH, c[1], 1.6, 1.2, 1.1, 2.9)
	on_n(LINTEL_DOOR, g[2], 1.3, 1.9, 0.05, 2.9, 0.06)
	on_n(LIT_ARCH, g[2], 3.4, 1.2, 1.2, 3.0)
	on_n(LIT_ARCH, l[3], 1.2, 1.2, 1.1, 2.9)
	on_n(LINTEL_DOOR, l[2], 2.9, 1.9, 0.05, 2.9, 0.06)
	on_n(STONE_WINDOW, l[2], 1.0, 1.4, 1.3, 2.7)
	on_n(LIT_ARCH, l[0], 2.0, 1.2, 1.1, 2.9)
	on_n(STONE_WINDOW, r[2], 1.6, 1.4, 1.4, 2.8)
	if lod == 2:
		return
	# Behind: a stone lean-to, wood, crates
	stone_room(2.4, 5.0, -6.6, -5.0, 2.0, GREY_STONE, [1, 2, 3])
	lean(BLUE_SLATE, Vector3(5.2, 1.95, -6.85), Vector3(2.2, 1.95, -6.85), Vector3(2.2, 3.1, -5.0), Vector3(5.2, 3.1, -5.0), OAK_, "innsolid")
	logs(l[3], 3.1, 1.7, 1.2, 0.8)
	ivy(g[0], 4.3, 0.0, 4.8, 0.6, 6)
	ivy(l[2], 3.9 - 0.2, 0.0, 3.6, 0.5, 5)
	ivy(w[2], 4.9, 0.0, 6.8, 0.6, 6)
	barrel(Vector3(-2.0, 0.0, -6.9), 0.5, 1.35)
	barrel(Vector3(3.0, 0.0, 3.4), 0.48, 1.3)
	barrel(Vector3(5.5, 0.0, 0.2), 0.5, 1.4)
	if not fine:
		return
	on_wall(DORMER_WINDOW, room(2.4, 5.0, -6.6, -5.0)[2], 0.8, 1.8, 0.7, 1.5, 0.05, "innsolid")
	crate(-0.9, -6.75, 0.0, 0.42)
	crate(-0.9, -6.75, 0.84, 0.36)
	crate(5.4, 1.4, 0.0, 0.42)
	crate(-7.0, -4.9, 0.0, 0.4)
	barrel(Vector3(-5.4, 0.0, -6.1), 0.45, 1.2)
	barrel(Vector3(2.0, 0.0, 3.9), 0.42, 1.1)
	plant(BALL_TREE, Vector3(2.05, 1.0, 3.95), 0.95, 0.95)
	at_place(3.7, 3.35, 0, func() -> void: table_([Vector2(1.2, 0.2)], 1.6), 0.05)
	at_place(-3.9, -6.6, 200, func() -> void: small_cart(Color("7d8a4a")))
	lamp(P(g[2], 0.15, 2.6, 0.3))
	for q: Array in [[w[0], 0.3], [w[0], w[0].len - 0.3], [w[2], 0.3], [w[2], w[2].len - 0.3], [rw[1], 0.3], [rw[1], rw[1].len - 0.3]]:
		pole(P(q[0], q[1], (8.8 if q[0] != rw[1] else 8.2) - 1.1, 0), P(q[0], q[1], (8.8 if q[0] != rw[1] else 8.2) - 0.1, 0.55), 0.1, 0.12, 3, BLUE_BEAM)
	# Plain banner at the far end of the wing
	pole(Vector3(5.9, 7.4, -5.3), Vector3(7.5, 7.6, -5.3), 0.08, 0.06, 3, OAK_)
	n_(BLUE_BANNER, [Vector3(6.3, 5.4, -5.3), Vector3(7.3, 5.4, -5.3), Vector3(7.3, 7.5, -5.3), Vector3(6.3, 7.5, -5.3)], Vector3(0, 0, 1), false, true)
	slabs([[-0.2, 6.5, 0.6], [1.3, 6.7, 0.5], [5.6, 4.0, 0.6], [6.6, 2.0, 0.5], [0.2, -7.0, 0.45]], 0.09)


func _entrance(f: Dictionary) -> void:
	on_k(ARCHED_DOOR, f, 2.1, 2.3, 1.25, 4.45, 0.08)
	var n := 5 if lod == 0 else 3 if lod == 1 else 1
	for i in n:
		var y := 1.25 * (n - i) / n
		var z1 := 3.9 + 2.0 * i / n
		var z2 := 3.9 + 2.0 * (i + 1) / n if lod < 2 else 5.0
		poly("", "plain", [Vector3(-1.5, y, z2), Vector3(0.9, y, z2), Vector3(0.9, y, z1 if i else 3.0), Vector3(-1.5, y, z1 if i else 3.0)], Vector3.UP, CHALK.lightened(0.06 - 0.05 * (i % 2)))
		poly("", "plain", [Vector3(-1.5, y - 1.25 / n, z2), Vector3(0.9, y - 1.25 / n, z2), Vector3(0.9, y, z2), Vector3(-1.5, y, z2)], Vector3(0, 0, 1), CHALK.darkened(0.18))
	for x: float in [-1.7, 1.1]:     # cheek walls that slope down with the steps
		for s: float in [-1.0, 1.0]:
			var p := [Vector3(x + 0.2 * s, 0, 3.0), Vector3(x + 0.2 * s, 0, 5.9), Vector3(x + 0.2 * s, 0.85, 5.9), Vector3(x + 0.2 * s, 2.1, 3.9), Vector3(x + 0.2 * s, 2.1, 3.0)]
			poly("", "fieldstone" if lod < 2 else "plain", p, Vector3(s, 0, 0), GREY_STONE if lod < 2 else CHALK, p.map(func(v: Vector3) -> Vector2: return Vector2(v.z, -v.y) / 4.2))
		poly("", "plain", [Vector3(x - 0.27, 2.1, 3.9), Vector3(x + 0.27, 2.1, 3.9), Vector3(x + 0.27, 2.1, 3.0), Vector3(x - 0.27, 2.1, 3.0)], Vector3.UP, CHALK.lightened(0.1))
		poly("", "plain", [Vector3(x - 0.27, 0.85, 5.95), Vector3(x + 0.27, 0.85, 5.95), Vector3(x + 0.27, 2.1, 3.9), Vector3(x - 0.27, 2.1, 3.9)], Vector3(0, 1, 1), CHALK.lightened(0.1))
		poly("", "plain", [Vector3(x - 0.2, 0, 5.92), Vector3(x + 0.2, 0, 5.92), Vector3(x + 0.2, 0.85, 5.92), Vector3(x - 0.2, 0.85, 5.92)], Vector3(0, 0, 1), CHALK.darkened(0.08))
	if lod == 0:
		lamp(P(f, 0.6, 3.0, 0.3))
		lamp(P(f, 3.6, 3.0, 0.3))
		at_place(-0.3, 3.95, 0, func() -> void: _keg())


## Keg that hangs over the door.
func _keg() -> void:
	pole(Vector3(-0.5, 5.35, 0), Vector3(0.5, 5.35, 0), 0.34, 0.34, 7, OAK_)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", range(7).map(func(i: int) -> Vector3: return Vector3(0.5 * s, 5.35 + 0.34 * sin(TAU * i / 7), 0.34 * cos(TAU * i / 7))), Vector3(s, 0, 0), LOG.lightened(0.12))
		pole(Vector3(0.3 * s, 5.6, 0), Vector3(0.3 * s, 6.1, 0), 0.03, 0.03, 3, IRON)
	pole(Vector3(0, 6.1, -0.65), Vector3(0, 6.1, 0.2), 0.06, 0.05, 3, IRON)


func _pavilion(fine: bool) -> void:
	var x0 := -7.2
	var x1 := -3.0
	var z0 := 0.2
	var z1 := 5.4
	var y := 0.7
	block("fieldstone" if lod < 2 else "plain", x0, x1, DEEP, y, z0, z1, GREY_STONE if lod < 2 else CHALK.darkened(0.1), Color(1.12, 1.0, 0.88) if lod < 2 else OAK_.lightened(0.2), "wood" if lod < 2 else "plain")
	slate_roof(x0, x1, z0, z1, 4.5, 7.1, false, [-1.0, 1.0], 2, 0.45)
	for q: Vector2 in [Vector2(x0 + 0.3, z1 - 0.3), Vector2(x1 - 0.3, z1 - 0.3), Vector2(x0 + 0.3, z0 + 0.3), Vector2(x1 - 0.3, z0 + 0.3)]:
		pole(v3(q, y), v3(q, 4.5), 0.2, 0.2, 4, OAK_)
		if fine:
			for d: Vector3 in [Vector3(signf(-5.1 - q.x), 0, 0), Vector3(0, 0, signf(2.8 - q.y))]:
				pole(v3(q, 3.4), v3(q, 4.4) + d * 1.0, 0.1, 0.1, 3, OAK_)
	if lod == 2:
		return
	for z: float in ([z0 + 0.3, z1 - 0.3] if fine else [z1 - 0.3]):     # open trusses
		pole(Vector3(x0 + 0.1, 4.45, z), Vector3(x1 - 0.1, 4.45, z), 0.17, 0.17, 4, OAK_)
		pole(Vector3(-5.1, 4.4, z), Vector3(-5.1, 6.8, z), 0.13, 0.13, 4, OAK_)
		for s: float in [-1.0, 1.0]:
			pole(Vector3(-5.1, 4.6, z), Vector3(-5.1 + 1.1 * s, 5.7, z), 0.1, 0.1, 3, OAK_)
	rail_(CROSS_RAIL, Vector3(x0 + 0.1, y, z1 - 0.1), Vector3(-6.0, y, z1 - 0.1))
	rail_(CROSS_RAIL, Vector3(-4.2, y, z1 - 0.1), Vector3(x1 - 0.1, y, z1 - 0.1))
	rail_(CROSS_RAIL, Vector3(x0 + 0.1, y, z0 + 0.1), Vector3(x0 + 0.1, y, z1 - 0.1))
	for i in 2 if fine else 1:     # wooden steps
		block("wood", -5.95, -4.25, 0.0, 0.47 - 0.22 * i, z1, z1 + 0.45 + 0.4 * i, LOG, Color(1.15, 1.02, 0.9), "wood")
	for q: Array in [[-6.1, 1.6, 0.0], [-4.2, 1.7, 90.0], [-6.0, 3.8, 90.0], [-4.1, 4.0, 0.0]]:
		at_place(q[0], q[1], q[2], func() -> void: table_([Vector2(0.5, 0.75), Vector2(-0.5, -0.75)], 1.3), y)
	if fine:
		flags(Vector3(x0 + 0.3, 4.3, z1 - 0.1), Vector3(x1 - 0.3, 4.3, z1 - 0.1))
		lamp(Vector3(x0 - 0.05, 3.3, z1 + 0.1))
		plant(WHITE_TUB, Vector3(-2.5, 0.05, 4.7), 0.9, 1.1)
		plant(BALL_TREE, Vector3(-3.6, 0.05, 6.1), 0.9, 1.3)


func _bar(f: Dictionary, fine: bool) -> void:
	# f: the wall of the right wing, from z = -1.0 to -5.0
	on_wall(BAR_SHELVES, f, 0.2, 3.8, 1.0, 3.0, 0.05, "innsolid")
	lean(BLUE_SLATE, Vector3(7.65, 3.0, -0.7), Vector3(7.65, 3.0, -2.9), Vector3(5.62, 4.2, -2.9), Vector3(5.62, 4.2, -0.7), OAK_, "innsolid")
	n_(BLUE_CLOTH, [Vector3(7.7, 2.95, -2.95), Vector3(7.7, 2.95, -5.4), Vector3(5.62, 4.15, -5.4), Vector3(5.62, 4.15, -2.95)], Vector3(1, 1.5, 0), false, lod < 2)
	for z: float in [-0.95, -2.95, -5.2]:
		pole(Vector3(7.45, 0.0, z), Vector3(7.45, 3.05, z), 0.15, 0.15, 4 if fine else 3, OAK_)
	block("wood", 6.75, 7.4, 0.0, 1.35, -4.9, -1.1, Color(0.95, 0.84, 0.74), Color(1.25, 1.1, 0.95), "wood")
	if not fine:
		return
	for i in 4:     # bottles and a candle on the counter
		pole(Vector3(7.05, 1.35, -1.6 - 0.8 * i), Vector3(7.05, 1.75, -1.6 - 0.8 * i), 0.11, 0.05, 4, [TERRA, Color("e8c46a"), Color("7fa08a"), TERRA][i], true)
	for z: float in [-2.0, -3.9]:
		pole(Vector3(7.6, 0.05, z), Vector3(7.6, 0.85, z), 0.09, 0.09, 3, LOG_D)
	barrel(Vector3(7.1, 0.0, -5.9), 0.5, 1.35)
	lamp(Vector3(7.5, 2.2, -0.55))
