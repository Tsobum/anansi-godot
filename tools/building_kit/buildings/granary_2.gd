extends GranaryParts
## Storehouse: a square store of brown boards on four stone feet, under a tent roof of pan tiles; stone steps lead up beside it,
## the cart stands below.

const UP := 4.0
const HALF := 4.9
const EAVE := 8.1
const PEAK := 12.4
const BROWN_ := Color("8c5e3c")


func layout() -> void:
	free = true
	for x: float in [-4.3, 4.3]:
		for z: float in [-4.3, 4.3]:
			staddle(x, z, UP, 0.95)
	var f := room(-HALF, HALF, -HALF, HALF)
	for i in 4:
		on_g(DOUBLE_DOOR if i == 1 else BRACED_BOARDS, f[i], 0, f[i].len, UP + 0.1, EAVE)
	if lod == 0:
		poly("", "plain", [Vector3(-HALF, UP + 0.1, HALF), Vector3(HALF, UP + 0.1, HALF), Vector3(HALF, UP + 0.1, -HALF), Vector3(-HALF, UP + 0.1, -HALF)], Vector3.DOWN, LOG_D.darkened(0.3))
	# Tent roof with a stone point
	var o := HALF + 1.7
	var low := EAVE - 0.75
	var c := [Vector3(-o, low, o), Vector3(o, low, o), Vector3(o, low, -o), Vector3(-o, low, -o)]
	var tip := Vector3(0, PEAK, 0)
	for i in 4:
		slope("tiles", [c[i], c[(i + 1) % 4], tip])
		hip(c[i], tip)
		var u: Vector3 = (c[(i + 1) % 4] - c[i]).normalized()
		var m: Vector3 = (c[i] + c[(i + 1) % 4]) / 2.0
		var v := (tip - m).normalized()
		for q: Array in [[-2.6, 0.2, 3.4], [1.6, 0.42, 3.0], [3.6, 0.12, 2.4]]:
			mossy_patch(m.lerp(tip, q[1]) + u * float(q[0]) * (1.0 if i % 2 else -1.0), u, v, q[2], 1.7)
		if lod == 0:     # stones that hold the tiles
			var s: Vector3 = c[i].lerp(tip, 0.1) + u * 0.8
			pole(s, s + Vector3(0, 0.4, 0), 0.42, 0.25, 5, STONE_, true)
	if lod < 2:
		block("plain", -0.6, 0.6, PEAK - 0.25, PEAK + 0.1, -0.6, 0.6, STONE_, STONE_.lightened(0.12))
		pole(tip + Vector3(0, 0.05, 0), tip + Vector3(0, 0.5, 0), 0.22, 0.4, 4, STONE_)
		pole(tip + Vector3(0, 0.5, 0), tip + Vector3(0, 1.4, 0), 0.4, 0.0, 4, STONE_.lightened(0.1))
	for x: float in [-HALF, HALF]:
		for z: float in [-HALF, HALF]:
			crossing(x, z, UP, BROWN_)
			if lod == 0:     # struts under the eaves
				pole(Vector3(x, EAVE - 2.3, z), Vector3(x + 1.2 * signf(x), low + 0.1, z), 0.12, 0.12, 3, BROWN_)
	# Stone steps along the right side, free of the house so that no mouse gets in
	var n := 6 if lod == 0 else 3 if lod == 1 else 2
	for i in n:
		var z1 := 4.4 - 4.6 * i / n
		var y := (UP - 0.5) * (i + 1) / n
		for q: Array in [[[Vector3(7.3, 0, z1), Vector3(7.3, 0, z1 - 4.6 / n)], Vector3(1, 0, 0)], [[Vector3(5.6, 0, z1 - 4.6 / n), Vector3(5.6, 0, z1)], Vector3(-1, 0, 0)]]:
			var a: Vector3 = q[0][0]
			var b_: Vector3 = q[0][1]
			face("fieldstone" if lod < 2 else "plain", [a + Vector3(0, ROOT, 0), b_ + Vector3(0, ROOT, 0), b_ + Vector3(0, y, 0), a + Vector3(0, y, 0)], q[1], Color(1.0, 0.98, 0.88) if lod < 2 else STONE_)
		var y0 := (UP - 0.5) * i / n if i else ROOT
		poly("", "plain", [Vector3(5.6, y0, z1), Vector3(7.3, y0, z1), Vector3(7.3, y, z1), Vector3(5.6, y, z1)], Vector3(0, 0, 1), STONE_.darkened(0.1))
		poly("", "plain", [Vector3(5.6, y, z1), Vector3(7.3, y, z1), Vector3(7.3, y, z1 - 4.6 / n), Vector3(5.6, y, z1 - 4.6 / n)], Vector3.UP, STONE_.lightened(0.12) if i % 2 else STONE_.lerp(MOSS, 0.2))
	face("fieldstone" if lod < 2 else "plain", [Vector3(7.3, ROOT, -0.2), Vector3(5.6, ROOT, -0.2), Vector3(5.6, UP - 0.5, -0.2), Vector3(7.3, UP - 0.5, -0.2)], Vector3(0, 0, -1), Color(1.0, 0.98, 0.88) if lod < 2 else STONE_)
	if lod == 2:
		return
	block("wood", 5.0, 6.0, UP - 0.1, UP + 0.15, -2.6, 2.0, LOG, Color(1.1, 1.0, 0.9), "wood")
	on_land(4, func() -> void:
		at_place(-1.2, 4.6, -75, func() -> void: big_cart(), -0.1)
		basket_(Vector3(-6.2, -0.1, 5.6), 1.1))
	on_land(3, func() -> void:
		sack_(Vector3(2.4, -0.15, 6.0), 1.8)
		sack_(Vector3(3.5, -0.15, 6.6), 1.6))
	on_land(1, func() -> void:
		sack_(Vector3(-2.6, -0.15, -3.4), 1.8)
		barrel(Vector3(-6.0, -0.2, -3.0), 0.6, 1.7)
		posy(Vector3(-6.0, -0.1, -5.6), 1.1, 0.7, 70.0))
	on_land(2, func() -> void:
		at_place(2.0, -3.4, 20, func() -> void: pile(1.5, 0.7, 0.8), -0.15)
		crate(4.6, -6.6, -0.15, 0.6))


func big_cart() -> void:
	if lod > 0:
		return
	var from := tris.size()
	small_cart(Color("7a5a3a"))
	for i in range(from, tris.size()):
		tris[i].p = tris[i].p.map(func(v: Vector3) -> Vector3: return v * 1.7)
