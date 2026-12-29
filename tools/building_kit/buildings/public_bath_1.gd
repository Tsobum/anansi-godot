extends HallParts
## Steam Bath: a small temple in front of a curved garden wall, steps between two lion fountains, and a long pool with a round end.

const T := 1.5            # the terrace
const DECK := 0.55        # the paths beside the pool
const WATER := 0.22
const APSE := Vector2(0, -1.3)
const RO := 6.35          # the curved wall, outside and inside
const RI := 5.85
const WALL := 4.5
const A0 := 172.0         # it runs round the back, from left to right
const A1 := 368.0
const PX := 2.7           # half the pool
const PZ := 5.0           # where its round end begins
const AMBER := Color(1.18, 1.05, 0.72)
const BRONZE_L := Color("9c7440")


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	_ground(fine)
	_garden_wall(fine)
	_pool(fine)
	_temple(fine)
	_sides(fine)


func _ground(fine: bool) -> void:
	var n := 14 if fine else 8
	# Terrace inside the wall
	flat_ring(APSE, 0.0, RI + 0.1, T, A0, A1, n, Color(1.0, 0.95, 0.88), "paving")
	var mouth := [polar(APSE, RI + 0.1, A0, T), Vector3(-5.8, T, 0.4), Vector3(5.8, T, 0.4), polar(APSE, RI + 0.1, A1, T)]
	poly("", "paving", mouth, Vector3.UP, Color(1.0, 0.95, 0.88))
	poly("", "paving", [v3(APSE, T), mouth[0], mouth[3]], Vector3.UP, Color(1.0, 0.95, 0.88))
	for s: float in [-1.0, 1.0]:     # its front, beside the pool, with a few steps down to the path
		face("stone", [Vector3(5.8 * s, DEEP, 0.4), Vector3(1.75 * s, DEEP, 0.4), Vector3(1.75 * s, T, 0.4), Vector3(5.8 * s, T, 0.4)], Vector3.BACK, Color(0.98, 0.95, 0.90))
		for i in 3 if fine else 1:
			var y := lerpf(T, DECK, (i + 1) / 4.0) if fine else T - 0.35
			var z := 0.4 + 0.42 * (i + 1) if fine else 1.3
			poly("", "plain", [Vector3(3.3 * s, y, 0.4), Vector3(5.2 * s, y, 0.4), Vector3(5.2 * s, y, z), Vector3(3.3 * s, y, z)], Vector3.UP, IVORY_L)
			poly("", "plain", [Vector3(3.3 * s, DECK, z), Vector3(5.2 * s, DECK, z), Vector3(5.2 * s, y, z), Vector3(3.3 * s, y, z)], Vector3.BACK, IVORY)
			for x: float in [3.3, 5.2]:
				poly("", "plain", [Vector3(x * s, DECK, 0.4), Vector3(x * s, DECK, z), Vector3(x * s, y, z), Vector3(x * s, y, 0.4)], Vector3(s if x > 4.0 else -s, 0, 0), IVORY)
	# Paths with a meander, ending in terracotta slabs; the lawn at their sides has a winding edge
	for s: float in [-1.0, 1.0]:
		var x0 := (PX + 0.35) * s
		var x1 := (PX + 2.45) * s
		for i in 3:
			var z0 := 0.4 + i * 1.75
			var p := [Vector3(minf(x0, x1), DECK, z0 + 1.75), Vector3(maxf(x0, x1), DECK, z0 + 1.75), Vector3(maxf(x0, x1), DECK, z0), Vector3(minf(x0, x1), DECK, z0)]
			pic(MEANDER, p, Vector3.UP, false, "villasolid")
		var end := PackedVector2Array([Vector2(x0, 5.65), Vector2(x1, 5.65), Vector2(x1 + 0.45 * s, 6.5), Vector2(x1 - 0.5 * s, 7.3), Vector2(x0 - 0.55 * s, 7.1)])
		prism("", "paving", "", end, DEEP, DECK, Color(1.10, 0.86, 0.66), TERRA)
		var lawn := PackedVector2Array([Vector2(x1, 0.4), Vector2(6.2 * s, 0.2), Vector2(7.3 * s, 1.2), Vector2(7.5 * s, 3.0), Vector2(7.0 * s, 4.9), Vector2(x1 + 0.45 * s, 6.5), Vector2(x1, 5.65)])
		yard(lawn, DECK - 0.08, "plain", Color("83914f"), Color("8c7a58"))
		for i in 3:
			var a := [end[2], end[3], end[4], end[0]]
			poly("", "plain", [v3(a[i], DEEP), v3(a[i + 1], DEEP), v3(a[i + 1], DECK), v3(a[i], DECK)], Vector3(a[i].x + a[i + 1].x, 0, a[i].y + a[i + 1].y - 9.0), TERRA.lightened(0.15) if i % 2 == 0 else IVORY)


