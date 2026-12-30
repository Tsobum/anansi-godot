extends SceneTree
## Makes the figures and their movements:  godot --headless -s tools/figures/bake.gd

func _init() -> void:
	var out := "res://assets/figures/"
	for id: String in ["druid", "fighter", "mage"]:
		var maker: RefCounted = load("res://tools/figures/%s.gd" % id).new()
		for level in 2:
			var mesh: ArrayMesh = maker.build(level)
			print("FIGURE %s %s: %d triangles, %d corners" % [id, ["near", "far"][level], maker.count, mesh.surface_get_array_len(0)])
			ResourceSaver.save(mesh, out + "%s_%s.res" % [id, ["near", "far"][level]], ResourceSaver.FLAG_COMPRESS)
	var moves := preload("res://tools/figures/moves.gd")
	ResourceSaver.save(ImageTexture.create_from_image(moves.bake()), out + "moves.res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(ImageTexture.create_from_image(moves.bake(true)), out + "moves_right.res", ResourceSaver.FLAG_COMPRESS)
	quit()
