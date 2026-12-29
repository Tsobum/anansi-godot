extends MarketParts
## Trade Faire: three stalls around an open place (cloths, food, pottery) behind a rail fence with a gate.


func layout() -> void:
	var fine := lod == 0
	ground_([7.3, 7.0, 7.7, 7.6, 6.9, 7.2, 7.9, 7.4, 7.0, 7.1, 7.9, 7.5, 6.9, 7.2, 7.8, 7.4], Color("ab9464"), 8)
	# Fence with cut corners; a gate in front, a way in at the right
	fence_line([Vector2(-1.4, 7.3), Vector2(-3.6, 7.3), Vector2(-5.8, 7.1), Vector2(-7.1, 5.8), Vector2(-7.3, 3.6), Vector2(-7.3, 1.2), Vector2(-7.3, -1.2), Vector2(-7.3, -3.6), Vector2(-7.1, -5.8), Vector2(-5.8, -7.1), Vector2(-3.6, -7.3), Vector2(-1.2, -7.3), Vector2(1.2, -7.3), Vector2(3.6, -7.3), Vector2(5.8, -7.1), Vector2(7.1, -5.8), Vector2(7.3, -3.6), Vector2(7.3, -1.6)], RAILS, "crops", 1.25, SHED, 0.15)
	fence_line([Vector2(7.3, 1.6), Vector2(7.3, 3.6), Vector2(7.1, 5.8), Vector2(5.8, 7.1), Vector2(3.6, 7.3), Vector2(1.6, 7.3)], RAILS, "crops", 1.25, SHED, 0.15)
	m(BEAMS, [Vector3(-1.4, 0.05, 7.3), Vector3(1.6, 0.05, 7.3), Vector3(1.6, 1.2, 7.3), Vector3(-1.4, 1.2, 7.3)], Vector3.BACK, true)
	# Cloth merchant at the left, looking to the right
	at_place(-4.6, -1.6, 90.0, func() -> void:
		ridge_stall(2.8, 1.9, 3.6, 5.6, TEAL_CLOTH)
		m(FABRICS, [Vector3(-2.4, 0.1, -1.5), Vector3(2.4, 0.1, -1.5), Vector3(2.4, 2.4, -1.5), Vector3(-2.4, 2.4, -1.5)], Vector3.BACK, true, true)
		if lod == 2:
			return
		for q: Array in [[-2.85, 1.0, RUG_BLUE], [-2.86, -0.4, RUG_RED]]:     # rugs on the end rail
			m(q[2], [Vector3(q[0], 1.1, float(q[1]) - 0.55), Vector3(q[0], 1.1, float(q[1]) + 0.55), Vector3(q[0], 3.1, float(q[1]) + 0.55), Vector3(q[0], 3.1, float(q[1]) - 0.55)], Vector3.LEFT, true)
		m(RUG_RED, [Vector3(1.6, 1.4, 1.95), Vector3(2.5, 1.4, 1.95), Vector3(2.5, 3.2, 1.95), Vector3(1.6, 3.2, 1.95)], Vector3.BACK, true))
	counter(-1.6, -2.1, 3.2, 1.2, 1.25, [RUG_BLUE, RUG_RED], false)
	# Food at the back right, looking to the front, with a wooden lean-to
	at_place(2.4, -4.5, 0.0, func() -> void:
		ridge_stall(2.6, 1.9, 3.6, 5.6, RUNNER)
		counter(0.0, 1.7, 4.8, 1.3, 1.3, [0, 1, 2, 3], true)
		if lod == 2:
			return
		row_of(HANGING, Vector3(-2.4, 2.3, 1.9), Vector3(2.4, 2.3, 1.9), 1.05)
		m(FLASKS, [Vector3(-2.3, 0.1, -1.5), Vector3(2.3, 0.1, -1.5), Vector3(2.3, 2.2, -1.5), Vector3(-2.3, 2.2, -1.5)], Vector3.BACK, true, true)
		var p := [Vector3(4.5, 2.2, 1.6), Vector3(4.5, 2.2, -1.8), Vector3(2.7, 3.3, -1.8), Vector3(2.7, 3.3, 1.6)]
		face("wood", p, Vector3(1, 1, 0), Color(1.12, 1.02, 0.92))
		poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.1, 0)), Vector3(-1, -1, 0), LOG_D)
		for z: float in [1.4, -1.6]:
			pole(Vector3(4.3, DEEP * 0.4, z), Vector3(4.3, 2.5, z), 0.1, 0.09, 4 if lod == 0 else 3, POLE_))
	# Potter in front, looking to the right and the front
	at_place(3.6, 3.4, 0.0, func() -> void:
		ridge_stall(1.9, 1.8, 3.3, 4.9, PLAIN_CLOTH, CANVAS_)
		counter(-0.2, 1.3, 3.0, 1.0, 1.2, [], true)
		counter(0.9, -1.0, 2.0, 0.9, 1.15, [], true)
		if lod == 2:
			return
		row_of(JUGS, Vector3(-1.6, 1.2, 1.3), Vector3(1.2, 1.2, 1.3), 0.95)
		row_of(part_of(JUGS, 0.4, 1.0), Vector3(0.1, 1.15, -1.0), Vector3(1.8, 1.15, -1.0), 0.9)
		row_of(HANGING, Vector3(-1.8, 2.1, 1.85), Vector3(1.8, 2.1, 1.85), 0.95))
	if lod == 2:
		return
	# Goods on the ground
	for q: Array in [[-5.9, 5.3, 0.0, 0.65], [-4.5, 5.6, 0.0, 0.65], [-5.2, 5.4, 1.3, 0.6], [-5.6, -5.9, 0.0, 0.6], [-4.3, -6.1, 0.0, 0.6], [-4.9, -6.0, 1.2, 0.58]]:
		crate(q[0], q[1], q[2], q[3])
	barrel(Vector3(-2.7, 0, -5.4), 0.5, 1.3)
	barrel(Vector3(-1.7, 0, -5.9), 0.45, 1.15)
	barrel(Vector3(0.9, 0, 4.9), 0.5, 1.25)
	barrel(Vector3(5.9, 0, 4.6), 0.5, 1.25)
	sack(Vector3(5.2, 0, -2.0), 0.95)
	sack(Vector3(6.1, 0, -2.7), 0.9)
	sack(Vector3(6.2, 0, 2.6), 1.0, SACK.darkened(0.15))
	basket(Vector3(4.3, 0, -1.6), 0.48, 0.6, 2)
	at_place(6.0, -4.9, 150.0, func() -> void: cart(Color("d9b45a")))
	# Carpets that lean at the merchant's corner
	for q: Array in [[-3.5, 2.1, Color("a4433c")], [-3.0, 2.0, Color("4e7894")], [-4.0, 2.3, Color("b8543f")]]:
		roll(Vector3(q[0], 0.0, float(q[1]) + 0.5), Vector3(float(q[0]) - 0.1, 2.0, float(q[1]) - 0.4), 0.22, q[2])
	roll(Vector3(-2.4, 0.25, 1.0), Vector3(-2.4, 0.25, 3.0), 0.26, Color("8c3a46"))
	if not fine:
		return
	# Tether rail, a plain banner, little flags
	for x: float in [-2.6, -0.4]:
		pole(Vector3(x, DEEP * 0.3, 4.4), Vector3(x, 1.4, 4.4), 0.12, 0.11, 4, SHED, true)
	pole(Vector3(-2.8, 1.15, 4.4), Vector3(-0.2, 1.15, 4.4), 0.1, 0.1, 4, SHED, true)
	pole(Vector3(6.6, DEEP * 0.3, 0.9), Vector3(6.6, 3.2, 0.9), 0.08, 0.07, 4, POLE_, true)
	pole(Vector3(6.6, 2.9, 0.35), Vector3(6.6, 2.9, 1.45), 0.05, 0.05, 3, POLE_)
	pic(Rect2(224, 272, 64, 48), [Vector3(6.68, 1.5, 1.4), Vector3(6.68, 1.5, 0.4), Vector3(6.68, 2.9, 0.4), Vector3(6.68, 2.9, 1.4)], Vector3.RIGHT, true, "arena")
	bunting(Vector3(5.5, 3.6, 1.6), Vector3(5.0, 3.8, -2.4))
	pole(Vector3(-6.5, 3.6, -4.4), Vector3(-6.9, 0.1, -5.2), 0.04, 0.04, 3, ROPE)
