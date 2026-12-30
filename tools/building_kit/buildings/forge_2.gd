extends ForgeParts
## Swordmaker's: a stone tower with battlements, and beside it a workshop under tiles and thatch, open to the front and the right.

const TX0 := -6.5
const TX1 := -2.0
const TZ0 := -4.7
const TZ1 := -0.2
const HX1 := 6.2
const HZ0 := -4.8
const HZ1 := 2.7
const IN_Z := -1.9
const HON := Color(0.95, 0.91, 0.84)


func layout() -> void:
	begin_keeps()
	_tower()
	_workshop()
	_sheds()
	if lod < 2:
		_things()


func _tower() -> void:
	var f := room(TX0, TX1, TZ0, TZ1)
	for i in 4:
		mason(f[i], 0, 14.0, HON)
		corner(f[i], 0, 10.0, Color(1.0, 0.94, 0.82))
		corner(f[i], 10.7, 13.4, Color(1.0, 0.94, 0.82))
	block("plain", TX0 - 0.55, TX1 + 0.55, 10.2, 10.7, TZ0 - 0.55, TZ1 + 0.55, HONEY_TRIM, HONEY_TRIM.lightened(0.15))
	battlement(TX0, TX1, TZ0, TZ1, 15.0, 0.7, [4, 4, 4, 4], HON, [0, 1, 2, 3], 0.6)
	flag_(Vector3(-4.25, 15.0, -2.45), 5.0, FLAG_RED, 3.4)
	if lod == 2:
		return
	var g := room(TX0 - 0.6, TX1 + 0.6, TZ0 - 0.6, TZ1 + 0.6)
	var red := Color("a65a45")
	for i in 4:
		band(FRET, [P(g[i], 0, 14.35, 0.03), P(g[i], g[i].len, 14.35, 0.03), P(g[i], g[i].len, 15.0, 0.03), P(g[i], 0, 15.0, 0.03)], g[i].n, 4.0, "minesolid")
		poly("", "plain", [P(g[i], 0, 14.35, 0), P(g[i], g[i].len, 14.35, 0), P(f[i], f[i].len, 13.9, 0), P(f[i], 0, 13.9, 0)], Vector3.DOWN + f[i].n * 0.4, red.darkened(0.2))
		for u: float in [1.45, 3.05]:
			on_m(ARROW_WINDOW, f[i], u, 0.95, 11.0, 12.6)
		if lod == 0:
			for u: float in [0.15, 1.5, 3.0, 4.35]:
				timber(P(f[i], u, 12.7, 0.0), P(f[i], u, 14.4, 0.55), 0.18)
			for u: float in [0.3, 4.2]:
				timber(P(f[i], u, 9.0, 0.0), P(f[i], u, 10.2, 0.5), 0.2)
	on_m(SMALL_WINDOW, f[0], 2.25, 1.1, 7.6, 9.1)
	on_m(SMALL_WINDOW, f[1], 1.2, 1.1, 8.3, 9.8)
	on_m(ARROW_WINDOW, f[2], 2.2, 0.75, 7.0, 8.4)
	on_m(ARROW_WINDOW, f[2], 2.2, 0.75, 3.0, 4.4)
	on_m(ARROW_WINDOW, f[3], 2.2, 0.75, 7.0, 8.4)
	on_m(BARRED_WINDOW, f[3], 2.2, 1.2, 2.2, 3.8)


func _workshop() -> void:
	thatch_and_tiles(TX1, HX1, HZ0, HZ1, 4.4, 9.6)
	# Closed part at the back: half-timbered outside, plaster and brick inside
	var b_ := room(TX1, HX1 - 0.3, HZ0, IN_Z)
	mason(b_[1], 0, 4.4 if lod < 2 else 5.0, HON)
	mason(b_[2], 0, 1.2 if lod < 2 else 5.0, HON)
	if lod < 2:
		wall("plaster", b_[0], 0.0, 5.6, Color(0.94, 0.88, 0.76))
		poly("", "plain", [P(b_[0], 0, ROOT, 0), P(b_[0], b_[0].len, ROOT, 0), P(b_[0], b_[0].len, 0, 0), P(b_[0], 0, 0, 0)], b_[0].n, plain_colour(HON))
		var n := 3
		for i in n:
			on_m(BARE_FRAME, b_[2], b_[2].len * (i + 0.5) / n, b_[2].len / n, 1.2, 4.6, 0.0, true)
	else:
		poly("", "plain", [P(b_[0], 0, ROOT, 0), P(b_[0], b_[0].len, ROOT, 0), P(b_[0], b_[0].len, 5.6, 0), P(b_[0], 0, 5.6, 0)], b_[0].n, Color("b5a585"))
	hearth(0.6, IN_Z, 1.9, 1.3, 5.4)
	hearth(4.5, IN_Z, 2.1, 1.4, 5.4)
	for x: float in [TX1 + 0.3, 2.3, HX1 - 0.35]:
		timber(Vector3(x, ROOT * 0.7, HZ1 - 0.2), Vector3(x, 4.5, HZ1 - 0.2), 0.42)
		if lod == 0:
			block("plain", x - 0.36, x + 0.36, -0.6, 0.7, HZ1 - 0.56, HZ1 + 0.16, HONEY_TRIM, HONEY_TRIM.lightened(0.1))
			for s: float in [-1.0, 1.0]:
				if (s > 0 and x > 5.0) or (s < 0 and x < 0.0):
					continue
				timber(Vector3(x, 3.1, HZ1 - 0.2), Vector3(x + 1.1 * s, 4.4, HZ1 - 0.2), 0.2)
	timber(Vector3(TX1, 4.4, HZ1 - 0.2), Vector3(HX1, 4.4, HZ1 - 0.2), 0.34, true)
	timber(Vector3(HX1 - 0.35, 4.4, HZ1), Vector3(HX1 - 0.35, 4.4, IN_Z), 0.34)
	if lod == 2:
		return
	if lod == 0:
		timber(Vector3(HX1 - 0.35, 3.1, HZ1 - 0.2), Vector3(HX1 - 0.35, 4.4, HZ1 - 1.4), 0.2)
	hang(TONGS, b_[0], 0.95, 2.6, 1.6, 0.08)
	hang(HELMETS, b_[0], 4.55, 1.2, 1.5, 0.5)
	block("wood", 1.75, 3.3, 1.05, 1.2, IN_Z, IN_Z + 0.6, TIMBER_L, TIMBER_L, "wood")
	hang(HUNG_BLADES, b_[0], 4.55, 2.4, 1.7, 0.08)
	hang(SHIELDS, b_[0], 4.55, 0.0, 1.5, 0.4)
	hang(LIT_SHUTTERS, b_[1], 1.45, 1.7, 1.9)
	hang(LIT_SHUTTERS, b_[2], 6.6, 1.9, 1.8, 0.1)


