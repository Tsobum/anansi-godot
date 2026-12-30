class_name HallParts
extends BathParts
## Workshops, houses and villas: half-timber, fieldstone, shingle roofs, gates, cranes, weapon racks. Pictures: tools/make_hall_layers.py.
## The ground under a building is a yard with its own outline (`yard`), never a filled-up square.

const SHED := Color("8d5d3b")
const PLANK := Color(1.0, 0.92, 0.84)
const SLATE := Color("a39b8d")
const CHALK := Color("cfc8ba")
const STEEL := Color("b4bac2")
const BRASS := Color("cf8f45")
# "hall" cells, in pixels
const FRAME_WINDOW := Rect2(0, 0, 160, 128)
const FRAME_WALL := Rect2(160, 0, 96, 128)
const FRAME_GABLE := Rect2(256, 0, 256, 144)
const GATE := Rect2(0, 128, 144, 128)
const PLANK_GATE := Rect2(144, 128, 112, 112)
const LIGHTS3 := Rect2(256, 144, 128, 80)
const LIGHT := Rect2(384, 144, 64, 80)
const TWIN := Rect2(448, 144, 64, 80)
const HIDE := Rect2(0, 256, 128, 96)
const HIDE_2 := Rect2(128, 256, 128, 96)
const SWORDS := Rect2(256, 224, 128, 96)
const POLEARMS := Rect2(384, 224, 128, 112)
const SCAFFOLD := Rect2(0, 352, 128, 160)
const RELIEF := Rect2(128, 352, 96, 160)
const GRILLE := Rect2(224, 336, 128, 176)
const STEEL_SHIELD := Rect2(352, 336, 64, 64)
const HORNED := Rect2(416, 336, 80, 80)
const ROSES := Rect2(352, 416, 160, 96)
# "villa" cells
const NICHE := Rect2(0, 0, 128, 128)
const MEANDER := Rect2(128, 0, 128, 128)
const PEDIMENT_2 := Rect2(256, 0, 256, 96)
const DENTILS := Rect2(256, 96, 256, 48)
const KEYS := Rect2(0, 128, 256, 48)
const OVEN := Rect2(0, 176, 96, 96)
const FLUTES := Rect2(96, 176, 64, 128)
const ROUND_MOSAIC := Rect2(256, 144, 128, 128)
const PER := {"shingles": 4.6, "scales": 4.4, "fieldstone": 4.2, "stone": 3.4, "brick": 2.8, "wood": 3.2, "tiles": 3.0, "plaster": 5.0, "teal": 3.0, "paving": 3.0}     # units that one copy of a surface covers


## Four corners (bottom-left, bottom-right, top-right, top-left) with a repeating surface.
func face(mat: String, p: Array, out: Vector3, col := Color.WHITE) -> void:
	if mat == "plain":
		poly("", mat, p, out, col)
		return
	var u: Vector3 = (p[1] - p[0]).normalized()
	var v: Vector3 = p[3] - p[0]
	v = (v - u * v.dot(u)).normalized()
	poly("", mat, p, out, col, p.map(func(q: Vector3) -> Vector2: return Vector2((q - p[0]).dot(u), -(q - p[0]).dot(v)) / float(PER[mat])))


func wall(mat: String, f: Dictionary, y0: float, y1: float, col := Color.WHITE, u0 := 0.0, u1 := NAN, d := 0.0) -> void:
	var e: float = f.len if is_nan(u1) else u1
	face(mat, [P(f, u0, y0, d), P(f, e, y0, d), P(f, e, y1, d), P(f, u0, y1, d)], f.n, col)


func hall(cell: Rect2, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d := 0.05, solid := false, both := false) -> void:
	on_wall(cell, f, u0, u1, y0, y1, d, "hallsolid" if solid else "hall", both)


