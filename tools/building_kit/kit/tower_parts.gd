class_name TowerParts
extends BuildingKit
## Parts that towers and timber buildings share. Pictures come from the "extras" layer (tools/make_tower_layer.py).
## Plot: 8 kit units = 1 tile, so a 1x1 building stays within -4..4. The front faces +Z. Walls start below the ground (DEEP),
## because the land under a building is not flat.

const DEEP := -2.0
const LOG := Color("8b613e")
const LOG_D := Color("6b4a30")
const ROCK := Color("b3a78f")
const STRAW := Color("cfab5c")
const IRON := Color("6d7178")
const FIRE := Color("ffc94a")
const ROPE := Color("c7a873")
# Cells of the layer, in pixels
const THATCH := Rect2(0, 0, 320, 192)
const TIMBER_WINDOW := Rect2(320, 0, 192, 128)
const TIMBER_DOOR := Rect2(320, 128, 192, 128)
const FENCE := Rect2(0, 192, 320, 64)
const RAILING := Rect2(0, 256, 256, 64)
const BANNER := Rect2(256, 256, 256, 96)
const LADDER := Rect2(0, 320, 56, 192)
const ARCH_DOOR := Rect2(64, 320, 112, 128)
const SLIT := Rect2(64, 448, 48, 64)
const CORBELS := Rect2(112, 448, 192, 64)
const ROUND_SHIELD := Rect2(176, 320, 64, 64)
const SHIELD := Rect2(240, 352, 64, 80)
const GABLE := Rect2(304, 352, 80, 80)
const BARREL := Rect2(384, 352, 128, 80)
const RUBBLE := Rect2(304, 432, 208, 80)


## Part of a cell: from, to as shares of its width.
func part_of(cell: Rect2, from: float, to: float) -> Rect2:
	return Rect2(cell.position.x + cell.size.x * from, cell.position.y, cell.size.x * (to - from), cell.size.y)


## A picture on four corners: bottom-left, bottom-right, top-right, top-left.
func pic(cell: Rect2, p: Array, out: Vector3, both := false, mat := "extras", col := Color.WHITE) -> void:
	var r := Rect2(cell.position + Vector2.ONE, cell.size - Vector2(2, 2))
	r = Rect2(r.position / 512.0, r.size / 512.0)
	quad(mat, r, p, out, col)
	if both:
		quad(mat, r, p, -out, col.darkened(0.12))


func on_wall(cell: Rect2, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d := 0.06, mat := "extras", both := false) -> void:
	pic(cell, [P(f, u0, y0, d), P(f, u1, y0, d), P(f, u1, y1, d), P(f, u0, y1, d)], f.n, both, mat)


