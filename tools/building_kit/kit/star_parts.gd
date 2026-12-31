class_name StarParts
extends RelicParts
## Houses of the astrologers: domes that open for a telescope, stars and globes of brass, tiles, coloured glass, clockwork.
## No ground of its own (`free`). Pictures: source/prism_array.png (layer 49), put in the sheet by tools/make_star_layers.py.

const STAR_GORE := Rect2(0, 0, 64, 128)
const PATINA_G := Rect2(64, 0, 64, 128)
const CLOCKWORK := Rect2(128, 0, 64, 128)
const STEEL_GORE := Rect2(192, 0, 64, 128)
const LEADED_S := Rect2(256, 0, 48, 128)
const ZODIAC := Rect2(304, 0, 72, 128)
const ROSE_LIGHT := Rect2(376, 0, 48, 128)
const BOOK_ARCH := Rect2(424, 0, 56, 104)
const SUN_ROUND := Rect2(480, 0, 32, 32)
const LENS := Rect2(480, 32, 32, 32)
const MOON_LIGHT := Rect2(480, 64, 32, 64)
const TILE_WALL := Rect2(0, 128, 88, 128)
const DIAMOND_ := Rect2(88, 128, 56, 128)
const SIDE_TILE := Rect2(144, 128, 72, 128)
const TILE_FACE := Rect2(216, 128, 144, 144)      # its arch is open
const TILE_ROOM := Rect2(360, 128, 96, 96)
const TILE_SIDE := Rect2(456, 128, 40, 96)
const OAK_RAIL := Rect2(360, 224, 120, 40)
const GEAR_ART := Rect2(0, 256, 112, 112)
const HOTHOUSE := Rect2(112, 256, 56, 96)
const GREEN_GORE := Rect2(168, 256, 40, 96)
const BRICKED := Rect2(216, 272, 96, 176)
const HONEY_S := Rect2(312, 272, 160, 80)
const SLATE_FACE := Rect2(472, 272, 40, 96)
const DENTIL_S := Rect2(312, 352, 128, 32)
const ARCHWAY := Rect2(0, 384, 64, 96)
const SMALL_ARCH := Rect2(64, 384, 48, 64)
const SLIT_ := Rect2(112, 384, 24, 48)

const SAND := Color("ab9672")
const SAND_L := Color("bba783")
const BRASS_D := Color("b38a40")
const BRASS_L := Color("cfa655")
const COPPER_R := Color("96603a")
const VERDI := Color("7d9c8a")
const OAK := Color("885a3a")
const STEEL_B := Color("7c97a4")
const NIGHT_ := Color("2e2a2c")


func begin_stars() -> void:
	begin_keeps()
	sheet_ = "star"


func star_(cell: Rect2, p: Array, out: Vector3, solid := true, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "starsolid" if solid else "star", col)


func on_star(cell: Rect2, f: Dictionary, u: float, y: float, w: float, d := 0.06, h := 0.0) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + (h if h > 0.0 else w * cell.size.y / cell.size.x), d, "star")


## Round wall whose stones keep their size. unit: how wide and high one copy of the picture is.
func stone_ring(c: Vector2, r: float, y0: float, y1: float, n: int, cell: Rect2, unit: Vector2, a0 := 0.0, a1 := 360.0, col := Color.WHITE, far := SAND) -> void:
	var per := maxi(1, roundi(unit.x / (2.0 * r * sin(deg_to_rad((a1 - a0) / n / 2.0)))))
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		var q := func(y: float, e: float) -> Array: return [polar(c, r, z, y), polar(c, r, a, y), polar(c, r, a, e), polar(c, r, z, e)]
		if y0 <= 0.0 or lod == 2:
			poly("", "plain", q.call(ROOT if y0 <= 0.0 else y0, y1 if lod == 2 else 0.0), out, far)
		if lod == 2:
			continue
		var k := float(per - 1 - i % per) / per
		var m := maxi(1, ceili((y1 - y0) / unit.y - 0.3)) if lod == 0 else 1
		var h := minf(1.0, (y1 - y0) / m / unit.y)
		for j in m:
			var g := part_of(cell, k, k + 1.0 / per)
			g = Rect2(g.position + Vector2(0, g.size.y * (1.0 - h)), Vector2(g.size.x, g.size.y * h))
			star_(g, q.call(lerpf(y0, y1, float(j) / m), lerpf(y0, y1, float(j + 1) / m)), out, true, false, col)


