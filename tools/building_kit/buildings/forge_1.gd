extends ForgeParts
## Metalworks: a canvas tent on lashed poles, open to the front and the right, with a brick oven, tools on the walls and an anvil before it.

const L := -6.3
const M := -0.9
const R := 4.9
const B := -6.2
const F := 3.4


func layout() -> void:
	free = true
	var o := Vector3(0, 0, 0.55)
	canvas([Vector3(L, 4.0, B) - o, Vector3(L, 4.0, F) + o, Vector3(M, 7.6, F) + o, Vector3(M, 7.6, B) - o], 0.22)
	canvas([Vector3(R + 0.7, 4.5, F) + o, Vector3(R + 0.7, 4.5, B) - o, Vector3(M, 7.6, B) - o, Vector3(M, 7.6, F) + o], 0.22)
	tent_wall([Vector3(M, 0, B), Vector3(L, 0, B), Vector3(L, 4.0, B), Vector3(M, 7.4, B)], Vector3(0, 0, -1))
	tent_wall([Vector3(R, 0, B), Vector3(M, 0, B), Vector3(M, 7.4, B), Vector3(R, 4.75, B)], Vector3(0, 0, -1))
	tent_wall([Vector3(L, 0, B), Vector3(L, 0, F), Vector3(L, 4.0, F), Vector3(L, 4.0, B)], Vector3(-1, 0, 0))
	for z: float in [B, F]:
		lashed(L, z, 4.9)
		lashed(M, z, 8.5, 0.23)
		lashed(R, z, 5.6)
	if lod == 2:
		kiln(Vector2(-3.9, -3.6), 1.6, 3.2, 45, 7.6)
		return
	for z: float in [B, F]:
		timber(Vector3(M - 0.7, 7.6, z), Vector3(M + 0.7, 7.6, z), 0.26, true)
		timber(Vector3(L - 0.6, 4.1, z), Vector3(M, 4.1, z), 0.24)
	timber(Vector3(M, 7.55, B - 0.6), Vector3(M, 7.55, F + 0.6), 0.26, true)
	timber(Vector3(R, 4.7, B - 0.5), Vector3(R, 4.7, F + 0.5), 0.24)
	# A curtain tied back at the front left
	m__(TENT_WALL, [Vector3(L, 0, F + 0.1), Vector3(L + 0.7, 0, F + 0.25), Vector3(L + 2.0, 4.0, F + 0.1), Vector3(L, 4.0, F + 0.1)], Vector3(0, 0, 1), true, true)
	for q: Array in [[L, B, -7.8, -7.7], [L, F, -7.8, 5.2], [R, B, 7.4, -7.6], [R, F, 7.0, 5.2]]:      # ropes and pegs
		if lod == 0:
			strand(Vector3(q[0], 4.6, q[1]), Vector3(q[2], 0.1, q[3]))
			pole(Vector3(q[2], -0.8, q[3]), Vector3(q[2], 0.5, q[3]), 0.12, 0.1, 4, TIMBER)
	on_land(1, func() -> void:
		kiln(Vector2(-3.9, -3.6), 1.6, 3.0, 45, 7.6)
		pole(Vector3(-3.9, 7.5, -3.6), Vector3(-3.9, 8.0, -3.6), 0.95, 0.1, 6 if lod == 0 else 4, IRON.darkened(0.2))
		m__(BELLOWS, [Vector3(-5.6, 0, -0.6), Vector3(-4.2, 0, -1.9), Vector3(-4.2, 1.5, -1.9), Vector3(-5.6, 1.5, -0.6)], Vector3(1, 0, 1), false, true))
	var back := frame(Vector2(L, B + 0.08), Vector2(R, B + 0.08), Vector2(0, -9))
	hang(HELMETS, back, 6.0, 2.7, 2.6, 0.55)
	block("wood", -1.6, 1.0, 1.15, 1.3, B + 0.1, B + 0.9, TIMBER_L, TIMBER_L, "wood")
	hang(HELMETS, back, 6.0, 1.3, 2.4, 0.5)
	hang(HUNG_BLADES, back, 9.4, 1.7, 3.0, 0.1)
	hang(SHIELDS, back, 9.5, 0.0, 2.8, 0.5)
	var left := frame(Vector2(L + 0.08, F), Vector2(L + 0.08, B), Vector2(-9, 0))
	hang(TONGS, left, 3.4, 2.0, 3.4, 0.1)
	on_land(2, func() -> void:
		at_place(2.4, -2.6, 0, func() -> void: work_table(3.0, 1.3))
		barrel(Vector3(4.0, -0.2, -4.6), 0.62, 1.8)
		rack(SPEARS, 6.6, -2.6, 90, 3.0, 3.2))
	on_land(4, func() -> void:
		rack(SPEARS, -4.6, 5.6, 0, 3.0, 3.2)
		at_place(-2.4, 2.4, 0, func() -> void: coal_box(0.8, COAL_TOP)))
	on_land(3, func() -> void:
		at_place(1.6, 5.4, 45, func() -> void: big_anvil(1.35))
		tub(Vector3(3.6, 0, 6.6), 0.75, 1.15)
		at_place(5.6, 2.6, 60, func() -> void: work_table(3.0, 1.4))
		if lod == 0:
			pole(Vector3(6.9, 0, 4.4), Vector3(6.9, 0.8, 4.4), 0.34, 0.42, 6, TIMBER, true)
			lamp(Vector3(5.2, 1.2, 2.0)))
