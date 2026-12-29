extends HallParts
## Builder's Hall: two wings under a crossed roof, a lean-to for the masons and a scaffold in the corner between them.


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	yard(PackedVector2Array([Vector2(-3.7, 0.6), Vector2(-3.9, 2.9), Vector2(-3.0, 3.8), Vector2(-0.6, 3.8), Vector2(1.4, 3.7), Vector2(2.9, 2.6), Vector2(3.8, 1.0), Vector2(3.9, -2.2), Vector2(3.4, -3.6), Vector2(-2.6, -3.75), Vector2(-3.6, -3.0)]), 0.1, "fieldstone", Color(1.12, 1.04, 0.92))
	# Left wing: plastered stone, gable to the front
	var a := room(-3.2, -0.1, -3.3, 1.0)
	for i: int in [0, 1, 3]:
		wall("fieldstone", a[i], 0.0, 3.0 if i != 1 else 5.6, Color(1.05, 1.0, 0.94))
	for i: int in [0, 3]:
		wall("plaster", a[i], 3.0, 5.6, Color(0.95, 0.92, 0.88))
	for i: int in [0, 1, 3]:     # corner stones
		for u: float in [0.0, a[i].len]:
			if i == 1 and u > 0.0 or i == 3 and u == 0.0:
				continue
			var s := 1.0 if u == 0.0 else -1.0
			quad("quoins", Rect2(0, 0, 1, 1.4), [P(a[i], u, 0.0, 0.04), P(a[i], u + 0.5 * s, 0.0, 0.04), P(a[i], u + 0.5 * s, 5.6, 0.04), P(a[i], u, 5.6, 0.04)], a[i].n, Color(0.80, 0.78, 0.76))
	# Right wing: timber over stone
	var b_ := room(-0.1, 3.05, -2.6, 0.0)
	for i: int in [0, 1, 2]:
		wall("fieldstone", b_[i], 0.0, 3.0, Color.WHITE, 0.0, b_[i].len)
	timbered(-0.1, 3.2, -2.75, 0.15, 2.95, 5.6, ["pw", "", "", ""])
	var up := room(-0.1, 3.2, -2.75, 0.15)
	hall(FRAME_WALL, up[1], 0, up[1].len / 2, 2.95, 5.6, 0.0, true)
	hall(FRAME_WALL, up[1], up[1].len / 2, up[1].len, 2.95, 5.6, 0.0, true)
	hall(LIGHTS3, up[1], 0.55, 2.35, 3.7, 4.9, 0.05, true)
	timbered(-0.1, 3.2, -2.75, 0.15, 2.95, 5.6, ["", "", "wp", ""])
	wall("fieldstone", a[2], 0.0, 3.0)
	timbered(-3.3, 0.0, -3.4, 1.0, 2.95, 5.6, ["", "", "pwp", ""])
	pitched(-3.2, -0.1, -3.3, 1.0, 5.6, 8.7, false)
	pitched(-1.65, 3.2, -2.75, 0.15, 5.6, 8.7, true, "shingles", Color(0.96, 0.92, 0.90), 0.45, [1.0])
	gable(FRAME_GABLE, "hallsolid", a[0], 5.55, 8.7)
	gable(FRAME_GABLE, "hallsolid", up[1], 5.55, 8.7)
	gable(FRAME_GABLE, "hallsolid", room(-3.2, -0.1, -3.4, 1.0)[2], 5.55, 8.7)
	# Doors and windows
	hall(GATE, b_[1], 0.25, 2.35, 0.05, 2.75, 0.07)
	hall(LIGHT, b_[0], 1.6, 2.4, 0.9, 2.1, 0.05, true)
	hall(LIGHT, a[0], 1.05, 2.05, 3.7, 5.0, 0.05, true)
	hall(LIGHT, a[3], 1.6, 2.6, 3.6, 4.9, 0.05, true)
	hall(PLANK_GATE, a[3], 0.7, 1.9, 0.05, 2.2, 0.05, true)
	hall(GATE, a[2], 0.8, 2.4, 0.05, 2.3, 0.06)
	hall(LIGHT, b_[2], 1.2, 2.0, 0.9, 2.1, 0.05, true)
	stack(-0.75, 0.25, 6.2, 9.7, 0.46)
	# Lean-to
	var r := [Vector3(-3.65, 2.55, 3.7), Vector3(0.1, 2.55, 3.7), Vector3(0.1, 3.75, 1.0), Vector3(-3.65, 3.75, 1.0)]
	face("shingles", r, Vector3(0, 1, 1), Color(0.95, 0.90, 0.88))
	poly("", "plain", r.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.22, 0)), Vector3(0, -1, -1), LOG_D)
	for i: int in [0, 1, 3]:
		var p: Vector3 = r[i]
		var q: Vector3 = r[(i + 1) % 4]
		poly("", "plain", [p, q, q - Vector3(0, 0.22, 0), p - Vector3(0, 0.22, 0)], Vector3([0, 1, 0, -1][i], 0, [1, 0, 0, 0][i]), Color("7a3d28") if i == 0 else LOG_D)
	for x: float in [-3.4, -0.2]:
		pole(Vector3(x, DEEP * 0.5, 3.4), Vector3(x, 0.6, 3.4), 0.28, 0.24, 4, CHALK)
		pole(Vector3(x, 0.55, 3.4), Vector3(x, 2.6, 3.4), 0.17, 0.17, 4, SHED)
	block("stone", -3.75, -3.45, DEEP, 1.0, 1.0, 3.0, Color(0.86, 0.83, 0.78), CHALK)
	# Scaffold in the corner
	var sc := frame(Vector2(0.15, 1.05), Vector2(1.45, 1.05), Vector2.ZERO)
	hall(SCAFFOLD, sc, 0, sc.len, 0.05, 2.95, 0.0, false, true)
	poly("", "wood", [Vector3(0.0, 2.9, 1.1), Vector3(1.5, 2.9, 1.1), Vector3(1.5, 2.9, 0.2), Vector3(0.0, 2.9, 0.2)], Vector3.UP, Color(1.2, 1.1, 1.0))
	crane(Vector3(0.75, 0.1, 2.7), 60, 2.5, 1.1, 0.8)
	for s: Array in [[2.05, 0.1, 2.05, 0.75], [2.75, 0.1, 1.6, 0.7], [2.4, 0.75, 1.85, 0.62], [1.3, 0.1, 3.3, 0.6], [-2.2, 0.75, 2.5, 0.7]]:
		ashlar(Vector3(s[0], s[1], s[2]), s[3], s[3] * 0.85, s[3] * 0.95)
	bench(Vector3(-2.2, 0.0, 2.5), 1.3, 0.7)
	if not fine:
		return
	bench(Vector3(2.35, 0.1, 0.55), 1.2, 0.5)
	grindstone(Vector3(3.45, 0.1, 0.45), false)
	barrel(Vector3(3.5, 0.05, -2.85), 0.33, 0.9)
	barrel(Vector3(3.5, 0.05, -0.05 - 2.05), 0.3, 0.75)
	lamp(Vector3(3.2, 1.7, -0.1))
	lamp(Vector3(3.2, 1.7, -2.5))
	for x: float in [-3.4, -0.2]:     # braces of the lean-to
		pole(Vector3(x, 1.75, 3.4), Vector3(x + (0.75 if x < -1.0 else -0.75), 2.5, 3.4), 0.09, 0.09, 3, LOG_D)
	block("wood", -1.0, -0.3, 0.1, 0.95, 1.1, 1.9, LOG, Color.WHITE, "wood")     # tool chest
	pole(Vector3(-2.55, 0.1, 1.45), Vector3(-2.55, 0.55, 1.45), 0.2, 0.27, 5, STEEL.darkened(0.25), true)     # buckets
	pole(Vector3(2.95, 0.1, 1.0), Vector3(2.95, 0.5, 1.0), 0.18, 0.25, 5, STEEL.darkened(0.25), true)
	ashlar(Vector3(2.05, 0.1, 2.75), 0.6, 0.5, 0.55)
	ashlar(Vector3(0.35, 2.9, 0.65), 0.5, 0.3, 0.4)
	ivy(a[3], 3.6, 0.0, 4.6, 0.45, 5)
	for i in 3:
		pole(Vector3(0.5 + i * 0.5, 0.3, -3.3), Vector3(0.5 + i * 0.5, 0.3, -2.6), 0.2, 0.2, 4, LOG.lightened(0.1), false)


