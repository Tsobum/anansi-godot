extends ThiefParts
## Shack: two boarded-up wings on a corner, a timbered turret where their roofs meet, a barred cellar arch and a bay with a roof of its own.

const Y := 4.5
const E := 8.6
const LA: Array[Vector2] = [Vector2(4.1, 7.8), Vector2(2.2, 10.4), Vector2(0, 13.6)]
const LB: Array[Vector2] = [Vector2(4.3, 7.8), Vector2(2.3, 10.8), Vector2(0, 14.6)]
const A_MID := -3.8      # ridge of the wing in front, along z
const B_MID := -2.9      # ridge of the wing at the right, along x
const DARK_T := Color(0.60, 0.64, 0.70)
const WARM_T := Color(0.82, 0.76, 0.74)


func layout() -> void:
	free = true
	var a := room(-6.3, -1.3, -2.0, 4.4)
	var b_ := room(-5.6, 5.3, -5.4, -0.4)
	for w: Array[Dictionary] in [a, b_]:
		walls_(w, 0.0, 0.8, 2)
		walls_(w, 0.8, Y, 0)
	var a2 := room(-6.6, -1.0, -2.0, 4.7)
	var b2 := room(-5.9, 5.6, -5.7, -0.1)
	for w: Array[Dictionary] in [a2, b2]:
		walls_(w, Y, E, 1)
		jetty(w, Y, 3)
		if lod == 0:
			poly("", "plain", [P(w[0], 0, Y, 0), P(w[0], w[0].len, Y, 0), P(w[2], 0, Y, 0), P(w[2], w[2].len, Y, 0)], Vector3.DOWN, LOG_D.darkened(0.25))
	corners(a, 0.5, Y, 0.25)
	corners(b_, 0.5, Y, 0.25)
	old_roof(LB, B_MID, -6.6, 6.4, true, WARM_T, Color("8f5644"))
	old_roof(LA, A_MID, B_MID, 5.6, false, DARK_T, Color("6c4c42"), [1.0])
	under_bow(LIT_GABLE, "barrackssolid", a2[0], LA, E, 0.25, AGED, PLASTER_F)
	for i: int in [1, 3]:
		under_bow(LIT_GABLE, "barrackssolid", b2[i], LB, E, 0.25, AGED, PLASTER_F)
		kp(BOARD_SQ, b2[i], b2[i].len / 2, 1.5, 9.4, 11.8, 0.09)
	kp(BOARD_SQ, a2[0], 2.8, 1.5, 9.1, 11.3, 0.09)
	_turret()
	_openings(a, b_, a2, b2)
	_roofs()
	_yard(b_)
	shrink(Vector2.ZERO, 0.495)


func _turret() -> void:
	var c := Vector2(0.3, -1.2)
	tower_drum(c, 1.75, 8.0, 14.4, false)
	if lod < 2:
		var n := 8
		for i in n if lod == 0 else 0:
			var p := polar(c, 1.78, 45.0 * i + 22.5)
			timber(p + Vector3(0, 9.0, 0), p + Vector3(0, 14.4, 0), 0.24)
			for y: float in [11.4, 14.2]:
				timber(p + Vector3(0, y, 0), polar(c, 1.78, 45.0 * i + 67.5, y), 0.2)
		for a: float in [45.0, 90.0, 0.0, 135.0, 225.0, 315.0]:
			var m := polar(c, 1.68, a)
			var u := Vector3(sin(deg_to_rad(a)), 0, -cos(deg_to_rad(a))) * 0.42
			var o := polar(O_C, 1.0, a)
			pic(ARCH_LIGHT, [m - u + Vector3(0, 11.7, 0), m + u + Vector3(0, 11.7, 0), m + u + Vector3(0, 13.7, 0), m - u + Vector3(0, 13.7, 0)], o, false, "granary")
	spire(c, 2.6, 14.2, 7.0, WARM_T, Color("9a5a44"))


