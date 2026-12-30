class_name MineParts
extends KeepParts
## Mines: heaps of split rock, heavy timber, carts on rails, winding wheels. Written about 22 units wide; `shrink` brings them down to one tile.
## No ground of its own (`free`): rocks and posts go on under the land. Pictures: tools/make_mine_layers.py.

const SPLIT_ROCK := Rect2(0, 0, 192, 128)
const WOOD_TILES := Rect2(192, 0, 160, 96)
const TUNNEL := Rect2(352, 0, 128, 112)
const CART_SIDE := Rect2(0, 128, 96, 64)
const ORE_TOP := Rect2(96, 128, 64, 48)
const COAL_TOP := Rect2(160, 128, 64, 48)
const WINDING_WHEEL := Rect2(224, 128, 128, 128)
const TUFT := Rect2(352, 112, 64, 48)
const LAVENDER := Rect2(416, 112, 64, 64)
const TRACK := Rect2(0, 192, 96, 64)
const CRACKED := Rect2(96, 176, 128, 80)
const MINE_ARCH := Rect2(352, 176, 96, 96)
const DOOR_LEAF := Rect2(448, 176, 44, 80)
const WOOD_WINDOW := Rect2(0, 256, 64, 64)
const CART_WHEEL := Rect2(64, 256, 40, 40)
const TRUSS := Rect2(112, 256, 192, 80)
const DRY_STONE := Rect2(304, 272, 128, 64)
const CLIFF := Color("b0aea9")
const LICHEN := Color("9aa05e")
const TIMBER := Color("8a6847")
const TIMBER_L := Color(0.94, 0.90, 0.80)
const RUST := Color("a8553a")
const COAL := Color("55565f")


func m__(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "minesolid" if solid else "mine", col)


func _h(a: float, b_: float) -> float:
	return fposmod(sin(a * 12.9898 + b_ * 78.233) * 43758.5453, 1.0)


## One block of rock, broader at its foot. at.y: where it begins (0: it goes on under the land). r: half its width and depth. moss: how green its top is.
func crag(at: Vector3, r: Vector2, h: float, n := 6, moss := 0.0) -> void:
	var s := at.x * 1.7 + at.z * 3.1 + h
	n = [n, mini(n, 5), 4][lod]
	var ring := func(k: float, y: float, move: float) -> Array:
		return range(n).map(func(i: int) -> Vector3:
			var a := TAU * (i + 0.35 * _h(s, i)) / n + s
			var w := k * (0.86 + 0.26 * _h(i, s))
			return Vector3(at.x + cos(a) * r.x * w + move * r.x * (_h(s, 7.0) - 0.5), at.y + y * (0.86 + 0.24 * _h(i + 3.0, s)) if y > 0.0 else at.y + y, at.z + sin(a) * r.y * w + move * r.y * (_h(s, 9.0) - 0.5)))
	var c := Vector3(at.x, 0, at.z)
	var low: Array = ring.call(1.0, 0.0, 0.0)
	var mid: Array = ring.call(0.95, h * 0.74, 0.16)
	var top: Array = ring.call(0.66, h, 0.42)
	var peak: float = (top.reduce(func(m: float, v: Vector3) -> float: return m + v.y, 0.0)) / n
	top = top.map(func(v: Vector3) -> Vector3: return Vector3(v.x, peak, v.z))
	for i in n:
		var j := (i + 1) % n
		var out: Vector3 = (low[i] + low[j]) / 2.0 - c
		out.y = 0.0
		var col := Color.WHITE.darkened(0.16 * _h(i, s + 2.0))
		if at.y <= 0.0 and lod == 2:
			low[i].y = ROOT
			low[j].y = ROOT
		elif at.y <= 0.0:
			var under := Vector3(0, ROOT, 0)
			poly("", "plain", [Vector3(low[i].x, ROOT, low[i].z), Vector3(low[j].x, ROOT, low[j].z), low[j], low[i]], out, CLIFF.darkened(0.12))
		if lod == 2:
			poly("", "plain", [low[i], low[j], top[j], top[i]], out + Vector3.UP * 0.4, CLIFF * col)
			continue
		var u := 0.62 * _h(i * 2.0, s)
		var v := 0.3 * _h(i, s * 2.0)
		var wide := clampf(low[i].distance_to(low[j]) / 9.0, 0.16, 0.38)
		var cell := Rect2(192 * u, 128 * v, 192 * wide, 128 * 0.68)
		if h < 2.6 or lod == 1:
			m__(cell, [low[i], low[j], top[j], top[i]], out + Vector3.UP * 0.4, true, false, col)
		else:
			m__(cell, [low[i], low[j], mid[j], mid[i]], out, true, false, col)
			var c2 := Rect2(192 * (0.66 - u), 128 * (0.55 - v), 192 * wide * 0.8, 128 * 0.3)
			m__(c2, [mid[i], mid[j], top[j], top[i]], out + Vector3.UP, true, false, Color(1.12, 1.1, 1.06).darkened(0.12 * _h(i, s + 5.0)).lerp(Color(0.98, 1.0, 0.72), moss * 0.8))
	poly("", "plain", top, Vector3.UP, CLIFF.lightened(0.16).lerp(LICHEN, moss))
	if at.y > 0.0 and lod < 2:
		poly("", "plain", low, Vector3.DOWN, CLIFF.darkened(0.45))


