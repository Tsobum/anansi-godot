extends ArenaParts
## Arena: a ring of sharpened stakes around beaten sand, with two gates, straw men, racks of arms and skulls on posts.

const R := 12.3
const H := 3.7
const GATES := [[79.0, 101.0], [259.0, 281.0]]


func layout() -> void:
	var n: int = [32, 24, 16][lod]
	# Ground: sand, a grassy rim outside the stakes with an uneven edge
	sand(R - 0.1, 0.08, 16 if lod == 0 else 10)
	rng.seed = 4
	var line := PackedVector2Array()
	var m := 18 if lod == 0 else 10
	for i in m:
		var p := polar(O, 13.5 + 0.8 * sin(i * 2.4) + (0.7 if i in [4, 5, 13, 14] and lod == 0 else 0.0), 360.0 * i / m)
		line.append(Vector2(p.x, p.z))
	yard(line, 0.03, "plain", Color("8f8a4e"), Color("8a744c"))
	for g: Array in GATES:     # trodden way through both gates
		var a: float = (g[0] + g[1]) / 2.0
		poly("", "plain", [polar(O, R - 1.0, a - 9, 0.10), polar(O, R - 1.0, a + 9, 0.10), polar(O, 14.0, a + 7, 0.10), polar(O, 14.0, a - 7, 0.10)], Vector3.UP, Color("b8935f"))
	# Stakes, seen from both sides
	band(PALISADE, R, -0.6, R, H, n, 2, false, false, GATES, Color.WHITE, true)
	if lod == 2:
		for g: Array in GATES:
			for a: float in g:
				pole(polar(O, R, a, DEEP), polar(O, R, a, 5.2), 0.5, 0.45, 3, TIMBER)
			pole(polar(O, R, g[0] - 3, 4.6), polar(O, R, g[1] + 3, 4.6), 0.35, 0.35, 3, TIMBER)
		return
	var fine := lod == 0
	# Strong posts in between, each with a prop from outside
	for i in 16:
		var a := 22.5 * i + 11.25
		if GATES.any(func(g: Array) -> bool: return inside(a, g[0] - 3.0, g[1] + 3.0)):
			continue
		var tall := 5.0 if i % 2 == 0 else 4.3
		pole(polar(O, R, a, DEEP * 0.5), polar(O, R, a, tall - 0.7), 0.3, 0.27, 5 if fine else 3, TIMBER)
		pole(polar(O, R, a, tall - 0.7), polar(O, R, a, tall), 0.27, 0.0, 5 if fine else 3, Color("d0a874"))
		if i % 2 == 1 or fine:
			pole(polar(O, R + 1.9, a, -0.2), polar(O, R + 0.2, a, 2.3), 0.16, 0.14, 4 if fine else 3, TIMBER.darkened(0.12))
	# Gates: two thick posts, a lashed beam, an open leaf on one side
	for g: Array in GATES:
		for a: float in g:
			pole(polar(O, R, a, DEEP), polar(O, R, a, 5.3), 0.45, 0.4, 6 if fine else 4, TIMBER, true)
			if fine:
				for y: float in [4.35, 4.75]:
					pole(polar(O, R, a, y), polar(O, R, a, y + 0.16), 0.49, 0.49, 6, ROPE)
				pole(polar(O, R + 2.0, a + (-3.0 if a == g[0] else 3.0), -0.2), polar(O, R + 0.3, a, 2.8), 0.17, 0.15, 4, TIMBER.darkened(0.12))
		pole(polar(O, R + 0.1, g[0] - 3.5, 4.75), polar(O, R + 0.1, g[1] + 3.5, 4.45), 0.33, 0.3, 6 if fine else 4, TIMBER.lightened(0.06), true)
		for k in 2:
			var a: float = g[k]
			var h := polar(O, R, a, 0.0)
			var e := polar(O, R - 2.1, a + (3.0 if k == 0 else -3.0), 0.0)
			var up := Vector3(0, 3.2, 0)
			a_(part_of(PALISADE, 0.0, 0.5), [h, e, e + up, h + up], (e - h).cross(Vector3.UP), false, true)
	# Skulls on posts
	for a: float in [44.0, 133.0, 226.0, 316.0]:
		var c := polar(O, R + 0.35, a, 4.1)
		var s := polar(O, 0.95, a + 90.0)
		var up := Vector3(0, 1.9, 0)
		pole(polar(O, R + 0.2, a, DEEP * 0.5), polar(O, R + 0.2, a, 4.8), 0.24, 0.2, 5 if fine else 3, TIMBER)
		a_(SKULL, [c + s, c - s, c - s + up, c + s + up], polar(O, 1.0, a), false, true)
	# Straw men and racks
	for p: Vector3 in [polar(O, 6.2, 196, 0.08), polar(O, 6.4, 330, 0.08), polar(O, 6.0, 120, 0.08)]:
		straw_man(p)
	for q: Array in [[POLEARMS, 236.0, 10.6, 3.0, 2.3], [SWORDS, 306.0, 10.6, 2.8, 2.0], [SWORDS, 160.0, 10.8, 2.6, 1.9]]:
		stand(q[0], q[1], q[2], 0.08, q[3], q[4], "hall", 0.5)
	for q: Array in [[60.0, ROUND_SHIELD, "extras"], [252.0, HORNED, "hall"], [20.0, STEEL_SHIELD, "hall"]]:     # shields hang on the outside
		var c := polar(O, R + 0.2, q[0], 1.1)
		var s := polar(O, 0.6, float(q[0]) + 90.0)
		pic(q[1], [c + s, c - s, c - s + Vector3(0, 1.2, 0), c + s + Vector3(0, 1.2, 0)], polar(O, 1.0, q[0]), false, q[2])
	if not fine:
		return
	for q: Array in [[102.0, 12.9], [104.5, 13.0], [285.0, 12.9]]:     # bones by the gates
		var p := polar(O, q[1], float(q[0]) + 3.0, 0.1)
		var e := p - polar(O, 0.6, q[0]) + Vector3(0, 1.7, 0)
		pole(p, e, 0.1, 0.1, 4, Color("e4d8ba"))
		for v: Vector3 in [p, e]:
			pole(v - Vector3(0, 0.08, 0), v + Vector3(0, 0.12, 0), 0.2, 0.18, 5, Color("eee3c6"), true)
	for i in 9:     # tufts along the inside
		posy_grass(polar(O, 11.3, 360.0 * i / 9.0 + 30.0, 0.05))
	for q: Array in [[2.6, 30.0], [3.6, 200.0], [3.9, 95.0]]:
		var c := polar(O, q[0], q[1])
		flat(Vector2(c.x, c.z), 0.45, 0.12)


