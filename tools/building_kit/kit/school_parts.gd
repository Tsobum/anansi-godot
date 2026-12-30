class_name SchoolParts
extends MillParts
## The mages' university: domes of glass bubbles, round terraces with arcades, a tower with swept gables, thin gilded spires, and the three
## wizards' towers. Middle and dome keep their places through all tiers. No ground of their own (`free`). Pictures: tools/make_school_layers.py.

const SHELL := Rect2(0, 0, 256, 256)
const GEMS := Rect2(256, 0, 160, 160)
const EGG := Rect2(416, 0, 96, 64)
const WINDOW_ROW := Rect2(416, 64, 96, 48)
const GLASS_ROOF := Rect2(416, 112, 96, 48)
const TALL_ARCHES := Rect2(256, 160, 128, 96)
const GALLERY := Rect2(384, 160, 128, 64)
const SCROLLS := Rect2(384, 224, 128, 32)
const INNER := Rect2(0, 256, 128, 96)
const OVAL := Rect2(128, 256, 64, 96)
const TWIN_LIGHTS := Rect2(192, 256, 96, 128)
const PORCH := Rect2(288, 256, 128, 160)
const GILDED_DOOR := Rect2(416, 256, 64, 112)
const LIGHT_ := Rect2(480, 256, 32, 96)
const GILT_SCALES := Rect2(0, 352, 128, 80)
const WHITE_SCALES := Rect2(128, 384, 128, 96)
const CLIPPED_ := Rect2(0, 432, 128, 48)
const RAIL_ := Rect2(0, 480, 128, 32)
const FLYER_ := Rect2(256, 416, 96, 64)
const BELFRY := Rect2(352, 416, 64, 96)
const COURSES := Rect2(416, 368, 96, 80)
const WOODEN := Rect2(416, 448, 48, 64)
const STEPS_ := Rect2(464, 448, 48, 64)
const WHITE_ := Color("cfcac4")
const WHITE_L := Color("ded9d0")
const LEAFY := Color("567a3c")
const HALL_ := Vector2(-1.0, -1.0)     # middle of the palace
const DOME_ := Vector2(6.9, -3.2)      # middle of the great dome
const OGEE := [[1.0, 0.0], [0.55, 0.30], [0.22, 0.66], [0.0, 1.0]]


func s_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "schoolsolid" if solid else "school", col)


func on_s(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.05, solid := false, col := Color.WHITE) -> void:
	s_(cell, [P(f, u - w / 2, y0, d), P(f, u + w / 2, y0, d), P(f, u + w / 2, y1, d), P(f, u - w / 2, y1, d)], f.n, solid, false, col)


func sides(near: int, mid: int, far := 6) -> int:
	return [near, mid, far][lod]


## A band around c, from r0 at y0 to r1 at y1. `per` sides share one picture; without a picture it is plain.
func hoop(c: Vector2, r0: float, y0: float, r1: float, y1: float, n: int, cell := Rect2(), per := 1, solid := true, col := Color.WHITE, a0 := 0.0, a1 := 360.0) -> void:
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		var p := [polar(c, r0, z, y0), polar(c, r0, a, y0), polar(c, r1, a, y1), polar(c, r1, z, y1)]
		var out := polar(O_C, 1.0, (a + z) / 2.0) * maxf(0.02, absf(y1 - y0)) + Vector3.UP * (r0 - r1)
		if cell.size.x > 0.0 and lod < 2:
			var k := float(per - 1 - i % per) / per
			s_(part_of(cell, k, k + 1.0 / per), p, out, solid, false, col)
		else:
			poly("", "plain", p, out, col)


func disc_(c: Vector2, r: float, y: float, n: int, col := WHITE_L) -> void:
	flat_disc(c, r, y, n, true, col)


