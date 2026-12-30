extends MillParts
## Magic Mill: a half-timbered mill house with a great water wheel at one end and a round tower at the other, whose sails turn above the roof.

const T := Vector2(-4.7, 1.7)     # the tower
const H := 4.5
const EAVE := 7.6
const RIDGE := 12.2


func layout() -> void:
	free = true
	var fine := lod == 0
	var w := room(-4.0, 4.3, -5.6, 1.2)
	for f in w:
		mason(f, 0, H, GREY_WALL)
		beam_(f, H - 0.2, 0.45)
	corner(w[1], 0, H - 0.1, Color(0.95, 0.95, 0.95))
	corner(w[3], 0, H - 0.1, Color(0.95, 0.95, 0.95), true, false)
	storey(-4.0, 4.3, -5.6, 1.2, H, EAVE, ["BLBL", "BLB", "LBLB", "BLB"])
	for i: int in [1, 3]:
		if lod < 2:
			gable(LIT_GABLE, "barrackssolid", w[i], EAVE, RIDGE)
		else:
			poly("", "plain", [P(w[i], 0, EAVE, 0), P(w[i], w[i].len, EAVE, 0), P(w[i], w[i].len / 2, RIDGE, 0)], w[i].n, Color("c4ab86"))
	if lod < 2:
		ridged(-4.0, 4.3, -5.6, 1.2, EAVE, RIDGE, true, MOSS_TILES, 0.55, [-1.0, 1.0], OAK_B, 2, "millsolid", Color("9a6848"))
	else:
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(-4.5, 6.9, -2.2 + 3.95 * s), Vector3(4.85, 6.9, -2.2 + 3.95 * s), Vector3(4.85, RIDGE, -2.2), Vector3(-4.5, RIDGE, -2.2)], Vector3(0, 1, s), Color("8a6a4c"))
	stack(3.1, -2.9, 10.4, 14.4, 0.7)
	for q: Array in [[-0.6, 0.65, 0.0], [2.4, 0.65, 0.0], [0.6, -5.05, 180.0]]:
		if lod < 2:
			at_place(q[0], q[1], q[2], func() -> void:
				var r := room(-0.95, 0.95, -2.0, 0.0)
				on_m(Rect2(LIT_DORMER.position + Vector2(0, 30), LIT_DORMER.size - Vector2(0, 30)), r[0], 0.95, 1.9, 7.9, 9.5, 0.0, true)
				gable(Rect2(LIT_DORMER.position, Vector2(64, 30)), "barrackssolid", r[0], 9.5, 10.7)
				for i: int in [1, 3]:
					poly("", "plain", [P(r[i], 0, 7.9, 0), P(r[i], 2.0, 7.9, 0), P(r[i], 2.0, 9.5, 0), P(r[i], 0, 9.5, 0)], r[i].n, Color("d9c7a2"))
				ridged(-0.95, 0.95, -2.6, 0.0, 9.5, 10.7, false, Rect2(MOSS_TILES.position, MOSS_TILES.size * 0.5), 0.3, [1.0], OAK_B, 1, "millsolid", Color("9a6848")))
	_tower(fine)
	# The wheel
	turning = 23.0
	water_wheel(5.0, 6.5, 3.9, -2.2, 3.8)
	turning = 0.0
	if lod == 2:
		return
	pool_(Vector2(5.95, -1.9), 1.95, 5.3, 0.75)
	axle_pier(6.75, 7.75, -2.2, 1.0, 3.6)
	pour([Vector3(0, 3.6, 1.45), Vector3(0, 2.6, 1.85), Vector3(0, 0.45, 2.1)], 5.15, 6.35)
	crossed(Rect2(FALLS.position + Vector2(0, FALLS.size.y - 24), Vector2(FALLS.size.x, 24)), Vector3(5.75, 0.4, 2.15), 1.9, 0.5, 20.0, "bath")
	# Doors and windows
	on_m(STRAP_DOOR, w[0], 6.9, 1.9, 0.0, 3.1, 0.06)
	on_m(SMALL_WINDOW, w[0], 5.2, 1.0, 2.5, 3.9)
	on_m(SMALL_WINDOW, w[0], 3.0, 1.0, 2.9, 4.2)
	on_m(SMALL_WINDOW, w[2], 1.6, 1.05, 1.9, 3.4)
	on_m(SMALL_WINDOW, w[2], 4.2, 1.05, 1.9, 3.4)
	on_m(STRAP_DOOR, w[3], 2.0, 1.9, 0.0, 3.1, 0.06)
	on_m(SMALL_WINDOW, w[3], 3.7, 1.0, 1.9, 3.3)
	prop_(w[2], 0.45, 4.0, 0.8, 1.0)
	prop_(w[2], 5.6, 4.6, 0.8, 1.0)
	ivy(w[3], 1.0, 0.0, 6.0, 0.5, 6)
	ivy(w[2], 7.2, 0.0, 5.6, 0.55, 6)
	_around(fine)


