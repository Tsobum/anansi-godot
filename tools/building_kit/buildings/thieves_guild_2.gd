extends GuildParts
## Thieves' Guild: a large corner house, long shut by the look of it. Every window is nailed up; a covered gallery hangs over the front door.

const MAIN_: Array[Vector2] = [Vector2(4.3, 8.4), Vector2(3.0, 10.4), Vector2(0, 16.6)]
const SIDE_: Array[Vector2] = [Vector2(3.3, 8.6), Vector2(2.3, 10.2), Vector2(0, 14.6)]
const LEFT_: Array[Vector2] = [Vector2(2.6, 7.2), Vector2(1.7, 8.7), Vector2(0, 12.3)]
const BACK_: Array[Vector2] = [Vector2(3.4, 7.9), Vector2(2.2, 9.6), Vector2(0, 13.0)]
const MX := 0.9
const SZ := -3.5
const LX := -5.2
const Y1 := 3.3      # top of the stone
const Y2 := 6.1
const Y3 := 9.0


func layout() -> void:
	begin_keeps()
	_main()
	_side()
	_left()
	_gallery()
	_yard()


func _stone(f: Array[Dictionary], y: float, on: Array = [0, 1, 2, 3]) -> void:
	for i: int in on:
		rough(f[i], 0.0, y)
		if lod == 0:
			for u: float in [0.0, f[i].len]:      # corner stones
				var s := 0.42 if u == 0.0 else -0.42
				for k in 3:
					var e: float = s * (1.0 if k % 2 == 0 else 0.7)
					poly("", "plain", [P(f[i], u, y * k / 3.0, 0.05), P(f[i], u + e, y * k / 3.0, 0.05), P(f[i], u + e, y * (k + 0.92) / 3.0, 0.05), P(f[i], u, y * (k + 0.92) / 3.0, 0.05)], f[i].n, LIME_T.darkened(0.12 + 0.07 * (k % 2)))


func _main() -> void:
	var g := room(MX - 3.2, MX + 3.2, -6.2, 3.0)
	_stone(g, Y1)
	var a := room(MX - 3.4, MX + 3.4, -6.35, 3.2)
	storeys(a, Y1, Y2, ST_BOARD)
	brackets(a, Y1, [0, 1, 2], 0.2)
	var b_ := room(MX - 3.5, MX + 3.5, -6.5, 3.35)
	storeys(b_, Y2, Y3, ST_BOARD)
	for i: int in [0, 2]:
		under_bow(BOARD_GABLE, "guildsolid", b_[i], MAIN_, Y3, 0.28, Color.WHITE, FRAME_F)
	prow(MAIN_, MX, -6.75, 4.0, 0.6, RED_TILES, RED_G, [-1.0, 1.0], 0.46)
	if lod == 0:
		for i: int in [0, 1, 2]:
			timber(P(b_[i], -0.1, Y2, 0.04), P(b_[i], b_[i].len + 0.1, Y2, 0.04), 0.36)
		for i: int in [0, 2]:
			timber(P(b_[i], -0.4, Y3, 0.1), P(b_[i], b_[i].len + 0.4, Y3, 0.1), 0.4, true)
			for u: float in [0.12, b_[i].len - 0.12]:
				timber(P(b_[i], u, 7.4, 0.0), P(b_[i], u, 9.2, 0.75), 0.28)
			timber(P(b_[i], b_[i].len / 2, 13.2, 1.1), P(b_[i], b_[i].len / 2, 16.8, 1.1), 0.26)
	spike(Vector3(MX, 16.7, 4.3), 2.4)
	spike(Vector3(MX, 16.7, -7.0), 2.2)
	stack(MX + 1.2, -2.1, 12.5, 18.2, 0.62)
	clay_pots(MX + 1.2, -2.1, 18.2)
	at_place(MX + 3.45, 0.7, 90, func() -> void: guild_dormer(1.9, 9.3, 11.3, 13.0, 2.4, SLIM_BOARDS, RED_TILES, RED_G, 1.4))
	on_roof(HOLE_A, MAIN_, MX, false, 1.0, 1, 1.6, 0.62, 1.4)
	on_roof(HOLE_B, MAIN_, MX, false, 1.0, 1, 2.9, 0.12, 1.2)
	on_roof(HOLE_A, MAIN_, MX, false, -1.0, 1, 1.0, 0.5, 1.5)
	on_roof(MOSS_CUT, MAIN_, MX, false, 1.0, 0, 2.4, 0.3, 2.3)
	on_roof(MOSS_CUT, MAIN_, MX, false, -1.0, 1, 2.6, 0.2, 2.6)
	if lod < 2:
		at_place(MX - 3.45, 2.0, -90, func() -> void: guild_dormer(1.5, 9.4, 11.2, 12.7, 2.4, SLIM_BOARDS, RED_TILES, RED_G, 1.2))
	if lod == 0:      # ends of the rafters under the eaves
		for k in 9:
			for q: float in [-1.0, 1.0]:
				var z := -6.0 + 1.15 * k
				timber(Vector3(MX + 3.5 * q, 8.9, z), Vector3(MX + 4.15 * q, 8.3, z), 0.2)
	# Doors and windows of the stone floor
	on_u(NAILED_DOOR, g[1], 1.55, 0.55, 1.6)
	door_steps(g[1], 1.55, 2.0, 0.6, 3)
	on_u(ARCH_BOARDS, g[1], 3.35, 0.9, 1.3)
	wall_lamp(g[1], 2.5, 2.0)
	on_u(NAILED_DOOR, g[2], 4.6, 0.55, 1.6)
	door_steps(g[2], 4.6, 1.8, 0.6, 1)
	on_u(ARCH_BOARDS, g[2], 1.7, 0.9, 1.35)


