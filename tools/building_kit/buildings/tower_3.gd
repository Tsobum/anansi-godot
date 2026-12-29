extends TowerParts
## Large Tower: a square brick keep with stone corners, a guarded roof and the town's banner.

const B := 2.7 ## half the body
const C := 3.2 ## half the battlement
const BAND1 := 4.2
const BAND2 := 8.0
const NECK := 11.0
const DECK := 12.3
const PARAPET := 13.2
const TOP := 14.2
const TRIM := Color("bdb097")
const BRICK := Color(0.93, 0.88, 0.86)


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	var w := walls(B)
	for i in 4:
		var f := w[i]
		var l: float = f.len
		poly("", "brick", [P(f, 0, DEEP, 0), P(f, l, DEEP, 0), P(f, l, NECK, 0), P(f, 0, NECK, 0)], f.n, BRICK)
		# Corner stones
		quad("quoins", Rect2(0, 0, 1, 2.0), [P(f, 0, 3.6, 0.04), P(f, 0.6, 3.6, 0.04), P(f, 0.6, NECK, 0.04), P(f, 0, NECK, 0.04)], f.n, Color(0.86, 0.84, 0.8))
		quad("quoins", Rect2(0, 0.125, 1, 2.0), [P(f, l, 3.6, 0.04), P(f, l - 0.6, 3.6, 0.04), P(f, l - 0.6, NECK, 0.04), P(f, l, NECK, 0.04)], f.n, Color(0.86, 0.84, 0.8))
		# The wall leans out under the battlement
		var o := walls(C)[i]
		pic(CORBELS, [P(f, 0, NECK - 0.1, 0.02), P(f, l, NECK - 0.1, 0.02), P(o, C * 2, DECK, 0), P(o, 0, DECK, 0)], f.n, false, "solid")
		# Feet of the corners
		for u in [0.42, l - 0.42]:
			buttress(f, u, 0.42, BAND1, 0.98, 0.35)
		if i == 2 or i == 3 or not fine:
			on_wall(SLIT, f, l / 2 - 0.5, l / 2 + 0.5, 5.3, 6.9)
		if i == 2:     # postern gate at the back, a crest on the side
			arch_door(f, l / 2, 1.0, 0.0, 2.9, 0.1, 0.1)
		elif i == 3:
			on_wall(SHIELD, f, l / 2 - 0.6, l / 2 + 0.6, 1.5, 3.1)
		for u in [1.55, l - 1.55]:
			decal("decals", WINDOW, f, u - 0.55, u + 0.55, 8.6, 10.4, 0.06, Color(0.86, 0.84, 0.8))
	for y in [BAND1, BAND2]:
		_band(y)
	# Front: gate, crest and torch. Right: stores.
	arch_door(w[0], B, 1.3, 0.0, 3.6, 0.1, 0.35)
	on_wall(SHIELD, w[0], B - 0.55, B + 0.55, 4.7, 6.1, 0.1)
	on_wall(SLIT, w[1], B - 0.45, B + 0.45, 1.6, 3.1)
	# Watch boxes on the front and right walls
	for i in 2:
		_watch_box(w[i], B, 6.3 if i == 0 else 5.6)
	_battlement(fine)
	_flag(fine)
	_hut(fine)
	if not fine:
		return
	torch(w[0], 0.95, 2.9, 0.1)
	for f in walls(C):
		for u in [1.6, C * 2 - 1.6]:
			on_wall(SHIELD, f, u - 0.5, u + 0.5, DECK - 0.35, DECK + 0.95, 0.06)
	barrel(Vector3(3.42, -0.4, 0.75), 0.48, 1.6)
	barrel(Vector3(-1.6, DECK, -2.35), 0.42, 1.0)
	# Chest
	block("wood", 2.85, 3.75, -0.5, 0.7, -1.25, 0.05, Color(1.1, 1.05, 1.0), LOG)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(3.3 + 0.45 * s, 0.7, -1.3), Vector3(3.3 + 0.45 * s, 0.7, 0.1), Vector3(3.3, 1.05, 0.1), Vector3(3.3, 1.05, -1.3)], Vector3(s, 1, 0), LOG.lightened(0.1))
	poly("", "plain", [Vector3(2.85, 0.7, 0.05), Vector3(3.75, 0.7, 0.05), Vector3(3.3, 1.05, 0.05)], Vector3(0, 0, 1), LOG)
	# Pikes in a rack along the left parapet
	pole(Vector3(-2.55, DECK + 0.9, -1.3), Vector3(-2.55, DECK + 0.9, 1.7), 0.1, 0.1, 3, LOG_D)
	for i in 4:
		var foot := Vector3(-2.1, DECK, -1.0 + i * 0.8)
		var head := Vector3(-2.75, DECK + 3.0, -1.0 + i * 0.8)
		pole(foot, head, 0.06, 0.06, 3, LOG)
		pole(head, head + Vector3(-0.08, 0.75, 0), 0.17, 0.0, 3, Color("c9d0d6"))


