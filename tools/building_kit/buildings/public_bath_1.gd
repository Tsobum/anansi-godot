extends MarketParts
## Steam Bath: a small temple under a canvas, inside a curved garden wall; steps between two lion fountains lead down into a wide pool.
## The slab follows the straight edges of the pool in front and curves around the garden wall behind.

const T := 1.5            # the terrace
const DECK := 0.55        # the paving around the pool
const WATER := 0.22
const APSE := Vector2(0, -1.1)
const RO := 5.95          # the curved wall, outside and inside
const RI := 5.45
const WALL := 4.5
const A0 := 170.0         # it runs round the back, from left to right
const A1 := 370.0
const PL := -5.1          # the pool: left, right, back and front
const PR := 3.7
const PB := 0.4
const PF := 6.5
const TILE := Color("cf8d5c")


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	_slab()
	_terrace(fine)
	_garden_wall(fine)
	_pool(fine)
	_temple(fine)
	_chimney_behind()
	_sides(fine)


## Outline of the slab: cut corners in front, a wide curve behind with room for the trees.
func _edge() -> PackedVector2Array:
	var line := PackedVector2Array([Vector2(7.65, 0.6), Vector2(7.65, 6.7), Vector2(6.7, 7.65), Vector2(-6.7, 7.65), Vector2(-7.65, 6.7), Vector2(-7.65, 0.6)])
	var n := 12 if lod == 0 else 7
	for i in n + 1:
		var a := lerpf(183.0, 357.0, float(i) / n)
		var p := polar(APSE, 6.62 + 1.35 * absf(sin(deg_to_rad(2.0 * a))), a)
		line.append(Vector2(clampf(p.x, -7.65, 7.65), maxf(p.z, -7.75)))
	return line


func _slab() -> void:
	var line := _edge()
	for i in line.size():
		var a := line[i]
		var z := line[(i + 1) % line.size()]
		var f := frame(a, z, Vector2(0, -0.5))
		wall("stone", f, DEEP, DECK, Color(0.96, 0.92, 0.86))
	# Its top lies around the pool, so that the water can be lower
	var paved := func(pts: Array) -> void:
		poly("", "paving", pts.map(func(v: Vector2) -> Vector3: return v3(v, DECK)), Vector3.UP, Color(1.02, 0.97, 0.90), pts.map(func(v: Vector2) -> Vector2: return v / 3.4))
	paved.call([Vector2(-7.65, PB), Vector2(PL, PB), Vector2(PL, PF), Vector2(-7.65, PF)])
	paved.call([Vector2(PR, PB), Vector2(7.65, PB), Vector2(7.65, PF), Vector2(PR, PF)])
	paved.call([Vector2(-7.65, PF), Vector2(7.65, PF), Vector2(7.65, 6.7), Vector2(6.7, 7.65), Vector2(-6.7, 7.65), Vector2(-7.65, 6.7)])
	var back_ := PackedVector2Array([Vector2(-7.65, PB)])
	back_.append_array(line.slice(6))
	back_.append(Vector2(7.65, PB))
	yard(back_, DECK - 0.02, "paving", Color(0.98, 0.94, 0.86), SLATE, false)


func _terrace(fine: bool) -> void:
	var n := 14 if fine else 8
	var fan := arc_points(APSE, RI + 0.1, A0, A1, n)
	fan.append(Vector2(RI - 0.1, PB))
	fan.append(Vector2(-RI + 0.1, PB))
	yard(fan, T, "paving", Color(1.0, 0.95, 0.88), SLATE, false)
	for q: Array in [[-RI + 0.1, -1.45], [1.45, RI - 0.1]]:
		wall("stone", frame(Vector2(q[0], PB), Vector2(q[1], PB), Vector2(0, -5)), -0.1, T, Color(0.98, 0.95, 0.90))
	# Side steps down to the paving; the left ones stand on a block in the corner of the pool
	block("stone", PL - 0.1, -3.3, -0.1, DECK, PB, 2.15, Color(0.96, 0.92, 0.86), IVORY_L)
	for q: Array in [[-5.1, -3.5], [3.75, 5.3]]:
		for i in 3 if fine else 1:
			var y := lerpf(T, DECK, (i + 1) / 4.0) if fine else T - 0.35
			var z := PB + 0.45 * (i + 1) if fine else 1.4
			poly("", "plain", [Vector3(q[0], y, z), Vector3(q[1], y, z), Vector3(q[1], y, PB), Vector3(q[0], y, PB)], Vector3.UP, IVORY_L)
			poly("", "plain", [Vector3(q[0], DECK, z), Vector3(q[1], DECK, z), Vector3(q[1], y, z), Vector3(q[0], y, z)], Vector3.BACK, IVORY)
			for k in 2:
				poly("", "plain", [Vector3(q[k], DECK, PB), Vector3(q[k], DECK, z), Vector3(q[k], y, z), Vector3(q[k], y, PB)], Vector3(-1.0 if k == 0 else 1.0, 0, 0), IVORY)


