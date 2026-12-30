class_name ArmoryParts
extends ForgeParts
## Armories: an open shed, a steep house with dragon heads, a hall under a bowed roof with horns; suits of armour, helmets and painted shields.
## No ground of its own (`free`), as for the forges. Pictures: tools/make_armory_layers.py, in the lower part of the granary layer.

const OLD_SLATE := Rect2(0, 288, 160, 96)
const ROUND_GABLE := Rect2(160, 288, 160, 96)
const ARCH_LIGHT := Rect2(320, 288, 64, 96)
const PATCHED := Rect2(384, 288, 128, 72)
const CARVED_EDGE := Rect2(384, 360, 128, 16)
const PLATE_SUIT := Rect2(0, 384, 96, 96)      # unrolled, front in the middle
const JERKIN := Rect2(96, 384, 96, 96)
const ARMOUR_SHELF := Rect2(192, 384, 96, 96)
const APRONS := Rect2(288, 384, 96, 64)
const STEEL_PLATES := Rect2(384, 384, 64, 64)
const STONE_LIGHT := Rect2(448, 384, 48, 64)
const ROUND_SHIELDS := Rect2(288, 448, 224, 56)      # green, red, yellow, quartered
const RIDGE_RAIL := Rect2(0, 480, 128, 32)
const MAIL_TOP := Rect2(128, 480, 64, 32)
const STEEL_C := Color("b4bcc6")
const SLATE_C := Color("85828a")
const HORN_C := Color("a87c54")
const BLUE_C := Color("5f7090")


## Picture on a wall by its middle and its foot, as `hang`, but from this sheet.
func hang_g(cell: Rect2, f: Dictionary, u: float, y: float, w: float, d := 0.06) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + w * cell.size.y / cell.size.x, d, "granary")


func shield(kind: int, f: Dictionary, u: float, y: float, w := 1.3, d := 0.12) -> void:
	hang_g(part_of(ROUND_SHIELDS, kind / 4.0, (kind + 1) / 4.0), f, u, y, w, d)


## Slates on a slope (p: eave first): the picture repeats, `unit` wide, so that slates keep their size.
func laid(cell: Rect2, sheet: String, p: Array, out: Vector3, unit: float, col: Color, far: Color) -> void:
	if lod == 2:
		poly("", "plain", p, out, far)
		return
	var cols := maxi(1, roundi(p[0].distance_to(p[1]) / unit))
	var high: float = p[0].distance_to(p[3]) / (unit * cell.size.y / cell.size.x)
	var rows := maxi(1, ceili(high - 0.25))
	if lod == 1:
		cols = mini(cols, 2)
		rows = 1
	for j in rows:
		var a := minf(1.0, j / high)
		var b_ := minf(1.0, (j + 1) / high) if j < rows - 1 else 1.0
		var c := cell
		c.size.y *= clampf((b_ - a) * high, 0.1, 1.0)
		for i in cols:
			var l := float(i + i % 2) / cols      # every other one is mirrored, so that its edges meet
			var r := float(i + 1 - i % 2) / cols
			pic(c, [p[0].lerp(p[1], l).lerp(p[3].lerp(p[2], l), a), p[0].lerp(p[1], r).lerp(p[3].lerp(p[2], r), a), p[0].lerp(p[1], r).lerp(p[3].lerp(p[2], r), b_), p[0].lerp(p[1], l).lerp(p[3].lerp(p[2], l), b_)], out, false, sheet, col)


