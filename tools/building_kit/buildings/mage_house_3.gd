extends CottageParts
## Manor: a round tower of honey-coloured stone under a tall slate cone; a stone stair winds up around it to the upper door,
## where a small annex leans on the back.

const T := Vector2(0.1, -0.15)
const R := 2.15


func layout() -> void:
	yard(PackedVector2Array([Vector2(-3.7, -1.2), Vector2(-3.8, 1.4), Vector2(-3.0, 3.0), Vector2(-1.0, 3.8), Vector2(1.4, 3.7), Vector2(3.1, 2.8), Vector2(3.85, 0.9), Vector2(3.7, -1.6), Vector2(2.6, -3.3), Vector2(0.4, -3.85), Vector2(-2.2, -3.3)]), 0.04, "plain", GARDEN, Color("8d7650"))
	var n := 12 if lod < 2 else 6
	var mat := "fieldstone" if lod < 2 else "plain"
	var col := HONEY if lod < 2 else Color("cdb482")
	drum(T, R, DEEP, 7.4, n, mat, col, -15.0 if lod < 2 else 0.0)
	# Cone
	var rows := [[2.85, 6.95], [1.9, 8.35], [0.95, 10.2], [0.2, 11.7]] if lod == 0 else [[2.85, 6.95], [1.5, 9.0], [0.2, 11.7]] if lod == 1 else [[2.85, 6.95], [0.1, 11.7]]
	round_roof(T, rows, n, GREY_SLATE, "cottagesolid", Color.WHITE, -15.0 if lod < 2 else 0.0)
	if lod < 2:
		for i in n:     # under the eave
			var a := 30.0 * i - 15.0
			poly("", "plain", [polar(T, R, a, 7.2), polar(T, R, a + 30.0, 7.2), polar(T, 2.83, a + 30.0, 6.93), polar(T, 2.83, a, 6.93)], Vector3.DOWN, LOG_D)
	var tip := Vector3(T.x, 11.6, T.y)
	if lod < 2:
		pole(tip, tip + Vector3(0, 0.5, 0), 0.32, 0.07, 6 if lod == 0 else 4, STEEL.darkened(0.25))
	if lod < 2:
		pole(tip + Vector3(0, 0.45, 0), tip + Vector3(0, 1.5, 0), 0.07, 0.0, 3, STEEL.darkened(0.25))
	if lod == 0:
		pole(tip + Vector3(0, 0.62, 0), tip + Vector3(0, 0.78, 0), 0.08, 0.15, 5, STEEL.darkened(0.15))
		pole(tip + Vector3(0, 0.78, 0), tip + Vector3(0, 0.94, 0), 0.15, 0.06, 5, STEEL.darkened(0.1))
	var ch := polar(T, 1.75, -48.0)
	chimney_stack(ch.x, ch.z, 7.2, 10.6, 0.38, col if lod < 2 else Color(1.1, 1.0, 0.8))
	# Stair from the left, past the front, up to the door at the right
	stone_stairs(T, R - 0.05, 3.3, 165.0, -15.0, 0.0, 4.4, 16)
	_annex(mat, col)
	if lod == 2:
		on_k(CASEMENT, _side(1), 1.07, 1.1, 5.3, 6.8)
		return
	# Windows and doors, by side: 0 faces right, 3 front left, 6 left, 9 back
	on_k(ARCHED_DOOR, _side(0), 0.55, 1.08, 0.12, 2.1)
	on_k(LEADED_LIT, _side(1), 0.55, 1.08, 0.7, 1.95)
	on_k(LEADED, _side(2), 0.55, 1.08, 3.55, 4.8)
	on_k(ARCHED_DOOR, _side(11), 0.55, 1.08, 4.4, 6.35)
	for q: Array in [[3, 3.0], [1, 5.3], [3, 5.3], [5, 5.3], [7, 5.3], [6, 3.0], [8, 2.9], [8, 5.3], [7, 0.9]]:
		on_k(CASEMENT, _side(q[0]), 0.55, 1.0, q[1], q[1] + 1.5)
	on_k(ARCHED_DOOR, _side(8), 0.55, 1.08, 0.05, 2.0)
	for q: Array in [[3, 2.75], [3, 5.05], [7, 5.05], [5, 5.05]]:
		var f := _side(q[0])
		k_(WINDOW_BOX, [P(f, 0.0, q[1], 0.26), P(f, f.len, q[1], 0.26), P(f, f.len, q[1] + 0.55, 0.26), P(f, 0.0, q[1] + 0.55, 0.26)], f.n)
	# Little slate roof over the door
	_porch(_side(0))
	# Ivy
	ivy(_side(0), 0.55, 3.0, 7.0, 0.42, 5)
	ivy(_side(2), 0.55, 5.0, 7.1, 0.42, 5)
	ivy(_side(4), 0.55, 1.2, 7.0, 0.42, 5)
	ivy(_side(6), 0.55, 4.6, 7.1, 0.42, 5)
	ivy(_side(9), 0.55, 0.0, 6.9, 0.42, 5)
	for i: int in [0, 1, 2, 3, 6, 7]:
		var f := _side(i)
		k_(part_of(IVY_EAVE, 0.33 * (i % 3), 0.33 * (i % 3) + 0.33), [P(f, 0, 6.35, 0.1), P(f, f.len, 6.35, 0.1), P(f, f.len, 7.15, 0.1), P(f, 0, 7.15, 0.1)], f.n)
	# Garden
	plant(BALL_TREE, Vector3(-0.9, 0.04, 3.35), 0.85, 1.25)
	plant(BALL_TREE, Vector3(-0.1, 0.04, 3.45), 0.95, 1.4, 20.0)
	plant(WHITE_TUB, Vector3(2.0, 0.04, 2.35), 0.8, 1.05)
	plant(BIG_FERN, Vector3(-3.1, 0.04, 1.9), 1.2, 0.9)
	plant(BIG_FERN, Vector3(3.05, 0.04, -1.7), 1.2, 1.0)
	plant(BIG_FERN, Vector3(-2.6, 0.04, -2.3), 1.3, 1.0)
	border(LOW_FLOWERS, Vector2(0.4, 2.75), Vector2(1.6, 2.3), 0.55)
	border(EDGING, Vector2(-1.6, 3.35), Vector2(0.9, 3.7), 0.3)
	border(EDGING, Vector2(-3.45, -1.2), Vector2(-2.0, -3.0), 0.34)
	if lod > 0:
		return
	stone(Vector3(-1.75, 0.0, 3.05), 0.42, 0.36)
	slabs([[3.1, 0.3, 0.42], [3.35, 1.0, 0.36], [2.8, 1.7, 0.36], [1.1, 3.25, 0.34], [-2.6, 2.75, 0.34], [-3.3, 0.9, 0.34]], 0.07)


