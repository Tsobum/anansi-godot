extends SceneTree
## Pictures of the characters, to judge them:  OUT=/tmp/x.png WHAT=turn|pose|weapons|levels|looks godot --path . -s tools/characters/look.gd

const DIR := "res://assets/characters/"
const Moves := preload("res://tools/characters/moves.gd")
const LOOKS := [ # skin, hair, cloth, trim, leather, steel, gold, wood, gem, string
	["f2c5a0", "7a4526", "3f6ea8", "6a5a4c", "6e4630", "c4ccd6", "c9984a", "8a5a36", "5fd0f0", "e8dcc0"],
	["b97a50", "2a2024", "9c3a34", "3e3a40", "4c3426", "c4ccd6", "c9984a", "6a4630", "f07a5a", "e8dcc0"],
	["e8b48c", "c8963e", "4e7a42", "7a6446", "7a5232", "b8c0c8", "a88a5a", "7a5a3a", "8af07a", "e8dcc0"],
	["7c4c34", "d8d4cc", "6c4a8c", "383448", "3a3038", "c4ccd6", "e0b050", "5a3c30", "c88af0", "e8dcc0"],
]
var vp: SubViewport

func _initialize() -> void:
	var what := OS.get_environment("WHAT")
	vp = SubViewport.new()
	vp.size = Vector2i(1600, 900)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("c9cdb8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("aab4d0")
	env.environment.ambient_light_energy = 0.55
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.75, 0.6, 0)
	sun.light_color = Color("fff0d8")
	sun.light_energy = 0.68
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 12.0
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.position = Vector3(0, 1.9, 6)
	cam.rotation.x = -0.18
	vp.add_child(cam)
	cam.size = 1.45
	var y := 0.82 - 0.5
	match what:
		"turn":
			for i in 4:
				figure(Vector3((i - 1.5) * 0.62, y, 0), [0.0, 0.75, 1.57, PI][i], 0, "stand", 0.0, 0, [])
		"pose":
			figure(Vector3(-0.95, y, 0), 0.5, 0, "idle", 0.2, 0, ["sword", "round_shield"])
			figure(Vector3(-0.32, y, 0), 0.7, 0, "walk", 0.25, 1, ["axe", "tall_shield"])
			figure(Vector3(0.32, y, 0), 0.4, 0, "swing", 0.35, 2, ["mace"])
			figure(Vector3(0.95, y, 0), 0.6, 0, "swing", 0.58, 3, ["curved_sword"])
		"weapons":
			var all := ["sword", "curved_sword", "dagger", "two_handed_sword", "polearm", "axe", "hammer", "mace", "staff", "bow", "pistol", "round_shield", "tall_shield"]
			cam.size = 2.5
			for i in all.size():
				figure(Vector3((i % 7 - 3) * 0.62, y + 0.55 - 1.15 * (i / 7), 0), 0.6 if all[i] != "bow" else 0.2, 0, "idle", 0.0, i % 4, [all[i]])
		"levels":
			for i in 3:
				figure(Vector3((i - 1) * 0.72, y, 0), 0.45, i, "idle", 0.2, 0, ["sword", "round_shield"])
		"far":
			cam.size = 9.0
			for i in 21:
				figure(Vector3((i % 7 - 3) * 1.0, y - 0.5, (i / 7 - 1) * 1.6), 0.45 + i, i / 7, ["idle", "walk", "swing"][i % 3], 0.3 * i, i % 4, [["sword", "round_shield"], ["bow"], ["staff"]][i % 3])
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("OUT"))
	quit()

func figure(at: Vector3, turn: float, level: int, move: String, t: float, look: int, gear: Array) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://game/shaders/character.gdshader")
	m.set_shader_parameter("moves", load(DIR + "moves.res"))
	m.set_shader_parameter("face", load(DIR + "face.png"))
	m.set_shader_parameter("wash", load("res://assets/paint/wash.png"))
	m.set_shader_parameter("wet", true)
	m.set_shader_parameter("colours", LOOKS[look].map(func(c: String) -> Vector3: var k := Color(c); return Vector3(k.r, k.g, k.b)))
	var line: Array = Moves.MOVES[move]
	var f: float = fposmod(t, 1.0) * line[1]
	m.set_shader_parameter("moment", Vector3(line[0] + int(f), line[0] + (int(f) + 1) % int(line[1]), f - int(f)))
	for part: String in ["body", "head", "hair_swept"] + gear:
		var i := MeshInstance3D.new()
		i.mesh = load("%s%s_%s.res" % [DIR, part, ["near", "raid", "far"][level]])
		i.material_override = m
		i.position = at
		i.rotation.y = turn
		vp.add_child(i)
