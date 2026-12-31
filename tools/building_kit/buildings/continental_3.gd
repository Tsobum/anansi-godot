extends ContractParts
## The Measure: four gabled arms round a clock tower with bells, galleries of wood over arches of stone, a double gate at the head of wide stairs.

const F2 := 4.4           # floor of the galleries
const EAVE := 8.5
const RIDGE := 13.0
const T := 1.8            # half the tower


func layout() -> void:
	begin_contracts()
	at_place(0, 0, 270, _west)
	at_place(0, 0, 180, _north)
	_south()
	at_place(0, 0, 90, _east)
	_nook()
	_tower()
	on_land(4, func() -> void: tuft(-7.0, 0, 6.6, 1.1))
	on_land(1, func() -> void: tuft(-5.6, 0, -5.4, 1.3))
	on_land(1, func() -> void: tuft(-4.9, 0, -6.4, 1.0))


## Roof of an arm along local z with stone edges at its end.
func _roof(half: float, z0: float, z1: float, y: float, top: float, stone_: bool) -> void:
	var low := y - (top - y) / half * 0.45
	prow([Vector2(half + 0.45, low), Vector2(0, top)], 0.0, z0, z1 + 0.25, 0.0, WINE_ROOF, MAROON_F, [] if stone_ else [1.0], 0.36, 3.8)
	cresting(Vector3(0, top + 0.08, z0 + 0.3), Vector3(0, top + 0.08, z1 - 0.3))
	if stone_:
		for s: float in [-1.0, 1.0]:
			rake(Vector3((half + 0.45) * s, low, z1 + 0.25), Vector3(0, top, z1 + 0.25), 1.0, BONE_L, 0.5, 0.32)
			stone_point(Vector3((half + 0.25) * s, low + 0.5, z1), 0.34, 2.2)
		stone_point(Vector3(0, top + 0.3, z1), 0.4, 2.7)


func _stone_gable(f: Dictionary, y: float, top: float) -> void:
	var c := LIMESTONE
	var p := [P(f, 0, y, 0), P(f, f.len, y, 0), P(f, f.len / 2.0, top, 0)]
	if lod == 2:
		poly("", "plain", p, f.n, BONE)
	else:
		mason_gable(f, y, top, ASHLAR)


## Gallery beside an arm, on local +x: a wooden floor with arches in front of the wall, and its own roof.
func _gallery(x0: float, x1: float, z0: float, z1: float, ends: bool) -> void:
	var y := F2
	arcade(Vector3(x1, y, z1), Vector3(x1, y, z0), 3.4)
	if ends:
		arcade(Vector3(x0, y, z1), Vector3(x1, y, z1), 3.4)
	if lod < 2:
		block("plain", x0, x1 + 0.12, y - 0.3, y, z0, z1 + 0.1, BEAM_B, BEAM_B.lightened(0.15))
		poly("", "plain", [Vector3(x0, y - 0.3, z0), Vector3(x1, y - 0.3, z0), Vector3(x1, y - 0.3, z1), Vector3(x0, y - 0.3, z1)], Vector3.DOWN, BEAM_B.darkened(0.45))
	if lod == 0:
		for k in 3:
			var z := lerpf(z0 + 0.6, z1 - 0.4, k / 2.0)
			timber(Vector3(x1 - 0.5, y - 0.45, z), Vector3(x1 + 0.28, y - 0.45, z), 0.26)
	var p := [Vector3(x1 + 0.4, 7.5, z1 + 0.35), Vector3(x1 + 0.4, 7.5, z0), Vector3(x0 - 0.1, 8.75, z0), Vector3(x0 - 0.1, 8.75, z1 + 0.35)]
	var out := Vector3(1.2, x1 - x0, 0)
	laid(Rect2(WINE_ROOF.position, WINE_ROOF.size * Vector2(1, 0.6)), "contractsolid", p, out, 3.8, Color.WHITE, MAROON_F)
	if lod < 2:
		var d := Vector3(0, -0.24, 0)
		poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], Vector3(1, 0, 0), BEAM_B)
		poly("", "plain", [p[0] + d, p[3] + d, p[3], p[0]], Vector3(0, 0, 1), BEAM_B)
		poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), -out, BEAM_B.darkened(0.45))


