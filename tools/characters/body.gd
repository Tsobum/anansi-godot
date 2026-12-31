extends "res://tools/characters/character_maker.gd"
## The body every hero shares, in plain clothes: shirt, belt, breeches and boots. Armour goes over it. Head and hair are parts of their own.

func body(level: int) -> ArrayMesh:
	start(level)
	_torso()
	for s: float in [-1.0, 1.0]:
		_arm(s)
		_leg(s)
	return mesh()

func _torso() -> void:
	var n: int = pick(14, 8, 5)
	var c := fixed(CHEST)
	var h := fixed(HIP)
	var rows := [
		[0.468, 0.046, 0.044, 0.004, c, SKIN, 0.72], [0.446, 0.054, 0.050, 0.0, c, CLOTH, 0.90], [0.432, 0.088, 0.060, -0.002, c, CLOTH, 1.0],
		[0.400, 0.112, 0.074, 0.0, c, CLOTH, 1.04], [0.355, 0.112, 0.082, 0.004, c, CLOTH, 1.0], [0.305, 0.100, 0.078, 0.004, [CHEST, HIP, 0.4], CLOTH, 0.92],
		[0.284, 0.106, 0.084, 0.004, [CHEST, HIP, 0.8], LEATHER, 1.0], [0.256, 0.109, 0.087, 0.003, h, CLOTH, 0.90],
		[0.232, 0.116, 0.092, 0.002, h, TRIM, 0.95], [0.200, 0.106, 0.086, 0.0, h, TRIM, 0.80], [0.176, 0.060, 0.056, 0.0, h, TRIM, 0.62]]
	rows = rows.filter(func(r: Array) -> bool: return r[0] in pick([0.468, 0.446, 0.432, 0.400, 0.355, 0.305, 0.284, 0.256, 0.232, 0.200, 0.176], [0.446, 0.400, 0.284, 0.256, 0.200], [0.446, 0.400, 0.200]))
	var rings := rows.map(func(r: Array) -> Dictionary: return level_ring(r[0], r[1], r[2], r[3], n, r[4], r[5] if lod < FAR or r[0] > 0.3 else TRIM, r[6], 0.12))
	loft(rings)
	if lod < FAR:
		cap(rings[-1], Vector3(0, 0.170, 0), Vector3.DOWN)
	if lod == NEAR: # buckle
		var b := [Vector3(-0.024, 0.288, 0.094), Vector3(0.024, 0.288, 0.094), Vector3(0.024, 0.250, 0.096), Vector3(-0.024, 0.250, 0.096)]
		var w := [fixed(HIP), fixed(HIP), fixed(HIP)]
		tri([b[0], b[1], b[2]], Vector3(0, 0, 1), GOLD, w, 0.0)
		tri([b[0], b[2], b[3]], Vector3(0, 0, 1), GOLD, w, 0.0, [0.9, 0.8, 0.8])
		for i in 4: # its thickness
			var j := (i + 1) % 4
			var back := Vector3(0, 0, -0.016)
			tri([b[i], b[j], b[j] + back], (b[i] + b[j]) / 2.0 - Vector3(0, 0.269, 0.09), GOLD, w, 0.0, [0.7, 0.7, 0.7])
			tri([b[i], b[j] + back, b[i] + back], (b[i] + b[j]) / 2.0 - Vector3(0, 0.269, 0.09), GOLD, w, 0.0, [0.7, 0.7, 0.7])

