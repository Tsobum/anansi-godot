extends MineParts
## Quarry: a stone house against the rock, a winding tower on its roof, and rails that run from the old way in round to its arch.

const EAVE := 6.2
const RIDGE := 10.4
const HX0 := -1.6
const HX1 := 6.6
const HZ0 := -5.4
const HZ1 := 3.2


func layout() -> void:
	free = true
	_rock()
	pit_mouth(-8.6, -3.2, 0.6, 7.0, 3.6, 1.1)
	_house()
	_tower()
	on_land(4, func() -> void: _tracks())
	if lod < 2:
		_things()
	shrink(Vector2(-0.4, -0.2), 0.345)


func _rock() -> void:
	crag(Vector3(-5.6, 0, -6.6), Vector2(4.4, 4.0), 14.6, 7, 0.2)
	crag(Vector3(-0.6, 0, -8.6), Vector2(4.2, 2.6), 8.6, 5, 0.0)
	crag(Vector3(4.6, 0, -8.4), Vector2(3.8, 2.6), 11.6, 6, 0.5)
	crag(Vector3(8.6, 0, -6.6), Vector2(2.4, 3.0), 6.4, 5, 0.0)
	crag(Vector3(9.6, 0, -3.0), Vector2(1.4, 1.8), 4.4, 5, 0.5)
	crag(Vector3(-9.6, 0, -3.2), Vector2(2.0, 3.6), 9.4, 5, 0.0)
	crag(Vector3(-10.0, 0, 1.0), Vector2(1.6, 2.0), 6.0, 5, 0.5)
	crag(Vector3(-7.4, 7.5, -1.6), Vector2(2.6, 2.4), 3.6, 5, 0.0)
	crag(Vector3(-3.4, 7.5, -1.8), Vector2(2.4, 2.4), 4.4, 5, 0.4)
	tuft(-6.0, 14.0, -5.4, 3.0, TUFT, 20.0)
	tuft(4.4, 11.0, -8.0, 3.0, TUFT, 60.0)
	tuft(-10.0, 5.6, 1.0, 2.4)
	tuft(9.8, 4.2, -3.2, 2.4, TUFT, 10.0)
	if lod < 2:
		on_land(4, func() -> void:
			crag(Vector3(-9.6, 0, 5.0), Vector2(1.7, 1.5), 2.6, 5, 0.1))
		on_land(3, func() -> void:
			crag(Vector3(9.2, 0, 7.6), Vector2(1.3, 1.1), 1.7, 5, 0.1))


