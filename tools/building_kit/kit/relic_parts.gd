class_name RelicParts
extends CasinoParts
## Holy houses of the paladins: crimson slates, painted walls and roofs in gold frames, mosaics, coloured glass, a hawk.
## No ground of its own (`free`). Pictures: source/reliquary_a.png (layer 47) and _b.png (layer 48), put in the sheet by tools/make_relic_layers.py.

const CRIMSON := Rect2(0, 0, 192, 128)
const MURALS: Array[Rect2] = [Rect2(192, 0, 64, 144), Rect2(256, 0, 64, 144), Rect2(320, 0, 64, 144)]
const LANCET_ := Rect2(384, 0, 32, 64)
const TWO_LIGHT := Rect2(416, 0, 56, 104)
const NICHE_ := Rect2(472, 0, 32, 72)
const FOIL := Rect2(472, 72, 32, 32)
const SHELL_ := Rect2(432, 104, 64, 40)
const TALL_GLASS := Rect2(0, 128, 80, 168)
const CHAPEL_DOOR := Rect2(80, 128, 96, 144)
const LACE := Rect2(176, 128, 96, 176)
const GOLD_CREST := Rect2(272, 155, 96, 45)
const SUN_ := Rect2(368, 144, 48, 64)
const GOLD_PANEL := Rect2(416, 144, 16, 96)
const ROSY := Rect2(0, 304, 192, 176)
const ROSY_SMOOTH := Rect2(272, 202, 96, 54)
const TWO_WINDOWS := Rect2(192, 304, 96, 160)
const PORCH_ := Rect2(288, 304, 96, 176)
const WING_ART := Rect2(384, 304, 128, 96)
const TAIL_ART := Rect2(384, 400, 64, 40)
# Layer 48
const GREAT_GABLE := Rect2(0, 0, 128, 112)
const ROSE_PANEL := Rect2(0, 112, 128, 136)
const GREAT_PORTAL := Rect2(128, 0, 128, 206)
const SIDE_PORTAL := Rect2(256, 0, 64, 206)
const SIDE_GABLE := Rect2(320, 0, 64, 112)
const LIT_ARCADE := Rect2(0, 248, 64, 40)
const FLUTED := Rect2(384, 0, 32, 96)
const MURAL_3 := Rect2(0, 288, 192, 200)
const PAINTED := Rect2(312, 336, 192, 176)
const FRETWORK := Rect2(320, 112, 72, 88)
const BIG_FINIAL := Rect2(392, 112, 56, 80)
const APSE_BAY := Rect2(192, 336, 64, 160)
const CHAPEL_BAY := Rect2(256, 336, 48, 168)
const GREY_SLATES := Rect2(320, 208, 128, 128)

const CRIMSON_F := Color("7d4650")
const SLATE_F := Color("948678")
const GOLD_ := Color("b8863c")
const GOLD_L := Color("d2a350")
const MOSS_WALL := Color(0.80, 0.78, 0.71)
const MOSS_TRIM := Color("a39c88")
const WARM_WALL := Color(0.86, 0.79, 0.68)
const WARM_TRIM := Color("bda681")
const ROSY_T := Color("bfa48e")
const FEATHER := Color("8a5a3a")


func begin_relic(cathedral := false) -> void:
	begin_keeps()
	sheet_ = "shrine" if cathedral else "relic"
	if not cathedral:
		mason_cell = RUBBLE_
		mason_sheet = "barrackssolid"
		mason_size = Vector2(TILE_W, TILE_H)


func on_relic(cell: Rect2, f: Dictionary, u: float, y: float, w: float, h: float, d := 0.06) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + h, d, sheet_)


## Part of a picture on any flat shape; `at`: where its corners lie in the cell, in pixels.
func shaped(cell: Rect2, sheet: String, p: Array, at: Array, out: Vector3) -> void:
	poly("", sheet, p, out, Color.WHITE, at.map(func(v: Vector2) -> Vector2: return (cell.position + v) / 512.0))


