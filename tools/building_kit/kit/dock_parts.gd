class_name DockParts
extends InnParts
## Drawn for one tile and enlarged to two at the end (`grow`), a little less in height.
## Air docks: airships, a ship with sails, cranes, piers of planks between iron, towers of stone and iron, pipes, tents, wrecks.
## Mostly pictures on simple shapes (tools/make_dock_layers.py), because so many small things stand on them. The pirates' flag is plain.

const ARCH_CRANE := Rect2(0, 0, 160, 128)          # foot at the right, hook at the left; pale, to be tinted
const COPPER_CRANE := Rect2(160, 0, 112, 112)      # foot at the left, hook at the right
const GEARS := Rect2(272, 0, 96, 80)
const PIPES := Rect2(368, 0, 80, 128)
const PIPES_2 := Rect2(448, 0, 64, 128)
const BALLOON := Rect2(0, 128, 128, 128)
const SHIP_SIDE := Rect2(128, 128, 128, 64)
const STERN := Rect2(256, 128, 64, 64)
const MAIN_SAIL := Rect2(320, 128, 96, 112)
const JIBS := Rect2(416, 128, 96, 112)
const WRECK := Rect2(0, 256, 160, 96)
const BARS := Rect2(160, 256, 128, 40)
const KNEE := Rect2(288, 256, 96, 64)
const SCREW := Rect2(384, 256, 48, 48)
const ANCHOR := Rect2(432, 256, 32, 80)
const CHAIN := Rect2(464, 256, 16, 80)
const WEATHER_VANE := Rect2(480, 256, 32, 56)
const MOORING := Rect2(256, 192, 64, 64)
const PIER := Rect2(128, 192, 128, 64)
const LAMP_GLASS := Rect2(160, 296, 96, 48)
const RIVETS := Rect2(0, 352, 256, 24)
const IRON_STONE := Rect2(0, 376, 96, 128)
const IRON_WINDOW := Rect2(96, 376, 96, 128)
const STRIPED := Rect2(256, 344, 80, 54)
const STRIPED_DOOR := Rect2(336, 336, 64, 64)
const PLAIN_TENT := Rect2(256, 400, 80, 46)
const PLAIN_DOOR := Rect2(336, 400, 64, 64)
const PILE_ENDS := Rect2(192, 376, 64, 64)
const PILE_SIDE := Rect2(192, 440, 64, 64)
const COIL_ := Rect2(400, 336, 32, 32)
const TRESTLE := Rect2(256, 448, 80, 64)
const BOILER := Rect2(400, 368, 112, 96)
const PALE_PLANKS := Rect2(336, 464, 48, 48)
const GRASS_ := Color("8ea552")
const DIRT := Color("b0906a")
const IRON_ := Color("868c94")
const COPPER_ := Color("bb7044")


## Enlarges everything built so far. Repeating surfaces keep the size of their stones.
func grow(wide: float, high: float) -> void:
	var k := Vector3(wide, high, wide)
	for t in tris:
		t.p = t.p.map(func(v: Vector3) -> Vector3: return v * k)
		t.n = (t.n / k).normalized()
		if t.layer in [LAYER.fieldstone, LAYER.paving, LAYER.wood, LAYER.plaster]:
			t.uv = t.uv.map(func(v: Vector2) -> Vector2: return v * (wide + high) / 2.0)


func d_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "docksolid" if solid else "dock", col)


func on_d(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.05, solid := false) -> void:
	on_wall(cell, f, u - w / 2.0, u + w / 2.0, y0, y1, d, "docksolid" if solid else "dock")


## Upright board from a to b_ (bottom corners), seen from both sides.
func board(cell: Rect2, a: Vector3, b_: Vector3, h: float, col := Color.WHITE) -> void:
	d_(cell, [a, b_, b_ + Vector3(0, h, 0), a + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), false, true, col)


