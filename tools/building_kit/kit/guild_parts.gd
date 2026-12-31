class_name GuildParts
extends ThiefParts
## The thieves' guild: tall roofs whose gables lean forward, storeys between old beams, pointed and boarded windows, a round bastion with
## its tower, ivy. No ground of its own (`free`). Pictures: tools/make_guild_layers.py (layer 45).

const DARK_TILES := Rect2(0, 0, 160, 128)
const RED_TILES := Rect2(160, 0, 160, 128)
const ST_PLAIN := Rect2(320, 0, 128, 96)
const ST_BOARD := Rect2(320, 96, 128, 96)
const ST_LATTICE := Rect2(320, 192, 128, 96)
const ST_GOTHIC := Rect2(320, 288, 128, 96)
const TALL_GABLE := Rect2(0, 128, 160, 192)
const BOARD_GABLE := Rect2(160, 128, 160, 112)
const POST_GABLE := Rect2(160, 240, 160, 112)
const PANE_2 := Rect2(448, 0, 64, 64)
const ARCH_GLASS := Rect2(448, 64, 64, 72)
const ARCH_BOARDS := Rect2(448, 136, 64, 72)
const ARCH_BARS := Rect2(448, 208, 64, 72)
const TRACERY := Rect2(448, 288, 64, 96)
const THREE_LIGHTS := Rect2(0, 320, 128, 96)
const POINTED := Rect2(128, 352, 64, 96)
const BARRED_PORTAL := Rect2(192, 352, 112, 120)
const IVY_ := Rect2(304, 384, 80, 128)
const HATCH_ := Rect2(384, 384, 64, 64)
const TORN := Rect2(384, 448, 32, 64)
const SLIM_BOARDS := Rect2(416, 448, 32, 64)
const TURNED := Rect2(0, 416, 128, 40)
const BRACKET_BEAM := Rect2(0, 456, 128, 32)
const TILE_EDGE := Rect2(0, 488, 128, 24)
const PANEL_ := Rect2(128, 448, 64, 64)
const NAILED_DOOR := Rect2(448, 384, 64, 112)
const LOW_BAND := Rect2(192, 472, 112, 40)
const DARK_F := Color("4e4342")
const RED_G := Color("8f543f")
const BEAM_C := Color("7c543c")
const SILL := {ST_BOARD: 0.655, ST_LATTICE: 0.60, ST_GOTHIC: 0.72}
const PALE_STONE := Color(1.08, 1.06, 1.02)
const WARM := Color(0.98, 0.94, 0.85)
const WARM_F := Color("cdc2a4")
const CONE_F := Color("b0603e")
const FRAME_F := Color("b8a284")      # plaster and beams from far away

var sheet_ := "guild"      # where storeys, gables, dormers and roofs take their pictures from


## Four corners of rubble whose stones keep their size.
func small_stones(p: Array, out: Vector3) -> void:
	if lod == 2:
		poly("", "plain", p, out, STONE_J)
		return
	var w: float = p[0].distance_to(p[1])
	var h: float = p[0].distance_to(p[3])
	var n := maxi(1, roundi(w / 7.5))
	var m := maxi(1, roundi(h / 5.0))
	var c := Rect2(FIELD_STONES.position, FIELD_STONES.size * Vector2(minf(1.0, w / n / 7.5), minf(1.0, h / m / 5.0)))
	c.position.x += (FIELD_STONES.size.x - c.size.x) * fposmod(p[0].x * 0.37 + p[0].z * 0.23, 1.0)
	for i in n:
		for j in m:
			var at := func(u: float, v: float) -> Vector3: return p[0].lerp(p[1], u / n).lerp(p[3].lerp(p[2], u / n), v / m)
			pic(c, [at.call(i, j), at.call(i + 1, j), at.call(i + 1, j + 1), at.call(i, j + 1)], out, false, "millsolid", PALE_STONE)


