class_name WildKinds
extends OldTreeParts
## Weeping willow, palm and birch: our own faceted shapes in the colours of the wild trees. Willow and birch follow the seasons, the palm stays green.

const WILLOW: Array[Color] = [Color("8fa858"), Color("7b9a4e"), Color("a3b566"), Color("688a48"), Color("b4be72")]
const WILLOW_SHADE: Array[Color] = [Color("57785a"), Color("66855a"), Color("4a6a58"), Color("7a8a56")]
const BIRCH: Array[Color] = [Color("a9c464"), Color("95b858"), Color("bccd74"), Color("84a850"), Color("cfd07a")]
const BIRCH_SHADE: Array[Color] = [Color("7c9a5c"), Color("6b8c5e"), Color("98a05c"), Color("5e8064")]
const PALM: Array[Color] = [Color("7ea64c"), Color("6b9645"), Color("8fb258"), Color("5c883f")]
const WHITE_BARK: Array[Color] = [Color("ece4d4"), Color("ddd3c2"), Color("f3ecdd"), Color("a59c9c")]
const PALM_BARK: Array[Color] = [Color("b08a60"), Color("9c7650"), Color("bd976a"), Color("6c5248")]

var sunny := GREEN
var shady := TEAL


func _clump_colour(side_: float, _high: float) -> Color:
	return sunny[rng.randi() % sunny.size()] if side_ + rng.randf_range(-0.2, 0.2) > 0.0 else shady[rng.randi() % shady.size()]


## A hanging lock of leaves: out from the crown, over a shoulder and down to a point. Closed behind, so it has a shade side.
func lock(a: float, from: Vector3, out: float, low: float, w: float) -> void:
	var d := round_(a, 1.0, 0.0)
	var s := Vector3(-d.z, 0, d.x)
	var sway := s * rng.randf_range(-0.35, 0.35)
	var spine := [from, from + d * out * 0.72 + Vector3(0, -0.25 if lod == 0 else -0.95, 0), from + d * out + sway * 0.5 + Vector3(0, -(from.y - low) * 0.42, 0), from + d * out * 0.97 + sway + Vector3(0, low - from.y, 0)]
	var wide := [w * 0.55, w, w * 0.86, 0.0]
	if lod > 0:
		spine = [spine[0], spine[1] + d * out * 0.12, spine[3]]
		wide = [w * 0.6, w * 1.05, 0.0]
	var c := _clump_colour(d.z, 0.0)
	leaf = 1.0
	for i in spine.size() - 1:
		var p: Vector3 = spine[i]
		var q: Vector3 = spine[i + 1]
		var ridge := d * w * 0.30 + Vector3(0, w * 0.12, 0)
		var deep := c.darkened(0.05 + 0.07 * i)
		for k: float in [-1.0, 1.0]:
			var n := (d + s * k * 0.9 + Vector3(0, 0.35 if i == 0 else 0.05, 0)).normalized()
			var e := deep.lightened(0.07) if k * s.x + 0.4 * d.z > 0.0 else deep.darkened(0.07)
			var p1: Vector3 = p + s * k * wide[i]
			var q1: Vector3 = q + s * k * wide[i + 1]
			poly("", "plain", [p + ridge, q + ridge * (0.0 if wide[i + 1] == 0.0 else 1.0), p1], n, e)
			if wide[i + 1] > 0.0:
				poly("", "plain", [q + ridge, q1, p1], n, e)
		if lod == 0 or i > 0: # its back
			poly("", "plain", [p - s * wide[i], p + s * wide[i], q + s * wide[i + 1]], -d, deep.darkened(0.16))
			if wide[i + 1] > 0.0:
				poly("", "plain", [p - s * wide[i], q + s * wide[i + 1], q - s * wide[i + 1]], -d, deep.darkened(0.16))
	leaf = 0.0


