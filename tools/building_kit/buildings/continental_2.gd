extends ContractParts
## House of Contracts: a long hall under a barrel roof with the dome in its middle, a wing to the back, and a gate house with a golden arch.

const X0 := -2.7
const X1 := 3.7
const XM := 0.5
const H := 3.2            # half width of the hall
const ZE := 6.85
const TOP := 7.2          # where the roofs begin
const BOW: Array[Vector2] = [Vector2(3.65, 7.0), Vector2(3.5, 8.4), Vector2(2.95, 9.9), Vector2(2.1, 11.0), Vector2(1.05, 11.65), Vector2(0, 11.85)]


func layout() -> void:
	begin_contracts()
	at_place(XM, 0, 0, _hall)
	at_place(XM, 0, 270, _wing)
	scale_dome(Vector2(XM, 0), 3.35, 9.6, 12.9, 4.9)
	at_place(X1, 0.25, 90, _gate)
	_turret()
	for v: Array in [[X1, ZE - 0.35, 2], [X1, -ZE + 0.35, 1], [X0, -ZE + 0.35, 1], [X0, ZE - 0.35, 0]]:
		corner_pier(v[0], v[1], TOP + 0.15, 0.9, v[2])
	for s: float in [-1.0, 1.0]:
		corner_pier(-6.75, 2.75 * s, TOP - 0.05, 0.85, 1)
	on_land(4, func() -> void: tuft(-3.9, 0, 6.2, 1.2))
	on_land(3, func() -> void: tuft(5.2, 0, 5.2, 1.2))
	on_land(1, func() -> void: tuft(-4.6, 0, -4.8, 1.2))


func _wall(f: Dictionary, y := TOP) -> void:
	clad_k(f, 0.0, 4.4, BRICK_STONE, 4.8, BRICK_F)
	clad_k(f, 4.4, y, CROSS_WALL, 3.3, PLASTER_C)
	if lod == 0:
		poly("", "plain", [P(f, 0, 4.4, 0.14), P(f, f.len, 4.4, 0.14), P(f, f.len, 4.52, 0.0), P(f, 0, 4.52, 0.0)], Vector3.UP + f.n, BONE_L)


func _barrel(line: Array, z0: float, z1: float, unit := 4.6) -> void:
	barrel_roof(line, z0, z1, unit)


func _hall() -> void:
	var f := room(-H, H, -ZE, ZE)
	for w in f:
		_wall(w)
	_barrel(BOW, -ZE, ZE)
	for s: float in [1.0, -1.0]:
		var w := f[0] if s > 0.0 else f[2]
		under_bow(LUNETTE_S if s > 0.0 else LUNETTE_W, "contractsolid", w, BOW, TOP, 0.1, Color.WHITE, BONE)
		stone_bow(BOW, ZE * s, s)
		if lod == 0:
			timber(P(w, 0.6, TOP, 0.06), P(w, w.len - 0.6, TOP, 0.06), 0.36)
			for e: float in [-1.0, 1.0]:      # beams under the bow
				for q: Array in [[2.75, 9.6], [3.2, 8.3]]:
					timber(Vector3(q[0] * e, q[1], (ZE - 0.1) * s), Vector3(q[0] * e, q[1], (ZE + 0.45) * s), 0.24)
	on_ct(LANCET_G, f[1], 2.9, 1.7, 1.9, 0.12, 3.9)
	on_ct(LANCET_B, f[3], 11.6, 1.7, 1.7, 0.12, 3.2)
	for v: Array in [[3.2, 4.7, 90.0], [3.2, -4.5, 90.0], [-3.2, 4.9, 270.0]]:
		at_place(v[0] + (0.35 if v[0] > 0.0 else -0.35), v[1], v[2], func() -> void: shed_dormer(1.9, 8.5, 1.5, BARREL_T, BARREL_F))
	# Counter with an awning beside the gate
	var c := f[1]
	var u := 11.1
	if lod < 2:
		on_wall(DARK_WAY_, c, u - 1.05, u + 1.05, 2.7, 4.6, 0.06, "contract")
		var p := [P(c, u - 1.25, 2.45, 0.0), P(c, u + 1.25, 2.7, 0.8)]
		block("plain", minf(p[0].x, p[1].x), maxf(p[0].x, p[1].x), 2.45, 2.7, minf(p[0].z, p[1].z), maxf(p[0].z, p[1].z), BEAM_B, BEAM_B.lightened(0.2))
		cloth_k(TEAL_SAIL, c, u - 1.4, u + 1.4, 5.7, 1.6, 0.9)
	if lod == 0:
		var j := P(c, u - 0.6, 2.7, 0.5)
		pole(j, j + Vector3(0, 0.36, 0), 0.2, 0.14, 5, BONE, true)
		j = P(c, u + 0.7, 2.7, 0.45)
		slab(j, 0.18, 0.45, GREY_F)
	creeper(f[3], 1.5, 0.0, 1.3, 0.1, 3.0)
	creeper(f[2], 1.4, 0.0, 1.3, 0.1, 3.0)


