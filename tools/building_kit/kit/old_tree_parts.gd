class_name OldTreeParts
extends TreeParts
## Old, gnarled trees with roots, real branches all around and foliage in domes, after the owner's three pictures (blossom, pine, maple).
## The foliage is painted (tools/make_tree_cells.py); its ragged rim makes the outline. The side towards -Z lies in the shade.

const BLOSSOM := Rect2(0, 352, 160, 160)
const MAPLE := Rect2(160, 352, 160, 160)
const BOUGH := Rect2(320, 352, 192, 128)
const GREY_BARK: Array[Color] = [Color("a98d67"), Color("8d7252"), Color("9c8060"), Color("5f5049")]
const RED_BARK: Array[Color] = [Color("b57350"), Color("93705a"), Color("a3603f"), Color("5d4540")]


var page := "bath"        # where the foliage picture is, and which kind of leaf it is (0 = by its picture)
var kind := 0.0


func round_(a: float, r: float, y: float) -> Vector3:
	return Vector3(cos(deg_to_rad(a)) * r, y, sin(deg_to_rad(a)) * r)


## Shade by side: warm and light in front (+Z), bluish and deeper behind.
func _shade_of(z: float, reach: float) -> Color:
	return Color(1, 1, 1).lerp(Color(0.80, 0.81, 0.86), smoothstep(0.35, -0.75, z / reach))


## Wood through a row of points with a thickness for each. Strips of bark differ in colour.
func wood(line: Array, thick: Array, sides: int, bark: Array[Color], twist := 0.0) -> void:
	var ring := func(i: int, j: int) -> Vector3:
		var d: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var s := d.cross(Vector3.BACK if absf(d.z) < 0.8 else Vector3.RIGHT).normalized()
		var t := s.cross(d)
		var a := TAU * j / sides + twist * i
		var bulge: float = 1.0 + (0.14 if j % 2 == 0 and sides > 5 else 0.0)
		return line[i] + (s * cos(a) + t * sin(a)) * thick[i] * bulge
	for i in line.size() - 1:
		for j in sides:
			var p := [ring.call(i, j), ring.call(i, j + 1), ring.call(i + 1, j + 1), ring.call(i + 1, j)]
			var mid: Vector3 = (p[0] + p[1] + p[2] + p[3]) / 4.0
			var out: Vector3 = mid - (line[i] + line[i + 1]) / 2.0
			var c: Color = bark[(j * 2 + i) % 3].lerp(bark[3], clampf(-out.normalized().z * 0.75, 0.0, 0.7))
			poly("", "plain", [p[0], p[1], p[2]], out, c)
			poly("", "plain", [p[0], p[2], p[3]], out, c.lightened(0.05))


func roots(n: int, r: float, reach: float, bark: Array[Color]) -> void:
	for i in n:
		var a := 360.0 * i / n + rng.randf_range(-14, 14)
		var l := reach * rng.randf_range(0.8, 1.1)
		var turn := rng.randf_range(-16, 16)
		var line := [round_(a, r * 0.55, 1.25), round_(a, r * 1.25, 0.45), round_(a + turn, l * 0.72, 0.16), round_(a + turn * 1.5, l, -0.12)]
		wood(line if lod == 0 else [line[0], line[2], line[3]], [0.42, 0.38, 0.22, 0.05] if lod == 0 else [0.42, 0.26, 0.05], 3 if i % 2 else 4, bark)


## Knothole: a dark hollow with a raised rim, on the outside of the trunk.
func knot(at: Vector3, out: Vector3, r: float, bark: Array[Color]) -> void:
	out = out.normalized()
	var s := out.cross(Vector3.UP).normalized()
	var ring := func(j: int, k: float, d: float) -> Vector3: return at + out * d + (s * cos(TAU * j / 6) * 0.72 + Vector3.UP * sin(TAU * j / 6)) * r * k
	for j in 6:
		poly("", "plain", [ring.call(j, 1.35, 0.0), ring.call(j + 1, 1.35, 0.0), ring.call(j + 1, 0.8, 0.1), ring.call(j, 0.8, 0.1)], out, bark[0].lightened(0.08))
	poly("", "plain", range(6).map(func(j: int) -> Vector3: return ring.call(j, 0.8, 0.09)), out, Color("3a2a26"))