func rough(f: Dictionary, y0: float, y1: float) -> void:
	if y0 < 0.5:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, y0, 0), P(f, 0, y0, 0)], f.n, STONE_J)
	small_stones([P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n)


func stack(x: float, z: float, y0: float, y1: float, r := 0.5) -> void:
	for f in room(x - r, x + r, z - r, z + r):
		small_stones([P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n)
	if lod < 2:
		block("plain", x - r - 0.16, x + r + 0.16, y1 - 0.45, y1, z - r - 0.16, z + r + 0.16, LIME_T.darkened(0.12), Color("4a4442"))


func u_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "guildsolid" if solid else "guild", col)


## Picture on a wall by its middle, its foot and its width; as tall as the picture asks unless `h` is given.
func on_u(cell: Rect2, f: Dictionary, u: float, y: float, w: float, d := 0.06, h := 0.0) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + (h if h > 0.0 else w * cell.size.y / cell.size.x), d, "guild")


## Timber storey on some of the walls of a room.
func storeys(f: Array[Dictionary], y0: float, y1: float, cell: Rect2, on: Array = [0, 1, 2, 3]) -> void:
	for i: int in on:
		var w := f[i]
		if lod == 2:
			poly("", "plain", [P(w, 0, y0, 0), P(w, w.len, y0, 0), P(w, w.len, y1, 0), P(w, 0, y1, 0)], w.n, FRAME_F)
			continue
		var n := maxf(0.5, roundf(w.len / (y1 - y0) * cell.size.y / cell.size.x * 2.0) / 2.0)
		var u := 0.0
		while u < n - 0.01:
			var e := minf(1.0, n - u)
			pic(part_of(cell, 0.0, e), [P(w, w.len * u / n, y0, 0), P(w, w.len * (u + e) / n, y0, 0), P(w, w.len * (u + e) / n, y1, 0), P(w, w.len * u / n, y1, 0)], w.n, false, sheet_ + "solid")
			u += 1.0
		if lod == 0 and SILL.has(cell):      # sills throw a small shadow under every window
			var y := lerpf(y1, y0, SILL[cell])
			for k in int(n * 2.0):
				var m: float = w.len * (k + 0.5) / (n * 2.0)
				var h: float = w.len / n * 0.13
				timber(P(w, m - h, y, 0.06), P(w, m + h, y, 0.06), 0.2)


## Roof along z with a bent slope; towards its ridge it reaches further out, so that its gables lean forward. ends: where it has boards.
func prow(line: Array, mid: float, a0: float, a1: float, reach: float, cell: Rect2, far: Color, ends: Array = [-1.0, 1.0], w := 0.45, unit := 5.0) -> void:
	if lod == 2 and line.size() > 3:
		line = [line[0], line[line.size() / 2], line[-1]]
	var foot: Vector2 = line[0]
	var top: Vector2 = line[-1]
	var at := func(q: Vector2, s: float, e: float) -> Vector3:
		var k := (q.y - foot.y) / (top.y - foot.y)
		return Vector3(mid + q.x * s, q.y, (a0 - (reach * k if -1.0 in ends else 0.0)) if e < 0.0 else (a1 + (reach * k if 1.0 in ends else 0.0)))
	for s: float in [-1.0, 1.0]:
		for k in line.size() - 1:
			var lo: Vector2 = line[k]
			var hi: Vector2 = line[k + 1]
			var out := Vector3((hi.y - lo.y) * s, lo.x - hi.x, 0).normalized()
			var p := [at.call(lo, s, 1.0), at.call(lo, s, -1.0), at.call(hi, s, -1.0), at.call(hi, s, 1.0)]
			laid(cell, sheet_ + "solid", p if s > 0.0 else [p[1], p[0], p[3], p[2]], out, unit, Color.WHITE, far)
			if lod == 2:
				continue
			var d := Vector3(0, -0.22, 0)
			var l: float = absf(p[0].z - p[1].z)
			var cuts := [0.0, 1.0]
			if lod == 0 and l > 4.0:      # the strip under each overhang by itself: the bake looks for what shows, and may miss it in a long face
				cuts = [0.0, 1.6 / l, 1.0 - 1.6 / l, 1.0]
			for j in cuts.size() - 1:
				var g: float = cuts[j]
				var h_: float = cuts[j + 1]
				poly("", "plain", [p[0].lerp(p[1], g) + d, p[0].lerp(p[1], h_) + d, p[3].lerp(p[2], h_) + d, p[3].lerp(p[2], g) + d], -out, BEAM_C.darkened(0.4))
			if lod > 0:
				continue
			if k == 0:
				poly("", "plain", [p[0], p[1], p[1] + d, p[0] + d], Vector3(s, 0, 0), far.darkened(0.2))
			for e: float in ends:
				var o := Vector3(0, -0.12, 0.05 * e)
				timber(at.call(lo, s, e) + o, at.call(hi, s, e) + o, w)
	if lod == 0:
		var h := Vector3(0, 0.08, 0)
		timber(at.call(top, 1.0, -1.0) + h - Vector3(0, 0, 0.35 if -1.0 in ends else 0.0), at.call(top, 1.0, 1.0) + h + Vector3(0, 0, 0.35 if 1.0 in ends else 0.0), w * 1.15, w > 0.5)


