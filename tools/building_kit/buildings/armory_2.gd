extends ArmoryParts
## Shieldsmith: a steep blue roof with a dragon's head at each end, a green porch, a great chimney with a forge, painted shields everywhere.

const L := -4.6
const R := 4.7
const B := -5.0
const F := 2.0
const MID := -1.5
const E := 4.2
const TOP := 11.4
const BLUE_TINT := Color(0.64, 0.80, 1.0)
const SEA := Color(0.72, 0.94, 0.68)
const SEA_C := Color("5b7566")


func layout() -> void:
	begin_keeps()
	_house()
	_porch()
	_chimney()
	if lod < 2:
		_things()


func _house() -> void:
	var line := [Vector2(4.35, 2.55), Vector2(0, TOP)]
	bowed(line, MID, L - 0.5, R + 1.1, true, OLD_SLATE, "granarysolid", 5.4, BLUE_TINT, BLUE_C)
	var w := storey(L, R, B, F, 1.1, E, ["BBLB", "LBB", "BLBB", "BLB"])
	for i in 4:
		mason(w[i], 0, 1.1, Color(0.84, 0.83, 0.82))
	for i: int in [1, 3]:
		under_bow(ROUND_GABLE, "granarysolid", w[i], line, E, 0.3)
	if lod == 2:
		return
	# Ridge beam with crossed laths, ending in dragons
	timber(Vector3(L - 1.0, TOP + 0.2, MID), Vector3(R + 1.2, TOP + 0.2, MID), 0.46, true)
	at_place(R + 1.2, MID, 90, func() -> void: dragon(1.1), TOP + 0.1)
	at_place(L - 1.0, MID, 270, func() -> void: dragon(1.1), TOP + 0.1)
	if lod == 0:
		for i in 6:
			var x := lerpf(L + 0.3, R + 0.3, i / 5.0)
			for s: float in [-1.0, 1.0]:
				timber(Vector3(x, TOP - 1.15, MID + 0.78 * s), Vector3(x, TOP + 0.95, MID - 0.3 * s), 0.15)
		for s: float in [-1.0, 1.0]:      # ends of the purlins under the front gable
			for k: float in [0.2, 0.45, 0.7]:
				var q: Vector2 = line[0].lerp(line[1], k)
				pole(Vector3(R - 0.1, q.y - 0.45, MID + q.x * s), Vector3(R + 1.0, q.y - 0.45, MID + q.x * s), 0.14, 0.14, 4, TIMBER, true)
	# Shop side: a counter under a roof of boards, three shields above
	var f: Dictionary = w[1]
	board_roof(f, 0.5, 6.5, 5.0, 1.7, 1.1)
	for k in 3:
		shield([0, 1, 2][k], f, 2.0 + 1.5 * k, 5.35, 1.45, 0.1)
	poly("", "plain", [P(f, 0.8, 1.5, 0.05), P(f, 3.6, 1.5, 0.05), P(f, 3.6, 3.7, 0.05), P(f, 0.8, 3.7, 0.05)], f.n, Color("4a3a30"))
	hang(HELMETS, f, 2.2, 1.6, 2.6, 0.2)
	hang(TONGS, f, 2.2, 2.7, 2.2, 0.08)
	e_(PLANKS_, [P(f, 0.6, 0, 0.6), P(f, 3.8, 0, 0.6), P(f, 3.8, 1.4, 0.6), P(f, 0.6, 1.4, 0.6)], f.n, true)
	for u: float in [0.6, 3.8]:
		poly("", "plain", [P(f, u, -0.8, 0), P(f, u, -0.8, 0.6), P(f, u, 1.4, 0.6), P(f, u, 1.4, 0)], f.u * (1.0 if u > 1.0 else -1.0), TIMBER)
	poly("", "plain", [P(f, 0.6, -0.9, 0.6), P(f, 3.8, -0.9, 0.6), P(f, 3.8, 0, 0.6), P(f, 0.6, 0, 0.6)], f.n, TIMBER)
	poly("", "wood", [P(f, 0.4, 1.42, 0.8), P(f, 4.0, 1.42, 0.8), P(f, 4.0, 1.42, 0), P(f, 0.4, 1.42, 0)], Vector3.UP, Color(1.15, 1.08, 1.0))
	on_m(STRAP_DOOR, f, 5.4, 1.9, 0.0, 3.0, 0.07)
	# Long side behind: door, windows, wood under a little roof
	var b_: Dictionary = w[2]
	on_m(STRAP_DOOR, b_, 5.4, 1.9, 0.3, 3.3, 0.07)
	hang_g(STONE_LIGHT, b_, 7.8, 1.5, 1.2)
	on_land(2, func() -> void:
		if lod == 0:
			for k in 2:
				var h := 0.32 - 0.17 * k
				block("plain", R - 6.5 - 0.1 * k, R - 4.3 + 0.1 * k, -0.7, h, B - 0.6 - 0.5 * k, B, GREY_TRIM.darkened(0.1), GREY_TRIM)
		logs(b_, 1.7, 2.6, 1.5, 1.0)
		board_roof(b_, 0.2, 3.2, 3.0, 1.6, 0.8)
		for u: float in [0.4, 3.0]:
			timber(P(b_, u, -2.0, 1.4), P(b_, u, 2.25, 1.4), 0.18)
		barrel(Vector3(R + 0.9, -0.2, B - 0.5), 0.62, 1.7))


