extends MarketParts
## Bazaar: a great striped tent in the middle, a dozen stalls around it, a merchant's house in the back corner, walls and two gates.

const T := Vector2(-0.6, -0.6)     # the great tent


func layout() -> void:
	var fine := lod == 0
	ground_([7.6, 7.3, 7.7, 7.9, 7.6, 7.3, 7.8, 7.9, 7.5, 7.3, 7.7, 7.9, 7.5, 7.3, 7.8, 7.9], Color("b39b6c"), 12)
	_walls(fine)
	_great_tent(fine)
	_house(fine)
	_stalls(fine)
	if lod == 2:
		return
	# Paved ways from the two gates
	for q: Array in [[-1.6, 6.6, 0.55], [-0.6, 7.0, 0.5], [-1.0, 5.6, 0.5], [-0.2, 5.0, 0.42], [6.7, 1.0, 0.5], [6.0, 1.7, 0.45], [5.2, 1.2, 0.4], [-1.8, 4.6, 0.4]]:
		poly("", "plain", range(6).map(func(i: int) -> Vector3: return polar(Vector2(q[0], q[1]), float(q[2]) * (0.85 + 0.2 * (i % 2)), 60.0 * i, 0.08)), Vector3.UP, SLATE.lightened(0.05 + 0.08 * fposmod(q[0], 1.0)))
	at_place(3.7, 5.7, 100.0, func() -> void: cart(Color("ddd0ae")))
	at_place(5.7, 3.2, 200.0, func() -> void: cart(Color("ddd0ae"), true))
	barrel(Vector3(2.6, 0, 6.7), 0.42, 1.05)
	barrel(Vector3(4.6, 0, 3.9), 0.4, 1.0)
	crate(6.3, 6.0, 0.0, 0.45)
	crate(5.6, 6.6, 0.0, 0.4)
	sack(Vector3(5.0, 0, 6.6), 0.75)
	if not fine:
		return
	lamp_post(-2.6, 5.9, 3.0, Vector3(0, 0, -1))
	lamp_post(0.7, 5.6, 3.0, Vector3(-1, 0, 0))
	bunting(Vector3(-6.6, 4.4, -1.0), Vector3(-5.2, 5.6, -4.0))
	bunting(Vector3(-3.4, 5.6, -5.6), Vector3(1.0, 4.4, -6.7))
	rug(RUG_RED, 2.4, 3.6, 2.5, 3.9)
	rug(RUG_BLUE, -0.9, 0.3, 4.0, 5.0)


func _walls(fine: bool) -> void:
	# Stone at the front corner and behind, beams between; gates with iron leaves in front and at the right
	var stone_ := [[Vector2(1.4, 7.4), Vector2(5.9, 7.4)], [Vector2(5.9, 7.4), Vector2(7.4, 5.9)], [Vector2(7.4, 5.9), Vector2(7.4, 2.4)],
		[Vector2(1.0, -7.4), Vector2(-5.6, -7.4)], [Vector2(-5.6, -7.4), Vector2(-7.4, -5.6)], [Vector2(-7.4, -5.6), Vector2(-7.4, 0.6)]]
	for q: Array in stone_:
		var f := frame(q[0], q[1], O_)
		wall("fieldstone", f, DEEP, 1.25)
		if lod < 2:
			wall("fieldstone", {"o": f.o, "u": f.u, "n": -f.n, "len": f.len}, 0.0, 1.25, Color(0.9, 0.88, 0.86), 0.0, NAN, 0.4)
		poly("", "plain", [P(f, 0, 1.25, 0.08), P(f, f.len, 1.25, 0.08), P(f, f.len, 1.25, -0.42), P(f, 0, 1.25, -0.42)], Vector3.UP, CHALK.lightened(0.12))
	fence_line([Vector2(-3.2, 7.4), Vector2(-4.7, 7.4), Vector2(-6.0, 7.2), Vector2(-7.2, 6.0), Vector2(-7.4, 4.2), Vector2(-7.4, 2.4), Vector2(-7.4, 0.6)], BEAMS, "market", 1.35, SHED, 0.17)
	fence_line([Vector2(7.4, -2.0), Vector2(7.4, -4.0), Vector2(7.2, -6.0), Vector2(6.0, -7.2), Vector2(4.2, -7.4), Vector2(2.6, -7.4), Vector2(1.0, -7.4)], BEAMS, "market", 1.35, SHED, 0.17)
	for c: Vector2 in ([Vector2(1.4, 7.3), Vector2(-3.2, 7.3), Vector2(7.3, 2.4), Vector2(7.3, -2.0), Vector2(6.6, 6.6), Vector2(-6.5, -6.5), Vector2(-7.3, 0.6), Vector2(1.0, -7.3)] if lod < 2 else [Vector2(1.4, 7.3), Vector2(-3.2, 7.3), Vector2(7.3, 2.4), Vector2(7.3, -2.0), Vector2(6.6, 6.6)]):
		block("stone", c.x - 0.42, c.x + 0.42, DEEP, 2.1, c.y - 0.42, c.y + 0.42, Color(0.80, 0.78, 0.76), CHALK)
		if lod < 2:
			block("plain", c.x - 0.54, c.x + 0.54, 2.1, 2.35, c.y - 0.54, c.y + 0.54, CHALK.darkened(0.05), CHALK.lightened(0.15))
	if lod == 2:
		return
	# Open leaves, and an iron arch over the right-hand gate
	m(IRON_GATE, [Vector3(-2.8, 0.1, 7.2), Vector3(-2.2, 0.1, 5.4), Vector3(-2.2, 1.9, 5.4), Vector3(-2.8, 1.9, 7.2)], Vector3.RIGHT, true)
	m(IRON_GATE, [Vector3(7.2, 0.1, -1.6), Vector3(5.5, 0.1, -1.2), Vector3(5.5, 1.9, -1.2), Vector3(7.2, 1.9, -1.6)], Vector3.BACK, true)
	var n := 6 if fine else 3
	for i in n:
		var a := PI * i / n
		var z := PI * (i + 1) / n
		for r: float in ([2.2, 1.85] if fine else [2.0]):
			pole(Vector3(7.3, 2.2 + sin(a) * r * 0.55, 0.2 + cos(a) * r), Vector3(7.3, 2.2 + sin(z) * r * 0.55, 0.2 + cos(z) * r), 0.06, 0.06, 3, IRON.darkened(0.2))


