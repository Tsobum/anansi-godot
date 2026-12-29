class_name FighterTest
extends Node3D
## Test: a crowd of druids as sprites or as 3D figures of about 300 triangles, with the speed shown. Both are drawn the same way,
## in one go; the figures read their movement from a small picture (shaders/fighter.gdshader). "Measure all" runs every mix.

enum { NONE, SPRITES, FIGURES, SHADOWS }

const NAMES := ["Nobody", "Sprites", "3D", "3D + shadows"]
const COUNTS: Array[int] = [100, 300, 500, 1000]
const MOVES := {"idle": [0, 32], "walk": [32, 24], "attack": [56, 20]} ## as in tools/figures/moves.gd
const ACTS: Array[String] = ["idle", "walk", "attack"]
const TALL := 1.15
const FAR := 26.0 ## camera distance from which the simple figure is enough
const PACE := 1.05
const SETTLE := 1.2
const TAKE := 3.0
const WARM_UP := 6.0 ## the first one only: the town is still loading

var play: Node3D
var mode := FIGURES
var many := 300

var _at := PackedVector2Array()
var _to := PackedVector2Array()
var _face := PackedVector2Array()
var _act := PackedInt32Array()
var _left := PackedFloat32Array() ## seconds until it does something else
var _free := {} ## open ground where they may walk
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _nodes: Array[MultiMeshInstance3D] = [] ## sprites, near figures, far figures, shadows on the ground
var _bufs: Array[PackedFloat32Array] = []
var _uv: Array[PackedVector2Array] = []
var _was_paused := false
var _work := 0.0 ## milliseconds the game itself needs for the crowd
var _screen := CanvasLayer.new()
var _speed := Look.label("", 20, Look.SPUN)
var _report := GridContainer.new()
var _copy: Button
var _buttons: Array[Button] = []
var _times := PackedFloat32Array()
var _plan: Array[Vector2i] = []
var _step := -1
var _step_time := 0.0
var _last := Time.get_ticks_usec()
var _results: Array[String] = []

func _init(p: Node3D) -> void:
	play = p

func _ready() -> void:
	_was_paused = play.paused
	play.paused = true
	play.hud.visible = false
	_rng.seed = 5
	var c := Vector2i(play.wood_row) + Vector2i(4, 4)
	for y in range(c.y - 11, c.y + 12):
		for x in range(c.x - 11, c.x + 12):
			if play.campaign.town.can_place(Rect2i(x, y, 1, 1)):
				_free[Vector2i(x, y)] = true
	_make()
	_make_screen()
	show_as(FIGURES, 300)
	play.rig.focus = Vector3(c.x, play.view.ground(Vector2(c)), c.y)
	play.rig.zoom_to(16.0)

func close() -> void:
	play.paused = _was_paused
	play.hud.visible = true
	_limit(true)
	queue_free()

func show_as(kind: int, n: int) -> void:
	mode = kind
	many = n
	var cells: Array = _free.keys()
	while _at.size() < many:
		var cell: Vector2i = cells[_rng.randi() % cells.size()]
		_at.append(Vector2(cell) + Vector2(_rng.randf(), _rng.randf()))
		_to.append(_at[-1])
		_face.append(Vector2.from_angle(_rng.randf() * TAU))
		_act.append(1 if _rng.randf() < 0.7 else _rng.randi() % 3)
		_left.append(_rng.randf() * 4.0)
	for k in 4:
		var stride := [16, 20, 20, 12][k] as int
		_nodes[k].multimesh.instance_count = 0
		_nodes[k].multimesh.instance_count = many
		_bufs[k].resize(many * stride)
		_bufs[k].fill(0.0)
		for i in many:
			for d: int in [0, 5, 10]:
				_bufs[k][i * stride + d] = 1.0
			if stride == 20:
				for d in range(12, 16):
					_bufs[k][i * stride + d] = 1.0
	for k: int in [1, 2]:
		_nodes[k].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if mode == SHADOWS else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_times.clear()
	for b in _buttons:
		b.modulate = Color.WHITE if b.get_meta("kind", mode) == mode and b.get_meta("many", many) == many else Color(0.62, 0.60, 0.56)

