extends InnParts
## Tavern: a long house under blue slates; an open kitchen with a hearth at the front, a balcony with stairs at the side,
## a kitchen garden behind.


func layout() -> void:
	cobbles(PackedVector2Array([Vector2(-7.3, -2.0), Vector2(-7.5, 2.4), Vector2(-5.6, 6.2), Vector2(-2.4, 7.6), Vector2(2.4, 7.7), Vector2(5.4, 6.3), Vector2(7.4, 3.2), Vector2(7.6, -1.6), Vector2(7.2, -5.6), Vector2(4.4, -7.3), Vector2(-1.6, -7.6), Vector2(-5.4, -6.2)]))
	var g := stone_room(-3.2, 3.2, -6.2, 3.2, 4.3)
	var w := framed(-3.5, 3.5, -6.5, 3.5, 4.3, 7.9, ["psP", "psqwP", "pwP", "psqsP"])
	for i: int in [0, 2]:
		gable(BLUE_GABLE, "innsolid", w[i], 7.9, 13.4)
	slate_roof(-3.5, 3.5, -6.5, 3.5, 7.9, 13.4, false, [-1.0, 1.0], 4, 0.7)
	for z: float in [4.1, -7.1]:     # finials
		pole(Vector3(0, 12.4, z), Vector3(0, 14.3, z), 0.2, 0.18, 4, BLUE_BEAM)
		pole(Vector3(0, 14.2, z), Vector3(0, 15.1, z), 0.3, 0.0, 4, BLUE_BEAM.lightened(0.1))
	for z: float in [1.2, -3.0]:
		at_place(2.95, z, 90, func() -> void: dormer(1.9, 8.7, 10.3, 11.6, 1.8))
	at_place(-2.95, -1.0, 270, func() -> void: dormer(1.9, 8.7, 10.3, 11.6, 1.8))
	chimney_stack(0.0, -4.4, 11.4, 15.2, 0.7, GREY_STONE if lod < 2 else Color(1.0, 1.0, 1.0), true)
	# Right side: door, balcony and stairs
	on_k(ARCHED_DOOR, g[1], 2.4, 2.1, 0.3 if lod < 2 else 0.05, 3.3, 0.07)
	on_n(STONE_WINDOW, g[1], 5.2, 1.4, 1.6, 3.0)
	_balcony(w[1])
	_kitchen(g[0])
	# Back
	on_n(STONE_WINDOW, g[2], 1.5, 1.4, 1.5, 2.9)
	on_n(LINTEL_DOOR, g[2], 4.2, 1.9, 0.05, 2.9, 0.06)
	# Left side: door, windows, stores and the kitchen garden
	on_k(ARCHED_DOOR, g[3], 4.6, 2.0, 0.2 if lod < 2 else 0.05, 3.1, 0.07)
	on_n(STONE_WINDOW, g[3], 1.8, 1.5, 1.4, 2.9)
	on_n(STONE_WINDOW, g[3], 7.6, 1.5, 1.4, 2.9)
	if lod == 2:
		return
	kitchen_garden(-6.5, -4.6, -1.0, 2.4)
	ivy(g[3], 6.0, 0.0, 4.0, 0.7, 6)
	ivy(g[1], 3.9, 0.0, 4.0, 0.7, 6)
	logs(g[3], 2.9, 1.7, 1.1, 0.8)
	barrel(Vector3(-3.9, 0.0, -5.9), 0.5, 1.35)
	barrel(Vector3(-3.9, 0.0, 2.8), 0.5, 1.35)
	barrel(Vector3(4.0, 0.0, -1.2), 0.5, 1.35)
	box("", "plain", g[1], 1.3, 3.5, 0.0, 0.3, 0.0, 0.8, CHALK)
	box("", "plain", g[3], 3.6, 5.6, 0.0, 0.2, 0.0, 0.8, CHALK)
	if lod > 0:
		return
	box("", "plain", g[1], 1.0, 3.8, 0.0, 0.15, 0.0, 1.25, CHALK.darkened(0.05))
	crate(-4.0, -4.7, 0.0, 0.45)
	crate(-6.3, -3.2, 0.0, 0.55)
	crate(-5.3, -2.7, 0.0, 0.38)
	crate(4.3, -5.9, 0.0, 0.5)
	crate(5.4, -5.6, 0.0, 0.45)
	crate(1.2, -6.9, 0.0, 0.42)
	barrel(Vector3(-2.4, 0.0, -6.9), 0.45, 1.25)
	sack_(Vector3(4.4, 0.0, -4.8), 1.1)
	sack_(Vector3(6.4, 0.0, -6.0), 1.0)
	sack_(Vector3(-4.0, 0.0, 1.9), 1.0)
	plant(BALL_TREE, Vector3(3.9, 0.05, 2.7), 0.9, 1.3)
	lamp(P(g[1], 0.9, 2.5, 0.3))
	lamp(P(g[3], 3.3, 2.4, 0.3))
	for f: Dictionary in [w[3]]:
		for u: float in [0.4, f.len - 0.4]:
			pole(P(f, u, 7.5, 0.25), P(f, u, 4.3, 0.2), 0.08, 0.08, 4, STEEL.darkened(0.2))
			pole(P(f, u, 4.3, 0.2), P(f, u, 1.2, -0.1), 0.08, 0.08, 4, STEEL.darkened(0.2))
	for z: float in [-6.0, -2.8, 0.0, 3.0]:
		for s: float in [-1.0, 1.0]:
			pole(Vector3(3.51 * s, 5.9, z), Vector3(3.95 * s, 6.7, z), 0.1, 0.12, 3, BLUE_BEAM)
	slabs([[4.9, 1.4, 0.6], [5.6, 2.6, 0.5], [4.4, 3.8, 0.55], [-4.6, -1.9, 0.45], [-5.6, 3.4, 0.5]], 0.09)


