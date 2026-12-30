extends DockParts
## Landing Strip: a camp around a round landing ground; a lone stone pillar with stairs, a lookout, a scaffold, half a wreck.


func layout() -> void:
	_build()
	grow(1.93, 1.7)


func _build() -> void:
	meadow([3.95, 4.2, 4.6, 4.1, 3.9, 4.3, 4.6, 4.0, 3.95, 4.3, 4.6, 4.0, 3.9, 4.2, 4.5, 4.1], 1.75, Vector2(0.2, 0.5))
	# Pillar with winding stairs; lookout on posts beside it
	var p := Vector2(1.5, -2.3)
	shaft(p, 0.44, 0.38, DEEP, 7.2, 8 if lod == 0 else 5 if lod == 1 else 4, 0.0, Color(1.05, 1.05, 1.0))
	flat_disc(p, 0.38, 7.2, 8 if lod == 0 else 5, true, CHALK)
	stone_stairs(p, 0.4, 1.35, 70.0, -165.0, 0.0, 3.6, 12)
	var x0 := -0.75
	var x1 := 0.65
	for q: Vector2 in [Vector2(x0, -1.7), Vector2(x1, -1.7), Vector2(x0, -3.1), Vector2(x1, -3.1)]:
		pole(v3(q, 0), v3(q, 4.7 if lod < 2 else 3.7), 0.1, 0.09, 4 if lod == 0 else 3, OAK_)
	d_(PIER, [Vector3(x0 - 0.1, 3.75, -1.6), Vector3(x1 + 0.1, 3.75, -1.6), Vector3(x1 + 0.1, 3.75, -3.2), Vector3(x0 - 0.1, 3.75, -3.2)], Vector3.UP, true)
	at_place(-2.35, -1.75, 215, func() -> void: wreck(1.12, true))
	at_place(-2.45, 1.2, 35, func() -> void: tent_(0.72, 0.95, 1.35, PLAIN_TENT, PLAIN_DOOR))
	at_place(-1.15, 2.7, 50, func() -> void: tent_(0.62, 0.8, 1.2, STRIPED, STRIPED_DOOR))
	at_place(3.0, -0.6, 65, func() -> void: pile(0.95, 0.4, 0.75))
	at_place(2.75, 1.35, 35, func() -> void: pile(0.85, 0.38, 0.62))
	_scaffold()
	if lod == 2:
		return
	at_place(1.55, 2.85, 0, func() -> void: pile(0.6, 0.3, 0.4))
	for f in room(x0 - 0.05, x1 + 0.05, -3.15, -1.65):
		board(part_of(BARS, 0.0, 0.5), P(f, 0, 3.75, 0), P(f, f.len, 3.75, 0), 0.7, Color(1.0, 0.72, 0.5))
	if lod > 0:
		return
	for f in [room(x0, x1, -3.1, -1.7)[0], room(x0, x1, -3.1, -1.7)[1]]:
		pole(P(f, 0.05, 2.6, 0), P(f, 0.75, 3.7, 0), 0.06, 0.06, 3, OAK_)
		pole(P(f, f.len - 0.05, 2.6, 0), P(f, f.len - 0.75, 3.7, 0), 0.06, 0.06, 3, OAK_)
	for q: Array in [[60, 2.1], [115, 2.0], [170, 2.1], [235, 1.95], [0, 2.1]]:
		bollard(polar(Vector2(0.2, 0.5), q[1], q[0], 0.05), 0.17)
	crate(0.05, 3.35, 0.0, 0.26)
	crate(0.6, 3.5, 0.0, 0.2)
	crate(0.05, 3.3, 0.52, 0.17)
	barrel(Vector3(0.55, 0.0, 2.95), 0.22, 0.6)
	sack_(Vector3(1.0, 0.0, 3.4), 0.6)
	barrel(Vector3(-3.3, 0.0, -0.75), 0.17, 0.46)
	barrel(Vector3(-3.05, 0.0, -0.45), 0.17, 0.46)
	crate(3.35, -1.75, 0.0, 0.2)
	at_place(-0.5, 1.95, 100, func() -> void: bench(Vector3(0, 0.05, 0), 0.7, 0.24, 0.3))
	lay_coil(Vector3(-0.35, 0.07, 3.75), 0.24)
	lay_coil(Vector3(1.1, 0.08, 1.2), 0.24)
	for q: Array in [[2.6, 2.6], [-3.3, -0.1], [-0.6, -3.6], [2.9, -3.1], [-3.0, -3.0]]:
		posy(Vector3(q[0], 0.05, q[1]), 0.6, 0.4, q[0] * 40.0)


func lay_coil(at: Vector3, r: float) -> void:
	d_(COIL_, [at + Vector3(-r, 0, r), at + Vector3(r, 0, r), at + Vector3(r, 0, -r), at + Vector3(-r, 0, -r)], Vector3.UP)


func _scaffold() -> void:
	var r := room(-0.45, 0.85, -0.2, 1.0)
	for f: Dictionary in r:
		if lod < 2:
			board(TRESTLE, P(f, 0, 0, 0), P(f, f.len, 0, 0), 1.35)
	d_(PALE_PLANKS, [Vector3(-0.55, 1.4, 1.1), Vector3(0.95, 1.4, 1.1), Vector3(0.95, 1.4, -0.3), Vector3(-0.55, 1.4, -0.3)], Vector3.UP, true)
	if lod > 0:
		return
	for f: Dictionary in r:
		pole(P(f, 0, 0, 0), P(f, 0, 2.1, 0), 0.05, 0.05, 3, SHED)
		strand(P(f, 0, 1.9, 0), P(f, f.len, 1.9, 0))
	pic(LADDER, [Vector3(0.95, 0.0, 0.75), Vector3(0.95, 0.0, 0.35), Vector3(0.88, 1.75, 0.35), Vector3(0.88, 1.75, 0.75)], Vector3(1, 0, 0), true)
	barrel(Vector3(0.2, 0.05, 0.4), 0.16, 0.4)