## Three-cornered top of a wall, of the stone that `mason` builds with.
func mason_gable(f: Dictionary, y: float, top: float, col: Color) -> void:
	var p := [P(f, 0, y, 0), P(f, f.len, y, 0), P(f, f.len / 2.0, top, 0)]
	if lod == 2:
		poly("", "plain", p, f.n, plain_colour(col))
		return
	var k := minf(mason_cell.size.x / mason_size.x, minf(mason_cell.size.x / f.len, mason_cell.size.y / (top - y)) * 0.98)
	poly("", mason_sheet, p, f.n, col, p.map(func(v: Vector3) -> Vector2:
		var d: Vector3 = v - p[0]
		return (mason_cell.position + Vector2(1.0 + d.dot(f.u) * k, mason_cell.size.y - 1.0 - d.y * k)) / 512.0))


## Two slopes along z with slates or a painting, gold edges and a ridge.
func holy_roof(half_: float, z0: float, z1: float, eave: float, top: float, cell: Rect2, far: Color, edge: Color, over := 0.4, painted := false) -> void:
	var low := eave - (top - eave) / half_ * over
	var w := half_ + over
	for s: float in [-1.0, 1.0]:
		var a := Vector3(w * s, low, z1 if s > 0.0 else z0)
		var b_ := Vector3(w * s, low, z0 if s > 0.0 else z1)
		var c := Vector3(0, top, b_.z)
		var d := Vector3(0, top, a.z)
		var out := Vector3(s * (top - low), w, 0)
		if painted:
			pic(cell, [a, b_, c, d], out, false, sheet_ + "solid")
		else:
			laid(cell, sheet_ + "solid", [a, b_, c, d], out, 6.5, Color.WHITE, far)
		if lod == 2:
			continue
		var k := Vector3(0, -0.3, 0)
		poly("", "plain", [a, b_, b_ + k, a + k], Vector3(s, 0, 0), edge.darkened(0.15))
		if lod == 0:
			poly("", "plain", [a + k, b_ + k, c + k, d + k], -out, edge.darkened(0.45))
	for e: Array in [[z1, 1.0], [z0, -1.0]]:
		for s: float in [-1.0, 1.0]:
			rake(Vector3(w * s, low, e[0]), Vector3(0, top, e[0]), e[1], edge)


## Raised edge of a gable from its foot to its top.
func rake(a: Vector3, b_: Vector3, front: float, col: Color, w := 0.42, h := 0.34) -> void:
	if lod == 2:
		return
	var up := Vector3(0, h, 0)
	var o := Vector3(0, 0, 0.12 * front)
	var i := Vector3(0, 0, -w * front)
	poly("", "plain", [a + o - up, b_ + o - up, b_ + o + up, a + o + up], o, col)
	poly("", "plain", [a + o + up, b_ + o + up, b_ + i + up, a + i + up], Vector3(a.x - b_.x, absf(a.x - b_.x), 0) * Vector3(1, 1, 0) + Vector3.UP, col.lightened(0.22))
	if lod == 0:
		poly("", "plain", [a + i, b_ + i, b_ + i + up, a + i + up], -o, col.darkened(0.2))


## Row of pierced gold along a line, seen from both sides.
func pierced_gold(cell: Rect2, a: Vector3, b_: Vector3, h: float) -> void:
	if lod == 2:
		return
	var n := maxi(1, roundi(a.distance_to(b_) / (h * cell.size.x / cell.size.y)))
	n = n if lod == 0 else maxi(1, n / 2)
	for i in n:
		var p := a.lerp(b_, float(i) / n)
		var q := a.lerp(b_, float(i + 1) / n)
		pic(cell, [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), true, sheet_)


