extends HallParts
## Mansion: a fortified town house of yellow stone, two wings around a round-cornered court, with a brick forge.

const H := 7.6
const OCHRE := Color(1.04, 0.84, 0.52)
const TRIM := Color("b8ad99")
const LIP: Array[float] = [0.22, 0.22, -0.22, 0.22, 0.09, 0.09, 0.09, 0.09] ## how far the parapet sticks out at each corner
const CAP := Color("d8ad62")


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	# Court with a rounded corner; the ground follows the wings
	var rim := PackedVector2Array([Vector2(-1.3, 3.55)])
	rim.append_array(arc_points(Vector2(0.9, 1.15), 2.5, 90, 0, 4))
	var court := rim.duplicate()
	court.append(Vector2(3.4, -0.7))
	court.append(Vector2(-1.4, -0.7))
	yard(court, 0.12, "paving", Color(0.92, 0.88, 0.82), TRIM.darkened(0.1))
	# The L: left wing forward, back wing to the right
	var ell := PackedVector2Array([Vector2(-3.4, 1.6), Vector2(-1.2, 1.6), Vector2(-1.2, -0.7), Vector2(3.1, -0.7), Vector2(3.1, -2.9), Vector2(2.6, -3.4), Vector2(-2.9, -3.4), Vector2(-3.4, -2.9)])
	var f: Array[Dictionary] = []
	var inside := [Vector2(-2.3, 0), Vector2(-2.3, 0), Vector2(0, -2), Vector2(0, -2), Vector2(0, -2), Vector2(0, -2), Vector2(0, -2), Vector2(-2, -2)]
	for i in 8:
		var w := frame(ell[i], ell[(i + 1) % 8], inside[i])
		f.append(w)
		var e0: float = LIP[i]
		var e1: float = LIP[(i + 1) % 8]
		wall("fieldstone", w, DEEP, 0.95, Color(1.05, 1.02, 0.98), 0.0, NAN, 0.06)
		wall("stone", w, 0.95, H - 0.5, OCHRE)
		pic(part_of(CORBELS, 0.0, minf(1.0, w.len / 4.2)), [P(w, 0, H - 0.6, 0.02), P(w, w.len, H - 0.6, 0.02), P(w, w.len + e1, H, 0.22), P(w, -e0, H, 0.22)], w.n, false, "solid", Color(1.0, 0.97, 0.9))
		wall("stone", w, H, H + 0.4, OCHRE, -e0, w.len + e1, 0.22)
		parapet(w, H, 0.4, -0.18, 0.22, CAP, e0, e1)
		if w.len > 1.0 and fine:
			for u: float in [0.0, w.len]:
				if i == 1 and u > 0.0 or i == 2 and u == 0.0:
					continue
				var s := 1.0 if u == 0.0 else -1.0
				quad("quoins", Rect2(0, 0, 1, 1.75), [P(w, u, 0.9, 0.04), P(w, u + 0.5 * s, 0.9, 0.04), P(w, u + 0.5 * s, H - 0.5, 0.04), P(w, u, H - 0.5, 0.04)], w.n, Color(0.80, 0.78, 0.75))
	# Roof terrace and battlement
	var idx := Geometry2D.triangulate_polygon(ell)
	for i in range(0, idx.size(), 3):
		var t := [ell[idx[i]], ell[idx[i + 1]], ell[idx[i + 2]]]
		poly("", "paving", t.map(func(v: Vector2) -> Vector3: return v3(v, H + 0.02)), Vector3.UP, Color(0.86, 0.83, 0.78), t.map(func(v: Vector2) -> Vector2: return v / 3.0))
	for i: int in [0, 1, 2, 3, 5, 7]:
		var w := f[i]
		var n: int = [2, 2, 4, 2, 0, 5, 0, 4][i]
		if not fine:
			n = maxi(1, n * 2 / 3)
		var a := P(w, 0, 0, 0.04)
		var e := P(w, w.len, 0, 0.04)
		merlons(Vector2(a.x, a.z), Vector2(e.x, e.z), H + 0.35, n, 0.5, 0.4, CAP)
	# Front of the left wing, and its side to the court with the balcony
	for u: float in [0.45, 1.25]:
		on_wall(SLIT, f[0], u, u + 0.55, 4.6, 5.9, 0.06)
	hall(TWIN, f[1], 0.45, 1.95, 4.1, 6.5, 0.05)
	on_wall(SLIT, f[1], 0.3, 0.85, 1.6, 2.9, 0.06)
	block("wood", -1.2, -0.55, 3.85, 4.05, -0.6, 1.4, LOG, Color.WHITE, "wood")
	var rl := frame(Vector2(-0.58, 1.4), Vector2(-0.58, -0.6), Vector2(-3, 0))
	on_wall(part_of(RAILING, 0, 0.7), rl, 0, rl.len, 4.0, 4.9, 0.0, "extras", true)
	var re := frame(Vector2(-1.2, 1.38), Vector2(-0.58, 1.38), Vector2(-1, 0))
	on_wall(part_of(RAILING, 0, 0.25), re, 0, re.len, 4.0, 4.9, 0.0, "extras", true)
	# Front of the back wing: the door, windows above
	hall(GATE, f[2], 0.55, 2.35, 0.1, 2.6, 0.08)
	hall(TWIN, f[2], 0.95, 2.15, 4.5, 6.3, 0.05)
	hall(TWIN, f[3], 0.6, 1.7, 4.3, 6.1, 0.05)
	# Back and left
	for u: float in [0.6, 3.9]:
		hall(TWIN, f[5], u, u + 1.1, 4.4, 6.1, 0.05)
	hall(GATE, f[5], 1.95, 3.55, 0.0, 2.4, 0.08)
	hall(SWORDS, f[5], 0.35, 1.6, 0.9, 2.1, 0.1)
	hall(HORNED, f[5], 2.3, 3.2, 3.3, 4.3, 0.08)
	hall(TWIN, f[7], 1.0, 2.1, 4.4, 6.1, 0.05)
	hall(LIGHT, f[7], 2.7, 3.5, 1.7, 2.9, 0.05, true)
	ivy(f[7], 0.7, 0.9, 5.6, 0.5, 5)
	# Low guard room on the right, with cloth banners
	var g := room(1.55, 3.6, -1.6, 1.0)
	for i: int in [0, 1, 3]:
		wall("fieldstone", g[i], DEEP, 0.95, Color(1.05, 1.02, 0.98), 0.0, NAN, 0.04)
		wall("stone", g[i], 0.95, 3.7, OCHRE)
	wall("stone", g[2], DEEP, 3.7, OCHRE, 0.0, 0.5)
	poly("", "paving", [Vector3(1.55, 3.5, 1.0), Vector3(3.6, 3.5, 1.0), Vector3(3.6, 3.5, -1.6), Vector3(1.55, 3.5, -1.6)], Vector3.UP, Color(0.86, 0.83, 0.78))
	merlons(Vector2(1.6, 0.84), Vector2(3.55, 0.84), 3.65, 2, 0.5, 0.36, CAP)
	merlons(Vector2(3.44, 0.9), Vector2(3.44, -1.6), 3.65, 3, 0.5, 0.36, CAP)
	merlons(Vector2(1.7, 0.8), Vector2(1.7, -0.7), 3.65, 2, 0.5, 0.36, CAP)
	hall(GATE, f[2], 3.1, 4.1, 3.5, 5.4, 0.06)
	for u: float in [0.45, 1.5]:
		_cloth(g[1], u, 0.6, 1.3, 3.2)
	hall(STEEL_SHIELD, g[0], 0.6, 1.5, 1.3, 2.2, 0.08)
	# Brick wall around the court, with a gap at the forge
	for i in 4:
		var w := frame(rim[i + 1], rim[i + 2] if i + 2 < rim.size() else Vector2(3.4, 1.0), Vector2(0.9, 1.1))
		if i == 3:
			w = frame(rim[4], Vector2(3.4, 1.0), Vector2(0.9, 1.1))
		wall("brick", w, DEEP * 0.5, 0.95, Color(0.95, 0.88, 0.85))
		poly("", "plain", [P(w, 0, 0.1, -0.3), P(w, w.len, 0.1, -0.3), P(w, w.len, 0.95, -0.3), P(w, 0, 0.95, -0.3)], -w.n, Color("9c5a45"))
		poly("", "plain", [P(w, -0.05, 0.96, 0.08), P(w, w.len + 0.05, 0.96, 0.08), P(w, w.len, 0.96, -0.36), P(w, 0, 0.96, -0.36)], Vector3.UP, TRIM.lightened(0.15))
	block("brick", 0.6, 1.15, DEEP * 0.5, 1.3, 3.3, 3.85, Color(0.95, 0.88, 0.85), TRIM.lightened(0.15))
	# Forge: a brick dome with a copper pipe
	var o := Vector3(-2.35, 0, 2.6)
	var s := 8 if fine else 5
	pole(o + Vector3(0, DEEP, 0), o + Vector3(0, 0.9, 0), 1.05, 1.0, s, TRIM.darkened(0.1))
	for q: Array in [[0.9, 2.2, 0.98, 0.9], [2.2, 3.0, 0.9, 0.5]]:
		for i in s:
			var a0 := TAU * (i + 0.5) / s
			var a1 := TAU * (i + 1.5) / s
			var p0 := Vector3(cos(a0), 0, sin(a0))
			var p1 := Vector3(cos(a1), 0, sin(a1))
			var y0 := Vector3(0, q[0], 0)
			var y1 := Vector3(0, q[1], 0)
			poly("", "brick", [o + p1 * q[2] + y0, o + p0 * q[2] + y0, o + p0 * q[3] + y1, o + p1 * q[3] + y1], p0 + p1 + Vector3(0, 0.3, 0), Color(1.0, 0.9, 0.86), [Vector2(i * 0.5, 0.7), Vector2(i * 0.5 + 0.5, 0.7), Vector2(i * 0.5 + 0.46, 0), Vector2(i * 0.5 + 0.04, 0)])
	poly("", "plain", range(s).map(func(i: int) -> Vector3: return o + Vector3(cos(TAU * (i + 0.5) / s) * 0.5, 3.0, sin(TAU * (i + 0.5) / s) * 0.5)), Vector3.UP, TRIM)
	pic(OVEN, [o + Vector3(1.0, 0.6, 0.62), o + Vector3(1.0, 0.6, -0.62), o + Vector3(0.98, 2.0, -0.62), o + Vector3(0.98, 2.0, 0.62)], Vector3.RIGHT, false, "villasolid")
	pole(o + Vector3(0, 2.9, 0), o + Vector3(0, 3.7, -0.15), 0.26, 0.26, 5, BRASS)
	pole(o + Vector3(0, 3.6, 0), o + Vector3(0, 4.1, -1.1), 0.26, 0.26, 5, BRASS.lightened(0.08))
	# Racks on the roof and in the court
	for q: Array in [[Vector2(-3.0, 0.9), Vector2(-3.0, -0.6), SWORDS], [Vector2(2.2, -2.6), Vector2(0.8, -2.6), POLEARMS]]:
		var w := frame(q[0], q[1], Vector2(10, -10))
		hall(q[2], w, 0, w.len, H + 0.05, H + 1.6, 0.0, false, true)
	var k := frame(Vector2(0.4, 2.3), Vector2(1.6, 1.9), Vector2(0, -4))
	hall(SWORDS, k, 0, k.len, 0.1, 1.2, 0.0, false, true)
	if not fine:
		return
	barrel(Vector3(-0.85, 0.1, 0.95), 0.28, 0.7)
	barrel(Vector3(1.2, 0.1, -0.35), 0.28, 0.7)
	lamp(Vector3(-0.85, 2.3, -0.55))
	lamp(Vector3(1.35, 2.3, -0.55))