## Dome under a picture drawn as seen from above.
func bubble_dome(c: Vector2, r: float, y: float, h: float, n: int, rows: int, cell: Rect2, plain_: Color) -> void:
	var at := func(t: float, a: float) -> Vector3: return polar(c, r * cos(t), a, y + h * sin(t))
	var uv := func(t: float, a: float) -> Vector2:
		var d := (0.5 - t / PI) * 0.97
		return (cell.position + cell.size * (Vector2(0.5, 0.5) + Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a))) * d)) / 512.0
	for j in rows:
		var t := PI / 2.0 * j / rows
		var u := PI / 2.0 * (j + 1) / rows
		for i in n:
			var a := 360.0 * i / n
			var z := 360.0 * (i + 1) / n
			var q := [[t, z], [t, a], [u, a], [u, z]] if j < rows - 1 else [[t, z], [t, a], [u, a]]
			var out: Vector3 = polar(O_C, cos((t + u) / 2.0), (a + z) / 2.0, sin((t + u) / 2.0))
			if lod < 2:
				poly("", "schoolsolid", q.map(func(k: Array) -> Vector3: return at.call(k[0], k[1])), out, Color.WHITE, q.map(func(k: Array) -> Vector2: return uv.call(k[0], k[1])))
			else:
				poly("", "plain", q.map(func(k: Array) -> Vector3: return at.call(k[0], k[1])), out, plain_)


## Gilded point: a flared foot, a bead and a needle.
func needle(at: Vector3, h: float, r: float, foot := GILT) -> void:
	if lod == 0:
		pole(at, at + Vector3(0, h * 0.3, 0), r, r * 0.3, 6, foot)
		pole(at + Vector3(0, h * 0.3, 0), at + Vector3(0, h * 0.38, 0), r * 0.5, r * 0.5, 4, GILT.lightened(0.1), true)
		pole(at + Vector3(0, h * 0.38, 0), at + Vector3(0, h, 0), r * 0.32, 0.0, 4, GILT)
	else:
		pole(at, at + Vector3(0, h, 0), r * 0.75, 0.0, 4, GILT)


## Slim round turret with a tall point.
func turret_(at: Vector3, h: float, r: float, point: float, cap: Color) -> void:
	var n := 6 if lod == 0 else 4
	var up := func(y: float) -> Vector3: return at + Vector3(0, y, 0)
	if lod == 0:
		pole(at, up.call(h * 0.3), r * 1.35, r * 1.2, n, WHITE_)
		pole(up.call(h * 0.3), up.call(h), r, r, n, WHITE_L)
		pole(up.call(h - 0.12), up.call(h + 0.22), r * 1.45, r * 1.45, n, GILT, true)
		pole(up.call(h + 0.2), up.call(h + point * 0.32), r * 1.05, r * 0.62, n, cap)
		pole(up.call(h + point * 0.32), up.call(h + point), r * 0.6, 0.0, 4, GILT if cap == GILT else cap.lerp(GILT, 0.35))
	else:
		pole(at, up.call(h), r, r, n, WHITE_L)
		pole(up.call(h), up.call(h + point), r * 1.05, 0.0, n, cap)


## Swept roof along the local z axis, w: half its width. Faces at both ends if `faces`; cell: picture of a face, taken from `eave_v` of its height upwards.
func swept(w: float, z0: float, z1: float, y: float, h: float, cell: Rect2, col := Color.WHITE, over := 0.25) -> void:
	for s: float in [-1.0, 1.0]:
		for k in 3 if lod == 0 else 2:
			var a: Array = OGEE[k] if lod == 0 else OGEE[[0, 1, 3][k]]
			var e: Array = OGEE[k + 1] if lod == 0 else OGEE[[0, 1, 3][k + 1]]
			var k0 := (w + over) * s
			var p := [Vector3(k0 * a[0], y + h * a[1], z1), Vector3(k0 * a[0], y + h * a[1], z0), Vector3(k0 * e[0], y + h * e[1], z0), Vector3(k0 * e[0], y + h * e[1], z1)]
			if s < 0.0:
				p = [p[1], p[0], p[3], p[2]]
			var v := Rect2(cell.position + Vector2(0, cell.size.y * (1.0 - e[1])), Vector2(cell.size.x, cell.size.y * (e[1] - a[1])))
			s_(v, p, Vector3(s, 1.2, 0), true, false, col)
			if lod == 0:
				var d := Vector3(0, -0.28, 0)
				poly("", "plain", [p[0] + d, p[1] + d, p[2] + d, p[3] + d], Vector3(-s, -1.2, 0), WHITE_.darkened(0.3))
				for z: float in [z0, z1]:      # edge of the roof
					poly("", "plain", [Vector3(k0 * a[0], y + h * a[1] - 0.28, z), Vector3(k0 * a[0], y + h * a[1], z), Vector3(k0 * e[0], y + h * e[1], z), Vector3(k0 * e[0], y + h * e[1] - 0.28, z)], Vector3(0, 0, 1.0 if z == z1 else -1.0), WHITE_L)


