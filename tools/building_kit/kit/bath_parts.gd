class_name BathParts
extends FarmParts
## Marble, gold and teal: round pools, columns, domes, curved walls. Angles are in degrees seen from above:
## 0 = right (+X), 90 = front (+Z), 180 = left, 270 = back.

const IVORY := Color("dcc9b3")
const IVORY_L := Color("eadac5")
const ROSE := Color("d9b3a0")
const GOLD := Color("cf9f48")
const GOLD_D := Color("a87a34")
const TERRA := Color("b8683c")
const GREY := Color("b9b4a8")
const MARBLE := Rect2(0, 0, 256, 128)
const FRIEZE := Rect2(256, 0, 256, 48)
const MOSAIC := Rect2(256, 48, 256, 48)
const CURTAIN_RED := Rect2(256, 96, 64, 128)
const CURTAIN_TEAL := Rect2(320, 96, 64, 128)
const PEDIMENT := Rect2(384, 96, 128, 128)
const DOME := Rect2(0, 128, 128, 128)
const FALLS := Rect2(128, 128, 64, 128)
const FINE_DOOR := Rect2(192, 128, 64, 96)
const LATTICE_WINDOW := Rect2(0, 256, 48, 80)
const SUN := Rect2(48, 256, 80, 80)
const FLOWERS := Rect2(128, 256, 128, 96)
const PLANTER := Rect2(256, 224, 128, 64)
const HEARTH := Rect2(384, 224, 128, 64)


func b(cell: Rect2, p: Array, out: Vector3, both := false, solid := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "bathsolid" if solid else "bath", col)


func polar(c: Vector2, r: float, deg: float, y := 0.0) -> Vector3:
	return Vector3(c.x + cos(deg_to_rad(deg)) * r, y, c.y + sin(deg_to_rad(deg)) * r)


func arc_points(c: Vector2, r: float, a0: float, a1: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		var p := polar(c, r, lerpf(a0, a1, float(i) / n))
		out.append(Vector2(p.x, p.z))
	return out


## Curved wall. A cell runs along it once every `per` pieces; without a cell it is plain. inward: it faces the centre.
func curve(c: Vector2, r: float, y0: float, y1: float, a0: float, a1: float, n: int, col: Color, cell := Rect2(), per := 4, inward := false, r1 := NAN) -> void:
	var top := r if is_nan(r1) else r1
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		var p := [polar(c, r, a, y0), polar(c, r, z, y0), polar(c, top, z, y1), polar(c, top, a, y1)]
		var out: Vector3 = (p[0] + p[1]) / 2.0 - Vector3(c.x, y0, c.y)
		if inward:
			out = -out
		if cell.size.x > 0.0:
			var f := float(i % per) / per
			b(part_of(cell, f, f + 1.0 / per), p, out, false, true, col)
		else:
			poly("", "plain", p, out, col)


## Flat ring, or a disc when r0 is 0.
func flat_ring(c: Vector2, r0: float, r1: float, y: float, a0: float, a1: float, n: int, col: Color, mat := "plain") -> void:
	if r0 <= 0.0 and is_equal_approx(a1 - a0, 360.0):
		poly("", mat, range(n).map(func(i): return polar(c, r1, 360.0 * i / n, y)), Vector3.UP, col)
		return
	for i in n:
		var a := lerpf(a0, a1, float(i) / n)
		var z := lerpf(a0, a1, float(i + 1) / n)
		poly("", mat, [polar(c, r0, a, y), polar(c, r0, z, y), polar(c, r1, z, y), polar(c, r1, a, y)], Vector3.UP, col)


func marble_column(at: Vector3, h: float, r: float) -> void:
	var n := 6 if lod == 0 else 4
	if lod == 0:
		block("plain", at.x - r * 1.5, at.x + r * 1.5, at.y, at.y + 0.22, at.z - r * 1.5, at.z + r * 1.5, IVORY, IVORY_L)
		pole(at + Vector3(0, 0.2, 0), at + Vector3(0, 0.36, 0), r * 1.3, r * 1.15, n, GOLD)
	pole(at + Vector3(0, 0.2, 0), at + Vector3(0, h - 0.4, 0), r, r * 0.88, n, ROSE.lerp(IVORY_L, 0.55))
	pole(at + Vector3(0, h - 0.5, 0), at + Vector3(0, h, 0), r * 0.95, r * 1.7, n if lod == 0 else 4, GOLD)


## Balustrade between two points, on both sides visible, with a stone rail.
func rail_between(p: Vector3, q: Vector3, h := 0.85) -> void:
	var len_ := p.distance_to(q)
	var side := (q - p).cross(Vector3.UP).normalized()
	var up := Vector3.UP * h
	for s: float in [-1.0, 1.0]:
		quad("balusters", Rect2(0, 0, maxf(0.25, roundf(len_ / 0.36) / 4.0), 1), [p, q, q + up, p + up], side * s, IVORY_L)
	var w := side * 0.14
	poly("", "plain", [p + up + w, q + up + w, q + up - w, p + up - w], Vector3.UP, IVORY_L)
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [p + up + w * s, q + up + w * s, q + up * 0.86 + w * s, p + up * 0.86 + w * s], side * s, IVORY)


