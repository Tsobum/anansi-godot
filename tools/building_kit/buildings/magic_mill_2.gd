extends MillParts
## Alchemist's Lab: a boarded watermill on a stone floor under mossy tiles, with a porch over stone stairs. A flume feeds the wheel, and the
## water falls into a pool inside a ring of stones.

const H := 4.3
const EAVE := 8.4
const RIDGE := 13.7


func layout() -> void:
	free = true
	var fine := lod == 0
	var w := room(-6.4, 1.2, -6.0, 3.0)
	for f in w:
		clad(f, 0, H, FIELD_STONES, 4.4, FIELD_)
		clad(f, H, EAVE, PLANKS_, 3.7, Color("94694a"))
		beam_(f, H - 0.15, 0.45)
	for i: int in [0, 2]:
		if lod < 2:
			gable(PLANK_GABLE, "millsolid", w[i], EAVE, RIDGE)
		else:
			poly("", "plain", [P(w[i], 0, EAVE, 0), P(w[i], w[i].len, EAVE, 0), P(w[i], w[i].len / 2, RIDGE, 0)], w[i].n, Color("8d6446"))
		corner(w[i], 0, H - 0.1, Color(0.9, 0.88, 0.84))
	if lod < 2:
		ridged(-6.4, 1.2, -6.0, 3.0, EAVE, RIDGE, false, MOSS_TILES, 0.6, [-1.0, 1.0], OAK_B, 2, "millsolid", Color("9a6848"))
	else:
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(-2.6 + 4.4 * s, 7.6, 3.6), Vector3(-2.6 + 4.4 * s, 7.6, -6.6), Vector3(-2.6, RIDGE, -6.6), Vector3(-2.6, RIDGE, 3.6)], Vector3(s, 1, 0), Color("8a6a4c"))
	stack(-2.6, -4.2, 11.2, 15.6, 0.7)
	at_place(0.75, -0.6, 90, func() -> void: loft(2.7, 8.6, 10.9, 12.5, 2.4, MOSS_TILES, PLANK_DORMER))
	at_place(-5.95, -2.2, 270, func() -> void: loft(2.7, 8.6, 10.9, 12.5, 2.4, MOSS_TILES, PLANK_DORMER))
	# Wheel, flume and pool
	turning = 22.0
	water_wheel(2.3, 4.0, 3.5, 0.0, 3.2)
	turning = 0.0
	flume(2.35, 3.95, 7.1, -7.7, -0.3, [-6.9, -3.6])
	if lod == 2:
		return
	pool_(Vector2(3.9, 0.6), 3.0, 4.7, 0.75)
	axle_pier(4.6, 5.8, 0.0, 0.95, 3.2)
	pour([Vector3(0, 7.55, -0.9), Vector3(0, 7.5, -0.2), Vector3(0, 6.6, 0.75), Vector3(0, 5.9, 2.35), Vector3(0, 4.2, 3.25), Vector3(0, 0.45, 3.75)], 2.5, 3.8)
	for q: Array in [[0.0, 0.9, 3.9], [90.0, 0.9, 3.9]]:      # where it lands
		crossed(Rect2(FALLS.position + Vector2(0, FALLS.size.y - 24), Vector2(FALLS.size.x, 24)), Vector3(3.15, 0.4, q[2]), 2.0, 0.55, q[0] + 20.0, "bath")
	# Windows and doors
	on_e(SHUTTER_WINDOW, w[0], 5.6, 2.6, 5.0, 7.1)
	on_e(SHUTTER_WINDOW, w[1], 1.5, 2.4, 5.0, 7.0)
	on_e(DARK_WINDOW, w[1], 7.4, 1.3, 5.4, 7.2)
	on_m(STRAP_DOOR, w[0], 1.7, 2.0, 4.6, 7.6, 0.08)
	on_e(SHUTTER_WINDOW, w[2], 2.0, 2.4, 5.0, 7.0)
	on_e(SHUTTER_WINDOW, w[2], 5.6, 2.4, 5.0, 7.0)
	on_m(STRAP_DOOR, w[2], 5.4, 2.0, 0.0, 3.1, 0.06)
	on_m(SMALL_WINDOW, w[2], 2.0, 1.1, 1.6, 3.2)
	for u: float in [1.7, 4.5, 7.3]:
		on_e(SHUTTER_WINDOW if u != 4.5 else DARK_WINDOW, w[3], u, 2.4 if u != 4.5 else 1.3, 5.0, 7.0)
		on_m(SMALL_WINDOW, w[3], u, 1.1, 1.5, 3.1)
	ivy(w[3], 3.0, 0.0, 5.4, 0.6, 6)
	ivy(w[2], 7.0, 0.0, 4.6, 0.5, 6)
	_porch(fine)
	_around(fine)