## A dome of foliage. The picture is laid over it from the top, its ragged rim hangs free below.
func dome(cell: Rect2, at: Vector3, r: float, high: float, reach: float) -> void:
	leaf = kind if kind > 0.0 else 3.0 if cell == MAPLE else 4.0
	var n := (7 if r > 1.0 else 5) if lod == 0 else 6
	var turn := rng.randf() * TAU
	var rows := [[0.0, 1.0, 0.0], [0.62, 0.72, 0.21], [1.0, 0.10, 0.37], [1.06, -0.36, 0.495]] if lod == 0 else [[0.0, 1.0, 0.0], [0.86, 0.45, 0.30], [1.06, -0.30, 0.495]]
	var bump: Array[float] = []
	for i in n:
		bump.append(rng.randf_range(0.80, 1.20))
	var long := Vector2(rng.randf_range(0.88, 1.14), rng.randf_range(0.88, 1.14))     # no two domes alike
	var tint := _shade_of(at.z, reach).darkened(rng.randf_range(0.0, 0.08))
	var p := func(k: int, i: int) -> Vector3:
		var a := TAU * i / n + turn
		var b_: float = lerpf(1.0, bump[i % n], minf(1.0, rows[k][0]))
		return at + Vector3(cos(a) * r * rows[k][0] * b_ * long.x, high * (rows[k][1] + (0.35 * (bump[(i * 3 + k) % n] - 1.0) if k > 0 else 0.0)), sin(a) * r * rows[k][0] * b_ * long.y)
	var uv := func(k: int, i: int) -> Vector2:
		var a := TAU * i / n
		return (cell.get_center() + Vector2(cos(a), sin(a)) * rows[k][2] * (cell.size.x - 3.0)) / 512.0
	for k in rows.size() - 1:
		for i in n:
			var out: Vector3 = (p.call(k, i) + p.call(k + 1, i) + p.call(k + 1, i + 1)) / 3.0 - at
			out.y = maxf(out.y, 0.05)
			var c := tint.darkened(0.05 * k + rng.randf_range(0.0, 0.05))
			poly("", page, [p.call(k, i), p.call(k + 1, i), p.call(k + 1, i + 1)], out, c, [uv.call(k, i), uv.call(k + 1, i), uv.call(k + 1, i + 1)])
			if k > 0:
				poly("", page, [p.call(k, i), p.call(k + 1, i + 1), p.call(k, i + 1)], out, c, [uv.call(k, i), uv.call(k + 1, i + 1), uv.call(k, i + 1)])
	leaf = 0.0


## Bare twig with a fork.
func twig(a: Vector3, b: Vector3, bark: Array[Color], tips := Color(0, 0, 0, 0)) -> void:
	var side := (b - a).cross(Vector3.UP).normalized() * a.distance_to(b) * 0.24
	var m := a.lerp(b, 0.55) + Vector3(0, 0.22, 0)
	wood([a, m, b], [0.13, 0.08, 0.02], 3, bark)
	var e := b + side + Vector3(0, 0.35, 0)
	wood([m, e], [0.07, 0.02], 3, bark)
	if tips.a > 0.0:
		for t: Vector3 in [b, e]:
			pole(t - Vector3(0, 0.05, 0), t + (t - m).normalized() * 0.34, 0.12, 0.02, 3, tips)


