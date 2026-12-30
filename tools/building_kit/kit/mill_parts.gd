class_name MillParts
extends BarracksParts
## Mills: sails, water wheels, a flume, a ring of stones around the wheel's pool, round towers that grow narrower. No ground of their own
## (`free`): walls go on under the land. Pictures: tools/make_mill_layers.py.

const SAIL_LONG := Rect2(0, 0, 64, 256)      # tip at the top
const SAIL_SHORT := Rect2(64, 0, 48, 192)
const OLD_PLASTER := Rect2(112, 0, 192, 128)
const FIELD_STONES := Rect2(304, 0, 192, 128)
const MOSS_TILES := Rect2(112, 128, 192, 128)
const PLANKS_ := Rect2(304, 128, 112, 128)
const SHAKES := Rect2(416, 128, 96, 128)
const BIG_WHEEL := Rect2(0, 256, 160, 160)
const BUCKETS := Rect2(0, 416, 128, 32)
const OPEN_TOP := Rect2(160, 256, 96, 96)
const BRICK_WINDOW := Rect2(256, 256, 56, 80)
const SHUTTER_WINDOW := Rect2(312, 256, 88, 72)
const DARK_WINDOW := Rect2(400, 256, 48, 64)
const RUSHES := Rect2(448, 256, 64, 80)
const BRACED_SIDE := Rect2(160, 352, 64, 96)
const LEADED_SIDE := Rect2(224, 352, 64, 96)
const PLANK_GABLE := Rect2(288, 352, 192, 112)
const PLANK_DORMER := Rect2(160, 448, 64, 64)
const WHEAT := Rect2(0, 448, 160, 64)
const HATCH := Rect2(224, 464, 64, 48)
const SAILCLOTH := Color("ddcfae")
const FIELD_ := Color("a29a8b")
const RED_ROOF := Color("b5543c")


func e_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "millsolid" if solid else "mill", col)


func on_e(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.05, solid := false) -> void:
	on_wall(cell, f, u - w / 2, u + w / 2, y0, y1, d, "millsolid" if solid else "mill")


## Round wall that may grow narrower: r0 at y0, r1 at y1. The picture goes round `turns` times. Without a cell it is plain.
func cone(c: Vector2, r0: float, r1: float, y0: float, y1: float, n: int, col: Color, cell := Rect2(), turns := 3, first := 0.0) -> void:
	var per := maxi(1, n / turns)
	for i in n:
		var a := 360.0 * i / n + first
		var z := 360.0 * (i + 1) / n + first
		var p := [polar(c, r0, z, y0), polar(c, r0, a, y0), polar(c, r1, a, y1), polar(c, r1, z, y1)]
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		if cell.size.x > 0.0 and lod < 2:
			var k := float(per - 1 - i % per) / per
			e_(part_of(cell, k, k + 1.0 / per), p, out, true, false, col)
		else:
			poly("", "plain", p, out, col)


## A picture on such a wall, in the middle of the side that looks to `deg`. r: the wall's radius at the picture's foot and head.
func on_cone(cell: Rect2, c: Vector2, r: Vector2, n: int, deg: float, w: float, y0: float, y1: float, sheet := "mill", d := 0.07) -> void:
	if lod == 2:
		return
	var k := cos(PI / n)
	var s := polar(O_C, w / 2.0, deg - 90.0)
	var a := polar(c, r.x * k + d, deg, y0)
	var b_ := polar(c, r.y * k + d, deg, y1)
	pic(cell, [a - s, a + s, b_ + s, b_ - s], polar(O_C, 1.0, deg), false, sheet)


## Four sails around `hub`; they look along `dir`. reach: from the hub to a tip, w: width of a sail.
func sails(hub: Vector3, dir: Vector3, cell: Rect2, reach: float, w: float, spar: float, back: float) -> void:
	var u := Vector3.UP.cross(dir).normalized()
	if lod < 2:
		pole(hub - dir * back, hub + dir * 0.35, 0.3, 0.26, 6 if lod == 0 else 4, OAK_B.darkened(0.1), true)
	for k in 4:
		var a := deg_to_rad(45.0 + 90.0 * k)
		var e := u * cos(a) + Vector3.UP * sin(a)
		var s := e.cross(dir)
		var l := -s * w * spar
		var r := s * w * (1.0 - spar)
		if lod == 2:
			for o: float in [1.0, -1.0]:
				poly("", "plain", [hub + e * 0.8 - s * w * 0.15, hub + e * 0.8 + s * w * 0.4, hub + e * reach + s * w * 0.4, hub + e * reach - s * w * 0.15], dir * o, SAILCLOTH if o > 0 else SAILCLOTH.darkened(0.12))
			continue
		var tilt := dir * w * 0.12      # sails stand a little askew, to catch the wind
		e_(cell, [hub + l - tilt, hub + r + tilt, hub + e * reach + r + tilt, hub + e * reach + l - tilt], dir, false, true)
		if lod == 0:
			pole(hub, hub + e * reach * 0.97, 0.15, 0.09, 3, OAK_B)


