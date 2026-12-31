extends NexusParts
## Storm Pylon: an obelisk split in two by a beam of lightning, rings of runes in its heart, its point torn off and floating.

const B := 5.7        # half the hall below
const WALL := 5.3
const Y1 := 21.5
const EYE_Y := 13.2
const EYE_R := 2.4
const GAP := 1.0


func layout() -> void:
	begin_nexus()
	_hall()
	_half(1.0)
	_half(-1.0)
	_heart()
	_point()
	for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		_pylon(s * 6.65)
	_porch()
	on_land(1, func() -> void: tuft(-4.6, 0, -7.0, 1.0))
	on_land(3, func() -> void: tuft(7.2, 0, 3.6, 1.0))


func _hall() -> void:
	for i in 4:
		at_place(0, 0, 90.0 * i, func() -> void:
			var f := frame(Vector2(-B, B), Vector2(B, B), Vector2.ZERO)
			var w := B * 2.0
			var tint := Color(0.86, 0.90, 0.94)
			if lod == 2:
				poly("", "plain", [P(f, 0, ROOT, 0), P(f, w, ROOT, 0), P(f, w, WALL, 0), P(f, 0, WALL, 0)], f.n, STORM)
			else:
				poly("", "plain", [P(f, 0, ROOT, 0.3), P(f, w, ROOT, 0.3), P(f, w, 1.0, 0.3), P(f, 0, 1.0, 0.3)], f.n, STORM)
				poly("", "plain", [P(f, 0, 1.0, 0.3), P(f, w, 1.0, 0.3), P(f, w, 1.3, 0), P(f, 0, 1.3, 0)], f.n + Vector3.UP, STORM_L)
				var n := 4 if lod == 0 else 2
				for k in n:
					star_(RIFT_BRICK if lod == 0 else RIFT_BRICK, [P(f, w * k / n, 1.0, 0), P(f, w * (k + 1) / n, 1.0, 0), P(f, w * (k + 1) / n, WALL, 0), P(f, w * k / n, WALL, 0)], f.n, true, false, tint)
			poly("", "plain", [P(f, -0.3, WALL, 0.3), P(f, w + 0.3, WALL, 0.3), P(f, w + 0.3, WALL + 0.6, 0.3), P(f, -0.3, WALL + 0.6, 0.3)], f.n, STORM_L.darkened(0.06))
			if lod == 0:
				poly("", "plain", [P(f, 0, WALL - 0.3, 0), P(f, w, WALL - 0.3, 0), P(f, w, WALL, 0.3), P(f, 0, WALL, 0.3)], f.n - Vector3.UP, STORM.darkened(0.3))
				for k in range(1, 6):       # joints of the coping
					var u := w * k / 6.0
					poly("", "plain", [P(f, u, WALL, 0.32), P(f, u + 0.1, WALL, 0.32), P(f, u + 0.1, WALL + 0.6, 0.32), P(f, u, WALL + 0.6, 0.32)], f.n, STORM.darkened(0.3))
			for x: float in [-3.65, 3.65]:
				if lod < 2:
					at_place(x, 0, 0, func() -> void: storm_pier(0.5, B, 7.2, 1.7, 6.4, 3.3, STORM_L.darkened(0.08))))
	poly("", "plain", [Vector3(-B - 0.3, WALL + 0.6, B + 0.3), Vector3(B + 0.3, WALL + 0.6, B + 0.3), Vector3(B + 0.3, WALL + 0.6, -B - 0.3), Vector3(-B - 0.3, WALL + 0.6, -B - 0.3)], Vector3.UP, STORM_L)


func _wide(y: float) -> float:
	return lerpf(4.7, 2.15, (y - WALL) / (Y1 - WALL))


func _deep(y: float) -> float:
	return lerpf(4.0, 1.5, (y - WALL) / (Y1 - WALL))