## Paved ground with an outline of its own; it reaches down into the land.
func yard(line: PackedVector2Array, y: float, mat: String, col: Color, side := SLATE, sides := true) -> void:
	var idx := Geometry2D.triangulate_polygon(line)
	if idx.is_empty():
		push_error("SCRIPT ERROR this outline crosses itself, so its ground is missing: %s" % [line])
	for i in range(0, idx.size(), 3):
		var t := [line[idx[i]], line[idx[i + 1]], line[idx[i + 2]]]
		poly("", mat, t.map(func(v: Vector2) -> Vector3: return Vector3(v.x, y, v.y)), Vector3.UP, col, t.map(func(v: Vector2) -> Vector2: return v / float(PER.get(mat, 3.0))))
	if not sides:
		return
	var c := Vector2.ZERO
	for v in line:
		c += v / line.size()
	for i in line.size():
		var a := line[i]
		var b_ := line[(i + 1) % line.size()]
		var m := (a + b_) / 2.0 - c
		poly("", "plain", [v3(a, DEEP), v3(b_, DEEP), v3(b_, y), v3(a, y)], Vector3(m.x, 0, m.y), side)


## Ridged roof. The ridge runs along x or z; only the ends in `ends` (-1, 1) stick out and get barge boards.
func pitched(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, along_x: bool, mat := "shingles", col := Color.WHITE, over := 0.45, ends: Array = [-1.0, 1.0], board := LOG_D) -> void:
	var a0 := x0 if along_x else z0
	var a1 := x1 if along_x else z1
	if -1.0 in ends:
		a0 -= over
	if 1.0 in ends:
		a1 += over
	var mid := (z0 + z1) / 2.0 if along_x else (x0 + x1) / 2.0
	var half := (z1 - z0) / 2.0 if along_x else (x1 - x0) / 2.0
	var low := eave - (top - eave) / half * over
	var at := func(along: float, across: float, y: float) -> Vector3: return Vector3(along, y, mid + across) if along_x else Vector3(mid + across, y, along)
	for s: float in [-1.0, 1.0]:
		var l := a0 if (s > 0) == along_x else a1
		var r := a1 if (s > 0) == along_x else a0
		var p := [at.call(l, (half + over) * s, low), at.call(r, (half + over) * s, low), at.call(r, 0.0, top), at.call(l, 0.0, top)]
		var out: Vector3 = at.call(0.0, s, 1.0) - at.call(0.0, 0.0, 0.0)
		face(mat, p, out, col)
		if lod > 0:
			continue
		var d := Vector3.DOWN * 0.3
		poly("", "plain", [p[0], p[1], p[1] + d * 0.7, p[0] + d * 0.7], out * Vector3(1, 0, 1), Color("7a3d28") if mat in ["shingles", "tiles"] else board)
		poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), -out, board.darkened(0.15))
		for e: Array in [[a0, -1.0], [a1, 1.0]]:
			if not e[1] in ends:
				continue
			var q: Vector3 = at.call(e[0], (half + over) * s, low)
			var t: Vector3 = at.call(e[0], 0.0, top)
			var o: Vector3 = Vector3(e[1], 0, 0) if along_x else Vector3(0, 0, e[1])
			poly("", "plain", [q + o * 0.04, t + o * 0.04, t + d * 1.3 + o * 0.04, q + d * 1.3 + o * 0.04], o, board.lightened(0.08))
	if lod == 0:
		pole(at.call(a0 - 0.02, 0.0, top), at.call(a1 + 0.02, 0.0, top), 0.17, 0.17, 4, Color("b9603c") if mat in ["shingles", "tiles"] else board.lightened(0.1), true)


## Picture of a gable, cut to its triangle, on one end of a roof.
func gable(cell: Rect2, mat: String, f: Dictionary, y: float, top: float, d := 0.0, col := Color.WHITE) -> void:
	var c := Rect2((cell.position + Vector2.ONE) / 512.0, (cell.size - Vector2(2, 2)) / 512.0)
	poly("", mat, [P(f, 0, y, d), P(f, f.len, y, d), P(f, f.len / 2.0, top, d)], f.n, col, [Vector2(c.position.x, c.end.y), c.end, Vector2(c.get_center().x, c.position.y)])