func _tower(fine: bool) -> void:
	var n := 8 if lod < 2 else 6
	var turn := 22.5 if lod < 2 else 0.0
	if lod == 2:
		cone(T, 2.55, 2.3, ROOT, 10.6, n, Color("a5a39d"), Rect2(), 1)
		cone(T, 2.1, 2.1, 10.6, 17.6, n, Color("ad8f6c"), Rect2(), 1)
	else:
		for i in n:
			var f := drum_side(T, 2.6, n, i, turn)
			mason(f, 0, 6.2, GREY_WALL)
			var g := drum_side(T, 2.35, n, i, turn)
			m_(part_of(RUBBLE_, 0.0, 0.34), [P(g, 0, 6.2, 0), P(g, g.len, 6.2, 0), P(g, g.len, 10.7, 0), P(g, 0, 10.7, 0)], g.n, true, false, GREY_WALL)
			var t := drum_side(T, 2.15, n, i, turn)
			for k in 2:
				e_(LEADED_SIDE if (i + k) % 2 == 0 else BRACED_SIDE, [P(t, 0, 10.9 + 2.15 * k, 0), P(t, t.len, 10.9 + 2.15 * k, 0), P(t, t.len, 13.05 + 2.15 * k, 0), P(t, 0, 13.05 + 2.15 * k, 0)], t.n, true)
			if fine and (i + 0) % 2 == 0:      # little red roofs over the lower windows
				poly("", "shingles", [P(t, 0.1, 12.75, 0.75), P(t, t.len - 0.1, 12.75, 0.75), P(t, t.len - 0.1, 13.3, 0.02), P(t, 0.1, 13.3, 0.02)], t.n + Vector3.UP, Color(1.0, 0.9, 0.86), [Vector2(0, 0.3), Vector2(0.35, 0.3), Vector2(0.35, 0), Vector2(0, 0)])
			# Balcony on corbels
			var b_ := drum_side(T, 3.0, n, i, turn)
			poly("", "plain", [P(g, 0, 9.9, 0.02), P(g, g.len, 9.9, 0.02), P(b_, b_.len, 10.6, 0), P(b_, 0, 10.6, 0)], g.n + Vector3.DOWN * 0.6, OAK_B.darkened(0.22))
			poly("", "plain", [P(b_, 0, 10.6, 0), P(b_, b_.len, 10.6, 0), P(b_, b_.len, 10.95, 0), P(b_, 0, 10.95, 0)], g.n, OAK_B.lightened(0.08))
			bars(P(b_, 0, 10.9, -0.08), P(b_, b_.len, 10.9, -0.08), b_.n, 1.05)
			# Open top
			var o := drum_side(T, 2.45, n, i, turn)
			poly("", "plain", [P(t, 0, 14.9, 0.02), P(t, t.len, 14.9, 0.02), P(o, o.len, 15.4, 0), P(o, 0, 15.4, 0)], t.n + Vector3.DOWN * 0.5, OAK_B.darkened(0.15))
			e_(OPEN_TOP, [P(o, 0, 15.3, 0), P(o, o.len, 15.3, 0), P(o, o.len, 18.3, 0), P(o, 0, 18.3, 0)], o.n, false, true)
		flat_disc(T, 3.0, 10.93, n, true, OAK_B.lightened(0.2), turn)
		flat_disc(T, 2.4, 15.5, n, true, OAK_B.darkened(0.2), turn)
	var red := Color(1.0, 0.9, 0.86)
	_skirt([[3.2, 5.95], [2.35, 7.0]], n, turn, red)
	_skirt([[3.1, 17.95], [1.75, 20.1], [0.0, 22.6]], n, turn, red)
	flat_disc(T, 3.1, 17.95, n, false, OAK_B.darkened(0.35), turn)
	var d := Vector3(1, 0, 1).normalized()
	turning = 21.0
	sails(Vector3(T.x, 16.9, T.y) + d * 3.35, d, SAIL_SHORT, 5.0, 1.6, 0.17, 2.6)
	turning = 0.0
	if lod == 2:
		return
	for k in 4:
		var side := drum_side(T, 2.6, n, [1, 7, 3, 5][k], turn)
		if k > 0:
			on_m(ARROW_WINDOW, side, side.len / 2, 1.0, 2.6, 4.4)
	var door_ := drum_side(T, 2.6, n, 1, turn)
	on_m(STRAP_DOOR, door_, door_.len / 2, 1.85, 0.0, 3.0, 0.06)
	for i: int in [0, 1, 2, 3, 5, 7]:
		var f := drum_side(T, 2.35, n, i, turn)
		on_m(ARROW_WINDOW, f, f.len / 2, 0.85, 7.7, 9.2)
	pole(Vector3(T.x, 22.2, T.y), Vector3(T.x, 22.9, T.y), 0.34, 0.08, 5 if fine else 4, STEEL.darkened(0.2))
	if fine:
		# Weather vane, two small dormers and chimneys in the red roof
		pole(Vector3(T.x, 22.8, T.y), Vector3(T.x, 23.9, T.y), 0.06, 0.05, 3, IRON)
		pole(Vector3(T.x - 0.75, 23.9, T.y + 0.75), Vector3(T.x + 0.6, 23.9, T.y - 0.6), 0.06, 0.06, 3, IRON)     # an arrow on top, so that it is no cross
		pole(Vector3(T.x + 0.5, 23.9, T.y - 0.5), Vector3(T.x + 1.0, 23.9, T.y - 1.0), 0.3, 0.0, 3, IRON)
		for o: float in [1.0, -1.0]:
			poly("", "plain", [Vector3(T.x - 0.95, 23.55, T.y + 0.95), Vector3(T.x - 0.5, 23.7, T.y + 0.5), Vector3(T.x - 0.5, 24.1, T.y + 0.5), Vector3(T.x - 0.95, 24.25, T.y + 0.95)], Vector3(o, 0, o), IRON)
		for deg: float in [0.0, 90.0, 180.0, 270.0]:
			var at := polar(T, 2.35, deg)
			at_place(at.x, at.z, 90.0 - deg, func() -> void:
				var r := room(-0.5, 0.5, -1.0, 0.0)
				on_m(Rect2(LIT_DORMER.position + Vector2(0, 30), LIT_DORMER.size - Vector2(0, 30)), r[0], 0.5, 1.0, 18.8, 19.6, 0.0, true)
				gable(Rect2(LIT_DORMER.position, Vector2(64, 30)), "barrackssolid", r[0], 19.6, 20.25)
				for s: float in [-1.0, 1.0]:
					poly("", "plain", [Vector3(0.7 * s, 19.4, 0.2), Vector3(0, 20.35, 0.2), Vector3(0, 20.35, -1.2), Vector3(0.7 * s, 19.4, -1.2)], Vector3(s, 1, 0), RED_ROOF))
		for deg: float in [135.0, 315.0]:
			var at := polar(T, 2.3, deg)
			pole(at + Vector3(0, 18.6, 0), at + Vector3(0, 20.6, 0), 0.24, 0.22, 4, Color("d8cdb8"))
			pole(at + Vector3(0, 20.6, 0), at + Vector3(0, 21.2, 0), 0.38, 0.0, 4, RED_ROOF)


