extends SceneTree
## Makes a model from the low-poly kit ready for the game: fits it to its plot and leaves out materials (the game adds them).
## Run it inside the kit's project: godot --headless -s fit_building.gd -- <any-side model.res> <tiles wide> <out.res>

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var src: Mesh = load(a[0])
	var box := src.get_aabb()
	var k := (float(a[1]) - 0.02) / maxf(box.size.x, box.size.z)
	var mid := box.get_center()
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var st := SurfaceTool.new()
		st.append_from(src, s, Transform3D(Basis().scaled(Vector3.ONE * k), Vector3(-mid.x, 0, -mid.z) * k))
		st.set_material(null)
		out = st.commit(out)
		out.surface_set_name(s, "cutout" if "cutout" in src.surface_get_material(s).resource_path else "opaque")
	ResourceSaver.save(out, a[2], ResourceSaver.FLAG_COMPRESS)
	print("saved ", a[2], " ", out.get_aabb())
	quit()
