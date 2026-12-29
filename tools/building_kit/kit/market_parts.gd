class_name MarketParts
extends HallParts
## Market stalls: cloth roofs on poles, counters with goods, rugs, tents, carts. Pictures: tools/make_market_layers.py.
## Build a stall facing the front (+Z) around the origin and put it in place with `at_place`.

const GOODS := Rect2(0, 0, 256, 64)
const PLAIN_CLOTH := Rect2(0, 64, 96, 96)
const TEAL_CLOTH := Rect2(96, 64, 96, 96)
const RED_CLOTH := Rect2(192, 64, 96, 96)
const SEA_CLOTH := Rect2(288, 64, 96, 96)
const PATCHED := Rect2(384, 64, 96, 96)
const PLUM_CLOTH := Rect2(0, 160, 96, 96)
const RUNNER := Rect2(96, 160, 96, 96)     # cream with a red runner over it
const ORANGE_CLOTH := Rect2(192, 160, 96, 96)
const SUNSET := Rect2(288, 160, 96, 96)
const WOVEN := Rect2(384, 160, 96, 96)
const TENT := Rect2(0, 256, 128, 128)
const TENT_WALL := Rect2(128, 256, 128, 96)
const ENTRANCE := Rect2(256, 256, 96, 128)
const RUG_RED := Rect2(352, 256, 80, 96)
const RUG_BLUE := Rect2(432, 256, 80, 96)
const FABRICS := Rect2(0, 384, 128, 64)
const FLASKS := Rect2(128, 384, 128, 64)
const HANGING := Rect2(256, 384, 128, 48)
const JUGS := Rect2(384, 384, 128, 48)
const IRON_GATE := Rect2(0, 448, 96, 64)
const BEAMS := Rect2(96, 448, 128, 64)
const WICKER := Rect2(224, 448, 96, 48)
const COUNTER := Rect2(320, 448, 128, 64)
const CANVAS_ := Color(0.95, 0.88, 0.72)
const POLE_ := Color("8a5f3c")
const SACK := Color("cbb48c")


func m(cell: Rect2, p: Array, out: Vector3, both := false, solid := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "marketsolid" if solid else "market", col)


## Builds something around the origin and moves it: turned by `deg` (0 = it faces the front, 90 = right).
func at_place(x: float, z: float, deg: float, build: Callable, y := 0.0) -> void:
	var from := tris.size()
	build.call()
	var b_ := Basis(Vector3.UP, deg_to_rad(deg))
	for i in range(from, tris.size()):
		tris[i].p = tris[i].p.map(func(v: Vector3) -> Vector3: return b_ * v + Vector3(x, y, z))
		tris[i].n = b_ * tris[i].n


## Cloth between four corners (bottom-left, bottom-right, top-right, top-left); it sags in the middle and is seen from below too.
func cloth(cell: Rect2, p: Array, sag: float, tint := Color.WHITE, under := true) -> void:
	var n := 2 if lod == 0 and sag > 0.0 else 1
	var r := Rect2((cell.position + Vector2.ONE) / 512.0, (cell.size - Vector2(2, 2)) / 512.0)
	var spot := func(u: float, v: float) -> Vector3: return p[0].lerp(p[1], u).lerp(p[3].lerp(p[2], u), v) - Vector3(0, sag * 4.0 * maxf(u * (1.0 - u), 0.0) * (1.0 - 0.35 * v) + sag * 1.4 * v * (1.0 - v), 0)
	var uv := func(u: float, v: float) -> Vector2: return Vector2(r.position.x + r.size.x * u, r.end.y - r.size.y * v)
	var up: Vector3 = (p[1] - p[0]).cross(p[3] - p[0])
	if up.y < 0.0:
		up = -up
	for i in n:
		for j in n:
			var a := Vector2(float(i) / n, float(j) / n)
			var e := Vector2(float(i + 1) / n, float(j + 1) / n)
			var q := [Vector2(a.x, a.y), Vector2(e.x, a.y), Vector2(e.x, e.y), Vector2(a.x, e.y)]
			for t: Array in ([[0, 1, 2], [0, 2, 3]] if (i + j) % 2 == 0 else [[0, 1, 3], [1, 2, 3]]):
				var c := t.map(func(k: int) -> Vector3: return spot.call(q[k].x, q[k].y))
				var w := t.map(func(k: int) -> Vector2: return uv.call(q[k].x, q[k].y))
				poly("", "market", c, up, tint.darkened(0.03 * ((i + j) % 2)), w)
				if under and lod < 2:
					poly("", "market", c, -up, tint.darkened(0.30), w)


