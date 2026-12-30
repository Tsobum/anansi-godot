extends ChapelParts
## Church: four white arms under slate around an eight-sided room with a copper dome; an apse, two arbours and a fountain.

const H := 2.3       # half the width of an arm
const L := 5.1       # how far the arms reach
const EAVE := 4.2
const TOP := 6.9
const WHITE_ := Color(1.10, 1.08, 1.02)


func layout() -> void:
	var fine := lod == 0
	yard(PackedVector2Array([Vector2(-6.7, 3.4), Vector2(-6.9, 5.9), Vector2(-5.4, 7.2), Vector2(-2.6, 7.4), Vector2(1.4, 7.2), Vector2(4.6, 7.5), Vector2(6.8, 6.7), Vector2(7.5, 4.6), Vector2(7.2, 1.4), Vector2(7.6, -2.0), Vector2(6.7, -4.0), Vector2(5.0, -5.4), Vector2(3.0, -7.4), Vector2(-2.4, -7.5), Vector2(-4.4, -5.4), Vector2(-6.3, -4.2), Vector2(-7.4, -1.8), Vector2(-7.4, 1.4)]), 0.05, "plain", LAWN, Color("8d7650"))
	var arms := [room(-H, H, 0, L), room(0, L, -H, H), room(-H, H, -L, 0), room(-L, 0, -H, H)]
	for k in 4:
		var end_: Dictionary = arms[k][k]
		gable_end("plaster", end_, DEEP, EAVE, TOP, WHITE_)
		for s: int in [(k + 1) % 4, (k + 3) % 4]:
			var f: Dictionary = arms[k][s]
			wall("plaster", f, DEEP, EAVE, WHITE_)
			var u: float = f.len - 1.55 if (P(f, f.len, 0, 0) - Vector3.ZERO).length() > (P(f, 0, 0, 0) - Vector3.ZERO).length() else 1.55
			on_(PETALS, f, u, 1.35, 0.95, 3.75)
			bed(f, u - 0.85, u + 0.85)
			if lod < 2:
				box("", "plain", f, 0, f.len, EAVE - 0.35, EAVE - 0.12, 0.0, 0.08, COPPER)
		if lod < 2:
			for u: float in [0.0, end_.len]:     # wooden corner posts on stone feet
				var c := P(end_, u, 0, 0)
				pole(Vector3(c.x, 0.7, c.z), Vector3(c.x, EAVE, c.z), 0.2, 0.2, 4, LOG)
				pole(Vector3(c.x, DEEP * 0.3, c.z), Vector3(c.x, 0.75, c.z), 0.36, 0.3, 4, CHALK)
		var over := [1.0 if k < 2 else -1.0]
		ridged(-H if k % 2 == 0 else (0.0 if k == 1 else -L), H if k % 2 == 0 else (L if k == 1 else 0.0), -H if k % 2 else (0.0 if k == 0 else -L), H if k % 2 else (L if k == 0 else 0.0), EAVE, TOP, k % 2 == 1, SLATES, 0.4, over, Color("b08457"), 2)
	# Corner pieces with their own small roofs
	for i in 4 if lod < 2 else 0:
		var c := polar(O_C, 3.35, 45.0 + 90.0 * i)
		block("plain", c.x - 0.6, c.x + 0.6, DEEP, 4.7, c.z - 0.6, c.z + 0.6, Color("ddd3c0"), PALE)
		pole(Vector3(c.x, 4.65, c.z), Vector3(c.x, 5.5, c.z), 1.05, 0.0, 4, Color("56678a"))
	# The round room
	drum(O_C, 3.05, 3.5, 8.1, 8, "plaster", WHITE_)
	for i in 8:
		var f := drum_side(O_C, 3.05, 8, i)
		on_(DIAMONDS, f, f.len / 2, 1.05, 5.75, 7.75, 0.05)
		if fine:
			var c := polar(O_C, 3.1, 45.0 * i + 22.5)
			pole(c + Vector3(0, 5.2, 0), c + Vector3(0, 8.1, 0), 0.16, 0.16, 4, LOG)
	ring(O_C, 2.9, 3.3, 8.0, 8.45, 8, Color("e6dcc8"))
	if fine:
		ring(O_C, 3.0, 3.22, 5.25, 5.45, 8, Color("e6dcc8"))
	ribbed(O_C, 3.0, 8.4, 3.0)
	rod(Vector3(0, 11.6, 0), 2)
	# Front: portal under a round window, bells on the gable
	var a: Dictionary = arms[0][0]
	on_(PORTAL, a, H, 2.7, 0.35, 3.55, 0.08)
	on_(SUN_GLASS, a, H, 1.3, 3.75, 5.05, 0.08)
	at_place(0, L - 0.35, 0, func() -> void: bell_cote(1.9, 1.0, 2.7, SLATES, "plaster", WHITE_, Color("b08457")), 5.6)
	gold_cross(Vector3(0, 9.1, L - 0.35), 1.2)
	_steps(a)
	# Right and back: doors behind the arbours
	for k: int in [1, 2]:
		var f: Dictionary = arms[k][k]
		on_(SUN_GLASS, f, H, 1.25, 4.0, 5.25, 0.08)
		on_(SMALL_DOOR, f, H, 1.8, 0.3, 2.8, 0.08)
		_steps(f)
	gold_cross(Vector3(L + 0.2, TOP, 0), 1.0)
	gold_cross(Vector3(0, TOP, -L - 0.2), 1.0)
	at_place(L + 1.45, 0, 90, func() -> void: pergola(2.5, 1.6, 2.7), 0.05)
	at_place(0, -L - 1.35, 180, func() -> void: pergola(2.5, 1.5, 2.7), 0.05)
	# Left: the apse
	var c := Vector2(-L, 0)
	var n := 5
	for i in n:
		var p := polar(c, 1.95, 90.0 + 36.0 * i)
		var q := polar(c, 1.95, 126.0 + 36.0 * i)
		var f := frame(Vector2(q.x, q.z), Vector2(p.x, p.z), c)
		wall("plaster", f, DEEP, 3.5, WHITE_)
		if i % 2 == 0 or lod == 0:
			on_(PETALS if i % 2 == 0 else SLIM, f, f.len / 2, 0.95, 0.9, 3.1, 0.05)
		var r := Rect2((SLATES.position + Vector2.ONE) / 512.0, (SLATES.size - Vector2(2, 2)) / 512.0)
		poly("", "chapelsolid", [polar(c, 2.25, 90.0 + 36.0 * i, 3.4), polar(c, 2.25, 126.0 + 36.0 * i, 3.4), Vector3(-L + 0.05, 5.5, 0)], polar(O_C, 1.0, 108.0 + 36.0 * i, 0.8), Color.WHITE, [Vector2(r.position.x, r.end.y), r.end, Vector2(r.get_center().x, r.position.y)])
	gold_cross(Vector3(-L - 0.2, TOP, 0), 1.0)
	# Garden
	fountain(Vector2(4.8, 4.8), 1.35, 0.05)
	cypress_tree(Vector3(-5.1, 0.05, 4.9), 5.8, 0.85)
	if lod == 2:
		return
	for q: Array in [[-3.8, 5.6, 0.7], [5.2, -3.6, 0.75], [-3.7, -4.3, 0.75], [6.6, 2.4, 0.6], [-6.3, 3.3, 0.55]]:
		shrub(Vector3(q[0], 0.05, q[1]), q[2])
	if not fine:
		return
	flat_ring(Vector2(4.8, 4.8), 1.3, 1.95, 0.09, 0, 360, 10, Color("b9b19f"))
	for q: Array in [[-1.9, 6.0], [1.9, 6.0], [-6.9, 2.3], [-5.5, -3.0], [2.9, -5.2]]:
		pot(Vector3(q[0], 0.05, q[1]), 1.15, Color("6f8f45"))
	slabs([[0.1, 6.4, 0.55], [-0.5, 7.0, 0.42], [6.2, 0.2, 0.42], [7.0, -0.2, 0.42], [0.2, -6.2, 0.42], [-0.2, -7.0, 0.4], [2.8, 5.6, 0.4], [1.7, 6.3, 0.42]], 0.1)
	for q: Array in [[2.7, 6.6, 0.0], [6.4, 5.9, 40.0], [-5.6, 6.5, 70.0], [-4.4, -4.9, 10.0], [4.3, -4.7, 30.0]]:
		posy(Vector3(q[0], 0.05, q[1]), 1.1, 0.6, q[2])
	lamp(P(a, 0.55, 2.0, 0.2))
	lamp(P(a, a.len - 0.55, 2.0, 0.2))
	pole(P(a, 0.9, 4.4, 0.1), P(a, 1.5, 5.5, 0.1), 0.05, 0.05, 3, COPPER)
	pole(P(a, a.len - 0.9, 4.4, 0.1), P(a, a.len - 1.5, 5.5, 0.1), 0.05, 0.05, 3, COPPER)


func _steps(f: Dictionary) -> void:
	if lod == 2:
		return
	for i in 2 if lod == 0 else 1:
		box("", "plain", f, H - 1.35 - 0.2 * i, H + 1.35 + 0.2 * i, DEEP * 0.3, 0.34 - 0.15 * i, 0.0, 0.55 + 0.35 * i, CHALK.lightened(0.05 - 0.05 * i))
