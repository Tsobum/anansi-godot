extends CasinoParts
## Dice Den: a crooked house of three wings under mossy green roofs, a balcony in its corner, casks in the cellar arches, a cart in the yard.

const FLOOR_ := 3.2
const EAVE := 6.1
const UPPER: Array[Vector2] = [Vector2(-4.3, 6.3), Vector2(0.9, 6.3), Vector2(0.9, 3.0), Vector2(-0.5, 3.0), Vector2(-0.5, -0.5), Vector2(6.6, -0.5), Vector2(6.6, -6.3), Vector2(-3.2, -6.3), Vector2(-3.2, -2.5), Vector2(-6.9, -2.5), Vector2(-6.9, 2.5), Vector2(-4.3, 2.5)]
const LOWER: Array[Vector2] = [Vector2(-4.3, 6.3), Vector2(0.9, 6.3), Vector2(0.9, -0.5), Vector2(4.6, -0.5), Vector2(4.6, -6.3), Vector2(-3.2, -6.3), Vector2(-3.2, -2.5), Vector2(-6.9, -2.5), Vector2(-6.9, 2.5), Vector2(-4.3, 2.5)]
const ROOF_A: Array[Vector2] = [Vector2(3.3, 5.6), Vector2(2.35, 6.8), Vector2(0, 10.4)]
const ROOF_B: Array[Vector2] = [Vector2(3.6, 5.6), Vector2(2.6, 6.8), Vector2(0, 10.8)]
const ROOF_C: Array[Vector2] = [Vector2(3.2, 5.6), Vector2(2.3, 6.7), Vector2(0, 10.0)]


func layout() -> void:
	begin_casino()
	_walls()
	_roofs()
	_corner()
	_ground()
	_yard()


func _walls() -> void:
	var g := around(LOWER, 0.35)
	for i in g.size():
		rough(g[i], 0.0, FLOOR_)
		quoin(g[i], 0.0, FLOOR_, not i in [2, 6, 9], not i + 1 in [2, 6, 9])
	var w := around(UPPER)
	storeys(w, FLOOR_, EAVE, S_ARCH, range(12))
	brackets(w, FLOOR_, [0, 1, 6, 7, 8, 9, 10, 11], 0.35)
	for i: int in [1, 4, 6, 8, 10, 11]:
		rafters(w[i], 5.35)
	if lod == 0:
		for f: Dictionary in w:
			timber(P(f, 0, FLOOR_, 0.03), P(f, 0, EAVE, 0.03), 0.3)


func _roofs() -> void:
	at_place(-1.7, 0, 0, func() -> void: cross_gable(2.6, -3.4, 6.3, EAVE, ROOF_A, ARCH_GABLE, MOSSY, MOSSY_F, 0.25, 0.4, 0.6))
	at_place(0, -3.4, 90, func() -> void:
		prow(ROOF_B, 0.0, -3.65, 7.2, 0.2, MOSSY, MOSSY_F, [-1.0, 1.0], 0.4)
		var r := room(-2.9, 2.9, -3.2, 6.6)
		for i: int in [0, 2]:
			under_bow(ARCH_GABLE, "casinosolid", r[i], ROOF_B, EAVE, 0.25, Color.WHITE, FRAME_F)
			timber(P(r[i], -0.1, EAVE, 0.08), P(r[i], 5.9, EAVE, 0.08), 0.32))
	at_place(0, 0, -90, func() -> void: cross_gable(2.5, 1.6, 6.9, EAVE, ROOF_C, ARCH_GABLE, MOSSY, MOSSY_F, 0.2, 0.4, 0.5))
	if lod == 0:      # round tiles on the ridges
		for q: Array in [[Vector3(-1.7, 10.5, -3.4), Vector3(-1.7, 10.5, 6.9)], [Vector3(-3.6, 10.9, -3.4), Vector3(7.2, 10.9, -3.4)], [Vector3(-7.4, 10.1, 0), Vector3(-1.7, 10.1, 0)]]:
			pole(q[0], q[1], 0.24, 0.24, 5, MOSSY_F.darkened(0.12), true)
	stack(2.3, -3.6, 9.4, 13.0, 0.75)
	at_place(4.3, -0.75, 0, func() -> void: guild_dormer(1.9, 7.0, 8.5, 9.8, 2.4, GEM_PANE, MOSSY, MOSSY_F))
	at_place(1.6, -6.1, 180, func() -> void: guild_dormer(1.5, 7.0, 8.2, 9.3, 2.4, GEM_PANE, MOSSY, MOSSY_F))