## Timber storey: walls of a room with window or plain panels. plan: for front, right, back, left a string of w (window) and p (plain).
func timbered(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, plan: Array) -> void:
	var w := room(x0, x1, z0, z1)
	for i in 4:
		var parts: String = plan[i]
		if parts == "":
			continue
		var total := 0.0
		for c in parts:
			total += 1.6 if c == "w" else 1.0
		var u := 0.0
		for c in parts:
			var l: float = w[i].len * (1.6 if c == "w" else 1.0) / total
			hall(FRAME_WINDOW if c == "w" else FRAME_WALL, w[i], u, u + l, y0, y1, 0.0, true)
			u += l
	if lod == 0:     # it stands out over the walls below
		poly("", "plain", [Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0)], Vector3.DOWN, LOG_D.darkened(0.2))


func stack(x: float, z: float, y0: float, y1: float, r := 0.5) -> void:
	for f in room(x - r, x + r, z - r, z + r):
		wall("fieldstone", f, y0, y1, Color(1.04, 1.02, 0.98))
	if lod == 0:
		block("plain", x - r - 0.14, x + r + 0.14, y1 - 0.45, y1, z - r - 0.14, z + r + 0.14, CHALK, SLATE)
	var k := r * 0.6
	poly("", "plain", [Vector3(x - k, y1 + 0.02, z + k), Vector3(x + k, y1 + 0.02, z + k), Vector3(x + k, y1 + 0.02, z - k), Vector3(x - k, y1 + 0.02, z - k)], Vector3.UP, DARK)


## Builds something around the origin and moves it: turned by `deg` (0 = it faces the front, 90 = right).
func at_place(x: float, z: float, deg: float, build: Callable, y := 0.0) -> void:
	var from := tris.size()
	build.call()
	var b_ := Basis(Vector3.UP, deg_to_rad(deg))
	for i in range(from, tris.size()):
		tris[i].p = tris[i].p.map(func(v: Vector3) -> Vector3: return b_ * v + Vector3(x, y, z))
		tris[i].n = b_ * tris[i].n


## Cut stone.
func ashlar(at: Vector3, sx: float, sy: float, sz: float, k := 0.0) -> void:
	block("plain", at.x - sx / 2, at.x + sx / 2, at.y, at.y + sy, at.z - sz / 2, at.z + sz / 2, CHALK.darkened(0.12 + k), CHALK.lightened(0.18 - k))


## Lifting gear: post on a foot, arm, brace, rope and a stone in its sling. turn: where the arm points (0 = front, 90 = right).
func crane(at: Vector3, turn: float, h: float, reach: float, load_y: float) -> void:
	var d := Vector3(sin(deg_to_rad(turn)), 0, cos(deg_to_rad(turn)))
	var side := d.cross(Vector3.UP)
	var n := 4 if lod == 0 else 3
	pole(at, at + Vector3(0, h, 0), 0.17, 0.15, n, SHED, true)
	pole(at + Vector3(0, h - 0.2, 0) - d * 0.35, at + Vector3(0, h - 0.1, 0) + d * reach, 0.14, 0.13, n, SHED, true)
	if lod == 0:
		pole(at + Vector3(0, h - 1.2, 0), at + Vector3(0, h - 0.2, 0) + d * reach * 0.6, 0.09, 0.09, 3, LOG_D)
		for s: Vector3 in [d, -d, side, -side]:
			pole(at + s * 0.65 + Vector3(0, 0.02, 0), at + Vector3(0, 0.75, 0), 0.1, 0.1, 3, LOG_D)
		pole(at + Vector3(0, load_y + 0.55, 0) + d * reach * 0.92, at + Vector3(0, h - 0.15, 0) + d * reach * 0.92, 0.04, 0.04, 3, ROPE)
	ashlar(at + d * reach * 0.92 + Vector3(0, load_y, 0), 0.75, 0.55, 0.65)


