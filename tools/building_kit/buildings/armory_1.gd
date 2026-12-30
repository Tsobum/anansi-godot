extends ArmoryParts
## Leatherworks: an open shed under old slates; stone walls behind, a hearth, benches, and suits of armour on their stands.

const L := -5.6
const R := 3.4
const B := -6.4
const F := 4.4
const E := 4.7
const G := Color(0.84, 0.83, 0.82)


func layout() -> void:
	begin_keeps()
	var top := 9.8
	bowed([Vector2(5.25, 3.95), Vector2(0, top)], (L + R) / 2, B - 0.6, F + 0.7, false, OLD_SLATE, "granarysolid", 5.2)
	var o := room(L, R, B, F)
	mason(o[2], 0, E, G)
	gable_wall(o[2], E, top - 0.3, G)
	mason(o[3], 0, E, G, 0.0, 6.0)
	# The same walls from inside
	var back := frame(Vector2(L, B + 0.45), Vector2(R, B + 0.45), Vector2(0, -9))
	var side := frame(Vector2(L + 0.45, -0.4), Vector2(L + 0.45, B), Vector2(-9, 0))
	mason(back, 0, E, G)
	mason(side, 0, E, G)
	gable_wall(back, E, top - 0.3, G)
	for f: Dictionary in [frame(Vector2(L, -0.4), Vector2(L + 0.45, -0.4), Vector2(L, -3)), frame(Vector2(R, B + 0.45), Vector2(R, B), Vector2(0, -6))]:      # their ends
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, E, 0), P(f, 0, E, 0)], f.n, Color("b9b2a4"))
	stack(-2.6, -4.6, 6.2, 11.6, 0.85)
	for x: float in [L + 0.2, R - 0.2]:
		foot_post(x, F - 0.2, E, 0.46, 0.3)
	if lod == 2:
		return
	truss(Vector3(L + 0.2, E, F - 0.2), Vector3(R - 0.2, E, F - 0.2), top - 0.4)
	timber(Vector3(R - 0.2, E - 0.05, B), Vector3(R - 0.2, E - 0.05, F), 0.34)
	timber(Vector3(L + 0.2, E - 0.05, -0.5), Vector3(L + 0.2, E - 0.05, F), 0.34)
	if lod == 0:
		for s: Array in [[Vector3(L + 0.2, 3.2, F - 0.2), Vector3(L + 1.5, 4.6, F - 0.2)], [Vector3(R - 0.2, 3.2, F - 0.2), Vector3(R - 1.5, 4.6, F - 0.2)], [Vector3(R - 0.2, 3.2, F - 0.2), Vector3(R - 0.2, 4.6, F - 1.5)], [Vector3(R - 0.2, 3.2, B + 0.3), Vector3(R - 0.2, 4.6, B + 1.7)], [Vector3(L + 0.2, 3.2, F - 0.2), Vector3(L + 0.2, 4.6, F - 1.5)]]:
			timber(s[0], s[1], 0.22)
		for x: float in [-2.6, 0.4]:      # chains with hooks
			pole(Vector3(x, 4.7, F - 0.2), Vector3(x, 3.5, F - 0.2), 0.05, 0.05, 3, IRON)
			pole(Vector3(x, 3.5, F - 0.2), Vector3(x + 0.2, 3.25, F - 0.2), 0.07, 0.03, 3, IRON)
		lamp(Vector3(R - 0.2, 3.0, F + 0.35))
		timber(Vector3(R - 0.2, 3.85, F - 0.2), Vector3(R - 0.2, 3.85, F + 0.55), 0.12)
	hearth(-2.6, B + 0.45, 2.9, 2.0, 6.4)
	on_c(BARRED_LIGHT, o[2], 2.6, 1.9, 1.3)
	on_c(BARRED_LIGHT, o[3], 3.0, 1.9, 1.3)
	on_land(1, func() -> void:
		hang(TONGS, side, 3.6, 2.5, 2.8, 0.1)
		m__(BELLOWS, [Vector3(-5.0, 0, -2.0), Vector3(-3.6, 0, -3.4), Vector3(-3.6, 1.7, -3.4), Vector3(-5.0, 1.7, -2.0)], Vector3(1, 0, 1), false, true)
		logs(o[2], 6.6, 2.4, 1.1, 0.8)
		barrel(Vector3(-6.4, -0.2, -4.8), 0.6, 1.8))
	on_land(2, func() -> void:
		hang_g(ARMOUR_SHELF, back, 7.3, 0.1, 3.0, 0.5)
		for x: float in [0.4, 3.4]:
			block("wood", x - 0.08, x + 0.08, 0.0, 3.1, B + 0.45, B + 0.98, TIMBER, TIMBER)
		tub(Vector3(-0.3, 0, -4.9), 0.6, 1.4)
		at_place(5.7, -5.4, 45, func() -> void: suit(PLATE_SUIT, false, 1.05))
		at_place(6.5, -3.4, 60, func() -> void: suit(PLATE_SUIT, true, 1.05)))
	on_land(4, func() -> void:
		at_place(-6.6, 1.0, 20, func() -> void: suit(PLATE_SUIT, true, 1.1))
		at_place(-6.3, 3.2, 30, func() -> void: suit(JERKIN, false, 1.05))
		at_place(-3.2, 2.2, 0, func() -> void: work_table(3.0, 1.4))
		at_place(-4.0, 6.2, 10, func() -> void: mail_box(0.72))
		barrel(Vector3(-6.8, -0.2, 5.7), 0.7, 1.9)
		crop(WHEEL, [Vector3(-6.7, 0, 6.8), Vector3(-5.0, 0, 6.5), Vector3(-5.1, 1.7, 6.1), Vector3(-6.8, 1.7, 6.4)], Vector3(0.2, 0, 1), true)
		var lean_ := frame(Vector2(-6.4, -0.6), Vector2(-5.2, 0.0), Vector2(-6, -4))
		shield(2, lean_, 0.6, 0.0, 1.5))
	on_land(3, func() -> void:
		at_place(4.2, 1.0, 90, func() -> void: work_table(3.2, 1.5))
		at_place(3.4, 6.2, 40, func() -> void: big_anvil(1.2))
		at_place(6.2, 1.6, 80, func() -> void: coal_box(0.62))
		if lod == 0:
			lamp(Vector3(4.3, 1.2, 0.0))
			pole(Vector3(5.9, 0, 3.7), Vector3(5.9, 0.8, 3.7), 0.36, 0.42, 6, TIMBER, true)
			logs(frame(Vector2(0.6, 5.4), Vector2(3.0, 5.4), Vector2(1, 2)), 0.8, 1.5, 0.7, 0.7))
