extends HallParts
## House: a log hall under planks and hides, with a dormer, shields, racks of arms and a palisade behind.

const TOP := 7.7
const EAVE := 3.3


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	yard(PackedVector2Array([Vector2(-3.85, 0.4), Vector2(-3.7, 3.2), Vector2(-1.8, 3.9), Vector2(1.0, 3.75), Vector2(3.0, 3.0), Vector2(3.85, 1.0), Vector2(3.7, -1.8), Vector2(2.4, -3.4), Vector2(-0.8, -3.85), Vector2(-3.4, -3.6)]), 0.07, "soil", Color(1.04, 0.98, 0.86), Color("8a6f50"))
	var g := room(-3.1, 1.0, -3.1, 1.1)
	for i in 4:
		wall("fieldstone", g[i], DEEP, 0.8, Color(0.92, 0.90, 0.90))
	timbered(-3.1, 1.0, -3.1, 1.1, 0.75, EAVE, ["pp", "ppp", "pwp", "wpp"])
	if fine:
		for c: Vector2 in [Vector2(-3.1, 1.1), Vector2(1.0, 1.1), Vector2(1.0, -3.1), Vector2(-3.1, -3.1)]:
			pole(v3(c, 0.0), v3(c, EAVE), 0.22, 0.2, 5, SHED)
	pitched(-3.1, 1.0, -3.1, 1.1, EAVE, TOP, false, "wood", PLANK, 0.5, [-1.0, 1.0], LOG_D)
	for i: int in [0, 2]:
		gable(FRAME_GABLE, "hallsolid", g[i], EAVE - 0.05, TOP - 0.1)
	# Crossed beams at both ends of the ridge
	for z: float in [1.72, -3.72]:
		for s: float in [-1.0, 1.0]:
			pole(Vector3(-1.05 - 0.42 * s, TOP + 0.95, z), Vector3(-1.05 + (1.3 if fine else 0.4) * s, TOP - 2.6 if fine else TOP - 0.8, z), 0.16, 0.16, 4 if fine else 3, SHED, true)
	pole(Vector3(-1.05, TOP + 0.12, -3.9), Vector3(-1.05, TOP + 0.12, 1.9), 0.2, 0.2, 5 if fine else 3, SHED, true)
	hall(PLANK_GATE, g[1], 1.5, 2.75, 0.05, 2.5, 0.08, true)
	hall(LIGHT, g[1], 3.1, 3.85, 1.35, 2.5, 0.07, true)
	hall(SWORDS, g[1], 0.05, 1.3, 0.1, 1.35, 0.25)
	hall(POLEARMS, g[2], 2.8, 4.0, 0.2, 2.6, 0.12)
	hall(PLANK_GATE, g[2], 0.3, 1.3, 0.05, 2.3, 0.08, true)
	hall(HORNED, g[3], 1.9, 3.0, 1.4, 2.6, 0.1)
	# Dormer over the door, with the horned shield
	var dz := -1.05
	var d := room(-0.2, 1.05, dz - 0.75, dz + 0.75)
	hall(FRAME_WINDOW, d[1], 0, 1.5, 3.2, 4.75, 0.0, true)
	for i: int in [0, 2]:
		poly("", "wood", [P(d[i], d[i].len if i == 0 else 0.0, 3.2, 0), P(d[i], d[i].len if i == 0 else 0.0, 4.75, 0), P(d[i], d[i].len - 0.72 if i == 0 else 0.72, 4.75, 0)], d[i].n, PLANK)
	gable(FRAME_GABLE, "hallsolid", d[1], 4.7, 5.7)
	pitched(-0.1, 1.05, dz - 0.75, dz + 0.75, 4.75, 5.7, true, "wood", PLANK, 0.25, [1.0])
	hall(HORNED, d[1], 0.35, 1.15, 4.35, 5.25, 0.34)
	for z: float in [0.55, -2.6]:     # shields on the roof's edge
		hall(STEEL_SHIELD, frame(Vector2(1.62, z + 0.45), Vector2(1.62, z - 0.45), Vector2.ZERO), 0, 0.9, 2.5, 3.4, 0.0, false, true)
	_hide(HIDE, 1.0, 0.35, 0.3, 1.5, 2.1)
	_hide(HIDE_2, 1.0, -2.65, 0.35, 1.4, 1.9)
	_hide(HIDE, -1.0, -1.2, 0.8, 2.0, 2.2)
	# Chimney with copper pipes and the rod
	stack(-1.95, -0.1, 5.2, 8.9, 0.42)
	rod(Vector3(-1.95, 8.85, -0.1), 3)
	# Forge in front
	var r := [Vector3(-3.5, 2.1, 3.45), Vector3(-0.1, 2.1, 3.45), Vector3(-0.1, 3.1, 1.0), Vector3(-3.5, 3.1, 1.0)]
	face("wood", [r[1], r[2], r[3], r[0]], Vector3(0, 1, 1), PLANK)
	poly("", "plain", r.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.13, 0)), Vector3(0, -1, -1), LOG_D)
	pic(HIDE_2, [Vector3(-2.4, 2.42, 2.9), Vector3(-0.9, 2.42, 2.9), Vector3(-0.9, 3.02, 1.4), Vector3(-2.4, 3.02, 1.4)], Vector3(0, 1, 0.4), false, "hall")
	for x: float in [-3.3, -0.3]:
		pole(Vector3(x, DEEP * 0.5, 3.25), Vector3(x, 2.2, 3.25), 0.17, 0.15, 4, SHED)
	pole(Vector3(-2.0, DEEP * 0.4, 2.1), Vector3(-2.0, 1.0, 2.1), 0.78, 0.7, 7 if fine else 4, SLATE, true)
	flame(Vector3(-2.0, 0.95, 2.1), 0.36)
	# Palisade at the back left, fence in front
	var pal := PackedVector2Array([Vector2(-3.55, 0.9), Vector2(-3.62, -1.2), Vector2(-3.45, -3.4), Vector2(-1.6, -3.7)])
	for i in 3:
		var f := frame(pal[i], pal[i + 1], Vector2.ZERO)
		on_wall(part_of(FENCE, 0.0, f.len / 3.4), f, 0, f.len, 0.0, 1.9, 0.0, "extras", true)
	rail_fence(PackedVector2Array([Vector2(0.4, 3.65), Vector2(1.7, 3.35), Vector2(2.9, 2.85), Vector2(3.5, 1.7)]))
	rail_fence(PackedVector2Array([Vector2(3.65, -0.2), Vector2(3.5, -1.7), Vector2(2.4, -3.1)]))
	if not fine:
		return
	dummy(Vector3(1.9, 0.05, 2.0))
	barrel(Vector3(1.75, 0.0, -2.75), 0.36, 0.95)
	lamp(Vector3(1.55, 2.1, 1.35))
	for i in 2:     # spear and axe by the fence
		var a := Vector3(3.0 + 0.3 * i, 0.05, -1.0 - 0.7 * i)
		pole(a, a + Vector3(0.1, 2.2, -0.1), 0.05, 0.05, 3, LOG)
		pole(a + Vector3(0.1, 2.2, -0.1), a + Vector3(0.12, 2.75, -0.12), 0.14, 0.0, 4, STEEL)