func _garden_wall(fine: bool) -> void:
	var n := 12 if fine else 7
	for i in n:
		var a := lerpf(A0, A1, float(i) / n)
		var z := lerpf(A0, A1, float(i + 1) / n)
		var m := polar(Vector2.ZERO, 1.0, (a + z) / 2.0)
		pic(NICHE, [polar(APSE, RI, a, T), polar(APSE, RI, z, T), polar(APSE, RI, z, WALL), polar(APSE, RI, a, WALL)], -m, false, "villasolid")
		pic(NICHE, [polar(APSE, RO, z, 0.75), polar(APSE, RO, a, 0.75), polar(APSE, RO, a, WALL), polar(APSE, RO, z, WALL)], m, false, "villasolid")
		face("stone", [polar(APSE, RO + 0.12, z, DEEP), polar(APSE, RO + 0.12, a, DEEP), polar(APSE, RO + 0.12, a, 0.8), polar(APSE, RO + 0.12, z, 0.8)], m, Color(0.90, 0.87, 0.82))
	flat_ring(APSE, RI - 0.12, RO + 0.14, WALL + 0.24, A0, A1, n, IVORY_L)
	curve(APSE, RO + 0.14, WALL - 0.02, WALL + 0.24, A0, A1, n, IVORY)
	if fine:
		curve(APSE, RI - 0.12, WALL - 0.02, WALL + 0.24, A0, A1, n, IVORY, Rect2(), 1, true)
	# End pillars with flower urns
	for s: float in [-1.0, 1.0]:
		var c := polar(APSE, 6.1, A0 if s < 0 else A1)
		var r := 0.62
		block("plain", c.x - r - 0.08, c.x + r + 0.08, DEEP, 1.6, c.z - r - 0.08, c.z + r + 0.08, Color("3f7488"), Color("5b93a3"))
		block("plain", c.x - r, c.x + r, 1.6, WALL + 0.35, c.z - r, c.z + r, IVORY_L, IVORY_L)
		for f in room(c.x - r, c.x + r, c.z - r, c.z + r):
			b(part_of(FRIEZE, 0, 0.25), [P(f, 0, WALL - 0.55, 0.03), P(f, r * 2, WALL - 0.55, 0.03), P(f, r * 2, WALL, 0.03), P(f, 0, WALL, 0.03)], f.n, false, true)
		block("plain", c.x - r - 0.15, c.x + r + 0.15, WALL + 0.3, WALL + 0.55, c.z - r - 0.15, c.z + r + 0.15, IVORY, IVORY_L)
		urn_of_flowers(Vector3(c.x, WALL + 0.5, c.z), 1.35)
	# Roses over the wall, inside and out
	for q: Array in [[205.0, 233.0], [236.0, 258.0], [318.0, 342.0], [342.0, 364.0]]:
		var a: float = q[0]
		var z: float = q[1]
		var out := polar(Vector2.ZERO, 1.0, (a + z) / 2.0)
		var mid := (a + z) / 2.0
		for k in 2:
			var u: float = [a, mid][k]
			var v: float = [mid, z][k]
			hall_pic(part_of(ROSES, k * 0.5, k * 0.5 + 0.5), [polar(APSE, RI - 0.2, u, 2.5), polar(APSE, RI - 0.2, v, 2.5), polar(APSE, RI - 0.2, v, WALL + 0.45), polar(APSE, RI - 0.2, u, WALL + 0.45)], -out)
			hall_pic(part_of(ROSES, 0.5 - k * 0.5, 1.0 - k * 0.5), [polar(APSE, RO + 0.24, v, 2.3), polar(APSE, RO + 0.24, u, 2.3), polar(APSE, RO + 0.24, u, WALL + 0.45), polar(APSE, RO + 0.24, v, WALL + 0.45)], out)


func hall_pic(cell: Rect2, p: Array, out: Vector3) -> void:
	pic(cell, p, out, false, "hall")


