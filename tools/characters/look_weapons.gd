extends SceneTree
## Heroes with their weapons, drawn as in the game:  godot --path . --script res://tools/characters/look_weapons.gd -- OUT.png holds|all [side in degrees] [which weapons, by comma]
## holds: a row for each way to hold: standing, walking, then moments of the strike.  all: one hero for each weapon.

const ROWS := [["plate_hero", "blade", "arming_sword", ""], ["thief", "pair", "dagger", "dagger"], ["paladin", "heavy", "great_sword", ""], ["knight", "pole", "halberd", ""], ["mage", "staff", "wizard_staff", ""], ["archer_2", "bow", "bow", ""], ["forest_ranger_2", "crossbow", "crossbow", ""]]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var vp := SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	root.add_child(vp)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.light_energy = 0.8
	vp.add_child(sun)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.72, 0.76, 0.62)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.55
	vp.add_child(world)
	var bodies := Bodies.new()
	vp.add_child(bodies)
	var side := deg_to_rad(float(args[2]) if args.size() > 2 else 30.0)
	var all := args[1] == "all"
	var rows: Array = ROWS
	if args.size() > 3:
		rows = ROWS.filter(func(r: Array) -> bool: return r[1] in args[3].split(","))
	var wide := 7
	if all:
		rows = []
		for shape in _shapes():
			var held: String = Bodies.HELD.get(shape, "blade")
			rows.append([ROWS[_shapes().find(shape) % ROWS.size()][0], held, shape, ""])
	var n := rows.size() if all else rows.size() * wide
	var high := ceili(float(n) / wide)
	vp.size = Vector2i(wide * 300, high * 330)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = high * 2.2
	cam.position = Vector3(0, 3.5, 20)
	vp.add_child(cam)
	cam.rotation.x = -atan(3.5 / 20.0)
	cam.make_current()
	await process_frame
	for frame in 30:
		bodies.begin()
		for i in n:
			var r: Array = rows[i] if all else rows[i / wide]
			var a := Bodies.Act.new()
			a.arms = [r[1], r[2], r[3]]
			var k := 1 if all else i % wide
			if k < 2:
				bodies.step(a, false, "idle" if k == 0 else "walk", 1.0, Vector2(sin(side), cos(side)), 0.2, 0)
			else:
				bodies.step(a, false, "strike", 1.0, Vector2(sin(side), cos(side)), 0.0, 0)
				var clip: Array = Bodies._clips[a.clip]
				a.row = clip[0] + int((k - 2) * (clip[1] - 1) / 5.0)
			a.left = 0.0
			bodies.put(r[0], a, Vector3((i % wide - (wide - 1) * 0.5) * 2.0, (high * 0.5 - i / wide) * 2.2 - 1.9, 0), 1.6, 0.0)
		bodies.done()
		await process_frame
	vp.get_texture().get_image().save_png(args[0])
	print("triangles: ", bodies.triangles)
	quit()

func _shapes() -> Array:
	var out := []
	for s: String in Bodies.SHAPES.values():
		if s != "" and not s in out:
			out.append(s)
	return out
