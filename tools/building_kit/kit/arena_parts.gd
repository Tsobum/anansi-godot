class_name ArenaParts
extends HallParts
## Round arenas on a 4x4 plot: rings of pictures around the middle, seats, sand, plain flags. Pictures: tools/make_arena_layers.py.
## Angles as in BathParts: 0 = right (+X), 90 = front (+Z), 180 = left, 270 = back. The front corner of the view is 45.

const O := Vector2.ZERO
const PALISADE := Rect2(0, 0, 256, 96)
const SEATS := Rect2(256, 0, 128, 96)
const BENCHES := Rect2(384, 0, 128, 96)
const ARCHES := Rect2(0, 96, 192, 128)
const ATTIC := Rect2(192, 96, 192, 96)
const WORN_BRICK := Rect2(384, 96, 128, 96)
const GALLERY := Rect2(0, 224, 128, 96)
const RED_FLAG := Rect2(128, 224, 96, 48)
const YELLOW_FLAG := Rect2(128, 272, 96, 48)
const BLUE_FLAG := Rect2(224, 224, 96, 48)
const DRAPE := Rect2(224, 272, 64, 48)
const SKULL := Rect2(320, 192, 96, 96)
const SAIL := Rect2(416, 192, 96, 96)
const PODIUM := Rect2(0, 320, 128, 64)
const DOORS := Rect2(128, 320, 128, 64)
const COLUMNS := Rect2(0, 384, 128, 64)
const RING_ROPES := Rect2(0, 448, 128, 48)
const SAND := Rect2(256, 320, 192, 192)
const MARBLE_ := Color("d8c9a8")
const TIMBER := Color("91643f")


func a_(cell: Rect2, p: Array, out: Vector3, solid := true, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "arenasolid" if solid else "arena", col)


func inside(mid: float, from: float, to: float) -> bool:
	return fposmod(mid - from, 360.0) < to - from


## Ring of pictures from (r0, y0) up to (r1, y1). The cell runs along `per` pieces. gaps: [from, to] left open.
func band(cell: Rect2, r0: float, y0: float, r1: float, y1: float, n: int, per: int, inward := false, solid := true, gaps: Array = [], col := Color.WHITE, both := false, a0 := 0.0, a1 := 360.0) -> void:
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		var mid := fposmod((a + z) / 2.0, 360.0)
		if gaps.any(func(g: Array) -> bool: return inside(mid, g[0], g[1])):
			continue
		var out := polar(O, 1.0, mid)
		var k := i % per
		var c := part_of(cell, float(k) / per, float(k + 1) / per)
		# From outside angles run right to left, from inside left to right
		var p := [polar(O, r0, a, y0), polar(O, r0, z, y0), polar(O, r1, z, y1), polar(O, r1, a, y1)] if inward else [polar(O, r0, z, y0), polar(O, r0, a, y0), polar(O, r1, a, y1), polar(O, r1, z, y1)]
		var up := 1.0 if absf(r1 - r0) > 0.8 else 0.0
		a_(c, p, (-out if inward else out) + Vector3.UP * up, solid, both, col)


## Plain ring: top between two radii, and its outer (and inner) face.
func ledge(r0: float, r1: float, y: float, h: float, n: int, col: Color, gaps: Array = [], inner := false) -> void:
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		if gaps.any(func(g: Array) -> bool: return inside((a + z) / 2.0, g[0], g[1])):
			continue
		var out := polar(O, 1.0, (a + z) / 2.0)
		poly("", "plain", [polar(O, r0, a, y), polar(O, r0, z, y), polar(O, r1, z, y), polar(O, r1, a, y)], Vector3.UP, col.lightened(0.12))
		if h > 0.0:
			poly("", "plain", [polar(O, r1, a, y - h), polar(O, r1, z, y - h), polar(O, r1, z, y), polar(O, r1, a, y)], out, col)
			if inner:
				poly("", "plain", [polar(O, r0, a, y - h), polar(O, r0, z, y - h), polar(O, r0, z, y), polar(O, r0, a, y)], -out, col.darkened(0.1))


## The sand, a round picture seen from above.
func sand(r: float, y: float, n: int, turn := 0.0) -> void:
	var m := SAND.get_center()
	for i in n:
		var p := [Vector3(0, y, 0), polar(O, r, 360.0 * i / n, y), polar(O, r, 360.0 * (i + 1) / n, y)]
		poly("", "arenasolid", p, Vector3.UP, Color(0.86, 0.79, 0.68), p.map(func(v: Vector3) -> Vector2: return (m + Vector2(v.x, v.z).rotated(turn) / r * 94.0) / 512.0))


## Flag on a pole; it blows the way of the town's wind.
func pennant(at: Vector3, h: float, cell: Rect2, w := 1.7) -> void:
	pole(at, at + Vector3(0, h, 0), 0.09, 0.07, 4 if lod == 0 else 3, LOG_D)
	if lod == 0:
		pole(at + Vector3(0, h, 0), at + Vector3(0, h + 0.45, 0), 0.13, 0.0, 4, STEEL)
	var d := Vector3(0.9, 0, 0.43).normalized() * w
	var top := at + Vector3(0, h - 0.05, 0)
	a_(cell, [top - Vector3(0, w * 0.5, 0), top - Vector3(0, w * 0.5, 0) + d, top + d, top], d.cross(Vector3.UP), false, true)


## Something flat that stands at an angle and distance: faces the middle (or away from it).
func stand(cell: Rect2, deg: float, r: float, y: float, w: float, h: float, mat := "hall", lean := 0.0, both := true) -> void:
	var c := polar(O, r, deg, y)
	var s := polar(O, w / 2.0, deg + 90.0)
	var up := Vector3(0, h, 0) + polar(O, lean, deg)
	pic(cell, [c - s, c + s, c + s + up, c - s + up], -polar(O, 1.0, deg), both, mat)