## Plain ledge round a tower: its side and its top.
func ledge(c: Vector2, r0: float, r1: float, y0: float, y1: float, n: int, col: Color, a0 := 0.0, a1 := 360.0) -> void:
	hoop(c, r1, y0, r1, y1, n, Rect2(), 1, true, col, a0, a1)
	hoop(c, r1, y1, r0, y1 + 0.02, n, Rect2(), 1, true, col.lightened(0.16), a0, a1)


## Brackets under a ledge.
func bracket_ring(c: Vector2, r: float, o: float, y: float, h: float, n: int, a0 := 0.0, a1 := 360.0) -> void:
	if lod > 0:
		return
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		c_(part_of(CORBEL_TABLE, 0.2 * (i % 5), 0.2 * (i % 5) + 0.2), [polar(c, r + 0.04, z, y - h), polar(c, r + 0.04, a, y - h), polar(c, o, a, y), polar(c, o, z, y)], polar(O_C, 1.0, (a + z) / 2.0, -0.4), false, false, Color(0.86, 0.79, 0.66))


## Dome with a slot for a telescope that looks to local +z; call it in at_place. w: half the slot, band: width of the arches beside it,
## gores: pictures from the front to the back on the right side and on the left side.
func star_dome(r: float, h: float, w: float, band: float, gores: Array, tint: Color, edge: Color, rib: Color, back: Rect2) -> void:
	var steps: int = [5, 3, 2][lod]
	var top := acos((w + 0.14) / r) if w > 0.0 else 1.40
	var at := func(e: float, x: float, k := 0.0) -> Vector3:      # a point over the slot, e from 0 (front) to PI (back)
		var q := sqrt(maxf(0.0, (r + k) * (r + k) - x * x)) / (r + k)
		return Vector3(x, sin(e) * q * (h + k), cos(e) * q * (r + k))
	for s: float in [-1.0, 1.0]:
		var list: Array = gores[0 if s > 0.0 else 1]
		var m: int = list.size() if lod < 2 else 2
		for j in steps:
			var e0 := top * j / steps
			var e1 := top * (j + 1) / steps
			var p0 := asin(minf(1.0, w / (r * cos(e0))))
			var p1 := asin(minf(1.0, w / (r * cos(e1))))
			for i in m:
				var v := func(e: float, p: float, k: float) -> Vector3:
					var g := lerpf(p, PI - p, k)
					return Vector3(s * r * cos(e) * sin(g), h * sin(e), r * cos(e) * cos(g))
				var k0 := float(i) / m
				var k1 := float(i + 1) / m
				var p := [v.call(e0, p0, k0), v.call(e0, p0, k1), v.call(e1, p1, k1), v.call(e1, p1, k0)]
				var out: Vector3 = p[0] + p[1] + p[2] + p[3]
				if lod == 2:
					poly("", "plain", p, out, tint)
					continue
				var c: Rect2 = list[i]
				var y0 := c.end.y - 1.0 - (c.size.y - 2.0) * j / steps
				var y1 := c.end.y - 1.0 - (c.size.y - 2.0) * (j + 1) / steps
				var x0 := c.position.x + 1.5
				var x1 := c.end.x - 1.5
				if s > 0.0:
					var t := x0
					x0 = x1
					x1 = t
				x0 = c.position.x + c.end.x - x0
				x1 = c.position.x + c.end.x - x1
				poly("", "starsolid", p, out, Color.WHITE, [Vector2(x0, y0) / 512.0, Vector2(x1, y0) / 512.0, Vector2(x1, y1) / 512.0, Vector2(x0, y1) / 512.0])
				if lod == 0 and i > 0:      # rib between two panels
					var a: Vector3 = v.call(e0, p0, k0) * 1.015
					var b_: Vector3 = v.call(e1, p1, k0) * 1.015
					var side := (b_ - a).cross(a).normalized() * 0.1
					poly("", "plain", [a - side, a + side, b_ + side * 0.7, b_ - side * 0.7], a, rib)
	if w <= 0.0:
		return
	var n: int = [10, 6, 4][lod]
	var open := n / 2
	for j in n:
		var e0 := PI * j / n
		var e1 := PI * (j + 1) / n
		var m := (e0 + e1) / 2.0
		var out := Vector3(0, sin(m), cos(m))
		if j < open:
			poly("", "plain", [at.call(e0, -w, -0.7), at.call(e0, w, -0.7), at.call(e1, w, -0.7), at.call(e1, -w, -0.7)], out, NIGHT_.lightened(0.07 * (1.0 - float(j) / open)))
		else:
			var q := [at.call(e0, -w), at.call(e0, w), at.call(e1, w), at.call(e1, -w)]
			if lod < 2:
				var c := Rect2(back.position + Vector2(0, back.size.y * float(j - open) / (n - open)), Vector2(back.size.x, back.size.y / (n - open)))
				star_(c, [q[2], q[3], q[0], q[1]], out)
			else:
				poly("", "plain", q, out, tint)
		if lod == 2:
			continue
		for s: float in [-1.0, 1.0]:
			var x0 := w * s
			var x1 := (w + band) * s
			var up := 0.2
			poly("", "plain", [at.call(e0, x0, up), at.call(e0, x1, up), at.call(e1, x1, up), at.call(e1, x0, up)], out, edge)
			poly("", "plain", [at.call(e0, x1, up), at.call(e1, x1, up), at.call(e1, x1, -0.1), at.call(e0, x1, -0.1)], Vector3(s, 0, 0), edge.darkened(0.2))
			if j < open:
				poly("", "plain", [at.call(e0, x0, up), at.call(e1, x0, up), at.call(e1, x0, -0.7), at.call(e0, x0, -0.7)], Vector3(-s, 0, 0), edge.darkened(0.35))
			if lod == 0 and band > 0.5:       # the picture runs between two edges
				var b0 := (w + 0.15) * s
				var b1 := (w + band - 0.15) * s
				var g := Rect2(PATINA_G.position + Vector2(6, 126.0 - 126.0 * (float(j % 5) + 1.0) / 5.0), Vector2(24, 25))
				star_(g, [at.call(e0, b0, up + 0.03), at.call(e0, b1, up + 0.03), at.call(e1, b1, up + 0.03), at.call(e1, b0, up + 0.03)], out)


