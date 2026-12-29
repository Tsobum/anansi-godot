class_name ChapelParts
extends TreeHouseParts
## Shrine, church and temple: coloured glass, domes with ribs, bells, portals, pinnacles, flying buttresses, pergolas.
## Pictures: tools/make_chapel_layers.py.

const DIAMONDS := Rect2(0, 0, 64, 128)
const PETALS := Rect2(64, 0, 64, 128)
const TWO_LIGHTS := Rect2(128, 0, 96, 128)
const ROSE_GLASS := Rect2(224, 0, 96, 96)
const SUN_GLASS := Rect2(320, 0, 64, 64)
const OPEN_GALLERY := Rect2(320, 64, 64, 64)
const BELL := Rect2(384, 0, 128, 128)
const COPPER_DOME := Rect2(0, 128, 128, 128)
const SLATES := Rect2(128, 128, 128, 128)
const COPPER_ROOF := Rect2(256, 128, 128, 128)
const PORTAL := Rect2(384, 128, 128, 128)
const CLAY_ROOF := Rect2(0, 256, 128, 128)
const PLAIN_BANNER := Rect2(128, 256, 48, 96)
const WORKS := Rect2(176, 256, 80, 96)
const PIERCED := Rect2(256, 256, 128, 48)
const SMALL_ARCHES := Rect2(256, 304, 128, 48)
const SLIM := Rect2(384, 256, 48, 96)
const SMALL_DOOR := Rect2(432, 256, 80, 96)
const WASHING := Rect2(0, 384, 128, 96)
const STORE := Rect2(128, 384, 128, 96)
const PERGOLA_LEAVES := Rect2(384, 384, 128, 128)
const LAWN := Color("8ea64e")
const PALE := Color("cdc2a8")          # cut stone of the temple
const COPPER := Color("b8693f")
const GILT := Color("d9a648")


func c_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "chapelsolid" if solid else "chapel", col)


## Window, door or picture around the middle u of a wall.
func on_(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.06, solid := false) -> void:
	on_wall(cell, f, u - w / 2.0, u + w / 2.0, y0, y1, d, "chapelsolid" if solid else "chapel")


## Wall up to the eave with its triangle under the roof.
func gable_end(mat: String, f: Dictionary, y0: float, eave: float, top: float, col := Color.WHITE) -> void:
	wall(mat, f, y0, eave, col)
	var p := [P(f, 0, eave, 0), P(f, f.len, eave, 0), P(f, f.len / 2.0, top, 0)]
	poly("", mat, p, f.n, col, p.map(func(q: Vector3) -> Vector2: return Vector2((q - P(f, 0, 0, 0)).dot(f.u), -q.y) / float(PER.get(mat, 3.0))))


## Ridged roof with a picture on it. ends: which gables stand out and get a stone or wooden edge.
func ridged(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, along_x: bool, cell: Rect2, over := 0.4, ends: Array = [-1.0, 1.0], edge := LOG, reps := 2, sheet := "chapelsolid", cap := COPPER) -> void:
	var a0 := (x0 if along_x else z0) - (over if -1.0 in ends else 0.0)
	var a1 := (x1 if along_x else z1) + (over if 1.0 in ends else 0.0)
	var mid := (z0 + z1) / 2.0 if along_x else (x0 + x1) / 2.0
	var half_ := (z1 - z0) / 2.0 if along_x else (x1 - x0) / 2.0
	var low := eave - (top - eave) / half_ * over
	var at := func(along: float, across: float, y: float) -> Vector3: return Vector3(along, y + 0.09, mid + across) if along_x else Vector3(mid + across, y + 0.09, along)     # a little above the walls
	var many := reps if lod == 0 else 1
	for s: float in [-1.0, 1.0]:
		var out: Vector3 = at.call(0.0, s, 1.0) - at.call(0.0, 0.0, 0.0)
		for i in many:
			var l := lerpf(a0, a1, float(i) / many)
			var r := lerpf(a0, a1, float(i + 1) / many)
			if (s > 0) != along_x:
				var t := l
				l = r
				r = t
			pic(cell, [at.call(l, (half_ + over) * s, low), at.call(r, (half_ + over) * s, low), at.call(r, 0.0, top), at.call(l, 0.0, top)], out, false, sheet)
		if lod > 0:
			continue
		var d := Vector3.DOWN * 0.26
		var p := [at.call(a0, (half_ + over) * s, low), at.call(a1, (half_ + over) * s, low), at.call(a1, 0.0, top), at.call(a0, 0.0, top)]
		poly("", "plain", [p[0], p[1], p[1] + d, p[0] + d], out * Vector3(1, 0, 1), edge.darkened(0.1))
		poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), -out, edge.darkened(0.3))
		for e: Array in [[p[0], p[3], -1.0], [p[1], p[2], 1.0]]:
			if e[2] in ends:
				var o: Vector3 = (Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)) * float(e[2]) * 0.04
				var up := Vector3.UP * 0.12
				poly("", "plain", [e[0] + o + up, e[1] + o + up, e[1] + d * 1.3 + o, e[0] + d * 1.3 + o], o, edge.lightened(0.10))
				var inn: Vector3 = o * -8.0
				poly("", "plain", [e[0] + o + up, e[1] + o + up, e[1] + inn + up, e[0] + inn + up], out, edge.lightened(0.2))
	if lod == 0:
		pole(at.call(a0, 0.0, top), at.call(a1, 0.0, top), 0.15, 0.15, 4, cap.lightened(0.05), true)


