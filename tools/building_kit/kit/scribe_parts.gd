class_name ScribeParts
extends SchoolParts
## The clerics' scribes: a watchtower of squared stone with a boarded fighting gallery under a tall tiled roof, and the halls that grow around it.
## The layouts are written large, about 22 units wide, and `shrink` brings them down to one tile; stones and tiles are drawn larger for that.
## No ground of its own (`free`). Pictures: tools/make_scribe_layers.py.

const STONES := Rect2(0, 0, 192, 128)
const HOARD := Rect2(192, 0, 160, 64)
const BRACKETS := Rect2(192, 64, 160, 32)
const TWIN_LIT := Rect2(0, 128, 96, 112)
const GREAT_LIGHT := Rect2(96, 128, 72, 112)
const SLIM_LIGHT := Rect2(168, 128, 40, 96)
const ROUND_LIGHT := Rect2(208, 128, 64, 64)
const TWIN_DARK := Rect2(272, 128, 96, 112)
const TRIPLE := Rect2(368, 128, 128, 96)
const LOGGIA := Rect2(0, 240, 192, 96)
const CORNICE := Rect2(192, 240, 160, 32)
const FRONT_GABLE := Rect2(192, 272, 160, 64)
const STONE_LATTICE := Rect2(352, 272, 64, 32)
const BAY_WINDOW := Rect2(0, 336, 128, 96)
const TURRET_SIDE := Rect2(128, 336, 64, 96)
const OPEN_ARCH := Rect2(192, 336, 128, 144)
const TIMBER_LIT := Rect2(320, 336, 128, 112)
const LOG_ENDS := Rect2(448, 336, 64, 48)
const KS := Color(0.93, 0.93, 0.91)           # tint of the walls
const TRIM_ := Color("c2beb0")
const GRAIN := 1.8
const LEAD_ := Color("8d949c")


func begin_scribes() -> void:
	free = true
	mason_cell = STONES
	mason_sheet = "scribesolid"
	mason_size = Vector2(11.0, 7.4)


## Last step of a layout: everything around c becomes k times as large. What reaches under the land still does.
func shrink(c: Vector2, k: float) -> void:
	for t in tris:
		t.p = t.p.map(func(v: Vector3) -> Vector3: return Vector3((v.x - c.x) * k, v.y * k if v.y > ROOT * 0.5 else ROOT, (v.z - c.y) * k))


func face(mat: String, p: Array, out: Vector3, col := Color.WHITE) -> void:
	if mat == "plain":
		poly("", mat, p, out, col)
		return
	var u: Vector3 = (p[1] - p[0]).normalized()
	var v: Vector3 = p[3] - p[0]
	v = (v - u * v.dot(u)).normalized()
	poly("", mat, p, out, col, p.map(func(q: Vector3) -> Vector2: return Vector2((q - p[0]).dot(u), -(q - p[0]).dot(v)) / float(PER[mat]) / GRAIN))


## Roof face; p[0] to p[1] is its eave. `edge`: with the ends of the tiles along it.
func slope(mat: String, p: Array, col := Color.WHITE, edge := true) -> void:
	var u: Vector3 = (p[1] - p[0]).normalized()
	var n: Vector3 = u.cross(p[2] - p[0]).normalized()
	n = -n if n.y < 0.0 else n
	var v := n.cross(u)
	v = -v if v.y < 0.0 else v
	poly("", mat, p, n, col, p.map(func(q: Vector3) -> Vector2: return Vector2((q - p[0]).dot(u), -(q - p[0]).dot(v)) / float(PER[mat]) / GRAIN))
	if lod == 0 and edge:
		var d := Vector3(0, -0.35, 0)
		poly("", "plain", [p[0], p[1], p[1] + d, p[0] + d], n * Vector3(1, 0, 1), RIDGE_.darkened(0.25))


func k_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "scribesolid" if solid else "scribe", col)


## A picture on a wall: its middle at u, w wide. Left out in the far version.
func on_k(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.06, solid := false) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y0, y1, d, "scribesolid" if solid else "scribe")


## Large corner stones; no cost further away.
func stones(f: Dictionary, y0: float, y1: float, left := true, right := true, w := 1.0) -> void:
	corner(f, y0, y1, Color(0.86, 0.86, 0.85), left, right, w)