func _garden_wall(fine: bool) -> void:
	var n := 12 if fine else 7
	for i in n:
		var a := lerpf(A0, A1, float(i) / n)
		var z := lerpf(A0, A1, float(i + 1) / n)
		var m := polar(Vector2.ZERO, 1.0, (a + z) / 2.0)
		pic(NICHE, [polar(APSE, RI, a, T), polar(APSE, RI, z, T), polar(APSE, RI, z, WALL), polar(APSE, RI, a, WALL)], -m, false, "villasolid")
		pic(NICHE, [polar(APSE, RO, z, 1.0), polar(APSE, RO, a, 1.0), polar(APSE, RO, a, WALL), polar(APSE, RO, z, WALL)], m, false, "villasolid")
		face("stone", [polar(APSE, RO + 0.12, z, DECK - 0.1), polar(APSE, RO + 0.12, a, DECK - 0.1), polar(APSE, RO + 0.12, a, 1.05), polar(APSE, RO + 0.12, z, 1.05)], m, Color(0.90, 0.87, 0.82))
	flat_ring(APSE, RI - 0.12, RO + 0.14, WALL + 0.24, A0, A1, n, IVORY_L)
	curve(APSE, RO + 0.14, WALL - 0.02, WALL + 0.24, A0, A1, n, IVORY)
	if fine:
		curve(APSE, RI - 0.12, WALL - 0.02, WALL + 0.24, A0, A1, n, IVORY, Rect2(), 1, true)
	# End pillars with flower urns
	for s: float in [-1.0, 1.0]:
		var c := polar(APSE, (RO + RI) / 2.0, A0 if s < 0 else A1)
		var r := 0.62
		block("plain", c.x - r - 0.08, c.x + r + 0.08, DEEP, 1.6, c.z - r - 0.08, c.z + r + 0.08, Color("3f7488"), Color("5b93a3"))
		block("plain", c.x - r, c.x + r, 1.6, WALL + 0.35, c.z - r, c.z + r, IVORY_L, IVORY_L)
		for f in room(c.x - r, c.x + r, c.z - r, c.z + r):
			b(part_of(FRIEZE, 0, 0.25), [P(f, 0, WALL - 0.55, 0.03), P(f, r * 2, WALL - 0.55, 0.03), P(f, r * 2, WALL, 0.03), P(f, 0, WALL, 0.03)], f.n, false, true)
		block("plain", c.x - r - 0.15, c.x + r + 0.15, WALL + 0.3, WALL + 0.55, c.z - r - 0.15, c.z + r + 0.15, IVORY, IVORY_L)
		urn_of_flowers(Vector3(c.x, WALL + 0.5, c.z), 1.35)
	# Roses over the wall, inside and out
	for q: Array in [[205.0, 233.0], [236.0, 258.0], [318.0, 342.0], [342.0, 364.0]]:
		var a: float = q[0]
		var z: float = q[1]
		var out := polar(Vector2.ZERO, 1.0, (a + z) / 2.0)
		var mid := (a + z) / 2.0
		for k in 2:
			var u: float = [a, mid][k]
			var v: float = [mid, z][k]
			hall_pic(part_of(ROSES, k * 0.5, k * 0.5 + 0.5), [polar(APSE, RI - 0.2, u, 2.5), polar(APSE, RI - 0.2, v, 2.5), polar(APSE, RI - 0.2, v, WALL + 0.45), polar(APSE, RI - 0.2, u, WALL + 0.45)], -out)
			hall_pic(part_of(ROSES, 0.5 - k * 0.5, 1.0 - k * 0.5), [polar(APSE, RO + 0.24, v, 2.3), polar(APSE, RO + 0.24, u, 2.3), polar(APSE, RO + 0.24, u, WALL + 0.45), polar(APSE, RO + 0.24, v, WALL + 0.45)], out)


