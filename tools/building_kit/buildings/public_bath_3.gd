extends BathParts
## Public Bath, tier 3: a teal and gold dome, a curved arcade, and warm water that falls from pool to pool past a stone dragon.

const F1 := 1.6                          # front terrace
const F2 := 4.0                          # upper floor
const POOL := Vector2(1.6, 2.0)          # middle of the great pool; stairs, upper edge and arcade curve around it
const ROT := Vector2(-3.9, -2.9)         # the domed hall
const TERR := Vector2(1.2, 1.2)          # middle of the round front
const EDGE := 4.55                       # where the upper floor ends, measured from POOL
const WATER := Color(0.92, 1.0, 1.0)

var fine := true


func layout() -> void:
	fine = lod == 0
	if lod == 2:
		_far()
		return
	_ground_floor()
	_upper_floor()
	_pools()
	_stairs()
	_domed_hall()
	_arcade()
	_pavilion()
	_pergola()
	_front()
	if fine:
		_dragon()


func _ground_floor() -> void:
	var n := 12 if fine else 6
	var line := PackedVector2Array([Vector2(-7.7, -7.7), Vector2(7.7, -7.7), Vector2(7.7, 1.2), Vector2(7.2, 1.2)])
	line.append_array(arc_points(TERR, 6.0, 0, 90, n).slice(1))
	line.append_array([Vector2(-0.9, 7.2), Vector2(-0.9, 5.9), Vector2(-4.3, 5.9), Vector2(-4.3, 6.3), Vector2(-7.7, 6.3)])
	prism("", "paving", "", line, DEEP, F1, Color(1.0, 0.95, 0.9), IVORY)
	# Outer walls: marble with a base and a ledge
	for i in line.size():
		var p := line[i]
		var q := line[(i + 1) % line.size()]
		var f := frame(p, q, (p + q) / 2.0 - (q - p).orthogonal())
		var share := clampf(f.len / 5.0, 0.2, 1.0)
		var from := fmod(i * share, maxf(0.001, 1.0 - share)) if share < 1.0 else 0.0
		b(part_of(MARBLE, from, from + share), [P(f, 0, DEEP, 0), P(f, f.len, DEEP, 0), P(f, f.len, F1, 0), P(f, 0, F1, 0)], f.n, false, true)
		if fine:
			poly("", "plain", [P(f, 0, F1 - 0.22, 0.1), P(f, f.len, F1 - 0.22, 0.1), P(f, f.len, F1 + 0.02, 0.1), P(f, 0, F1 + 0.02, 0.1)], f.n, IVORY_L)
			poly("", "plain", [P(f, 0, F1 + 0.02, 0.1), P(f, f.len, F1 + 0.02, 0.1), P(f, f.len, F1 + 0.02, -0.2), P(f, 0, F1 + 0.02, -0.2)], Vector3.UP, IVORY_L)
	# Entrance steps
	for i in (4 if fine else 2):
		var k := 4.0 if fine else 2.0
		var z := 5.9 + 1.7 * i / k
		var y := F1 * (1.0 - (i + 1) / (k + 1.0))
		block("plain", -4.0, -1.2, y - F1 / (k + 1.0) - 0.1, y, 5.9, z + 1.7 / k, IVORY.darkened(0.1), IVORY_L)
	for x: float in [-4.15, -1.05]:
		hexa("", "plain", [Vector3(x - 0.2, DEEP, 5.9), Vector3(x + 0.2, DEEP, 5.9), Vector3(x + 0.2, DEEP, 7.75), Vector3(x - 0.2, DEEP, 7.75), Vector3(x - 0.2, F1 + 0.55, 5.9), Vector3(x + 0.2, F1 + 0.55, 5.9), Vector3(x + 0.2, 0.6, 7.75), Vector3(x - 0.2, 0.6, 7.75)], IVORY)
		pedestal(Vector3(x, 0, 7.4), 1.3, 0.32)
		if fine:
			pedestal(Vector3(x, F1, 5.9), 1.0, 0.27)
			flower_urn(Vector3(x, 1.3, 7.4), Color("9a78c8") if x > -2 else Color("cf4c4c"))
			flower_urn(Vector3(x, F1 + 1.0, 5.9), Color("cf4c4c") if x > -2 else Color("d8709a"))


func _upper_floor() -> void:
	var n := 14 if fine else 7
	var edge := arc_points(POOL, EDGE, 188, 318, n)
	var line := edge.duplicate()
	line.append_array([Vector2(5.0, -3.5), Vector2(7.7, -3.5), Vector2(7.7, -7.7), Vector2(-7.7, -7.7), Vector2(-7.7, 1.9), Vector2(-4.9, 1.9)])
	prism("", "paving", "", line, F1, F2, Color(1.0, 0.95, 0.9), IVORY)
	for i in line.size():
		var p := line[i]
		var q := line[(i + 1) % line.size()]
		var f := frame(p, q, (p + q) / 2.0 + (q - p).orthogonal())
		var share := clampf(f.len / 5.0, 0.15, 1.0)
		var from := fmod(i * share, maxf(0.001, 1.0 - share)) if share < 1.0 else 0.0
		b(part_of(MARBLE, from, from + share), [P(f, 0, F1, 0), P(f, f.len, F1, 0), P(f, f.len, F2, 0), P(f, 0, F2, 0)], f.n, false, true)
		if i < n:     # ledge over the pools
			poly("", "plain", [P(f, 0, F2 - 0.18, 0.12), P(f, f.len, F2 - 0.18, 0.12), P(f, f.len, F2 + 0.16, 0.12), P(f, 0, F2 + 0.16, 0.12)], f.n, IVORY_L)
			poly("", "plain", [P(f, 0, F2 + 0.16, 0.12), P(f, f.len, F2 + 0.16, 0.12), P(f, f.len, F2 + 0.16, -0.25), P(f, 0, F2 + 0.16, -0.25)], Vector3.UP, IVORY_L)
			if fine:
				poly("", "plain", [P(f, 0, F2, -0.25), P(f, f.len, F2, -0.25), P(f, f.len, F2 + 0.16, -0.25), P(f, 0, F2 + 0.16, -0.25)], -f.n, IVORY)
	# Railing and green along the back
	var back := [Vector3(7.5, F2, -3.7), Vector3(7.5, F2, -7.5), Vector3(-7.5, F2, -7.5), Vector3(-7.5, F2, 1.1)]
	for i in 3:
		var p: Vector3 = back[i]
		var q: Vector3 = back[i + 1]
		rail_between(p, q)
		for u: float in ([0.0, 0.33, 0.66] if fine and i > 0 else [0.0]):
			pedestal(p.lerp(q, u), 1.05, 0.24)
	pedestal(back[3], 1.05, 0.24)
	for p: Vector3 in ([Vector3(6.6, F2 - 0.15, -6.4), Vector3(-6.7, F2 - 0.15, -6.6), Vector3(-6.8, F2 - 0.15, 0.2)] if fine else [Vector3(6.6, F2 - 0.15, -6.4), Vector3(-6.7, F2 - 0.15, -6.6)]):
		cypress(p, 2.6)
	if not fine:
		return
	for p: Vector3 in [Vector3(7.0, F2, -4.4), Vector3(-5.6, F2, -6.9)]:
		pole(p, p + Vector3(0, 0.55, 0), 0.42, 0.5, 6, Color("5f8a45"))
		pole(p + Vector3(0, 0.55, 0), p + Vector3(0, 0.95, 0), 0.5, 0.15, 6, Color("d8709a").lerp(Color("5f8a45"), 0.45), true)
	for a in [302.0, 262.0]:     # flowers over the ledge
		var p := polar(POOL, EDGE - 0.2, a, F2 + 0.3)
		var t := Vector3(-sin(deg_to_rad(a)), 0, cos(deg_to_rad(a)))
		var out := Vector3(-cos(deg_to_rad(a)), 0, -sin(deg_to_rad(a)))
		b(FLOWERS, [p + t * 0.95 - Vector3(0, 1.5, 0), p - t * 0.95 - Vector3(0, 1.5, 0), p - t * 0.95, p + t * 0.95], out)
		pole(p - out * 0.1 - t * 0.7, p - out * 0.1 + t * 0.7, 0.24, 0.24, 5, Color("5f8a45"))


