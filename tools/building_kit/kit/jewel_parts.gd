class_name JewelParts
extends CampParts
## Jewellers: bow windows with a lit display, shelves, trays of rings, necklaces on a rail, chests and baskets of stones. Drawn on a plot
## of 16 x 16 and made half as big (`shrink`), as they stand on one tile. Pictures: tools/make_jewel_layers.py.

const BOW_SHOP := Rect2(352, 0, 128, 80)
const BOW_ROOM := Rect2(352, 80, 128, 48)
const SASH := Rect2(480, 0, 32, 64)
const SHOP_DOOR := Rect2(480, 64, 32, 64)
const SHELVES := Rect2(0, 432, 128, 80)
const VELVET := Rect2(128, 432, 64, 80)
const NECKLACES := Rect2(320, 448, 128, 64)
const TRAYS := Rect2(448, 448, 64, 64)
const RED_CLAY := Rect2(0, 0, 512, 512)      # the whole layer of clay shingles
const JEWEL_COL: Array[Color] = [Color("c43c44"), Color("4a7ac4"), Color("40a080"), Color("9464c0"), Color("e0964a")]
const COPPER_C := Color("a8664a")
const COPPER_D := Color("7a4e36")
const STONE_J := Color("a09c92")
const SLATE_TINT := Color(0.86, 0.96, 1.16)
const WINE := Color("8a3248")
const TEAL_C := Color("6fa3a0")
const NAVY := Color("4a5f7c")


## A cell on a wall: u is its middle.
func shop(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.06, both := false) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y0, y1, d, "scribe", both)