## The broad old tree of the blossom and maple pictures.
func broad_tree(cell: Rect2, seed_: int, far_leaf: Color, tips: Color) -> void:
	rng.seed = seed_
	var reach := 5.2
	# [direction, distance, height, radius, height of the dome, where the branch leaves the trunk]
	var crowns := [[8, 4.0, 6.7, 1.85, 1.35, 3.3], [68, 3.7, 6.0, 1.5, 1.15, 3.0], [122, 3.9, 6.6, 1.75, 1.3, 3.7], [182, 4.1, 6.1, 1.6, 1.2, 3.2], [240, 3.7, 6.8, 1.8, 1.35, 3.9], [300, 3.9, 6.2, 1.55, 1.2, 3.4],
		[34, 2.1, 8.6, 1.95, 1.45, 5.6], [150, 2.2, 9.0, 2.0, 1.5, 6.0], [268, 2.0, 8.8, 1.9, 1.45, 5.8], [90, 0.2, 10.2, 1.95, 1.6, 7.2]]
	var trunk := [Vector3(0, -0.4, 0), Vector3(0.0, 0.9, 0), Vector3(0.12, 2.2, 0.1), Vector3(0.55, 3.7, 0.0), Vector3(0.5, 5.0, -0.2), Vector3(-0.2, 6.4, 0.0), Vector3(-0.1, 9.0, 0.1)]
	var at := func(y: float) -> Vector3:
		for i in trunk.size() - 1:
			if y <= trunk[i + 1].y:
				return trunk[i].lerp(trunk[i + 1], clampf((y - trunk[i].y) / (trunk[i + 1].y - trunk[i].y), 0, 1))
		return trunk[-1]
	if lod == 2:
		wood([trunk[0], trunk[3], trunk[5]], [1.0, 0.6, 0.3], 3, GREY_BARK)
		for c: Array in [[20, 2.7, 6.5, 2.7], [140, 2.7, 6.5, 2.7], [260, 2.7, 6.5, 2.7], [0, 0.0, 8.9, 2.8]]:
			var p := round_(c[0], c[1], c[2])
			for i in 5:
				var a: float = 72.0 * i + c[0]
				var o := round_(a + 36.0, 1.0, 0.4)
				leaf = 3.0 if cell == MAPLE else 4.0
				poly("", "plain", [p + Vector3(0, 1.7, 0), p + round_(a, c[3], -0.6), p + round_(a + 72.0, c[3], -0.6)], o, (far_leaf * _shade_of(p.z + o.z, 3.0)).darkened(0.05 * (i % 3)))
		leaf = 0.0
		return
	if lod == 0:
		wood(trunk, [1.5, 1.05, 0.86, 0.74, 0.58, 0.42, 0.14], 7, GREY_BARK, 0.32)
		knot(Vector3(-0.62, 2.3, 0.68), Vector3(-0.6, 0.05, 0.8), 0.32, GREY_BARK)
		knot(Vector3(0.85, 1.9, -0.4), Vector3(0.9, 0, -0.35), 0.24, GREY_BARK)
	else:
		wood([trunk[0], trunk[2], trunk[3], trunk[5]], [1.35, 0.85, 0.72, 0.4], 5, GREY_BARK)
	roots(6 if lod == 0 else 4, 1.05, 3.3, GREY_BARK)
	for c: Array in crowns:
		var top := round_(c[0], c[1], c[2])
		if lod == 1 and c[0] in [68, 300]:     # eight domes are enough from afar
			continue
		dome(cell, top, c[3], c[4], reach)
		if lod == 0 and c[1] > 1.0:     # its branch: out of the trunk, a knee, up into the dome
			var from: Vector3 = at.call(c[5])
			var knee := from.lerp(top, 0.55) + Vector3(0, -0.45, 0)
			wood([from, knee, top + Vector3(0, 0.3, 0)], [0.46, 0.27, 0.09], 4, GREY_BARK)
	if lod > 0:
		return
	for t: Array in [[212, 3.4, 7.3, 5.6, 8.6], [335, 3.3, 7.3, 5.6, 8.7], [95, 3.2, 7.2, 5.4, 8.3]]:
		twig(round_(t[0], t[1], t[2]), round_(t[0] + 5, t[3], t[4]), GREY_BARK, tips)
	for t: Array in [[152, 2.3, 4.4, 4.3, 4.2], [38, 2.3, 4.5, 4.3, 4.2]]:     # low side shoots with a tuft of their own
		var e := round_(t[0], t[3], t[4])
		wood([at.call(3.4), round_(t[0], t[1], t[2]), e], [0.2, 0.13, 0.05], 3, GREY_BARK)
		dome(cell, e - Vector3(0, 0.1, 0), 0.85, 0.6, reach)


## Bough of needles along a line, folded like a roof over its twig and bent down at the tip.
func bough(from: Vector3, a: float, l: float, w: float, droop: float, tint: Color) -> void:
	leaf = 2.0
	var d := round_(a, 1.0, 0.0)
	var s := Vector3(-d.z, 0, d.x)
	var c := Rect2(BOUGH.position + Vector2(2, 2), BOUGH.size - Vector2(4, 4))
	var m := from + d * l * 0.52 + Vector3(0, 0.10 * l, 0)
	var e := from + d * l + Vector3(0, -droop * l, 0)
	var row := [[from, 0.0], [m, 0.52], [e, 1.0]] if lod == 0 else [[from, 0.0], [e + Vector3(0, 0.1 * l, 0), 1.0]]
	for side: float in [-1.0, 1.0]:
		for i in row.size() - 1:
			var p: Vector3 = row[i][0]
			var q: Vector3 = row[i + 1][0]
			var o := s * w * side + Vector3(0, -w * 0.42, 0)
			var u0: float = c.position.x + c.size.x * row[i][1]
			var u1: float = c.position.x + c.size.x * row[i + 1][1]
			var y0 := c.get_center().y
			var y1 := c.end.y if side > 0 else c.position.y
			poly("", "bath", [p, q, q + o, p + o], Vector3.UP + s * side * 0.4, tint.darkened(0.0 if side * s.x < 0 else 0.10), [Vector2(u0, y0) / 512, Vector2(u1, y0) / 512, Vector2(u1, y1) / 512, Vector2(u0, y1) / 512])
	leaf = 0.0


