class_name BarracksParts
extends GranaryParts
## Barracks: walls of rubble, a hall under slates, a small castle, and what soldiers train with. No ground of their own (`free`): the walls
## go on under the land, and racks and targets stand on the land itself (`on_land`). Pictures: tools/make_barracks_layers.py.

const RUBBLE_ := Rect2(0, 0, 192, 128)
const WORN_THATCH := Rect2(192, 0, 192, 128)
const MIXED_SLATE := Rect2(384, 0, 128, 128)
const SPEARS := Rect2(0, 128, 128, 128)
const AXES := Rect2(128, 128, 96, 128)
const BLADES := Rect2(224, 128, 128, 96)
const TARGET := Rect2(352, 128, 80, 80)
const TARGET_BACK := Rect2(432, 128, 80, 80)
const CRESTING := Rect2(224, 224, 128, 32)
const CORBEL_ROW := Rect2(352, 208, 160, 32)
const SMALL_WINDOW := Rect2(0, 256, 48, 64)
const BARRED_WINDOW := Rect2(48, 256, 48, 64)
const ARROW_WINDOW := Rect2(96, 256, 40, 72)
const STRAP_DOOR := Rect2(136, 256, 80, 112)
const DARK_ARCH := Rect2(216, 256, 80, 96)
const LIT_FRAME := Rect2(296, 256, 128, 112)
const BARE_FRAME := Rect2(424, 256, 88, 112)
const LIT_GABLE := Rect2(0, 368, 192, 112)
const LIT_DORMER := Rect2(192, 368, 64, 80)
const FLAG_GREEN := Rect2(256, 368, 96, 48)
const FLAG_RED := Rect2(352, 368, 96, 48)
const FLAG_SLATE := Rect2(256, 416, 96, 48)
const STRIPED_CLOTH := Rect2(352, 416, 96, 48)
const SMALL_TILES := Rect2(288, 96, 56, 96)      # the hung tiles of the granary, left of their window
const GREEN_BANNER := Rect2(448, 368, 48, 96)
const TILE_W := 6.0       # one copy of the rubble wall
const TILE_H := 4.0
const GREY_WALL := Color(0.88, 0.89, 0.90)
const HONEY_WALL := Color(1.0, 0.90, 0.73)
const GREY_TRIM := Color("b9b6ae")
const HONEY_TRIM := Color("d3bb8f")
const OAK_B := Color("7f5538")

var mason_cell := RUBBLE_     ## what `mason` and `gable_wall` build with
var mason_sheet := "barrackssolid"
var mason_size := Vector2(TILE_W, TILE_H)     ## what one copy of it covers


func m_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "barrackssolid" if solid else "barracks", col)


## A picture on a wall: its middle at u, w wide.
func on_m(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.05, solid := false, both := false) -> void:
	on_wall(cell, f, u - w / 2, u + w / 2, y0, y1, d, "barrackssolid" if solid else "barracks", both)


func plain_colour(col: Color) -> Color:
	return col * Color("c8beac")


## Wall of rubble. One that begins at the ground goes on under the land.
func mason(f: Dictionary, y0: float, y1: float, col: Color, u0 := 0.0, u1 := NAN, d := 0.0) -> void:
	var e: float = f.len if is_nan(u1) else u1
	if y0 <= 0.0:
		poly("", "plain", [P(f, u0, ROOT, d), P(f, e, ROOT, d), P(f, e, 0.0 if lod < 2 else y1, d), P(f, u0, 0.0 if lod < 2 else y1, d)], f.n, plain_colour(col))
		if lod == 2:
			return
		y0 = 0.0
	elif lod == 2:
		poly("", "plain", [P(f, u0, y0, d), P(f, e, y0, d), P(f, e, y1, d), P(f, u0, y1, d)], f.n, plain_colour(col))
		return
	var k := 1.0 if lod == 0 else 2.0
	var nu := maxi(1, roundi((e - u0) / mason_size.x / k))
	var nv := maxi(1, roundi((y1 - y0) / mason_size.y / k))
	var du := (e - u0) / nu
	var dv := (y1 - y0) / nv
	var c := mason_cell
	c.size = Vector2(c.size.x * minf(1.0, du / mason_size.x), c.size.y * minf(1.0, dv / mason_size.y))
	for i in nu:
		for j in nv:
			pic(c, [P(f, u0 + du * i, y0 + dv * j, d), P(f, u0 + du * (i + 1), y0 + dv * j, d), P(f, u0 + du * (i + 1), y0 + dv * (j + 1), d), P(f, u0 + du * i, y0 + dv * (j + 1), d)], f.n, false, mason_sheet, col)


