class_name ForgeParts
extends MineParts
## Forges: a tent, a stone tower beside a thatched workshop, a timbered house with an open smithy; anvils, brick ovens, racks and tools.
## No ground of its own (`free`): posts and walls go on under the land, loose things stand on it (`on_land`). Pictures: tools/make_mine_layers.py.

const GOLD_THATCH := Rect2(0, 344, 128, 80)
const TENT_CLOTH := Rect2(128, 344, 128, 80)
const TONGS := Rect2(256, 344, 128, 48)
const FRET := Rect2(256, 392, 128, 24)
const FIRE_MOUTH := Rect2(384, 344, 64, 72)
const BELLOWS := Rect2(448, 344, 64, 48)
const PICKETS := Rect2(0, 424, 128, 48)
const WORKTOP := Rect2(0, 472, 96, 40)
const TENT_WALL := Rect2(128, 424, 96, 88)
const HELMETS := Rect2(224, 424, 96, 44)
const HUNG_BLADES := Rect2(320, 424, 112, 72)
const SHIELDS := Rect2(224, 468, 96, 44)
const LIT_SHUTTERS := Rect2(432, 424, 72, 64)
const CLOTH_C := Color("d9c8a0")
const BRICK_C := Color("b0694f")
const OWL_C := Color("9a6f4b")
const CLOTH_RED := Color("a83c3a")


## Picture on a wall by its middle and its foot; as tall as the picture asks.
func hang(cell: Rect2, f: Dictionary, u: float, y: float, w: float, d := 0.06) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + w * cell.size.y / cell.size.x, d, "mine")


## Anvil on a block of wood with two hammers, its horn along +X. k: size; at 1 the anvil's face is 1.9 high.
func big_anvil(k := 1.0) -> void:
	if lod == 2:
		return
	pole(Vector3(0, -0.6, 0), Vector3(0, 0.95, 0) * k, 0.95 * k, 0.82 * k, 7 if lod == 0 else 5, LOG, true)
	block("plain", -0.42 * k, 0.42 * k, 0.95 * k, 1.35 * k, -0.24 * k, 0.24 * k, IRON.darkened(0.15), IRON)
	block("plain", -0.85 * k, 0.55 * k, 1.35 * k, 1.85 * k, -0.33 * k, 0.33 * k, IRON, IRON.lightened(0.3))
	if lod == 0:
		pole(Vector3(0.5, 1.64, 0) * k, Vector3(1.35, 1.72, 0) * k, 0.27 * k, 0.03, 5, IRON.lightened(0.12))
		poly("", "plain", [Vector3(-0.85, 1.35, 0.33) * k, Vector3(0.55, 1.35, 0.33) * k, Vector3(0.42, 1.1, 0.24) * k, Vector3(-0.42, 1.1, 0.24) * k], Vector3(0, -0.3, 1), IRON.darkened(0.2))
		for x: float in [-0.35, 0.4]:
			pole(Vector3(x * k, 0.1, 1.05 * k), Vector3(x * k * 0.8, 0.95 * k, 0.8 * k), 0.06, 0.06, 3, TIMBER)
			block("plain", x * k - 0.24, x * k + 0.24, 0.0, 0.24, 0.95 * k, 1.2 * k, IRON, IRON.lightened(0.15))


func tub(at: Vector3, r: float, h: float) -> void:
	if lod == 2:
		return
	barrel(at - Vector3(0, 0.2, 0), r, h + 0.2)
	var n := 6 if lod == 0 else 4
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return at + Vector3(sin(TAU * i / n) * r * 0.86, h + 0.02, cos(TAU * i / n) * r * 0.86)), Vector3.UP, Color("7f9db0"))