## Tall roof on four sides, flared at the eave, with a lead point.
func tall_roof(x0: float, x1: float, z0: float, z1: float, y: float, h: float, point := 2.8) -> void:
	var m := Vector2((x0 + x1) / 2, (z0 + z1) / 2)
	var k := 0.66
	var a := [Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0)]
	var top := v3(m, y + h)
	var b_ := a.map(func(v: Vector3) -> Vector3: return Vector3(lerpf(m.x, v.x, k), y + h * 0.24, lerpf(m.y, v.z, k)))
	for i in 4:
		var j := (i + 1) % 4
		if lod < 2:
			slope("shingles", [a[i], a[j], b_[j], b_[i]])
			slope("shingles", [b_[i], b_[j], top], Color.WHITE, false)
			if lod == 0:
				hip(a[i], b_[i])
				hip(b_[i], top)
		else:
			slope("shingles", [a[i], a[j], top])
	if point > 0.0:
		lead_point(top - Vector3(0, 0.35, 0), point)


func lead_point(at: Vector3, h: float) -> void:
	if lod == 2:
		pole(at, at + Vector3(0, h, 0), 0.3, 0.0, 3, LEAD_)
		return
	var n := 4 if lod == 0 else 3
	pole(at, at + Vector3(0, h * 0.3, 0), 0.5, 0.12, n, LEAD_)
	pole(at + Vector3(0, h * 0.28, 0), at + Vector3(0, h, 0), 0.1, 0.0, n, LEAD_.darkened(0.15))
	if lod == 0:
		pole(at + Vector3(0, h * 0.34, 0), at + Vector3(0, h * 0.42, 0), 0.24, 0.24, 5, LEAD_.lightened(0.1), true)


## The watchtower. y: top of the stone, h: height of the roof.
func watchtower(x0: float, x1: float, z0: float, z1: float, y: float, h: float, low := 0.0) -> Array[Dictionary]:
	var f := room(x0, x1, z0, z1)
	var o := 0.75
	var g := room(x0 - o, x1 + o, z0 - o, z1 + o)
	for i in 4:
		mason(f[i], low, y, KS)
		stones(f[i], maxf(0.0, low), y - 0.9)
		if lod < 2:
			k_(BRACKETS, [P(f[i], 0, y - 1.3, 0.03), P(f[i], f[i].len, y - 1.3, 0.03), P(g[i], g[i].len, y, 0), P(g[i], 0, y, 0)], f[i].n + Vector3.DOWN * 0.5, true)
			on_wall(HOARD, g[i], 0, g[i].len, y, y + 2.4, 0.0, "scribesolid")
		else:
			poly("", "plain", [P(g[i], 0, y, 0), P(g[i], g[i].len, y, 0), P(g[i], g[i].len, y + 2.4, 0), P(g[i], 0, y + 2.4, 0)], g[i].n, OAK_B)
	var e := o + 0.55
	tall_roof(x0 - e, x1 + e, z0 - e, z1 + e, y + 2.3, h)
	return f


## Stone props that stand on a tower's corners, each with two crossed blocks on its head.
func corner_props(x0: float, x1: float, z0: float, z1: float, y: float, low := [0.0, 0.0, 0.0, 0.0]) -> void:
	if lod == 2:
		return
	var i := 0
	for c: Vector2 in [Vector2(x0, z1), Vector2(x1, z1), Vector2(x1, z0), Vector2(x0, z0)]:
		block("plain", c.x - 0.5, c.x + 0.5, low[i] if low[i] > 0.0 else ROOT, y, c.y - 0.5, c.y + 0.5, TRIM_.darkened(0.04), TRIM_)
		if lod == 0 and i < 3:
			block("plain", c.x - 1.0, c.x + 1.0, y, y + 0.8, c.y - 0.42, c.y + 0.42, TRIM_.lightened(0.04), TRIM_.lightened(0.2))
			block("plain", c.x - 0.42, c.x + 0.42, y + 0.01, y + 0.81, c.y - 1.0, c.y + 1.0, TRIM_.lightened(0.08), TRIM_.lightened(0.2))
		else:
			block("plain", c.x - 0.8, c.x + 0.8, y, y + 0.8, c.y - 0.8, c.y + 0.8, TRIM_.lightened(0.04), TRIM_.lightened(0.2))
		i += 1


