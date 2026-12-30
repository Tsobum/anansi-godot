extends ForgeParts
## Forge: a tall timbered house with owls on its ridge, an open smithy under tiles beside it and a watchtower behind.

const H := Color(0.95, 0.91, 0.84)
const Q := Color(0.86, 0.86, 0.86)
const E := 4.0       # eave of the smithy


func layout() -> void:
	begin_keeps()
	_house()
	_smithy()
	_tower()
	if lod < 2:
		_things()


func _house() -> void:
	var s := room(-6.9, -0.9, -3.4, 4.2)
	for i in 4:
		if lod < 2:
			var n := 2 if lod == 0 else 1
			for k in n:
				m__(CRACKED, [P(s[i], s[i].len * k / n, 0, 0), P(s[i], s[i].len * (k + 1) / n, 0, 0), P(s[i], s[i].len * (k + 1) / n, 3.4, 0), P(s[i], s[i].len * k / n, 3.4, 0)], s[i].n, true)
			corner(s[i], 0, 3.4, Q)
		poly("", "plain", [P(s[i], 0, ROOT, 0), P(s[i], s[i].len, ROOT, 0), P(s[i], s[i].len, 0 if lod < 2 else 3.4, 0), P(s[i], 0, 0 if lod < 2 else 3.4, 0)], s[i].n, Color("c6b695"))
	var w := storey(-7.3, -0.5, -3.8, 4.6, 3.4, 6.7, ["LBL", "BLB", "LBL", "BLB"])
	for i: int in [0, 2]:
		if lod < 2:
			gable(LIT_GABLE, "barrackssolid", w[i], 6.7, 12.8)
		else:
			poly("", "plain", [P(w[i], 0, 6.7, 0), P(w[i], w[i].len, 6.7, 0), P(w[i], w[i].len / 2, 12.8, 0)], w[i].n, Color("c4ab86"))
	pitched(-7.3, -0.5, -3.8, 4.6, 6.7, 12.8, false, "shingles", Color.WHITE, 0.55, [-1.0, 1.0], OAK_B)
	if lod == 2:
		return
	at_place(-0.95, 1.7, 90, func() -> void: small_dormer(2.2, 7.7, 9.4, 11.0, 1.9))
	at_place(-6.85, 0.4, 270, func() -> void: small_dormer(2.2, 7.7, 9.4, 11.0, 1.9))
	# Ridge beam that rises at its ends, with an owl on each
	var line := [Vector3(-3.9, 13.5, 5.9), Vector3(-3.9, 13.0, 2.4), Vector3(-3.9, 13.0, -1.6), Vector3(-3.9, 13.5, -5.1)]
	for i in 3:
		timber(line[i], line[i + 1], 0.42, i != 1)
	at_place(-3.9, 5.2, 0, func() -> void: owl(1.15), 13.6)
	at_place(-3.9, -4.4, 180, func() -> void: owl(1.15), 13.6)
	# Two bays under little roofs
	for x: float in [-6.05, -1.75]:
		storey(x - 0.85, x + 0.85, 4.6, 5.2, 4.1, 6.3, ["L", "B", "", "B"])
		lean(SMALL_TILES, Vector3(x - 1.1, 6.2, 5.6), Vector3(x + 1.1, 6.2, 5.6), Vector3(x + 1.1, 7.2, 4.6), Vector3(x - 1.1, 7.2, 4.6), OAK_B, "granarysolid")
	on_m(STRAP_DOOR, s[0], 4.3, 1.9, 0.0, 2.9, 0.06)
	hang(LIT_SHUTTERS, s[0], 1.8, 1.1, 1.9)
	hang(LIT_SHUTTERS, s[2], 2.0, 1.1, 1.9)
	hang(LIT_SHUTTERS, s[3], 2.2, 1.1, 1.9)
	on_m(STRAP_DOOR, s[3], 5.4, 1.8, 0.0, 2.8, 0.06)
	hang(TONGS, s[1], 1.9, 1.9, 2.4)
	block("wood", -0.9, -0.1, 1.05, 1.2, 0.9, 3.6, TIMBER_L, TIMBER_L, "wood")
	if lod == 0:
		for u: float in [0.4, 5.6]:
			timber(P(s[0], u, 2.4, 0.0), P(s[0], u, 3.4, 0.4), 0.2)
			lamp(P(w[0], u * 1.13, 3.9, 0.5) if u > 1.0 else P(w[0], 0.1, 3.9, 0.5))
		on_land(4, func() -> void:
			block("plain", -3.7, -1.5, -0.8, 0.2, 4.2, 5.3, GREY_TRIM.darkened(0.1), GREY_TRIM)
			block("plain", -3.4, -1.8, 0.2, 0.42, 4.2, 4.8, GREY_TRIM.darkened(0.05), GREY_TRIM.lightened(0.08)))


