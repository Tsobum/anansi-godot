extends FarmParts
## Plot: stepped rice paddies behind earth banks, and a thatched shed.

const TOP := 0.75
const WATER := 0.42
const MUD := Color(0.86, 0.80, 0.72)


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	skirts("soil", TOP, MUD)
	step = 1
	floor_("soil", -X, X, TOP - 0.05)
	for k in [1, 2, 3]:
		bank(k, TOP, "soil", MUD, Color("a98a5c"), 0.45)
	for k in [2, 3, 4]:
		step = k
		var z0 := Z[k - 1]
		var z1 := Z[k]
		floor_("water", -X, X, WATER, Color(1.0, 0.86, 0.80))
		# Banks around the two paddies of this step; the divider wanders, as in real fields
		var mid: float = [0.0, -1.3, 1.2, -0.4][k - 1]
		for x: float in [-X + 0.5, mid, X - 0.5]:
			ridge(Vector3(x, 0.2, z0), Vector3(x, 0.2, z1), 0.5, TOP - 0.2, "soil", MUD)
		if k == 4:
			ridge(Vector3(-X, 0.2, z1 - 0.45), Vector3(X, 0.2, z1 - 0.45), 0.45, TOP - 0.2, "soil", MUD)
		for p: Array in [[-X + 0.9, mid - 0.6], [mid + 0.6, X - 0.9]]:
			plants(RICE, p[0], p[1], z0 + 0.45, z1 - 0.75, WATER, 1.35, 2 if fine else 1, 3 if fine else 1, 0.135)
	fences(POLES, TOP - 0.1, 1.7)
	step = 1
	_shed(fine)
	if not fine:
		return
	# Basket of rice, a bundle of straw, tools
	var b := Vector3(3.6, TOP - 0.05, -4.2)
	pole(b, b + Vector3(0, 1.1, 0), 0.5, 0.72, 6, Color("b98a4e"))
	poly("", "plain", range(6).map(func(i): return b + Vector3(cos(TAU * i / 6) * 0.68, 0.95, sin(TAU * i / 6) * 0.68)), Vector3.UP, STRAW)
	for l: float in [-0.5, 0.5]:
		crop(part_of(RICE, 0, 0.25), [b + Vector3(-0.6, 0.9, l * 0.4), b + Vector3(0.6, 0.9, -l * 0.4), b + Vector3(0.6 + l, 2.1, -l * 0.4), b + Vector3(-0.6 + l, 2.1, l * 0.4)], Vector3(0, 0, 1), true, false, Color(1.15, 1.0, 0.6))
	pole(Vector3(5.6, TOP - 0.05, -5.4), Vector3(5.6, 2.9, -5.4), 1.15, 0.25, 7, STRAW, true)
	pole(Vector3(-4.6, TOP, -3.3), Vector3(-4.5, 3.6, -3.95), 0.07, 0.07, 3, LOG)
	pole(Vector3(-5.1, TOP + 0.1, -3.3), Vector3(-4.1, TOP + 0.1, -3.3), 0.09, 0.09, 3, LOG_D)
	pole(Vector3(-3.6, TOP + 0.6, -3.35), Vector3(-3.55, 2.7, -3.8), 0.07, 0.07, 3, LOG)
	pole(Vector3(-3.6, TOP + 0.75, -3.35), Vector3(-3.62, TOP, -3.2), 0.24, 0.05, 4, Color("9aa3ab"))


func _shed(fine: bool) -> void:
	var x0 := -5.6
	var x1 := -0.4
	var z0 := -7.4
	var z1 := -4.0
	for x: float in [x0, x1]:
		for z: float in [z0, z1]:
			pole(Vector3(x, 0.3, z), Vector3(x, 3.9, z), 0.22, 0.2, 4 if fine else 3, LOG)
	var r := room(x0, x1, z0, z1)
	for i in [1, 2, 3]:
		on_wall(part_of(FENCE, 0, 1.0 if i == 2 else 0.7), r[i], 0, r[i].len, TOP - 0.1, TOP + 1.9, 0.0, "extras", true)
	on_wall(part_of(FENCE, 0, 0.45), r[0], 0, r[0].len * 0.45, TOP - 0.1, TOP + 1.6, 0.0, "extras", true)
	gable_roof(x0, x1, z0, z1, 3.9, 6.0, true, true, 0.6)
	pole(Vector3(x0 - 0.9, 6.15, -5.7), Vector3(x1 + 0.9, 6.15, -5.7), 0.2, 0.2, 4 if fine else 3, LOG, true)
	if not fine:
		return
	for s: float in [-1.0, 1.0]:
		for x: float in [-4.6, -1.4]:
			pole(Vector3(x + 0.1 * s, 6.75, -5.7 - 0.45 * s), Vector3(x + 0.1 * s, 4.85, -5.7 + 1.45 * s), 0.1, 0.1, 3, LOG_D)
	# A patched cloth over the ridge
	poly("", "plain", [Vector3(-3.9, 6.2, -5.65), Vector3(-2.1, 6.2, -5.65), Vector3(-2.4, 4.98, -4.55), Vector3(-3.3, 4.75, -4.35)], Vector3(0, 1, 1), Color("cdb58e"))
	pole(Vector3(-2.2, TOP + 0.3, -5.9), Vector3(-1.0, TOP + 0.3, -5.5), 0.4, 0.4, 5, STRAW.darkened(0.08), true)


func _far() -> void:
	skirts("plain", TOP, Color("8a6a4a"))
	step = 1
	floor_("plain", -X, X, TOP, Color("9c7a54"))
	for k in [1, 2, 3]:
		bank(k, TOP, "plain", Color("8a6a4a"), Color("a98a5c"), 0.5)
	for k in [2, 3, 4]:
		step = k
		floor_("plain", -X, X, WATER, Color("8fb5ae"))
		var mid: float = [0.0, -1.3, 1.2, -0.4][k - 1]
		for p: Array in [[-X + 1.0, mid - 0.7], [mid + 0.7, X - 1.0]]:
			block("plain", p[0], p[1], WATER, WATER + 0.5, Z[k - 1] + 1.0, Z[k] - 1.2, Color("8fa04a"), Color("a9b358"))
	step = 1
	block("plain", -5.6, -0.4, TOP, 3.9, -7.4, -4.0, LOG_D, LOG_D)
	_far_roof(-5.6, -0.4, -7.4, -4.0, 3.9, 6.0, STRAW.darkened(0.08))


func _far_roof(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, col: Color) -> void:
	var m := (z0 + z1) / 2
	for s: float in [-1.0, 1.0]:
		var z := m + (z1 - m + 0.6) * s
		poly("", "plain", [Vector3(x0 - 0.6, eave - 0.6, z), Vector3(x1 + 0.6, eave - 0.6, z), Vector3(x1 + 0.6, top, m), Vector3(x0 - 0.6, top, m)], Vector3(0, 1, s), col)
		var x := x1 if s > 0 else x0
		poly("", "plain", [Vector3(x, eave, z0), Vector3(x, eave, z1), Vector3(x, top, m)], Vector3(s, 0, 0), LOG_D)
