extends StarParts
## Observatory: a round tower under a dome of blue steel, between two tiled wings and behind a great tiled gate; its back has the coloured glass.

const C := Vector2(0, -1.15)
const R := 4.45
const RED := Color("8e5a48")
const X1 := 7.6
const ZF := 2.9
const ZB := -2.7
const WING := 5.3
const GATE_W := 3.15       # half its width
const ZG := 6.35
const TOP := 7.75


func layout() -> void:
	begin_stars()
	_wings()
	_gate()
	_tower()
	at_place(C.x, C.y, 66, _dome, 13.15)
	globe(Vector3(C.x, 17.3, C.y), 0.95, 1.0, true)
	_back()
	on_land(4, func() -> void: tuft(-6.4, 0, 4.0, 1.2))
	on_land(3, func() -> void: tuft(4.6, 0, 3.9, 1.2))
	on_land(1, func() -> void: tuft(-3.6, 0, -6.9, 1.1))


## One wall of tiles on a red foot, with a stone edge.
func _tiled(a: Vector2, b_: Vector2, y: float, cell: Rect2, foot := 0.75) -> void:
	var f := frame(a, b_, Vector2(0, 0))
	poly("", "plain", [P(f, 0, ROOT, 0.1), P(f, f.len, ROOT, 0.1), P(f, f.len, foot, 0.1), P(f, 0, foot, 0.1)], f.n, RED)
	if lod == 2:
		poly("", "plain", [P(f, 0, foot, 0), P(f, f.len, foot, 0), P(f, f.len, y, 0), P(f, 0, y, 0)], f.n, Color("a7a48e"))
		return
	if lod == 0:
		poly("", "plain", [P(f, 0, foot, 0.1), P(f, f.len, foot, 0.1), P(f, f.len, foot + 0.02, -0.02), P(f, 0, foot + 0.02, -0.02)], Vector3.UP, RED.lightened(0.15))
	star_(cell, [P(f, 0, foot, 0), P(f, f.len, foot, 0), P(f, f.len, y - 0.3, 0), P(f, 0, y - 0.3, 0)], f.n)
	poly("", "plain", [P(f, -0.04, y - 0.32, 0.12), P(f, f.len + 0.04, y - 0.32, 0.12), P(f, f.len + 0.04, y + 0.25, 0.12), P(f, -0.04, y + 0.25, 0.12)], f.n, SAND)
	poly("", "plain", [P(f, -0.04, y + 0.25, 0.12), P(f, f.len + 0.04, y + 0.25, 0.12), P(f, f.len, y + 0.25, -0.38), P(f, 0, y + 0.25, -0.38)], Vector3.UP, SAND_L)
	if lod == 0:
		poly("", "plain", [P(f, 0, y, -0.38), P(f, f.len, y, -0.38), P(f, f.len, y + 0.25, -0.38), P(f, 0, y + 0.25, -0.38)], -f.n, SAND.darkened(0.1))


func _wings() -> void:
	for s: float in [-1.0, 1.0]:
		var line := [[Vector2(GATE_W - 0.1, ZF), Vector2(6.45, ZF), TILE_WALL], [Vector2(6.45, ZF), Vector2(7.25, 2.55), part_of(DIAMOND_, 0.0, 0.5)], [Vector2(7.25, 2.55), Vector2(X1 - 0.12, 1.75), part_of(DIAMOND_, 0.5, 1.0)],
			[Vector2(X1 - 0.12, 1.75), Vector2(X1 - 0.12, -1.75), SIDE_TILE], [Vector2(X1 - 0.12, -1.75), Vector2(6.75, ZB), DIAMOND_], [Vector2(6.75, ZB), Vector2(3.6, ZB), TILE_WALL]]
		if lod == 2:
			line = [[Vector2(GATE_W - 0.1, ZF), Vector2(6.9, ZF), TILE_WALL], [Vector2(6.9, ZF), Vector2(X1 - 0.12, 2.0), TILE_WALL], [Vector2(X1 - 0.12, 2.0), Vector2(X1 - 0.12, ZB), TILE_WALL], [Vector2(X1 - 0.12, ZB), Vector2(3.6, ZB), TILE_WALL]]
		var pts := []
		for v: Array in line:
			var a: Vector2 = v[0] * Vector2(s, 1)
			var b_: Vector2 = v[1] * Vector2(s, 1)
			_tiled(a if s > 0.0 else b_, b_ if s > 0.0 else a, WING, v[2])
			pts.append(v3(a, WING + 0.02))
		pts.append(Vector3(3.6 * s, WING + 0.02, ZB))
		poly("", "plain", pts, Vector3.UP, SAND.lightened(0.05))