## Round pool: outer wall with a mosaic band, a stone rim, water. from..to: the part of the circle that has a wall.
func _pool(c: Vector2, r: float, foot: float, top: float, a0: float, a1: float, n: int) -> void:
	if top - foot > 0.7:
		curve(c, r + 0.3, foot, top - 0.25, a0, a1, n, Color.WHITE, MOSAIC, 2)
	else:
		curve(c, r + 0.34, foot, top - 0.1, a0, a1, n, IVORY)
	curve(c, r + 0.42, top - 0.25, top, a0, a1, n, IVORY_L)
	flat_ring(c, r, r + 0.42, top, a0, a1, n, IVORY_L)
	if fine:
		curve(c, r, top - 0.25, top, a0, a1, n, Color("9fc7c0"), Rect2(), 1, true)
	flat_ring(c, 0, r + 0.02, top - 0.16, 0, 360, n, WATER, "water")


func _pools() -> void:
	var n := 20 if fine else 10
	flat_ring(POOL, 3.9, 4.3, F1 + 0.02, 0, 360, n, Color("6fa9a6"))
	_pool(POOL, 3.5, F1, F1 + 0.42, 0, 360, n)
	var mid := Vector2(0.9, 0.1)
	var top := Vector2(-0.1, -1.5)
	n = 14 if fine else 7
	_pool(mid, 2.1, F1 + 0.3, 3.05, 0, 360, n)
	_pool(top, 1.75, 2.9, 4.55, 0, 360, n)
	# Water over the rims, turned to the front right
	for w: Array in [[top, 1.75, 4.42, 2.92, 48.0, 0.62], [mid, 2.1, 2.92, 1.88, 98.0, 0.5], [mid, 2.1, 2.92, 1.88, 40.0, 0.72], [mid, 2.1, 2.92, 1.88, -8.0, 0.34]]:
		var a: float = w[4]
		var out := polar(Vector2.ZERO, 1.0, a)
		var t: Vector3 = Vector3(-out.z, 0, out.x) * w[5]
		var e := polar(w[0], w[1], a)
		var y0: float = w[2]
		var y1: float = w[3]
		var line := [e - out * 0.15 + Vector3(0, y0 + 0.16, 0), e + out * 0.5 + Vector3(0, y0 + 0.14, 0), e + out * 0.66 + Vector3(0, lerpf(y0, y1, 0.45), 0), e + out * 0.72 + Vector3(0, y1, 0)]
		falls(line if fine else [line[0], line[1], line[3]], t, out)
		if fine:     # foam
			var c := e + out * 0.8 + Vector3(0, y1 + 0.02, 0)
			quad("decals2", RIPPLE, [c - t * 1.3 - out * 0.55, c + t * 1.3 - out * 0.55, c + t * 1.3 + out * 0.6, c - t * 1.3 + out * 0.6], Vector3.UP)
	# The stream: out of the great pool, under a bridge, over the wall into a basin
	var a := 24.0
	var out := polar(Vector2.ZERO, 1.0, a)
	var t := Vector3(-out.z, 0, out.x)
	var s := polar(POOL, 3.6, a, F1 + 0.04)
	var e := polar(TERR, 6.15, 22, F1 + 0.04)
	poly("", "water", [s - t * 0.5, s + t * 0.5, e + t * 0.5, e - t * 0.5], Vector3.UP, WATER)
	for k: float in [-0.62, 0.62]:
		ridge(s + t * k - Vector3(0, 0.05, 0), e + t * k - Vector3(0, 0.05, 0), 0.14, 0.3, "plain", IVORY_L)
	falls([e - out * 0.1 + Vector3(0, 0.06, 0), e + out * 0.2, e + out * 0.3 + Vector3(0, -1.15, 0)], t * 0.5, out)
	var basin := Vector2(7.0, 4.25)
	block("plain", basin.x - 0.85, basin.x + 0.85, DEEP, 0.55, basin.y - 0.85, basin.y + 0.95, IVORY, IVORY_L)
	poly("", "water", [Vector3(basin.x - 0.62, 0.57, basin.y + 0.7), Vector3(basin.x + 0.62, 0.57, basin.y + 0.7), Vector3(basin.x + 0.62, 0.57, basin.y - 0.62), Vector3(basin.x - 0.62, 0.57, basin.y - 0.62)], Vector3.UP, WATER)
	# Bridge
	var mid_b := (s + e) / 2.0 + Vector3(0, 0.05, 0)
	var k := 4 if fine else 2
	for i in k:
		var u0 := lerpf(-1.25, 1.25, float(i) / k)
		var u1 := lerpf(-1.25, 1.25, float(i + 1) / k)
		var p := mid_b + t * u0 + Vector3(0, 0.6 * (1.0 - pow(u0 / 1.25, 2.0)), 0)
		var q := mid_b + t * u1 + Vector3(0, 0.6 * (1.0 - pow(u1 / 1.25, 2.0)), 0)
		poly("", "wood", [p - out * 0.5, q - out * 0.5, q + out * 0.5, p + out * 0.5], Vector3.UP, Color.WHITE)
		for side: float in [-0.5, 0.5]:
			poly("", "plain", [p + out * side, q + out * side, q + out * side - Vector3(0, 0.2, 0), p + out * side - Vector3(0, 0.2, 0)], out * side, LOG)
			if fine:
				pole(p + out * side + Vector3(0, 0.55, 0), q + out * side + Vector3(0, 0.55, 0), 0.06, 0.06, 3, LOG)
				pole(p + out * side, p + out * side + Vector3(0, 0.62, 0), 0.06, 0.06, 3, LOG_D)