## The wing across, whose gable looks to the right.
func _side() -> void:
	var g := room(MX + 3.0, 6.7, SZ - 2.3, SZ + 2.3)
	_stone(g, Y1)
	var a := room(MX + 3.0, 6.85, SZ - 2.45, SZ + 2.45)
	storeys(a, Y1, Y2, ST_BOARD, [0, 1, 2])
	brackets(a, Y1, [0, 1, 2], 0.2)
	storeys(a, Y2, 9.1, ST_BOARD, [0, 1, 2])
	if lod == 0:
		for i: int in [0, 1, 2]:
			timber(P(a[i], -0.05, Y2, 0.05), P(a[i], a[i].len + 0.05, Y2, 0.05), 0.34)
	at_place(0.0, SZ, 90, func() -> void: cross_gable(2.45, MX, 6.85, 9.1, SIDE_, BOARD_GABLE, RED_TILES, RED_G, 0.2, 0.38, 0.45))
	spike(Vector3(7.3, 14.7, SZ), 2.2)
	on_u(NAILED_DOOR, g[1], 2.3, 0.55, 1.6)
	door_steps(g[1], 2.3, 1.9, 0.6, 1)
	on_u(ARCH_BOARDS, g[2], 1.4, 0.9, 1.3)


## The narrow wing at the left and the roof that joins it to the house.
func _left() -> void:
	var g := room(LX - 1.6, LX + 1.6, -4.7, 2.2)
	_stone(g, 3.0)
	var a := room(LX - 1.8, LX + 1.8, -4.9, 2.4)
	storeys(a, 3.0, 5.4, ST_BOARD)
	storeys(a, 5.4, 7.8, ST_BOARD)
	brackets(a, 3.0, [0, 2, 3], 0.2)
	for i: int in [0, 2]:
		under_bow(POST_GABLE, "guildsolid", a[i], LEFT_, 7.8, 0.25, Color.WHITE, FRAME_F)
		if lod == 0:
			timber(P(a[i], -0.1, 7.8, 0.08), P(a[i], a[i].len + 0.1, 7.8, 0.08), 0.32)
			timber(P(a[i], -0.1, 5.4, 0.05), P(a[i], a[i].len + 0.1, 5.4, 0.05), 0.3)
	prow(LEFT_, LX, -5.4, 2.9, 0.25, RED_TILES, RED_G, [-1.0, 1.0], 0.34)
	on_roof(HOLE_B, LEFT_, LX, false, -1.0, 1, 0.6, 0.45, 1.2)
	on_roof(MOSS_CUT, LEFT_, LX, false, -1.0, 0, -2.6, 0.5, 2.0)
	spike(Vector3(LX, 12.4, 2.9), 1.9)
	spike(Vector3(LX, 12.4, -5.4), 1.9)
	# Between the two
	var c := room(LX + 1.5, MX - 3.2, -4.4, 1.3)
	_stone(c, 3.0, [0, 2])
	storeys(c, 3.0, 5.7, ST_BOARD, [0, 2])
	storeys(c, 5.7, 8.4, ST_BOARD, [0, 2])
	at_place(0.0, -1.55, 90, func() -> void: prow(BACK_, 0.0, LX, MX, 0.0, RED_TILES, RED_G, [], 0.3))
	at_place(-3.3, 0.9, 0, func() -> void: guild_dormer(1.3, 8.6, 10.2, 11.6, 1.6, SLIM_BOARDS, RED_TILES, RED_G, 1.2))
	at_place(-3.0, -4.0, 180, func() -> void: guild_dormer(1.3, 8.6, 10.2, 11.6, 1.6, SLIM_BOARDS, RED_TILES, RED_G, 1.2))
	on_u(NAILED_DOOR, g[0], 1.6, 0.5, 1.45)
	door_steps(g[0], 1.6, 1.7, 0.55, 2)
	on_u(ARCH_BOARDS, g[3], 1.8, 0.8, 1.3)
	on_u(ARCH_BOARDS, g[3], 5.0, 0.8, 1.3)
	on_u(ARCH_BOARDS, g[2], 1.6, 0.8, 1.3)
	creeper(g[3], 3.4, 0.0, 1.8, 0.25)


