class_name WoodsParts
extends TreeHouseParts
## Magic woods: crystals, standing stones with glowing marks, ferns, boulders, streams. Pictures: tools/make_woods_layers.py.

const CRYSTALS := Rect2(0, 0, 256, 128)      # violet, sea blue, amber, opal
const WELL := Rect2(256, 0, 128, 128)
const MARKS := Rect2(384, 0, 128, 128)
const MENHIR := Rect2(0, 128, 128, 128)
const FERN := Rect2(128, 128, 128, 96)
const LILIES := Rect2(256, 128, 64, 64)
const LOOPS := Rect2(320, 128, 128, 96)
const TURF := Color("6f8a42")
const ROCK_ := Color("8b8a84")


func w_(cell: Rect2, p: Array, out: Vector3, both := false, solid := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "woodssolid" if solid else "woods", col)


## Six-sided crystal with a point. lean: how far its tip stands out from its foot.
func crystal(at: Vector3, h: float, r: float, kind_: int, lean := Vector3.ZERO) -> void:
	var n := 6 if lod == 0 and r > 0.2 else 4
	var cell := part_of(CRYSTALS, 0.25 * kind_, 0.25 * kind_ + 0.25)
	var body := Rect2(cell.position + Vector2(0, 40), Vector2(64, 88))
	var top := Rect2((cell.position + Vector2(2, 2)) / 512.0, Vector2(60, 44) / 512.0)
	var tip := at + Vector3(0, h, 0) + lean
	for i in n:
		var p := polar(O_, r, 360.0 * i / n)
		var q := polar(O_, r, 360.0 * (i + 1) / n)
		var up := Vector3(0, h * 0.72, 0) + lean * 0.72
		w_(body, [at + q * 0.8, at + p * 0.8, at + p + up, at + q + up], p + q, false, true)
		poly("", "woodssolid", [at + q + up, at + p + up, tip], p + q + Vector3(0, r, 0), Color.WHITE, [Vector2(top.position.x, top.end.y), top.end, Vector2(top.get_center().x, top.position.y)])


const O_ := Vector2.ZERO


## Group of crystals on a heap of stones. kinds: tallest first.
func crystals(at: Vector3, h: float, kinds: Array) -> void:
	var r := h * 0.17
	crystal(at, h, r, kinds[0], Vector3(0.05, 0, 0.0) * h)
	var many := kinds.size() if lod == 0 else mini(kinds.size(), 3) if lod == 1 else 1
	for i in range(1, many):
		var a := 360.0 * i / (many - 1) + 40.0
		var k: float = [0.62, 0.5, 0.42, 0.34, 0.3][(i - 1) % 5]
		crystal(at + polar(O_, r * 1.45, a), h * k, r * (0.45 + 0.6 * k), kinds[i], polar(O_, h * k * 0.36, a))
	if lod < 2:
		for i in 5 if lod == 0 else 3:
			var a := 72.0 * i + 10.0
			boulder(at + polar(O_, r * 2.1, a, -0.12), h * 0.13, false)


## Rough stone; moss: a green cap.
func boulder(at: Vector3, r: float, moss := true) -> void:
	var n := 6 if lod == 0 else 4
	var ring := func(i: int, k: float, y: float) -> Vector3:
		var a := TAU * i / n + at.x
		var s := k * (0.86 + 0.24 * fposmod(sin((i % n) * 12.9 + at.z * 7.0 + at.x * 3.0) * 43.7, 1.0))
		return at + Vector3(cos(a) * r * s, y * r, sin(a) * r * s)
	var rows := [[1.05, -0.2], [1.0, 0.5], [0.6, 0.98]]
	for j in 2:
		for i in n:
			var p := [ring.call(i, rows[j][0], rows[j][1]), ring.call(i + 1, rows[j][0], rows[j][1]), ring.call(i + 1, rows[j + 1][0], rows[j + 1][1]), ring.call(i, rows[j + 1][0], rows[j + 1][1])]
			var mid: Vector3 = (p[0] + p[2]) / 2.0 - at
			var c := ROCK_.darkened(0.16 * float((i * 5 + j * 3) % 4) / 3.0)
			poly("", "plain", p, mid + Vector3(0, 0.2 + 0.4 * j, 0), c.lerp(MOSS, 0.55) if moss and j == 1 and i % 2 == 0 else c)
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return ring.call(i, 0.6, 0.98)), Vector3.UP, MOSS.darkened(0.06) if moss else ROCK_.lightened(0.10))