## Telescope that leans out of the slot; call it in at_place with star_dome. at: its middle, l: half its length.
func telescope(at: Vector3, l: float, r: float, tilt := 32.0, col := BRASS_D) -> void:
	var d := Vector3(0, sin(deg_to_rad(tilt)), cos(deg_to_rad(tilt)))
	var n: int = [7, 5, 4][lod]
	var e := at + d * l
	pole(at - d * l, at + d * l * 0.35, r * 0.78, r * 0.78, n, COPPER_R.lerp(col, 0.4))
	pole(at + d * l * 0.35, e, r, r, n, col.lightened(0.06), true)
	if lod == 0:
		for k: float in [0.3, 0.84]:
			pole(at + d * (l * k - 0.12), at + d * (l * k + 0.12), r * 1.16, r * 1.16, n, BRASS_L, true)
		var q := at + Vector3(0, r * 1.5, 0)
		pole(q - d * l * 0.4, q + d * l * 0.45, r * 0.22, r * 0.26, 4, BRASS_L, true)
	if lod < 2:
		glass_eye(e + d * 0.02, d, r * 1.02)


## Lens at the end of a tube.
func glass_eye(at: Vector3, d: Vector3, r: float) -> void:
	var s := d.cross(Vector3.UP).normalized() * r
	var t := s.cross(d).normalized() * r
	t = t if t.y > 0.0 else -t
	star_(LENS, [at + s - t, at - s - t, at - s + t, at + s + t], d, false)


## Brass ring round `at`; x, y: two directions in its plane.
func brass_ring(at: Vector3, r: float, x: Vector3, y: Vector3, w := 0.07, col := BRASS_L, many := 8) -> void:
	if lod == 2:
		return
	var n := many if lod == 0 else 5
	for i in n:
		var a := TAU * i / n
		var b_ := TAU * (i + 1) / n
		pole(at + (x * cos(a) + y * sin(a)) * r, at + (x * cos(b_) + y * sin(b_)) * r, w, w, 3, col)


