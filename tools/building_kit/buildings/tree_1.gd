extends TreeParts
## Tree: a single one, with stones at its foot.

func layout() -> void:
	one_tree(Vector3.ZERO, 83, 11.6, 3.7, 23)
	if lod == 0:
		for p: Array in [[1.6, 1.3, 0.55], [-1.7, 0.9, 0.42], [0.6, -1.8, 0.5]]:
			pole(Vector3(p[0], DEEP * 0.4, p[1]), Vector3(p[0], p[2] * 0.8, p[1]), p[2], p[2] * 0.55, 5, ROCK, true)