## Squared beam from a to b, w thick. ends: with its two ends closed.
func timber(a: Vector3, b_: Vector3, w: float, ends := false) -> void:
	var d := (b_ - a).normalized()
	var s := d.cross(Vector3.UP if absf(d.y) < 0.8 else Vector3.BACK).normalized() * w / 2.0
	var t := s.normalized().cross(d) * w / 2.0
	var q := [s + t, s - t, -s - t, -s + t] if w > 0.4 else [s + t, s - t, -s * 1.2]
	var l := a.distance_to(b_)
	var m := q.size()
	for i in m if lod < 2 else 2:
		var o: Vector3 = q[i] + q[(i + 1) % m]
		if lod == 0:
			poly("", "wood", [a + q[i], b_ + q[i], b_ + q[(i + 1) % m], a + q[(i + 1) % m]], o, TIMBER_L, [Vector2(0, 0), Vector2(l / 5.0, 0), Vector2(l / 5.0, 0.22), Vector2(0, 0.22)])
		else:
			poly("", "plain", [a + q[i], b_ + q[i], b_ + q[(i + 1) % m], a + q[(i + 1) % m]], o, TIMBER)
	if ends and lod == 0 and w > 0.6:
		poly("", "plain", q.map(func(v: Vector3) -> Vector3: return a + v), -d, TIMBER.lightened(0.25))
		poly("", "plain", q.map(func(v: Vector3) -> Vector3: return b_ + v), d, TIMBER.lightened(0.25))


## Way into the rock, looking to +Z: two leaning posts under a great beam, and the tunnel behind. The rock around it is up to the layout.
func pit_mouth(x0: float, x1: float, z: float, y: float, deep: float, w := 1.3) -> void:
	var f := frame(Vector2(x0, z - deep), Vector2(x1, z - deep), Vector2(x0, z - 40.0))
	if lod == 2:
		poly("", "plain", [P(f, 0, ROOT, deep - 0.3), P(f, f.len, ROOT, deep - 0.3), P(f, f.len, y, deep - 0.3), P(f, 0, y, deep - 0.3)], f.n, Color("2c2a34"))
	else:
		m__(TUNNEL, [P(f, 0, 0, 0), P(f, f.len, 0, 0), P(f, f.len, y, 0), P(f, 0, y, 0)], f.n, true)
		for s: Array in [[0.0, 1.0], [f.len, -1.0]]:
			m__(Rect2(0, 20, 70, 100), [P(f, s[0], 0, 0), P(f, s[0], 0, deep), P(f, s[0], y, deep), P(f, s[0], y, 0)], f.u * s[1], true, false, Color(0.46, 0.45, 0.50))
		poly("", "plain", [P(f, 0, y, 0), P(f, f.len, y, 0), P(f, f.len, y, deep), P(f, 0, y, deep)], Vector3.DOWN, CLIFF.darkened(0.6))
	timber(Vector3(x0 - 0.5, ROOT * 0.6, z + 0.3), Vector3(x0 + 0.5, y, z), w)
	timber(Vector3(x1 + 0.5, ROOT * 0.6, z + 0.3), Vector3(x1 - 0.5, y, z), w)
	timber(Vector3(x0 - 1.1, y + w * 0.45, z + 0.15), Vector3(x1 + 1.1, y + w * 0.45, z + 0.15), w * 1.25, true)
	if lod == 0:
		timber(Vector3(x0 + 0.4, y - 2.2, z), Vector3(x0 + 2.4, y, z), w * 0.5)
		timber(Vector3(x1 - 0.4, y - 2.2, z), Vector3(x1 - 2.4, y, z), w * 0.5)


