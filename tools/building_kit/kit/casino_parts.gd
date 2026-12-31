class_name CasinoParts
extends GuildParts
## Houses of chance: green shingles, lit leaded lights, coloured glass, galleries with crossed rails, a gateway right through the house.
## No ground of its own (`free`). Pictures: tools/make_casino_layers.py (layer 46).

const MOSSY := Rect2(0, 0, 160, 128)
const GREEN := Rect2(160, 0, 160, 128)
const GLASS_ROW := Rect2(320, 0, 192, 64)
const LIT_ROW := Rect2(320, 64, 96, 64)
const BAY_LIGHT := Rect2(416, 64, 96, 64)
const S_ARCH := Rect2(0, 128, 128, 96)
const S_LIT := Rect2(128, 128, 128, 96)
const S_HALL := Rect2(256, 128, 128, 96)
const RAIL_ARCH := Rect2(384, 128, 128, 96)
const ARCH_GABLE := Rect2(0, 224, 160, 112)
const LAMP_GABLE := Rect2(160, 224, 160, 112)
const ROSE_GABLE := Rect2(320, 224, 160, 112)
const BAR_RAIL := Rect2(0, 336, 128, 40)
const CASKS := Rect2(0, 376, 80, 88)
const WIDE_DOOR := Rect2(80, 376, 96, 112)
const GEM_PANE := Rect2(176, 336, 64, 64)
const LOW_PANE := Rect2(128, 336, 48, 40)
const SMALL_PANES := Rect2(240, 336, 48, 64)
const LINTEL_WINDOW := Rect2(288, 336, 64, 72)
const ROUND_FACE := Rect2(352, 336, 96, 112)
const T_CROSS := Rect2(448, 336, 64, 112)
const T_LIT := Rect2(176, 400, 64, 112)
const BRACE_PANEL := Rect2(240, 408, 96, 104)
const MOSSY_F := Color("6d8570")
const GREEN_F := Color("596f41")
const ASHLAR := Color(0.97, 0.97, 0.96)
const RIDGE_WOOD := Color("8d6142")


func begin_casino() -> void:
	begin_keeps()
	sheet_ = "casino"


func luck_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false) -> void:
	pic(cell, p, out, both, "casinosolid" if solid else "casino")


## Picture on a wall by its middle, its foot and its width; as tall as the picture asks unless `h` is given.
func on_luck(cell: Rect2, f: Dictionary, u: float, y: float, w: float, d := 0.06, h := 0.0) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + (h if h > 0.0 else w * cell.size.y / cell.size.x), d, "casino")


## Walls round a plan with square corners, listed front left first and then to the right; `inset`: how far inside it they stand.
func around(plan: Array, inset := 0.0) -> Array[Dictionary]:
	var n := plan.size()
	var side := func(i: int) -> Vector2:
		var d: Vector2 = (plan[(i + 1) % n] - plan[i % n]).normalized()
		return Vector2(-d.y, d.x)
	var q := range(n).map(func(i: int) -> Vector2: return plan[i] - (side.call(i) + side.call(i + n - 1)) * inset)
	var out: Array[Dictionary] = []
	for i in n:
		out.append(frame(q[i], q[(i + 1) % n], (q[i] + q[(i + 1) % n]) / 2.0 - side.call(i)))
	return out


## Roof with four bent slopes. rings: [half width, half depth, height], eave first.
func mansard(rings: Array, cell: Rect2, far: Color) -> void:
	if lod > 0 and rings.size() > 2:
		rings = [rings[0], rings[1], rings[-1]] if lod == 1 else [rings[0], rings[-1]]
	var at := func(k: int, i: int) -> Vector3: return Vector3(rings[k][0] * [-1, 1, 1, -1][i], rings[k][2], rings[k][1] * [1, 1, -1, -1][i])
	for k in rings.size() - 1:
		for i in 4:
			var j := (i + 1) % 4
			var out: Vector3 = [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][i] * (rings[k + 1][2] - rings[k][2]) + Vector3(0, absf(rings[k][0] - rings[k + 1][0]), 0)
			laid(cell, sheet_ + "solid", [at.call(k, i), at.call(k, j), at.call(k + 1, j), at.call(k + 1, i)], out, 5.0, Color.WHITE, far)
			if lod == 0:
				pole(at.call(k, i), at.call(k + 1, i), 0.14, 0.14, 3, far.lightened(0.14))
				if k == 0:
					var d := Vector3(0, -0.24, 0)
					poly("", "plain", [at.call(0, i) + d, at.call(0, j) + d, at.call(0, j), at.call(0, i)], out * Vector3(1, 0, 1), far.darkened(0.25))
	if lod < 2:
		poly("", "plain", range(4).map(func(i: int) -> Vector3: return at.call(0, i) + Vector3(0, -0.24, 0)), Vector3.DOWN, BEAM_C.darkened(0.42))