func _band(y: float) -> void:
	for f in walls(B + 0.14):
		poly("", "plain", [P(f, 0, y, 0), P(f, f.len, y, 0), P(f, f.len, y + 0.35, 0), P(f, 0, y + 0.35, 0)], f.n, TRIM)
		poly("", "plain", [P(f, 0, y + 0.35, 0), P(f, f.len, y + 0.35, 0), P(f, f.len - 0.14, y + 0.45, -0.14), P(f, 0.14, y + 0.45, -0.14)], Vector3.UP, TRIM.lightened(0.15))


func _watch_box(f: Dictionary, u: float, y: float) -> void:
	var h := 0.8
	var d := 0.75
	poly("", "brick", [P(f, u - h, y, d), P(f, u + h, y, d), P(f, u + h, y + 1.5, d), P(f, u - h, y + 1.5, d)], f.n, BRICK)
	for s in [-1.0, 1.0]:
		poly("", "brick", [P(f, u + h * s, y, 0), P(f, u + h * s, y, d), P(f, u + h * s, y + 1.5, d), P(f, u + h * s, y + 2.2, 0)], f.u * s, BRICK)
		if lod == 0:
			on_wall(SLIT, f, u + 0.38 * s - 0.24, u + 0.38 * s + 0.24, y + 0.4, y + 1.25, d + 0.04)
	poly("", "tiles", [P(f, u - h - 0.15, y + 1.35, d + 0.2), P(f, u + h + 0.15, y + 1.35, d + 0.2), P(f, u + h + 0.15, y + 2.35, 0), P(f, u - h - 0.15, y + 2.35, 0)], f.n + Vector3.UP, Color.WHITE, [Vector2(0, 0.5), Vector2(0.62, 0.5), Vector2(0.62, 0), Vector2(0, 0)])
	if lod == 0:
		poly("", "plain", [P(f, u - h, y, d), P(f, u + h, y, d), P(f, u + h * 0.5, y - 0.7, 0), P(f, u - h * 0.5, y - 0.7, 0)], f.n + Vector3.DOWN * 0.3, TRIM.darkened(0.15))


func _battlement(fine: bool) -> void:
	var t := 0.5
	poly("", "paving", [Vector3(-C, DECK, C), Vector3(C, DECK, C), Vector3(C, DECK, -C), Vector3(-C, DECK, -C)], Vector3.UP, Color(0.92, 0.9, 0.86))
	for f in walls(C):
		var l: float = f.len
		poly("", "brick", [P(f, 0, DECK, 0), P(f, l, DECK, 0), P(f, l, PARAPET, 0), P(f, 0, PARAPET, 0)], f.n, BRICK)
		poly("", "brick", [P(f, t, DECK, -t), P(f, l - t, DECK, -t), P(f, l - t, PARAPET, -t), P(f, t, PARAPET, -t)], -f.n, BRICK.darkened(0.1))
		poly("", "plain", [P(f, 0, PARAPET, 0), P(f, l, PARAPET, 0), P(f, l - t, PARAPET, -t), P(f, t, PARAPET, -t)], Vector3.UP, TRIM)
		for u: float in ([l * 0.36, l * 0.64] if fine else [l * 0.5]):
			var p := P(f, u, 0, -t / 2)
			var e: Vector3 = (f.u * 0.5 + f.n * t / 2).abs()
			_merlon(p, e.x, e.z, TOP - 0.15)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_merlon(Vector3(x * (C - 0.45), 0, z * (C - 0.45)), 0.45, 0.45, TOP + 0.2)
			if fine:
				var at := Vector3(x * (C - 0.45), TOP + 0.2, z * (C - 0.45))
				pole(at, at + Vector3(0, 0.6, 0), 0.12, 0.34, 4, IRON.darkened(0.35))
				flame(at + Vector3(0, 0.6, 0), 0.26)