func _gap(y: float) -> float:
	var d := absf(y - EYE_Y)
	return maxf(GAP, sqrt(maxf(0.0, EYE_R * EYE_R - d * d)))


func _half(s: float) -> void:
	var y0 := WALL + 0.5
	var rows: Array = [[y0, 8.4, EYE_Y - 2.18, EYE_Y - 1.35, EYE_Y, EYE_Y + 1.35, EYE_Y + 2.18, 18.2, Y1], [y0, EYE_Y - 2.18, EYE_Y, EYE_Y + 2.18, Y1], [y0, EYE_Y, Y1]][lod]
	var m := rows.size() - 1
	for j in m:
		var a: float = rows[j]
		var b_: float = rows[j + 1]
		for f: float in [1.0, -1.0]:
			var p := [Vector3(_wide(a) * s, a, _deep(a) * f), Vector3(_gap(a) * s, a, _deep(a) * f), Vector3(_gap(b_) * s, b_, _deep(b_) * f), Vector3(_wide(b_) * s, b_, _deep(b_) * f)]
			if s * f > 0.0:
				p = [p[1], p[0], p[3], p[2]]
			_row(FACE_R if s * f > 0.0 else FACE_L, p, a, b_, Vector3(0, 0.15, f), Color(1.12, 1.12, 1.12))
		var i := [Vector3(_gap(a) * s, a, _deep(a) * s), Vector3(_gap(a) * s, a, -_deep(a) * s), Vector3(_gap(b_) * s, b_, -_deep(b_) * s), Vector3(_gap(b_) * s, b_, _deep(b_) * s)]
		var mid := (a + b_) / 2.0
		var tilt := 0.0 if absf(mid - EYE_Y) > EYE_R else (EYE_Y - mid) * 0.6
		_row(Rect2(BEAM.position + Vector2(20, 0), Vector2(18, 208)), i, a, b_, Vector3(-s, tilt, 0), Color(0.86, 0.92, 0.96), Color("a9c6cc"))
	# The carved side, in fewer pieces
	var cut: Array = [y0, 13.2, Y1] if lod == 0 else [y0, Y1]
	for j in cut.size() - 1:
		var a: float = cut[j]
		var b_: float = cut[j + 1]
		_row(CARVED_, [Vector3(_wide(a) * s, a, _deep(a) * s), Vector3(_wide(a) * s, a, -_deep(a) * s), Vector3(_wide(b_) * s, b_, -_deep(b_) * s), Vector3(_wide(b_) * s, b_, _deep(b_) * s)], a, b_, Vector3(s, 0.2, 0), Color.WHITE)
	# Broken top: higher towards the gap, with a notch
	var w := _wide(Y1)
	var d := _deep(Y1)
	var h := 1.7
	for f: float in [1.0, -1.0]:
		var z0 := 0.22 * f
		var z1 := d * f
		var e := h * (1.0 if f * s > 0.0 else 0.72)
		poly("", "plain", [Vector3(w * s, Y1, z1), Vector3(GAP * s, Y1, z1), Vector3(GAP * s, Y1 + e, z1 * 0.86), Vector3((GAP + 0.45) * s, Y1 + e, z1 * 0.86)], Vector3(0, 0.2, f), SLATE_)
		poly("", "plain", [Vector3(w * s, Y1, z0), Vector3(w * s, Y1, z1), Vector3((GAP + 0.45) * s, Y1 + e, z1 * 0.86), Vector3((GAP + 0.45) * s, Y1 + e, z0)], Vector3(s, 1, 0), STORM_L)
		poly("", "plain", [Vector3(GAP * s, Y1, z0), Vector3(GAP * s, Y1, z1), Vector3(GAP * s, Y1 + e, z1 * 0.86), Vector3(GAP * s, Y1 + e, z0)], Vector3(-s, 0, 0), Color("a9c6cc"))
		poly("", "plain", [Vector3(GAP * s, Y1 + e, z0), Vector3(GAP * s, Y1 + e, z1 * 0.86), Vector3((GAP + 0.45) * s, Y1 + e, z1 * 0.86), Vector3((GAP + 0.45) * s, Y1 + e, z0)], Vector3.UP, STORM_L.lightened(0.1))
		if lod < 2:
			poly("", "plain", [Vector3(w * s, Y1, z0), Vector3(GAP * s, Y1, z0), Vector3(GAP * s, Y1 + e, z0), Vector3((GAP + 0.45) * s, Y1 + e, z0)], Vector3(0, 0, -f), SLATE_.darkened(0.2))
	if lod == 2:
		return
	for f: float in [1.0, -1.0]:       # half a ring of iron round the opening
		var n := 6 if lod == 0 else 2
		for i in n:
			var a := lerpf(-62.0, 62.0, float(i) / n)
			var z := lerpf(-62.0, 62.0, float(i + 1) / n)
			var v := func(r: float, e: float, o: float) -> Vector3:
				var y := EYE_Y + r * sin(deg_to_rad(e))
				return Vector3(r * cos(deg_to_rad(e)) * s, y, (_deep(y) + o) * f)
			star_(part_of(RUNES_B, 0.25 * (i % 4), 0.25 * (i % 4) + 0.25), [v.call(EYE_R + 0.45, a, 0.16), v.call(EYE_R + 0.45, z, 0.16), v.call(EYE_R - 0.05, z, 0.16), v.call(EYE_R - 0.05, a, 0.16)], Vector3(0, 0.1, f))
			if lod == 0:
				poly("", "plain", [v.call(EYE_R + 0.45, a, 0.16), v.call(EYE_R + 0.45, z, 0.16), v.call(EYE_R + 0.45, z, -0.1), v.call(EYE_R + 0.45, a, -0.1)], Vector3(s, 0, 0), HORN_L)
				poly("", "plain", [v.call(EYE_R - 0.05, a, 0.16), v.call(EYE_R - 0.05, z, 0.16), v.call(EYE_R - 0.05, z, -0.3), v.call(EYE_R - 0.05, a, -0.3)], Vector3(-s, 0, 0), HORN)