func brass_foot(at: Vector3, r: float, h: float) -> void:
	var n: int = [8, 5, 4][lod]
	pole(at, at + Vector3(0, h * 0.3, 0), r, r * 0.55, n, BRASS_D)
	if lod < 2:
		pole(at + Vector3(0, h * 0.3, 0), at + Vector3(0, h, 0), r * 0.4, 0.1, 5 if lod == 0 else 3, BRASS_L)


## Star with a ring round it, or two. at: the foot of its stem.
func brass_star(at: Vector3, r: float, h: float, rings := 1) -> void:
	brass_foot(at, r * 0.95, h)
	var m := at + Vector3(0, h + r * 0.8, 0)
	var rim := func(i: int) -> Vector3:
		var a := PI / 2.0 + TAU * i / 10.0
		return m + Vector3(cos(a), sin(a), 0) * r * (1.0 if i % 2 == 0 else 0.42)
	for f: float in [-1.0, 1.0]:
		var c := m + Vector3(0, 0, r * 0.26 * f)
		if lod == 2:
			poly("", "plain", [rim.call(0), rim.call(3), rim.call(7)], Vector3(0, 0, f), BRASS_L)
			continue
		for i in 10:
			poly("", "plain", [rim.call(i), rim.call(i + 1), c], Vector3(0, 0, f), BRASS_L.lightened(0.12) if i % 2 == 0 else BRASS_D)
	if lod == 0:
		var u := Vector3(0, 0, 1)
		brass_ring(m, r * 1.1, Vector3(0.94, 0.34, 0), u)
		bud(m + Vector3(0.94, 0.34, 0) * r * 1.1, 0.14, BRASS_L)
		if rings > 1:
			brass_ring(m, r * 1.1, Vector3(0.80, -0.60, 0), u)
			bud(m - Vector3(0.80, -0.60, 0) * r * 1.1, 0.14, BRASS_L)


## Globe of brass rings with an arrow through it.
func globe(at: Vector3, r: float, h: float, sun := false) -> void:
	brass_foot(at, r * 1.05, h)
	var m := at + Vector3(0, h + r, 0)
	if lod == 2 or (lod == 1 and not sun):
		pole(m - Vector3(0, r, 0), m, 0.1, r * 0.8, 4, BRASS_D)
		pole(m, m + Vector3(0, r, 0), r * 0.8, 0.0, 4, BRASS_L)
		return
	brass_ring(m, r, Vector3.RIGHT, Vector3.UP, 0.08, BRASS_L, 8 if sun else 7)
	brass_ring(m, r, Vector3.RIGHT, Vector3(0, 0.12, 1).normalized(), 0.09, BRASS_L, 8 if sun else 7)
	if lod == 0:
		if sun:
			brass_ring(m, r * 0.96, Vector3(0, 0.6, 0.8), Vector3(0.6, 0.64, -0.48), 0.07, BRASS_D)
		var d := Vector3(0.74, 0.66, 0.1).normalized() * r * 1.4
		pole(m - d, m + d, 0.05, 0.05, 3, BRASS_L)
		pole(m + d, m + d * 1.2, 0.14, 0.0, 4, BRASS_L)
	pole(m - Vector3(0, r * 0.3, 0), m, 0.05, r * 0.3, 4, BRASS_L)
	pole(m, m + Vector3(0, r * 0.3, 0), r * 0.3, 0.05, 4, BRASS_L.lightened(0.15))
	if sun:
		gold_sun(m + Vector3(0, r + r * 0.75, 0), r * 0.42)


## Gear of brass standing off a wall. at: the middle of its face, d: where it looks.
func gear(at: Vector3, d: Vector3, r: float, thick := 0.4, axle := true) -> void:
	if lod == 2:
		return
	var s := d.cross(Vector3.UP).normalized()
	var t := Vector3.UP
	var n := 12 if lod == 0 and axle else 6
	for i in n:
		var a := TAU * i / n
		var b_ := TAU * (i + 1) / n
		var p := at + (s * cos(a) + t * sin(a)) * r * 0.86
		var q := at + (s * cos(b_) + t * sin(b_)) * r * 0.86
		poly("", "plain", [p, q, q - d * thick, p - d * thick], p + q - at * 2.0, BRASS_D.darkened(0.25 if i % 2 == 0 else 0.4))
	star_(GEAR_ART, [at + (s - t) * r, at + (-s - t) * r, at + (-s + t) * r, at + (s + t) * r], d, false)
	if lod == 0 and axle:       # the axle comes out of the picture
		var h := at + (-s * 0.32 - t * 0.12) * r
		pole(h, h + d * 0.35, r * 0.2, r * 0.17, 6, BRASS_D, true)
		pole(h + d * 0.35, h + d * 0.6, r * 0.08, r * 0.06, 4, BRASS_L)