func _sheds() -> void:
	# Stone room before the tower
	var f := room(TX0, TX1 - 0.4, TZ1, 2.9)
	for i: int in [0, 1, 3]:
		mason(f[i], 0, 3.3, HON)
		corner(f[i], 0, 3.3, Color(1.0, 0.94, 0.82), i != 1, i != 3)
	for q: Array in [[f[1], 1.0, 0.0], [f[3], 0.0, 1.0]]:      # triangles under the slope
		var w: Dictionary = q[0]
		var hi := P(w, w.len if q[1] > 0.5 else 0.0, 5.5, 0)
		poly("", "plain", [P(w, 0, 3.3, 0), P(w, w.len, 3.3, 0), hi], w.n, plain_colour(HON))
	tile_lean([Vector3(TX0 - 0.5, 3.2, 3.6), Vector3(TX1, 3.2, 3.6), Vector3(TX1, 5.7, TZ1), Vector3(TX0 - 0.5, 5.7, TZ1)])
	on_m(BARRED_WINDOW, f[0], 2.0, 1.3, 1.1, 2.8)
	# Shed behind, with the great chimney
	tile_lean([Vector3(6.3, 3.0, -7.5), Vector3(-0.6, 3.0, -7.5), Vector3(-0.6, 5.0, HZ0 + 0.1), Vector3(6.3, 5.0, HZ0 + 0.1)])
	var g := room(2.4, 6.0, -7.0, HZ0)
	for i: int in [1, 2, 3]:
		mason(g[i], 0, 3.2, HON)
		if i != 2 and lod < 2:
			poly("", "plain", [P(g[i], 0, 3.2, 0), P(g[i], g[i].len, 3.2, 0), P(g[i], g[i].len if i == 3 else 0.0, 4.8, 0)], g[i].n, OAK_B)
	if lod < 2:
		hang(LIT_SHUTTERS, g[2], 1.8, 1.0, 1.8)
		timber(Vector3(-0.3, ROOT * 0.7, -7.0), Vector3(-0.3, 3.2, -7.0), 0.36)
		timber(Vector3(-0.5, 3.1, -7.0), Vector3(2.4, 3.1, -7.0), 0.3)
	stack(4.2, HZ0 - 0.4, 3.4, 12.4, 0.75)


func _things() -> void:
	on_land(4, func() -> void:
		at_place(-1.9, 5.6, -20, func() -> void: wagon()))
	on_land(3, func() -> void:
		at_place(3.4, 4.9, 30, func() -> void: big_anvil(1.1))
		at_place(6.5, 3.9, 30, func() -> void: big_anvil(1.0))
		tub(Vector3(5.1, 0, 6.4), 0.62, 1.0)
		at_place(1.0, 1.4, 0, func() -> void: coal_box(0.62)))
	on_land(2, func() -> void:
		rack(SPEARS, 7.2, -0.2, 90, 2.5, 2.8)
		barrel(Vector3(7.1, -0.2, -2.6), 0.5, 1.4)
		logs(frame(Vector2(6.0, -7.0), Vector2(2.4, -7.0), Vector2(4, 0)), 0.6, 1.4, 0.8, 0.7))
	on_land(1, func() -> void:
		barrel(Vector3(0.8, -0.2, -6.2), 0.5, 1.5)
		barrel(Vector3(1.8, -0.2, -5.7), 0.45, 1.3)
		logs(frame(Vector2(TX1, TZ0), Vector2(TX0, TZ0), Vector2(0, 0)), 2.2, 2.6, 1.3, 0.8))
	tuft(-7.0, 0, 3.6, 1.2)
	tuft(-7.0, 0, -5.4, 1.2, TUFT, 20.0)
	tuft(7.2, 0, -5.4, 1.2)