## Side of the tower as a wall; side 0 looks along +X, the count goes towards the front.
func _side(i: int) -> Dictionary:
	return drum_side(T, R, 12, i, -15.0) if lod < 2 else drum_side(T, R, 6, i, 0.0)


func _porch(f: Dictionary) -> void:
	var p := [P(f, -0.12, 2.25, 0.8), P(f, f.len + 0.12, 2.25, 0.8), P(f, f.len + 0.12, 2.95, 0.02), P(f, -0.12, 2.95, 0.02)]
	k_(GREY_SLATE, p, f.n + Vector3.UP, true)
	if lod == 0:
		var k := Vector3.DOWN * 0.14
		poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + k), -f.n - Vector3.UP, LOG_D)
		poly("", "plain", [p[0], p[1], p[1] + k, p[0] + k], f.n, LOG)
		for u: float in [0.02, f.len - 0.02]:
			pole(P(f, u, 1.7, 0.02), P(f, u, 2.25, 0.62), 0.06, 0.06, 3, LOG)


## The annex behind the upper door, and the landing before it.
func _annex(mat: String, col: Color) -> void:
	var c := polar(T, 2.6, -62.0)
	var w := room(-0.75, 0.75, -0.7, 0.7)
	at_place(c.x, c.z, 152.0, func() -> void:
		for i: int in [0, 1, 3]:
			wall(mat, w[i], DEEP, 5.9 if i == 0 else 6.2, col)
		pic(GREY_SLATE, [Vector3(-0.92, 5.75, 0.95), Vector3(0.92, 5.75, 0.95), Vector3(0.92, 6.7, -0.75), Vector3(-0.92, 6.7, -0.75)], Vector3(0, 1, 0.5), false, "cottagesolid")
		if lod < 2:
			on_k(CASEMENT, w[0], 0.75, 0.75, 4.5, 5.6)
			on_k(CASEMENT, w[0], 0.75, 0.85, 1.6, 2.9)
			on_k(LEADED, w[1], 0.7, 0.6, 4.6, 5.4)
			on_k(LEADED, w[3], 0.7, 0.6, 4.6, 5.4))
	# landing
	var a := -15.0
	var z := -42.0
	poly("", "plain", [polar(T, R - 0.05, a, 4.4), polar(T, R - 0.05, z, 4.4), polar(T, 3.3, z, 4.4), polar(T, 3.3, a, 4.4)], Vector3.UP, FLAGSTONE.lightened(0.1))
	if lod == 2:
		return
	var u := polar(T, 3.3, a, 4.4)
	var v := polar(T, 3.3, z, 4.4)
	var out := polar(O_C, 1.0, (a + z) / 2.0)
	k_(part_of(IRON_RAILS, 0.0, 0.6), [u, v, v + Vector3(0, 0.95, 0), u + Vector3(0, 0.95, 0)], out, false, true)
	poly("", "plain", [u - Vector3(0, 0.35, 0), v - Vector3(0, 0.35, 0), v, u], out, FLAGSTONE)
	poly("", "plain", [polar(T, R - 0.05, a, 4.05), polar(T, R - 0.05, z, 4.05), polar(T, 3.3, z, 4.05), polar(T, 3.3, a, 4.05)], Vector3.DOWN, FLAGSTONE.darkened(0.45))
