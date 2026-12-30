extends GuildParts
## Pickpocket Den: a run-down hall under a huge bent roof, a low wing at its left, and at its right a round bastion with a tower.

const ROOF_: Array[Vector2] = [Vector2(4.6, 6.0), Vector2(3.7, 7.4), Vector2(1.95, 11.0), Vector2(0, 16.2)]
const PORCH_: Array[Vector2] = [Vector2(2.1, 2.5), Vector2(1.35, 3.8), Vector2(0, 6.5)]
const WING_: Array[Vector2] = [Vector2(3.5, 2.7), Vector2(2.3, 4.2), Vector2(0, 7.0)]
const MID := -1.5
const BC := Vector2(4.2, 0.9)
const TC := Vector2(4.7, -0.5)


func layout() -> void:
	begin_keeps()
	_hall()
	_front()
	_back()
	_wing()
	_bastion()
	_yard()
	shrink(Vector2.ZERO, 0.92)


func _hall() -> void:
	var w := room(MID - 3.3, MID + 3.3, -4.9, 4.4)
	walls_(w, 0.0, 2.7, 2)
	storeys(w, 2.7, 6.2, ST_PLAIN)
	for i: int in [1, 3]:
		poly("", "plain", [P(w[i], 0, 6.2, 0), P(w[i], w[i].len, 6.2, 0), P(w[i], w[i].len, 8.1, 0), P(w[i], 0, 8.1, 0)], w[i].n, Color("c9b794"))
	for i: int in [0, 2]:
		under_bow(TALL_GABLE, "guildsolid", w[i], ROOF_, 6.2, 0.3, Color.WHITE, FRAME_F)
	prow(ROOF_, MID, -5.8, 5.3, 1.3, DARK_TILES, DARK_F, [-1.0, 1.0], 0.55)
	tracery(w[0], ROOF_, 12.6, 1.75)
	tracery(w[2], ROOF_, 12.6, 1.75)
	if lod == 0:
		for i: int in [0, 2]:      # beam ends and braces under the overhang
			timber(P(w[i], -0.5, 6.2, 0.1), P(w[i], w[i].len + 0.5, 6.2, 0.1), 0.42, true)
			for u: float in [0.1, w[i].len - 0.1]:
				timber(P(w[i], u, 4.6, 0.0), P(w[i], u, 6.8, 1.1), 0.3)
		spike(Vector3(MID, 16.3, 6.3), 2.6)
		spike(Vector3(MID, 16.3, -6.8), 2.0)
	on_roof(HOLE_A, ROOF_, MID, false, 1.0, 1, 2.6, 0.55, 1.9)
	on_roof(HOLE_B, ROOF_, MID, false, 1.0, 2, 1.0, 0.4, 1.5)
	on_roof(HOLE_A, ROOF_, MID, false, -1.0, 1, -2.0, 0.6, 1.8)
	on_roof(HOLE_B, ROOF_, MID, false, -1.0, 2, 2.4, 0.3, 1.5)
	on_roof(MOSS_CUT, ROOF_, MID, false, 1.0, 0, 3.6, 0.5, 2.0)
	on_roof(MOSS_CUT, ROOF_, MID, false, -1.0, 1, 3.0, 0.2, 2.4)
	# Red roof between the hall and the tower, and a dormer
	at_place(MID + 1.2, 0.2, 90, func() -> void:
		var r := room(-1.2, 1.2, 0.0, 3.6)
		if lod < 2:
			storeys(r, 6.0, 7.9, PANEL_, [1, 3])
		prow([Vector2(1.7, 7.4), Vector2(0, 10.4)], 0.0, 0.0, 4.2, 0.0, RED_TILES, RED_G, [1.0], 0.3))
	if lod < 2:
		at_place(MID + 3.9, -3.1, 90, func() -> void: guild_dormer(1.5, 7.2, 8.9, 10.4, 2.0, PANE_2, DARK_TILES, DARK_F))
		at_place(MID - 3.7, 1.6, -90, func() -> void: guild_dormer(1.5, 7.4, 9.0, 10.5, 2.0, PANE_2, DARK_TILES, DARK_F))
	for q: Array in [[0, 6.2, 3.8], [2, 0.3, 4.4], [2, 6.2, 4.4]]:
		rough_pier(w[q[0]], q[1], q[2], 1.3, 0.95)
	creeper(w[0], 5.0, 0.0, 2.0)
	creeper(w[2], 4.5, 2.2, 1.6)