## Wall that ends in a swept gable, looking along local +z (or -z with s = -1). The picture's gable takes `share` of its height.
func swept_face(cell: Rect2, w: float, z: float, y0: float, y: float, h: float, share: float, s := 1.0, solid := true) -> void:
	var rows := [[1.0, y0, 1.0]]
	for o: Array in OGEE:
		rows.append([o[0], y + h * o[1], share * (1.0 - o[1])])
	var r := Rect2((cell.position + Vector2.ONE) / 512.0, (cell.size - Vector2(2, 2)) / 512.0)
	for k in rows.size() - 1:
		var p := []
		var t := []
		for q: Array in [[-1.0, k], [1.0, k], [1.0, k + 1], [-1.0, k + 1]]:
			var row: Array = rows[q[1]]
			p.append(Vector3(w * row[0] * q[0] * s, row[1], z))
			t.append(r.position + r.size * Vector2(0.5 + 0.5 * row[0] * q[0], row[2]))
		if row_end(rows, k):
			p.pop_back()
			t.pop_back()
		poly("", "schoolsolid" if solid else "school", p, Vector3(0, 0, s), Color.WHITE, t)


func row_end(rows: Array, k: int) -> bool:
	return rows[k + 1][0] < 0.01


## Flying buttress as a thin slab: foot at a, head at b_.
func flying(a: Vector3, b_: Vector3, h: float, col: Color) -> void:
	var side := (b_ - a).cross(Vector3.UP).normalized()
	var w := side * 0.13
	for m: float in [1.0, -1.0]:
		var p := [a + w * m, Vector3(b_.x, a.y, b_.z) + w * m, Vector3(b_.x, a.y + h, b_.z) + w * m, a + w * m + Vector3(0, h, 0)]
		s_(FLYER_, p, side * m, false, false, col)
	if lod == 0:
		var mid := a.lerp(Vector3(b_.x, a.y, b_.z), 0.5) + Vector3(0, h * 0.82, 0)
		poly("", "plain", [a + w + Vector3(0, h * 0.36, 0), mid + w, mid - w, a - w + Vector3(0, h * 0.36, 0)], Vector3.UP, stone_like(col).lightened(0.12))
		poly("", "plain", [mid + w, b_ + w - Vector3(0, b_.y - a.y - h, 0), b_ - w - Vector3(0, b_.y - a.y - h, 0), mid - w], Vector3.UP, stone_like(col).lightened(0.12))


## Clipped hedge around c.
func hedge_ring(c: Vector2, r0: float, r1: float, y: float, h: float, a0: float, a1: float, n: int, ground := false) -> void:
	if lod == 2:
		return
	leaf = 2.0
	hoop(c, r1, y, r1 - 0.12, y + h, n, CLIPPED_, 2, true, Color.WHITE, a0, a1)
	hoop(c, r1 - 0.12, y + h, r0, y + h + 0.05, n, Rect2(), 1, true, LEAFY.lightened(0.1), a0, a1)
	if ground:
		hoop(c, r1, ROOT, r1, y, n, Rect2(), 1, true, LEAFY.darkened(0.3), a0, a1)
	for a: float in [a0, a1] if a1 - a0 < 359.0 else []:
		var t := polar(O_C, 1.0, a + (90.0 if a == a1 else -90.0))
		var p := [polar(c, r0, a, ROOT if ground else y), polar(c, r1, a, ROOT if ground else y), polar(c, r1 - 0.12, a, y + h), polar(c, r0, a, y + h)]
		poly("", "plain", p, t, LEAFY.darkened(0.1))
	leaf = 0.0


func rail_ring(c: Vector2, r: float, y: float, n: int, a0 := 0.0, a1 := 360.0, h := 0.75) -> void:
	if lod == 2:
		return
	for i in n:
		var a := polar(c, r, lerpf(a0, a1, float(i) / n), y)
		var z := polar(c, r, lerpf(a0, a1, float(i + 1) / n), y)
		s_(part_of(RAIL_, 0.0, 0.5), [z, a, a + Vector3(0, h, 0), z + Vector3(0, h, 0)], polar(O_C, 1.0, lerpf(a0, a1, (i + 0.5) / n)), false, lod == 0)


