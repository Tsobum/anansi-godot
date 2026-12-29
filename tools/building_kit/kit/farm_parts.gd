class_name FarmParts
extends TowerParts
## Parts for terraced buildings on a 2x2 plot: four level steps from the back (1, highest) to the front (4). The game lifts each
## step to the land under it, so walls between steps grow with the slope and vanish on flat land. Set `step` before placing parts.

const Z: Array[float] = [-8.0, -2.6, 0.9, 4.4, 8.0]     # where the steps begin and end; the same as BuildingArt.STEPS x 8
const X := 7.9
const UNDER := -14.0     # the outer walls reach this deep into the land
const LANE := 0.85       # half the path up the middle
const EARTH := Color(0.95, 0.92, 0.88)
const LEAVES_D := Color(0.72, 0.80, 0.62)
# Cells of the "crops" layer, in pixels
const RICE := Rect2(0, 0, 256, 64)
const CORN := Rect2(256, 0, 256, 128)
const ROOTS := Rect2(0, 64, 256, 64)
const VINES := Rect2(0, 128, 256, 96)
const BERRIES := Rect2(256, 128, 256, 96)
const POLES := Rect2(0, 224, 256, 64)
const RAILS := Rect2(256, 224, 256, 64)
const IRONS := Rect2(0, 288, 256, 64)
const TIMBER_GABLE := Rect2(256, 288, 192, 128)
const SHUTTERS := Rect2(448, 288, 64, 64)
const WHEEL := Rect2(0, 352, 128, 128)
const CRATE := Rect2(128, 352, 64, 64)
const CABBAGE := Rect2(192, 352, 64, 64)
const ARCADE := Rect2(128, 416, 128, 96)
const GROUND_FLOOR := Rect2(256, 416, 192, 96)


func crop(cell: Rect2, p: Array, out: Vector3, both := false, solid := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "cropsolid" if solid else "crops", col)


## Level ground between two x on the current step.
func floor_(mat: String, x0: float, x1: float, y: float, col := Color.WHITE, z0 := NAN, z1 := NAN) -> void:
	var a: float = maxf(Z[int(step) - 1] if is_nan(z0) else z0, -7.9)
	var b: float = minf(Z[int(step)] if is_nan(z1) else z1, 7.9)
	poly("", mat, [Vector3(x0, y, b), Vector3(x1, y, b), Vector3(x1, y, a), Vector3(x0, y, a)], Vector3.UP, col)


# ---------- the outline: fields follow the land, not a square ----------

## Half the width of the current step at z. Override for another outline.
func half(_z: float) -> float:
	return X

## Front edge of step k (0 = the back of the first one) at x. Override for winding edges.
func front(k: int, _x: float) -> float:
	return clampf(Z[k], -7.85, 7.85)

## Where the sides of a step bend (0 = its back, 1 = its front), and into how many pieces its front is cut.
func bends(_k: int) -> Array:
	return [0.0, 1.0]

func pieces() -> int:
	return 1

## Point on step k: u from -1 (left) to 1 (right), v from 0 (back) to 1 (front).
func spot(k: int, u: float, v: float, y: float) -> Vector3:
	var z := lerpf(front(k - 1, u * 7.0), front(k, u * 7.0), v)
	return Vector3(u * half(z), y, z)


## The whole ground of the current step.
func field(mat: String, y: float, col := Color.WHITE) -> void:
	var k := int(step)
	var b_ := bends(k)
	for i in b_.size() - 1:
		for j in pieces():
			var u0 := lerpf(-1, 1, float(j) / pieces())
			var u1 := lerpf(-1, 1, float(j + 1) / pieces())
			poly("", mat, [spot(k, u0, b_[i + 1], y), spot(k, u1, b_[i + 1], y), spot(k, u1, b_[i], y)], Vector3.UP, col)
			poly("", mat, [spot(k, u0, b_[i + 1], y), spot(k, u1, b_[i], y), spot(k, u0, b_[i], y)], Vector3.UP, col)


func _drop(mat: String, p: Vector3, q: Vector3, out: Vector3, col: Color) -> void:
	poly("", mat, [Vector3(p.x, UNDER, p.z), Vector3(q.x, UNDER, q.z), q, p], out, col)


## Outer walls of all steps, down into the land.
func skirts(mat: String, y: float, col: Color) -> void:
	for k in range(1, 5):
		step = k
		var b_ := bends(k)
		for i in b_.size() - 1:
			for s: float in [-1.0, 1.0]:
				_drop(mat, spot(k, s, b_[i], y), spot(k, s, b_[i + 1], y), Vector3(s, 0, 0), col)
	for j in pieces():
		var u0 := lerpf(-1, 1, float(j) / pieces())
		var u1 := lerpf(-1, 1, float(j + 1) / pieces())
		step = 1
		_drop(mat, spot(1, u0, 0, y), spot(1, u1, 0, y), Vector3(0, 0, -1), col)
		step = 4
		_drop(mat, spot(4, u0, 1, y), spot(4, u1, 1, y), Vector3(0, 0, 1), col)