## Plain red cloth with a gold hem.
func _cloth(w: Dictionary, u: float, wide: float, y0: float, y1: float) -> void:
	var red := Color("a8322f")
	poly("", "plain", [P(w, u, y0 + 0.25, 0.07), P(w, u + wide / 2, y0, 0.07), P(w, u + wide, y0 + 0.25, 0.07), P(w, u + wide, y1, 0.07), P(w, u, y1, 0.07)], w.n, Color("d0a24a"))
	poly("", "plain", [P(w, u + 0.07, y0 + 0.36, 0.09), P(w, u + wide / 2, y0 + 0.13, 0.09), P(w, u + wide - 0.07, y0 + 0.36, 0.09), P(w, u + wide - 0.07, y1 - 0.08, 0.09), P(w, u + 0.07, y1 - 0.08, 0.09)], w.n, red)


func _far() -> void:
	var sand := Color("c9a45e")
	block("plain", -3.4, -1.2, DEEP, H + 0.7, -3.4, 1.6, sand, Color("a89d8a"))
	block("plain", -1.2, 3.1, DEEP, H + 0.7, -3.4, -0.7, sand, Color("a89d8a"))
	block("plain", 1.55, 3.6, DEEP, 4.0, -1.0, 1.0, sand, Color("a89d8a"))
	for q: Array in [[-3.1, 1.25], [-1.5, 1.25], [-3.1, -3.1], [2.8, -3.1], [2.8, -1.0], [-0.2, -3.1]]:
		block("plain", q[0] - 0.35, q[0] + 0.35, H + 0.7, H + 1.2, q[1] - 0.3, q[1] + 0.3, CAP, CAP)
	pole(Vector3(-2.35, DEEP, 2.6), Vector3(-2.35, 3.0, 2.6), 1.1, 0.6, 5, Color("a5573f"), true)
	var c := arc_points(Vector2(0.9, 1.15), 2.5, 90, 0, 2)
	c.append(Vector2(3.4, -0.7))
	c.append(Vector2(-1.3, -0.7))
	c.append(Vector2(-1.3, 3.55))
	yard(c, 0.5, "plain", Color("bdb09a"), Color("9c5a45"))
