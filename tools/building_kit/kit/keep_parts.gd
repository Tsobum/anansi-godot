class_name KeepParts
extends ScribeParts
## The Keep: walls of pale weathered limestone, battlements on corbels, a timber storey under blue slates, gothic windows, banners and pennants.
## No ground of its own (`free`): walls go on under the land. Pictures: tools/make_keep_layers.py.

const LIMESTONE := Rect2(0, 0, 192, 128)
const CORBEL_TABLE := Rect2(192, 0, 160, 32)
const WOOD_CORBELS := Rect2(352, 0, 160, 32)
const FRAMED := Rect2(192, 32, 160, 96)
const KEEP_SLATE := Rect2(352, 32, 160, 96)
const GOTHIC := Rect2(0, 128, 112, 144)
const PAIR := Rect2(112, 128, 80, 80)
const LANCET := Rect2(192, 128, 40, 96)
const PORTCULLIS := Rect2(232, 128, 128, 144)
const PLANK_DOOR := Rect2(360, 128, 88, 128)
const BARRED_LIGHT := Rect2(448, 128, 64, 64)
const DORMER := Rect2(448, 192, 64, 64)
const CHEVRON_CLOTH := Rect2(0, 272, 40, 96)
const SUN_CLOTH := Rect2(40, 272, 40, 96)
const QUARTER_CLOTH := Rect2(80, 272, 40, 96)
const MOON_CLOTH := Rect2(120, 272, 40, 96)
const STRIPE_CLOTH := Rect2(160, 272, 40, 96)
const PENNANT := Rect2(200, 272, 160, 48)
const YARD := Rect2(200, 320, 160, 48)
const CORNER_STONES := Rect2(360, 320, 32, 96)
const LIME_T := Color("ddd3b0")      # cut stone: merlons, copings, steps
const SLATE_D := Color("5c6a7e")


func begin_keeps() -> void:
	free = true
	mason_cell = LIMESTONE
	mason_sheet = "keepsolid"
	mason_size = Vector2(9.0, 6.0)


func c_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "keepsolid" if solid else "keep", col)


## A picture on a wall: its middle at u, w wide and as tall as the picture asks, from y up. Left out in the far version.
func on_c(cell: Rect2, f: Dictionary, u: float, y: float, w: float, d := 0.06) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + w * cell.size.y / cell.size.x, d, "keep")


func quoin(f: Dictionary, y0: float, y1: float, left := true, right := true) -> void:
	if lod > 0:
		return
	var n := maxi(1, roundi((y1 - y0) / 6.0))
	for s: Array in [[0.0, 1.1, left], [f.len, -1.1, right]]:
		for k in n if s[2] else 0:
			var a := lerpf(y0, y1, float(k) / n)
			var b_ := lerpf(y0, y1, float(k + 1) / n)
			c_(CORNER_STONES, [P(f, s[0], a, 0.04), P(f, s[0] + s[1], a, 0.04), P(f, s[0] + s[1], b_, 0.04), P(f, s[0], b_, 0.04)], f.n, true)


## Picture that repeats along a band of wall; p as in `quad`. unit: width of one copy.
func band(cell: Rect2, p: Array, out: Vector3, unit: float, sheet := "keepsolid") -> void:
	var n := maxi(1, roundi(p[0].distance_to(p[1]) / unit / (1.0 if lod == 0 else 2.0)))
	for i in n:
		var a := float(i) / n
		var b_ := float(i + 1) / n
		pic(cell, [p[0].lerp(p[1], a), p[0].lerp(p[1], b_), p[3].lerp(p[2], b_), p[3].lerp(p[2], a)], out, false, sheet)


## Four walls of cut stone from the land up, with corner stones. skip: walls that nobody sees.
func square_tower(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, skip: Array = [], stones_from := 0.0) -> Array[Dictionary]:
	var f := room(x0, x1, z0, z1)
	for i in 4:
		if i not in skip:
			mason(f[i], y0, y1, Color.WHITE)
			quoin(f[i], maxf(y0, stones_from), y1)
	return f