## Slope from a wall down to an eave: a, b_ are the lower corners (left, right as seen from outside), c, d the upper ones (right, left).
func lean(cell: Rect2, a: Vector3, b_: Vector3, c: Vector3, d: Vector3, edge := LOG_D, sheet := "chapelsolid", reps := 1) -> void:
	var out := (b_ - a).cross(d - a)
	if out.y < 0.0:
		out = -out
	for i in reps if lod == 0 else 1:
		var m := float(reps if lod == 0 else 1)
		pic(cell, [a.lerp(b_, i / m), a.lerp(b_, (i + 1) / m), d.lerp(c, (i + 1) / m), d.lerp(c, i / m)], out, false, sheet)
	if lod > 0:
		return
	var k := Vector3.DOWN * 0.2
	poly("", "plain", [a + k, b_ + k, c + k, d + k], -out, edge.darkened(0.2))
	poly("", "plain", [a, b_, b_ + k, a + k], out * Vector3(1, 0, 1), edge)
	poly("", "plain", [a, d, d + k, a + k], a - b_, edge)
	poly("", "plain", [b_, c, c + k, b_ + k], b_ - a, edge)


## Walls of a round or eight-sided room. Corners stand at turn, turn + 360 / n and so on.
func drum(c: Vector2, r: float, y0: float, y1: float, n: int, mat: String, col: Color, turn := 22.5, skip: Array = []) -> void:
	for i in n:
		if i in skip:
			continue
		wall(mat, drum_side(c, r, n, i, turn), y0, y1, col)


func drum_side(c: Vector2, r: float, n: int, i: int, turn := 22.5) -> Dictionary:
	var a := polar(c, r, 360.0 * i / n + turn)
	var z := polar(c, r, 360.0 * (i + 1) / n + turn)
	return frame(Vector2(z.x, z.z), Vector2(a.x, a.z), c)


func ring(c: Vector2, r0: float, r1: float, y0: float, y1: float, n: int, col: Color, turn := 22.5) -> void:
	for i in n:
		var a := 360.0 * i / n + turn
		var z := 360.0 * (i + 1) / n + turn
		poly("", "plain", [polar(c, r1, a, y0), polar(c, r1, z, y0), polar(c, r1, z, y1), polar(c, r1, a, y1)], polar(O_C, 1.0, (a + z) / 2.0), col)
		poly("", "plain", [polar(c, r1, a, y1), polar(c, r1, z, y1), polar(c, r0, z, y1), polar(c, r0, a, y1)], Vector3.UP, col.lightened(0.15))


const O_C := Vector2.ZERO