func _stairs() -> void:
	# A curved flight from the front terrace to the upper floor
	var k := 9 if fine else 4
	for i in k:
		var a0 := lerpf(133, 187, float(i) / k)
		var a1 := lerpf(133, 187, float(i + 1) / k)
		var y := lerpf(F1, F2, float(i + 1) / (k + 1.0))
		var h := (F2 - F1) / (k + 1.0)
		poly("", "plain", [polar(POOL, EDGE, a0, y), polar(POOL, EDGE, a1, y), polar(POOL, 6.3, a1, y), polar(POOL, 6.3, a0, y)], Vector3.UP, IVORY_L)
		var back := polar(Vector2.ZERO, 1.0, a0 - 90.0)
		poly("", "plain", [polar(POOL, EDGE, a0, y - h), polar(POOL, 6.3, a0, y - h), polar(POOL, 6.3, a0, y), polar(POOL, EDGE, a0, y)], back, IVORY.darkened(0.12))
	# Side walls with balustrades
	var m := 5 if fine else 3
	for side: float in [EDGE, 6.3]:
		for i in m:
			var a0 := lerpf(133, 187, float(i) / m)
			var a1 := lerpf(133, 187, float(i + 1) / m)
			var y0 := lerpf(F1, F2, float(i) / m)
			var y1 := lerpf(F1, F2, float(i + 1) / m)
			var p := polar(POOL, side, a0, y0 + 0.28)
			var q := polar(POOL, side, a1, y1 + 0.28)
			var out := polar(Vector2.ZERO, 1.0, (a0 + a1) / 2.0) * (1.0 if side > 5.0 else -1.0)
			b(part_of(MARBLE, 0.2 * i, 0.2 * i + 0.2), [Vector3(p.x, F1 - 0.1, p.z), Vector3(q.x, F1 - 0.1, q.z), q, p], out, false, true)
			poly("", "plain", [Vector3(p.x, y0 - 0.1, p.z), Vector3(q.x, y1 - 0.1, q.z), q, p], -out, IVORY)
			rail_between(p, q, 0.75)
		for a: float in [133.0, 187.0]:
			var y := F1 if a < 150.0 else F2
			var at := polar(POOL, side, a, y)
			pedestal(at, 1.2, 0.26)
			if fine:
				flower_urn(at + Vector3(0, 1.2, 0), Color("cf4c4c") if side < 5.0 else Color("9a78c8"))


func _domed_hall() -> void:
	var c := ROT
	var n := 16 if fine else 8
	curve(c, 3.25, F2, F2 + 0.3, 0, 360, n, IVORY)
	flat_ring(c, 0, 3.25, F2 + 0.3, 0, 360, n, Color(1.0, 0.96, 0.92), "paving")
	# Round bath in the middle
	flat_ring(c, 1.45, 1.8, F2 + 0.45, 0, 360, n, Color("7fb3ae"))
	curve(c, 1.8, F2 + 0.3, F2 + 0.45, 0, 360, n, IVORY_L)
	flat_ring(c, 0, 1.47, F2 + 0.38, 0, 360, n, WATER, "water")
	var y := 7.75
	for i in 8:
		marble_column(polar(c, 2.75, 22.5 + 45.0 * i, F2 + 0.3), y - F2 - 0.3, 0.27)
	if fine:     # railing at the back, between the columns
		for i in [3, 4, 5, 6]:
			rail_between(polar(c, 2.75, 22.5 + 45.0 * i, F2 + 0.3), polar(c, 2.75, 67.5 + 45.0 * i, F2 + 0.3), 0.8)
	curve(c, 3.1, y, y + 0.85, 0, 360, n, Color.WHITE, FRIEZE, 4)
	curve(c, 2.5, y, y + 0.85, 0, 360, n, IVORY.darkened(0.15), Rect2(), 1, true)
	curve(c, 3.1, y + 0.85, y + 1.0, 0, 360, n, IVORY_L, Rect2(), 1, false, 3.4)
	curve(c, 3.4, y + 1.0, y + 1.2, 0, 360, n, IVORY_L)
	flat_ring(c, 2.9, 3.4, y + 1.2, 0, 360, n, IVORY_L)
	# Dome: scales between gold ribs
	var rows := 5 if fine else 3
	var base := y + 1.2
	for j in rows:
		var t0 := PI / 2.0 * j / rows * 0.94
		var t1 := PI / 2.0 * (j + 1) / rows * 0.94
		for i in n:
			var a := 360.0 * i / n
			var z := 360.0 * (i + 1) / n
			var p := [polar(c, 3.0 * cos(t0), a, base + 3.1 * sin(t0)), polar(c, 3.0 * cos(t0), z, base + 3.1 * sin(t0)), polar(c, 3.0 * cos(t1), z, base + 3.1 * sin(t1)), polar(c, 3.0 * cos(t1), a, base + 3.1 * sin(t1))]
			var cell := Rect2(DOME.position.x, DOME.position.y + DOME.size.y * (1.0 - float(j + 1) / rows), DOME.size.x, DOME.size.y / rows)
			var half := part_of(cell, 0.5 * (i % 2), 0.5 * (i % 2) + 0.5)     # a rib at every second edge
			b(half, p, (p[0] + p[1] + p[2] + p[3]) / 4.0 - Vector3(c.x, base - 0.5, c.y), false, true)
	var top := Vector3(c.x, base + 3.0, c.y)
	pole(top, top + Vector3(0, 0.3, 0), 0.75, 0.55, 8 if fine else 5, GOLD)
	pole(top + Vector3(0, 0.3, 0), top + Vector3(0, 0.75, 0), 0.5, 0.12, 8 if fine else 4, GOLD.lightened(0.12))
	pole(top + Vector3(0, 0.7, 0), top + Vector3(0, 1.1, 0), 0.09, 0.09, 4, GOLD_D)
	var s := top + Vector3(0, 1.75, 0)
	for u in [Vector3(0.7071, 0, -0.7071), Vector3(0.7071, 0, 0.7071)]:
		b(SUN, [s - u * 0.75 - Vector3(0, 0.75, 0), s + u * 0.75 - Vector3(0, 0.75, 0), s + u * 0.75 + Vector3(0, 0.75, 0), s - u * 0.75 + Vector3(0, 0.75, 0)], u.cross(Vector3.UP), true)


