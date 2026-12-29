extends RiadParts
## Retreat: a tall house with friezes of blue tiles and a garden on its roof, two terraces under awnings, two low annexes behind
## around a walled yard, a stall, and the court with the star fountain.


func layout() -> void:
	court(PackedVector2Array([Vector2(-3.75, 1.0), Vector2(-3.8, 2.8), Vector2(-2.8, 3.7), Vector2(0.4, 3.87), Vector2(2.7, 3.75), Vector2(3.7, 2.9), Vector2(3.87, -0.4), Vector2(3.75, -2.6), Vector2(2.7, -3.6), Vector2(0.0, -3.87), Vector2(-2.6, -3.7), Vector2(-3.7, -2.7)]))
	var near := lod < 2
	var w := cube(-1.9, 1.3, -2.1, 0.5, DEEP, 7.1, CREST, [0, 1, 2, 3], 0.55, true)
	var l := cube(-3.5, -1.7, -0.5, 1.9, DEEP, 4.2, CREST, [0, 1, 2, 3], 0.01, true)
	var r := cube(1.3, 3.1, -2.5, -0.5, DEEP, 4.2, CREST, [0, 1, 2], 0.01, true)
	var a := cube(-0.4, 2.3, -3.5, -2.1, DEEP, 2.7, WORN_TOP, [1, 2, 3], 0.35, near)
	var c := cube(-3.5, -1.9, -1.7, -0.5, DEEP, 2.7, WORN_TOP, [2, 3], 0.35, near)
	# Front: portal, lattice bay, windows
	portal(w[0], 2.15, 1.5, 2.9)
	_bay(w[0], 2.15, 3.75, 5.6)
	on_r(COLOURED, w[1], 0.55, 0.8, 4.6, 6.0)
	on_r(TILED_WINDOW, w[2], 0.6, 0.75, 4.6, 5.9)
	on_r(THREE_ARCHES, r[1], 1.0, 1.7, 1.7, 3.1, 0.05, true)
	if near:
		on_r(TILED_WINDOW, w[3], 0.6, 0.75, 4.6, 5.9)
		on_r(TILED_WINDOW, l[1], 0.6, 0.65, 2.3, 3.5)
		on_wall(DADO, w[0], 0.2, 1.4, 0.05, 0.75, 0.03, "riadsolid")
		on_wall(DADO, l[1], 0.0, 1.4, 0.05, 0.75, 0.03, "riadsolid")
		on_r(TILED_WINDOW, w[3], 1.9, 0.75, 4.6, 5.9)
		_bay(w[2], 2.0, 3.9, 5.6)
		for u: float in [0.35, 0.9, 1.45]:
			on_r(TILED_WINDOW, l[0], u, 0.52, 2.45, 3.5)
		on_r(BLUE_SLIT, w[1], 0.55, 0.45, 1.9, 2.7)
		on_r(BLUE_SLIT, r[0], 0.9, 0.5, 1.9, 2.8)
		on_r(BLUE_SLIT, w[2], 2.7, 0.4, 2.0, 2.7)
		on_r(TINY, l[3], 1.2, 0.45, 2.4, 3.0)
		on_r(TINY, a[2], 0.7, 0.42, 1.2, 1.75)
		on_r(TINY, a[2], 1.9, 0.42, 1.2, 1.75)
		on_r(TINY, c[3], 0.6, 0.42, 1.2, 1.75)
		on_r(POINTED_DOOR, a[3], 0.7, 0.8, 0.05, 1.65)
		on_r(POINTED_DOOR, c[2], 0.8, 0.8, 0.05, 1.65)
		on_wall(BARE_CORNER, a[2], 0.0, 1.6, 0.0, 0.9, 0.03, "riad")
		on_wall(BARE_FOOT, c[3], 0.0, 1.2, 0.0, 0.7, 0.03, "riad")
	_terraces(l, r)
	_roof()
	# Stall in front of the left terrace
	awning_at(AWNING_SAND, l[0], 0.0, 1.8, 2.15, 1.75, 0.95, 0.05)
	if near:
		var f: Dictionary = l[0]
		r_(WARES, [P(f, 0.1, 0.05, 0.55), P(f, 1.65, 0.05, 0.55), P(f, 1.65, 0.95, 0.5), P(f, 0.1, 0.95, 0.5)], f.n, true)
		on_wall(STRINGS, f, 0.1, 1.7, 1.15, 1.75, 0.85, "riad", true)
	star_fountain(Vector2(-0.6, 2.75), 0.6)
	palm(Vector3(-3.05, 0.05, 3.05), 2.7, 0.85)
	crossed(ORANGES, Vector3(2.75, 0.1, 2.8), 1.6, 1.9)
	# Garden at the right, yard behind
	garden_wall(Vector2(2.5, 0.5), Vector2(3.5, 0.5), 1.1, 1.1)
	garden_wall(Vector2(3.5, 0.5), Vector2(3.6, -1.8), 0.9, 1.3)
	arch_between(Vector2(1.3, 0.5), Vector2(2.5, 0.5), 1.75)
	garden_wall(Vector2(-0.4, -3.4), Vector2(-1.1, -3.45), 1.4, 1.4)
	garden_wall(Vector2(-2.0, -3.4), Vector2(-3.4, -2.5), 1.4, 1.2)
	garden_wall(Vector2(-3.4, -2.5), Vector2(-3.4, -1.7), 1.2, 1.4)
	arch_between(Vector2(-1.1, -3.45), Vector2(-2.0, -3.4), 1.8)
	if not near:
		return
	crossed(BLOOMS, Vector3(1.65, 0.3, 0.85), 1.2, 1.5, 20.0)
	crossed(BLOOMS, Vector3(-2.2, 0.3, -2.2), 1.1, 1.4, 70.0)
	for q: Array in [[3.2, 1.8], [3.1, 1.1], [3.2, -0.1]]:
		posy(Vector3(q[0], 0.08, q[1]), 0.75, 0.5, q[1] * 40.0)
	lay(RUG_PLUM, 1.0, 1.9, 1.6, 2.7, 0.08)
	if lod > 0:
		return
	at_place(0.9, 3.4, 180, seat)
	jug(Vector3(1.1, 0.05, 0.95), 0.65, GILT.darkened(0.15))
	jug(Vector3(-1.45, 0.05, 1.6), 0.6)
	small_lamp(w[0], 3.05, 2.0)


