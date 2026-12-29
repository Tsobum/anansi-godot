extends ArenaParts
## Coliseum: three storeys of arches on a round, paved platform. In front, beside the great gate, the top storey is open and shows
## the seats; behind it is closed. Sun sails on masts run around the rim, two half arches prop the sides.

const RP := 15.8         # the platform
const P1 := 1.0          # its height
const R := 12.7          # outer wall
const S1 := 4.2          # first cornice
const S2 := 7.4
const S3 := 10.9
const RI := 6.3          # wall of the sand
const OPEN := [[4.0, 78.0]]     # the open part of the top storey
const STAIRS := [[31.0, 59.0], [88.0, 112.0], [-22.0, 2.0], [211.0, 239.0]]
const SHADE := Color("b9a987")


func layout() -> void:
	var n: int = [40, 24, 12][lod]
	var fine := lod == 0
	_platform(n, fine)
	# Three storeys
	var full := 2 if fine else 1
	band(ARCHES, R, P1, R, S1, n, full)
	band(ARCHES, R - 0.1, S1, R - 0.1, S2, n, full)
	band(ATTIC, R - 0.2, S2, R - 0.2, S3, n, full, false, true, OPEN)
	if lod < 2:
		ledge(R - 0.3, R + 0.25, S1 + 0.12, 0.3, n, MARBLE_)
		ledge(R - 0.4, R + 0.2, S2 + 0.12, 0.3, n, MARBLE_)
	ledge(R - 1.0, R + 0.2, S3 + 0.15, 0.4, n, MARBLE_, OPEN, lod < 2)
	_inside(n, fine)
	_torn_ends()
	_portico(fine)
	if lod == 2:
		return
	_side_arches(fine)
	_boxes(fine)
	_sails(fine)
	_forecourt(fine)


func _platform(n: int, fine: bool) -> void:
	ledge(R - 0.5, RP, P1, 0.0, n, Color("c9b893"))
	if lod < 2:     # paving
		for i in n:
			var a := 360.0 * i / n
			var z := 360.0 * (i + 1) / n
			face("paving", [polar(O, RP - 0.55, z, P1 + 0.03), polar(O, RP - 0.55, a, P1 + 0.03), polar(O, R, a, P1 + 0.03), polar(O, R, z, P1 + 0.03)], Vector3.UP, Color(0.90, 0.86, 0.80) if i % 3 else Color(0.96, 0.88, 0.80))
	band(PODIUM, RP, DEEP, RP, P1, n, 2, false, true, [] if lod == 2 else STAIRS, Color(0.96, 0.94, 0.92))
	if lod == 2:
		return
	# Low wall along the edge, open at the stairs
	ledge(RP - 0.5, RP, P1 + 0.55, 0.55, n, MARBLE_, STAIRS, true)
	for q: Array in STAIRS:
		var steps := 4 if fine else 2
		var k := 5 if fine else 3
		for s in steps:
			var y := P1 * (steps - s - 1.0) / steps + 0.02
			var r0 := RP - 1.3 + 1.3 * s / steps
			var r1 := RP - 1.3 + 1.3 * (s + 1.0) / steps
			for i in k:
				var a := lerpf(q[0], q[1], float(i) / k)
				var z := lerpf(q[0], q[1], float(i + 1) / k)
				poly("", "plain", [polar(O, r0, a, y + 0.04), polar(O, r0, z, y + 0.04), polar(O, r1, z, y + 0.04), polar(O, r1, a, y + 0.04)], Vector3.UP, MARBLE_.lightened(0.18 - 0.05 * s))
				poly("", "plain", [polar(O, r1, a, y - 0.3 if s < steps - 1 else DEEP), polar(O, r1, z, y - 0.3 if s < steps - 1 else DEEP), polar(O, r1, z, y + 0.04), polar(O, r1, a, y + 0.04)], polar(O, 1.0, (a + z) / 2.0), SHADE)
		for a: float in q:     # blocks at both ends
			var c := polar(O, RP - 0.95, a)
			turned_block(c, a, 0.75, 0.9, DEEP, P1 + 0.75)