func _house() -> void:
	var f := room(HX0, HX1, HZ0, HZ1)
	for i in 4:
		poly("", "plain", [P(f[i], 0, ROOT, 0), P(f[i], f[i].len, ROOT, 0), P(f[i], f[i].len, 0.0 if lod < 2 else EAVE, 0), P(f[i], 0, 0.0 if lod < 2 else EAVE, 0)], f[i].n, Color("cbbb98"))
		if lod < 2:
			m__(CRACKED, [P(f[i], 0, 0, 0), P(f[i], f[i].len, 0, 0), P(f[i], f[i].len, EAVE, 0), P(f[i], 0, EAVE, 0)], f[i].n, true)
			quoin(f[i], 0, EAVE)
	for i: int in [0, 2]:
		var p := [P(f[i], -0.5, EAVE - 0.2, 0.3), P(f[i], f[i].len + 0.5, EAVE - 0.2, 0.3), P(f[i], f[i].len / 2, RIDGE, 0.3)]
		if lod == 2:
			poly("", "plain", p, f[i].n, TIMBER.darkened(0.2))
		else:
			var r := Rect2((TRUSS.position + Vector2.ONE) / 512.0, (TRUSS.size - Vector2(2, 2)) / 512.0)
			poly("", "minesolid", p, f[i].n, Color.WHITE, [Vector2(r.position.x, r.end.y), r.end, Vector2(r.get_center().x, r.position.y)])
	var m := (HX0 + HX1) / 2
	for s: float in [-1.0, 1.0]:
		var e := (HX1 - HX0) / 2 + 0.9
		var low := EAVE - 0.95
		var p := [Vector3(m + e * s, low, HZ1 + 0.9), Vector3(m + e * s, low, HZ0 - 0.9), Vector3(m, RIDGE + 0.15, HZ0 - 0.9), Vector3(m, RIDGE + 0.15, HZ1 + 0.9)]
		if s < 0:
			p = [p[1], p[0], p[3], p[2]]
		wooden(p)
		if lod == 0:
			var d := Vector3(0, -0.4, 0)
			poly("", "plain", [p[0], p[1], p[1] + d, p[0] + d], Vector3(s, 0, 0), TIMBER.darkened(0.2))
			poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), Vector3(-s, -1, 0), TIMBER.darkened(0.4))
			for q: Array in [[HZ1 + 0.9, 1.0], [HZ0 - 0.9, -1.0]]:
				poly("", "plain", [Vector3(m + e * s, low, q[0]), Vector3(m, RIDGE + 0.15, q[0]), Vector3(m, RIDGE - 0.35, q[0]), Vector3(m + e * s, low - 0.4, q[0])], Vector3(0, 0, q[1]), TIMBER.lightened(0.1))
	if lod == 2:
		return
	if lod == 0:
		timber(Vector3(m, RIDGE + 0.2, HZ0 - 1.1), Vector3(m, RIDGE + 0.2, HZ1 + 1.1), 0.5, true)
	on_wall(MINE_ARCH, f[0], 1.9, 6.7, 0.0, 4.8, 0.06, "mine")
	for u: float in [2.6, 6.2]:
		on_wall(WOOD_WINDOW, f[1], u - 1.0, u + 1.0, 1.9, 3.9, 0.08, "mine")
	on_wall(WOOD_WINDOW, f[2], 3.2, 5.2, 1.9, 3.9, 0.08, "mine")
	# Doors, open
	for s: Array in [[2.4, -0.55], [6.2, 0.55]]:
		var a: Vector3 = P(f[0], s[0], 0, 0.1)
		var b_: Vector3 = a + f[0].u * s[1] * 1.6 + f[0].n * 1.6
		var c := DOOR_LEAF
		var h := Vector3(0, 4.0, 0)
		m__(c, [b_, a, a + h, b_ + h], Vector3(signf(s[1]) * -1.0, 0, 1), false, true)
	lamp(P(f[1], 0.7, 3.5, 0.5))
	if lod == 0:
		timber(P(f[1], 0.7, 4.4, 0.0), P(f[1], 0.7, 4.4, 0.7), 0.16)


func _tower() -> void:
	var x0 := 0.4
	var x1 := 4.8
	var z0 := -3.4
	var z1 := 1.0
	var top := 17.4
	for x: float in [x0, x1]:
		for z: float in [z0, z1]:
			timber(Vector3(x, RIDGE - 2.4, z), Vector3(x, top, z), 0.72)
	var y := 12.6
	for q: Array in [[x0, z1, x1, z1], [x1, z1, x1, z0], [x1, z0, x0, z0], [x0, z0, x0, z1]]:
		var a := Vector3(q[0], y, q[1])
		var b_ := Vector3(q[2], y, q[3])
		var o := (b_ - a).normalized() * 0.5
		timber(a - o, b_ + o, 0.75, true)
		if lod == 0:
			timber(a - Vector3(0, 0.3, 0), b_ - Vector3(0, 3.4, 0), 0.36)
			timber(a + Vector3(0, top - y - 1.4, 0), a + o * 3.0 + Vector3(0, top - y, 0), 0.3)
			timber(b_ + Vector3(0, top - y - 1.4, 0), b_ - o * 3.0 + Vector3(0, top - y, 0), 0.3)
	# Roof: four faces of wooden tiles
	var e := 1.1
	var c := [Vector3(x0 - e, top - 0.2, z1 + e), Vector3(x1 + e, top - 0.2, z1 + e), Vector3(x1 + e, top - 0.2, z0 - e), Vector3(x0 - e, top - 0.2, z0 - e)]
	var tip := Vector3((x0 + x1) / 2, top + 4.6, (z0 + z1) / 2)
	for i in 4:
		var a: Vector3 = c[i]
		var b_: Vector3 = c[(i + 1) % 4]
		var out := (a + b_) / 2.0 - tip + Vector3(0, 9, 0)
		if lod == 2:
			poly("", "plain", [a, b_, tip], out, TIMBER)
		else:
			var r := Rect2((WOOD_TILES.position + Vector2.ONE) / 512.0, (WOOD_TILES.size * Vector2(0.9, 1.0) - Vector2(2, 2)) / 512.0)
			poly("", "minesolid", [a, b_, tip], out, Color.WHITE, [Vector2(r.position.x, r.end.y), r.end, Vector2(r.get_center().x, r.position.y)])
		if lod == 0:
			timber(a + Vector3(0, 0.05, 0), tip, 0.3)
	poly("", "plain", c, Vector3.DOWN, TIMBER.darkened(0.5))
	for z: float in [-1.8, -0.6]:
		at_place(0, 0, 0, func() -> void: winding_wheel(Vector3(tip.x, 14.2, z), 1.9, 0.4, z < -1.0 or lod > 0))
	if lod == 2:
		return
	pole(Vector3(tip.x, 14.2, z0), Vector3(tip.x, 14.2, z1), 0.2, 0.2, 4, IRON)
	# Platform on the right slope, with a ladder
	var f := 8.5
	block("wood", x1 + 0.2, 8.4, f - 0.35, f, -3.0, 0.8, TIMBER_L, TIMBER_L, "wood")
	for z: float in [-2.7, 0.5]:
		timber(Vector3(8.0, f - 0.3, z), Vector3(HX1 - 0.1, 5.2, z), 0.34)
	ladder_(Vector3(10.0, 0.0, -1.1), Vector3(8.3, f + 1.2, -1.1), 1.5)
	meal_sack(Vector3(7.4, f, -2.0), 0.95)
	if lod == 0:
		for x: float in [tip.x - 1.8, tip.x + 1.8]:
			pole(Vector3(x, RIDGE - 1.6, -1.2), Vector3(x, 14.2, -1.2), 0.08, 0.08, 3, STRAW.darkened(0.15))


