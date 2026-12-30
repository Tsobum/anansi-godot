extends "res://tools/figures/figure_maker.gd"
## Druid: a big head of brown hair under a wreath of leaves, green cape, tan coat, crooked staff with a yellow bird.

const SKIN := Color("f4c6a6")
const HAIR := Color("7a5040")
const LEAF := Color("8fcb45")
const GREEN := Color("83a03c")
const TAN := Color("cdb083")
const BOOT := Color("60432f")
const WOOD := Color("8a5236")
const BIRD := Color("f8d040")
const MID := Vector3(0, 0.63, 0)

func build(level: int) -> ArrayMesh:
	start(level)
	_head()
	_hair()
	_wreath()
	_body()
	_limbs()
	_staff()
	return finish()

func _face(v: Vector3, out: Vector3) -> Vector2:
	if out.z < 0.05:
		return Vector2(0.27, 0.02) # plain skin
	return Vector2(0.25 + 0.5 * clampf((v.x + 0.26) / 0.52, 0.0, 1.0), 0.5 * clampf((0.86 - v.y) / 0.46, 0.0, 1.0))

func _head() -> void:
	var n := 8 if lod == 0 else 6
	var a := ring(Vector3(0, 0.425, 0.02), 0.13, 0.13, n)
	var b := ring(Vector3(0, 0.55, 0.01), 0.245, 0.225, n)
	var c := ring(Vector3(0, 0.79, 0), 0.24, 0.22, n)
	skin([a, b, c], HEAD, Color.WHITE, _face, MID)
	if lod == 0:
		for i in range(1, n - 1): # chin
			tri([a[0], a[i], a[i + 1]], Vector3.DOWN, HEAD, SKIN.darkened(0.1))
		for s: float in [-1.0, 1.0]: # ears
			tri([Vector3(0.225 * s, 0.66, 0.03), Vector3(0.225 * s, 0.54, 0.03), Vector3(0.32 * s, 0.63, 0.0)], Vector3(0, 0, 1), HEAD, SKIN)

func _hair() -> void:
	var n := 8 if lod == 0 else 6
	var low := []
	for i in n:
		var t := TAU * (i + 0.5) / n
		var front := cos(t)
		low.append(Vector3(sin(t) * 0.285, 0.74 if front > 0.5 else 0.60 if front > -0.1 else 0.47, front * 0.265 - 0.01))
	var mid := ring(Vector3(0, 0.84, -0.01), 0.255, 0.24, n)
	if lod == 0:
		var top := ring(Vector3(0, 0.94, -0.015), 0.155, 0.15, n)
		skin([low, mid, top], HEAD, HAIR, Callable(), MID)
		for i in range(1, n - 1):
			tri([top[0], top[i], top[i + 1]], Vector3.UP, HEAD, HAIR.lightened(0.03), [], MID)
	else:
		skin([low, mid], HEAD, HAIR, Callable(), MID)
		fan(mid, Vector3(0, 0.95, 0), HEAD, HAIR, MID)
	# Fringe, side locks, back
	lock(Vector3(-0.09, 0.80, 0.235), Vector3(0.10, 0.80, 0.235), Vector3(0.03, 0.625, 0.265), Vector3(0, 0, 0.045), HEAD, HAIR.lightened(0.04))
	lock(Vector3(-0.21, 0.80, 0.17), Vector3(-0.06, 0.80, 0.235), Vector3(-0.17, 0.645, 0.235), Vector3(-0.02, 0, 0.04), HEAD, HAIR)
	lock(Vector3(0.07, 0.80, 0.235), Vector3(0.21, 0.80, 0.17), Vector3(0.19, 0.645, 0.23), Vector3(0.02, 0, 0.04), HEAD, HAIR)
	for s: float in [-1.0, 1.0]:
		lock(Vector3(0.21 * s, 0.76, 0.19), Vector3(0.28 * s, 0.76, 0.04), Vector3(0.245 * s, 0.40, 0.13), Vector3(0.05 * s, 0, 0.03), HEAD, HAIR.lightened(0.02))
		if lod == 0:
			lock(Vector3(0.275 * s, 0.70, 0.05), Vector3(0.24 * s, 0.70, -0.15), Vector3(0.36 * s, 0.44, -0.06), Vector3(0.05 * s, 0, 0), HEAD, HAIR)
			lock(Vector3(0.23 * s, 0.58, -0.12), Vector3(0.03 * s, 0.58, -0.27), Vector3(0.19 * s, 0.35, -0.24), Vector3(0.03 * s, 0, -0.05), HEAD, HAIR)