func meadow(radii: Array, dirt: float, at := Vector2.ZERO) -> void:
	var line := PackedVector2Array()
	for i in radii.size():
		var p := polar(O_C, radii[i], 360.0 * i / radii.size() + 11.0)
		line.append(Vector2(clampf(p.x, -3.95, 3.95), clampf(p.z, -3.95, 3.95)))
	yard(line, 0.04, "plain", GRASS_, Color("8d7650"))
	if dirt > 0.0:
		var n := 9 if lod == 0 else 6
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(at, dirt * (0.9 + 0.14 * (i % 2)), 360.0 * i / n, 0.07)), Vector3.UP, DIRT)


## Balloon along x with its ship below; the nose looks along +X. Around the origin, `low`: height of the keel under it.
func airship(k: float, tint: Color) -> void:
	var n := 10 if lod == 0 else 6 if lod == 1 else 4
	var rows := [[-1.5, 0.10], [-0.95, 0.44], [-0.15, 0.62], [0.65, 0.54], [1.2, 0.30], [1.45, 0.06]] if lod == 0 else [[-1.5, 0.12], [-0.4, 0.60], [0.7, 0.50], [1.45, 0.08]] if lod == 1 else [[-1.5, 0.1], [0.0, 0.62], [1.45, 0.1]]
	for i in rows.size() - 1:
		for j in n:
			var a := TAU * (j + 0.5) / n
			var z := TAU * (j + 1.5) / n
			var at := func(q: Array, t: float) -> Vector3: return Vector3(q[0], cos(t) * float(q[1]), sin(t) * float(q[1])) * k
			var p := [at.call(rows[i], a), at.call(rows[i + 1], a), at.call(rows[i + 1], z), at.call(rows[i], z)]
			var out := Vector3(0.0, cos((a + z) / 2), sin((a + z) / 2)) + Vector3((float(rows[i][1]) - float(rows[i + 1][1])) * 0.9, 0, 0)
			d_(BALLOON, p, out, true, false, tint)
	if lod == 2:
		return
	for q: Array in [[Vector3(0, 1, 0)], [Vector3(0, 0, 1)], [Vector3(0, 0, -1)]]:     # fins
		var u: Vector3 = q[0]
		var p := [Vector3(-1.05, 0, 0) + u * 0.36, Vector3(-1.45, 0, 0) + u * 0.12, Vector3(-1.75, 0, 0) + u * 0.62, Vector3(-1.4, 0, 0) + u * 0.70]
		d_(PALE_PLANKS, p.map(func(v: Vector3) -> Vector3: return v * k), u.cross(Vector3.RIGHT), false, true)
	_gondola(k)