## Battlement on corbels on the four sides of a tower (or some of them), with the floor behind it. many: merlons on each side.
func crown(x0: float, x1: float, z0: float, z1: float, y: float, h: float, many: Array, on: Array = [0, 1, 2, 3], out := 0.45, floor_ := true) -> void:
	var f := room(x0, x1, z0, z1)
	var g := room(x0 - out, x1 + out, z0 - out, z1 + out)
	if lod == 2:      # from far away a plain head
		for i: int in on:
			mason(g[i], y - 0.4, y + h + 0.5, Color.WHITE)
		pave(x0 - out, x1 + out, z0 - out, z1 + out, y + h + 0.5)
		return
	for i: int in on:
		if lod < 2:
			band(CORBEL_TABLE, [P(f[i], 0, y - 1.0, 0.02), P(f[i], f[i].len, y - 1.0, 0.02), P(g[i], g[i].len, y, 0), P(g[i], 0, y, 0)], f[i].n, 6.0)
		mason(g[i], y, y + h, Color.WHITE)
		parapet(g[i], y + 0.1, h - 0.1, -0.5, 0.0, LIME_T)
		var a := P(g[i], 0, 0, -0.25)
		var e := P(g[i], g[i].len, 0, -0.25)
		if many[i] > 0:
			teeth(Vector2(a.x, a.z), Vector2(e.x, e.z), y + h, [many[i], maxi(2, many[i] / 2), 2][lod])
	if floor_:
		pave(x0 - out, x1 + out, z0 - out, z1 + out, y + 0.1)


## Merlons that begin and end on a corner.
func teeth(p: Vector2, q: Vector2, y: float, n: int, h := 0.95) -> void:
	var share := 0.58
	var d := (q - p) / (n - 1 + share) if n > 1 else (q - p)
	var u := d.normalized()
	var v := Vector2(-u.y, u.x) * 0.25
	for i in n:
		var a := p + d * i
		var e := a + d * share
		var c := [a + v, e + v, e - v, a - v]
		for k in 4:
			if lod == 2 and k % 2 == 1:
				continue
			var m: Vector2 = (c[k] + c[(k + 1) % 4]) / 2.0 - (a + e) / 2.0
			poly("", "plain", [v3(c[k], y), v3(c[(k + 1) % 4], y), v3(c[(k + 1) % 4], y + h), v3(c[k], y + h)], Vector3(m.x, 0, m.y), LIME_T.darkened(0.03 * k))
		poly("", "plain", c.map(func(w: Vector2) -> Vector3: return v3(w, y + h)), Vector3.UP, LIME_T.lightened(0.3))


func pave(x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	if lod == 2:
		poly("", "plain", [Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0)], Vector3.UP, LIME_T.darkened(0.08))
		return
	var n := maxi(1, roundi((z1 - z0) / (3.6 if lod == 0 else 8.0)))
	for i in n:
		var a := lerpf(z1, z0, float(i) / n)
		var b_ := lerpf(z1, z0, float(i + 1) / n)
		band(YARD, [Vector3(x0, y, a), Vector3(x1, y, a), Vector3(x1, y, b_), Vector3(x0, y, b_)], Vector3.UP, 12.0)


