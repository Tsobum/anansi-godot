extends Node3D
## G1 speed test: a 100x100 3D map with a full raid, day and night, realm view to hero view,
## both enemy rule sets, automatic roads and the unit banners. "Run speed test" measures it on this machine.
## Command line: -- --bench [--out=file.json]   |   -- --shot=file.png [--view=realm|town|hero|night|walls]

const SIZE := 100
const HEROES := 40
const RAIDERS := 150
const REALM_AT := 75.0 ## camera distance from which units become banners only

var data := MasterData.new()
var battle: StressBattle
var rule := EnemyPaths.Rule.MAZE
var full_squads := false
var world := WorldView.new()
var figures := Figures.new()
var rig := CameraRig.new()
var hud := SpikeHud.new()
var sim_ms := 0.0
var draw_ms := 0.0

var _acc := 0.0
var _time := 0.0
var _day_runs := true
var _follow := -1
var _banners: Array[Label3D] = []
var _shots := MultiMesh.new()
var _bench: SpeedTest

func _ready() -> void:
	add_child(world)
	add_child(figures)
	add_child(rig)
	add_child(hud)
	_make_shots()
	hud.pressed.connect(_on_button)
	restart()
	rig.focus = Vector3(SIZE * 0.5, 0, SIZE * 0.5)
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	if args.has("bench"):
		start_bench(args.get("out", "user://speed.json"), true)
	elif args.has("shot"):
		_take_shot(args.shot, args.get("view", "town"))

func restart() -> void:
	var land := TerrainGen.new(SIZE, 3)
	var town := StressTown.build(data, SIZE, rule, 3)
	battle = StressBattle.new(data, town, land, rule, HEROES, squad_sizes(full_squads), RAIDERS, 9)
	world.show_town(data, town, land, 3)
	figures.show_battle(battle)
	_make_banners()
	_follow = -1

## Normal: 300 drawn (every 4th hero leads 24, so half of them stand under a banner). Full: every hero at the cap, 480 drawn.
static func squad_sizes(full: bool) -> PackedInt32Array:
	var out := PackedInt32Array()
	for h in HEROES:
		out.append(30 if full else (24 if h % 4 == 0 else 6))
	return out

func _process(delta: float) -> void:
	_time += delta
	_acc = minf(_acc + delta, 0.25) # never spiral after a hitch
	var t0 := Time.get_ticks_usec()
	while _acc >= StressBattle.DT:
		_acc -= StressBattle.DT
		battle.tick()
	var t1 := Time.get_ticks_usec()
	if _day_runs:
		world.set_clock(world.clock + delta / 120.0)
	world.sync()
	var alpha := _acc / StressBattle.DT
	if _follow >= 0:
		var p := battle.prev[_follow].lerp(battle.pos[_follow], alpha)
		rig.focus = Vector3(p.x, battle.height[_follow], p.y)
	figures.draw(alpha, _time, rig.yaw, rig.distance < REALM_AT)
	_draw_banners(alpha)
	_draw_shots()
	sim_ms = lerpf(sim_ms, (t1 - t0) / 1000.0, 0.05)
	draw_ms = lerpf(draw_ms, (Time.get_ticks_usec() - t1) / 1000.0, 0.05)
	hud.show_stats(self)
	if _bench != null and _bench.frame(delta):
		_bench = null

func _on_button(id: String) -> void:
	match id:
		"game":
			get_tree().change_scene_to_file("res://game/play.tscn")
		"rule":
			rule = EnemyPaths.Rule.BEELINE if rule == EnemyPaths.Rule.MAZE else EnemyPaths.Rule.MAZE
			restart()
		"squads":
			full_squads = not full_squads
			restart()
		"time":
			_day_runs = false
			world.set_clock(world.clock + 0.125)
		"follow":
			_follow = (_follow + 1) % HEROES
			rig.zoom_to(13.0)
		"realm":
			_follow = -1
			rig.zoom_to(110.0)
		"town":
			_follow = -1
			rig.focus = Vector3(SIZE * 0.5, 0, SIZE * 0.5)
			rig.zoom_to(42.0)
		"bench":
			start_bench("user://speed.json", false)

func start_bench(out: String, quit_after: bool) -> void:
	if _bench != null:
		return
	_day_runs = false
	_follow = -1
	_bench = SpeedTest.new(self, out, quit_after)

func set_scene(r: EnemyPaths.Rule, full: bool, flat := false) -> void:
	if r != rule or full != full_squads or flat != Bodies.flat:
		Bodies.flat = flat
		rule = r
		full_squads = full
		restart()

func look(view: String) -> void:
	world.set_clock(0.02 if view == "night" else 0.40)
	_follow = -1
	rig.yaw = PI * 0.25
	rig.focus = Vector3(SIZE * 0.5, 0, SIZE * 0.5)
	match view:
		"realm": rig.zoom_to(118.0, true)
		"hero":
			_follow = 4
			rig.zoom_to(13.0, true)
		"walls":
			rig.focus = Vector3(SIZE * 0.5 - 17, 0, SIZE * 0.5 + 6)
			rig.zoom_to(22.0, true)
		_: rig.zoom_to(42.0, true)

func _make_banners() -> void:
	for b in _banners:
		b.queue_free()
	_banners.clear()
	for h in HEROES:
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.text = "× %d" % battle.squad_size[h]
		l.fixed_size = true
		l.pixel_size = 0.0011
		l.font_size = 20
		l.outline_size = 8
		l.modulate = Color(1.0, 0.86, 0.45)
		l.no_depth_test = true
		add_child(l)
		_banners.append(l)

func _draw_banners(alpha: float) -> void:
	var realm := rig.distance >= REALM_AT
	for h in HEROES:
		var l := _banners[h]
		l.pixel_size = 0.0007 if realm else 0.0011
		l.visible = battle.down[h] <= 0.0 and (realm or Squads.needs_banner(battle.squad_size[h]))
		if l.visible:
			var p := battle.prev[h].lerp(battle.pos[h], alpha)
			l.position = Vector3(p.x, battle.height[h] + 1.75, p.y)

func _make_shots() -> void:
	var m := BoxMesh.new()
	m.size = Vector3(0.05, 0.05, 1.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.9, 0.55)
	m.material = mat
	_shots.transform_format = MultiMesh.TRANSFORM_3D
	_shots.mesh = m
	_shots.instance_count = 128
	_shots.visible_instance_count = 0
	_shots.custom_aabb = AABB(Vector3.ZERO, Vector3(SIZE, 20, SIZE))
	var node := MultiMeshInstance3D.new()
	node.multimesh = _shots
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _draw_shots() -> void:
	var n := mini(battle.shots.size(), _shots.instance_count)
	_shots.visible_instance_count = n
	for i in n:
		var a: Vector2 = battle.shots[i][0]
		var b: Vector2 = battle.shots[i][1]
		var from := Vector3(a.x, battle.land.height_at(a.x, a.y) + 1.2, a.y)
		var to := Vector3(b.x, battle.land.height_at(b.x, b.y) + 0.5, b.y)
		if from.distance_squared_to(to) < 0.01:
			continue
		_shots.set_instance_transform(i, Transform3D(Basis.looking_at(to - from).scaled_local(Vector3(1, 1, from.distance_to(to) * 0.4)), from.lerp(to, 0.6)))

func _take_shot(file: String, view: String) -> void:
	hud.visible = view == "hud"
	if view in ["walls", "night"]:
		set_scene(EnemyPaths.Rule.BEELINE, false)
	_day_runs = false
	for i in 160:
		battle.tick()
	look(view)
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(file)
	get_tree().quit()