func pine_tree(seed_: int) -> void:
	rng.seed = seed_
	var trunk := [Vector3(0, -0.4, 0), Vector3(-0.05, 1.0, 0), Vector3(0.0, 2.8, 0.05), Vector3(0.42, 4.6, 0.0), Vector3(0.3, 6.2, -0.1), Vector3(-0.25, 7.8, 0.0), Vector3(-0.1, 9.6, 0.1), Vector3(0.08, 11.6, 0.0), Vector3(0.0, 13.0, 0.0)]
	var at := func(y: float) -> Vector3:
		for i in trunk.size() - 1:
			if y <= trunk[i + 1].y:
				return trunk[i].lerp(trunk[i + 1], clampf((y - trunk[i].y) / (trunk[i + 1].y - trunk[i].y), 0, 1))
		return trunk[-1]
	var green := Color("4c7350")
	if lod == 2:
		wood([trunk[0], trunk[3]], [0.9, 0.5], 3, RED_BARK)
		for c: Array in [[3.6, 4.3, 7.4], [6.6, 3.3, 10.2], [9.4, 2.2, 13.8]]:
			for i in 5:
				var a: float = 72.0 * i + c[0] * 20.0
				var o := round_(a + 36.0, 1.0, 0.5)
				leaf = 2.0
				poly("", "plain", [Vector3(0, c[2], 0), round_(a, c[1], c[0]), round_(a + 72.0, c[1], c[0])], o, (green * _shade_of(o.z, 1.0)).darkened(0.06 * (i % 2)))
		leaf = 0.0
		return
	if lod == 0:
		wood(trunk, [1.25, 0.88, 0.72, 0.62, 0.5, 0.4, 0.28, 0.15, 0.04], 6, RED_BARK, 0.25)
		knot(Vector3(-0.5, 2.2, 0.62), Vector3(-0.6, 0, 0.8), 0.28, RED_BARK)
		for t: Array in [[195, 3.0], [335, 2.6]]:     # broken stumps
			var f: Vector3 = at.call(t[1])
			wood([f, f + round_(t[0], 1.15, 0.55)], [0.26, 0.16], 4, RED_BARK)
	else:
		wood([trunk[0], trunk[2], trunk[4], trunk[8]], [1.1, 0.7, 0.48, 0.05], 4, RED_BARK)
	roots(6 if lod == 0 else 4, 0.85, 2.8, RED_BARK)
	var levels := [[4.5, 4.6, 6], [6.0, 4.2, 6], [7.5, 3.6, 6], [8.9, 3.0, 6], [10.2, 2.4, 5], [11.4, 1.8, 5], [12.3, 1.2, 4]] if lod == 0 else [[4.7, 4.5, 6], [6.9, 3.8, 5], [8.9, 3.0, 5], [10.6, 2.2, 5], [12.0, 1.4, 4]]
	var turn := 0.0
	for v: Array in levels:
		turn += 37.0
		for i in int(v[2]):
			var a: float = 360.0 * i / v[2] + turn + rng.randf_range(-9, 9)
			var l: float = v[1] * rng.randf_range(0.86, 1.08)
			var f: Vector3 = at.call(v[0] + rng.randf_range(-0.25, 0.25))
			var gap: float = l * 0.16
			var from := f + round_(a, gap, 0.15)
			if lod == 0 and v[1] > 3.0:
				wood([f, from + round_(a, l * 0.12, 0.05)], [0.2, 0.09], 3, RED_BARK)
			bough(from, a, l - gap, l * (0.36 if lod == 0 else 0.50) + 0.12, 0.17, _shade_of(sin(deg_to_rad(a)), 1.0).lerp(Color(1, 1, 1), 0.25).darkened(0.05 * (i % 2)))
	var c := BOUGH     # the leader: boughs that stand up and meet at the tip
	leaf = 2.0
	for i in 4:
		var a := 90.0 * i + 20.0
		poly("", "bath", [Vector3(0, 14.4, 0), Vector3(0, 12.35, 0) + round_(a - 48.0, 0.72, 0.0), Vector3(0, 12.35, 0) + round_(a + 48.0, 0.72, 0.0)], round_(a, 1.0, 0.5), _shade_of(sin(deg_to_rad(a)), 1.0),
			[Vector2(c.end.x - 3, c.get_center().y) / 512, Vector2(c.position.x + 66, c.position.y + 18) / 512, Vector2(c.position.x + 66, c.end.y - 18) / 512])
	leaf = 0.0
	if lod > 0:
		return
	for t: Array in [[160, 8.4, 3.4, 10.0], [20, 8.6, 3.2, 10.2], [270, 5.4, 4.2, 6.6]]:
		twig(at.call(t[1]), round_(t[0], t[2], t[3]), RED_BARK)
	for t: Array in [[70, 3.3, 3.75], [150, 3.0, 3.7], [230, 3.3, 3.8], [320, 3.1, 3.7], [110, 2.4, 6.9], [290, 2.4, 6.9]]:     # cones
		var p := round_(t[0], t[1], t[2])
		pole(p + Vector3(0, 0.3, 0), p, 0.10, 0.2, 4, Color("8a5c38"))
		pole(p, p - Vector3(0, 0.42, 0), 0.2, 0.04, 4, Color("7a4e30"))