## Teal roof with gold edges over a strip: outer and inner eave points, ridge points.
func _teal(e0: Vector3, e1: Vector3, r1: Vector3, r0: Vector3, out: Vector3) -> void:
	var l := e0.distance_to(e1) / 3.04
	var h := e0.distance_to(r0) / 3.12
	poly("", "teal", [e0, e1, r1, r0], out, Color.WHITE, [Vector2(0, h), Vector2(l, h), Vector2(l, 0), Vector2(0, 0)])


func _arcade() -> void:
	var a0 := 254.0
	var a1 := 311.0
	var bays := 5
	var r_in := 6.7
	var r_out := 9.0
	var y := F2 + 0.35
	var spring := 6.1
	var eave := 7.5
	var ridge := 9.0
	var c := POOL
	var n := bays * (2 if fine else 1)
	# Raised floor
	curve(c, r_in - 0.35, F2, y, a0 - 4, a1, n, Color.WHITE, MOSAIC, 2, true)
	flat_ring(c, r_in - 0.35, r_out, y, a0 - 4, a1, n, Color(1.0, 0.95, 0.9), "paving")
	# Back wall
	curve(c, r_out - 0.05, F2, eave, a0 - 6, a1, bays, Color.WHITE, MARBLE, 3)
	curve(c, r_out - 0.25, y, eave, a0 - 6, a1, bays, Color(0.94, 0.9, 0.86), MARBLE, 3, true)
	for i in bays:
		var p := polar(c, r_in, lerpf(a0, a1, float(i) / bays))
		var q := polar(c, r_in, lerpf(a0, a1, float(i + 1) / bays))
		var f := frame(Vector2(p.x, p.z), Vector2(q.x, q.z), c + (Vector2(p.x, p.z) - c) * 2.0)
		var mid: float = f.len / 2.0
		var half: float = mid - 0.22
		_arch_front(f, half, spring, eave - 0.45)
		b(part_of(FRIEZE, 0.0, 0.5), [P(f, 0, eave - 0.45, 0.06), P(f, f.len, eave - 0.45, 0.06), P(f, f.len, eave, 0.06), P(f, 0, eave, 0.06)], f.n, false, true)
		# Back of the arcade: windows, and the hearth in the second bay
		var pb := polar(c, r_out - 0.3, lerpf(a0, a1, float(i) / bays))
		var qb := polar(c, r_out - 0.3, lerpf(a0, a1, float(i + 1) / bays))
		var g := frame(Vector2(pb.x, pb.z), Vector2(qb.x, qb.z), c + (Vector2(pb.x, pb.z) - c) * 2.0)
		if i == 1:
			on_bath(HEARTH, g, g.len / 2 - 0.85, g.len / 2 + 0.85, y, y + 1.2, 0.12)
		else:
			on_bath(LATTICE_WINDOW, g, g.len / 2 - 0.42, g.len / 2 + 0.42, y + 0.9, y + 2.3, 0.04)
		var h := frame(Vector2(pb.x, pb.z), Vector2(qb.x, qb.z), c)
		on_bath(LATTICE_WINDOW, h, h.len / 2 - 0.42, h.len / 2 + 0.42, y + 0.9, y + 2.3, 0.3)
		if fine:     # curtains, by turns red and teal
			var left := i % 2 == 0
			var u0: float = 0.2 if left else f.len - 0.2
			var u1: float = u0 + (0.75 if left else -0.75)
			b(CURTAIN_TEAL if i == 2 or i == 4 else CURTAIN_RED, [P(f, u0, y, -0.12), P(f, u1, y, -0.12), P(f, u1, 6.6, -0.12), P(f, u0, 6.6, -0.12)], f.n, true)
	for i in bays + 1:
		marble_column(polar(c, r_in, lerpf(a0, a1, float(i) / bays), y), spring - y, 0.2)
	# Roof
	var r_mid := (r_in + r_out) / 2.0
	for i in n:
		var u := lerpf(a0 - 7, a1 + 1.5, float(i) / n)
		var v := lerpf(a0 - 7, a1 + 1.5, float(i + 1) / n)
		var out := polar(Vector2.ZERO, 1.0, (u + v) / 2.0)
		_teal(polar(c, r_in - 0.4, u, eave - 0.05), polar(c, r_in - 0.4, v, eave - 0.05), polar(c, r_mid, v, ridge), polar(c, r_mid, u, ridge), -out + Vector3.UP)
		_teal(polar(c, r_out + 0.12, u, eave - 0.05), polar(c, r_out + 0.12, v, eave - 0.05), polar(c, r_mid, v, ridge), polar(c, r_mid, u, ridge), out + Vector3.UP)
		pole(polar(c, r_mid, u, ridge + 0.05), polar(c, r_mid, v, ridge + 0.05), 0.15, 0.15, 4 if fine else 3, GOLD)
		if fine:
			poly("", "plain", [polar(c, r_in - 0.4, u, eave - 0.2), polar(c, r_in - 0.4, v, eave - 0.2), polar(c, r_in - 0.4, v, eave - 0.02), polar(c, r_in - 0.4, u, eave - 0.02)], -out, GOLD_D)
	# Right end: pediment over a side arch
	var pe := polar(c, r_in, a1)
	var qe := polar(c, r_out - 0.05, a1)
	var fe := frame(Vector2(pe.x, pe.z), Vector2(qe.x, qe.z), Vector2(0, -6))
	_arch_front(fe, fe.len / 2 - 0.3, spring, eave)
	if fine:
		b(CURTAIN_TEAL, [P(fe, 0.25, y, -0.1), P(fe, 1.1, y, -0.1), P(fe, 1.1, 6.6, -0.1), P(fe, 0.25, 6.6, -0.1)], fe.n, true)
		rail_between(P(fe, 0.2, y, 0), P(fe, fe.len - 0.1, y, 0), 0.8)
	_pediment(polar(c, r_in - 0.35, a1 + 0.5, eave), polar(c, r_out + 0.08, a1 + 0.5, eave), polar(c, r_mid, a1 + 0.5, ridge), fe.n)
	marble_column(polar(c, r_out - 0.25, a1, y), spring - y, 0.2)
	# Chimney of the furnace
	var ch := polar(c, r_out - 0.55, 279)
	for f in room(ch.x - 0.55, ch.x + 0.55, ch.z - 0.55, ch.z + 0.55):
		b(part_of(MARBLE, 0, 0.3), [P(f, 0, 7.6, 0), P(f, 1.1, 7.6, 0), P(f, 1.1, 10.8, 0), P(f, 0, 10.8, 0)], f.n, false, true, Color(0.95, 0.88, 0.84))
	block("plain", ch.x - 0.7, ch.x + 0.7, 10.6, 11.0, ch.z - 0.7, ch.z + 0.7, IVORY_L, DARK)
	if not fine:
		return
	pole(polar(c, 5.6, 283, F2), polar(c, 5.6, 283, F2 + 0.45), 0.1, 0.12, 4, GOLD_D)     # brazier
	pole(polar(c, 5.6, 283, F2 + 0.4), polar(c, 5.6, 283, F2 + 0.75), 0.2, 0.42, 7, GOLD_D)
	flame(polar(c, 5.6, 283, F2 + 0.7), 0.3)
	var bench := polar(c, 5.5, 297, F2)
	block("plain", bench.x - 0.75, bench.x + 0.75, F2 + 0.3, F2 + 0.5, bench.z - 0.3, bench.z + 0.3, IVORY, IVORY_L)
	for s: float in [-0.5, 0.5]:
		block("plain", bench.x + s - 0.12, bench.x + s + 0.12, F2, F2 + 0.3, bench.z - 0.22, bench.z + 0.22, IVORY.darkened(0.1), IVORY)