func _tracks() -> void:
	var line := [Vector2(-5.9, -2.6), Vector2(-5.9, 3.6)]
	var n := 7 if lod == 0 else 4
	for i in range(1, n + 1):
		var a := PI - PI * i / n
		line.append(Vector2(-1.65 + cos(a) * 4.25, 3.9 + sin(a) * 4.4))
	line.append(Vector2(2.6, 2.6))
	rails(line, 2.5)
	at_place(-5.7, 4.6, -8, func() -> void: ore_cart(1.05, COAL_TOP, COAL), 0.2)
	at_place(2.3, 5.4, 12, func() -> void: ore_cart(1.05, ORE_TOP, RUST), 0.2)
	if lod < 2:
		for q: Array in [[-1.6, 3.6, 0.95, 1], [-0.6, 4.4, 0.7, 1], [-2.4, 4.5, 0.75, 0], [-1.5, 5.0, 0.6, 1], [-2.9, 3.5, 0.6, 0]]:
			lump_(Vector3(q[0], 0, q[1]), q[2], RUST if q[3] == 1 else CLIFF.darkened(0.25))


func _things() -> void:
	on_land(4, func() -> void:
		post_rail(Vector2(-10.0, 8.4), Vector2(-4.2, 10.2), 3)
		barrel(Vector3(-8.8, -0.2, 2.8), 0.9, 2.5)
		meal_sack(Vector3(-7.7, -0.1, 3.9), 0.85))
	on_land(3, func() -> void:
		post_rail(Vector2(2.8, 10.2), Vector2(8.6, 9.8), 3)
		barrel(Vector3(7.9, -0.2, 2.6), 0.95, 2.6)
		meal_sack(Vector3(7.7, -0.1, 4.4), 0.95))
	on_land(2, func() -> void:
		crop(WHEEL, [Vector3(7.6, 0.0, 1.6), Vector3(7.6, 0.0, -1.2), Vector3(6.9, 2.8, -1.2), Vector3(6.9, 2.8, 1.6)], Vector3(1, 0.2, 0), true)
		barrel(Vector3(7.9, -0.2, -3.8), 0.9, 2.5))
	tuft(-10.2, 0.0, 6.8, 2.4, TUFT, 30.0)
	tuft(6.8, 0.0, 3.8, 2.0)
	tuft(9.6, 0.0, 8.8, 2.4)
	tuft(3.0, 0.0, 9.4, 2.0, TUFT, 60.0)