## Four poles of a stall; the front ones may be lower.
func posts(w: float, d: float, back: float, front: float, reach := 0.35) -> void:
	if lod == 2 and w < 1.6:     # too thin to see from afar
		return
	for c: Array in [[-w, d, front], [w, d, front], [w, -d, back], [-w, -d, back]]:
		pole(Vector3(c[0], DEEP * 0.4, c[1]), Vector3(c[0], float(c[2]) + reach, c[1]), 0.12, 0.1, 4 if lod == 0 else 3, POLE_, lod == 0)


## Stall with a cloth ridge from left to right.
func ridge_stall(w: float, d: float, eave: float, top: float, cell: Rect2, tint := Color.WHITE, cell2 := Rect2(), tint2 := Color.WHITE) -> void:
	posts(w, d, eave, eave)
	var o := 0.3
	cloth(cell, [Vector3(-w - o, eave - 0.35, d + o), Vector3(w + o, eave - 0.35, d + o), Vector3(w + o, top, 0), Vector3(-w - o, top, 0)], 0.28, tint)
	cloth(cell if cell2.size.x == 0.0 else cell2, [Vector3(w + o, eave - 0.35, -d - o), Vector3(-w - o, eave - 0.35, -d - o), Vector3(-w - o, top, 0), Vector3(w + o, top, 0)], 0.28, tint if cell2.size.x == 0.0 else tint2)
	for s: float in ([-1.0, 1.0] if lod < 2 or w > 1.6 else []):
		pole(Vector3(w * s, eave, 0), Vector3(w * s, top + 0.35, 0), 0.11, 0.1, 4 if lod == 0 else 3, POLE_)
		if lod == 0:
			pole(Vector3(w * s, eave, -d - 0.25), Vector3(w * s, eave, d + 0.25), 0.1, 0.1, 4, POLE_, true)
	if lod == 0:
		pole(Vector3(-w - 0.5, top + 0.02, 0), Vector3(w + 0.5, top + 0.02, 0), 0.09, 0.09, 4, POLE_, true)


## Stall with one cloth that slopes to the front.
func lean_stall(w: float, d: float, back: float, front: float, cell: Rect2, tint := Color.WHITE) -> void:
	posts(w, d, back, front)
	cloth(cell, [Vector3(-w - 0.2, front - 0.3, d + 0.35), Vector3(w + 0.2, front - 0.3, d + 0.35), Vector3(w + 0.1, back, -d - 0.1), Vector3(-w - 0.1, back, -d - 0.1)], 0.3, tint)


## Small tent with a point; walls on the sides given (0 front, 1 right, 2 back, 3 left).
func point_tent(w: float, eave: float, top: float, cell: Rect2, tint: Color, wall_tint: Color, closed: Array) -> void:
	posts(w, w, eave, eave, 0.1)
	var tip := Vector3(0, top, 0)
	var o := w + 0.3
	var k := [Vector3(-o, eave - 0.35, o), Vector3(o, eave - 0.35, o), Vector3(o, eave - 0.35, -o), Vector3(-o, eave - 0.35, -o)]
	var r := Rect2((cell.position + Vector2.ONE) / 512.0, (cell.size - Vector2(2, 2)) / 512.0)
	for i in 4:
		var p: Vector3 = k[i]
		var q: Vector3 = k[(i + 1) % 4]
		var out := (p + q) / 2.0 * Vector3(1, 0, 1) + Vector3.UP
		var uv := [Vector2(r.position.x, r.end.y), r.end, Vector2(r.get_center().x, r.position.y)]
		poly("", "market", [p, q, tip], out, tint.darkened(0.05 * (i % 2)), uv)
		if lod == 0:
			poly("", "market", [p, q, tip], -out, tint.darkened(0.32), uv)
		if i in closed:
			var f := frame(Vector2(p.x, p.z) * 0.9, Vector2(q.x, q.z) * 0.9, O_)
			var c := part_of(PLAIN_CLOTH, 0.0, 1.0)
			c.size.y = 78.0
			m(c, [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, eave - 0.1, 0), P(f, 0, eave - 0.1, 0)], f.n, lod < 2, true, wall_tint)
	pole(tip - Vector3(0, 0.1, 0), tip + Vector3(0, 0.45, 0), 0.13, 0.03, 4 if lod == 0 else 3, GOLD)


