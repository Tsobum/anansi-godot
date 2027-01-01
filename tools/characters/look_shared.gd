extends "res://tools/characters/look.gd"
## The single hero (left) beside the same hero of shared pieces (right):  godot --path . --script res://tools/characters/look_shared.gd -- OUT_FOLDER LEVEL hero hero ...

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	out = args[0]
	_studio()
	var level := args[1].get_slice(":", 0)
	var looks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/figures/shared/looks.json"))
	var all := _read("shared/shared_heroes.glb")
	moves = (_read("hero_moves.glb").find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_library("")
	await process_frame
	vp.size = Vector2i(1800, 560)
	for who in args.slice(2):
		var old := _read({"cleric_mail": "cleric", "knight": "paladin"}.get(who, who) + ".glb")
		var new := all.duplicate()
		for mi: MeshInstance3D in new.find_children("*", "MeshInstance3D", true, false):
			if not str(mi.name).rsplit("_", true, 1)[0] in looks[who]:
				mi.free()
		var made: Array[Node3D] = []
		for i in 6:
			var w := [level, [30.0, 30.0, 180.0, 180.0, -60.0, -60.0][i], i * 1.16 - 2.9, "walk" if i > 3 else "idle", 0.3]
			body = old if i % 2 == 0 else new
			paint = _sheet(who if i % 2 == 0 else "shared/" + who + "_" + level)
			gear.clear()
			gear_paint = _sheet("headgear")
			for g: String in WEARS.get(who, []):
				gear.append(_read(g + ".glb"))
			var h := _hero(w)
			if i % 2:
				for mi: MeshInstance3D in h.find_children("*-*", "MeshInstance3D", true, false):
					var m := mi.material_override as ShaderMaterial
					m.shader = load("res://game/shaders/hero_shared.gdshader")
					if m.next_pass:
						(m.next_pass as ShaderMaterial).shader = load("res://game/shaders/hero_shared_ink.gdshader")
						(m.next_pass as ShaderMaterial).set_shader_parameter("paint", paint)
			made.append(h)
		cam.position = Vector3(0, 0.82, 0) + Vector3(0, sin(deg_to_rad(12)), cos(deg_to_rad(12))) * (2.1 / 2.0 / tan(deg_to_rad(7)))
		cam.look_at(Vector3(0, 0.82, 0))
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		RenderingServer.render_loop_enabled = false
		vp.get_texture().get_image().save_png(out.path_join("%s_%s.png" % [who, level]))
		for h in made:
			h.free()
	quit()