## Gallery between two points: posts, arches and a crossed rail, seen from both sides.
func arcade(a: Vector3, b_: Vector3, h: float) -> void:
	if lod == 2:
		poly("", "plain", [a, b_, b_ + Vector3(0, h * 0.34, 0), a + Vector3(0, h * 0.34, 0)], (b_ - a).cross(Vector3.UP), BEAM_C.lightened(0.1))
		return
	var n := maxf(0.5, roundf(a.distance_to(b_) / h * 1.5) / 2.0)
	var u := 0.0
	while u < n - 0.01:
		var e := minf(1.0, n - u)
		var p := a.lerp(b_, u / n)
		var q := a.lerp(b_, (u + e) / n)
		luck_(part_of(RAIL_ARCH, 0.0, e), [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), false, true)
		u += 1.0


func bar_rail(a: Vector3, b_: Vector3, h := 1.1) -> void:
	if lod == 2:
		return
	var n := maxi(1, roundi(a.distance_to(b_) / (h * 3.2)))
	for i in n:
		var p := a.lerp(b_, float(i) / n)
		var q := a.lerp(b_, float(i + 1) / n)
		luck_(BAR_RAIL, [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), false, true)


## Turned wooden point for ridges and posts.
func finial(at: Vector3, h: float) -> void:
	if lod == 2:
		return
	var n := 5 if lod == 0 else 3
	pole(at - Vector3(0, 0.2, 0), at + Vector3(0, h * 0.42, 0), 0.13, 0.10, n, RIDGE_WOOD)
	pole(at + Vector3(0, h * 0.38, 0), at + Vector3(0, h, 0), 0.21, 0.0, n, RIDGE_WOOD.lightened(0.08))


## Dormer with a round roof over a small balcony; it faces local +z.
func round_dormer(w: float, y: float, h: float, back: float, tiles: Rect2, far: Color) -> void:
	if lod == 2:
		return
	var r := w / 2.0
	var c := y + h - r
	on_wall(ROUND_FACE, frame(Vector2(-r, 0), Vector2(r, 0), Vector2(0, -1)), 0, w, y, y + h, 0.0, "casino")
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(r * s, y, 0), Vector3(r * s, y, -back), Vector3(r * s, c, -back), Vector3(r * s, c, 0)], Vector3(s, 0, 0), Color("c9b794"))
	var n := 6 if lod == 0 else 4
	var o := r + 0.18
	for i in n:
		var a := PI * i / n
		var b_ := PI * (i + 1) / n
		var p := Vector3(cos(a) * o, c + sin(a) * o, 0.45)
		var q := Vector3(cos(b_) * o, c + sin(b_) * o, 0.45)
		var d := Vector3(0, 0, -back - 0.45)
		var u := Rect2(tiles.position + Vector2(0, tiles.size.y * (0.12 * i)), tiles.size * Vector2(0.62, 0.16))
		luck_(u, [p, p + d, q + d, q], Vector3(cos((a + b_) / 2), sin((a + b_) / 2), 0), true)
		if lod == 0:
			timber(p, q, 0.24)
	if lod == 0:
		finial(Vector3(0, c + o, 0.35), 1.2)


