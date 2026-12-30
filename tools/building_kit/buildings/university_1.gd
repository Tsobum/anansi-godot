extends SchoolParts
## School: two white domes set with glass bubbles and pearls, gilded oval windows, a swept porch, a gothic tower on top.

const R := 7.3
const RD := 4.7


func layout() -> void:
	free = true
	var n := sides(18, 12)
	var m := sides(14, 10)
	# Walls, then the domes
	for q: Array in [[HALL_, R, 3.4, 6.3, n], [DOME_, RD, 2.7, 4.4, m]]:
		var c: Vector2 = q[0]
		hoop(c, q[1], ROOT, q[1], q[2], q[4], Rect2(), 1, true, Color("dad3c7"))
		bubble_dome(c, q[1], q[2], q[3], q[4], sides(6, 4, 2), SHELL, Color("cdd8de"))
	great_tower(8.9, false)
	hoop(HALL_, 3.7, 8.2, 3.5, 9.0, sides(10, 6), Rect2(), 1, true, WHITE_)
	disc_(HALL_, 3.5, 9.0, sides(10, 6))
	needle_crown()
	if lod < 2:
		_ovals(HALL_, R, n, [0, 1, 3, 7, 8, 10, 11, 13, 14], 1.0, 3.7)
		_ovals(DOME_, RD, m, [0, 1, 2, 12, 13, 11, 10], 0.8, 3.0)
		# Buttresses at the back
		for a: float in [232.0, 268.0, 196.0]:
			var o := polar(HALL_, R + 0.15, a)
			pole(Vector3(o.x, ROOT, o.z), Vector3(o.x, 3.9, o.z), 0.62, 0.46, 4, WHITE_)
			turret_(Vector3(o.x, 3.9, o.z), 1.2, 0.3, 2.9, WHITE_)
		at_place(polar(HALL_, R - 0.1, 212.0).x, polar(HALL_, R - 0.1, 212.0).z, 90.0 - 212.0, func() -> void:      # back door
			s_(WOODEN, [Vector3(-0.85, 0.9, 0.32), Vector3(0.85, 0.9, 0.32), Vector3(0.85, 3.7, 0.32), Vector3(-0.85, 3.7, 0.32)], Vector3(0, 0, 1))
			block("plain", -1.0, 1.0, ROOT, 0.9, -0.5, 0.8, WHITE_, WHITE_L)
			at_place(0, 0.8, 0, func() -> void: step_flight(1.7, 0.0, 0.9, 1.2, true)))
		_side_porch()
	at_place(-2.2, 4.6, 0.0, func() -> void: porch(4.4, 1.0, WHITE_SCALES, Color(1.0, 0.99, 0.97), WHITE_, WOODEN))
	hedge_ring(HALL_, R - 0.1, R + 0.85, 0.0, 1.0, 38.0, 66.0, sides(3, 2), true)
	hedge_ring(HALL_, R - 0.1, R + 0.85, 0.0, 1.0, 126.0, 150.0, 2, true)
	hedge_ring(HALL_, R - 0.1, R + 0.85, 0.0, 1.0, 236.0, 264.0, sides(3, 2), true)
	hedge_ring(DOME_, RD - 0.1, RD + 0.4, 0.0, 0.95, -82.0, 72.0, sides(9, 6), true)


func needle_crown() -> void:
	if lod == 2:
		cone(HALL_, 1.5, 0.0, 17.0, 22.5, 4, WHITE_L, Rect2(), 1)
		cone(DOME_, 0.8, 0.0, 6.9, 10.3, 4, GILT, Rect2(), 1)
		return
	var n := sides(8, 5)
	hoop(HALL_, 1.25, 14.6, 1.15, 16.4, n, Rect2(), 1, true, WHITE_)
	hoop(HALL_, 1.3, 16.4, 0.72, 18.2, n, Rect2(), 1, true, WHITE_L)
	hoop(HALL_, 0.72, 18.2, 0.24, 20.4, n, Rect2(), 1, true, WHITE_L)
	needle(Vector3(HALL_.x, 20.2, HALL_.y), 3.2, 0.42)
	hoop(DOME_, 1.05, 6.9, 0.3, 7.9, n, Rect2(), 1, true, WHITE_L)
	needle(Vector3(DOME_.x, 7.8, DOME_.y), 2.9, 0.34)


func _ovals(c: Vector2, r: float, n: int, which: Array, y0: float, y1: float) -> void:
	for i: int in which:
		var f := drum_side(c, r, n, i * n / (18 if c == HALL_ else 14), 0.0)
		on_s(OVAL, f, f.len / 2, 1.75 if c == HALL_ else 1.45, y0, y1, 0.1)
		if lod == 0:
			poly("", "plain", [P(f, 0, (y0 + y1) / 2 - 0.07, 0.05), P(f, f.len, (y0 + y1) / 2 - 0.07, 0.05), P(f, f.len, (y0 + y1) / 2 + 0.07, 0.05), P(f, 0, (y0 + y1) / 2 + 0.07, 0.05)], f.n, GILT)


## Small porch with a round roof on the left.
func _side_porch() -> void:
	at_place(-7.6, -1.2, -90.0, func() -> void: vaulted_porch(3.0, WHITE_SCALES))
