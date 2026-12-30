class_name RaidTest
extends CanvasLayer
## Test: a real raid of fighters, mages and druids with stand-in figures (fighters.gd). Every few seconds the heroes change between sprites and 3D figures, and the
## speed of both is measured. The rules, the raiders and the town are the game's own.

const TURN := 5.0
const SETTLE := 0.8
const ROUNDS := 6
const WARM_UP := 7.0 ## before the first turn: the town is still loading

var play: Node3D
var hold := false ## for screenshots: stays as it is

var _was: bool
var _line := Look.label("", 18, Look.SPUN, true)
var _table := GridContainer.new()
var _box := VBoxContainer.new()
var _time := -WARM_UP
var _round := 0
var _last := Time.get_ticks_usec()
var _frames: Array[PackedFloat32Array] = [PackedFloat32Array(), PackedFloat32Array()] ## sprites, 3D
var _result := ""

func _init(p: Node3D) -> void:
	play = p
	_was = false

func _ready() -> void:
	var frame := PanelContainer.new()
	frame.theme = Look.theme()
	frame.add_theme_stylebox_override("panel", Look.box(Color(Look.NIGHT, 0.86), Look.THREAD, 6, 10, 8))
	frame.set_anchors_preset(Control.PRESET_BOTTOM_LEFT) # over the buttons; the fight stays in sight
	frame.grow_vertical = Control.GROW_DIRECTION_BEGIN
	frame.offset_left = 8
	frame.offset_bottom = -165
	frame.offset_top = -165
	frame.custom_minimum_size.x = minf(360.0, get_viewport().get_visible_rect().size.x - 80.0)
	add_child(frame)
	frame.add_child(_box)
	_box.add_child(_line)
	_table.columns = 3
	_table.add_theme_constant_override("h_separation", 18)
	_box.add_child(_table)
	_box.add_child(Look.button("Close", func() -> void: play.end_fighter_test()))
	play.paused = false
	play.speed = 1.0
	Fighters.on = false
	play.rig.zoom_to(18.0)
	_look()

## Where the heroes fight.
func _look() -> void:
	var mid := Vector2.ZERO
	var n := 0
	for h: Hero in play.campaign.heroes:
		if h.status == Hero.Status.ACTIVE:
			mid += play.crowd.where(h)
			n += 1
	if n > 0:
		mid /= n
		play.rig.go_to(Vector3(mid.x, play.view.ground(mid), mid.y))

func close() -> void:
	Fighters.on = _was
	queue_free()

func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var ms := (now - _last) / 1000.0
	_last = now
	var c: Campaign = play.campaign
	if not c.in_raid() and not c.over:
		c.start_raid()
	if hold or _round >= ROUNDS:
		_line.text = _result if _result != "" else "Heroes: %s" % ("3D" if Fighters.on else "sprites")
		return
	_time += ms / 1000.0
	if _time > SETTLE:
		_frames[int(Fighters.on)].append(ms)
	_line.text = "Raid %d of %d, hands off. Heroes: %s" % [_round + 1, ROUNDS, "3D" if Fighters.on else "sprites"]
	if _time > TURN + SETTLE:
		_time = 0.0
		_round += 1
		Fighters.on = not Fighters.on
		_look()
		if _round >= ROUNDS:
			_show_result()

func _show_result() -> void:
	Fighters.on = true
	var c: Campaign = play.campaign
	_result = "%d raiders. Now in 3D." % c.field.raiders.size()
	var lines: Array[String] = ["Raid test, %s, %s, %dx%d" % [RenderingServer.get_video_adapter_name(), OS.get_name(), DisplayServer.window_get_size().x, DisplayServer.window_get_size().y]]
	var words: Array[String] = ["Heroes", "fps", "slowest"]
	for k in 2:
		var f := _frames[k].duplicate()
		f.sort()
		var total := 0.0
		for t in f:
			total += t
		words.append_array(["3D" if k else "Sprites", "%.1f" % (1000.0 * f.size() / maxf(total, 0.001)), "%.1f" % (1000.0 / maxf(f[int((f.size() - 1) * 0.95)] if not f.is_empty() else 1.0, 0.001))])
		lines.append("%s: %s fps, slowest %s" % [words[-3], words[-2], words[-1]])
	for i in words.size():
		_table.add_child(Look.label(words[i], 16, Look.SPUN if i < 3 else Look.TEXT))
	print("\n".join(lines))
	var copy := Look.button("Copy result", func() -> void: DisplayServer.clipboard_set("\n".join(lines)), true)
	_box.add_child(copy)
	_box.move_child(copy, 2)
