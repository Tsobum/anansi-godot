extends NexusParts
## Elemental Nexus: a tower of rough slabs split from top to bottom, fire below and storm above in the gap, a crystal in its broken crown.

const FLOOR := 2.0
const TOP := 23.0
const GAP := 1.05       # half the wide split, in front and behind
const SEAM := 0.26      # half the narrow one, at the sides


func layout() -> void:
	begin_nexus()
	_core()
	for v: Array in [[1.0, 1.0, 25.6], [-1.0, 1.0, 25.9], [1.0, -1.0, 27.6], [-1.0, -1.0, 28.0]]:
		_quarter(v[0], v[1], v[2])
	_lightning()
	_jewel()
	for v: Array in [[-5.7, 3.3, 10.2, 0.95, 12], [5.4, 4.2, 8.9, 0.95, -8], [6.1, -3.6, 12.0, 1.0, 6], [-5.2, -5.4, 9.4, 0.9, 20], [-7.1, 6.6, 5.0, 0.52, 5], [7.15, 1.0, 5.2, 0.52, -10], [2.4, -6.7, 6.2, 0.6, 15]]:
		if lod < 2 or v[2] > 9.0:
			stone_needle(v[0], v[1], v[2], v[3], v[4], 2.9 if v[3] > 0.8 else 1.5)
	_rocks()
	_entry()


func _x(y: float) -> float:
	return lerpf(4.7, 1.75, (y - FLOOR) / (TOP - FLOOR))


## How deep the split is.
func _in(y: float) -> float:
	return lerpf(2.0, 1.3, (y - FLOOR) / (TOP - FLOOR))


## The glowing back of the split, on all four sides.
func _core() -> void:
	for s: float in [1.0, -1.0]:
		var n: int = [3, 1, 1][lod]
		for i in n:
			var a := lerpf(FLOOR, TOP - 0.6, float(i) / n)
			var b_ := lerpf(FLOOR, TOP - 0.6, float(i + 1) / n)
			var p := [Vector3(-GAP * s, a, (_x(a) - _in(a)) * s), Vector3(GAP * s, a, (_x(a) - _in(a)) * s), Vector3(GAP * s, b_, (_x(b_) - _in(b_)) * s), Vector3(-GAP * s, b_, (_x(b_) - _in(b_)) * s)]
			if lod == 2:
				poly("", "plain", p, Vector3(0, 0.2, s), Color("a27cc8"))
			else:
				star_(Rect2(RAINBOW.position + Vector2(0, 208.0 * (1.0 - float(i + 1) / n)), Vector2(48, 208.0 / n)), p, Vector3(0, 0.2, s))
		if lod < 2:
			poly("", "plain", [Vector3((_x(FLOOR) - 0.8) * s, FLOOR, -SEAM), Vector3((_x(FLOOR) - 0.8) * s, FLOOR, SEAM), Vector3((_x(TOP) - 0.5) * s, TOP, SEAM), Vector3((_x(TOP) - 0.5) * s, TOP, -SEAM)], Vector3(s, 0.2, 0), Color("353a4c"))
	poly("", "plain", [Vector3(-GAP, TOP - 0.6, 1.2), Vector3(GAP, TOP - 0.6, 1.2), Vector3(GAP, TOP - 0.6, -1.2), Vector3(-GAP, TOP - 0.6, -1.2)], Vector3.UP, Color("b99be0"))