## Bay of lattices on brackets.
func _bay(f: Dictionary, u: float, y0: float, y1: float) -> void:
	on_r(BAY, f, u, 1.35, y0, y1, 0.42 if lod < 2 else 0.05, true)
	if lod == 2:
		return
	for s: float in [-1.0, 1.0]:
		var e := u + 0.675 * s
		r_(part_of(BAY, 0.0, 0.25), [P(f, e, y0, 0.42 if s < 0 else 0.0) if s > 0 else P(f, e, y0, 0.0), P(f, e, y0, 0.0 if s < 0 else 0.42) if s > 0 else P(f, e, y0, 0.42), P(f, e, y1, 0.42), P(f, e, y1, 0.0)], f.u * s, true)
	poly("", "plain", [P(f, u - 0.78, y1 - 0.02, 0.52), P(f, u + 0.78, y1 - 0.02, 0.52), P(f, u + 0.78, y1 + 0.22, 0), P(f, u - 0.78, y1 + 0.22, 0)], f.n + Vector3.UP, LOG)


func _terraces(l: Array[Dictionary], r: Array[Dictionary]) -> void:
	for q: Array in [[l[0], WOOD_RAIL], [l[1], WOOD_RAIL], [l[3], WOOD_RAIL], [r[0], LATTICE_RAIL], [r[1], LATTICE_RAIL], [r[2], LATTICE_RAIL]]:
		if lod == 2:
			break
		var f: Dictionary = q[0]
		var e: float = 1.4 if f == l[1] else f.len
		r_(q[1], [P(f, 0, 4.2, 0), P(f, e, 4.2, 0), P(f, e, 4.8, 0), P(f, 0, 4.8, 0)], f.n, false, true)
	if lod < 2:
		lay(RUG_WINE, -3.2, -2.1, 0.2, 1.6, 4.23)
		lay(RUG_WINE, 1.5, 2.8, -2.2, -0.8, 4.23)
	var back := frame(Vector2(-1.9, 0.5), Vector2(-1.9, -0.4), Vector2(0, 0))
	var side := frame(Vector2(1.3, -0.5), Vector2(1.3, -2.1), Vector2(0, -1))
	if lod < 2:
		on_r(POINTED_DOOR, back, 0.45, 0.75, 4.2, 5.7)
		on_r(POINTED_DOOR, side, 0.6, 0.75, 4.2, 5.7)
	if lod < 2:
		awning_at(AWNING_RUST, back, -0.7 if lod < 2 else 0.0, 0.9, 6.1, 5.6, 1.35, 4.2)
	awning_at(AWNING_PLUM, side, 0.0, 1.8, 6.1, 5.6, 1.7, 4.2)


func _roof() -> void:
	lay(RUG_PLUM, -0.2, 1.0, -0.6, 0.35, 7.13, true)
	arbour(-0.1, 1.2, -2.0, -0.7, 7.1, 8.5, [Vector2(0.0, -0.8), Vector2(1.1, -0.8), Vector2(0.0, -1.95), Vector2(1.1, -1.95)] if lod == 0 else [])
	if lod == 2:
		return
	for q: Array in [[Vector3(0.05, 7.1, -1.7), Vector3(1.05, 7.1, -1.7), Vector3(0, 0, 1)], [Vector3(0.95, 7.1, -0.8), Vector3(0.95, 7.1, -1.7), Vector3(-1, 0, 0)]]:     # sofa
		r_(SOFA, [q[0], q[1], q[1] + Vector3(0, 0.6, 0), q[0] + Vector3(0, 0.6, 0)], q[2], false, true)
	poly("", "plain", [Vector3(-1.5, 7.14, -0.7), Vector3(-0.6, 7.14, -0.7), Vector3(-0.6, 7.14, -1.5), Vector3(-1.5, 7.14, -1.5)], Vector3.UP, DARK)     # stair well with its rail
	for f: Dictionary in room(-1.5, -0.6, -1.5, -0.7):
		r_(part_of(WOOD_RAIL, 0.0, 0.6), [P(f, 0, 7.1, 0), P(f, f.len, 7.1, 0), P(f, f.len, 7.65, 0), P(f, 0, 7.65, 0)], f.n, false, true)