func fern(at: Vector3, w: float, turn := 0.0) -> void:
	leaf = 1.0
	for k in 2 if lod == 0 else 1:
		var d := polar(O_, w / 2.0, turn + 90.0 * k)
		w_(FERN, [at - d, at + d, at + d + Vector3(0, w * 0.62, 0), at - d + Vector3(0, w * 0.62, 0)], d.cross(Vector3.UP), true)
	leaf = 0.0


## Two standing stones and a lintel, built around the origin; the marks glow on both faces.
func trilithon(h: float, w: float, marks := true) -> void:
	for s: float in [-1.0, 1.0]:
		var x := w * s
		var b_ := [Vector2(x - 0.5, 0.42), Vector2(x + 0.5, 0.42), Vector2(x + 0.5, -0.42), Vector2(x - 0.5, -0.42)]
		var t_ := [Vector2(x - 0.38, 0.33), Vector2(x + 0.40, 0.33), Vector2(x + 0.40, -0.33), Vector2(x - 0.38, -0.33)]
		for i in 4:
			if lod == 2 and i % 2:
				continue
			var k := (i + 1) % 4
			var out: Vector2 = (b_[i] + b_[k]) / 2.0 - Vector2(x, 0)
			w_(part_of(MENHIR, 0.0, 0.5) if i % 2 == 0 else part_of(MENHIR, 0.5, 1.0), [v3(b_[i], -0.3), v3(b_[k], -0.3), v3(t_[k], h), v3(t_[i], h)], Vector3(out.x, 0, out.y), false, true)
		if marks and lod < 2:
			for z: float in [1.0, -1.0]:
				var c := part_of(MARKS, 0.0 if s * z < 0 else 0.5, 0.5 if s * z < 0 else 1.0)
				w_(c, [Vector3(x - 0.3 * z, h * 0.28, 0.42 * z), Vector3(x + 0.3 * z, h * 0.28, 0.42 * z), Vector3(x + 0.3 * z, h * 0.78, 0.39 * z), Vector3(x - 0.3 * z, h * 0.78, 0.39 * z)], Vector3(0, 0, z))
	var l := [Vector2(-w - 0.6, 0.5), Vector2(w + 0.55, 0.55), Vector2(w + 0.6, -0.5), Vector2(-w - 0.55, -0.55)]
	for i in 4:
		if lod == 2 and i % 2:
			continue
		var k := (i + 1) % 4
		var out: Vector2 = l[i] + l[k]
		var c := Rect2(MENHIR.position, Vector2(128 if i % 2 == 0 else 48, 60))
		w_(c, [v3(l[i], h), v3(l[k], h), v3(l[k] * 0.96, h + 0.72), v3(l[i] * 0.96, h + 0.72)], Vector3(out.x, 0, out.y), false, true)
	poly("", "plain", l.map(func(v: Vector2) -> Vector3: return v3(v * 0.96, h + 0.72)), Vector3.UP, ROCK_.lerp(MOSS, 0.6))
	if lod == 0:
		poly("", "plain", l.map(func(v: Vector2) -> Vector3: return v3(v, h)), Vector3.DOWN, ROCK_.darkened(0.4))


## Old tree of a wood: trunk, roots, arms and crowns. lean: where its crown hangs over.
func old_oak(c: Vector2, ground_y: float, h: float, r: float, lean: Vector3, crowns: Array, bark: Array[Color]) -> void:
	var b_ := Vector3(c.x, ground_y, c.y)
	var line := [b_ - Vector3(0, 0.8, 0), b_ + Vector3(0, 0.7, 0), b_ + Vector3(0, h * 0.32, 0) + lean * 0.12, b_ + Vector3(0, h * 0.58, 0) + lean * 0.4, b_ + Vector3(0, h * 0.82, 0) + lean * 0.75]
	if lod == 0:
		mossy(line, [r * 1.7, r * 1.25, r * 0.92, r * 0.8, r * 0.42], 6, bark, 0.16)
		for i in 5:
			var a := 72.0 * i + c.x * 31.0
			var l := r * rng.randf_range(2.6, 3.3)
			var knee := b_ + polar(O_, r * 1.7, a, 0.35)
			var end := b_ + polar(O_, l, a + 9.0, -0.12)
			for v: float in [knee.x, knee.z]:
				l = 0.0 if absf(v) > 7.5 else l
			if l == 0.0 or maxf(absf(end.x), absf(end.z)) > 7.8:     # no root over the edge
				continue
			mossy([b_ + polar(O_, r * 0.7, a, 1.2 * r), knee, end], [r * 0.45, r * 0.32, 0.05], 3, bark)
	else:
		mossy([line[0], line[2], line[4]], [r * 1.6, r * 0.9, r * 0.45], 4 if lod == 1 else 3, bark)
	var many := crowns.size() if lod == 0 else mini(2, crowns.size()) if lod == 1 else 1
	for i in many:
		var k: Array = crowns[i]
		var at: Vector3 = b_ + Vector3(0, h, 0) + lean + k[0]
		var room_ := 7.95 - 1.45 * float(k[1])
		at = Vector3(clampf(at.x, -room_, room_), at.y, clampf(at.z, -room_, room_))
		if lod == 2:
			ball(at, float(k[1]) * 1.15)
			continue
		wood_().dome(CROWN, at, k[1], k[2], 10.0)
		if lod == 0 and i > 0:
			mossy([line[3], (line[3] + at) / 2.0 - Vector3(0, 0.25, 0), at + Vector3(0, 0.2, 0)], [r * 0.42, r * 0.28, 0.06], 4, bark)