## One of the four corners of the tower, its slabs, its broken tip.
func _quarter(sx: float, sz: float, tip: float) -> void:
	var rows: Array = [[ROOT, 6.4, 11.6, 17.2, TOP], [ROOT, 11.6, TOP], [ROOT, TOP]][lod]
	var dark := Color.WHITE if sz > 0.0 else Color(0.86, 0.88, 0.93)
	for j in rows.size() - 1:
		var a: float = rows[j]
		var b_: float = rows[j + 1]
		var g := func(c: Rect2) -> Rect2: return Rect2(c.position + Vector2(0, c.size.y * (0.5 if j % 2 == 0 else 0.0)), Vector2(c.size.x, c.size.y * 0.5)) if lod == 0 else c
		# To the front or the back
		var p := [Vector3(GAP * sx, a, _x(a) * sz), Vector3(_x(a) * sx, a, _x(a) * sz), Vector3(_x(b_) * sx, b_, _x(b_) * sz), Vector3(GAP * sx, b_, _x(b_) * sz)]
		if sx * sz < 0.0:
			p = [p[1], p[0], p[3], p[2]]
		_stone(g.call(CRAG_R if sx * sz > 0.0 else CRAG_L), p, Vector3(0, 0.15, sz), dark, STORM_L)
		# To the side
		p = [Vector3(_x(a) * sx, a, _x(a) * sz), Vector3(_x(a) * sx, a, SEAM * sz), Vector3(_x(b_) * sx, b_, SEAM * sz), Vector3(_x(b_) * sx, b_, _x(b_) * sz)]
		if sx * sz < 0.0:
			p = [p[1], p[0], p[3], p[2]]
		_stone(g.call(Rect2(CRAG_D.position + Vector2(34, 0), Vector2(22, 208)) if sx > 0.0 else Rect2(CRAG_L.position + Vector2(8, 0), Vector2(50, 208))), p, Vector3(sx, 0.15, 0), Color(1.1, 1.1, 1.1) if sx > 0.0 else Color(0.90, 0.92, 0.96), SLATE_)
		# Inside the split: it takes the colour of what burns there
		var hue := Color("e0a468").lerp(Color("b684c4"), clampf((a - 2.0) / 8.0, 0.0, 1.0)).lerp(Color("7cb8c8"), clampf((a - 10.0) / 8.0, 0.0, 1.0))
		if a < FLOOR:
			a = FLOOR
		p = [Vector3(GAP * sx, a, _x(a) * sz), Vector3(GAP * sx, a, (_x(a) - _in(a) - 0.1) * sz), Vector3(GAP * sx, b_, (_x(b_) - _in(b_) - 0.1) * sz), Vector3(GAP * sx, b_, _x(b_) * sz)]
		var t0 := 1.0 - (b_ - FLOOR) / (TOP - FLOOR)
		_stone(Rect2(RAINBOW.position + Vector2(1, 208.0 * t0), Vector2(7, 208.0 * (b_ - a) / (TOP - FLOOR))), p, Vector3(-sx, 0, 0), Color(0.94, 0.94, 0.94), hue)
		if lod == 0:
			poly("", "plain", [Vector3(_x(a) * sx, a, SEAM * sz), Vector3((_x(a) - 1.0) * sx, a, SEAM * sz), Vector3((_x(b_) - 0.7) * sx, b_, SEAM * sz), Vector3(_x(b_) * sx, b_, SEAM * sz)], Vector3(0, 0, -sz), Color("4a5060"))
	# Broken tip
	var w := _x(TOP)
	var q := [Vector3(GAP * sx, TOP, w * sz), Vector3(w * sx, TOP, w * sz), Vector3(w * sx, TOP, SEAM * sz), Vector3(GAP * sx, TOP, SEAM * sz)]
	var e := [Vector3((w - 0.62) * sx, tip - 0.7, (w - 0.35) * sz), Vector3((w - 0.32) * sx, tip, (w - 0.35) * sz), Vector3((w - 0.32) * sx, tip - 0.3, (w - 0.85) * sz), Vector3((w - 0.62) * sx, tip - 1.0, (w - 0.85) * sz)]
	var outs := [Vector3(0, 0.2, sz), Vector3(sx, 0.2, 0), Vector3(0, 0.2, -sz), Vector3(-sx, 0.2, 0)]
	for k in 4:
		poly("", "plain", [q[k], q[(k + 1) % 4], e[(k + 1) % 4], e[k]], outs[k], [STORM_L, SLATE_, STORM, Color("a99cc4")][k])
	poly("", "plain", e, Vector3.UP, STORM_L.lightened(0.12))
	if lod == 2:
		return
	# Slabs that lean on it
	var list := [[0.9, 6.6, 0.55, 0.85], [2.7, 4.0, 0.7, 0.7], [1.3, 13.4, 0.30, 0.75], [0.7, 19.6, 0.24, 0.6], [2.3, 10.2, 0.42, 0.7], [1.5, 17.2, 0.2, 0.5], [3.4, 7.8, 0.5, 0.6], [2.9, 12.6, 0.34, 0.6]] if lod == 0 else [[1.1, 6.6, 0.55, 0.95]]
	for v: Array in list:
		_slab_on(sx, sz, v[0], v[1], v[2], v[3], true)
		_slab_on(sx, sz, v[0] + 0.25, v[1] * 1.12, v[2], v[3], false)


