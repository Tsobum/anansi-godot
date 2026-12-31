extends StarParts
## Prism Array: a tower ringed with great lenses under a dome of star glass, driven by clockwork; slate turrets, a glasshouse and a brass globe round its foot.

const C := Vector2(0, -0.9)
const R0 := 5.2
const Y0 := 6.4
const R := 4.15
const Y1 := 11.7
const T1 := Vector2(2.3, 6.15)
const T2 := Vector2(-5.95, 5.6)
const FRONT_Z := 5.0        # the wall between the turrets


func layout() -> void:
	begin_stars()
	_foot()
	_tower()
	at_place(C.x, C.y, 48, _dome, 14.15)
	brass_star(Vector3(C.x, 18.15, C.y), 1.15, 1.2, 2)
	turret(T1, 1.4, 8.3, 3.7)
	turret(T2, 1.4, 8.3, 3.7)
	_front()
	hothouse(Vector2(5.45, -0.6), 2.2)
	turret(Vector2(4.65, -5.75), 1.8, 5.5, 0.0, true)
	globe(Vector3(4.65, 5.5, -5.75), 0.75, 0.75)
	_works()
	_back()
	on_land(3, func() -> void: tuft(4.6, 0, 4.4, 1.2))
	on_land(4, func() -> void: tuft(-2.6, 0, 7.2, 1.0))
	on_land(1, func() -> void: tuft(-5.4, 0, -4.2, 1.2))


func _foot() -> void:
	var n: int = [12, 8, 6][lod]
	stone_ring(C, R0, 0.0, Y0, n, BRICKED, Vector2(2.9, 5.3))
	if lod < 2:
		hoop(C, R0 + 0.28, -0.5, R0, 1.0, n, Rect2(), 1, true, SAND_L.darkened(0.05))
	var o := R0 + 0.22
	hoop(C, o, Y0 - 0.45, o, Y0 + 0.35, n, Rect2(), 1, true, SAND_L.darkened(0.04))
	hoop(C, o, Y0 + 0.35, R - 0.2, Y0 + 0.36, n, Rect2(), 1, true, SAND)
	if lod < 2:
		hoop(C, R0, Y0 - 0.8, o, Y0 - 0.45, n, Rect2(), 1, true, SAND.darkened(0.25))
	for i in n if lod == 0 else 0:
		var a := polar(C, o - 0.2, 360.0 * i / n)
		var b_ := polar(C, o - 0.2, 360.0 * (i + 1) / n)
		merlons(Vector2(a.x, a.z), Vector2(b_.x, b_.z), Y0 + 0.35, 1, 0.7, 0.36, SAND_L)
	at_place(C.x, C.y, 48, func() -> void:       # the arch full of books
		var f := frame(Vector2(-1.25, R0 + 0.22), Vector2(1.25, R0 + 0.22), Vector2.ZERO)
		on_star(BOOK_ARCH, f, 1.25, 0.25, 2.4, 0.04, 4.4)
		if lod == 0:
			block("plain", -1.5, 1.5, -0.8, 0.3, R0 - 0.4, R0 + 0.7, SAND, SAND_L)
			for s: float in [-1.0, 1.0]:
				pole(Vector3(1.12 * s, 0.3, R0 + 0.34), Vector3(1.12 * s, 2.9, R0 + 0.34), 0.17, 0.15, 5, SAND_L)
				slab(Vector3(1.12 * s, 2.85, R0 + 0.3), 0.25, 0.3, SAND_L))


func _tower() -> void:
	var n: int = [12, 10, 6][lod]
	stone_ring(C, R, Y0 + 0.2, Y1, n, BRICKED, Vector2(2.2, 5.3))
	bracket_ring(C, R, R + 0.55, Y1 + 0.05, 0.75, 16)
	ledge(C, R, R + 0.6, Y1, Y1 + 0.4, n if lod > 0 else 16, SAND_L)
	stone_ring(C, R + 0.12, Y1 + 0.4, 13.75, n, Rect2(HONEY_S.position, Vector2(160, 46)), Vector2(8.6, 1.95))
	var m: int = [16, 10, 6][lod]
	ledge(C, R - 0.2, R + 0.5, 13.7, 14.15, m, VERDI)
	if lod == 0:
		for i in 6:      # piers
			at_place(C.x, C.y, 60.0 * i, func() -> void:
				var f := room(-0.28, 0.28, R - 0.4, R + 0.2)
				for k: int in [0, 1, 3]:
					poly("", "plain", [P(f[k], 0, Y0 + 0.3, 0), P(f[k], f[k].len, Y0 + 0.3, 0), P(f[k], f[k].len, Y1, 0), P(f[k], 0, Y1, 0)], f[k].n, SAND_L.darkened(0.04 if k == 0 else 0.12)))
	var many := 8 if lod < 2 else 0
	for i in many:       # the lenses
		var a := 22.5 + 45.0 * i
		var d := polar(O_C, 1.0, a)
		var p := polar(C, R - 0.1, a, 12.95)
		var k: int = 6 if lod == 0 else 4
		pole(p, p + d * 0.95, 0.62, 0.55, k, BRASS_D)
		if lod == 0:
			pole(p + d * 0.9, p + d * 1.2, 0.68, 0.68, k, BRASS_L)
		glass_eye(p + d * 1.2, d, 0.68)
	for a: float in [75.0, 105.0, 45.0, 165.0, 255.0, 285.0, 315.0]:
		on_round(LEADED_S, C, R * cos(PI / 12) + 0.06, a, Y0 + 0.75, 1.55, 4.1, "star")


