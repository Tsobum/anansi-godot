extends "res://tools/figures/person.gd"
## Druid: a big head of brown hair under a wreath of leaves, green cape, tan coat, crooked staff with a yellow bird.

const HAIR := Color("8a5a42")
const LEAF := Color("a4e04a")
const WOOD := Color("9a5a38")
const BIRD := Color("ffd93a")

func build(level: int) -> ArrayMesh:
	start(level)
	head()
	_hair()
	_wreath()
	coat()
	mantle(Color("8fb83e"))
	cape()
	limbs(Color("dcbc8a"), Color("6a4832"))
	_staff()
	return finish()

func _hair() -> void:
	var n := 8 if lod == 0 else 6
	var low := []
	for i in n:
		var t := TAU * (i + 0.5) / n
		low.append(Vector3(sin(t) * 0.28, 0.78 if cos(t) > 0.5 else 0.64 if cos(t) > -0.1 else 0.50, cos(t) * 0.262 - 0.01))
	var mid := ring(Vector3(0, 0.85, -0.01), 0.255, 0.24, n)
	if lod == 0:
		var top := ring(Vector3(0, 0.925, -0.015), 0.15, 0.145, n)
		skin([low, mid, top], HEAD, HAIR, Callable(), MID)
		for i in range(1, n - 1):
			tri([top[0], top[i], top[i + 1]], Vector3.UP, HEAD, HAIR.lightened(0.06), [], MID)
	else:
		skin([low, mid], HEAD, HAIR, Callable(), MID)
		fan(mid, Vector3(0, 0.94, 0), HEAD, HAIR.lightened(0.04), MID)
	# Fringe parted in the middle, side locks
	for s: float in [-1.0, 1.0]:
		lock(Vector3(0.01 * s, 0.815, 0.24), Vector3(0.19 * s, 0.815, 0.18), Vector3(0.19 * s, 0.675, 0.235), Vector3(0.01 * s, 0, 0.04), HEAD, HAIR.lightened(0.05))
		lock(Vector3(0.21 * s, 0.77, 0.18), Vector3(0.28 * s, 0.77, 0.03), Vector3(0.262 * s, 0.42, 0.11), Vector3(0.05 * s, 0, 0.03), HEAD, HAIR)
		if lod == 0:
			lock(Vector3(0.27 * s, 0.70, 0.04), Vector3(0.23 * s, 0.70, -0.15), Vector3(0.33 * s, 0.46, -0.07), Vector3(0.05 * s, 0, 0), HEAD, HAIR.darkened(0.05))

func _wreath() -> void:
	# [angle from the front, length, how far it stands up]; mirrored left and right
	var list := [[24.0, 0.21, 0.9], [46.0, 0.27, 0.7], [72.0, 0.26, 0.35], [92.0, 0.20, 1.0], [120.0, 0.24, 0.5], [156.0, 0.23, 0.7]] if lod == 0 else [[40.0, 0.28, 0.8], [80.0, 0.28, 0.45]]
	for q: Array in list:
		for s: float in [-1.0, 1.0]:
			var a := deg_to_rad(q[0]) * s
			var out := Vector3(sin(a), 0, cos(a))
			var side := Vector3(cos(a), 0, -sin(a))
			var front: bool = q[0] < 95.0
			var along := (out * (0.5 if front else 0.75) + side * (0.72 if front else -0.35) * s + Vector3.UP * float(q[2])).normalized() * float(q[1])
			leaf(Vector3(sin(a) * 0.268, 0.84, cos(a) * 0.255) + out * 0.01, along, along.cross(out).normalized() * float(q[1]) * 0.36, out * 0.035, HEAD, LEAF if int(q[0]) % 4 else LEAF.darkened(0.16))

func _staff() -> void:
	var top := HAND + Vector3(0.075, 0.42, 0.0)
	tube(HAND + Vector3(-0.04, -0.23, 0.0), top, 0.026, 0.028, 3, STAFF, WOOD)
	if lod == 1:
		tube(top, top + Vector3(0.02, 0.22, 0.0), 0.04, 0.05, 3, STAFF, WOOD)
		return
	var line := [top, top + Vector3(0.085, 0.13, 0), top + Vector3(0.045, 0.245, 0), top + Vector3(-0.075, 0.225, 0)]
	for i in 3:
		tube(line[i], line[i + 1], 0.03 - 0.003 * i, 0.027 - 0.003 * i, 3, STAFF, WOOD.lightened(0.04 * i))
	for q: Array in [[0.20, 1.0], [0.28, -1.0]]:
		leaf(HAND + Vector3(0.18, 1.0, 0.0) * float(q[0]) + Vector3(0, 0, 0.02), Vector3(0.10 * float(q[1]), 0.07, 0.05), Vector3(0, 0.04, 0.0), Vector3(0, 0, 0.03), STAFF, LEAF)
	var b := top + Vector3(-0.005, 0.10, 0.005) # bird in the crook
	var belly := ring(b, 0.062, 0.062, 4, 0.0)
	fan(belly, b + Vector3(0, 0.075, 0), PET, BIRD, b)
	fan(belly, b - Vector3(0, 0.05, 0), PET, BIRD.darkened(0.08), b)
	tri([b + Vector3(-0.018, 0.02, 0.045), b + Vector3(0.018, 0.02, 0.045), b + Vector3(0, 0.012, 0.10)], Vector3(0, 0.5, 1), PET, Color("f08a30"))