## Corner stones at the left end, the right end or both ends of a wall.
func corner(f: Dictionary, y0: float, y1: float, col: Color, left := true, right := true, w := 0.55) -> void:
	if lod > 0:
		return
	for s: Array in [[0.0, 1.0, left], [f.len, -1.0, right]]:
		if s[2]:
			quad("quoins", Rect2(0, 0, 1, (y1 - y0) / 4.0), [P(f, s[0], y0, 0.05), P(f, s[0] + w * s[1], y0, 0.05), P(f, s[0] + w * s[1], y1, 0.05), P(f, s[0], y1, 0.05)], f.n, col)


## Battlement on four sides (or some) of a square tower: corbels, a wall that stands out, merlons and a floor.
func battlement(x0: float, x1: float, z0: float, z1: float, y: float, h: float, many: Array, col: Color, sides: Array = [0, 1, 2, 3], out := 0.35) -> void:
	var trim := GREY_TRIM if col == GREY_WALL else HONEY_TRIM
	var f := room(x0, x1, z0, z1)
	var g := room(x0 - out, x1 + out, z0 - out, z1 + out)
	var floor_y := y + 0.15
	for i: int in sides:
		if lod < 2:
			m_(part_of(CORBEL_ROW, 0.0, clampf(f[i].len / 5.0, 0.3, 1.0)), [P(f[i], 0, y - 0.75, 0.02), P(f[i], f[i].len, y - 0.75, 0.02), P(g[i], g[i].len, y, 0), P(g[i], 0, y, 0)], f[i].n, true, false, col)
		mason(g[i], y, y + h, col)
		parapet(g[i], floor_y, y + h - floor_y, -0.42, 0.0, trim)
		if many[i] > 0:
			var a := P(g[i], 0, 0, -0.21)
			var e := P(g[i], g[i].len, 0, -0.21)
			merlons(Vector2(a.x, a.z), Vector2(e.x, e.z), y + h, many[i] if lod == 0 else maxi(1, many[i] / 2), 0.62, 0.42, trim, 0.56)
	poly("", "paving" if lod == 0 else "plain", [Vector3(x0 - out, floor_y, z1 + out), Vector3(x1 + out, floor_y, z1 + out), Vector3(x1 + out, floor_y, z0 - out), Vector3(x0 - out, floor_y, z0 - out)], Vector3.UP, Color(0.86, 0.85, 0.82) if lod == 0 else GREY_TRIM, [Vector2(0, 2), Vector2(2, 2), Vector2(2, 0), Vector2(0, 0)])


## Stone prop against a wall; it goes on under the land.
func prop_(f: Dictionary, u: float, y: float, w := 0.8, out := 1.1, col := GREY_TRIM) -> void:
	if lod == 2:
		return
	var a := u - w / 2
	var b_ := u + w / 2
	var k := out * 0.55
	poly("", "stone", [P(f, a, 0, out), P(f, b_, 0, out), P(f, b_, y - 0.8, k), P(f, a, y - 0.8, k)], f.n, col.lightened(0.3), [Vector2(0, y / 3.4), Vector2(w / 3.4, y / 3.4), Vector2(w / 3.4, 0), Vector2(0, 0)])
	poly("", "plain", [P(f, a, y - 0.8, k), P(f, b_, y - 0.8, k), P(f, b_, y, 0), P(f, a, y, 0)], f.n + Vector3.UP, col.lightened(0.15))
	poly("", "plain", [P(f, a, ROOT, out), P(f, b_, ROOT, out), P(f, b_, 0, out), P(f, a, 0, out)], f.n, col.darkened(0.05))
	for s: float in [a, b_]:
		var o: Vector3 = f.u * (-1.0 if s == a else 1.0)
		poly("", "plain", [P(f, s, 0, 0), P(f, s, 0, out), P(f, s, y - 0.8, k), P(f, s, y, 0)], o, col.darkened(0.06))
		poly("", "plain", [P(f, s, ROOT, 0), P(f, s, ROOT, out), P(f, s, 0, out), P(f, s, 0, 0)], o, col.darkened(0.08))


