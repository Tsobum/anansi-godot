extends ThiefParts
## Hut: one storey of cracked plaster under a brown roof full of holes; every window is boarded up.

const TX := 4.5
const Z0 := -5.6
const Z1 := 4.0
const F0 := 0.9
const E := 5.6
const BROWN_T := Color(0.56, 0.72, 0.84)
const LINE_: Array[Vector2] = [Vector2(6.1, 4.8), Vector2(3.4, 8.0), Vector2(0, 12.6)]
const CX := -1.0


func layout() -> void:
	free = true
	var foot := room(CX - TX - 0.15, CX + TX + 0.15, Z0 - 0.15, Z1 + 0.15)
	walls_(foot, 0.0, F0, 2)
	if lod == 0:
		for f in foot:
			poly("", "plain", [P(f, 0, F0, 0), P(f, f.len, F0, 0), P(f, f.len, F0, -0.2), P(f, 0, F0, -0.2)], Vector3.UP, Color("b4afa3"))
	var w := room(CX - TX, CX + TX, Z0, Z1)
	walls_(w, F0, E, 0)
	corners(w, F0 - 0.2, E, 0.3)
	old_roof(LINE_, CX, Z0 - 1.0, Z1 + 1.0, false, BROWN_T, Color("62483e"))
	for i: int in [0, 2]:
		under_bow(LIT_GABLE, "barrackssolid", w[i], LINE_, E, 0.3, AGED, PLASTER_F)
		kp(BOARD_SQ, w[i], TX, 2.1, 6.3, 9.6, 0.09)
		if lod == 0:
			timber(P(w[i], -0.6, E, 0.1), P(w[i], w[i].len + 0.6, E, 0.1), 0.5, true)
			for s: Array in [[0.2, 1.5], [w[i].len - 0.2, w[i].len - 1.5]]:
				timber(P(w[i], s[0], 3.9, 0.05), P(w[i], s[1], 5.4, 0.05), 0.32)
	for q: Array in [[HOLE_A, 1.0, 0, 1.4, 0.62, 2.3], [HOLE_B, 1.0, 1, -0.9, 0.35, 2.0], [HOLE_B, 1.0, 0, -3.4, 0.4, 1.8], [MOSS_CUT, 1.0, 0, -1.6, 0.5, 3.2], [MOSS_CUT, 1.0, 1, -3.4, 0.35, 2.8], [MOSS_CUT, 1.0, 0, 3.0, 0.25, 2.4], [HOLE_A, -1.0, 0, -1.0, 0.6, 2.2], [HOLE_B, -1.0, 1, 1.6, 0.4, 2.0], [MOSS_CUT, -1.0, 0, 2.0, 0.4, 3.0], [MOSS_CUT, -1.0, 1, -2.6, 0.3, 2.6]]:
		on_roof(q[0], LINE_, CX, false, q[1], q[2], q[3], q[4], q[5])
	ridge_spikes(Vector3(CX, 12.6, Z1 + 0.8), Vector3(CX, 12.6, Z1 - 2.6), 3)
	capped_stack(CX + 1.3, -3.4, 9.0, 14.0, 0.7)
	for u: float in [2.5, 6.5]:
		kp(BOARD_ARCH, w[0], u, 2.1, 1.7, 4.75)
	kp(BOARD_DOOR, w[1], 3.6, 2.3, F0, F0 + 4.0)
	kp(BOARD_SQ, w[1], 7.3, 1.9, 1.7, 4.7)
	for u: float in [2.4, 7.0]:
		kp(BOARD_SQ, w[2], u, 1.8, 1.8, 4.6)
		kp(BOARD_ARCH, w[3], u + 0.2, 2.0, 1.7, 4.6)
	door_steps(foot[1], 3.75, 2.4, F0)
	_yard(foot)
	shrink(Vector2.ZERO, 0.495)


func _yard(foot: Array[Dictionary]) -> void:
	on_land(2, func() -> void:
		at_place(4.0, -5.0, 0, func() -> void: ruin(3.0, 3.6))
		barrel(Vector3(4.7, -0.2, -2.0), 0.62, 1.8)
		if lod == 0:
			crate(5.4, -3.4, 0.0, 0.6)
			timber(Vector3(5.3, 0.6, -3.4), Vector3(4.9, 2.8, -3.9), 0.3))
	on_land(3, func() -> void:
		barrel(Vector3(4.5, -0.2, 3.2), 0.62, 1.8)
		if lod == 0:
			at_place(6.0, -0.9, 30, func() -> void: log_(Vector3(-0.7, 0.55, 0), Vector3(0.7, 0.55, 0), 0.55, Color("a97a4e")))
			timber(Vector3(5.2, 0.1, 5.4), Vector3(6.6, 0.1, 4.6), 0.3))
	on_land(4, func() -> void:
		street_lamp(-6.6, 5.4, 5.4, Vector3(-0.7, 0, 0.0))
		tuft(-6.0, 0, 5.9, 1.3)
		tuft(-3.6, 0, 4.9, 1.2)
		leaning(foot[0], 7.6, 2.0))
	tuft(4.2, 0, 4.9, 1.3)