## Wall whose top slopes from yl at its left end to yr at its right, with a thick stone rim on it.
func raked(f: Dictionary, yl: float, yr: float, rim := true) -> void:
	var y := minf(yl, yr)
	mason(f, 0, y, KS)
	var p := [P(f, 0, y, 0), P(f, f.len, y, 0), P(f, 0, yl, 0) if yl > yr else P(f, f.len, yr, 0)]
	if lod == 2:
		poly("", "plain", p, f.n, plain_colour(KS))
	else:
		var r := Rect2((STONES.position + Vector2.ONE) / 512.0, (STONES.size - Vector2(2, 2)) / 512.0)
		var q := func(v: Vector3) -> Vector2: return r.position + Vector2(clampf((v - P(f, 0, 0, 0)).dot(f.u) / f.len, 0, 1) * r.size.x, r.size.y * (1.0 - clampf((v.y - y) / mason_size.y, 0, 1)))
		poly("", "scribesolid", p, f.n, KS, p.map(q))
	if rim:
		coping(P(f, -0.2, yl, 0), P(f, f.len + 0.2, yr, 0), f.n)


## Thick stones along the top of a wall, from a to b_; `out`: the side they stand out on.
func coping(a: Vector3, b_: Vector3, out: Vector3, t := 0.75) -> void:
	if lod == 2:
		return
	var o := out.normalized() * 0.22
	var i := -out.normalized() * 0.55
	var up := Vector3(0, t * 0.6, 0)
	var dn := Vector3(0, -t * 0.4, 0)
	var n := maxi(1, roundi(a.distance_to(b_) / 4.0)) if lod == 0 else 1
	for k in n:
		var p := a.lerp(b_, float(k) / n)
		var q := a.lerp(b_, float(k + 1) / n)
		var c := TRIM_.lightened(0.02 + 0.07 * (k % 2))
		poly("", "plain", [p + o + dn, q + o + dn, q + o + up, p + o + up], out, c)
		poly("", "plain", [p + o + up, q + o + up, q + i + up, p + i + up], Vector3.UP, c.lightened(0.16))
	poly("", "plain", [a + i + dn, b_ + i + dn, b_ + i + up, a + i + up], -out, TRIM_)
	for e: Array in [[a, a - b_], [b_, b_ - a]]:
		poly("", "plain", [e[0] + o + dn, e[0] + i + dn, e[0] + i + up, e[0] + o + up], e[1], TRIM_.lightened(0.05))


## Wall with one great open arch; it is `t` thick. The arch's picture fills the frame.
func great_arch(f: Dictionary, y: float, t := 0.9) -> void:
	if lod == 2:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, y, 0), P(f, 0, y, 0)], f.n, plain_colour(KS).darkened(0.18))
		return
	var a: float = f.len * 0.2
	k_(OPEN_ARCH, [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, y, 0), P(f, 0, y, 0)], f.n)
	k_(OPEN_ARCH, [P(f, f.len, 0, -t), P(f, 0, 0, -t), P(f, 0, y, -t), P(f, f.len, y, -t)], -f.n)
	for u: Array in [[0.0, a], [f.len - a, f.len]]:
		for d: float in [0.0, -t]:
			poly("", "plain", [P(f, u[0], ROOT, d), P(f, u[1], ROOT, d), P(f, u[1], 0, d), P(f, u[0], 0, d)], f.n if d == 0.0 else -f.n, TRIM_.darkened(0.06))
	var n := 6 if lod == 0 else 3
	var r: float = f.len * 0.305
	var ry := y * 0.271
	var line := [P(f, f.len / 2 - r, ROOT, 0)]
	for i in n + 1:
		line.append(P(f, f.len / 2 - cos(PI * i / n) * r, y * 0.576 + sin(PI * i / n) * ry, 0))
	line.append(P(f, f.len / 2 + r, ROOT, 0))
	var back: Vector3 = f.n * -t
	var mid := P(f, f.len / 2, y * 0.5, 0)
	for i in line.size() - 1:
		poly("", "plain", [line[i], line[i + 1], line[i + 1] + back, line[i] + back], mid - (line[i] + line[i + 1]) / 2.0, TRIM_.darkened(0.16))


## Lean-to roof of tiles; a, b_ lower corners (left, right), c, d upper (right, left).
func tiled_lean(a: Vector3, b_: Vector3, c: Vector3, d: Vector3) -> void:
	slope("shingles", [a, b_, c, d])


