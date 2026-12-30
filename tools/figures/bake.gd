extends SceneTree
## Makes the figures and their movements:  godot --headless -s tools/figures/bake.gd

func _init() -> void:
	var out := "res://assets/figures/"
	var maker := preload("res://tools/figures/druid.gd").new()
	for level in 2:
		var mesh: ArrayMesh = maker.build(level)
		print("FIGURE druid %s: %d triangles, %d corners" % [["near", "far"][level], maker.count, mesh.surface_get_array_len(0)])
		ResourceSaver.save(mesh, out + "druid_%s.res" % ["near", "far"][level], ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(ImageTexture.create_from_image(preload("res://tools/figures/moves.gd").bake()), out + "moves.res", ResourceSaver.FLAG_COMPRESS)
	quit()