## Covered gallery over the front door.
func _gallery() -> void:
	var x0 := -3.4
	var x1 := 3.0
	var z0 := 3.0
	var z1 := 6.4
	var g := room(x0 + 0.3, x1 - 0.3, z0, z1 - 0.35)
	_stone(g, Y1 - 0.3, [0, 1, 3])
	on_u(NAILED_DOOR, g[0], 1.9, 0.5, 1.75)
	door_steps(g[0], 1.9, 2.4, 0.55, 3)
	on_u(ARCH_BOARDS, g[0], 4.4, 0.8, 1.4)
	on_u(ARCH_BOARDS, g[1], 1.6, 0.8, 1.4)
	on_u(ARCH_BOARDS, g[3], 1.6, 0.8, 1.4)
	var r := room(x0, x1, z0, z1)
	var y := Y1 + 0.1
	brackets(r, y, [0, 1, 3], 0.35)
	poly("", "wood" if lod < 2 else "plain", [Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0)], Vector3.UP, TIMBER_L if lod < 2 else TIMBER, [Vector2(0, 0), Vector2(1.2, 0), Vector2(1.2, 0.8), Vector2(0, 0.8)])
	var top := 6.5
	if lod < 2:
		for v: Array in [[r[0], 3], [r[1], 2], [r[3], 2]]:
			var f: Dictionary = v[0]
			for k: int in v[1] + 1:
				if f != r[0] and ((k == 0) == (f == r[1])):
					continue      # the corners belong to the front
				var u: float = clampf(f.len * k / v[1], 0.14, f.len - 0.14)
				timber(P(f, u, y, -0.12), P(f, u, top, -0.12), 0.26)
				if lod == 0:
					for s: float in [-0.75, 0.75]:
						if u + s > 0.0 and u + s < f.len:
							timber(P(f, u, top - 0.85, -0.12), P(f, u + s, top - 0.05, -0.12), 0.18)
			rail_u(P(f, 0.1, y + 0.1, -0.1), P(f, f.len - 0.1, y + 0.1, -0.1), 1.05)
	if lod == 0:
		for i: int in [0, 1, 3]:
			timber(P(r[i], 0, top, -0.12), P(r[i], r[i].len, top, -0.12), 0.3)
	# Roof with three slopes, leaning on the house
	var o := 0.5
	var c := [Vector3(x0 - o, top, z1 + o), Vector3(x1 + o, top, z1 + o), Vector3(x1 + o, top, 3.3), Vector3(x0 - o, top, 3.3)]
	var a := Vector3(x0 + 1.5, 8.5, 3.36)
	var e := Vector3(x1 - 1.5, 8.5, 3.36)
	for v: Array in [[c[0], c[1], e, a, Vector3(0, 1, 1)], [c[1], c[2], e, e, Vector3(1, 1, 0)], [c[3], c[0], a, a, Vector3(-1, 1, 0)]]:
		if lod == 2:
			poly("", "plain", v.slice(0, 4), v[4], RED_G)
		elif v[2] == v[3]:
			var q := RED_TILES
			var m := Rect2((q.position + Vector2.ONE) / 512.0, Vector2(0.24, 0.2))
			poly("", "guildsolid", [v[0], v[1], v[2]], v[4], Color.WHITE, [Vector2(m.position.x, m.end.y), m.end, Vector2(m.end.x if v[4].x > 0.0 else m.position.x, m.position.y)])
		else:
			laid(RED_TILES, "guildsolid", v.slice(0, 4), v[4], 5.0, Color.WHITE, RED_G)
	if lod == 0:
		var d := Vector3(0, -0.2, 0)
		for i: Array in [[0, 1], [1, 2], [3, 0]]:
			poly("", "plain", [c[i[0]], c[i[1]], c[i[1]] + d, c[i[0]] + d], c[i[0]] + c[i[1]] - a - e, RED_G.darkened(0.25))
		poly("", "plain", c.map(func(v: Vector3) -> Vector3: return v + d), Vector3.DOWN, BEAM_C.darkened(0.4))
		pole(c[0], a, 0.13, 0.13, 3, RED_G.lightened(0.12))
		pole(c[1], e, 0.13, 0.13, 3, RED_G.lightened(0.12))
		var up: Vector3 = (a - c[0]).cross(e - a).normalized()
		up = up if up.y > 0.0 else -up
		var h := Vector3(0.6, top + 0.8, 0)
		h.z = lerpf(z1 + o, 3.36, 0.8 / 2.0)
		var w := Vector3(0.95, 0, 0)
		var s := (Vector3(0, 8.5, 3.36) - Vector3(0, top, z1 + o)).normalized() * 0.6
		pic(HOLE_A, [h - w - s + up * 0.07, h + w - s + up * 0.07, h + w + s + up * 0.07, h - w + s + up * 0.07], up, false, "keep")
		var t := h + Vector3(-2.3, 0.1, 0)
		pic(MOSS_CUT, [t - w - s + up * 0.08, t + w - s + up * 0.08, t + w + s + up * 0.08, t - w + s + up * 0.08], up, false, "keep")


func _yard() -> void:
	on_land(3, func() -> void:
		tuft(3.5, 0, 6.2, 1.2)
		tuft(5.2, 0, 4.0, 1.0)
		litter(4.7, 5.2)
		if lod == 0:
			timber(Vector3(5.2, -0.1, -0.2), Vector3(4.2, 2.0, -0.4), 0.22))
	on_land(4, func() -> void:
		tuft(-4.2, 0, 4.0, 1.2)
		tuft(-7.2, 0, 3.2, 1.1)
		barrel(Vector3(-4.3, -0.2, 6.2), 0.5, 1.4))
	on_land(1, func() -> void:
		barrel(Vector3(-3.4, -0.2, -5.6), 0.5, 1.4)
		barrel(Vector3(-4.6, -0.2, -6.0), 0.5, 1.4)
		if lod == 0:
			crate(-6.2, -5.9, 0.0, 0.5))
	on_land(2, func() -> void: tuft(7.3, 0, -1.2, 1.1))
