extends DockParts
## Airfield: a stone tower with an arched crane holds the first airship over a raised dock; gas in a white ball, a new hull on blocks.

const T := Vector2(1.55, -2.2)


func layout() -> void:
	_build()
	grow(1.93, 1.7)


func _build() -> void:
	meadow([3.95, 4.2, 4.6, 4.1, 3.9, 4.3, 4.6, 4.0, 3.95, 4.3, 4.6, 4.0, 3.9, 4.2, 4.5, 4.1], 1.7, Vector2(-0.1, 0.9))
	var n := 8 if lod == 0 else 6 if lod == 1 else 4
	var grey := Color(0.98, 1.0, 1.0)
	shaft(T, 1.0, 0.8, DEEP, 6.3, n, 22.5, grey)
	ring_deck(T, 0.4, 1.35, 6.3, 6 if lod < 2 else 4, 0.0)
	shaft(T, 0.6, 0.58, 6.3, 8.2, n, 22.5, grey)
	flat_disc(T, 0.58, 8.2, n, true, CHALK, 22.5)
	pole(v3(T, 8.2), v3(T, 9.9), 0.07, 0.04, 4 if lod == 0 else 3, COPPER_)
	# Crane over the airship
	var foot := Vector3(T.x - 0.75, 6.3, T.y + 0.75)
	var out := Vector3(-0.707, 0, 0.707)
	d_(ARCH_CRANE, [foot + out * 2.75, foot - out * 0.15, foot - out * 0.15 + Vector3(0, 2.55, 0), foot + out * 2.75 + Vector3(0, 2.55, 0)], Vector3(1, 0, 1), false, true, Color(0.86, 0.58, 0.40))
	at_place(-1.15, 0.15, 215, func() -> void: airship(1.12, Color(0.98, 0.70, 0.46)), 5.75)
	_dock()
	at_place(-2.5, -2.1, 205, func() -> void: wreck(1.05, false))
	at_place(-2.55, 1.35, 35, func() -> void: tent_(0.66, 0.85, 1.3, PLAIN_TENT, PLAIN_DOOR))
	at_place(-1.4, 2.85, 50, func() -> void: tent_(0.58, 0.75, 1.15, STRIPED, STRIPED_DOOR))
	vessel(Vector3(3.0, 0, -0.35), 0.78, 1.45, BALLOON)
	at_place(2.45, 2.0, 35, func() -> void: pile(0.85, 0.38, 0.62))
	if lod == 2:
		return
	vessel(Vector3(2.35, 0, 0.75), 0.38, 0.4, BOILER)
	# Pipes, door, gauge
	for q: Array in [[0, PIPES, 0.72, 2.2, 5.0], [6, PIPES_2, 0.6, 2.2, 5.6], [2, PIPES_2, 0.6, 0.0, 3.2]]:
		var f := drum_side(T, 0.93, 8, q[0])
		on_d(q[1], f, f.len / 2, q[2], q[3], q[4], 0.08)
	on_k(ARCHED_DOOR, drum_side(T, 0.93, 8, 1), 0.36, 0.62, 2.2, 3.45, 0.06)
	on_k(ARCHED_DOOR, drum_side(T, 1.0, 8, 5), 0.38, 0.62, 0.05, 1.3, 0.04)
	on_k(ARCHED_DOOR, drum_side(T, 0.6, 8, 7), 0.23, 0.44, 6.3, 7.35, 0.04)
	on_wall(SLIT, drum_side(T, 0.88, 8, 1), 0.2, 0.45, 4.3, 5.0, 0.05, "extras")
	on_wall(SLIT, drum_side(T, 0.88, 8, 4), 0.2, 0.45, 3.4, 4.1, 0.05, "extras")
	if lod > 0:
		return
	for i in 4:     # battlements
		var a := 90.0 * i + 22.5
		var p := polar(T, 0.55, a)
		pole(Vector3(p.x, 8.15, p.z), Vector3(p.x, 8.5, p.z), 0.16, 0.16, 4, CHALK, true)
	pole(Vector3(3.3, 0, 1.0), Vector3(3.3, 0.85, 1.0), 0.3, 0.26, 5, COPPER_)     # boiler
	pole(Vector3(3.3, 0.85, 1.0), Vector3(3.3, 1.1, 1.0), 0.26, 0.08, 5, COPPER_.lightened(0.1))
	pole(Vector3(3.3, 1.05, 1.0), Vector3(3.3, 1.55, 1.0), 0.07, 0.08, 4, COPPER_, true)
	for q: Array in [[75, 1.9], [130, 1.75], [185, 1.8]]:
		bollard(polar(Vector2(-0.1, 0.9), q[1], q[0], 0.05), 0.16)
	crate(-0.35, 3.45, 0.0, 0.25)
	barrel(Vector3(-3.35, 0.0, -0.4), 0.17, 0.46)
	at_place(0.75, 2.6, 20, func() -> void: bench(Vector3(0, 0.05, 0), 0.7, 0.24, 0.3))
	at_place(1.4, 3.05, 0, func() -> void: pile(0.55, 0.28, 0.36))
	small_lamp(drum_side(T, 0.93, 8, 1), 0.05, 3.1)
	crate(0.2, 3.6, 0.0, 0.19)
	barrel(Vector3(0.2, 0.0, 3.1), 0.2, 0.55)
	for q: Array in [[2.6, 3.0], [-3.4, -0.3], [3.2, -2.7], [-0.6, -3.5]]:
		posy(Vector3(q[0], 0.05, q[1]), 0.6, 0.4, q[0] * 40.0)


