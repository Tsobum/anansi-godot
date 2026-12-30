extends DockParts
## Air Docks: a great round tower of stone and iron with a beacon on top; four piers in the air, two cranes, a ship with sails on
## one side and an airship on the other; pipes, gears and a copper vessel at its foot.

const LIMEY := Color(1.10, 1.07, 0.98)


func layout() -> void:
	_build()
	grow(1.93, 1.7)


func _build() -> void:
	meadow([3.95, 4.2, 4.6, 4.1, 3.9, 4.3, 4.6, 4.0, 3.95, 4.3, 4.6, 4.0, 3.9, 4.2, 4.5, 4.1], 0.0)
	var n := 8 if lod < 2 else 6
	var c := Vector2.ZERO
	poly("", "paving" if lod < 2 else "plain", range(8).map(func(i: int) -> Vector3: return polar(c, 2.5 if i % 2 else 2.9, 45.0 * i, 0.07)), Vector3.UP, Color(1.02, 0.96, 0.86) if lod < 2 else Color("bfb39b"))
	# Tower: broad foot of stone, middle and head of stone between iron posts
	shaft(c, 1.55, 1.28, DEEP, 3.4, n, 22.5, LIMEY)
	ring_deck(c, 1.1, 1.85, 3.4, n, 22.5, [3] if lod < 2 else [])
	for i in n:
		var a := 360.0 / n * i + 22.5
		var f := drum_side(c, 1.2, n, i)
		on_wall(IRON_STONE, f, 0, f.len, 3.4, 5.5, 0.0, "docksolid")
		on_wall(IRON_WINDOW if i % 2 == 0 else IRON_STONE, f, 0, f.len, 5.5, 7.5, 0.0, "docksolid")
		var h := drum_side(c, 0.98, n, i)
		on_wall(IRON_WINDOW if i % 2 == 1 else IRON_STONE, h, 0, h.len, 7.5, 9.4, 0.0, "docksolid")
	ring_deck(c, 0.9, 1.9, 7.5, n, 22.5, [0, 1, 2, 3, 4, 5, 6, 7].filter(func(i: int) -> bool: return i % 2 == 1))
	ring_deck(c, 0.3, 1.15, 9.4, n, 22.5)
	# Four piers
	for i in 4:
		var w := polar(c, 1.75, 90.0 * i)
		at_place(w.x, w.z, 90.0 - 90.0 * i, func() -> void: pier_(2.1, 0.42, 7.5, [ANCHOR, CHAIN, Rect2(), CHAIN][i]))
	_beacon()
	# Cranes on the roof
	var o := Vector3(-0.35, 9.4, 0.35)
	var u := Vector3(-0.707, 0, 0.707)
	d_(ARCH_CRANE, [o + u * 3.05, o - u * 0.1, o - u * 0.1 + Vector3(0, 2.3, 0), o + u * 3.05 + Vector3(0, 2.3, 0)], Vector3(1, 0, 1), false, true, Color(0.66, 0.68, 0.72))
	var v := Vector3(0.45, 9.4, -0.45)
	d_(COPPER_CRANE, [v + u * 0.25, v - u * 2.0, v - u * 2.0 + Vector3(0, 2.1, 0), v + u * 0.25 + Vector3(0, 2.1, 0)], Vector3(1, 0, 1), false, true)
	at_place(-2.2, 2.35, 180, func() -> void: sky_ship(0.98), 6.9)
	at_place(2.45, -2.35, 20, func() -> void: airship(0.98, Color(1.04, 1.0, 0.92)), 8.9)
	vessel(Vector3(-2.3, 0, 0.9), 0.58, 1.25, BOILER, Color(1.12, 1.0, 0.8))
	if lod == 2:
		return
	# Doors, gears, pipes
	on_k(ARCHED_DOOR, drum_side(c, 1.5, 8, 0), 0.57, 0.85, 0.06, 1.6, 0.03)
	on_k(ARCHED_DOOR, drum_side(c, 1.5, 8, 4), 0.57, 0.85, 0.06, 1.6, 0.03)
	on_k(ARCHED_DOOR, drum_side(c, 1.2, 8, 0), 0.46, 0.66, 3.45, 4.85, 0.05)
	on_k(ARCHED_DOOR, drum_side(c, 1.2, 8, 5), 0.46, 0.66, 3.45, 4.85, 0.05)
	on_k(ARCHED_DOOR, drum_side(c, 0.98, 8, 0), 0.37, 0.56, 7.55, 8.85, 0.05)
	on_d(GEARS, drum_side(c, 1.2, 8, 1), 0.46, 0.86, 3.9, 5.05, 0.06)
	on_d(GEARS, drum_side(c, 1.2, 8, 6), 0.46, 0.86, 3.9, 5.05, 0.06)
	for q: Array in [[1, PIPES, 0.95], [2, PIPES_2, 0.8], [6, PIPES, 0.95], [3, PIPES_2, 0.8], [7, PIPES_2, 0.75]]:
		var f := drum_side(c, 1.42, 8, q[0])
		on_d(q[1], f, f.len / 2, q[2], 0.05, 3.1, 0.14)
	_stair()
	if lod > 0:
		return
	pole(Vector3(-2.3, 1.95, 0.9), Vector3(-2.3, 2.45, 0.9), 0.09, 0.09, 4, COPPER_)
	pole(Vector3(-2.3, 2.4, 0.9), Vector3(-1.1, 2.75, 0.55), 0.09, 0.09, 4, COPPER_)
	barrel(Vector3(-2.7, 0.0, 1.9), 0.22, 0.6)
	barrel(Vector3(-1.3, 0.0, 2.2), 0.22, 0.6)
	crate(-0.75, 2.45, 0.06, 0.24)
	crate(1.95, -1.7, 0.0, 0.22)
	crate(2.3, -1.35, 0.0, 0.18)
	barrel(Vector3(1.6, 0.0, -2.05), 0.18, 0.5)
	at_place(1.2, 2.75, 30, func() -> void: pile(0.55, 0.24, 0.32))
	for i: int in [0, 4]:
		small_lamp(drum_side(c, 1.5, 8, i), 0.05, 1.3)
		small_lamp(drum_side(c, 1.5, 8, i), 1.1, 1.3)
	for q: Array in [[25, 3.3], [70, 3.4], [330, 3.5], [250, 3.4]]:
		bollard(polar(c, q[1], q[0], 0.05), 0.15)
	for q: Array in [[0.4, 2.9], [2.2, 1.0]]:
		d_(COIL_, [Vector3(q[0] - 0.26, 0.09, q[1] + 0.26), Vector3(q[0] + 0.26, 0.09, q[1] + 0.26), Vector3(q[0] + 0.26, 0.09, q[1] - 0.26), Vector3(q[0] - 0.26, 0.09, q[1] - 0.26)], Vector3.UP)
	for q: Array in [[2.9, 2.4], [-2.6, -2.6], [2.7, -3.0]]:
		posy(Vector3(q[0], 0.05, q[1]), 0.65, 0.42, q[0] * 40.0)