func _merlon(p: Vector3, hx: float, hz: float, top: float) -> void:
	block("brick", p.x - hx, p.x + hx, PARAPET, top, p.z - hz, p.z + hz, BRICK, TRIM.lightened(0.12))


func _flag(fine: bool) -> void:
	var at := Vector3(-1.9, DECK, -1.9)
	pole(at, at + Vector3(0, 6.4, 0), 0.16, 0.11, 4 if fine else 3, LOG)
	pole(at + Vector3(0, 6.4, 0), at + Vector3(0, 7.2, 0), 0.24, 0.0, 4 if fine else 3, Color("c9d0d6"))
	# Three strips, so the cloth waves
	var n := 3 if fine else 1
	var bend := [0.0, 0.3, -0.15, 0.25]
	for i in n:
		var a := float(i) / n
		var b := float(i + 1) / n
		var p := at + Vector3(0.1 + a * 5.2, 4.2, bend[i])
		var q := at + Vector3(0.1 + b * 5.2, 4.2, bend[i + 1] if fine else 0.0)
		pic(part_of(BANNER, a, b), [p, q, q + Vector3.UP * 2.0, p + Vector3.UP * 2.0], Vector3(0, 0, 1), true)


func _hut(fine: bool) -> void:
	var x0 := 0.7
	var x1 := 2.5
	var z0 := -2.5
	var z1 := -0.7
	var y := DECK + 1.7
	block("stone", x0, x1, DECK, y, z0, z1, Color("e6dfd0"), TRIM)
	var m := (z0 + z1) / 2
	for s: float in [-1.0, 1.0]:
		poly("", "tiles", [Vector3(x0 - 0.2, y - 0.15, m + 1.15 * s), Vector3(x1 + 0.2, y - 0.15, m + 1.15 * s), Vector3(x1 + 0.2, y + 1.0, m), Vector3(x0 - 0.2, y + 1.0, m)], Vector3(0, 1, s), Color.WHITE, [Vector2(0, 0.5), Vector2(0.7, 0.5), Vector2(0.7, 0), Vector2(0, 0)])
	for x in [x0, x1]:
		poly("", "plain", [Vector3(x, y, z0), Vector3(x, y, z1), Vector3(x, y + 0.9, m)], Vector3(x - 1.6, 0, 0), LOG_D)
	if fine:
		decal("decals", WINDOW, frame(Vector2(x0, z1), Vector2(x1, z1), Vector2(1.6, m)), 0.4, 1.4, 0.0 + DECK, DECK + 1.6, 0.04, Color(0.86, 0.84, 0.8))


func _far() -> void:
	var red := Color("a65a43")
	block("plain", -B, B, 3.4, NECK, -B, B, red, red)
	hexa("", "plain", [Vector3(-3.7, DEEP, 3.7), Vector3(3.7, DEEP, 3.7), Vector3(3.7, DEEP, -3.7), Vector3(-3.7, DEEP, -3.7), Vector3(-B, 4.4, B), Vector3(B, 4.4, B), Vector3(B, 4.4, -B), Vector3(-B, 4.4, -B)], Color("a08a76"), [0, 1])
	block("plain", -C, C, NECK, PARAPET, -C, C, Color("a87c64"), ROCK)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_box_far(Vector3(x * (C - 0.6), 0, z * (C - 0.6)), red)
	pole(Vector3(-1.9, DECK, -1.9), Vector3(-1.9, 19.0, -1.9), 0.2, 0.15, 3, LOG)
	poly("", "plain", [Vector3(-1.8, 18.6, -1.9), Vector3(-1.8, 16.5, -1.9), Vector3(3.2, 17.4, -1.9)], Vector3(0, 0, 1), Color("bc3a2c"))
	poly("", "plain", [Vector3(-1.8, 18.6, -1.9), Vector3(-1.8, 16.5, -1.9), Vector3(3.2, 17.4, -1.9)], Vector3(0, 0, -1), Color("a03226"))


func _box_far(p: Vector3, red: Color) -> void:
	block("plain", p.x - 0.6, p.x + 0.6, PARAPET, TOP, p.z - 0.6, p.z + 0.6, red, TRIM)
