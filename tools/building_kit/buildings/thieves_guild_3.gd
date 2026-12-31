extends GuildParts
## Shadow Syndicate: a mansion of three floors on a stone hall. The front is grand and nailed up; the side that the street doesn't see is well kept.

const X0 := -6.4
const X1 := 4.6
const Z0 := -6.0
const Z1 := 4.2
const M := (X0 + X1) / 2.0
const Y1 := 4.7
const Y2 := 7.9
const Y3 := 11.2
const BAY_: Array[Vector2] = [Vector2(3.2, 12.2), Vector2(2.3, 13.4), Vector2(0, 17.6)]
const SMALL_: Array[Vector2] = [Vector2(1.9, 11.0), Vector2(0, 14.2)]


func layout() -> void:
	begin_keeps()
	_body()
	_roofs()
	_eaves()
	_bay(false)
	_bay(true)
	_portal()
	_back()
	_sides()
	_yard()


func _body() -> void:
	var g := room(X0, X1, Z0, Z1)
	for f in g:
		mason(f, 0, Y1, WARM.lerp(Color.WHITE, 0.4))
		quoin(f, 0, Y1)
	var a := room(X0 - 0.3, X1 + 0.3, Z0 - 0.3, Z1 + 0.3)
	storeys(a, Y1, Y2, ST_GOTHIC, [0, 1])
	storeys(a, Y1, Y2, ST_LATTICE, [2, 3])
	brackets(a, Y1, [0, 1, 2, 3], 0.3)
	var b_ := room(X0 - 0.1, X1 + 0.1, Z0 - 0.1, Z1 + 0.1)
	storeys(b_, Y2 + 0.3, Y3, ST_GOTHIC, [0, 1])
	storeys(b_, Y2 + 0.3, Y3, ST_LATTICE, [2, 3])
	skirt(X0 - 0.1, X1 + 0.1, Z0 - 0.1, Z1 + 0.1, Y2 - 0.1, Y2 + 0.75, 0.75, RED_TILES, RED_G)


func _roofs() -> void:
	hip_tiles(X0 - 0.75, X1 + 0.75, Z0 - 0.75, Z1 + 0.75, Y3 - 0.15, 15.2, 4.6, RED_TILES, RED_G)
	# Gables across: two on each long side, one small one beside each bay
	for q: Array in [[X1 + 0.2, 2.1, 90], [X1 + 0.2, -4.4, 90], [X0 - 0.2, -3.2, -90], [X0 - 0.2, 2.2, -90]]:
		at_place(q[0], q[1], q[2], func() -> void: cross_gable(1.45, -3.6, 0.0, Y3 + 0.05, SMALL_, POST_GABLE, RED_TILES, RED_G, 0.15, 0.32, 0.45))
	for q: Array in [[X0 + 1.7, Z1 + 0.2, 0], [X1 - 1.7, Z0 - 0.2, 180]]:
		at_place(q[0], q[1], q[2], func() -> void: cross_gable(1.35, -2.8, 0.0, Y3 + 0.05, SMALL_, POST_GABLE, RED_TILES, RED_G, 0.15, 0.32, 0.45))
	stack(M + 2.3, -1.3, 12.6, 18.6, 0.7)
	if lod == 0:
		clay_pots(M + 2.3, -1.3, 18.6)


func _eaves() -> void:
	if lod > 0:
		return
	for f in room(X0 - 0.1, X1 + 0.1, Z0 - 0.1, Z1 + 0.1):      # ends of the rafters
		var n := roundi(f.len / 1.35)
		for k in n + 1:
			var u: float = 0.25 + (f.len - 0.5) * k / n
			if (f.n.z != 0.0 and absf(u - f.len / 2) < 2.6):
				continue
			timber(P(f, u, Y3 - 0.35, 0.0), P(f, u, Y3 - 0.3, 0.62), 0.2)