## Ore cart on local +z, its middle at the origin, standing on rails at y = 0.
func ore_cart(k: float, load_: Rect2, lump: Color) -> void:
	if lod == 2:
		block("plain", -1.2 * k, 1.2 * k, 0.5 * k, 2.7 * k, -1.6 * k, 1.6 * k, TIMBER, lump)
		return
	var lo := [Vector3(-0.95, 0.75, 1.35), Vector3(0.95, 0.75, 1.35), Vector3(0.95, 0.75, -1.35), Vector3(-0.95, 0.75, -1.35)].map(func(v: Vector3) -> Vector3: return v * k)
	var hi := [Vector3(-1.35, 2.7, 1.8), Vector3(1.35, 2.7, 1.8), Vector3(1.35, 2.7, -1.8), Vector3(-1.35, 2.7, -1.8)].map(func(v: Vector3) -> Vector3: return v * k)
	for i in 4:
		var j := (i + 1) % 4
		m__(CART_SIDE, [lo[i], lo[j], hi[j], hi[i]], (lo[i] + lo[j]) * Vector3(1, 0, 1), true)
	var d := Vector3(0, -0.22 * k, 0)
	m__(load_, hi.map(func(v: Vector3) -> Vector3: return v + d), Vector3.UP, true)
	for q: Array in [[-0.45, 0.8, 1.0], [0.5, 0.2, 1.15], [-0.3, -0.75, 0.95]] if lod == 0 else [[0.0, 0.0, 1.5]]:
		lump_(Vector3(q[0], 2.45, q[1]) * k, 0.62 * k * q[2], lump)
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.9, 0.9] if lod == 0 else []:
			m__(CART_WHEEL, [Vector3(1.12 * s, 0, z - 0.5), Vector3(1.12 * s, 0, z + 0.5), Vector3(1.12 * s, 1.0, z + 0.5), Vector3(1.12 * s, 1.0, z - 0.5)].map(func(v: Vector3) -> Vector3: return v * k), Vector3(s, 0, 0), false, true)
	if lod == 0:
		block("plain", -0.8 * k, 0.8 * k, 0.45 * k, 0.8 * k, -1.5 * k, 1.5 * k, IRON, IRON)


## Lump of ore or small stone: a pointed heap of four or five sides.
func lump_(at: Vector3, r: float, col: Color) -> void:
	var n := 5 if lod == 0 else 4
	var s := at.x * 5.0 + at.z * 3.0
	for i in n:
		var a := TAU * i / n + s
		var z := TAU * (i + 1) / n + s
		poly("", "plain", [at + Vector3(cos(a), 0, sin(a)) * r, at + Vector3(cos(z), 0, sin(z)) * r, at + Vector3(cos(z), 0, sin(z)) * r * 0.5 + Vector3(0, r * 0.85, 0), at + Vector3(cos(a), 0, sin(a)) * r * 0.5 + Vector3(0, r * 0.85, 0)], Vector3(cos((a + z) / 2), 0.5, sin((a + z) / 2)), col.lightened(0.18 * _h(i, s)))
	poly("", "plain", range(n).map(func(i: int) -> Vector3: return at + Vector3(cos(TAU * i / n + s), 0, sin(TAU * i / n + s)) * r * 0.5 + Vector3(0, r * 0.85, 0)), Vector3.UP, col.lightened(0.25))


## Rails along a line of points on the land.
func rails(line: Array, w: float, y := 0.16) -> void:
	if lod == 2:
		return
	for i in line.size() - 1:
		var a: Vector2 = line[i]
		var b_: Vector2 = line[i + 1]
		var na: Vector2 = ((b_ - a) if i == 0 else (b_ - Vector2(line[i - 1]))).normalized().orthogonal() * w / 2.0
		var nb: Vector2 = ((b_ - a) if i == line.size() - 2 else (Vector2(line[i + 2]) - a)).normalized().orthogonal() * w / 2.0
		m__(part_of(TRACK, 0.0, clampf(roundf(a.distance_to(b_) / 0.95) / 5.0, 0.4, 1.0)), [v3(a - na, y), v3(b_ - nb, y), v3(b_ + nb, y), v3(a + na, y)], Vector3.UP)