## Wall of rough stone from deep in the ground up to y.
func rough(f: Dictionary, y0: float, y1: float) -> void:
	if y0 < 0.5:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, y0, 0), P(f, 0, y0, 0)], f.n, STONE_J)
	if lod == 2:
		poly("", "plain", [P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n, STONE_J)
	else:
		face("fieldstone", [P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n)


## Gable of rough stone below a bowed roof.
func rough_gable(f: Dictionary, line: Array, y: float) -> void:
	var m: float = f.len / 2.0
	var p := [Vector2(-m, y), Vector2(m, y)]
	var left: Array = []
	for q: Vector2 in line:
		if q.y - 0.2 > y and q.x > 0.0 and q.x < m:
			p.append(Vector2(q.x - 0.1, q.y - 0.2))
			left.push_front(Vector2(0.1 - q.x, q.y - 0.2))
	p.append(Vector2(0, line[-1].y - 0.2))
	p.append_array(left)
	var pts := p.map(func(v: Vector2) -> Vector3: return P(f, m + v.x, v.y, 0))
	if lod == 2:
		poly("", "plain", pts, f.n, STONE_J)
	else:
		poly("", "fieldstone", pts, f.n, Color.WHITE, p.map(func(v: Vector2) -> Vector2: return Vector2(v.x + m, -v.y) / float(PER["fieldstone"])))


## Round bow window on two floors, built against a wall whose outside is local +z; its middle is the origin. r: half its width.
func bow_window(r: float, foot: float, low: Array, high: Array, top: float) -> void:
	var n := [5, 3, 2][lod] as int
	var at := func(i: int, k: float, y: float) -> Vector3: return Vector3(-cos(PI * i / n) * r * k, y, sin(PI * i / n) * r * k * 0.86)
	var band := func(y0: float, y1: float, k: float, col: Color) -> void:
		for i in n:
			poly("", "plain", [at.call(i, k, y0), at.call(i + 1, k, y0), at.call(i + 1, k, y1), at.call(i, k, y1)], polar(O_C, 1.0, 180.0 - 180.0 * (i + 0.5) / n), col.darkened(0.05 * (i % 2)))
	var ledge := func(y: float, k: float, col: Color, up: float) -> void:
		poly("", "plain", range(n + 1).map(func(i: int) -> Vector3: return at.call(i, k, y)), Vector3(0, up, 0), col)
	band.call(ROOT, foot, 0.94, STONE_J.darkened(0.42))
	for v: Array in [[BOW_SHOP, low], [BOW_ROOM, high]]:
		var c := v[0] as Rect2
		for i in n:
			var out := polar(O_C, 1.0, 180.0 - 180.0 * (i + 0.5) / n)
			var p := [at.call(i, 1.0, v[1][0]), at.call(i + 1, 1.0, v[1][0]), at.call(i + 1, 1.0, v[1][1]), at.call(i, 1.0, v[1][1])]
			if lod == 2:
				poly("", "plain", p, out, Color("dca85a"))
			else:
				pic(part_of(c, float(i) / n, float(i + 1) / n), p, out, false, "scribesolid")
	band.call(low[1], high[0], 1.03, Color("c9c4b4"))
	if lod == 0:
		for y: float in [low[0], low[1], high[0], high[1]]:      # copper hoops, each with a ledge that throws a shadow
			band.call(y - 0.16, y + 0.12, 1.1, COPPER_D)
			ledge.call(y + 0.12, 1.1, COPPER_D.lightened(0.12), 1.0)
		ledge.call(foot + 0.02, 1.1, COPPER_D.darkened(0.3), -1.0)
		for i in range(1, n * 2, 2):      # bars before the cellar light
			var a := PI * i / (n * 2)
			pole(Vector3(-cos(a) * r, -0.3, sin(a) * r * 0.86), Vector3(-cos(a) * r, foot, sin(a) * r * 0.86), 0.06, 0.06, 3, IRON)
	var tip := Vector3(0, top, 0)
	for i in n:
		var a: Vector3 = at.call(i, 1.16, high[1] + 0.05)
		var b_: Vector3 = at.call(i + 1, 1.16, high[1] + 0.05)
		var out := polar(O_C, 1.0, 180.0 - 180.0 * (i + 0.5) / n, 0.9)
		var c := COPPER_C.lerp(Color("c58a62"), 0.3 * (i % 2))
		if lod > 0:
			poly("", "plain", [a, b_, tip], out, c)
			continue
		var a2 := a.lerp(tip, 0.5) + Vector3(0, (top - a.y) * 0.24, 0)
		var b2 := b_.lerp(tip, 0.5) + Vector3(0, (top - a.y) * 0.24, 0)
		poly("", "plain", [a, b_, b2, a2], out, c)
		poly("", "plain", [a2, b2, tip], out + Vector3(0, 1, 0), c.lightened(0.10))


## Chest with a round lid and iron bands; its front is local +z.
func chest(w := 1.7, d := 1.05, h := 0.8) -> void:
	if lod == 2:
		return
	var col := Color("a8703f")
	block("plain", -w / 2, w / 2, -0.4, h, -d / 2, d / 2, col, col)
	var arc := [Vector2(d / 2, h), Vector2(d * 0.36, h + d * 0.34), Vector2(0, h + d * 0.46), Vector2(-d * 0.36, h + d * 0.34), Vector2(-d / 2, h)]
	if lod > 0:
		arc = [arc[0], arc[2], arc[4]]
	for i in arc.size() - 1:
		var a: Vector2 = arc[i]
		var b_: Vector2 = arc[i + 1]
		poly("", "plain", [Vector3(-w / 2, a.y, a.x), Vector3(w / 2, a.y, a.x), Vector3(w / 2, b_.y, b_.x), Vector3(-w / 2, b_.y, b_.x)], Vector3(0, 0.4, a.x + b_.x), col.lightened(0.07 * (i % 2)))
	for s: float in [-1.0, 1.0]:
		poly("", "plain", arc.map(func(v: Vector2) -> Vector3: return Vector3(w / 2 * s, v.y, v.x)), Vector3(s, 0, 0), col.darkened(0.12))
	if lod > 0:
		return
	for x: float in [-w * 0.36, w * 0.36]:
		block("plain", x - 0.09, x + 0.09, -0.3, h, -d / 2 - 0.04, d / 2 + 0.04, IRON, IRON)
		for i in arc.size() - 1:
			var a: Vector2 = arc[i] * 1.04
			var b_: Vector2 = arc[i + 1] * 1.04
			poly("", "plain", [Vector3(x - 0.09, a.y, a.x), Vector3(x + 0.09, a.y, a.x), Vector3(x + 0.09, b_.y, b_.x), Vector3(x - 0.09, b_.y, b_.x)], Vector3(0, 0.4, a.x + b_.x), IRON)
	block("plain", -0.13, 0.13, h - 0.28, h + 0.08, d / 2, d / 2 + 0.08, GOLD, GOLD)


## Basket heaped with coloured stones.
func gem_basket(at: Vector3, r := 0.6, h := 0.85) -> void:
	if lod == 2:
		return
	var n := 6 if lod == 0 else 4
	pole(at - Vector3(0, 0.3, 0), at + Vector3(0, h, 0), r * 0.78, r, n, Color("c09a5c"))
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return at + polar(O_C, r * 0.98, 360.0 * i / n, h * 0.96)), Vector3.UP, Color("6a4a34"))
	for i in 5 if lod == 0 else 2:
		var p := at + polar(O_C, r * 0.52 * (0.0 if i == 4 else 1.0), 90.0 * i + 20.0, h * 0.86)
		pole(p, p + Vector3(0, 0.42, 0), r * 0.42, 0.04, 4, JEWEL_COL[(i + int(at.x * 3.0 + 40.0)) % 5])


