extends CasinoParts
## Gambling Hall: a stone hall with a wooden gallery all round its first floor, a swept green roof, and on top of it a terrace with a room of
## coloured glass.

const HX := 5.7
const HZ := 4.9
const GX := 6.9
const GZ := 6.1
const Y1 := 4.2
const Y2 := 7.5
const DECK := 12.3
const MID_ROOF: Array[Vector2] = [Vector2(2.75, 7.7), Vector2(2.0, 9.0), Vector2(0, 13.2)]
const BACK_ROOF: Array[Vector2] = [Vector2(1.35, 9.6), Vector2(0, 12.0)]
const PORCH_: Array[Vector2] = [Vector2(2.0, 3.3), Vector2(1.2, 4.1), Vector2(0, 5.6)]


func layout() -> void:
	begin_casino()
	_body()
	_roof()
	_lantern()
	_front()
	_back()
	_right()
	_yard()


func _body() -> void:
	for f in room(-HX, HX, -HZ, HZ):
		mason(f, 0.0, Y1, ASHLAR)
		quoin(f, 0.0, Y1)
	var a := room(-HX, HX, -HZ, HZ)
	storeys(a, Y1, Y2 + 0.3, S_HALL, [0, 1, 2, 3])
	# Gallery
	var g := room(-GX, GX, -GZ, GZ)
	poly("", "wood", [Vector3(-GX, Y1 + 0.05, GZ), Vector3(GX, Y1 + 0.05, GZ), Vector3(GX, Y1 + 0.05, -GZ), Vector3(-GX, Y1 + 0.05, -GZ)], Vector3.UP, TIMBER_L)
	if lod < 2:
		poly("", "plain", [Vector3(-GX, Y1 - 0.2, GZ), Vector3(GX, Y1 - 0.2, GZ), Vector3(GX, Y1 - 0.2, -GZ), Vector3(-GX, Y1 - 0.2, -GZ)], Vector3.DOWN, BEAM_C.darkened(0.45))
	brackets(g, Y1 - 0.15, [0, 1, 2, 3], 0.0)
	for i in 4:
		var f := g[i]
		var gaps := [[0.0, GX - 2.3], [GX + 2.3, 2 * GX]] if i % 2 == 0 else [[0.0, f.len]]
		for q: Array in gaps:
			arcade(P(f, q[0], Y1, -0.1), P(f, q[1], Y1, -0.1), Y2 - Y1)
		if lod == 0:
			var n := 5 if i % 2 == 0 else 4
			for k in n:      # struts that carry it
				var u: float = 0.5 + (f.len - 1.0) * k / (n - 1.0)
				if i % 2 == 1 or absf(u - GX) > 1.0:
					timber(P(f, u, Y1 - 1.5, -1.2), P(f, u, Y1 - 0.2, -0.15), 0.26)
			for q: Array in gaps:
				for u: float in q:
					timber(P(f, clampf(u, 0.12, f.len - 0.12), Y1 - 0.4, -0.1), P(f, clampf(u, 0.12, f.len - 0.12), Y2, -0.1), 0.3)
	# The middle of front and back stands out as far as the gallery
	for s: float in [0.0, 180.0]:
		at_place(0, 0, s, func() -> void:
			var r := room(-2.3, 2.3, HZ, GZ + 0.15)
			storeys(r, Y1 - 0.2, Y2 + 0.4, BRACE_PANEL, [0, 1, 3])
			if lod < 2:
				luck_(LIT_ROW, [P(r[0], 0.1, Y1 + 0.75, 0.05), P(r[0], 4.5, Y1 + 0.75, 0.05), P(r[0], 4.5, Y2 + 0.25, 0.05), P(r[0], 0.1, Y2 + 0.25, 0.05)], r[0].n, true)
			brackets([r[0]] as Array[Dictionary], Y1 - 0.2, [0], 1.2))


func _roof() -> void:
	mansard([[GX + 0.75, GZ + 0.75, Y2 - 0.15], [GX - 0.2, GZ - 0.2, Y2 + 0.75], [GX - 1.3, GZ - 1.3, Y2 + 2.7], [GX - 2.45, GZ - 2.45, DECK]], MOSSY, MOSSY_F)
	# Tall gables in the middle
	at_place(0, 0, 0, func() -> void: _gable(ROSE_GABLE))
	at_place(0, 0, 180, func() -> void: _gable(LAMP_GABLE))
	for x: float in [-4.45, 4.45]:
		at_place(x, GZ - 0.1, 0, func() -> void: round_dormer(2.3, Y2 + 0.6, 3.0, 2.2, MOSSY, MOSSY_F))
		at_place(x, -GZ + 0.4, 180, func() -> void: guild_dormer(1.8, Y2 + 1.0, Y2 + 2.6, Y2 + 4.1, 1.8, GEM_PANE, MOSSY, MOSSY_F, 1.5))
	for z: float in [-2.1, 2.1]:
		at_place(GX - 0.4, z, 90, func() -> void: guild_dormer(1.8, Y2 + 1.0, Y2 + 2.6, Y2 + 4.1, 1.8, GEM_PANE, MOSSY, MOSSY_F, 1.5))
	at_place(-GX + 0.4, 0, -90, func() -> void: guild_dormer(1.9, Y2 + 1.0, Y2 + 2.7, Y2 + 4.3, 1.8, GEM_PANE, MOSSY, MOSSY_F, 1.5))
	stack(4.9, -3.0, 9.4, 15.6, 0.7)


