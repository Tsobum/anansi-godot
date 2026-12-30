class_name TreeHouseParts
extends HallParts
## Houses in old trees: mossy trunks with roots and limbs, round decks, rope bridges, winding stairs, scaled and copper roofs.
## Trunks and crowns come from OldTreeParts, which draws into the same list of triangles.

const BROWN: Array[Color] = [Color("8f6a45"), Color("7c5a3b"), Color("a07a50"), Color("4f3c33")]
const GREY_B: Array[Color] = [Color("8d7f6c"), Color("7b6f60"), Color("9a8c76"), Color("4e4a4a")]
const MOSS := Color("87963c")
const CROWN := Rect2(0, 304, 160, 160)
const PATINA := Rect2(160, 304, 128, 128)
const ROUND_DOOR := Rect2(288, 304, 64, 96)
const STAINED := Rect2(352, 304, 48, 72)
const ROSE_WINDOW := Rect2(400, 304, 48, 48)
const AMBER_WINDOW := Rect2(400, 352, 40, 48)
const WISTERIA := Rect2(384, 144, 64, 96)
const WISTERIA_2 := Rect2(448, 144, 64, 96)
const VINE := Rect2(384, 240, 128, 56)
const ROPES := Rect2(288, 400, 128, 48)
const ARCH_RAIL := Rect2(160, 432, 128, 40)
const FLAGS := Rect2(288, 448, 128, 40)
const ROPE_LADDER := Rect2(448, 304, 48, 128)
const BOARDS := Rect2(160, 176, 96, 128)
const FLOWER_BED := Rect2(0, 464, 160, 48)
const HAMMOCK := Rect2(416, 440, 96, 56)

var _tree: OldTreeParts


func wood_() -> OldTreeParts:
	if _tree == null:
		_tree = OldTreeParts.new()
		_tree.root.free()
		_tree.tris = tris
		_tree.lod = lod
		_tree.page = "villa"
		_tree.kind = 1.0
		_tree.rng.seed = 21
	return _tree


## Ground of pale sand and grass that run into each other, with a winding edge.
func glade(radii: Array, seed_: int) -> void:
	rng.seed = seed_
	var n := radii.size()
	var tones := [Color("b9ac7c"), Color("a3a566"), Color("c6b68a"), Color("90995a")]
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var p := at_(Vector2.ZERO, a, radii[i], 0.05)
		var q := at_(Vector2.ZERO, z, radii[(i + 1) % n], 0.05)
		var c: Color = tones[rng.randi() % 4]
		if lod == 2:
			poly("", "plain", [Vector3(0, 0.05, 0), p, q], Vector3.UP, tones[0])
		else:
			poly("", "plain", [Vector3(0, 0.05, 0), p * Vector3(0.55, 1, 0.55), q * Vector3(0.55, 1, 0.55)], Vector3.UP, c.lerp(tones[0], 0.85))
			poly("", "plain", [p * Vector3(0.55, 1, 0.55), q * Vector3(0.55, 1, 0.55), q, p], Vector3.UP, c.lerp(tones[0], 0.35))
		poly("", "plain", [p + Vector3(0, DEEP, 0), q + Vector3(0, DEEP, 0), q, p], p + q, Color("8f7f58"))


## Rail of upright bars between two points, seen from both sides (from afar only from outside).
func bars(p: Vector3, q: Vector3, out: Vector3, h := 0.85) -> void:
	var up := Vector3(0, h, 0)
	var r := Rect2(0, 0, maxf(0.25, roundf(p.distance_to(q) / 0.42) / 4.0), 1)
	for s: float in [1.0, -1.0]:
		if s > 0.0 or lod == 0:
			quad("balusters", r, [p, q, q + up, p + up], out * s, LOG.lightened(0.05))
	poly("", "plain", [p + up - out * 0.09, q + up - out * 0.09, q + up + out * 0.09, p + up + out * 0.09], Vector3.UP, LOG.lightened(0.15))


func at_(c: Vector2, deg: float, r: float, y: float) -> Vector3:
	return polar(c, r, deg, y)


## Wood with moss on what looks up, and here and there on the bark.
func mossy(line: Array, thick: Array, sides: int, bark: Array[Color], twist := 0.0) -> void:
	var from := tris.size()
	wood_().wood(line, thick, sides, bark, twist)
	for i in range(from, tris.size()):
		var n: float = tris[i].n.y
		if rng.randf() < clampf((n - 0.35) * 1.3, 0.05, 0.6):
			tris[i].col = tris[i].col.lerp(MOSS, 0.62)


