extends SceneTree
## Pictures of a hero in the game's light:  godot --path . --script res://tools/characters/look.gd -- OUT_FOLDER [turn]
## front.png and back.png (as the owner's pictures), round.png (four sides), levels.png (near, raid, far). With `turn`: turn_00.png to turn_35.png.

var vp := SubViewport.new()
var cam := Camera3D.new()
var out := ""
var parts := {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("f4efe6")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("c9d2e6")
	env.environment.ambient_light_energy = 0.62
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 38, 0)
	sun.light_color = Color("fff0d8")
	sun.light_energy = 0.36
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.6
	sun.directional_shadow_max_distance = 20.0
	vp.add_child(sun)
	cam.fov = 14
	vp.add_child(cam)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://assets/characters/plate_hero.glb"), st)
	var scene := doc.generate_scene(st)
	for n in scene.get_children():
		parts[str(n.name)] = (n as ImporterMeshInstance3D).mesh.get_mesh() if n is ImporterMeshInstance3D else (n as MeshInstance3D).mesh
	await process_frame
	if args.size() > 1:
		vp.size = Vector2i(700, 800)
		for i in 36:
			await _shot("turn_%02d" % i, [["near", i * 10.0, 0.0]], 1.95, 12.0)
	else:
		vp.size = Vector2i(1100, 1100)
		await _shot("front", [["near", 27.0, 0.0]], 2.0, 9.0)
		await _shot("back", [["near", 180.0, 0.0]], 2.0, 4.0)
		vp.size = Vector2i(1900, 1000)
		var all := []
		for i in 4:
			all.append(["near", i * 90.0, (i - 1.5) * 1.35])
		await _shot("round", all, 2.9, 18.0)
		await _shot("levels", [["near", 27.0, -1.5], ["raid", 27.0, 0.0], ["far", 27.0, 1.5]], 2.4, 18.0)
	quit()

func _shot(name_: String, what: Array, tall: float, down: float) -> void:
	var made: Array[Node3D] = []
	for w: Array in what:
		var h := Node3D.new()
		for p: String in parts:
			if p.ends_with(w[0]):
				var mi := MeshInstance3D.new()
				mi.mesh = parts[p]
				var m := ShaderMaterial.new()
				m.shader = load("res://game/shaders/hero.gdshader")
				var img := Image.load_from_file("res://assets/characters/plate_hero.png")
				img.generate_mipmaps()
				m.set_shader_parameter("paint", ImageTexture.create_from_image(img))
				if w[0] == "near":
					m.next_pass = ShaderMaterial.new()
					(m.next_pass as ShaderMaterial).shader = load("res://game/shaders/hero_ink.gdshader")
				mi.material_override = m
				h.add_child(mi)
		h.position.x = w[2]
		h.rotation_degrees.y = -float(w[1])
		vp.add_child(h)
		made.append(h)
	var d := tall / 2.0 / tan(deg_to_rad(7))
	var mid := Vector3(0, 0.82, 0)
	cam.position = mid + Vector3(0, sin(deg_to_rad(down)), cos(deg_to_rad(down))) * d
	cam.look_at(mid)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out.path_join(name_ + ".png"))
	for h in made:
		h.free()