## Table with a red cloth, tools and bars of steel on it.
func work_table(w := 2.8, d := 1.3, h := 1.15) -> void:
	if lod == 2:
		return
	bench(Vector3.ZERO, w, d, h)
	m__(WORKTOP, [Vector3(-w / 2, h + 0.03, d / 2), Vector3(w / 2, h + 0.03, d / 2), Vector3(w / 2, h + 0.03, -d / 2), Vector3(-w / 2, h + 0.03, -d / 2)], Vector3.UP, true)
	poly("", "plain", [Vector3(-w * 0.2, h * 0.45, d / 2 + 0.05), Vector3(w * 0.28, h * 0.5, d / 2 + 0.05), Vector3(w * 0.28, h + 0.03, d / 2 + 0.03), Vector3(-w * 0.2, h + 0.03, d / 2 + 0.03)], Vector3(0, 0, 1), CLOTH_RED)


## Box of ore or coal.
func coal_box(k := 0.75, cell := COAL_TOP) -> void:
	if lod == 2:
		return
	for f in room(-k, k, -k * 0.75, k * 0.75):
		m__(CART_SIDE, [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, k * 1.1, 0), P(f, 0, k * 1.1, 0)], f.n, true)
	m__(cell, [Vector3(-k, k, k * 0.75), Vector3(k, k, k * 0.75), Vector3(k, k, -k * 0.75), Vector3(-k, k, -k * 0.75)], Vector3.UP, true)


func bricks(f: Dictionary, u0: float, u1: float, y0: float, y1: float, d := 0.0, col := Color.WHITE) -> void:
	if lod == 2:
		poly("", "plain", [P(f, u0, y0, d), P(f, u1, y0, d), P(f, u1, y1, d), P(f, u0, y1, d)], f.n, BRICK_C)
	else:
		wall("brick", f, y0, y1, col, u0, u1, d)


## Brick forge against a wall: a breast with the fire in it and a hood that grows narrower up to `top`.
func hearth(x: float, z: float, w: float, out: float, top: float) -> void:
	var f := room(x - w / 2, x + w / 2, z, z + out)
	var g := room(x - w * 0.28, x + w * 0.28, z, z + out * 0.55)
	var h := w * 1.15
	for i: int in [0, 1, 3]:
		bricks(f[i], 0, f[i].len, 0, h)
		poly("", "plain", [P(f[i], 0, ROOT, 0), P(f[i], f[i].len, ROOT, 0), P(f[i], f[i].len, 0, 0), P(f[i], 0, 0, 0)], f[i].n, BRICK_C)
		face("brick" if lod < 2 else "plain", [P(f[i], 0, h, 0), P(f[i], f[i].len, h, 0), P(g[i], g[i].len, top, 0), P(g[i], 0, top, 0)], f[i].n + Vector3.UP * 0.4, Color.WHITE if lod < 2 else BRICK_C)
	hang(FIRE_MOUTH, f[0], w / 2, 0.0, w * 0.98)
	if lod == 0:      # molten metal runs into a mould
		block("plain", x - 0.4, x + 0.4, 0.0, 0.18, z + out + 0.15, z + out + 0.75, GREY_TRIM, FIRE)


## Round brick oven with iron hoops; its mouth looks to `deg`.
func kiln(c: Vector2, r: float, h: float, deg: float, pipe: float) -> void:
	var n := [8, 6, 4][lod] as int
	var turn := deg - 180.0 / n
	for i in n:
		var a := 360.0 * i / n + turn
		var z := 360.0 * (i + 1) / n + turn
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		for q: Array in [[ROOT, 0.0, 1.0, 1.0], [0.0, h * 0.62, 1.0, 0.98], [h * 0.62, h, 0.98, 0.42]]:
			face("brick" if q[0] >= 0.0 and lod < 2 else "plain", [polar(c, r * q[2], z, q[0]), polar(c, r * q[2], a, q[0]), polar(c, r * q[3], a, q[1]), polar(c, r * q[3], z, q[1])], out + Vector3.UP * (0.7 if q[3] < 0.5 else 0.0), Color.WHITE if q[0] >= 0.0 and lod < 2 else BRICK_C)
	if lod < 2:
		on_cone(FIRE_MOUTH, c, Vector2(r, r), n, deg, r * 1.15, 0.25, 0.25 + r * 1.3, "mine")
		pole(Vector3(c.x, h - 0.1, c.y), Vector3(c.x, pipe, c.y), r * 0.40, r * 0.36, 6 if lod == 0 else 4, IRON.darkened(0.1))
	if lod == 0:
		for y: float in [0.15, h * 0.58]:
			hoop(c, r + 0.05, y, r + 0.05, y + 0.18, n, Rect2(), 1, true, IRON, turn, turn + 360.0)