## Slate or tile roof whose gables end in a raised rim of stone.
func rimmed_roof(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, reps: int, rims: Array, trim: Color) -> void:
	ridged(x0, x1, z0, z1, eave, top, true, MIXED_SLATE, 0.45, [], OAK_B, reps, "barrackssolid", Color("66718a"))
	if lod == 2:
		return
	var mid := (z0 + z1) / 2.0
	var half_ := (z1 - z0) / 2.0
	var over := 0.55
	var low := eave - (top - eave) / half_ * over
	for x: float in rims:
		var a := x - 0.38
		var b_ := x + 0.38
		for s: float in [-1.0, 1.0]:
			var e := Vector3(0, low, mid + (half_ + over) * s)
			var t := Vector3(0, top, mid)
			var up := Vector3(0, 0.34, 0)
			var dn := Vector3(0, -0.42, 0)
			poly("", "plain", [e + up + Vector3(a, 0, 0), e + up + Vector3(b_, 0, 0), t + up + Vector3(b_, 0, 0), t + up + Vector3(a, 0, 0)], Vector3(0, 1, s), trim.lightened(0.18))
			poly("", "plain", [e + dn + Vector3(a, 0, 0), e + dn + Vector3(b_, 0, 0), e + up + Vector3(b_, 0, 0), e + up + Vector3(a, 0, 0)], Vector3(0, 0, s), trim)
			for q: Array in [[a, -1.0], [b_, 1.0]]:
				poly("", "plain", [e + dn + Vector3(q[0], 0, 0), t + dn + Vector3(q[0], 0, 0), t + up + Vector3(q[0], 0, 0), e + up + Vector3(q[0], 0, 0)], Vector3(q[1], 0, 0), trim.darkened(0.05))


func gable_wall(f: Dictionary, y: float, top: float, col: Color) -> void:
	if lod == 2:
		poly("", "plain", [P(f, 0, y, 0), P(f, f.len, y, 0), P(f, f.len / 2, top, 0)], f.n, plain_colour(col))
	else:
		gable(Rect2(mason_cell.position, mason_cell.size * minf(1.0, f.len / mason_size.x)), mason_sheet, f, y, top, 0.0, col)


## Weapon rack standing free: a two-sided picture with legs behind it.
func rack(cell: Rect2, x: float, z: float, deg: float, w: float, h: float, y := 0.0) -> void:
	if lod == 2:
		return
	at_place(x, z, deg, func() -> void:
		m_(cell, [Vector3(-w / 2, 0, 0), Vector3(w / 2, 0, 0), Vector3(w / 2, h, 0), Vector3(-w / 2, h, 0)], Vector3(0, 0, 1), false, true)
		if lod == 0:
			for s: float in [-1.0, 1.0]:
				pole(Vector3(w * 0.45 * s, -0.4, -0.85), Vector3(w * 0.45 * s, h * 0.52, 0.0), 0.11, 0.1, 3, OAK_B), y)


