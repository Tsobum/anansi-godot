extends RiadParts
## Chamber: one plastered house with a scalloped crest and a carved portal, a court with a star fountain, a small walled garden.


func layout() -> void:
	court(PackedVector2Array([Vector2(-3.7, 1.2), Vector2(-3.75, 2.9), Vector2(-2.7, 3.7), Vector2(0.4, 3.85), Vector2(2.7, 3.75), Vector2(3.7, 2.9), Vector2(3.85, -0.4), Vector2(3.7, -2.6), Vector2(2.6, -3.5), Vector2(-0.6, -3.85), Vector2(-3.1, -3.75), Vector2(-3.8, -2.8)]))
	var w := cube(-3.3, 1.1, -3.3, 0.2, DEEP, 3.9, CREST, [0, 1, 2, 3], 0.6, false, [0, 1, 2, 3])
	portal(w[0], 3.05, 1.7, 3.0)
	on_r(TILED_WINDOW, w[1], 1.0, 0.85, 1.3, 2.7)
	on_r(TILED_WINDOW, w[1], 2.5, 0.85, 1.3, 2.7)
	if lod < 2:
		on_wall(DADO, w[0], 0.0, 2.15, 0.05, 0.85, 0.03, "riadsolid")
		on_wall(DADO, w[1], 0.0, w[1].len, 0.05, 0.85, 0.03, "riadsolid")
		on_r(LATTICED, w[0], 1.1, 0.75, 1.15, 2.4)
		on_r(LATTICED, w[2], 0.8, 0.75, 1.4, 2.7)
		on_r(LOW_DOOR, w[2], 3.3, 0.95, 0.05, 1.9)
		on_r(TINY, w[3], 0.9, 0.5, 1.6, 2.25)
		on_r(TINY, w[3], 2.5, 0.5, 2.0, 2.65)
		on_wall(BARE_CORNER, w[3], 0.0, 1.9, 0.0, 1.1, 0.03, "riad")
		on_wall(BARE_FOOT, w[2], 1.3, 2.8, 0.0, 0.6, 0.03, "riad")
	# Walled garden at the right, with an arch to the court
	garden_wall(Vector2(1.1, -3.1), Vector2(2.6, -3.2), 1.9, 1.2)
	garden_wall(Vector2(2.6, -3.2), Vector2(3.55, -2.4), 1.2, 1.5)
	garden_wall(Vector2(3.55, -2.4), Vector2(3.6, -0.5), 1.5, 0.9)
	garden_wall(Vector2(2.3, 0.2), Vector2(3.5, 0.3), 1.2, 1.2)
	garden_wall(Vector2(3.6, -0.5), Vector2(3.5, 0.3), 0.9, 1.2)
	arch_between(Vector2(1.1, 0.2), Vector2(2.3, 0.2), 1.9)
	for p: Vector2 in [Vector2(3.55, -2.4), Vector2(3.5, 0.3)]:
		gate_post(p, 1.75)
	star_fountain(Vector2(-0.9, 2.3), 0.68)
	palm(Vector3(-2.85, 0.05, 2.7), 2.3)
	arbour(-3.5, -1.7, 0.25, 1.6, 0.05, 1.95, [Vector2(-3.4, 1.5), Vector2(-1.8, 1.5)])
	crossed(ORANGES, Vector3(2.75, 0.1, 2.8), 1.7, 2.0)
	if lod == 2:
		return
	crossed(BLOOMS, Vector3(1.5, 0.4, 0.55), 1.3, 1.5, 20.0)
	face("wood", [Vector3(1.9, 0.09, 3.4), Vector3(3.4, 0.09, 3.0), Vector3(3.5, 0.09, 0.9), Vector3(2.9, 0.09, 0.9)], Vector3.UP, Color(0.72, 0.56, 0.44))     # bed of earth
	for q: Array in [[3.2, 1.8, 0.8], [3.2, 1.1, 0.7], [2.1, 3.3, 0.6]]:
		posy(Vector3(q[0], 0.08, q[1]), q[2], 0.5, q[1] * 40.0)
	if lod > 0:
		return
	at_place(0.9, 3.35, 180, seat)
	at_place(1.45, -1.7, 90, seat, 0.0)
	jug(Vector3(1.55, 0.05, 0.6), 0.6)
	jug(Vector3(-2.9, 0.05, 0.6), 0.75)
	jug(Vector3(-2.9, 0.05, -3.5 + 0.0), 0.6)
	jug(Vector3(2.1, 0.05, -2.6), 0.6)
	small_lamp(w[0], 1.8, 1.9)
	small_lamp(w[0], 4.2, 1.9)
	on_wall(LADDER, w[2], 2.15, 2.65, 0.05, 1.9, 0.16, "extras")
	pot(Vector3(-2.85, 3.92, -2.85), 0.75)
	pot(Vector3(-2.0, 0.05, 3.3), 0.6)
