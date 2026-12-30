extends ScribeParts
## Scribery: a great hall with a columned porch and a loggia, the watchtower grown taller, a corner turret and a wing behind.

const T := [-10.2, -4.2, -2.8, 3.2]     # the tower
const EAVE := 9.0
const RIDGE := 13.6


func layout() -> void:
	begin_scribes()
	_tower()
	_body()
	_portico()
	_corner_tower()
	_wing()
	shrink(Vector2(-0.3, -0.6), 0.345)


func _tower() -> void:
	var top := 18.0
	var f := watchtower(T[0], T[1], T[2], T[3], top, 7.2)
	for i in 4:
		on_k(TWIN_LIT, f[i], 3.0, 3.0, 13.2, 16.6)
		if i > 1:
			on_m(ARROW_WINDOW, f[i], 3.0, 0.95, 8.0, 10.0)
			on_m(ARROW_WINDOW, f[i], 3.0, 0.95, 2.6, 4.6)
	# Round turret at the back corner, on a stone foot
	var c := Vector2(T[1] + 0.3, T[2] - 0.5)
	var n := sides(8, 6, 4)
	hoop(c, 0.5, 14.6, 1.25, 16.2, n, Rect2(), 1, true, TRIM_.darkened(0.1))
	hoop(c, 1.25, 16.2, 1.25, 21.6, n, Rect2(), 1, true, plain_colour(KS).lightened(0.06))
	if lod == 0:
		hoop(c, 1.4, 16.2, 1.4, 16.6, n, Rect2(), 1, true, TRIM_)
		hoop(c, 1.4, 16.6, 1.25, 16.7, n, Rect2(), 1, true, TRIM_.lightened(0.15))
	if lod < 2:
		on_cone(ARROW_WINDOW, c, Vector2(1.25, 1.25), n, 0.0 if n == 6 else 22.5, 0.75, 18.6, 20.4, "barracks")
		on_cone(ARROW_WINDOW, c, Vector2(1.25, 1.25), n, 240.0 if n == 6 else 247.5, 0.75, 18.6, 20.4, "barracks")
	round_roof(c, [[1.7, 21.4], [0.0, 26.6]], n, SMALL_TILES, "granarysolid", Color(1.0, 0.94, 0.9), 0.0)
	lead_point(Vector3(c.x, 26.3, c.y), 2.6)
	# Bay window on the front
	if lod < 2:
		var b_ := room(-9.6, -6.6, 3.2, 4.5)
		on_wall(BAY_WINDOW, b_[0], 0, 3.0, 8.4, 11.2, 0.0, "scribesolid")
		for i: int in [1, 3]:
			on_wall(part_of(BAY_WINDOW, 0.0, 0.36), b_[i], 0, 1.3, 8.4, 11.2, 0.0, "scribesolid")
		poly("", "plain", [Vector3(-9.6, 8.4, 4.5), Vector3(-6.6, 8.4, 4.5), Vector3(-7.0, 7.3, 3.2), Vector3(-9.2, 7.3, 3.2)], Vector3(0, -1, 1), OAK_B.darkened(0.1))
		tiled_lean(Vector3(-9.9, 11.0, 4.9), Vector3(-6.3, 11.0, 4.9), Vector3(-6.3, 12.5, 3.2), Vector3(-9.9, 12.5, 3.2))


func _body() -> void:
	var f := room(-7.4, 8.6, -5.0, 3.2)
	for i in 4:
		mason(f[i], 0, EAVE, KS)
		cornice(f[i], EAVE - 0.9, 1.4)
	for i: int in [1, 2]:
		stones(f[i], 0, EAVE - 1.0)
	for i: int in [1, 3]:
		gable_wall(f[i], EAVE + 0.1, RIDGE, KS)
	tiled(-7.4, 8.6, -4.4, 2.6, EAVE + 0.4, RIDGE, true, [], 0.0)
	if lod == 2:
		return
	# Raised rims on both gables
	for x: float in [-7.4, 8.6]:
		for s: float in [-1.0, 1.0]:
			coping(Vector3(x, EAVE + 0.55, -0.9 + 4.1 * s), Vector3(x, RIDGE + 0.1, -0.9), Vector3(signf(x), 0, 0), 0.7)
	# Front: a loggia over two great lights
	on_k(LOGGIA, f[0], 12.6, 5.2, 4.7, 8.0, 0.08, true)
	for u: float in [11.3, 13.9]:
		on_k(GREAT_LIGHT, f[0], u, 2.1, 0.9, 4.2)
	# Right end
	for u: float in [3.4, 6.0]:
		on_k(GREAT_LIGHT, f[1], u, 2.1, 0.9, 4.2)
		on_k(TWIN_DARK, f[1], u, 1.9, 5.2, 7.5)
	on_m(ARROW_WINDOW, f[1], 4.1, 1.0, 10.3, 12.0)
	# Back door between the tower and the wing
	on_k(TRIPLE, f[2], 12.4, 4.4, 4.7, 7.9, 0.08, true)
	on_m(STRAP_DOOR, f[2], 12.4, 2.6, 0.0, 4.2, 0.08)
	prop_(f[2], 10.4, 5.0, 0.9, 1.0, TRIM_)
	prop_(f[2], 14.4, 5.0, 0.9, 1.0, TRIM_)
	if lod == 0:
		poly("", "plain", [P(f[0], 9.9, 4.45, 0.14), P(f[0], 15.3, 4.45, 0.14), P(f[0], 15.3, 4.75, 0.14), P(f[0], 9.9, 4.75, 0.14)], f[0].n, TRIM_.lightened(0.1))
		lamp(P(f[2], 10.4, 4.9, 0.5))
	on_land(3, func() -> void:
		stone_bench(3.4, 6.2, 3.9, 4.8))
	on_land(2, func() -> void:
		if lod < 2:
			barrel(Vector3(9.4, -0.2, -1.4), 0.6, 1.9)
		if lod == 0:
			crate(9.5, 0.2, -0.1, 0.6))