## Flight of steps down along local +z from (0, y, 0): a slope with a picture of steps between two cheeks.
func step_flight(w: float, y0: float, y1: float, run: float, ground := false) -> void:
	var h := w / 2.0
	s_(STEPS_, [Vector3(-h, y0, run), Vector3(h, y0, run), Vector3(h, y1, 0), Vector3(-h, y1, 0)], Vector3(0, 1, 1), true)
	var low := ROOT if ground else y0
	if ground:
		poly("", "plain", [Vector3(-h - 0.3, ROOT, run), Vector3(h + 0.3, ROOT, run), Vector3(h + 0.3, y0, run), Vector3(-h - 0.3, y0, run)], Vector3(0, 0, 1), WHITE_.darkened(0.1))
	for s: float in [-1.0, 1.0]:
		var o := Vector3(0.3 * s, 0, 0)
		var a := Vector3(h * s, y1 + 0.35, 0)
		var e := Vector3(h * s, y0 + 0.35, run)
		poly("", "plain", [a, e, e + o, a + o], Vector3(0, 1, 0.5), WHITE_L)
		poly("", "plain", [Vector3(h * s, low, 0) + o, Vector3(h * s, low, run) + o, e + o, a + o], Vector3(s, 0, 0), WHITE_)
		if lod == 0:
			poly("", "plain", [a - Vector3(0, 0.35, 0), e - Vector3(0, 0.35, 0), e, a], Vector3(-s, 0, 0), WHITE_)
			poly("", "plain", [Vector3(h * s, low, run), Vector3(h * s, low, run) + o, e + o, e], Vector3(0, 0, 1), WHITE_)


## The great porch on local +z: columns and an open arch under a swept roof, a gilded door behind, round steps before it. Its back is at z = 0.
func porch(l: float, y: float, roof_: Rect2, tint: Color, cap: Color, door_: Rect2) -> void:
	var w := 2.45
	var top := y + 4.3
	if lod == 2:
		poly("", "plain", [Vector3(-w, ROOT, l), Vector3(w, ROOT, l), Vector3(w, top, l), Vector3(-w, top, l)], Vector3(0, 0, 1), WHITE_)
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(w * s, ROOT, 0), Vector3(w * s, ROOT, l), Vector3(w * s, top, l), Vector3(w * s, top, 0)], Vector3(s, 0, 0), WHITE_)
			poly("", "plain", [Vector3(w * s, top, 0), Vector3(w * s, top, l), Vector3(0, top + 3.2, l), Vector3(0, top + 3.2, 0)], Vector3(s, 1, 0), WHITE_L * plain_roof(roof_))
		poly("", "plain", [Vector3(-w, top, l), Vector3(w, top, l), Vector3(0, top + 3.2, l)], Vector3(0, 0, 1), WHITE_)
		return
	swept_face(PORCH, w, l, y, top, 3.7, 0.49, 1.0, false)
	poly("", "plain", [Vector3(-w, y, l - 2.6), Vector3(w, y, l - 2.6), Vector3(w, top + 0.4, l - 2.6), Vector3(-w, top + 0.4, l - 2.6)], Vector3(0, 0, 1), WHITE_.darkened(0.12))
	s_(door_, [Vector3(-1.05, y, l - 2.5), Vector3(1.05, y, l - 2.5), Vector3(1.05, y + 3.7, l - 2.5), Vector3(-1.05, y + 3.7, l - 2.5)], Vector3(0, 0, 1))
	for s: float in [-1.0, 1.0]:
		var z1 := l - 2.6
		s_(COURSES, [Vector3(w * s, y, z1), Vector3(w * s, y, 0), Vector3(w * s, top, 0), Vector3(w * s, top, z1)], Vector3(s, 0, 0), true, false, Color(1.02, 1.0, 0.98))
		poly("", "plain", [Vector3(w * s, ROOT, l + 0.3), Vector3(w * s, ROOT, 0), Vector3(w * s, y, 0), Vector3(w * s, y, l + 0.3)], Vector3(s, 0, 0), WHITE_.darkened(0.08))
		pole(Vector3((w - 0.3) * s, y, l - 0.3), Vector3((w - 0.3) * s, top, l - 0.3), 0.3, 0.27, 6 if lod == 0 else 4, WHITE_L)
		turret_(Vector3((w + 0.05) * s, top - 0.2, l - 0.1), 1.3, 0.3, 2.5, cap)
	poly("", "plain", [Vector3(-w, y, l + 0.3), Vector3(w, y, l + 0.3), Vector3(w, y, l - 2.6), Vector3(-w, y, l - 2.6)], Vector3.UP, WHITE_L)
	poly("", "plain", [Vector3(-w, ROOT, l + 0.3), Vector3(w, ROOT, l + 0.3), Vector3(w, y, l + 0.3), Vector3(-w, y, l + 0.3)], Vector3(0, 0, 1), WHITE_)
	swept(w, 0.0, l + 0.12, top, 3.7, roof_, tint)
	needle(Vector3(0, top + 3.55, l), 1.9, 0.26)
	var m := 3 if lod == 0 else 2
	for k in m:
		var r := 2.35 - 0.62 * k * 3.0 / m
		var h := y * (k + 1.0) / (m + 1.0)
		var o := Vector2(0, l + 0.3)
		hoop(o, r, ROOT if k == 0 else h - y / (m + 1.0), r, h, 6 if lod == 0 else 4, Rect2(), 1, true, WHITE_.darkened(0.06), 0.0, 180.0)
		hoop(o, r, h, 0.02, h + 0.001, 6 if lod == 0 else 4, Rect2(), 1, true, WHITE_L, 0.0, 180.0)


