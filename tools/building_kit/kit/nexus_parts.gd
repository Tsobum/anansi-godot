class_name NexusParts
extends StarParts
## Towers of the storm mages: runes and rings that float, lightning, cold flames, split obelisks, crystals.
## No ground of its own (`free`). Pictures: source/elemental_nexus.png (layer 50), put in the sheet by tools/make_nexus_layers.py;
## what shines there is chosen in game/shaders/nexus.gdshaderinc.

const CARVED_ := Rect2(0, 0, 80, 208)
const FACE_L := Rect2(80, 0, 80, 208)
const FACE_R := Rect2(160, 0, 80, 208)
const BEAM := Rect2(240, 0, 40, 208)
const RAINBOW := Rect2(280, 0, 48, 208)
const CRAG_L := Rect2(328, 0, 64, 208)
const CRAG_R := Rect2(392, 0, 64, 208)
const CRAG_D := Rect2(456, 0, 56, 208)
const RIFT_BRICK := Rect2(2, 212, 90, 154)
const RIFT_DOOR := Rect2(96, 208, 88, 144)
const EYE_ := Rect2(184, 208, 64, 64)
const LIGHT_HI := Rect2(184, 272, 28, 88)
const LIGHT_LO := Rect2(212, 272, 36, 88)
const RIVET_BAND := Rect2(248, 212, 128, 20)
const RUNES_G := Rect2(248, 232, 128, 24)
const RUNES_B := Rect2(248, 256, 128, 20)
const ROOF_DISC := Rect2(376, 208, 96, 96)
const INLAY_ := Rect2(472, 208, 40, 160)
const INLAY_S := Rect2(376, 304, 40, 64)
const DARK_WAY := Rect2(0, 368, 88, 144)
const NEEDLE := Rect2(89, 368, 21, 144)
const GEM_ := Rect2(120, 368, 40, 80)
const COLD_FIRE := Rect2(160, 368, 40, 80)
const WARM_FIRE := Rect2(200, 368, 40, 80)
const ZAP := Rect2(240, 368, 16, 80)
const ZAP_V := Rect2(256, 368, 16, 80)
const SIGIL := Rect2(272, 368, 32, 64)
const ROUGH := Rect2(440, 368, 72, 144)

const RIFT := Color("a48c78")
const RIFT_L := Color("b8a08a")
const HORN := Color("50525c")
const HORN_L := Color("7a7e8a")
const STORM := Color("8d8a7e")
const STORM_L := Color("a5a294")
const SLATE_ := Color("6c6e70")
const SPIN := 24.0


func begin_nexus() -> void:
	begin_stars()
	sheet_ = "nexus"


func star_(cell: Rect2, p: Array, out: Vector3, solid := true, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "nexussolid" if solid else "nexus", col)


func on_ring(cell: Rect2, r: float, deg: float, y: float, w: float, h: float) -> void:
	on_round(cell, O_C, r, deg, y, w, h, "nexus")


## Four-sided stone that narrows upwards, with a picture on its sides. a: half its width below and above, b_: half its depth.
func taper(c: Vector2, a0: float, b0: float, y0: float, a1: float, b1: float, y1: float, cells: Array, col := Color.WHITE, far := STORM, top := STORM_L) -> void:
	var q := func(k: int, a: float, b_: float, y: float) -> Vector3:
		var s := Vector2([-1, 1, 1, -1][k % 4], [1, 1, -1, -1][k % 4])
		return Vector3(c.x + s.x * a, y, c.y + s.y * b_)
	for k in 4:
		var out := Vector3([0, 1, 0, -1][k], 0.1, [1, 0, -1, 0][k])
		var p := [q.call(k, a0, b0, y0), q.call(k + 1, a0, b0, y0), q.call(k + 1, a1, b1, y1), q.call(k, a1, b1, y1)]
		if a1 < 0.02:
			p.pop_back()
		var cell: Rect2 = cells[k % cells.size()] if cells.size() > 0 else Rect2()
		if lod == 2 or cell.size.x == 0.0 or p.size() == 3:
			poly("", "plain", p, out, far.lightened([0.08, 0.0, 0.03, 0.12][k]))
		else:
			star_(cell, p, out, true, false, col)
	if a1 > 0.02:
		poly("", "plain", range(4).map(func(k: int) -> Vector3: return q.call(k, a1, b1, y1)), Vector3.UP, top)