func _smithy() -> void:
	pitched(-0.6, 6.5, -3.1, 2.5, E, 7.2, true, "shingles", Color.WHITE, 0.6, [1.0], OAK_B)
	pitched(-0.4, 3.0, -0.3, 4.3, E, 6.2, false, "shingles", Color.WHITE, 0.45, [1.0], OAK_B)
	for q: Array in [[6.3, 2.3], [6.3, -2.9], [2.9, 4.1], [-0.3, 4.1]]:
		timber(Vector3(q[0], ROOT * 0.7, q[1]), Vector3(q[0], E, q[1]), 0.38)
		if lod == 0:
			block("plain", q[0] - 0.32, q[0] + 0.32, -0.6, 0.5, q[1] - 0.32, q[1] + 0.32, GREY_TRIM.darkened(0.1), GREY_TRIM)
	# Wall at the back: timbered outside, plain inside
	var o := room(-0.6, 6.3, -3.1, 0.0)
	mason(o[2], 0, 1.0 if lod < 2 else E, Color(0.84, 0.83, 0.82))
	if lod < 2:
		for i in 3:
			on_m(BARE_FRAME, o[2], o[2].len * (i + 0.5) / 3, o[2].len / 3, 1.0, E, 0.0, true)
	var n := frame(Vector2(-0.6, -2.95), Vector2(6.3, -2.95), Vector2(0, -9))
	face("plaster" if lod < 2 else "plain", [P(n, 0, 0, 0), P(n, n.len, 0, 0), P(n, n.len, E, 0), P(n, 0, E, 0)], n.n, Color(0.92, 0.86, 0.74) if lod < 2 else Color("b5a585"))
	poly("", "plain", [P(n, 0, ROOT, 0), P(n, n.len, ROOT, 0), P(n, n.len, 0, 0), P(n, 0, 0, 0)], n.n, Color("b5a585"))
	stack(4.4, -3.3, 3.2, 10.0, 0.7)
	if lod == 2:
		return
	truss(Vector3(6.4, E, 2.5), Vector3(6.4, E, -3.1), 6.9)
	truss(Vector3(-0.4, E, 4.2), Vector3(3.0, E, 4.2), 5.9)
	timber(Vector3(3.0, E, 2.4), Vector3(6.4, E, 2.4), 0.3)
	if lod == 0:
		for s: Array in [[Vector3(6.3, 2.8, 2.3), Vector3(6.3, 3.9, 1.2)], [Vector3(6.3, 2.8, -2.9), Vector3(6.3, 3.9, -1.8)], [Vector3(6.3, 2.8, 2.3), Vector3(5.2, 3.9, 2.3)], [Vector3(2.9, 2.8, 4.1), Vector3(1.9, 3.9, 4.1)], [Vector3(-0.3, 2.8, 4.1), Vector3(0.7, 3.9, 4.1)]]:
			timber(s[0], s[1], 0.2)
	on_land(2, func() -> void: kiln(Vector2(3.2, -1.7), 1.05, 2.9, 45, 6.2))
	hang(HUNG_BLADES, n, 1.5, 1.6, 2.2, 0.08)
	hang(SHIELDS, n, 5.9, 0.0, 1.6, 0.4)
	hang(HELMETS, n, 5.9, 2.0, 1.6, 0.1)
	# Outdoor hearth on the other side of the wall, under the same chimney
	var g := room(3.4, 5.4, -4.4, -3.1)
	for i: int in [1, 2, 3]:
		mason(g[i], 0, 3.0, Color(0.84, 0.83, 0.82))
	tile_top(g, 3.0)
	hang(FIRE_MOUTH, g[2], 1.0, 0.5, 1.5)
	on_land(2, func() -> void:
		logs(g[2], -0.9, 1.3, 0.8, 0.5))


## Stone slope from the hearth's top up to its chimney.
func tile_top(g: Array[Dictionary], y: float) -> void:
	var t := room(3.7, 5.1, -4.0, -3.1)
	for i: int in [1, 2, 3]:
		poly("", "plain", [P(g[i], 0, y, 0), P(g[i], g[i].len, y, 0), P(t[i], t[i].len, y + 0.9, 0), P(t[i], 0, y + 0.9, 0)], g[i].n + Vector3.UP, GREY_TRIM)


