extends GranaryParts
## Storage Shed: a narrow shed of red boards on six stone feet, under pan tiles; a ladder leads to its door.

const UP := 3.7           # top of the feet
const HALF := 2.6
const LONG := 6.0
const EAVE := 7.6
const PEAK := 10.0
const RED_ := Color("9a5842")


func layout() -> void:
	free = true
	for z: float in [-4.9, 0.0, 4.9]:
		for x: float in [-2.0, 2.0]:
			staddle(x, z, UP, 0.8)
	var f := room(-HALF, HALF, -LONG, LONG)
	for i: int in [1, 3]:
		for k in 2 if lod < 2 else 1:
			var n := 2.0 if lod < 2 else 1.0
			on_g(BOARDS_RED, f[i], f[i].len * k / n, f[i].len * (k + 1) / n, UP + 0.1, EAVE)
	on_g(END_DOOR, f[0], 0, f[0].len, UP + 0.1, EAVE)
	on_g(BOARDS_RED, f[2], 0, f[2].len, UP + 0.1, EAVE)
	for i: int in [0, 2]:
		poly("", "plain", [P(f[i], 0, EAVE, 0), P(f[i], f[i].len, EAVE, 0), P(f[i], HALF, PEAK, 0)], f[i].n, RED_.darkened(0.12))
	if lod == 0:
		poly("", "plain", [Vector3(-HALF, UP + 0.1, LONG), Vector3(HALF, UP + 0.1, LONG), Vector3(HALF, UP + 0.1, -LONG), Vector3(-HALF, UP + 0.1, -LONG)], Vector3.DOWN, LOG_D.darkened(0.3))
	# Roof
	var o := 1.0
	var low := EAVE - (PEAK - EAVE) / HALF * o
	for s: float in [-1.0, 1.0]:
		slope("tiles", [Vector3((HALF + o) * s, low, LONG + 0.8), Vector3((HALF + o) * s, low, -LONG - 0.8), Vector3(0, PEAK, -LONG - 0.8), Vector3(0, PEAK, LONG + 0.8)])
	hip(Vector3(0, PEAK, LONG + 0.85), Vector3(0, PEAK, -LONG - 0.85))
	var v := Vector3(-HALF, PEAK - EAVE, 0).normalized()
	for q: Array in [[4.6, 0.25, 3.4], [-3.6, 0.6, 3.0], [1.0, 0.8, 2.6]]:
		mossy_patch(Vector3(HALF + o, low, q[0]).lerp(Vector3(0, PEAK, q[0]), q[1]), Vector3(0, 0, 1), v, q[2], 1.6)
		mossy_patch(Vector3(-HALF - o, low, -q[0]).lerp(Vector3(0, PEAK, -q[0]), q[1]), Vector3(0, 0, 1), v * Vector3(-1, 1, 1), q[2], 1.6)
	for x: float in [-HALF, HALF]:
		for z: float in [-LONG, LONG]:
			crossing(x, z, UP, RED_)
	ladder_(Vector3(-0.8, 0, 7.0), Vector3(-0.5, UP + 0.6, LONG + 0.15), 1.2)
	if lod == 0:
		for x: float in [-HALF + 0.1, HALF - 0.1]:     # barge boards
			pole(Vector3(x * 1.38, low + 0.05, LONG + 0.7), Vector3(0, PEAK - 0.1, LONG + 0.7), 0.13, 0.13, 4, RED_.lightened(0.05))
			pole(Vector3(x * 1.38, low + 0.05, -LONG - 0.7), Vector3(0, PEAK - 0.1, -LONG - 0.7), 0.13, 0.13, 4, RED_.lightened(0.05))
	if lod == 2:
		return
	on_land(4, func() -> void:
		basket_(Vector3(-3.9, -0.1, 5.4)))
	on_land(3, func() -> void:
		sack_(Vector3(3.6, -0.15, 5.6), 1.7)
		sack_(Vector3(3.9, -0.15, 4.1), 1.5)
		posy(Vector3(3.5, -0.1, 1.8), 1.0, 0.7, 20.0))
	on_land(2, func() -> void:
		at_place(3.4, -3.0, 80, func() -> void: pile(1.4, 0.7, 0.8), -0.15))
	on_land(1, func() -> void:
		posy(Vector3(-3.4, -0.1, -4.4), 1.1, 0.7, 70.0)
		barrel(Vector3(-3.6, -0.2, -2.6), 0.55, 1.6))