## Dome with gilt ribs. r and h: its size over y.
func ribbed(c: Vector2, r: float, y: float, h: float, turn := 22.5) -> void:
	var n := 12 if lod == 0 else 8 if lod == 1 else 6
	var steps := 5 if lod == 0 else 3 if lod == 1 else 2
	var rows := []
	for i in steps + 1:
		var a := deg_to_rad(84.0) * i / steps
		rows.append([r * cos(a), y + h * sin(a) / sin(deg_to_rad(84.0))])
	round_roof(c, rows, n, COPPER_DOME, "chapelsolid", Color(1.06, 1.02, 0.98), turn)
	if lod == 0:     # ribs that stand out
		for i in 12:
			var a := 30.0 * i + turn
			var s := polar(O_C, 0.09, a + 90.0)
			for k in steps:
				var p := polar(c, rows[k][0] + 0.07, a, rows[k][1] + 0.03)
				var q := polar(c, rows[k + 1][0] + 0.07, a, rows[k + 1][1] + 0.05)
				poly("", "plain", [p - s, p + s, q + s * 0.7, q - s * 0.7], polar(O_C, 1.0, a, 0.5), GILT)
	pole(Vector3(c.x, y + h - 0.12, c.y), Vector3(c.x, y + h + 0.3, c.y), r * 0.19, r * 0.08, 6 if lod == 0 else 4, GILT)


func gold_cross(at: Vector3, h: float) -> void:
	if lod == 2:
		return
	pole(at, at + Vector3(0, h, 0), 0.085, 0.085, 4, GILT, true)
	var s := h * 0.26
	pole(at + Vector3(-s, h * 0.68, 0), at + Vector3(s, h * 0.68, 0), 0.085, 0.085, 4, GILT, true)


## Pinnacle: a small pier with a pointed cap.
func pinnacle(at: Vector3, h: float, r: float, col := PALE, cap := COPPER) -> void:
	if lod < 2:
		pole(at, at + Vector3(0, h * 0.45, 0), r, r, 4, col)
	pole(at + Vector3(0, h * 0.42 if lod < 2 else 0.0, 0), at + Vector3(0, h, 0), r * 1.35, 0.0, 4, cap)


## Copper coil on a pier, as the priests like them.
func coil(at: Vector3) -> void:
	if lod > 0:
		pole(at, at + Vector3(0, 0.8, 0), 0.24, 0.05, 4, COPPER)
		return
	pole(at, at + Vector3(0, 0.95, 0), 0.09, 0.07, 3, GILT)
	for i in 3:
		pole(at + Vector3(0, 0.12 + i * 0.25, 0), at + Vector3(0, 0.26 + i * 0.25, 0), 0.27 - 0.04 * i, 0.2 - 0.04 * i, 6, COPPER, true)


## Bell between two piers under a small ridged roof; around the origin, open to the front (+Z) and the back.
func bell_cote(w: float, d: float, h: float, cell: Rect2, mat: String, col: Color, edge: Color) -> void:
	var r := room(-w / 2, w / 2, -d / 2, d / 2)
	for i in 4:
		if i % 2 == 0:
			gable_end(mat, r[i], 0.0, h, h + w * 0.42, col)
			on_(BELL, r[i], w / 2, w * 0.98, h - w * 0.92, h + w * 0.06, 0.04, true)
		else:
			wall(mat, r[i], 0.0, h, col.darkened(0.04))
	ridged(-w / 2, w / 2, -d / 2, d / 2, h, h + w * 0.45, false, cell, 0.24, [-1.0, 1.0], edge, 1)
	if lod == 0:
		for f: Dictionary in r:
			box("", "plain", f, -0.08, f.len + 0.08, h - w * 1.05, h - w * 0.92, 0.0, 0.14, PALE.lightened(0.1))


## Flying buttress from the top of a pier to a wall.
func flyer(a: Vector3, b_: Vector3, w := 0.16, col := PALE) -> void:
	var s := (b_ - a).cross(Vector3.UP).normalized() * w
	var k := Vector3(0, -0.42, 0)
	for m: float in [1.0, -1.0]:
		poly("", "plain", [a + s * m, b_ + s * m, b_ + s * m + k * 1.5, a + s * m + k], s * m, col.darkened(0.08))
	poly("", "plain", [a + s, b_ + s, b_ - s, a - s], Vector3.UP, col.lightened(0.18))
	if lod == 0:
		poly("", "plain", [a + s + k, b_ + s + k * 1.5, b_ - s + k * 1.5, a - s + k], Vector3.DOWN, col.darkened(0.35))