func urn_of_flowers(at: Vector3, k: float) -> void:
	pole(at, at + Vector3(0, 0.22, 0) * k, 0.16 * k, 0.1 * k, 5 if lod == 0 else 3, IVORY_L)
	pole(at + Vector3(0, 0.2, 0) * k, at + Vector3(0, 0.55, 0) * k, 0.14 * k, 0.36 * k, 6 if lod == 0 else 4, IVORY_L)
	bush(at + Vector3(0, 0.78, 0) * k, 0.42 * k, 4)


func _pool(fine: bool) -> void:
	var n := 8 if fine else 5
	# Water: the long basin and its round end with the mosaic
	poly("", "water", [Vector3(-PX, WATER, PZ), Vector3(PX, WATER, PZ), Vector3(PX, WATER, 0.4), Vector3(-PX, WATER, 0.4)], Vector3.UP, Color(1.0, 1.02, 1.04))
	var bow := arc_points(Vector2(0, PZ), PX, 0, 180, n)
	for i in n:
		poly("", "water", [Vector3(0, WATER, PZ), v3(bow[i], WATER), v3(bow[i + 1], WATER)], Vector3.UP, Color(1.0, 1.02, 1.04))
	var m := Vector2(ROUND_MOSAIC.get_center())
	var ring := range(10).map(func(i: int) -> float: return TAU * i / 10.0)
	poly("", "villasolid", ring.map(func(a: float) -> Vector3: return Vector3(cos(a) * 1.75, WATER + 0.03, 5.35 + sin(a) * 1.75)), Vector3.UP, Color(0.94, 1.0, 1.02), ring.map(func(a: float) -> Vector2: return (m + Vector2(cos(a), sin(a)) * 62.0) / 512.0))
	# Key pattern along the inner sides, and on the floor beside them
	for s: float in [-1.0, 1.0]:
		pic(KEYS, [Vector3(PX * s, -0.1, PZ if s < 0 else 0.4), Vector3(PX * s, -0.1, 0.4 if s < 0 else PZ), Vector3(PX * s, DECK, 0.4 if s < 0 else PZ), Vector3(PX * s, DECK, PZ if s < 0 else 0.4)], Vector3(-s, 0, 0), false, "villasolid")
		pic(KEYS, [Vector3((PX - 0.75) * s, WATER + 0.02, 0.4), Vector3((PX - 0.75) * s, WATER + 0.02, PZ), Vector3((PX - 0.1) * s, WATER + 0.02, PZ), Vector3((PX - 0.1) * s, WATER + 0.02, 0.4)], Vector3.UP, false, "villasolid", Color(0.80, 0.98, 1.0))
		poly("", "plain", [Vector3(PX * s, DECK + 0.03, 0.4), Vector3((PX + 0.4) * s, DECK + 0.03, 0.4), Vector3((PX + 0.4) * s, DECK + 0.03, PZ + 0.6), Vector3(PX * s, DECK + 0.03, PZ)], Vector3.UP, IVORY_L)
	# Round rim: slabs of terracotta and marble in turn, three quarters of a step high
	for i in n:
		var a := 180.0 * i / n
		var z := 180.0 * (i + 1) / n
		var c := Vector2(0, PZ)
		var col := Color("cf8d5c") if i % 2 == 0 else IVORY_L
		var out := polar(Vector2.ZERO, 1.0, (a + z) / 2.0)
		poly("", "plain", [polar(c, PX, a, DECK), polar(c, PX, z, DECK), polar(c, 3.0, z, DECK), polar(c, 3.0, a, DECK)], Vector3.UP, col)
		poly("", "plain", [polar(c, 3.0, a, DEEP), polar(c, 3.0, z, DEEP), polar(c, 3.0, z, DECK), polar(c, 3.0, a, DECK)], out, col.darkened(0.12))
		poly("", "plain", [polar(c, PX, a, -0.1), polar(c, PX, z, -0.1), polar(c, PX, z, DECK), polar(c, PX, a, DECK)], -out, Color("86aeb0"))
	# Broad steps from the terrace into the water
	var steps := 5 if fine else 3
	for i in steps:
		var y := T - (T - WATER) * (i + 1) / (steps + 0.35)
		var z0 := 0.4 + 0.42 * i * 5.0 / steps
		var z1 := z0 + 0.42 * 5.0 / steps
		var h := (T - WATER) / (steps + 0.35)
		poly("", "plain", [Vector3(-1.45, y, z1), Vector3(1.45, y, z1), Vector3(1.45, y, z0), Vector3(-1.45, y, z0)], Vector3.UP, IVORY_L)
		poly("", "plain", [Vector3(-1.45, y, z0), Vector3(1.45, y, z0), Vector3(1.45, y + h, z0), Vector3(-1.45, y + h, z0)], Vector3.BACK, IVORY.darkened(0.06))
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(1.45 * s, WATER, z0), Vector3(1.45 * s, WATER, z1), Vector3(1.45 * s, y, z1), Vector3(1.45 * s, y, z0)], Vector3(s, 0, 0), IVORY)
	# Lion fountains on their blocks
	for s: float in [-1.0, 1.0]:
		var x := 2.15 * s
		block("plain", x - 0.68, x + 0.68, -0.2, T + 0.3, 0.2, 1.35, IVORY, IVORY_L)
		if fine:
			block("plain", x - 0.76, x + 0.76, T + 0.2, T + 0.42, 0.12, 1.43, IVORY, IVORY_L)
		var f := frame(Vector2(x - 0.68, 1.35), Vector2(x + 0.68, 1.35), Vector2(x, 0))
		decal("decals", LION, f, 0.24, 1.12, 0.85, 1.7, 0.06, Color(1.25, 1.22, 1.22))
		falls([Vector3(x, 1.12, 1.42), Vector3(x, 0.85, 1.72), Vector3(x, WATER, 1.85)], Vector3(0.14, 0, 0), Vector3.BACK)
		decal_flat(Vector3(x, WATER + 0.04, 1.95), 0.6)
		urn_of_flowers(Vector3(x, T + 0.4, 0.75), 1.0)