func on_bath(cell: Rect2, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d: float) -> void:
	b(cell, [P(f, u0, y0, d), P(f, u1, y0, d), P(f, u1, y1, d), P(f, u0, y1, d)], f.n)


## Wall over a round arch, both sides, with a gold keystone.
func _arch_front(f: Dictionary, half: float, spring: float, top: float) -> void:
	var mid: float = f.len / 2.0
	var k := 6 if fine else 3
	var rise := minf(half, top - spring - 0.12)
	for i in k:
		var p := Vector2(mid - cos(PI * i / k) * half, spring + sin(PI * i / k) * rise)
		var q := Vector2(mid - cos(PI * (i + 1) / k) * half, spring + sin(PI * (i + 1) / k) * rise)
		for s: float in [1.0, -1.0]:
			var d := 0.05 * s
			poly("", "plain", [P(f, p.x, p.y, d), P(f, q.x, q.y, d), P(f, q.x, top, d), P(f, p.x, top, d)], f.n * s, IVORY_L if s > 0 else IVORY)
	for s: float in [1.0, -1.0]:
		for e: Array in [[0.0, mid - half], [mid + half, f.len]]:
			poly("", "plain", [P(f, e[0], spring, 0.05 * s), P(f, e[1], spring, 0.05 * s), P(f, e[1], top, 0.05 * s), P(f, e[0], top, 0.05 * s)], f.n * s, IVORY_L if s > 0 else IVORY)
	if fine:
		poly("", "plain", [P(f, mid - 0.1, spring + rise - 0.05, 0.1), P(f, mid + 0.1, spring + rise - 0.05, 0.1), P(f, mid + 0.15, top + 0.02, 0.1), P(f, mid - 0.15, top + 0.02, 0.1)], f.n, GOLD)


func _pediment(p: Vector3, q: Vector3, top: Vector3, out: Vector3) -> void:
	var g := Rect2(PEDIMENT.position + Vector2(2, 2), PEDIMENT.size - Vector2(4, 4))
	poly("", "bathsolid", [p, q, top], out, Color.WHITE, [Vector2(g.position.x, g.end.y) / 512, g.end / 512, Vector2(g.get_center().x, g.position.y) / 512])
	for e: Vector3 in [p, q]:     # gold edges that curl up at the eaves
		var tip := e + (e - top) * Vector3(0.12, 0, 0.12) + Vector3(0, 0.12, 0)
		pole(top + out * 0.06 + Vector3(0, 0.08, 0), e + out * 0.06, 0.13, 0.13, 4 if fine else 3, GOLD)
		if fine:
			pole(e + out * 0.06, tip + out * 0.06, 0.13, 0.04, 4, GOLD)
	pole(top + out * 0.06, top + out * 0.06 + Vector3(0, 0.62, 0), 0.2, 0.0, 4, GOLD)