func _great_tent(fine: bool) -> void:
	var n := 12 if fine else 8 if lod == 1 else 6
	var r := 3.3
	var eave := 2.9
	for i in n:
		var a := 360.0 * i / n + 45.0 - 180.0 / n
		var z := a + 360.0 / n
		var out := polar(O_, 1.0, (a + z) / 2.0)
		var k := i % 2
		var side := part_of(TENT_WALL, 0.5 * k, 0.5 * k + 0.5)
		m(side, [polar(T, r - 0.2, z, 0), polar(T, r - 0.2, a, 0), polar(T, r - 0.2, a, eave), polar(T, r - 0.2, z, eave)], out, false, true)
		var low := part_of(TENT, 0.5 * k, 0.5 * k + 0.5)
		m(low, [polar(T, r + 0.25, z, eave - 0.55), polar(T, r + 0.25, a, eave - 0.55), polar(T, 1.35, a, 5.0), polar(T, 1.35, z, 5.0)], out + Vector3.UP)
		if lod < 2:
			m(Rect2(low.position + Vector2(0, 70), Vector2(low.size.x, 58)), [polar(T, 1.6, z, 4.75), polar(T, 1.6, a, 4.75), polar(T, 1.2, a, 5.45), polar(T, 1.2, z, 5.45)], out)
		var c := Rect2((low.position + Vector2.ONE) / 512.0, (Vector2(low.size.x, 96) - Vector2(2, 2)) / 512.0)
		poly("", "marketsolid", [polar(T, 1.3, z, 5.35), polar(T, 1.3, a, 5.35), Vector3(T.x, 7.2, T.y)], out + Vector3.UP, Color.WHITE, [Vector2(c.position.x, c.end.y), c.end, Vector2(c.get_center().x, c.position.y)])
		if fine and i % 2 == 0:
			pole(polar(T, r + 0.3, a, 0), polar(T, r + 0.3, a, eave + 0.3), 0.08, 0.07, 4, GOLD_D)
			pole(polar(T, r + 0.3, a, eave + 0.3), polar(T, r + 0.3, a, eave + 0.65), 0.12, 0.0, 4, GOLD)
	pole(Vector3(T.x, 7.1, T.y), Vector3(T.x, 8.2, T.y), 0.09, 0.05, 4 if fine else 3, GOLD)
	if lod < 2:
		var d := Vector3(0.9, 0, 0.43).normalized() * 1.1
		var o := Vector3(T.x, 8.15, T.y)
		pic(Rect2(128, 224, 96, 48), [o - Vector3(0, 0.55, 0), o - Vector3(0, 0.55, 0) + d, o + d, o], d.cross(Vector3.UP), true, "arena")
	# Entrance towards the front corner
	var f := polar(T, r + 0.55, 45, 0)
	var s := polar(O_, 1.25, 135)
	var up := Vector3(0, 3.4, 0)
	m(ENTRANCE, [f + s, f - s, f - s + up, f + s + up], polar(O_, 1.0, 45), false, true)
	var bk := polar(O_, -0.7, 45)
	for k: float in [-1.0, 1.0]:
		poly("", "plain", [f + s * k, f + s * k + bk, f + s * k + bk + up, f + s * k + up], s * k, RED_)
		if fine:
			pole(f + s * k * 1.05, f + s * k * 1.05 + Vector3(0, 3.7, 0), 0.11, 0.1, 5, GOLD_D)
			pole(f + s * k * 1.05 + Vector3(0, 3.7, 0), f + s * k * 1.05 + Vector3(0, 4.05, 0), 0.15, 0.0, 5, GOLD)
	poly("", "plain", [f + s + up, f - s + up, f - s + up + bk, f + s + up + bk], Vector3.UP, WINE_)