func _arm(s: float) -> void:
	var n: int = pick(10, 5, 3)
	var up := ARM_L if s > 0 else ARM_R
	var fore := up + 1
	var hand := up + 2
	var a := side(SHOULDER, s)
	var e := side(ELBOW, s)
	var w := side(WRIST, s)
	var p := side(PALM, s)
	var d1 := (e - a).normalized()
	var d2 := (w - e).normalized()
	var mid := (d1 + d2).normalized()
	var rings := []
	if lod == NEAR:
		rings = [limb_ring(a - d1 * 0.030, d1, 0.026, n, fixed(up), CLOTH, 1.05), limb_ring(a - d1 * 0.012, d1, 0.046, n, fixed(up), CLOTH, 1.05), limb_ring(a + d1 * 0.026, d1, 0.056, n, fixed(up), CLOTH, 1.0),
			limb_ring(e - d1 * 0.034, d1, 0.050, n, [up, fore, 0.12], CLOTH, 0.94), limb_ring(e, mid, 0.048, n, [up, fore, 0.5], CLOTH, 0.88), limb_ring(e + d2 * 0.030, d2, 0.050, n, [up, fore, 0.9], CLOTH, 0.95),
			limb_ring(w - d2 * 0.012, d2, 0.050, n, fixed(fore), LEATHER, 1.0), limb_ring(w + d2 * 0.008, d2, 0.048, n, fixed(fore), LEATHER, 0.8)]
		loft(rings)
		cap(rings[0], a - d1 * 0.040, -d1)
		cap(rings[-1], w + d2 * 0.004, d2, 0.0)
		# A mitten: palm, folded fingers and a thumb
		var h := [limb_ring(w, d2, 0.028, n, [fore, hand, 0.6], SKIN, 0.85), limb_ring(w + d2 * 0.018, d2, 0.042, n, fixed(hand), SKIN, 0.98, 1.12), limb_ring(p + d2 * 0.004, d2, 0.047, n, fixed(hand), SKIN, 1.02, 1.12), limb_ring(p + d2 * 0.026, d2, 0.036, n, fixed(hand), SKIN, 0.95, 1.15)]
		loft(h)
		cap(h[-1], p + d2 * 0.038, d2)
		var t := p + Vector3(-0.022 * s, 0.012, 0.036)
		var td := Vector3(-0.20 * s, -0.45, 0.55).normalized()
		var th := [limb_ring(t - td * 0.02, td, 0.018, 6, fixed(hand), SKIN, 0.95), limb_ring(t + td * 0.012, td, 0.017, 6, fixed(hand), SKIN, 1.02)]
		loft(th)
		cap(th[-1], t + td * 0.026, td)
	elif lod == RAID:
		rings = [limb_ring(a - d1 * 0.020, d1, 0.046, n, fixed(up), CLOTH, 1.05), limb_ring(e, mid, 0.052, n, [up, fore, 0.5], CLOTH, 0.92), limb_ring(w, d2, 0.054, n, fixed(fore), LEATHER, 0.9)]
		loft(rings)
		var h := [limb_ring(w, d2, 0.036, n, [fore, hand, 0.6], SKIN, 0.88), limb_ring(p + d2 * 0.012, d2, 0.050, n, fixed(hand), SKIN, 1.0)]
		loft(h)
		cap(h[-1], p + d2 * 0.034, d2)
	else:
		rings = [limb_ring(a - d1 * 0.02, d1, 0.050, n, fixed(up), CLOTH), limb_ring(e, mid, 0.058, n, [up, fore, 0.5], SKIN, 0.95)]
		loft(rings)
		cap(rings[-1], p + d2 * 0.03, d2)

func _leg(s: float) -> void:
	var n: int = pick(10, 5, 3)
	var up := LEG_L if s > 0 else LEG_R
	var shin := up + 1
	var foot := up + 2
	var g := side(GROIN, s)
	var k := side(KNEE, s)
	var a := side(ANKLE, s)
	var d1 := (k - g).normalized()
	var d2 := (a - k).normalized()
	if lod == NEAR:
		loft([limb_ring(g + Vector3(0, 0.014, 0), d1, 0.058, n, [up, HIP, 0.5], TRIM, 0.85), limb_ring(g + d1 * 0.03, d1, 0.062, n, fixed(up), TRIM, 0.95), limb_ring(k - d1 * 0.018, d1, 0.056, n, [up, shin, 0.25], TRIM, 0.92),
			limb_ring(k + d2 * 0.008, d2, 0.053, n, [up, shin, 0.7], TRIM, 0.80)])
		# Boot with a turned-down top
		var b := [limb_ring(k + d2 * 0.004, d2, 0.050, n, [up, shin, 0.7], LEATHER, 0.7), limb_ring(k + d2 * 0.006, d2, 0.064, n, [up, shin, 0.8], LEATHER, 1.08), limb_ring(k + d2 * 0.028, d2, 0.063, n, fixed(shin), LEATHER, 1.0), limb_ring(k + d2 * 0.032, d2, 0.054, n, fixed(shin), LEATHER, 0.85), limb_ring(a + Vector3(0, 0.012, 0), d2, 0.052, n, [shin, foot, 0.4], LEATHER, 0.9)]
		loft(b)
		var f := []
		for r: Array in [[0.064, 0.050, 0.052, 0.0, 0.92], [0.044, 0.058, 0.078, 0.022, 1.0], [0.016, 0.061, 0.090, 0.028, 0.88], [0.0, 0.056, 0.084, 0.027, 0.6]]:
			f.append(_sole(a, r, n, foot, s))
		loft(f)
		cap(f[-1], Vector3(a.x, 0.0, a.z + 0.027), Vector3.DOWN, 0.0)
	elif lod == RAID:
		loft([limb_ring(g + Vector3(0, 0.01, 0), d1, 0.060, n, [up, HIP, 0.4], TRIM, 0.9), limb_ring(k, d1, 0.058, n, [up, shin, 0.5], LEATHER, 1.0), limb_ring(a + Vector3(0, 0.01, 0), Vector3.DOWN, 0.052, n, [shin, foot, 0.5], LEATHER, 0.9)])
		var f := [_sole(a, [0.078, 0.046, 0.050, 0.000, 0.95], n, foot, s), _sole(a, [0.0, 0.062, 0.092, 0.026, 0.75], n, foot, s)]
		loft(f)
	else:
		loft([limb_ring(g, Vector3.DOWN, 0.062, n, fixed(up), TRIM, 0.9), _sole(a, [0.0, 0.070, 0.085, 0.02, 0.8], n, shin, s)])

