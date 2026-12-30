extends JewelParts
## Jeweler: a tall stone shop with round bow windows on both sides, lit from inside.

const X0 := -5.2
const X1 := 4.0
const Z0 := -5.4
const Z1 := 3.6
const E := 11.6
const TOP := 19.0
const M := (X0 + X1) / 2


func layout() -> void:
	free = true
	var w := room(X0, X1, Z0, Z1)
	for i in 4:
		rough(w[i], 0.0, E)
	var line := [Vector2(5.8, 10.7), Vector2(3.2, 14.0), Vector2(0, TOP)]
	bowed(line, M, Z0 - 0.9, Z1 + 0.9, false, OLD_SLATE, "granarysolid", 5.4, SLATE_TINT, Color("5f6f86"), [-1.0, 1.0], 0.4)
	for i: int in [0, 2]:
		rough_gable(w[i], line, E)
		if lod == 0:
			timber(P(w[i], -0.4, E, 0.1), P(w[i], w[i].len + 0.4, E, 0.1), 0.45, true)
		if lod < 2:
			on_wall(ARCH_LIGHT, w[i], w[i].len / 2 - 0.8, w[i].len / 2 + 0.8, 12.6, 15.4, 0.07, "granary")
	spike(Vector3(M, TOP, Z1 + 0.8), 2.4)
	stack(M + 1.9, -4.0, 12.0, 19.2, 0.78)
	clay_pots(M + 1.9, -4.0, 19.2)
	if lod < 2:
		for z: float in [-2.6, 1.0]:
			at_place(X1 - 1.0, z, 90, func() -> void: jewel_dormer(1.8, 13.0, 14.8, 16.1, 1.5))
		at_place(X0 + 1.0, -0.9, 270, func() -> void: jewel_dormer(1.8, 13.0, 14.8, 16.1, 1.5))
	# Bow windows: left in front, and near the corner at the right
	at_place(-2.8, Z1, 0, func() -> void: bow_window(2.15, 1.3, [1.6, 5.9], [6.9, 10.0], 11.4))
	at_place(X1, 0.7, 90, func() -> void: bow_window(2.35, 1.3, [1.6, 5.9], [6.9, 10.0], 11.4))
	_openings(w)
	_things()
	shrink(Vector2.ZERO, 0.495)


func _openings(w: Array[Dictionary]) -> void:
	if lod == 2:
		return
	shop(SHOP_DOOR, w[0], 7.1, 2.1, 1.0, 5.4, 0.10)
	shop(SASH, w[0], 7.1, 1.7, 6.6, 9.9)
	for y: float in [2.0, 6.6]:
		shop(SASH, w[1], 7.4, 1.6, y, y + 3.2)
		for u: float in [2.0, 7.0]:
			shop(SASH, w[2], u, 1.6, y, y + 3.2)
			shop(SASH, w[3], u, 1.6, y, y + 3.2)
	for s: float in [-1.0, 1.0]:
		wall_lamp(w[0], 7.1 + 1.5 * s, 3.9)
	if lod == 0:
		for i in 4:      # brackets under the eaves
			for k in 5:
				var u: float = 0.7 + (w[i].len - 1.4) * k / 4.0
				var y := E - 0.25 if i % 2 == 0 else E - 0.75
				pole(P(w[i], u, y - 0.9, 0.0), P(w[i], u, y, 0.62), 0.15, 0.15, 4, OAK_B)
		# corner stones
		for q: Vector2 in [Vector2(X0, Z1), Vector2(X1, Z1), Vector2(X1, Z0), Vector2(X0, Z0)]:
			for k in 6:
				var y := 0.2 + 1.9 * k
				var r := 0.52 if k % 2 == 0 else 0.36
				for f in room(q.x - r, q.x + r, q.y - r, q.y + r):
					if (f.n.x != 0.0 and signf(f.n.x) == signf(q.x)) or (f.n.z != 0.0 and signf(f.n.z) == signf(q.y)):
						var d := 0.07 - r
						poly("", "plain", [P(f, 0, y, d), P(f, f.len, y, d), P(f, f.len, y + 1.1, d), P(f, 0, y + 1.1, d)], f.n, Color("b9b5a9"))


func _things() -> void:
	on_land(3, func() -> void:
		for k in 3 if lod == 0 else 1:      # steps
			var h := 1.0 - 0.33 * k
			block("plain", 0.6, 3.2, -1.2, h, Z1, Z1 + 0.75 + 0.62 * k, Color("a9a498"), Color("bdb8ab"))
		shrub(Vector3(4.2, 0, 5.4), 0.95)
		at_place(5.7, 4.6, 40, func() -> void: chest(1.8, 1.1, 0.9)))
	on_land(4, func() -> void: shrub(Vector3(0.0, 0, 5.9), 0.9))
