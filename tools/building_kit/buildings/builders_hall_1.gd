extends HallParts
## Builder's Shed: a small half-timbered house with an open work porch, a wall being built and a hand crane.


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	yard(PackedVector2Array([Vector2(-3.7, 0.4), Vector2(-3.85, 2.6), Vector2(-3.2, 3.6), Vector2(-1.2, 3.85), Vector2(1.0, 3.5), Vector2(2.6, 2.5), Vector2(3.7, 1.0), Vector2(3.85, -2.0), Vector2(3.4, -3.5), Vector2(0.6, -3.8), Vector2(-2.6, -3.6), Vector2(-3.4, -2.4)]), 0.1, "fieldstone", Color(1.12, 1.06, 0.96))
	# House: stone below, timber above
	var g := room(-2.7, 1.7, -2.9, 0.9)
	for f in g:
		wall("fieldstone", f, 0.0, 2.75)
	timbered(-2.85, 1.85, -3.05, 1.05, 2.7, 4.9, ["pwp", "w", "pwp", "w"])
	pitched(-2.85, 1.85, -3.05, 1.05, 4.9, 8.0, true)
	var up := room(-2.85, 1.85, -3.05, 1.05)
	for i: int in [1, 3]:
		gable(FRAME_GABLE, "hallsolid", up[i], 4.85, 8.0)
	# Gate and lamp on the right, a door to the porch, a window behind
	hall(PLANK_GATE, g[1], 1.0, 3.0, 0.05, 2.35, 0.06, true)
	hall(LIGHT, g[0], 2.95, 3.75, 0.95, 2.05, 0.05, true)
	hall(LIGHT, g[2], 0.7, 1.55, 0.95, 2.05, 0.05, true)
	hall(PLANK_GATE, g[2], 2.4, 3.6, 0.05, 2.1, 0.05, true)
	hall(LIGHT, g[3], 1.4, 2.3, 0.95, 2.05, 0.05, true)
	# Dormer over the porch
	var dorm := room(-2.4, -1.0, -0.6, 0.95)
	for i: int in [1, 3]:
		poly("", "plaster", [P(dorm[i], 0.0 if i == 1 else dorm[i].len, 5.05, 0), P(dorm[i], 0.0 if i == 1 else dorm[i].len, 6.4, 0), P(dorm[i], dorm[i].len * 0.56 if i == 1 else dorm[i].len * 0.44, 6.4, 0)], dorm[i].n, Color.WHITE)
	hall(FRAME_WINDOW, dorm[0], 0, dorm[0].len, 5.05, 6.45, 0.0, true)
	gable(FRAME_GABLE, "hallsolid", dorm[0], 6.4, 7.35)
	pitched(-2.4, -1.0, -0.7, 0.95, 6.4, 7.35, false, "shingles", Color.WHITE, 0.24, [1.0])
	stack(0.75, 0.0, 5.4, 9.3, 0.46)
	# Porch
	pitched(-3.35, -0.35, 1.0, 3.35, 3.2, 4.95, false, "shingles", Color(1.0, 0.96, 0.94), 0.35, [1.0])
	for x: float in [-3.3, -0.4]:
		pole(Vector3(x, DEEP * 0.5, 3.25), Vector3(x, 0.65, 3.25), 0.3, 0.26, 4, CHALK)
		pole(Vector3(x, 0.6, 3.25), Vector3(x, 3.2, 3.25), 0.18, 0.18, 4, SHED)
	pole(Vector3(-3.5, 3.1, 3.3), Vector3(-0.2, 3.1, 3.3), 0.17, 0.17, 4, SHED, true)
	pole(Vector3(-1.85, 3.1, 3.3), Vector3(-1.85, 4.8, 3.3), 0.13, 0.13, 4, SHED)
	# The wall that is never finished, and its scaffold
	for w: Array in [[-3.3, 1.7, 3.3], [-2.55, 2.45, 2.45], [-1.8, 3.1, 1.55]]:
		block("stone", 2.0 if w[0] < -3.0 else 2.55, 3.15, DEEP, w[2], w[0] - 0.02, w[0] + 0.74, Color(0.86, 0.83, 0.78), CHALK.lightened(0.1))
	var sc := frame(Vector2(3.6, -0.95), Vector2(3.6, -3.0), Vector2.ZERO)
	hall(SCAFFOLD, sc, 0, sc.len, 0.05, 2.5, 0.0, false, true)
	poly("", "wood", [Vector3(3.15, 2.42, -0.9), Vector3(3.72, 2.42, -0.9), Vector3(3.72, 2.42, -3.05), Vector3(3.15, 2.42, -3.05)], Vector3.UP, Color(1.2, 1.1, 1.0))
	crane(Vector3(1.0, 0.1, 2.85), -90, 2.6, 1.5, 0.75)
	for s: Array in [[-3.0, 0.1, 1.5, 0.9], [-2.95, 0.85, 1.5, 0.6], [-2.2, 0.1, 1.35, 0.7], [1.75, 0.1, 1.45, 0.75], [1.75, 0.8, 1.5, 0.55], [-3.3, 0.1, 2.5, 0.5]]:
		ashlar(Vector3(s[0], s[1], s[2]), s[3], s[3] * 0.85, s[3] * 0.95)
	trough(Vector3(-0.3 + 0.6, 0.1, 3.25), 1.3, 0.55)
	if not fine:
		return
	bench(Vector3(-2.3, 0.1, 2.55), 1.1, 0.6)
	grindstone(Vector3(2.55, 0.1, 0.95), false)
	barrel(Vector3(2.45, 0.05, -1.15), 0.36, 0.95)
	barrel(Vector3(2.6, 0.05, -0.45), 0.3, 0.75)
	lamp(Vector3(1.95, 1.75, -1.65))
	for x: float in [-3.1, -0.6]:     # braces
		pole(Vector3(x, 2.35, 3.25), Vector3(lerpf(x, -1.85, 0.5), 3.1, 3.25), 0.09, 0.09, 3, LOG_D)
	# Behind: planks and a ladder against the wall
	for i in 3:
		pole(Vector3(-2.3 + i * 0.3, 0.1, -3.55), Vector3(-2.25 + i * 0.3, 2.3 - i * 0.2, -2.98), 0.1, 0.1, 4, LOG.lightened(0.15), true)
	ivy(g[2], 3.95, 0.0, 2.6, 0.4, 4)