## Head of a gable: tracery between the boards. f: the wall below, d: how far before it.
func tracery(f: Dictionary, line: Array, y: float, d: float) -> void:
	if lod == 2:
		return
	var top: float = line[-1].y - 0.3
	var w := 0.0
	for k in line.size() - 1:
		if line[k].y <= y and line[k + 1].y >= y:
			w = lerpf(line[k].x, line[k + 1].x, (y - line[k].y) / (line[k + 1].y - line[k].y)) - 0.1
	on_wall(TRACERY, f, f.len / 2 - w, f.len / 2 + w, y, top, d, "guild", true)


## Roof with four slopes over x0..x1, z0..z1 with its ridge along z; `cut`: how far the ridge stays inside at both ends.
func hip_tiles(x0: float, x1: float, z0: float, z1: float, y: float, top: float, cut: float, cell: Rect2, far: Color) -> void:
	var m := (x0 + x1) / 2
	var a := Vector3(m, top, z1 - cut)
	var b_ := Vector3(m, top, z0 + cut)
	var c := [Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0)]
	for v: Array in [[c[0], c[1], a, a, Vector3(0, 1, 1)], [c[1], c[2], b_, a, Vector3(1, 1, 0)], [c[2], c[3], b_, b_, Vector3(0, 1, -1)], [c[3], c[0], a, b_, Vector3(-1, 1, 0)]]:
		if lod == 2:
			poly("", "plain", v.slice(0, 4), v[4], far)
			continue
		var n := 3 if lod == 0 else 1
		for i in n:      # rows, so that shingles keep their size where the slope grows narrower
			var p: Vector3 = v[0].lerp(v[3], float(i) / n)
			var q: Vector3 = v[1].lerp(v[2], float(i) / n)
			var r: Vector3 = v[1].lerp(v[2], float(i + 1) / n)
			var s: Vector3 = v[0].lerp(v[3], float(i + 1) / n)
			if r.distance_to(s) < 0.05:
				var g := Rect2((cell.position + Vector2.ONE) / 512.0, (cell.size - Vector2(2, 2)) / 512.0)
				poly("", sheet_ + "solid", [p, q, r], v[4], Color.WHITE, [Vector2(g.position.x, g.end.y), g.end, Vector2(g.get_center().x, g.position.y)])
			else:
				laid(cell, sheet_ + "solid", [p, q, r, s], v[4], 5.0, Color.WHITE, far)
	if lod == 0:
		for i in 4:
			var d := Vector3(0, -0.25, 0)
			poly("", "plain", [c[i], c[(i + 1) % 4], c[(i + 1) % 4] + d, c[i] + d], c[i] + c[(i + 1) % 4] - a - b_, far.darkened(0.25))
			pole(c[i], a if i < 2 else b_, 0.13, 0.13, 3, far.lightened(0.12))
		pole(a, b_, 0.17, 0.17, 3, far.lightened(0.12))
		poly("", "plain", c.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.25, 0)), Vector3.DOWN, BEAM_C.darkened(0.4))


## Picture on a round wall, in the direction `deg` (0 = right, 90 = front).
func on_round(cell: Rect2, c: Vector2, r: float, deg: float, y: float, w: float, h := 0.0, sheet := "guild") -> void:
	if lod == 2:
		return
	var m := polar(c, r, deg)
	var t := Vector3(sin(deg_to_rad(deg)), 0, -cos(deg_to_rad(deg))) * w / 2
	var up := Vector3(0, y + (h if h > 0.0 else w * cell.size.y / cell.size.x), 0)
	pic(cell, [m - t + Vector3(0, y, 0), m + t + Vector3(0, y, 0), m + t + up, m - t + up], polar(O_C, 1.0, deg), false, sheet)