func hall_pic(cell: Rect2, p: Array, out: Vector3) -> void:
	pic(cell, p, out, false, "hall")


func urn_of_flowers(at: Vector3, k: float) -> void:
	pole(at, at + Vector3(0, 0.22, 0) * k, 0.16 * k, 0.1 * k, 5 if lod == 0 else 3, IVORY_L)
	pole(at + Vector3(0, 0.2, 0) * k, at + Vector3(0, 0.55, 0) * k, 0.14 * k, 0.36 * k, 6 if lod == 0 else 4, IVORY_L)
	bush(at + Vector3(0, 0.78, 0) * k, 0.42 * k, 4)


func _pool(fine: bool) -> void:
	var v := [Vector3(PL, WATER, PF), Vector3(PR, WATER, PF), Vector3(PR, WATER, PB), Vector3(PL, WATER, PB)]
	poly("", "water", v, Vector3.UP, Color(1.0, 1.02, 1.04))
	# Key pattern on the inner sides, on the floor along them, and a rim of small slabs
	for i in 4:
		var p: Vector3 = v[i]
		var q: Vector3 = v[(i + 1) % 4]
		var l := p.distance_to(q)
		var d := (q - p) / l
		var inwards := d.cross(Vector3.DOWN)
		if inwards.dot(Vector3((PL + PR) / 2.0, 0, (PB + PF) / 2.0) - p) < 0.0:
			inwards = -inwards
		if i != 2:
			var parts := 2 if l > 7.0 else 1
			for k in parts:
				var a := p + d * l * k / parts
				var e := p + d * l * (k + 1) / parts
				m_villa(KEYS, [a + Vector3(0, -0.3, 0), e + Vector3(0, -0.3, 0), e + Vector3(0, DECK - WATER, 0), a + Vector3(0, DECK - WATER, 0)], inwards)
			var o := p + inwards * 0.75 + Vector3(0, 0.02, 0)
			for k in parts:
				var a := o + d * (0.75 + (l - 1.5) * k / parts)
				var e := o + d * (0.75 + (l - 1.5) * (k + 1.0) / parts)
				m_villa(KEYS, [a, e, e + inwards * 0.6, a + inwards * 0.6], Vector3.UP, Color(0.80, 0.98, 1.0))
			var n := int(l / 1.1) if fine else 3
			for k in n:
				var a := p + d * l * k / n + Vector3(0, DECK - WATER + 0.03, 0)
				var e := p + d * l * (k + 1.0) / n + Vector3(0, DECK - WATER + 0.03, 0)
				poly("", "plain", [a, e, e - inwards * 0.38, a - inwards * 0.38], Vector3.UP, TILE if k % 2 == 0 else IVORY_L)
	# Broad steps from the terrace into the water
	var steps := 5 if fine else 3
	for i in steps:
		var y := T - (T - WATER) * (i + 1) / (steps + 0.35)
		var z0 := 0.4 + 0.42 * i * 5.0 / steps
		var z1 := z0 + 0.42 * 5.0 / steps
		var h := (T - WATER) / (steps + 0.35)
		poly("", "plain", [Vector3(-1.45, y, z1), Vector3(1.45, y, z1), Vector3(1.45, y, z0), Vector3(-1.45, y, z0)], Vector3.UP, IVORY_L)
		poly("", "plain", [Vector3(-1.45, y, z0), Vector3(1.45, y, z0), Vector3(1.45, y + h, z0), Vector3(-1.45, y + h, z0)], Vector3.BACK, IVORY.darkened(0.06))
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(1.45 * s, WATER, z0), Vector3(1.45 * s, WATER, z1), Vector3(1.45 * s, y, z1), Vector3(1.45 * s, y, z0)], Vector3(s, 0, 0), IVORY)
	# Lion fountains on their blocks
	for s: float in [-1.0, 1.0]:
		var x := 2.15 * s
		block("plain", x - 0.68, x + 0.68, -0.2, T + 0.3, 0.2, 1.35, IVORY, IVORY_L)
		if fine:
			block("plain", x - 0.76, x + 0.76, T + 0.2, T + 0.42, 0.12, 1.43, IVORY, IVORY_L)
		var f := frame(Vector2(x - 0.68, 1.35), Vector2(x + 0.68, 1.35), Vector2(x, 0))
		decal("decals", LION, f, 0.24, 1.12, 0.85, 1.7, 0.06, Color(1.25, 1.22, 1.22))
		falls([Vector3(x, 1.12, 1.42), Vector3(x, 0.85, 1.72), Vector3(x, WATER, 1.85)], Vector3(0.14, 0, 0), Vector3.BACK)
		decal_flat(Vector3(x, WATER + 0.04, 1.95), 0.6)
		urn_of_flowers(Vector3(x, T + 0.4, 0.75), 1.0)


