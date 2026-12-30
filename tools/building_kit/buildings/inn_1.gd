extends InnParts
## Guest House: a blue timber storey under red tiles, on stone; the right end stands on posts over a table in the open.

const HONEY_ := Color(1.12, 1.05, 0.93)


func layout() -> void:
	cobbles(PackedVector2Array([Vector2(-7.2, 1.6), Vector2(-6.6, 4.4), Vector2(-3.6, 6.1), Vector2(0.6, 6.7), Vector2(4.6, 6.2), Vector2(6.9, 4.4), Vector2(7.4, 0.8), Vector2(6.9, -3.6), Vector2(4.2, -5.7), Vector2(-0.4, -6.3), Vector2(-4.8, -5.8), Vector2(-7.1, -3.4)]))
	var g := stone_room(-5.0, 1.9, -3.3, 3.3, 4.2, HONEY_)
	for i in 4 if lod < 2 else 0:
		for u: float in [0.0, g[i].len]:
			var s := 1.0 if u == 0.0 else -1.0
			quad("quoins", Rect2(0, 0, 1, 1), [P(g[i], u, 0.0, 0.04), P(g[i], u + 0.6 * s, 0.0, 0.04), P(g[i], u + 0.6 * s, 4.1, 0.04), P(g[i], u, 4.1, 0.04)], g[i].n, Color(0.92, 0.88, 0.80))
	var w := framed(-5.35, 5.35, -3.65, 3.65, 4.2, 7.9, ["pwqwqP", "pwP", "pwqwqP", "pqP"])
	for i: int in [1, 3]:
		gable(BLUE_GABLE, "innsolid", w[i], 7.9, 13.1)
	pitched(-5.35, 5.35, -3.65, 3.65, 7.9, 13.1, true, "shingles", Color(1.04, 1.0, 0.96), 0.65, [-1.0, 1.0], BLUE_BEAM)
	at_place(-1.9, 3.05, 0, func() -> void: dormer(2.0, 8.7, 10.4, 11.7, 1.9, true))
	# Chimney on the left end
	for q: Array in [[-6.3, 1.25, DEEP, 4.9], [-6.05, 0.95, 4.9, 8.2]]:
		for f in room(q[0], -5.0, -q[1], q[1]):
			wall("fieldstone" if lod < 2 else "plain", f, q[2], q[3], HONEY_ if lod < 2 else Color("b5aa96"))
		poly("", "plain", [Vector3(q[0], q[3], q[1]), Vector3(-5.0, q[3], q[1]), Vector3(-5.0, q[3], -q[1]), Vector3(q[0], q[3], -q[1])], Vector3.UP, CHALK)
	chimney_stack(-5.45, 0.0, 8.0, 14.2, 0.62, HONEY_ if lod < 2 else Color(1.05, 1.0, 0.9), true)
	# Front
	on_k(ARCHED_DOOR, g[0], 4.8, 2.2, 0.2 if lod < 2 else 0.05, 3.35, 0.07)
	on_n(BARRED_ARCH, g[0], 1.9, 2.0, 1.15, 3.5)
	# Porch: posts, half walls, a table
	for z: float in [3.3, -3.3]:
		strut(5.0, z, 0.0, 4.25, [Vector3(-1, 0, 0), Vector3(0, 0, -signf(z))], BLUE_BEAM, 0.3)
	if lod < 2:
		for q: Array in [[1.9, 3.6, 3.2], [1.9, 5.0, -3.2]]:
			face("wood", [Vector3(q[0], 0.0, q[2]), Vector3(q[1], 0.0, q[2]), Vector3(q[1], 1.35, q[2]), Vector3(q[0], 1.35, q[2])], Vector3(0, 0, q[2]), Color(0.95, 0.84, 0.74))
			face("wood", [Vector3(q[1], 0.0, q[2]), Vector3(q[0], 0.0, q[2]), Vector3(q[0], 1.35, q[2]), Vector3(q[1], 1.35, q[2])], Vector3(0, 0, -q[2]), Color(0.85, 0.75, 0.66))
	on_n(STONE_WINDOW, g[1], 3.3, 1.7, 1.4, 3.1)
	at_place(3.6, 0.1, 90, func() -> void: table_([Vector2(-0.5, 0.95), Vector2(0.55, 0.95), Vector2(0.0, -0.95)], 2.3), 0.05)
	# Back: door, small window, rain pipe, wood shed by the chimney
	on_n(LINTEL_DOOR, g[2], 2.2, 2.0, 0.15 if lod < 2 else 0.05, 3.0, 0.06)
	on_n(STONE_WINDOW, g[2], 4.9, 1.5, 1.5, 3.0)
	if lod == 2:
		return
	for f: Dictionary in [g[0], g[2]]:
		var u := 4.8 if f == g[0] else 2.2
		box("", "plain", f, u - 1.1, u + 1.1, 0.0, 0.2, 0.0, 0.8, CHALK)
	logs(g[0], 3.35, 1.3, 0.85, 0.75)
	logs(g[2], 5.6, 1.4, 0.9, 0.75)
	barrel(Vector3(-5.6, 0.0, 3.0), 0.5, 1.35)
	barrel(Vector3(-4.2, 0.0, 4.1), 0.5, 1.35)
	barrel(Vector3(2.6, 0.0, 4.0), 0.5, 1.4)
	barrel(Vector3(-4.9, 0.0, -4.1), 0.5, 1.4)
	barrel(Vector3(-6.7, 0.0, 1.7), 0.45, 1.2)
	plant(BALL_TREE, Vector3(-0.95, 0.05, 4.2), 1.1, 1.6)
	plant(WHITE_TUB, Vector3(1.55, 0.05, 4.2), 1.1, 1.3)
	plant(WHITE_TUB, Vector3(5.9, 0.05, -3.0), 1.1, 1.3)
	ivy(g[2], 6.5, 0.0, 3.6, 0.6, 5)
	if lod > 0:
		return
	barrel(Vector3(-5.0, 0.0, 4.2), 0.33, 0.9)
	crate(-5.9, -3.0, 0.0, 0.42)
	crate(-6.3, -1.95, 0.0, 0.45)
	at_place(-5.75, -2.2, 270, func() -> void: _wood_shed())
	pole(P(w[2], 0.35, 7.6, 0.25), P(w[2], 0.35, 4.3, 0.18), 0.08, 0.08, 4, STEEL.darkened(0.2))
	pole(P(w[2], 0.35, 4.3, 0.18), P(w[2], 0.35, 1.1, -0.1), 0.08, 0.08, 4, STEEL.darkened(0.2))
	lamp(P(g[0], 3.4, 2.3, 0.3))
	lamp(Vector3(5.45, 2.9, 3.3))
	for x: float in [-4.9, -1.6, 1.6, 4.9]:     # brackets under the eaves
		for s: float in [-1.0, 1.0]:
			pole(Vector3(x, 6.0, 3.66 * s), Vector3(x, 6.8, 4.1 * s), 0.1, 0.12, 3, BLUE_BEAM)
	slabs([[-0.2, 5.4, 0.6], [1.2, 5.6, 0.5], [-0.9, -4.9, 0.55], [3.4, 5.4, 0.5]], 0.09)


func _wood_shed() -> void:
	face("wood", [Vector3(-0.8, 1.45, 0.75), Vector3(0.8, 1.45, 0.75), Vector3(0.8, 2.0, -0.55), Vector3(-0.8, 2.0, -0.55)], Vector3(0, 1, 0.4), Color(1.25, 1.08, 0.92))
	n_(LOG_PILE, [Vector3(-0.7, 0.0, 0.5), Vector3(0.7, 0.0, 0.5), Vector3(0.7, 1.3, 0.5), Vector3(-0.7, 1.3, 0.5)], Vector3(0, 0, 1))
	for s: float in [-1.0, 1.0]:
		face("wood", [Vector3(0.75 * s, 0, -0.55), Vector3(0.75 * s, 0, 0.65), Vector3(0.75 * s, 1.45, 0.65), Vector3(0.75 * s, 1.95, -0.55)], Vector3(s, 0, 0), Color(1.0, 0.88, 0.78))
