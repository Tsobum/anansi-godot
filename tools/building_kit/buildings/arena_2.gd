extends ArenaParts
## Grand Arena: brick on a stone foot, a timber gallery on top, benches all around, three roofed boxes and a gate with towers.

const R := 12.6          # outer wall
const RI := 7.8          # wall of the ring
const BR := 3.7          # height of the brick
const T := 6.2           # top of the gallery
const PIT := 2.5
const GATE_ := [[78.0, 102.0]]


func layout() -> void:
	var n: int = [32, 24, 12][lod]
	var fine := lod == 0
	# Ground follows the wall
	ledge(R - 0.4, R + 1.3, 0.06, 2.0, 16 if fine else 10, Color("a39a70"))
	sand(RI, 0.1, 16 if fine else 10, 1.0)
	# Outside
	band(WORN_BRICK, R, 0.0, R, BR, n, 2, false, true, GATE_)
	band(PODIUM, R, DEEP, R, 0.02, 16 if fine else 10, 2, false, true, [], Color(0.8, 0.78, 0.76))
	band(GALLERY, R + 0.15, BR, R + 0.15, T, n, 1 if lod < 2 else 1, false, false, GATE_, Color.WHITE, lod < 2)
	ledge(R - 0.15, R + 0.4, T + 0.04, 0.22, n, TIMBER, GATE_)
	if lod < 2:
		ledge(R, R + 0.35, BR + 0.05, 0.3, n, TIMBER, GATE_)
	# Benches: in two slopes with a walk between, open where the boxes and the gate are
	var gaps := [[-10.0, 10.0], [80.0, 100.0], [170.0, 190.0], [260.0, 280.0]]
	var m: int = [36, 18, 12][lod]
	band(BENCHES, RI + 0.6, PIT + 0.1, R - 0.6, BR + 1.2, m, 3 if fine else 1, true, true, gaps, Color(1.05, 1.0, 0.95))
	if lod < 2:
		ledge(R - 0.65, R, BR + 1.22, 0.0, m, TIMBER.lightened(0.1), GATE_)
	ledge(RI - 0.05, RI + 0.65, PIT + 0.1, 0.0, n, TIMBER.lightened(0.15))
	band(WORN_BRICK, RI, 0.0, RI, PIT + 0.1, n, 2, true, true, [], Color(1.0, 0.98, 0.95))
	if lod == 2:
		_gate(false)
		for deg: float in [0.0, 180.0, 270.0]:
			_box(deg, false)
		return
	# Rail and posts around the pit
	for i in 16 if fine else 12:
		var a := 360.0 * i / (16 if fine else 12)
		var z := 360.0 * (i + 1) / (16 if fine else 12)
		var u := polar(O, RI + 0.02, a, PIT + 0.1)
		var v := polar(O, RI + 0.02, z, PIT + 0.1)
		var up := Vector3(0, 0.95, 0)
		pic(part_of(RAILING, 0.0, 0.75), [u, v, v + up, u + up], -polar(O, 1.0, (a + z) / 2.0), true)
		if fine:
			pole(polar(O, RI - 0.05, a, 0.1), polar(O, RI - 0.05, a, PIT + 1.25), 0.17, 0.17, 4, TIMBER, true)
	# Buttresses outside
	for i in 12:
		var a := 30.0 * i + 15.0
		if inside(a, 70.0, 110.0):
			continue
		var c := polar(O, R - 0.02, a)
		var s := polar(O, 1.0, a + 90.0)
		var f := frame(Vector2(c.x - s.x, c.z - s.z), Vector2(c.x + s.x, c.z + s.z), O)
		buttress(f, 1.0, 0.36, BR - 0.2, 0.75, 0.35)
	_gate(fine)
	for deg: float in [0.0, 180.0, 270.0]:
		_box(deg, fine)
	# Grilles in the wall of the pit, under the boxes and between them
	for a: float in [45.0, 135.0, 225.0, 315.0]:
		_pit_gate(a)
	_ring(fine)
	# Flags, plain
	var cells := [RED_FLAG, YELLOW_FLAG, RED_FLAG, BLUE_FLAG]
	for i in 6:
		pennant(polar(O, R, [38.0, 140.0, 160.0, 215.0, 235.0, 322.0][i], T), 1.9, cells[i % 4], 1.6)
	for q: Array in [[SWORDS, 118.0], [POLEARMS, 330.0], [POLEARMS, 205.0]]:
		stand(q[0], q[1], R + 0.5, 0.05, 2.0, 1.6, "hall", 0.35)
	for q: Array in [[205.0, POLEARMS], [30.0, SWORDS]]:
		stand(q[1], q[0], RI - 0.7, 0.1, 2.0, 1.6, "hall", 0.4)
	for q: Array in [[240.0, HORNED], [248.0, STEEL_SHIELD], [296.0, HORNED], [150.0, STEEL_SHIELD]]:
		stand(q[1], q[0], RI - 0.35, 0.15, 1.1, 1.1, "hall", 0.2, false)
	if not fine:
		return
	barrel(polar(O, R + 0.75, 52, 0.0), 0.5, 1.2)
	barrel(polar(O, R + 0.75, 56.5, 0.0), 0.42, 1.0)
	barrel(polar(O, R + 0.7, 246, 0.0), 0.48, 1.15)
	for q: Array in [[4.9, 95.0], [5.4, 160.0], [5.2, 260.0], [4.7, 350.0], [6.2, 65.0]]:     # worn slabs in the sand
		var c := polar(O, q[0], q[1])
		poly("", "paving", [c + Vector3(-0.7, 0.13, -0.5), c + Vector3(0.6, 0.13, -0.6), c + Vector3(0.8, 0.13, 0.5), c + Vector3(-0.5, 0.13, 0.6)], Vector3.UP, Color(0.84, 0.81, 0.77))