func _porch() -> void:
	board_floor(-3.6, 2.4, F, 6.0, 0.7)
	# Low storey that looks out of the roof, then the porch roof below it
	var w := room(-3.2, 2.2, -1.0, 1.55)
	var hi := [Vector3(-3.7, 7.35, 2.25), Vector3(2.7, 7.35, 2.25), Vector3(2.7, 9.3, -0.45), Vector3(-3.7, 9.3, -0.45)]
	var lo := [Vector3(-3.9, 3.95, 6.7), Vector3(2.7, 3.95, 6.7), Vector3(2.7, 6.0, 1.4), Vector3(-3.9, 6.0, 1.4)]
	for p: Array in [hi, lo]:
		laid(OLD_SLATE, "granarysolid", p, Vector3(0, 1, 0.4), 5.0, SEA if p == lo else SEA.lerp(BLUE_TINT, 0.6), SEA_C if p == lo else SEA_C.lerp(BLUE_C, 0.5))
		if lod < 2:
			var d := Vector3(0, -0.24, 0)
			poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), Vector3.DOWN, OAK_B.darkened(0.25))
			for q: Array in [[p[0], p[1], Vector3(0, 0, 1)], [p[0], p[3], Vector3(-1, 0, 0)], [p[1], p[2], Vector3(1, 0, 0)]]:
				poly("", "plain", [q[0] + d, q[1] + d, q[1], q[0]], q[2], TIMBER)
	for i: int in [0, 1, 3]:
		if lod == 2:
			poly("", "plain", [P(w[i], 0, 5.0, 0), P(w[i], w[i].len, 5.0, 0), P(w[i], w[i].len, 7.6, 0), P(w[i], 0, 7.6, 0)], w[i].n, Color("c4ab86"))
		elif i == 0:
			for k in 2:
				on_m(LIT_FRAME, w[0], 1.35 + 2.7 * k, 2.7, 5.7, 7.5, 0.0, true)
		else:
			poly("", "plain", [P(w[i], 0 if i == 1 else w[i].len, 5.0, 0), P(w[i], 0 if i == 1 else w[i].len, 7.6, 0), P(w[i], w[i].len if i == 1 else 0.0, 9.2, 0)], w[i].n, Color("d9c7a2"))
	for x: float in [-3.4, -1.4, 0.5, 2.2]:
		timber(Vector3(x, 0.7, 5.8), Vector3(x, 4.2, 5.8), 0.32)
		if lod == 0:
			for y: float in [0.9, 2.2, 3.6]:
				block("plain", x - 0.2, x + 0.2, y - 0.12, y + 0.12, 5.6, 6.0, IRON.lightened(0.1), IRON)
	if lod == 2:
		return
	timber(Vector3(-3.7, 4.2, 5.8), Vector3(2.5, 4.2, 5.8), 0.3)
	for q: Array in [[Vector2(-3.4, F), Vector2(-3.4, 5.8)], [Vector2(0.5, 5.8), Vector2(2.2, 5.8)], [Vector2(2.2, 5.8), Vector2(2.2, F)]]:      # parapets of boards
		var a := v3(q[0], 0.7)
		var z := v3(q[1], 0.7)
		var up := Vector3(0, 1.0, 0)
		for s: float in [1.0, -1.0]:
			e_(PLANKS_, [a, z, z + up, a + up], (z - a).cross(Vector3.UP) * s, true)
		timber(a + Vector3(0, 1.45, 0), z + Vector3(0, 1.45, 0), 0.18)
	var f := frame(Vector2(L, F + 0.06), Vector2(R, F + 0.06), Vector2(0, -9))
	on_m(STRAP_DOOR, f, 3.6, 2.0, 0.7, 3.8, 0.08)
	at_place(1.2, 3.6, 10, func() -> void: suit(PLATE_SUIT, false, 1.0), 0.7)
	if lod == 0:
		timber(Vector3(-2.5, 2.9, 5.8), Vector3(-1.4, 4.1, 5.8), 0.16)
		timber(Vector3(1.5, 2.9, 5.8), Vector3(0.5, 4.1, 5.8), 0.16)
		poly("", "plain", [Vector3(0.8, 1.2, 6.02), Vector3(1.7, 1.35, 6.02), Vector3(1.8, 2.25, 6.02), Vector3(0.7, 2.25, 6.02)], Vector3(0, 0, 1), Color("a8623c"))
		on_land(4, func() -> void: block("wood", -1.2, 0.3, -0.5, 0.35, 6.0, 6.7, TIMBER, TIMBER_L, "wood"))