## One row of a face whose picture runs from the hall to the top.
func _row(cell: Rect2, p: Array, a: float, b_: float, out: Vector3, col: Color, far := SLATE_) -> void:
	if lod == 2:
		poly("", "plain", p, out, Color("b2ae9c") if cell == CARVED_ else far)
		return
	var y0 := WALL + 0.5
	var t0 := 1.0 - (b_ - y0) / (Y1 - y0)
	var t1 := 1.0 - (a - y0) / (Y1 - y0)
	star_(Rect2(cell.position + Vector2(0, cell.size.y * t0), Vector2(cell.size.x, cell.size.y * (t1 - t0))), p, out, true, false, col)


## Beam and rings.
func _heart() -> void:
	var n: int = [6, 4, 3][lod]
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var p := [polar(O_C, 0.42, z, WALL + 0.6), polar(O_C, 0.42, a, WALL + 0.6), polar(O_C, 0.3, a, Y1 + 1.4), polar(O_C, 0.3, z, Y1 + 1.4)]
		if lod == 2:
			poly("", "plain", p, polar(O_C, 1.0, (a + z) / 2.0), Color("d6f4fc"))
		else:
			star_(Rect2(BEAM.position, Vector2(18, 208)), p, polar(O_C, 1.0, (a + z) / 2.0))
	fork(Vector3(0.3, WALL + 0.6, 0.5), Vector3(-0.1, Y1 + 1.2, 0.5), 9, 0.36, 3, 0.15)
	fork(Vector3(-0.2, WALL + 0.6, -0.5), Vector3(0.1, Y1 + 1.2, -0.5), 9, 0.36, 5, 0.15)
	for v: Array in [[1.15, EYE_Y - 2.35, 0.5], [1.85, EYE_Y - 0.3, 0.6], [1.05, EYE_Y + 1.95, 0.5]]:
		if lod < 2:
			rune_ring(v[0] - 0.22, v[0], v[1], v[2], false)