const O_ := Vector2.ZERO


## Counter; top: goods from above (kinds 0 to 3, side by side) or a cloth.
func counter(x: float, z: float, w: float, d: float, h: float, kinds: Array, along_x := true) -> void:
	if lod == 2 and w < 2.4:
		poly("", "plain", [Vector3(x - w / 2.0, h, z + d / 2.0), Vector3(x + w / 2.0, h, z + d / 2.0), Vector3(x + w / 2.0, h, z - d / 2.0), Vector3(x - w / 2.0, h, z - d / 2.0)], Vector3.UP, LOG)
		return
	var hx := w / 2.0 if along_x else d / 2.0
	var hz := d / 2.0 if along_x else w / 2.0
	for f in room(x - hx, x + hx, z - hz, z + hz):
		m(part_of(COUNTER, 0.0, clampf(f.len / 3.0, 0.25, 1.0)), [P(f, 0, -0.1, 0), P(f, f.len, -0.1, 0), P(f, f.len, h, 0), P(f, 0, h, 0)], f.n, false, true)
	poly("", "wood", [Vector3(x - hx, h, z + hz), Vector3(x + hx, h, z + hz), Vector3(x + hx, h, z - hz), Vector3(x - hx, h, z - hz)], Vector3.UP, Color(1.15, 1.05, 0.95))
	var n := kinds.size()
	for i in n:
		var a := (float(i) + 0.06) / n * 2.0 - 1.0
		var e := (float(i) + 0.94) / n * 2.0 - 1.0
		var p := [Vector3(x + hx * a, h + 0.05, z + hz * 0.85), Vector3(x + hx * e, h + 0.05, z + hz * 0.85), Vector3(x + hx * e, h + 0.28, z - hz * 0.75), Vector3(x + hx * a, h + 0.28, z - hz * 0.75)] if along_x else [Vector3(x + hx * 0.85, h + 0.05, z - hz * a), Vector3(x + hx * 0.85, h + 0.05, z - hz * e), Vector3(x - hx * 0.75, h + 0.28, z - hz * e), Vector3(x - hx * 0.75, h + 0.28, z - hz * a)]
		if kinds[i] is int:
			m(part_of(GOODS, 0.25 * kinds[i], 0.25 * kinds[i] + 0.25), p, Vector3.UP, false, true)
		else:
			m(kinds[i], p, Vector3.UP)


## A row of something upright: jugs, things on a cord.
func row_of(cell: Rect2, a: Vector3, b_: Vector3, h: float) -> void:
	m(cell, [a, b_, b_ + Vector3(0, h, 0), a + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), true)


func sack(at: Vector3, k: float, inside_ := Color("e8dcc0")) -> void:
	var n := 6 if lod == 0 else 4
	pole(at, at + Vector3(0, 0.45, 0) * k, 0.36 * k, 0.42 * k, n, SACK.darkened(0.08))
	pole(at + Vector3(0, 0.45, 0) * k, at + Vector3(0, 0.78, 0) * k, 0.42 * k, 0.28 * k, n, SACK)
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return at + Vector3(cos(TAU * (i + 0.5) / n) * 0.28 * k, 0.77 * k, sin(TAU * (i + 0.5) / n) * 0.28 * k)), Vector3.UP, inside_)


func basket(at: Vector3, r: float, h: float, kind: int) -> void:
	var n := 6 if lod == 0 else 4
	for i in n:
		var a := TAU * i / n
		var z := TAU * (i + 1) / n
		var p := Vector3(cos(a), 0, sin(a))
		var q := Vector3(cos(z), 0, sin(z))
		m(part_of(WICKER, 0.0, 0.4), [at + q * r * 0.8, at + p * r * 0.8, at + p * r + Vector3(0, h, 0), at + q * r + Vector3(0, h, 0)], p + q, false, true)
	var c := part_of(GOODS, 0.25 * kind, 0.25 * kind + 0.25).get_center()
	poly("", "marketsolid", range(n).map(func(i: int) -> Vector3: return at + Vector3(cos(TAU * i / n) * r * 0.94, h * 0.92, sin(TAU * i / n) * r * 0.94)), Vector3.UP, Color.WHITE, range(n).map(func(i: int) -> Vector2: return (c + Vector2(cos(TAU * i / n), sin(TAU * i / n)) * 20.0) / 512.0))


## Rolled carpet that leans or lies.
func roll(a: Vector3, b_: Vector3, r: float, col: Color) -> void:
	pole(a, b_, r, r, 6 if lod == 0 else 4, col, true)