const RED_ := Color("a8403a")
const WINE_ := Color("8e3a4c")


## The merchant's house in the back corner: stone below, timber above, a balcony under a cloth.
func _house(fine: bool) -> void:
	var x0 := -6.7
	var x1 := -4.2
	var z0 := -6.7
	var z1 := -4.3
	var g := room(x0 + 0.1, x1 - 0.1, z0 + 0.1, z1 - 0.1)
	for f in g:
		wall("fieldstone", f, 0.0, 2.7)
	timbered(x0, x1, z0, z1, 2.65, 4.9, ["w", "p", "w", "w"])
	pitched(x0, x1, z0, z1, 4.9, 6.9, false, "shingles", Color.WHITE, 0.35)
	var up := room(x0, x1, z0, z1)
	for i: int in [0, 2]:
		gable(FRAME_GABLE, "hallsolid", up[i], 4.85, 6.9)
	if lod == 2:
		return
	hall(PLANK_GATE, g[0], 0.6, 1.7, 0.05, 2.0, 0.06, true)
	hall(PLANK_GATE, up[1], 0.7, 1.7, 2.75, 4.6, 0.06, true)
	hall(LIGHT, g[2], 0.7, 1.5, 0.9, 2.0, 0.05, true)
	hall(LIGHT, g[3], 0.7, 1.5, 0.9, 2.0, 0.05, true)
	# Balcony to the right
	block("wood", x1, x1 + 1.8, 2.5, 2.7, z0 + 0.2, z1 - 0.1, LOG, Color(1.15, 1.06, 0.96), "wood")
	for r: Array in [[Vector2(x1, z1 - 0.1), Vector2(x1 + 1.8, z1 - 0.1)], [Vector2(x1 + 1.8, z1 - 0.1), Vector2(x1 + 1.8, z0 + 0.2)], [Vector2(x1 + 1.8, z0 + 0.2), Vector2(x1, z0 + 0.2)]]:
		var f := frame(r[0], r[1], Vector2(x1 + 0.8, (z0 + z1) / 2.0))
		on_wall(part_of(RAILING, 0.0, 0.5), f, 0, f.len, 2.7, 3.45, 0.0, "extras", true)
	for z: float in [z1 - 0.15, z0 + 0.25]:
		pole(Vector3(x1 + 1.7, DEEP * 0.4, z), Vector3(x1 + 1.7, 4.6, z), 0.11, 0.1, 4 if fine else 3, POLE_)
	cloth(PLAIN_CLOTH, [Vector3(x1 + 2.0, 4.2, z1 + 0.1), Vector3(x1 + 2.0, 4.2, z0), Vector3(x1 + 0.1, 5.0, z0), Vector3(x1 + 0.1, 5.0, z1 + 0.1)], 0.2, CANVAS_)
	if fine:
		crate(x1 + 0.7, z0 + 0.9, 0.0, 0.42)
		barrel(Vector3(x1 + 1.3, 0, z0 + 1.7), 0.36, 0.9)
		lamp(Vector3(x0 + 2.0, 2.1, z1 + 0.15))