func bench(at: Vector3, sx: float, sz: float, h := 0.75) -> void:
	block("wood", at.x - sx / 2, at.x + sx / 2, at.y + h - 0.14, at.y + h, at.z - sz / 2, at.z + sz / 2, LOG, Color(1.25, 1.18, 1.05), "wood")
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			var x := at.x + s * (sx / 2 - 0.14)
			var z := at.z
			if sz > sx:
				x = at.x
				z = at.z + s * (sz / 2 - 0.14)
			var a := Vector3(x, at.y, z)
			var off := Vector3(0.0, 0.0, sz * 0.36) if sx >= sz else Vector3(sx * 0.36, 0.0, 0.0)
			poly("", "plain", [a - off, a + off, a + off * 0.7 + Vector3(0, h - 0.1, 0), a - off * 0.7 + Vector3(0, h - 0.1, 0)], Vector3(s, 0, 0) if sx >= sz else Vector3(0, 0, s), LOG_D)


func trough(at: Vector3, sx: float, sz: float, h := 0.6) -> void:
	block("plain", at.x - sx / 2, at.x + sx / 2, at.y, at.y + h, at.z - sz / 2, at.z + sz / 2, CHALK.darkened(0.12), CHALK.lightened(0.1))
	var x := sx / 2 - 0.13
	var z := sz / 2 - 0.13
	poly("", "water", [Vector3(at.x - x, at.y + h + 0.02, at.z + z), Vector3(at.x + x, at.y + h + 0.02, at.z + z), Vector3(at.x + x, at.y + h + 0.02, at.z - z), Vector3(at.x - x, at.y + h + 0.02, at.z - z)], Vector3.UP, Color(0.9, 0.95, 1.0))


## Grindstone on its frame. The wheel turns in the plane of x (or z).
func grindstone(at: Vector3, along_x: bool) -> void:
	var axis := Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)
	var c := at + Vector3(0, 0.75, 0)
	pole(c - axis * 0.13, c + axis * 0.13, 0.5, 0.5, 8, CHALK, true)
	poly("", "plain", range(8).map(func(i: int) -> Vector3: return c - axis * 0.13 + (Vector3.RIGHT if along_x else Vector3.BACK) * cos(TAU * (i + 0.5) / 8) * 0.5 + Vector3.UP * sin(TAU * (i + 0.5) / 8) * 0.5), -axis, CHALK.lightened(0.2))
	for s: float in [-1.0, 1.0]:
		pole(at + axis * 0.3 * s, c + axis * 0.24 * s, 0.09, 0.07, 3, SHED)


func lamp(at: Vector3) -> void:
	if lod > 0:
		return
	pole(at, at + Vector3(0, 0.46, 0), 0.13, 0.17, 4, FIRE)
	pole(at + Vector3(0, 0.46, 0), at + Vector3(0, 0.72, 0), 0.25, 0.0, 4, IRON.darkened(0.35))


## Merlons between two points of a wall top.
func merlons(p: Vector2, q: Vector2, y: float, n: int, h := 0.55, thick := 0.36, side := CHALK, share := 0.55) -> void:
	var d := (q - p) / n
	var u := d.normalized()
	var v := Vector2(-u.y, u.x) * thick / 2.0
	for i in n:
		var a := p + d * (i + 0.5 - share / 2.0)
		var e := p + d * (i + 0.5 + share / 2.0)
		var c := [a + v, e + v, e - v, a - v]
		for k in 4:
			var m: Vector2 = (c[k] + c[(k + 1) % 4]) / 2.0 - (a + e) / 2.0
			poly("", "plain", [v3(c[k], y), v3(c[(k + 1) % 4], y), v3(c[(k + 1) % 4], y + h), v3(c[k], y + h)], Vector3(m.x, 0, m.y), side)
		poly("", "plain", c.map(func(w: Vector2) -> Vector3: return v3(w, y + h)), Vector3.UP, side.lightened(0.22))


