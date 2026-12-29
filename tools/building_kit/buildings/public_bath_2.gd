extends BathParts
## Bath House, tier 2. The house itself comes from the older kit (source/); its terrace, base and back are made here, so that they
## follow the two wings instead of filling the plot.

const FLOOR := 0.9
const UP := 1.9          # the floor of the house
const STONE_ := Color("d9cbab")


## The edge of the terrace: along the slanting back of the house, then round corners.
func _outline() -> PackedVector2Array:
	var n := 6 if lod == 0 else 3
	var line := PackedVector2Array([Vector2(-7.62, 2.9), Vector2(-7.62, -2.8), Vector2(-2.8, -7.62), Vector2(4.3, -7.62)])
	line.append_array(arc_points(Vector2(4.4, -4.3), 3.32, -90, 0, n))
	line.append_array([Vector2(7.72, -1.5), Vector2(7.72, 2.3)])
	line.append_array(arc_points(Vector2(3.9, 3.9), 3.82, 0, 90, n))
	line.append_array(arc_points(Vector2(-3.4, 3.5), 4.22, 90, 172, n))
	return line


func layout() -> void:
	if lod == 2:
		_far()
		return
	take_over("res://source/public_bath_2_%s.res" % ["near", "mid"][lod], 8.0, func(c: Vector3, lo: Vector3, hi: Vector3, layer: int, _n: Vector3) -> bool:
		var edge := maxf(absf(c.x), absf(c.z))
		if c.x > 6.2 and c.z > -2.8 and c.z < 2.9:     # the entrance with its statues
			return true
		if c.x < -2.0 and c.z < -2.0 and c.x + c.z < -10.9 and hi.y < 5.5:     # the filled-up back corner
			return false
		if (layer in [1, 3, 8, 17] and hi.y > 3.0) or (layer == 12 and lo.y > 2.1):
			return true
		if layer == 5 or (absf(lo.y - hi.y) < 0.02 and hi.y < 1.1):     # floors are cut to shape below
			return true
		return not (edge > 6.95 and hi.y < 4.6))
	cut_floors(_outline(), 0.5, 1.15)
	_terrace()
	_behind()


func _terrace() -> void:
	var line := _outline()
	for i in line.size():
		var p := line[i]
		var q := line[(i + 1) % line.size()]
		if p.distance_to(q) < 0.05:
			continue
		var f := frame(p, q, Vector2.ZERO)
		var house := i < 3
		var steps := absf(p.x - 7.72) < 0.02 and absf(q.x - 7.72) < 0.02 and p.y > -1.6 and q.y < 2.4
		if steps:
			continue
		var top := UP if house else FLOOR
		poly("", "stone", [P(f, 0, DEEP, 0.12), P(f, f.len, DEEP, 0.12), P(f, f.len, top - 0.12, 0.0), P(f, 0, top - 0.12, 0.0)], f.n, Color.WHITE)
		for e: Array in [[top - 0.14, top + 0.08]]:
			poly("", "plain", [P(f, 0, e[0], 0.12), P(f, f.len, e[0], 0.12), P(f, f.len, e[1], 0.12), P(f, 0, e[1], 0.12)], f.n, STONE_.lightened(0.18))
			poly("", "plain", [P(f, 0, e[1], 0.12), P(f, f.len, e[1], 0.12), P(f, f.len, e[1], -0.22), P(f, 0, e[1], -0.22)], Vector3.UP, STONE_.lightened(0.25))
		if house:
			continue
		rail_between(P(f, 0, FLOOR + 0.08, -0.12), P(f, f.len, FLOOR + 0.08, -0.12), 0.95)
	for a: Array in [[Vector2(4.4, -4.3), 3.2, -90], [Vector2(4.4, -4.3), 3.2, -45], [Vector2(3.9, 3.9), 3.7, 25], [Vector2(3.9, 3.9), 3.7, 58], [Vector2(3.9, 3.9), 3.7, 90], [Vector2(-3.4, 3.5), 4.1, 90], [Vector2(-3.4, 3.5), 4.1, 118], [Vector2(-3.4, 3.5), 4.1, 146]]:
		var at := polar(a[0], a[1], a[2], FLOOR)
		pedestal(at, 1.25, 0.3)
		if lod == 0 and int(a[2]) in [-45, 58, 118]:
			flower_urn(at + Vector3(0, 1.25, 0), Color("cf4c4c"))


