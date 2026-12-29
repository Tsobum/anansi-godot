extends TreeParts
## Forest: five trees, close together.

func layout() -> void:
	for t: Array in [[-1.85, 1.75, 5, 7.8, 2.05, 7], [1.85, 1.8, 19, 9.0, 2.05, 7], [-1.85, -1.8, 37, 10.6, 2.05, 7], [1.85, -1.75, 61, 11.6, 2.05, 7], [0.0, 0.1, 97, 13.2, 2.2, 8]]:
		one_tree(Vector3(t[0], 0, t[1]), t[2], t[3], t[4], t[5])