## Straight pieces that stand across the ring are built facing the front and turned into place.
func turned(deg: float, build: Callable) -> void:
	var from := tris.size()
	build.call()
	var b_ := Basis(Vector3.UP, deg_to_rad(90.0 - deg))
	for i in range(from, tris.size()):
		tris[i].p = tris[i].p.map(func(v: Vector3) -> Vector3: return b_ * v)
		tris[i].n = b_ * tris[i].n


func _gate(fine: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var x := 2.75 * s
		block("brick", x - 0.75, x + 0.75, 1.2, 5.0, 11.4, 13.4, Color(0.96, 0.90, 0.86), CHALK)
		block("stone", x - 0.88, x + 0.88, DEEP, 1.2, 11.3, 13.55, Color(0.84, 0.81, 0.77), CHALK)
		block("plain", x - 0.62, x + 0.62, 5.0, 7.3, 11.6, 13.2, TIMBER, TIMBER.lightened(0.1))
		block("plain", x - 0.88, x + 0.88, 7.3, 7.7, 11.35, 13.45, TIMBER.lightened(0.08), TIMBER.lightened(0.22))
		if lod < 2:
			block("plain", x - 0.85, x + 0.85, 4.7, 5.1, 11.35, 13.5, CHALK, CHALK.lightened(0.15))
		if fine:
			torch(frame(Vector2(x - 0.75, 13.4), Vector2(x + 0.75, 13.4), O), 0.75, 3.3)
	for z: Array in [[13.0, 1.0], [11.8, -1.0]]:
		var f := frame(Vector2(-2.0, z[0]), Vector2(2.0, z[0]), Vector2(0, 0 if z[1] > 0 else 30))
		wall("brick", f, DEEP, 4.6, Color(0.96, 0.90, 0.86))
		hall(GATE, f, 0.3, 3.7, 0.0, 3.7, 0.08)
	block("plain", -2.1, 2.1, 4.5, 4.9, 11.7, 13.1, TIMBER, TIMBER.lightened(0.12))
	block("plain", -2.1, 2.1, 6.7, 7.1, 11.9, 12.9, TIMBER, TIMBER.lightened(0.12))
	if lod == 2:
		return
	for s: float in [-1.0, 1.0]:     # truss
		pole(Vector3(1.9 * s, 4.9, 12.4), Vector3(0, 6.7, 12.4), 0.16, 0.16, 4 if fine else 3, TIMBER.darkened(0.08))
		if fine:
			pole(Vector3(1.1 * s, 4.9, 12.4), Vector3(1.9 * s, 6.5, 12.4), 0.13, 0.13, 4, TIMBER.darkened(0.12))
	pole(Vector3(0, 4.9, 12.4), Vector3(0, 6.7, 12.4), 0.16, 0.16, 4 if fine else 3, TIMBER)
	poly("", "wood", [Vector3(-2.0, 0.12, 11.8), Vector3(2.0, 0.12, 11.8), Vector3(1.8, 0.12, RI), Vector3(-1.8, 0.12, RI)], Vector3.UP, Color(0.7, 0.62, 0.55))


## Roofed box over the benches, on posts, with a drape towards the ring. The right one has a door and steps outside.
func _box(deg: float, fine: bool) -> void:
	turned(deg, func() -> void:
		var z0 := 8.3
		var z1 := 13.6
		var f0 := 4.1
		var roof_ := 8.1
		block("wood", -2.1, 2.1, f0 - 0.4, f0, z0, z1, TIMBER, Color(1.12, 1.05, 0.98), "wood")
		var c := [Vector3(-2.5, roof_ - 0.35, z0 - 0.4), Vector3(2.5, roof_ - 0.35, z0 - 0.4), Vector3(2.5, roof_ + 0.25, z1 + 0.4), Vector3(-2.5, roof_ + 0.25, z1 + 0.4)]
		face("wood", [c[1], c[2], c[3], c[0]], Vector3.UP, Color(1.15, 1.06, 0.95))
		var d := Vector3(0, -0.28, 0)
		poly("", "plain", c.map(func(v: Vector3) -> Vector3: return v + d), Vector3.DOWN, LOG_D)
		for i in 4:
			var p: Vector3 = c[i]
			var q: Vector3 = c[(i + 1) % 4]
			poly("", "plain", [p, q, q + d, p + d], (p + q) / 2.0 - Vector3(0, roof_, (z0 + z1) / 2.0), TIMBER.darkened(0.1))
		for x: float in [-2.0, 2.0]:
			for z: float in [z0 + 0.1, z1 - 0.1]:
				pole(Vector3(x, DEEP * 0.5 if z > 10.0 else 0.1, z), Vector3(x, roof_ - 0.1, z), 0.19, 0.19, 4 if fine else 3, TIMBER)
		if lod == 2:
			return
		var g := room(-2.0, 2.0, z0 + 0.1, z1 - 0.1)
		for i in 4:
			on_wall(part_of(RAILING, 0.0, 0.75 if i % 2 == 0 else 1.0), g[i], 0, g[i].len, f0, f0 + 1.0, 0.0, "extras", true)
		var fr: Dictionary = g[2]     # towards the ring
		wall("stone", fr, PIT, f0 - 0.3, Color(0.86, 0.83, 0.78))
		a_(DRAPE, [P(fr, 1.1, f0 - 1.5, 0.1), P(fr, 2.7, f0 - 1.5, 0.1), P(fr, 2.7, f0 + 0.6, 0.1), P(fr, 1.1, f0 + 0.6, 0.1)], fr.n, false)
		if fine:     # red chair
			block("plain", -0.45, 0.45, f0, f0 + 0.55, 10.4, 11.2, Color("7c4a30"), Color("b23c38"))
			block("plain", -0.45, 0.45, f0 + 0.5, f0 + 1.5, 11.05, 11.25, Color("b23c38"), Color("7c4a30"))
		pennant(Vector3(-1.9, roof_, z1), 2.0, RED_FLAG if deg != 0.0 else YELLOW_FLAG, 1.9)
		if deg != 180.0:
			pennant(Vector3(1.9, roof_, z1), 2.0, BLUE_FLAG if deg == 270.0 else RED_FLAG, 1.9)
		# Under it a dark doorway with steps down
		var o := frame(Vector2(-1.3, R + 0.06), Vector2(1.3, R + 0.06), O)
		poly("", "plain", [P(o, 0.2, 1.0, 0), P(o, 2.4, 1.0, 0), P(o, 2.4, 3.5, 0), P(o, 0.2, 3.5, 0)], o.n, DARK)
		for x: Array in [[0.0, 0.25], [2.35, 2.6]]:
			poly("", "plain", [P(o, x[0], 0.9, 0.05), P(o, x[1], 0.9, 0.05), P(o, x[1], 3.65, 0.05), P(o, x[0], 3.65, 0.05)], o.n, CHALK)
		for i in 3 if fine else 1:
			var y := 1.0 - 0.33 * i if fine else 0.7
			block("plain", -1.2, 1.2, DEEP * 0.3, y, R, R + 0.75 * (i + 1) if fine else R + 1.5, TIMBER.darkened(0.05), TIMBER.lightened(0.2)))


func _pit_gate(a: float) -> void:
	var c := polar(O, RI - 0.12, a, 0.1)
	var s := polar(O, 1.0, a + 90.0)
	hall_grille([c - s, c + s, c + s + Vector3(0, 2.3, 0), c - s + Vector3(0, 2.3, 0)], -polar(O, 1.0, a))


func hall_grille(p: Array, out: Vector3) -> void:
	pic(GRILLE, p, out, false, "hall")


## Ropes on four posts, two hurdles and a post to strike.
func _ring(fine: bool) -> void:
	for i in 4:
		var p := polar(O, 3.4, 45.0 + 90.0 * i, 0.1)
		var q := polar(O, 3.4, 135.0 + 90.0 * i, 0.1)
		pole(p, p + Vector3(0, 1.5, 0), 0.2, 0.2, 4 if fine else 3, TIMBER, true)
		a_(RING_ROPES, [p + Vector3(0, 0.25, 0), q + Vector3(0, 0.25, 0), q + Vector3(0, 1.4, 0), p + Vector3(0, 1.4, 0)], (p + q) / 2.0, false, true)
	for q: Array in [[5.4, 15.0], [5.4, 75.0]]:
		var c := polar(O, q[0], q[1], 0.1)
		var s := Vector3(0.9, 0, -0.9 if q[1] < 45 else 0.9) if q[1] > 45 else Vector3(0.0, 0, 1.2)
		for k: float in [1.0, -1.0]:
			poly("", "wood", [c - s + Vector3(0, 0.3, 0), c + s + Vector3(0, 0.3, 0), c + s + Vector3(0, 1.2, 0), c - s + Vector3(0, 1.2, 0)], s.cross(Vector3.UP) * k, Color.WHITE)
		if fine:
			for k: float in [1.0, -1.0]:
				pole(c + s * k, c + s * k + Vector3(0, 1.4, 0), 0.12, 0.12, 4, TIMBER, true)
	if fine:
		var p := polar(O, 5.6, 122, 0.1)
		pole(p, p + Vector3(0, 1.7, 0), 0.22, 0.2, 6, STRAW, true)