## Roof along x or z over any outline: `line` lists (distance from the ridge, height) from eave to ridge. ends: where it has a carved edge.
func bowed(line: Array, mid: float, a0: float, a1: float, along_x: bool, cell: Rect2, sheet: String, unit := 5.0, col := Color.WHITE, far := SLATE_C, ends: Array = [-1.0, 1.0], thick := 0.5) -> void:
	var at := func(along: float, q: Vector2, s: float) -> Vector3: return Vector3(along, q.y, mid + q.x * s) if along_x else Vector3(mid + q.x * s, q.y, along)
	if lod == 2 and line.size() > 3:
		line = [line[0], line[line.size() / 2], line[-1]]
	for s: float in [-1.0, 1.0]:
		for k in line.size() - 1:
			var lo: Vector2 = line[k]
			var hi: Vector2 = line[k + 1]
			var p := [at.call(a0, lo, s), at.call(a1, lo, s), at.call(a1, hi, s), at.call(a0, hi, s)]
			var up := Vector2(hi.y - lo.y, lo.x - hi.x).normalized()
			var out: Vector3 = at.call(0.0, up, s) - at.call(0.0, Vector2.ZERO, s)
			laid(cell, sheet, p if (s > 0) == along_x else [p[1], p[0], p[3], p[2]], out, unit, col, far)
			if lod > 0:
				continue
			var d := Vector3(0, -0.24, 0)
			poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), -out, OAK_B.darkened(0.3))
			if k == 0:
				poly("", "plain", [p[0], p[1], p[1] + d, p[0] + d], out * Vector3(1, 0, 1), far.darkened(0.25))
			for e: float in ends:      # the board under the edge, and its upper side
				var o := (Vector3(e, 0, 0) if along_x else Vector3(0, 0, e))
				var l: Vector3 = p[1] if e > 0.0 else p[0]
				var h: Vector3 = p[2] if e > 0.0 else p[3]
				var w := Vector3(0, -thick, 0)
				var t := Vector3(0, 0.14, 0)
				pic(CARVED_EDGE, [l + o * 0.12 + w, h + o * 0.12 + w, h + o * 0.12 + t, l + o * 0.12 + t], o, false, "granarysolid")
				poly("", "plain", [l + o * 0.12 + t, h + o * 0.12 + t, h - o * 0.25 + t, l - o * 0.25 + t], out, HORN_C.lightened(0.08))
				poly("", "plain", [l + o * 0.12 + w, h + o * 0.12 + w, h - o * 0.1 + w, l - o * 0.1 + w], -out, OAK_B.darkened(0.2))
	if lod == 0:
		var top: Vector2 = line[-1]
		pole(at.call(a0 - 0.1, top, 1.0), at.call(a1 + 0.1, top, 1.0), 0.2, 0.2, 4, HORN_C, true)


## Wall under such a roof, from y up; `f` looks out, its middle under the ridge. The picture covers the whole width.
func under_bow(cell: Rect2, sheet: String, f: Dictionary, line: Array, y: float, shrink_ := 0.35, col := Color.WHITE, far := Color("bda988"), d := 0.0) -> void:
	var m: float = f.len / 2.0
	var top: float = line[-1].y - shrink_
	var p := [Vector2(-m, y), Vector2(m, y)]
	var right: Array = []
	for q: Vector2 in line:
		var x := q.x - shrink_ * 0.6
		if q.y - shrink_ > y and x > 0.0 and x < m:
			right.append(Vector2(x, q.y - shrink_))
	if lod == 2:
		right = right.slice(right.size() / 2, right.size() / 2 + 1) if right.size() > 1 else right
	p.append_array(right)
	p.append(Vector2(0, top))
	var left := right.duplicate()
	left.reverse()
	p.append_array(left.map(func(v: Vector2) -> Vector2: return Vector2(-v.x, v.y)))
	var pts := p.map(func(v: Vector2) -> Vector3: return P(f, m + v.x, v.y, d))
	if lod == 2:
		poly("", "plain", pts, f.n, far)
		return
	var r := Rect2((cell.position + Vector2.ONE) / 512.0, (cell.size - Vector2(2, 2)) / 512.0)
	poly("", sheet, pts, f.n, col, p.map(func(v: Vector2) -> Vector2: return Vector2(r.position.x + r.size.x * (v.x + m) / (2.0 * m), r.end.y - r.size.y * (v.y - y) / (top - y))))


## Two horns on a block that bend up and out, side by side along local x.
func horns(k := 1.0) -> void:
	if lod == 2:
		return
	block("plain", -0.32 * k, 0.32 * k, -0.75 * k, 0.2 * k, -0.3 * k, 0.3 * k, HORN_C.darkened(0.1), HORN_C)
	var n := 4 if lod == 0 and k > 1.0 else 3
	for s: float in [-1.0, 1.0]:
		var way := [Vector3(0.05, 0.0, 0), Vector3(0.62, 0.32, 0), Vector3(0.86, 0.9, 0), Vector3(0.62, 1.55, 0)] if lod == 0 else [Vector3(0.05, 0.0, 0), Vector3(0.8, 0.55, 0), Vector3(0.62, 1.55, 0)]
		for i in way.size() - 1:
			var u := Vector3(s, 1, 1) * k
			pole(way[i] * u, way[i + 1] * u, 0.26 * k * (1.0 - 0.28 * i), 0.26 * k * (0.72 - 0.28 * i) if i < way.size() - 2 else 0.03, n, HORN_C.lightened(0.05 * i))


