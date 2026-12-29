extends WoodsParts
## Enchanted Woods: old trees stand in a ring around a circle of standing stones with a well of light. A stream runs past it into
## a pond in the front corner. The ring is open there, and leaves a gap behind, so that the circle shows from both sides.

const G := 0.95           # the forest floor: a low mound that runs out into the meadow, so that no wall shows on flat land
const S := 1.75           # floor of the circle
const POND := 0.20
const RIM := 1.7           # width of the grassy bank all around


func layout() -> void:
	rng.seed = 77
	var fine := lod == 0
	_ground(fine)
	_circle(fine)
	_trees()
	_water(fine)
	_crystals(fine)
	if lod == 2:
		return
	_undergrowth(fine)


## Edge of the wood: like a leaf, wide at the trees, with a bite for the pond in the front corner.
func _edge() -> PackedVector2Array:
	var line := PackedVector2Array([Vector2(2.9, 7.0), Vector2(3.3, 5.6), Vector2(3.9, 4.6), Vector2(4.7, 3.9), Vector2(5.7, 3.3), Vector2(7.1, 2.9)])
	for q: Array in [[8, 7.75], [-8, 7.6], [-22, 7.9], [-38, 9.0], [-52, 8.9], [-68, 8.0], [-82, 7.6], [-98, 7.7], [-112, 7.9], [-128, 8.6], [-142, 8.7], [-158, 7.9], [-172, 7.6], [-188, 7.7], [-202, 7.9], [-218, 8.9], [-232, 9.0], [-248, 8.0]]:
		if lod > 0 and int(q[0]) % 4 != 0:
			continue
		var p := polar(O_, q[1], q[0])
		line.append(Vector2(clampf(p.x, -7.9, 7.9), clampf(p.z, -7.9, 7.9)))
	return line


## Height of the ground at a place: level inside, falling to the meadow at the edge.
func floor_at(x: float, z: float) -> float:
	var v := Vector2(x, z)
	var line := _edge()
	var reach := 9.0
	for i in range(5, line.size()):
		var hit: Variant = Geometry2D.segment_intersects_segment(O_, v.normalized() * 14.0, line[i], line[(i + 1) % line.size()])
		if hit != null:
			reach = (hit as Vector2).length()
	return lerpf(0.03, G, clampf((reach - v.length()) / RIM, 0.0, 1.0))


func on(x: float, z: float) -> Vector3:
	return Vector3(x, floor_at(x, z) - 0.02, z)


func _ground(fine: bool) -> void:
	var line := _edge()
	var n := line.size()
	var inner := PackedVector2Array()
	var high: Array[float] = []
	for i in n:
		inner.append(line[i] + (line[i] * -1.0).normalized() * (0.5 if i < 6 else RIM))
		high.append([POND + 0.15, G - 0.1, G, G, G, POND + 0.15][i] if i < 6 else 0.03)
	yard(inner, G, "plain", TURF, TURF, false)
	for i in n:
		var k := (i + 1) % n
		var a := v3(line[i], high[i])
		var z := v3(line[k], high[k])
		var c := TURF.darkened(0.04 + 0.07 * (i % 2))
		poly("", "plain", [a, z, v3(inner[k], G)], Vector3.UP, c)
		poly("", "plain", [a, v3(inner[k], G), v3(inner[i], G)], Vector3.UP, c.lightened(0.03))
		# Below the grass: rock. By the pond it is the bank; all around it only shows where the land falls away
		var f := frame(line[i], line[k], O_)
		var out: Vector3 = f.n if i > 4 else Vector3(1, 0, 1)
		face("fieldstone", [Vector3(a.x, DEEP, a.z), Vector3(z.x, DEEP, z.z), z, a], out, Color(0.80, 0.74, 0.66))
	if not fine:
		return
	for q: Array in [[-3.8, 5.0, 2.0], [4.6, -4.6, 1.9], [-5.2, -1.6, 1.7], [0.6, -5.6, 1.8], [4.6, -1.0, 0.1], [-1.2, 5.9, 1.6]]:     # lighter and darker grass
		poly("", "plain", range(7).map(func(i: int) -> Vector3: return polar(Vector2(q[0], q[1]), float(q[2]) * (0.8 + 0.25 * (i % 2)), 51.4 * i, G + 0.02)), Vector3.UP, TURF.lightened(0.10) if q[0] > 0 else TURF.darkened(0.10))
	for q: Array in [[3.0, 3.1, 0.5], [2.3, 4.1, 0.45], [3.3, 3.9, 0.36], [1.5, 4.9, 0.45], [0.6, 5.5, 0.4], [1.9, 5.6, 0.34]]:     # stepping stones
		poly("", "plain", range(6).map(func(i: int) -> Vector3: return polar(Vector2(q[0], q[1]), float(q[2]) * (0.85 + 0.18 * (i % 2)), 60.0 * i, G + 0.05)), Vector3.UP, ROCK_.lightened(0.18))