func _portico() -> void:
	var x0 := -4.0
	var x1 := 2.0
	var z := 8.4
	var y := 1.3
	# Floor and steps on three sides
	block("plain", x0 - 0.4, x1 + 0.4, ROOT, y, 3.2, z + 0.5, TRIM_.darkened(0.06), TRIM_.lightened(0.14), "plain")
	if lod < 2:
		var k := 2 if lod == 0 else 1
		for i in k:
			var o := 0.4 + 0.5 * (4.0 / k) * (i + 1)
			var h := y * (1.0 - float(i + 1) / (k + 0.6))
			var c := TRIM_.darkened(0.02 + 0.05 * (i % 2))
			block("plain", x0 - minf(o, 1.4) if i == k - 1 else x0 - 0.4 - 0.25 * (i + 1), x1 + o, ROOT if i == k - 1 else 0.0, h, 3.2, z + 0.1 + o, c, TRIM_.lightened(0.12))
	var top := 8.1
	for x: float in [x0 + 0.4, lerpf(x0 + 0.4, x1 - 0.4, 0.333), lerpf(x0 + 0.4, x1 - 0.4, 0.667), x1 - 0.4]:
		tall_column(x, z - 0.4, y, top)
	if lod < 2:
		tall_column(x1 - 0.4, 5.4, y, top)
		tall_column(x0 + 0.4, 5.4, y, top)
	var f := room(x0 - 0.1, x1 + 0.1, 3.2, z + 0.1)
	for i: int in [0, 1, 3]:
		if lod < 2:
			cornice(f[i], top, 1.5, 0.25, 0.25 if i != 1 else 0.25, 0.25)
		else:
			poly("", "plain", [P(f[i], 0, top, 0), P(f[i], f[i].len, top, 0), P(f[i], f[i].len, top + 1.5, 0), P(f[i], 0, top + 1.5, 0)], f[i].n, TRIM_)
	poly("", "plain", [Vector3(x0, top, z), Vector3(x1, top, z), Vector3(x1, top, 3.2), Vector3(x0, top, 3.2)], Vector3.DOWN, TRIM_.darkened(0.3))
	var ridge := 12.6
	var e := top + 1.5
	if lod < 2:
		gable(FRONT_GABLE, "scribesolid", f[0], e, ridge, 0.2)
		for s: float in [-1.0, 1.0]:
			coping(Vector3(-1.0 + 3.35 * s, e + 0.15, z + 0.1), Vector3(-1.0, ridge + 0.15, z + 0.1), Vector3(0, 0, 1), 0.6)
	else:
		poly("", "plain", [P(f[0], 0, e, 0), P(f[0], f[0].len, e, 0), P(f[0], f[0].len / 2, ridge, 0)], f[0].n, TRIM_.lightened(0.05))
	tiled(x0 + 0.1, x1 - 0.1, 0.4, z, e, ridge, false, [], 0.0)
	if lod == 2:
		return
	# Three doors in the shade, with lanterns before them
	var w := frame(Vector2(x0, 3.2), Vector2(x1, 3.2), Vector2(0, 0))
	for u: float in [1.2, 3.0, 4.8]:
		on_m(STRAP_DOOR, w, u, 1.7, y, y + 3.2, 0.1)
	on_k(ROUND_LIGHT, w, 3.0, 1.7, 5.4, 7.1, 0.1)
	if lod == 0:
		for x: float in [-2.7, -1.0, 0.7]:
			pole(Vector3(x, 6.6, 7.7), Vector3(x, top, 7.7), 0.05, 0.05, 3, IRON)
			lamp(Vector3(x, 5.9, 7.7))


