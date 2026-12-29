extends SceneTree
## Pictures of finished models, through a camera like the game's:  part of tools/build.sh
## out/NAME_near.png (four sides), out/NAME_versions.png (near, mid, far side by side), out/NAME_front.png (one, large)

var cam := Camera3D.new()
var looks := {}
var ground: MeshInstance3D
var vp := SubViewport.new() ## not the window: its size can't be relied on

func _initialize() -> void:
	var nm := OS.get_cmdline_user_args()[0]
	vp.size = Vector2i(1600, 700)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	vp.add_child(BuildingLight.new())
	cam.fov = 14
	vp.add_child(cam)
	await process_frame
	ground = MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(60, 60)
	var g := StandardMaterial3D.new()
	g.albedo_color = Color(0.42, 0.52, 0.32)
	ground.material_override = g
	vp.add_child(ground)
	var m := {}
	for v in ["near", "mid", "far"]:
		if not FileAccess.file_exists("res://out/%s_%s.res" % [nm, v]): # made from another source
			DirAccess.copy_absolute(ProjectSettings.globalize_path("res://").path_join("../../assets/buildings/%s_%s.res" % [nm, v]), "res://out/%s_%s.res" % [nm, v])
		m[v] = load("res://out/%s_%s.res" % [nm, v])
		for s in m[v].get_surface_count():
			m[v].surface_set_material(s, _look(m[v].surface_get_name(s)))
	var tall: float = m.near.get_aabb().end.y
	var wide: float = m.near.get_aabb().size.x
	await _shot(nm + "_near", [[m.near, 45], [m.near, 135], [m.near, 225], [m.near, 315]], tall, wide)
	await _shot(nm + "_versions", [[m.near, 24], [m.mid, 24], [m.far, 24]], tall, wide)
	if m.near.has_meta("steps"): # terraced: the same model on a slope that falls 0.9 tile over the plot
		ground.visible = false
		vp.size = Vector2i(1600, 700)
		await _shot(nm + "_slope", [[m.near, 45], [m.near, 100], [m.near, 225], [m.mid, 45], [m.far, 45]], tall, wide, 0.45)
		ground.visible = true
	vp.size = Vector2i(1000, 1200)
	await _shot(nm + "_front", [[m.near, 45]], tall, wide)
	await _shot(nm + "_back", [[m.near, 225]], tall, wide)
	quit()

func _look(kind: String) -> ShaderMaterial:
	if not looks.has(kind):
		looks[kind] = ShaderMaterial.new()
		looks[kind].shader = load("res://shaders/building_%s.gdshader" % kind)
		looks[kind].set_shader_parameter("surfaces", load("res://surfaces/surfaces.png"))
	return looks[kind]

func _shot(file: String, what: Array, tall: float, wide: float, slope := 0.0) -> void:
	var made := []
	for i in what.size():
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = MultiMesh.new()
		mi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		mi.multimesh.use_custom_data = true
		mi.multimesh.use_colors = true # without it this renderer draws vertex colours black
		mi.multimesh.mesh = what[i][0]
		mi.multimesh.instance_count = 1
		mi.multimesh.set_instance_transform(0, Transform3D())
		mi.multimesh.set_instance_color(0, Color.WHITE)
		mi.multimesh.set_instance_custom_data(0, Color(1.0, 0.325, -0.1125, -0.55) * slope)
		mi.extra_cull_margin = 3.0
		if slope > 0.0:
			var land := MeshInstance3D.new()
			land.mesh = PlaneMesh.new()
			land.mesh.size = Vector2(1, 1) * wide * 1.25
			land.material_override = ground.material_override
			land.basis = Basis(Vector3.RIGHT, atan(slope))
			mi.add_child(land)
		mi.position.x = (i - (what.size() - 1) / 2.0) * wide * 1.6
		mi.rotation_degrees.y = -what[i][1]
		vp.add_child(mi)
		made.append(mi)
	var need := maxf(tall * 1.25 + wide * 0.5, what.size() * wide * 1.6 * vp.size.y / vp.size.x)
	var d := need / 2.0 / tan(deg_to_rad(7))
	cam.position = Vector3(0, tall * 0.45, 0) + Vector3(0, sin(deg_to_rad(28)), cos(deg_to_rad(28))) * d
	cam.look_at(Vector3(0, tall * 0.45, 0))
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("res://out/%s.png" % file)
	print("STAT picture ", file)
	for mi in made:
		mi.free()