## Water wheel whose axle runs along X, from x0 to x1.
func water_wheel(x0: float, x1: float, y: float, z: float, r: float) -> void:
	var c := Vector3(0, y, z)
	var rim := func(a: float, k: float, x: float) -> Vector3: return c + Vector3(x, sin(a) * r * k, cos(a) * r * k)
	if lod == 2:
		for q: Array in [[x0, -1.0], [x1, 1.0]]:
			poly("", "plain", range(6).map(func(i: int) -> Vector3: return rim.call(TAU * i / 6, 1.0, q[0])), Vector3(q[1], 0, 0), OAK_B.lightened(0.05))
		for i in 6:
			poly("", "plain", [rim.call(TAU * i / 6, 1.0, x0), rim.call(TAU * i / 6, 1.0, x1), rim.call(TAU * (i + 1) / 6, 1.0, x1), rim.call(TAU * (i + 1) / 6, 1.0, x0)], rim.call(TAU * (i + 0.5) / 6, 1.0, 0.0) - c, OAK_B.darkened(0.12))
		return
	for x: float in [x0, x1]:
		e_(BIG_WHEEL, [Vector3(x, y - r, z + r), Vector3(x, y - r, z - r), Vector3(x, y + r, z - r), Vector3(x, y + r, z + r)], Vector3(1.0 if x == x1 else -1.0, 0, 0), false, true)
	var n := 14 if lod == 0 else 8
	for i in n:
		var a := TAU * i / n
		var b_ := TAU * (i + 1) / n
		var k := 0.93 if lod == 0 else 0.98
		var p := [rim.call(a, k, x0), rim.call(b_, k, x0), rim.call(b_, k, x1), rim.call(a, k, x1)]
		var out: Vector3 = rim.call((a + b_) / 2, 1.0, 0.0) - c
		var half_ := part_of(BUCKETS, 0.0, 0.5)
		e_(half_, p, out, true)
		if lod == 0:
			e_(half_, p.map(func(v: Vector3) -> Vector3: return Vector3(v.x, y + (v.y - y) * 0.9, z + (v.z - z) * 0.9)), -out, true, false, Color(0.8, 0.76, 0.74))
	pole(Vector3(x0 - 0.8, y, z), Vector3(x1 + 0.9, y, z), 0.32, 0.32, 6 if lod == 0 else 4, OAK_B.darkened(0.12), true)


## Pillar of field stones that carries the axle; it goes on under the land.
func axle_pier(x0: float, x1: float, z: float, half_: float, y: float) -> void:
	if lod == 2:
		return
	var a := room(x0, x1, z - half_, z + half_)
	var t := room(x0 + 0.15, x1 - 0.15, z - half_ * 0.62, z + half_ * 0.62)
	var part := Rect2(FIELD_STONES.position, FIELD_STONES.size * Vector2(0.34, 0.9))
	for i in 4:
		e_(part, [P(a[i], 0, 0, 0), P(a[i], a[i].len, 0, 0), P(t[i], t[i].len, y, 0), P(t[i], 0, y, 0)], a[i].n, true)
		poly("", "plain", [P(a[i], 0, ROOT, 0), P(a[i], a[i].len, ROOT, 0), P(a[i], a[i].len, 0, 0), P(a[i], 0, 0, 0)], a[i].n, FIELD_.darkened(0.1))
	poly("", "plain", t.map(func(f: Dictionary) -> Vector3: return P(f, 0, y, 0)), Vector3.UP, FIELD_.lightened(0.2))


