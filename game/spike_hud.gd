class_name SpikeHud
extends CanvasLayer

signal pressed(id: String)

const BUTTONS: Array[Array] = [
	["rule", "Maze / open town"], ["squads", "300 / 480 units"], ["time", "Time of day"],
	["realm", "Realm"], ["town", "Town"], ["follow", "Next hero"], ["bench", "Run speed test"]]

var _stats := Label.new()
var _panel := PanelContainer.new()
var _report := Label.new()
var _last := ""

func _ready() -> void:
	var box := VBoxContainer.new()
	box.position = Vector2(12, 10)
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	_stats.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_stats.add_theme_constant_override("outline_size", 6)
	box.add_child(_stats)
	var bar := HFlowContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_KEEP_SIZE, 12)
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(bar)
	for b in BUTTONS:
		var btn := Button.new()
		btn.text = b[1]
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(0, 44)
		btn.pressed.connect(func() -> void: pressed.emit(b[0]))
		bar.add_child(btn)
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
