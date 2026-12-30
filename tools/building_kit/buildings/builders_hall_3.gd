extends HallParts
## Master Guild: a walled terrace with a gate, and on it the guild house, the crane tower and the sculptors' wing.

const Y := 3.9 ## the terrace
const EDGE := Color("b7ae9d")


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	# Terrace: its walls bend with the towers and the wing
	var line := PackedVector2Array([Vector2(-3.3, 2.7), Vector2(-2.7, 3.3), Vector2(1.9, 3.3), Vector2(3.0, 2.2), Vector2(3.0, -2.6), Vector2(2.3, -3.4), Vector2(-2.7, -3.4), Vector2(-3.3, -2.8)])
	for i in 8:
		var f := frame(line[i], line[(i + 1) % 8], Vector2.ZERO)
		wall("fieldstone", f, DEEP, Y + 0.35)
		if i in [0, 1, 2, 3, 7]:
			parapet(f, Y, 0.35, -0.38, 0.0, CHALK.darkened(0.1))
	yard(line, Y, "fieldstone", Color(1.12, 1.06, 0.98), SLATE, false)
	# Battlement around the open part of it
	merlons(Vector2(-3.12, -1.0), Vector2(-3.12, 2.6), Y + 0.3, 4, 0.55, 0.36, EDGE)
	merlons(Vector2(-2.7, 3.12), Vector2(-1.4, 3.12), Y + 0.3, 2, 0.55, 0.36, EDGE)
	merlons(Vector2(0.45, 3.12), Vector2(1.8, 3.12), Y + 0.3, 2, 0.55, 0.36, EDGE)
	merlons(Vector2(1.9, 3.1), Vector2(2.85, 2.15), Y + 0.3, 1, 0.8, 0.6, EDGE)
	merlons(Vector2(2.82, 2.1), Vector2(2.82, -0.6), Y + 0.3, 3, 0.55, 0.36, EDGE)
	# Gate under a carved, round-topped shield wall
	var w := frame(Vector2(-3.3, 3.32), Vector2(3.0, 3.32), Vector2.ZERO)
	hall(GRILLE, w, 1.65, 3.95, 0.0, 3.35, 0.05)
	var crown := [Vector2(1.55, 3.4), Vector2(4.05, 3.4), Vector2(4.05, 4.6), Vector2(3.4, 5.15), Vector2(2.2, 5.15), Vector2(1.55, 4.6)]
	for d: float in [0.12, -0.3]:
		poly("", "plain", crown.map(func(v: Vector2) -> Vector3: return P(w, v.x, v.y, d)), w.n * (1.0 if d > 0 else -1.0), CHALK)
	for i in (range(2, 5) if fine else []):
		poly("", "plain", [P(w, crown[i].x, crown[i].y, 0.12), P(w, crown[i + 1].x, crown[i + 1].y, 0.12), P(w, crown[i + 1].x, crown[i + 1].y, -0.3), P(w, crown[i].x, crown[i].y, -0.3)], Vector3.UP, CHALK.lightened(0.22))
	pic(Rect2(300, 50, 168, 44), [P(w, 1.8, 3.7, 0.16), P(w, 3.8, 3.7, 0.16), P(w, 3.8, 4.55, 0.16), P(w, 1.8, 4.55, 0.16)], w.n, false, "villasolid")
	for u: float in [1.35, 4.25]:
		buttress(w, u, 0.3, 3.9, 0.55, 0.3)
	var r := frame(Vector2(3.0, 2.2), Vector2(3.0, -2.6), Vector2.ZERO)
	var l := frame(Vector2(-3.3, -2.8), Vector2(-3.3, 2.7), Vector2.ZERO)
	var bk := frame(Vector2(2.3, -3.4), Vector2(-2.7, -3.4), Vector2.ZERO)
	buttress(r, 0.3, 0.3, 3.7, 0.6, 0.3)
	buttress(r, 2.3, 0.3, 3.7, 0.6, 0.3)
	buttress(bk, 0.4, 0.3, 3.7, 0.5, 0.3)
	buttress(bk, 3.4, 0.3, 3.7, 0.5, 0.3)
	for q: Array in [[w, 0.75], [w, 5.0], [r, 1.3], [l, 1.0], [l, 3.9], [bk, 4.3]]:
		on_wall(SLIT, q[0], q[1] - 0.36, q[1] + 0.36, 1.5, 2.9, 0.05)
	hall(GATE, bk, 0.95, 2.85, 0.0, 2.35, 0.06)
	# Guild house
	var g := room(-1.3, 1.15, -3.1, 0.5)
	for f in g:
		wall("fieldstone", f, Y, 6.1)
	timbered(-1.45, 1.3, -3.25, 0.65, 6.0, 8.0, ["pp", "wpp", "pwp", "pp"])
	var up := room(-1.45, 1.3, -3.25, 0.65)
	pitched(-1.45, 1.3, -3.25, 0.65, 8.0, 11.0, false)
	for i: int in [0, 2]:
		gable(FRAME_GABLE, "hallsolid", up[i], 7.95, 11.0)
	hall(GATE, g[0], 0.6, 1.85, Y, 5.85, 0.06)
	hall(LIGHT, g[1], 0.35, 1.05, 4.6, 5.7, 0.05, true)
	hall(LIGHTS3, up[2], 0.5, 2.2, 6.5, 7.6, 0.05, true)
	# Bay window
	var bay := room(-0.8, 0.65, 0.6, 1.1)
	for i: int in [0, 1, 3]:
		hall(LIGHTS3 if i == 0 else part_of(LIGHTS3, 0.0, 0.36), bay[i], 0, bay[i].len, 6.35, 7.6, 0.0, true)
	poly("", "plain", [Vector3(-0.8, 6.35, 1.1), Vector3(0.65, 6.35, 1.1), Vector3(0.65, 6.0, 0.65), Vector3(-0.8, 6.0, 0.65)], Vector3(0, -1, 1), LOG_D)
	face("shingles", [Vector3(-0.95, 7.5, 1.25), Vector3(0.8, 7.5, 1.25), Vector3(0.65, 8.25, 0.64), Vector3(-0.8, 8.25, 0.64)], Vector3(0, 1, 1))
	# Tower with the big crane
	for f in room(-3.05, -1.35, -3.15, -1.4):
		wall("fieldstone", f, Y, 9.0, Color(1.02, 1.0, 0.96))
	timbered(-3.25, -1.15, -3.35, -1.2, 8.9, 10.9, ["w", "w", "w", "w"])
	var e := [Vector3(-3.6, 10.7, -0.85), Vector3(-0.8, 10.7, -0.85), Vector3(-0.8, 10.7, -3.7), Vector3(-3.6, 10.7, -3.7)]
	var tip := Vector3(-2.2, 14.4, -2.27)
	for i in 4:
		var p: Vector3 = e[i]
		var q: Vector3 = e[(i + 1) % 4]
		poly("", "shingles", [p, q, tip], (p + q) / 2.0 - Vector3(-2.2, 9.5, -2.27), Color.WHITE, [Vector2(0, 0.86), Vector2(0.61, 0.86), Vector2(0.305, 0)])
	poly("", "plain", e, Vector3.DOWN, LOG_D)
	pole(tip - Vector3(0, 0.4, 0), tip + Vector3(0, 1.0, 0), 0.24, 0.0, 4, IRON)
	var tl := room(-3.05, -1.35, -3.15, -1.4)
	arch_door(tl[0], 0.85, 0.45, 6.2, 1.8, 0.05, 0.06)
	hall(LIGHT, tl[3], 0.5, 1.2, 6.2, 7.4, 0.05, true)
	hall(LIGHT, tl[2], 0.5, 1.2, 6.6, 7.8, 0.05, true)
	block("wood", -3.0, -1.4, 6.0, 6.2, -1.4, -0.75, LOG, Color.WHITE, "wood")
	for f in [frame(Vector2(-3.0, -0.78), Vector2(-1.5, -0.78), Vector2.ZERO)]:
		on_wall(part_of(RAILING, 0, 0.5), f, 0, f.len, 6.15, 6.9, 0.0, "extras", true)
	pole(Vector3(-2.9, 10.35, -1.5), Vector3(-3.65, 10.45, 0.5), 0.16, 0.15, 4, SHED, true)
	pole(Vector3(-3.6, 6.4, 0.4), Vector3(-3.6, 10.4, 0.4), 0.05, 0.05, 3, ROPE)
	ashlar(Vector3(-3.55, 5.75, 0.4), 0.8, 0.65, 0.8)
	# Sculptors' wing on the right
	var s_ := room(1.15, 3.3, -3.2, -0.9)
	for i: int in [0, 1, 2]:
		wall("fieldstone", s_[i], Y if i == 0 else DEEP, 5.4)
	timbered(1.15, 3.45, -3.35, -0.8, 5.3, 7.1, ["", "pwp", "wp", ""])
	hall(FRAME_WALL, frame(Vector2(2.6, -0.8), Vector2(3.45, -0.8), Vector2(2, -3)), 0, 0.85, 5.3, 7.1, 0.0, true)
	pitched(0.6, 3.45, -3.35, -0.8, 7.1, 9.0, true, "shingles", Color(1.0, 0.96, 0.93), 0.3, [1.0])
	gable(FRAME_GABLE, "hallsolid", room(1.15, 3.45, -3.35, -0.8)[1], 7.05, 9.0)
	var n := frame(Vector2(1.35, -0.55), Vector2(2.6, -0.55), Vector2(2, -3))
	hall(RELIEF, n, 0, n.len, Y, 7.6, 0.0, true)
	poly("", "plain", [P(n, 0, Y, 0), P(n, 0, 7.6, 0), P(n, 0, 7.6, -0.4), P(n, 0, Y, -0.4)], -n.u, CHALK)
	poly("", "plain", [P(n, n.len, Y, 0), P(n, n.len, 7.6, 0), P(n, n.len, 7.6, -0.4), P(n, n.len, Y, -0.4)], n.u, CHALK)
	poly("", "plain", [P(n, 0, 7.6, 0), P(n, n.len, 7.6, 0), P(n, n.len, 7.6, -0.6), P(n, 0, 7.6, -0.6)], Vector3.UP, CHALK.lightened(0.2))
	stack(1.35, -1.35, 7.4, 12.0, 0.42)
	# Lean-to at the right, open to the mason's bench
	var t := [Vector3(3.95, 2.3, 0.4), Vector3(3.95, 2.3, -2.6), Vector3(2.95, 3.4, -2.6), Vector3(2.95, 3.4, 0.4)]
	face("shingles", t, Vector3(1, 1, 0))
	poly("", "plain", t.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.15, 0)), Vector3(-1, -1, 0), LOG_D)
	for z: float in [0.25, -2.45]:
		pole(Vector3(3.75, DEEP, z), Vector3(3.75, 2.45, z), 0.15, 0.13, 4, SHED)
	# And stores at the left
	ashlar(Vector3(-3.6, 0.0, 2.2), 0.7, 0.6, 0.75)
	ashlar(Vector3(-3.6, 0.0, 1.35), 0.7, 0.6, 0.75)
	ashlar(Vector3(-3.6, 0.6, 1.8), 0.65, 0.55, 0.7)
	if not fine:
		return
	bench(Vector3(3.45, 0.0, -1.2), 0.6, 1.3)
	trough(Vector3(3.5, 0.0, 1.35), 0.6, 1.1)
	barrel(Vector3(0.95, 0.0, 3.62), 0.26, 0.7)
	grindstone(Vector3(1.7, Y, 0.8), true)
	ashlar(Vector3(-2.4, Y, 1.4), 0.6, 0.45, 0.5)
	lamp(Vector3(-0.98, 5.0, 0.62))
	lamp(Vector3(0.82, 5.0, 0.62))
	ivy(l, 2.4, 0.0, 3.8, 0.45, 5)
	ivy(bk, 4.3, 0.0, 3.4, 0.4, 5)