func _stone(cell: Rect2, p: Array, out: Vector3, col: Color, far: Color) -> void:
	if lod == 2:
		poly("", "plain", p, out, far)
	else:
		star_(cell, p, out, true, false, col)


## Slab against the front (or the side) of a corner. u: from the edge of the split, h: how high, d: how thick, w: half its width.
func _slab_on(sx: float, sz: float, u: float, h: float, d: float, w: float, front: bool) -> void:
	var at := func(a: float, y: float, o: float) -> Vector3:
		var r := _x(y)
		var k := minf((GAP if front else SEAM) + a, r + 0.12)
		return Vector3(k * sx, y, (r + o) * sz) if front else Vector3((r + o) * sx, y, k * sz)
	var out := Vector3(0, 0.1, sz) if front else Vector3(sx, 0.1, 0)
	var across := Vector3(sx, 0, 0) if front else Vector3(0, 0, sz)
	var u0 := maxf(0.02, u - w)
	var u1 := u + w
	var y0 := ROOT if h < 9.0 else h - 5.5
	var p := [at.call(u0, y0, d), at.call(u1, y0, d), at.call(u1, h - 0.9, d * 0.8), at.call(u0, h, d * 0.8)]
	var flip := (sx * sz < 0.0) == front
	star_(Rect2(ROUGH.position, Vector2(40, 144)), [p[1], p[0], p[3], p[2]] if flip else p, out, true, false, Color(1.25, 1.22, 1.14) if front else Color(1.05, 1.06, 1.08))
	poly("", "plain", [p[3], p[2], at.call(u1, h - 0.7, -0.1), at.call(u0, h + 0.2, -0.1)], Vector3.UP, STORM_L.lightened(0.08))
	poly("", "plain", [p[1], at.call(u1, y0, -0.1), at.call(u1, h - 0.7, -0.1), p[2]], across, SLATE_)
	poly("", "plain", [p[0], at.call(u0, y0, -0.1), at.call(u0, h + 0.2, -0.1), p[3]], -across, STORM.darkened(0.15))


func _lightning() -> void:
	for s: float in [1.0, -1.0]:
		var pts := []
		var n := 10 if lod == 0 else 5
		for i in n + 1:
			var y := lerpf(FLOOR + 0.1, TOP + 0.6, float(i) / n)
			pts.append(Vector3((0.42 if i % 2 == 0 else -0.42) * (1.0 if i > 0 and i < n else 0.0), y, (_x(y) - 0.75) * s))
		zap(pts, 0.17)
		if lod == 0:
			for i: int in [2, 4, 6, 8]:
				var a: Vector3 = pts[i]
				var d := 1.0 if i % 4 == 0 else -1.0
				zap([a, a + Vector3(0.35 * d, -0.9, 0.25 * s), a + Vector3(0.2 * d, -1.7, 0.45 * s)], 0.09, i < 7)
	if lod == 2:
		return
	var c := Vector3(0, 25.6, 0)
	var ends := [Vector3(3.6, 26.3, 1.6), Vector3(-3.7, 25.0, 1.8), Vector3(-2.7, 28.6, -0.4), Vector3(2.4, 29.0, -0.6), Vector3(2.7, 23.6, 2.6), Vector3(-2.9, 24.2, -2.5), Vector3(3.2, 24.6, -2.4)]
	for i in ends.size() if lod == 0 else 4:
		var e: Vector3 = ends[i]
		fork(c + (e - c).normalized() * 0.8, e, 5, 0.32, 40 + i, 0.14)
		if lod == 0:
			var m := c.lerp(e, 0.6)
			fork(m, m + (e - c).rotated(Vector3(0.3, 1, 0.2).normalized(), 0.8) * 0.4, 2, 0.15, 60 + i, 0.09, true)


func _jewel() -> void:
	turning = SPIN
	var n: int = [6, 5, 4][lod]
	var r := 0.95
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		var u := [polar(O_C, r, z, 24.6), polar(O_C, r, a, 24.6), polar(O_C, r, a, 26.9), polar(O_C, r, z, 26.9)]
		var top := Vector3(0, 28.6, 0)
		var low := Vector3(0, 23.1, 0)
		if lod == 2:
			poly("", "plain", u, out, Color("b483ea"))
			poly("", "plain", [u[3], u[2], top], out + Vector3.UP, Color("d6b4f6"))
			continue
		var at := func(v: Vector2) -> Vector2: return (GEM_.position + v) / 512.0
		var k := 6.0 if i % 2 == 0 else 14.0
		poly("", "nexussolid", u, out, Color.WHITE, [at.call(Vector2(k, 58)), at.call(Vector2(k + 20, 58)), at.call(Vector2(k + 20, 24)), at.call(Vector2(k, 24))])
		poly("", "nexussolid", [u[3], u[2], top], out + Vector3.UP, Color.WHITE, [at.call(Vector2(9, 22)), at.call(Vector2(30, 22)), at.call(Vector2(20, 5))])
		poly("", "nexussolid", [u[0], u[1], low], out - Vector3.UP, Color.WHITE, [at.call(Vector2(9, 60)), at.call(Vector2(30, 60)), at.call(Vector2(20, 76))])
	turning = 0.0