func turned_block(c: Vector3, deg: float, hw: float, hd: float, y0: float, y1: float, col := MARBLE_) -> void:
	var d := polar(O, hd, deg)
	var s := polar(O, hw, deg + 90.0)
	var k := [c - s + d, c + s + d, c + s - d, c - s - d]
	for i in 4:
		var p: Vector3 = k[i]
		var q: Vector3 = k[(i + 1) % 4]
		poly("", "plain", [p + Vector3(0, y0, 0), q + Vector3(0, y0, 0), q + Vector3(0, y1, 0), p + Vector3(0, y1, 0)], (p + q) / 2.0 - c, col)
	poly("", "plain", k.map(func(v: Vector3) -> Vector3: return v + Vector3(0, y1, 0)), Vector3.UP, col.lightened(0.15))


func _inside(n: int, fine: bool) -> void:
	sand(RI, 0.6, 18 if fine else 10, 2.2)
	var m: int = [32, 16, 12][lod]
	var per := 2 if fine else 1
	band(PODIUM, RI, 0.5, RI, 2.2, m, 2, true)
	if lod < 2:
		ledge(RI - 0.05, RI + 0.45, 2.24, 0.12, m, MARBLE_, [], true)
	band(SEATS, RI + 0.4, 2.2, 8.4, 4.1, m, per, true)
	band(DOORS, 8.4, 4.1, 8.4, 5.1, m, per, true)
	band(SEATS, 8.4, 5.1, 10.4, 6.9, m, per, true)
	if lod < 2:
		ledge(8.35, 8.7, 5.14, 0.0, m, MARBLE_)
	# Behind the open front the upper seats end in a broad walk; elsewhere they go on up to the columns
	for i in m:
		var a := 360.0 * i / m
		var z := 360.0 * (i + 1) / m
		if inside((a + z) / 2.0, OPEN[0][0], OPEN[0][1]):
			poly("", "plain", [polar(O, 10.4, a, S2 - 0.2), polar(O, 10.4, z, S2 - 0.2), polar(O, R - 0.3, z, S2 + 0.1), polar(O, R - 0.3, a, S2 + 0.1)], Vector3.UP, SHADE.lightened(0.2))
			poly("", "plain", [polar(O, 10.4, a, 6.9), polar(O, 10.4, z, 6.9), polar(O, 10.4, z, S2 - 0.2), polar(O, 10.4, a, S2 - 0.2)], -polar(O, 1.0, (a + z) / 2.0), SHADE)
	band(DOORS, 10.4, 6.9, 10.4, 7.8, m, per, true, true, OPEN, Color(0.95, 0.93, 0.9))
	band(SEATS, 10.4, 7.8, 11.6, 8.7, m, per, true, true, OPEN)
	band(COLUMNS, 11.7, 8.6, 11.7, S3 - 0.2, m, 1, true, true, OPEN)
	if lod == 2:
		return
	# Gates to the sand and drapes above them
	for a: float in [45.0, 90.0, 135.0, 225.0, 315.0]:
		var c := polar(O, RI - 0.1, a, 0.6)
		var s := polar(O, 0.75, a + 90.0)
		pic(GRILLE, [c - s, c + s, c + s + Vector3(0, 1.75, 0), c - s + Vector3(0, 1.75, 0)], -polar(O, 1.0, a), false, "hall")
	for a: float in [68.0, 112.0, 154.0, 203.0, 213.0, 237.0, 247.0, 296.0, 336.0, 22.0]:
		_drape(a, RI - 0.12, 2.15, 1.0, 0.95)
	if fine:
		for a: float in [215.0, 235.0]:
			_drape(a, 8.3, 5.05, 0.95, 0.9)