## Round wall of warm cut stone whose blocks keep their size.
func round_wall(c: Vector2, r: float, y0: float, y1: float, n: int) -> void:
	for i in n:
		var a := 360.0 * i / n + 22.5
		var z := 360.0 * (i + 1) / n + 22.5
		var out := polar(O_C, 1.0, (a + z) / 2)
		var q := func(y: float, e: float) -> Array: return [polar(c, r, z, y), polar(c, r, a, y), polar(c, r, a, e), polar(c, r, z, e)]
		if y0 <= 0.0 or lod == 2:
			poly("", "plain", q.call(ROOT if y0 <= 0.0 else y0, y1 if lod == 2 else 0.0), out, WARM_F)
		if lod == 2:
			continue
		var k := minf(1.0, polar(c, r, a).distance_to(polar(c, r, z)) / 7.5)
		var u := fposmod(i * k, maxf(0.001, 1.0 - k))
		var m := maxi(1, roundi((y1 - y0) / 5.0))
		for j in m:
			c_(part_of(LIMESTONE, u, u + k), q.call(lerpf(y0, y1, float(j) / m), lerpf(y0, y1, float(j + 1) / m)), out, true, false, WARM)


## Pointed roof of small tiles that flares at its foot, with a leaden tip.
func tiled_cone(c: Vector2, r: float, y: float, h: float, n: int, tiles := RED_TILES, tint := Color(1.12, 0.98, 0.88), far := CONE_F) -> void:
	n = sides(n, 6, 5)
	var rows := [[r, y], [r * 0.70, y + h * 0.24], [r * 0.38, y + h * 0.56], [r * 0.14, y + h * 0.82]] if lod == 0 else [[r, y], [r * 0.08, y + h * 0.9]]
	for j in rows.size() - 1:
		var lo: Array = rows[j]
		var hi: Array = rows[j + 1]
		for i in n:
			var a := 360.0 * i / n + 22.5
			var z := 360.0 * (i + 1) / n + 22.5
			var p := [polar(c, lo[0], z, lo[1]), polar(c, lo[0], a, lo[1]), polar(c, hi[0], a, hi[1]), polar(c, hi[0], z, hi[1])]
			var out := polar(O_C, 1.0, (a + z) / 2, 0.4)
			if lod == 2:
				poly("", "plain", p, out, far)
				continue
			var k := Vector2(clampf(p[0].distance_to(p[1]) / 5.0, 0.1, 1.0), clampf(p[0].distance_to(p[3]) / 4.0, 0.2, 1.0))
			var g := Rect2(tiles.position + Vector2((i * 37) % 60 if k.x < 0.6 else 0, 0), tiles.size * k)
			var s := 0.5 - 0.5 * float(hi[0]) / float(lo[0])      # narrower above, but tiles stay upright
			var e := g.end / 512.0
			var b_ := g.position / 512.0
			poly("", sheet_ + "solid", p, out, tint, [Vector2(b_.x, e.y), e, Vector2(lerpf(e.x, b_.x, s), b_.y), Vector2(lerpf(b_.x, e.x, s), b_.y)])
	if lod == 0:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(c, r, 360.0 * i / n + 22.5, y)), Vector3.DOWN, BEAM_C.darkened(0.4))
		pole(Vector3(c.x, y + h * 0.79, c.y), Vector3(c.x, y + h, c.y), r * 0.18, r * 0.05, 6, Color("80848a"))
		pole(Vector3(c.x, y + h * 0.98, c.y), Vector3(c.x, y + h * 1.04, c.y), 0.16, 0.16, 5, Color("80848a"), true)
	if lod < 2:
		pole(Vector3(c.x, y + h * 0.97, c.y), Vector3(c.x, y + h * 1.22, c.y), 0.1, 0.0, 3, Color("6d7178"))


## Round body of cut stone with a battlement on corbels. n: its sides.
func bastion(c: Vector2, r: float, y: float, n: int) -> void:
	n = sides(n, 8)
	round_wall(c, r, 0.0, y, n)
	round_crown(c, r, y, n)
	_corbels(c, r, y, n, r + 0.4)