func _openings(a: Array[Dictionary], b_: Array[Dictionary], a2: Array[Dictionary], b2: Array[Dictionary]) -> void:
	kp(BOARD_DOOR, a[0], 2.2, 2.1, 0.5, 4.1)
	door_steps(a[0], 2.2, 2.3, 0.5, 2)
	wall_lamp(a[0], 0.55, 2.7)
	for u: float in [1.6, 4.0]:
		kp(BOARD_ARCH, a2[0], u, 1.6, 5.4, 7.8, 0.1)
	kp(BOARD_DOOR, a[1], 3.4, 1.8, 0.5, 4.0)
	door_steps(a[1], 3.4, 2.0, 0.5, 2)
	kp(BOARD_ARCH, a2[1], 2.0, 1.4, 5.5, 7.6, 0.1)
	kp(BOARD_SQ, b_[0], 8.6, 1.5, 1.4, 3.8)
	kp(BOARD_SQ, b2[0], 9.0, 1.4, 5.5, 7.7, 0.1)
	# Barred arch in the gable at the right
	kp(BOARD_ARCH, b_[1], 2.5, 2.7, 1.0, 4.1, 0.08)
	for u: float in [2.2, 5.6, 9.0]:
		kp(BOARD_SQ, b_[2], u, 1.5, 1.4, 3.8)
		kp(BOARD_ARCH, b2[2], u, 1.5, 5.5, 7.7, 0.1)
	kp(BOARD_ARCH, a2[3], 4.2, 1.5, 5.5, 7.7, 0.1)
	kp(BOARD_SQ, a[3], 4.0, 1.5, 1.4, 3.8)
	kp(BOARD_SQ, b2[3], 2.8, 1.5, 5.5, 7.7, 0.1)
	if lod == 2:
		return
	# Bay under a little roof
	at_place(5.6, B_MID, 90, func() -> void:
		var r := room(-1.35, 1.35, 0.0, 0.9)
		for i: int in [0, 1, 3]:
			pic(BARE_FRAME, [P(r[i], 0, 5.0, 0), P(r[i], r[i].len, 5.0, 0), P(r[i], r[i].len, 8.0, 0), P(r[i], 0, 8.0, 0)], r[i].n, false, "barrackssolid", AGED)
		kp(BOARD_SQ, r[0], 1.35, 2.0, 5.3, 7.7, 0.06)
		poly("", "plain", [Vector3(-1.35, 5.0, 0.9), Vector3(1.35, 5.0, 0.9), Vector3(1.35, 5.0, 0), Vector3(-1.35, 5.0, 0)], Vector3.DOWN, OAK_B.darkened(0.2))
		var p := [Vector3(-1.7, 7.7, 1.35), Vector3(1.7, 7.7, 1.35), Vector3(1.5, 9.3, 0.0), Vector3(-1.5, 9.3, 0.0)]
		poly("", "shingles", p, Vector3(0, 1, 1), WARM_T, [Vector2(0, 0.25), Vector2(0.42, 0.25), Vector2(0.4, 0), Vector2(0.02, 0)])
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(1.7 * s, 7.7, 1.35), Vector3(1.6 * s, 7.7, 0), Vector3(1.5 * s, 9.3, 0)], Vector3(s, 0, 0), OLD_WOOD)
		if lod == 0:
			for x: float in [-1.0, 1.0]:
				pole(Vector3(x, 4.2, 0.0), Vector3(x, 5.0, 0.7), 0.13, 0.13, 3, OAK_B))


func _roofs() -> void:
	capped_stack(-3.4, B_MID - 1.0, 11.5, 16.0, 0.6)
	ridge_spikes(Vector3(A_MID, 13.6, 5.4), Vector3(A_MID, 13.6, 2.4), 4)
	ridge_spikes(Vector3(6.2, 14.6, B_MID), Vector3(3.2, 14.6, B_MID), 4)
	for q: Array in [[HOLE_A, 1.0, 0, 3.2, 0.6, 1.8], [HOLE_B, 1.0, 1, 2.6, 0.4, 1.7], [MOSS_CUT, 1.0, 0, 1.6, 0.5, 2.6], [MOSS_CUT, 1.0, 1, 4.2, 0.5, 2.0], [HOLE_B, -1.0, 0, 2.6, 0.5, 1.8], [MOSS_CUT, -1.0, 1, 1.4, 0.4, 2.6]]:
		on_roof(q[0], LA, A_MID, false, q[1], q[2], q[3], q[4], q[5])
	for q: Array in [[HOLE_A, 1.0, 0, 2.9, 0.6, 2.0], [HOLE_B, 1.0, 1, 4.3, 0.45, 1.6], [MOSS_CUT, 1.0, 0, 4.0, 0.35, 2.6], [HOLE_A, -1.0, 0, 2.0, 0.5, 2.1], [HOLE_B, -1.0, 1, -1.6, 0.4, 1.8], [MOSS_CUT, -1.0, 0, -3.0, 0.45, 3.2], [MOSS_CUT, -1.0, 1, 3.4, 0.4, 2.8]]:
		on_roof(q[0], LB, B_MID, true, q[1], q[2], q[3], q[4], q[5])


func _yard(b_: Array[Dictionary]) -> void:
	on_land(4, func() -> void:
		street_lamp(-7.1, 6.0, 5.6, Vector3(-0.2, 0, 0.7))
		tuft(-6.7, 0, 6.6, 1.2))
	on_land(3, func() -> void:
		barrel(Vector3(0.4, -0.2, 4.0), 0.55, 1.6)
		barrel(Vector3(2.0, -0.2, 0.7), 0.55, 1.6)
		leaning(b_[0], 9.6, 2.3)
		if lod == 0:
			crate(6.2, 0.4, 0.0, 0.55)
			timber(Vector3(1.6, 0.1, 5.0), Vector3(3.6, 0.1, 4.2), 0.3)
			timber(Vector3(2.0, 0.22, 3.9), Vector3(3.2, 0.22, 5.3), 0.28)
		tuft(3.6, 0, 1.0, 1.3))
	on_land(2, func() -> void:
		at_place(6.7, -5.2, 270, func() -> void: ruin(2.6, 3.0))
		if lod == 0:
			crate(6.7, -1.2, 0.0, 0.5))
	on_land(1, func() -> void:
		tuft(-6.8, 0, -3.0, 1.4))