## Lightning along points: a thin tube in all directions.
func zap(p: Array, r := 0.09, violet := false) -> void:
	if lod == 2:
		return
	var cell := ZAP_V if violet else ZAP
	for i in p.size() - 1:
		var a: Vector3 = p[i]
		var b_: Vector3 = p[i + 1]
		var d := (b_ - a).normalized()
		var s := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		var t := s.cross(d)
		var ra := r * (1.0 if i > 0 else 0.7)
		var rb := r * (0.15 if i == p.size() - 2 else 1.0)
		for k in 3:
			var u := (s * cos(TAU * k / 3.0) + t * sin(TAU * k / 3.0))
			var v := (s * cos(TAU * (k + 1) / 3.0) + t * sin(TAU * (k + 1) / 3.0))
			star_(cell, [a + u * ra, a + v * ra, b_ + v * rb, b_ + u * rb], u + v)


## Zigzag from a to b_, always the same for the same seed.
func fork(a: Vector3, b_: Vector3, n: int, wide: float, seed_: int, r := 0.09, violet := false) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var m := n if lod == 0 else maxi(2, n / 2)
	var p := [a]
	for i in range(1, m):
		p.append(a.lerp(b_, float(i) / m) + Vector3(g.randf_range(-1, 1), g.randf_range(-0.4, 0.4), g.randf_range(-1, 1)) * wide)
	p.append(b_)
	zap(p, r, violet)


## Fire with tongues. h: height of the middle one.
func fire_(at: Vector3, r: float, h: float, cell: Rect2) -> void:
	var tongue := func(c: Vector3, w: float, high: float, n: int, bend: float) -> void:
		var rows := [[0.0, 0.62], [0.16, 1.0], [0.42, 0.72], [0.72, 0.30], [1.0, 0.0]] if lod == 0 else [[0.0, 0.7], [0.25, 0.95], [1.0, 0.0]]
		for j in rows.size() - 1:
			for i in n:
				var v := func(k: int, row: Array) -> Vector3:
					var a := TAU * k / n + float(row[0]) * 1.6
					return c + Vector3(cos(a) * w * row[1] + bend * sin(row[0] * 4.5) * w, row[0] * high, sin(a) * w * row[1])
				var p := [v.call(i, rows[j]), v.call(i + 1, rows[j]), v.call(i + 1, rows[j + 1]), v.call(i, rows[j + 1])]
				var g := Rect2(cell.position + Vector2(cell.size.x * i / n, cell.size.y * (1.0 - rows[j + 1][0])), Vector2(cell.size.x / n, cell.size.y * (rows[j + 1][0] - rows[j][0])))
				var out: Vector3 = p[0] + p[1] - c * 2.0
				if lod == 2:
					poly("", "plain", p, Vector3(out.x, 0.1, out.z), Color("8a7cf0") if cell == COLD_FIRE else FIRE)
				else:
					star_(g, p, Vector3(out.x, 0.1, out.z))
	tongue.call(at, r, h, 6 if lod == 0 else 4, 0.35)
	if lod == 0 and r > 0.6:
		for i in 5:
			var a := TAU * i / 5.0 + 0.5
			tongue.call(at + Vector3(cos(a), 0, sin(a)) * r * 0.85, r * 0.34, h * (0.46 + 0.10 * (i % 3)), 3, 0.6)