func _circle(fine: bool) -> void:
	var n := 14 if fine else 9 if lod == 1 else 6
	# Round platform of rough stones, turf on top, paving around the well
	for i in n:
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		face("fieldstone", [polar(O_, 4.0, z, G - 0.1), polar(O_, 4.0, a, G - 0.1), polar(O_, 3.8, a, S), polar(O_, 3.8, z, S)], polar(O_, 1.0, (a + z) / 2.0), Color(0.92, 0.92, 0.90))
	flat_ring(O_, 1.45, 3.8, S, 0, 360, n, TURF.lightened(0.05))
	if lod < 2:
		flat_ring(O_, 0.95, 1.5, S + 0.02, 0, 360, 8 if fine else 6, ROCK_.lightened(0.16))
	# The well: a low rim, and water full of light
	if lod < 2:
		curve(O_, 1.1, S, S + 0.28, 0, 360, 8 if fine else 6, ROCK_.lightened(0.05))
	if lod < 2:
		flat_ring(O_, 0.86, 1.1, S + 0.28, 0, 360, 8 if fine else 6, ROCK_.lightened(0.25))
	var m := WELL.get_center()
	poly("", "woodssolid", range(8).map(func(i: int) -> Vector3: return polar(O_, 0.9, 45.0 * i, S + 0.22)), Vector3.UP, Color.WHITE, range(8).map(func(i: int) -> Vector2: return (m + Vector2.from_angle(TAU * i / 8.0) * 56.0) / 512.0))
	# Six gates of stone
	for i in 6:
		var a := 45.0 + 60.0 * i
		var c := polar(O_, 3.05, a)
		at_place(c.x, c.z, 90.0 - a, func() -> void: trilithon(2.6 if i % 3 else 3.0, 0.74), S)
	# Broad steps to the front, a few stones behind
	for i in 3 if fine else 1:
		var y := S - 0.19 * (i + 1) if fine else S - 0.35
		var r0 := 3.6
		var r1 := 4.0 + 0.42 * (i + 1) if fine else 4.9
		for k in 3:
			var a := 27.0 + 12.0 * k
			poly("", "plain", [polar(O_, r0, a, y), polar(O_, r0, a + 12.0, y), polar(O_, r1, a + 12.0, y), polar(O_, r1, a, y)], Vector3.UP, ROCK_.lightened(0.14 + 0.04 * k))
			poly("", "plain", [polar(O_, r1, a, G - 0.1), polar(O_, r1, a + 12.0, G - 0.1), polar(O_, r1, a + 12.0, y), polar(O_, r1, a, y)], polar(O_, 1.0, a + 6.0), ROCK_.darkened(0.1))
	if fine:
		for q: Array in [[18, 4.5, 0.42], [73, 4.6, 0.45], [212, 4.3, 0.36], [240, 4.35, 0.4], [120, 4.3, 0.34], [335, 4.3, 0.34]]:
			boulder(polar(O_, q[1], q[0], G), q[2])


func _trees() -> void:
	# [angle, distance, height, trunk, crowns]. The two great ones stand left and right; the ring opens at 45 and a little at 225.
	var big := [[Vector3(0, 0.2, 0), 2.3, 1.7], [Vector3(-1.7, -0.5, 1.6), 1.6, 1.2], [Vector3(1.6, -0.3, -1.7), 1.7, 1.25], [Vector3(1.5, -1.1, 1.3), 1.25, 0.9]]
	var mid := [[Vector3(0, 0, 0), 1.9, 1.45], [Vector3(1.3, -0.8, 0.5), 1.2, 0.9], [Vector3(-1.2, -0.9, -0.6), 1.2, 0.9]]
	var slim := [[Vector3(0, 0, 0), 1.65, 1.3], [Vector3(0.7, -1.2, -0.8), 1.05, 0.8]]
	for q: Array in [[133, 7.0, 8.4, 0.95, big, 1.1], [317, 7.0, 8.6, 0.95, big, 1.1], [104, 6.4, 7.0, 0.5, slim, 0.3], [162, 6.7, 8.0, 0.62, mid, 0.5], [186, 6.6, 8.8, 0.6, mid, 0.4], [206, 7.0, 7.8, 0.5, slim, 0.0], [246, 7.0, 8.2, 0.5, slim, 0.0], [266, 6.6, 9.0, 0.62, mid, 0.4], [290, 6.7, 7.8, 0.6, mid, 0.5], [351, 7.0, 6.8, 0.5, slim, 0.3]]:
		var c := polar(O_, q[1], q[0])
		old_oak(Vector2(c.x, c.z), floor_at(c.x, c.z), float(q[2]) + G - floor_at(c.x, c.z), q[3], -polar(O_, q[5], q[0]), q[4], BROWN if int(q[0]) % 3 else GREY_B)
	if lod > 0:
		return
	# Vines between the great trees and the circle
	leaf = 1.0
	for q: Array in [[133.0, 5.6], [317.0, 5.6], [250.0, 6.0], [180.0, 5.8]]:
		var c := polar(O_, q[1], q[0], 7.9)
		var s := polar(O_, 1.5, float(q[0]) + 90.0)
		w_(LOOPS, [c - s - Vector3(0, 2.2, 0), c + s - Vector3(0, 2.2, 0), c + s, c - s], polar(O_, 1.0, q[0]), true)
	leaf = 0.0


