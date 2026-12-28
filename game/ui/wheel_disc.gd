class_name WheelDisc
extends Control
## Anansi's web as a wheel: eight jewel-coloured sections between golden threads. turn() plays the spin.

signal stopped

const COLOURS := {"gold": Color("b9831f"), "food": Color("4f7d2c"), "tavern": Color("2f5b86"), "tree": Color("23694a"), "repair": Color("a4552a"), "quests": Color("6c3f9e"),
	"potions": Color("1f7470"), "godspeed": Color("8e2f5c"), "masonry": Color("7a4a35"), "satos": Color("b0632a"), "beer": Color("96690f"), "sanctuary": Color("7c2433"), "mine": Color("39495e")}

var prizes: Array[Dictionary] = []
var won := -1
var rot := 0.0
var spinning := false

func turn(to: int) -> void:
	spinning = true
	won = -1
	var slice := TAU / prizes.size()
	var target := -to * slice + randf_range(-0.3, 0.3) * slice
	var end := rot + fposmod(target - rot, TAU) + TAU * 5.0
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		rot = v
		queue_redraw(), rot, end, 3.3).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		rot = fposmod(end, TAU)
		won = to
		spinning = false
		queue_redraw()
		stopped.emit())

func _draw() -> void:
	if prizes.is_empty():
		return
	var r := minf(size.x, size.y - 40.0) * 0.5 - 10.0 # room for the spider on top
	var c := Vector2(size.x * 0.5, size.y - r - 10.0)
	var n := prizes.size()
	var slice := TAU / n
	draw_circle(c, r + 8.0, Look.NIGHT)
	for i in n:
		var a := rot + i * slice - PI * 0.5 - slice * 0.5
		var col: Color = COLOURS[prizes[i].id]
		if won >= 0:
			col = col.lightened(0.28) if i == won else col.darkened(0.55)
		var pts := PackedVector2Array([c])
		var tints := PackedColorArray([col.darkened(0.6)])
		for k in 13:
			pts.append(c + Vector2.from_angle(a + slice * k / 12.0) * r)
			tints.append(col)
		draw_polygon(pts, tints)
	for ring: float in [0.38, 0.58, 0.79, 0.985]: # sagging threads
		var web := PackedVector2Array()
		for i in n:
			var a := rot + i * slice - PI * 0.5 - slice * 0.5
			var p := c + Vector2.from_angle(a) * r * ring
			var q := c + Vector2.from_angle(a + slice) * r * ring
			var m := c + Vector2.from_angle(a + slice * 0.5) * r * ring * 0.80
			for k in 8:
				web.append(p.bezier_interpolate(p.lerp(m, 0.66), q.lerp(m, 0.66), q, k / 8.0))
		web.append(web[0])
		draw_polyline(web, Color(1.0, 0.91, 0.67, 0.5 if ring > 0.9 else 0.22), 1.2, true)
	for i in n:
		var a := rot + i * slice - PI * 0.5 - slice * 0.5
		draw_line(c, c + Vector2.from_angle(a) * r, Look.THREAD, 2.0, true)
	var font := get_theme_default_font()
	for i in n:
		draw_set_transform(c, rot + i * slice)
		var side := r * 0.29
		draw_texture_rect(load("res://assets/ui/prize_%s.svg" % prizes[i].id), Rect2(-side * 0.5, -r * 0.78 - side * 0.5, side, side), false)
		var text := "3%" if prizes[i].id == "mine" else Look.num(prizes[i].amount) if prizes[i].amount > 0 else ""
		if text != "":
			draw_string(font, Vector2(-40, -r * 0.46), text, HORIZONTAL_ALIGNMENT_CENTER, 80, 15, Color("fff4d6"))
	draw_set_transform(Vector2.ZERO)
	draw_arc(c, r + 1.0, 0, TAU, 64, Look.THREAD, 2.5, true)
	for i in n * 2:
		var p := c + Vector2.from_angle(rot + i * slice * 0.5 - PI * 0.5 - slice * 0.5) * (r + 2.0)
		draw_circle(p, 4.5 if i % 2 == 0 else 2.6, Color("ffe9a8") if i % 2 == 0 else Color("bfe9ff"))
	draw_circle(c, r * 0.24, Look.NIGHT)
	draw_circle(c, r * 0.21, Look.THREAD)
	# the pointer
	var tip := c + Vector2(0, -r + 6.0)
	draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-10, -22), tip + Vector2(10, -22)]), Color("fff0c0"))
	draw_circle(tip + Vector2(0, -24), 9.0, Color("2a1c10"))
	draw_arc(tip + Vector2(0, -24), 9.0, 0, TAU, 20, Look.SPUN, 1.6, true)
	for k in 6:
		var dir := Vector2.from_angle(lerpf(-2.9, -0.24, k / 5.0))
		draw_polyline(PackedVector2Array([tip + Vector2(0, -24) + dir * 8.0, tip + Vector2(0, -24) + dir * 19.0, tip + Vector2(0, -24) + dir * 19.0 + Vector2(signf(dir.x) * 4.0, 10)]), Look.SPUN, 1.6, true)