func _gondola(k: float) -> void:
	var y := -1.05
	var s := [[-0.62, 0.17, 0.16], [0.25, 0.20, 0.12], [0.72, 0.02, 0.24]]     # x, half width, height of the rim
	for i in 2:
		for z: float in [-1.0, 1.0]:
			var p := [Vector3(s[i][0], y - 0.16, 0.05 * z), Vector3(s[i + 1][0], y - (0.16 if i == 0 else -0.02), 0.03 * z), Vector3(s[i + 1][0], y + s[i + 1][2], s[i + 1][1] * z), Vector3(s[i][0], y + s[i][2], s[i][1] * z)]
			d_(SHIP_SIDE, p.map(func(v: Vector3) -> Vector3: return v * k), Vector3(0.1, -0.2, z), true)
	poly("", "plain", [Vector3(-0.62, y + 0.1, 0.17) * k, Vector3(0.25, y + 0.07, 0.2) * k, Vector3(0.72, y + 0.2, 0.0) * k, Vector3(0.25, y + 0.07, -0.2) * k, Vector3(-0.62, y + 0.1, -0.17) * k], Vector3.UP, LOG.lightened(0.15))
	poly("", "plain", [Vector3(-0.62, y - 0.16, 0.05) * k, Vector3(-0.62, y - 0.16, -0.05) * k, Vector3(-0.62, y + 0.16, -0.17) * k, Vector3(-0.62, y + 0.16, 0.17) * k], Vector3(-1, 0, 0), LOG)
	for z: float in [-0.19, 0.19]:     # ropes up to the balloon
		var c := Rect2(MOORING.position, MOORING.size)
		d_(c, [Vector3(0.6, -0.42, z * 1.8) * k, Vector3(-0.6, -0.42, z * 1.8) * k, Vector3(-0.35, y + 0.1, z) * k, Vector3(0.35, y + 0.1, z) * k], Vector3(0, 0, z), false, true)
	if lod == 0:
		for f in room(-0.5, -0.16, -0.13, 0.13):
			d_(part_of(STERN, 0.0, 0.62), [P(f, 0, y + 0.08, 0) * k, P(f, f.len, y + 0.08, 0) * k, P(f, f.len, y + 0.36, 0) * k, P(f, 0, y + 0.36, 0) * k], f.n, true)
		poly("", "plain", [Vector3(-0.54, y + 0.37, 0.17) * k, Vector3(-0.12, y + 0.37, 0.17) * k, Vector3(-0.12, y + 0.37, -0.17) * k, Vector3(-0.54, y + 0.37, -0.17) * k], Vector3.UP, LOG_D)
	d_(SCREW, [Vector3(-0.72, y - 0.22, 0.24) * k, Vector3(-0.72, y - 0.22, -0.24) * k, Vector3(-0.72, y + 0.26, -0.24) * k, Vector3(-0.72, y + 0.26, 0.24) * k], Vector3(-1, 0, 0), false, true)


## Ship with sails that hangs in the air, bow along +X, around the origin; about 3 long and 2.6 high for k = 1.
func sky_ship(k: float) -> void:
	var s := [[-1.15, 0.34, 0.42, -0.10], [-0.45, 0.40, 0.20, -0.34], [0.45, 0.36, 0.20, -0.32], [1.2, 0.03, 0.42, 0.10]]     # x, half width, rim, keel
	if lod == 2:
		s = [s[0], s[1], s[3]]
	for i in s.size() - 1:
		for z: float in [-1.0, 1.0]:
			var p := [Vector3(s[i][0], s[i][3], 0.06 * z), Vector3(s[i + 1][0], s[i + 1][3], 0.03 * z), Vector3(s[i + 1][0], s[i + 1][2], s[i + 1][1] * z), Vector3(s[i][0], s[i][2], s[i][1] * z)]
			d_(SHIP_SIDE, p.map(func(v: Vector3) -> Vector3: return v * k), Vector3(0.12 * (i - 1), -0.25, z), true)
		poly("", "plain", [Vector3(s[i][0], s[i][2] - 0.1, s[i][1]) * k, Vector3(s[i + 1][0], s[i + 1][2] - 0.1, s[i + 1][1]) * k, Vector3(s[i + 1][0], s[i + 1][2] - 0.1, -s[i + 1][1]) * k, Vector3(s[i][0], s[i][2] - 0.1, -s[i][1]) * k], Vector3.UP, LOG.lightened(0.18))
	d_(STERN, [Vector3(-1.17, -0.12, -0.16) * k, Vector3(-1.17, -0.12, 0.16) * k, Vector3(-1.17, 0.46, 0.36) * k, Vector3(-1.17, 0.46, -0.36) * k], Vector3(-1, 0, 0), true)
	d_(MAIN_SAIL, [Vector3(0.2, 0.25, 0.02) * k, Vector3(-1.15, 0.25, -0.12) * k, Vector3(-1.15, 1.75, -0.12) * k, Vector3(0.2, 1.75, 0.02) * k], Vector3(0, 0, 1), false, true)
	d_(JIBS, [Vector3(1.6, 0.4, 0.0) * k, Vector3(0.22, 0.25, 0.0) * k, Vector3(0.22, 1.75, 0.0) * k, Vector3(1.6, 1.75, 0.0) * k], Vector3(0, 0, 1), false, true)
	pole(Vector3(0.12, 0.1, 0) * k, Vector3(0.12, 2.1, 0) * k, 0.045 * k, 0.025 * k, 4 if lod == 0 else 3, SHED)
	if lod > 0:
		return
	pole(Vector3(1.05, 0.36, 0) * k, Vector3(1.7, 0.56, 0) * k, 0.04 * k, 0.02 * k, 3, SHED)
	for x: float in [-0.6, 0.35]:     # screws under the keel
		d_(SCREW, [Vector3(x - 0.2, -0.46, 0.2) * k, Vector3(x + 0.2, -0.46, 0.2) * k, Vector3(x + 0.2, -0.46, -0.2) * k, Vector3(x - 0.2, -0.46, -0.2) * k], Vector3.DOWN, false, true)
		pole(Vector3(x, -0.46, 0) * k, Vector3(x, -0.3, 0) * k, 0.025, 0.025, 3, IRON_)
	pole(Vector3(-1.12, 0.4, 0) * k, Vector3(-1.12, 0.95, 0) * k, 0.02, 0.02, 3, SHED)
	poly("", "plain", [Vector3(-1.12, 0.68, 0) * k, Vector3(-1.5, 0.64, 0.06) * k, Vector3(-1.5, 0.9, 0.06) * k, Vector3(-1.12, 0.94, 0) * k], Vector3(0, 0, 1), Color("3a3c42"))     # plain dark flag
	poly("", "plain", [Vector3(-1.12, 0.68, 0) * k, Vector3(-1.5, 0.64, 0.06) * k, Vector3(-1.5, 0.9, 0.06) * k, Vector3(-1.12, 0.94, 0) * k], Vector3(0, 0, -1), Color("32343a"))