func decal_flat(at: Vector3, r: float) -> void:
	quad("decals2", RIPPLE, [at + Vector3(-r, 0, r), at + Vector3(r, 0, r), at + Vector3(r, 0, -r), at + Vector3(-r, 0, -r)], Vector3.UP)


func _temple(fine: bool) -> void:
	var x := 2.35
	var z0 := -4.7
	var z1 := -0.5
	var top := 6.0
	for cx: float in [-x, x]:
		for cz: float in [z0, z1]:
			var c := Vector3(cx, T, cz)
			block("plain", cx - 0.62, cx + 0.62, T - 0.02, T + 0.26, cz - 0.62, cz + 0.62, IVORY, IVORY_L)
			var n := 8 if fine else 4
			if fine:
				pole(c + Vector3(0, 0.25, 0), c + Vector3(0, 0.5, 0), 0.52, 0.42, n, IVORY_L)
			for i in n:
				var a := TAU * i / n
				var e := TAU * (i + 1) / n
				var p := Vector3(cos(a), 0, sin(a))
				var q := Vector3(cos(e), 0, sin(e))
				pic(part_of(FLUTES, 0.0, 0.25 if fine else 0.5), [c + p * 0.4 + Vector3(0, 0.3, 0), c + q * 0.4 + Vector3(0, 0.3, 0), c + q * 0.34 + Vector3(0, top - T - 0.6, 0), c + p * 0.34 + Vector3(0, top - T - 0.6, 0)], p + q, false, "villasolid")
			pole(c + Vector3(0, top - T - 0.65, 0), c + Vector3(0, top - T, 0), 0.34, 0.66, n if fine else 4, IVORY_L.darkened(0.04))
	# Beams with their frieze, ceiling, roof
	var w := room(-x - 0.5, x + 0.5, z0 - 0.5, z1 + 0.5)
	for f in w:
		pic(DENTILS, [P(f, 0, top, 0), P(f, f.len, top, 0), P(f, f.len, top + 0.95, 0), P(f, 0, top + 0.95, 0)], f.n, false, "villasolid")
	poly("", "plain", [Vector3(-x - 0.5, top, z1 + 0.5), Vector3(x + 0.5, top, z1 + 0.5), Vector3(x + 0.5, top, z0 - 0.5), Vector3(-x - 0.5, top, z0 - 0.5)], Vector3.DOWN, IVORY.darkened(0.25))
	var eave := top + 0.95
	var peak := eave + 2.15
	pitched(-x - 0.5, x + 0.5, z0 - 0.5, z1 + 0.5, eave, peak, false, "tiles", AMBER, 0.3, [-1.0, 1.0], IVORY)
	for i: int in [0, 2]:
		gable(PEDIMENT_2, "villasolid", w[i], eave - 0.02, peak - 0.05, 0.02)
	# Palmettes on the corners and the tips
	for z: float in [z0 - 0.72, z1 + 0.72]:
		for q: Array in [[-x - 0.72, eave - 0.2, 0.55], [0.0, peak, 0.8], [x + 0.72, eave - 0.2, 0.55]]:
			var a := Vector3(q[0], q[1], z)
			if fine:
				block("plain", a.x - 0.24, a.x + 0.24, a.y - 0.1, a.y + 0.2, a.z - 0.2, a.z + 0.2, IVORY, IVORY_L)
			pole(a + Vector3(0, 0.1, 0), a + Vector3(0, 0.1 + q[2] * 0.6, 0), 0.12, 0.27, 4, IVORY_L)
			pole(a + Vector3(0, 0.1 + q[2] * 0.6, 0), a + Vector3(0, 0.1 + q[2] * 1.15, 0), 0.27, 0.0, 4, IVORY_L)
	# Roses down two corners
	for q: Array in [[0, 0.0, 1.5], [1, 0.0, 2.1], [2, 4.2, 5.7], [3, 0.0, 1.9]]:
		hall(ROSES, w[q[0]], q[1], q[2], top - 1.5, eave + 0.15, 0.12)
	# The oven that heats the water, against the back wall
	var o := Vector3(1.05, T, -5.6)
	var f := frame(Vector2(o.x - 0.95, o.z + 0.75), Vector2(o.x + 0.95, o.z + 0.75), Vector2(o.x, -9))
	pole(o, o + Vector3(0, 1.5, 0), 1.1, 1.0, 8 if fine else 5, Color("7d6a60"))
	pole(o + Vector3(0, 1.5, 0), o + Vector3(0, 2.3, 0), 1.0, 0.4, 8 if fine else 5, Color("6f5e56"), true)
	pic(OVEN, [P(f, 0.2, T, 0.32), P(f, 1.7, T, 0.32), P(f, 1.6, T + 1.4, 0.26), P(f, 0.3, T + 1.4, 0.26)], f.n, false, "villasolid")
	pole(o + Vector3(0, 2.1, 0), o + Vector3(0, 3.6, -0.2), 0.3, 0.26, 4, Color("5c504a"), true)