## Arm to the left; local +z looks to -x, local +x to the front.
func _west() -> void:
	var h := 3.7
	var z1 := 7.2
	var f := room(-h, h, 1.0, z1)
	mason(f[0], 0.0, EAVE, ASHLAR)
	mason(f[1], 0.0, EAVE, ASHLAR)
	mason(f[3], 0.0, EAVE, ASHLAR)
	_stone_gable(f[0], EAVE, RIDGE)
	_roof(h, 0.5, z1, EAVE, RIDGE, true)
	for u: float in [1.9, 5.5]:
		on_ct(LANCET_B, f[0], u, 1.2, 1.4)
		on_ct(LANCET_B, f[0], u, 5.2, 1.4)
	on_ct(LANCET_B, f[0], h, 8.7, 1.3)
	for u: float in [1.6, 4.4]:
		on_ct(LANCET_BAR, f[3], u, 1.2, 1.4)
		on_ct(LANCET_B, f[3], u, 5.0, 1.4)
	if lod == 0:
		stepped_pier(f[0], h, 4.6, 1.0, 0.7)
	at_place(-3.2, 4.9, 270, _dormer)
	at_place(3.2, 4.9, 90, _dormer)
	if lod == 0:
		stepped_pier(f[0], 0.45, 6.0, 0.8, 0.6)
		stepped_pier(f[0], 2 * h - 0.45, 6.0, 0.8, 0.6)
		stepped_pier(f[3], 0.5, 6.0, 0.7, 0.5)
	# Gallery over the arches, to the front
	_gallery(h, 5.75, 2.55, z1 - 0.1, true)
	for u: float in [1.5, 3.6]:
		on_ct(LANCET_B, f[1], u, 1.4, 1.2)
	on_ct(LANCET_B, f[1], 2.5, 4.7, 1.2)
	banner_k(Vector3(5.6, 4.3, z1), Vector3(0.5, 0, 1).normalized())
	creeper(f[3], 5.6, 0.0, 1.4, 0.1, 4.0)


## Arm to the back; local +z looks to -z, local +x to -x.
func _north() -> void:
	var h := 3.7
	var z1 := 7.2
	var f := room(-h, h, 1.0, z1)
	for i: int in [0, 1, 3]:
		mason(f[i], 0.0, EAVE, ASHLAR)
	_stone_gable(f[0], EAVE, RIDGE)
	_roof(h, 0.5, z1, EAVE, RIDGE, true)
	on_ct(LANCET_B, f[0], h, 8.7, 1.3)
	for u: float in [2.0, 5.4]:
		on_ct(LANCET_B, f[0], u, 5.0, 1.4)
	on_ct(ROUND_GATE, f[0], h, 0.55, 2.4)
	if lod < 2:
		for k in 2 if lod == 0 else 1:
			block("plain", -1.3, 1.3, -1.2, 0.55 - 0.27 * k, z1, z1 + 0.3 + 0.28 * k, BONE.darkened(0.1), BONE_L)
	for s: float in [-1.0, 1.0]:
		if lod == 0:
			stepped_pier(f[0], h + 2.1 * s, 6.2, 0.8, 0.55)
		at_place(3.2 * s, 4.9, 90.0 * s, _dormer)
		arm_lamp(f[0], h + 1.45 * s, 2.3)
	for u: float in [1.9, 4.8]:
		on_ct(LANCET_B, f[1], u, 1.3, 1.4)
		on_ct(LANCET_B, f[1], u, 5.0, 1.4)
	creeper(f[1], 3.4, 0.0, 1.4, 0.1, 4.6)
	if lod == 0:      # cellar doors, a barrel, pots and a bench along the walls
		cellar(f[1], 1.0, 2.6, 1.4, 1.0)
		barrel(Vector3(h + 0.7, -0.3, 3.3), 0.42, 1.35)
		bench(Vector3(h + 0.55, 0.0, 1.9), 0.6, 1.5)
		for v: Array in [[1.7, z1 + 0.32], [-1.7, z1 + 0.32]]:
			pot(Vector3(v[0], 0.0, v[1]), 1.2)
		stepped_pier(f[1], 0.45, 6.0, 0.7, 0.5)
		stepped_pier(f[1], f[1].len - 0.5, 6.0, 0.7, 0.5)
	# Gallery to the right side of the house, over a terrace with an awning
	at_place(0, 0, 0, func() -> void:
		var from := tris.size()
		_gallery(h, 5.45, 2.8, z1 - 0.1, true)
		for i in range(from, tris.size()):      # the same gallery on the other side
			tris[i].p = tris[i].p.map(func(v: Vector3) -> Vector3: return Vector3(-v.x, v.y, v.z))
			tris[i].p.reverse()
			tris[i].uv.reverse()
			if tris[i].has("ao"):
				tris[i].ao.reverse()
			tris[i].n.x *= -1.0)
	on_ct(LANCET_B, f[3], 3.0, 4.7, 1.2)
	on_ct(LANCET_B, f[3], 3.9, 1.6, 1.2)
	if lod < 2:
		cloth_k(RUST_CLOTH, f[3], 0.4, 3.6, 4.0, 1.9, 1.0)
	block("plain", -5.5, -h, ROOT, 0.9, 2.8, z1 - 0.1, BONE.darkened(0.08), BONE_L.darkened(0.06))
	stone_rail(Vector3(-5.35, 0.9, z1 - 0.3), Vector3(-5.35, 0.9, 3.6))
	stone_rail(Vector3(-5.35, 0.9, z1 - 0.3), Vector3(-h, 0.9, z1 - 0.3))
	for z: float in [z1 - 0.3]:
		block("plain", -5.7, -5.0, ROOT, F2 - 0.3, z - 0.35, z + 0.35, BONE.darkened(0.04), BONE_L)
	banner_k(Vector3(-5.4, 4.3, z1), Vector3(-0.5, 0, 1).normalized())