## Pier of a buttress against a wall; it steps back once and carries a cap.
func pier(f: Dictionary, u: float, y: float, w := 0.34, out := 0.5, col := PALE, cap := COPPER) -> void:
	var g := frame(Vector2(P(f, u - w / 2, 0, 0).x, P(f, u - w / 2, 0, 0).z), Vector2(P(f, u + w / 2, 0, 0).x, P(f, u + w / 2, 0, 0).z), Vector2(P(f, u, 0, -5).x, P(f, u, 0, -5).z))
	poly("", "plain", [P(g, 0, DEEP, out), P(g, w, DEEP, out), P(g, w, y, out * 0.7), P(g, 0, y, out * 0.7)], f.n, col.lightened(0.05))
	poly("", "plain", [P(g, 0, y, out * 0.72), P(g, w, y, out * 0.72), P(g, w, y + 0.4, 0), P(g, 0, y + 0.4, 0)], f.n + Vector3.UP, cap)
	if lod == 2:
		return
	for s: float in [0.0, w]:
		poly("", "plain", [P(g, s, DEEP, 0), P(g, s, DEEP, out), P(g, s, y, out * 0.7), P(g, s, y + 0.4, 0)], f.u * (s - w / 2), col.darkened(0.08))


## Round fountain with a jet.
func fountain(c: Vector2, r: float, y: float, col := PALE) -> void:
	var n := 10 if lod == 0 else 6
	curve(c, r, y, y + 0.55, 0, 360, n, col.darkened(0.04), Rect2(), 4, false, r * 1.04)
	flat_ring(c, r * 0.8, r * 1.04, y + 0.55, 0, 360, n, col.lightened(0.2))
	flat_ring(c, 0, r * 0.84, y + 0.42, 0, 360, n, Color(0.9, 1.0, 1.05), "water")
	if lod == 2:
		return
	var at := Vector3(c.x, y + 0.4, c.y)
	pole(at, at + Vector3(0, 0.75, 0), r * 0.16, r * 0.12, 5, col)
	pole(at + Vector3(0, 0.7, 0), at + Vector3(0, 0.95, 0), r * 0.14, r * 0.42, 7, col.lightened(0.08), true)
	if lod > 0:
		return
	flat_ring(c, 0, r * 0.36, y + 1.37, 0, 360, 7, Color(0.9, 1.0, 1.05), "water")
	for i in 4:
		var d := polar(O_C, 1.0, 90.0 * i + 45.0)
		var s := d.cross(Vector3.UP) * r * 0.16
		var t := at + Vector3(0, 0.95, 0) + d * r * 0.42
		var g := at + d * r * 0.6
		b(FALLS, [g - s, g + s, t + s, t - s], d + Vector3.UP * 0.2, true)
		b(part_of(FALLS, 0.0, 0.5), [at + Vector3(0, 0.95, 0) - s * 0.5, at + Vector3(0, 0.95, 0) + s * 0.5, at + Vector3(0, 1.75, 0) + s * 0.15, at + Vector3(0, 1.75, 0) - s * 0.15], d, false)