## Bay window on a wall, with its own little roof. It faces local +z; the wall is z = 0.
func bay_window(w: float, y0: float, y1: float, out: float, top: float, tiles: Rect2, far: Color, cell := BAY_LIGHT) -> void:
	if lod == 2:
		return
	var a := [Vector3(-w / 2, 0, 0), Vector3(-w * 0.32, 0, out), Vector3(w * 0.32, 0, out), Vector3(w / 2, 0, 0)]
	for i in 3:
		var p: Vector3 = a[i]
		var q: Vector3 = a[i + 1]
		var n := (q - p).cross(Vector3.UP) * -1.0
		n = n if n.dot((p + q) / 2.0) > 0.0 else -n
		luck_(cell if i == 1 else part_of(cell, 0.02, 0.36), [p + Vector3(0, y0, 0), q + Vector3(0, y0, 0), q + Vector3(0, y1, 0), p + Vector3(0, y1, 0)], n, true)
		var e := Vector3(0, y1 - 0.05, 0)
		var lo := [p * 1.18 + e, q * 1.18 + e]
		var hi := [Vector3(clampf(p.x, -w * 0.3, w * 0.3), top, 0), Vector3(clampf(q.x, -w * 0.3, w * 0.3), top, 0)]
		luck_(Rect2(tiles.position + Vector2(20 * i, 0), tiles.size * Vector2(0.5 if i == 1 else 0.25, 0.3)), [lo[0], lo[1], hi[1], hi[0]], n + Vector3.UP, true)
		if lod == 0:
			timber(p + Vector3(0, y0 - 0.05, 0), q + Vector3(0, y0 - 0.05, 0), 0.24)
			poly("", "plain", [lo[0], lo[1], q + e, p + e], Vector3.DOWN, BEAM_C.darkened(0.4))
	poly("", "plain", a.map(func(v: Vector3) -> Vector3: return v + Vector3(0, y0, 0)), Vector3.DOWN, BEAM_C.darkened(0.3))
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			timber(Vector3(w * 0.28 * s, y0 - 0.9, 0.05), Vector3(w * 0.28 * s, y0, out * 0.8), 0.22)


## Gateway through a building along z: two walls with an arch of cut stone, and the vault between them. y: height of these walls.
func gateway(x0: float, x1: float, z0: float, z1: float, y: float, mid: float, w: float, spring: float) -> void:
	var r := w / 2.0
	var n := sides(8, 4, 3)
	var arc := range(n + 1).map(func(i: int) -> Vector2: return Vector2(-cos(PI * i / n) * r, spring + sin(PI * i / n) * r * 0.92))
	for s: float in [1.0, -1.0]:
		var z := z1 if s > 0.0 else z0
		var out := Vector3(0, 0, s)
		var at := func(x: float, h: float, d := 0.0) -> Vector3: return Vector3(x, h, z + d * s)
		for v: Array in [[x0, mid - r], [mid + r, x1]]:
			mason(frame(Vector2(v[0] if s > 0.0 else v[1], z), Vector2(v[1] if s > 0.0 else v[0], z), Vector2(mid, (z0 + z1) / 2.0)), 0.0, y, ASHLAR)
		for i in n:
			var a: Vector2 = arc[i]
			var b_: Vector2 = arc[i + 1]
			var p := [at.call(mid + a.x, a.y), at.call(mid + b_.x, b_.y), at.call(mid + b_.x, y), at.call(mid + a.x, y)]
			if lod == 2:
				poly("", "plain", p, out, plain_colour(ASHLAR))
			else:      # stones keep their size
				var c := mason_cell.get_center() / 512.0
				var k := mason_cell.size / mason_size / 512.0
				poly("", mason_sheet, p, out, ASHLAR, p.map(func(q: Vector3) -> Vector2: return Vector2(c.x + (q.x - mid) * k.x * s, mason_cell.position.y / 512.0 + (y - q.y) * k.y)))
			if lod < 2:
				var k := func(q: Vector2, o: float) -> Vector2: return Vector2(q.x * (1.0 + o / r), spring + (q.y - spring) * (1.0 + o / r / 0.92))
				var e: Vector2 = k.call(a, 0.5)
				var g: Vector2 = k.call(b_, 0.5)
				poly("", "plain", [at.call(mid + a.x, a.y, 0.07), at.call(mid + b_.x, b_.y, 0.07), at.call(mid + g.x, g.y, 0.07), at.call(mid + e.x, e.y, 0.07)], out, LIME_T.darkened(0.03 + 0.07 * (i % 2)))
		if lod == 0:
			for q: float in [-1.0, 1.0]:
				for i in 3:
					var a := spring * i / 3.0
					var l := 0.5 + 0.18 * (i % 2)
					poly("", "plain", [at.call(mid + r * q, a, 0.07), at.call(mid + (r + l) * q, a, 0.07), at.call(mid + (r + l) * q, a + spring / 3.0, 0.07), at.call(mid + r * q, a + spring / 3.0, 0.07)], out, LIME_T.darkened(0.03 + 0.07 * ((i + 1) % 2)))
	var line := [Vector2(-r, ROOT)] + arc + [Vector2(r, ROOT)]
	for i in line.size() - 1:
		var a: Vector2 = line[i]
		var b_: Vector2 = line[i + 1]
		var out := Vector3(-(a.x + b_.x), -absf((a.y + b_.y) / 2.0 - spring) if a.y >= spring and b_.y >= spring else 0.0, 0)
		poly("", "plain", [Vector3(mid + a.x, a.y, z1), Vector3(mid + a.x, a.y, z0), Vector3(mid + b_.x, b_.y, z0), Vector3(mid + b_.x, b_.y, z1)], out, Color("a39d90").darkened(0.05 * (i % 2)))