func statue(at: Vector3, turn: float) -> void:
	block("plain", at.x - 0.62, at.x + 0.62, DEEP, at.y + 0.45, at.z - 0.62, at.z + 0.62, IVORY, IVORY_L)
	var o := at + Vector3(0, 0.45, 0)
	var n := 6 if lod == 0 else 4
	var m := Basis(Vector3.UP, deg_to_rad(turn))
	pole(o, o + Vector3(0, 1.45, 0), 0.4, 0.24, n, BRONZE_L)
	pole(o + Vector3(0, 1.45, 0), o + Vector3(0, 2.1, 0), 0.21, 0.29, n, BRONZE_L.lightened(0.08))
	pole(o + Vector3(0, 2.1, 0), o + Vector3(0, 2.28, 0), 0.27, 0.09, n, BRONZE_L.lightened(0.1))
	pole(o + Vector3(0, 2.25, 0), o + Vector3(0, 2.68, 0), 0.14, 0.15, n, BRONZE_L.lightened(0.12), true)
	if lod > 0:
		return
	pole(o + m * Vector3(0, 2.6, -0.12), o + m * Vector3(0, 2.68, -0.32), 0.1, 0.06, 4, BRONZE_L.darkened(0.15), true)
	for s: float in [-1.0, 1.0]:
		pole(o + m * Vector3(0.27 * s, 2.02, 0), o + m * Vector3(0.36 * s, 1.55, 0.12), 0.08, 0.07, 3, BRONZE_L)
		pole(o + m * Vector3(0.36 * s, 1.55, 0.12), o + m * Vector3(0.1 * s, 1.72, 0.42), 0.07, 0.05, 3, BRONZE_L)
	pole(o + m * Vector3(0, 1.62, 0.44), o + m * Vector3(0, 1.8, 0.44), 0.16, 0.24, 6, GOLD, true)