## Top and inner side of a low wall on a roof or terrace. e0, e1: how far its ends reach past the frame.
func parapet(f: Dictionary, y: float, h: float, d0: float, d1: float, col: Color, e0 := 0.0, e1 := 0.0) -> void:
	poly("", "plain", [P(f, -e0, y + h, d1), P(f, f.len + e1, y + h, d1), P(f, f.len, y + h, d0), P(f, 0, y + h, d0)], Vector3.UP, col.lightened(0.15))
	poly("", "plain", [P(f, 0, y, d0), P(f, f.len, y, d0), P(f, f.len, y + h, d0), P(f, 0, y + h, d0)], -f.n, col.darkened(0.12))


## Practice dummy.
func dummy(at: Vector3) -> void:
	if lod > 0:
		return
	pole(at, at + Vector3(0, 0.7, 0), 0.07, 0.07, 3, LOG_D)
	pole(at + Vector3(0, 0.65, 0), at + Vector3(0, 1.4, 0), 0.28, 0.2, 5, STRAW, true)
	pole(at + Vector3(0, 1.4, 0), at + Vector3(0, 1.8, 0), 0.15, 0.17, 5, STRAW.lightened(0.1), true)
	pole(at + Vector3(-0.5, 1.1, 0.05), at + Vector3(0.5, 1.15, 0.05), 0.07, 0.07, 3, STRAW.darkened(0.1))


## Rail fence along a line of points: pictures between posts.
func rail_fence(line: PackedVector2Array, h := 0.95) -> void:
	for i in line.size() - 1:
		var p := v3(line[i], 0.0)
		var q := v3(line[i + 1], 0.0)
		var n := (q - p).cross(Vector3.UP).normalized()
		crop(part_of(RAILS, 0.0, clampf(p.distance_to(q) / 4.0, 0.25, 1.0)), [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], n, true)
	if lod == 0:
		for v in line:
			pole(v3(v, DEEP * 0.3), v3(v, h + 0.12), 0.12, 0.1, 4, SHED, true)


## Lightning rod on a chimney: copper rings and a gold ball.
func rod(at: Vector3, rings: int) -> void:
	pole(at, at + Vector3(0, 0.35, 0), 0.34, 0.26, 5, BRASS.darkened(0.15), true)
	pole(at + Vector3(0, 0.3, 0), at + Vector3(0, 1.0 + rings * 0.22, 0), 0.06, 0.05, 3, BRASS)
	for i in (rings if lod == 0 else 0):
		pole(at + Vector3(0, 0.55 + i * 0.24, 0), at + Vector3(0, 0.64 + i * 0.24, 0), 0.3 - i * 0.05, 0.28 - i * 0.05, 6, BRASS.lightened(0.12), true)
	var c := at + Vector3(0, 1.0 + rings * 0.22, 0)
	pole(c, c + Vector3(0, 0.15, 0), 0.05, 0.15, 5, Color("e8b54a"))
	pole(c + Vector3(0, 0.15, 0), c + Vector3(0, 0.3, 0), 0.15, 0.03, 5, Color("f0c25a"))


func cypress_tree(at: Vector3, h: float, r: float) -> void:
	var n := 7 if lod == 0 else 4
	pole(Vector3(at.x, DEEP, at.z), at + Vector3(0, 0.4, 0), 0.16, 0.14, 3, LOG_D)
	pole(at + Vector3(0, 0.25, 0), at + Vector3(0, h * 0.32, 0), r * 0.55, r, n, Color("3f6b3c"))
	pole(at + Vector3(0, h * 0.32, 0), at + Vector3(0, h * 0.7, 0), r, r * 0.62, n, Color("4a7842"))
	pole(at + Vector3(0, h * 0.7, 0), at + Vector3(0, h, 0), r * 0.62, 0.0, n, Color("578649"))