## Pool inside a ring of stones, so that the water stays level on any land. It is the only thing here that lies on the ground.
func pool_(c: Vector2, rx: float, rz: float, h: float) -> void:
	var n := 12 if lod == 0 else 8
	var at := func(i: int, k: float, y: float) -> Vector3: return Vector3(c.x + cos(TAU * i / n) * (rx - k), y, c.y + sin(TAU * i / n) * (rz - k))
	if lod == 2:
		return
	for i in n:
		var out := Vector3(cos(TAU * (i + 0.5) / n), 0, sin(TAU * (i + 0.5) / n))
		e_(Rect2(FIELD_STONES.position + Vector2(48 * (i % 4), 0), Vector2(48, 24)), [at.call(i + 1, 0, 0.0), at.call(i, 0, 0.0), at.call(i, 0.05, h), at.call(i + 1, 0.05, h)], out, true)
		poly("", "plain", [at.call(i + 1, 0, ROOT), at.call(i, 0, ROOT), at.call(i, 0, 0.0), at.call(i + 1, 0, 0.0)], out, FIELD_.darkened(0.1))
		poly("", "plain", [at.call(i, 0.05, h), at.call(i + 1, 0.05, h), at.call(i + 1, 0.5, h), at.call(i, 0.5, h)], Vector3.UP, FIELD_.lightened(0.22 if i % 2 == 0 else 0.12))
		if lod == 0:
			poly("", "plain", [at.call(i, 0.5, h - 0.35), at.call(i + 1, 0.5, h - 0.35), at.call(i + 1, 0.5, h), at.call(i, 0.5, h)], -out, FIELD_.darkened(0.2))
	poly("", "water", range(n).map(func(i: int) -> Vector3: return at.call(i, 0.45, h - 0.3)), Vector3.UP)


## Wooden channel on trestles, along Z from z0 (closed) to z1 (open), with water in it.
func flume(x0: float, x1: float, y: float, z0: float, z1: float, trestles: Array) -> void:
	if lod == 2:
		block("plain", x0, x1, y - 0.2, y + 0.6, z0, z1, OAK_B, Color("8fb9c4"))
		return
	for q: Array in [[x0, -1.0], [x1, 1.0]]:
		var o := Vector3(q[1], 0, 0)
		for s: float in [1.0, -1.0] if lod == 0 else [1.0]:
			var x: float = q[0] + (0.0 if s > 0 else -0.16 * q[1])
			quad("wood", Rect2(0, 0, (z1 - z0) / 3.2, 0.3), [Vector3(x, y - 0.25, z0), Vector3(x, y - 0.25, z1), Vector3(x, y + 0.7, z1), Vector3(x, y + 0.7, z0)], o * s, Color(1.0, 0.86, 0.74))
		if lod == 0:
			poly("", "plain", [Vector3(q[0], y + 0.7, z0), Vector3(q[0], y + 0.7, z1), Vector3(q[0] - 0.16 * q[1], y + 0.7, z1), Vector3(q[0] - 0.16 * q[1], y + 0.7, z0)], Vector3.UP, OAK_B.lightened(0.25))
	poly("", "plain", [Vector3(x0, y - 0.25, z0), Vector3(x1, y - 0.25, z0), Vector3(x1, y + 0.7, z0), Vector3(x0, y + 0.7, z0)], Vector3(0, 0, -1), OAK_B)
	poly("", "plain", [Vector3(x0, y - 0.25, z0), Vector3(x1, y - 0.25, z0), Vector3(x1, y - 0.25, z1), Vector3(x0, y - 0.25, z1)], Vector3.DOWN, OAK_B.darkened(0.3))
	poly("", "water", [Vector3(x0, y + 0.42, z0), Vector3(x1, y + 0.42, z0), Vector3(x1, y + 0.42, z1), Vector3(x0, y + 0.42, z1)], Vector3.UP)
	for z: float in trestles:
		for x: float in [x0, x1]:
			leg(x, z, y - 0.2, 0.2)
		if lod == 0:
			pole(Vector3(x0 - 0.35, y - 0.4, z), Vector3(x1 + 0.35, y - 0.4, z), 0.17, 0.17, 4, OAK_B, true)
			pole(Vector3(x0, y - 2.9, z), Vector3(x1, y - 0.6, z), 0.1, 0.1, 3, OAK_B)


## Falling water along a line of points, as wide as x0 to x1. Both sides show.
func pour(points: Array, x0: float, x1: float, out := Vector3(0, 0, 1)) -> void:
	if lod == 2:
		return
	var mid := Vector3((x0 + x1) / 2, 0, 0)
	falls(points.map(func(v: Vector3) -> Vector3: return v + mid), Vector3((x1 - x0) / 2, 0, 0), out)