func _gate() -> void:
	var y := 0.8
	var hole := 3.15 / 2.0
	var f := frame(Vector2(-GATE_W, ZG), Vector2(GATE_W, ZG), Vector2.ZERO)
	var h := TOP - 0.35
	if lod == 2:
		poly("", "plain", [P(f, 0, ROOT, 0), P(f, f.len, ROOT, 0), P(f, f.len, TOP, 0), P(f, 0, TOP, 0)], f.n, Color("b5ae94"))
		poly("", "plain", [P(f, GATE_W - hole, 0.6, 0.05), P(f, GATE_W + hole, 0.6, 0.05), P(f, GATE_W + hole, 3.9, 0.05), P(f, GATE_W, 5.6, 0.05), P(f, GATE_W - hole, 3.9, 0.05)], f.n, Color("4f5c5e"))
	else:
		star_(TILE_FACE, [P(f, 0, y, 0), P(f, f.len, y, 0), P(f, f.len, h, 0), P(f, 0, h, 0)], f.n, false)
		for s: float in [-1.0, 1.0]:
			var u0 := 0.0 if s < 0.0 else GATE_W + hole
			var u1: float = GATE_W - hole if s < 0.0 else f.len
			poly("", "plain", [P(f, u0, ROOT, 0.12), P(f, u1, ROOT, 0.12), P(f, u1, y, 0.12), P(f, u0, y, 0.12)], f.n, RED)
			poly("", "plain", [P(f, u0, y, 0.12), P(f, u1, y, 0.12), P(f, u1, y, -0.02), P(f, u0, y, -0.02)], Vector3.UP, RED.lightened(0.15))
		var z := ZG - 2.3
		var fy := 0.72
		poly("", "plain", [Vector3(-hole - 0.1, fy, ZG + 0.1), Vector3(hole + 0.1, fy, ZG + 0.1), Vector3(hole + 0.1, fy, z), Vector3(-hole - 0.1, fy, z)], Vector3.UP, SAND_L.darkened(0.1))
		star_(TILE_ROOM, [Vector3(-hole - 0.1, fy, z), Vector3(hole + 0.1, fy, z), Vector3(hole + 0.1, 4.3, z), Vector3(-hole - 0.1, 4.3, z)], Vector3(0, 0, 1))
		var dusk := Color("58605e")
		poly("", "plain", [Vector3(-hole - 0.1, 4.3, z), Vector3(hole + 0.1, 4.3, z), Vector3(0.6, 5.9, z + 0.6), Vector3(-0.6, 5.9, z + 0.6)], Vector3(0, 0, 1), dusk)
		for s: float in [-1.0, 1.0]:
			var x := (hole + 0.1) * s
			var p := [Vector3(x, fy, z), Vector3(x, fy, ZG - 0.02), Vector3(x, 4.3, ZG - 0.02), Vector3(x, 4.3, z)]
			star_(TILE_SIDE, p if s < 0.0 else [p[1], p[0], p[3], p[2]], Vector3(-s, 0, 0))
			poly("", "plain", [Vector3(x, 4.3, z), Vector3(x, 4.3, ZG - 0.02), Vector3(0.6 * s, 6.0, ZG - 0.02), Vector3(0.6 * s, 5.9, z + 0.6)], Vector3(-s, -0.6, 0), dusk.darkened(0.12))
	for s: float in [-1.0, 1.0]:      # sides and back
		var g := frame(Vector2(GATE_W * s, ZG), Vector2(GATE_W * s, 1.5), Vector2.ZERO)
		if s < 0.0:
			g = frame(Vector2(GATE_W * s, 1.5), Vector2(GATE_W * s, ZG), Vector2.ZERO)
		poly("", "plain", [P(g, 0, ROOT, 0), P(g, g.len, ROOT, 0), P(g, g.len, y, 0), P(g, 0, y, 0)], g.n, RED)
		if lod == 2:
			poly("", "plain", [P(g, 0, y, 0), P(g, g.len, y, 0), P(g, g.len, TOP, 0), P(g, 0, TOP, 0)], g.n, Color("7d8580"))
		else:
			var b0: float = 0.0 if s > 0.0 else g.len - 3.4
			star_(DIAMOND_, [P(g, b0, y, 0), P(g, b0 + 3.4, y, 0), P(g, b0 + 3.4, h, 0), P(g, b0, h, 0)], g.n)
			poly("", "plain", [P(g, 3.4 if s > 0.0 else 0.0, WING, 0), P(g, g.len if s > 0.0 else b0, WING, 0), P(g, g.len if s > 0.0 else b0, h, 0), P(g, 3.4 if s > 0.0 else 0.0, h, 0)], g.n, SAND)
	block("plain", -GATE_W - 0.15, GATE_W + 0.15, h, TOP, 2.2, ZG + 0.15, SAND, SAND_L.darkened(0.06))
	if lod < 2:       # stone corners on the roof, like battlements
		for s: float in [-1.0, 1.0]:
			block("plain", minf(GATE_W * s, (GATE_W - 1.5) * s) - 0.12, maxf(GATE_W * s, (GATE_W - 1.5) * s) + 0.12, TOP, TOP + 0.45, ZG - 0.4, ZG + 0.12, SAND_L, SAND_L.lightened(0.15))
			block("plain", minf(GATE_W * s, (GATE_W - 0.5) * s) - 0.12, maxf(GATE_W * s, (GATE_W - 0.5) * s) + 0.12, TOP, TOP + 0.45, ZG - 1.7, ZG - 0.4, SAND_L, SAND_L.lightened(0.15))
	if lod < 2:
		stone_steps(2.0, 0.72, ZG + 0.05, 1.05, 3)


