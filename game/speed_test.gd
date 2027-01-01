class_name SpeedTest
extends RefCounted
## Plays fixed views for a few seconds each and reports frames per second, so machines can be compared.

const SETTLE := 1.5
const MEASURE := 3.5
const TARGET_FPS := 60.0
const PASS_FPS := 57.0 ## a screen capped at 60 averages just under 60
const WARM_UP := 6.0 ## first view only: shaders compile and the app is still loading

var game: Node3D
var out: String
var quit_after: bool
var plan: Array[Dictionary] = []
var results: Array[Dictionary] = []

var _i := -1
var _t := 0.0
var _frames: PackedFloat32Array

func _init(g: Node3D, file: String, quit: bool) -> void:
	game = g
	out = file
	quit_after = quit
	for full: bool in [false, true]:
		for rule: EnemyPaths.Rule in [EnemyPaths.Rule.MAZE, EnemyPaths.Rule.BEELINE]:
			for view: String in ["realm", "town", "hero", "night"]:
				if not full or view == "town":
					for flat: bool in [true, false]: # old pictures, then 3D characters
						plan.append({"rule": rule, "full": full, "view": view, "flat": flat})
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_next()

func _next() -> void:
	_i += 1
	_t = 0.0
	_frames = PackedFloat32Array()
	if _i < plan.size():
		var p := plan[_i]
		game.set_scene(p.rule, p.full, p.flat)
		game.look(p.view)
		game.hud.message("Speed test %d of %d, hands off..." % [_i + 1, plan.size()])

## Returns true when the whole test is finished.
func frame(delta: float) -> bool:
	_t += delta
	var settle := WARM_UP if _i == 0 else SETTLE
	if _t < settle:
		return false
	_frames.append(delta * 1000.0)
	if _t < settle + MEASURE:
		return false
	var p := plan[_i]
	_frames.sort()
	var total := 0.0
	for f in _frames:
		total += f
	results.append({
		"scene": "%s%s, %s" % ["maze" if p.rule == EnemyPaths.Rule.MAZE else "open town", ", 480 units" if p.full else "", p.view + (", pictures" if p.flat else ", 3D")],
		"fps": snappedf(1000.0 * _frames.size() / total, 0.1),
		"fps_worst_1pct": snappedf(1000.0 / _frames[int(_frames.size() * 0.99)], 0.1),
		"sim_ms": snappedf(game.sim_ms, 0.01), "view_ms": snappedf(game.draw_ms, 0.01),
		"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"triangles": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
	})
	_next()
	if _i < plan.size():
		return false
	_finish()
	return true

func _finish() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	var size := game.get_viewport().get_visible_rect().size
	var report := {
		"version": ProjectSettings.get_setting("application/config/version"), "os": OS.get_name(),
		"gpu": RenderingServer.get_video_adapter_name(), "cpu": OS.get_processor_name(),
		"window": "%dx%d" % [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y], "ui": "%dx%d" % [size.x, size.y],
		"results": results}
	var f := FileAccess.open(out, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	var low := INF
	var text := "%s, %s, window %s\n" % [report.gpu, report.os, report.window]
	for r in results:
		low = minf(low, r.fps)
		text += "%-40s %6.1f fps (worst 1%%: %.1f)\n" % [r.scene, r.fps, r.fps_worst_1pct]
	text += "Slowest scene: %.0f fps, target %.0f: %s" % [low, TARGET_FPS, "PASS" if low >= PASS_FPS else "TOO SLOW"]
	print(JSON.stringify(report))
	game.hud.report(text)
	game.set_scene(EnemyPaths.Rule.MAZE, false, false)
	game.look("town")
	if quit_after:
		game.get_tree().quit()