func _dormer() -> void:
	guild_dormer(1.5, 9.0, 10.6, 11.7, 1.9, ONE_PANE, WINE_ROOF, MAROON_F, 0.9)


## Arm to the front: arches of stone, a gallery, a timber gable.
func _south() -> void:
	var a := -2.5
	var b_ := 3.4
	var m := (a + b_) / 2.0
	var h := (b_ - a) / 2.0
	var z1 := 6.5
	# Stone floor under the whole front
	block("plain", -7.1, b_, ROOT, 0.9, 3.6, 5.75, BONE.darkened(0.08), BONE_L.darkened(0.06))
	var f := frame(Vector2(-7.1, 5.75), Vector2(b_, 5.75), Vector2.ZERO)
	stone_arches(f, 0.45, f.len - 0.9, 0.9, F2 - 0.25, 4)
	for u: float in [0.0, f.len - 0.45]:
		var p := P(f, u, 0, 0)
		block("plain", p.x, p.x + 0.9, ROOT, F2 - 0.2, 4.9, 6.0, BONE.darkened(0.04), BONE_L)
	if lod < 2:      # a few steps down from the arches
		for k in 3 if lod == 0 else 1:
			block("plain", -2.35, -0.05, -1.2, 0.85 - 0.28 * k, 5.6, 6.35 + 0.42 * k, BONE.darkened(0.1), BONE_L)
	var inner := room(a, b_ - 0.2, 0.5, 4.6)
	for i: int in [0, 1, 3]:
		mason(inner[i], 0.0, EAVE - 0.4, ASHLAR)
	for u: float in [1.6, 4.1]:
		on_ct(LANCET_B, inner[0], u, 1.4, 1.2)
		on_ct(LANCET_B, inner[0], u, 4.8, 1.2)
	# Gallery that stands out over the arches
	var g := F2
	if lod < 2:
		block("plain", a - 0.1, b_ + 0.1, g - 0.35, g, 4.5, z1 + 0.05, BEAM_B, BEAM_B.lightened(0.15))
		poly("", "plain", [Vector3(a, g - 0.35, 4.5), Vector3(b_, g - 0.35, 4.5), Vector3(b_, g - 0.35, z1), Vector3(a, g - 0.35, z1)], Vector3.DOWN, BEAM_B.darkened(0.45))
	arcade(Vector3(a, g, z1), Vector3(b_, g, z1), 3.5)
	arcade(Vector3(b_, g, z1), Vector3(b_, g, 4.5), 3.5)
	arcade(Vector3(a, g, 5.75), Vector3(a, g, z1), 3.5)
	at_place(m, 0, 0, func() -> void:
		var w := room(-h, h, 0.5, z1)[0]
		var y := 7.85
		if lod < 2:
			shaped(TIMBER_HEAD, "contractsolid", [P(w, 0, y, 0), P(w, w.len, y, 0), P(w, h, 12.0, 0)], [Vector2(2, 95), Vector2(110, 95), Vector2(57, 4)], w.n)
			timber(P(w, -0.1, y, 0.06), P(w, w.len + 0.1, y, 0.06), 0.4)
			poly("", "plain", [Vector3(-h, y, 4.4), Vector3(h, y, 4.4), Vector3(h, y, z1), Vector3(-h, y, z1)], Vector3.DOWN, BEAM_B.darkened(0.4))
		else:
			poly("", "plain", [P(w, 0, y, 0), P(w, w.len, y, 0), P(w, h, 12.0, 0)], w.n, PLASTER_C)
		_roof(h, 0.5, z1 + 0.1, 8.0, 12.3, false)
		if lod == 0:
			spike(Vector3(0, 12.3, z1 + 0.2), 1.9)
			for k in 4:
				var u := lerpf(-h + 0.5, h - 0.5, k / 3.0)
				timber(Vector3(u, g - 0.5, z1 - 0.5), Vector3(u, g - 0.5, z1 + 0.25), 0.28)
		at_place(2.5, 4.2, 90, func() -> void: guild_dormer(1.4, 8.4, 9.8, 10.8, 1.5, ONE_PANE, WINE_ROOF, MAROON_F, 0.8))
		at_place(-1.0, 4.4, 0, func() -> void: _stack(8.8, 12.6)))
	creeper(inner[1], 0.6, 0.0, 1.3, 0.1, 3.4)