## The balcony in the corner, and the open passage at the end of the right wing.
func _corner() -> void:
	poly("", "wood", [Vector3(-0.5, FLOOR_ + 0.1, 3.0), Vector3(0.9, FLOOR_ + 0.1, 3.0), Vector3(0.9, FLOOR_ + 0.1, -0.5), Vector3(-0.5, FLOOR_ + 0.1, -0.5)], Vector3.UP, TIMBER_L)
	var f := frame(Vector2(0.9, 3.0), Vector2(0.9, -0.5), Vector2(0, 0))
	brackets([f] as Array[Dictionary], FLOOR_, [0], 0.35)
	rail_u(Vector3(0.9, FLOOR_ + 0.15, 3.0), Vector3(0.9, FLOOR_ + 0.15, -0.5), 1.15)
	if lod < 2:
		for z: float in [2.9, 1.25, -0.4]:
			timber(Vector3(0.85, FLOOR_, z), Vector3(0.85, EAVE - 0.1, z), 0.26)
		timber(Vector3(0.85, EAVE - 0.15, 3.0), Vector3(0.85, EAVE - 0.15, -0.5), 0.34)
	if lod == 0:
		for q: Array in [[2.9, 2.2], [1.25, 1.95], [1.25, 0.55], [-0.4, 0.3]]:
			timber(Vector3(0.85, 5.1, q[0]), Vector3(0.85, 5.9, q[1]), 0.18)
	poly("", "plain", [Vector3(4.2, FLOOR_, -0.5), Vector3(6.6, FLOOR_, -0.5), Vector3(6.6, FLOOR_, -6.3), Vector3(4.2, FLOOR_, -6.3)], Vector3.DOWN, BEAM_C.darkened(0.45))
	for z: float in [-0.85, -3.4, -5.95]:
		timber(Vector3(6.3, 0.5, z), Vector3(6.3, FLOOR_, z), 0.42)
		if lod < 2:
			block("plain", 5.95, 6.65, -3.0, 0.55, z - 0.35, z + 0.35, LIME_T.darkened(0.12), LIME_T)
		if lod == 0:
			for s: float in [-1.0, 1.0]:
				if absf(z + 3.4 + s) < 3.4:
					timber(Vector3(6.3, 1.9, z), Vector3(6.3, 3.0, z + s), 0.24)
			timber(Vector3(6.3, 1.9, z), Vector3(5.3, 3.0, z), 0.24)


func _ground() -> void:
	var g := around(LOWER, 0.35)
	for u: float in [1.1, 3.4]:
		on_luck(LINTEL_WINDOW, g[0], u, 0.9, 1.25)
	creeper(g[0], 4.0, 0.0, 1.7, 0.12, 3.3)
	creeper(g[1], 0.9, 0.0, 1.5, 0.12, 3.0)
	on_luck(LINTEL_WINDOW, g[1], 2.4, 0.9, 1.15)
	on_m(STRAP_DOOR, g[1], 5.0, 1.7, 0.1, 2.6, 0.08)
	wall_lamp(g[1], 6.35, 1.8)
	for u: float in [0.95, 2.65]:
		on_luck(CASKS, g[2], u, 0.0, 1.6, 0.07, 2.2)
	on_luck(LINTEL_WINDOW, g[3], 1.5, 0.9, 1.1)
	# Behind: the thieves' door
	on_m(STRAP_DOOR, g[4], 3.7, 1.7, 0.1, 2.6, 0.08)
	wall_lamp(g[4], 2.4, 1.8)
	for u: float in [1.2, 5.8]:
		on_luck(LINTEL_WINDOW, g[4], u, 1.0, 1.15)
	on_luck(LINTEL_WINDOW, g[5], 1.7, 0.9, 1.15)
	on_luck(LINTEL_WINDOW, g[7], 1.0, 0.9, 1.15)
	on_luck(LINTEL_WINDOW, g[7], 3.4, 0.9, 1.15)
	on_luck(LINTEL_WINDOW, g[9], 1.8, 0.9, 1.15)


func _yard() -> void:
	on_land(3, func() -> void:
		at_place(3.6, 2.9, 200, func() -> void:
			small_cart(Color("8a6a4a"))
			if lod == 0:
				pole(Vector3(-0.6, 1.25, 0.15), Vector3(0.6, 1.25, 0.15), 0.34, 0.34, 6, RIDGE_WOOD, true)
				pole(Vector3(0.6, 1.25, -0.3), Vector3(-0.6, 1.25, -0.3), 0.3, 0.3, 6, RIDGE_WOOD.lightened(0.08), true))
		at_place(1.7, 4.9, 90, func() -> void: chest(1.1, 0.7, 0.55))
		if lod == 0:
			pot(Vector3(1.6, 0, 3.6), 0.8)
			crate(1.75, 6.2, 0.0, 0.4)
		tuft(6.6, 0, 5.0, 1.2))
	on_land(2, func() -> void:
		barrel(Vector3(5.4, -0.2, -1.5), 0.5, 1.4)
		barrel(Vector3(5.2, -0.2, -2.7), 0.45, 1.3)
		log_pile(around(LOWER, 0.35)[3], 2.7, 2.2, 1.1, 0.9)
		if lod == 0:
			crate(5.4, -6.0, 0.0, 0.45)
		tuft(7.4, 0, -4.2, 1.1))
	on_land(4, func() -> void:
		bench(Vector3(-3.0, 0, 6.6), 2.0, 0.55, 0.6)
		barrel(Vector3(-4.7, -0.2, 5.5), 0.45, 1.3)
		tuft(-5.8, 0, 3.4, 1.2))
	on_land(1, func() -> void:
		barrel(Vector3(-4.0, -0.2, -3.4), 0.5, 1.4)
		barrel(Vector3(-7.4, -0.2, -1.9), 0.45, 1.3)
		if lod == 0:
			crate(-3.9, -4.9, 0.0, 0.5)
			crate(-5.0, -3.6, 0.0, 0.42)
			timber(Vector3(-3.1, 0.0, -5.7), Vector3(-2.95, 1.9, -5.8), 0.16)
		log_pile(around(LOWER, 0.35)[4], 5.3, 2.0, 1.0, 0.8)
		tuft(-5.6, 0, -4.6, 1.2))