## The tall middle of the front, and of the back.
func _bay(behind: bool) -> void:
	at_place(M, Z0 if behind else Z1, 180 if behind else 0, func() -> void:
		var d := 0.95
		var r := room(-2.25, 2.25, -1.0, d)
		var y := Y2 - 0.1
		storeys(r, y, 12.7, PANEL_, [1, 3])
		if behind:
			storeys([r[0]] as Array[Dictionary], y, 10.3, ST_LATTICE, [0])
			storeys([r[0]] as Array[Dictionary], 10.3, 12.7, ST_LATTICE, [0])
		else:
			if lod == 2:
				storeys(r, y, 12.7, ST_PLAIN, [0])
			else:
				u_(ST_PLAIN, [P(r[0], 0, 10.4, 0), P(r[0], 4.5, 10.4, 0), P(r[0], 4.5, 12.7, 0), P(r[0], 0, 12.7, 0)], r[0].n, true)
				u_(LOW_BAND, [P(r[0], 0, y, 0), P(r[0], 4.5, y, 0), P(r[0], 4.5, 10.4, 0), P(r[0], 0, 10.4, 0)], r[0].n, true)
				on_u(THREE_LIGHTS, r[0], 2.25, y + 0.35, 4.1, 0.07, 3.5)
		brackets([r[0]] as Array[Dictionary], y, [0], 0.7)
		if lod == 0:
			for x: float in [-2.2, 2.2]:
				timber(Vector3(x, y, d + 0.02), Vector3(x, 12.8, d + 0.02), 0.36)
				timber(Vector3(x, 11.3, d), Vector3(x, 12.7, d + 0.6), 0.28)
		cross_gable(2.25, -5.2, d, 12.7, BAY_, POST_GABLE, RED_TILES, RED_G, 0.2, 0.42, 0.45)
		spike(Vector3(0, 17.7, d + 0.8), 1.5)
		on_roof(HOLE_A, BAY_, 0.0, false, -1.0 if behind else 1.0, 1, -1.1, 0.35, 1.5)
		on_roof(MOSS_CUT, BAY_, 0.0, false, 1.0 if behind else -1.0, 1, -1.6, 0.3, 2.2))


func _portal() -> void:
	var f := room(X0, X1, Z0, Z1)[0]
	var m: float = f.len / 2.0
	at_place(M, Z1, 0, func() -> void:
		var r := room(-1.95, 1.95, 0.0, 0.55)
		if lod < 2:
			on_u(BARRED_PORTAL, frame(Vector2(-3, 0), Vector2(3, 0), Vector2(0, -5)), 3.0, 0.95, 3.3, 0.1)
		# Pillars that carry the balcony
		for s: float in [-1.0, 1.0]:
			var x := 2.15 * s
			var c := room(x - 0.42, x + 0.42, 0.0, 0.85)
			for i: int in [0, 1, 3]:
				mason(c[i], 0, Y1, WARM.lerp(Color.WHITE, 0.4))
			if lod < 2:
				var w := frame(Vector2(x - 0.42, 0.85), Vector2(x + 0.42, 0.85), Vector2(x, 0))
				u_(TORN, [P(w, 0.05, 2.7, 0.1), P(w, 0.79, 2.7, 0.1), P(w, 0.79, 4.7, 0.1), P(w, 0.05, 4.7, 0.1)], w.n)
				torch(w, 0.42, 2.3, 0.05)
				block("plain", x - 0.4, x + 0.4, Y1 + 0.1, Y1 + 1.15, 0.5, 1.3, LIME_T.darkened(0.08), LIME_T.lightened(0.1))
				if lod == 0:
					block("plain", x - 0.5, x + 0.5, Y1 + 1.15, Y1 + 1.38, 0.4, 1.4, LIME_T, LIME_T.lightened(0.18))
		# Balcony
		if lod < 2:
			block("wood", -2.6, 2.6, Y1 - 0.15, Y1 + 0.12, 0.0, 1.3, TIMBER_L, TIMBER_L, "wood")
			poly("", "plain", [Vector3(-2.6, Y1 - 0.15, 1.3), Vector3(2.6, Y1 - 0.15, 1.3), Vector3(2.6, Y1 - 0.15, 0), Vector3(-2.6, Y1 - 0.15, 0)], Vector3.DOWN, BEAM_C.darkened(0.4))
			rail_u(Vector3(-1.7, Y1 + 0.1, 1.1), Vector3(1.7, Y1 + 0.1, 1.1), 1.1)
			on_u(THREE_LIGHTS, frame(Vector2(-3, 0.3), Vector2(3, 0.3), Vector2(0, -5)), 3.0, Y1 + 0.25, 3.3, 0.09, 2.6)
		# Stairs between two stone cheeks with iron urns
		var n := [5, 2, 1][lod] as int
		var h := 1.0
		var z1 := 3.2
		for k in n:
			var y := h * (n - k) / n
			var z := 0.8 + (z1 - 0.8) * (k + 1) / n
			var b_ := 0.0 if k == 0 else 0.8 + (z1 - 0.8) * k / n
			poly("", "plain", [Vector3(-1.75, y, z), Vector3(1.75, y, z), Vector3(1.75, y, b_), Vector3(-1.75, y, b_)], Vector3.UP, Color("cbc5b2"))
			poly("", "plain", [Vector3(-1.75, y - h / n - (0.8 if k == n - 1 else 0.0), z), Vector3(1.75, y - h / n - (0.8 if k == n - 1 else 0.0), z), Vector3(1.75, y, z), Vector3(-1.75, y, z)], Vector3(0, 0, 1), Color("a09a88"))
		for s: float in [-1.0, 1.0]:
			block("plain", 2.1 * s - 0.35, 2.1 * s + 0.35, -3.0, 1.35, 0.8, 2.4, LIME_T.darkened(0.1), LIME_T.lightened(0.12))
			urn_pier(2.1 * s, 2.85, 1.5, 0.48))
	for u: float in [1.55, f.len - 1.55]:
		on_u(ARCH_BOARDS, f, u, 1.0, 1.9)
		if lod == 0:
			u_(LOW_BAND, [P(f, u - 1.0, 3.25, 0.07), P(f, u + 1.0, 3.25, 0.07), P(f, u + 1.0, 3.9, 0.07), P(f, u - 1.0, 3.9, 0.07)], f.n, true, false, Color(0.72, 0.6, 0.5))


