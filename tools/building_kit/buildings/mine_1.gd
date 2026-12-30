extends MineParts
## Open Pit: a heap of rock with a timbered way in and a few sleepers before it.


func layout() -> void:
	free = true
	heap(true)
	pit_mouth(-4.2, 2.0, 3.6, 7.4, 4.2)
	on_land(4, func() -> void: _steps())
	shrink(Vector2(0.1, 0.1), 0.358)


func _steps() -> void:
	if lod == 2:
		return
	for i in 3:
		var z := 5.4 + 1.7 * i
		timber(Vector3(-4.3 - 0.35 * i, 0.12, z), Vector3(1.0 - 0.35 * i, 0.12, z + 0.2), 0.75, true)
	if lod == 0:
		for q: Array in [[-1.0, 6.4, 0.4], [-2.8, 8.0, 0.32], [0.6, 8.2, 0.45], [-4.6, 7.2, 0.5]]:
			lump_(Vector3(q[0], 0, q[1]), q[2], CLIFF.darkened(0.1))


## The heap. right: with the rocks on its right shoulder, which make room for the winding wheel in the next tier.
func heap(right: bool) -> void:
	crag(Vector3(-1.2, 0, -4.6), Vector2(5.8, 4.6), 15.0, 7, 0.0)
	crag(Vector3(-6.8, 0, -1.6), Vector2(3.8, 4.2), 10.6, 6, 0.5)
	crag(Vector3(-6.9, 0, 3.2), Vector2(2.7, 2.6), 7.4, 6, 0.0)
	crag(Vector3(-9.0, 0, 1.0), Vector2(1.9, 2.4), 4.6, 5, 0.3)
	crag(Vector3(-6.2, 0, -7.0), Vector2(3.6, 3.0), 8.2, 6, 0.2)
	crag(Vector3(0.0, 0, -8.6), Vector2(4.0, 2.2), 7.0, 6, 0.6)
	crag(Vector3(5.4, 0, -6.4), Vector2(3.8, 3.6), 10.2, 6, 0.0)
	# Over the beam
	crag(Vector3(-3.4, 7.9, 1.0), Vector2(2.7, 2.9), 4.0, 6, 0.1)
	crag(Vector3(0.9, 7.9, 0.6), Vector2(3.3, 3.2), 5.4, 6, 0.0)
	if right:
		crag(Vector3(5.6, 0, 0.8), Vector2(3.5, 3.6), 10.4, 6, 0.3)
		crag(Vector3(8.4, 0, -2.4), Vector2(2.4, 3.0), 7.8, 6, 0.6)
		crag(Vector3(6.8, 0, 4.6), Vector2(2.8, 2.2), 5.8, 6, 0.0)
		crag(Vector3(9.4, 0, 2.6), Vector2(1.5, 1.9), 4.6, 5, 0.2)
	else:
		crag(Vector3(4.0, 0, -0.6), Vector2(2.4, 3.6), 9.2, 6, 0.3)
		crag(Vector3(8.4, 0, -4.6), Vector2(2.2, 2.2), 5.6, 5, 0.6)
	if lod == 2:
		return
	on_land(4, func() -> void:
		crag(Vector3(-6.6, 0, 7.0), Vector2(2.0, 1.7), 2.9, 5, 0.1)
		crag(Vector3(-8.8, 0, 5.2), Vector2(1.5, 1.4), 2.2, 5))
	on_land(3, func() -> void:
		crag(Vector3(4.0, 0, 6.8), Vector2(2.2, 1.9), 4.0, 6)
		crag(Vector3(3.0, 0, 9.0), Vector2(1.7, 1.3), 2.4, 5)
		crag(Vector3(6.6, 0, 8.4), Vector2(1.5, 1.2), 2.0, 5))
	tuft(-4.6, 0.0, 6.4, 2.6, LAVENDER)
	tuft(-9.8, 0.0, 3.4, 2.4, LAVENDER, 20.0)
	tuft(5.2, 0.0, 8.8, 2.2)
	tuft(8.6, 0.0, 6.4, 2.6, LAVENDER if right else TUFT)
	tuft(-7.0, 10.2, -0.6, 2.8, TUFT, 20.0)
	tuft(-6.8, 7.0, 3.4, 2.4)
	tuft(4.6, 9.6, -6.0, 2.8, TUFT, 60.0)
	tuft(0.4, 6.6, -9.2, 2.8, TUFT, 0.0)
	tuft(-9.0, 0.0, -5.0, 2.6, TUFT, 90.0)