func _tower() -> void:
	var n: int = [16, 9, 6][lod]
	stone_ring(C, R, WING - 1.4, 10.3, n, HONEY_S, Vector2(5.4, 2.6))
	bracket_ring(C, R, R + 0.45, 10.3, 0.8, 16)
	ledge(C, R - 0.1, R + 0.48, 10.25, 10.65, n, SAND_L)
	stone_ring(C, R + 0.02, 10.65, 12.3, n, Rect2(HONEY_S.position, Vector2(160, 50)), Vector2(5.4, 1.65))
	for i in n:       # small arches under the dome
		if lod == 2:
			continue
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var per := 4 if lod == 0 else 2
		var k := float(per - 1 - i % per) / per
		star_(part_of(DENTIL_S, k, k + 1.0 / per), [polar(C, R + 0.2, z, 12.3), polar(C, R + 0.2, a, 12.3), polar(C, R + 0.2, a, 13.05), polar(C, R + 0.2, z, 13.05)], polar(O_C, 1.0, (a + z) / 2.0))
	if lod == 2:
		hoop(C, R + 0.2, 12.3, R + 0.2, 13.05, n, Rect2(), 1, true, SAND)
	ledge(C, R - 0.3, R + 0.32, 13.0, 13.18, n, STEEL_B.lightened(0.1))
	for a: float in [27.0, 63.0, 135.0, 171.0, 207.0, 243.0, 279.0, 315.0]:
		on_round(SUN_ROUND, C, R + 0.09, a, 10.85, 1.3, 1.3, "star")
	for a: float in [54.0, 126.0]:
		on_round(MOON_LIGHT, C, R + 0.04, a, 7.0, 1.15, 2.3, "star")
	at_place(C.x, C.y, 0, func() -> void:       # dormer over the gate
		var z := R + 0.62
		if lod == 2:
			return
		var w := 1.25
		var arch_ := [Vector3(w, 10.65, z), Vector3(w, 12.7, z)]
		var m := 6 if lod == 0 else 4
		for i in m + 1:
			var a := PI * i / m
			arch_.append(Vector3(cos(a) * w, 12.7 + sin(a) * w, z))
		arch_.append(Vector3(-w, 10.65, z))
		poly("", "plain", arch_, Vector3(0, 0, 1), SAND_L)
		for i in arch_.size() - 1:
			var p: Vector3 = arch_[i]
			var q: Vector3 = arch_[i + 1]
			poly("", "plain", [p, q, q - Vector3(0, 0, 1.9), p - Vector3(0, 0, 1.9)], (p + q) / 2.0 - Vector3(0, 12.0, z), SAND if i == 0 or i == arch_.size() - 2 else STEEL_B)
		var j := 0.72
		var dark := arch_.map(func(v: Vector3) -> Vector3: return Vector3(v.x * j / w, 10.95 + (v.y - 10.65) * 0.80, z + 0.03))
		poly("", "plain", dark, Vector3(0, 0, 1), NIGHT_)
		if lod == 0:
			for i in dark.size() - 1:      # moulding round the opening
				var p: Vector3 = dark[i]
				var q: Vector3 = dark[i + 1]
				var o := func(v: Vector3) -> Vector3: return Vector3(v.x * 1.3, 10.95 + (v.y - 10.95) * 1.09, z + 0.12)
				poly("", "plain", [p, q, o.call(q), o.call(p)], Vector3(0, 0, 1), SAND.darkened(0.12)))
	for v: Array in [[24.0, WING, 1.6], [150.0, WING, 1.7]]:
		on_round(IVY_, C, R + 0.06, v[0], v[1], v[2], 3.4)