func _far() -> void:
	var line := PackedVector2Array([Vector2(-3.3, 2.7), Vector2(-2.7, 3.3), Vector2(1.9, 3.3), Vector2(3.1, 2.2), Vector2(3.1, -3.4), Vector2(-3.3, -3.4)])
	yard(line, Y + 0.6, "plain", CHALK.darkened(0.12), SLATE)
	block("plain", -1.4, 1.2, Y, 8.1, -3.2, 0.6, Color("b9a486"), LOG)
	block("plain", -3.1, -1.3, Y, 9.0, -3.2, -1.3, SLATE.lightened(0.08), LOG)
	block("plain", -3.25, -1.15, 9.0, 10.9, -3.35, -1.2, Color("c0aa88"), LOG)
	block("plain", 1.2, 3.4, Y, 7.2, -3.3, -0.8, Color("b9a486"), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-0.07 + 1.8 * s, 7.4, 1.1), Vector3(-0.07 + 1.8 * s, 7.4, -3.7), Vector3(-0.07, 11.1, -3.7), Vector3(-0.07, 11.1, 1.1)], Vector3(s, 1, 0), Color("b2583a"))
		poly("", "plain", [Vector3(1.0, 6.7, -2.07 + 1.55 * s), Vector3(3.75, 6.7, -2.07 + 1.55 * s), Vector3(3.75, 9.0, -2.07), Vector3(0.6, 9.0, -2.07)], Vector3(0, 1, s), Color("a8523a"))
		poly("", "plain", [Vector3(-1.45, 7.9, -1.3 + 1.95 * s), Vector3(1.3, 7.9, -1.3 + 1.95 * s), Vector3(-0.07, 10.9, -1.3 + 1.95 * s)], Vector3(0, 0, s), Color("c0aa88"))
	poly("", "plain", [Vector3(3.45, 7.0, -0.8), Vector3(3.45, 7.0, -3.35), Vector3(3.45, 8.9, -2.07)], Vector3(1, 0, 0), Color("c0aa88"))
	var e := [Vector3(-3.6, 10.7, -0.85), Vector3(-0.8, 10.7, -0.85), Vector3(-0.8, 10.7, -3.7), Vector3(-3.6, 10.7, -3.7)]
	for i in 4:
		poly("", "plain", [e[i], e[(i + 1) % 4], Vector3(-2.2, 14.6, -2.27)], (e[i] + e[(i + 1) % 4]) / 2.0 - Vector3(-2.2, 9.5, -2.27), Color("b2583a"))
	poly("", "plain", [Vector3(-1.5, DEEP, 3.36), Vector3(0.5, DEEP, 3.36), Vector3(0.5, 3.0, 3.36), Vector3(-1.5, 3.0, 3.36)], Vector3.BACK, DARK)
	block("plain", 0.95, 1.8, 7.4, 12.0, -1.8, -0.9, SLATE, DARK)