## Iron spike that points up and down, standing on a wall. d: away from the wall.
func horn(at: Vector3, d: Vector3, w: float, up: float, down: float) -> void:
	var s := d.cross(Vector3.UP).normalized() * w
	var top := at + Vector3(0, up, 0) - d * w * 0.3
	var low := at - Vector3(0, down, 0)
	var ridge := at + d * w * 1.3
	if lod == 2:
		poly("", "plain", [at - s, at + s, top], d, HORN)
		return
	for k: float in [-1.0, 1.0]:
		var c := HORN_L if k > 0.0 else HORN
		poly("", "plain", [ridge, at + s * k, top], d + s * k, c)
		poly("", "plain", [ridge, at + s * k, low], d + s * k, c.darkened(0.12))
	if lod == 0:
		poly("", "plain", [at - s, at + s, top], -d, HORN.darkened(0.15))


## Flat ring that floats round the middle and turns. r0, r1: inside and outside, y: underside.
func rune_ring(r0: float, r1: float, y: float, h: float, flat: bool) -> void:
	turning = SPIN
	var n: int = [16, 10, 8][lod]
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		var q := func(r: float, e: float, high: float) -> Vector3: return polar(O_C, r, e, high)
		var k := float(i % 2) / 2.0
		var face := [q.call(r1, z, y), q.call(r1, a, y), q.call(r1, a, y + h), q.call(r1, z, y + h)]
		var top := [q.call(r1, z, y + h), q.call(r1, a, y + h), q.call(r0, a, y + h), q.call(r0, z, y + h)]
		var gold := BRASS_L if flat else HORN
		if lod == 2:
			poly("", "plain", top if flat else face, Vector3.UP if flat else out, gold)
			if flat and i % 2 == 0:
				poly("", "plain", [q.call(r1, z, y), q.call(r1, a, y), q.call(r0, a, y), q.call(r0, z, y)], Vector3.DOWN, BRASS_D)
			continue
		if flat:
			star_(part_of(RUNES_G, k, k + 0.5), top, Vector3.UP)
			poly("", "plain", face, out, BRASS_D.lightened(0.1))
			poly("", "plain", [q.call(r0, z, y), q.call(r0, a, y), q.call(r0, a, y + h), q.call(r0, z, y + h)], -out, BRASS_D.darkened(0.2))
			poly("", "plain", [q.call(r1, z, y), q.call(r1, a, y), q.call(r0, a, y), q.call(r0, z, y)], Vector3.DOWN, BRASS_D.darkened(0.25))
		else:
			star_(part_of(RUNES_B, k, k + 0.5), face, out)
			poly("", "plain", [q.call(r0, z, y), q.call(r0, a, y), q.call(r0, a, y + h), q.call(r0, z, y + h)], -out, SLATE_.darkened(0.1))
			if lod == 0:
				poly("", "plain", top, Vector3.UP, HORN_L)
	turning = 0.0


## Buttress in two steps against local +z. z0: the wall, z1 and z2: how far the low and the high part stand out.
func storm_pier(half: float, z0: float, z1: float, y1: float, z2: float, y2: float, col := RIFT) -> void:
	for v: Array in [[ROOT, y1, z1, lerpf(z1, z2, 0.9), y1 + (z1 - z2) * 1.5], [y1, y2, z2, z0, y2 + (z2 - z0) * 1.2]]:
		if lod == 2 and v[0] > 0.0 and y2 < 6.0:
			continue
		poly("", "plain", [Vector3(-half, v[0], v[2]), Vector3(half, v[0], v[2]), Vector3(half, v[1], v[2]), Vector3(-half, v[1], v[2])], Vector3(0, 0, 1), col)
		poly("", "plain", [Vector3(-half, v[1], v[2]), Vector3(half, v[1], v[2]), Vector3(half, v[4], v[3]), Vector3(-half, v[4], v[3])], Vector3(0, 1, 1), col.lightened(0.16))
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [Vector3(half * s, v[0], z0 - 0.3), Vector3(half * s, v[0], v[2]), Vector3(half * s, v[1], v[2]), Vector3(half * s, v[4], v[3]), Vector3(half * s, v[4], z0 - 0.3)], Vector3(s, 0, 0), col.darkened(0.12))
	if lod == 0:      # lines between its stones
		for y: float in [y1 * 0.45, lerpf(y1, y2, 0.45), lerpf(y1, y2, 0.8)]:
			var z := (z1 if y < y1 else z2) + 0.02
			poly("", "plain", [Vector3(-half, y, z), Vector3(half, y, z), Vector3(half, y + 0.1, z), Vector3(-half, y + 0.1, z)], Vector3(0, 0, 1), col.darkened(0.32))