## Table with trays of rings and a cloth that hangs down in front (local +z). cloth: its colour, runner: the strip over it.
func ware_table(w: float, d: float, h: float, cloth: Color, all_over := false) -> void:
	if lod == 2:
		block("plain", -w / 2, w / 2, -0.4, h, -d / 2, d / 2, cloth, cloth)
		return
	if all_over:
		block("plain", -w / 2, w / 2, h * 0.28, h, -d / 2, d / 2, cloth, cloth)
		poly("", "plain", [Vector3(-w * 0.18, h * 0.16, d / 2 + 0.05), Vector3(w * 0.18, h * 0.16, d / 2 + 0.05), Vector3(w * 0.18, h, d / 2 + 0.05), Vector3(-w * 0.18, h, d / 2 + 0.05)], Vector3(0, 0, 1), WINE)
	else:
		block("wood", -w / 2, w / 2, h - 0.2, h, -d / 2, d / 2, TIMBER, TIMBER_L, "wood")
		poly("", "plain", [Vector3(-w * 0.34, h * 0.52, d / 2 + 0.05), Vector3(w * 0.12, h * 0.46, d / 2 + 0.05), Vector3(w * 0.12, h, d / 2 + 0.05), Vector3(-w * 0.34, h, d / 2 + 0.05)], Vector3(0, 0, 1), cloth)
	var many := maxi(1, roundi(w / (d * 1.3)))
	for i in many:
		var a := -w / 2 + w * i / many
		var b_ := -w / 2 + w * (i + 1) / many
		pic(TRAYS, [Vector3(a, h + 0.03, d / 2), Vector3(b_, h + 0.03, d / 2), Vector3(b_, h + 0.03, -d / 2), Vector3(a, h + 0.03, -d / 2)], Vector3.UP, false, "scribesolid")
	for x: float in [-w / 2 + 0.15, w / 2 - 0.15]:
		for z: float in ([-d / 2 + 0.15, d / 2 - 0.15] if lod == 0 else [d / 2 - 0.15]):
			block("plain", x - 0.11, x + 0.11, -0.8, h - 0.2, z - 0.11, z + 0.11, TIMBER, TIMBER)


## Bust with a necklace.
func bust_(at: Vector3, k := 1.0) -> void:
	if lod > 0:
		return
	pole(at, at + Vector3(0, 0.42, 0) * k, 0.20 * k, 0.32 * k, 5, Color("6f6670"))
	pole(at + Vector3(0, 0.42, 0) * k, at + Vector3(0, 0.62, 0) * k, 0.32 * k, 0.12 * k, 5, GOLD)
	pole(at + Vector3(0, 0.62, 0) * k, at + Vector3(0, 0.88, 0) * k, 0.12 * k, 0.11 * k, 5, Color("6f6670"), true)


