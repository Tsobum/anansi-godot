extends WoodsParts
## Magical Grove: a few young trees around a carved stone circle that lies in the grass.


func layout() -> void:
	rng.seed = 21
	var fine := lod == 0
	grass_mound([6.3, 6.7, 6.2, 6.6, 6.9, 6.4, 6.0, 6.5, 6.9, 6.5, 6.1, 6.6], 0.45)
	_seal(fine)
	# Young trees: open in front, a gap behind
	var tree_ := [[Vector3(0, 0, 0), 1.45, 1.1], [Vector3(0.7, -0.7, 0.4), 0.85, 0.65]]
	var thin := [[Vector3(0, 0, 0), 1.25, 1.0]]
	for q: Array in [[118, 4.9, 4.9, 0.36, tree_], [166, 5.0, 4.3, 0.3, thin], [200, 5.0, 5.3, 0.36, tree_], [262, 5.0, 4.6, 0.32, thin], [322, 4.9, 5.1, 0.38, tree_]]:
		var c := polar(O_, q[1], q[0])
		old_oak(Vector2(c.x, c.z), grass_at(c.x, c.z), q[2], q[3], -polar(O_, 0.25, q[0]), q[4], BROWN if int(q[0]) % 4 else GREY_B)
	crystals(up_on(142, 4.6), 1.35, [0, 1, 0])
	crystals(up_on(292, 4.6), 1.35, [1, 3, 0])
	if lod == 2:
		return
	for q: Array in [[84, 5.2, 1.2], [182, 5.6, 1.2], [240, 5.0, 1.3], [348, 5.2, 1.2]]:
		fern(up_on(q[0], q[1]), q[2], q[0])
	for q: Array in [[66, 4.9], [98, 4.7], [224, 4.5], [280, 5.4], [5, 4.8]]:
		posy(up_on(q[0], q[1]), 1.2, 0.7, q[0])
	for q: Array in [[150, 5.6, 0.45], [306, 5.5, 0.42], [28, 5.0, 0.36]]:
		boulder(up_on(q[0], q[1]), q[2])
	if not fine:
		return
	for q: Array in [[75, 4.4, 0.8], [79, 4.7, 0.5], [232, 5.5, 0.75], [336, 4.3, 0.6]]:
		mushroom(up_on(q[0], q[1]), q[2])
	for i in 4:     # stepping stones to the front
		var p := up_on(45.0 + 5.0 * (i % 2), 3.7 + 0.72 * i)
		poly("", "plain", range(6).map(func(k: int) -> Vector3: return Vector3(p.x, p.y + 0.06, p.z) + polar(O_, 0.36 * (0.85 + 0.18 * (k % 2)), 60.0 * k)), Vector3.UP, ROCK_.lightened(0.18))


## The carved circle, framed by broken blocks.
func _seal(fine: bool) -> void:
	var y := glade_high + 0.10
	var n := 16 if fine else 10 if lod == 1 else 8
	var m := SEAL.get_center()
	poly("", "woodssolid", range(n).map(func(i: int) -> Vector3: return polar(O_, 2.55, 360.0 * i / n, y)), Vector3.UP, Color.WHITE, range(n).map(func(i: int) -> Vector2: return (m + Vector2.from_angle(TAU * i / n) * 126.0) / 512.0))
	var many := 9
	for i in many:
		var a := 360.0 * i / many + 4.0
		var z := 360.0 * (i + 1) / many - 0.5 + 3.0 * (i % 2)
		var r1 := 3.25 + 0.22 * sin(i * 2.7)
		var h := y + 0.13 + 0.05 * (i % 3)
		var c := ROCK_.lightened(0.06 + 0.05 * (i % 3))
		var p := [polar(O_, 2.5, a, 0), polar(O_, 2.5, z, 0), polar(O_, r1, z, 0), polar(O_, r1, a, 0)]
		var mid: Vector3 = polar(O_, r1 + 0.1, (a + z) / 2.0)
		var top := [p[0], p[1], p[2], mid, p[3]]
		poly("", "plain", top.map(func(v: Vector3) -> Vector3: return v + Vector3(0, h, 0)), Vector3.UP, c.lerp(MOSS, 0.35) if i % 3 == 1 else c)
		if lod == 2:
			continue
		for k: Array in [[p[3], mid], [mid, p[2]], [p[0], p[1]]]:
			var out: Vector3 = (k[0] + k[1]) * (-1.0 if k[0] == p[0] else 1.0)
			poly("", "plain", [k[0], k[1], k[1] + Vector3(0, h, 0), k[0] + Vector3(0, h, 0)], out, c.darkened(0.18))
