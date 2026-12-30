extends MillParts
## Apothecary: an old round windmill of field stones with flaking plaster and a cap of dark shakes. Its sails look to the front corner.

const C := Vector2(-1.0, -1.0)
const R0 := 4.3
const R1 := 3.35
const TOP := 9.2


func _r(y: float) -> float:
	return lerpf(R0, R1, y / TOP)


func _hole(cell: Rect2, deg: float, w: float, y0: float, y1: float, sheet := "mill") -> void:
	on_cone(cell, C, Vector2(_r(y0), _r(y1)), 12 if lod == 0 else 8, deg, w, y0, y1, sheet)


func layout() -> void:
	free = true
	var n: int = [12, 8, 6][lod]
	var first := 0.0 if lod == 0 else 22.5
	if lod == 2:
		cone(C, R0, _r(5.6), ROOT, 5.6, n, FIELD_, Rect2(), 1)
		cone(C, _r(5.6), R1, 5.6, TOP, n, Color("cfc3a8"), Rect2(), 1)
	else:
		cone(C, R0, R0, ROOT, 0.0, n, FIELD_.darkened(0.1), Rect2(), 1, first)
		cone(C, R0, _r(5.0), 0.0, 5.0, n, Color.WHITE, FIELD_STONES, 3 if lod == 0 else 4, first)
		cone(C, _r(5.0), R1, 5.0, TOP, n, Color.WHITE, OLD_PLASTER, 3 if lod == 0 else 4, first)
	round_roof(C, [[4.05, 8.75], [3.5, 10.9], [2.3, 12.7], [0.0, 14.3]] if lod < 2 else [[4.05, 8.75], [2.6, 12.4], [0.0, 14.3]], n, SHAKES if lod < 2 else Rect2(), "millsolid" if lod < 2 else "plain", Color.WHITE if lod < 2 else Color("6b5548"), first)
	flat_disc(C, 4.05, 8.75, n, false, OAK_B.darkened(0.35), first)
	if lod == 0:
		pole(Vector3(C.x, 14.1, C.y), Vector3(C.x, 15.4, C.y), 0.2, 0.0, 4, OAK_B)
	# Lofts in the cap: the sails' shaft in front, the hoist behind
	at_place(C.x + 2.65, C.y + 2.65, 45, func() -> void: loft(2.3, 8.9, 11.2, 12.4, 1.9, SHAKES))
	at_place(C.x - 2.5, C.y - 2.5, 225, func() -> void:
		loft(2.0, 8.9, 10.8, 11.9, 1.8, SHAKES)
		on_e(DARK_WINDOW, room(-1.0, 1.0, -1.0, 0.0)[0], 1.0, 1.0, 9.3, 10.6)
		if lod == 0:
			pole(Vector3(0, 10.5, -0.2), Vector3(0, 10.7, 1.5), 0.13, 0.11, 4, OAK_B, true)
			pole(Vector3(0, 10.6, 1.35), Vector3(0, 7.6, 1.35), 0.05, 0.05, 3, Color("b79a68"))
			block("plain", -0.14, 0.14, 7.2, 7.65, 1.25, 1.45, IRON, IRON))
	var d := Vector3(1, 0, 1).normalized()
	turning = 20.0
	sails(Vector3(C.x, 10.5, C.y) + d * 4.55, d, SAIL_LONG, 7.4, 2.3, 0.5, 1.6)
	turning = 0.0
	if lod == 2:
		return
	# The pole that turns the cap into the wind
	var out := polar(O_C, 1.0, 195.0)
	var end := Vector3(C.x, 10.3, C.y) + out * 5.0
	pole(Vector3(C.x, 10.0, C.y) + out * 3.2, end + out * 0.4, 0.17, 0.15, 4 if lod == 0 else 3, OAK_B, true)
	pole(end + Vector3(0, 0.5, 0), Vector3(C.x, 3.4, C.y) + out * 4.15, 0.15, 0.17, 4 if lod == 0 else 3, OAK_B)
	# Door, lamp and windows
	var q := 15.0 if lod == 0 else 0.0
	_hole(STRAP_DOOR, 15.0 + (0.0 if lod == 0 else -15.0), 2.2, 0.0, 3.2, "barracks")
	_hole(BRICK_WINDOW, 45, 1.25, 5.0, 6.9)
	_hole(BRICK_WINDOW, 15 - q if lod > 0 else 345.0, 1.15, 4.2, 6.0)
	_hole(BRICK_WINDOW, 90 - q if lod == 0 else 90.0, 1.2, 3.2, 5.1)
	_hole(BRICK_WINDOW, 135, 1.15, 5.9, 7.6)
	_hole(BRICK_WINDOW, 225, 1.2, 3.6, 5.5)
	_hole(BRICK_WINDOW, 255 if lod == 0 else 270, 1.15, 6.0, 7.7)
	_hole(BRICK_WINDOW, 285 if lod == 0 else 315, 1.2, 2.6, 4.4)
	if lod == 0:
		small_lamp(drum_side(C, 4.12, 12, 1, 0.0), 1.6, 2.4)
		for i in 2:
			block("plain", 3.1 + i * 0.5, 3.65 + i * 0.5, -0.8, 0.42 - i * 0.2, -0.8 + i * 0.1, 1.0 - i * 0.1, FIELD_, FIELD_.lightened(0.2))
	vine(C, 4.2, 58, 74, 0.6, 4.4, 2, 1.2)
	vine(C, 4.25, 118, 150, 0.6, 3.6, 3, 1.3)
	vine(C, 4.25, 262, 236, 0.6, 5.2, 3, 1.3)
	vine(C, 4.25, 318, 334, 0.6, 3.8, 2, 1.2)
	_around()