func willow_tree(seed_: int) -> void:
	rng.seed = seed_
	sunny = WILLOW
	shady = WILLOW_SHADE
	var c := Vector3(0.1, 8.6, 0)
	if lod == 2:
		wood([Vector3(0, -0.4, 0), Vector3(0.1, 6.5, 0)], [0.85, 0.5], 3, GREY_BARK)
		for i in 7: # a cap, and a skirt that ends in points
			var a := 360.0 * i / 7.0
			var col := _clump_colour(sin(deg_to_rad(a + 26.0)), 0.0)
			var p := c + round_(a, 4.1, -0.6)
			var q := c + round_(a + 51.4, 4.1, -0.6)
			leaf = 1.0
			poly("", "plain", [c + Vector3(0, 3.0, 0), p, q], round_(a + 26.0, 1.0, 0.8), col.lightened(0.05))
			poly("", "plain", [p, q, c + round_(a + 26.0, 4.3, -5.9)], round_(a + 26.0, 1.0, 0.0), col.darkened(0.12))
			leaf = 0.0
		return
	var trunk := [Vector3(-0.2, -0.4, 0), Vector3(-0.1, 1.0, 0.05), Vector3(0.25, 2.8, 0.1), Vector3(0.1, 4.6, 0), Vector3(0.0, 7.2, 0)]
	if lod == 0:
		wood(trunk, [1.35, 0.98, 0.84, 0.74, 0.35], 7, GREY_BARK, 0.25)
		knot(Vector3(-0.35, 2.3, 0.80), Vector3(-0.35, 0.05, 0.9), 0.28, GREY_BARK)
		for v: Array in [[25, 2.6, 8.0], [140, 2.7, 8.2], [215, 2.5, 7.7], [310, 2.6, 8.1]]:
			wood([trunk[3], round_(v[0], v[1] * 0.45, 6.0), round_(v[0], v[1], v[2])], [0.46, 0.32, 0.12], 4, GREY_BARK)
	else:
		wood([trunk[0], trunk[2], trunk[4]], [1.2, 0.84, 0.4], 4, GREY_BARK)
	roots(5 if lod == 0 else 3, 0.95, 2.7, GREY_BARK)
	clump(c + Vector3(0, 0.55 if lod == 0 else 1.25, 0), 2.7, c - Vector3(0, 0, 2 if lod == 1 else 0), 4.0, 0.86)
	# Three curtains over each other, no two locks equally long, so that the trunk shows here and there
	var rows := [[13, 1.9, 0.5, 2.0, 2.9, 0.9, 4.0, 0.92], [10, 1.2, 1.7, 2.1, 2.7, 4.2, 6.4, 0.95], [7, 0.2, 2.75, 2.0, 2.4, 6.9, 8.4, 0.95]] if lod == 0 else [[9, 1.7, 0.6, 2.2, 2.7, 1.2, 3.2, 1.25], [6, 0.6, 2.2, 2.3, 2.7, 5.0, 6.6, 1.35]]
	for r: Array in rows:
		for i in int(r[0]):
			var a: float = 360.0 * i / r[0] + r[2] * 40.0 + rng.randf_range(-8, 8)
			lock(a, c + round_(a, r[1], r[2]), rng.randf_range(r[3], r[4]), rng.randf_range(r[5], r[6]), r[7] * rng.randf_range(0.85, 1.15))


## A frond: a rib that rises and bends over, with leaflets like the teeth of a saw on both sides.
func frond(a: float, from: Vector3, l: float, rise: float, fall: float, w: float, tint: Color) -> void:
	var d := round_(a, 1.0, 0.0)
	var s := Vector3(-d.z, 0, d.x)
	var n: int = [4, 2, 1][lod]
	var at := func(t: float) -> Vector3: return from + d * l * (t - 0.12 * t * t) + Vector3(0, rise * t * 2.0 - (rise * 2.0 + fall) * t * t, 0)
	leaf = 2.0
	for i in n:
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var p: Vector3 = at.call(t0)
		var q: Vector3 = at.call(t1)
		var wide: float = w * [0.62, 1.0, 0.86, 0.5][i] if lod == 0 else w * [0.95, 0.75][i]
		for k: float in [-1.0, 1.0]:
			var tip: Vector3 = p.lerp(q, 0.95 if lod < 2 else 0.5) + s * k * wide + Vector3(0, -wide * 0.5, 0)
			var root_: Vector3 = p + s * k * wide * (0.62 if i > 0 else 0.25) + Vector3(0, -wide * 0.30, 0)
			var c := tint.darkened(0.0 if k * s.x + d.z * 0.3 > 0.0 else 0.12).lightened(0.06 * t1)
			var up := (Vector3.UP + s * k * 0.55).normalized()
			var shape: Array = [p, q, tip, root_] if lod < 2 else [p, q, tip]
			if i == n - 1 and lod < 2: # ends in a point
				shape = [p, q, root_.lerp(tip, 0.35)]
			poly("", "plain", shape, up, c)
			poly("", "plain", shape.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.02, 0)), -up, c.darkened(0.26))
	leaf = 0.0


func palm_tree(seed_: int) -> void:
	rng.seed = seed_
	var line := [Vector3(-0.9, -0.4, 0), Vector3(-0.75, 1.0, 0.05), Vector3(-0.35, 3.0, 0.1), Vector3(0.05, 5.0, 0.1), Vector3(0.35, 7.0, 0.05), Vector3(0.5, 9.0, 0)]
	var top: Vector3 = line[-1]
	if lod == 2:
		wood([line[0], line[3], top], [0.6, 0.42, 0.34], 3, PALM_BARK)
		for i in 6:
			frond(60.0 * i + 10.0, top, 4.4, 1.0, 1.7, 1.25, PALM[i % 4])
		return
	if lod == 1:
		wood([line[0], line[2], line[4], top], [0.62, 0.42, 0.36, 0.34], 4, PALM_BARK)
	else: # ringed trunk: each piece is a little wider at its top
		var m := 9
		for i in m:
			var p := _along(line, float(i) / m)
			var q := _along(line, float(i + 1) / m)
			var r := lerpf(0.46, 0.33, float(i) / m) + (0.24 if i == 0 else 0.0)
			wood([p, q], [r * 0.90 if i > 0 else r, lerpf(0.46, 0.33, float(i + 1) / m) * 1.12], 6, PALM_BARK)
		for i in 3: # nuts
			clump_nut(top + round_(120.0 * i + 25.0, 0.42, -0.42), 0.30)
	var crown := [[8, 4.9, 1.2, 1.7, 0.95, 0.0], [4, 3.7, 2.2, 0.3, 0.85, 24.0], [5, 4.0, 0.3, 2.9, 0.85, 30.0]] if lod == 0 else [[7, 4.6, 1.05, 1.6, 1.25, 0.0], [4, 3.5, 2.0, 0.4, 1.15, 24.0]]
	for v: Array in crown:
		for i in int(v[0]):
			var a: float = 360.0 * i / v[0] + v[5] + rng.randf_range(-8, 8)
			var c := PALM[rng.randi() % 4].darkened(0.14 if v[2] < 0.5 else 0.0)
			frond(a, top + Vector3(0, 0.05, 0), v[1] * rng.randf_range(0.9, 1.08), v[2], v[3], v[4], c * _shade_of(sin(deg_to_rad(a)), 1.0))


