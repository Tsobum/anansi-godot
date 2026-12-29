extends FarmParts
## Plot: stepped rice paddies behind earth banks, and a thatched shed.

const TOP := 0.75
const WATER := 0.42
const MUD := Color(0.86, 0.80, 0.72)


## A rounded piece of hillside: narrower at both ends, with edges that wind along the slope.
func half(z: float) -> float:
	return 7.7 * pow(1.0 - pow(absf(z / 8.0), 7.0), 1.0 / 7.0) + 0.12 * sin(z * 1.3)

func front(k: int, x: float) -> float:
	if k == 0:
		return -7.75 + 0.012 * x * x
	if k == 4:
		return 7.7 - 0.022 * x * x
	return Z[k] + [0.0, 0.32, 0.45, 0.4][k] * sin(x * 0.42 + k * 1.9)

func bends(k: int) -> Array:
	if lod > 0:
		return [0.0, 0.3, 1.0] if k == 1 else ([0.0, 0.7, 1.0] if k == 4 else [0.0, 1.0])
	return [0.0, 0.12, 0.35, 1.0] if k == 1 else ([0.0, 0.62, 0.86, 1.0] if k == 4 else [0.0, 1.0])

func pieces() -> int:
	return [8, 4, 3][lod]


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	skirts("soil", TOP, MUD)
	step = 1
	field("soil", TOP - 0.05)
	for k in [1, 2, 3]:
		bank(k, TOP, "soil", MUD, Color("a98a5c"), 0.45)
	for k in [2, 3, 4]:
		step = k
		field("water", WATER, Color(1.0, 0.86, 0.80))
		# Banks around the two paddies of this step; the divider wanders, as in real fields
		var mid: float = [0.0, -1.3, 1.2, -0.4][k - 1]
		var b_ := bends(k)
		for i in b_.size() - 1:
			for s: float in [-0.95, 0.95]:
				ridge(spot(k, s, b_[i], 0.2), spot(k, s, b_[i + 1], 0.2), 0.42, TOP - 0.2, "soil", MUD)
		ridge(Vector3(mid, 0.2, front(k - 1, mid)), Vector3(mid + 0.5, 0.2, front(k, mid)), 0.45, TOP - 0.2, "soil", MUD)
		if k == 4:
			for i in pieces():
				ridge(spot(4, lerpf(-0.97, 0.97, float(i) / pieces()), 0.95, 0.2), spot(4, lerpf(-0.97, 0.97, float(i + 1) / pieces()), 0.95, 0.2), 0.42, TOP - 0.2, "soil", MUD)
		var w := minf(half(Z[k - 1]), half(minf(Z[k], 7.0))) - 0.9
		for p: Array in [[-w, mid - 0.55], [mid + 0.95, w]]:
			var a := front(k - 1, (p[0] + p[1]) / 2.0)
			plants(RICE, p[0], p[1], a + 0.5, front(k, (p[0] + p[1]) / 2.0) - (0.75 if k < 4 else 1.0), WATER, 1.35, 2 if fine else 1, 3 if fine else 1, 0.135)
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
	# Behind the shed: straw, a water barrel, spare poles against the wall
	pole(Vector3(-4.9, TOP + 0.3, -7.55), Vector3(-3.4, TOP + 0.3, -7.55), 0.3, 0.3, 5, STRAW, true)
	for i in 3:
		pole(Vector3(-2.6 + 0.35 * i, TOP - 0.1, -7.72), Vector3(-2.3 + 0.3 * i, 3.5, -7.45), 0.07, 0.07, 3, LOG)
	# A patched cloth over the ridge
	poly("", "plain", [Vector3(-3.9, 6.2, -5.65), Vector3(-2.1, 6.2, -5.65), Vector3(-2.4, 4.98, -4.55), Vector3(-3.3, 4.75, -4.35)], Vector3(0, 1, 1), Color("cdb58e"))
	pole(Vector3(-2.2, TOP + 0.3, -5.9), Vector3(-1.0, TOP + 0.3, -5.5), 0.4, 0.4, 5, STRAW.darkened(0.08), true)


func _far() -> void:
	skirts("plain", TOP, Color("8a6a4a"))
	step = 1
	field("plain", TOP, Color("9c7a54"))
	for k in [1, 2, 3]:
		bank(k, TOP, "plain", Color("8a6a4a"), Color("a98a5c"), 0.5)
	for k in [2, 3, 4]:
		step = k
		field("plain", WATER, Color("8fb5ae"))
		var mid: float = [0.0, -1.3, 1.2, -0.4][k - 1]
		for p: Array in [[-6.2, mid - 0.7], [mid + 0.7, 6.2]]:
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