func _water(fine: bool) -> void:
	var tint := Color(0.86, 0.96, 1.0)
	# Pond in the front corner, held by a low bank of stones
	var pond := PackedVector2Array([Vector2(2.9, 7.0), Vector2(3.3, 5.6), Vector2(3.9, 4.6), Vector2(4.7, 3.9), Vector2(5.7, 3.3), Vector2(7.1, 2.9), Vector2(7.75, 4.0), Vector2(7.7, 5.9), Vector2(7.0, 7.0), Vector2(5.9, 7.7), Vector2(4.2, 7.75)])
	var water := pond.duplicate()
	for i in pond.size():
		if i == 0 or i > 4:     # inside the bank
			water[i] = pond[i].move_toward(Vector2(5.4, 5.2), 0.5)
	yard(water, POND, "water", tint, SLATE, false)
	for i in range(5, pond.size()):
		var a := pond[i]
		var z := pond[(i + 1) % pond.size()]
		var f := frame(a, z, Vector2(5, 5))
		var mid := Vector2(5.4, 5.2)
		var ai := a.move_toward(mid, 0.55)
		var zi := z.move_toward(mid, 0.55)
		var top := POND + 0.15
		wall("fieldstone", f, DEEP, 0.03, Color(0.80, 0.74, 0.66))
		poly("", "plain", [v3(a, 0.03), v3(z, 0.03), v3(zi, top), v3(ai, top)], f.n + Vector3(0, 2, 0), TURF.lerp(ROCK_, 0.25 + 0.2 * (i % 2)))
		poly("", "plain", [v3(ai, 0.05), v3(zi, 0.05), v3(zi, top), v3(ai, top)], -f.n, ROCK_.darkened(0.15))
	# Stream: out of the rocks at the right, around the circle, down into the pond
	var l := [Vector2(5.3, -3.0), Vector2(4.9, -1.4), Vector2(4.7, 0.4), Vector2(4.8, 1.9), Vector2(4.62, 3.8)]
	var r := [Vector2(6.1, -2.8), Vector2(5.9, -1.1), Vector2(5.7, 0.6), Vector2(5.9, 1.9), Vector2(5.8, 3.2)]
	for i in 4:
		poly("", "water", [v3(l[i], G + 0.05), v3(r[i], G + 0.05), v3(r[i + 1], G + 0.05), v3(l[i + 1], G + 0.05)], Vector3.UP, tint)
	little_falls(Vector3(4.62, G + 0.07, 3.85), Vector3(5.8, G + 0.07, 3.22), G - POND, Vector3(0.36, 0, 0.93))
	if lod == 2:
		return
	little_falls(Vector3(5.2, G + 0.9, -3.1), Vector3(6.1, G + 0.9, -2.9), 0.9, Vector3(-0.3, 0, 0.95))
	for q: Array in [[5.2, -3.8, 0.8], [6.1, -3.6, 0.7], [4.3, 3.9, 0.42], [6.25, 3.1, 0.5], [3.4, 5.1, 0.5], [2.9, 6.4, 0.42], [6.3, 0.7, 0.4], [7.0, 3.0, 0.36]]:
		boulder(on(q[0], q[1]), q[2])
	for q: Array in [[4.3, 5.2, 0.45], [6.6, 4.4, 0.36], [7.2, 5.4, 0.34], [5.2, 7.2, 0.36], [3.6, 7.1, 0.34]]:
		boulder(Vector3(q[0], POND - 0.1, q[1]), q[2])
	for q: Array in [[5.5, 5.8, 0.75], [4.5, 6.3, 0.55]]:
		w_(LILIES, [Vector3(q[0] - q[2], POND + 0.04, q[1] + q[2]), Vector3(q[0] + q[2], POND + 0.04, q[1] + q[2]), Vector3(q[0] + q[2], POND + 0.04, q[1] - q[2]), Vector3(q[0] - q[2], POND + 0.04, q[1] - q[2])], Vector3.UP)
	if fine:
		at_place(4.2, 2.7, 80.0, _stag, G)