func _wreath() -> void:
	# [angle from the front, length, how far it stands up]; mirrored left and right
	var list := [[20.0, 0.23, 1.0], [40.0, 0.28, 0.8], [64.0, 0.26, 0.4], [80.0, 0.22, 1.0], [108.0, 0.22, 0.5], [146.0, 0.24, 0.8], [168.0, 0.20, 0.35]] if lod == 0 else [[35.0, 0.28, 0.8], [75.0, 0.28, 0.45]]
	for q: Array in list:
		for s: float in [-1.0, 1.0]:
			var a := deg_to_rad(q[0]) * s
			var out := Vector3(sin(a), 0, cos(a))
			var side := Vector3(cos(a), 0, -sin(a))
			var along := (out * (0.42 if q[0] < 90.0 else 0.75) + side * (0.72 if q[0] < 90.0 else -0.35) * s + Vector3.UP * float(q[2])).normalized() * float(q[1])
			var flat := along.cross(out).normalized() * float(q[1]) * 0.40
			leaf(Vector3(sin(a) * 0.268, 0.825, cos(a) * 0.255) + out * (0.02 if q[0] > 90.0 else 0.0), along, flat, out * 0.035, HEAD, LEAF if int(q[0]) % 4 else LEAF.darkened(0.14))

func _coat(v: Vector3, out: Vector3) -> Vector2:
	var u := clampf((v.x + 0.2) / 0.4, 0.0, 1.0)
	return Vector2(0.5 * u + (0.0 if out.z > -0.02 else 0.5), 0.5 + 0.5 * clampf((0.42 - v.y) / 0.28, 0.0, 1.0))

func _body() -> void:
	var n := 8 if lod == 0 else 5
	var hem := ring(Vector3(0, 0.145, 0), 0.185, 0.165, n)
	var neck := ring(Vector3(0, 0.42, 0), 0.085, 0.075, n)
	if lod == 0:
		skin([hem, ring(Vector3(0, 0.27, 0), 0.125, 0.11, n), neck], TORSO, Color.WHITE, _coat)
		# Mantle over the shoulders, open in front
		var up := ring(Vector3(0, 0.435, 0), 0.10, 0.09, n)
		var down := ring(Vector3(0, 0.315, -0.005), 0.215, 0.18, n)
		for i in n:
			var j := (i + 1) % n
			if up[i].z > 0.07 and up[j].z > 0.07:
				continue
			quad([down[i], down[j], up[j], up[i]], (down[i] + down[j]) * Vector3(1, 0, 1) + Vector3(0, 0.1, 0), TORSO, GREEN if i % 2 else GREEN.lightened(0.05))
	else:
		skin([hem, neck], TORSO, Color.WHITE, _coat)
	# Cape
	var rows := [[0.40, 0.10, -0.095], [0.25, 0.20, -0.17], [0.085, 0.25, -0.215]] if lod == 0 else [[0.40, 0.12, -0.10], [0.085, 0.25, -0.215]]
	for k in rows.size() - 1:
		for s: float in [-1.0, 1.0]:
			var p := [Vector3(0, rows[k][0], rows[k][2] - 0.025), Vector3(rows[k][1] * s, rows[k][0], rows[k][2] + 0.03), Vector3(rows[k + 1][1] * s, rows[k + 1][0], rows[k + 1][2] + 0.04), Vector3(0, rows[k + 1][0], rows[k + 1][2] - 0.025)]
			quad(p, Vector3(s * 0.3, 0.2, -1), CAPE, Color.WHITE, p.map(func(v: Vector3) -> Vector2: return Vector2(0.76 + 0.23 * absf(v.x) / 0.26, 0.01 + 0.23 * clampf((0.40 - v.y) / 0.32, 0.0, 1.0))))