func _point() -> void:
	var y := Y1 + 3.3
	taper(O_C, 1.15, 1.0, y, 0.0, 0.0, y + 4.6, [], Color.WHITE, STORM)
	if lod < 2:       # rough picture on the broad part
		taper(O_C, 1.17, 1.02, y - 0.02, 0.62, 0.54, y + 2.15, [ROUGH], Color(1.15, 1.12, 1.05), STORM)
	for k in 4:       # torn underside
		var s := [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]
		var a: Vector2 = s[k] * Vector2(1.15, 1.0)
		var b_: Vector2 = s[(k + 1) % 4] * Vector2(1.15, 1.0)
		poly("", "plain", [v3(a, y), v3(b_, y), Vector3(0.2, y - 0.8, 0)], v3(a + b_, -1.0), SLATE_.darkened(0.12 * (k % 2)))
	if lod == 2:
		return
	var m := Vector3(0, y - 1.5, 0)
	pole(m - Vector3(0, 1.1, 0), m, 0.0, 0.62, 5 if lod == 0 else 4, SLATE_)
	pole(m, m + Vector3(0, 0.45, 0), 0.62, 0.3, 5 if lod == 0 else 4, STORM_L, true)
	if lod == 0:
		pole(Vector3(1.0, y - 0.9, 0.3), Vector3(1.15, y - 0.4, 0.3), 0.2, 0.0, 4, STORM)
	fork(Vector3(1.0, y + 0.4, 0.4), Vector3(1.9, Y1 + 0.6, 0.7), 5, 0.4, 11, 0.15)
	fork(Vector3(-1.0, y + 0.4, 0.2), Vector3(-1.9, Y1 + 0.6, 0.7), 5, 0.4, 12, 0.15)
	fork(Vector3(0.3, y + 0.3, -1.0), Vector3(1.6, Y1 + 0.5, -1.2), 5, 0.4, 14, 0.13)
	if lod == 0:
		fork(Vector3(-0.9, y + 2.2, 0.5), Vector3(-1.3, y - 0.4, 1.0), 4, 0.3, 15, 0.10)
		fork(Vector3(0.7, y + 2.0, 0.5), Vector3(1.3, y + 0.2, 1.0), 4, 0.3, 16, 0.10)


func _pylon(c: Vector2) -> void:
	var s := Vector2(signf(c.x), signf(c.y))
	if lod < 2 or c.y > 0.0:
		taper(c, 1.25, 1.25, ROOT, 1.15, 1.15, 1.6, [], Color.WHITE, STORM)
	if lod == 0:
		taper(c, 1.0, 1.0, 1.6, 0.86, 0.86, 2.2, [], Color.WHITE, STORM_L)
	taper(c, 0.82, 0.82, 1.6 if lod < 2 or c.y > 0.0 else ROOT, 0.68, 0.68, 6.7, [INLAY_], Color(1.0, 1.0, 1.0), STORM)
	if lod < 2:
		taper(c, 0.88, 0.88, 6.6, 0.84, 0.84, 7.0, [], Color.WHITE, STORM_L)
		taper(c, 0.60, 0.60, 7.0, 0.50, 0.50, 8.9, [INLAY_S], Color.WHITE, STORM)
	if lod == 0:
		taper(c, 0.66, 0.66, 8.85, 0.62, 0.62, 9.15, [], Color.WHITE, STORM_L)
	taper(c, 0.50, 0.50, 6.7 if lod == 2 else 8.9, 0.0, 0.0, 11.0, [], Color.WHITE, STORM_L.lightened(0.06))
	fork(Vector3(c.x - s.x * 0.3, 10.0, c.y - s.y * 0.3), Vector3(s.x * 3.6, 10.6, s.y * 3.2), 6, 0.45, int(20 + c.x * 3.0 + c.y), 0.13)


