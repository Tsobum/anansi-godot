class_name Compass
extends Control
## Which way is North on the screen right now, where the roads lead, and in red where the next raid comes from.
## Tap it to turn the view so that North is up.

signal tapped

var yaw := 0.0
var lanes: Array[String] = []
var danger := "" ## the raid's road, once known

func _ready() -> void:
	custom_minimum_size = Vector2(84, 84)
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = "Compass. Tap: North up"

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		tapped.emit()

func show_state(yaw_: float, lanes_: Array[String], danger_: String) -> void:
	if absf(wrapf(yaw_ - yaw, -PI, PI)) < 0.002 and danger_ == danger and lanes_ == lanes:
		return
	yaw = yaw_
	lanes = lanes_.duplicate()
	danger = danger_
	queue_redraw()

## The direction on screen of a direction on the map (0, -1 = North).
static func on_screen(map_dir: Vector2, yaw_: float) -> Vector2:
	return map_dir.rotated(yaw_)

func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 1.0
	draw_circle(c, r, Color(Look.BARK, 0.94))
	draw_arc(c, r, 0, TAU, 48, Look.THREAD, 1.5, true)
	draw_arc(c, r * 0.60, 0, TAU, 40, Color(Look.THREAD, 0.35), 1.0, true)
	for name_ in lanes: # the roads
		var d := on_screen(Raid.DIRS[name_].normalized(), yaw)
		var bad := name_ == danger
		draw_line(c + d * r * 0.18, c + d * r * 0.58, Color("ff6a52") if bad else Color(Look.SOFT, 0.8), 5.0 if bad else 3.0, true)
		if bad:
			var tip := c + d * r * 0.62
			draw_colored_polygon(PackedVector2Array([tip, tip - d * 13.0 + d.orthogonal() * 8.0, tip - d * 13.0 - d.orthogonal() * 8.0]), Color("ff6a52"))
	var font := preload("res://assets/fonts/sans700.woff2")
	for q: Array in [["N", Vector2(0, -1)], ["E", Vector2(1, 0)], ["S", Vector2(0, 1)], ["W", Vector2(-1, 0)]]:
		var at := c + on_screen(q[1], yaw) * r * 0.79
		var north: bool = q[0] == "N"
		var big := 21 if north else 16
		if north:
			draw_circle(at, 11.5, Look.THREAD)
		draw_string(font, at + Vector2(-20, big * 0.34), q[0], HORIZONTAL_ALIGNMENT_CENTER, 40, big, Look.NIGHT if north else Look.TEXT)