## Falling water between two levels, with foam below.
func little_falls(a: Vector3, b_: Vector3, drop: float, out: Vector3) -> void:
	var o := out.normalized()
	b(FALLS, [a - Vector3(0, drop, 0) + o * 0.45, b_ - Vector3(0, drop, 0) + o * 0.45, b_ + o * 0.12, a + o * 0.12], o + Vector3(0, 0.4, 0), true)
	b(Rect2(FALLS.position, Vector2(64, 30)), [a + o * 0.12, b_ + o * 0.12, b_ - o * 0.25, a - o * 0.25], Vector3.UP)


# ---------- the ground of a grove: a low mound that runs out into the meadow, so that no wall shows on flat land ----------

const SEAL := Rect2(0, 256, 256, 256)
const GARLANDS := Rect2(256, 256, 256, 64)
const LOBES := Rect2(256, 320, 256, 48)

var glade_edge := PackedVector2Array()
var glade_high := 0.6
var glade_rim := 1.6


## Height of the ground at a place on the mound.
func grass_at(x: float, z: float) -> float:
	var v := Vector2(x, z)
	if v.length() < 0.1:
		return glade_high
	for i in glade_edge.size():
		var hit: Variant = Geometry2D.segment_intersects_segment(O_, v.normalized() * 14.0, glade_edge[i], glade_edge[(i + 1) % glade_edge.size()])
		if hit != null:
			return lerpf(0.03, glade_high, clampf(((hit as Vector2).length() - v.length()) / glade_rim, 0.0, 1.0))
	return 0.03


func up_on(deg: float, r: float) -> Vector3:
	var p := polar(O_, r, deg)
	return Vector3(p.x, grass_at(p.x, p.z) - 0.02, p.z)


func grass_mound(radii: Array, high: float) -> void:
	glade_edge = PackedVector2Array()
	glade_high = high
	for i in radii.size():
		var p := polar(O_, radii[i], 360.0 * i / radii.size())
		glade_edge.append(Vector2(clampf(p.x, -7.9, 7.9), clampf(p.z, -7.9, 7.9)))
	var inner := PackedVector2Array()
	for v in glade_edge:
		inner.append(v - v.normalized() * glade_rim)
	yard(inner, high, "plain", TURF, TURF, false)
	var n := glade_edge.size()
	for i in n:
		var k := (i + 1) % n
		var c := TURF.darkened(0.04 + 0.07 * (i % 2))
		poly("", "plain", [v3(glade_edge[i], 0.03), v3(glade_edge[k], 0.03), v3(inner[k], high)], Vector3.UP, c)
		poly("", "plain", [v3(glade_edge[i], 0.03), v3(inner[k], high), v3(inner[i], high)], Vector3.UP, c.lightened(0.03))
		wall("fieldstone", frame(glade_edge[i], glade_edge[k], O_), DEEP, 0.03, Color(0.80, 0.74, 0.66))     # shows only where the land falls away


## Round of pictures or plain colour between two rings.
func round_band(r0: float, y0: float, r1: float, y1: float, n: int, cell := Rect2(), mat := "plain", col := Color.WHITE, per := 1) -> void:
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var p := [polar(O_, r0, z, y0), polar(O_, r0, a, y0), polar(O_, r1, a, y1), polar(O_, r1, z, y1)]
		var out := polar(O_, 1.0, (a + z) / 2.0) + Vector3(0, 2.0 * signf(r0 - r1) * absf(r0 - r1) / maxf(0.05, absf(y1 - y0)), 0)
		if mat == "plain":
			poly("", "plain", p, out, col)
		else:
			pic(part_of(cell, float(i % per) / per, float(i % per + 1) / per), p, out, false, mat, col)