## Wall from step k down to the next one, with a rim on top. It grows with the slope. x0, x1: only a part of it.
func bank(k: int, y: float, mat: String, col: Color, rim: Color, thick := 0.4, x0 := NAN, x1 := NAN) -> void:
	step = k
	var n := pieces()
	for j in n:
		var p := spot(k, lerpf(-1, 1, float(j) / n), 1.0, y)
		var q := spot(k, lerpf(-1, 1, float(j + 1) / n), 1.0, y)
		if not is_nan(x0):
			p.x = maxf(p.x, x0)
			q.x = minf(q.x, x1)
			if q.x - p.x < 0.05:
				continue
		foot_step = k + 1
		foot_y = y - 0.01
		poly("", mat, [Vector3(p.x, -2.5, p.z), Vector3(q.x, -2.5, q.z), q, p], Vector3(0, 0, 1), col)
		foot_step = -1.0
		var back := Vector3(0, 0.01, -thick)
		poly("", "plain", [p + Vector3(0, 0.01, 0), q + Vector3(0, 0.01, 0), q + back, p + back], Vector3.UP, rim)


## Low earth ridge along x (or z), without ends.
func ridge(a: Vector3, b: Vector3, w: float, h: float, mat: String, col: Color) -> void:
	var s := (b - a).cross(Vector3.UP).normalized() * w
	var up := Vector3.UP * h
	for k: float in [-1.0, 1.0]:
		poly("", mat, [a + s * k, b + s * k, b + s * k * 0.45 + up, a + s * k * 0.45 + up], s * k + up, col)
	poly("", mat, [a - s * 0.45 + up, b - s * 0.45 + up, b + s * 0.45 + up, a + s * 0.45 + up], Vector3.UP, col.lightened(0.05))


## Steps of the path from step k down to the next one.
func stairs(k: int, y: float, col: Color, x0 := -LANE, x1 := LANE) -> void:
	var n := 3 if lod == 0 else 2
	for i in n:
		var z := Z[k] + 0.55 * i
		step = k + float(i + 1) / (n + 1)
		var yy := y + 0.06
		poly("", "plain", [Vector3(x0, yy, z + 0.55), Vector3(x1, yy, z + 0.55), Vector3(x1, yy, z), Vector3(x0, yy, z)], Vector3.UP, col)
		for f: Array in [[Vector3(x0, 0, z + 0.55), Vector3(x1, 0, z + 0.55), Vector3(0, 0, 1)], [Vector3(x0, 0, z), Vector3(x0, 0, z + 0.55), Vector3.LEFT], [Vector3(x1, 0, z), Vector3(x1, 0, z + 0.55), Vector3.RIGHT]]:
			foot_step = k + 1
			foot_y = yy - 0.01
			poly("", "plain", [f[0], f[1], f[1] + Vector3.UP * yy, f[0] + Vector3.UP * yy], f[2], col.darkened(0.22))
			foot_step = -1.0


## Plants in a bed: rows along x, and shorter ones across so that they stand from every side.
func plants(cell: Rect2, x0: float, x1: float, z0: float, z1: float, y: float, h: float, rows: int, across: int, per_unit: float) -> void:
	for i in rows:
		var z := lerpf(z0, z1, (i + 0.5) / rows)
		crop(part_of(cell, 0, minf(1.0, (x1 - x0) * per_unit)), [Vector3(x0, y, z), Vector3(x1, y, z), Vector3(x1, y + h, z), Vector3(x0, y + h, z)], Vector3(0, 0, 1), true)
	for i in across:
		var x := lerpf(x0, x1, (i + 0.5) / across)
		crop(part_of(cell, 0, minf(1.0, (z1 - z0) * per_unit)), [Vector3(x, y, z1), Vector3(x, y, z0), Vector3(x, y + h, z0), Vector3(x, y + h, z1)], Vector3.RIGHT, true)