func _skirt(rows: Array, n: int, turn: float, col: Color) -> void:
	for k in rows.size() - 1:
		for i in n:
			var a := 360.0 * i / n + turn
			var z := 360.0 * (i + 1) / n + turn
			var p := [polar(T, rows[k][0], z, rows[k][1]), polar(T, rows[k][0], a, rows[k][1]), polar(T, rows[k + 1][0], a, rows[k + 1][1]), polar(T, rows[k + 1][0], z, rows[k + 1][1])]
			var up: float = (rows[k + 1][1] - rows[k][1]) / 4.6
			var u: float = 0.27 * rows[k][0] / 3.1
			var v: float = 0.27 * rows[k + 1][0] / 3.1
			poly("", "shingles" if lod < 2 else "plain", p, polar(O_C, 1.0, (a + z) / 2.0, 0.6), col if lod < 2 else Color("9c5040"), [Vector2(0.5 - u, up), Vector2(0.5 + u, up), Vector2(0.5 + v, 0), Vector2(0.5 - v, 0)])


func _around(fine: bool) -> void:
	# Low wall around the foot of the tower, on its outer side
	var steps := 5 if fine else 3
	for i in steps:
		var a := polar(T, 3.2, lerpf(118, 238, float(i) / steps))
		var b_ := polar(T, 3.2, lerpf(118, 238, float(i + 1) / steps))
		var f := frame(Vector2(b_.x, b_.z), Vector2(a.x, a.z), T)
		mason(f, 0, 1.5, GREY_WALL)
		parapet(f, 0.0, 1.5, -0.4, 0.0, GREY_TRIM)
		if fine:
			merlons(Vector2(a.x, a.z).lerp(T, 0.06), Vector2(b_.x, b_.z).lerp(T, 0.06), 1.5, 2, 0.5, 0.4, GREY_TRIM, 0.55)
	on_land(4, func() -> void:
		at_place(-0.6, 1.2, 0, func() -> void:      # woodshed
			for x: float in [-1.3, 1.3]:
				leg(x, 1.7, 2.3, 0.14)
			lean(PLANK_GATE, Vector3(-1.7, 2.2, 2.0), Vector3(1.7, 2.2, 2.0), Vector3(1.7, 3.2, 0.05), Vector3(-1.7, 3.2, 0.05), OAK_B, "hallsolid")
			logs(room(-1.2, 1.2, -1.0, 0.1)[0], 1.2, 2.3, 1.5, 1.0))
		if fine:
			stone(Vector3(-2.2, 0, 6.4), 0.55, 0.55))
	on_land(3, func() -> void:
		barrel(Vector3(1.7, -0.2, 2.1), 0.62, 1.8)
		rushes(3.7, 3.2)
		rail_fence(PackedVector2Array([Vector2(7.5, 4.2), Vector2(7.5, 7.2)]), 1.05)
		if fine:
			rushes(6.9, 4.2, 1.7)
			stone(Vector3(4.6, 0, 4.0), 0.6, 0.6))
	on_land(2, func() -> void:
		# Tub under a tap, and the cellar's hatch
		pole(Vector3(1.0, -0.6, -6.6), Vector3(1.0, 0.75, -6.6), 0.75, 0.85, 8 if fine else 5, OAK_B)
		poly("", "water", range(8).map(func(i: int) -> Vector3: return Vector3(1.0 + cos(TAU * i / 8) * 0.76, 0.6, -6.6 + sin(TAU * i / 8) * 0.76)), Vector3.UP)
		e_(HATCH, [Vector3(3.6, 0.05, -7.2), Vector3(2.0, 0.05, -7.2), Vector3(2.0, 1.2, -5.65), Vector3(3.6, 1.2, -5.65)], Vector3(0, 1, -1), true)
		for x: float in [2.0, 3.6]:
			poly("", "plain", [Vector3(x, -0.6, -7.2), Vector3(x, -0.6, -5.6), Vector3(x, 1.2, -5.6), Vector3(x, 0.05, -7.2)], Vector3(x - 2.8, 0, 0), FIELD_)
		poly("", "plain", [Vector3(2.0, -0.6, -7.2), Vector3(3.6, -0.6, -7.2), Vector3(3.6, 0.05, -7.2), Vector3(2.0, 0.05, -7.2)], Vector3(0, 0, -1), FIELD_))
	on_land(1, func() -> void:
		barrel(Vector3(-5.0, -0.2, -5.2), 0.62, 1.8)
		barrel(Vector3(-4.7, -0.2, -2.3), 0.6, 1.7)
		crate(-2.0, -6.6, -0.1, 0.55))