func rug(cell: Rect2, x0: float, x1: float, z0: float, z1: float, y := 0.09) -> void:
	m(cell, [Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0)], Vector3.UP)


## Cart with two wheels around the origin, shafts to the front.
func cart(load_: Color, hood := false) -> void:
	for f in room(-0.8, 0.8, -1.2, 1.0):
		wall("wood", f, 0.65, 1.3)
	poly("", "plain", [Vector3(-0.75, 1.2, 0.95), Vector3(0.75, 1.2, 0.95), Vector3(0.75, 1.32, -1.15), Vector3(-0.75, 1.32, -1.15)], Vector3.UP, load_)
	for s: float in [-1.0, 1.0]:
		crop(WHEEL, [Vector3(0.95 * s, 0.0, 0.75 * s), Vector3(0.95 * s, 0.0, -0.75 * s), Vector3(0.95 * s, 1.5, -0.75 * s), Vector3(0.95 * s, 1.5, 0.75 * s)], Vector3(s, 0, 0), true)
		if lod == 0:
			pole(Vector3(0.6 * s, 0.75, 0.9), Vector3(0.6 * s, 0.35, 2.4), 0.07, 0.06, 3, POLE_)
	if hood:
		var n := 5 if lod == 0 else 3
		for i in n:
			var a := PI * i / n
			var z := PI * (i + 1) / n
			var p := Vector3(cos(a) * 0.9, 1.2 + sin(a) * 1.15, 0)
			var q := Vector3(cos(z) * 0.9, 1.2 + sin(z) * 1.15, 0)
			poly("", "plain", [p + Vector3(0, 0, 1.0), q + Vector3(0, 0, 1.0), q - Vector3(0, 0, 1.25), p - Vector3(0, 0, 1.25)], (p + q) / 2.0 - Vector3(0, 1.0, 0), Color("e6d9b8").darkened(0.05 * (i % 2)))
		for z: Array in [[1.0, 1.0], [-1.25, -1.0]]:
			poly("", "plain", range(n + 1).map(func(i: int) -> Vector3: return Vector3(cos(PI * i / n) * 0.9, 1.2 + sin(PI * i / n) * 1.15, z[0])), Vector3(0, 0, z[1]), Color("7d6a50"))


## Fence of rails or beams between posts along a line, closed picture by picture.
func fence_line(line: Array, cell: Rect2, mat: String, h: float, post := POLE_, r := 0.13) -> void:
	for i in line.size() - 1:
		var p := v3(line[i], 0.0)
		var q := v3(line[i + 1], 0.0)
		var up := Vector3(0, h, 0)
		pic(part_of(cell, 0.0, 0.5) if mat == "crops" else cell, [p, q, q + up, p + up], (q - p).cross(Vector3.UP), true, mat)
	if lod == 2:
		return
	for v: Vector2 in line:
		pole(v3(v, DEEP * 0.4), v3(v, h + 0.2), r, r * 0.9, 4 if lod == 0 else 3, post, true)


## Trodden ground with an uneven edge of its own.
func ground_(radii: Array, col: Color, seed_: int, y := 0.04) -> void:
	rng.seed = seed_
	var n := radii.size()
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var p := polar(O_, radii[i], a, y)
		var q := polar(O_, radii[(i + 1) % n], z, y)
		poly("", "plain", [Vector3(0, y, 0), p, q], Vector3.UP, col.lerp(col.lightened(0.10), rng.randf()))
		poly("", "plain", [p + Vector3(0, DEEP, 0), q + Vector3(0, DEEP, 0), q, p], p + q, col.darkened(0.25))


func lamp_post(x: float, z: float, h: float, dir: Vector3) -> void:
	pole(Vector3(x, DEEP * 0.4, z), Vector3(x, h, z), 0.12, 0.11, 4 if lod == 0 else 3, POLE_, true)
	if lod == 0:
		pole(Vector3(x, h - 0.25, z), Vector3(x, h - 0.15, z) + dir * 0.75, 0.07, 0.07, 3, POLE_)
	lamp(Vector3(x, h - 0.95, z) + dir * 0.65)


func bunting(a: Vector3, b_: Vector3) -> void:
	if lod > 0:
		return
	pic(Rect2(288, 448, 128, 40), [a - Vector3(0, 0.75, 0), b_ - Vector3(0, 0.75, 0), b_, a], (b_ - a).cross(Vector3.UP), true, "villa")
