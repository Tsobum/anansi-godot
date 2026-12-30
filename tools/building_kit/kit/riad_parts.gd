class_name RiadParts
extends ChapelParts
## Plastered houses with flat roofs around a court: carved portal, star tiles, lattices, crests, rugs, awnings, palms.
## Most of it is pictures (tools/make_riad_layers.py), because these houses stand in a town by the dozen.

const CARVED := Rect2(0, 0, 128, 160)
const TILED_WINDOW := Rect2(128, 0, 64, 96)
const LATTICED := Rect2(192, 0, 48, 80)
const AMBER := Rect2(240, 0, 48, 80)
const BARRED := Rect2(288, 0, 48, 80)
const COLOURED := Rect2(336, 0, 64, 96)
const BAY := Rect2(400, 0, 112, 112)
const TINY := Rect2(400, 112, 40, 48)
const BLUE_SLIT := Rect2(440, 112, 32, 48)
const GARDEN_ARCH := Rect2(472, 112, 40, 48)
const DADO := Rect2(128, 96, 128, 48)
const BAND := Rect2(256, 96, 128, 24)
const BEAM_ENDS := Rect2(256, 120, 128, 32)
const CREST := Rect2(0, 160, 256, 32)
const WORN_TOP := Rect2(0, 192, 256, 32)
const TEAL_DOOR := Rect2(256, 152, 56, 88)
const LOW_DOOR := Rect2(312, 152, 48, 80)
const POINTED_DOOR := Rect2(360, 160, 56, 88)
const THREE_ARCHES := Rect2(416, 160, 96, 64)
const BARE_CORNER := Rect2(0, 224, 128, 64)
const BARE_FOOT := Rect2(128, 224, 128, 64)
const WASHING_LINE := Rect2(256, 240, 128, 56)
const STRINGS := Rect2(384, 248, 128, 40)
const RUG_PLUM := Rect2(0, 288, 96, 128)
const RUG_WINE := Rect2(96, 288, 64, 96)
const AWNING_SAND := Rect2(160, 288, 96, 64)
const AWNING_PLUM := Rect2(256, 296, 96, 64)
const AWNING_RUST := Rect2(352, 288, 96, 64)
const FROND := Rect2(160, 352, 96, 32)
const GRAINS := Rect2(160, 384, 96, 48)
const SOFA := Rect2(96, 384, 64, 48)
const ORANGES := Rect2(448, 288, 64, 64)
const BLOOMS := Rect2(256, 360, 128, 128)
const STAR_FLOOR := Rect2(384, 352, 128, 128)
const WARES := Rect2(0, 416, 128, 64)
const MAIL := Rect2(128, 432, 48, 64)
const WOOD_RAIL := Rect2(176, 432, 80, 32)
const LATTICE_RAIL := Rect2(176, 464, 80, 32)
const FULL := [TILED_WINDOW, COLOURED, BAY, TINY, LOW_DOOR]     # pictures without see-through parts
const PLASTER_ := Color(1.12, 1.06, 0.95)
const LIME := Color("e6dcc6")
const FLAGS_ := Color(1.05, 0.97, 0.84)
const BLUE_GLAZE := Color("5f94a8")


func r_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "riadsolid" if solid else "riad", col)


func on_r(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.05, solid := false) -> void:
	on_wall(cell, f, u - w / 2.0, u + w / 2.0, y0, y1, d, "riadsolid" if solid or cell in FULL else "riad")


## Picture that lies flat on a floor. turn: by quarter turns.
func lay(cell: Rect2, x0: float, x1: float, z0: float, z1: float, y: float, turned := false) -> void:
	var p := [Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0)]
	if turned:
		p = [p[1], p[2], p[3], p[0]]
	r_(cell, p, Vector3.UP)


## Picture on two crossed boards: plants, a stand. Orange trees, blooms and palms are evergreen: they keep their colour all year.
func crossed(cell: Rect2, at: Vector3, w: float, h: float, turn := 45.0, sheet := "riad", green := false) -> void:
	leaf = 1.0 if green else 0.0
	for k in 2 if lod == 0 else 1:
		var d := polar(O_C, w / 2.0, turn + 90.0 * k)
		pic(cell, [at - d, at + d, at + d + Vector3(0, h, 0), at - d + Vector3(0, h, 0)], d.cross(Vector3.UP), true, sheet)
	leaf = 0.0


