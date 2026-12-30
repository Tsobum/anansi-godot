extends JewelParts
## Trinketer: an open stall under clay shingles. Shelves and a velvet wall inside, counters in front, necklaces on a rail.

const POST_C := Color(1.0, 0.90, 0.78)
const HX := 4.7
const HZ := 4.7
const E := 7.3
const IN_F := 0.9        # where the shelves stand, and the velvet
const IN_S := 1.9


func layout() -> void:
	free = true
	var line := [Vector2(6.5, 6.7), Vector2(3.4, 9.6), Vector2(0, 13.8)]
	bowed(line, 0.0, -HZ - 1.0, HZ + 1.0, false, RED_CLAY, "shingles", 9.0, Color.WHITE, Color("b4613f"), [-1.0, 1.0], 0.42)
	var w := room(-HX, HX, -HZ, HZ)
	for i: int in [0, 2]:
		under_bow(LIT_GABLE, "barrackssolid", w[i], line, E, 0.3, Color.WHITE, Color("cdb891"))
	_walls(w)
	_posts(w)
	if lod == 0:
		pole(Vector3(0, 13.8, HZ + 0.8), Vector3(0, 14.35, HZ + 2.0), 0.28, 0.24, 4, TIMBER)
		pole(Vector3(0, 13.8, -HZ - 0.8), Vector3(0, 14.35, -HZ - 2.0), 0.28, 0.24, 4, TIMBER)
	_wares(w)
	shrink(Vector2.ZERO, 0.495)


## Walls behind and at the left; from outside timber and plaster, inside the wares.
func _walls(w: Array[Dictionary]) -> void:
	for i: int in [2, 3]:
		var f := w[i]
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0.0, 0), P(f, 0, 0.0, 0)], f.n, STONE_J)
		if lod == 2:
			poly("", "plain", [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, E, 0), P(f, 0, E, 0)], f.n, Color("c4ab86"))
			continue
		for k in 2:
			on_m(BARE_FRAME, f, f.len * (0.25 + 0.5 * k), f.len / 2, 0.0, E, 0.0, true)
	# Inside: shelves behind the front opening, velvet behind the counter at the side
	var a := [Vector3(-HX, -0.4, IN_F), Vector3(IN_S, -0.4, IN_F), Vector3(IN_S, E, IN_F), Vector3(-HX, E, IN_F)]
	var b_ := [Vector3(IN_S, -0.4, IN_F), Vector3(IN_S, -0.4, -HZ), Vector3(IN_S, E, -HZ), Vector3(IN_S, E, IN_F)]
	if lod == 2:
		poly("", "plain", a, Vector3(0, 0, 1), Color("a98d70"))
		poly("", "plain", b_, Vector3(1, 0, 0), WINE)
		return
	pic(SHELVES, a, Vector3(0, 0, 1), false, "scribesolid")
	pic(VELVET, b_, Vector3(1, 0, 0), false, "scribesolid")
	if lod == 0:
		for k in 3:      # folds of the curtain
			var x := IN_S - 1.1 + 0.5 * k
			pole(Vector3(x, 0.1, IN_F + 0.12), Vector3(x, E - 0.4, IN_F + 0.12), 0.32, 0.2, 4, TEAL_C.darkened(0.12 + 0.1 * (k % 2)))
	poly("", "plain", [Vector3(-HX, E, HZ), Vector3(HX, E, HZ), Vector3(HX, E, -HZ), Vector3(-HX, E, -HZ)], Vector3.DOWN, OAK_B.darkened(0.35))


func _posts(w: Array[Dictionary]) -> void:
	for q: Array in [[-HX, HZ, 4], [HX, HZ, 3], [HX, -HZ, 2], [-HX, -HZ, 1]]:
		if lod == 2 and q[2] != 3:
			continue
		block("wood", q[0] - 0.38, q[0] + 0.38, ROOT, E, q[1] - 0.38, q[1] + 0.38, POST_C, POST_C, "wood")
	for i: int in [0, 1]:
		var f := w[i]
		timber(P(f, -0.7, E, 0.1), P(f, f.len + 0.7, E, 0.1), 0.62, true)
		if lod == 0:
			for s: Array in [[0.3, 1.9], [f.len - 0.3, f.len - 1.9]]:      # curved braces
				timber(P(f, s[0], 4.6, 0.05), P(f, lerpf(s[0], s[1], 0.32), 5.9, 0.05), 0.4)
				timber(P(f, lerpf(s[0], s[1], 0.32), 5.8, 0.05), P(f, s[1], 6.7, 0.05), 0.4)


func _wares(w: Array[Dictionary]) -> void:
	at_place(-1.9, 2.0, 0, func() -> void: ware_table(5.0, 1.7, 1.75, WINE))
	at_place(HX - 0.1, -0.4, 90, func() -> void:
		ware_table(6.4, 1.9, 1.85, WINE)
		if lod == 0:
			poly("", "plain", [Vector3(1.3, 0.8, 1.02), Vector3(2.7, 0.75, 1.02), Vector3(2.7, 1.86, 1.02), Vector3(1.3, 1.86, 1.02)], Vector3(0, 0, 1), TEAL_C)
		bust_(Vector3(-1.2, 1.88, -0.4), 1.5)
		geode(Vector3(2.4, 1.88, -0.3), 0.9))
	necklaces(P(w[1], 1.2, 5.9, 0.15), P(w[1], w[1].len - 0.8, 5.9, 0.15), 2.6)
	if lod == 2:
		return
	on_land(3, func() -> void:
		barrel(Vector3(3.5, -0.2, 5.4), 0.72, 2.2)
		gem_basket(Vector3(6.6, 0, 3.4), 0.7, 1.0)
		gem_basket(Vector3(6.5, 0, 1.5), 0.6, 0.8))
	on_land(4, func() -> void:
		at_place(-2.9, 3.9, 10, func() -> void: chest(2.0, 1.2, 0.95))
		gem_basket(Vector3(-5.2, 0, 6.2), 0.8, 1.2)
		gem_basket(Vector3(-3.5, 0, 6.6), 0.66, 0.85))
	on_land(2, func() -> void: gem_basket(Vector3(6.2, 0, -4.9), 0.7, 1.2))
	if lod == 0:
		strand(Vector3(-HX - 0.7, E, HZ + 0.7), Vector3(-HX - 0.7, 4.7, HZ + 0.7))
		lamp(Vector3(-HX - 0.7, 3.95, HZ + 0.7))
		block_seat(Vector3(0.2, 0, 3.8), 0.5, 1.0)
		poly("", "plain", [Vector3(-2.0, 0.06, 5.0), Vector3(2.2, 0.06, 5.0), Vector3(2.2, 0.06, 2.2), Vector3(-2.0, 0.06, 2.2)], Vector3.UP, Color("d2b070"))