func _dome() -> void:
	var g := STAR_GORE
	star_dome(4.4, 4.05, 0.8, 0.3, [[g, g, g, g, g], [g, g, g, g, g]] if lod == 0 else [[g, g, g], [g, g, g]], Color("5a6a7e"), COPPER_R.lightened(0.1), VERDI, g)
	telescope(Vector3(0, 2.35, 4.2), 2.0, 0.58, 30.0, COPPER_R.lightened(0.16))


## Wall between the turrets, its door, balcony and wooden stairs.
func _front() -> void:
	var f := frame(Vector2(T2.x, FRONT_Z), Vector2(T1.x, FRONT_Z), Vector2(0, 0))
	var y := 6.3
	if lod == 2:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, y, 0), P(f, 0, y, 0)], f.n, SAND)
	else:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, 0, 0), P(f, 0, 0, 0)], f.n, SAND)
		for i in 3:
			star_(BRICKED, [P(f, f.len * i / 3.0, 0, 0), P(f, f.len * (i + 1) / 3.0, 0, 0), P(f, f.len * (i + 1) / 3.0, y, 0), P(f, f.len * i / 3.0, y, 0)], f.n)
	var side := frame(Vector2(T2.x - 0.7, -1.5), Vector2(T2.x - 0.7, T2.y), Vector2.ZERO)      # the wall goes back to the tower
	if lod == 2:
		poly("", "plain", [P(side, 0, ROOT, 0), P(side, side.len, ROOT, 0), P(side, side.len, y, 0), P(side, 0, y, 0)], side.n, SAND)
	else:
		poly("", "plain", [P(side, 0, ROOT, 0), P(side, side.len, ROOT, 0), P(side, side.len, 0, 0), P(side, 0, 0, 0)], side.n, SAND)
		for i in 2:
			star_(BRICKED, [P(side, side.len * i / 2.0, 0, 0), P(side, side.len * (i + 1) / 2.0, 0, 0), P(side, side.len * (i + 1) / 2.0, y, 0), P(side, side.len * i / 2.0, y, 0)], side.n)
		on_star(SLIT_, side, 2.1, 3.2, 0.75, 0.05)
		on_star(SLIT_, side, 4.2, 3.2, 0.75, 0.05)
	var back := frame(Vector2(-3.0, -1.5), Vector2(T2.x - 0.7, -1.5), Vector2(-4, 3))
	poly("", "plain", [P(back, 0, ROOT, 0), P(back, back.len, ROOT, 0), P(back, back.len, 0, 0), P(back, 0, 0, 0)], back.n, SAND)
	star_(BRICKED, [P(back, 0, 0, 0), P(back, back.len, 0, 0), P(back, back.len, y, 0), P(back, 0, y, 0)], back.n)
	poly("", "wood" if lod < 2 else "plain", [Vector3(T2.x - 0.7, y, FRONT_Z + 0.3), Vector3(T1.x, y, FRONT_Z + 0.3), Vector3(T1.x, y, -1.5), Vector3(T2.x - 0.7, y, -1.5)], Vector3.UP, OAK.lightened(0.25))
	if lod == 2:
		return
	poly("", "plain", [Vector3(T2.x, y - 0.3, FRONT_Z + 0.3), Vector3(T1.x, y - 0.3, FRONT_Z + 0.3), Vector3(T1.x, y, FRONT_Z + 0.3), Vector3(T2.x, y, FRONT_Z + 0.3)], Vector3(0, 0, 1), OAK)
	oak_rail(Vector3(T2.x + 1.3, y, FRONT_Z + 0.24), Vector3(T1.x - 1.3, y, FRONT_Z + 0.24), 1.05)
	oak_rail(Vector3(T2.x - 0.62, y, -1.4), Vector3(T2.x - 0.62, y, T2.y - 1.3), 1.05)
	oak_rail(Vector3(-4.6, y, -1.42), Vector3(T2.x - 0.62, y, -1.42), 1.05)
	on_star(SMALL_ARCH, f, 3.35, 3.0, 1.9, 0.05)
	# Landing and stairs
	var top := 3.0
	var z0 := FRONT_Z
	var z1 := FRONT_Z + 1.35
	var x0 := T2.x + 1.2
	var x1 := -1.75
	block("plain", x0, x1, top - 0.25, top, z0, z1, OAK, OAK.lightened(0.22))
	oak_rail(Vector3(x0, top, z1 - 0.05), Vector3(x1, top, z1 - 0.05), 1.0)
	var m := 8 if lod == 0 else 3
	var xe := 0.95
	for i in m:
		var a := lerpf(x1, xe, float(i) / m)
		var b_ := lerpf(x1, xe, float(i + 1) / m)
		var h := top * (1.0 - float(i + 1) / (m + 1))
		poly("", "plain", [Vector3(a, h, z1), Vector3(b_, h, z1), Vector3(b_, h, z0), Vector3(a, h, z0)], Vector3.UP, OAK.lightened(0.22))
		poly("", "plain", [Vector3(b_, h - top / (m + 1), z1), Vector3(b_, h - top / (m + 1), z0), Vector3(b_, h, z0), Vector3(b_, h, z1)], Vector3(1, 0, 0), OAK.darkened(0.1))
	for z: float in [z1]:
		poly("", "plain", [Vector3(x1, top - 0.75, z), Vector3(xe, -0.45, z), Vector3(xe, 0.4, z), Vector3(x1, top, z)], Vector3(0, 0, 1), OAK.darkened(0.08))
	poly("", "plain", [Vector3(x1, top - 0.75, z0 + 0.1), Vector3(xe, -0.45, z0 + 0.1), Vector3(xe, -0.45, z1), Vector3(x1, top - 0.75, z1)], Vector3(0, -1, 0), OAK.darkened(0.4))
	oak_rail(Vector3(x1, top, z1 - 0.05), Vector3(xe, 0.3, z1 - 0.05), 1.0)
	for x: float in [x0 + 0.25, x1 - 0.1]:
		pole(Vector3(x, -1.5, z1 - 0.15), Vector3(x, top - 0.2, z1 - 0.15), 0.16, 0.14, 4, OAK.darkened(0.12))
	rail_post(Vector3(xe, 0.0, z1 - 0.1), 1.4)
	rail_post(Vector3(x1, top, z1 - 0.1), 1.2)
	if lod == 0:
		crate(-3.6, z0 + 0.75, 0.0, 0.5)