func _drape(a: float, r: float, y: float, w: float, h: float) -> void:
	var c := polar(O, r, a, y)
	var s := polar(O, w / 2.0, a + 90.0)
	a_(DRAPE, [c - s - Vector3(0, h, 0), c + s - Vector3(0, h, 0), c + s, c - s], -polar(O, 1.0, a), false)


## Broken ends of the top storey: the wall steps down in ragged blocks.
func _torn_ends() -> void:
	var step_: float = 360.0 / [40, 24, 12][lod]
	var ends := []
	for i in roundi(360.0 / step_):
		var mid := step_ * (i + 0.5)
		if inside(mid, OPEN[0][0], OPEN[0][1]):
			ends.append(mid)
	var a0: float = ends[0] - step_ / 2.0
	var a1: float = ends[-1] + step_ / 2.0
	for e: Array in [[a0, 1.0], [a1, -1.0]]:
		var a: float = e[0]
		var d: float = e[1]
		var side := polar(O, 1.0, a + 90.0 * d)
		poly("", "stone", [polar(O, 11.7, a, 6.9), polar(O, R - 0.2, a, S2), polar(O, R - 0.2, a, S3 + 0.1), polar(O, 11.7, a, S3 + 0.1)], side, Color(0.92, 0.88, 0.80))
		poly("", "plain", [polar(O, 10.4, a, 6.9), polar(O, 11.7, a, 6.9), polar(O, 11.7, a, 8.7)], side, SHADE)
		if lod == 2:
			continue
		var y := S3 - 0.4
		for k in 4 if lod == 0 else 2:
			var w := 1.9 if lod == 0 else 3.6
			var u := a + d * w * k
			var v := a + d * w * (k + 1)
			for s: Array in [[R - 0.2, 1.0], [11.8, -1.0]]:
				poly("", "stone", [polar(O, s[0], u, S2), polar(O, s[0], v, S2), polar(O, s[0], v, y), polar(O, s[0], u, y)], polar(O, s[1], (u + v) / 2.0), Color(0.98, 0.94, 0.86))
			poly("", "plain", [polar(O, 11.8, u, y), polar(O, 11.8, v, y), polar(O, R - 0.2, v, y), polar(O, R - 0.2, u, y)], Vector3.UP, MARBLE_.lightened(0.1))
			poly("", "stone", [polar(O, 11.8, v, S2), polar(O, R - 0.2, v, S2), polar(O, R - 0.2, v, y), polar(O, 11.8, v, y)], side, Color(0.9, 0.86, 0.78))
			y -= (S3 - S2) / (4.6 if lod == 0 else 2.6)


## The great gate at the front, a little temple front with columns, steps and a plain panel above.
func _portico(fine: bool) -> void:
	var z := 13.6
	block("stone", -2.3, 2.3, P1, S2 + 0.5, 11.9, z - 0.7, Color(1.0, 0.96, 0.88), MARBLE_.lightened(0.12))
	block("plain", -2.6, 2.6, S2 + 0.5, S2 + 0.9, 11.7, z - 0.5, MARBLE_, MARBLE_.lightened(0.15))
	block("plain", -2.2, 2.2, P1, P1 + 0.35, z - 0.8, z + 0.55, MARBLE_, MARBLE_.lightened(0.12))
	var f := frame(Vector2(-2.3, z - 0.68), Vector2(2.3, z - 0.68), O)
	if lod == 2:
		poly("", "plain", [P(f, 1.4, P1, 0.05), P(f, 3.2, P1, 0.05), P(f, 3.2, 4.2, 0.05), P(f, 1.4, 4.2, 0.05)], f.n, DARK)
		return
	hall(GATE, f, 1.2, 3.4, P1 + 0.35, 4.3, 0.05)
	block("plain", -2.15, 2.15, 4.75, 5.15, z - 0.7, z + 0.4, MARBLE_, MARBLE_.lightened(0.1))
	for x: float in [-1.85, -1.2, 1.2, 1.85] if fine else [-1.6, 1.6]:
		pole(Vector3(x, P1 + 0.35, z + 0.12), Vector3(x, 4.75, z + 0.12), 0.2, 0.17, 6 if fine else 4, MARBLE_.lightened(0.15))
	var g := frame(Vector2(-2.15, z + 0.4), Vector2(2.15, z + 0.4), O)
	gable(PEDIMENT_2, "villasolid", g, 5.15, 6.2)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(2.3 * s, 5.12, z + 0.5), Vector3(0, 6.25, z + 0.5), Vector3(0, 6.25, z - 0.7), Vector3(2.3 * s, 5.12, z - 0.7)], Vector3(s, 2, 0), MARBLE_.lightened(0.16))
	poly("", "plain", [P(f, 0.9, 6.35, 0.06), P(f, 3.7, 6.35, 0.06), P(f, 3.7, 7.5, 0.06), P(f, 0.9, 7.5, 0.06)], f.n, MARBLE_.lightened(0.2))
	if fine:
		for x: float in [-1.9, 1.9]:
			_small_statue(Vector3(x, 5.9, z - 0.45), 0.75)


