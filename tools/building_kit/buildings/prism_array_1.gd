extends StarParts
## Star Station: a low round tower under a copper dome that opens for its telescope, with a terrace all round and stairs up to it.

const R := 5.5
const Y := 5.5          # the terrace
const DOOR_AT := 60.0
const FOOT := 146.0     # where the stairs begin, and where they end
const HEAD := 236.0


func layout() -> void:
	begin_stars()
	_walls()
	_terrace()
	_stairs()
	at_place(0, 0, 90.0 - DOOR_AT, _dome, Y + 0.6)
	brass_star(Vector3(0, Y + 0.6 + 4.05, 0), 1.35, 1.5)
	on_land(4, func() -> void: tuft(-3.2, 0, 5.4, 1.1))
	on_land(3, func() -> void: tuft(6.3, 0, 1.0, 1.1))
	on_land(1, func() -> void: tuft(2.6, 0, -5.9, 1.2))


func _walls() -> void:
	var n := 12 if lod < 2 else 8
	stone_ring(O_C, R, 0.0, Y - 0.1, n, BRICKED, Vector2(2.9, 5.3), 15.0, 375.0)
	if lod < 2:
		ledge(O_C, R - 0.1, R + 0.22, -0.5, 0.95, n, SAND, 15.0, 375.0)
	bracket_ring(O_C, R, 6.05, Y - 0.05, 0.75, 24)
	if lod == 0:
		for i in 6:      # piers
			var a := 45.0 + 60.0 * i
			at_place(0, 0, 90.0 - a, func() -> void:
				var f := room(-0.36, 0.36, R - 0.4, R + 0.26)
				for k: int in [0, 1, 3]:
					poly("", "plain", [P(f[k], 0, 0.9, 0), P(f[k], f[k].len, 0.9, 0), P(f[k], f[k].len, Y - 0.6, 0), P(f[k], 0, Y - 0.6, 0)], f[k].n, SAND_L.darkened(0.04 if k == 0 else 0.12))
				block("plain", -0.48, 0.48, -0.6, 1.25, R - 0.3, R + 0.42, SAND, SAND_L.lightened(0.1))
				block("plain", -0.46, 0.46, Y - 1.05, Y - 0.1, R - 0.3, R + 0.42, SAND_L, SAND_L))
	for v: Array in [[MOON_LIGHT, 90.0], [MOON_LIGHT, 120.0], [MOON_LIGHT, 270.0], [MOON_LIGHT, 300.0], [MOON_LIGHT, 0.0], [MOON_LIGHT, 30.0]]:
		on_round(v[0], O_C, R * cos(PI / 12) + 0.05, v[1], 1.7, 1.3, 2.6, "star")
	at_place(0, 0, 90.0 - DOOR_AT, func() -> void:
		block("plain", -1.42, 1.42, ROOT, 0.7, R - 1.0, R + 0.5, SAND, SAND)
		var f := frame(Vector2(-1.4, R + 0.45), Vector2(1.4, R + 0.45), Vector2.ZERO)
		star_(ARCHWAY, [P(f, 0, 0.55, 0), P(f, 2.8, 0.55, 0), P(f, 2.8, 4.45, 0), P(f, 0, 4.45, 0)], f.n, false)
		if lod == 0:       # thickness of the arch
			for i in 7:
				var a := PI * i / 7.0
				var b_ := PI * (i + 1) / 7.0
				var p := Vector3(-cos(a) * 1.37, 3.05 + sin(a) * 1.33, R + 0.45)
				var q := Vector3(-cos(b_) * 1.37, 3.05 + sin(b_) * 1.33, R + 0.45)
				poly("", "plain", [p, q, q - Vector3(0, 0, 0.8), p - Vector3(0, 0, 0.8)], (p + q) / 2.0 - Vector3(0, 3.05, R + 0.45), SAND_L)
			for s: float in [-1.0, 1.0]:
				poly("", "plain", [Vector3(1.37 * s, 0.6, R + 0.45), Vector3(1.37 * s, 3.05, R + 0.45), Vector3(1.37 * s, 3.05, R - 0.5), Vector3(1.37 * s, 0.6, R - 0.5)], Vector3(s, 0, 0), SAND)
		stone_steps(1.5, 0.6, R + 0.4, 1.2, 2))
	for v: Array in [[104.0, 1.3], [285.0, 1.5], [17.0, 1.2]]:
		on_round(IVY_, O_C, R + 0.16, v[0], 0.0, v[1], 3.3)


func _terrace() -> void:
	var n := 24 if lod == 0 else 12 if lod == 1 else 8
	hoop(O_C, 6.1, Y - 0.1, 6.1, Y + 0.3, n, Rect2(), 1, true, SAND_L.darkened(0.05))
	hoop(O_C, 6.1, Y + 0.3, 4.6, Y + 0.32, n, Rect2(), 1, true, SAND.lightened(0.08))
	if lod == 1:
		hoop(O_C, R, Y - 0.6, 6.1, Y - 0.1, n, Rect2(), 1, true, SAND.darkened(0.3))
	var m := 12
	for i in m:
		var a := 15.0 + 30.0 * i
		if i != 7:      # here the stairs arrive
			oak_rail(polar(O_C, 5.95, a + 30.0, Y + 0.3), polar(O_C, 5.95, a, Y + 0.3), 1.05)
		if i % 2 == 0 or i == 7:
			rail_post(polar(O_C, 5.95, a, Y + 0.3), 1.25, i % 4 == 2 or i == 0)