## Copper pipe along points.
func pipe(p: Array, r := 0.13, col := COPPER_R) -> void:
	if lod > 0:
		return
	for i in p.size() - 1:
		pole(p[i], p[i + 1], r, r, 4, col)


## Wooden railing between two points, seen from both sides.
func oak_rail(a: Vector3, b_: Vector3, h := 1.0) -> void:
	if lod == 2:
		return
	var l := a.distance_to(b_)
	var n := maxi(1, roundi(l / (h * 3.0)))
	var k := minf(1.0, l / (h * 3.0) / n)
	for i in n:
		var p := a.lerp(b_, float(i) / n)
		var q := a.lerp(b_, float(i + 1) / n)
		star_(part_of(OAK_RAIL, 0.0, k), [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), false, true)


func rail_post(at: Vector3, h := 1.2, light := false) -> void:
	if lod > 0:
		return
	block("plain", at.x - 0.17, at.x + 0.17, at.y - 0.1, at.y + h, at.z - 0.17, at.z + 0.17, OAK, OAK.lightened(0.2))
	if light:
		var p := at + Vector3(0, h, 0)
		pole(p, p + Vector3(0, 0.42, 0), 0.10, 0.2, 4, FIRE)
		pole(p + Vector3(0, 0.42, 0), p + Vector3(0, 0.72, 0), 0.27, 0.0, 4, BRASS_D.darkened(0.3))


## Eight-sided turret with a slate cap, a brass ball and slits. low: it has a battlement and stays open instead.
func turret(c: Vector2, r: float, y: float, h: float, low := false) -> void:
	var n: int = [8, 6, 4][lod]
	stone_ring(c, r, 0.0, y, n, BRICKED, Vector2(2.9, 5.2), 22.5, 382.5)
	if lod == 0:
		hoop(c, r + 0.24, -0.6, r, 1.0, n, Rect2(), 1, true, SAND_L.darkened(0.05), 22.5, 382.5)
	var o := r + 0.2
	if lod < 2:
		hoop(c, r, y - 2.35, o, y - 2.0, n, Rect2(), 1, true, SAND.darkened(0.15), 22.5, 382.5)
		hoop(c, o, y - 2.0, o, y, n, Rect2(), 1, true, SAND_L.darkened(0.06), 22.5, 382.5)
	for i in n:
		if lod == 0 and i % 2 == 1:
			on_round(SLIT_, c, o * cos(PI / n) + 0.03, 45.0 * (i + 1), y - 1.75, 0.7, 1.4, "star")
			if i % 4 == 1:
				on_round(SLIT_, c, r * cos(PI / n) + 0.03, 45.0 * (i + 1), y * 0.42, 0.65, 1.3, "star")
	if low:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(c, o, 360.0 * i / n + 22.5, y)), Vector3.UP, SAND.darkened(0.05))
		for i in n if lod == 0 else 0:
			var a := polar(c, o - 0.18, 360.0 * i / n + 22.5)
			var b_ := polar(c, o - 0.18, 360.0 * (i + 1) / n + 22.5)
			merlons(Vector2(a.x, a.z), Vector2(b_.x, b_.z), y, 1, 0.6, 0.34, SAND_L)
		return
	var rows := [[o + 0.35, y - 0.1], [o * 0.62, y + h * 0.36], [0.12, y + h]] if lod == 0 else [[o + 0.15, y - 0.1], [0.12, y + h]]
	for j in rows.size() - 1:
		for i in n:
			var a := 360.0 * i / n + 22.5
			var z := 360.0 * (i + 1) / n + 22.5
			var p := [polar(c, rows[j][0], z, rows[j][1]), polar(c, rows[j][0], a, rows[j][1]), polar(c, rows[j + 1][0], a, rows[j + 1][1]), polar(c, rows[j + 1][0], z, rows[j + 1][1])]
			var out := polar(O_C, 1.0, (a + z) / 2.0, 0.4)
			if lod == 2:
				poly("", "plain", p, out, Color("4a5c70"))
			else:
				var g := SLATE_FACE
				if lod == 0:
					g = Rect2(g.position + Vector2(0, 58.0 * (1 - j)), Vector2(g.size.x, 38.0 if j == 0 else 58.0))
				star_(g, p, out)
	if lod == 0:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(c, o + 0.35, 360.0 * i / n + 22.5, y - 0.1)), Vector3.DOWN, OAK.darkened(0.4))
	var t := Vector3(c.x, y + h, c.y)
	if lod == 0:
		pole(t - Vector3(0, 0.5, 0), t + Vector3(0, 0.1, 0), 0.32, 0.14, 4, BRASS_D)
		bud(t + Vector3(0, 0.3, 0), 0.24, BRASS_L)
		pole(t + Vector3(0, 0.5, 0), t + Vector3(0, 1.5, 0), 0.08, 0.0, 3, BRASS_D)
	elif lod == 1:
		pole(t - Vector3(0, 0.3, 0), t + Vector3(0, 1.2, 0), 0.22, 0.0, 3, BRASS_D)