func _pavilion() -> void:
	var x0 := -7.5
	var x1 := -4.95
	var z0 := 1.2
	var z1 := 6.0
	var eave := 7.4
	var ridge := 9.3
	var w := room(x0, x1, z0, z1)
	for i in 4:
		var f := w[i]
		b(part_of(MARBLE, 0, clampf(f.len / 5.0, 0.3, 1.0)), [P(f, 0, DEEP, 0), P(f, f.len, DEEP, 0), P(f, f.len, F2 - 0.1, 0), P(f, 0, F2 - 0.1, 0)], f.n, false, true)
		b(part_of(MARBLE, 0, clampf(f.len / 5.0, 0.3, 1.0)), [P(f, 0, F2 - 0.1, 0), P(f, f.len, F2 - 0.1, 0), P(f, f.len, eave - 0.5, 0), P(f, 0, eave - 0.5, 0)], f.n, false, true, Color(1.0, 0.98, 0.95))
		b(part_of(FRIEZE, 0, clampf(f.len / 5.0, 0.4, 1.0)), [P(f, 0, eave - 0.5, 0.06), P(f, f.len, eave - 0.5, 0.06), P(f, f.len, eave, 0.06), P(f, 0, eave, 0.06)], f.n, false, true)
		poly("", "plain", [P(f, -0.08, F2 - 0.2, 0.1), P(f, f.len + 0.08, F2 - 0.2, 0.1), P(f, f.len + 0.08, F2 + 0.08, 0.1), P(f, -0.08, F2 + 0.08, 0.1)], f.n, IVORY_L)
		if i != 0:
			for u: float in ([f.len * 0.3, f.len * 0.7] if f.len > 3 else [f.len * 0.5]):
				on_bath(LATTICE_WINDOW, f, u - 0.42, u + 0.42, 4.7, 6.2, 0.05)
	for x: float in [x0, x1]:
		for z: float in ([z0, z1] if fine else [z1]):
			block("plain", x - 0.2, x + 0.2, F2, eave - 0.95, z - 0.2, z + 0.2, ROSE, ROSE)
			pole(Vector3(x, eave - 1.0, z), Vector3(x, eave - 0.5, z), 0.24, 0.42, 4, GOLD)
	# Roof with a soft bend, like a drawn-out bell
	var mx := (x0 + x1) / 2.0
	for s: float in [-1.0, 1.0]:
		var pts := [Vector2(1.66, eave - 0.05), Vector2(0.75, eave + 0.85), Vector2(0.0, ridge)] if fine else [Vector2(1.66, eave - 0.05), Vector2(0.0, ridge)]
		for i in pts.size() - 1:
			var p: Vector2 = pts[i]
			var q: Vector2 = pts[i + 1]
			var a := z1 + 0.25 if s > 0 else z0 - 0.35
			var z := z0 - 0.35 if s > 0 else z1 + 0.25
			_teal(Vector3(mx + p.x * s, p.y, a), Vector3(mx + p.x * s, p.y, z), Vector3(mx + q.x * s, q.y, z), Vector3(mx + q.x * s, q.y, a), Vector3(s, 1, 0))
	pole(Vector3(mx, ridge + 0.05, z0 - 0.35), Vector3(mx, ridge + 0.05, z1 + 0.25), 0.16, 0.16, 4, GOLD)
	_pediment(Vector3(mx - 1.5, eave, z1 + 0.2), Vector3(mx + 1.5, eave, z1 + 0.2), Vector3(mx, ridge, z1 + 0.2), Vector3(0, 0, 1))
	_pediment(Vector3(mx + 1.5, eave, z0 - 0.3), Vector3(mx - 1.5, eave, z0 - 0.3), Vector3(mx, ridge, z0 - 0.3), Vector3(0, 0, -1))
	# Door and balcony
	on_bath(FINE_DOOR, w[0], w[0].len / 2 - 0.72, w[0].len / 2 + 0.72, F2 + 0.2, 6.55, 0.06)
	block("plain", mx - 1.0, mx + 1.0, F2 - 0.1, F2 + 0.18, z1, z1 + 0.85, IVORY, IVORY_L)
	var bz := z1 + 0.78
	rail_between(Vector3(mx - 0.95, F2 + 0.18, bz), Vector3(mx + 0.95, F2 + 0.18, bz), 0.75)
	if fine:
		for s: float in [-0.95, 0.95]:
			rail_between(Vector3(mx + s, F2 + 0.18, z1), Vector3(mx + s, F2 + 0.18, bz), 0.75)
			pole(Vector3(mx + s * 0.6, F2 - 0.9, z1), Vector3(mx + s * 0.6, F2 - 0.1, z1 + 0.6), 0.12, 0.16, 4, IVORY.darkened(0.1))
	# Wall fountain below it
	var c := Vector2(mx, z1 + 0.62)
	curve(c, 1.05, DEEP, 0.75, 0, 360, 10 if fine else 6, IVORY)
	flat_ring(c, 0.8, 1.05, 0.75, 0, 360, 10 if fine else 6, IVORY_L)
	flat_ring(c, 0, 0.82, 0.62, 0, 360, 10 if fine else 6, WATER, "water")
	if fine:
		pole(Vector3(mx, 2.15, z1), Vector3(mx, 2.05, z1 + 0.35), 0.26, 0.17, 5, GOLD, true)
		falls([Vector3(mx, 2.0, z1 + 0.35), Vector3(mx, 1.7, z1 + 0.55), Vector3(mx, 0.64, z1 + 0.62)], Vector3(0.14, 0, 0), Vector3(0, 0, 1))