## Cluster of violet crystal.
func geode(at: Vector3, h: float) -> void:
	if lod > 0:
		return
	for q: Array in [[0.0, 1.0, 0.0], [0.24, 0.66, 0.1], [-0.22, 0.6, -0.05]]:
		var p := at + Vector3(q[0] * h, 0, q[2] * h)
		pole(p, p + Vector3(q[0] * 0.4, q[1] * 0.7, 0) * h, 0.12 * h, 0.17 * h, 4, Color("a07ccc"))
		pole(p + Vector3(q[0] * 0.4, q[1] * 0.7, 0) * h, p + Vector3(q[0] * 0.5, q[1], 0) * h, 0.17 * h, 0.0, 4, Color("c0a0e0"))


## Rail with necklaces between a and b_, seen from both sides.
func necklaces(a: Vector3, b_: Vector3, h: float) -> void:
	if lod == 2:
		return
	pic(NECKLACES, [a - Vector3(0, h, 0), b_ - Vector3(0, h, 0), b_, a], (b_ - a).cross(Vector3.UP), true, "scribe")
	if lod == 0:
		pole(a - (b_ - a) * 0.06, b_ + (b_ - a) * 0.06, 0.07, 0.07, 3, TIMBER_L)


## Lantern on an iron arm, on a wall.
func wall_lamp(f: Dictionary, u: float, y: float) -> void:
	if lod > 0:
		return
	pole(P(f, u, y + 0.95, 0), P(f, u, y + 0.95, 0.5), 0.05, 0.05, 3, IRON)
	lamp(P(f, u, y, 0.45))


func spike(at: Vector3, h: float) -> void:
	if lod < 2:
		pole(at - Vector3(0, 0.3, 0), at + Vector3(0, h * 0.4, 0), 0.13, 0.09, 4, IRON.lightened(0.15))
		pole(at + Vector3(0, h * 0.34, 0), at + Vector3(0, h, 0), 0.17, 0.0, 4, IRON.lightened(0.15))


func clay_pots(x: float, z: float, y: float) -> void:
	if lod == 0:
		for s: float in [-0.32, 0.32]:
			pole(Vector3(x + s, y - 0.1, z), Vector3(x + s, y + 0.75, z), 0.26, 0.2, 6, TERRA, true)


## Flowering shrub in a pot.
func shrub(at: Vector3, k := 1.0) -> void:
	if lod == 2:
		return
	pole(at - Vector3(0, 0.3, 0), at + Vector3(0, 0.62, 0) * k, 0.26 * k, 0.42 * k, 6 if lod == 0 else 4, TERRA)
	leaf = 1.0
	pole(at + Vector3(0, 0.55, 0) * k, at + Vector3(0, 0.95, 0) * k, 0.3 * k, 0.58 * k, 5, Color("6f8f45"))
	pole(at + Vector3(0, 0.95, 0) * k, at + Vector3(0, 1.45, 0) * k, 0.58 * k, 0.1 * k, 5, Color("7f9f50"))
	leaf = 0.0
	if lod == 0:
		for i in 4:
			var p := at + polar(O_C, 0.44 * k, 90.0 * i + 30.0, (0.95 + 0.12 * (i % 2)) * k)
			pole(p, p + polar(O_C, 0.14, 90.0 * i + 30.0, 0.10), 0.13, 0.02, 4, Color("e08aa0"))


## Dormer under slates; its window looks to local +z.
func jewel_dormer(w: float, y0: float, y1: float, top: float, back: float, cell := OLD_SLATE, sheet := "granarysolid", unit := 3.2, tint := SLATE_TINT, far := Color("5f6f86")) -> void:
	var r := room(-w / 2, w / 2, -back, 0.0)
	on_m(Rect2(LIT_DORMER.position + Vector2(0, 30), LIT_DORMER.size - Vector2(0, 30)), r[0], w / 2, w, y0, y1, 0.0, true)
	gable(Rect2(LIT_DORMER.position, Vector2(64, 30)), "barrackssolid", r[0], y1, top)
	for i: int in [1, 3]:
		poly("", "plain", [P(r[i], 0, y0, 0), P(r[i], r[i].len, y0, 0), P(r[i], r[i].len, y1, 0), P(r[i], 0, y1, 0)], r[i].n, Color("d9c7a2"))
	bowed([Vector2(w / 2 + 0.3, y1 - 0.3), Vector2(0, top + 0.12)], 0.0, -back - 1.2, 0.3, false, cell, sheet, unit, tint, far, [1.0], 0.22)