## Plain colour that goes with cut stone of that tint.
func stone_like(col: Color) -> Color:
	return col * Color(0.80, 0.79, 0.80)


func plain_roof(cell: Rect2) -> Color:
	return Color("d2a552") if cell == GILT_SCALES else Color.WHITE


## The tower in the middle: square, a swept gable on each side, a smaller storey of the same kind, and `crown` on top. It stands at y.
func great_tower(y: float, gold: bool) -> void:
	var tiles := GILT_SCALES if gold else WHITE_SCALES
	var cap := GILT if gold else WHITE_
	var tint := Color.WHITE if gold else Color(1.0, 0.99, 0.98)
	if lod == 2:
		cone(HALL_, 2.9, 2.6, y, y + 6.0, 4, WHITE_, Rect2(), 1, 45.0)
		cone(HALL_, 3.0, 1.5, y + 5.0, y + 8.6, 4, WHITE_L * plain_roof(tiles), Rect2(), 1, 45.0)
		return
	for f: Array in [[2.05, y, y + 3.0, 3.6], [1.35, y + 5.0, y + 7.2, 2.5]]:
		var w: float = f[0]
		for q in 4:
			at_place(HALL_.x, HALL_.y, 90.0 * q, func() -> void: swept_face(TWIN_LIGHTS, w, w, f[1], f[2], f[3], 0.48))
		for q in 2:
			at_place(HALL_.x, HALL_.y, 90.0 * q, func() -> void: swept(w, -w - 0.12, w + 0.12, f[2], f[3], tiles, tint, 0.18))
		if lod == 0:
			for q in 4:
				var o := polar(HALL_, w + 0.05, 90.0 * q, f[2] + f[3] - 0.1)
				needle(o, 1.25, 0.16)
	for q in 4:
		var a := 45.0 + 90.0 * q
		turret_(polar(HALL_, 3.05, a, y), 6.0, 0.32, 3.4, cap)      # on the corners
		turret_(polar(HALL_, 4.85, a, y - 3.0), 4.8, 0.4, 3.6, cap)      # on the terrace
		if lod == 0:
			flying(polar(HALL_, 4.75, a, y - 0.4), polar(HALL_, 3.0, a, y + 2.0), 1.9, Color(1.0, 0.99, 0.97))