func roots_at(c: Vector2, n: int, r: float, reach: float, bark: Array[Color], first := 0.0, door := -999.0) -> void:
	for i in n:
		if absf(angle_difference(deg_to_rad(first + 360.0 * i / n), deg_to_rad(door))) < 0.6 and door > -900.0:     # keep the way in free
			continue
		var a := first + 360.0 * i / n + rng.randf_range(-12, 12)
		var l := reach * rng.randf_range(0.82, 1.05)
		var t := rng.randf_range(-14, 14)
		var line := [at_(c, a, r * 0.6, 1.9), at_(c, a, r * 1.3, 0.6), at_(c, a + t, l * 0.72, 0.2), at_(c, a + t * 1.5, l, -0.2)]
		mossy(line if lod == 0 else [line[0], line[2], line[3]], [r * 0.42, r * 0.36, r * 0.2, 0.05] if lod == 0 else [r * 0.42, r * 0.24, 0.05], 4 if lod == 0 else 3, bark)


## Limb from the trunk through a knee, with its crowns: [offset from the tip, radius, height].
func limb(from: Vector3, knee: Vector3, tip: Vector3, thick: float, bark: Array[Color], crowns: Array) -> void:
	mossy([from, knee, tip], [thick, thick * 0.66, thick * 0.3], 5 if lod == 0 else 3, bark)
	for c: Array in crowns:
		var room_ := 7.95 - 1.45 * float(c[1])     # never over the edge of the plot
		var p: Vector3 = tip + c[0]
		wood_().dome(CROWN, Vector3(clampf(p.x, -room_, room_), p.y, clampf(p.z, -room_, room_)), c[1], c[2], 12.0)


## Hanging cluster of flowers, seen from every side.
func hanging(cell: Rect2, at: Vector3, w: float, h: float) -> void:
	leaf = 1.0
	for d: Vector3 in ([Vector3(1, 0, 1), Vector3(1, 0, -1)] if lod == 0 else [Vector3(1, 0, -1)]):
		var s := d.normalized() * w / 2.0
		var n := s.cross(Vector3.UP)
		for k: float in [-1.0, 1.0]:
			pic(cell, [at - s * k - Vector3(0, h, 0), at + s * k - Vector3(0, h, 0), at + s * k, at - s * k], n * k, false, "villa")
	leaf = 0.0


## Lantern on a cord.
func lantern(at: Vector3, cord: float, k := 1.0, round_one := false) -> void:
	if lod > 0:
		return
	pole(at, at - Vector3(0, cord, 0), 0.035, 0.035, 3, ROPE)
	var p := at - Vector3(0, cord + 0.62 * k, 0)
	if round_one:
		pole(p, p + Vector3(0, 0.3, 0) * k, 0.12 * k, 0.27 * k, 5, FIRE)
		pole(p + Vector3(0, 0.3, 0) * k, p + Vector3(0, 0.62, 0) * k, 0.27 * k, 0.1 * k, 5, FIRE)
		return
	pole(p, p + Vector3(0, 0.42, 0) * k, 0.15 * k, 0.21 * k, 4, FIRE)
	pole(p + Vector3(0, 0.42, 0) * k, p + Vector3(0, 0.7, 0) * k, 0.3 * k, 0.0, 4, IRON.darkened(0.35))


func bucket(at: Vector3, cord: float, filling: Color) -> void:
	if lod > 0:
		return
	pole(at, at - Vector3(0, cord, 0), 0.035, 0.035, 3, ROPE)
	var p := at - Vector3(0, cord + 0.55, 0)
	pole(p, p + Vector3(0, 0.55, 0), 0.24, 0.34, 6, LOG)
	poly("", "plain", range(6).map(func(i: int) -> Vector3: return p + Vector3(cos(TAU * i / 6.0) * 0.3, 0.5, sin(TAU * i / 6.0) * 0.3)), Vector3.UP, filling)