func clump_nut(p: Vector3, r: float) -> void:
	pole(p + Vector3(0, r, 0), p, r * 0.35, r, 5, Color("7c5436"))
	pole(p, p - Vector3(0, r, 0), r, r * 0.3, 5, Color("63422f"))


func _along(line: Array, t: float) -> Vector3:
	var x := t * (line.size() - 1)
	var i := mini(int(x), line.size() - 2)
	return (line[i] as Vector3).lerp(line[i + 1], x - i)


func birch_tree(seed_: int) -> void:
	rng.seed = seed_
	sunny = BIRCH
	shady = BIRCH_SHADE
	var c := Vector3(0.2, 8.6, 0)
	var main := [Vector3(-0.1, -0.4, 0), Vector3(0, 1.0, 0), Vector3(0.22, 4.0, 0.05), Vector3(0.05, 7.2, 0), Vector3(0.2, 11.2, 0)]
	if lod == 2:
		wood([main[0], main[2], main[3]], [0.42, 0.32, 0.2], 3, WHITE_BARK)
		sunny = [Color("b4c873")]
		shady = [Color("9cb468")]
		clump(c + Vector3(0, -0.2, 0), 2.7, c - Vector3(0, 0, 1), 3.0, 1.5)
		return
	var second := [Vector3(0.05, 1.4, 0), Vector3(1.0, 4.4, 0.25), Vector3(1.6, 7.6, 0.3)]
	if lod == 0:
		wood(main, [0.52, 0.40, 0.33, 0.24, 0.05], 6, WHITE_BARK)
		wood(second, [0.32, 0.24, 0.08], 5, WHITE_BARK)
		for v: Array in [[3.4, 160, 1.9, 5.6], [4.8, 245, 1.8, 7.0], [5.6, 70, 1.7, 7.7], [6.6, 185, 1.6, 8.8]]:
			wood([_along(main, inverse_lerp(-0.4, 11.2, v[0])), round_(v[1], v[2], v[3])], [0.16, 0.05], 3, WHITE_BARK)
		for i in 15: # dark marks across the bark
			var y := 0.5 + i * 0.42
			var k := 0
			while k < main.size() - 2 and main[k + 1].y < y:
				k += 1
			var t := inverse_lerp(main[k].y, main[k + 1].y, y)
			var m: Vector3 = (main[k] as Vector3).lerp(main[k + 1], t)
			var r := lerpf([0.52, 0.40, 0.33, 0.24][k], [0.40, 0.33, 0.24, 0.05][k], t) * 1.16
			var a := i * 137.5
			var h := rng.randf_range(0.05, 0.11)
			var g := rng.randf_range(20.0, 34.0)
			poly("", "plain", [m + round_(a - g, r, 0), m + round_(a, r, h), m + round_(a + g, r, 0.02)], round_(a, 1, 0), Color("4c4240"))
			poly("", "plain", [m + round_(a - g, r, 0), m + round_(a + g, r, 0.02), m + round_(a, r, -h)], round_(a, 1, 0), Color("4c4240"))
	else:
		wood([main[0], main[2], main[4]], [0.48, 0.33, 0.06], 4, WHITE_BARK)
		wood([second[0], second[2]], [0.28, 0.08], 3, WHITE_BARK)
	# Airy clumps, taller than wide, each on its own twig
	var crown := [[0.0, 0.2, 11.6, 1.25], [60, 1.15, 10.4, 1.25], [180, 1.2, 10.0, 1.3], [300, 1.2, 10.3, 1.2], [20, 1.9, 8.3, 1.35], [92, 1.75, 8.7, 1.25], [160, 1.95, 6.6, 1.15], [205, 1.75, 8.7, 1.3], [250, 1.9, 7.5, 1.25], [325, 1.95, 7.9, 1.3], [70, 1.7, 6.7, 1.05]]
	if lod == 1:
		crown = [[0.0, 0.1, 10.9, 1.6], [40, 1.6, 8.6, 1.75], [165, 1.6, 8.3, 1.75], [285, 1.6, 8.0, 1.75]]
	for v: Array in crown:
		clump(round_(v[0], v[1], v[2]) + Vector3(0.15, 0, 0), v[3], c, 2.6, 1.28)