## Free-standing wall with a walk behind its battlement, outside from a to b (left to right as seen from outside).
func curtain(a: Vector2, b_: Vector2, h: float, n: int, thick := 1.3) -> Dictionary:
	var f := frame(a, b_, Vector2.ZERO)
	var o := 0.35
	if lod == 2:
		mason(f, 0, h + 1.2, Color.WHITE)
		poly("", "plain", [P(f, 0, h + 1.2, 0), P(f, f.len, h + 1.2, 0), P(f, f.len, h + 1.2, -thick), P(f, 0, h + 1.2, -thick)], Vector3.UP, LIME_T)
		poly("", "plain", [P(f, 0, 0, -thick), P(f, f.len, 0, -thick), P(f, f.len, h + 1.2, -thick), P(f, 0, h + 1.2, -thick)], -f.n, LIME_T.darkened(0.1))
		return f
	mason(f, 0, h, Color.WHITE)
	if lod < 2:
		band(CORBEL_TABLE, [P(f, 0, h - 1.0, 0.02), P(f, f.len, h - 1.0, 0.02), P(f, f.len, h, o), P(f, 0, h, o)], f.n, 6.0)
	mason(f, h, h + 0.8, Color.WHITE, 0.0, NAN, o)
	parapet(f, h, 0.8, o - 0.5, o, LIME_T)
	poly("", "plain", [P(f, 0, h, 0), P(f, f.len, h, 0), P(f, f.len, h, -thick), P(f, 0, h, -thick)], Vector3.UP, LIME_T.darkened(0.04))
	mason({"o": P(f, f.len, 0, -thick), "u": -f.u, "n": -f.n, "len": f.len}, 0.0 if lod == 2 else 0.02, h, Color.WHITE)
	var p := P(f, 0, 0, o - 0.25)
	var q := P(f, f.len, 0, o - 0.25)
	teeth(Vector2(p.x, p.z), Vector2(q.x, q.z), h + 0.8, [n, maxi(2, n / 2), 2][lod])
	return f


## Buttress: a foot, a step and a sloping head.
func stepped_pier(f: Dictionary, u: float, y: float, w := 1.3, out := 1.3) -> void:
	if lod == 2:
		return
	var a := u - w / 2
	var b_ := u + w / 2
	var k := out * 0.62
	var m := y * 0.52
	var rows := [[ROOT, out], [m, out], [m + 0.6, k], [y - 1.1, k], [y, 0.0]] if lod == 0 else [[ROOT, out], [y - 1.4, k], [y, 0.0]]
	for i in rows.size() - 1:
		var p: Array = rows[i]
		var q: Array = rows[i + 1]
		var steep: bool = q[1] < p[1] and (lod == 0 or i > 0)
		poly("", "plain", [P(f, a, p[0], p[1]), P(f, b_, p[0], p[1]), P(f, b_, q[0], q[1]), P(f, a, q[0], q[1])], f.n + (Vector3.UP if steep else Vector3.ZERO), LIME_T.lightened(0.14 if steep else 0.0))
		for s: float in [a, b_]:
			poly("", "plain", [P(f, s, p[0], 0), P(f, s, p[0], p[1]), P(f, s, q[0], q[1]), P(f, s, q[0], 0)], f.u * (-1.0 if s == a else 1.0), LIME_T.darkened(0.07))
	if lod == 0:
		pic(part_of(LIMESTONE, 0.0, 0.22), [P(f, a, 0, out + 0.02), P(f, b_, 0, out + 0.02), P(f, b_, m, out + 0.02), P(f, a, m, out + 0.02)], f.n, false, "keepsolid", Color.WHITE)


## String course.
func course(f: Dictionary, y: float, out := 0.18) -> void:
	if lod == 0:
		poly("", "plain", [P(f, -out, y, out), P(f, f.len + out, y, out), P(f, f.len + out, y + 0.35, out), P(f, -out, y + 0.35, out)], f.n, LIME_T)
		poly("", "plain", [P(f, -out, y + 0.35, out), P(f, f.len + out, y + 0.35, out), P(f, f.len, y + 0.55, 0), P(f, 0, y + 0.55, 0)], Vector3.UP, LIME_T.lightened(0.25))


## Cloth on a rod; y is its top.
func banner(cell: Rect2, f: Dictionary, u: float, y: float, w := 1.5, d := 0.16) -> void:
	if lod < 2:
		on_c(cell, f, u, y - w * 2.4, w, d)