func _tower() -> void:
	var f := room(-0.5, 2.7, -7.2, -4.0)
	for i in 4:
		mason(f[i], 0, 11.0, H)
		corner(f[i], 0, 10.4, Q)
	var g := storey(-0.95, 3.15, -7.65, -3.55, 11.0, 13.6, ["LB", "BL", "LB", "BL"])
	var c := [Vector3(-1.5, 13.4, -3.0), Vector3(3.7, 13.4, -3.0), Vector3(3.7, 13.4, -7.95), Vector3(-1.5, 13.4, -7.95)]
	var m := Vector3(1.1, 0, -5.6)
	for i in 4:      # a pointed roof that bends outwards at its foot
		var a: Vector3 = c[i]
		var b_: Vector3 = c[(i + 1) % 4]
		var tip := m + Vector3(0, 18.6, 0)
		var out := (a + b_) / 2 * Vector3(1, 0, 1) - m
		if lod == 2:
			poly("", "plain", [a, b_, tip], out + Vector3.UP, RED_ROOF)
			continue
		var p := a.lerp(tip, 0.40) - Vector3(0, 0.4, 0)
		var q := b_.lerp(tip, 0.40) - Vector3(0, 0.4, 0)
		face("shingles", [a, b_, q, p], out + Vector3.UP * 2.0)
		slope_tip([p, q, tip], out + Vector3.UP)
	flag_(m + Vector3(0, 18.4, 0), 2.4, FLAG_RED, 2.0)
	if lod == 2:
		return
	poly("", "plain", c, Vector3.DOWN, OAK_B.darkened(0.3))
	for i in 4:
		if lod == 0:
			for u: float in [0.2, 1.6, 3.0]:
				timber(P(f[i], u, 9.9, 0.0), P(f[i], u, 11.0, 0.45), 0.2)
		if i != 0:
			on_m(ARROW_WINDOW, f[i], 1.6, 0.8, 3.4, 4.9)
		on_m(ARROW_WINDOW, f[i], 1.6, 0.8, 7.6, 9.1)
	ivy(f[2], 0.7, 0.0, 6.0, 0.6, 6)
	ivy(f[3], 0.8, 0.0, 5.0, 0.6, 6)


func slope_tip(p: Array, out: Vector3) -> void:
	var l: float = p[0].distance_to(p[1]) / 4.6
	var h: float = ((p[0] + p[1]) / 2).distance_to(p[2]) / 4.6
	poly("", "shingles", p, out, Color.WHITE, [Vector2(0, h), Vector2(l, h), Vector2(l / 2, 0)])


func _things() -> void:
	on_land(3, func() -> void:
		at_place(3.6, 6.2, 30, func() -> void: big_anvil(1.1))
		tub(Vector3(5.4, 0, 6.9), 0.62, 1.0)
		at_place(6.2, 4.0, 40, func() -> void: work_table(2.6, 1.2))
		if lod == 0:
			lamp(Vector3(6.9, 1.2, 3.6))
			pole(Vector3(7.3, 0, 5.8), Vector3(7.3, 0.7, 5.8), 0.28, 0.36, 5, TIMBER, true)
		at_place(1.2, 3.2, 0, func() -> void: coal_box(0.6)))
	on_land(2, func() -> void:
		rack(SPEARS, 7.4, -0.4, 90, 2.4, 2.8)
		barrel(Vector3(7.2, -0.2, -2.6), 0.5, 1.4)
		pickets(Vector2(7.6, -3.6), Vector2(7.6, -7.6))
		pickets(Vector2(7.6, -7.6), Vector2(3.6, -7.6)))
	on_land(1, func() -> void:
		pickets(Vector2(-1.6, -7.6), Vector2(-7.7, -7.6))
		pickets(Vector2(-7.7, -7.6), Vector2(-7.7, -4.2))
		barrel(Vector3(-1.6, -0.2, -4.6), 0.55, 1.6)
		logs(frame(Vector2(-0.9, -3.4), Vector2(-6.9, -3.4), Vector2(-4, 0)), 5.2, 1.9, 1.0, 0.8))
	on_land(4, func() -> void:
		pickets(Vector2(-7.7, 4.4), Vector2(-7.7, 7.6))
		# Cask on a cross stand
		pole(Vector3(-6.6, 1.35, 6.6), Vector3(-4.7, 1.35, 6.6), 0.6, 0.6, 8 if lod == 0 else 5, TIMBER.lightened(0.05), true)
		if lod == 0:
			pole(Vector3(-4.7, 1.35, 6.6), Vector3(-6.6, 1.35, 6.6), 0.6, 0.6, 8, TIMBER.lightened(0.05), true)
			for x: float in [-6.2, -5.1]:
				pole(Vector3(x - 0.08, 1.35, 6.6), Vector3(x + 0.08, 1.35, 6.6), 0.65, 0.65, 8, IRON, true)
				for s: float in [-1.0, 1.0]:
					timber(Vector3(x, -0.4, 6.6 - 0.75 * s), Vector3(x, 1.25, 6.6 + 0.6 * s), 0.16)
		barrel(Vector3(-0.7, -0.2, 5.0), 0.45, 1.3)
		crop(WHEEL, [Vector3(-0.5, 0, 5.7), Vector3(0.9, 0, 5.3), Vector3(0.8, 1.4, 5.0), Vector3(-0.6, 1.4, 5.4)], Vector3(0.3, 0, 1), true)
		block("wood", -6.4, -4.2, -0.4, 0.45, 4.3, 5.0, TIMBER_L, Color("5d4a35")))
	for x: float in [-5.9, -4.8]:
		tuft(x, 0.45, 4.65, 1.1, LAVENDER, 0.0)