func _sole(a: Vector3, r: Array, n: int, bone: int, s: float) -> Dictionary:
	var ring_ := limb_ring(Vector3.ZERO, Vector3.DOWN, 1.0, n, fixed(bone), LEATHER, r[4])
	ring_.p = ring_.p.map(func(q: Vector3) -> Vector3: return Vector3(a.x + q.x * r[1] + q.z * 0.012 * s, r[0], a.z + r[3] + q.z * r[2]))
	return ring_

const HEAD_ROWS := [[0.472, 0.060, 0.062, 0.030], [0.488, 0.112, 0.112, 0.022], [0.530, 0.166, 0.160, 0.010], [0.590, 0.198, 0.188, 0.004], [0.665, 0.212, 0.202, 0.0], [0.745, 0.212, 0.204, -0.004], [0.820, 0.194, 0.190, -0.008], [0.885, 0.150, 0.148, -0.010], [0.925, 0.085, 0.084, -0.010]]

static func face_uv(q: Vector3, out: Vector3) -> Vector2:
	return Vector2((q.x + 0.20) / 0.40, (0.86 - q.y) / 0.40) if out.z > 0.03 else Vector2(-1, -1)

func head(level: int) -> ArrayMesh:
	start(level)
	var n: int = pick(18, 10, 6)
	var w := fixed(HEAD)
	var keep: Array = pick([0, 1, 2, 3, 4, 5, 6, 7, 8], [0, 2, 4, 6, 8], [0, 3, 6])
	var rings := keep.map(func(i: int) -> Dictionary:
		var r: Array = HEAD_ROWS[i]
		return level_ring(r[0], r[1], r[2], r[3], n, w, SKIN, [0.70, 0.86, 0.97, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0][i], 0.10))
	loft(rings, 0.95, face_uv)
	cap(rings[0], Vector3(0, 0.468, 0.028), Vector3.DOWN)
	cap(rings[-1], Vector3(0, 0.940, -0.01), Vector3.UP)
	if lod < FAR:
		for s: float in [-1.0, 1.0]: # ears
			var c := Vector3(0.205 * s, 0.635, -0.005)
			var rim := [Vector3(0.0, 0.046, 0.012), Vector3(0.026, 0.040, -0.018), Vector3(0.030, 0.004, -0.024), Vector3(0.014, -0.038, -0.006), Vector3(-0.004, -0.044, 0.012)] if lod == NEAR else [Vector3(0, 0.044, 0.01), Vector3(0.036, 0.018, -0.02), Vector3(0, -0.044, 0.01)]
			rim = rim.map(func(q: Vector3) -> Vector3: return c + side(q, s))
			var pit := c + Vector3(0.008 * s, 0.0, -0.002)
			var back := c + Vector3(-0.012 * s, 0.0, -0.036)
			for i in rim.size() - 1:
				tri([rim[i], rim[i + 1], pit], Vector3(s * 0.3, 0, 1), SKIN, [w, w, w], 0.3, [1.0, 1.0, 0.74])
				tri([rim[i], rim[i + 1], back], Vector3(s * 0.4, 0, -1), SKIN, [w, w, w], 0.3, [0.95, 0.95, 0.8])
	if lod == NEAR: # nose
		var tip := Vector3(0, 0.602, 0.217)
		var root := Vector3(0, 0.640, 0.198)
		for s: float in [-1.0, 1.0]:
			tri([root, tip, Vector3(0.017 * s, 0.594, 0.190)], Vector3(s, 0.2, 0.5), SKIN, [w, w, w], 0.4, [1.0, 1.05, 0.93])
			tri([Vector3(0, 0.590, 0.192), tip, Vector3(0.017 * s, 0.594, 0.190)], Vector3(0.2 * s, -1, 0.3), SKIN, [w, w, w], 0.4, [0.78, 0.9, 0.8])
	return mesh()

