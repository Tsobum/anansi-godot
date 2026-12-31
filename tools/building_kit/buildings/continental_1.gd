extends ContractParts
## Bloodied Coins: a dome of red scales on eight lit walls, a door with twisted columns under it, and half-timbered wings on both sides.

const C := Vector2(-1.0, -1.0)
const DOOR_Z := 5.35      # the wall with the door, from the middle
const WW := 2.45


func layout() -> void:
	begin_contracts()
	mason_cell = GREY_BRICK
	mason_sheet = "contractsolid"
	mason_size = Vector2(4.6, 2.3)
	scale_dome(C, 4.0, 7.4, 11.3, 5.0)
	at_place(C.x, C.y, 45, _entrance)
	at_place(C.x, C.y, 0, func() -> void: _wing(8.25, 1.0))
	at_place(C.x, C.y, 90, func() -> void: _wing(8.25, -1.0))
	at_place(C.x, C.y, 180, _back_wing)
	at_place(C.x, C.y, 270, _back_wing)
	for d: float in [135.0, 225.0, 315.0]:
		at_place(C.x, C.y, d, func() -> void: _corner(d == 225.0))
	on_land(4, func() -> void: tuft(-4.6, 0, 6.2, 1.1))
	on_land(2, func() -> void: tuft(6.3, 0, -4.4, 1.2))
	on_land(1, func() -> void: tuft(-5.0, 0, -5.2, 1.2))


func _wing(z1: float, s: float) -> void:
	var g := room(-WW + 0.25, WW - 0.25, 3.0, z1 - 0.25)
	for i: int in [0, 1, 3]:
		mason(g[i], 0.0, 3.7, Color.WHITE)
		if lod == 0:
			box("", "plain", g[i], -0.1, g[i].len + 0.1, -0.6, 0.75, 0.0, 0.14, GREY_F.lightened(0.05))
	var f := room(-WW, WW, 3.0, z1)
	var e := P(f[0], 0, 0, 0)
	if lod == 2:
		poly("", "plain", [P(f[0], 0, 3.7, 0), P(f[0], f[0].len, 3.7, 0), P(f[0], f[0].len, 6.4, 0), P(f[0], WW, 10.0, 0), P(f[0], 0, 6.4, 0)], f[0].n, PLASTER_C)
	else:
		shaped(TIMBER_END, "contractsolid", [P(f[0], 0, 3.7, 0), P(f[0], f[0].len, 3.7, 0), P(f[0], f[0].len, 6.4, 0), P(f[0], WW, 10.0, 0), P(f[0], 0, 6.4, 0)],
			[Vector2(1, 159), Vector2(111, 159), Vector2(111, 94), Vector2(44, 8), Vector2(1, 94)], f[0].n)
	for i: int in [1, 3]:
		clad_k(f[i], 3.7, 6.5, TIMBER_SIDE, 4.2, PLASTER_C)
	if lod < 2:
		poly("", "plain", [Vector3(-WW, 3.7, 3), Vector3(WW, 3.7, 3), Vector3(WW, 3.7, z1), Vector3(-WW, 3.7, z1)], Vector3.DOWN, BEAM_B.darkened(0.4))
		for i: int in [0, 1, 3]:
			timber(P(f[i], -0.05, 3.72, 0.04), P(f[i], f[i].len + 0.05, 3.72, 0.04), 0.34)
	if lod == 0:
		for i: int in [0, 1, 3]:
			for k in 3:
				var u: float = lerpf(0.5, f[i].len - 0.5, k / 2.0)
				timber(P(f[i], u, 3.42, -0.3), P(f[i], u, 3.42, 0.18), 0.28)
	prow([Vector2(WW + 0.6, 5.75), Vector2(0, 10.3)], 0.0, 1.5, z1 + 0.4, 0.0, RED_TILES_C, RED_F, [1.0], 0.34, 3.4)
	for q: float in [-1.0, 1.0]:
		at_place(2.4 * q, 5.7, 90.0 * q, func() -> void: guild_dormer(1.45, 6.6, 8.1, 9.1, 1.7, ONE_PANE, RED_TILES_C, RED_F))
	on_ct(SHUTTERS_, g[1], g[1].len * 0.5 if s < 0.0 else g[1].len * 0.45, 1.1, 2.1, 0.06)
	on_ct(SHUTTERS_, g[3], g[3].len * 0.45, 1.1, 2.1, 0.06)
	creeper(g[1] if s > 0.0 else g[3], 0.7 if s > 0.0 else g[3].len - 0.7, 0.0, 1.2, 0.16, 3.0)
	at_place(-1.3 * s, 7.0, 0, func() -> void: _chimney(6.8, 11.0, 0.5))