func _sides(fine: bool) -> void:
	for s: float in [-1.0, 1.0]:
		statue(Vector3((PX + 1.0) * s, DECK, 6.25), 0.0 if s < 0 else 160.0)
	# Left: an awning over two chairs, a wooden screen behind them
	var a := [Vector3(-5.15, 3.05, 5.0), Vector3(-5.15, 3.05, 1.5)]
	var c := [Vector3(-7.0, 3.55, 5.0), Vector3(-7.0, 3.55, 1.5)]
	for i in 2:
		pole(Vector3(c[i].x, DEEP * 0.5, c[i].z), c[i] + Vector3(0, 0.4, 0), 0.09, 0.08, 4 if fine else 3, SHED, true)
		pole(Vector3(a[i].x, DECK, a[i].z), a[i] + Vector3(0, 0.4, 0), 0.08, 0.07, 4 if fine else 3, SHED, true)
	var cloth := Color("e4c468")
	var rows := 3 if fine else 1
	for i in rows:
		var u := float(i) / rows
		var v := float(i + 1) / rows
		var sag := func(t: float) -> Vector3: return Vector3(0, -0.45 * sin(PI * t), 0)
		var p := [c[0].lerp(c[1], u) + sag.call(u), a[0].lerp(a[1], u) + sag.call(u), a[0].lerp(a[1], v) + sag.call(v), c[0].lerp(c[1], v) + sag.call(v)]
		poly("", "plain", p, Vector3.UP, cloth.lightened(0.08 * (i % 2)))
		poly("", "plain", p, Vector3.DOWN, cloth.darkened(0.22))
	screen(Vector2(-7.25, 1.3), Vector2(-7.3, 4.6))
	screen(Vector2(7.25, 1.3), Vector2(7.3, 4.6))
	# Right: a couch
	var o := Vector3(6.15, DECK, 3.4)
	block("plain", o.x - 0.6, o.x + 0.6, o.y + 0.28, o.y + 0.52, o.z - 0.9, o.z + 1.5, Color("7d3f5c"), Color("e8d08a"))
	poly("", "plain", [Vector3(o.x - 0.6, o.y + 0.52, o.z - 0.6), Vector3(o.x + 0.6, o.y + 0.52, o.z - 0.6), Vector3(o.x + 0.6, o.y + 1.25, o.z - 1.5), Vector3(o.x - 0.6, o.y + 1.25, o.z - 1.5)], Vector3(0, 1, 1), Color("e8d08a"))
	poly("", "plain", [Vector3(o.x - 0.6, o.y + 0.35, o.z - 0.9), Vector3(o.x + 0.6, o.y + 0.35, o.z - 0.9), Vector3(o.x + 0.6, o.y + 1.25, o.z - 1.5), Vector3(o.x - 0.6, o.y + 1.25, o.z - 1.5)], Vector3(0, 0, -1), Color("7d3f5c"))
	# Cypresses and bushes behind the wall
	cypress_tree(Vector3(-6.35, 0.0, -5.9), 5.6, 0.82)
	cypress_tree(Vector3(6.45, 0.0, -5.7), 6.2, 0.88)
	bush(Vector3(6.9, 0.25, -3.6), 0.8, 3)
	bush(Vector3(-6.95, 0.2, -3.9), 0.75, 3)
	if not fine:
		bush(Vector3(5.2, 0.2, -7.0), 0.75, 3)
		return
	bush(Vector3(5.2, 0.2, -7.0), 0.75, 3)
	bush(Vector3(-5.1, 0.2, -7.1), 0.7, 3)
	poly("", "plain", [Vector3(o.x - 0.35, o.y + 0.56, o.z + 0.9), Vector3(o.x + 0.4, o.y + 0.56, o.z + 0.75), Vector3(o.x + 0.25, o.y + 0.56, o.z + 0.2), Vector3(o.x - 0.45, o.y + 0.56, o.z + 0.35)], Vector3.UP, Color("c4504a"))
	for z: float in [2.3, 3.9]:     # chairs
		var k := Vector3(-6.2, DECK, z)
		block("plain", k.x - 0.38, k.x + 0.38, k.y + 0.32, k.y + 0.45, k.z - 0.38, k.z + 0.38, LOG_D, Color("b8476a"))
		poly("", "plain", [k + Vector3(-0.38, 0.45, -0.38), k + Vector3(-0.38, 0.45, 0.38), k + Vector3(-0.5, 1.1, 0.38), k + Vector3(-0.5, 1.1, -0.38)], Vector3.RIGHT, LOG)
	for q: Array in [[Vector3(-4.6, T, -0.6), 1.0], [Vector3(-1.2, T, -6.0), 1.15], [Vector3(-0.45, T, -5.9), 0.8], [Vector3(4.7, T, -1.2), 0.95], [Vector3(4.55, T, -0.4), 0.8], [Vector3(-6.6, DECK, 5.4), 0.8], [Vector3(5.6, DECK, 5.4), 0.55]]:
		amphora(q[0], q[1])
	# Bench and couch on the terrace
	block("plain", -4.9, -4.3, T + 0.4, T + 0.55, -3.0, -1.4, IVORY, IVORY_L)
	for z: float in [-2.75, -1.65]:
		block("plain", -4.8, -4.4, T, T + 0.4, z - 0.12, z + 0.12, IVORY, IVORY)
	block("plain", 0.2, 1.9, T + 0.35, T + 0.55, -3.4, -2.7, LOG_D, Color("9c8f80"))


