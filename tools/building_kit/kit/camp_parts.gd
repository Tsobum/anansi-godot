class_name CampParts
extends ArmoryParts
## Forester's camps: tents, log cabins and moss huts between trees that are taller in each tier. Drawn on a plot of 16 x 16 and then
## made half as big (`shrink`), because a camp stands on one tile. Trees and moss follow the seasons. Pictures: tools/make_camp_layers.py.

const SPRUCE := Rect2(0, 416, 96, 96)
const LOG_SIDE := Rect2(96, 416, 96, 64)
const MOSS_ROOF := Rect2(192, 416, 128, 64)
const STRIPED_SAIL := Rect2(320, 416, 64, 64)
const LOG_CROSS := Rect2(384, 416, 32, 64)
const RING_STONES := Rect2(416, 416, 96, 96)
const POLE_FENCE := Rect2(96, 480, 96, 32)
const FERN := Rect2(128, 128, 128, 96)      # of the magic woods, on their layer
const ROCK_ := Color("8b8a84")
const CUT_WOOD := Color("dcb47c")
const BARK_ := Color("7d5a40")
const OAK_BARK: Array[Color] = [Color("8f6a4a"), Color("7a5a40"), Color("9a7452"), Color("5a463a")]


## Spruce: skirts of boughs over each other. h: height, r: half its width.
func spruce(at: Vector3, h: float, r: float) -> void:
	pole(at - Vector3(0, 1.6, 0), at + Vector3(0, h * 0.34, 0), r * 0.15, r * 0.11, [5, 4, 3][lod], BARK_)
	var n := [7, 5, 4][lod] as int
	var rows := [5, 3, 2][lod] as int
	var foot := h * 0.17
	leaf = 2.0
	for k in rows:
		var low := foot + (h - foot) * k / (rows + 0.35)
		var high := minf(h, low + (h - foot) * [0.40, 0.56, 0.74][lod])
		var w := r * (1.0 - 0.82 * k / rows)
		if k == rows - 1:
			high = h
		for i in n:
			var spot := func(j: int) -> Vector3:
				var q := (j % n) as int
				var out := w * (0.90 + 0.10 * float((q * 3 + k) % 3) / 2.0)
				return at + Vector3(0, low + 0.22 * w * float((q * 2 + k) % 3 - 1) * 0.5, 0) + polar(O_C, out, 360.0 * (j + 0.5 * (k % 2)) / n)
			var a: Vector3 = spot.call(i)
			var b_: Vector3 = spot.call(i + 1)
			var tip := at + Vector3(0, high, 0)
			var o := polar(O_C, 1.0, 360.0 * (i + 0.5 + 0.5 * (k % 2)) / n, 0.55)
			var c := _side_light(o.z).darkened(0.05 * (i % 2))
			if lod == 2:
				poly("", "plain", [b_, a, tip], o, Color("557650") * c)
			else:
				var u := Rect2((SPRUCE.position + Vector2.ONE) / 512.0, (SPRUCE.size - Vector2(2, 2)) / 512.0)
				poly("", "keep", [b_, a, tip], o, c, [Vector2(u.position.x, u.end.y), u.end, Vector2(u.get_center().x, u.position.y)])
	leaf = 0.0


func _side_light(z: float) -> Color:
	return Color.WHITE.lerp(Color(0.78, 0.82, 0.86), smoothstep(0.35, -0.9, z))


## Broad tree with a bent trunk and three crowns. h: where its crowns sit, r: size of the largest one.
func leafy_tree(at: Vector3, h: float, r: float) -> void:
	var bend := Vector3(r * 0.16, 0, -r * 0.1)
	var line := [at - Vector3(0, 1.6, 0), at + Vector3(0, h * 0.28, 0) + bend, at + Vector3(0, h * 0.8, 0)]
	var t := r * 0.24
	if lod == 2:
		wood_().wood([line[0], line[2]], [t * 1.3, t * 0.7], 3, OAK_BARK)
		ball(at + Vector3(0, h, 0), r * 1.25)
		return
	wood_().wood(line, [t * 1.7, t * 1.05, t * 0.6], 6 if lod == 0 else 4, OAK_BARK, 0.2)
	var room_ := 7.95 - 1.45 * r
	var parts := [[Vector3(0, r * 0.42, 0), 1.0, 0.86], [Vector3(0.85, -0.28, 0.45) * r, 0.70, 0.56], [Vector3(-0.75, -0.18, 0.60) * r, 0.74, 0.60], [Vector3(-0.1, -0.22, -0.9) * r, 0.70, 0.58]]
	for i in parts.size() if lod == 0 else 2:
		var p: Vector3 = at + Vector3(0, h, 0) + parts[i][0]
		var s: float = r * parts[i][1]
		var free_ := 7.95 - 1.45 * s
		p = Vector3(clampf(p.x, -free_, free_), p.y, clampf(p.z, -free_, free_))
		wood_().dome(CROWN, p, s * (1.0 if lod == 0 else 1.2), r * parts[i][2], 9.0)
		if lod == 0 and i > 0:
			wood_().wood([line[1] + Vector3(0, h * 0.12, 0), p + Vector3(0, 0.2, 0)], [t * 0.6, t * 0.22], 3, OAK_BARK)
	assert(room_ > 0.0)


