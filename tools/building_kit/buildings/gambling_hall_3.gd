extends CasinoParts
## Grand Casino: a tall house with a very steep roof, a stair tower in its corner, and a lower wing over a gateway that leads right through.

const X0 := -6.0
const X1 := 0.5
const Z0 := -5.5
const Z1 := 5.2
const M := (X0 + X1) / 2.0
const Y1 := 3.9
const Y2 := 6.9
const Y3 := 9.9
const WX := 6.85
const W0 := -5.0
const W1 := 0.6
const WM := (W0 + W1) / 2.0
const TC := Vector2(1.55, 2.0)
const TR := 1.75
const TOP := 13.0
const MAIN_: Array[Vector2] = [Vector2(4.35, 9.0), Vector2(3.5, 10.4), Vector2(0, 17.8)]
const WING_: Array[Vector2] = [Vector2(3.5, 6.3), Vector2(2.7, 7.4), Vector2(0, 11.8)]


func layout() -> void:
	begin_casino()
	_main()
	_main_roof()
	_wing()
	_tower()
	_front()
	_back()
	_left()
	_yard()


func _main() -> void:
	var g := room(X0, X1, Z0, Z1)
	for f in g:
		mason(f, 0.0, Y1, ASHLAR)
		quoin(f, 0.0, Y1)
	var a := room(X0 - 0.25, X1 + 0.25, Z0 - 0.25, Z1 + 0.25)
	storeys(a, Y1, Y2, S_LIT)
	sills(a, Y1, Y2)
	brackets(a, Y1, [0, 1, 2, 3], 0.25)
	var b_ := room(X0 - 0.45, X1 + 0.45, Z0 - 0.45, Z1 + 0.45)
	storeys(b_, Y2, Y3, S_LIT)
	sills(b_, Y2, Y3)
	brackets(b_, Y2, [0, 1, 2, 3], 0.2)
	if lod == 0:
		for q: Array in [[a, Y1, Y2], [b_, Y2, Y3]]:
			for f: Dictionary in q[0]:
				timber(P(f, 0, q[1], 0.03), P(f, 0, q[2], 0.03), 0.32)
	for i: int in [1, 3]:
		rafters(b_[i], 8.85, 0.4, NAN, 1.5, 0.6)
	for q: Array in [[0, 0.6], [0, 5.9], [2, 5.9], [3, 0.6], [3, 10.1]]:
		stepped_pier(g[q[0]], q[1], 2.7, 0.95, 0.6)


func _main_roof() -> void:
	prow(MAIN_, M, Z0 - 1.0, Z1 + 1.0, 0.45, GREEN, GREEN_F, [-1.0, 1.0], 0.46)
	var w := room(X0 - 0.45, X1 + 0.45, Z0 - 0.45, Z1 + 0.45)
	for i: int in [0, 2]:
		under_bow(POST_GABLE if i == 0 else LAMP_GABLE, "guildsolid" if i == 0 else "casinosolid", w[i], MAIN_, Y3, 0.3, Color.WHITE, FRAME_F)
		if lod == 0:
			timber(P(w[i], -0.15, Y3, 0.1), P(w[i], w[i].len + 0.15, Y3, 0.1), 0.38)
			for u: float in [0.15, w[i].len - 0.15]:
				timber(P(w[i], u, 8.3, 0.0), P(w[i], u, 9.7, 0.65), 0.26)
	# Oriel high in the front, a small window over it
	at_place(M, Z1 + 0.45, 0, func() -> void: bay_window(2.7, 10.5, 12.5, 0.95, 13.6, GREEN, GREEN_F))
	for q: Array in [[X1 - 0.65, -0.6, 90], [X1 - 0.65, -3.9, 90], [X0 + 0.65, 2.6, -90], [X0 + 0.65, -2.4, -90]]:
		at_place(q[0], q[1], q[2], func() -> void: guild_dormer(1.35, 11.6, 12.7, 13.7, 1.8, GEM_PANE, GREEN, GREEN_F))
	stack(M + 1.15, -2.2, 13.6, 19.2, 0.72)


func _wing() -> void:
	gateway(X1, WX, W0, W1, Y1, 4.35, 3.3, 1.75)
	var g := room(X1, WX, W0, W1)
	mason(g[1], 0.0, Y1, ASHLAR)
	for i: int in [0, 1, 2]:
		quoin(g[i], 0.0, Y1, i > 0, i < 2)
	for u: float in [1.6, 4.0]:
		on_luck(LINTEL_WINDOW, g[1], u, 1.2, 1.15)
	var a := room(X1, WX + 0.25, W0 - 0.25, W1 + 0.25)
	storeys(a, Y1, Y2, S_LIT, [0, 1, 2])
	sills(a, Y1, Y2, [0, 1, 2])
	brackets(a, Y1, [0, 1, 2], 0.25)
	at_place(0, WM, 90, func() -> void: cross_gable((W1 - W0) / 2.0 + 0.25, M, WX + 0.25, Y2, WING_, LAMP_GABLE, GREEN, GREEN_F, 0.1, 0.42, 0.38))
	for i: int in [0, 2]:
		rafters(a[i], 6.05, 0.6 if i == 2 else 3.0, NAN if i == 2 else 6.8, 1.5, 0.55)
	at_place(5.2, W1 - 0.55, 0, func() -> void: guild_dormer(1.9, 7.7, 9.2, 10.5, 2.3, GEM_PANE, GREEN, GREEN_F))
	at_place(4.6, W0 + 0.55, 180, func() -> void: guild_dormer(1.9, 7.7, 9.2, 10.5, 2.3, GEM_PANE, GREEN, GREEN_F))