## Carved dragon's head that looks to local +z with its mouth open; the ridge beam grows into its neck.
func dragon(k := 1.0) -> void:
	if lod == 2:
		return
	var n := 5 if lod == 0 else 3
	pole(Vector3(0, -0.2, -0.5) * k, Vector3(0, 0.55, 0.45) * k, 0.34 * k, 0.28 * k, n, HORN_C.darkened(0.08))
	pole(Vector3(0, 0.5, 0.2) * k, Vector3(0, 0.62, 1.0) * k, 0.38 * k, 0.27 * k, n, HORN_C, true)
	pole(Vector3(0, 0.66, 0.9) * k, Vector3(0, 0.74, 1.75) * k, 0.24 * k, 0.15 * k, n, HORN_C.lightened(0.05), true)
	pole(Vector3(0, 0.38, 0.75) * k, Vector3(0, 0.06, 1.45) * k, 0.17 * k, 0.08 * k, n, HORN_C.darkened(0.12), true)
	if lod > 0:
		return
	for s: float in [-1.0, 1.0]:
		pole(Vector3(0.2 * s, 0.8, 0.45) * k, Vector3(0.34 * s, 1.3, -0.05) * k, 0.12 * k, 0.0, 3, HORN_C.darkened(0.15))
		pole(Vector3(0.1 * s, 0.66, 1.6) * k, Vector3(0.1 * s, 0.38, 1.62) * k, 0.06 * k, 0.0, 3, Color("efe3c4"))
		poly("", "plain", [Vector3(0.27 * s, 0.72, 0.72) * k, Vector3(0.24 * s, 0.76, 0.98) * k, Vector3(0.22 * s, 0.9, 0.85) * k], Vector3(s, 0.4, 0.2), Color("f2d27a"))


## Suit of armour on a stand; it looks to local +z. cell: PLATE_SUIT or JERKIN.
func suit(cell: Rect2, helmet := true, k := 1.0) -> void:
	if lod == 2:
		return
	var n := 6 if lod == 0 else 4
	var plate := cell == PLATE_SUIT
	pole(Vector3(0, -0.5, 0), Vector3(0, 1.0, 0) * k, 0.08, 0.08, 3, TIMBER)
	if lod == 0:
		timber(Vector3(-0.5, 0.06, 0) * k, Vector3(0.5, 0.06, 0) * k, 0.13)
		timber(Vector3(0, 0.06, -0.5) * k, Vector3(0, 0.06, 0.5) * k, 0.13)
	# (height, half width, share of the picture)
	var rows := [[0.75, 0.56, 1.0], [1.45, 0.42, 0.52], [2.15, 0.60, 0.16], [2.5, 0.24, 0.0]] if lod == 0 else [[0.75, 0.54, 1.0], [2.15, 0.58, 0.16], [2.5, 0.24, 0.0]]
	for i in n:
		var a := 360.0 * i / n - 180.0
		var z := 360.0 * (i + 1) / n - 180.0
		for j in rows.size() - 1:
			var lo: Array = rows[j]
			var hi: Array = rows[j + 1]
			var spot := func(deg: float, r: Array) -> Vector3: return Vector3(sin(deg_to_rad(deg)) * r[1], r[0], cos(deg_to_rad(deg)) * r[1] * 0.72) * k
			var c := Rect2(cell.position + cell.size * Vector2(float(i) / n, hi[2]), cell.size * Vector2(1.0 / n, lo[2] - hi[2]))
			pic(c, [spot.call(a, lo), spot.call(z, lo), spot.call(z, hi), spot.call(a, hi)], Vector3(sin(deg_to_rad((a + z) / 2)), 0.3 if j == rows.size() - 2 else 0.0, cos(deg_to_rad((a + z) / 2))), false, "granarysolid")
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			pole(Vector3(0.40 * s, 2.36, 0) * k, Vector3(0.78 * s, 1.9, 0) * k, 0.24 * k, 0.21 * k, 4, STEEL_C if plate else LOG, true)
			if plate:
				pole(Vector3(0.74 * s, 1.95, 0) * k, Vector3(0.80 * s, 1.1, 0.12) * k, 0.15 * k, 0.12 * k, 4, STEEL_C.darkened(0.15), true)
	if helmet:
		pole(Vector3(0, 2.42, 0) * k, Vector3(0, 2.9, 0) * k, 0.26 * k, 0.29 * k, n, STEEL_C.darkened(0.08))
		pole(Vector3(0, 2.9, 0) * k, Vector3(0, 3.2, 0) * k, 0.29 * k, 0.05, n, STEEL_C.lightened(0.12), true)
		if lod == 0:
			poly("", "plain", [Vector3(-0.17, 2.68, 0.285) * k, Vector3(0.17, 2.68, 0.285) * k, Vector3(0.17, 2.77, 0.29) * k, Vector3(-0.17, 2.77, 0.29) * k], Vector3(0, 0, 1), Color("2c2a30"))
	else:
		pole(Vector3(0, 2.45, 0) * k, Vector3(0, 2.85, 0) * k, 0.1 * k, 0.1 * k, 4, TIMBER, true)


## Box with rolled mail in it.
func mail_box(k := 0.7) -> void:
	if lod == 2:
		return
	for f in room(-k, k, -k * 0.75, k * 0.75):
		m__(CART_SIDE, [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, k, 0), P(f, 0, k, 0)], f.n, true)
	g_(MAIL_TOP, [Vector3(-k, k * 0.9, k * 0.75), Vector3(k, k * 0.9, k * 0.75), Vector3(k, k * 1.05, -k * 0.75), Vector3(-k, k * 1.05, -k * 0.75)], Vector3.UP, true)