func _stack(y0: float, y1: float) -> void:
	for f in room(-0.42, 0.42, -0.42, 0.42):
		mason(f, y0, y1, ASHLAR)
	slab(Vector3(0, y1 - 0.1, 0), 0.56, 0.35, BONE_L)


## The corner between the front and the gate: a gallery with a roof of its own over a shop with an awning.
func _nook() -> void:
	var x := 5.1
	var z0 := 2.7
	var z1 := 5.6
	block("plain", 3.4, x, ROOT, 0.9, z0, z1, BONE.darkened(0.08), BONE_L.darkened(0.06))
	_gallery_at(3.3, x, z0 - 0.2, z1)
	stone_rail(Vector3(x - 0.15, 0.9, z1 - 0.4), Vector3(x - 0.15, 0.9, z0))
	block("plain", x - 0.75, x + 0.1, ROOT, F2 - 0.3, z1 - 0.75, z1 + 0.1, BONE.darkened(0.04), BONE_L)
	var w := frame(Vector2(3.4, z1 - 0.6), Vector2(3.4, z0), Vector2.ZERO)
	mason(w, 0.0, F2, ASHLAR)
	if lod < 2:
		cloth_k(RUST_CLOTH, w, 0.2, w.len - 0.1, 4.0, 1.95, 1.0)
	on_ct(NAILED_DOOR_, w, 1.2, 0.9, 1.1, 0.06, 2.0)


const NAILED_DOOR_ := Rect2(214, 345, 44, 82)


func _gallery_at(x0: float, x1: float, z0: float, z1: float) -> void:
	_gallery(x0, x1, z0, z1, true)
	for k in 3 if lod == 0 else 0:      # small flags between the arches
		var z := lerpf(z0 + 0.6, z1 - 0.55, k / 2.0)
		var p := Vector3(x1 + 0.1, 5.75, z)
		ct_(DAGGER_FLAG, [p + Vector3(0, 0, 0.27), p - Vector3(0, 0, 0.27), p + Vector3(0, 1.2, -0.27), p + Vector3(0, 1.2, 0.27)], Vector3(1, 0, 0), false, true)