func tiled(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, along_x: bool, ends: Array = [-1.0, 1.0], over := 0.45) -> void:
	var a0 := (x0 if along_x else z0) - (over if -1.0 in ends else 0.0)
	var a1 := (x1 if along_x else z1) + (over if 1.0 in ends else 0.0)
	var mid := (z0 + z1) / 2.0 if along_x else (x0 + x1) / 2.0
	var half_ := (z1 - z0) / 2.0 if along_x else (x1 - x0) / 2.0
	var low := eave - (top - eave) / half_ * over
	var at := func(along: float, across: float, y: float) -> Vector3: return Vector3(along, y, mid + across) if along_x else Vector3(mid + across, y, along)
	for s: float in [-1.0, 1.0]:
		var p := [at.call(a0, (half_ + over) * s, low), at.call(a1, (half_ + over) * s, low), at.call(a1, 0.0, top), at.call(a0, 0.0, top)]
		slope("shingles", p)
		if lod > 0:
			continue
		var d := Vector3(0, -0.5, 0)
		for k: float in ends:
			var i := 0 if k < 0.0 else 1
			var o: Vector3 = Vector3(k, 0, 0) if along_x else Vector3(0, 0, k)
			poly("", "plain", [p[i], p[3 - i], p[3 - i] + d, p[i] + d], o, OAK_B.lightened(0.08))
	if lod == 0:
		pole(at.call(a0, 0.0, top), at.call(a1, 0.0, top), 0.22, 0.22, 3, RIDGE_, true)


## Pile of logs against a wall; it stands on the land.
func log_pile(f: Dictionary, u: float, w := 3.0, h := 1.7, d := 1.3) -> void:
	if lod == 2:
		return
	k_(LOG_ENDS, [P(f, u, -0.1, d), P(f, u + w, -0.1, d), P(f, u + w, h, d), P(f, u, h, d)], f.n)
	for s: Array in [[u, u + w * 0.24, -1.0], [u + w, u + w * 0.76, 1.0]]:
		poly("", "wood", [P(f, s[0], -0.1, d), P(f, s[0], -0.1, 0), P(f, s[1], h - 0.1, 0), P(f, s[1], h - 0.1, d)], f.u * s[2] + Vector3.UP, Color(1.0, 0.88, 0.76), [Vector2(0, 0.6), Vector2(0.4, 0.6), Vector2(0.4, 0), Vector2(0, 0)])
	poly("", "wood", [P(f, u + w * 0.24, h - 0.1, d), P(f, u + w * 0.76, h - 0.1, d), P(f, u + w * 0.76, h - 0.1, 0), P(f, u + w * 0.24, h - 0.1, 0)], Vector3.UP, Color(1.0, 0.92, 0.8), [Vector2(0, 0.4), Vector2(0.5, 0.4), Vector2(0.5, 0), Vector2(0, 0)])


func stone_bench(x0: float, x1: float, z0: float, z1: float) -> void:
	if lod > 0:
		return
	block("plain", x0, x1, 0.7, 0.95, z0, z1, TRIM_, TRIM_.lightened(0.2))
	var along := x1 - x0 > z1 - z0
	for s in 2:
		if along:
			var x := lerpf(x0 + 0.35, x1 - 0.35, s)
			block("plain", x - 0.2, x + 0.2, -0.6, 0.7, z0 + 0.1, z1 - 0.1, TRIM_.darkened(0.12), TRIM_)
		else:
			var z := lerpf(z0 + 0.35, z1 - 0.35, s)
			block("plain", x0 + 0.1, x1 - 0.1, -0.6, 0.7, z - 0.2, z + 0.2, TRIM_.darkened(0.12), TRIM_)


## Lantern on a beam that stands out of a wall.
func beam_lamp(f: Dictionary, u: float, y: float, out := 1.5) -> void:
	if lod > 0:
		return
	pole(P(f, u, y, -0.1), P(f, u, y, out + 0.3), 0.22, 0.2, 4, OAK_B, true)
	pole(P(f, u, y - 1.1, 0.0), P(f, u, y - 0.1, out * 0.65), 0.13, 0.13, 3, OAK_B)
	lamp(P(f, u, y - 1.15, out))


