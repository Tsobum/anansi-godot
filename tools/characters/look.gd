extends SceneTree
## Pictures of a hero in the game's light:  godot --path . --script res://tools/characters/look.gd -- OUT_FOLDER [what [hero]]     (hero: plate_hero, cleric, cleric_mail, paladin, knight, astrologer, forest_ranger, thief, assassin, pirate, mage, assassin_2, fighter_2, archer, paladin_2, archer_2, arctic_ranger, arctic_ranger_2, forest_ranger_3, cleric_2, cleric_3, mage_2, paladin_3, paladin_4, astrologer_2, pirate_2, fire_ranger, fire_ranger_2, thief_2, druid, druid_2, red_wizard, red_wizard_2, red_wizard_3 or forest_ranger_2)
## Without `what`: front.png and back.png (as the owner's pictures), round.png (four sides), levels.png (near, raid, far).
## `turn`: turn_00.png to turn_35.png.  `moves`: a strip of every movement, seen from the front and from his right.  `play:walk:-35:20`: one movement as pictures (name, side, pictures a second; then, if wanted, the level, how far the camera looks down, and `turn` to turn once around).

const LEVELS := ["near", "raid", "far"]
const DIR := "res://assets/characters/"
## the headgear and weapons of each hero
const WEARS := {"knight": ["tiara"], "astrologer": ["veil"], "forest_ranger": ["hood"], "forest_ranger_2": ["quiver"], "mage": ["witch_hat"], "assassin_2": ["black_hood", "skull_mask"], "archer": ["green_hood"], "archer_2": ["hip_quiver"], "arctic_ranger": ["quiver"], "forest_ranger_3": ["leaf_hood", "quiver"], "cleric_2": ["white_hood"], "paladin_3": ["great_sword"], "pirate_2": ["hip_sword"], "fire_ranger": ["face_cloth", "back_sword"], "red_wizard": ["red_hood"], "fire_ranger_2": ["turban", "brown_cloth"]}
var vp := SubViewport.new()
var cam := Camera3D.new()
var out := ""
var body: Node
var moves: AnimationLibrary
var paint: ImageTexture
var gear: Array[Node] = []     # headgear: models of their own, worn on the same skeleton
var gear_paint: ImageTexture

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	out = args[0]
	_studio()
	var who := args[2] if args.size() > 2 else "plate_hero"
	body = _read({"cleric_mail": "cleric", "knight": "paladin"}.get(who, who) + ".glb")     # the same model, another sheet
	var other := _read("hero_moves.glb")
	moves = (other.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_library("")
	paint = _sheet(who)
	var wears: Array = WEARS.get(who, [])
	for g: String in wears:
		gear.append(_read(g + ".glb"))
		gear_paint = _sheet("headgear")
	await process_frame
	var what := args[1] if args.size() > 1 else ""
	if what == "turn":
		vp.size = Vector2i(700, 800)
		for i in 36:
			await _shot("turn_%02d" % i, [["near", i * 10.0, 0.0]], 1.95, 12.0)
	elif what == "moves":
		vp.size = Vector2i(2000, 1100)
		for m in moves.get_animation_list():
			var row := []
			var long := moves.get_animation(m).length
			for i in 5:
				row.append(["near", -25.0, (i - 2) * 1.6, m, long * i / 5.0, 0.95])
				row.append(["near", 90.0, (i - 2) * 1.6, m, long * i / 5.0, -0.95])
			await _shot("strip_" + str(m), row, 4.6, 4.0)
	elif what.begins_with("play"):
		var w := what.split(":")
		vp.size = Vector2i(600, 600)
		var long := moves.get_animation(w[1]).length
		var n := roundi(long * float(w[3]))
		var level := w[4] if w.size() > 4 else "near"
		var down := float(w[5]) if w.size() > 5 else 8.0
		var turning := w.size() > 6
		for i in n:
			await _shot("%s%s_%02d" % ["spin" if turning else w[1], "" if level == "near" else "_" + level, i], [[level, float(w[2]) + (360.0 * i / n if turning else 0.0), 0.0, w[1], long * i / n]], 2.35, down)
	else:
		vp.size = Vector2i(1100, 1100)
		await _shot("front", [["near", 27.0, 0.0]], 2.0, 9.0)
		await _shot("back", [["near", 180.0, 0.0]], 2.0, 4.0)
		vp.size = Vector2i(1900, 1000)
		var all := []
		for i in 4:
			all.append(["near", i * 90.0, (i - 1.5) * 1.35])
		await _shot("round", all, 2.9, 18.0)
		var three := []
		for i in 3:
			three.append([LEVELS[i], 27.0, (i - 1) * 1.6, "strike_1" if who == "plate_hero" else "idle", 0.3])
		await _shot("levels", three, 2.4, 18.0)
	quit()

func _studio() -> void:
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

func _sheet(file: String) -> ImageTexture:
	var img := Image.load_from_file(_place(file) + file + (".webp" if file.begins_with("shared/") else ".png"))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## What the game draws lies apart from the single heroes it was made of.
func _place(file: String) -> String:
	return "res://assets/figures/" if file.begins_with("shared/") or file.begins_with("raiders/") or file == "hero_moves.glb" else DIR

func _read(file: String) -> Node:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path(_place(file) + file), st)
	return doc.generate_scene(st, FPS)

const FPS := 30.0

## what: level, side in degrees, place across, movement, second, height
func _hero(w: Array) -> Node3D:
	var h := _part(body, paint, w)
	h.position = Vector3(w[2], w[5] if w.size() > 5 else 0.0, 0)
	h.rotation_degrees.y = float(w[1])
	vp.add_child(h)
	_move(h, w)
	for one in gear:
		var g := _part(one, gear_paint, w)
		h.add_child(g)
		_move(g, w)
	return h

func _part(model: Node, sheet: ImageTexture, w: Array) -> Node3D:
	var h := model.duplicate() as Node3D
	var drawn := w.size() > 3 and not str(w[3]) in ["idle", "walk"]
	for mi: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		var part := str(mi.name).get_slice("_", 0)
		mi.visible = str(mi.name).ends_with(w[0]) and part != ("Sword" if drawn else "Drawn")
		var m := ShaderMaterial.new()
		m.shader = load("res://game/shaders/hero.gdshader")
		m.set_shader_parameter("paint", sheet)
		if w[0] == "near":
			m.next_pass = ShaderMaterial.new()
			(m.next_pass as ShaderMaterial).shader = load("res://game/shaders/hero_ink.gdshader")
		mi.material_override = m
	return h

func _move(h: Node3D, w: Array) -> void:
	if w.size() > 3:
		var ap := AnimationPlayer.new()
		h.add_child(ap)
		ap.add_animation_library("", moves)
		ap.play(w[3])
		ap.seek(w[4], true)
		ap.pause()

func _shot(name_: String, what: Array, tall: float, down: float) -> void:
	var made: Array[Node3D] = []
	for w: Array in what:
		w[1] = -float(w[1]) if w.size() == 3 else w[1]
		made.append(_hero(w))
	var d := tall / 2.0 / tan(deg_to_rad(7))
	var mid := Vector3(0, 0.82, 0)
	cam.position = mid + Vector3(0, sin(deg_to_rad(down)), cos(deg_to_rad(down))) * d
	cam.look_at(mid)
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	vp.get_texture().get_image().save_png(out.path_join(name_ + ".png"))
	for h in made:
		h.free()