func _limbs() -> void:
	var n := 4 if lod == 0 else 3
	for s: float in [-1.0, 1.0]:
		var arm := ARM_L if s > 0 else ARM_R
		var leg := LEG_L if s > 0 else LEG_R
		var wrist := Vector3(0.225 * s, 0.255, 0.055)
		tube(Vector3(0.10 * s, 0.385, 0.0), wrist, 0.045, 0.066, n, arm, TAN)
		if lod == 0:
			tube(Vector3(0.212 * s, 0.27, 0.05), Vector3(0.253 * s, 0.205, 0.072), 0.044, 0.050, n, arm, SKIN, true)
			tube(Vector3(0.065 * s, 0.20, 0.0), Vector3(0.075 * s, 0.03, 0.0), 0.05, 0.054, n, leg, Color.WHITE, false, func(v: Vector3, _o: Vector3) -> Vector2: return Vector2(0.02 + 0.2 * clampf((absf(v.x) - 0.01) / 0.13, 0.0, 1.0), 0.14 + 0.2 * clampf((0.2 - v.y) / 0.17, 0.0, 1.0)))
			tube(Vector3(0.075 * s, 0.045, -0.045), Vector3(0.08 * s, 0.035, 0.095), 0.056, 0.042, n, leg, BOOT, true)
		else:
			tube(Vector3(0.07 * s, 0.19, 0.0), Vector3(0.08 * s, 0.0, 0.03), 0.05, 0.065, n, leg, BOOT)

func _staff() -> void:
	var h := Vector3(0.255, 0.23, 0.085) # where the hand holds it
	var top := h + Vector3(0.075, 0.42, 0.0)
	tube(h + Vector3(-0.04, -0.23, 0.0), top, 0.024, 0.026, 3, STAFF, WOOD)
	if lod == 1:
		tube(top, top + Vector3(0.02, 0.22, 0.0), 0.04, 0.05, 3, STAFF, WOOD)
		return
	var line := [top, top + Vector3(0.085, 0.13, 0), top + Vector3(0.045, 0.245, 0), top + Vector3(-0.075, 0.225, 0)]
	for i in 3:
		tube(line[i], line[i + 1], 0.028 - 0.003 * i, 0.025 - 0.003 * i, 3, STAFF, WOOD.lightened(0.04 * i))
	for q: Array in [[0.20, 1.0], [0.25, -1.0], [0.31, 1.0]]:
		leaf(h + Vector3(0.18, 1.0, 0.0) * float(q[0]) + Vector3(0, 0, 0.02), Vector3(0.09 * float(q[1]), 0.06, 0.05), Vector3(0, 0.035, 0.0), Vector3(0, 0, 0.03), STAFF, LEAF)
	# Bird in the crook
	var b := top + Vector3(-0.005, 0.10, 0.005)
	var belly := ring(b, 0.058, 0.058, 4, 0.0)
	fan(belly, b + Vector3(0, 0.07, 0), PET, BIRD, b)
	fan(belly, b - Vector3(0, 0.05, 0), PET, BIRD.darkened(0.08), b)
	tri([b + Vector3(-0.018, 0.02, 0.045), b + Vector3(0.018, 0.02, 0.045), b + Vector3(0, 0.012, 0.095)], Vector3(0, 0.5, 1), PET, Color("f08a30"))