## One of the wizards' towers: square, a bell storey, a tall plain point; piers with flying buttresses on the sides in `props` (degrees).
func wizards_tower(c: Vector2, h: float, col: Color, turn: float, props: Array) -> void:
	var dull := stone_like(col)
	if lod == 2:
		cone(c, 1.75, 1.6, ROOT, h, 4, dull, Rect2(), 1, 45.0)
		cone(c, 1.75, 0.0, h, h + 6.2, 4, dull.lightened(0.05), Rect2(), 1, 45.0)
		return
	at_place(c.x, c.y, turn, func() -> void:
		var low := room(-1.25, 1.25, -1.25, 1.25)
		var high := room(-1.08, 1.08, -1.08, 1.08)
		var belt := h - 3.6
		for f in low:
			poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, dull.darkened(0.05))
			for k in 2:
				s_(COURSES, [P(f, 0, belt / 2 * k, 0), P(f, f.len, belt / 2 * k, 0), P(f, f.len, belt / 2 * (k + 1), 0), P(f, 0, belt / 2 * (k + 1), 0)], f.n, true, false, col)
			on_s(LIGHT_, f, f.len / 2, 0.62, belt * 0.55, belt * 0.55 + 1.7, 0.05, false, col)
		for f in high:
			s_(BELFRY, [P(f, 0, belt, 0), P(f, f.len, belt, 0), P(f, f.len, h, 0), P(f, 0, h, 0)], f.n, true, false, col)
		s_(WOODEN, [Vector3(-0.72, 0, 1.31), Vector3(0.72, 0, 1.31), Vector3(0.72, 2.5, 1.31), Vector3(-0.72, 2.5, 1.31)], Vector3(0, 0, 1), false, false, Color.WHITE.lerp(col, 0.35))
		block("plain", -1.38, 1.38, belt - 0.25, belt + 0.12, -1.38, 1.38, dull, dull.lightened(0.12))
		block("plain", -1.32, 1.32, h - 0.1, h + 0.35, -1.32, 1.32, dull.lightened(0.04), dull.lightened(0.12))
		pole(Vector3(0, h + 0.35, 0), Vector3(0, h + 6.6, 0), 1.62, 0.0, 4, dull.lightened(0.05))
		if lod == 0:
			for f in low:      # flat piers at the corners
				for u: float in [0.2, f.len - 0.2]:
					var p := [P(f, u - 0.24, ROOT, 0.28), P(f, u + 0.24, ROOT, 0.28), P(f, u + 0.24, belt * 0.42, 0.28), P(f, u - 0.24, belt * 0.42, 0.28)]
					poly("", "plain", p, f.n, dull.lightened(0.05))
					poly("", "plain", [p[3], p[2], P(f, u + 0.24, belt * 0.42 + 0.7, 0), P(f, u - 0.24, belt * 0.42 + 0.7, 0)], f.n + Vector3.UP, dull.lightened(0.14))
					for s: float in [-0.24, 0.24]:
						poly("", "plain", [P(f, u + s, ROOT, 0), P(f, u + s, ROOT, 0.28), P(f, u + s, belt * 0.42, 0.28), P(f, u + s, belt * 0.42 + 0.7, 0)], f.u * s, dull.darkened(0.06)))
	for deg: float in props:
		var o := polar(c, 3.0, deg)
		pole(Vector3(o.x, ROOT, o.z), Vector3(o.x, 6.0, o.z), 0.38, 0.32, 4, dull)
		pole(Vector3(o.x, 6.0, o.z), Vector3(o.x, 8.0, o.z), 0.4, 0.0, 4, dull.lightened(0.08))
		var e := polar(c, 1.2, deg)
		flying(Vector3(o.x, 4.2, o.z), Vector3(e.x, 6.6, e.z), 2.2, col)
		if lod == 0:
			flying(Vector3(o.x, 1.9, o.z), Vector3(e.x, 4.2, e.z), 2.0, col)


## Small porch on local +z with a round roof on four columns, and a flight of steps. Its back is at z = 0.
func vaulted_porch(l: float, roof_: Rect2) -> void:
	if lod == 2:
		return
	var w := 1.55
	var y := 0.9
	var top := y + 3.1
	block("plain", -w, w, ROOT, y, 0.0, l - 0.6, WHITE_, WHITE_L)
	for s: float in [-1.0, 1.0]:
		pole(Vector3((w - 0.25) * s, y, l - 0.85), Vector3((w - 0.25) * s, top, l - 0.85), 0.2, 0.18, 5 if lod == 0 else 3, WHITE_L)
		if lod == 0:
			pole(Vector3((w - 0.25) * s, top - 0.35, l - 0.85), Vector3((w - 0.25) * s, top, l - 0.85), 0.2, 0.36, 5, GILT)
	var n := 5 if lod == 0 else 3
	for z: float in [l - 0.5, 0.0]:
		if z > 0.0:
			poly("", "plain", range(n + 1).map(func(i: int) -> Vector3: return Vector3(cos(PI * i / n) * w, top + 0.3 + sin(PI * i / n) * 1.5, z)), Vector3(0, 0, 1), WHITE_L)
	block("plain", -w, w, top, top + 0.3, 0.0, l - 0.5, WHITE_L, WHITE_L)
	for i in n:
		var a := PI * i / n
		var e := PI * (i + 1) / n
		s_(part_of(roof_, 0.25 * (i % 4), 0.25 * (i % 4) + 0.25), [Vector3(cos(a) * w, top + 0.3 + sin(a) * 1.5, l - 0.45), Vector3(cos(a) * w, top + 0.3 + sin(a) * 1.5, 0), Vector3(cos(e) * w, top + 0.3 + sin(e) * 1.5, 0), Vector3(cos(e) * w, top + 0.3 + sin(e) * 1.5, l - 0.45)], Vector3(cos((a + e) / 2), sin((a + e) / 2), 0), true)
	needle(Vector3(0, top + 1.75, l - 0.6), 1.7, 0.22)
	s_(WOODEN, [Vector3(-0.75, y, 0.55), Vector3(0.75, y, 0.55), Vector3(0.75, y + 2.6, 0.55), Vector3(-0.75, y + 2.6, 0.55)], Vector3(0, 0, 1))
	poly("", "plain", [Vector3(-w, y, 0.5), Vector3(w, y, 0.5), Vector3(w, top, 0.5), Vector3(-w, top, 0.5)], Vector3(0, 0, 1), WHITE_)
	at_place(0, l - 0.6, 0, func() -> void: step_flight(2.0, 0.0, y, 1.1, true))