## House with a flat roof. sides: which walls get drawn (front, right, back, left); top: CREST or WORN_TOP; band: frieze of tiles under it.
func cube(x0: float, x1: float, z0: float, z1: float, y0: float, h: float, top: Rect2, sides: Array = [0, 1, 2, 3], crest := 0.7, band := false, beams: Array = []) -> Array[Dictionary]:
	var w := room(x0, x1, z0, z1)
	for i: int in sides:
		if lod == 2:
			face("plain", [P(w[i], 0, y0, 0), P(w[i], w[i].len, y0, 0), P(w[i], w[i].len, h + crest * 0.45, 0), P(w[i], 0, h + crest * 0.45, 0)], w[i].n, LIME)
			continue
		wall("plaster", w[i], y0, h, PLASTER_)
		var share := clampf(w[i].len / maxf(crest * 10.5, 4.0), 0.25, 1.0) if top == CREST else 1.0
		r_(part_of(top, 0.0, roundf(share * 16.0) / 16.0), [P(w[i], 0, h - 0.02, 0.02), P(w[i], w[i].len, h - 0.02, 0.02), P(w[i], w[i].len, h + crest, 0.02), P(w[i], 0, h + crest, 0.02)], w[i].n, false, true, Color(1.07, 1.04, 0.99))
		if band:
			on_wall(BAND, w[i], 0, w[i].len, h - 0.42, h, 0.05, "riadsolid")
		if i in beams:
			on_wall(BEAM_ENDS, w[i], 0.15, w[i].len - 0.15, h - 0.85, h - 0.2, 0.07, "riad")
	face("paving" if lod < 2 else "plain", [Vector3(x0, h, z1), Vector3(x1, h, z1), Vector3(x1, h, z0), Vector3(x0, h, z0)], Vector3.UP, Color(1.06, 0.95, 0.78) if lod < 2 else Color("cdb58a"))
	return w


## Garden wall between two points, thin, with a flat top. gate: a picture of an arch in it.
func garden_wall(a: Vector2, b_: Vector2, h0: float, h1: float) -> void:
	if lod == 2:
		return
	var v := (b_ - a).orthogonal().normalized() * 0.11
	for s: float in [-1.0, 1.0]:
		face("plaster", [v3(a + v * s, 0), v3(b_ + v * s, 0), v3(b_ + v * s, h1), v3(a + v * s, h0)], Vector3(v.x, 0, v.y) * s, PLASTER_)
	poly("", "plain", [v3(a + v, h0), v3(b_ + v, h1), v3(b_ - v, h1), v3(a - v, h0)], Vector3.UP, LIME.lightened(0.2))


func gate_post(p: Vector2, h: float) -> void:
	if lod == 2:
		return
	pole(v3(p, 0), v3(p, h), 0.24, 0.24, 4, LIME)
	poly("", "plain", range(4).map(func(i: int) -> Vector3: return polar(p, 0.24, 90.0 * i, h)), Vector3.UP, LIME.lightened(0.2))


func arch_between(a: Vector2, b_: Vector2, h: float) -> void:
	if lod == 2:
		return
	r_(GARDEN_ARCH, [v3(a, 0), v3(b_, 0), v3(b_, h), v3(a, h)], Vector3((b_ - a).orthogonal().x, 0, (b_ - a).orthogonal().y), false, true)


## Carved portal that stands out from the wall, with steps.
func portal(f: Dictionary, u: float, w: float, h: float, steps := true) -> void:
	if lod == 2:
		on_r(CARVED, f, u, w, 0.0, h, 0.03, true)
		return
	on_r(CARVED, f, u, w, 0.22, h, 0.2, true)
	for s: float in [-1.0, 1.0]:
		var e := u + w / 2.0 * s
		poly("", "plain", [P(f, e, 0, 0), P(f, e, 0, 0.2), P(f, e, h, 0.2), P(f, e, h, 0)], f.u * s, LIME.darkened(0.15))
	poly("", "plain", [P(f, u - w / 2, h, 0.2), P(f, u + w / 2, h, 0.2), P(f, u + w / 2, h, 0), P(f, u - w / 2, h, 0)], Vector3.UP, LIME)
	if steps:
		for i in 2 if lod == 0 else 1:
			box("", "plain", f, u - w * 0.42 - 0.14 * i, u + w * 0.42 + 0.14 * i, 0.0, 0.24 - 0.11 * i, 0.0, 0.48 + 0.22 * i, LIME.darkened(0.05 * i))


func court(line: PackedVector2Array) -> void:
	yard(line, 0.05, "paving" if lod < 2 else "plain", FLAGS_ if lod < 2 else Color("cdbb98"), Color("a8987c"))


