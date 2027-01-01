extends "res://tools/characters/look.gd"
## Swapped gear and hair:  godot --path . --script res://tools/characters/look_wardrobe.gd -- OUT_FOLDER raiders|hair|dye [level]

var box := Wardrobe.new()
var models := {}
var sheets := {}
var means := {}
var level := "near"

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	out = args[0]
	level = args[2] if args.size() > 2 else "near"
	_studio()
	moves = (_read("hero_moves.glb").find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_library("")
	await process_frame
	var looks := []
	var wide := 6
	match args[1]:
		"raiders":
			for skin: String in box.raider_names():
				for i in 6:
					looks.append([box.random_raider(skin, i + 10), "raiders/humanoid.glb", 0.0 if i != 5 else 180.0])
		"hair":
			wide = 7
			for style in box.hair_styles():
				looks.append([box.with_hair(box.hero("paladin_2"), style), "shared/shared_heroes.glb", 25.0])
		"dye":
			wide = 7
			for style: String in ["fighter_2", "thief"]:
				for c: Color in [Wardrobe.NO_DYE, Color(0.2, 0.15, 0.14, 1), Color(0.5, 0.3, 0.18, 1), Color(0.85, 0.66, 0.36, 1), Color(0.8, 0.8, 0.84, 1), Color(0.72, 0.25, 0.18, 1), Color(0.3, 0.52, 0.5, 1)]:
					looks.append([box.with_hair(box.hero("archer_2" if style == "fighter_2" else "assassin"), style, c), "shared/shared_heroes.glb", 25.0])
	var tall := ceili(looks.size() / float(wide))
	vp.size = Vector2i(wide * 300, tall * 400)
	for i in looks.size():
		var h := wear(looks[i][0], looks[i][1])
		h.position = Vector3((i % wide - (wide - 1) / 2.0) * 1.38, (tall - 1 - i / wide) * 1.84, 0)
		h.rotation_degrees.y = looks[i][2] + (20.0 if args[1] == "raiders" else 0.0)
	cam.fov = 5
	var mid := Vector3(0, tall * 1.84 / 2.0 - 0.1, 0)
	cam.position = mid + Vector3(0, 0, 1) * ((tall * 1.84 + 0.1) / 2.0 / tan(deg_to_rad(2.5)))
	cam.look_at(mid)
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out.path_join("wardrobe_%s_%s.png" % [args[1], level]))
	quit()

## Builds a look: its pieces on one skeleton, each with its own sheet.
func wear(look: Dictionary, file: String) -> Node3D:
	if not models.has(file):
		models[file] = _read(file)
	var h := models[file].duplicate() as Node3D
	for mi: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		var found := {}
		for slot: String in look:
			if str(mi.name) == look[slot].shape + "_" + level:
				found = look[slot]
		if found.is_empty():
			mi.free()
			continue
		var path: String = file.get_slice("/", 0) + "/" + found.paint + "_" + level
		if not sheets.has(path):
			sheets[path] = _sheet("shared/../" + path)
		var m := ShaderMaterial.new()
		m.shader = load("res://game/shaders/hero_shared.gdshader")
		m.set_shader_parameter("paint", sheets[path])
		m.set_shader_parameter("dye", found.dye)
		m.set_shader_parameter("usual", _usual(mi.mesh, path))
		if level == "near":
			m.next_pass = ShaderMaterial.new()
			(m.next_pass as ShaderMaterial).shader = load("res://game/shaders/hero_shared_ink.gdshader")
			(m.next_pass as ShaderMaterial).set_shader_parameter("paint", sheets[path])
		mi.material_override = m
	vp.add_child(h)
	_move(h, [level, 0, 0, "idle", 0.3])
	return h

## The colour of a piece on average, so that a dye looks the same on dark and on fair hair.
func _usual(mesh: Mesh, path: String) -> Color:
	var key := str(mesh.get_rid()) + path
	if not means.has(key):
		var img: Image = sheets[path].get_image()
		img.clear_mipmaps()
		var uv: PackedVector2Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		var ix: PackedInt32Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
		var sum := Color(0, 0, 0, 0)
		var n := 0
		for t in range(0, ix.size(), 3):
			var c := img.get_pixelv(Vector2i(((uv[ix[t]] + uv[ix[t + 1]] + uv[ix[t + 2]]) / 3.0 * Vector2(img.get_size())).clamp(Vector2.ZERO, Vector2(img.get_size()) - Vector2.ONE)))
			if c.a > 0.5:
				sum += c
				n += 1
		means[key] = (sum / maxf(n, 1.0)).clamp(Color(0.05, 0.05, 0.05, 1))
	return means[key]