func _pergola() -> void:
	var x0 := 5.35
	var x1 := 7.45
	var z0 := -3.1
	var z1 := 0.75
	var h := 3.0
	for x: float in [x0, x1]:
		for z: float in [z0, z1]:
			marble_column(Vector3(x, F1, z), h, 0.17)
		pole(Vector3(x, F1 + h + 0.12, z0 - 0.3), Vector3(x, F1 + h + 0.12, z1 + 0.35), 0.14, 0.14, 4, LOG, true)
	var k := 8 if fine else 4
	for i in k:
		var z := lerpf(z0 - 0.15, z1 + 0.2, float(i) / (k - 1))
		pole(Vector3(x0 - 0.45, F1 + h + 0.32, z), Vector3(7.88, F1 + h + 0.32, z), 0.11, 0.11, 4 if fine else 3, LOG.lightened(0.1))
	rail_between(Vector3(x1 + 0.1, F1, z0), Vector3(x1 + 0.1, F1, z1), 0.8)
	rail_between(Vector3(x0 + 0.6, F1, z1 + 0.25), Vector3(x1 + 0.1, F1, z1 + 0.25), 0.8)
	if not fine:
		return
	var y := F1 + h + 0.45
	for p: Array in [[7.0, 0.2, 0.75], [6.3, -0.4, 0.6], [7.2, -1.3, 0.6]]:     # climbing roses
		pole(Vector3(p[0], y - 0.05, p[1]), Vector3(p[0], y + 0.3, p[1]), p[2] * 0.85, p[2] * 0.4, 6, Color("5f8a45"), true)
	b(FLOWERS, [Vector3(7.75, y - 1.35, 1.0), Vector3(7.75, y - 1.35, -0.9), Vector3(7.75, y + 0.1, -0.9), Vector3(7.75, y + 0.1, 1.0)], Vector3.RIGHT, true)
	b(CURTAIN_RED, [Vector3(x0, F1, z1 - 0.05), Vector3(x0 + 0.75, F1, z1 - 0.05), Vector3(x0 + 0.75, F1 + h - 0.2, z1 - 0.05), Vector3(x0, F1 + h - 0.2, z1 - 0.05)], Vector3(0, 0, 1), true)
	b(CURTAIN_RED, [Vector3(x0, F1, z0), Vector3(x0, F1, z0 + 0.75), Vector3(x0, F1 + h - 0.2, z0 + 0.75), Vector3(x0, F1 + h - 0.2, z0)], Vector3.LEFT, true)
	for z: float in [-2.1, -0.6]:     # couches
		block("plain", 5.95, 7.2, F1 + 0.28, F1 + 0.46, z - 0.33, z + 0.33, LOG_D, Color("ecdcae"))
		hexa("", "plain", [Vector3(6.85, F1 + 0.46, z - 0.33), Vector3(7.2, F1 + 0.46, z - 0.33), Vector3(7.2, F1 + 0.46, z + 0.33), Vector3(6.85, F1 + 0.46, z + 0.33), Vector3(7.1, F1 + 0.95, z - 0.33), Vector3(7.25, F1 + 0.95, z - 0.33), Vector3(7.25, F1 + 0.95, z + 0.33), Vector3(7.1, F1 + 0.95, z + 0.33)], Color("ecdcae"))
		pole(Vector3(6.85, F1 + 0.6, z - 0.3), Vector3(6.85, F1 + 0.6, z + 0.3), 0.13, 0.13, 5, Color("3f8f8a"), true)
	amphora(Vector3(5.0, F1, -2.5), 1.0)
	amphora(Vector3(4.55, F1, -1.9), 0.8)


func _front() -> void:
	# Balustrade around the round front, open at the stream
	var spots := [90.0, 72.0, 54.0, 36.0]
	for i in 3:
		var m := 2 if fine else 1
		for j in m:
			rail_between(polar(TERR, 5.85, spots[i] - 18.0 * j / m, F1), polar(TERR, 5.85, spots[i] - 18.0 * (j + 1) / m, F1))
	for a: float in spots:
		pedestal(polar(TERR, 5.85, a, F1), 1.05, 0.27)
	rail_between(Vector3(-1.05, F1, 7.05), Vector3(1.2, F1, 7.05))
	rail_between(polar(TERR, 5.85, 8, F1), polar(TERR, 5.85, 0, F1))
	pedestal(polar(TERR, 5.85, 8, F1), 1.05, 0.27)
	for p: Vector3 in [Vector3(-5.2, 0, 7.35), Vector3(-7.35, 0, 7.35), Vector3(0.3, 0, 7.5), Vector3(5.0, 0, 6.7)]:
		cypress(p, 2.9 if p.x < 0 or p.x > 4 else 2.4)
	# Statues beside the pools
	for s: Array in [[polar(POOL, 4.25, 150, F1), 40.0], [polar(POOL, 4.0, 322, F1), -30.0]]:
		pedestal(s[0], 1.1, 0.36)
		if fine:
			figure((s[0] as Vector3) + Vector3(0, 1.1, 0), s[1])
		else:
			pole((s[0] as Vector3) + Vector3(0, 1.1, 0), (s[0] as Vector3) + Vector3(0, 2.8, 0), 0.3, 0.12, 4, IVORY_L)
	if not fine:
		return
	flower_urn(polar(TERR, 5.85, 90, F1 + 1.05), Color("cf4c4c"))
	var a := 63.0
	var p := polar(TERR, 6.05, a, F1 + 1.0)
	var t := Vector3(-sin(deg_to_rad(a)), 0, cos(deg_to_rad(a)))
	var out := polar(Vector2.ZERO, 1.0, a)
	b(FLOWERS, [p + t * 1.0 - Vector3(0, 1.5, 0), p - t * 1.0 - Vector3(0, 1.5, 0), p - t * 1.0, p + t * 1.0], out, true)
	pole(p - t * 0.8, p + t * 0.8, 0.2, 0.2, 5, Color("5f8a45"))
	amphora(polar(TERR, 5.2, 83, F1), 0.9)
	amphora(polar(TERR, 5.25, 75, F1), 0.7)
	var h0 := polar(POOL, 3.2, 52, F1 + 0.3)     # handrail into the pool
	var h1 := polar(POOL, 4.2, 52, F1)
	for k: float in [-0.3, 0.3]:
		var side := Vector3(-0.79, 0, 0.62) * k
		pole(h0 + side, h0 + side + Vector3(0, 0.6, 0), 0.05, 0.05, 3, GOLD)
		pole(h0 + side + Vector3(0, 0.6, 0), h1 + side + Vector3(0, 0.95, 0), 0.05, 0.05, 3, GOLD)
		pole(h1 + side, h1 + side + Vector3(0, 0.95, 0), 0.05, 0.05, 3, GOLD)


func _dragon() -> void:
	# A coiled body in the top pool, neck raised, water from its mouth
	var o := Vector3(-0.55, 4.35, -2.2)
	var d := Vector3(0.94, 0, 0.34)     # where it looks
	var s := Vector3(-d.z, 0, d.x)
	var line := [o - s * 0.9 + d * 0.5 + Vector3(0, -0.2, 0), o - s * 0.95 - d * 0.1 + Vector3(0, 0.25, 0), o - s * 0.35 - d * 0.5 + Vector3(0, 0.4, 0), o + s * 0.1 - d * 0.3 + Vector3(0, 0.75, 0), o + s * 0.12 - d * 0.35 + Vector3(0, 1.35, 0), o - d * 0.1 + Vector3(0, 1.9, 0), o + d * 0.35 + Vector3(0, 2.05, 0)]
	var thick := [0.12, 0.3, 0.4, 0.42, 0.34, 0.26, 0.24]
	for i in line.size() - 1:
		pole(line[i], line[i + 1], thick[i], thick[i + 1], 6, GREY.lightened(0.05 * (i % 2)))
		if i > 1:     # spines
			var m: Vector3 = (line[i] + line[i + 1]) / 2.0 - d * thick[i] * 0.8
			pole(m, m - d * 0.32 + Vector3(0, 0.22, 0), 0.13, 0.0, 3, GREY.darkened(0.12))
	var h: Vector3 = line[-1]
	pole(h - d * 0.1, h + d * 0.75 - Vector3(0, 0.08, 0), 0.3, 0.15, 5, GREY.lightened(0.08), true)
	pole(h + d * 0.05 - Vector3(0, 0.2, 0), h + d * 0.55 - Vector3(0, 0.36, 0), 0.14, 0.07, 4, GREY.darkened(0.08), true)
	for k: float in [-1.0, 1.0]:
		pole(h + s * 0.16 * k + Vector3(0, 0.18, 0), h - d * 0.55 + s * 0.34 * k + Vector3(0, 0.6, 0), 0.09, 0.0, 3, GREY.lightened(0.2))
		pole(h + s * 0.24 * k, h - d * 0.35 + s * 0.52 * k + Vector3(0, 0.12, 0), 0.12, 0.0, 3, GREY)
	var m := h + d * 0.62 - Vector3(0, 0.2, 0)
	falls([m, m + d * 0.38 - Vector3(0, 0.35, 0), m + d * 0.55 - Vector3(0, 1.75, 0)], s * 0.16, d)
	falls([m, m + d * 0.38 - Vector3(0, 0.35, 0), m + d * 0.55 - Vector3(0, 1.75, 0)], d * 0.12, s)


