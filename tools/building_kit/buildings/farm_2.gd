extends FarmParts
## Farm: timber-edged beds of corn, beans, cabbages and roots, with a cottage, a coop and a well.

const TOP := 0.7
const BED := 0.6


## Beds get narrower downhill; the corners at the back and the front are cut.
func half(z: float) -> float:
	var w: float = [7.75, 7.75, 7.2, 6.5][clampi(int(step), 1, 4) - 1]
	return w - maxf(0.0, -z - 6.3) * 1.1 - maxf(0.0, z - 6.4) * 1.1

func bends(k: int) -> Array:
	return [0.0, 0.29, 1.0] if k == 1 else ([0.0, 0.58, 1.0] if k == 4 else [0.0, 1.0])


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	var timber := Color(1.1, 1.05, 1.0)
	skirts("wood", TOP, timber)
	step = 1
	field("soil", BED)
	for k in [1, 2, 3]:
		for s: float in [-1.0, 1.0]:
			bank(k, TOP + 0.15, "wood", timber, LOG, 0.32, minf(LANE * s, 8.0 * s), maxf(LANE * s, 8.0 * s))
		bank(k, BED, "soil", EARTH, Color("a5835a"), 0.1, -LANE, LANE)
		stairs(k, BED, LOG.lightened(0.12))
	for k in [2, 3, 4]:
		step = k
		field("furrow", BED - 0.03)
		floor_("soil", -LANE, LANE, BED)
		for s: float in [-1.0, 1.0]:
			if fine:     # boards along the path
				var x := LANE * s
				block("plain", x - 0.12, x + 0.12, BED, TOP + 0.15, Z[k - 1], Z[k], LOG, LOG.lightened(0.1))
	step = 2
	var r := half(0) - 0.6
	var l := -r
	plants(CORN, l, -1.4, Z[1] + 0.4, Z[2] - 0.6, BED, 3.0, 3 if fine else 1, 3 if fine else 1, 0.15)
	_beds(BERRIES, 1.5, r)
	step = 3
	r = half(2.6) - 0.6
	l = -r
	for i in (5 if fine else 3):
		for z: float in ([1.85, 3.3] if fine else [2.55]):
			cabbage(Vector3(lerpf(l + 0.5, -2.0, i / (4.0 if fine else 2.0)), BED, z), 0.62 if fine else 0.75)
	plants(ROOTS, 1.5, r, Z[2] + 0.4, Z[3] - 0.6, BED, 1.5, 2 if fine else 1, 3 if fine else 1, 0.16)
	step = 4
	r = half(6.4) - 0.7
	l = -r
	plants(ROOTS, l, -1.4, Z[3] + 0.4, Z[4] - 0.6, BED, 1.5, 2 if fine else 1, 3 if fine else 1, 0.16)
	for i in (5 if fine else 3):
		for z: float in ([5.3, 6.8] if fine else [6.0]):
			cabbage(Vector3(lerpf(2.0, r - 0.5, i / (4.0 if fine else 2.0)), BED, z), 0.62 if fine else 0.75)
	fences(RAILS, BED, 1.6, true)
	step = 1
	_cottage(fine)
	_coop(fine)
	_well(fine)
	if not fine:
		return
	step = 3
	var at := Vector3(-1.5, BED, 2.6)     # scarecrow
	pole(at, at + Vector3(0, 2.0, 0), 0.08, 0.08, 3, LOG_D)
	pole(at + Vector3(0, 0.9, 0), at + Vector3(0, 2.1, 0), 0.42, 0.26, 4, Color("c79a56"))
	pole(at + Vector3(-1.0, 1.85, 0), at + Vector3(1.0, 1.85, 0), 0.13, 0.13, 3, Color("b98a4a"))
	pole(at + Vector3(0, 2.1, 0), at + Vector3(0, 2.6, 0), 0.24, 0.26, 4, Color("e0c28a"))
	pole(at + Vector3(0, 2.55, 0), at + Vector3(0, 3.0, 0), 0.55, 0.1, 5, Color("a87838"))