## Arched arbour with leaves, around the origin; one walks through it along z.
func pergola(w: float, d: float, h: float) -> void:
	for z: float in [-d / 2, d / 2]:
		for x: float in [-w / 2, w / 2]:
			pole(Vector3(x, DEEP * 0.3, z), Vector3(x, h, z), 0.13, 0.12, 4 if lod == 0 else 3, LOG_D.lightened(0.05))
		if lod == 0:
			for i in 4:
				var a := PI * i / 4.0
				var e := PI * (i + 1) / 4.0
				pole(Vector3(-cos(a) * w / 2, h + sin(a) * w * 0.32, z), Vector3(-cos(e) * w / 2, h + sin(e) * w * 0.32, z), 0.1, 0.1, 3, LOG)
	leaf = 1.0
	var n := 4 if lod == 0 else 2
	for i in n:
		var a := PI * i / n
		var e := PI * (i + 1) / n
		var r := w / 2 + 0.22
		var lo := Vector3(-cos(a) * r, h + 0.1 + sin(a) * w * 0.36, 0)
		var hi := Vector3(-cos(e) * r, h + 0.1 + sin(e) * w * 0.36, 0)
		var k := Vector3(0, 0, d / 2 + 0.4)
		c_(PERGOLA_LEAVES, [lo - k, lo + k, hi + k, hi - k], Vector3(-cos((a + e) / 2), 1.0, 0), false, true)
	if lod == 0:
		for s: float in [-1.0, 1.0]:     # what hangs down at the ends, and climbs the posts
			var z := s * (d / 2 + 0.2)
			c_(Rect2(PERGOLA_LEAVES.position + Vector2(0, 64), Vector2(128, 64)), [Vector3(-w / 2 - 0.4, h - 0.45, z), Vector3(w / 2 + 0.4, h - 0.45, z), Vector3(w / 2 + 0.3, h + 0.5, z), Vector3(-w / 2 - 0.3, h + 0.5, z)], Vector3(0, 0, s), false, true)
			c_(part_of(PERGOLA_LEAVES, 0.3, 0.55), [Vector3(s * w / 2 - 0.3, 0.1, d / 2 + 0.14), Vector3(s * w / 2 + 0.3, 0.1, d / 2 + 0.14), Vector3(s * w / 2 + 0.25, h, d / 2 + 0.14), Vector3(s * w / 2 - 0.25, h, d / 2 + 0.14)], Vector3(0, 0, 1), false, true)
	leaf = 0.0
	if lod == 0:
		lamp(Vector3(w * 0.3, h - 0.75, d / 2))
		lamp(Vector3(-w * 0.3, h - 0.75, -d / 2))


## Stone bed with roses.
func bed(f: Dictionary, u0: float, u1: float, y := 0.0) -> void:
	if lod == 2:
		return
	box("", "plain", f, u0, u1, y, y + 0.45, 0.1, 0.75, SHED)
	pic(ROSES, [P(f, u0 - 0.05, y + 0.35, 0.78), P(f, u1 + 0.05, y + 0.35, 0.78), P(f, u1, y + 1.1, 0.35), P(f, u0, y + 1.1, 0.35)], f.n + Vector3.UP, false, "hall")


## Low wall between points, with a flat cap.
func low_wall(line: Array, y: float, h: float, mat := "stone", col := Color(0.98, 0.94, 0.86), posts := true) -> void:
	for i in line.size() - 1:
		var p: Vector2 = line[i]
		var q: Vector2 = line[i + 1]
		var v := (q - p).orthogonal().normalized() * 0.2
		for s: float in [-1.0, 1.0]:
			var o := Vector3(v.x, 0, v.y) * s
			var c := [v3(p + v * s, y), v3(q + v * s, y), v3(q + v * s, y + h), v3(p + v * s, y + h)]
			face(mat if lod < 2 else "plain", c, o, col if lod < 2 else PALE)
		poly("", "plain", [v3(p + v * 1.3, y + h), v3(q + v * 1.3, y + h), v3(q - v * 1.3, y + h), v3(p - v * 1.3, y + h)], Vector3.UP, PALE.lightened(0.2))
	if posts and lod < 2:
		for p: Vector2 in line:
			block("plain", p.x - 0.32, p.x + 0.32, y, y + h + 0.22, p.y - 0.32, p.y + 0.32, PALE.darkened(0.05), PALE.lightened(0.22))


## Flat stones on the ground.
func slabs(list: Array, y: float, col := Color("b9b19f")) -> void:
	if lod > 0:
		return
	for q: Array in list:
		poly("", "plain", range(6).map(func(i: int) -> Vector3: return polar(Vector2(q[0], q[1]), float(q[2]) * (0.85 + 0.18 * (i % 2)), 60.0 * i, y)), Vector3.UP, col.darkened(0.06 * (int(q[0] * 7.0) % 2)))


func shrub(at: Vector3, r: float) -> void:
	if lod == 2:
		return
	_lite_bush(at, r, 0)
