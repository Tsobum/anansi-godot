extends RiadParts
## Refuge: a tower of two storeys with teal windows and a rug on its roof, a low wing with a porch full of grain and peppers,
## a yard with washing and herbs. Its back leans on two buttresses.


func layout() -> void:
	court(PackedVector2Array([Vector2(-3.8, 2.6), Vector2(-3.0, 3.7), Vector2(0.2, 3.85), Vector2(2.6, 3.75), Vector2(3.7, 2.8), Vector2(3.85, 0.0), Vector2(3.75, -2.7), Vector2(2.7, -3.6), Vector2(-0.4, -3.85), Vector2(-2.6, -3.75), Vector2(-3.7, -2.6)]))
	var w := cube(-2.6, 1.1, -3.1, 0.1, DEEP, 6.4, WORN_TOP, [0, 1, 2, 3], 0.55, false, [0, 1, 2, 3])
	# Low wing at the left, open to the yard
	var low := cube(-3.7, -1.9, 0.1, 3.1, DEEP, 2.9, WORN_TOP, [0, 3], 0.4)
	var side := room(-3.7, -1.9, 0.1, 3.1)[1]
	if lod < 2:
		wall("plaster", side, 0.0, 2.9, PLASTER_.darkened(0.45), 0, side.len, -0.9)
		wall("plaster", side, 2.45, 2.9, PLASTER_)
		on_wall(STRINGS, side, 0.1, side.len - 0.1, 1.55, 2.45, 0.04, "riad", true)
		for u: float in [0.12, 1.5]:
			pole(P(side, u, 0.05, -0.08), P(side, u, 2.5, -0.08), 0.11, 0.1, 4 if lod == 0 else 3, LOG)
		face("fieldstone", [P(side, 0.0, 0.0, 0.1), P(side, 1.6, 0.0, 0.1), P(side, 1.6, 0.42, 0.1), P(side, 0.0, 0.42, 0.1)], side.n, PLASTER_)     # stone shelf with baskets
		var q := [P(side, 0.0, 0.42, 0.1), P(side, 1.6, 0.42, 0.1), P(side, 1.6, 0.42, -0.6), P(side, 0.0, 0.42, -0.6)]
		face("paving", q, Vector3.UP, FLAGS_)
		r_(GRAINS, q.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0.03, 0)), Vector3.UP)
	else:
		wall("plain", side, 0.0, 2.9, LIME.darkened(0.3))
	# Tower: door, windows
	on_r(TEAL_DOOR, w[0], 2.95, 0.95, 0.05, 1.95)
	for q: Array in [[w[0], 1.55, 0.7, 1.0, AMBER], [w[0], 1.75, 0.75, 4.0, AMBER], [w[0], 2.85, 0.75, 3.8, BARRED], [w[1], 0.85, 0.75, 1.0, AMBER], [w[1], 2.3, 0.75, 1.0, AMBER], [w[1], 0.85, 0.75, 3.9, AMBER], [w[1], 2.3, 0.75, 3.9, AMBER], [w[2], 0.9, 0.7, 3.9, BARRED], [w[2], 2.6, 0.7, 3.9, BARRED], [w[3], 0.9, 0.75, 3.9, BARRED]]:
		if lod == 2 and q[3] < 2.0:
			continue
		on_r(q[4], q[0], q[1], q[2], q[3], q[3] + 1.25)
	if lod < 2:
		for i in 4:
			on_wall(BEAM_ENDS, w[i], 0.15 if i else 1.0, w[i].len - 0.15, 2.65, 3.25, 0.07, "riad")
			if i > 1:
				on_wall(BARE_CORNER if i == 3 else BARE_FOOT, w[i], 0.0, 2.2, 0.0, 1.2, 0.03, "riad")
		on_r(TINY, w[2], 1.0, 0.45, 1.5, 2.05)
		on_r(BLUE_SLIT, w[3], 1.9, 0.4, 1.4, 2.0)
		buttress(w[2], w[2].len - 0.6, 0.22, 2.1, 0.55, 0.3)
		buttress(w[3], 0.6, 0.22, 2.1, 0.55, 0.3)
	# Roof: rug, stair well, rail
	lay(RUG_PLUM, -1.0, 0.8, -2.8, -0.3, 6.43)
	if lod < 2:
		poly("", "plain", [Vector3(-2.3, 6.44, -0.9), Vector3(-1.4, 6.44, -0.9), Vector3(-1.4, 6.44, -2.3), Vector3(-2.3, 6.44, -2.3)], Vector3.UP, DARK)
		r_(WOOD_RAIL, [Vector3(-1.3, 6.4, -0.8), Vector3(-1.3, 6.4, -2.4), Vector3(-1.3, 7.05, -2.4), Vector3(-1.3, 7.05, -0.8)], Vector3(1, 0, 0), false, true)
	# Ivy over the wing
	ivy(low[3], 2.1, 0.0, 3.0, 0.75, 6)
	ivy(low[0], 0.45, 0.0, 3.0, 0.55, 5)
	# Yard wall with a lattice window; it breaks off by the herbs
	garden_wall(Vector2(1.1, -3.0), Vector2(2.7, -3.2), 2.3, 1.9)
	garden_wall(Vector2(2.7, -3.2), Vector2(3.55, -2.4), 1.9, 1.9)
	garden_wall(Vector2(3.55, -2.4), Vector2(3.6, -0.7), 1.7, 1.4)
	garden_wall(Vector2(3.6, -0.7), Vector2(3.6, 0.5), 1.3, 0.3)
	if lod == 2:
		return
	gate_post(Vector2(3.55, -2.4), 2.2)
	for s: float in [-0.14, 0.14]:
		r_(LATTICED, [Vector3(1.4 if s > 0 else 2.4, 0.5, -3.1 + s), Vector3(2.4 if s > 0 else 1.4, 0.5, -3.1 + s), Vector3(2.4 if s > 0 else 1.4, 1.75, -3.1 + s), Vector3(1.4 if s > 0 else 2.4, 1.75, -3.1 + s)], Vector3(0, 0, s))
	r_(WASHING_LINE, [Vector3(1.15, 0.85, -0.2), Vector3(3.5, 0.85, -1.4), Vector3(3.5, 1.9, -1.4), Vector3(1.15, 1.9, -0.2)], Vector3(0.4, 0, 1), false, true)
	face("wood", [Vector3(2.7, 0.09, 3.2), Vector3(3.5, 0.09, 2.7), Vector3(3.6, 0.09, 0.6), Vector3(2.8, 0.09, 0.6)], Vector3.UP, Color(0.72, 0.56, 0.44))
	for q: Array in [[3.2, 2.5], [3.2, 1.7], [3.2, 0.9]]:
		crossed(Rect2(PERGOLA_LEAVES.position + Vector2(16, 16), Vector2(96, 64)), Vector3(q[0], 0.08, q[1]), 0.95, 0.65, q[1] * 50.0, "chapel", true)
	crossed(MAIL, Vector3(1.3, 0.05, 1.4), 0.8, 1.35, 0.0)
	if lod > 0:
		return
	at_place(0.5, 3.2, 180, seat)
	lay(GRAINS, 1.6, 2.6, 2.0, 2.5, 0.09)
	jug(Vector3(-0.4, 0.05, 0.5), 0.75)
	jug(Vector3(1.6, 0.05, 0.4), 0.7)
	jug(Vector3(3.1, 0.05, -2.3), 0.65)
	jug(Vector3(-1.0, 0.05, -3.45), 0.55)
	pot(Vector3(-1.5, 0.05, 3.4), 0.65)
	pot(Vector3(2.2, 0.05, 3.3), 0.6)
	small_lamp(w[0], 3.5, 1.5)
	small_lamp(w[1], 1.6, 1.7)
	for i in 5:     # beams that carry the roof of the porch
		pole(P(side, 0.3 + 0.6 * i, 2.5, -0.5), P(side, 0.3 + 0.6 * i, 2.5, 0.28), 0.07, 0.07, 3, LOG, true)
	at_place(-2.65, 0.45, 0, seat)
	for f: Dictionary in room(-2.3, -1.4, -2.3, -0.9):     # kerb of the stair well
		box("", "plain", f, 0.0, f.len, 6.4, 6.55, 0.0, 0.1, LIME)
	box("", "plain", w[0], 2.4, 3.5, 0.0, 0.16, 0.0, 0.35, LIME)     # doorstep
	pole(Vector3(-0.9, 0.05, 2.3), Vector3(-0.9, 0.35, 2.3), 0.12, 0.26, 5, SHED, true)     # stool
	jug(Vector3(2.0, 0.05, -2.75), 0.55)
	pot(Vector3(2.45, 0.05, 0.4), 0.6)