## Half arches that lean on the wall, left and right.
func _side_arches(fine: bool) -> void:
	for a: float in [135.0, 315.0]:
		var at := func(r: float, y: float) -> Vector3: return polar(O, r, a, y)
		var s := polar(O, 0.55, a + 90.0)
		var col := Color(0.98, 0.94, 0.86)
		var hole := []
		for i in (6 if fine else 3) + 1:
			var t := PI * i / (6 if fine else 3)
			hole.append(Vector2(13.75 - cos(t) * 0.8, 4.0 + sin(t) * 0.95))
		var top := func(r: float) -> float: return lerpf(7.0, 5.6, clampf((r - R) / 2.6, 0.0, 1.0))
		for k: float in [-1.0, 1.0]:
			var o := s * k
			face("stone", [at.call(R - 0.1, P1) + o, at.call(12.95, P1) + o, at.call(12.95, top.call(12.95)) + o, at.call(R - 0.1, top.call(R)) + o], o, col)
			face("stone", [at.call(14.55, P1) + o, at.call(15.3, P1) + o, at.call(15.3, top.call(15.3)) + o, at.call(14.55, top.call(14.55)) + o], o, col)
			for i in hole.size() - 1:
				var p: Vector2 = hole[i]
				var q: Vector2 = hole[i + 1]
				poly("", "stone", [at.call(p.x, p.y) + o, at.call(q.x, q.y) + o, at.call(q.x, top.call(q.x)) + o, at.call(p.x, top.call(p.x)) + o], o, col)
		for i in hole.size() - 1:
			var p: Vector2 = hole[i]
			var q: Vector2 = hole[i + 1]
			poly("", "plain", [at.call(p.x, p.y) - s, at.call(q.x, q.y) - s, at.call(q.x, q.y) + s, at.call(p.x, p.y) + s], at.call(13.75, 3.0) - at.call((p.x + q.x) / 2.0, (p.y + q.y) / 2.0), SHADE.darkened(0.1))
		for r: Array in [[12.95, 1.0], [14.55, -1.0]]:
			poly("", "plain", [at.call(r[0], P1) - s, at.call(r[0], P1) + s, at.call(r[0], 4.0) + s, at.call(r[0], 4.0) - s], polar(O, r[1], a), SHADE)
		face("stone", [at.call(15.3, P1) + s, at.call(15.3, P1) - s, at.call(15.3, 5.6) - s, at.call(15.3, 5.6) + s], polar(O, 1.0, a), col)
		var w := s * 1.25
		poly("", "plain", [at.call(R - 0.2, 7.15) - w, at.call(R - 0.2, 7.15) + w, at.call(15.45, 5.7) + w, at.call(15.45, 5.7) - w], Vector3.UP, MARBLE_.lightened(0.15))
		for k: float in [-1.0, 1.0]:
			poly("", "plain", [at.call(R - 0.2, 6.9) + w * k, at.call(15.45, 5.45) + w * k, at.call(15.45, 5.7) + w * k, at.call(R - 0.2, 7.15) + w * k], s * k, MARBLE_)