const DARK_WAY_ := Rect2(286, 322, 14, 16)


func _wing() -> void:
	var w := 2.95
	var z1 := 7.05
	var f := room(-w, w, H - 0.2, z1)
	for i: int in [0, 1, 3]:
		_wall(f[i])
	var line := BOW.map(func(v: Vector2) -> Vector2: return Vector2(v.x * 0.92, TOP - 0.2 + (v.y - 7.0) * 0.93))
	_barrel(line, 0.0, z1)
	under_bow(LUNETTE_W, "contractsolid", f[0], line, TOP, 0.1, Color.WHITE, BONE)
	stone_bow(line, z1, 1.0)
	if lod == 0:
		timber(P(f[0], 0.6, TOP, 0.06), P(f[0], f[0].len - 0.6, TOP, 0.06), 0.36)
		timber(P(f[0], w, TOP, 0.05), P(f[0], w, 11.0, 0.05), 0.3)
		for s: float in [-1.0, 1.0]:
			timber(P(f[0], w + 1.9 * s, TOP, 0.05), P(f[0], w + 0.2 * s, 9.8, 0.05), 0.26)
	at_place(3.25, 5.0, 90, func() -> void: shed_dormer(1.8, 8.3, 1.5, BARREL_T, BARREL_F))
	on_ct(Rect2(GOLD_DOOR.position + Vector2(0, 22), Vector2(46, 90)), f[1], 2.6, 0.0, 1.5, 0.1, 2.9)
	if lod == 0:
		box("", "plain", f[1], 1.6, 3.6, 2.85, 3.2, 0.0, 0.25, BONE_L)
	on_ct(LANCET_B, f[3], 1.3, 1.6, 1.6, 0.1, 3.0)


## Gate house; local +z is out, z = 0 the wall of the hall.
func _gate() -> void:
	var w := 1.75
	var d := 1.55
	var y := 1.25
	var f := room(-w, w, -0.6, d)
	mason_cell = PIER_ST
	mason_sheet = "contractsolid"
	mason_size = Vector2(2.4, 3.2)
	for i: int in [0, 1, 3]:
		mason(f[i], 0.0, 7.0, Color.WHITE)
	var g := [P(f[0], 0, 7.0, 0), P(f[0], 2 * w, 7.0, 0), P(f[0], w, 9.7, 0)]
	poly("", "plain", g, f[0].n, BONE)
	prow([Vector2(w + 0.45, 6.75), Vector2(0, 10.0)], 0.0, -3.0, d + 0.3, 0.0, BARREL_T, BARREL_F, [], 0.3, 4.6)
	if lod < 2:
		for s: float in [-1.0, 1.0]:
			rake(Vector3((w + 0.45) * s, 6.75, d + 0.3), Vector3(0, 10.0, d + 0.3), 1.0, BONE_L, 0.5, 0.26)
		stone_point(Vector3(0, 10.1, d + 0.05), 0.22, 1.2)
	if lod == 2:
		poly("", "plain", [P(f[0], w - 0.9, y, 0.06), P(f[0], w + 0.9, y, 0.06), P(f[0], w + 0.9, 4.0, 0.06), P(f[0], w - 0.9, 4.0, 0.06)], f[0].n, BEAM_B)
	on_ct(GOLD_DOOR, f[0], w + 0.05, y, 2.35, 0.08, 3.9)
	on_ct(DAGGER_SHIELD, f[0], w, 6.6, 1.65, 0.14, 2.1)
	# Golden arch over the door on two columns
	var zc := d + 0.55
	for s: float in [-1.0, 1.0]:
		var at := Vector3(1.42 * s, y, zc)
		if lod == 2:
			continue
		pole(at, at + Vector3(0, 3.3, 0), 0.22, 0.2, 6 if lod == 0 else 4, BONE_L)
		if lod == 0:
			block("plain", at.x - 0.42, at.x + 0.42, 4.5, 5.6, d - 0.1, zc + 0.35, BONE, BONE_L)
		if lod == 0:
			slab(at, 0.32, 0.35, BONE)
			for k in 1:
				pole(at + Vector3(0.0, 1.5, 0), at + Vector3(0.0, 1.7, 0), 0.28, 0.28, 5, BONE)
			pole(Vector3(at.x, 5.6, zc - 0.1), Vector3(at.x, 6.5, zc - 0.1), 0.3, 0.0, 4, BONE_L)
	var n := 6 if lod == 0 else 3
	for i in n if lod < 2 else 0:
		var a := PI * i / n
		var b_ := PI * (i + 1) / n
		var p := Vector3(cos(a) * 1.35, 5.2 + sin(a) * 0.95, zc + 0.3)
		var q := Vector3(cos(b_) * 1.35, 5.2 + sin(b_) * 0.95, zc + 0.3)
		var u := Vector3(0, 0.42, 0)
		var k := Vector3(0, 0, -zc - 0.3 + d)
		poly("", "plain", [p, q, q + u, p + u], Vector3(0, 0, 1), Color("b98f3e"))
		poly("", "plain", [p + u, q + u, q + u + k, p + u + k], Vector3.UP + (p + q) * Vector3(0.3, 0, 0), Color("cfa552"))
		if lod == 0:
			poly("", "plain", [p, q, q + k, p + k], Vector3.DOWN, BEAM_B.darkened(0.2))
	# Round steps with a rail on both sides
	var m := 4 if lod == 0 else 2 if lod == 1 else 1
	for k in m:
		var r := 1.75 + 1.05 * (k + 1) / m
		var top := y - y * k / m
		var c := Vector2(0, d - 0.35)
		var s := 6 if lod == 0 else 4
		var ring := range(s + 1).map(func(i: int) -> Vector3: return polar(c, r, 180.0 * i / s, top) * Vector3(0.9, 1, 1))
		poly("", "plain", ring, Vector3.UP, GREY_F.lightened(0.2 - 0.03 * k))
		for i in s:
			var o := Vector3(0, top + (1.2 if k == m - 1 else y / m), 0)
			poly("", "plain", [ring[i], ring[i + 1], ring[i + 1] - o, ring[i] - o], (ring[i] + ring[i + 1]) * Vector3(0.5, 0, 0.5) - Vector3(0, 0, c.y), GREY_F)
	for s: float in [-1.0, 1.0] if lod < 2 else []:
		var a := Vector3(2.0 * s, y + 0.75, d)
		var b_ := Vector3(2.6 * s, 0.85, d + 1.85)
		poly("", "plain", [Vector3(a.x, -1.5, a.z), Vector3(b_.x, -1.5, b_.z), b_, a], Vector3(s, 0, -0.3), BEAM_B.lightened(0.25))
		poly("", "plain", [Vector3(a.x, -1.5, a.z), Vector3(b_.x, -1.5, b_.z), b_, a], Vector3(-s, 0, 0.3), BONE.darkened(0.1))
		timber_stone(a, b_, 0.36)
		block("plain", b_.x - 0.3, b_.x + 0.3, -2.0, 1.0, b_.z - 0.3, b_.z + 0.3, BONE, BONE_L)
		if lod == 0:
			bud(Vector3(b_.x, 1.25, b_.z), 0.27, BONE_L)