## Patched sailcloth between four corners (the first two on the lower edge), seen from both sides, with a torn hem. from, to: part of the picture.
func sail(p: Array, sag: float, from := 0.0, to := 1.0) -> void:
	var n := [3, 2, 1][lod] as int
	var spot := func(u: float, v: float) -> Vector3: return p[0].lerp(p[1], u).lerp(p[3].lerp(p[2], u), v) - Vector3(0, sag * 4.0 * u * (1.0 - u) + sag * 3.0 * v * (1.0 - v), 0)
	var up: Vector3 = (p[1] - p[0]).cross(p[3] - p[0])
	up = -up if up.y < 0.0 else up
	var whole := part_of(PATCHED, from, to)
	var hem: Vector3 = ((p[0] - p[3]) * Vector3(1, 0, 1)).normalized()
	for i in n:
		var l := float(i) / n
		var r := float(i + 1) / n
		for j in n:
			var q := [spot.call(l, float(j) / n), spot.call(r, float(j) / n), spot.call(r, float(j + 1) / n), spot.call(l, float(j + 1) / n)]
			if lod == 2:
				poly("", "plain", q, up, Color("c08a68") if from < 0.3 else Color("c9b990"))
				poly("", "plain", q, -up, Color("8d7158"))
				continue
			var c := Rect2(whole.position + whole.size * Vector2(l, 1.0 - float(j + 1) / n), whole.size / n)
			g_(c, q, up, true)
			g_(c, q, -up, true, false, Color(0.70, 0.66, 0.62))
		if lod == 0:
			var a: Vector3 = spot.call(l, 0.0)
			var z: Vector3 = spot.call(r, 0.0)
			var c2 := Rect2(whole.position + whole.size * Vector2(l, 0.72), whole.size * Vector2(1.0 / n, 0.26))
			for s: float in [1.0, -1.0]:
				g_(c2, [a + Vector3(0, -0.55 if i % 2 else -0.35, 0), z + Vector3(0, -0.35 if i % 2 else -0.6, 0), z, a], hem * s, true, false, Color(0.95, 0.93, 0.9))


## Boards laid as a floor on a stone edge, reaching under the land.
func board_floor(x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	for f in room(x0, x1, z0, z1):
		if lod < 2:
			face("fieldstone", [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, y - 0.16, 0), P(f, 0, y - 0.16, 0)], f.n)
			poly("", "plain", [P(f, 0, y - 0.16, 0.07), P(f, f.len, y - 0.16, 0.07), P(f, f.len, y, 0.07), P(f, 0, y, 0.07)], f.n, TIMBER)
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0.0 if lod < 2 else y, 0), P(f, 0, 0.0 if lod < 2 else y, 0)], f.n, Color("9b948a"))
	face("wood" if lod < 2 else "plain", [Vector3(x0 - 0.07, y, z1 + 0.07), Vector3(x1 + 0.07, y, z1 + 0.07), Vector3(x1 + 0.07, y, z0 - 0.07), Vector3(x0 - 0.07, y, z0 - 0.07)], Vector3.UP, Color(1.1, 1.05, 0.98) if lod < 2 else TIMBER_L)


## Post from under the land up to y on a stone foot.
func foot_post(x: float, z: float, y: float, w := 0.38, foot := 0.55) -> void:
	timber(Vector3(x, ROOT * 0.7, z), Vector3(x, y, z), w)
	if lod == 0:
		var r := w * 0.85
		block("plain", x - r, x + r, -0.6, foot, z - r, z + r, GREY_TRIM.darkened(0.12), GREY_TRIM)


## Little roof of boards on two struts, against a wall.
func board_roof(f: Dictionary, u0: float, u1: float, y: float, out: float, drop := 1.0) -> void:
	var p := [P(f, u0, y - drop, out), P(f, u1, y - drop, out), P(f, u1, y, 0.0), P(f, u0, y, 0.0)]
	var up: Vector3 = f.n * drop + Vector3.UP * out
	e_(PLANKS_, p, up, true)
	poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.14, 0)), -up, OAK_B.darkened(0.25))
	if lod == 0:
		poly("", "plain", [p[0] - Vector3(0, 0.14, 0), p[1] - Vector3(0, 0.14, 0), p[1], p[0]], f.n, TIMBER)
		for u: float in [u0 + 0.3, u1 - 0.3]:
			pole(P(f, u, y - drop - 1.3, 0.0), P(f, u, y - drop + 0.1, out * 0.75), 0.11, 0.11, 3, TIMBER)