## Round deck on a trunk. gaps: [from, to] in degrees without a rail (where stairs and bridges arrive).
func deck(c: Vector2, r: float, y: float, gaps: Array, cell := RAILING, hole := 0.0) -> void:
	var n := 12 if lod == 0 else 8
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var p := [at_(c, a, hole, y), at_(c, z, hole, y), at_(c, z, r, y), at_(c, a, r, y)]
		poly("", "wood", p if hole > 0.0 else [p[0], p[2], p[3]], Vector3.UP, Color(1.12, 1.06, 0.98), (p if hole > 0.0 else [p[0], p[2], p[3]]).map(func(v: Vector3) -> Vector2: return Vector2(v.x, v.z) / 3.2))
		var m := at_(Vector2.ZERO, (a + z) / 2.0, 1.0, 0.0)
		poly("", "plain", [at_(c, a, r, y - 0.3), at_(c, z, r, y - 0.3), p[2], p[3]], m, LOG_D.lightened(0.12))
		var mid := fposmod((a + z) / 2.0, 360.0)
		if gaps.any(func(g: Array) -> bool: return fposmod(mid - g[0], 360.0) < g[1] - g[0]):
			continue
		var u := at_(c, a, r - 0.1, y)
		var v := at_(c, z, r - 0.1, y)
		if cell != ARCH_RAIL:
			bars(u, v, m)
			continue
		var up := Vector3(0, 0.85, 0)
		var part: Rect2 = part_of(cell, 0.0, 0.5)
		for s: float in [-1.0, 1.0]:
			if s < 0.0 and lod > 0:
				continue
			pic(part, [u, v, v + up, u + up], m * s, false, "villa")
	if lod > 0:
		return
	for i in 5:     # struts to the trunk
		var a := 72.0 * i + 18.0
		pole(at_(c, a, r * 0.34, y - 1.7), at_(c, a, r * 0.86, y - 0.25), 0.13, 0.13, 3, LOG_D)


