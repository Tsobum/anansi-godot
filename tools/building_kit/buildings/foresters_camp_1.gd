extends CampParts
## Forester's Camp: three tents around a fire with a pot, benches of half logs, young trees behind.


func layout() -> void:
	free = true
	rng.seed = 31
	var cloth := Rect2(TENT_CLOTH.position, TENT_CLOTH.size)
	on_land(4, func() -> void: at_place(-3.0, 3.4, 90, func() -> void: camp_tent(1.75, 2.1, 3.7, cloth, "minesolid", Color.WHITE, Color("e6d8b4"))))
	on_land(1, func() -> void: at_place(-2.4, -2.4, 45, func() -> void: camp_tent(1.8, 2.0, 4.0, cloth, "minesolid", Color(0.60, 0.78, 0.62), Color("83a083"))))
	on_land(2, func() -> void: at_place(3.4, -2.8, 0, func() -> void: camp_tent(1.7, 2.0, 3.6, STRIPED_SAIL, "keepsolid", Color.WHITE, Color("cf7c56"))))
	around_camp(1.0)
	on_land(3, func() -> void:
		at_place(2.7, 2.7, 0, func() -> void: campfire(1.0))
		_things())
	for p: Vector2 in [Vector2(-1.6, -3.4), Vector2(3.4, -4.6)]:      # tent poles that reach deep, for steep land
		pole(Vector3(p.x, ROOT, p.y), Vector3(p.x, 0.0, p.y), 0.1, 0.1, 3, TIMBER)
	shrink(Vector2.ZERO, 0.495)


func _things() -> void:
	if lod == 2:
		return
	at_place(0.5, 2.0, 80, func() -> void: log_bench(1.15))
	at_place(2.6, 0.2, 0, func() -> void: log_bench(1.15))
	at_place(1.3, 5.6, 0, func() -> void: log_bench(1.2))
	block_seat(Vector3(-0.6, 0, 5.4), 0.5, 0.9)
	block_seat(Vector3(4.9, 0, 5.9), 0.62, 0.95)
	barrel(Vector3(6.4, -0.2, 2.2), 0.55, 1.6)
	if lod == 0:
		crate(5.9, 3.9, 0.0, 0.5)
		lamp(Vector3(5.9, 1.0, 3.9))
		boulder(Vector3(-5.4, 0, 7.0), 0.75)
		boulder(Vector3(7.1, 0, -1.0), 0.6)
		fern(Vector3(-3.4, 0, 6.7), 1.7, 20)
		fern(Vector3(6.9, 0, 0.6), 1.4, 60)
	else:
		boulder(Vector3(-5.4, 0, 7.0), 0.75)