func _chimney() -> void:
	# Brick below, a belt of stone, then an old plastered shaft that grows narrower
	var a := room(-7.3, -4.5, -1.7, 1.5)
	var c := room(-7.0, -4.6, -1.4, 1.2)
	var d := room(-6.6, -5.0, -0.9, 0.7)
	for i in 4:
		bricks(a[i], 0, a[i].len, 0, 6.2)
		poly("", "plain", [P(a[i], 0, ROOT, 0), P(a[i], a[i].len, ROOT, 0), P(a[i], a[i].len, 0, 0), P(a[i], 0, 0, 0)], a[i].n, BRICK_C)
		face("fieldstone" if lod < 2 else "plain", [P(a[i], 0, 6.6, 0), P(a[i], a[i].len, 6.6, 0), P(c[i], c[i].len, 8.0, 0), P(c[i], 0, 8.0, 0)], a[i].n + Vector3.UP * 0.2, Color(1.0, 0.94, 0.8) if lod < 2 else Color("b3a588"))
		if lod < 2:
			e_(OLD_PLASTER, [P(c[i], 0, 8.0, 0), P(c[i], c[i].len, 8.0, 0), P(d[i], d[i].len, 13.2, 0), P(d[i], 0, 13.2, 0)], c[i].n, true)
		else:
			poly("", "plain", [P(c[i], 0, 8.0, 0), P(c[i], c[i].len, 8.0, 0), P(d[i], d[i].len, 13.2, 0), P(d[i], 0, 13.2, 0)], c[i].n, Color("d6c7a8"))
	block("plain", -7.55, -4.4, 6.15, 6.6, -1.95, 1.75, GREY_TRIM.darkened(0.05), GREY_TRIM.lightened(0.1))
	block("plain", -6.85, -4.75, 13.2, 13.75, -1.15, 0.95, GREY_TRIM.darkened(0.08), GREY_TRIM.lightened(0.08))
	if lod == 2:
		return
	pole(Vector3(-5.6, 13.7, 0.2), Vector3(-5.6, 15.3, 0.2), 0.42, 0.36, 7 if lod == 0 else 4, Color("8d827c"), true)
	pole(Vector3(-6.2, 13.7, -0.5), Vector3(-6.2, 14.6, -0.5), 0.26, 0.24, 5 if lod == 0 else 4, Color("8d827c"))
	pole(Vector3(-6.2, 14.6, -0.5), Vector3(-6.2, 15.0, -0.5), 0.34, 0.0, 5 if lod == 0 else 4, Color("776d68"))
	hang(FIRE_MOUTH, a[0], 1.4, 1.1, 2.4)
	shield(0, a[0], 0.75, 6.75, 1.25, 0.12)
	shield(1, a[0], 2.05, 6.75, 1.25, 0.12)
	block("plain", -7.4, -4.4, -0.9, 1.05, 1.5, 2.3, BRICK_C, GREY_TRIM)
	on_c(GOTHIC, a[3], 1.6, 0.0, 0.01)
	on_wall(DARK_ARCH, a[2], 0.6, 2.2, 0.0, 1.9, 0.07, "barracks")
	on_land(1, func() -> void:
		logs(a[2], 1.4, 1.3, 0.8, 0.6)
		stump(Vector3(-7.0, 0, -4.2), 0.55)
		barrel(Vector3(-5.4, -0.2, -5.4), 0.6, 1.7)
		barrel(Vector3(-7.1, -0.2, -2.7), 0.55, 1.5)
		if lod == 0:
			rack(SPEARS, -2.4, -6.0, 180, 2.4, 2.6))


func _things() -> void:
	on_land(4, func() -> void:
		at_place(-5.6, 4.7, 60, func() -> void: big_anvil(1.15))
		tub(Vector3(-7.1, 0, 3.0), 0.65, 1.4)
		stump(Vector3(-7.1, 0, 6.4), 0.5))
	on_land(3, func() -> void:
		at_place(3.2, 6.75, 20, func() -> void: work_table(2.7, 1.2))
		at_place(5.6, 6.6, 20, func() -> void: mail_box(0.7))
		barrel(Vector3(6.4, -0.2, 2.7), 0.68, 1.8)
		# Rack with shields that stand one behind the other
		if lod == 0:
			for x: float in [2.9, 5.5]:
				timber(Vector3(x, -0.5, 3.4), Vector3(x, 1.9, 3.4), 0.18)
			timber(Vector3(2.8, 1.8, 3.4), Vector3(5.6, 1.8, 3.4), 0.14)
			timber(Vector3(2.8, 0.2, 3.9), Vector3(5.6, 0.2, 3.9), 0.14)
		for k in 4:
			var x := 3.3 + 0.62 * k
			var c := part_of(ROUND_SHIELDS, [3, 1, 0, 2][k] / 4.0, ([3, 1, 0, 2][k] + 1) / 4.0)
			g_(c, [Vector3(x - 0.45, 0.2, 4.35), Vector3(x + 0.55, 0.2, 3.45), Vector3(x + 0.45, 1.6, 3.35), Vector3(x - 0.55, 1.6, 4.25)], Vector3(1, 0, 1), false, true))
	on_land(2, func() -> void:
		stump(Vector3(6.5, 0, -6.6), 0.5)
		logs(frame(Vector2(R, B), Vector2(R, B + 2.4), Vector2(0, -3)), 1.2, 1.4, 0.8, 0.8))