func _behind() -> void:
	var fine := lod == 0
	var d := frame(Vector2(-7.6, -2.8), Vector2(-2.8, -7.6), Vector2.ZERO)     # the slanting back
	var l := frame(Vector2(-7.6, 2.4), Vector2(-7.6, -2.8), Vector2.ZERO)
	var m: float = d.len / 2.0
	# Pilasters at the corners, a mosaic band between the floors
	b(MOSAIC, [P(d, 0.1, 4.75, 0.06), P(d, d.len - 0.1, 4.75, 0.06), P(d, d.len - 0.1, 5.3, 0.06), P(d, 0.1, 5.3, 0.06)], d.n, false, true)
	b(part_of(MOSAIC, 0, 0.75), [P(l, 0.1, 4.75, 0.06), P(l, l.len - 0.1, 4.75, 0.06), P(l, l.len - 0.1, 5.3, 0.06), P(l, 0.1, 5.3, 0.06)], l.n, false, true)
	for e: Array in [[d, 0.2], [d, d.len - 0.2], [l, 0.2], [l, l.len - 0.2]]:
		for h: Array in [[UP, 8.2, 0.24, 0.1]]:
			poly("", "plain", [P(e[0], e[1] - h[2], h[0], h[3]), P(e[0], e[1] + h[2], h[0], h[3]), P(e[0], e[1] + h[2], h[1], h[3]), P(e[0], e[1] - h[2], h[1], h[3])], e[0].n, STONE_.lightened(0.15))
	# Garden door under a small tiled roof, with round steps
	decal("decals", DOOR, d, m - 0.85, m + 0.85, UP, 4.3, 0.09)
	poly("", "tiles", [P(d, m - 1.2, 4.35, 0.85), P(d, m + 1.2, 4.35, 0.85), P(d, m + 1.2, 5.0, 0.05), P(d, m - 1.2, 5.0, 0.05)], d.n + Vector3.UP, Color.WHITE, [Vector2(0, 0.33), Vector2(0.79, 0.33), Vector2(0.79, 0), Vector2(0, 0)])
	var foot := P(d, m, 0, 0)
	var c := Vector2(foot.x, foot.z)
	for k in (3 if fine else 2):
		var r := 1.75 - 0.42 * k if fine else 1.7 - 0.7 * k
		var y := 0.62 * (k + 1) if fine else 0.95 * (k + 1)
		curve(c, r, DEEP, y, 135, 315, 7 if fine else 4, STONE_.darkened(0.08))
		flat_ring(c, 0.01, r, y, 135, 315, 7 if fine else 4, STONE_.lightened(0.2))
	if not fine:
		return
	for s: float in [-1.0, 1.0]:
		pole(P(d, m + s, 4.35, 0.75), P(d, m + s, 3.7, 0.05), 0.09, 0.09, 3, LOG_D)
	ivy(d, 0.9, 0.3, 6.6, 0.5, 6)
	ivy(d, d.len - 1.0, 0.3, 4.6, 0.45, 5)
	ivy(l, 2.6, 0.3, 5.4, 0.45, 5)
	for p: Vector3 in [Vector3(-7.2, 0, -5.4), Vector3(-5.4, 0, -7.2)]:
		pole(p + Vector3(0, -0.6, 0), p + Vector3(0, 0.9, 0), 0.25, 0.45, 6, Color("3f6b3c"))
		pole(p + Vector3(0, 0.9, 0), p + Vector3(0, 3.6, 0), 0.45, 0.0, 6, Color("4d7c45"))
	for p: Array in [[-7.3, -3.9, 0.42], [-3.9, -7.3, 0.4], [7.2, -6.9, 0.45], [7.0, 6.9, 0.45], [-7.1, 6.9, 0.45]]:
		pole(Vector3(p[0], -0.4, p[1]), Vector3(p[0], p[2] * 0.7, p[1]), p[2] * 0.8, p[2], 6, Color("55823f"))
		pole(Vector3(p[0], p[2] * 0.7, p[1]), Vector3(p[0], p[2] * 1.3, p[1]), p[2], p[2] * 0.35, 6, Color("c0708c"), true)


func _far() -> void:
	var stone := Color("d9cbab")
	var clay := Color("b4562f")
	prism("", "plain", "plain", _outline(), DEEP, FLOOR, stone.lightened(0.1), stone)
	poly("", "plain", range(8).map(func(i): return Vector3(1.0 + cos(TAU * i / 8) * 3.0, 0.95, 1.4 + sin(TAU * i / 8) * 2.4)), Vector3.UP, Color("2f8f8a"))
	# Two wings joined by a slanting middle
	var wings := [Vector2(-7.4, 2.4), Vector2(-7.4, -2.8), Vector2(-2.8, -7.4), Vector2(7.0, -7.4), Vector2(7.0, -3.0), Vector2(-1.4, -3.4), Vector2(-3.6, -1.4), Vector2(-3.6, 2.4)]
	prism("", "plain", "plain", PackedVector2Array(wings), FLOOR, 6.6, clay, Color("b8664c"))
	var ridge := [Vector3(-5.5, 8.6, 2.6), Vector3(-5.5, 8.6, -2.0), Vector3(-2.0, 8.6, -5.5), Vector3(7.2, 7.8, -5.3)]
	var outer := [Vector3(-7.8, 6.4, 2.6), Vector3(-7.8, 6.4, -2.9), Vector3(-2.9, 6.4, -7.8), Vector3(7.2, 6.0, -7.7)]
	var inner := [Vector3(-3.2, 6.4, 2.6), Vector3(-3.2, 6.4, -1.2), Vector3(-1.2, 6.4, -3.2), Vector3(7.2, 6.0, -2.7)]
	for i in 3:
		poly("", "plain", [outer[i], outer[i + 1], ridge[i + 1], ridge[i]], (outer[i] + outer[i + 1]) * Vector3(1, 0, 1) + Vector3.UP * 4, clay)
		poly("", "plain", [inner[i], inner[i + 1], ridge[i + 1], ridge[i]], Vector3(1, 1.5, 1), clay)
	for e: Array in [[0, Vector3(0, 0, 1)], [3, Vector3(1, 0, 0)]]:
		poly("", "plain", [outer[e[0]], inner[e[0]], ridge[e[0]]], e[1], stone)
	poly("", "plain", [Vector3(-2.6, 2.9, 6.8), Vector3(4.0, 2.9, 6.6), Vector3(4.0, 3.5, 4.6), Vector3(-2.6, 3.5, 4.6)], Vector3(0, 1, 0.3), Color("c9a9a4"))