## The four walls of a square, front first (+Z, +X, -Z, -X). u runs left to right as seen from outside.
func walls(half: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var c := [Vector2(-half, half), Vector2(half, half), Vector2(half, -half), Vector2(-half, -half)]
	for i in 4:
		out.append(frame(c[i], c[(i + 1) % 4], Vector2.ZERO))
	return out


## Round pole without end caps; the light versions use fewer sides.
func pole(a: Vector3, b: Vector3, ra: float, rb: float, sides: int, col: Color, tip := false) -> void:
	var d := (b - a).normalized()
	var s := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
	var t := s.cross(d)
	for i in sides:
		var p := s * cos(TAU * (i + 0.5) / sides) + t * sin(TAU * (i + 0.5) / sides)
		var q := s * cos(TAU * (i + 1.5) / sides) + t * sin(TAU * (i + 1.5) / sides)
		poly("", "plain", [a + p * ra, a + q * ra, b + q * rb, b + p * rb], p + q, col)
	if tip:
		poly("", "plain", range(sides).map(func(i): return b + (s * cos(TAU * (i + 0.5) / sides) + t * sin(TAU * (i + 0.5) / sides)) * rb), d, col.lightened(0.25))


## Plain block without a bottom, with its own colour on top.
func block(mat: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, side: Color, top: Color, top_mat := "plain") -> void:
	var a := [Vector2(x0, z1), Vector2(x1, z1), Vector2(x1, z0), Vector2(x0, z0)]
	for i in 4:
		var p: Vector2 = a[i]
		var q: Vector2 = a[(i + 1) % 4]
		var m := (p + q) / 2.0 - Vector2(x0 + x1, z0 + z1) / 2.0
		poly("", mat, [v3(p, y0), v3(q, y0), v3(q, y1), v3(p, y1)], Vector3(m.x, 0, m.y), side)
	poly("", top_mat, a.map(func(v): return v3(v, y1)), Vector3.UP, top)


## Buttress leaning on a wall: foot reaches `out` from the wall, head `out_top`.
func buttress(f: Dictionary, u: float, half: float, y: float, out: float, out_top: float) -> void:
	var c := ROCK
	if lod > 0:     # two slopes become one
		poly("", "stone", [P(f, u - half, DEEP, out), P(f, u + half, DEEP, out), P(f, u + half, y, 0.05), P(f, u - half, y, 0.05)], f.n, c.lightened(0.35))
		for s in [-1.0, 1.0]:
			poly("", "stone", [P(f, u + half * s, DEEP, 0), P(f, u + half * s, DEEP, out), P(f, u + half * s, y, 0.05)], f.u * s, c.lightened(0.2))
		return
	var a := [P(f, u - half, DEEP, out), P(f, u + half, DEEP, out), P(f, u + half, y - 0.7, out_top), P(f, u - half, y - 0.7, out_top)]
	poly("", "stone", a, f.n, c.lightened(0.35))
	poly("", "plain", [a[3], a[2], P(f, u + half, y, 0), P(f, u - half, y, 0)], f.n + Vector3.UP, c.lightened(0.15))
	for s in [-1.0, 1.0]:
		poly("", "stone", [P(f, u + half * s, DEEP, 0), P(f, u + half * s, DEEP, out), P(f, u + half * s, y - 0.7, out_top), P(f, u + half * s, y, 0)], f.u * s, c.lightened(0.2))


## Arched door standing a little out of the wall, so that it also fits a round one.
func arch_door(f: Dictionary, c: float, half: float, y: float, h: float, back: float, d: float) -> void:
	if lod == 0:
		var o := [Vector2(-1, 0), Vector2(-1, 0.55), Vector2(-0.6, 0.9), Vector2(0, 1), Vector2(0.6, 0.9), Vector2(1, 0.55), Vector2(1, 0)]
		for i in 6:
			var p: Vector2 = o[i]
			var q: Vector2 = o[i + 1]
			var m := (p + q) / 2.0
			poly("", "plain", [P(f, c + p.x * half * 0.97, y + p.y * h * 0.98, -back), P(f, c + q.x * half * 0.97, y + q.y * h * 0.98, -back), P(f, c + q.x * half * 0.97, y + q.y * h * 0.98, d), P(f, c + p.x * half * 0.97, y + p.y * h * 0.98, d)], f.u * m.x + Vector3.UP * (m.y - 0.4), ROCK)
	on_wall(ARCH_DOOR, f, c - half, c + half, y, y + h, d + 0.02)


func flame(at: Vector3, r: float) -> void:
	pole(at, at + Vector3(0, r * 1.1, 0), r * 0.5, r, 3, Color("ff9a2e"))
	pole(at + Vector3(0, r * 1.1, 0), at + Vector3(0, r * 3.2, 0), r, 0.0, 3, FIRE)


func torch(f: Dictionary, u: float, y: float, d := 0.0) -> void:
	if lod == 0:
		pole(P(f, u, y - 0.9, d + 0.05), P(f, u, y, d + 0.4), 0.08, 0.13, 3, LOG_D)
	flame(P(f, u, y, d + 0.4), 0.2)


func barrel(at: Vector3, r: float, h: float) -> void:
	var n := 6 if lod == 0 else 4
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var p := Vector3(sin(a), 0, cos(a)) * r
		var q := Vector3(sin(b), 0, cos(b)) * r
		pic(part_of(BARREL, 0.25 * (i % 4), 0.25 * (i % 4) + 0.25), [at + p, at + q, at + q + Vector3.UP * h, at + p + Vector3.UP * h], p + q, false, "solid")
	poly("", "plain", range(n).map(func(i): return at + Vector3(sin(TAU * i / n) * r, h, cos(TAU * i / n) * r)), Vector3.UP, LOG)
