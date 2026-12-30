extends "res://buildings/scribery_1.gd"
## Transcriber's: the store has made way for a half-timbered house, with a small stone passage to the tower.


func store_() -> void:
	house_()
	passage_()


func house_() -> void:
	var f := room(2.4, 9.4, -10.2, -3.6)
	for i in 4:
		mason(f[i], 0, 5.0, KS)
		stones(f[i], 0, 4.9)
	var x := [2.0, 9.8, -10.6, -3.4]
	var y := 5.0
	var top := 9.2
	var w := room(x[0], x[1], x[2], x[3])
	for i in 4:
		if lod == 2:
			poly("", "plain", [P(w[i], 0, y, 0), P(w[i], w[i].len, y, 0), P(w[i], w[i].len, top, 0), P(w[i], 0, top, 0)], w[i].n, Color("c9b48c"))
			poly("", "plain", [P(w[i], 0, top, 0), P(w[i], w[i].len, top, 0), P(w[i], w[i].len / 2, 13.4, 0)], w[i].n, Color("c9b48c")) if i % 2 == 0 else null
			continue
		for k in 2:
			on_k(TIMBER_LIT, w[i], w[i].len * (0.25 + 0.5 * k), w[i].len / 2, y, top, 0.0, true)
		if i % 2 == 0:
			gable(LIT_GABLE, "barrackssolid", w[i], top, 13.4)
	if lod == 0:
		poly("", "plain", [Vector3(x[0], y, x[3]), Vector3(x[1], y, x[3]), Vector3(x[1], y, x[2]), Vector3(x[0], y, x[2])], Vector3.DOWN, LOG_D.darkened(0.2))
		for i in 4:
			for k in 4:
				var u: float = 0.8 + k * (f[i].len - 1.6) / 3
				pole(P(f[i], u, y - 0.9, 0.0), P(f[i], u, y, 0.38), 0.14, 0.14, 3, OAK_B)
	tiled(x[0], x[1], x[2], x[3], top, 13.4, false, [-1.0, 1.0], 0.5)
	stack(4.4, -8.6, 10.8, 15.0, 0.75)
	if lod == 2:
		return
	at_place(8.3, -7.2, 90, func() -> void: stone_dormer(1.9, 10.4, 11.7, 12.9, 1.6))
	at_place(3.5, -6.0, 270, func() -> void: stone_dormer(1.9, 10.4, 11.7, 12.9, 1.6))
	on_m(STRAP_DOOR, f[3], 1.7, 2.2, 0.0, 3.9, 0.06)
	on_m(BARRED_WINDOW, f[3], 5.2, 1.5, 1.7, 3.6)
	on_m(BARRED_WINDOW, f[2], 3.5, 1.5, 1.7, 3.6)
	on_m(STRAP_DOOR, f[1], 1.9, 2.2, 0.0, 3.9, 0.06)
	on_m(SMALL_WINDOW, f[1], 5.0, 1.3, 1.8, 3.6)
	on_land(2, func() -> void:
		log_pile(f[2], 4.4, 2.5)
		barrel(Vector3(8.6, -0.2, -10.9), 0.55, 1.8)
		if lod == 0:
			barrel(Vector3(7.3, -0.2, -10.9), 0.55, 1.8))


func passage_() -> void:
	var f := room(-3.6, 2.4, -7.4, -4.0)
	mason(f[2], 0, 5.0, KS)
	mason(f[3], 0, 5.0, KS)
	stones(f[2], 0, 4.7, false)
	stones(f[3], 0, 4.7, true, false)
	if lod < 2:
		poly("", "plain", [P(f[3], 0, 5.0, 0), P(f[3], f[3].len, 5.0, 0), P(f[3], f[3].len, 7.6, 0)], f[3].n, plain_colour(KS))
		on_k(GREAT_LIGHT, f[2], 3.6, 1.7, 1.3, 4.2)
		on_k(SLIM_LIGHT, f[3], 1.7, 0.9, 1.6, 3.8)
	tiled_lean(Vector3(2.4, 4.75, -7.9), Vector3(-4.0, 4.75, -7.9), Vector3(-4.0, 7.6, -4.0), Vector3(2.4, 7.6, -4.0))
	on_land(1, func() -> void:
		if lod < 2:
			barrel(Vector3(0.6, -0.2, -8.2), 0.6, 1.9)
		if lod == 0:
			crate(-2.4, -8.1, -0.1, 0.55)
			# water butt with a pump post
			pole(Vector3(-6.2, -0.5, -2.6), Vector3(-6.2, 1.4, -2.6), 0.95, 1.1, 8, OAK_B.lightened(0.1))
			pole(Vector3(-6.2, 0.35, -2.6), Vector3(-6.2, 0.55, -2.6), 1.07, 1.09, 8, IRON)
			poly("", "plain", range(8).map(func(i: int) -> Vector3: return polar(Vector2(-6.2, -2.6), 1.02, 45.0 * i, 1.25)), Vector3.UP, Color("7fb2cc"))
			pole(Vector3(-7.4, -0.5, -2.6), Vector3(-7.4, 2.4, -2.6), 0.2, 0.2, 4, OAK_B, true)
			pole(Vector3(-7.4, 2.0, -2.6), Vector3(-6.6, 1.9, -2.6), 0.1, 0.1, 4, OAK_B))