## Tent on crossed poles; it opens towards local +z. mat, cell, col: its cloth.
func camp_tent(w: float, l: float, h: float, cell: Rect2, mat: String, col: Color, far: Color) -> void:
	var e := h * 0.36
	for s: float in [-1.0, 1.0]:
		var roof_ := [Vector3(w * 1.12 * s, e, -l * s), Vector3(w * 1.12 * s, e, l * s), Vector3(0, h, l * s), Vector3(0, h, -l * s)]
		var side := [Vector3(w * s, -0.5, -l * s), Vector3(w * s, -0.5, l * s), Vector3(w * s, e, l * s), Vector3(w * s, e, -l * s)]
		if lod == 2:
			poly("", "plain", roof_, Vector3(s, 0.7, 0), far)
			poly("", "plain", side, Vector3(s, 0, 0), far.darkened(0.15))
		else:
			pic(cell, roof_, Vector3(s, 0.7, 0), false, mat, col)
			pic(cell, side, Vector3(s, 0, 0), false, mat, col.darkened(0.16))
			for q: Array in [[-l, 1.0], [l, -1.0]]:      # inside of the cloth, seen through the opening
				if q[0] > 0.0:
					poly("", "plain", [roof_[0], roof_[1], roof_[2], roof_[3]], Vector3(-s, -0.7, 0), far.darkened(0.45))
	# Back closed, front with its flaps drawn aside
	var back := [Vector3(w, -0.5, -l), Vector3(-w, -0.5, -l), Vector3(-w, e, -l), Vector3(0, h, -l), Vector3(w, e, -l)]
	poly("", "plain", back, Vector3(0, 0, -1), far.darkened(0.12))
	var front := [Vector3(-w, -0.5, l - 0.25), Vector3(w, -0.5, l - 0.25), Vector3(w, e, l - 0.25), Vector3(0, h, l - 0.25), Vector3(-w, e, l - 0.25)]
	poly("", "plain", front, Vector3(0, 0, 1), Color("4a3b33"))
	for s: float in [-1.0, 1.0]:
		if lod < 2:
			poly("", "plain", [Vector3(w * s, -0.5, l), Vector3(w * 0.42 * s, -0.5, l + 0.2), Vector3(0, h, l + 0.02), Vector3(w * s, e, l)], Vector3(0.2 * s, 0, 1), far.darkened(0.04 if s > 0 else 0.10))
	if lod == 2:
		return
	pole(Vector3(0, -0.6, l), Vector3(0, h, l), 0.08, 0.08, 3, TIMBER)
	if lod > 0:
		return
	for z: float in [-l, l]:
		for s: float in [-1.0, 1.0]:
			pole(Vector3(-0.1 * s, h - 0.25, z), Vector3(0.36 * s, h + 0.55, z), 0.1, 0.09, 3, TIMBER)
	for z: float in [-l * 0.9, l * 0.9]:
		for s: float in [-1.0, 1.0]:
			strand(Vector3(w * 1.1 * s, e, z), Vector3(w * 1.55 * s, 0.1, z))
			pole(Vector3(w * 1.55 * s, -0.4, z), Vector3(w * 1.6 * s, 0.4, z), 0.09, 0.08, 3, TIMBER)