## Round straw target on three legs. deg 0: it faces +Z.
func target(x: float, z: float, deg: float, r := 1.15) -> void:
	if lod == 2:
		return
	at_place(x, z, deg, func() -> void:
		var c := Vector3(0, r + 0.9, 0)
		var n := Vector3(0, 0.12, 1).normalized()
		var v := Vector3(0, 1, -0.12).normalized()
		var fr := c + n * 0.16
		var ba := c - n * 0.16
		m_(TARGET, [fr + Vector3(-r, 0, 0) - v * r, fr + Vector3(r, 0, 0) - v * r, fr + Vector3(r, 0, 0) + v * r, fr + Vector3(-r, 0, 0) + v * r], n)
		m_(TARGET_BACK, [ba + Vector3(r, 0, 0) - v * r, ba + Vector3(-r, 0, 0) - v * r, ba + Vector3(-r, 0, 0) + v * r, ba + Vector3(r, 0, 0) + v * r], -n)
		if lod > 0:
			return
		for i in 9:
			var a := TAU * i / 9
			var b_ := TAU * (i + 1) / 9
			var p := Vector3(cos(a), 0, 0) * r * 0.95 + v * sin(a) * r * 0.95
			var q := Vector3(cos(b_), 0, 0) * r * 0.95 + v * sin(b_) * r * 0.95
			poly("", "plain", [fr + p, fr + q, ba + q, ba + p], p + q, STRAW.darkened(0.18))
		for s: float in [-1.0, 1.0]:
			pole(Vector3(r * 0.75 * s, -0.4, 0.35), c + Vector3(r * 0.2 * s, r * 0.3, -0.25), 0.11, 0.1, 3, OAK_B)
		pole(Vector3(0, -0.4, -1.1), c + Vector3(0, r * 1.15, -0.2), 0.11, 0.1, 3, OAK_B))


## Chopping block with an axe in it.
func stump(at: Vector3, r := 0.75) -> void:
	if lod == 2:
		return
	pole(at - Vector3(0, 0.5, 0), at + Vector3(0, 1.1, 0), r * 1.25, r, 7 if lod == 0 else 5, LOG, true)
	if lod > 0:
		return
	pole(at + Vector3(-0.1, 1.25, 0), at + Vector3(1.1, 1.95, -0.3), 0.08, 0.08, 3, OAK_B)
	block("plain", at.x - 0.4, at.x + 0.1, at.y + 1.0, at.y + 1.5, at.z - 0.07, at.z + 0.13, STEEL, STEEL.lightened(0.2))


func anvil(at: Vector3) -> void:
	if lod == 2:
		return
	pole(at - Vector3(0, 0.5, 0), at + Vector3(0, 0.85, 0), 0.62, 0.55, 6 if lod == 0 else 4, LOG, true)
	block("plain", at.x - 0.3, at.x + 0.3, at.y + 0.85, at.y + 1.15, at.z - 0.2, at.z + 0.2, IRON, IRON)
	block("plain", at.x - 0.65, at.x + 0.5, at.y + 1.15, at.y + 1.5, at.z - 0.27, at.z + 0.27, IRON.lightened(0.06), IRON.lightened(0.25))
	if lod == 0:
		pole(at + Vector3(0.45, 1.34, 0), at + Vector3(1.05, 1.42, 0), 0.2, 0.03, 4, IRON.lightened(0.12))


## Flag on a pole, folded once so that it has a shape from every side.
func flag_(at: Vector3, h: float, cell: Rect2, w := 3.0) -> void:
	pole(at, at + Vector3(0, h, 0), 0.12, 0.09, 4 if lod == 0 else 3, OAK_B)
	if lod == 0:
		pole(at + Vector3(0, h, 0), at + Vector3(0, h + 0.55, 0), 0.17, 0.0, 4, STEEL)
	var a := at + Vector3(0, h - 0.1, 0)
	var m := a + Vector3(0.80, 0, -0.28) * w * 0.5
	var e := m + Vector3(0.80, 0, 0.10) * w * 0.5
	var dn := Vector3(0, -w * 0.5, 0)
	if lod > 0:
		m_(cell, [a + dn, e + dn, e, a], Vector3(0.1, 0, 1), false, true)
		return
	m_(part_of(cell, 0.0, 0.5), [a + dn, m + dn, m, a], Vector3(0.3, 0, 1), false, true)
	m_(part_of(cell, 0.5, 1.0), [m + dn, e + dn, e, m], Vector3(-0.1, 0, 1), false, true)