## Curved cloth between four corners (the first two lie along the lower edge), seen from both sides.
func canvas(p: Array, sag: float) -> void:
	var n := [3, 2, 1][lod] as int
	var spot := func(u: float, v: float) -> Vector3: return p[0].lerp(p[1], u).lerp(p[3].lerp(p[2], u), v) - Vector3(0, sag * 4.0 * u * (1.0 - u) + sag * 3.0 * v * (1.0 - v), 0)
	var up: Vector3 = (p[1] - p[0]).cross(p[3] - p[0])
	up = -up if up.y < 0.0 else up
	for i in n:
		for j in n:
			var q := [spot.call(float(i) / n, float(j) / n), spot.call(float(i + 1) / n, float(j) / n), spot.call(float(i + 1) / n, float(j + 1) / n), spot.call(float(i) / n, float(j + 1) / n)]
			if lod == 2:
				poly("", "plain", q, up, CLOTH_C.lightened(0.12))
				poly("", "plain", q, -up, CLOTH_C.darkened(0.25))
				continue
			var c := Rect2(TENT_CLOTH.position + TENT_CLOTH.size * Vector2(float(i) / n, 1.0 - float(j + 1) / n), TENT_CLOTH.size / n)
			m__(c, q, up, true)
			m__(c, q, -up, true, false, Color(0.72, 0.68, 0.62))


## Upright cloth, seen from both sides; it goes on under the land.
func tent_wall(p: Array, out: Vector3) -> void:
	if lod == 2:
		for s: float in [1.0, -1.0]:
			poly("", "plain", p, out * s, CLOTH_C if s > 0 else CLOTH_C.darkened(0.2))
	else:
		m__(TENT_WALL, p, out, true)
		m__(TENT_WALL, p, -out, true, false, Color(0.80, 0.77, 0.72))
	var d := Vector3(0, ROOT, 0)
	poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], out, CLOTH_C.darkened(0.15))


## Post with a rope around its head; it goes on under the land.
func lashed(x: float, z: float, y: float, r := 0.2) -> void:
	pole(Vector3(x, ROOT * 0.7, z), Vector3(x, y, z), r, r * 0.9, [5, 4, 3][lod], TIMBER, lod == 0)
	if lod == 0:
		pole(Vector3(x, y - 0.75, z), Vector3(x, y - 0.4, z), r * 1.35, r * 1.35, 5, ROPE)


func pickets(a: Vector2, b_: Vector2, h := 1.7) -> void:
	if lod == 2:
		return
	var n := maxi(1, roundi(a.distance_to(b_) / 4.4))
	for i in n:
		var p := v3(a.lerp(b_, float(i) / n), -0.15)
		var q := v3(a.lerp(b_, float(i + 1) / n), -0.15)
		m__(PICKETS, [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], (q - p).cross(Vector3.UP), false, true)
	if lod == 0:
		for p: Vector2 in [a, b_]:
			pole(v3(p, -0.9), v3(p, h + 0.1), 0.15, 0.13, 4, TIMBER, true)