## Fire in a ring of stones, with a pot on three legs. k: size.
func campfire(k := 1.0) -> void:
	var many := [8, 6, 0][lod] as int
	for i in many:
		var a := 360.0 * i / many
		var p := polar(O_C, 1.15 * k, a)
		pole(p - Vector3(0, 0.4, 0), p + Vector3(0, 0.36, 0) * k, 0.36 * k, 0.22 * k, 4, ROCK_.lightened(0.06 * (i % 3)), true)
	if lod < 2:
		for i in 3:
			pole(polar(O_C, 0.75 * k, 60.0 * i, 0.05), polar(O_C, 0.75 * k, 60.0 * i + 180.0, 0.3 * k), 0.12 * k, 0.12 * k, 3, LOG_D)
	for i in 4 if lod == 0 else 2:
		var p := polar(O_C, 0.34 * k * (0.0 if i == 0 else 1.0), 120.0 * i)
		pole(p + Vector3(0, 0.1, 0), p * 0.7 + Vector3(0, (1.35 if i == 0 else 0.9) * k, 0), 0.30 * k, 0.0, 4 if lod == 0 else 3, Color(1.0, 0.72, 0.26) if i == 0 else Color(0.96, 0.52, 0.14))
	if lod == 2:
		return
	for i in 3:
		pole(polar(O_C, 1.55 * k, 120.0 * i + 20.0, -0.4), polar(O_C, 0.12 * k, 120.0 * i + 200.0, 3.7 * k), 0.09 * k, 0.07 * k, 3, TIMBER)
	var y := 1.45 * k
	var n := 6 if lod == 0 else 4
	pole(Vector3(0, y, 0), Vector3(0, y + 0.35 * k, 0), 0.30 * k, 0.56 * k, n, IRON.darkened(0.2))
	pole(Vector3(0, y + 0.35 * k, 0), Vector3(0, y + 0.8 * k, 0), 0.56 * k, 0.46 * k, n, IRON.darkened(0.1))
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(O_C, 0.45 * k, 360.0 * i / n, y + 0.76 * k)), Vector3.UP, Color("c8713a"))
	if lod == 0:
		pole(Vector3(0, y + 0.8 * k, 0), Vector3(0, 3.4 * k, 0), 0.03, 0.03, 3, IRON)


## One log that lies between a and b_, with pale ends.
func log_(a: Vector3, b_: Vector3, r: float, col := BARK_) -> void:
	var n := 6 if lod == 0 else 4
	pole(a, b_, r, r, n, col)
	var d := (b_ - a).normalized()
	var s := d.cross(Vector3.UP).normalized()
	for e: Array in [[a, -1.0], [b_, 1.0]]:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return e[0] + d * 0.02 * e[1] + (s * cos(TAU * i / n) + Vector3.UP * sin(TAU * i / n)) * r * 0.98), d * e[1], CUT_WOOD)


## Logs in a heap along local x, held by posts. foot: how many lie in the lowest row.
func log_heap(l: float, r: float, foot: int) -> void:
	if lod == 2:
		return
	for j in foot - (0 if lod == 0 else 1):
		for i in foot - j:
			log_(Vector3(-l + 0.12 * ((i + j) % 2), r + j * r * 1.72, (i - (foot - j - 1) / 2.0) * r * 2.02), Vector3(l - 0.10 * (i % 2), r + j * r * 1.72, (i - (foot - j - 1) / 2.0) * r * 2.02), r, BARK_.lightened(0.05 * ((i + j) % 3)))
	if lod == 0:
		for x: float in [-l * 0.6, l * 0.6]:
			for s: float in [-1.0, 1.0]:
				pole(Vector3(x, -0.6, (foot * r + 0.16) * s), Vector3(x, r * 3.2, (foot * r + 0.16) * s), 0.13, 0.12, 4, TIMBER, true)


## Seat: a piece of a trunk.
func block_seat(at: Vector3, r := 0.42, h := 0.75) -> void:
	if lod == 2:
		return
	var n := 6 if lod == 0 else 4
	pole(at - Vector3(0, 0.4, 0), at + Vector3(0, h, 0), r * 1.08, r, n, BARK_.lightened(0.05))
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return at + polar(O_C, r, 360.0 * i / n, h)), Vector3.UP, CUT_WOOD)


## Bench of half a trunk along local x.
func log_bench(l: float) -> void:
	if lod == 2:
		return
	block("wood", -l, l, 0.32, 0.72, -0.36, 0.36, TIMBER, CUT_WOOD.darkened(0.12))
	if lod == 0:
		for x: float in [-l * 0.65, l * 0.65]:
			block("plain", x - 0.2, x + 0.2, -0.4, 0.32, -0.42, 0.42, BARK_, BARK_)


## Walls of logs with crossing ends at the corners, on a stone foot.
func log_walls(x0: float, x1: float, z0: float, z1: float, foot: float, h: float) -> Array[Dictionary]:
	var w := room(x0, x1, z0, z1)
	for f in w:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, Color("9b948a"))
		if lod == 2:
			poly("", "plain", [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, h, 0), P(f, 0, h, 0)], f.n, TIMBER_L)
			continue
		face("fieldstone", [P(f, -0.1, 0, 0.1), P(f, f.len + 0.1, 0, 0.1), P(f, f.len + 0.1, foot, 0.1), P(f, -0.1, foot, 0.1)], f.n)
		pic(LOG_SIDE, [P(f, 0, foot, 0), P(f, f.len, foot, 0), P(f, f.len, h, 0), P(f, 0, h, 0)], f.n, false, "keepsolid")
		for u: float in [-0.28, f.len + 0.28]:      # the logs of the next wall stick out here
			pic(LOG_CROSS, [P(f, u - 0.42, foot, 0.34), P(f, u + 0.42, foot, 0.34), P(f, u + 0.42, h, 0.34), P(f, u - 0.42, h, 0.34)], f.n, false, "keep")
	return w


