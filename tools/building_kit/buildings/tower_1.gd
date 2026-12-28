extends TowerParts
## Small Tower: a watch platform on lashed poles, thatched, with a lookout on duty.

const FLOOR := 6.6
const EAVE := 10.5
const RIDGE := 13.4


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	var sides := 5 if fine else 3
	var corners := [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]
	# Legs, and posts that carry the roof
	for c: Vector2 in corners:
		pole(v3(c * 2.95, DEEP), v3(c * 2.45, FLOOR), 0.36, 0.31, sides, LOG)
		pole(v3(c * 2.62, FLOOR), v3(c * 2.62, EAVE + 0.1), 0.25, 0.23, 4 if fine else 3, LOG)
	# Cross braces, one over the other
	for f in walls(2.78):
		var l: float = f.len
		pole(P(f, -0.35, 0.9, 0.2), P(f, l + 0.1, 5.6, 0.0), 0.19, 0.19, 4 if fine else 3, LOG_D.lightened(0.12))
		pole(P(f, l + 0.35, 0.9, 0.08), P(f, -0.1, 5.6, -0.12), 0.19, 0.19, 4 if fine else 3, LOG_D)
	# Deck
	block("plain", -3.05, 3.05, FLOOR - 0.55, FLOOR, -3.05, 3.05, LOG_D, Color.WHITE, "wood")
	if fine:
		for x in [-2.45, 2.45]:
			pole(Vector3(x, FLOOR - 0.8, -3.35), Vector3(x, FLOOR - 0.8, 3.35), 0.28, 0.28, 5, LOG, true)
	# Plank walls; the ladder comes up through the gap on the right
	var w := walls(2.8)
	for i in 4:
		var l: float = w[i].len
		if i == 1:
			on_wall(part_of(FENCE, 0.5, 1.0), w[i], l * 0.47, l, FLOOR, FLOOR + 1.75, 0.0, "extras", true)
		else:
			on_wall(FENCE, w[i], 0, l, FLOOR, FLOOR + 1.75, 0.0, "extras", true)
	# Ladder
	var foot := Vector3(3.95, DEEP, 1.5)
	var top := Vector3(3.12, FLOOR + 1.0, 1.5)
	foot = top + (Vector3(3.92, 0, 1.5) - top) * 1.18 if fine else foot
	foot.x = 3.95
	var side := Vector3(0, 0, 0.62)
	pic(LADDER, [foot + side, foot - side, top - side, top + side], Vector3(1, 0.1, 0), true)
	if fine:
		for s in [-1.0, 1.0]:
			pole(foot + side * s * 0.85 - Vector3(0.09, 0, 0), top + side * s * 0.85 - Vector3(0.09, 0, 0), 0.1, 0.1, 3, LOG)
	_roof(fine)
	if not fine:
		_lookout(false)
		return
	# Tie beams under the roof
	for s in [-1.0, 1.0]:
		pole(Vector3(2.75 * s, EAVE - 0.15, -3.5), Vector3(2.75 * s, EAVE - 0.15, 3.5), 0.22, 0.22, 4, LOG, true)
		pole(Vector3(-2.7, EAVE - 0.1, 2.72 * s), Vector3(2.7, EAVE - 0.1, 2.72 * s), 0.17, 0.17, 3, LOG_D)
		pole(Vector3(0, EAVE, 2.72 * s), Vector3(0, RIDGE - 0.3, 2.72 * s), 0.15, 0.15, 3, LOG_D)
	# Bucket and rope
	pole(Vector3(1.6, FLOOR + 0.05, -0.6), Vector3(1.6, FLOOR + 1.0, -0.6), 0.36, 0.48, 6, LOG)
	poly("", "plain", range(6).map(func(i): return Vector3(1.6 + cos(TAU * i / 6) * 0.42, FLOOR + 0.9, -0.6 + sin(TAU * i / 6) * 0.42)), Vector3.UP, Color("7fa3b0"))
	pole(Vector3(1.6, FLOOR + 1.0, -0.6), Vector3(2.4, EAVE + 0.2, -0.6), 0.05, 0.05, 3, ROPE)
	# Lantern on an arm at the right-hand corner
	pole(Vector3(2.6, EAVE - 0.5, -2.6), Vector3(3.8, EAVE - 0.7, -2.6), 0.12, 0.1, 3, LOG)
	var at := Vector3(3.6, EAVE - 2.0, -2.6)
	pole(at, at + Vector3(0, 0.8, 0), 0.28, 0.34, 4, FIRE.lightened(0.2))
	pole(at + Vector3(0, 0.8, 0), at + Vector3(0, 1.35, 0), 0.46, 0.0, 4, IRON.darkened(0.3))
	_lookout(true)