## Long pennant on a pole, bent twice so that it has a shape from every side.
func pennant(at: Vector3, h: float, w := 5.0, turn := 0.0) -> void:
	pole(at, at + Vector3(0, h, 0), 0.14, 0.09, 4 if lod == 0 else 3, OAK_B)
	if lod == 0:
		pole(at + Vector3(0, h, 0), at + Vector3(0, h + 0.6, 0), 0.2, 0.0, 4, STEEL)
	var dn := Vector3(0, -w * 0.3, 0)
	var p := [Vector3(0, h - 0.15, 0), Vector3(0.36, h - 0.3, -0.12), Vector3(0.70, h - 0.1, 0.05), Vector3(1.0, h - 0.4, -0.06)]
	if lod > 0:
		p = [p[0], p[3]]
	var b_ := Basis(Vector3.UP, deg_to_rad(turn))
	for i in p.size() - 1:
		var a: Vector3 = at + b_ * (p[i] * Vector3(w, 1, w))
		var e: Vector3 = at + b_ * (p[i + 1] * Vector3(w, 1, w))
		c_(part_of(PENNANT, p[i].x, p[i + 1].x), [a + dn, e + dn, e, a], b_ * Vector3(0.05, 0, 1), false, true)


## Roof with four slopes and a ridge, flared at the eave. `along_x`: the ridge's direction; cut: half of the ridge's length.
func hipped(x0: float, x1: float, z0: float, z1: float, y: float, h: float, along_x: bool, cut: float) -> void:
	var m := Vector2((x0 + x1) / 2, (z0 + z1) / 2)
	var c := [Vector2(x0, z1), Vector2(x1, z1), Vector2(x1, z0), Vector2(x0, z0)]
	var r := Vector2(cut, 0) if along_x else Vector2(0, cut)
	var ends := c.map(func(v: Vector2) -> Vector2: return m + r * signf((v - m).dot(r)))
	var at := func(i: int, k: float) -> Vector3: return v3(c[i].lerp(ends[i], k), y + h * (k * 0.6 if k <= 0.2 else lerpf(0.12, 1.0, (k - 0.2) / 0.8)))
	var rows: Array = [[0.0, 0.2, 0.6, 1.0], [0.0, 0.2, 1.0], [0.0, 1.0]][lod]
	for i in 4:
		var j := (i + 1) % 4
		var mid: Vector2 = (c[i] + c[j]) / 2.0 - m
		var out := Vector3(mid.x, h * 0.4, mid.y)
		for k in rows.size() - 1:
			var p := [at.call(i, rows[k]), at.call(j, rows[k]), at.call(j, rows[k + 1]), at.call(i, rows[k + 1])]
			if lod == 2:
				poly("", "plain", p, out, SLATE_D)
				continue
			if p[2].distance_to(p[3]) < 0.05:
				var q := Rect2((KEEP_SLATE.position + Vector2.ONE) / 512.0, (KEEP_SLATE.size - Vector2(2, 2)) / 512.0)
				poly("", "keepsolid", [p[0], p[1], p[2]], out, Color.WHITE, [Vector2(q.position.x, q.end.y), q.end, Vector2(q.get_center().x, q.position.y)])
				continue
			var high: float = p[0].distance_to(p[3])
			var v := Rect2(KEEP_SLATE.position, KEEP_SLATE.size * Vector2(1.0, clampf(roundf(high / 5.4 * 8.0) / 8.0, 0.25, 1.0)))
			band(v, p, out, 9.0)
		if lod == 0:
			for k in rows.size() - 1:
				if absf(rows[k] - 0.6) > 0.01:
					var e: float = 1.0 if rows[k] > 0.1 else rows[k + 1]
					pole(at.call(i, rows[k]) + Vector3(0, 0.04, 0), at.call(i, e) + Vector3(0, 0.04, 0), 0.17, 0.17, 3, SLATE_D.lightened(0.12))
			var d := Vector3(0, -0.35, 0)
			poly("", "plain", [at.call(i, 0.0), at.call(j, 0.0), at.call(j, 0.0) + d, at.call(i, 0.0) + d], out * Vector3(1, 0, 1), OAK_B.darkened(0.15))
	if lod == 0:
		poly("", "plain", range(4).map(func(i: int) -> Vector3: return at.call(i, 0.0) - Vector3(0, 0.3, 0)), Vector3.DOWN, OAK_B.darkened(0.35))
		pole(v3(m - r, y + h + 0.05), v3(m + r, y + h + 0.05), 0.2, 0.2, 4, LEAD_)
	if lod < 2:
		for s: float in [-1.0, 1.0]:
			lead_point(v3(m + r * s, y + h), 2.4)