func straw_man(at: Vector3) -> void:
	var n := 6 if lod == 0 else 4
	pole(at, at + Vector3(0, 1.1, 0), 0.12, 0.12, 4 if lod == 0 else 3, LOG_D)
	pole(at + Vector3(0, 0.95, 0), at + Vector3(0, 1.25, 0), 0.62, 0.4, n, STRAW.darkened(0.12))
	pole(at + Vector3(0, 1.2, 0), at + Vector3(0, 2.4, 0), 0.45, 0.34, n, STRAW, true)
	pole(at + Vector3(0, 2.4, 0), at + Vector3(0, 3.0, 0), 0.26, 0.28, n, STRAW.lightened(0.12), true)
	var d := Vector3(0.8, 0, -0.8)
	for s: float in [-1.0, 1.0]:
		pole(at + Vector3(0, 2.1, 0), at + Vector3(0, 2.2, 0) + d * s * 1.15, 0.15, 0.1, 4 if lod == 0 else 3, STRAW.darkened(0.06))


func posy_grass(at: Vector3) -> void:
	for i in 3:
		var a := 120.0 * i + at.x * 40.0
		var o := polar(O, 0.32, a)
		var s := polar(O, 0.12, a + 90.0)
		poly("", "plain", [at + o - s, at + o + s, at + o * 1.6 + Vector3(0, 0.7, 0)], o + Vector3.UP, Color("7f9148"))


func flat(c: Vector2, r: float, y: float) -> void:
	poly("", "plain", range(6).map(func(i: int) -> Vector3: return polar(c, r * (0.8 + 0.2 * (i % 2)), 60.0 * i, y)), Vector3.UP, SLATE.lightened(0.05))