func _far() -> void:
	block("plain", -3.2, -0.1, DEEP, 5.7, -3.3, 1.0, Color("b5a78f"), LOG)
	block("plain", -0.1, 3.1, DEEP, 3.0, -2.6, 0.0, SLATE.lightened(0.05), LOG)
	block("plain", -0.1, 3.2, 3.0, 5.7, -2.75, 0.15, Color("c0aa88"), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-1.65 + 2.0 * s, 4.8, 1.45), Vector3(-1.65 + 2.0 * s, 4.8, -3.75), Vector3(-1.65, 8.8, -3.75), Vector3(-1.65, 8.8, 1.45)], Vector3(s, 1, 0), Color("b2583a"))
		poly("", "plain", [Vector3(-1.65, 4.8, -1.3 + 1.9 * s), Vector3(3.65, 4.8, -1.3 + 1.9 * s), Vector3(3.65, 8.8, -1.3), Vector3(-1.65, 8.8, -1.3)], Vector3(0, 1, s), Color("a8523a"))
	poly("", "plain", [Vector3(-3.3, 5.4, 1.05), Vector3(0.0, 5.4, 1.05), Vector3(-1.65, 8.6, 1.05)], Vector3(0, 0, 1), Color("c0aa88"))
	poly("", "plain", [Vector3(-3.3, 5.4, -3.35), Vector3(0.0, 5.4, -3.35), Vector3(-1.65, 8.6, -3.35)], Vector3(0, 0, -1), Color("c0aa88"))
	poly("", "plain", [Vector3(3.25, 5.4, 0.2), Vector3(3.25, 5.4, -2.8), Vector3(3.25, 8.6, -1.3)], Vector3(1, 0, 0), Color("c0aa88"))
	poly("", "plain", [Vector3(-3.65, 2.5, 3.7), Vector3(0.1, 2.5, 3.7), Vector3(0.1, 3.75, 1.0), Vector3(-3.65, 3.75, 1.0)], Vector3(0, 1, 1), Color("a04e36"))
	block("plain", -3.4, -0.2, DEEP, 0.9, 1.0, 3.4, CHALK.darkened(0.2), CHALK.darkened(0.1))
	block("plain", -1.2, -0.3, 6.5, 9.7, -0.2, 0.7, SLATE, DARK)