func _corbels(c: Vector2, r: float, y: float, n: int, o: float) -> void:
	if lod > 0:
		return
	for i in n:
		var a := 360.0 * i / n + 22.5
		var z := 360.0 * (i + 1) / n + 22.5
		pic(part_of(CORBEL_TABLE, 0.2 * (i % 5), 0.2 * (i % 5) + 0.2), [polar(c, r + 0.05, z, y - 0.85), polar(c, r + 0.05, a, y - 0.85), polar(c, o + 0.05, a, y), polar(c, o + 0.05, z, y)], polar(O_C, 1.0, (a + z) / 2, -0.4), false, "keepsolid", WARM)


## Slim round tower with a ring half-way.
func ringed_tower(c: Vector2, r: float, y0: float, ring: float, y1: float, n: int) -> void:
	n = sides(n, 6, 5)
	round_wall(c, r, y0, y1, n)
	if lod == 0:
		_corbels(c, r, ring, n, r + 0.28)
		hoop(c, r + 0.28, ring, r + 0.28, ring + 0.7, n, Rect2(), 1, true, LIME_T, 22.5, 382.5)
		hoop(c, r + 0.28, ring + 0.7, r, ring + 0.72, n, Rect2(), 1, true, LIME_T.lightened(0.2), 22.5, 382.5)


## Pier of rough stone at a corner, with a sloping head; `f`: the wall it leans on.
func rough_pier(f: Dictionary, u: float, y: float, w := 1.4, out := 1.0) -> void:
	if lod == 2:
		return
	var a := u - w / 2
	var e := u + w / 2
	var c := [[P(f, a, 0, out), P(f, e, 0, out), f.n], [P(f, e, 0, out), P(f, e, 0, 0), f.u], [P(f, a, 0, 0), P(f, a, 0, out), -f.u]]
	for v: Array in c:
		var h := Vector3(0, y - 0.7, 0)
		small_stones([v[0], v[1], v[1] + h, v[0] + h], v[2])
		poly("", "plain", [v[0] + Vector3(0, ROOT, 0), v[1] + Vector3(0, ROOT, 0), v[1], v[0]], v[2], STONE_J)
	poly("", "plain", [P(f, a - 0.08, y - 0.75, out + 0.12), P(f, e + 0.08, y - 0.75, out + 0.12), P(f, e, y, 0.05), P(f, a, y, 0.05)], f.n + Vector3.UP, Color("7d7672"))
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			var q := a - 0.02 if s < 0.0 else e + 0.02
			poly("", "plain", [P(f, q, y - 0.72, out), P(f, q, y - 0.72, 0), P(f, q, y, 0.05)], f.u * s, Color("8f8a80"))


## Rough chimney up a gable, wider at its foot.
func gable_stack(f: Dictionary, u: float, foot: float, y1: float, w := 1.0) -> void:
	for q: Array in [[0.0, foot, w * 1.5, 1.05], [foot, y1, w, 0.75]]:
		var l: float = u - q[2] / 2.0
		var r: float = u + q[2] / 2.0
		for v: Array in [[P(f, l, 0, q[3]), P(f, r, 0, q[3]), f.n], [P(f, r, 0, q[3]), P(f, r, 0, 0), f.u], [P(f, l, 0, 0), P(f, l, 0, q[3]), -f.u]]:
			var lo := Vector3(0, q[0] if q[0] > 0.0 or lod < 2 else ROOT, 0)
			var hi := Vector3(0, q[1], 0)
			if lod == 2:
				poly("", "plain", [v[0] + lo, v[1] + lo, v[1] + hi, v[0] + hi], v[2], STONE_J)
				continue
			small_stones([v[0] + lo, v[1] + lo, v[1] + hi, v[0] + hi], v[2])
			if q[0] == 0.0:
				poly("", "plain", [v[0] + Vector3(0, ROOT, 0), v[1] + Vector3(0, ROOT, 0), v[1], v[0]], v[2], STONE_J)
		if lod < 2 and q[0] == 0.0:
			poly("", "plain", [P(f, l, foot, 1.05), P(f, r, foot, 1.05), P(f, r, foot + 0.02, 0), P(f, l, foot + 0.02, 0)], Vector3.UP, Color("b4afa3"))
	var o := P(f, u, 0, 0.38)
	block("plain", o.x - w * 0.62, o.x + w * 0.62, y1 - 0.3, y1 + 0.1, o.z - 0.55, o.z + 0.55, Color("a5a094"), Color("4a4442"))


