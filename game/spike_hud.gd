class_name SpikeHud
extends CanvasLayer

signal pressed(id: String)

const BUTTONS: Array[Array] = [
	["game", "Back to the game"],
	["rule", "Maze / open town"], ["squads", "300 / 480 units"], ["time", "Time of day"],
	["realm", "Realm"], ["town", "Town"], ["follow", "Next hero"]]

var _stats := Label.new()
var _panel := PanelContainer.new()
var _report := Label.new()
var _last := ""

func _ready() -> void:
	get_window().size_changed.connect(_fit)
	_fit()
	var box := VBoxContainer.new()
	box.position = Vector2(12, 10)
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	_stats.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_stats.add_theme_constant_override("outline_size", 6)
	box.add_child(_stats)
	# everything at the top: a window taller than the screen hides its bottom edge
	var start := _button("bench", "RUN SPEED TEST  (or press T)")
	start.custom_minimum_size = Vector2(330, 56)
	start.add_theme_font_size_override("font_size", 20)
	start.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	start.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(start)
	var bar := HFlowContainer.new()
	bar.custom_minimum_size = Vector2(600, 0)
	box.add_child(bar)
	for b in BUTTONS:
		bar.add_child(_button(b[0], b[1]))
	_panel.visible = false
	var col := VBoxContainer.new()
	_panel.add_child(col)
	col.add_child(_report)
	var row := HBoxContainer.new()
	col.add_child(row)
	var copy := Button.new()
	copy.text = "Copy result"
	copy.pressed.connect(func() -> void: DisplayServer.clipboard_set(_last))
	row.add_child(copy)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(func() -> void: _panel.visible = false)
	row.add_child(close)
	box.add_child(_panel)

## Phones held upright: bigger controls.
func _fit() -> void:
	var w := get_window()
	var f := 2.0 if w.size.y > w.size.x else 1.0
	if w.content_scale_factor != f:
		w.content_scale_factor = f

func _button(id: String, text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0, 40)
	btn.pressed.connect(func() -> void: pressed.emit(id))
	return btn

func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_T:
		pressed.emit("bench")

func show_stats(g: Node3D) -> void:
	if Engine.get_process_frames() % 15 != 0:
		return
	_stats.text = "%d fps   rules %.1f ms   view %.1f ms   %d draw calls   %s" % [
		Engine.get_frames_per_second(), g.sim_ms, g.draw_ms,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), "ENRAGED" if g.battle.enraged else ""]

func message(t: String) -> void:
	_panel.visible = true
	_report.text = t

func report(t: String) -> void:
	_last = t
	message(t)