func _chimney(y0: float, y1: float, r: float) -> void:
	for f in room(-r, r, -r, r):
		if lod == 2:
			poly("", "plain", [P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n, GREY_F)
		else:
			ct_(Rect2(GREY_BRICK.position + Vector2(30, 0), Vector2(26, 48)), [P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n)
	slab(Vector3(0, y1 - 0.1, 0), r + 0.16, 0.36, GREY_F.lightened(0.15))
	if lod == 0:
		for s: float in [-0.22, 0.22]:
			pole(Vector3(s, y1 + 0.2, 0), Vector3(s, y1 + 0.95, 0), 0.17, 0.15, 5, Color("9a5a42"), true)


func _back_wing() -> void:
	var w := 2.0
	var z1 := 6.3
	var f := room(-w, w, 3.0, z1)
	for i: int in [0, 1, 3]:
		mason(f[i], 0.0, 3.7, Color.WHITE)
		if i > 0:
			clad_k(f[i], 3.7, 5.9, TIMBER_SIDE, 3.8, PLASTER_C)
	var p := [P(f[0], 0, 3.7, 0), P(f[0], w * 2, 3.7, 0), P(f[0], w * 2, 5.9, 0), P(f[0], w, 8.7, 0), P(f[0], 0, 5.9, 0)]
	if lod == 2:
		poly("", "plain", p, f[0].n, PLASTER_C)
	else:
		shaped(TIMBER_END, "contractsolid", p, [Vector2(1, 159), Vector2(111, 159), Vector2(111, 94), Vector2(44, 8), Vector2(1, 94)], f[0].n)
	if lod == 0:
		timber(P(f[0], -0.1, 3.7, 0.05), P(f[0], w * 2 + 0.1, 3.7, 0.05), 0.32)
	on_ct(SHUTTERS_, f[0], w, 1.1, 2.1)
	prow([Vector2(w + 0.5, 5.35), Vector2(0, 9.0)], 0.0, 1.5, z1 + 0.35, 0.0, RED_TILES_C, RED_F, [1.0], 0.32, 3.4)


## The slanting walls between two wings, under a low roof of scales.
func _corner(door_: bool) -> void:
	var a := 4.55
	var f := frame(Vector2(-1.75, a), Vector2(1.75, a), Vector2.ZERO)
	mason(f, 0.0, 5.6, Color.WHITE)
	_apron(a + 0.55, 2.35, 5.45, false)
	if door_:
		on_ct(ROUND_GATE, f, 1.75, 0.0, 2.3, 0.08)
	else:
		on_ct(SHUTTERS_, f, 1.75, 1.6, 2.0)
		creeper(f, 0.8, 0.0, 1.2, 0.1, 3.2)


## Roof of scales from the foot of the dome's walls down to z; half: its half width there.
func _apron(z: float, half: float, y: float, ribs: bool) -> void:
	var top := 1.62
	var p := [Vector3(-half, y, z), Vector3(half, y, z), Vector3(top, 7.55, 3.95), Vector3(-top, 7.55, 3.95)]
	var out := Vector3(0, z - 3.95, 7.55 - y)
	if lod == 2:
		poly("", "plain", p, out, SCALE_F)
		return
	for s: float in [-0.5, 0.0]:
		var m := func(a: Vector3, b_: Vector3, k: float) -> Vector3: return a.lerp(b_, k)
		var c := BARREL_T if not ribs else SCALE_GORE
		ct_(Rect2(c.position + Vector2(0, c.size.y * 0.45), c.size * Vector2(1, 0.5)), [m.call(p[0], p[1], s + 0.5), m.call(p[0], p[1], s + 1.0), m.call(p[3], p[2], s + 1.0), m.call(p[3], p[2], s + 0.5)], out)
	var d := Vector3(0, -0.36, 0)
	poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], Vector3(0, 0, 1), BEAM_B)
	if lod == 0:
		poly("", "plain", [p[0] + d, p[1] + d, p[2] + d, p[3] + d], -out, BEAM_B.darkened(0.4))
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [p[0] if s < 0.0 else p[1], p[3] if s < 0.0 else p[2], Vector3(half * s, y, 3.4)], Vector3(s, 0.3, 0), SCALE_F.darkened(0.2))
		if ribs:
			var c := Vector2(0, 0)
			var b_: Vector3 = (p[1] if s > 0.0 else p[0]) + Vector3(0, 0.12, 0.05)
			var t: Vector3 = (p[2] if s > 0.0 else p[3]) + Vector3(0, 0.12, 0.05)
			for q: Array in [[-0.22, 0.22]]:
				poly("", "plain", [b_ + Vector3(q[0], 0, 0), b_ + Vector3(q[1], 0, 0), t + Vector3(q[1], 0, 0), t + Vector3(q[0], 0, 0)], out, BONE_L)
			if lod == 0:
				for e: float in [-0.22, 0.22]:
					poly("", "plain", [b_ + Vector3(e, 0, 0), t + Vector3(e, 0, 0), t + Vector3(e, -0.3, 0), b_ + Vector3(e, -0.3, 0)], Vector3(e, 0, 0), BONE.darkened(0.12))
				var g := b_ + Vector3(0, 0.12, 0.25)
				pole(g - Vector3(0.28, 0, 0), g + Vector3(0.28, 0, 0), 0.32, 0.32, 6, BONE, true)
				poly("", "plain", range(6).map(func(i: int) -> Vector3: return g + Vector3(-0.28, sin(TAU * i / 6.0) * 0.32, cos(TAU * i / 6.0) * 0.32)), Vector3.LEFT, BONE_L)