func _front() -> void:
	var z := 4.4
	# Boarded bay high in the gable
	at_place(MID, z, 0, func() -> void:
		var r := room(-1.15, 1.15, 0.0, 0.9)
		if lod == 2:
			return
		for i: int in [0, 1, 3]:
			var u0 := 0.0
			u_(PANE_2 if i != 0 else SLIM_BOARDS, [P(r[i], u0, 7.3, 0), P(r[i], r[i].len, 7.3, 0), P(r[i], r[i].len, 9.5, 0), P(r[i], u0, 9.5, 0)], r[i].n, false)
		poly("", "plain", [Vector3(-1.15, 7.3, 0.9), Vector3(1.15, 7.3, 0.9), Vector3(1.15, 7.3, 0), Vector3(-1.15, 7.3, 0)], Vector3.DOWN, BEAM_C.darkened(0.3))
		if lod == 0:
			timber(Vector3(-1.35, 7.2, 0.95), Vector3(1.35, 7.2, 0.95), 0.32)
			for x: float in [-0.9, 0.9]:
				timber(Vector3(x, 6.3, 0.05), Vector3(x, 7.2, 0.8), 0.24))
	var f := frame(Vector2(-10, z), Vector2(10, z), Vector2(0, 0))
	hood(f, 10 + MID - 1.45, 10 + MID + 1.45, 10.5, 1.35, 1.1)
	# Porch
	at_place(-3.0, z, 0, func() -> void:
		var r := room(-1.35, 1.35, 0.0, 1.5)
		walls_([r[0], r[1], r[3]] as Array[Dictionary], 0.0, 3.2, 2)
		under_bow(POST_GABLE, "guildsolid", r[0], PORCH_, 3.2, 0.2, Color.WHITE, FRAME_F)
		on_u(NAILED_DOOR, r[0], 1.35, 0.45, 1.8, 0.07)
		door_steps(r[0], 1.35, 2.2, 0.5, 3)
		prow(PORCH_, 0.0, -0.1, 2.2, 0.35, DARK_TILES, DARK_F, [1.0], 0.36)
		tracery(r[0], PORCH_, 4.4, 1.0)
		if lod == 0:
			for s: float in [-1.25, 1.25]:
				timber(Vector3(s, 1.9, 1.55), Vector3(s, 3.3, 2.3), 0.26))


func _back() -> void:
	var w := room(MID - 3.3, MID + 3.3, -4.9, 4.4)[2]
	gable_stack(w, 3.3, 4.2, 12.2, 1.0)
	at_place(MID, -4.9, 180, func() -> void:
		# Shed with a double door between the chimney and the corner
		var r := room(-2.55, -0.85, 0.0, 1.5)      # local +x is the left side of the plot
		if lod < 2:
			for i: int in [0, 1, 3]:
				u_(HATCH_, [P(r[i], 0, -1.0, 0), P(r[i], r[i].len, -1.0, 0), P(r[i], r[i].len, 2.3, 0), P(r[i], 0, 2.3, 0)], r[i].n, true))
	hood(w, 0.55, 2.7, 3.3, 1.8, 1.0, RED_TILES, RED_G)
	on_u(NAILED_DOOR, w, 4.9, 0.7, 1.35, 0.07, 2.3)
	hood(w, 4.0, 5.8, 3.9, 0.95, 0.75, RED_TILES, RED_G)
	door_steps(w, 4.9, 1.5, 0.7, 3)