func pedestal(at: Vector3, h := 1.05, r := 0.24) -> void:
	block("plain", at.x - r, at.x + r, at.y, at.y + h, at.z - r, at.z + r, IVORY, IVORY_L)


func flower_urn(at: Vector3, col: Color) -> void:
	pole(at, at + Vector3(0, 0.4, 0), 0.12, 0.3, 5, IVORY_L)
	pole(at + Vector3(0, 0.36, 0), at + Vector3(0, 0.62, 0), 0.38, 0.32, 5, Color("5f8a45"))
	pole(at + Vector3(0, 0.6, 0), at + Vector3(0, 0.84, 0), 0.33, 0.06, 5, col)


func cypress(at: Vector3, h := 2.7) -> void:
	var r := 0.4
	for f in room(at.x - r, at.x + r, at.z - r, at.z + r):
		if lod == 0:
			b(part_of(PLANTER, 0, 0.5), [P(f, 0, at.y - 0.6, 0), P(f, r * 2, at.y - 0.6, 0), P(f, r * 2, at.y + 0.75, 0), P(f, 0, at.y + 0.75, 0)], f.n, false, true)
		else:
			poly("", "plain", [P(f, 0, at.y - 0.6, 0), P(f, r * 2, at.y - 0.6, 0), P(f, r * 2, at.y + 0.75, 0), P(f, 0, at.y + 0.75, 0)], f.n, IVORY.darkened(0.1))
	poly("", "plain", [at + Vector3(-r, 0.75, r), at + Vector3(r, 0.75, r), at + Vector3(r, 0.75, -r), at + Vector3(-r, 0.75, -r)], Vector3.UP, LOG_D)
	var n := 6 if lod == 0 else 4
	pole(at + Vector3(0, 0.75, 0), at + Vector3(0, 0.75 + h * 0.3, 0), 0.24, 0.38, n, Color("3f6b3c"))
	pole(at + Vector3(0, 0.75 + h * 0.3, 0), at + Vector3(0, 0.75 + h, 0), 0.38, 0.0, n, Color("4d7c45"))


## Falling water: a strip along the points, `w` to each side of it.
func falls(points: Array, side: Vector3, out: Vector3) -> void:
	var n := points.size() - 1
	for i in n:
		var c := Rect2(FALLS.position.x, FALLS.position.y + FALLS.size.y * i / n, FALLS.size.x, FALLS.size.y / n)
		b(c, [points[i + 1] - side, points[i + 1] + side, points[i] + side, points[i] - side], out + Vector3.UP * 0.3, true)


func figure(at: Vector3, turn: float) -> void:
	var f := Basis(Vector3.UP, deg_to_rad(turn))
	var c := GREY.lerp(IVORY_L, 0.65)
	pole(at, at + Vector3(0, 0.85, 0), 0.3, 0.17, 6, c)
	pole(at + Vector3(0, 0.85, 0), at + Vector3(0, 1.3, 0), 0.16, 0.24, 6, c.lightened(0.08))
	pole(at + Vector3(0, 1.3, 0), at + Vector3(0, 1.42, 0), 0.22, 0.07, 6, c.lightened(0.1))
	pole(at + Vector3(0, 1.4, 0), at + Vector3(0, 1.72, 0), 0.11, 0.12, 5, c.lightened(0.1), true)
	pole(at + f * Vector3(0.2, 1.25, 0), at + f * Vector3(0.5, 1.85, 0.1), 0.07, 0.05, 3, c)
	pole(at + f * Vector3(-0.2, 1.25, 0), at + f * Vector3(-0.3, 0.85, 0.15), 0.07, 0.05, 3, c)
	pole(at + f * Vector3(0.5, 1.85, 0.1), at + f * Vector3(0.52, 2.08, 0.1), 0.1, 0.0, 4, GOLD)


func amphora(at: Vector3, h: float) -> void:
	pole(at, at + Vector3(0, h * 0.6, 0), h * 0.16, h * 0.34, 6, TERRA)
	pole(at + Vector3(0, h * 0.6, 0), at + Vector3(0, h * 0.85, 0), h * 0.34, h * 0.14, 6, TERRA.lightened(0.08))
	pole(at + Vector3(0, h * 0.85, 0), at + Vector3(0, h, 0), h * 0.13, h * 0.2, 6, TERRA.darkened(0.12), true)