## Owl that looks to local +z.
func owl(k := 1.0) -> void:
	if lod > 0:
		return
	pole(Vector3.ZERO, Vector3(0, 0.75, 0) * k, 0.30 * k, 0.34 * k, 6, OWL_C)
	pole(Vector3(0, 0.75, 0) * k, Vector3(0, 1.2, 0.03) * k, 0.33 * k, 0.26 * k, 6, OWL_C.lightened(0.12), true)
	for s: float in [-1.0, 1.0]:
		pole(Vector3(0.17 * s, 1.15, 0) * k, Vector3(0.24 * s, 1.42, 0) * k, 0.09 * k, 0.0, 3, OWL_C.darkened(0.1))
		poly("", "plain", [Vector3(0.12 * s - 0.08, 0.92, 0.33) * k, Vector3(0.12 * s + 0.08, 0.92, 0.33) * k, Vector3(0.12 * s + 0.08, 1.07, 0.32) * k, Vector3(0.12 * s - 0.08, 1.07, 0.32) * k], Vector3(0, 0, 1), Color("f0dfb0"))
	poly("", "plain", [Vector3(-0.05, 0.92, 0.36) * k, Vector3(0.05, 0.92, 0.36) * k, Vector3(0, 0.80, 0.38) * k], Vector3(0, 0, 1), Color("6b4a30"))


## Roof that hangs from a wall: p as in `quad`, its eave first.
func tile_lean(p: Array) -> void:
	face("shingles" if lod < 2 else "plain", p, (p[1] - p[0]).cross(p[3] - p[0]) * (1.0 if (p[1] - p[0]).cross(p[3] - p[0]).y > 0.0 else -1.0), Color.WHITE if lod < 2 else RED_ROOF)
	if lod == 0:
		var d := Vector3(0, -0.28, 0)
		var o: Vector3 = (p[0] - p[3]) * Vector3(1, 0, 1)
		poly("", "plain", [p[0], p[1], p[1] + d, p[0] + d], o, Color("7a3d28"))
		poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v + d), Vector3.DOWN, OAK_B.darkened(0.3))
		for q: Array in [[p[0], p[3], p[0] - p[1]], [p[1], p[2], p[1] - p[0]]]:
			poly("", "plain", [q[0], q[1], q[1] + d, q[0] + d], q[2], OAK_B)


## Tiles above, thatch below. The ridge runs along x from x0, where it meets a wall, to a small gable; the thatch goes round the end at x1.
func thatch_and_tiles(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, over := 0.7) -> void:
	var mid := (z0 + z1) / 2
	var hz := (z1 - z0) / 2 + over
	var hb := hz * 0.52
	var yb := lerpf(eave - 0.35, top, 0.50)
	var low := eave - 0.35
	var gx := x1 - hz * 0.42
	var e := x1 + over
	for s: float in [-1.0, 1.0]:
		var p := [Vector3(x0, yb - 0.05, mid + (hb + 0.18) * s), Vector3(gx + 0.4, yb - 0.05, mid + (hb + 0.18) * s), Vector3(gx + 0.4, top, mid), Vector3(x0, top, mid)]
		var o := Vector3(0, 0.7, s)
		face("shingles" if lod < 2 else "plain", p, o, Color.WHITE if lod < 2 else RED_ROOF)
		var t := [Vector3(x0, low, mid + hz * s), Vector3(e, low, mid + hz * s), Vector3(gx, yb, mid + hb * s), Vector3(x0, yb, mid + hb * s)]
		if s < 0.0:
			t = [t[1], t[0], t[3], t[2]]
		_thatch(t, o)
		if lod == 0:
			poly("", "plain", [p[0], p[1], p[1] - Vector3(0, 0.25, 0), p[0] - Vector3(0, 0.25, 0)], Vector3(0, 0, s), Color("7a3d28"))
			poly("", "plain", [p[1], p[2], p[2] - Vector3(0, 0.4, 0), p[1] - Vector3(0, 0.4, 0)], Vector3(1, 0, 0), OAK_B)
	_thatch([Vector3(e, low, mid + hz), Vector3(e, low, mid - hz), Vector3(gx, yb, mid - hb), Vector3(gx, yb, mid + hb)], Vector3(1, 0.7, 0))
	var g := frame(Vector2(gx + 0.02, mid + hb), Vector2(gx + 0.02, mid - hb), Vector2(x0, mid))
	if lod < 2:
		gable(PLANK_GABLE, "millsolid", g, yb - 0.1, top - 0.1)
	else:
		poly("", "plain", [P(g, 0, yb, 0), P(g, g.len, yb, 0), P(g, g.len / 2, top, 0)], g.n, OAK_B)
	if lod == 0:
		pole(Vector3(x0, top, mid), Vector3(gx + 0.5, top, mid), 0.19, 0.19, 5, Color("b9603c"), true)