## Gears and pipes on the tower.
func _works() -> void:
	for v: Array in [[8.0, 9.35, 1.75], [188.0, 9.2, 1.75]]:
		var d := polar(O_C, 1.0, v[0])
		var p := polar(C, R + 0.62, v[0], v[1])
		gear(p, d, v[2], 0.6)
		var s := polar(O_C, 1.0, v[0] + 90.0)
		var q := polar(C, R + 0.5, v[0] + 20.0, v[1] - 1.75)
		if lod == 0:
			gear(q, d, 0.75, 0.4, false)
			gear(polar(C, R + 0.5, v[0] - 14.0, v[1] - 1.95), d, 0.62, 0.4, false)
			var o := polar(C, R + 0.3, v[0] - 25.0)
			pipe([o + Vector3(0, Y0 + 0.3, 0), o + Vector3(0, v[1] + 0.7, 0), p + s * -0.9 + Vector3(0, 1.9, 0) - d * 0.2, p + s * 0.6 + Vector3(0, 1.95, 0) - d * 0.3])


func _back() -> void:
	at_place(C.x, C.y, 180, func() -> void:
		if lod == 2:
			return
		block("plain", -1.3, 1.3, ROOT, 0.25, R0 - 0.5, R0 + 0.75, SAND, SAND_L)
		var f := frame(Vector2(-1.2, R0 + 0.26), Vector2(1.2, R0 + 0.26), Vector2.ZERO)
		on_star(SMALL_ARCH, f, 1.2, 0.2, 2.1, 0.03, 2.9))
	for a: float in [225.0, 255.0, 290.0]:
		on_round(SLIT_, C, R0 * cos(PI / 12) + 0.06, a, 3.7, 0.75, 1.5, "star")
	if lod == 0:
		for a: float in [240.0, 300.0]:      # buttresses
			at_place(C.x, C.y, 90.0 - a, func() -> void:
				var f := frame(Vector2(-0.4, R0), Vector2(0.4, R0), Vector2.ZERO)
				for k: Array in [[0.0, 3.2, 0.95], [3.2, 5.3, 0.55]]:
					block("plain", -0.42, 0.42, ROOT if k[0] == 0.0 else k[0], k[1], R0 - 0.4, R0 + k[2], SAND, SAND_L.darkened(0.05)))
	for v: Array in [[C, R0 + 0.26, 22.0, 1.7], [C, R0 + 0.26, 262.0, 1.6], [T1, 1.52, 70.0, 1.3], [C, R0 + 0.26, 215.0, 1.5]]:
		on_round(IVY_, v[0], v[1], v[2], 0.0, v[3], 3.6)