func _gable(cell: Rect2) -> void:
	cross_gable(2.3, 1.5, GZ + 0.15, Y2 + 0.4, MID_ROOF, cell, MOSSY, MOSSY_F, 0.2, 0.42, 0.4)
	finial(Vector3(0, 13.2, GZ + 0.75), 1.9)
	if lod == 0 and cell == LAMP_GABLE:
		var f := frame(Vector2(-3, GZ + 0.6), Vector2(3, GZ + 0.6), Vector2(0, 0))
		on_wall(TRACERY, f, 3.0 - 1.0, 3.0 + 1.0, 10.8, 12.9, 0.1, "guild", true)


## Terrace with its railing, and the room of coloured glass.
func _lantern() -> void:
	var x := GX - 2.35
	var z := GZ - 2.35
	block("wood", -x, x, DECK - 0.15, DECK + 0.12, -z, z, TIMBER_L, TIMBER_L, "wood")
	var c := [Vector3(-x + 0.1, DECK + 0.1, z - 0.1), Vector3(x - 0.1, DECK + 0.1, z - 0.1), Vector3(x - 0.1, DECK + 0.1, -z + 0.1), Vector3(-x + 0.1, DECK + 0.1, -z + 0.1)]
	for i in 4:
		bar_rail(c[i], c[(i + 1) % 4], 1.15)
		if lod < 2:
			var n := 3 if i % 2 == 0 and lod == 0 else 2
			for k in n:
				var p: Vector3 = c[i].lerp(c[(i + 1) % 4], float(k) / n)
				timber(p, p + Vector3(0, 1.45, 0), 0.24)
	var r := room(-2.9, 2.9, -1.75, 1.75)
	for i in 4:
		var w := r[i]
		if lod == 2:
			poly("", "plain", [P(w, 0, DECK, 0), P(w, w.len, DECK, 0), P(w, w.len, DECK + 2.8, 0), P(w, 0, DECK + 2.8, 0)], w.n, Color("9a6b48"))
		else:
			luck_(GLASS_ROW if i % 2 == 0 else part_of(GLASS_ROW, 0.0, 0.5), [P(w, 0, DECK + 0.1, 0), P(w, w.len, DECK + 0.1, 0), P(w, w.len, DECK + 2.8, 0), P(w, 0, DECK + 2.8, 0)], w.n, true)
	at_place(0, 0, 90, func() -> void:
		if lod == 2:
			hip_tiles(-2.4, 2.4, -3.5, 3.5, DECK + 2.7, DECK + 5.0, 1.7, MOSSY, MOSSY_F)
		else:      # flared: a flat foot, then steep
			mansard([[2.3, 3.45, DECK + 2.65], [1.75, 2.9, DECK + 3.25]], MOSSY, MOSSY_F)
			hip_tiles(-1.75, 1.75, -2.9, 2.9, DECK + 3.25, DECK + 5.2, 1.1, MOSSY, MOSSY_F))
	if lod < 2:
		timber(Vector3(-2.1, DECK + 5.25, 0), Vector3(2.1, DECK + 5.25, 0), 0.34)
	finial(Vector3(-1.95, DECK + 5.3, 0), 1.9)
	finial(Vector3(1.95, DECK + 5.3, 0), 1.9)


func _front() -> void:
	var f := room(-HX, HX, -HZ, HZ)[0]
	on_luck(WIDE_DOOR, f, HX, 0.05, 2.7, 0.08)
	for s: float in [-1.0, 1.0]:
		wall_lamp(f, HX + 1.75 * s, 2.0)
		at_place(3.85 * s, HZ, 0, func() -> void: bay_window(2.9, 1.0, 2.7, 0.75, 3.5, MOSSY, MOSSY_F))
		creeper(f, HX + 5.1 * s, 0.6, 1.0, 0.12, 3.4)
	at_place(0, HZ, 0, func() -> void:
		prow(PORCH_, 0.0, 0.0, 2.1, 0.25, MOSSY, MOSSY_F, [1.0], 0.34)
		if lod == 0:
			var w := frame(Vector2(-2, 2.0), Vector2(2, 2.0), Vector2(0, 0))
			on_wall(TRACERY, w, 1.0, 3.0, 3.85, 5.4, 0.0, "guild", true)
			timber(Vector3(-1.5, 3.8, 2.0), Vector3(1.5, 3.8, 2.0), 0.24)
			for s: float in [-1.6, 1.6]:
				timber(Vector3(s, 1.9, 0.05), Vector3(s, 3.7, 1.8), 0.26)
				timber(Vector3(s, 3.7, 0.0), Vector3(s, 3.7, 2.0), 0.26)
			finial(Vector3(0, 5.6, 2.2), 1.0))