## Low wooden screen with crossed bars.
func screen(p: Vector2, q: Vector2) -> void:
	var a := v3(p, DECK - 0.1)
	var e := v3(q, DECK - 0.1)
	pic(part_of(RAILING, 0, 0.75), [a, e, e + Vector3(0, 1.15, 0), a + Vector3(0, 1.15, 0)], (e - a).cross(Vector3.UP), true)


func _far() -> void:
	var stone := IVORY.darkened(0.06)
	var n := 6
	flat_ring(APSE, 0.0, RI, T, A0, A1, n, IVORY_L)
	poly("", "plain", [v3(APSE, T), polar(APSE, RI, A0, T), Vector3(-5.8, T, 0.4), Vector3(5.8, T, 0.4), polar(APSE, RI, A1, T)], Vector3.UP, IVORY_L)
	poly("", "plain", [Vector3(-5.8, DEEP, 0.4), Vector3(5.8, DEEP, 0.4), Vector3(5.8, T, 0.4), Vector3(-5.8, T, 0.4)], Vector3.BACK, stone)
	curve(APSE, RO, DEEP, WALL + 0.2, A0, A1, n, stone)
	curve(APSE, RI, T, WALL + 0.2, A0, A1, n, stone.darkened(0.12), Rect2(), 1, true)
	flat_ring(APSE, RI, RO, WALL + 0.2, A0, A1, n, IVORY_L)
	yard(PackedVector2Array([Vector2(-7.0, 0.4), Vector2(-7.3, 3.4), Vector2(-5.2, 6.8), Vector2(-3.0, 7.0), Vector2(0, 7.9), Vector2(3.0, 7.0), Vector2(5.2, 6.8), Vector2(7.3, 3.4), Vector2(7.0, 0.4)]), DECK, "plain", IVORY.lerp(TERRA, 0.12), stone)
	var pool := arc_points(Vector2(0, PZ), PX, 0, 180, 4)
	pool.append(Vector2(-PX, 0.4))
	pool.append(Vector2(PX, 0.4))
	yard(pool, DECK + 0.1, "plain", Color("5fb0b0"), SLATE, false)
	for cx: float in [-2.35, 2.35]:
		for cz: float in [-4.7, -0.5]:
			pole(Vector3(cx, T, cz), Vector3(cx, 6.0, cz), 0.45, 0.45, 3, IVORY_L)
	block("plain", -2.85, 2.85, 6.0, 6.95, -5.2, 0.0, IVORY, IVORY)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(3.2 * s, 6.7, 0.3), Vector3(3.2 * s, 6.7, -5.5), Vector3(0, 9.1, -5.5), Vector3(0, 9.1, 0.3)], Vector3(s, 1, 0), Color("cf8638"))
		poly("", "plain", [Vector3(-2.85, 6.9, -2.6 + 2.6 * s), Vector3(2.85, 6.9, -2.6 + 2.6 * s), Vector3(0, 9.0, -2.6 + 2.6 * s)], Vector3(0, 0, s), IVORY)
		pole(Vector3(3.7 * s, DECK, 6.25), Vector3(3.7 * s, 3.6, 6.25), 0.5, 0.3, 3, BRONZE_L)
	cypress_tree(Vector3(-6.35, 0.0, -5.9), 5.6, 0.82)
	cypress_tree(Vector3(6.45, 0.0, -5.7), 6.2, 0.88)