func _wing() -> void:
	var w := room(-7.5, MID - 3.2, -3.2, 2.5)
	walls_(w, 0.0, 1.5, 2)
	storeys(w, 1.5, 3.4, ST_PLAIN, [0, 2, 3])
	under_bow(BOARD_GABLE, "guildsolid", w[3], WING_, 3.4, 0.25, Color.WHITE, FRAME_F)
	for i: int in [0, 2]:
		on_u(SLIM_BOARDS, w[i], 1.2, 1.6, 0.8, 0.07)
	on_u(ARCH_BOARDS, w[3], 2.85, 0.5, 1.7, 0.07)
	at_place(0.0, -0.35, 90, func() -> void: prow(WING_, 0.0, -7.8, MID - 3.0, 0.0, DARK_TILES, DARK_F, [-1.0], 0.34))
	if lod == 0:
		at_place(-6.2, 2.0, 0, func() -> void: guild_dormer(0.95, 3.9, 5.0, 5.8, 1.0, PANE_2, DARK_TILES, DARK_F))
		at_place(-6.2, -2.7, 180, func() -> void: guild_dormer(0.95, 3.9, 5.0, 5.8, 1.0, PANE_2, DARK_TILES, DARK_F))
		spike(Vector3(-7.6, 7.0, -0.35), 1.5)


func _bastion() -> void:
	var n := 12
	bastion(BC, 3.05, 4.3, n)
	ringed_tower(TC, 1.75, 4.3, 9.6, 14.0, 10)
	tiled_cone(TC, 2.3, 13.8, 5.6, 10)
	var r := 2.99 if lod == 0 else 3.1
	on_round(STRAP_DOOR, BC, r, 7.5, 0.3, 1.55, 2.5, "barracks")
	on_round(ARCH_GLASS, BC, r, 67.5, 0.9, 1.6)
	on_round(ARCH_GLASS, BC, r, -52.5, 0.9, 1.6)
	if lod == 0:
		on_round(IVY_, BC, r + 0.05, 37.5, 0.0, 1.9, 4.2)
		on_round(IVY_, BC, r + 0.05, -82.5, 0.0, 1.8, 3.6)
		at_place(BC.x + 2.95, BC.y + 0.38, 90, func() -> void: door_steps(room(-1, 1, -1, 0)[0], 1.0, 1.7, 0.35, 2))
	for a: float in [30.0, 110.0, 270.0, 350.0]:
		on_round(LANCET, TC, 1.74, a, 11.2, 0.62, 1.6, "keep")
	for a: float in [30.0, 270.0]:
		on_round(LANCET, TC, 1.74, a, 6.8, 0.5, 1.3, "keep")


func _yard() -> void:
	on_land(4, func() -> void:
		street_lamp(-6.6, 5.2, 4.3, Vector3(0.3, 0, 0.6))
		barrel(Vector3(-7.0, -0.2, 3.4), 0.42, 1.2)
		tuft(-5.4, 0, 5.4, 1.1))
	on_land(3, func() -> void:
		barrel(Vector3(1.0, -0.2, 6.0), 0.5, 1.4)
		barrel(Vector3(2.2, -0.2, 5.6), 0.5, 1.4)
		at_place(4.4, 6.0, -20, func() -> void: ruin(2.4, 1.1, 3))
		if lod == 0:
			crate(-0.2, 5.6, 0.0, 0.45)
			timber(Vector3(1.0, 0.05, 7.2), Vector3(3.0, 0.05, 6.7), 0.2)
		tuft(7.2, 0, 3.8, 1.2))
	on_land(2, func() -> void:
		barrel(Vector3(2.6, -0.2, -4.4), 0.5, 1.4)
		if lod == 0:
			crate(3.7, -4.6, 0.0, 0.45)
			crate(1.2, -6.8, 0.0, 0.45)
		tuft(5.8, 0, -4.0, 1.2))