func _around() -> void:
	on_land(3, func() -> void:
		at_place(2.8, 5.3, 20, barrow)
		at_place(4.7, 3.6, -60, func() -> void: logs(room(-1.0, 1.0, -0.4, 0.4)[0], 1.0, 2.0, 1.2, 0.5)))
	on_land(4, func() -> void:
		for p: Array in [[-0.6, 4.4, 1.7], [-1.9, 4.6, 1.5], [0.6, 4.7, 1.4]]:
			sack_(Vector3(p[0], -0.1, p[1]), p[2])
		barrel(Vector3(-3.7, -0.2, 4.3), 0.68, 1.9)
		barrel(Vector3(-5.0, -0.2, 3.6), 0.62, 1.7)
		# Lean-to for the horse's hay
		at_place(-6.2, 1.3, 270, func() -> void:
			for x: float in [-1.0, 1.0]:
				leg(x, 1.2, 2.1, 0.13)
			for i: int in [1, 2, 3]:
				var f := room(-1.1, 1.1, -0.5, 1.2)[i]
				e_(PLANKS_, [P(f, 0, -0.3, 0), P(f, f.len, -0.3, 0), P(f, f.len, 1.3 if i != 2 else 2.4, 0), P(f, 0, 1.3 if i != 2 else 2.4, 0)], f.n, true, true)
			lean(PLANK_GATE, Vector3(-1.4, 2.0, 1.5), Vector3(1.4, 2.0, 1.5), Vector3(1.4, 2.9, -0.7), Vector3(-1.4, 2.9, -0.7), OAK_B, "hallsolid")))
	on_land(1, func() -> void:
		at_place(-4.9, -5.1, 225, func() -> void: logs(room(-1.4, 1.4, -0.4, 0.4)[0], 1.4, 2.6, 1.3, 0.6))
		barrel(Vector3(-2.4, -0.2, -6.3), 0.66, 1.9)
		if lod == 0:
			sack_(Vector3(-1.1, -0.1, -6.2), 1.5))
	on_land(2, func() -> void:
		at_place(5.7, -5.4, 0, wheat)
		rail_fence(PackedVector2Array([Vector2(3.8, -7.3), Vector2(7.5, -7.3), Vector2(7.5, -3.6)]), 1.05)
		barrel(Vector3(3.6, -0.2, -3.6), 0.64, 1.8)
		crate(4.4, -1.9, -0.1, 0.55))