## Pier on a knee, from the origin along +Z.
func pier_(l: float, w: float, y: float, hang := Rect2()) -> void:
	d_(PIER, [Vector3(w, y, 0), Vector3(w, y, l), Vector3(-w, y, l), Vector3(-w, y, 0)], Vector3.UP, true)
	if lod == 2:
		return
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(w * s, y - 0.16, 0), Vector3(w * s, y - 0.16, l), Vector3(w * s, y, l), Vector3(w * s, y, 0)], Vector3(s, 0, 0), IRON_)
	poly("", "plain", [Vector3(-w, y - 0.16, l), Vector3(w, y - 0.16, l), Vector3(w, y, l), Vector3(-w, y, l)], Vector3(0, 0, 1), IRON_.lightened(0.08))
	d_(KNEE, [Vector3(0, y - 1.15, 0), Vector3(0, y - 1.15, l * 0.8), Vector3(0, y - 0.12, l * 0.8), Vector3(0, y - 0.12, 0)], Vector3(1, 0, 0), false, true)
	if lod == 0:
		poly("", "plain", [Vector3(w, y - 0.16, 0), Vector3(w, y - 0.16, l), Vector3(-w, y - 0.16, l), Vector3(-w, y - 0.16, 0)], Vector3.DOWN, LOG_D.darkened(0.2))
		for s: float in [-1.0, 1.0]:
			bollard(Vector3(w * 0.62 * s, y, l - 0.2), 0.1)
	if hang.size.x > 0.0:
		d_(hang, [Vector3(-hang.size.x / 110.0, y - 0.95, l + 0.03), Vector3(hang.size.x / 110.0, y - 0.95, l + 0.03), Vector3(hang.size.x / 110.0, y - 0.05, l + 0.03), Vector3(-hang.size.x / 110.0, y - 0.05, l + 0.03)], Vector3(0, 0, 1), false, true)


func bollard(at: Vector3, r: float) -> void:
	if lod == 0:
		pole(at, at + Vector3(0, r * 2.4, 0), r * 0.8, r * 1.15, 4, Color("565a62"), true)