func _entrance() -> void:
	var y := 0.95
	var f := frame(Vector2(-2.0, DOOR_Z), Vector2(2.0, DOOR_Z), Vector2.ZERO)
	mason(f, 0.0, 5.3, Color.WHITE)
	if lod == 2:
		poly("", "plain", [P(f, 1.1, y, 0.06), P(f, 2.9, y, 0.06), P(f, 2.9, 3.2, 0.06), P(f, 2.0, 4.0, 0.06), P(f, 1.1, 3.2, 0.06)], f.n, BEAM_B)
	on_ct(ROUND_GATE, f, 2.0, y, 3.1, 0.08, 3.5)
	_apron(7.0, 2.75, 5.15, true)
	for s: float in [-1.0, 1.0]:
		var at := Vector3(2.45 * s, 0, 6.65)
		block("plain", at.x - 0.55, at.x + 0.55, ROOT, 1.2, at.z - 0.55, at.z + 0.55, GREY_F, GREY_F.lightened(0.18))
		_twisted(at + Vector3(0, 1.2, 0), 3.65)
		if lod == 0:
			arm_lamp(f, 2.0 + 1.75 * s, 2.7)
	# Steps
	var m := 3 if lod == 0 else 1
	if lod == 2:
		block("plain", -1.9, 1.9, -1.5, y * 0.6, DOOR_Z - 0.2, 7.3, GREY_F, GREY_F.lightened(0.18))
		return
	for k in m:
		block("plain", -1.9, 1.9, -1.2, y - y / m * k, DOOR_Z - 0.2, 6.35 + 0.42 * (k if m > 1 else 1), GREY_F, GREY_F.lightened(0.18))


## Twisted column with a leafy head.
func _twisted(at: Vector3, h: float) -> void:
	var n := 5 if lod == 0 else 4
	if lod > 0:
		pole(at, at + Vector3(0, h, 0), 0.3, 0.3, n, BONE)
		return
	var rows := 8
	slab(at, 0.42, 0.2, BONE_L)
	for k in rows:
		var y0 := 0.2 + (h - 0.7) * k / rows
		var y1 := 0.2 + (h - 0.7) * (k + 1) / rows
		for i in 4:
			var a := 90.0 * i + 40.0 * k
			var p := func(deg: float, y: float) -> Vector3: return at + polar(O_C, 0.32, deg, y)
			poly("", "plain", [p.call(a + 90.0, y0), p.call(a, y0), p.call(a + 40.0, y1), p.call(a + 130.0, y1)], polar(O_C, 1.0, a + 65.0), BONE_L if i % 2 == 0 else BONE.darkened(0.16))
	pole(at + Vector3(0, h - 0.5, 0), at + Vector3(0, h - 0.1, 0), 0.3, 0.46, 6, BONE_L)
	slab(at + Vector3(0, h - 0.12, 0), 0.46, 0.14, BONE)