## Swept back, with a few locks over the brow. The first of the hair styles.
func hair_swept(level: int) -> ArrayMesh:
	start(level)
	var n: int = pick(18, 10, 6)
	var w := fixed(HEAD)
	var low := func(t: float) -> float: # the hair line around the head: high in front, down to the neck behind
		var f := cos(t)
		return lerpf(0.545, 0.650, smoothstep(-0.6, 0.0, f)) if f < 0.0 else lerpf(0.650, 0.795, smoothstep(0.0, 0.95, f))
	var rows: Array = pick([0.0, 0.14, 0.34, 0.6, 0.84], [0.0, 0.3, 0.75], [0.0, 0.6])
	var rings := []
	for k in rows.size():
		var pts := []
		for i in n:
			var t := TAU * (i + 0.5) / n
			var y := lerpf(low.call(t), 0.945, rows[k])
			var r := _head_at(y)
			var puff: float = pick(1.085, 1.13, 1.20) if k > 0 else pick(1.065, 1.10, 1.14)
			if lod == NEAR and k > 0 and i % 2 == 0: # combed strands
				puff += 0.022
			pts.append(Vector3(sin(t) * r.x * puff, y + (0.022 if k > 0 else 0.0) * rows[k], r.z + cos(t) * r.y * puff - 0.004))
		rings.append({"p": pts, "w": w, "s": lerpf(0.80, 1.08, sqrt(rows[k])), "k": HAIR})
	loft(rings, 0.55)
	cap(rings[-1], Vector3(0, 0.968, -0.02), Vector3.UP, 0.6)
	# Its lower edge, so that it is thick
	if lod == NEAR:
		var under: Dictionary = rings[0].duplicate(true)
		under.p = under.p.map(func(q: Vector3) -> Vector3: return Vector3(q.x * 0.93, q.y + 0.004, q.z * 0.93))
		under.s = 0.55
		for i in n:
			var j := (i + 1) % n
			var c := [under.p[i], under.p[j], rings[0].p[j], rings[0].p[i]]
			for t: Array in [[0, 1, 2], [0, 2, 3]]:
				tri(t.map(func(x: int) -> Vector3: return c[x]), Vector3.DOWN + c[0] * Vector3(0.4, 0, 0.4), HAIR, [w, w, w], 0.2, [0.55, 0.55, 0.65])
	if lod < FAR: # locks at the brow, before the ears and in the neck
		var locks := [[-0.10, 0.835, 0.075, Vector3(-0.03, -0.105, 0.0)], [-0.02, 0.850, 0.080, Vector3(0.055, -0.090, 0.004)], [0.085, 0.840, 0.070, Vector3(0.050, -0.085, -0.004)]]
		for l: Array in locks:
			_lock(l[0], l[1], l[2], l[3])
		for s: float in [-1.0, 1.0]:
			var a := Vector3(0.214 * s, 0.735, 0.060)
			var b := Vector3(0.222 * s, 0.735, 0.0)
			var tip := Vector3(0.206 * s, 0.590, 0.052)
			tri([a, b, tip], Vector3(s, 0, 0.3), HAIR, [w, w, w], 0.0, [1.0, 1.0, 0.8])
			tri([a, a + Vector3(-0.02 * s, 0, 0.01), tip], Vector3(0, 0, 1), HAIR, [w, w, w], 0.0, [0.9, 0.8, 0.7])
	return mesh()

func _lock(x: float, y: float, wide: float, to: Vector3) -> void:
	var w := fixed(HEAD)
	var at := func(px: float, py: float, off: float) -> Vector3:
		var r := _head_at(py)
		return Vector3(px, py, r.z + r.y * sqrt(maxf(0.05, 1.0 - pow(px / r.x, 2.0))) + off)
	var a: Vector3 = at.call(x - wide / 2.0, y, 0.014)
	var b: Vector3 = at.call(x + wide / 2.0, y, 0.014)
	var m: Vector3 = at.call(x + to.x * 0.45, y + to.y * 0.4, 0.034)
	var tip: Vector3 = at.call(x + to.x, y + to.y, 0.010)
	for t: Array in [[a, m, tip, 1.0], [m, b, tip, 0.86], [a, b, m, 1.08]]:
		tri([t[0], t[1], t[2]], Vector3(0, 0.1, 1), HAIR, [w, w, w], 0.1, [t[3], t[3], t[3] * 0.92])

func _head_at(y: float) -> Vector3: ## half width, half depth, middle
	for i in HEAD_ROWS.size() - 1:
		var a: Array = HEAD_ROWS[i]
		var b: Array = HEAD_ROWS[i + 1]
		if y <= b[0]:
			var t := clampf((y - a[0]) / (b[0] - a[0]), 0.0, 1.0)
			return Vector3(lerpf(a[1], b[1], t), lerpf(a[2], b[2], t), lerpf(a[3], b[3], t))
	var top := clampf((0.945 - y) / 0.02, 0.35, 1.0)
	return Vector3(0.085 * top, 0.084 * top, -0.010)