## Rope bridge that sags between two places.
func bridge(a: Vector3, b_: Vector3, w: float, sag: float) -> void:
	var n := 5 if lod == 0 else 3
	var s := (b_ - a).cross(Vector3.UP).normalized() * w / 2.0
	var at := func(t: float) -> Vector3: return a.lerp(b_, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	for i in n:
		var p: Vector3 = at.call(float(i) / n)
		var q: Vector3 = at.call(float(i + 1) / n)
		var l := p.distance_to(q)
		var uv := [Vector2(0, 0), Vector2(0, l / 1.6), Vector2(w / 1.6, l / 1.6), Vector2(w / 1.6, 0)]
		for k: float in [1.0, -1.0]:
			poly("", "wood", [p - s, q - s, q + s, p + s], Vector3.UP * k, Color(1.1, 1.03, 0.95) if k > 0 else Color(0.7, 0.64, 0.6), uv)
		for k: float in [-1.0, 1.0]:
			for o: float in [-1.0, 1.0]:
				pic(part_of(ROPES, 0.0, 0.75), [p + s * k, q + s * k, q + s * k + Vector3(0, 0.7, 0), p + s * k + Vector3(0, 0.7, 0)], s * k * o, false, "villa")
	if lod == 0:
		for p: Vector3 in [a, b_]:
			for k: float in [-1.0, 1.0]:
				pole(p + s * k - Vector3(0, 0.1, 0), p + s * k + Vector3(0, 0.95, 0), 0.1, 0.09, 4, SHED, true)


## Stairs that wind around a trunk, from angle a0 at height y0 to a1 at y1.
func winding(c: Vector2, r0: float, r1: float, a0: float, a1: float, y0: float, y1: float, steps: int, posts := 0) -> void:
	var n := steps if lod == 0 else steps / 2
	var turn := signf(a1 - a0)
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		var y := lerpf(y0, y1, (i + 1.0) / n)
		var h := (y1 - y0) / n
		var p := [at_(c, a, r0, y), at_(c, z, r0, y), at_(c, z, r1, y), at_(c, a, r1, y)]
		poly("", "plain", p, Vector3.UP, LOG.lightened(0.20 if i % 2 == 0 else 0.10))
		poly("", "plain", [at_(c, a, r0, y - h), at_(c, a, r1, y - h), p[3], p[0]], at_(Vector2.ZERO, a - 90.0 * turn, 1.0, 0.0), LOG_D)
		if lod == 0:
			poly("", "plain", [at_(c, a, r0, y - 0.24), at_(c, z, r0, y - 0.24), at_(c, z, r1, y - 0.24), at_(c, a, r1, y - 0.24)], Vector3.DOWN, LOG_D.darkened(0.25))
	# Rail and string board on the outside, two steps a piece
	var m := maxi(2, n / 2)
	for i in m:
		var a := lerpf(a0, a1, float(i) / m)
		var z := lerpf(a0, a1, float(i + 1) / m)
		var u := at_(c, a, r1, lerpf(y0, y1, float(i) / m) + 0.1)
		var v := at_(c, z, r1, lerpf(y0, y1, float(i + 1) / m) + 0.1)
		var out: Vector3 = at_(Vector2.ZERO, (a + z) / 2.0, 1.0, 0.0)
		var up := Vector3(0, 0.95, 0)
		for s: float in [-1.0, 1.0]:
			pic(part_of(RAILING, 0.0, 0.25), [u, v, v + up, u + up], out * s)
			if s > 0 or lod == 0:
				poly("", "plain", [u - Vector3(0, 0.3, 0), v - Vector3(0, 0.3, 0), v, u], out * s, LOG_D.lightened(0.08))
	for i in posts:
		var t := (i + 0.6) / posts
		pole(at_(c, lerpf(a0, a1, t), r1 - 0.15, DEEP * 0.5), at_(c, lerpf(a0, a1, t), r1 - 0.15, lerpf(y0, y1, t)), 0.12, 0.12, 3, SHED)


## Straight steps down to the ground, with rails.
func steps_down(top: Vector3, dir: Vector3, w: float, drop: float, n: int) -> void:
	var s := dir.cross(Vector3.UP).normalized() * w / 2.0
	var m := n if lod == 0 else 2
	var run := drop * 0.95 / m
	for i in m:
		var y := top.y - drop * (i + 1.0) / (m + 1.0)
		var o := Vector3(top.x, 0, top.z) + dir * run * i
		var q := o + dir * run
		poly("", "wood", [o - s + Vector3(0, y, 0), q - s + Vector3(0, y, 0), q + s + Vector3(0, y, 0), o + s + Vector3(0, y, 0)], Vector3.UP, Color(1.15, 1.08, 1.0))
		poly("", "plain", [q - s + Vector3(0, y - drop / (m + 1.0), 0), q + s + Vector3(0, y - drop / (m + 1.0), 0), q + s + Vector3(0, y, 0), q - s + Vector3(0, y, 0)], dir, LOG_D)
	var foot := Vector3(top.x, top.y - drop, top.z) + dir * run * m
	for k: float in [-1.0, 1.0]:
		var a := top + s * k
		var e := foot + s * k
		for o: float in [-1.0, 1.0]:
			pic(part_of(RAILING, 0.0, 0.5), [e, a, a + Vector3(0, 0.95, 0), e + Vector3(0, 0.95, 0)], s * k * o)
			poly("", "plain", [e - Vector3(0, 0.3, 0), a - Vector3(0, 0.5, 0), a, e], s * k * o, LOG_D.lightened(0.08))
		if lod == 0:
			pole(e - Vector3(0, 0.6, 0), e + Vector3(0, 1.1, 0), 0.11, 0.1, 4, SHED, true)


## Ridged roof whose slopes bend outwards at the eaves. along_x: the ridge runs along x.
func swept_roof(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, along_x: bool, mat: String, col: Color, over := 0.5) -> void:
	var a0 := (x0 if along_x else z0) - over
	var a1 := (x1 if along_x else z1) + over
	var mid := (z0 + z1) / 2.0 if along_x else (x0 + x1) / 2.0
	var half := (z1 - z0) / 2.0 if along_x else (x1 - x0) / 2.0
	var at := func(along: float, across: float, y: float) -> Vector3: return Vector3(along, y, mid + across) if along_x else Vector3(mid + across, y, along)
	var rise := top - eave
	var line := [Vector2(half + over, eave - rise * 0.14), Vector2(half * 0.62, eave + rise * 0.30), Vector2(0.0, top)] if lod == 0 else [Vector2(half + over, eave - rise * 0.14), Vector2(0.0, top)]
	var board := LOG_D.lightened(0.14)
	for s: float in [-1.0, 1.0]:
		var l := a0 if (s > 0) == along_x else a1
		var r := a1 if (s > 0) == along_x else a0
		var out: Vector3 = at.call(0.0, s, 1.0) - at.call(0.0, 0.0, 0.0)
		var run := 0.0
		for i in line.size() - 1:
			var p: Vector2 = line[i]
			var q: Vector2 = line[i + 1]
			var c := [at.call(l, p.x * s, p.y), at.call(r, p.x * s, p.y), at.call(r, q.x * s, q.y), at.call(l, q.x * s, q.y)]
			if mat == "patina":
				var parts := 3 if lod == 0 else 2
				for k in parts:
					var f := float(k) / parts
					var g := float(k + 1) / parts
					var cell := Rect2(PATINA.position + Vector2(0, 0 if i == 1 or lod > 0 else 40), Vector2(PATINA.size.x, PATINA.size.y - (0 if lod > 0 else 40)))
					pic(cell, [c[0].lerp(c[1], f), c[0].lerp(c[1], g), c[3].lerp(c[2], g), c[3].lerp(c[2], f)], out, false, "villasolid", col)
			else:
				var long := p.distance_to(q)
				var w := absf(a1 - a0) / float(PER[mat])
				poly("", mat, c, out, col, [Vector2(0, -run), Vector2(w, -run), Vector2(w, -run - long / float(PER[mat])), Vector2(0, -run - long / float(PER[mat]))])
				run += long / float(PER[mat])
			if lod > 0:
				continue
			var d := Vector3(0, -0.22, 0)
			poly("", "plain", c.map(func(v: Vector3) -> Vector3: return v + d), -out, board.darkened(0.3))
			for e: Array in [[a0, -1.0], [a1, 1.0]]:
				var o: Vector3 = Vector3(e[1], 0, 0) if along_x else Vector3(0, 0, e[1])
				var u: Vector3 = at.call(e[0], p.x * s, p.y) + o * 0.04
				var v: Vector3 = at.call(e[0], q.x * s, q.y) + o * 0.04
				poly("", "plain", [u, v, v + d * 1.4, u + d * 1.4], o, board)
			if i == 0:
				poly("", "plain", [c[0], c[1], c[1] + d, c[0] + d], out * Vector3(1, 0, 1), board)
	if lod == 0:     # the ridge beam lifts at both ends
		var m := (a0 + a1) / 2.0
		for e: float in [a0 - 0.15, a1 + 0.15]:
			pole(at.call(m, 0.0, top), at.call(e, 0.0, top + 0.28), 0.17, 0.2, 4, board, true)


## Round roof in rows: [radius, height] from the eave to the tip. Every panel shows the whole cell.
func round_roof(c: Vector2, rows: Array, n: int, cell: Rect2, mat: String, col := Color.WHITE, turn := 0.0) -> void:
	for k in rows.size() - 1:
		for i in n:
			var a := 360.0 * i / n + turn
			var z := 360.0 * (i + 1) / n + turn
			var p := [at_(c, z, rows[k][0], rows[k][1]), at_(c, a, rows[k][0], rows[k][1]), at_(c, a, rows[k + 1][0], rows[k + 1][1]), at_(c, z, rows[k + 1][0], rows[k + 1][1])]
			var o := at_(Vector2.ZERO, (a + z) / 2.0, 1.0, 0.7)
			var tint := col.darkened(0.04 * (i % 2))
			if rows[k + 1][0] < 0.05:
				var r := Rect2((cell.position + Vector2.ONE) / 512.0, (cell.size - Vector2(2, 2)) / 512.0)
				poly("", mat, [p[0], p[1], p[2]], o, tint, [Vector2(r.position.x, r.end.y), r.end, Vector2(r.get_center().x, r.position.y)])
			else:
				pic(cell, p, o, false, mat, tint)


func flat_disc(c: Vector2, r: float, y: float, n: int, up: bool, col: Color, turn := 0.0) -> void:
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return at_(c, 360.0 * i / n + turn, r, y)), Vector3.UP if up else Vector3.DOWN, col)