func _porch() -> void:
	var z := B
	for s: float in [-1.0, 1.0]:      # two piers with horns that lean towards the obelisk
		var x0 := minf(1.5 * s, 2.75 * s)
		var x1 := maxf(1.5 * s, 2.75 * s)
		block("plain", x0, x1, ROOT, 6.2, z - 1.0, z + 1.0, STORM_L.darkened(0.03), STORM_L)
		var inner := 1.5 * s
		for q: Array in [[z + 1.0, 1.0], [z - 0.4, -1.0]]:
			poly("", "plain", [Vector3(x0, 6.2, q[0]), Vector3(x1, 6.2, q[0]), Vector3(1.75 * s, 7.2, q[0] - 0.15 * q[1]), Vector3(inner, 9.0, q[0] - 0.25 * q[1])], Vector3(0, 0, q[1]), STORM_L)
		poly("", "plain", [Vector3(inner, 6.2, z + 1.0), Vector3(inner, 6.2, z - 0.4), Vector3(inner, 9.0, z - 0.15), Vector3(inner, 9.0, z + 0.75)], Vector3(-s, 0, 0), STORM)
		poly("", "plain", [Vector3(2.75 * s, 6.2, z + 1.0), Vector3(2.75 * s, 6.2, z - 0.4), Vector3(1.75 * s, 7.2, z - 0.25), Vector3(1.75 * s, 7.2, z + 0.85)], Vector3(s, 1, 0), STORM_L.lightened(0.08))
		poly("", "plain", [Vector3(1.75 * s, 7.2, z + 0.85), Vector3(1.75 * s, 7.2, z - 0.25), Vector3(inner, 9.0, z - 0.15), Vector3(inner, 9.0, z + 0.75)], Vector3(s, 0.4, 0), STORM_L)
		if lod == 0:
			for y: float in [1.6, 2.9, 4.3, 5.5]:
				poly("", "plain", [Vector3(x0, y, z + 1.02), Vector3(x1, y, z + 1.02), Vector3(x1, y + 0.1, z + 1.02), Vector3(x0, y + 0.1, z + 1.02)], Vector3(0, 0, 1), STORM.darkened(0.3))
		fire_bowl(2.45 * s, 7.2, 1.35, 0.68)
	if lod < 2:
		block("plain", -1.5, 1.5, 5.4, 6.3, z - 0.6, z + 0.7, STORM_L, STORM_L.lightened(0.1))
	block("plain", -1.5, 1.5, ROOT, 0.8, z - 0.5, z + 1.0, STORM, STORM_L)
	if lod == 2:
		poly("", "plain", [Vector3(-1.1, 0.8, z + 0.3), Vector3(1.1, 0.8, z + 0.3), Vector3(1.1, 3.6, z + 0.3), Vector3(0, 5.0, z + 0.3), Vector3(-1.1, 3.6, z + 0.3)], Vector3(0, 0, 1), NIGHT_)
		return
	poly("", "plain", [Vector3(-1.5, 0.8, z + 0.28), Vector3(1.5, 0.8, z + 0.28), Vector3(1.5, 5.4, z + 0.28), Vector3(-1.5, 5.4, z + 0.28)], Vector3(0, 0, 1), STORM)
	star_(DARK_WAY, [Vector3(-1.45, 0.8, z + 0.36), Vector3(1.45, 0.8, z + 0.36), Vector3(1.45, 5.4, z + 0.36), Vector3(-1.45, 5.4, z + 0.36)], Vector3(0, 0, 1), false)
	var n := 3 if lod == 0 else 1
	for i in n:
		block("plain", -1.7, 1.7, ROOT, 0.8 * (n - i) / (n + 1), z + 1.0 + 1.2 * i / n, z + 1.0 + 1.2 * (i + 1) / n, STORM, STORM_L.lightened(0.05))