func _balcony(f: Dictionary) -> void:
	on_k(ARCHED_DOOR, f, 5.95, 1.7, 4.45, 7.3, 0.06)
	var y := 4.4
	block("wood", 3.4, 6.9, y - 0.35, y, -6.2, -2.0, LOG, Color(1.15, 1.02, 0.9), "wood")
	for q: Vector2 in [Vector2(6.65, -5.95), Vector2(6.65, -2.25), Vector2(4.4, -2.25)]:
		strut(q.x, q.y, 0.0, y - 0.3, [Vector3(-1, 0, 0) if q.x > 6 else Vector3(1, 0, 0), Vector3(0, 0, 1) if q.y < -5 else Vector3(0, 0, -1)])
	if lod == 2:
		return
	if lod == 0:
		poly("", "plain", [Vector3(3.4, y - 0.36, -2.0), Vector3(6.9, y - 0.36, -2.0), Vector3(6.9, y - 0.36, -6.2), Vector3(3.4, y - 0.36, -6.2)], Vector3.DOWN, LOG_D.darkened(0.2))
	rail_(BLUE_RAIL, Vector3(3.5, y, -2.05), Vector3(5.2, y, -2.05))
	for q: Array in [[Vector3(6.85, y, -2.05), Vector3(6.85, y, -6.15)], [Vector3(6.85, y, -6.15), Vector3(3.5, y, -6.15)]]:
		pic(WOOD_RAIL, [q[0], q[1], q[1] + Vector3(0, 0.95, 0), q[0] + Vector3(0, 0.95, 0)], (q[1] - q[0]).cross(Vector3.UP), true, "riad")
	steps_down(Vector3(6.05, y, -2.0), Vector3(0, 0, 1), 1.5, 4.3, 8)


## Open kitchen under a lean-to: hearth, low wall, table.
func _kitchen(f: Dictionary) -> void:
	lean(BLUE_SLATE, Vector3(-3.9, 3.2, 7.2), Vector3(3.7, 3.2, 7.2), Vector3(3.7, 4.9, 3.45), Vector3(-3.9, 4.9, 3.45), OAK_, "innsolid", 2)
	for x: float in [-3.5, 3.3]:
		strut(x, 6.8, 0.0, 3.25, [Vector3(signf(-x), 0, 0), Vector3(0, 0, -1)])
	if lod < 2:
		for x: float in [-3.5, 3.3]:
			pole(Vector3(x, 3.15, 6.8), Vector3(x, 3.15, 3.2), 0.16, 0.16, 4, OAK_)
	block("fieldstone" if lod < 2 else "plain", -2.7, 0.3, DEEP * 0.3, 3.4, 3.2, 4.1, GREY_STONE if lod < 2 else CHALK, CHALK)
	n_(BIG_HEARTH, [Vector3(-2.7, 0.1, 4.14), Vector3(0.3, 0.1, 4.14), Vector3(0.3, 3.4, 4.14), Vector3(-2.7, 3.4, 4.14)], Vector3(0, 0, 1))
	if lod == 2:
		return
	low_wall([Vector2(-3.4, 6.6), Vector2(0.9, 6.6)], 0.0, 1.05, "fieldstone", GREY_STONE, true)
	on_n(PANS, f, 5.1, 1.7, 1.3, 3.1, 0.06)
	at_place(2.1, 4.3, 0, func() -> void: table_([], 1.7), 0.05)
	logs(frame(Vector2(-3.4, 6.8), Vector2(0.9, 6.8), Vector2(0, 0)), 3.1, 1.3, 0.7, 0.5)
	barrel(Vector3(-4.4, 0.0, 6.0), 0.45, 1.25)
	barrel(Vector3(-4.3, 0.0, 4.9), 0.45, 1.25)
	if lod == 0:
		bench(Vector3(-1.9, 0.05, 7.15), 1.2, 0.45, 0.6)
		at_place(4.6, 5.0, 60, func() -> void: small_cart(Color("8a6a48")))