## Boarded loft on a roof: front at z = 0, looking to +Z (use at_place).
func loft(w: float, y0: float, y1: float, top: float, back: float, roof_: Rect2, front_ := PLANKS_) -> void:
	var r := room(-w / 2, w / 2, -back, 0.0)
	if lod == 2:
		return
	on_e(front_, r[0], w / 2, w, y0, y1, 0.0, true)
	gable(Rect2(PLANKS_.position, Vector2(56, 40)), "millsolid", r[0], y1, top)
	for i: int in [1, 3]:
		poly("", "plain", [P(r[i], 0, y0, 0), P(r[i], r[i].len, y0, 0), P(r[i], r[i].len, y1, 0), P(r[i], 0, y1, 0)], r[i].n, OAK_B.lightened(0.12))
	ridged(-w / 2, w / 2, -back - 0.8, 0.0, y1, top, false, Rect2(roof_.position, roof_.size * 0.5), 0.3, [1.0], OAK_B, 1, "millsolid", OAK_B)


## Boarded or stone storey of a house. `cell` covers `per` units.
func clad(f: Dictionary, y0: float, y1: float, cell: Rect2, per: float, far: Color) -> void:
	if lod == 2:
		poly("", "plain", [P(f, 0, y0 if y0 > 0.0 else ROOT, 0), P(f, f.len, y0 if y0 > 0.0 else ROOT, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n, far)
		return
	if y0 <= 0.0:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, far.darkened(0.08))
	var n := maxi(1, roundi(f.len / per))
	for i in n:
		e_(cell, [P(f, f.len * i / n, y0, 0), P(f, f.len * (i + 1) / n, y0, 0), P(f, f.len * (i + 1) / n, y1, 0), P(f, f.len * i / n, y1, 0)], f.n, true)


## Beam along a wall.
func beam_(f: Dictionary, y: float, h := 0.4) -> void:
	if lod < 2:
		poly("", "plain", [P(f, 0, y, 0.07), P(f, f.len, y, 0.07), P(f, f.len, y + h, 0.07), P(f, 0, y + h, 0.07)], f.n, OAK_B.lightened(0.05))


func rushes(x: float, z: float, h := 1.9) -> void:
	if lod < 2:
		crossed(RUSHES, Vector3(x, -0.15, z), h * 0.8, h, x * 40.0, "mill")


## Wheelbarrow; it looks along +X.
func barrow() -> void:
	if lod > 0:
		return
	var f := room(-0.8, 0.8, -0.5, 0.5)
	var t := room(-1.0, 1.05, -0.65, 0.65)
	for i in 4:
		poly("", "wood", [P(f[i], 0, 0.6, 0), P(f[i], f[i].len, 0.6, 0), P(t[i], t[i].len, 1.25, 0), P(t[i], 0, 1.25, 0)], f[i].n, Color(1.0, 0.86, 0.74), [Vector2(0, 0.2), Vector2(0.4, 0.2), Vector2(0.4, 0), Vector2(0, 0)])
	poly("", "plain", [Vector3(-0.95, 1.05, 0.6), Vector3(1.0, 1.05, 0.6), Vector3(1.0, 1.05, -0.6), Vector3(-0.95, 1.05, -0.6)], Vector3.UP, OAK_B.darkened(0.3))
	for s: float in [-0.45, 0.45]:
		pole(Vector3(1.3, 0.45, s * 0.4), Vector3(-1.9, 0.95, s), 0.07, 0.07, 3, OAK_B)
		pole(Vector3(-0.7, -0.2, s), Vector3(-0.7, 0.7, s), 0.07, 0.07, 3, OAK_B)
	crop(WHEEL, [Vector3(0.85, -0.05, 0), Vector3(1.85, -0.05, 0), Vector3(1.85, 0.95, 0), Vector3(0.85, 0.95, 0)], Vector3(0, 0, 1), true)


## Ripe wheat with a fence around two of its sides, about 3.4 x 2.8 units, its middle at 0, 0.
func wheat() -> void:
	if lod == 2:
		return
	var many := 3 if lod == 0 else 2
	for i in many:
		var z := lerpf(-1.1, 1.1, (i + 0.5) / many)
		e_(WHEAT, [Vector3(-1.5, -0.1, z), Vector3(1.5, -0.1, z), Vector3(1.5, 1.7, z), Vector3(-1.5, 1.7, z)], Vector3(0, 0.3, 1), false, true)
		var x := lerpf(-1.5, 1.5, (i + 0.5) / many)
		e_(part_of(WHEAT, 0.0, 0.75), [Vector3(x, -0.1, 1.1), Vector3(x, -0.1, -1.1), Vector3(x, 1.7, -1.1), Vector3(x, 1.7, 1.1)], Vector3(1, 0.3, 0), false, true)