## The ruler's box with its red canopy (left), and the fighters' gate (behind).
func _boxes(fine: bool) -> void:
	var x := -6.7
	block("stone", x - 1.5, x + 1.2, 0.5, 3.0, -1.5, 1.5, Color(1.0, 0.96, 0.88), Color("b8453d"))
	var g := room(x - 1.5, x + 1.2, -1.5, 1.5)
	pic(GRILLE, [P(g[1], 0.8, 0.6, 0.05), P(g[1], 2.2, 0.6, 0.05), P(g[1], 2.2, 2.3, 0.05), P(g[1], 0.8, 2.3, 0.05)], g[1].n, false, "hall")
	for i: int in [0, 1, 2]:
		on_wall(part_of(RAILING, 0.0, 0.5), g[i], 0, g[i].len, 3.0, 3.6, 0.0, "extras", true)
	for c: Vector2 in [Vector2(x - 1.4, -1.4), Vector2(x + 1.1, -1.4), Vector2(x + 1.1, 1.4), Vector2(x - 1.4, 1.4)]:
		pole(v3(c, 3.0), v3(c, 5.2), 0.08, 0.08, 4 if fine else 3, LOG_D)
	var tip := Vector3(x - 0.15, 6.0, 0)
	var k := [Vector3(x - 1.7, 4.95, 1.7), Vector3(x + 1.4, 4.95, 1.7), Vector3(x + 1.4, 4.95, -1.7), Vector3(x - 1.7, 4.95, -1.7)]
	var red := Color("c0403a")
	for i in 4:
		var p: Vector3 = k[i]
		var q: Vector3 = k[(i + 1) % 4]
		var o := (p + q) / 2.0 - Vector3(tip.x, 4.0, 0)
		poly("", "plain", [p, q, tip], o + Vector3.UP, red.lightened(0.06 * (i % 2)))
		if fine:
			poly("", "plain", [p, q, tip], -o - Vector3.UP, red.darkened(0.25))
			poly("", "plain", [p, q, q - Vector3(0, 0.3, 0), p - Vector3(0, 0.3, 0)], o * Vector3(1, 0, 1), GOLD)
	if fine:
		for z: float in [-0.7, 0.0, 0.7]:
			block("plain", x - 0.6, x - 0.1, 3.0, 3.75, z - 0.22, z + 0.22, GOLD_D, Color("b8453d"))
	var z := -6.7
	block("stone", -1.4, 1.4, 0.5, 4.0, z - 1.6, z + 1.2, Color(1.0, 0.96, 0.88), MARBLE_.lightened(0.1))
	var h := room(-1.4, 1.4, z - 1.6, z + 1.2)
	hall(GRILLE, h[0], 0.5, 2.3, 0.6, 3.1, 0.06)
	for i: int in [0, 1, 3]:
		quad("balusters", Rect2(0, 0, 1.5, 1), [P(h[i], 0, 4.0, 0), P(h[i], h[i].len, 4.0, 0), P(h[i], h[i].len, 4.5, 0), P(h[i], 0, 4.5, 0)], h[i].n, IVORY_L)