## Leafy row along x: vines or berry bushes, full on every side.
func hedge(cell: Rect2, x0: float, x1: float, z: float, y: float, h: float, w: float, share := 1.0) -> void:
	for s: float in [-1.0, 1.0]:
		var a := x0 if s > 0 else x1
		var b := x1 if s > 0 else x0
		crop(part_of(cell, 0, share), [Vector3(a, y, z + w * s), Vector3(b, y, z + w * s), Vector3(b, y + h, z + w * 0.7 * s), Vector3(a, y + h, z + w * 0.7 * s)], Vector3(0, 0.2, s), false)
	var t := y + h * 0.90
	poly("", "leaf", [Vector3(x0 + 0.1, t, z + w * 0.74), Vector3(x1 - 0.1, t, z + w * 0.74), Vector3(x1 - 0.1, t, z - w * 0.74), Vector3(x0 + 0.1, t, z - w * 0.74)], Vector3.UP, Color(0.9, 0.95, 0.75) if cell == VINES else LEAVES_D)
	if lod == 0:
		for e: Array in [[x0, -1.0], [x1, 1.0]]:
			crop(part_of(cell, 0.1, 0.1 + w * 0.3), [Vector3(e[0], y, z - w * e[1] * -1.0), Vector3(e[0], y, z + w * e[1] * -1.0), Vector3(e[0], y + h, z + w * 0.7 * e[1] * -1.0), Vector3(e[0], y + h, z - w * 0.7 * e[1] * -1.0)], Vector3(e[1], 0, 0))


func cabbage(at: Vector3, r: float) -> void:
	var c := [Vector3(-r, 0.1, r), Vector3(r, 0.1, r), Vector3(r, 0.1, -r), Vector3(-r, 0.1, -r)]
	var g := Rect2(CABBAGE.position + Vector2(1, 1), CABBAGE.size - Vector2(2, 2))
	var uv := [Vector2(g.position.x, g.end.y) / 512, g.end / 512, Vector2(g.end.x, g.position.y) / 512, g.position / 512]
	for i in 4:
		poly("", "crops", [at + c[i], at + c[(i + 1) % 4], at + Vector3(0, r * 1.05, 0)], c[i] + c[(i + 1) % 4] + Vector3.UP * r, Color.WHITE, [uv[i], uv[(i + 1) % 4], g.get_center() / 512])


func tree(at: Vector3, h: float, r: float) -> void:
	pole(at, at + Vector3(0, h * 0.5, 0), 0.2, 0.16, 4 if lod == 0 else 3, LOG_D)
	var n := 6 if lod == 0 else 4
	var prof := [Vector2(r * 0.55, h * 0.36), Vector2(r, h * 0.62), Vector2(r * 0.62, h * 0.92)]
	var ring := func(q: Vector2, i: int) -> Vector3: return at + Vector3(cos(TAU * i / n) * q.x, q.y, sin(TAU * i / n) * q.x)
	for j in 2:
		for i in n:
			poly("", "leaf", [ring.call(prof[j], i), ring.call(prof[j], i + 1), ring.call(prof[j + 1], i + 1), ring.call(prof[j + 1], i)], Vector3(cos(TAU * (i + 0.5) / n), 0.35 * (j * 2 - 1), sin(TAU * (i + 0.5) / n)), LEAVES_D.lightened(0.18 * j))
	poly("", "leaf", range(n).map(func(i): return ring.call(prof[2], i)), Vector3.UP, Color.WHITE)


func _fence(cell: Rect2, p: Vector3, q: Vector3, h: float) -> void:
	var up := Vector3.UP * h
	crop(part_of(cell, 0, clampf(p.distance_to(q) / 8.0, 0.12, 1.0)), [p, q, q + up, p + up], (q - p).cross(Vector3.UP), true)


## Fence along both sides of every step, along the back, and along the front with a gap for the path.
func fences(cell: Rect2, y: float, h: float, before := false, gap := 1.6) -> void:
	var inn := 0.97
	for k in range(1, 5):
		step = k
		var b_ := bends(k)
		for i in b_.size() - 1:
			for s: float in [-inn, inn]:
				_fence(cell, spot(k, s, b_[i], y), spot(k, s, b_[i + 1], y), h)
	step = 1
	for j in 2:
		_fence(cell, spot(1, lerpf(-inn, inn, j / 2.0), 0.02, y), spot(1, lerpf(-inn, inn, (j + 1) / 2.0), 0.02, y), h)
	if before:
		step = 4
		for s: float in [-1.0, 1.0]:
			_fence(cell, Vector3(gap * s, y, front(4, gap * s) - 0.12), spot(4, inn * s, 0.985, y), h)


