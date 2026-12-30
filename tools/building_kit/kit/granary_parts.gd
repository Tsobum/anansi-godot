class_name GranaryParts
extends DockParts
## Granaries on stone feet, which keep mice and damp out. They have no ground and no base: the feet reach deep into the land, and
## what lies around stands on the land itself (`free`, `on_land`). Pictures: tools/make_granary_layers.py.

const BOARDS_RED := Rect2(0, 0, 128, 96)
const END_DOOR := Rect2(128, 0, 96, 96)
const BRACED_BOARDS := Rect2(224, 0, 160, 80)
const DOUBLE_DOOR := Rect2(384, 0, 128, 80)
const BRICK_1 := Rect2(0, 96, 96, 112)
const BRICK_2 := Rect2(96, 96, 96, 112)
const BARN_DOOR := Rect2(192, 96, 96, 112)
const HUNG_TILES := Rect2(288, 96, 160, 96)
const CORN_BASKET := Rect2(448, 96, 64, 80)
const MOSS_ := Rect2(0, 224, 128, 64)
const STRAW_ := Rect2(128, 224, 96, 48)
const ROUGH_STONE := Rect2(224, 208, 64, 64)
const DRY_WALL := Rect2(288, 192, 128, 64)
const ROOT := -8.0     # how deep the feet reach: a whole tile, for steep land
const STONE_ := Color("b3aea0")
const RIDGE_ := Color("bd6242")


func g_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "granarysolid" if solid else "granary", col)


func on_g(cell: Rect2, f: Dictionary, u0: float, u1: float, y0: float, y1: float, d := 0.0) -> void:
	on_wall(cell, f, u0, u1, y0, y1, d, "granarysolid")


## Things on the land in one of the four quarters: 1 back left, 2 back right, 3 front right, 4 front left.
func on_land(quarter: int, build: Callable) -> void:
	step = quarter
	build.call()
	step = 0.0


## Stone foot with a slab on top. h: height of the slab's top.
func staddle(x: float, z: float, h: float, r := 0.85) -> void:
	var k := h - 0.6
	for i in 4:
		var a := polar(Vector2(x, z), r * 1.05, 90.0 * i + 45.0)
		var b_ := polar(Vector2(x, z), r * 1.05, 90.0 * i + 135.0)
		var c := polar(Vector2(x, z), r * 0.72, 90.0 * i + 135.0)
		var d := polar(Vector2(x, z), r * 0.72, 90.0 * i + 45.0)
		var out := polar(O_C, 1.0, 90.0 * i + 90.0)
		var up := func(v: Vector3, y: float) -> Vector3: return Vector3(v.x, y, v.z)
		if lod < 2:
			g_(ROUGH_STONE, [up.call(b_, 0.0), up.call(a, 0.0), up.call(d, k), up.call(c, k)], out, true)
			poly("", "plain", [up.call(b_, ROOT), up.call(a, ROOT), up.call(a, 0.0), up.call(b_, 0.0)], out, STONE_.darkened(0.08))
		else:
			poly("", "plain", [up.call(b_, ROOT), up.call(a, ROOT), up.call(d, k), up.call(c, k)], out, STONE_)
	var n := 8 if lod == 0 else 4
	pole(Vector3(x, k - 0.08, z), Vector3(x, h, z), r * 1.25, r * 1.4, n, STONE_.lightened(0.08))
	if lod == 0:
		pole(Vector3(x, h - 0.12, z), Vector3(x, h, z), r * 1.4, r * 1.15, n, STONE_.lightened(0.16), true)


## Roof face of any shape with a repeating picture; p[0] to p[1] is its eave.
func slope(mat: String, p: Array, col := Color.WHITE) -> void:
	var u: Vector3 = (p[1] - p[0]).normalized()
	var n: Vector3 = u.cross(p[2] - p[0]).normalized()
	if n.y < 0.0:
		n = -n
	var v := n.cross(u)
	if v.y < 0.0:
		v = -v
	poly("", mat, p, n, col, p.map(func(q: Vector3) -> Vector2: return Vector2((q - p[0]).dot(u), -(q - p[0]).dot(v)) / float(PER[mat])))
	if lod == 0:
		var d := Vector3(0, -0.28, 0)
		poly("", "plain", p.map(func(q: Vector3) -> Vector3: return q + d), -n, LOG_D.darkened(0.1))
		poly("", "plain", [p[0], p[1], p[1] + d, p[0] + d], n * Vector3(1, 0, 1), RIDGE_.darkened(0.25))


## Patch of moss on a roof face: at a point, w wide along `u`, h up the slope `v`.
func mossy_patch(at: Vector3, u: Vector3, v: Vector3, w: float, h: float) -> void:
	if lod == 2:
		return
	var n := u.cross(v)
	if n.y < 0.0:
		n = -n
	at += n.normalized() * 0.06
	g_(MOSS_, [at - u * w / 2 - v * h / 2, at + u * w / 2 - v * h / 2, at + u * w / 2 + v * h / 2, at - u * w / 2 + v * h / 2], n)


func hip(a: Vector3, b_: Vector3) -> void:
	if lod < 2:
		pole(a + Vector3(0, 0.03, 0), b_ + Vector3(0, 0.03, 0), 0.2, 0.2, 4 if lod == 0 else 3, RIDGE_)


## Beam ends that cross at a corner.
func crossing(x: float, z: float, y: float, col: Color) -> void:
	if lod > 0:
		return
	block("plain", x - 0.7, x + 0.7, y, y + 0.55, z - 0.28, z + 0.28, col, col.lightened(0.12))
	block("plain", x - 0.28, x + 0.28, y, y + 0.55, z - 0.7, z + 0.7, col.lightened(0.04), col.lightened(0.12))


func basket_(at: Vector3, k := 1.0) -> void:
	if lod == 2:
		return
	crossed(CORN_BASKET, at, 1.7 * k, 2.1 * k, 30.0, "granary")


## Ladder of two poles with rungs, from the land up to an edge; it goes on under the ground, for a slope.
func ladder_(foot: Vector3, top: Vector3, w: float) -> void:
	if lod == 2:
		return
	var d := top - foot
	var low := foot - d * 0.5
	var s := d.cross(Vector3.UP).normalized() * w / 2.0
	for k: float in [-1.0, 1.0]:
		pole(low + s * k, top + s * k, 0.11, 0.1, 4 if lod == 0 else 3, LOG)
	if lod == 0:
		for i in range(-2, 6):
			var p := foot + d * (0.1 + 0.155 * i)
			pole(p - s, p + s, 0.07, 0.07, 3, LOG.lightened(0.08))