## Stone chimney against a wall, wider at its foot.
func tall_stack(f: Dictionary, u: float, y1: float, w := 1.5, step_y := 5.0) -> void:
	var a := u - w / 2
	var d := 1.0
	if lod == 2:
		poly("", "plain", [P(f, a, ROOT, d), P(f, a + w, ROOT, d), P(f, a + w, y1, d), P(f, a, y1, d)], f.n, plain_colour(KS))
		return
	var m := w * 0.3
	for q: Array in [[0.0, step_y, a - m, a + w + m, d + 0.35], [step_y + 1.0, y1, a, a + w, d]]:
		var c := [P(f, q[2], 0, 0), P(f, q[2], 0, q[4]), P(f, q[3], 0, q[4]), P(f, q[3], 0, 0)]
		var full: bool = q[0] > 0.0
		for i in 4 if full else 3:
			var p: Vector3 = c[i]
			var e: Vector3 = c[(i + 1) % 4]
			mason(frame(Vector2(p.x, p.z), Vector2(e.x, e.z), Vector2((c[0].x + c[2].x) / 2, (c[0].z + c[2].z) / 2)), q[0], q[1], KS)
	poly("", "plain", [P(f, a - m, step_y, d + 0.35), P(f, a + w + m, step_y, d + 0.35), P(f, a + w, step_y + 1.0, d), P(f, a, step_y + 1.0, d)], f.n + Vector3.UP, TRIM_)
	for s: Array in [[a - m, a, -1.0], [a + w + m, a + w, 1.0]]:
		poly("", "plain", [P(f, s[0], step_y, 0), P(f, s[0], step_y, d + 0.35), P(f, s[1], step_y + 1.0, d), P(f, s[1], step_y + 1.0, 0)], f.u * s[2] + Vector3.UP, TRIM_.darkened(0.05))
	var o := P(f, u, 0, d / 2)
	block("plain", o.x - w * 0.62, o.x + w * 0.62, y1 - 0.45, y1, o.z - w * 0.62, o.z + w * 0.62, TRIM_, TRIM_.lightened(0.12))
	poly("", "plain", [Vector3(o.x - 0.4, y1 + 0.03, o.z + 0.35), Vector3(o.x + 0.4, y1 + 0.03, o.z + 0.35), Vector3(o.x + 0.4, y1 + 0.03, o.z - 0.35), Vector3(o.x - 0.4, y1 + 0.03, o.z - 0.35)], Vector3.UP, DARK)


## Small dormer with leaded panes. It looks to +Z of its own place.
func stone_dormer(w: float, y0: float, y1: float, top: float, back: float) -> void:
	small_dormer(w, y0, y1, top, back)


## Cornice with teeth round the top of a wall, `h` high.
func cornice(f: Dictionary, y: float, h := 1.1, out := 0.25, left := 0.25, right := 0.25) -> void:
	if lod == 2:
		return
	var n := maxi(1, roundi((f.len + left + right) / 6.0))
	for i in n:
		var a := lerpf(-left, f.len + right, float(i) / n)
		var b_ := lerpf(-left, f.len + right, float(i + 1) / n)
		k_(CORNICE, [P(f, a, y, out), P(f, b_, y, out), P(f, b_, y + h, out), P(f, a, y + h, out)], f.n, true)
	poly("", "plain", [P(f, -left, y + h, out), P(f, f.len + right, y + h, out), P(f, f.len + right, y + h, -0.5), P(f, -left, y + h, -0.5)], Vector3.UP, TRIM_.lightened(0.18))
	poly("", "plain", [P(f, -left, y, out), P(f, f.len + right, y, out), P(f, f.len + right, y, 0), P(f, -left, y, 0)], Vector3.DOWN, TRIM_.darkened(0.3))


## Tall round column.
func tall_column(x: float, z: float, y0: float, y1: float, r := 0.55) -> void:
	if lod == 2:
		pole(Vector3(x, y0, z), Vector3(x, y1, z), r, r, 3, TRIM_)
		return
	var n := 5 if lod == 0 else 4
	block("plain", x - r * 1.45, x + r * 1.45, y0, y0 + 0.28, z - r * 1.45, z + r * 1.45, TRIM_, TRIM_.lightened(0.15))
	pole(Vector3(x, y0 + 0.28, z), Vector3(x, y1 - 0.3, z), r, r * 0.86, n, TRIM_.lightened(0.07))
	block("plain", x - r * 1.35, x + r * 1.35, y1 - 0.3, y1, z - r * 1.35, z + r * 1.35, TRIM_.lightened(0.1), TRIM_)