func decal_flat(at: Vector3, r: float) -> void:
	quad("decals2", RIPPLE, [at + Vector3(-r, 0, r), at + Vector3(r, 0, r), at + Vector3(r, 0, -r), at + Vector3(-r, 0, -r)], Vector3.UP)


func m_villa(cell: Rect2, p: Array, out: Vector3, col := Color.WHITE) -> void:
	pic(cell, p, out, false, "villasolid", col)


func _temple(fine: bool) -> void:
	var x := 2.35
	var z0 := -4.3
	var z1 := -0.5
	var top := 6.0
	for cx: float in [-x, x]:
		for cz: float in [z0, z1]:
			var c := Vector3(cx, T, cz)
			block("plain", cx - 0.62, cx + 0.62, T - 0.02, T + 0.26, cz - 0.62, cz + 0.62, IVORY, IVORY_L)
			var n := 8 if fine else 4
			if fine:
				pole(c + Vector3(0, 0.25, 0), c + Vector3(0, 0.5, 0), 0.52, 0.42, n, IVORY_L)
			for i in n:
				var a := TAU * i / n
				var e := TAU * (i + 1) / n
				var p := Vector3(cos(a), 0, sin(a))
				var q := Vector3(cos(e), 0, sin(e))
				pic(part_of(FLUTES, 0.0, 0.25 if fine else 0.5), [c + p * 0.4 + Vector3(0, 0.3, 0), c + q * 0.4 + Vector3(0, 0.3, 0), c + q * 0.34 + Vector3(0, top - T - 0.6, 0), c + p * 0.34 + Vector3(0, top - T - 0.6, 0)], p + q, false, "villasolid")
			pole(c + Vector3(0, top - T - 0.65, 0), c + Vector3(0, top - T, 0), 0.34, 0.66, n if fine else 4, IVORY_L.darkened(0.04))
	# Beams with their frieze, ceiling, roof
	var w := room(-x - 0.5, x + 0.5, z0 - 0.5, z1 + 0.5)
	for f in w:
		pic(DENTILS, [P(f, 0, top, 0), P(f, f.len, top, 0), P(f, f.len, top + 0.95, 0), P(f, 0, top + 0.95, 0)], f.n, false, "villasolid")
	var eave := top + 0.95
	for f in w:     # the beams from above and inside; the middle is open under the canvas
		poly("", "plain", [P(f, 0, eave, 0), P(f, f.len, eave, 0), P(f, f.len - 0.75, eave, -0.75), P(f, 0.75, eave, -0.75)], Vector3.UP, IVORY_L)
		poly("", "plain", [P(f, 0.75, top, -0.75), P(f, f.len - 0.75, top, -0.75), P(f, f.len - 0.75, eave, -0.75), P(f, 0.75, eave, -0.75)], -f.n, IVORY.darkened(0.12))
		poly("", "plain", [P(f, 0, top, 0), P(f, f.len, top, 0), P(f, f.len - 0.75, top, -0.75), P(f, 0.75, top, -0.75)], Vector3.DOWN, IVORY.darkened(0.2))
	# Canvas over a ridge of rope, on six lashed posts
	var hx := x + 0.35
	var a := z0 - 0.35
	var e := z1 + 0.35
	var ridge_y := eave + 2.0
	var side_y := eave + 0.55
	for k: float in [-1.0, 1.0]:
		var p := [Vector3(hx * k, side_y, e if k > 0 else a), Vector3(hx * k, side_y, a if k > 0 else e), Vector3(0, ridge_y, a if k > 0 else e), Vector3(0, ridge_y, e if k > 0 else a)]
		var c := PLAIN_CLOTH
		c.size.y = 78.0
		cloth(c, p, 0.32, CANVAS_)
		pole(Vector3(hx * k, side_y + 0.02, a - 0.5), Vector3(hx * k, side_y + 0.02, e + 0.5), 0.11, 0.11, 4 if fine else 3, POLE_, true)
	for z: float in [a, e]:
		for q: float in [-hx, 0.0, hx]:
			var h := (ridge_y if q == 0.0 else side_y) + 0.45
			pole(Vector3(q, eave - 0.05, z), Vector3(q, h, z), 0.15, 0.14, 4 if fine else 3, POLE_, true)
			if fine:
				pole(Vector3(q - 0.4, h - 0.4, z), Vector3(q + 0.4, h - 0.4, z), 0.09, 0.09, 4, POLE_, true)
				if q != 0.0:
					pole(Vector3(q, h - 0.2, z), Vector3(0, ridge_y + 0.25, z), 0.035, 0.035, 3, ROPE)
	# Roses down two corners
	for q: Array in [[0, 0.0, 1.5], [1, 0.0, 2.1], [2, 4.2, 5.7], [3, 0.0, 1.9]]:
		hall(ROSES, w[q[0]], q[1], q[2], top - 1.5, eave + 0.1, 0.12)
	# The oven that heats the water, against the back wall
	var o := Vector3(1.05, T, -4.9)
	var f := frame(Vector2(o.x - 0.95, o.z + 0.75), Vector2(o.x + 0.95, o.z + 0.75), Vector2(o.x, -9))
	pole(o, o + Vector3(0, 1.5, 0), 1.1, 1.0, 8 if fine else 5, Color("7d6a60"))
	pole(o + Vector3(0, 1.5, 0), o + Vector3(0, 2.3, 0), 1.0, 0.4, 8 if fine else 5, Color("6f5e56"), true)
	pic(OVEN, [P(f, 0.2, T, 0.32), P(f, 1.7, T, 0.32), P(f, 1.6, T + 1.4, 0.26), P(f, 0.3, T + 1.4, 0.26)], f.n, false, "villasolid")
	pole(o + Vector3(0, 2.1, 0), o + Vector3(0.35, 2.6, -1.0), 0.3, 0.28, 4, Color("5c504a"))


