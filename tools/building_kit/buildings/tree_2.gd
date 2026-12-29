extends TreeParts
## Grove: three trees.

func layout() -> void:
	for t: Array in [[-1.55, 1.1, 31, 8.8, 2.35, 12], [1.6, 0.7, 57, 10.2, 2.3, 12], [0.0, -1.6, 73, 11.8, 2.35, 12]]:
		one_tree(Vector3(t[0], 0, t[1]), t[2], t[3], t[4], t[5])