func _dome() -> void:
	var n := 20 if lod == 0 else 10 if lod == 1 else 6
	ledge(O_C, 4.2, 4.75, -0.35, 0.02, n, VERDI.lightened(0.05))
	star_dome(4.5, 4.1, 1.2, 0.75, [[PATINA_G, PATINA_G, PATINA_G, PATINA_G], [PATINA_G, CLOCKWORK, CLOCKWORK, PATINA_G]], Color("8f8468"), COPPER_R.lightened(0.05), COPPER_R, PATINA_G)
	telescope(Vector3(0, 1.75, 3.7), 1.45, 0.5)
	if lod == 0:
		for s: float in [-1.0, 1.0]:      # stand of the telescope, scrolls and leaves at the foot of the arches
			pole(Vector3(0.6 * s, 0.0, 3.95), Vector3(0, 1.3, 3.8), 0.1, 0.1, 4, OAK)
			pole(Vector3(1.6 * s - 0.4, 0.3, 4.4), Vector3(1.6 * s + 0.4, 0.3, 4.4), 0.32, 0.32, 7, COPPER_R.lightened(0.12), true)
			pole(Vector3(1.6 * s + 0.4, 0.3, 4.4), Vector3(1.6 * s - 0.4, 0.3, 4.4), 0.32, 0.32, 7, COPPER_R.lightened(0.12), true)
		for a: float in [20.0, 62.0, 118.0, 160.0, 202.0, 340.0]:
			at_place(0, 0, 90.0 - a, func() -> void:
				poly("", "plain", [Vector3(-0.42, 0.05, 4.56), Vector3(0.42, 0.05, 4.56), Vector3(0.3, 0.55, 4.56), Vector3(0, 1.0, 4.5), Vector3(-0.3, 0.55, 4.56)], Vector3(0, 0.2, 1), BRASS_L))


func _stairs() -> void:
	var n: int = [15, 6, 3][lod]
	var ro := 7.35
	for i in n:
		var a := lerpf(FOOT, HEAD, float(i) / n)
		var z := lerpf(FOOT, HEAD, float(i + 1) / n)
		var y := (Y + 0.3) * (i + 1) / n
		var was := (Y + 0.3) * i / n
		poly("", "plain", [polar(O_C, R - 0.1, a, y), polar(O_C, ro, a, y), polar(O_C, ro, z, y), polar(O_C, R - 0.1, z, y)], Vector3.UP, SAND_L.darkened(0.04 * (i % 2)))
		poly("", "plain", [polar(O_C, R - 0.1, a, was - (1.0 if i == 0 else 0.0)), polar(O_C, ro, a, was - (1.0 if i == 0 else 0.0)), polar(O_C, ro, a, y), polar(O_C, R - 0.1, a, y)], polar(O_C, 1.0, a - 90.0), SAND.darkened(0.12))
		if lod == 2:
			poly("", "plain", [polar(O_C, ro, a, ROOT), polar(O_C, ro, z, ROOT), polar(O_C, ro, z, y), polar(O_C, ro, a, y)], polar(O_C, 1.0, (a + z) / 2.0), SAND)
	var last := (Y + 0.3)
	poly("", "plain", [polar(O_C, R - 0.1, HEAD, ROOT), polar(O_C, ro, HEAD, ROOT), polar(O_C, ro, HEAD, last), polar(O_C, R - 0.1, HEAD, last)], polar(O_C, 1.0, HEAD + 90.0), SAND)
	if lod == 2:
		return
	var m := 6 if lod == 0 else 3
	for i in m:       # outer wall and its railing
		var a := lerpf(FOOT, HEAD, float(i) / m)
		var z := lerpf(FOOT, HEAD, float(i + 1) / m)
		var ya := last * i / m + 0.4
		var yz := last * (i + 1) / m + 0.3
		var p := [polar(O_C, ro, z), polar(O_C, ro, a), polar(O_C, ro, a, ya), polar(O_C, ro, z, yz)]
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		var u := 95.0 - 37.0 * float(i % 2) if lod == 0 else 95.0
		var w := 57.0 if lod == 0 else 94.0
		shaped(BRICKED, "starsolid", p, [Vector2(u - w, 175), Vector2(u, 175), Vector2(u, 175 - ya * 28.0), Vector2(u - w, 175 - yz * 28.0)], out)
		poly("", "plain", [polar(O_C, ro, z, ROOT), polar(O_C, ro, a, ROOT), p[1], p[0]], out, SAND)
		oak_rail(polar(O_C, ro - 0.08, z, yz), polar(O_C, ro - 0.08, a, ya), 1.05)
	oak_rail(polar(O_C, 6.0, HEAD, last), polar(O_C, ro - 0.08, HEAD, last), 1.05)
	rail_post(polar(O_C, ro - 0.12, FOOT, 0.0), 1.6)
	rail_post(polar(O_C, ro - 0.12, HEAD, last), 1.25)