func _beds(cell: Rect2, x0: float, x1: float) -> void:
	for z: float in ([Z[int(step) - 1] + 1.0, Z[int(step)] - 1.15] if lod == 0 else [(Z[int(step) - 1] + Z[int(step)]) / 2]):
		hedge(cell, x0, x1, z, BED, 1.25, 0.55 if lod == 0 else 0.8)


func _cottage(fine: bool) -> void:
	var x0 := -6.4
	var x1 := -0.7
	var z0 := -7.3
	var z1 := -3.7
	var w := room(x0, x1, z0, z1)
	for i in 4:
		plain_wall("stone", w[i], 0.0, 1.3, Color(0.78, 0.76, 0.74))
		on_wall(TIMBER_WINDOW, w[i], 0, w[i].len, 1.3, 4.0, 0.0, "solid")
	decal("decals", DOOR, w[0], 1.0, 2.5, BED, 3.6, 0.08)
	gables(x0, x1, z0, z1, 4.0, 7.0, true)
	gable_roof(x0, x1, z0, z1, 4.0, 7.0, true, true, 0.65)
	chimney(-1.9, -6.3, 4.5, 8.0)
	if not fine:
		return
	pole(Vector3(x0 - 0.7, 7.05, -5.5), Vector3(x1 + 0.7, 7.05, -5.5), 0.17, 0.17, 4, LOG, true)
	for x: float in [-6.2, -4.6, -3.0]:
		for s: float in [-1.0, 1.0]:
			pole(Vector3(x + 0.1 * s, 7.6, -5.5 - 0.35 * s), Vector3(x + 0.1 * s, 6.2, -5.5 + 0.75 * s), 0.09, 0.09, 3, LOG_D)
	barrel(Vector3(-6.95, BED, -3.4), 0.42, 1.1)
	# Behind the house: a back door, firewood under the eaves, ivy
	decal("decals", DOOR, w[2], 1.2, 2.7, BED, 3.5, 0.08)
	for i in 5:
		pole(Vector3(-5.6 + 0.42 * (i % 3) + 0.21 * (i / 3), BED + 0.2 + 0.36 * (i / 3), -7.75), Vector3(-5.6 + 0.42 * (i % 3) + 0.21 * (i / 3), BED + 0.2 + 0.36 * (i / 3), -7.35), 0.2, 0.2, 5, LOG.lightened(0.15), true)
	ivy(w[2], w[2].len - 0.9, 0.7, 3.9, 0.42, 5)
	crate(-1.7, -3.15, BED, 0.45)
	crate(-2.7, -3.2, BED, 0.38)


func _coop(fine: bool) -> void:
	var w := room(1.3, 3.5, -7.0, -5.2)
	for i in 4:
		plain_wall("wood", w[i], 1.2, 2.7, Color(1.25, 1.2, 1.1))
	poly("", "plain", [P(w[0], 0.7, 1.35, 0.03), P(w[0], 1.5, 1.35, 0.03), P(w[0], 1.5, 2.4, 0.03), P(w[0], 0.7, 2.4, 0.03)], Vector3(0, 0, 1), DARK)
	for x: float in [1.4, 3.4]:
		pole(Vector3(x, 0.3, -5.3), Vector3(x, 1.2, -5.3), 0.12, 0.12, 3, LOG_D)
	for s: float in [-1.0, 1.0]:
		poly("", "wood", [Vector3(2.4 + 1.5 * s, 2.5, -4.9), Vector3(2.4 + 1.5 * s, 2.5, -7.3), Vector3(2.4, 3.9, -7.3), Vector3(2.4, 3.9, -4.9)], Vector3(s, 1, 0), Color.WHITE)
		poly("", "wood", [Vector3(1.3, 2.7, -6.1 + 0.9 * s), Vector3(3.5, 2.7, -6.1 + 0.9 * s), Vector3(2.4, 3.8, -6.1 + 0.9 * s)], Vector3(0, 0, s), Color(1.25, 1.2, 1.1))
	if not fine:
		return
	poly("", "wood", [Vector3(2.05, BED, -4.0), Vector3(2.75, BED, -4.0), Vector3(2.75, 1.35, -5.2), Vector3(2.05, 1.35, -5.2)], Vector3(0, 1, 1), Color.WHITE)
	for c: Array in [[3.5, -3.7, 1.0], [1.5, -3.4, -1.0]]:     # hens
		var at := Vector3(c[0], BED + 0.15, c[1])
		var s: float = c[2]
		pole(at + Vector3(-0.32 * s, 0.3, 0), at + Vector3(0.22 * s, 0.22, 0), 0.12, 0.26, 4, Color("f3eee2"), true)
		pole(at + Vector3(0.16 * s, 0.25, 0), at + Vector3(0.3 * s, 0.68, 0), 0.15, 0.1, 3, Color("f3eee2"))
		pole(at + Vector3(0.28 * s, 0.62, 0), at + Vector3(0.3 * s, 0.86, 0), 0.1, 0.0, 3, Color("cf3d30"))