## Brick chimney of the oven, outside against the garden wall, wide at its foot.
func _chimney_behind() -> void:
	var dusky := Color(0.70, 0.58, 0.52)
	at_place(1.5, -6.95, 0.0, func() -> void:
		var rows := [[DECK - 0.1, 0.8, 0.62], [1.0, 0.8, 0.62], [2.9, 0.75, 0.55], [3.7, 0.45, 0.42], [6.2, 0.45, 0.42]]
		for i in 4:
			var u: Array = rows[i]
			var v: Array = rows[i + 1]
			for k in 4:
				var c := [[-1, 1], [1, 1], [1, -1], [-1, -1]]
				var p: Array = c[k]
				var q: Array = c[(k + 1) % 4]
				face("fieldstone", [Vector3(p[0] * u[1], u[0], p[1] * u[2]), Vector3(q[0] * u[1], u[0], q[1] * u[2]), Vector3(q[0] * v[1], v[0], q[1] * v[2]), Vector3(p[0] * v[1], v[0], p[1] * v[2])], Vector3(p[0] + q[0], 0.3, p[1] + q[1]), Color(0.9, 0.87, 0.82) if i == 0 else dusky)
		block("plain", -0.58, 0.58, 6.2, 6.5, -0.55, 0.55, CHALK, CHALK.lightened(0.12))
		block("plain", -0.34, 0.34, 6.5, 6.7, -0.32, 0.32, CHALK.darkened(0.1), DARK))