func _porch(fine: bool) -> void:
	# Landing of stone with the lower door in it, and stairs along the wall
	var l := room(-6.4, -3.1, 3.0, 4.7)
	for i: int in [0, 1, 3]:
		clad(l[i], 0, H, FIELD_STONES, 4.4, FIELD_)
	poly("", "paving", [Vector3(-6.4, H, 4.7), Vector3(-3.1, H, 4.7), Vector3(-3.1, H, 3.0), Vector3(-6.4, H, 3.0)], Vector3.UP, Color(0.9, 0.88, 0.85), [Vector2(0, 0.5), Vector2(1, 0.5), Vector2(1, 0), Vector2(0, 0)])
	on_m(STRAP_DOOR, l[0], 1.55, 2.1, 0.0, 3.2, 0.06)
	var x0 := -3.1
	var x1 := 1.4
	var n := 8 if fine else 3
	var f := room(x0, x1, 3.0, 4.7)
	var c := FIELD_STONES
	poly("", "millsolid", [P(f[0], 0, 0, 0), P(f[0], f[0].len, 0, 0), P(f[0], 0, H, 0)], f[0].n, Color.WHITE, [Vector2(c.position.x + 2, c.end.y - 2) / 512.0, (c.end - Vector2(4, 2)) / 512.0, (c.position + Vector2(2, 2)) / 512.0])
	poly("", "plain", [P(f[0], 0, ROOT, 0), P(f[0], f[0].len, ROOT, 0), P(f[0], f[0].len, 0, 0), P(f[0], 0, 0, 0)], f[0].n, FIELD_.darkened(0.1))
	poly("", "plain", [Vector3(x1, ROOT, 4.7), Vector3(x1, ROOT, 3.0), Vector3(x1, 0, 3.0), Vector3(x1, 0, 4.7)], Vector3(1, 0, 0), FIELD_.darkened(0.1))
	for i in n:
		var a := lerpf(x0, x1, float(i) / n)
		var b_ := lerpf(x0, x1, float(i + 1) / n)
		var y := H * (1.0 - (i + 0.5) / n)
		poly("", "plain", [Vector3(a, y, 4.75), Vector3(b_, y, 4.75), Vector3(b_, y, 3.0), Vector3(a, y, 3.0)], Vector3.UP, FIELD_.lightened(0.25))
		poly("", "plain", [Vector3(b_, y - H / n, 4.75), Vector3(b_, y - H / n, 3.0), Vector3(b_, y, 3.0), Vector3(b_, y, 4.75)], Vector3(1, 0, 0), FIELD_.darkened(0.02))
		if fine:
			poly("", "plain", [Vector3(a, y - 0.3, 4.76), Vector3(b_, y - 0.3, 4.76), Vector3(b_, y, 4.76), Vector3(a, y, 4.76)], Vector3(0, 0, 1), FIELD_.lightened(0.12))
	bars(Vector3(-3.0, H, 4.6), Vector3(x1 - 0.2, 0.3, 4.6), Vector3(0, 0, 1), 1.15)
	bars(Vector3(-6.3, H, 4.6), Vector3(-3.2, H, 4.6), Vector3(0, 0, 1), 1.1)
	bars(Vector3(-6.3, H, 3.0), Vector3(-6.3, H, 4.6), Vector3(-1, 0, 0), 1.1)
	for x: float in [-6.25, -3.15]:
		pole(Vector3(x, H, 4.55), Vector3(x, 7.5, 4.55), 0.15, 0.15, 4 if fine else 3, OAK_B)
	lean(MOSS_TILES, Vector3(-6.9, 7.3, 5.1), Vector3(-2.6, 7.3, 5.1), Vector3(-2.6, 8.7, 3.0), Vector3(-6.9, 8.7, 3.0), OAK_B, "millsolid")
	if fine:
		pole(Vector3(1.2, -1.0, 4.6), Vector3(1.2, 1.6, 4.6), 0.14, 0.14, 4, OAK_B, true)
		small_lamp(l[0], 2.95, 2.3)


func _around(fine: bool) -> void:
	on_land(4, func() -> void:
		for p: Array in [[-3.2, 5.5, 1.6], [-2.0, 5.6, 1.45]]:
			sack_(Vector3(p[0], -0.1, p[1]), p[2])
		barrel(Vector3(-7.2, -0.2, 2.6), 0.62, 1.8)
		crate(-7.2, 4.1, -0.1, 0.55))
	on_land(3, func() -> void:
		rushes(6.6, 4.6)
		if fine:
			rushes(1.6, 6.3, 1.7)
			stone(Vector3(2.3, 0, 5.9), 0.55, 0.55)
			stone(Vector3(6.6, 0, 3.3), 0.5, 0.5))
	on_land(2, func() -> void:
		rail_fence(PackedVector2Array([Vector2(7.3, -5.4), Vector2(7.3, -1.8)]), 1.05)
		rushes(6.3, -3.0, 1.8)
		barrel(Vector3(1.9, -0.2, -6.9), 0.6, 1.7))
	on_land(1, func() -> void:
		at_place(-4.6, -6.0, 180, func() -> void: logs(room(-1.3, 1.3, -0.1, 0.0)[0], 1.3, 2.4, 1.5, 0.9)))