func _roof(fine: bool) -> void:
	var z := 3.75
	for s: float in [-1.0, 1.0]:
		var a := Vector3(0, RIDGE, z * s)
		var b := Vector3(0, RIDGE, -z * s)
		var low := Vector3(3.95 * s, EAVE - 0.95, 0)
		var lift := Vector3(0, 0.12, 0)
		# From outside the left end of the eave is at +z on the right-hand side (+x)
		pic(THATCH, [Vector3(low.x, low.y, z * s) + lift, Vector3(low.x, low.y, -z * s) + lift, b + lift, a + lift], Vector3(s, 1, 0))
		var e := 0.84
		var under := [Vector3(low.x * e, lerpf(RIDGE, low.y, e), z * s * 0.98), Vector3(low.x * e, lerpf(RIDGE, low.y, e), -z * s * 0.98), b, a]
		poly("", "plain", under, Vector3(s, 1, 0), STRAW)
		if fine:
			for zz in [z * s, -z * s]:     # thick straw edge on the gables
				poly("", "plain", [Vector3(0, RIDGE + 0.12, zz), Vector3(low.x * 0.93, lerpf(RIDGE, low.y, 0.93) + 0.12, zz), Vector3(low.x * 0.9, lerpf(RIDGE, low.y, 0.9) - 0.4, zz), Vector3(0, RIDGE - 0.45, zz)], Vector3(0, 0, zz), STRAW.darkened(0.25))
			for zz in [-2.7, 0.0, 2.7]:     # crossed sticks that hold the straw down
				var d := Vector3(low.x, low.y - RIDGE, 0).normalized()
				var o := Vector3(0, RIDGE + 0.42, zz + 0.12 * s)
				pole(o - d * 0.85, o + d * 2.7, 0.12, 0.12, 3, LOG_D)
	pole(Vector3(0, RIDGE + 0.2, -3.95), Vector3(0, RIDGE + 0.2, 3.95), 0.27, 0.27, 5 if fine else 3, LOG, true)


func _lookout(fine: bool) -> void:
	var at := Vector3(-1.3, FLOOR, 1.7)
	pole(at, at + Vector3(0, 1.9, 0.1), 0.42, 0.5, 5 if fine else 3, Color("5d6b78"))
	pole(at + Vector3(0, 1.9, 0.1), at + Vector3(0, 2.35, 0.12), 0.52, 0.2, 5 if fine else 3, Color("7a4a34"))
	pole(at + Vector3(0, 2.2, 0.15), at + Vector3(0, 2.85, 0.2), 0.3, 0.26, 5 if fine else 3, Color("d8a47c") if fine else Color("5a3a2c"))
	if fine:
		pole(at + Vector3(0, 2.55, 0.12), at + Vector3(0, 3.15, 0.12), 0.37, 0.05, 5, Color("5a3a2c"))
		pole(at + Vector3(0.45, 1.7, 0.1), at + Vector3(0.75, 1.3, 0.75), 0.15, 0.12, 3, Color("5d6b78"))
		var butt := at + Vector3(0.75, 0.2, 0.8)
		pole(butt, butt + Vector3(0.1, 3.0, 0.3), 0.06, 0.06, 3, LOG)
		pole(butt + Vector3(0.1, 3.0, 0.3), butt + Vector3(0.12, 3.6, 0.36), 0.15, 0.0, 4, Color("c9d0d6"))


func _far() -> void:
	for c: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		pole(v3(c * 2.9, DEEP), v3(c * 2.6, EAVE), 0.42, 0.36, 3, LOG)
	block("plain", -2.95, 2.95, FLOOR - 0.5, FLOOR + 1.5, -2.95, 2.95, Color("94693f"), LOG_D)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(3.9 * s, EAVE - 0.9, 3.75), Vector3(3.9 * s, EAVE - 0.9, -3.75), Vector3(0, RIDGE + 0.2, -3.75), Vector3(0, RIDGE + 0.2, 3.75)], Vector3(s, 1, 0), STRAW.darkened(0.08))
		poly("", "plain", [Vector3(-2.8, EAVE, 3.0 * s), Vector3(2.8, EAVE, 3.0 * s), Vector3(0, RIDGE, 3.0 * s)], Vector3(0, 0, s), LOG_D)