## Glasshouse with eight sides, lamps inside and a green dome.
func hothouse(c: Vector2, r: float) -> void:
	var n: int = [8, 6, 4][lod]
	stone_ring(c, r + 0.08, 0.0, 1.0, n, HONEY_S, Vector2(7.0, 3.5), 22.5, 382.5)
	hoop(c, r + 0.08, 1.0, r - 0.1, 1.02, n, Rect2(), 1, true, SAND_L, 22.5, 382.5)
	for i in n:
		var a := 360.0 * i / n + 22.5
		var z := 360.0 * (i + 1) / n + 22.5
		star_(HOTHOUSE, [polar(c, r - 0.05, z, 1.0), polar(c, r - 0.05, a, 1.0), polar(c, r - 0.05, a, 3.9), polar(c, r - 0.05, z, 3.9)], polar(O_C, 1.0, (a + z) / 2.0))
		if lod == 0:
			var e := polar(O_C, 0.14, a + 90.0)
			var d := polar(O_C, 0.05, a)
			poly("", "plain", [polar(c, r, a, 1.0) - e + d, polar(c, r, a, 1.0) + e + d, polar(c, r, a, 3.9) + e + d, polar(c, r, a, 3.9) - e + d], d, VERDI)
	if lod < 2:
		ledge(c, r - 0.2, r + 0.16, 3.85, 4.15, n, COPPER_R, 22.5, 382.5)
	var steps: int = [3, 2, 1][lod]
	for j in steps:
		var e0 := 1.35 * j / steps
		var e1 := 1.35 * (j + 1) / steps
		for i in n:
			var a := 360.0 * i / n + 22.5
			var z := 360.0 * (i + 1) / n + 22.5
			var p := [polar(c, r * cos(e0), z, 4.15 + 2.1 * sin(e0)), polar(c, r * cos(e0), a, 4.15 + 2.1 * sin(e0)), polar(c, r * cos(e1), a, 4.15 + 2.1 * sin(e1)), polar(c, r * cos(e1), z, 4.15 + 2.1 * sin(e1))]
			var out := polar(O_C, 1.0, (a + z) / 2.0, 0.6)
			if lod == 2:
				poly("", "plain", p, out, Color("6b918d"))
			else:
				var h := GREEN_GORE.size.y / steps
				star_(Rect2(GREEN_GORE.position + Vector2(0, h * (steps - 1 - j)), Vector2(GREEN_GORE.size.x, h)), p, out)
	if lod < 2:
		pole(Vector3(c.x, 6.1, c.y), Vector3(c.x, 7.1, c.y), 0.5, 0.0, 5 if lod == 0 else 3, BRASS_L)


## Steps down from a door; local +z is out.
func stone_steps(half_: float, y: float, z0: float, run: float, many: int) -> void:
	var m := many if lod == 0 else 1
	for k in m:
		block("plain", -half_ - 0.2 * k, half_ + 0.2 * k, -0.8, y - y / m * k * 0.98, z0 - 0.3, z0 + run * (k + 1) / m, SAND.darkened(0.08), SAND_L)