## Square gold pier with a pointed cap.
func gold_pier(at: Vector3, r: float, h: float, cap: float) -> void:
	var f := room(-r, r, -r, r)
	for w: Dictionary in f:
		w.o += at
		if lod < 2:
			pic(GOLD_PANEL, [P(w, 0, 0, 0), P(w, w.len, 0, 0), P(w, w.len, h, 0), P(w, 0, h, 0)], w.n, false, "relicsolid")
		else:
			poly("", "plain", [P(w, 0, 0, 0), P(w, w.len, 0, 0), P(w, w.len, h, 0), P(w, 0, h, 0)], w.n, GOLD_)
	var top := at + Vector3(0, h, 0)
	if lod == 0:
		slab(top + Vector3(0, -0.1, 0), r + 0.14, 0.28, GOLD_)
		slab(at, r + 0.12, 0.3, GOLD_)
	pole(top + Vector3(0, 0.2, 0), top + Vector3(0, cap, 0), r * 1.35, 0.0, 4, GOLD_L)
	if lod == 0:
		bud(top + Vector3(0, cap - 0.1, 0), 0.2, GOLD_L)


func bud(at: Vector3, r: float, col: Color) -> void:
	pole(at - Vector3(0, r, 0), at + Vector3(0, r * 0.4, 0), r * 0.25, r, 4, col)
	pole(at + Vector3(0, r * 0.4, 0), at + Vector3(0, r * 2.4, 0), r, 0.0, 4, col.lightened(0.1))


## Square slab, its middle over `at`.
func slab(at: Vector3, r: float, h: float, col: Color) -> void:
	block("plain", at.x - r, at.x + r, at.y, at.y + h, at.z - r, at.z + r, col, col.lightened(0.2))


## Fluted tower with a spire and four small ones round its foot.
func spire_tower(x: float, z: float, r: float, y1: float, h: float) -> void:
	var at := Vector3(x, 0, z)
	if lod == 2:
		block("plain", x - r, x + r, ROOT, y1, z - r, z + r, WARM_TRIM.darkened(0.12), WARM_TRIM)
		pole(at + Vector3(0, y1, 0), at + Vector3(0, y1 + h, 0), r, 0.0, 4, WARM_TRIM)
		return
	block("plain", x - r - 0.2, x + r + 0.2, ROOT, 1.7, z - r - 0.2, z + r + 0.2, Color("c4b394"), WARM_TRIM.lightened(0.1))
	var n := maxi(1, roundi((y1 - 1.7) / 4.4)) if lod == 0 else 1
	for k in n:
		var a := lerpf(1.7, y1, float(k) / n)
		var b_ := lerpf(1.7, y1, float(k + 1) / n)
		for w: Dictionary in room(x - r, x + r, z - r, z + r):
			pic(FLUTED, [P(w, 0, a, 0), P(w, w.len, a, 0), P(w, w.len, b_, 0), P(w, 0, b_, 0)], w.n, false, "shrinesolid", Color(1.04, 1.0, 0.94))
		if lod == 0:
			slab(at + Vector3(0, b_ - 0.16, 0), r + 0.14, 0.3, WARM_TRIM)
	var top := at + Vector3(0, y1 + 0.1, 0)
	pole(top, top + Vector3(0, h, 0), r * 0.92, 0.03, 8 if lod == 0 else 4, WARM_TRIM.lightened(0.05))
	if lod == 0:
		for i in 4:
			var p := top + Vector3([-1, 1, 1, -1][i], 0, [1, 1, -1, -1][i]) * (r - 0.08)
			pole(p, p + Vector3(0, h * 0.42, 0), 0.24, 0.0, 4, WARM_TRIM)
		for k in 2:     # crockets
			var y := h * (0.34 + 0.27 * k)
			var q := r * 0.92 * (1.0 - y / h) + 0.1
			pole(top + Vector3(0, y - 0.12, 0), top + Vector3(0, y + 0.14, 0), q, q * 0.9, 4, WARM_TRIM.darkened(0.12), true)
		bud(top + Vector3(0, h, 0), 0.17, GOLD_L)


## Gold sun with a ring in its middle; it looks to the front and the back.
func gold_sun(at: Vector3, r: float) -> void:
	if lod == 2:
		return
	pole(at - Vector3(0, r * 2.0, 0), at - Vector3(0, r * 0.4, 0), 0.12, 0.10, 4, GOLD_)
	var n := 8 if lod == 0 else 6
	for i in n:
		var a := TAU * i / n
		var b_ := TAU * (i + 1) / n
		var p := Vector3(cos(a), sin(a), 0)
		pole(at + p * r * 0.45, at + Vector3(cos(b_), sin(b_), 0) * r * 0.45, 0.09, 0.09, 4 if lod == 0 else 3, GOLD_L)
		if lod == 0:
			pole(at + p * r * 0.5, at + p * r * (1.15 if i % 2 == 0 else 0.9), 0.11, 0.0, 3, GOLD_L)