## Wooden stairs from `top` down to the land, w wide, running along `dir`; the strings go on under the ground.
func flight(top: Vector3, dir: Vector3, run: float, w: float, n: int, rails := true) -> void:
	if lod == 2:
		return
	var s := dir.cross(Vector3.UP) * w / 2.0
	var foot := top + dir * run - Vector3(0, top.y, 0)
	var slope_ := (foot - top) / run
	var deep := foot + slope_ * minf(0.9, 7.9 - maxf(absf(foot.x), absf(foot.z)))
	for k: float in [-1.0, 1.0]:
		for o: float in [-1.0, 1.0] if lod == 0 else [k]:
			poly("", "plain", [top + s * k - Vector3(0, 0.55, 0), deep + s * k - Vector3(0, 0.55, 0), deep + s * k + Vector3(0, 0.1, 0), top + s * k + Vector3(0, 0.1, 0)], s * o, OAK_B if o == k else OAK_B.darkened(0.2))
		if rails:
			bars(top + s * k, foot + s * k, s * k, 1.05)
	for i in n if lod == 0 else 2:
		var m := float(n if lod == 0 else 2)
		var p := top.lerp(foot, i / m)
		var q := top.lerp(foot, (i + 1) / m)
		p.y -= top.y / m * 0.5
		q.y = p.y
		poly("", "wood", [p - s, p + s, q + s, q - s], Vector3.UP, Color(1.0, 0.86, 0.74), [Vector2(0, 0), Vector2(w / 3.2, 0), Vector2(w / 3.2, 0.2), Vector2(0, 0.2)])
		if lod == 0:
			poly("", "plain", [q - s - Vector3(0, 0.14, 0), q + s - Vector3(0, 0.14, 0), q + s, q - s], dir, OAK_B.lightened(0.08))


## Post that reaches under the land.
func leg(x: float, z: float, y: float, r := 0.2) -> void:
	if lod < 2:
		pole(Vector3(x, ROOT * 0.6, z), Vector3(x, y, z), r, r, 4 if lod == 0 else 3, OAK_B)


## Half-timbered storey: each side a line of L (lit window) and B (bare frame).
func storey(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, plan: Array) -> Array[Dictionary]:
	var w := room(x0, x1, z0, z1)
	for i in 4:
		var parts: String = plan[i]
		if parts == "":
			continue
		if lod == 2:
			poly("", "plain", [P(w[i], 0, y0, 0), P(w[i], w[i].len, y0, 0), P(w[i], w[i].len, y1, 0), P(w[i], 0, y1, 0)], w[i].n, Color("c4ab86"))
			continue
		var total := 0.0
		for c in parts:
			total += 1.45 if c == "L" else 1.0
		var u := 0.0
		for c in parts:
			var l: float = w[i].len * (1.45 if c == "L" else 1.0) / total
			on_m(LIT_FRAME if c == "L" else BARE_FRAME, w[i], u + l / 2, l, y0, y1, 0.0, true)
			u += l
	if lod == 0:
		poly("", "plain", [Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0)], Vector3.DOWN, LOG_D.darkened(0.2))
	return w


## Dormer with a lit window; it looks to +Z.
func small_dormer(w: float, y0: float, y1: float, top: float, back: float) -> void:
	var r := room(-w / 2, w / 2, -back, 0.0)
	var c := Rect2(LIT_DORMER.position + Vector2(0, 30), LIT_DORMER.size - Vector2(0, 30))
	on_m(c, r[0], w / 2, w, y0, y1, 0.0, true)
	gable(Rect2(LIT_DORMER.position, Vector2(64, 30)), "barrackssolid", r[0], y1, top)
	for i: int in [1, 3]:
		poly("", "plain", [P(r[i], 0, y0, 0), P(r[i], r[i].len, y0, 0), P(r[i], r[i].len, y1, 0), P(r[i], 0, y1, 0)], r[i].n, Color("d9c7a2"))
	pitched(-w / 2, w / 2, -back - 1.2, 0.0, y1, top, false, "shingles", Color.WHITE, 0.3, [1.0], OAK_B)


func bale(at: Vector3, deg: float) -> void:
	if lod == 0:
		at_place(at.x, at.z, deg, func() -> void: block("plain", -0.8, 0.8, 0.0, 0.85, -0.5, 0.5, STRAW, STRAW.lightened(0.15)), at.y)