## The tidy side: a plain door between buttresses, barred windows, a hatch to the cellar, firewood.
func _back() -> void:
	var f := room(X0, X1, Z0, Z1)[2]
	on_m(STRAP_DOOR, f, 5.5, 2.0, 0.6, 3.4, 0.08)
	door_steps(f, 5.5, 2.5, 0.6, 3)
	wall_lamp(f, 4.4, 2.5)
	stepped_pier(f, 3.7, 3.7, 0.9, 0.9)
	stepped_pier(f, 7.3, 3.7, 0.9, 0.9)
	on_u(ARCH_BARS, f, 9.3, 1.1, 1.7)
	on_u(ARCH_BOARDS, f, 1.8, 1.3, 1.5)
	for u: float in [1.8, 5.5, 9.3]:
		on_m(BARRED_WINDOW, f, u, 0.7, 3.65, 4.4, 0.07)
	if lod < 2:
		var a := [P(f, 1.0, -0.4, 1.35), P(f, 2.9, -0.4, 1.35), P(f, 2.9, 1.1, 0.05), P(f, 1.0, 1.1, 0.05)]
		u_(HATCH_, a, f.n + Vector3.UP, true)
		for i: Array in [[a[0], a[3], -1.0], [a[1], a[2], 1.0]]:
			poly("", "plain", [i[0], i[1], Vector3(i[1].x, -0.4, i[1].z)], f.u * i[2], LIME_T.darkened(0.1))
		log_pile(f, 8.2, 2.2, 1.1, 0.9)
	creeper(f, 7.95, 0.0, 1.3)


func _sides() -> void:
	var w := room(X0, X1, Z0, Z1)
	# Right: a shed on posts under a broken roof, a lamp, a nailed-up window
	var f := w[1]
	lean_shed(f, 4.6, 8.6, 3.5, 2.6, 1.1)
	on_u(ARCH_BOARDS, f, 2.2, 1.0, 1.7)
	on_u(NAILED_DOOR, f, 6.6, 0.0, 1.6)
	on_u(ARCH_BOARDS, f, 9.5, 1.0, 1.5)
	wall_lamp(f, 0.7, 2.6)
	creeper(f, 4.0, 1.2, 1.7, 0.1, 3.4)
	hood(f, 5.0, 7.2, 4.6, 0.9, 0.9, RED_TILES, RED_G)
	# Left: shuttered windows between buttresses
	var g := w[3]
	for u: float in [2.0, 5.3, 8.6]:
		on_u(ARCH_GLASS, g, u, 1.0, 1.7)
		on_m(BARRED_WINDOW, g, u, 0.7, 3.55, 4.4, 0.07)
	stepped_pier(g, 3.65, 3.7, 0.9, 0.75)
	stepped_pier(g, 6.95, 3.7, 0.9, 0.75)
	creeper(g, 9.9, 0.0, 1.5)


func _yard() -> void:
	on_land(3, func() -> void:
		street_lamp(6.4, 6.3, 5.0, Vector3(-0.4, 0, 0.5))
		at_place(3.0, 5.3, 0, func() -> void: ruin(2.2, 1.0, 3))
		barrel(Vector3(5.5, -0.2, 2.6), 0.5, 1.4)
		if lod == 0:
			crate(6.5, 1.4, 0.0, 0.5)
		litter(6.4, 3.8)
		tuft(5.5, 0, 6.8, 1.1))
	on_land(4, func() -> void:
		at_place(-4.9, 4.9, 180, func() -> void: ruin(1.7, 1.6, 2))
		tuft(-6.6, 0, 5.4, 1.3))
	on_land(1, func() -> void:
		barrel(Vector3(-7.25, -0.2, -5.9), 0.5, 1.4)
		if lod == 0:
			crate(-7.3, -4.6, 0.0, 0.45)
			crate(-6.0, -7.4, 0.0, 0.45)
		tuft(-7.4, 0, -0.6, 1.0))
	on_land(2, func() -> void:
		if lod == 0:
			crate(6.2, -4.2, 0.0, 0.5)
		tuft(5.6, 0, -6.6, 1.1))