## Ivy on a wall.
func creeper(f: Dictionary, u: float, y: float, w: float, d := 0.10, h := 0.0) -> void:
	if lod == 0:
		on_u(IVY_, f, u, y, w, d, h)


## Small roof of tiles on two brackets, against a wall.
func hood(f: Dictionary, u0: float, u1: float, y: float, out: float, drop: float, cell := DARK_TILES, far := DARK_F) -> void:
	if lod == 2:
		return
	var p := [P(f, u0, y - drop, out), P(f, u1, y - drop, out), P(f, u1 - 0.1, y, 0.0), P(f, u0 + 0.1, y, 0.0)]
	var up: Vector3 = f.n * drop + Vector3.UP * out
	var k := clampf((u1 - u0) / 5.0, 0.2, 1.0)
	pic(Rect2(cell.position, cell.size * Vector2(k, clampf(Vector2(drop, out).length() / 4.0, 0.15, 1.0))), p, up, false, sheet_ + "solid")
	if lod > 0:
		return
	var d := Vector3(0, -0.16, 0)
	poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), -up, BEAM_C.darkened(0.4))
	poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], f.n, far.darkened(0.2))
	for u: float in [u0 + 0.3, u1 - 0.3]:
		pole(P(f, u, y - drop - 0.9, 0.0), P(f, u, y - drop + 0.05, out * 0.8), 0.1, 0.1, 3, BEAM_C)


## Beam with brackets where a storey stands out over the wall below. hide: drop of the picture.
func brackets(f: Array[Dictionary], y: float, on: Array = [0, 1, 2, 3], out := 0.4) -> void:
	if lod == 2:
		return
	for i: int in on:
		var w := f[i]
		var n := maxi(1, roundi(w.len / 4.6))
		for k in n:
			u_(BRACKET_BEAM, [P(w, w.len * k / n, y - 0.85, 0.05), P(w, w.len * (k + 1) / n, y - 0.85, 0.05), P(w, w.len * (k + 1) / n, y + 0.25, 0.05), P(w, w.len * k / n, y + 0.25, 0.05)], w.n)
		if lod == 0:
			poly("", "plain", [P(w, 0, y, 0), P(w, w.len, y, 0), P(w, w.len, y, -out), P(w, 0, y, -out)], Vector3.DOWN, BEAM_C.darkened(0.45))


## Shed roof on posts against a wall.
func lean_shed(f: Dictionary, u0: float, u1: float, y: float, out: float, drop: float, tiles := RED_TILES, far := RED_G) -> void:
	hood(f, u0, u1, y, out, drop, tiles, far)
	if lod == 2:
		poly("", "plain", [P(f, u0, y - drop, out), P(f, u1, y - drop, out), P(f, u1, y, 0.0), P(f, u0, y, 0.0)], f.n + Vector3.UP, far)
		return
	for u: float in [u0 + 0.2, (u0 + u1) / 2, u1 - 0.2]:
		timber(P(f, u, -3.0, out - 0.25), P(f, u, y - drop, out - 0.25), 0.26)
	if lod == 0:
		timber(P(f, u0, y - drop - 0.12, out - 0.25), P(f, u1, y - drop - 0.12, out - 0.25), 0.28)


## Low roof all round between two storeys.
func skirt(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, out: float, cell: Rect2, far: Color) -> void:
	var a := [Vector3(x0 - out, y0, z1 + out), Vector3(x1 + out, y0, z1 + out), Vector3(x1 + out, y0, z0 - out), Vector3(x0 - out, y0, z0 - out)]
	var b_ := [Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3(x0, y1, z0)]
	var o := [Vector3(0, 1, 1), Vector3(1, 1, 0), Vector3(0, 1, -1), Vector3(-1, 1, 0)]
	for i in 4:
		var j := (i + 1) % 4
		laid(Rect2(cell.position + Vector2(0, cell.size.y * 0.6), cell.size * Vector2(1, 0.4)), sheet_ + "solid", [a[i], a[j], b_[j], b_[i]], o[i], 5.0, Color.WHITE, far)
		if lod == 0:
			poly("", "plain", [a[i], a[j], b_[j] - Vector3(0, y1 - y0, 0), b_[i] - Vector3(0, y1 - y0, 0)], Vector3.DOWN, BEAM_C.darkened(0.4))