func timber_stone(a: Vector3, b_: Vector3, w: float) -> void:
	pole(a, b_, w / 2.0, w / 2.0, 4, BONE_L)


## Lantern tower that rides on the back end of the hall.
func _turret() -> void:
	var c := Vector2(XM, -5.75)
	block("plain", c.x - 1.2, c.x + 1.2, 10.4, 12.5, c.y - 1.2, c.y + 1.0, BONE.darkened(0.05), BONE_L)
	if lod == 0:
		slab(Vector3(c.x, 12.4, c.y - 0.1), 1.35, 0.35, BONE_L)
	var n := 6 if lod < 2 else 4
	var y := 12.7
	if lod == 2:
		pole(Vector3(c.x, y - 0.3, c.y), Vector3(c.x, 14.8, c.y), 0.95, 0.95, 4, BONE)
	else:
		hoop(c, 1.05, y, 1.05, y + 0.55, n, Rect2(), 1, true, BONE)
		hoop(c, 1.05, 14.4, 1.05, 14.9, n, Rect2(), 1, true, BONE)
		if lod == 0:
			hoop(c, 0.6, y + 0.3, 0.6, 14.9, n, Rect2(), 1, true, Color("4a443e"))
		for i in n:
			var p := polar(c, 1.0, 360.0 * i / n, y)
			pole(p, p + Vector3(0, 2.0, 0), 0.17, 0.17, 4 if lod == 0 else 3, BONE_L)
			if lod == 0:      # pointed heads of the openings
				var a := polar(c, 1.03, 360.0 * i / n)
				var b_ := polar(c, 1.03, 360.0 * (i + 1) / n)
				var o := a + b_ - Vector3(c.x, 0, c.y) * 2.0
				for q: Array in [[a, b_], [b_, a]]:
					poly("", "plain", [q[0] + Vector3(0, 13.7, 0), q[0] + Vector3(0, 14.45, 0), q[0].lerp(q[1], 0.5) + Vector3(0, 14.45, 0)], o, BONE_L)
	scale_cone(c, 1.5, 14.8, 2.7, n)