func _dome() -> void:
	star_dome(4.5, 4.25, 0.85, 0.34, [[STEEL_GORE, STEEL_GORE, STEEL_GORE, STEEL_GORE], [STEEL_GORE, STEEL_GORE, STEEL_GORE, STEEL_GORE]], STEEL_B, STEEL_B.lightened(0.14), STEEL_B.darkened(0.25), STEEL_GORE)
	telescope(Vector3(0, 2.7, 4.3), 1.9, 0.48)


func _back() -> void:
	var n: int = [10, 5, 3][lod]
	stone_ring(C, 5.85, 0.0, 4.5, n, HONEY_S, Vector2(5.4, 2.6), 194.0, 346.0)
	ledge(C, R - 0.2, 6.05, 4.35, 4.75, n, SAND_L, 194.0, 346.0)
	if lod < 2:
		hoop(C, 5.98, -0.5, 5.98, 0.7, n, Rect2(), 1, true, RED, 194.0, 346.0)
		hoop(C, 5.98, 0.7, 5.8, 0.72, n, Rect2(), 1, true, RED.lightened(0.15), 194.0, 346.0)
		ledge(C, R - 0.1, R + 0.25, 4.7, 5.15, n, SAND, 180.0, 360.0)
	for v: Array in [[ZODIAC, 256.0, 2.75], [ROSE_LIGHT, 300.0, 1.75], [ROSE_LIGHT, 212.0, 1.75], [ROSE_LIGHT, 338.0, 1.75]]:
		on_round(v[0], C, R + 0.12, v[1], 5.15, v[2], 4.7, "star")
		if lod == 0:       # sill
			at_place(C.x, C.y, 90.0 - v[1], func() -> void: block("plain", -v[2] / 2.0 - 0.15, v[2] / 2.0 + 0.15, 5.0, 5.25, R - 0.3, R + 0.4, SAND_L, SAND_L.lightened(0.15)))
	at_place(C.x, C.y, 180, func() -> void:
		if lod < 2:
			block("plain", -0.95, 0.95, ROOT, 2.95, 5.4, 6.2, SAND_L.darkened(0.05), SAND_L)
			var f := frame(Vector2(-0.95, 6.2), Vector2(0.95, 6.2), Vector2.ZERO)
			on_star(SMALL_ARCH, f, 0.95, 0.0, 1.75, 0.04, 2.75)
			block("plain", -1.2, 1.2, 2.75, 3.1, 5.4, 6.42, SAND_L, SAND_L.lightened(0.15)))
	for v: Array in [[238.0, 0.0, 1.5], [318.0, 0.0, 1.6]]:
		on_round(IVY_, C, 6.02, v[0], v[1], v[2], 3.3)