## A hide on the roof: side 1 = right slope. z, distance from the ridge, width, length.
func _hide(cell: Rect2, side: float, z: float, down: float, w: float, l: float) -> void:
	var d := Vector3(2.05 * side, EAVE - TOP, 0).normalized()
	var o := Vector3(-1.05, TOP, z) + d * down + Vector3(side * 0.06, 0.05, 0)
	var u := Vector3(0, 0, -w / 2.0 * side)
	pic(cell, [o + d * l - u, o + d * l + u, o + u, o - u], Vector3(side, 0.6, 0), false, "hall")


func _far() -> void:
	block("plain", -3.1, 1.0, DEEP, EAVE, -3.1, 1.1, Color("a08a6c"), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-1.05 + 2.55 * s, 2.25, 1.6), Vector3(-1.05 + 2.55 * s, 2.25, -3.6), Vector3(-1.05, TOP + 0.1, -3.6), Vector3(-1.05, TOP + 0.1, 1.6)], Vector3(s, 1, 0), Color("80573a"))
		poly("", "plain", [Vector3(-3.1, 3.2, -1.0 + 2.12 * s), Vector3(1.0, 3.2, -1.0 + 2.12 * s), Vector3(-1.05, TOP - 0.1, -1.0 + 2.12 * s)], Vector3(0, 0, s), Color("b7a182"))
	poly("", "plain", [Vector3(-3.5, 2.1, 3.45), Vector3(-0.1, 2.1, 3.45), Vector3(-0.1, 3.1, 1.0), Vector3(-3.5, 3.1, 1.0)], Vector3(0, 1, 1), SHED)
	block("plain", -3.3, -0.2, DEEP, 0.8, 1.1, 3.2, LOG_D, SLATE)
	block("plain", -2.35, -1.55, 5.2, 9.0, -0.5, 0.3, SLATE, BRASS)
	for q: Array in [[0.4, 3.65, 3.4, 2.3], [3.65, -0.6, 2.2, -3.2]]:
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(q[0], DEEP, q[1]), Vector3(q[2], DEEP, q[3]), Vector3(q[2], 0.8, q[3]), Vector3(q[0], 0.8, q[1])], Vector3(s, 0, s if q[3] > 0 else -s), SHED)