func _back() -> void:
	var f := room(-HX, HX, -HZ, HZ)[2]
	if lod < 2:
		on_u(HATCH_, f, HX, 0.05, 1.9, 0.08, 2.8)
	board_shed_roof(f, HX - 1.6, HX + 1.6, 3.7, 1.1, 0.7)
	wall_lamp(f, HX + 1.9, 2.0)
	for u: float in [1.4, 3.2, 8.4, 10.0]:
		on_luck(LINTEL_WINDOW, f, u, 1.2, 1.4)


func board_shed_roof(f: Dictionary, u0: float, u1: float, y: float, out: float, drop: float) -> void:
	if lod == 2:
		return
	var p := [P(f, u0, y - drop, out), P(f, u1, y - drop, out), P(f, u1, y, 0.0), P(f, u0, y, 0.0)]
	var up: Vector3 = f.n * drop + Vector3.UP * out
	poly("", "wood", p, up, TIMBER_L, [Vector2(0, 1), Vector2(0, 0), Vector2(0.4, 0), Vector2(0.4, 1)])
	if lod == 0:
		poly("", "plain", p.map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.14, 0)), -up, BEAM_C.darkened(0.4))
		for u: float in [u0 + 0.3, u1 - 0.3]:
			timber(P(f, u, y - drop - 0.9, 0.0), P(f, u, y - drop, out * 0.8), 0.2)


## Right: a shed for firewood and casks. Left: windows.
func _right() -> void:
	var f := room(-HX, HX, -HZ, HZ)[1]
	lean_shed(f, 4.4, 9.4, 3.7, 1.95, 1.1, MOSSY, MOSSY_F)
	on_luck(LINTEL_WINDOW, f, 1.5, 1.2, 1.4)
	on_luck(LINTEL_WINDOW, f, 3.4, 1.2, 1.4)
	log_pile(f, 4.8, 1.9, 1.3, 1.2)
	var g := room(-HX, HX, -HZ, HZ)[3]
	for u: float in [1.7, 4.9, 8.1]:
		on_luck(LINTEL_WINDOW, g, u, 1.2, 1.4)
	creeper(g, 3.3, 0.0, 1.5, 0.12, 3.6)


func _yard() -> void:
	on_land(3, func() -> void:
		bench(Vector3(3.8, 0, 6.8), 1.8, 0.5, 0.6)
		barrel(Vector3(2.0, -0.2, 5.8), 0.5, 1.4)
		if lod == 0:
			sack_(Vector3(5.6, 0, 5.8), 0.9)
			sack_(Vector3(6.2, 0, 5.5), 0.75)
			crate(6.6, 2.8, 0.0, 0.5)
		tuft(6.9, 0, 6.6, 1.1))
	on_land(4, func() -> void:
		barrel(Vector3(-6.4, -0.2, 5.3), 0.5, 1.4)
		barrel(Vector3(-2.0, -0.2, 5.8), 0.45, 1.3)
		bench(Vector3(-4.4, 0, 6.8), 1.8, 0.5, 0.6)
		if lod == 0:
			crate(-2.6, 6.8, 0.0, 0.45)
			crate(-2.7, 6.75, 0.9, 0.35)
		tuft(-6.9, 0, 6.6, 1.1))
	on_land(2, func() -> void:
		barrel(Vector3(6.5, -0.2, -2.0), 0.5, 1.4)
		barrel(Vector3(6.5, -0.2, -3.2), 0.5, 1.4)
		if lod == 0:
			crate(3.4, -5.7, 0.0, 0.5)
			crate(2.4, -5.8, 0.0, 0.42)
			crate(3.3, -5.7, 1.0, 0.38)
		tuft(6.8, 0, -6.2, 1.1))
	on_land(1, func() -> void:
		barrel(Vector3(-2.2, -0.2, -5.7), 0.5, 1.4)
		barrel(Vector3(-6.4, -0.2, -5.4), 0.5, 1.4)
		bench(Vector3(-4.2, 0, -5.9), 1.8, 0.5, 0.6)
		if lod == 0:
			crate(-6.4, -2.4, 0.0, 0.48)
		tuft(-6.9, 0, -3.6, 1.1))
