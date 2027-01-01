extends "res://tools/characters/look.gd"
## A raider of the shared humanoid body:  godot --path . --script res://tools/characters/look_raider.gd -- OUT_FOLDER NAME
## Also a hero who has no single model (knight_2).
## bare.png (only the body, loincloth and bracers) and armour.png: four sides; levels.png (near, raid, far); moves.png

var bare: Array = []
var full: Array = []
var from := "raiders"

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	out = args[0]
	_studio()
	var who := args[1]
	if who in JSON.parse_string(FileAccess.get_file_as_string("res://assets/figures/shared/looks.json")):
		from = "shared"
	full = JSON.parse_string(FileAccess.get_file_as_string("res://assets/figures/%s/looks.json" % from))[who]
	bare = full.filter(func(w: String) -> bool: return w.ends_with("-humanoid"))
	var all := _read("raiders/humanoid.glb" if from == "raiders" else "shared/shared_heroes.glb")
	moves = (_read("hero_moves.glb").find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_library("")
	await process_frame
	for set_: Array in [["bare", bare], ["armour", full]]:
		var row := []
		for i in 4:
			row.append([all, set_[1], who, ["near", [30.0, 180.0, -45.0, -90.0][i], (i - 1.5) * 1.5], 1.0])
		await _row(set_[0], row, Vector2i(2000, 760), 2.35, 8.0)
	var row := []
	for i in 6:
		row.append([all, full, who, [LEVELS[i / 2], [30.0, 200.0][i % 2], (i - 2.5) * 1.5, "idle", 0.1], 1.0])
	await _row("levels", row, Vector2i(2400, 600), 2.25, 10.0)
	row = []
	var names := ["idle", "walk", "walk", "strike_1", "strike_1", "strike_2", "strike_3"]
	var n := 0
	for m in names:
		if moves.has_animation(m):
			row.append([all, full, who, ["near", 30.0, (n - 3) * 1.7, m, moves.get_animation(m).length * [0.3, 0.1, 0.6, 0.35, 0.6, 0.4, 0.95][n]], 1.0])
		n += 1
	await _row("moves", row, Vector2i(2600, 600), 2.5, 10.0)
	quit()

## each: model, pieces, sheet, [level, side, across, movement, second], size
func _row(name_: String, what: Array, size: Vector2i, tall: float, down: float) -> void:
	vp.size = size
	var made: Array[Node3D] = []
	for one: Array in what:
		var w: Array = one[3]
		body = one[0].duplicate()
		for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			if not str(mi.name).rsplit("_", true, 1)[0] in one[1]:
				mi.free()
		paint = _sheet("shared/../%s/%s_%s" % [from, one[2], w[0]])
		gear.clear()
		var h := _hero(w)
		h.scale = Vector3.ONE * one[4]
		for mi: MeshInstance3D in h.find_children("*-*", "MeshInstance3D", true, false):
			var m := mi.material_override as ShaderMaterial
			m.shader = load("res://game/shaders/hero_shared.gdshader")
			if m.next_pass:
				(m.next_pass as ShaderMaterial).shader = load("res://game/shaders/hero_shared_ink.gdshader")
				(m.next_pass as ShaderMaterial).set_shader_parameter("paint", paint)
		made.append(h)
	var mid := Vector3(0, 0.85, 0)
	cam.position = mid + Vector3(0, sin(deg_to_rad(down)), cos(deg_to_rad(down))) * (tall / 2.0 / tan(deg_to_rad(7)))
	cam.look_at(mid)
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	vp.get_texture().get_image().save_png(out.path_join(name_ + ".png"))
	for h in made:
		h.free()