## Bowl of fire on a block of stone.
func fire_bowl(x: float, z: float, y: float, half := 0.75) -> void:
	block("plain", x - half, x + half, ROOT, y, z - half, z + half, STORM, STORM_L)
	if lod == 0:
		block("plain", x - half - 0.1, x + half + 0.1, y - 0.3, y + 0.05, z - half - 0.1, z + half + 0.1, STORM_L, STORM_L.lightened(0.1))
	var at := Vector3(x, y + 0.05, z)
	if lod < 2:
		pole(at, at + Vector3(0, 0.55, 0), half * 0.45, half * 0.95, 7 if lod == 0 else 4, HORN, true)
	fire_(at + Vector3(0, 0.5, 0), half * 0.62, 1.7, WARM_FIRE)


## Four-sided needle of stone on a foot.
func stone_needle(x: float, z: float, h: float, w: float, deg := 0.0, foot := 1.6) -> void:
	at_place(x, z, deg, func() -> void:
		taper(Vector2.ZERO, w * 1.4, w * 1.4, ROOT, w * 1.28, w * 1.28, foot, [], Color.WHITE, SLATE_, STORM_L)
		taper(Vector2.ZERO, w, w, foot, w * 0.62, w * 0.62, h - w * 1.6, [NEEDLE], Color(0.92, 0.94, 0.96), SLATE_)
		taper(Vector2.ZERO, w * 0.62, w * 0.62, h - w * 1.6, 0.0, 0.0, h, [], Color.WHITE, STORM_L))


## Rough block of rock, always the same for the same place.
func rock_(x: float, z: float, r: float, h: float, col := SLATE_) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = int(x * 131.0 + z * 977.0)
	var n := 5 if lod == 0 else 4
	var low := []
	var top := []
	var a0 := g.randf() * 360.0
	for i in n:
		var a := a0 + 360.0 * i / n
		var p := polar(Vector2(x, z), r * g.randf_range(0.86, 1.05), a)
		low.append(Vector3(clampf(p.x, -7.95, 7.95), ROOT, clampf(p.z, -7.95, 7.95)))
		top.append(polar(Vector2(x, z), r * g.randf_range(0.5, 0.74), a + 12.0, h * g.randf_range(0.78, 1.0)))
	var mid := Vector3(x, h * 1.06, z)
	for i in n:
		var j := (i + 1) % n
		var out: Vector3 = low[i] + low[j] - Vector3(x, ROOT, z) * 2.0
		if lod == 2:
			poly("", "plain", [low[i], low[j], top[j], top[i]], out, col.lightened(0.1))
		else:
			var u := g.randf_range(0.0, 0.5)
			var s := g.randf_range(1.0, 1.35)
			var c := Rect2(ROUGH.position + Vector2(ROUGH.size.x * u, 144.0 * g.randf_range(0.0, 0.6)), Vector2(ROUGH.size.x * 0.5, 56))
			var at := [Vector2(c.position.x, c.end.y) / 512.0, c.end / 512.0, Vector2(c.end.x, c.position.y) / 512.0, c.position / 512.0]
			poly("", "nexussolid", [low[i], low[j], top[j]], out, Color(s, s, s), [at[0], at[1], at[2]])
			poly("", "nexussolid", [low[i], top[j], top[i]], out + Vector3(0, 0.3, 0), Color(s * 1.08, s * 1.07, s * 1.04), [at[0], at[2], at[3]])
		poly("", "plain", [top[i], top[j], mid], Vector3.UP, STORM.lightened(0.10 * g.randf()))