## Stair tower with eight sides, carried by slanting beams in the corner of the house.
func _tower() -> void:
	var n := 8
	var y0 := Y1 - 0.1
	for i in n:
		var a := 45.0 * i + 22.5
		var out := polar(O_C, 1.0, a + 22.5)
		if out.x < -0.8:      # inside the house
			if lod == 2:
				continue
		var p := func(y: float, e: float) -> Array: return [polar(TC, TR, a + 45.0, y), polar(TC, TR, a, y), polar(TC, TR, a, e), polar(TC, TR, a + 45.0, e)]
		if lod == 2:
			poly("", "plain", p.call(y0, TOP), out, FRAME_F)
			continue
		for k in 4:
			var lo := lerpf(y0, TOP, k / 4.0)
			if out.x < -0.6 and k < 2 or out.z < -0.8 and k < 1:
				continue
			luck_(T_LIT if (i + k) % 2 == 0 else T_CROSS, p.call(lo, lerpf(y0, TOP, (k + 1) / 4.0)), out, true)
	if lod < 2:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(TC, TR, 45.0 * i + 22.5, y0)), Vector3.DOWN, BEAM_C.darkened(0.4))
	if lod == 0:
		hoop(TC, TR + 0.12, y0 - 0.12, TR + 0.12, y0 + 0.25, n, Rect2(), 1, true, BEAM_C, 22.5, 382.5)
		hoop(TC, TR + 0.35, TOP - 0.5, TR + 0.05, TOP - 0.9, n, Rect2(), 1, true, BEAM_C, 22.5, 382.5)
		for q: Array in [[X1, 2.9, 1.7, 3.3], [X1, 1.9, 2.4, 2.4], [1.3, W1, 1.7, 2.9], [2.3, W1, 2.6, 2.2]]:
			timber(Vector3(q[0], 1.7, q[1]), Vector3(q[2], y0, q[3]), 0.32)
	tiled_cone(TC, TR + 0.62, TOP - 0.3, 6.6, n, GREEN, Color.WHITE, GREEN_F)


func _front() -> void:
	var f := room(X0, X1, Z0, Z1)[0]
	on_m(STRAP_DOOR, f, 3.2, 1.9, 0.6, 3.3, 0.08)
	door_steps(f, 3.2, 2.3, 0.6, 3)
	wall_lamp(f, 1.85, 2.1)
	wall_lamp(f, 4.5, 2.1)
	for u: float in [1.7, 4.85]:
		on_u(ARCH_GLASS, f, u, 0.9, 1.05)
	# The side of the house towards the yard: a hatch to the cellar, a window
	var g := room(X0, X1, Z0, Z1)[1]
	cellar(g, 0.5, 2.0, 1.2, 1.0)
	creeper(g, 2.7, 0.0, 1.3, 0.12, 3.5)
	creeper(f, 0.65, 0.0, 1.2, 0.62, 3.0)
	wall_lamp(room(X1, WX, W0, W1)[0], 6.2, 2.3)


func _back() -> void:
	var f := room(X0, X1, Z0, Z1)[2]
	if lod < 2:
		on_u(HATCH_, f, 2.0, 0.1, 1.5, 0.08, 2.4)
	on_u(ARCH_GLASS, f, 3.9, 0.9, 1.3)
	creeper(f, 0.6, 0.0, 1.5, 0.12, 3.8)
	log_pile(f, 2.9, 2.2, 1.2, 0.95)
	creeper(room(X1, WX, W0, W1)[2], 6.2, 0.0, 1.3, 0.12, 3.6)


## Left: a shed of boards with a bench and tools.
func _left() -> void:
	var f := room(X0, X1, Z0, Z1)[3]
	board_shed(f, 3.4, 7.4, 3.3, 1.75, 0.9)
	on_u(ARCH_GLASS, f, 2.2, 1.0, 1.2)
	on_u(ARCH_GLASS, f, 8.6, 1.0, 1.2)
	if lod == 0:
		timber(P(f, 4.4, 0.0, 0.5), P(f, 4.5, 2.2, 0.08), 0.12)
		timber(P(f, 4.9, 0.0, 0.5), P(f, 4.8, 2.0, 0.08), 0.12)


func _yard() -> void:
	on_land(4, func() -> void:
		log_pile(room(X0, X1, Z0, Z1 + 0.55)[0], 0.0, 1.9, 1.0, 0.8)
		barrel(Vector3(-7.0, -0.2, 3.2), 0.5, 1.4)
		if lod == 0:
			crate(-7.1, 1.4, 0.0, 0.45)
		tuft(-6.8, 0, 5.8, 1.1))
	on_land(3, func() -> void:
		barrel(Vector3(2.0, -0.2, 1.5), 0.5, 1.4)
		barrel(Vector3(1.1, -0.2, 6.4), 0.5, 1.4)
		if lod == 0:
			crate(2.1, 6.5, 0.0, 0.48)
			crate(6.9, 1.6, 0.0, 0.42)
		tuft(7.2, 0, 3.2, 1.1))
	on_land(2, func() -> void:
		barrel(Vector3(1.5, -0.2, -5.7), 0.5, 1.4)
		if lod == 0:
			crate(1.3, -6.8, 0.0, 0.48)
			crate(6.7, -5.7, 0.0, 0.42)
		tuft(7.2, 0, -6.4, 1.1))
	on_land(1, func() -> void:
		bench(Vector3(-6.7, 0, -4.2), 0.5, 1.7, 0.6)
		barrel(Vector3(-6.9, -0.2, -1.6), 0.45, 1.3)
		tuft(-5.4, 0, -7.0, 1.1))