## Arm with the gate; local +z looks to +x, local +x to the back.
func _east() -> void:
	var h := 2.75
	var z1 := 5.2
	var y := 1.6
	var f := room(-h, h, 0.5, z1)
	for i: int in [0, 1, 3]:
		mason(f[i], 0.0, 8.6, ASHLAR)
	_roof(h, 0.5, z1, 8.6, 13.0, true)
	var p := [P(f[0], 0, 8.6, 0), P(f[0], 2 * h, 8.6, 0), P(f[0], h, 12.7, 0)]
	if lod == 2:
		poly("", "plain", p, f[0].n, PLASTER_C)
		poly("", "plain", [P(f[0], h - 1.6, y, 0.06), P(f[0], h + 1.6, y, 0.06), P(f[0], h + 1.6, 4.4, 0.06), P(f[0], h - 1.6, 4.4, 0.06)], f[0].n, BEAM_B)
		poly("", "plain", [P(f[0], h - 1.6, 5.5, 0.06), P(f[0], h + 1.6, 5.5, 0.06), P(f[0], h + 1.6, 8.0, 0.06), P(f[0], h - 1.6, 8.0, 0.06)], f[0].n, Color("c98a48"))
	else:
		shaped(LAMP_END, "contractsolid", p, [Vector2(4, 94), Vector2(92, 94), Vector2(50, 4)], f[0].n)
		ct_(TRIPLE_LIGHT, [P(f[0], h - 1.85, 5.35, 0.05), P(f[0], h + 1.85, 5.35, 0.05), P(f[0], h + 1.85, 8.45, 0.05), P(f[0], h - 1.85, 8.45, 0.05)], f[0].n)
		ct_(TWIN_GATE, [P(f[0], h - 1.95, y, 0.06), P(f[0], h + 1.95, y, 0.06), P(f[0], h + 1.95, 5.05, 0.06), P(f[0], h - 1.95, 5.05, 0.06)], f[0].n)
		timber(P(f[0], -0.1, 8.6, 0.08), P(f[0], 2 * h + 0.1, 8.6, 0.08), 0.36)
		# Balcony under the windows
		block("plain", -2.05, 2.05, 4.75, 5.1, z1, z1 + 0.65, BONE.darkened(0.08), BONE_L)
		stone_rail(Vector3(-2.0, 5.1, z1 + 0.5), Vector3(2.0, 5.1, z1 + 0.5), 0.75)
	for s: float in [-1.0, 1.0]:
		stepped_pier(f[0], h + (h - 0.35) * s, 6.6, 0.75, 0.6)
		arm_lamp(f[0], h + 2.0 * s, 2.9)
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			timber(Vector3(1.7 * s, 4.3, z1), Vector3(1.7 * s, 4.75, z1 + 0.55), 0.26)
	# Wide stairs between two rails
	var m := 5 if lod == 0 else 2 if lod == 1 else 1
	for k in m:
		block("plain", -2.1, 2.1, -1.2, y - y * k / m, z1 - 0.1, z1 + 0.75 + 1.6 * k / m, BONE.darkened(0.12), BONE_L.darkened(0.03 * (k % 2)))
	for s: float in [-1.0, 1.0] if lod < 2 else []:
		var a := Vector3(2.25 * s, 0, z1 + 0.6)
		var e := Vector3(2.25 * s, 0, z1 + 2.2)
		stone_rail(a + Vector3(0, y, 0), e + Vector3(0, 0.2, 0), 0.85)
		poly("", "plain", [a - Vector3(-0.2 * s, 1.5, 0), e - Vector3(-0.2 * s, 1.5, 0), e + Vector3(0.2 * s, 0.25, 0), a + Vector3(0.2 * s, y + 0.05, 0)], Vector3(s, 0, 0), BONE.darkened(0.1))
		block("plain", e.x - 0.32, e.x + 0.32, -2.0, 1.25, e.z - 0.3, e.z + 0.32, BONE, BONE_L)
		if lod == 0:
			leaf = 1.0
			pole(e + Vector3(0, 1.25, 0), e + Vector3(0, 1.65, 0), 0.22, 0.42, 5, Color("6f8f45"))
			pole(e + Vector3(0, 1.65, 0), e + Vector3(0, 2.15, 0), 0.42, 0.05, 5, Color("7f9f50"))
			leaf = 0.0