## Masts around the rim; sails hang inwards from them, except over the seats on the far right, where the sun may come in.
func _sails(fine: bool) -> void:
	var n := 40 if fine else 20
	var y := S3 + 0.15
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		if inside(a, OPEN[0][0] - 5.0, OPEN[0][1] + 4.0):
			continue
		if fine or i % 2 == 0:
			pole(polar(O, R + 0.05, a, y - 0.3), polar(O, R + 0.05, a, y + 1.35), 0.09, 0.08, 3, LOG_D)
		if inside((a + z) / 2.0, 238.0, 318.0) or inside(z, OPEN[0][0] - 2.0, OPEN[0][1]):
			continue
		var p := [polar(O, 10.2, a, y - 0.35), polar(O, 10.2, z, y - 0.35), polar(O, R - 0.1, z, y + 0.75), polar(O, R - 0.1, a, y + 0.75)]
		a_(SAIL, p, Vector3.UP, true, false, Color.WHITE.darkened(0.05 * (i % 2)))
		a_(SAIL, p, Vector3.DOWN, true, false, Color(0.72, 0.68, 0.64))
	var cells := [YELLOW_FLAG, RED_FLAG]
	var spots := [242.0, 260.0, 278.0, 296.0, 314.0, 340.0, 96.0, 126.0, 162.0, 198.0]
	for i in spots.size():
		if fine or i % 2 == 0:
			pennant(polar(O, R + 0.05, spots[i], y), 1.9, cells[i % 2], 1.4)
	for a: float in [32.0, 58.0]:
		pennant(polar(O, R - 0.3, a, S2), 2.4, cells[int(a) % 4 / 2], 1.7)
	if fine:
		for i in 7:     # stumps along the open edge
			var a := 14.0 + 9.0 * i
			turned_block(polar(O, R - 0.35, a), a, 0.3, 0.25, S2 + 0.1, S2 + 0.5)


func _forecourt(fine: bool) -> void:
	for a: float in [31.0, 59.0]:     # two statues on pedestals beside the front stairs
		var c := polar(O, RP - 0.95, a, P1 + 0.75)
		turned_block(polar(O, RP - 0.95, a), a, 0.45, 0.45, P1 + 0.7, P1 + 1.6, SHADE.lightened(0.25))
		_small_statue(c + Vector3(0, 0.85, 0), 1.25)
	for a: float in [76.0, 104.0]:     # braziers
		var c := polar(O, 14.4, a, P1)
		for k in 3 if fine else 0:
			pole(c + polar(O, 0.35, 120.0 * k), c + Vector3(0, 0.9, 0) - polar(O, 0.15, 120.0 * k), 0.05, 0.05, 3, IRON.darkened(0.3))
		pole(c + Vector3(0, 0.8, 0), c + Vector3(0, 1.15, 0), 0.16, 0.38, 5 if fine else 3, IRON.darkened(0.2))
		flame(c + Vector3(0, 1.1, 0), 0.32)
	stand(POLEARMS, 17.0, 13.9, P1, 1.7, 1.5, "hall", 0.3)
	stand(SWORDS, 196.0, 13.9, P1, 1.7, 1.4, "hall", 0.3)
	if not fine:
		return
	barrel(polar(O, 13.8, 11, P1), 0.38, 0.95)
	barrel(polar(O, 13.8, 248, P1), 0.38, 0.95)
	var c := polar(O, 13.9, 352, P1)
	crate(c.x, c.z, P1, 0.42)
	c = polar(O, 13.9, 170, P1)
	crate(c.x, c.z, P1, 0.42)


func _small_statue(at: Vector3, k: float) -> void:
	var n := 5 if lod == 0 else 3
	var c := GREY.lightened(0.1)
	pole(at, at + Vector3(0, 0.95, 0) * k, 0.27 * k, 0.17 * k, n, c)
	pole(at + Vector3(0, 0.95, 0) * k, at + Vector3(0, 1.4, 0) * k, 0.16 * k, 0.22 * k, n, c.lightened(0.05), true)
	pole(at + Vector3(0, 1.42, 0) * k, at + Vector3(0, 1.75, 0) * k, 0.11 * k, 0.12 * k, n, c.lightened(0.1), true)
	if lod == 0:
		pole(at + Vector3(0.28, 0.0, 0.2) * k, at + Vector3(0.3, 1.9, 0.2) * k, 0.035 * k, 0.035 * k, 3, c.darkened(0.15))
		pole(at + Vector3(0.18, 1.25, 0) * k, at + Vector3(0.3, 1.0, 0.2) * k, 0.06 * k, 0.05 * k, 3, c)