## Ridged roof over a rectangle. along_x: the ridge runs left to right. thatch or tiles.
func gable_roof(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, along_x: bool, thatch: bool, over := 0.5) -> void:
	var mx := (x0 + x1) / 2.0
	var mz := (z0 + z1) / 2.0
	for s: float in [-1.0, 1.0]:
		var a: Vector3     # eave, left end seen from outside; then right; then the ridge over right and left
		var b: Vector3
		var c: Vector3
		var d: Vector3
		if along_x:
			var half := (z1 - z0) / 2.0
			var drop := (top - eave) / half * over
			a = Vector3(x0 - over if s > 0 else x1 + over, eave - drop, mz + (half + over) * s)
			b = Vector3(x1 + over if s > 0 else x0 - over, a.y, a.z)
			c = Vector3(b.x, top, mz)
			d = Vector3(a.x, top, mz)
		else:
			var half := (x1 - x0) / 2.0
			var drop := (top - eave) / half * over
			a = Vector3(mx + (half + over) * s, eave - drop, z1 + over if s > 0 else z0 - over)
			b = Vector3(a.x, a.y, z0 - over if s > 0 else z1 + over)
			c = Vector3(mx, top, b.z)
			d = Vector3(mx, top, a.z)
		var out := (a - d) * Vector3(1, 0, 1) * (Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)) + Vector3.UP
		if thatch:
			pic(THATCH, [a + Vector3(0, 0.08, 0), b + Vector3(0, 0.08, 0), c + Vector3(0, 0.08, 0), d + Vector3(0, 0.08, 0)], out)
			poly("", "plain", [a.lerp(d, 0.16), b.lerp(c, 0.16), c, d], out, STRAW)
		else:
			var l := a.distance_to(b) / 3.04
			var h := a.distance_to(d) / 3.12
			poly("", "tiles", [a, b, c, d], out, Color.WHITE, [Vector2(0, h), Vector2(l, h), Vector2(l, 0), Vector2(0, 0)])
		if lod == 0:     # thick edges on the gables
			var low := Vector3.DOWN * 0.32
			var side := (a - b).normalized()
			for e: Array in [[a, d, side], [b, c, -side]]:
				poly("", "plain", [e[0], e[1], e[1] + low, e[0] + low], e[2], STRAW.darkened(0.25) if thatch else LOG_D)
			if not thatch:
				poly("", "plain", [a, b, b + low * 0.6, a + low * 0.6], out * Vector3(1, 0, 1), Color("6e3a22"))


## The two triangles under a roof.
func gables(x0: float, x1: float, z0: float, z1: float, eave: float, top: float, along_x: bool) -> void:
	var g := Rect2(TIMBER_GABLE.position + Vector2.ONE, TIMBER_GABLE.size - Vector2(2, 2))
	var uv := [Vector2(g.position.x, g.end.y) / 512, g.end / 512, Vector2(g.get_center().x, g.position.y) / 512]
	for s: float in [-1.0, 1.0]:
		var p: Array
		if along_x:
			var x := x1 if s > 0 else x0
			p = [Vector3(x, eave, z1 if s > 0 else z0), Vector3(x, eave, z0 if s > 0 else z1), Vector3(x, top, (z0 + z1) / 2)]
		else:
			var z := z1 if s > 0 else z0
			p = [Vector3(x0 if s > 0 else x1, eave, z), Vector3(x1 if s > 0 else x0, eave, z), Vector3((x0 + x1) / 2, top, z)]
		poly("", "cropsolid", p, Vector3(s, 0, 0) if along_x else Vector3(0, 0, s), Color.WHITE, uv)


## Four walls of a room: [front, right, back, left], as frames.
func room(x0: float, x1: float, z0: float, z1: float) -> Array[Dictionary]:
	var c := [Vector2(x0, z1), Vector2(x1, z1), Vector2(x1, z0), Vector2(x0, z0)]
	var out: Array[Dictionary] = []
	for i in 4:
		out.append(frame(c[i], c[(i + 1) % 4], Vector2((x0 + x1) / 2, (z0 + z1) / 2)))
	return out


func plain_wall(mat: String, f: Dictionary, y0: float, y1: float, col := Color.WHITE) -> void:
	poly("", mat, [P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n, col)


func crate(x: float, z: float, y: float, r: float) -> void:
	for f in room(x - r, x + r, z - r, z + r):
		on_wall(CRATE, f, 0, r * 2, y, y + r * 2, 0.0, "cropsolid")
	poly("", "wood", [Vector3(x - r, y + r * 2, z + r), Vector3(x + r, y + r * 2, z + r), Vector3(x + r, y + r * 2, z - r), Vector3(x - r, y + r * 2, z - r)], Vector3.UP, Color.WHITE)


func chimney(x: float, z: float, y0: float, y1: float) -> void:
	block("stone", x - 0.45, x + 0.45, y0, y1, z - 0.45, z + 0.45, Color(0.8, 0.77, 0.72), DARK)
	if lod == 0:
		block("plain", x - 0.58, x + 0.58, y1 - 0.4, y1 + 0.05, z - 0.58, z + 0.58, ROCK, DARK)