func _make() -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/pix/meta.json")).druid
	var tex := Crowd.sheet_texture("druid")
	var px := tex.get_size()
	for act in ACTS:
		for h: String in Crowd.HEADINGS:
			var line := PackedVector2Array()
			for f: Array in meta.a[act][h]:
				line.append(Vector2(f[0], f[1]) / px)
			_uv.append(line)
	var flat := ShaderMaterial.new()
	flat.shader = preload("res://game/shaders/figure.gdshader")
	flat.set_shader_parameter("atlas", tex)
	flat.set_shader_parameter("atlas_px", px)
	flat.set_shader_parameter("cell_uv", Vector2(meta.cw, meta.ch) / px)
	flat.set_shader_parameter("size", Vector2(meta.cw, meta.ch) * TALL / (float(meta.foot) - float(meta.top)))
	flat.set_shader_parameter("foot", float(meta.foot) / float(meta.ch))
	var solid := ShaderMaterial.new()
	solid.shader = preload("res://game/shaders/fighter.gdshader")
	solid.set_shader_parameter("moves", preload("res://assets/figures/moves.res"))
	solid.set_shader_parameter("paint", preload("res://assets/figures/druid.png"))
	solid.set_shader_parameter("wet", true)
	solid.set_shader_parameter("fine", false)
	solid.set_shader_parameter("wash", preload("res://assets/paint/wash.png"))
	var disc := CylinderMesh.new()
	disc.top_radius = 0.30
	disc.bottom_radius = 0.30
	disc.height = 0.01
	disc.radial_segments = 8
	disc.rings = 0
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dark.albedo_color = Color(0, 0, 0, 0.32)
	var list := [[QuadMesh.new(), flat], [preload("res://assets/figures/druid_near.res"), solid], [preload("res://assets/figures/druid_far.res"), solid], [disc, dark]]
	for k in 4:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = k < 3
		mm.use_colors = k in [1, 2]
		mm.mesh = list[k][0]
		mm.custom_aabb = AABB(Vector3(0, -5, 0), Vector3(play.SIZE, 20, play.SIZE))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = list[k][1]
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_nodes.append(node)
		_bufs.append(PackedFloat32Array())

func _process(delta: float) -> void:
	_time += delta
	_measure(delta)
	var t0 := Time.get_ticks_usec()
	_walk(minf(delta, 0.1))
	var kind := -1 if mode == NONE else 0 if mode == SPRITES else 2 if play.rig.distance > FAR else 1
	for k in 4:
		_nodes[k].visible = k == kind or (k == 3 and kind >= 0 and mode != SHADOWS)
	if kind == 0:
		_draw_sprites()
	elif kind > 0:
		_draw_figures(kind)
	if kind >= 0 and mode != SHADOWS:
		_nodes[3].multimesh.buffer = _bufs[3]
	_work = lerpf(_work, (Time.get_ticks_usec() - t0) / 1000.0, 0.1)

func _walk(dt: float) -> void:
	for i in many:
		_left[i] -= dt
		if _left[i] < 0.0:
			_act[i] = 1 if _rng.randf() < 0.7 else (_rng.randi() % 2) * 2
			_left[i] = 2.0 + _rng.randf() * 4.0
		if _act[i] != 1:
			continue
		var way := _to[i] - _at[i]
		if way.length() < 0.08:
			var here := Vector2i(_at[i])
			var next := here
			for tries in 6: # straight on, or a turn
				var d := _face[i].rotated((_rng.randf() - 0.5) * (0.8 + tries * 1.1))
				var cell := Vector2i((Vector2(here) + Vector2(0.5, 0.5) + d * 1.3).floor())
				if _free.has(cell):
					next = cell
					break
			_to[i] = Vector2(next) + Vector2(0.15 + 0.7 * _rng.randf(), 0.15 + 0.7 * _rng.randf())
			continue
		way = way.normalized()
		_at[i] += way * PACE * dt
		_face[i] = _face[i].lerp(way, minf(1.0, dt * 8.0)).normalized()

func _draw_sprites() -> void:
	var buf := _bufs[0]
	var yaw: float = play.rig.yaw
	for i in many:
		var o := i * 16
		var h: float = _put(i)
		buf[o + 3] = _at[i].x
		buf[o + 7] = h
		buf[o + 11] = _at[i].y
		var octant := wrapi(roundi((PI * 0.5 - _face[i].angle() - yaw) / (PI * 0.25)), 0, 8)
		var line := _uv[_act[i] * 5 + (8 - octant if octant > 4 else octant)]
		var cell := line[int(_time * 9.0 + i * 0.37) % line.size()]
		buf[o + 12] = cell.x
		buf[o + 13] = cell.y
		buf[o + 14] = 1.0 if octant > 4 else 0.0
	_nodes[0].multimesh.buffer = buf

func _draw_figures(kind: int) -> void:
	var buf := _bufs[kind]
	for i in many:
		var o := i * 20
		var f := _face[i] * TALL
		buf[o] = f.y
		buf[o + 2] = f.x
		buf[o + 3] = _at[i].x
		buf[o + 5] = TALL
		buf[o + 7] = _put(i)
		buf[o + 8] = -f.x
		buf[o + 10] = f.y
		buf[o + 11] = _at[i].y
		var move: Array = MOVES[ACTS[_act[i]]]
		var t := fposmod(_time * 24.0 + i * 7.3, move[1])
		buf[o + 16] = move[0] + int(t)
		buf[o + 17] = move[0] + (int(t) + 1) % int(move[1])
		buf[o + 18] = fmod(t, 1.0)
	_nodes[kind].multimesh.buffer = buf

## Height of the ground under one; its spot of shade lies there too.
func _put(i: int) -> float:
	var h: float = play.view.ground(_at[i])
	_bufs[3][i * 12 + 3] = _at[i].x
	_bufs[3][i * 12 + 7] = h + 0.03
	_bufs[3][i * 12 + 11] = _at[i].y
	return h