func _corner_tower() -> void:
	var f := room(7.2, 10.2, 1.2, 4.2)
	for i in 4:
		mason(f[i], 0, 9.0, KS)
		stones(f[i], 0, 9.0, true, true, 0.75)
	if lod < 2:
		for i: int in [0, 1]:
			on_m(ARROW_WINDOW, f[i], 1.5, 0.75, 1.6, 3.4, 0.08)
			on_m(ARROW_WINDOW, f[i], 1.5, 0.75, 5.4, 7.2, 0.08)
		for i in 4:
			if lod == 0:
				box("", "plain", f[i], -0.1, 3.1, 0, 1.5, 0, 0.2, TRIM_)
			cornice(f[i], 9.0, 0.9, 0.22, 0.22, 0.22)
	var g := room(7.4, 10.0, 1.4, 4.0)
	for i in 4:
		if lod == 2:
			poly("", "plain", [P(g[i], 0, 9, 0), P(g[i], g[i].len, 9, 0), P(g[i], g[i].len, 14.4, 0), P(g[i], 0, 14.4, 0)], g[i].n, TRIM_)
			continue
		on_wall(TURRET_SIDE, g[i], 0, g[i].len, 9.9, 13.0, 0.0, "scribesolid")
		on_wall(STONE_LATTICE, g[i], 0, g[i].len, 13.2, 14.5, 0.0, "scribesolid")
	if lod < 2:
		block("plain", 7.15, 10.25, 12.95, 13.25, 1.15, 4.25, TRIM_.lightened(0.05), TRIM_.lightened(0.18))
	tall_roof(6.8, 10.6, 0.8, 4.6, 14.4, 2.7, 2.2)


## Wing behind the hall: a tall gable with a chimney, and a lower room at its side.
func _wing() -> void:
	var f := room(0.2, 7.4, -10.4, -5.0)
	for i: int in [1, 2, 3]:
		mason(f[i], 0, 6.8, KS)
		stones(f[i], 0, 6.4)
	gable_wall(f[2], 6.8, 12.4, KS)
	tiled(0.2, 7.4, -10.4, -1.6, 6.8, 12.4, false, [-1.0])
	tall_stack(f[2], 0.9, 13.6, 1.5, 5.0)
	var g := room(7.4, 10.4, -9.9, -5.4)
	for i: int in [0, 1, 2]:
		mason(g[i], 0, 5.8, KS)
	stones(g[1], 0, 5.6)
	if lod < 2:
		for i: int in [0, 2]:
			poly("", "plain", [P(g[i], 0, 5.8, 0), P(g[i], g[i].len, 5.8, 0), P(g[i], 0.0 if i == 0 else g[i].len, 8.0, 0)], g[i].n, plain_colour(KS))
	tiled_lean(Vector3(10.9, 5.5, -5.1), Vector3(10.9, 5.5, -10.2), Vector3(6.9, 8.4, -10.2), Vector3(6.9, 8.4, -5.1))
	if lod == 2:
		return
	at_place(1.5, -7.6, 270, func() -> void: stone_dormer(2.0, 8.0, 9.5, 10.9, 1.8))
	on_k(TWIN_DARK, f[2], 3.7, 2.0, 7.6, 9.9)
	on_m(ARROW_WINDOW, f[2], 3.3, 1.0, 4.4, 6.2)
	on_m(ARROW_WINDOW, f[2], 5.7, 1.0, 4.4, 6.2)
	on_k(GREAT_LIGHT, f[2], 5.6, 2.0, 0.8, 3.8)
	on_m(SMALL_WINDOW, f[2], 3.2, 1.2, 1.3, 3.2)
	prop_(f[2], 4.3, 3.6, 0.8, 0.8, TRIM_)
	for u: float in [1.6, 4.2]:
		on_k(GREAT_LIGHT, f[3], u, 1.9, 0.8, 3.8)
		on_k(TWIN_DARK, f[3], u, 1.7, 4.4, 6.3)
	on_m(ARROW_WINDOW, g[1], 2.4, 1.0, 3.2, 5.0)
	on_m(SMALL_WINDOW, g[1], 2.4, 1.2, 0.8, 2.5)
	on_m(SMALL_WINDOW, g[2], 1.6, 1.2, 1.0, 2.8)
	on_land(1, func() -> void:
		barrel(Vector3(-0.6, -0.2, -7.2), 0.6, 1.9))