## Round deck of n sides around a tower, with an iron rail; gaps: sides without a rail.
func ring_deck(c: Vector2, r0: float, r1: float, y: float, n: int, turn: float, gaps: Array = []) -> void:
	for i in n:
		var a := 360.0 * i / n + turn
		var z := a + 360.0 / n
		d_(PIER, [polar(c, r0, a, y), polar(c, r0, z, y), polar(c, r1, z, y), polar(c, r1, a, y)], Vector3.UP, true)
		if lod == 2:
			continue
		var m := polar(O_C, 1.0, (a + z) / 2.0)
		poly("", "plain", [polar(c, r1, a, y - 0.16), polar(c, r1, z, y - 0.16), polar(c, r1, z, y), polar(c, r1, a, y)], m, IRON_)
		if lod == 0:
			poly("", "plain", [polar(c, r0, a, y - 0.5), polar(c, r0, z, y - 0.5), polar(c, r1, z, y - 0.16), polar(c, r1, a, y - 0.16)], m + Vector3.DOWN * 2.0, LOG_D)
		if not i in gaps:
			d_(part_of(BARS, 0.0, 0.5), [polar(c, r1 - 0.04, z, y), polar(c, r1 - 0.04, a, y), polar(c, r1 - 0.04, a, y + 0.5), polar(c, r1 - 0.04, z, y + 0.5)], m, false, true)


## Tapering round wall of repeating stone.
func shaft(c: Vector2, r0: float, r1: float, y0: float, y1: float, n: int, turn: float, col: Color) -> void:
	for i in n:
		var a := 360.0 * i / n + turn
		var z := a + 360.0 / n
		face("fieldstone" if lod < 2 else "plain", [polar(c, r0, z, y0), polar(c, r0, a, y0), polar(c, r1, a, y1), polar(c, r1, z, y1)], polar(O_C, 1.0, (a + z) / 2.0), col if lod < 2 else col * Color("a9a493"))


## Ridge tent around the origin, its door along +Z.
func tent_(w: float, l: float, h: float, side: Rect2, door_: Rect2) -> void:
	for s: float in [-1.0, 1.0]:
		var e := h * 0.45
		d_(side, [Vector3(w * s * 1.12, e, -l * s), Vector3(w * s * 1.12, e, l * s), Vector3(0, h, l * s), Vector3(0, h, -l * s)], Vector3(s, 0.8, 0), true)
		if lod < 2:
			d_(side, [Vector3(w * s, 0, -l * s), Vector3(w * s, 0, l * s), Vector3(w * s, e, l * s), Vector3(w * s, e, -l * s)], Vector3(s, 0, 0), true, false, Color(0.9, 0.9, 0.9))
		var r := Rect2((door_.position + Vector2.ONE) / 512.0, (door_.size - Vector2(2, 2)) / 512.0)
		var p := [Vector3(-w * s, 0, l * s), Vector3(w * s, 0, l * s), Vector3(w * s, e, l * s), Vector3(0, h, l * s), Vector3(-w * s, e, l * s)]
		poly("", "docksolid", p, Vector3(0, 0, s), Color(0.95, 0.95, 0.95), p.map(func(v: Vector3) -> Vector2: return Vector2(r.position.x + r.size.x * (0.5 + 0.5 * v.x * s / w), r.end.y - r.size.y * v.y / h)))
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			pole(Vector3(0, h - 0.05, l * s), Vector3(0, h + 0.16, l * s), 0.03, 0.02, 3, SHED)
			strand(Vector3(w * s * 1.1, h * 0.45, l * 0.9), Vector3(w * s * 1.42, 0.03, l * 0.92))


## Rope as a thin strip.
func strand(a: Vector3, b_: Vector3) -> void:
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [a, b_, b_ + Vector3(0, 0.05, 0), a + Vector3(0, 0.05, 0)], (b_ - a).cross(Vector3.UP) * s, ROPE)


