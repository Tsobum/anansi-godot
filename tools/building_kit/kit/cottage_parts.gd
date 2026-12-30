class_name CottageParts
extends RiadParts
## Stone cottages and a round tower in a garden: turf and mossy slates, arched windows with shutters, roses, ferns, stone stairs
## with an iron rail. Pictures: tools/make_cottage_layers.py.

const TURF_ROOF := Rect2(0, 0, 256, 128)
const HONEY_SLATE := Rect2(256, 0, 128, 128)
const GREY_SLATE := Rect2(384, 0, 128, 128)
const SHUTTERED := Rect2(0, 128, 112, 112)
const SAGE_WINDOW := Rect2(112, 128, 128, 96)
const SAGE_SMALL := Rect2(240, 128, 64, 80)
const SAGE_DOOR := Rect2(304, 128, 64, 112)
const ARCHED_DOOR := Rect2(368, 128, 80, 112)
const CASEMENT := Rect2(448, 128, 64, 96)
const LEADED_LIT := Rect2(0, 240, 80, 96)
const LEADED := Rect2(80, 240, 80, 96)
const WINDOW_BOX := Rect2(160, 240, 96, 48)
const ROSE_FALL := Rect2(256, 240, 256, 128)
const ROSE_TREE := Rect2(0, 336, 128, 144)
const BALL_TREE := Rect2(128, 336, 64, 96)
const WHITE_TUB := Rect2(192, 336, 64, 80)
const IRON_RAILS := Rect2(256, 368, 128, 48)
const BIG_FERN := Rect2(384, 368, 128, 80)
const LOW_FLOWERS := Rect2(128, 432, 128, 48)
const CLIPPED := Rect2(256, 416, 128, 48)
const IRON_BENCH := Rect2(384, 448, 96, 60)
const EDGING := Rect2(0, 480, 256, 32)
const IVY_EAVE := Rect2(256, 464, 128, 48)
const HONEY := Color(1.18, 1.04, 0.82)
const GARDEN := Color("83994a")
const FLAGSTONE := Color("bdb39c")


func k_(cell: Rect2, p: Array, out: Vector3, solid := false, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "cottagesolid" if solid else "cottage", col)


func on_k(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.05) -> void:
	on_wall(cell, f, u - w / 2.0, u + w / 2.0, y0, y1, d, "cottage")


## A row of stones or low flowers along a line on the ground.
func border(cell: Rect2, a: Vector2, b_: Vector2, h: float, y := 0.04) -> void:
	if lod == 2:
		return
	var share := clampf(a.distance_to(b_) / (h * cell.size.x / cell.size.y), 0.15, 1.0)
	k_(part_of(cell, 0.0, share), [v3(a, y), v3(b_, y), v3(b_, y + h), v3(a, y + h)], Vector3((b_ - a).orthogonal().x, 0, (b_ - a).orthogonal().y), false, true)


func plant(cell: Rect2, at: Vector3, w: float, h: float, turn := 45.0) -> void:
	if lod < 2:
		crossed(cell, at, w, h, turn, "cottage")


func stone(at: Vector3, r: float, h: float) -> void:
	if lod > 0:
		return
	pole(at, at + Vector3(0, h, 0), r, r * 0.62, 5, ROCK_GREY)
	flat_disc(Vector2(at.x, at.z), r * 0.62, at.y + h, 5, true, ROCK_GREY.lerp(MOSS, 0.55))


const ROCK_GREY := Color("98968e")


## Chimney of stone with a cap; pot_: a clay pot on it.
func chimney_stack(x: float, z: float, y0: float, y1: float, r: float, col: Color, clay := false) -> void:
	for f in room(x - r, x + r, z - r, z + r):
		wall("fieldstone" if lod < 2 else "plain", f, y0, y1, col if lod < 2 else col * Color("aaa394"))
	block("plain", x - r - 0.12, x + r + 0.12, y1 - 0.3, y1, z - r - 0.12, z + r + 0.12, CHALK * col, CHALK * col)
	if clay:
		pole(Vector3(x, y1, z), Vector3(x, y1 + 0.85, z), r * 0.6, r * 0.45, 6 if lod == 0 else 4, TERRA)
		flat_disc(Vector2(x, z), r * 0.45, y1 + 0.84, 6 if lod == 0 else 4, true, DARK)
	else:
		var k := r * 0.6
		poly("", "plain", [Vector3(x - k, y1 + 0.02, z + k), Vector3(x + k, y1 + 0.02, z + k), Vector3(x + k, y1 + 0.02, z - k), Vector3(x - k, y1 + 0.02, z - k)], Vector3.UP, DARK)


## Stone stairs around a tower, open below, with an iron rail. Angles as in polar(); they may fall or rise.
func stone_stairs(c: Vector2, r0: float, r1: float, a0: float, a1: float, y0: float, y1: float, steps: int) -> void:
	var n := steps if lod == 0 else steps / 2 if lod == 1 else steps / 4
	var turn := signf(a1 - a0)
	var h := (y1 - y0) / n
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		var y := y0 + h * (i + 1)
		var p := [polar(c, r0, a, y), polar(c, r0, z, y), polar(c, r1, z, y), polar(c, r1, a, y)]
		poly("", "plain", p, Vector3.UP, FLAGSTONE.lightened(0.16 - 0.08 * (i % 2)))
		poly("", "plain", [polar(c, r0, a, y - h), polar(c, r1, a, y - h), p[3], p[0]], polar(O_C, 1.0, a - 90.0 * turn), FLAGSTONE.darkened(0.12))
		if lod == 0:
			poly("", "plain", [polar(c, r0, a, y - h - 0.3), polar(c, r0, z, y - 0.3), polar(c, r1, z, y - 0.3), polar(c, r1, a, y - h - 0.3)], Vector3.DOWN, FLAGSTONE.darkened(0.45))
	var m := maxi(2, n / 2)
	for i in m:
		var a := lerpf(a0, a1, float(i) / m)
		var z := lerpf(a0, a1, float(i + 1) / m)
		var u := polar(c, r1, a, lerpf(y0, y1, float(i) / m) + 0.1)
		var v := polar(c, r1, z, lerpf(y0, y1, float(i + 1) / m) + 0.1)
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		var up := Vector3(0, 0.85, 0)
		k_(part_of(IRON_RAILS, 0.0, 0.5), [u, v, v + up, u + up], out, false, true)
		poly("", "plain", [u - Vector3(0, 0.42, 0), v - Vector3(0, 0.42, 0), v + Vector3(0, 0.12, 0), u + Vector3(0, 0.12, 0)], out, FLAGSTONE.darkened(0.04))