## A small stag that drinks; its antlers shine.
func _stag() -> void:
	var coat := Color("9a6640")
	pole(Vector3(0, 0.95, -0.55), Vector3(0, 1.0, 0.45), 0.26, 0.29, 6, coat, true)
	pole(Vector3(0, 0.95, -0.55), Vector3(0, 1.0, -0.75), 0.24, 0.08, 5, coat.lightened(0.15), true)
	for q: Array in [[-0.14, -0.45], [0.14, -0.45], [-0.14, 0.35], [0.14, 0.35]]:
		pole(Vector3(q[0], 0.0, q[1]), Vector3(q[0], 0.85, q[1]), 0.05, 0.08, 3, coat.darkened(0.2))
	pole(Vector3(0, 1.05, 0.4), Vector3(0, 0.62, 0.95), 0.17, 0.12, 5, coat)
	pole(Vector3(0, 0.68, 0.85), Vector3(0, 0.3, 1.12), 0.13, 0.06, 5, coat.lightened(0.08), true)
	var c := Rect2(80, 8, 24, 60)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[Vector3(0.06, 0.74, 0.86), Vector3(0.34, 1.15, 1.0)], [Vector3(0.34, 1.15, 1.0), Vector3(0.28, 1.55, 0.86)], [Vector3(0.24, 1.0, 0.95), Vector3(0.5, 1.25, 1.2)]]:
			var k := Vector3(s, 1, 1)
			var p: Vector3 = q[0] * k
			var e: Vector3 = q[1] * k
			var o := Vector3(0, 0.04, 0.03)
			w_(c, [p - o, p + o, e + o * 0.4, e - o * 0.4], Vector3(s, 0, 0), true, true)


func _crystals(fine: bool) -> void:
	crystals(on(-1.4, 6.0), 2.7, [3, 2, 0, 1, 0])
	crystals(polar(O_, 5.3, 146, G), 2.9, [0, 1, 3, 0])
	crystals(polar(O_, 5.3, 304, G), 2.9, [3, 2, 1, 0])
	crystals(on(polar(O_, 6.2, 226).x, polar(O_, 6.2, 226).z), 2.3, [1, 0, 3])
	if lod == 2:
		return
	crystals(on(4.6, -5.6), 1.6, [0, 1, 0])
	for q: Array in [[15.0, 1], [75.0, 0], [135.0, 1], [195.0, 0], [255.0, 1], [315.0, 0]]:     # small ones between the stones
		var c := polar(O_, 3.45, q[0], S)
		crystal(c, 0.85, 0.16, q[1], Vector3(0.1, 0, 0.05))
		if fine:
			crystal(c + polar(O_, 0.26, float(q[0]) + 80.0), 0.55, 0.11, 1 - int(q[1]), polar(O_, 0.2, float(q[0]) + 80.0))


func _undergrowth(fine: bool) -> void:
	for q: Array in [[-6.4, 3.0, 1.9], [-4.6, 6.4, 1.8], [6.9, -4.9, 1.8], [-6.8, -3.2, 1.7], [-3.0, -6.7, 1.7], [2.6, -6.6, 1.8]]:
		fern(on(q[0], q[1]), q[2], q[0] * 40.0)
	for q: Array in [[-3.4, 6.5, 1.5], [0.6, 6.7, 1.4], [6.6, -4.4, 1.2], [-6.6, 0.4, 1.4], [-0.4, -6.9, 1.4], [6.6, 1.8, 1.1]]:
		posy(on(q[0], q[1]), q[2], 0.8, q[1] * 30.0)
	if not fine:
		return
	boulder(on(-5.6, 4.7), 0.95)
	boulder(on(-4.7, 5.5), 0.6)
	boulder(on(-6.9, -1.4), 0.6)
	for q: Array in [[1.9, 6.6, 1.0], [1.5, 6.9, 0.65], [-2.9, 4.4, 0.9], [-3.3, 4.7, 0.6], [6.7, 0.3, 0.8], [-5.0, -4.2, 1.0], [-4.6, -4.5, 0.6]]:
		mushroom(on(q[0], q[1]), q[2])
	for i in 12:
		posy(polar(O_, 4.7 + 0.5 * (i % 3), 30.0 * i + 80.0, G), 0.9, 0.5, 47.0 * i)
