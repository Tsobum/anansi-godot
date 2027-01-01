extends "res://tools/characters/look_raider.gd"
## Where paint from two pictures meets: every character from the sides, head to belt.  godot --path . --script res://tools/characters/look_seams.gd -- OUT_FOLDER [NAME ...]     writes seams_NAME.png

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	out = args[0]
	_studio()
	moves = (_read("hero_moves.glb").find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_library("")
	await process_frame
	for f: String in ["raiders", "shared"]:
		var looks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/figures/%s/looks.json" % f))
		var mine := looks.keys().filter(func(k: String) -> bool: return args.size() < 2 or k in args.slice(1))
		if mine.is_empty():
			continue
		from = f
		var all := _read("raiders/humanoid.glb" if f == "raiders" else "shared/shared_heroes.glb")
		for who: String in mine:
			var row := []
			for i in 4:
				row.append([all, looks[who], who, ["near", [60.0, 90.0, 130.0, -90.0][i], (i - 1.5) * 1.25, "idle", 0.1, -0.32], 1.0])
			await _row("seams_" + who, row, Vector2i(1560, 440), 1.4, 6.0)
	quit()