## Star-shaped basin on a floor of tiles.
func star_fountain(c: Vector2, r: float) -> void:
	lay(STAR_FLOOR, c.x - r * 1.75, c.x + r * 1.75, c.y - r * 1.75, c.y + r * 1.75, 0.08)
	if lod == 2:
		return
	var n := 8 if lod == 0 else 6
	curve(c, r, 0.05, 0.4, 0, 360, n, LIME.darkened(0.06))
	flat_ring(c, 0, r, 0.4, 0, 360, n, LIME.lightened(0.12))
	flat_ring(c, 0, r * 0.8, 0.42, 0, 360, n, Color(0.9, 1.0, 1.05), "water")
	var at := Vector3(c.x, 0.4, c.y)
	pole(at, at + Vector3(0, 0.62, 0), 0.08, 0.36 * r, 5, LIME, false)
	flat_ring(c, 0, 0.34 * r, 1.0, 0, 360, 5, Color(0.9, 1.0, 1.05), "water")
	if lod == 0:
		for k in 2:
			var d := polar(O_C, 0.13, 90.0 * k + 45.0)
			b(part_of(FALLS, 0.0, 0.5), [at + Vector3(0, 0.6, 0) - d, at + Vector3(0, 0.6, 0) + d, at + Vector3(0, 1.1, 0) + d * 0.3, at + Vector3(0, 1.1, 0) - d * 0.3], d.cross(Vector3.UP), true)


func palm(at: Vector3, h: float, reach := 1.05, glazed := true) -> void:
	pole(at, at + Vector3(0, 0.5, 0), 0.24, 0.32, 5 if lod == 0 else 4, BLUE_GLAZE if glazed else TERRA)
	var top := at + Vector3(0.12, h, 0.05)
	pole(at + Vector3(0, 0.4, 0), top, 0.1, 0.07, 3, LOG)
	for i in 6 if lod == 0 else 4 if lod == 1 else 3:
		var a := 60.0 * i if lod == 0 else 90.0 * i if lod == 1 else 120.0 * i
		var d := polar(O_C, 1.0, a)
		var s := d.cross(Vector3.UP) * 0.3
		r_(FROND, [top + s, top + s + d * reach - Vector3(0, 0.42, 0), top - s + d * reach - Vector3(0, 0.42, 0), top - s], Vector3.UP, false, lod < 2)


func jug(at: Vector3, h: float, col := TERRA) -> void:
	if lod > 0:
		return
	pole(at, at + Vector3(0, h * 0.55, 0), h * 0.18, h * 0.34, 4, col.darkened(0.06))
	pole(at + Vector3(0, h * 0.55, 0), at + Vector3(0, h, 0), h * 0.34, h * 0.15, 4, col.lightened(0.05))


## Cloth on two poles against a wall.
func awning_at(cell: Rect2, f: Dictionary, u0: float, u1: float, y1: float, y0: float, out: float, foot := 0.0) -> void:
	r_(cell, [P(f, u0, y0, out), P(f, u1, y0, out), P(f, u1, y1, 0.04), P(f, u0, y1, 0.04)], f.n + Vector3.UP * 2.0, false, lod < 2)
	if lod == 0:
		for u: float in [u0 + 0.06, u1 - 0.06]:
			pole(P(f, u, foot, out - 0.08), P(f, u, y0 + 0.12, out - 0.08), 0.06, 0.05, 3, LOG_D)


## Roof of laths on posts, with blooms on top; x0..x1, z0..z1, posts only where wanted.
func arbour(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, posts_: Array, blooms := true) -> void:
	for p: Vector2 in posts_:
		pole(v3(p, y0), v3(p, y1), 0.08, 0.08, 3, LOG_D)
	if lod == 0:
		for i in 4:
			var x := lerpf(x0, x1, i / 3.0)
			pole(Vector3(x, y1 + 0.04, z0 - 0.12), Vector3(x, y1 + 0.04, z1 + 0.12), 0.05, 0.05, 3, LOG)
	if blooms:
		r_(BLOOMS, [Vector3(x0, y1 + 0.12, z1), Vector3(x1, y1 + 0.12, z1), Vector3(x1, y1 + 0.2, z0), Vector3(x0, y1 + 0.2, z0)], Vector3.UP, false, lod < 2)


func small_lamp(f: Dictionary, u: float, y: float) -> void:
	if lod == 0:
		var at := P(f, u, y, 0.18)
		pole(at, at + Vector3(0, 0.3, 0), 0.08, 0.12, 3, FIRE)
		pole(at + Vector3(0, 0.3, 0), at + Vector3(0, 0.5, 0), 0.16, 0.0, 3, IRON.darkened(0.35))


## Garden bench of wood, facing +Z of its own.
func seat() -> void:
	face("wood", [Vector3(-0.55, 0.36, 0.2), Vector3(0.55, 0.36, 0.2), Vector3(0.55, 0.36, -0.16), Vector3(-0.55, 0.36, -0.16)], Vector3.UP, Color(1.15, 1.0, 0.86))
	poly("", "plain", [Vector3(-0.55, 0.05, 0.2), Vector3(0.55, 0.05, 0.2), Vector3(0.55, 0.36, 0.2), Vector3(-0.55, 0.36, 0.2)], Vector3(0, 0, 1), LOG_D)
	r_(WOOD_RAIL, [Vector3(-0.55, 0.05, -0.18), Vector3(0.55, 0.05, -0.18), Vector3(0.55, 0.85, -0.22), Vector3(-0.55, 0.85, -0.22)], Vector3(0, 0, 1), false, true)