## Vine with flowers up a trunk: from one angle and height to another.
func vine(c: Vector2, r: float, a0: float, a1: float, y0: float, y1: float, n := 3, w := 0.9) -> void:
	leaf = 1.0
	for i in n if lod == 0 else 1:
		var m := n if lod == 0 else 1
		var a := lerpf(a0, a1, float(i) / m)
		var z := lerpf(a0, a1, float(i + 1) / m)
		var u := lerpf(y0, y1, float(i) / m)
		var v := lerpf(y0, y1, float(i + 1) / m)
		pic(VINE, [at_(c, a, r, u - w / 2), at_(c, z, r, v - w / 2), at_(c, z, r, v + w / 2), at_(c, a, r, u + w / 2)], at_(Vector2.ZERO, (a + z) / 2.0, 1.0, 0.0), false, "villa")
	leaf = 0.0


func flags(a: Vector3, b_: Vector3) -> void:
	if lod > 0:
		return
	var n := (b_ - a).cross(Vector3.UP).normalized()
	pic(FLAGS, [a - Vector3(0, 0.8, 0), b_ - Vector3(0, 0.8, 0), b_, a], n, true, "villa")


## Window box with flowers.
func flower_box(f: Dictionary, u0: float, u1: float, y: float) -> void:
	poly("", "wood", [P(f, u0, y, 0.42), P(f, u1, y, 0.42), P(f, u1, y + 0.35, 0.42), P(f, u0, y + 0.35, 0.42)], f.n, Color.WHITE)
	pic(ROSES, [P(f, u0 - 0.05, y + 0.05, 0.5), P(f, u1 + 0.05, y + 0.05, 0.5), P(f, u1, y + 0.65, 0.3), P(f, u0, y + 0.65, 0.3)], f.n + Vector3.UP, false, "hall")