func _sides(fine: bool) -> void:
	# Right: paving with a meander, a couch, a screen with towels, pots
	for i in 2:
		var z0 := 2.6 + i * 1.9
		m_villa(MEANDER, [Vector3(PR + 0.5, DECK + 0.02, z0 + 1.9), Vector3(PR + 2.4, DECK + 0.02, z0 + 1.9), Vector3(PR + 2.4, DECK + 0.02, z0), Vector3(PR + 0.5, DECK + 0.02, z0)], Vector3.UP)
	var o := Vector3(6.2, DECK, 4.3)
	block("plain", o.x - 0.6, o.x + 0.6, o.y + 0.28, o.y + 0.52, o.z - 0.9, o.z + 1.5, Color("7d3f5c"), Color("e8d08a"))
	poly("", "plain", [Vector3(o.x - 0.6, o.y + 0.52, o.z - 0.6), Vector3(o.x + 0.6, o.y + 0.52, o.z - 0.6), Vector3(o.x + 0.6, o.y + 1.25, o.z - 1.5), Vector3(o.x - 0.6, o.y + 1.25, o.z - 1.5)], Vector3(0, 1, 1), Color("e8d08a"))
	poly("", "plain", [Vector3(o.x - 0.6, o.y + 0.35, o.z - 0.9), Vector3(o.x + 0.6, o.y + 0.35, o.z - 0.9), Vector3(o.x + 0.6, o.y + 1.25, o.z - 1.5), Vector3(o.x - 0.6, o.y + 1.25, o.z - 1.5)], Vector3(0, 0, -1), Color("7d3f5c"))
	screen(Vector2(7.35, 0.9), Vector2(7.35, 4.0))
	for q: Array in [[1.6, Color("8fa863"), 0.35], [2.5, Color("c4504a"), 0.5]]:     # towels over the screen
		for k: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(7.35 + 0.05 * k, DECK + 0.45, q[0] - q[2]), Vector3(7.35 + 0.05 * k, DECK + 0.45, q[0] + q[2]), Vector3(7.35 + 0.05 * k, DECK + 1.1, q[0] + q[2]), Vector3(7.35 + 0.05 * k, DECK + 1.1, q[0] - q[2])], Vector3(k, 0, 0), q[1])
	# Trees and bushes on the slab behind the wall
	cypress_tree(Vector3(-5.6, DECK, -6.1), 5.4, 0.78)
	cypress_tree(Vector3(5.75, DECK, -6.0), 6.0, 0.82)
	bush(Vector3(6.6, DECK + 0.2, -4.6), 0.72, 3)
	bush(Vector3(-6.5, DECK + 0.2, -4.6), 0.68, 3)
	bush(Vector3(4.55, DECK + 0.15, -6.75), 0.6, 3)
	if not fine:
		return
	bush(Vector3(-4.45, DECK + 0.15, -6.8), 0.6, 3)
	poly("", "plain", [Vector3(o.x - 0.35, o.y + 0.56, o.z + 0.9), Vector3(o.x + 0.4, o.y + 0.56, o.z + 0.75), Vector3(o.x + 0.25, o.y + 0.56, o.z + 0.2), Vector3(o.x - 0.45, o.y + 0.56, o.z + 0.35)], Vector3.UP, Color("c4504a"))
	for q: Array in [[Vector3(-4.3, T, -0.4), 1.15], [Vector3(-1.1, T, -5.5), 1.2], [Vector3(-0.4, T, -5.6), 0.8], [Vector3(4.4, T, -1.4), 0.95], [Vector3(4.3, T, -0.6), 0.8], [Vector3(6.3, DECK, 6.7), 0.55], [Vector3(-3.6, DECK, -6.9), 1.15]]:
		amphora(q[0], q[1])
	pole(Vector3(5.5, DECK, 6.9), Vector3(5.5, DECK + 0.3, 6.9), 0.25, 0.4, 7, GOLD_D, true)     # bowl
	for q: Array in [[Vector3(6.7, DECK, 0.9), 0.95], [Vector3(6.6, DECK, 2.0), 0.8], [Vector3(-6.9, DECK, -3.6), 0.85], [Vector3(-3.0, DECK, -7.15), 0.75]]:     # pots with plants
		pole(q[0], q[0] + Vector3(0, 0.45, 0) * q[1], 0.22 * q[1], 0.34 * q[1], 5, TERRA)
		pole(q[0] + Vector3(0, 0.42, 0) * q[1], q[0] + Vector3(0, 1.3, 0) * q[1], 0.42 * q[1], 0.0, 5, Color("5f8a45"))
	for a: float in [250.0, 306.0, 206.0]:     # ivy at the foot of the wall
		var u := polar(APSE, RO + 0.16, a - 6.0)
		var v := polar(APSE, RO + 0.16, a + 6.0)
		ivy(frame(Vector2(u.x, u.z), Vector2(v.x, v.z), APSE), 0.6, DECK, 2.6, 0.4, 4)
	# Bench, armchair and couch on the terrace
	block("plain", -4.6, -4.0, T + 0.4, T + 0.55, -3.0, -1.5, IVORY, IVORY_L)
	for z: float in [-2.75, -1.75]:
		block("plain", -4.5, -4.1, T, T + 0.4, z - 0.12, z + 0.12, IVORY, IVORY)
	block("plain", -3.6, -2.8, T + 0.15, T + 0.5, -4.4, -3.7, LOG, Color("d8a440"))
	for q: Array in [[-3.75, -3.6], [-2.8, -2.65]]:
		block("plain", q[0], q[1], T, T + 0.75, -4.4, -3.7, Color("b9832e"), Color("e0b04c"))
	block("plain", -3.75, -2.65, T, T + 1.05, -4.6, -4.4, Color("c08c34"), Color("e0b04c"))
	block("plain", 0.2, 1.9, T + 0.35, T + 0.55, -2.9, -2.2, LOG_D, Color("9c8f80"))


