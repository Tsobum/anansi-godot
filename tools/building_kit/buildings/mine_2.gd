extends "res://buildings/mine_1.gd"
## Prospect Mine: the same heap with rails and a cart, and a winding wheel on a trestle beside it.


func layout() -> void:
	free = true
	heap(false)
	pit_mouth(-4.2, 2.0, 3.6, 7.4, 4.2)
	_trestle(7.0, 1.4)
	on_land(4, func() -> void:
		rails([Vector2(-1.4, 0.2), Vector2(-1.5, 5.0), Vector2(-1.6, 9.6)], 3.0)
		at_place(-1.55, 6.6, 0, func() -> void: ore_cart(1.35, ORE_TOP, RUST), 0.2))
	shrink(Vector2(0.1, 0.1), 0.358)


func _trestle(x: float, z: float) -> void:
	var y := 12.0
	for s: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			var foot := Vector3(x + 2.7 * k, 0, z + 2.3 * s)
			var head := Vector3(x + 0.35 * k, y, z + 0.95 * s)
			timber(foot + (foot - head) * 0.35, head, 0.72)
		timber(Vector3(x - 1.0, y + 0.3, z + 0.95 * s), Vector3(x + 1.0, y + 0.3, z + 0.95 * s), 1.1, true)
		if lod == 0:
			timber(Vector3(x - 2.2, 3.6, z + 1.9 * s), Vector3(x + 2.2, 3.6, z + 1.9 * s), 0.5, true)
			timber(Vector3(x - 3.6, 0.25, z + 2.5 * s), Vector3(x + 3.6, 0.25, z + 2.5 * s), 0.8, true)
	if lod == 0:
		for k: float in [-1.0, 1.0]:
			timber(Vector3(x + 2.0 * k, 3.6, z - 2.0), Vector3(x + 2.0 * k, 3.6, z + 2.0), 0.5)
			pole(Vector3(x + 3.9 * k, 0.0, z), Vector3(x + 3.9 * k, y + 0.4, z), 0.09, 0.09, 3, STRAW.darkened(0.15))
		pole(Vector3(x, y + 0.4, z - 1.7), Vector3(x, y + 0.4, z + 1.7), 0.3, 0.3, 5, IRON, true)
	winding_wheel(Vector3(x, y + 0.4, z), 4.1, 0.9)