func _far() -> void:
	var stone := Color("ddcab4")
	var teal := Color("3f9089")
	var line := PackedVector2Array([Vector2(-7.7, -7.7), Vector2(7.7, -7.7), Vector2(7.7, 1.2)])
	line.append_array(arc_points(TERR, 6.0, 10, 90, 4))
	line.append(Vector2(-7.7, 7.2))
	prism("", "plain", "plain", line, DEEP, F1, IVORY_L, stone)
	var up := arc_points(POOL, EDGE, 188, 318, 5)
	up.append_array([Vector2(7.7, -3.5), Vector2(7.7, -7.7), Vector2(-7.7, -7.7), Vector2(-7.7, 1.9)])
	prism("", "plain", "plain", up, F1, F2, IVORY_L, stone)
	for p: Array in [[POOL, 3.6, F1 + 0.4], [Vector2(0.9, 0.1), 2.2, 3.0], [Vector2(-0.1, -1.5), 1.8, 4.5]]:
		curve(p[0], p[1] + 0.3, F1, p[2], 0, 360, 8, Color("9dbdb2"))
		flat_ring(p[0], 0, p[1] + 0.3, p[2], 0, 360, 8, Color("63b0ae"))
	hexa("", "plain", [Vector3(-4.8, F1, 1.9), Vector3(-3.0, F1, 1.9), Vector3(-1.2, F1, 5.6), Vector3(-3.8, F1, 5.8), Vector3(-4.8, F2, 1.9), Vector3(-3.0, F2, 1.9), Vector3(-1.2, F1 + 0.1, 5.6), Vector3(-3.8, F1 + 0.1, 5.8)], IVORY)
	for i in 4:
		pole(polar(ROT, 2.7, 45 + 90 * i, F2), polar(ROT, 2.7, 45 + 90 * i, 7.8), 0.4, 0.4, 3, IVORY)
	curve(ROT, 3.2, 7.7, 8.9, 0, 360, 8, GOLD.lerp(IVORY, 0.5))
	curve(ROT, 3.2, 8.9, 10.7, 0, 360, 8, teal, Rect2(), 1, false, 2.4)
	curve(ROT, 2.4, 10.7, 12.0, 0, 360, 8, teal.lightened(0.1), Rect2(), 1, false, 0.6)
	pole(Vector3(ROT.x, 11.9, ROT.y), Vector3(ROT.x, 13.9, ROT.y), 0.6, 0.0, 4, GOLD)
	for i in 3:
		var u := lerpf(247, 312, i / 3.0)
		var v := lerpf(247, 312, (i + 1) / 3.0)
		var out := polar(Vector2.ZERO, 1.0, (u + v) / 2)
		poly("", "plain", [polar(POOL, 6.8, u, F2), polar(POOL, 6.8, v, F2), polar(POOL, 6.8, v, 7.5), polar(POOL, 6.8, u, 7.5)], -out, Color("b79c86"))
		poly("", "plain", [polar(POOL, 8.9, u, F2), polar(POOL, 8.9, v, F2), polar(POOL, 8.9, v, 7.5), polar(POOL, 8.9, u, 7.5)], out, stone)
		poly("", "plain", [polar(POOL, 6.3, u, 7.4), polar(POOL, 6.3, v, 7.4), polar(POOL, 7.85, v, 9.0), polar(POOL, 7.85, u, 9.0)], -out + Vector3.UP, teal)
		poly("", "plain", [polar(POOL, 9.1, u, 7.4), polar(POOL, 9.1, v, 7.4), polar(POOL, 7.85, v, 9.0), polar(POOL, 7.85, u, 9.0)], out + Vector3.UP, teal)
	poly("", "plain", [polar(POOL, 6.8, 312, F2), polar(POOL, 8.9, 312, F2), polar(POOL, 8.9, 312, 7.5), polar(POOL, 7.85, 312, 9.0), polar(POOL, 6.8, 312, 7.5)], Vector3(1, 0, 1), GOLD.lerp(IVORY, 0.6))
	block("plain", -7.5, -4.95, DEEP, 7.4, 1.2, 6.0, stone, stone)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-6.22 + 1.6 * s, 7.3, 6.2), Vector3(-6.22 + 1.6 * s, 7.3, 0.9), Vector3(-6.22, 9.3, 0.9), Vector3(-6.22, 9.3, 6.2)], Vector3(s, 1, 0), teal)
	for z: float in [6.1, 1.0]:
		poly("", "plain", [Vector3(-7.7, 7.4, z), Vector3(-4.75, 7.4, z), Vector3(-6.22, 9.2, z)], Vector3(0, 0, z - 3), GOLD.lerp(IVORY, 0.5))
	block("plain", 5.0, 7.8, 4.5, 4.9, -3.3, 1.0, LOG, LOG.lightened(0.15))
	for x: float in [5.3, 7.5]:
		pole(Vector3(x, F1, 0.7), Vector3(x, 4.6, 0.7), 0.25, 0.25, 3, IVORY)
	block("plain", 2.4, 3.5, 7.6, 11.0, -7.2, -6.1, stone, DARK)