## Low wooden screen with crossed bars.
func screen(p: Vector2, q: Vector2) -> void:
	var a := v3(p, DECK - 0.1)
	var e := v3(q, DECK - 0.1)
	pic(part_of(RAILING, 0, 0.75), [a, e, e + Vector3(0, 1.15, 0), a + Vector3(0, 1.15, 0)], (e - a).cross(Vector3.UP), true)


func _far() -> void:
	var stone := IVORY.darkened(0.06)
	var n := 6
	flat_ring(APSE, 0.0, RI, T, A0, A1, n, IVORY_L)
	poly("", "plain", [v3(APSE, T), polar(APSE, RI, A0, T), Vector3(-5.35, T, 0.4), Vector3(5.35, T, 0.4), polar(APSE, RI, A1, T)], Vector3.UP, IVORY_L)
	poly("", "plain", [Vector3(-5.35, DEEP, 0.4), Vector3(5.35, DEEP, 0.4), Vector3(5.35, T, 0.4), Vector3(-5.35, T, 0.4)], Vector3.BACK, stone)
	curve(APSE, RO, DEEP, WALL + 0.2, A0, A1, n, stone)
	curve(APSE, RI, T, WALL + 0.2, A0, A1, n, stone.darkened(0.12), Rect2(), 1, true)
	flat_ring(APSE, RI, RO, WALL + 0.2, A0, A1, n, IVORY_L)
	yard(_edge(), DECK, "plain", IVORY.lerp(TERRA, 0.10), stone)
	yard(PackedVector2Array([Vector2(PL, PB), Vector2(PR, PB), Vector2(PR, PF), Vector2(PL, PF)]), DECK + 0.1, "plain", Color("5fb0b0"), SLATE, false)
	for cx: float in [-2.35, 2.35]:
		for cz: float in [-4.3, -0.5]:
			pole(Vector3(cx, T, cz), Vector3(cx, 6.0, cz), 0.45, 0.45, 3, IVORY_L)
	block("plain", -2.85, 2.85, 6.0, 6.95, -4.8, 0.0, IVORY, IVORY.darkened(0.2))
	for s: float in [-1.0, 1.0]:
		for k: float in [1.0, -1.0]:
			poly("", "plain", [Vector3(2.75 * s, 7.4, -0.1), Vector3(2.75 * s, 7.4, -4.7), Vector3(0, 8.8, -4.7), Vector3(0, 8.8, -0.1)], Vector3(s, 1, 0) * k, CANVAS_.darkened(0.04 if k > 0 else 0.3))
	block("plain", 0.95, 2.05, DECK, 6.6, -7.4, -6.4, Color("7d625a"), DARK)
	cypress_tree(Vector3(-5.6, DECK, -6.1), 5.4, 0.78)
	cypress_tree(Vector3(5.75, DECK, -6.0), 6.0, 0.82)