## A tuft of flowers on the ground or on a root, seen from every side.
func posy(at: Vector3, w: float, h: float, turn := 0.0) -> void:
	for k in 2 if lod == 0 else 1:
		var d := at_(Vector2.ZERO, turn + 90.0 * k, w / 2.0, 0.0)
		for s: float in [-1.0, 1.0]:
			pic(part_of(FLOWER_BED, 0.5 * (k % 2), 0.5 * (k % 2) + 0.5), [at - d * s, at + d * s, at + d * s + Vector3(0, h, 0), at - d * s + Vector3(0, h, 0)], d.cross(Vector3.UP) * s, false, "villa")


## Swing on two ropes.
func swing(a: Vector3, b_: Vector3, y: float) -> void:
	for p: Vector3 in [a, b_]:
		pole(Vector3(p.x, y, p.z), p, 0.05, 0.05, 3, ROPE)
	var d := (b_ - a) * Vector3(1, 0, 1)
	var s := d.cross(Vector3.UP).normalized() * 0.28
	var m := (a + b_) / 2.0
	var u := d / 2.0 + d.normalized() * 0.2
	var c := [Vector3(m.x, y, m.z) - u - s, Vector3(m.x, y, m.z) + u - s, Vector3(m.x, y, m.z) + u + s, Vector3(m.x, y, m.z) - u + s]
	for k: float in [1.0, -1.0]:
		poly("", "plain", c.map(func(v: Vector3) -> Vector3: return v + Vector3(0, 0.05 * k, 0)), Vector3.UP * k, LOG.lightened(0.2 if k > 0 else -0.1))


func mushroom(at: Vector3, k: float) -> void:
	if lod > 0:
		return
	pole(at, at + Vector3(0, 0.5, 0) * k, 0.1 * k, 0.08 * k, 3, IVORY_L)
	pole(at + Vector3(0, 0.42, 0) * k, at + Vector3(0, 0.72, 0) * k, 0.36 * k, 0.1 * k, 6, Color("cc5a32"), true)


func pot(at: Vector3, k: float, green := Color("6f8f45")) -> void:
	if lod > 0:
		return
	pole(at, at + Vector3(0, 0.4, 0) * k, 0.18 * k, 0.27 * k, 5, TERRA)
	pole(at + Vector3(0, 0.36, 0) * k, at + Vector3(0, 0.95, 0) * k, 0.34 * k, 0.0, 5, green)


## Windows and doors of the villa sheet on a wall.
func villa(cell: Rect2, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d := 0.06) -> void:
	on_wall(cell, f, u0, u1, y0, y1, d, "villa")


## Simple crown for the far view.
func ball(at: Vector3, r: float) -> void:
	leaf = 1.0
	for i in 5:
		var a := 72.0 * i
		var c := Vector2(at.x, at.z)
		var o := at_(Vector2.ZERO, a + 36, 1.0, 0.0)
		var g := Color("7f9f4a").darkened(0.05 * (i % 3))
		poly("", "plain", [at_(c, a, r, at.y), at_(c, a + 72, r, at.y), Vector3(at.x, at.y + r * 0.85, at.z)], o + Vector3.UP, g)
		poly("", "plain", [at_(c, a, r, at.y), at_(c, a + 72, r, at.y), Vector3(at.x, at.y - r * 0.5, at.z)], o - Vector3.UP, g.darkened(0.3))
	leaf = 0.0
