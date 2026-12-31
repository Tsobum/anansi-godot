extends SceneTree
## All sides of several models in one picture:  tools/godot.sh phone around.gd OUT NAME:DISTANCE ...   (one row each, seen from 4 corners)
const V := ["near", "mid", "far"]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var rows := a.size() - 1
	var vp := SubViewport.new()
	vp.size = Vector2i(1600, 400 * rows); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var light := BuildingLight.new(); vp.add_child(light)
	light.sun.light_energy *= 0.6
	light.env.background_color = Color(0.62, 0.70, 0.52)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam)
	await process_frame
	var looks := {}
	for r in rows:
		var p := a[r + 1].split(":")
		var m: ArrayMesh = load("res://out/%s_%s.res" % [p[0], p[2] if p.size() > 2 else "near"])
		var size := float(p[1])
		for i in 4:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = m; mm.instance_count = 1
			mm.set_instance_color(0, Color.WHITE); mm.set_instance_custom_data(0, Color(0, 0, 0, 0))
			var k := 1.0 / size
			mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, -PI / 4 - PI / 2 * i).scaled(Vector3.ONE * k), Vector3((i - 1.5) * 1.0, 0, (r - (rows - 1) / 2.0) / sin(0.52))))
			var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; vp.add_child(mi)
		for s in m.get_surface_count():
			var kind := m.surface_get_name(s)
			if not looks.has(kind):
				looks[kind] = ShaderMaterial.new(); looks[kind].shader = load("res://shaders/building_%s.gdshader" % kind); looks[kind].set_shader_parameter("surfaces", load("res://surfaces/surfaces.png"))
			m.surface_set_material(s, looks[kind])
	light.sun.shadow_enabled = false
	cam.size = rows; cam.keep_aspect = Camera3D.KEEP_HEIGHT
	var at := Vector3(0, 0.28, 0)
	var land := MeshInstance3D.new(); land.mesh = PlaneMesh.new(); land.mesh.size = Vector2(40, 40)
	var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.50, 0.60, 0.40); land.material_override = gm; vp.add_child(land)
	var from := deg_to_rad(float(OS.get_environment("PITCH"))) if OS.has_environment("PITCH") else 0.52     # PITCH=-20 looks from below: for what flies
	land.visible = from == 0.52
	cam.position = at + Vector3(0, sin(from), cos(from)) * 20; cam.look_at(at)
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("res://out/%s.png" % a[0]); print("STAT ok"); quit()