func _thatch(p: Array, out: Vector3) -> void:
	if lod == 2:
		poly("", "plain", p, out, Color("d2ab58"))
		return
	var n := (2 if p[0].distance_to(p[1]) > 7.0 else 1) if lod == 0 else 1
	for i in n:
		var a := float(i) / n
		var b_ := float(i + 1) / n
		m__(GOLD_THATCH, [p[0].lerp(p[1], a), p[0].lerp(p[1], b_), p[3].lerp(p[2], b_), p[3].lerp(p[2], a)], out)
	var d := Vector3(0, -0.45, 0)      # it is thick
	var k: Vector3 = (p[3] - p[0]) * 0.14
	poly("", "plain", [p[0] + k + d, p[1] + k + d, p[2] + d, p[3] + d], Vector3.DOWN - out * 0.3, Color("8a6a38"))
	poly("", "plain", [p[0] + k + d, p[1] + k + d, p[1] + k, p[0] + k], out * Vector3(1, 0, 1), Color("b48c48"))


## Open truss under a gable that looks along `out`. a, b_: feet of the roof at the height of the tie beam, top: under the ridge.
func truss(a: Vector3, b_: Vector3, top: float) -> void:
	timber(a, b_, 0.32, true)
	if lod > 0:
		return
	var m := (a + b_) / 2
	var t := Vector3(m.x, top, m.z)
	timber(m, t, 0.28)
	for q: Vector3 in [a, b_]:
		timber(q, t, 0.28)
		timber(m, q.lerp(t, 0.5), 0.2)


## Four-wheeled cart along x with boxes on it.
func wagon(boxes := true) -> void:
	if lod == 2:
		return
	var a := room(-1.5, 1.5, -0.65, 0.65)
	var t := room(-1.75, 1.75, -0.85, 0.85)
	for i in 4:
		face("wood", [P(a[i], 0, 0.75, 0), P(a[i], a[i].len, 0.75, 0), P(t[i], t[i].len, 1.5, 0), P(t[i], 0, 1.5, 0)], a[i].n, TIMBER_L)
	poly("", "plain", [Vector3(-1.7, 1.25, 0.8), Vector3(1.7, 1.25, 0.8), Vector3(1.7, 1.25, -0.8), Vector3(-1.7, 1.25, -0.8)], Vector3.UP, TIMBER.darkened(0.35))
	for s: float in [-1.0, 1.0]:
		for x: float in [-1.0, 1.0] if lod == 0 else [0.0]:
			crop(WHEEL, [Vector3(x - 0.6 * s, -0.05, 0.92 * s), Vector3(x + 0.6 * s, -0.05, 0.92 * s), Vector3(x + 0.6 * s, 1.15, 0.92 * s), Vector3(x - 0.6 * s, 1.15, 0.92 * s)], Vector3(0, 0, s), true)
		if lod == 0:
			pole(Vector3(1.5, 0.8, 0.4 * s), Vector3(3.2, 0.15, 0.4 * s), 0.07, 0.06, 3, TIMBER)
	if boxes and lod == 0:
		crate(-0.8, 0.0, 1.2, 0.5)
		crate(0.6, 0.05, 1.2, 0.42)