func _far() -> void:
	block("plain", -2.75, 1.75, DEEP, 2.8, -3.0, 1.0, SLATE.lightened(0.08), LOG)
	block("plain", -2.85, 1.85, 2.8, 4.9, -3.05, 1.05, Color("c0aa88"), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-3.3, 4.5, -1.0 + 2.5 * s), Vector3(2.3, 4.5, -1.0 + 2.5 * s), Vector3(2.3, 8.0, -1.0), Vector3(-3.3, 8.0, -1.0)], Vector3(0, 1, s), Color("b2583a"))
		poly("", "plain", [Vector3(-1.85 + 1.9 * s, 2.9, 3.5), Vector3(-1.85 + 1.9 * s, 2.9, 0.9), Vector3(-1.85, 4.95, 0.9), Vector3(-1.85, 4.95, 3.5)], Vector3(s, 1, 0), Color("a8523a"))
	for x: float in [1.86, -2.86]:
		poly("", "plain", [Vector3(x, 4.8, 1.05), Vector3(x, 4.8, -3.05), Vector3(x, 7.9, -1.0)], Vector3(x, 0, 0), Color("c0aa88"))
	block("plain", 0.3, 1.2, 5.6, 9.3, -0.45, 0.45, SLATE, DARK)
	block("plain", -3.4, -0.3, DEEP, 1.0, 1.0, 3.4, CHALK.darkened(0.2), CHALK.darkened(0.1))
	block("plain", 2.3, 3.4, DEEP, 2.6, -3.3, -1.2, CHALK.darkened(0.1), CHALK)