## Shed roof of boards on posts against a wall.
func board_shed(f: Dictionary, u0: float, u1: float, y: float, out: float, drop: float) -> void:
	var p := [P(f, u0, y - drop, out), P(f, u1, y - drop, out), P(f, u1, y, 0.0), P(f, u0, y, 0.0)]
	var up: Vector3 = f.n * drop + Vector3.UP * out
	if lod == 2:
		poly("", "plain", p, up, BEAM_C)
		return
	poly("", "wood", p, up, TIMBER_L, [Vector2(0, 1), Vector2(0, 0), Vector2(0.6, 0), Vector2(0.6, 1)])
	var d := Vector3(0, -0.14, 0)
	poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), -up, BEAM_C.darkened(0.4))
	poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], f.n, BEAM_C)
	for u: float in [u0 + 0.2, u1 - 0.2]:
		timber(P(f, u, -3.0, out - 0.2), P(f, u, y - drop, out - 0.2), 0.24)


## Slanting doors of a cellar.
func cellar(f: Dictionary, u0: float, u1: float, out := 1.35, h := 1.1) -> void:
	if lod == 2:
		return
	var a := [P(f, u0, -0.4, out), P(f, u1, -0.4, out), P(f, u1, h, 0.05), P(f, u0, h, 0.05)]
	u_(HATCH_, a, f.n + Vector3.UP, true)
	for i: Array in [[a[0], a[3], -1.0], [a[1], a[2], 1.0]]:
		poly("", "plain", [i[0], i[1], Vector3(i[1].x, -0.4, i[1].z)], f.u * i[2], LIME_T.darkened(0.1))


## Ends of the rafters under an eave, from u0 to u1 of a wall.
func rafters(f: Dictionary, y: float, u0 := 0.3, u1 := NAN, step_ := 1.4, out := 0.6) -> void:
	if lod > 0:
		return
	var e: float = f.len - 0.3 if is_nan(u1) else u1
	var n := maxi(1, roundi((e - u0) / step_))
	for k in n + 1:
		var u := lerpf(u0, e, float(k) / n)
		timber(P(f, u, y, 0.0), P(f, u, y + 0.04, out), 0.2)


## Sills under the lit windows of a storey of S_LIT, with a beam end on both sides of each.
func sills(f: Array[Dictionary], y0: float, y1: float, on: Array = [0, 1, 2, 3]) -> void:
	if lod > 0:
		return
	for i: int in on:
		var w := f[i]
		var n := maxf(0.5, roundf(w.len / (y1 - y0) * 1.5) / 2.0)
		var y := lerpf(y0, y1, 0.385)
		for k in ceili(n):
			var m: float = w.len * (k + 0.25) / n
			var h: float = w.len / n * 0.15
			timber(P(w, m - h, y, 0.08), P(w, m + h, y, 0.08), 0.24)
			for s: float in [-0.8, 0.8]:
				timber(P(w, m + h * s, y0 + 0.02, -0.05), P(w, m + h * s, y0 + 0.02, 0.28), 0.22)