## Pile of beams, along x.
func pile(l: float, w: float, h: float) -> void:
	for f in room(-l, l, -w, w):
		d_(PILE_SIDE if f.len > w * 2.05 else PILE_ENDS, [P(f, 0, 0.05, 0), P(f, f.len, 0.05, 0), P(f, f.len, h, 0), P(f, 0, h, 0)], f.n, true)
	d_(PALE_PLANKS, [Vector3(-l, h, w), Vector3(l, h, w), Vector3(l, h, -w), Vector3(-l, h, -w)], Vector3.UP, true, false, Color(1.05, 0.92, 0.8))


## Unfinished ship on blocks, bow along +X; torn: only half of it is left.
func wreck(k: float, torn: bool) -> void:
	var x0 := -0.35 if torn else -1.2
	for z: float in [-1.0, 1.0]:
		var c := WRECK if not torn else part_of(WRECK, 0.0, 0.72)
		d_(c, [Vector3(1.15, 0.15, 0.03 * z) * k, Vector3(x0, 0.10, 0.22 * z) * k, Vector3(x0, 1.15, 0.62 * z) * k, Vector3(1.35, 1.25, 0.05 * z) * k], Vector3(0.2, 0, z), false, true)
	if lod < 2:
		d_(PALE_PLANKS, [Vector3(x0, 0.42, 0.36) * k, Vector3(1.0, 0.45, 0.06) * k, Vector3(1.0, 0.45, -0.06) * k, Vector3(x0, 0.42, -0.36) * k], Vector3.UP, true, false, Color(0.75, 0.62, 0.52))
	if lod > 0:
		return
	pole(Vector3(1.1, 0.0, 0) * k, Vector3(1.42, 1.35, 0) * k, 0.07, 0.06, 4, LOG)
	for x: float in ([-0.2, 0.6] if torn else [-0.9, 0.0, 0.7]):
		pole(Vector3(x, 0.75, 0.44) * k, Vector3(x - 0.05, 0.78, -0.44) * k, 0.045, 0.045, 3, LOG)
		for z: float in [-1.0, 1.0]:
			pole(Vector3(x, 0.0, 0.62 * z) * k, Vector3(x, 0.5, 0.3 * z) * k, 0.055, 0.05, 3, SHED)


## Round vessel on legs.
func vessel(at: Vector3, r: float, y: float, cell: Rect2, col := Color.WHITE) -> void:
	var n := (8 if r > 0.5 else 6) if lod == 0 else 5 if lod == 1 else 4
	var c := Vector2(at.x, at.z)
	var rows := [[0.35, -0.92], [0.98, -0.25], [0.86, 0.5], [0.2, 0.98]] if lod == 0 and r > 0.5 else [[0.4, -0.9], [1.0, 0.0], [0.2, 0.98]]
	for i in rows.size() - 1:
		for j in n:
			var a := 360.0 * j / n
			var z := a + 360.0 / n
			d_(part_of(cell, float(j % 3) / 3.0, float(j % 3 + 1) / 3.0) if cell == BOILER else cell, [polar(c, rows[i][0] * r, z, y + rows[i][1] * r), polar(c, rows[i][0] * r, a, y + rows[i][1] * r), polar(c, rows[i + 1][0] * r, a, y + rows[i + 1][1] * r), polar(c, rows[i + 1][0] * r, z, y + rows[i + 1][1] * r)], polar(O_C, 1.0, (a + z) / 2, (rows[i][1] + rows[i + 1][1]) * 0.6), true, false, col)
	if lod == 0 and r > 0.5:
		for i in 3:
			pole(polar(c, r * 0.95, 120.0 * i + 30, 0.0), polar(c, r * 0.7, 120.0 * i + 30, y - r * 0.4), 0.045, 0.045, 3, IRON_.darkened(0.35))
		pole(Vector3(at.x, y + r * 0.9, at.z), Vector3(at.x, y + r * 1.25, at.z), r * 0.2, r * 0.14, 4, COPPER_, true)