# ---------- measuring ----------

func _measure(_delta: float) -> void:
	# A clock of its own: the engine never reports a frame as longer than 0.13 seconds
	var now := Time.get_ticks_usec()
	var delta := (now - _last) / 1000000.0
	_last = now
	if _step >= 0:
		_step_time += delta
		var settle := WARM_UP if _step == 0 else SETTLE
		if _step_time < settle:
			return
	_times.append(delta * 1000.0)
	if _step < 0:
		if _times.size() > 40:
			_times = _times.slice(1)
		if Engine.get_process_frames() % 15 == 0:
			var n := _numbers()
			_speed.text = "%s: %s fps, slowest %s" % [_who(), n[0], n[1]]
	elif _step_time > (WARM_UP if _step == 0 else SETTLE) + TAKE:
		var n := _numbers()
		_results.append("%s: %s fps, slowest %s, game %s ms" % [_who(), n[0], n[1], n[2]])
		_line([_who()] + Array(n))
		_next()

func _who() -> String:
	return "Nobody" if mode == NONE else "%d %s" % [many, NAMES[mode]]

func _line(words: Array) -> void:
	for w: String in words:
		_report.add_child(Look.label(w, 15, Look.SPUN if _report.get_child_count() < 4 else Look.TEXT))

## Frames per second, the slowest of them, and the milliseconds the game itself spends on the crowd.
func _numbers() -> PackedStringArray:
	var total := 0.0
	for t in _times:
		total += t
	var sorted := _times.duplicate()
	sorted.sort()
	return PackedStringArray(["%.1f" % (1000.0 * _times.size() / maxf(total, 0.001)), "%.1f" % (1000.0 / maxf(sorted[int((sorted.size() - 1) * 0.95)], 0.001)), "%.1f" % _work])

func measure_all() -> void:
	_plan.assign([Vector2i(NONE, 100)])
	for n in COUNTS:
		_plan.append(Vector2i(SPRITES, n))
		_plan.append(Vector2i(FIGURES, n))
	_plan.append(Vector2i(SHADOWS, 300))
	_results.clear()
	for c in _report.get_children():
		_report.remove_child(c)
		c.queue_free()
	_line(["Druids", "fps", "slowest", "game ms"])
	_copy.visible = false
	_step = -1
	_limit(false)
	play.rig.zoom_to(16.0, true)
	_next()

## The screen's own speed limit. A browser always keeps to it, and the call can stop the game there.
func _limit(on: bool) -> void:
	if not OS.has_feature("web"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if on else DisplayServer.VSYNC_DISABLED)

func _next() -> void:
	_step += 1
	_step_time = 0.0
	if _step >= _plan.size():
		_step = -1
		_limit(true)
		_results.insert(0, "%s, %s, %dx%d" % [RenderingServer.get_video_adapter_name(), OS.get_name(), DisplayServer.window_get_size().x, DisplayServer.window_get_size().y])
		print("FIGHTERS\n" + "\n".join(_results))
		_copy.visible = true
		show_as(FIGURES, 300)
		return
	show_as(_plan[_step].x, _plan[_step].y)
	_speed.text = "Measuring %d of %d, hands off..." % [_step + 1, _plan.size()]

# ---------- buttons ----------

func _make_screen() -> void:
	add_child(_screen)
	var frame := PanelContainer.new()
	frame.theme = Look.theme()
	frame.add_theme_stylebox_override("panel", Look.box(Color(Look.NIGHT, 0.86), Look.THREAD, 6, 10, 8))
	_screen.add_child(frame)
	frame.position = Vector2(8, 8)
	frame.custom_minimum_size.x = minf(400.0, get_viewport().get_visible_rect().size.x - 16.0)
	var box := VBoxContainer.new()
	frame.add_child(box)
	box.add_child(_speed)
	_speed.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var kinds := HFlowContainer.new()
	box.add_child(kinds)
	for k in 4:
		var b := Look.button(NAMES[k], func() -> void: _choose(k, many))
		b.set_meta("kind", k)
		kinds.add_child(b)
		_buttons.append(b)
	var sizes := HFlowContainer.new()
	box.add_child(sizes)
	for n in COUNTS:
		var b := Look.button(str(n), func() -> void: _choose(mode, n))
		b.set_meta("many", n)
		sizes.add_child(b)
		_buttons.append(b)
	var ends := HFlowContainer.new()
	box.add_child(ends)
	ends.add_child(Look.button("Measure all (45 seconds)", func() -> void:
		if _step < 0:
			measure_all(), true))
	_copy = Look.button("Copy result", func() -> void: DisplayServer.clipboard_set("\n".join(_results)))
	_copy.visible = false
	ends.add_child(_copy)
	ends.add_child(Look.button("Close", func() -> void: play.end_fighter_test()))
	_report.columns = 4
	_report.add_theme_constant_override("h_separation", 18)
	box.add_child(_report)

func _choose(kind: int, n: int) -> void:
	if _step < 0:
		show_as(kind, n)