## Raised walk from the tower's door to the landing ground, with stairs.
func _dock() -> void:
	var y := 2.15
	var a := Vector3(1.35, y, -1.3)
	var e := Vector3(-0.35, y, 1.55)
	var s := (e - a).cross(Vector3.UP).normalized() * 0.46
	d_(PIER, [a - s, e - s, e + s, a + s], Vector3.UP, true)
	d_(PIER, [Vector3(0.6, y, -1.0), Vector3(2.5, y, -1.0), Vector3(2.5, y, -1.7), Vector3(0.6, y, -1.7)], Vector3.UP, true)
	if lod == 2:
		return
	for k: float in [-1.0, 1.0]:
		poly("", "plain", [a + s * k - Vector3(0, 0.16, 0), e + s * k - Vector3(0, 0.16, 0), e + s * k, a + s * k], s * k, LOG)
		if k > 0:
			board(BARS, a.lerp(e, 0.05) + s * k, a.lerp(e, 0.55) + s * k, 0.5, Color(1.0, 0.72, 0.5))
		else:
			board(BARS, a.lerp(e, 0.2) + s * k, e + s * k, 0.5, Color(1.0, 0.72, 0.5))
	board(part_of(BARS, 0.0, 0.5), e - s, e + s, 0.5, Color(1.0, 0.72, 0.5))
	board(BARS, Vector3(2.5, y, -1.0), Vector3(1.5, y, -1.0), 0.5, Color(1.0, 0.72, 0.5))
	board(TRESTLE, Vector3(e.x, 0, e.z) - s, Vector3(e.x, 0, e.z) + s, y - 0.1)
	for t: float in [0.45, 1.0]:
		for k: float in [-1.0, 1.0]:
			var q := a.lerp(e, t) + s * k * 0.95
			pole(Vector3(q.x, 0, q.z), q, 0.07, 0.06, 4 if lod == 0 else 3, OAK_)
	if lod == 0:
		for x: float in [0.7, 2.4]:
			pole(Vector3(x, 0, -1.1), Vector3(x, y, -1.1), 0.07, 0.06, 4, OAK_)
		d_(MOORING, [Vector3(-1.75, y - 0.1, 0.15), Vector3(-0.55, y - 0.1, 0.15), Vector3(-0.75, 4.4, 0.15), Vector3(-1.55, 4.4, 0.15)], Vector3(0, 0, 1), false, true)
	at_place(0.95, 0.35, 0, func() -> void: _curl())


## Curling stair on the right of the walk.
func _curl() -> void:
	stone_stairs(Vector2(-0.75, 0.55), 0.55, 1.15, 75.0, -40.0, 0.0, 2.15, 8)