## Fence of poles through a row of points.
func pole_fence(line: Array, h := 1.5) -> void:
	if lod == 2:
		return
	for i in line.size() - 1:
		var a := v3(line[i], -0.1)
		var b_ := v3(line[i + 1], -0.1)
		pic(POLE_FENCE, [a, b_, b_ + Vector3(0, h, 0), a + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), true, "keep")
	for p: Vector2 in line:
		pole(v3(p, -0.9), v3(p, h + 0.35), 0.2, 0.18, 5 if lod == 0 else 3, TIMBER, lod == 0)


## Open shed with firewood, its back to local −z.
func wood_shed(w: float, d: float, h: float) -> void:
	var p := [Vector3(-w - 0.3, h - 0.5, d + 0.4), Vector3(w + 0.3, h - 0.5, d + 0.4), Vector3(w + 0.3, h + 0.3, -d - 0.4), Vector3(-w - 0.3, h + 0.3, -d - 0.4)]
	if lod == 2:
		poly("", "plain", p, Vector3(0, 1, 0.2), TIMBER_L)
		for f in room(-w, w, -d, d):
			poly("", "plain", [P(f, 0, -1.0, 0), P(f, f.len, -1.0, 0), P(f, f.len, h * 0.6, 0), P(f, 0, h * 0.6, 0)], f.n, BARK_)
		return
	e_(PLANKS_, p, Vector3(0, 1, 0.2), true)
	poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.16, 0)), Vector3.DOWN, OAK_B.darkened(0.3))
	poly("", "plain", [p[0] - Vector3(0, 0.16, 0), p[1] - Vector3(0, 0.16, 0), p[1], p[0]], Vector3(0, 0, 1), TIMBER)
	for x: float in [-w, w]:
		for s: float in [-1.0, 1.0]:
			timber(Vector3(x, -1.6, d * s), Vector3(x, h - 0.1 - 0.35 * s, d * s), 0.26)
	var f := room(-w + 0.1, w - 0.1, -d, d * 0.55)
	pic(LOG_PILE, [P(f[0], 0, -0.1, 0), P(f[0], f[0].len, -0.1, 0), P(f[0], f[0].len, h * 0.62, 0), P(f[0], 0, h * 0.62, 0)], f[0].n, false, "inn")
	for i: int in [1, 2, 3]:
		pic(LOG_SIDE, [P(f[i], 0, -0.5, 0), P(f[i], f[i].len, -0.5, 0), P(f[i], f[i].len, h * 0.62, 0), P(f[i], 0, h * 0.62, 0)], f[i].n, false, "keepsolid")
	poly("", "plain", [Vector3(-w, h * 0.62, d * 0.55), Vector3(w, h * 0.62, d * 0.55), Vector3(w, h * 0.62, -d), Vector3(-w, h * 0.62, -d)], Vector3.UP, BARK_.darkened(0.1))


## The trees around a camp: tall spruces in three corners, broad trees between them, young spruces behind. big: 1.0 in the first tier.
func around_camp(big: float) -> void:
	var h := 9.0 * big
	var r := 1.75 + 0.42 * big
	var c := 7.75 - r
	on_land(4, func() -> void: spruce(Vector3(-c, 0, c), h, r))
	on_land(2, func() -> void: spruce(Vector3(c, 0, -c), h * 0.95, r))
	on_land(1, func() -> void:
		spruce(Vector3(-c, 0, -c), h * 1.08, r)
		var o := 1.55 + 0.42 * big
		var e := 7.9 - 1.45 * o
		leafy_tree(Vector3(-e - 0.4, 0, -0.5), 5.4 * big, o)
		leafy_tree(Vector3(-0.5, 0, -e - 0.4), 5.6 * big, o))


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
		var d := polar(O_C, w / 2.0, turn + 90.0 * k)
		pic(FERN, [at - d, at + d, at + d + Vector3(0, w * 0.62, 0), at - d + Vector3(0, w * 0.62, 0)], d.cross(Vector3.UP), true, "woods")
	leaf = 0.0