## Dormer under slates; it looks to +Z and its face stands at z = 0.
func slate_dormer(w: float, y: float, h: float, back: float) -> void:
	if lod == 2:
		return
	var f := room(-w / 2, w / 2, -back, 0.0)
	c_(DORMER, [P(f[0], 0, y, 0), P(f[0], w, y, 0), P(f[0], w, y + h, 0), P(f[0], 0, y + h, 0)], f[0].n, true)
	var top := y + h + w * 0.52
	poly("", "plain", [P(f[0], 0, y + h, 0), P(f[0], w, y + h, 0), Vector3(0, top, 0)], f[0].n, OAK_B)
	for i: int in [1, 3]:
		poly("", "plain", [P(f[i], 0, y, 0), P(f[i], back, y, 0), P(f[i], back, y + h, 0), P(f[i], 0, y + h, 0)], f[i].n, Color("d9cdb2"))
	for s: float in [-1.0, 1.0]:
		var e := Vector3((w / 2 + 0.3) * s, y + h - 0.25, 0.35)
		var p := [e, Vector3(e.x, e.y, -back - 0.6), Vector3(0, top + 0.1, -back - 0.6), Vector3(0, top + 0.1, 0.35)]
		if s < 0:
			p = [p[1], p[0], p[3], p[2]]
		c_(Rect2(KEEP_SLATE.position, Vector2(60, 36)), p, Vector3(s, 1, 0), true)


## Round tower. n sides; y1: where its head begins.
func round_tower(c: Vector2, r: float, y0: float, y1: float, n: int) -> void:
	for i in n:
		var a := polar(c, r, 360.0 * i / n + 22.5)
		var b_ := polar(c, r, 360.0 * (i + 1) / n + 22.5)
		var f := frame(Vector2(b_.x, b_.z), Vector2(a.x, a.z), c)
		if y0 <= 0.0 or lod == 2:
			poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0 if lod < 2 else y1, 0), P(f, 0, 0 if lod < 2 else y1, 0)], f.n, plain_colour(Color.WHITE).lerp(LIME_T, 0.5))
		if lod == 2:
			continue
		var m := maxi(1, roundi((y1 - y0) / (6.0 if lod == 0 else 14.0)))
		for k in m:
			c_(part_of(LIMESTONE, (i % 3) / 3.0, (i % 3 + 1) / 3.0), [P(f, 0, lerpf(y0, y1, float(k) / m), 0), P(f, f.len, lerpf(y0, y1, float(k) / m), 0), P(f, f.len, lerpf(y0, y1, float(k + 1) / m), 0), P(f, 0, lerpf(y0, y1, float(k + 1) / m), 0)], f.n, true)