func _well(fine: bool) -> void:
	var at := Vector3(5.6, 0, -4.9)
	var n := 6 if fine else 4
	pole(at + Vector3(0, 0.3, 0), at + Vector3(0, 1.75, 0), 1.15, 1.1, n, ROCK)
	poly("", "water", range(n).map(func(i): return at + Vector3(0, 1.62, 0) + Vector3(cos(TAU * (i + 0.5) / n), 0, sin(TAU * (i + 0.5) / n)) * 0.85), Vector3.UP, Color.WHITE)
	if fine:
		for i in n:
			var p := Vector3(cos(TAU * (i + 0.5) / n), 0, sin(TAU * (i + 0.5) / n))
			var q := Vector3(cos(TAU * (i + 1.5) / n), 0, sin(TAU * (i + 1.5) / n))
			var up := at + Vector3(0, 1.75, 0)
			poly("", "plain", [up + p * 1.12, up + q * 1.12, up + q * 0.8, up + p * 0.8], Vector3.UP, ROCK.lightened(0.25))
	for s: float in [-1.0, 1.0]:
		pole(at + Vector3(1.0 * s, 0.3, 0), at + Vector3(1.0 * s, 3.9, 0), 0.14, 0.14, 3, LOG)
		poly("", "wood", [Vector3(at.x - 1.4, 3.5, at.z + 1.15 * s), Vector3(at.x + 1.4, 3.5, at.z + 1.15 * s), Vector3(at.x + 1.4, 4.5, at.z), Vector3(at.x - 1.4, 4.5, at.z)], Vector3(0, 1, s), Color.WHITE)


func _far() -> void:
	skirts("plain", TOP, Color("86603f"))
	step = 1
	field("plain", TOP, Color("a5835a"))
	for k in [1, 2, 3]:
		bank(k, TOP, "plain", Color("86603f"), LOG, 0.4)
	var tint := [[Color("8fa23c"), Color("4f7f38")], [Color("8dbb74"), Color("5e8f3c")], [Color("5e8f3c"), Color("8dbb74")]]
	for k in [2, 3, 4]:
		step = k
		field("plain", BED, Color("7d583a"))
		for i in 2:
			var x0 := -half(0) + 0.8 if i == 0 else 1.5
			var h := 2.4 if k == 2 and i == 0 else 0.9
			block("plain", x0, x0 + half(0) - 2.4, BED, BED + h, Z[k - 1] + 0.7, Z[k] - 0.9, tint[k - 2][i].darkened(0.15), tint[k - 2][i])
	step = 1
	block("plain", -6.4, -0.7, BED, 4.0, -7.3, -3.7, Color("c4ad88"), LOG_D)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-7.0, 3.4, -5.5 + 2.45 * s), Vector3(-0.1, 3.4, -5.5 + 2.45 * s), Vector3(-0.1, 7.1, -5.5), Vector3(-7.0, 7.1, -5.5)], Vector3(0, 1, s), STRAW.darkened(0.08))
		poly("", "plain", [Vector3(-3.55 + 2.85 * s, 4.0, -7.3), Vector3(-3.55 + 2.85 * s, 4.0, -3.7), Vector3(-3.55 + 2.85 * s, 7.0, -5.5)], Vector3(s, 0, 0), Color("b59c78"))
	block("plain", 1.2, 3.6, BED, 3.4, -7.0, -5.2, LOG, LOG_D)
	block("plain", 5.0, 6.8, BED, 3.9, -6.0, -4.4, ROCK, LOG_D)