## Hawk on its feet at the origin, looking to +z. spread: wings open, else folded. k: its size.
func hawk(k: float, spread: bool) -> void:
	var n := 6 if lod == 0 else 4
	var v := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z) * k
	if lod == 2:
		pole(v.call(0, 0.2, -0.5), v.call(0, 1.7, 0.5), 0.34 * k, 0.2 * k, 3, FEATHER)
	else:
		pole(v.call(0, 0.55, -0.62), v.call(0, 0.95, -0.12), 0.16 * k, 0.40 * k, n, FEATHER)
		pole(v.call(0, 0.95, -0.12), v.call(0, 1.42, 0.26), 0.40 * k, 0.30 * k, n, FEATHER.lightened(0.16))
		pole(v.call(0, 1.42, 0.26), v.call(0, 1.72, 0.50), 0.27 * k, 0.15 * k, n, FEATHER.lightened(0.05), true)
		pole(v.call(0, 1.62, 0.52), v.call(0, 1.46, 0.80), 0.09 * k, 0.0, 3, Color("3e3630"))
		for s: float in [-1.0, 1.0]:
			pole(v.call(0.2 * s, 0.95, 0.0), v.call(0.22 * s, 0.32, 0.08), 0.19 * k, 0.07 * k, 4 if lod == 0 else 3, FEATHER.lightened(0.1))
			if lod == 0:
				pole(v.call(0.22 * s, 0.36, 0.08), v.call(0.22 * s, 0.0, 0.12), 0.05 * k, 0.09 * k, 3, Color("c9a04a"))
		var t := [v.call(-0.62, 0.22, -1.35), v.call(0.62, 0.22, -1.35), v.call(0.5, 0.78, -0.42), v.call(-0.5, 0.78, -0.42)]
		pic(TAIL_ART, t if spread else [v.call(-0.3, 0.0, -1.2), v.call(0.3, 0.0, -1.2), v.call(0.26, 0.78, -0.42), v.call(-0.26, 0.78, -0.42)], Vector3(0, 1, -0.5), true, "relic")
	for s: float in [-1.0, 1.0]:
		if spread:     # the wing bends once: near the body it rises, further out it sweeps back
			var lo := [v.call(0.14 * s, 0.62, 0.05), v.call(1.5 * s, 1.35, -0.05), v.call(3.0 * s, 1.75, -0.3)]
			var hi := [v.call(0.14 * s, 1.75, -0.1), v.call(1.5 * s, 2.55, -0.3), v.call(3.0 * s, 3.05, -0.65)]
			for i in 2:
				var c := part_of(WING_ART, 0.5 - 0.5 * i, 1.0 - 0.5 * i)
				if lod == 2:
					poly("", "plain", [lo[i], lo[i + 1], hi[i + 1], hi[i]], Vector3(0, 0, 1), FEATHER)
					poly("", "plain", [lo[i], lo[i + 1], hi[i + 1], hi[i]], Vector3(0, 0, -1), FEATHER)
				else:
					pic(c, [lo[i + 1], lo[i], hi[i], hi[i + 1]], Vector3(0, 0.2, 1), true, "relic")
		elif lod < 2:
			var p := [v.call(0.12 * s, 0.35, -1.0), v.call(0.42 * s, 0.75, -0.1), v.call(0.30 * s, 1.42, 0.30), v.call(0.10 * s, 1.30, 0.0)]
			poly("", "plain", p, Vector3(s, 0.4, 0), FEATHER.darkened(0.12))
			if lod == 0:
				poly("", "plain", [p[0], v.call(0.34 * s, 0.62, -0.35), v.call(0.18 * s, 1.0, -0.4)], Vector3(s, 0.5, -0.2), FEATHER.darkened(0.3))