func _rocks() -> void:
	var list := [[-4.4, 5.6, 1.7, 2.3], [-6.6, 4.9, 1.3, 1.5], [-5.6, 2.9, 2.0, 3.0], [-6.4, 0.4, 1.5, 2.2], [-5.6, -2.2, 1.9, 2.6], [-5.2, -5.3, 2.1, 2.9], [-2.4, -5.8, 1.9, 2.4], [0.7, -5.9, 1.6, 1.9], [3.6, -5.8, 2.0, 2.8], [6.1, -3.7, 1.9, 3.0], [6.3, -0.7, 1.6, 2.1], [5.4, 1.9, 1.7, 2.5], [5.3, 4.2, 2.1, 2.9], [3.6, 6.3, 1.4, 1.7], [6.7, 6.2, 1.1, 1.1], [-3.2, 7.0, 0.8, 0.8], [6.7, -6.4, 1.1, 1.2], [-7.0, -3.9, 0.8, 0.9], [7.2, -1.9, 0.7, 0.8], [-7.2, 2.2, 0.7, 0.9], [-3.4, -7.2, 0.7, 0.8], [4.9, 7.2, 0.7, 0.7], [-5.2, 7.1, 0.75, 0.9], [7.2, 3.6, 0.7, 0.8], [-0.9, -7.2, 0.7, 0.7]]
	for i in list.size():
		var v: Array = list[i]
		if lod == 0 or (lod == 1 and v[2] > 1.4) or (lod == 2 and v[2] > 1.95):
			rock_(v[0], v[1], v[2], v[3])


func _entry() -> void:
	block("plain", -1.7, 1.7, ROOT, FLOOR, 1.5, 5.3, STORM, Color("c2a67c"))
	if lod < 2:
		block("plain", -1.1, 1.1, ROOT, FLOOR, -5.0, -1.5, STORM, STORM_L)
	var n: int = [7, 3, 1][lod]
	for i in n:
		block("plain", -1.45, 1.45, ROOT, FLOOR * (n - i) / (n + 1), 5.3 + 2.4 * i / n, 5.3 + 2.4 * (i + 1) / n, STORM, Color("b5a386").lerp(STORM_L, float(i) / n))
	for s: float in [-1.0, 1.0]:
		var x0 := 1.4 * s
		var x1 := 2.05 * s
		if lod < 2:
			var side := [Vector3(x1, ROOT, 4.6), Vector3(x1, ROOT, 7.8), Vector3(x1, 0.75, 7.8), Vector3(x1, 0.75, 7.2), Vector3(x1, 2.5, 5.4), Vector3(x1, 2.5, 4.6)]
			poly("", "plain", side, Vector3(s, 0, 0), STORM.darkened(0.08))
			poly("", "plain", side.map(func(v: Vector3) -> Vector3: return Vector3(x0, v.y, v.z)), Vector3(-s, 0, 0), STORM.darkened(0.15))
			for k: Array in [[1, 2, Vector3(0, 0, 1)], [2, 3, Vector3.UP], [3, 4, Vector3(0, 1, 1)], [4, 5, Vector3.UP]]:
				var a: Vector3 = side[k[0]]
				var b_: Vector3 = side[k[1]]
				poly("", "plain", [a, Vector3(x0, a.y, a.z), Vector3(x0, b_.y, b_.z), b_], k[2], STORM_L)
		fire_bowl(2.15 * s, 5.2, 2.9, 0.7)
	if lod == 0:       # two stones that lean beside the entrance
		for s: float in [-1.0, 1.0]:
			taper(Vector2(3.05 * s, 4.75), 0.5, 0.5, ROOT, 0.42, 0.34, 6.2, [NEEDLE], Color(1.05, 1.0, 0.92), STORM)