## Round palace of tiers 2 and 3: two storeys of arcades, a drum with stairs, the tower with an egg-shaped dome, and the great dome beside it.
func palace() -> void:
	var n := sides(16, 10)
	var r := 7.3
	hoop(HALL_, r + 0.1, ROOT, r + 0.05, 0.9, n, Rect2(), 1, true, WHITE_.darkened(0.06))
	if lod < 2:
		hoop(HALL_, r + 0.05, 0.9, r - 1.0, 0.9, n, Rect2(), 1, true, WHITE_L)
		hoop(HALL_, r - 0.95, 0.9, r - 0.95, 5.0, n, INNER, 2)
		hoop(HALL_, r, 0.9, r, 5.0, n, TALL_ARCHES, 2, false)
		hoop(HALL_, r + 0.06, 4.75, r + 0.12, 5.55, n, SCROLLS, 2)
		hoop(HALL_, r + 0.12, 5.55, 5.6, 5.56, n, Rect2(), 1, true, WHITE_L)
		hedge_ring(HALL_, r - 0.75, r - 0.05, 5.5, 0.55, 20.0, 340.0, n - 2)
		hoop(HALL_, 5.0, 5.5, 5.0, 8.4, n, INNER, 2)
		hoop(HALL_, 5.85, 5.5, 5.85, 8.3, n, GALLERY, 2, false)
		hoop(HALL_, 5.9, 8.2, 5.95, 8.7, n, SCROLLS, 2)
		hoop(HALL_, 5.95, 8.7, 3.0, 8.71, n, Rect2(), 1, true, WHITE_L)
		rail_ring(HALL_, 5.85, 8.7, n)
	else:
		hoop(HALL_, r, 0.9, r, 5.5, n, Rect2(), 1, true, WHITE_)
		disc_(HALL_, r, 5.5, n)
		hoop(HALL_, 5.85, 5.5, 5.85, 8.7, n, Rect2(), 1, true, WHITE_)
		disc_(HALL_, 5.85, 8.7, n)
	# Drum
	var k := sides(12, 8)
	hoop(HALL_, 4.0, 8.7, 4.0, 10.9, k, WINDOW_ROW, 1)
	if lod < 2:
		hoop(HALL_, 4.05, 10.8, 4.1, 11.3, k, SCROLLS, 2)
		hoop(HALL_, 4.1, 11.3, 3.2, 11.31, k, Rect2(), 1, true, WHITE_L)
		for a: float in [20.0, 110.0, 200.0, 290.0]:
			hedge_ring(HALL_, 3.25, 4.0, 11.25, 0.5, a + 2.0, a + 48.0, 2)
		hoop(HALL_, 3.3, 11.3, 3.25, 12.0, k, Rect2(), 1, true, WHITE_)
	disc_(HALL_, 3.3 if lod < 2 else 4.0, 12.0 if lod < 2 else 11.6, k)
	great_tower(12.0, true)
	# Crown
	if lod == 2:
		cone(HALL_, 1.4, 1.5, 19.0, 20.4, 5, WHITE_L, Rect2(), 1)
		cone(HALL_, 1.5, 0.0, 20.4, 25.0, 5, GILT, Rect2(), 1)
	else:
		var e := sides(8, 6)
		hoop(HALL_, 1.2, 17.6, 1.25, 19.0, e, Rect2(), 1, true, WHITE_)
		hoop(HALL_, 1.45, 18.9, 1.45, 19.2, e, Rect2(), 1, true, GILT)
		hoop(HALL_, 1.4, 19.2, 1.2, 20.8, e, EGG, 4 if lod == 0 else 2)
		hoop(HALL_, 1.2, 20.8, 0.32, 22.3, e, Rect2(), 1, true, WHITE_L)
		needle(Vector3(HALL_.x, 22.1, HALL_.y), 2.9, 0.45)
	if lod < 2:
		# Stairs up the front and the back, from the lower terrace to the tower
		for a: float in [90.0, 0.0, 270.0]:
			at_place(HALL_.x, HALL_.y, 90.0 - a, func() -> void:
				at_place(0, 3.2, 0, func() -> void: step_flight(1.35, 8.7, 11.9, 2.5)))
		# Cupolas
		for a: float in [38.0, 162.0]:
			var o := polar(HALL_, 4.75, a)
			var c := Vector2(o.x, o.z)
			hoop(c, 0.95, 8.7, 0.95, 10.6, sides(8, 5), WINDOW_ROW, 2)
			hoop(c, 1.02, 10.5, 1.02, 10.75, sides(8, 5), Rect2(), 1, true, GILT)
			bubble_dome(c, 0.98, 10.75, 1.0, sides(8, 5), sides(3, 2), Rect2(GEMS.position + Vector2(40, 40), Vector2(80, 80)), GLASS_)
	great_dome()
	at_place(-2.2, 4.4, 0.0, func() -> void: porch(4.6, 0.9, WHITE_SCALES, Color.WHITE, GILT, GILDED_DOOR))
	# Steps in the corner between palace and dome
	at_place(5.0, 2.4, 57.0, func() -> void:
		if lod < 2:
			block("plain", -1.2, 1.2, ROOT, 0.9, -1.8, 0.6, WHITE_, WHITE_L)
			at_place(0, 0.6, 0, func() -> void: step_flight(1.8, 0.0, 0.9, 1.4, true)))
	hedge_ring(HALL_, r - 0.1, r + 0.85, 0.0, 0.95, 46.0, 66.0, 2, true)
	hedge_ring(HALL_, r - 0.1, r + 0.85, 0.0, 0.95, 126.0, 144.0, 2, true)
	hedge_ring(HALL_, r - 0.1, r + 0.85, 0.0, 0.95, 238.0, 285.0, sides(4, 2), true)
	hedge_ring(DOME_, 4.6, 5.05, 0.0, 0.95, -100.0, 72.0, sides(9, 6), true)