func _tower() -> void:
	var f := room(-T, T, -T, T)
	for i in 4:
		mason(f[i], 9.0, 15.4, ASHLAR)
		on_ct(CLOCK_, f[i], T, 12.75, 2.2, 0.1)
	if lod < 2:
		for i in 4:
			c_(CORBEL_TABLE, [P(f[i], 0, 14.7, 0.05), P(f[i], 2 * T, 14.7, 0.05), P(f[i], 2 * T, 15.4, 0.4), P(f[i], 0, 15.4, 0.4)], f[i].n + Vector3.DOWN * 0.3)
	slab(Vector3(0, 15.4, 0), T + 0.42, 0.4, BONE_L)
	# Room of the bells, open on four sides
	var r := T - 0.1
	var y0 := 15.8
	var y1 := 19.0
	var g := room(-r, r, -r, r)
	for i in 4:
		if lod == 2:
			poly("", "plain", [P(g[i], 0, y0, 0), P(g[i], 2 * r, y0, 0), P(g[i], 2 * r, y1, 0), P(g[i], 0, y1, 0)], g[i].n, BONE)
			continue
		stone_arches(g[i], 0.1, 2 * r - 0.1, y0, y1, 1)
		ct_(BALUSTRADE, [P(g[i], 0.2, y0, -0.2), P(g[i], 2 * r - 0.2, y0, -0.2), P(g[i], 2 * r - 0.2, y0 + 0.75, -0.2), P(g[i], 0.2, y0 + 0.75, -0.2)], g[i].n)
	if lod == 0:
		var b_ := Vector3(0, y0 + 1.0, 0)
		pole(b_, b_ + Vector3(0, 0.95, 0), 0.72, 0.42, 7 if lod == 0 else 4, Color("8d7444"))
		pole(b_ + Vector3(0, 0.95, 0), b_ + Vector3(0, 1.3, 0), 0.42, 0.1, 7 if lod == 0 else 4, Color("a68a55"))
	# Spire that flares at its foot, with four small ones
	var o := r + 0.42
	var rows := [[o, y1], [o * 0.66, y1 + 1.5], [0.32, y1 + 6.0]] if lod == 0 else [[o, y1], [0.3, y1 + 6.0]]
	for k in rows.size() - 1:
		for i in 4:
			var q := func(j: int, v: Array) -> Vector3: return Vector3(v[0] * [-1, 1, 1, -1][j % 4], v[1], v[0] * [1, 1, -1, -1][j % 4])
			var p := [q.call(i, rows[k]), q.call(i + 1, rows[k]), q.call(i + 1, rows[k + 1]), q.call(i, rows[k + 1])]
			var out: Vector3 = g[i].n + Vector3.UP * 0.4
			if lod == 2:
				poly("", "plain", p, out, MAROON_F)
			else:
				ct_(Rect2(WINE_ROOF.position, WINE_ROOF.size * Vector2(1.0 if k == 0 else 0.6, 0.45 if k == 0 else 1.0)), p, out)
			if lod == 0:
				pole(p[0], p[3], 0.1, 0.08, 3, MAROON_F.lightened(0.12))
	if lod < 2:
		poly("", "plain", [Vector3(-o, y1, o), Vector3(o, y1, o), Vector3(o, y1, -o), Vector3(-o, y1, -o)], Vector3.DOWN, BONE.darkened(0.35))
		for i in 4:
			var p := Vector3((r + 0.1) * [-1, 1, 1, -1][i], y1 - 0.2, (r + 0.1) * [1, 1, -1, -1][i])
			pole(p, p + Vector3(0, 2.7, 0), 0.5, 0.0, 4, MAROON_F.lightened(0.04))
			if lod == 0:
				bud(p + Vector3(0, 2.75, 0), 0.13, COPPER_R)
				at_place(0, 0, 90.0 * i, _spire_window)
	var t := Vector3(0, y1 + 5.8, 0)
	pole(t, t + Vector3(0, 0.9, 0), 0.4, 0.12, 4, COPPER_R)
	if lod < 2:
		pole(t + Vector3(0, 0.8, 0), t + Vector3(0, 3.4, 0), 0.09, 0.03, 3, COPPER_R)
	if lod == 0:      # weather vane
		bud(t + Vector3(0, 1.05, 0), 0.22, COPPER_R.lightened(0.1))
		pole(t + Vector3(-0.95, 2.5, 0), t + Vector3(0.95, 2.5, 0), 0.05, 0.05, 3, COPPER_R)
		pole(t + Vector3(-0.8, 2.5, 0), t + Vector3(-1.3, 2.5, 0), 0.2, 0.0, 3, COPPER_R)
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [t + Vector3(0.45, 2.5, 0), t + Vector3(1.05, 2.8, 0), t + Vector3(0.9, 2.5, 0), t + Vector3(1.05, 2.2, 0)], Vector3(0, 0, s), COPPER_R.lightened(0.08))
		for d: Vector3 in [Vector3(0.45, 0, 0), Vector3(0, 0, 0.45)]:
			pole(t + Vector3(0, 1.7, 0) - d, t + Vector3(0, 1.7, 0) + d, 0.05, 0.05, 3, COPPER_R)


## Small window at the foot of the spire.
func _spire_window() -> void:
	at_place(0, 1.65, 0, func() -> void: guild_dormer(0.75, 19.5, 20.35, 20.95, 0.6, ONE_PANE, WINE_ROOF, MAROON_F))


## Flag of the house on a slanting pole, away from a corner.
func banner_k(at: Vector3, d: Vector3) -> void:
	if lod == 2:
		return
	var e := at + d * 0.55 + Vector3(0, 0.3, 0)
	pole(at - d * 0.4, e, 0.07, 0.06, 3, BEAM_B)
	var s := d.cross(Vector3.UP).normalized() * 0.42
	ct_(DAGGER_FLAG, [e - s - Vector3(0, 2.1, 0), e + s - Vector3(0, 2.1, 0), e + s, e - s], d, false, true)