## Lamp that hangs from an iron arm, on a stone pier an iron urn.
func urn_pier(x: float, z: float, y: float, r := 0.5) -> void:
	if lod == 2:
		return
	block("plain", x - r, x + r, -3.0, y, z - r, z + r, LIME_T.darkened(0.08), LIME_T.lightened(0.2))
	if lod == 0:
		pole(Vector3(x, y, z), Vector3(x, y + 0.35, z), r * 0.4, r * 0.75, 6, IRON.darkened(0.25))
		pole(Vector3(x, y + 0.35, z), Vector3(x, y + 0.6, z), r * 0.75, r * 0.5, 6, IRON.darkened(0.15))
		pole(Vector3(x, y + 0.6, z), Vector3(x, y + 1.05, z), r * 0.5, 0.0, 6, IRON.darkened(0.3))


## Turned or plain railing between two points, seen from both sides.
func rail_u(a: Vector3, b_: Vector3, h := 1.1) -> void:
	if lod == 2:
		return
	var n := maxi(1, roundi(a.distance_to(b_) / 3.6))
	for i in n:
		var p := a.lerp(b_, float(i) / n)
		var q := a.lerp(b_, float(i + 1) / n)
		u_(TURNED, [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), false, true)


## Dormer whose face looks to local +z. cell: its window.
func guild_dormer(w: float, y0: float, y1: float, top: float, back: float, cell: Rect2, tiles: Rect2, far: Color, point := 0.0) -> void:
	if lod == 2:
		return
	var r := room(-w / 2, w / 2, -back, 0.0)
	poly("", "plain", [P(r[0], 0, y0, 0), P(r[0], w, y0, 0), P(r[0], w, y1, 0), P(r[0], w / 2, top, 0), P(r[0], 0, y1, 0)], r[0].n, Color("d6c5a0"))
	on_wall(cell, r[0], w * 0.07, w * 0.93, y0 + 0.05, y1 + 0.05, 0.05, sheet_)
	for i: int in [1, 3]:
		poly("", "plain", [P(r[i], 0, y0, 0), P(r[i], back, y0, 0), P(r[i], back, y1, 0), P(r[i], 0, y1, 0)], r[i].n, Color("c9b794"))
	prow([Vector2(w / 2 + 0.35, y1 - 0.35), Vector2(0, top + 0.1)], 0.0, -back - 0.8, 0.35, 0.0, tiles, far, [1.0], 0.24)
	if point > 0.0 and lod == 0:
		spike(Vector3(0, top + 0.1, 0.3), point)


## Gable with everything that belongs to it: picture under the roof, the roof itself, a beam at its foot. The wall f looks to local +z at z1.
func cross_gable(half_: float, z0: float, z1: float, y: float, line: Array, cell: Rect2, tiles: Rect2, far: Color, reach := 0.4, w := 0.36, over := 0.55) -> void:
	var r := room(-half_, half_, z0, z1)
	under_bow(cell, sheet_ + "solid", r[0], line, y, 0.25, Color.WHITE, FRAME_F)
	prow(line, 0.0, z0, z1 + over, reach, tiles, far, [1.0], w)
	if lod == 0:
		timber(P(r[0], -0.1, y, 0.08), P(r[0], r[0].len + 0.1, y, 0.08), 0.32)


## Mossy stones, old boards and grass at the foot of a wall.
func litter(x: float, z: float) -> void:
	if lod > 0:
		return
	timber(Vector3(x - 0.7, 0.05, z), Vector3(x + 0.8, 0.05, z + 0.35), 0.2)
	timber(Vector3(x - 0.2, 0.07, z + 0.6), Vector3(x + 0.9, 0.07, z + 0.2), 0.2)