## Battlement around a round tower.
func round_crown(c: Vector2, r: float, y: float, n: int) -> void:
	var o := r + 0.4
	var pl := Rect2()
	if lod < 2:
		hoop(c, r, y - 0.8, o, y, n, pl, 1, true, LIME_T.darkened(0.16), 22.5, 382.5)
	hoop(c, o, y, o, y + 0.9, n, pl, 1, true, LIME_T, 22.5, 382.5)
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(c, o, 360.0 * i / n + 22.5, y + (0.35 if lod < 2 else 0.9))), Vector3.UP, LIME_T.darkened(0.1))
	if lod == 2:
		return
	for i in n:
		var a := polar(c, o, 360.0 * i / n + 22.5)
		var b_ := polar(c, o, 360.0 * (i + 1) / n + 22.5)
		var p := Vector2(b_.x, b_.z).lerp(Vector2(a.x, a.z), 0.2)
		var q := Vector2(b_.x, b_.z).lerp(Vector2(a.x, a.z), 0.8)
		var k := 1.0 - 0.2 / r
		teeth(c + (p - c) * k, c + (p - c) * k + (q - p) * k, y + 0.9, 1, 0.8)
	if lod == 0:
		for i in n:
			var a := polar(c, o, 360.0 * i / n + 22.5, y + 0.9)
			var b_ := polar(c, o, 360.0 * (i + 1) / n + 22.5, y + 0.9)
			var e := polar(c, o - 0.45, 360.0 * (i + 1) / n + 22.5, y + 0.9)
			var g := polar(c, o - 0.45, 360.0 * i / n + 22.5, y + 0.9)
			poly("", "plain", [a, b_, e, g], Vector3.UP, LIME_T.lightened(0.2))
			poly("", "plain", [g, e, e - Vector3(0, 0.55, 0), g - Vector3(0, 0.55, 0)], polar(O_C, -1.0, 360.0 * (i + 0.5) / n + 22.5), LIME_T.darkened(0.15))


## Stone steps against a wall: they run down along the wall from u0 (at height y) to u1 (on the land), `wide` out from it.
func wall_steps(f: Dictionary, u0: float, u1: float, y: float, wide: float, landing := 2.2) -> void:
	if lod == 2:
		return
	var s := signf(u1 - u0)
	var n := 7 if lod == 0 else 3
	var l := P(f, u0 - s * landing, 0, 0)
	var a := P(f, u0, 0, wide)
	block("plain", minf(l.x, a.x), maxf(l.x, a.x), ROOT, y, minf(l.z, a.z), maxf(l.z, a.z), LIME_T.darkened(0.03), LIME_T.lightened(0.15))
	for i in n:
		var h := y * (1.0 - float(i + 1) / (n + 1))
		var p := P(f, lerpf(u0, u1, float(i) / n), 0, 0)
		var q := P(f, lerpf(u0, u1, float(i + 1) / n), 0, wide)
		block("plain", minf(p.x, q.x), maxf(p.x, q.x), ROOT if i == n - 1 else -0.1, h, minf(p.z, q.z), maxf(p.z, q.z), LIME_T.darkened(0.02 + 0.05 * (i % 2)), LIME_T.lightened(0.16))


## Well with a frame and a bucket's rope.
func well(x: float, z: float) -> void:
	if lod == 2:
		return
	var n := sides(8, 5)
	pole(Vector3(x, 0, z), Vector3(x, 1.2, z), 1.25, 1.2, n, LIME_T.darkened(0.06), true)
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return Vector3(x + cos(TAU * i / n) * 0.8, 1.23, z + sin(TAU * i / n) * 0.8)), Vector3.UP, Color("33465a"))
	for s: float in [-1.0, 1.0]:
		pole(Vector3(x + 1.15 * s, 0, z), Vector3(x + 1.15 * s, 3.4, z), 0.13, 0.13, 3, OAK_B)
	pole(Vector3(x - 1.35, 3.3, z), Vector3(x + 1.35, 3.3, z), 0.14, 0.14, 3, OAK_B)
	if lod == 0:
		pole(Vector3(x, 3.3, z), Vector3(x, 1.9, z), 0.04, 0.04, 3, STRAW)
		pole(Vector3(x, 1.45, z), Vector3(x, 1.95, z), 0.24, 0.32, 5, OAK_B.lightened(0.1), true)


## Spout under a battlement.
func spout(at: Vector3, dir: Vector3) -> void:
	if lod == 0:
		pole(at, at + dir * 1.0 + Vector3(0, 0.15, 0), 0.32, 0.12, 4, LIME_T.darkened(0.12), true)
