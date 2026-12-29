extends MarketParts
## Marketplace: one large, patched stall of poles and cloth with a counter and a table, in a yard with rough rails.


func layout() -> void:
	var fine := lod == 0
	ground_([6.9, 6.4, 7.4, 7.0, 6.2, 6.7, 7.5, 6.9, 6.1, 6.6, 7.6, 7.0, 6.3, 6.8, 7.5, 7.2], Color("a58c5c"), 6)
	# Rails: four bent pieces with ways in between
	for q: Array in [
		[Vector2(2.4, 7.1), Vector2(4.6, 6.8), Vector2(6.3, 6.0), Vector2(6.9, 4.4), Vector2(7.1, 2.4)],
		[Vector2(7.1, -2.2), Vector2(6.9, -4.4), Vector2(6.0, -6.2), Vector2(4.2, -6.9), Vector2(1.8, -7.1)],
		[Vector2(-1.8, -7.1), Vector2(-4.4, -6.9), Vector2(-6.2, -6.0), Vector2(-6.9, -4.2), Vector2(-7.1, -2.0)],
		[Vector2(-7.1, 2.2), Vector2(-6.8, 4.6), Vector2(-6.0, 6.2), Vector2(-4.4, 6.9), Vector2(-2.2, 7.1)]]:
		fence_line(q, RAILS, "crops", 1.55, POLE_, 0.17)
	# The stall: its ridge runs front to back, the long open side looks to the right
	at_place(-0.6, -0.8, 90.0, func() -> void:
		ridge_stall(3.6, 2.9, 4.4, 6.9, PATCHED)
		if lod == 2:
			block("plain", -3.2, 3.2, -0.2, 1.5, 0.6, 2.4, LOG, LOG.lightened(0.2))
			return
		# Cloth hangs down behind
		var b_ := PLAIN_CLOTH
		b_.size.y = 78.0
		m(b_, [Vector3(3.6, 0.1, -2.95), Vector3(-3.6, 0.1, -2.95), Vector3(-3.6, 4.4, -2.9), Vector3(3.6, 4.4, -2.9)], Vector3(0, 0, -1), true, true, CANVAS_.darkened(0.12))
		# Table along the open side
		block("wood", -1.6, 3.0, 1.35, 1.55, 1.5, 2.7, LOG, Color(1.15, 1.05, 0.95), "wood")
		for x: float in [-1.2, 2.6]:
			for s: float in [-1.0, 1.0]:
				pole(Vector3(x, -0.1, 2.1 + 0.6 * s), Vector3(x, 1.4, 2.1 + 0.3 * s), 0.1, 0.1, 4 if fine else 3, LOG_D)
		basket(Vector3(2.2, 1.55, 2.1), 0.5, 0.65, 3)
		row_of(part_of(JUGS, 0.0, 0.34), Vector3(-1.4, 1.55, 2.2), Vector3(-0.1, 1.55, 2.2), 0.95)
		row_of(HANGING, Vector3(0.3, 3.0, 2.95), Vector3(3.3, 3.0, 2.95), 1.1)
		if fine:
			m(RUG_BLUE, [Vector3(0.2, 1.58, 2.5), Vector3(1.2, 1.58, 2.4), Vector3(1.1, 1.58, 1.8), Vector3(0.3, 1.58, 1.7)], Vector3.UP, false, false, Color(1.1, 1.05, 0.9)))
	# Counter across the front end
	counter(-0.7, 2.6, 4.6, 1.5, 1.7, [1, 3, 2], true)
	if lod == 2:
		return
	basket(Vector3(-2.2, 1.75, 2.7), 0.55, 0.7, 1)
	row_of(HANGING, Vector3(-3.4, 3.2, 2.85), Vector3(-0.8, 3.2, 2.85), 1.15)
	row_of(part_of(JUGS, 0.6, 1.0), Vector3(0.2, 1.8, 2.6), Vector3(1.5, 1.8, 2.6), 1.0)
	# Shelf inside
	var f := frame(Vector2(-3.2, 0.8), Vector2(-3.2, -2.6), Vector2(-9, 0))
	m(FLASKS, [P(f, 0, 0.1, 0), P(f, f.len, 0.1, 0), P(f, f.len, 2.2, 0), P(f, 0, 2.2, 0)], f.n, true, true)
	# Around it: barrels, sacks, baskets, crates, a stool and a barrow
	barrel(Vector3(-4.3, 0.0, 3.0), 0.6, 1.5)
	barrel(Vector3(-3.6, 0.0, 4.0), 0.55, 1.35)
	sack(Vector3(-0.2, 0.0, 4.2), 1.15)
	sack(Vector3(3.3, 0.0, 1.6), 1.0, SACK.darkened(0.2))
	basket(Vector3(2.2, 0.0, 3.4), 0.6, 0.75, 1)
	basket(Vector3(-1.9, 0.0, 4.3), 0.5, 0.6, 0)
	crate(2.9, -4.6, 0.0, 0.75)
	crate(1.2, -5.0, 0.0, 0.7)
	crate(2.3, -4.7, 1.5, 0.6)
	if not fine:
		return
	pole(Vector3(4.4, 0, 0.0), Vector3(4.4, 1.0, 0.0), 0.3, 0.3, 3, LOG_D)
	pole(Vector3(4.4, 1.0, 0.0), Vector3(4.4, 1.15, 0.0), 0.5, 0.5, 7, LOG, true)
	at_place(5.0, -2.6, 60.0, _barrow)
	# Behind the stall: spare poles and a roll of cloth
	for i in 3:
		pole(Vector3(-4.5 - 0.25 * i, 0.12 + 0.2 * (i % 2), -3.4), Vector3(-4.5 - 0.25 * i, 0.12 + 0.2 * (i % 2), 1.4), 0.12, 0.12, 4, POLE_, true)
	roll(Vector3(-5.6, 0.3, -2.6), Vector3(-5.6, 0.3, -0.4), 0.3, Color("a4506a"))
	# Ropes to pegs
	for q: Array in [[Vector3(2.35, 4.5, 2.85), Vector3(3.9, 0.1, 4.9)], [Vector3(-3.5, 4.5, 2.85), Vector3(-5.6, 0.1, 4.4)], [Vector3(2.35, 4.5, -4.45), Vector3(4.2, 0.1, -5.8)], [Vector3(-3.5, 4.5, -4.45), Vector3(-5.4, 0.1, -5.4)]]:
		pole(q[0], q[1], 0.04, 0.04, 3, ROPE)
		pole(q[1] - Vector3(0, 0.3, 0), q[1] + Vector3(0, 0.4, 0), 0.09, 0.09, 4, POLE_, true)


func _barrow() -> void:
	for f in room(-0.55, 0.55, -0.7, 0.8):
		wall("wood", f, 0.55, 1.15)
	poly("", "plain", [Vector3(-0.5, 0.75, 0.75), Vector3(0.5, 0.75, 0.75), Vector3(0.5, 0.75, -0.65), Vector3(-0.5, 0.75, -0.65)], Vector3.UP, LOG_D)
	crop(WHEEL, [Vector3(0, 0, 1.7), Vector3(0, 0, 0.8), Vector3(0, 0.9, 0.8), Vector3(0, 0.9, 1.7)], Vector3.RIGHT, true)
	for s: float in [-1.0, 1.0]:
		pole(Vector3(0.45 * s, 0.6, 0.9), Vector3(0.5 * s, 0.95, -1.8), 0.06, 0.06, 3, POLE_)
		pole(Vector3(0.45 * s, 0.0, -0.6), Vector3(0.45 * s, 0.6, -0.5), 0.06, 0.06, 3, POLE_)