func _beacon() -> void:
	var n := 6 if lod == 0 else 4
	var y := 9.4
	pole(Vector3(0, y, 0), Vector3(0, y + 0.6, 0), 0.44, 0.27, n, IRON_.darkened(0.1))
	for i in n:
		var a := 360.0 * i / n
		var z := a + 360.0 / n
		d_(part_of(LAMP_GLASS, 0.25, 0.75), [polar(O_C, 0.27, z, y + 0.6), polar(O_C, 0.27, a, y + 0.6), polar(O_C, 0.27, a, y + 1.2), polar(O_C, 0.27, z, y + 1.2)], polar(O_C, 1.0, (a + z) / 2), true)
	pole(Vector3(0, y + 1.18, 0), Vector3(0, y + 1.45, 0), 0.34, 0.2, n, GILT.darkened(0.15))
	if lod < 2:
		pole(Vector3(0, y + 1.45, 0), Vector3(0, y + 1.62, 0), 0.2, 0.03, n, GILT)
		board(WEATHER_VANE, Vector3(-0.3, y + 1.55, 0.3), Vector3(0.3, y + 1.55, -0.3), 1.05)


## Wooden flight outside, from the lower deck up to the piers.
func _stair() -> void:
	var a := Vector3(-1.75, 3.4, 0.75)
	var m := Vector3(-1.95, 5.3, -0.75)
	var s := Vector3(-0.5, 0, 0)
	for q: Array in [[a, m], [Vector3(-1.4, 5.3, -1.2), Vector3(-0.75, 7.35, -1.75)]]:
		var p: Vector3 = q[0]
		var e: Vector3 = q[1]
		var w := s if q[0] == a else Vector3(-0.25, 0, -0.42)
		d_(PALE_PLANKS, [p, p + w, e + w, e], Vector3(0, 1, 0), true, false, Color(0.86, 0.68, 0.54))
		d_(PALE_PLANKS, [p, p + w, e + w, e], Vector3(0, -1, 0), true, false, Color(0.5, 0.4, 0.34))
		d_(part_of(BARS, 0.0, 0.75), [p + w, e + w, e + w + Vector3(0, 0.55, 0), p + w + Vector3(0, 0.55, 0)], w, false, true)
	d_(PIER, [m + s, m, Vector3(-1.05, 5.3, -1.15), Vector3(-1.75, 5.3, -1.75)], Vector3.UP, true)
	board(part_of(BARS, 0.0, 0.6), m + s, Vector3(-1.75, 5.3, -1.75), 0.55)