const GLASS_ := Color("93b6d0")


func great_dome() -> void:
	var n := sides(14, 10)
	var r := 4.65
	hoop(DOME_, r, ROOT, r, 0.7, n, Rect2(), 1, true, WHITE_.darkened(0.05))
	hoop(DOME_, r, 0.7, r, 4.6, n, COURSES, 2, true, Color(1.03, 1.01, 0.98))
	if lod < 2:
		for i in n:
			var f := drum_side(DOME_, r, n, i, 0.0)
			on_s(OVAL, f, f.len / 2, 1.6, 1.15, 3.85, 0.08)
			if lod == 0:
				var p := polar(DOME_, r, 360.0 * i / n)
				pole(p + Vector3(0, 0.7, 0), p + Vector3(0, 4.4, 0), 0.17, 0.17, 4, WHITE_L)
				pole(p + Vector3(0, 4.0, 0), p + Vector3(0, 4.4, 0), 0.17, 0.32, 4, GILT)
	hoop(DOME_, r + 0.15, 4.4, r + 0.15, 4.8, n, Rect2(), 1, true, WHITE_L)
	hoop(DOME_, r + 0.1, 4.8, r - 0.65, 5.7, n, GLASS_ROOF, 2, true, Color.WHITE if lod < 2 else GLASS_)
	bubble_dome(DOME_, r - 0.6, 5.7, 3.0, n, sides(5, 3, 2), GEMS, GLASS_)
	if lod < 2:
		hoop(DOME_, 0.95, 8.55, 0.3, 9.5, sides(8, 5), Rect2(), 1, true, GILT)
	needle(Vector3(DOME_.x, 8.4 if lod == 2 else 9.4, DOME_.y), 2.9, 0.4)