## Wooden wheel in the plane of x and y (it looks to z), with a rim that has a thickness.
func winding_wheel(c: Vector3, r: float, thick: float, rim := true) -> void:
	var n := [14, 8, 6][lod] as int
	if lod < 2:
		for s: float in [-1.0, 1.0]:
			m__(WINDING_WHEEL, [c + Vector3(-r, -r, thick / 2 * s), c + Vector3(r, -r, thick / 2 * s), c + Vector3(r, r, thick / 2 * s), c + Vector3(-r, r, thick / 2 * s)], Vector3(0, 0, s))
	else:
		poly("", "plain", range(6).map(func(i: int) -> Vector3: return c + Vector3(cos(TAU * i / 6), sin(TAU * i / 6), 0) * r), Vector3(0, 0, 1), TIMBER)
		poly("", "plain", range(6).map(func(i: int) -> Vector3: return c + Vector3(cos(TAU * i / 6), sin(TAU * i / 6), 0) * r), Vector3(0, 0, -1), TIMBER)
		return
	if rim and lod == 0:
		for i in n:
			var a := Vector3(cos(TAU * i / n), sin(TAU * i / n), 0)
			var b_ := Vector3(cos(TAU * (i + 1) / n), sin(TAU * (i + 1) / n), 0)
			for k: float in [0.97, 0.80]:
				var h := Vector3(0, 0, thick / 2)
				poly("", "plain", [c + a * r * k - h, c + b_ * r * k - h, c + b_ * r * k + h, c + a * r * k + h], (a + b_) * (1.0 if k > 0.9 else -1.0), TIMBER.darkened(0.12 if k > 0.9 else 0.3))


func tuft(x: float, y: float, z: float, w: float, cell := TUFT, deg := 45.0) -> void:
	if lod > 0:
		return
	var u := Vector3(cos(deg_to_rad(deg)), 0, -sin(deg_to_rad(deg))) * w / 2.0
	var a := Vector3(x, y - 0.1, z)
	var h := Vector3(0, w * cell.size.y / cell.size.x, 0)
	m__(cell, [a - u, a + u, a + u + h, a - u + h], Vector3(u.z, 0, -u.x), false, true)


## Sack, tied at its neck.
func meal_sack(at: Vector3, k: float) -> void:
	if lod == 2:
		return
	var n := 6 if lod == 0 else 4
	pole(at, at + Vector3(0, 1.1, 0) * k, 0.75 * k, 0.62 * k, n, Color("cdb083"))
	pole(at + Vector3(0, 1.1, 0) * k, at + Vector3(0, 1.7, 0) * k, 0.62 * k, 0.16 * k, n, Color("d9bf94"))
	if lod == 0:
		pole(at + Vector3(0, 1.68, 0) * k, at + Vector3(0, 2.0, 0) * k, 0.14 * k, 0.3 * k, 4, Color("c4a677"), true)


## Roof face of wooden tiles; p[0] to p[1] is its eave.
func wooden(p: Array, unit := 7.0) -> void:
	var u: Vector3 = p[1] - p[0]
	var n: Vector3 = u.cross(p[2] - p[0]).normalized()
	n = -n if n.y < 0.0 else n
	if lod == 2:
		poly("", "plain", p, n, TIMBER.darkened(0.05))
		return
	var high: float = p[0].distance_to(p[3])
	band(Rect2(WOOD_TILES.position, WOOD_TILES.size * Vector2(1.0, clampf(roundf(high / unit / 0.6 * 8.0) / 8.0, 0.25, 1.0))), p, n, unit, "minesolid")


## Two-rail fence from a to b with n posts.
func post_rail(a: Vector2, b_: Vector2, n: int, h := 2.4) -> void:
	if lod == 2:
		return
	for i in n:
		var p := v3(a.lerp(b_, float(i) / (n - 1)), 0)
		timber(p - Vector3(0, 0.8, 0), p + Vector3(0, h, 0), 0.5)
		if lod == 0:
			poly("", "plain", [p + Vector3(-0.25, h, 0.25), p + Vector3(0.25, h, 0.25), p + Vector3(0.25, h, -0.25), p + Vector3(-0.25, h, -0.25)], Vector3.UP, TIMBER.lightened(0.25))
	for y: float in [0.38, 0.78]:
		timber(v3(a, h * y), v3(b_, h * y), 0.28)