func _stalls(fine: bool) -> void:
	var yellow := Color(1.0, 0.82, 0.42)
	var red := Color(0.86, 0.32, 0.28)
	var blue := Color(0.34, 0.48, 0.76)
	var orange := Color(1.0, 0.62, 0.30)
	# Along the left side, looking to the right
	at_place(-6.0, 5.6, 90.0, func() -> void:
		point_tent(0.95, 2.5, 4.0, ORANGE_CLOTH, Color(1.0, 0.92, 0.7), red, [1, 2, 3])
		if lod < 2:
			barrel(Vector3(0.0, 0, 0.1), 0.34, 0.8))
	at_place(-5.9, 3.0, 90.0, func() -> void:
		lean_stall(1.15, 0.9, 3.1, 2.5, PLAIN_CLOTH, yellow)
		counter(0, 0.5, 2.0, 0.7, 0.85, [2, 0], true)
		if lod < 2:
			row_of(HANGING, Vector3(-1.1, 1.5, 0.95), Vector3(1.1, 1.5, 0.95), 0.8))
	at_place(-5.9, 0.2, 90.0, func() -> void:
		ridge_stall(1.3, 0.95, 2.6, 3.7, SUNSET)
		counter(0, 0.6, 2.3, 0.7, 0.85, [RUG_BLUE, RUG_RED], true))
	at_place(-5.8, -2.6, 90.0, func() -> void:
		lean_stall(1.1, 0.9, 3.0, 2.4, PLAIN_CLOTH, CANVAS_)
		counter(0, 0.5, 2.0, 0.7, 0.85, [], true)
		if lod < 2:
			row_of(JUGS, Vector3(-0.9, 0.85, 0.5), Vector3(0.9, 0.85, 0.5), 0.65))
	# Along the back, looking to the front
	at_place(-0.6, -6.1, 0.0, func() -> void:
		ridge_stall(1.1, 0.85, 2.5, 3.4, RED_CLOTH)
		counter(0, 0.5, 2.0, 0.65, 0.85, [2, 1], true))
	at_place(2.0, -6.0, 0.0, func() -> void:
		ridge_stall(1.15, 0.9, 2.6, 3.6, SEA_CLOTH)
		counter(0, 0.55, 2.1, 0.65, 0.85, [3, 0], true)
		if lod < 2:
			row_of(HANGING, Vector3(-1.1, 1.6, 0.9), Vector3(1.1, 1.6, 0.9), 0.8))
	at_place(4.6, -5.7, 0.0, func() -> void:
		point_tent(0.95, 2.6, 4.1, PLAIN_CLOTH, orange, yellow, [1, 2, 3])
		counter(0, 0.7, 1.3, 0.55, 0.8, [RUG_RED], true))
	at_place(6.0, -3.5, -90.0, func() -> void:
		lean_stall(1.15, 0.85, 3.0, 2.4, PLAIN_CLOTH, red)
		counter(0, 0.5, 2.1, 0.8, 0.8, [0, 1, 2], true))
	# Around the great tent
	at_place(-3.0, 4.2, 45.0, func() -> void:
		ridge_stall(1.05, 0.8, 2.3, 3.1, PLUM_CLOTH)
		counter(0, 0.5, 1.8, 0.65, 0.8, [1, 2], true))
	at_place(4.3, 0.9, 60.0, func() -> void:
		lean_stall(0.95, 0.7, 2.6, 2.1, WOVEN)
		counter(0, 0.4, 1.6, 0.6, 0.75, [], true)
		if lod < 2:
			row_of(part_of(JUGS, 0.0, 0.7), Vector3(-0.7, 0.75, 0.4), Vector3(0.7, 0.75, 0.4), 0.6))
	at_place(3.95, -1.7, 75.0, func() -> void:
		ridge_stall(1.0, 0.8, 2.4, 3.2, PLAIN_CLOTH, blue)
		counter(0, 0.5, 1.8, 0.65, 0.8, [3, 2], true))
	at_place(2.1, 6.0, 0.0, func() -> void:
		point_tent(0.75, 2.0, 3.0, PLAIN_CLOTH, orange, orange, [])
		counter(0, 0.35, 1.3, 0.6, 0.7, [0, 1], true))
	if lod == 2:
		return
	hall(SWORDS, frame(Vector2(4.5, -2.6), Vector2(5.4, -3.2), Vector2(0, -9)), 0, 1.1, 0.05, 1.1, 0.0, false, true)
	for q: Array in [[-4.9, 1.6, 0.6, Color("c8622e")], [-4.7, 4.4, 0.6, Color("e0b84a")], [-2.0, 5.2, 0.6, Color("b8402e")], [3.3, -5.0, 0.55, Color("e8dcc0")], [3.2, 1.7, 0.55, Color("c89a4a")]]:
		sack(Vector3(q[0], 0, q[1]), q[2], q[3])
	if fine:
		for q: Array in [[-4.9, -1.2, 0.8], [3.9, -4.4, 0.7], [-3.9, 2.0, 0.75]]:
			amphora(Vector3(q[0], 0, q[1]), q[2] * 1.2)
		for q: Array in [[0.4, -5.0, 1], [3.2, -4.6, 0], [-4.6, 3.6, 3]]:
			basket(Vector3(q[0], 0, q[1]), 0.34, 0.42, q[2])
		hall(STEEL_SHIELD, frame(Vector2(3.6, -2.4), Vector2(4.2, -2.8), Vector2(0, -9)), 0, 0.7, 0.1, 0.8, 0.0, false, true)
