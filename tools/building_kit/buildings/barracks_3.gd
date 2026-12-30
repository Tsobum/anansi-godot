extends BarracksParts
## Garrison: a small castle. A square keep at the back, a round turret on its shoulder, a half-timbered house, a range with a
## terrace, and low walls with a corner tower around a yard. No ground of its own.

const G := GREY_WALL
const K := 15.6          # top of the keep's wall
const QUOIN := Color(0.80, 0.80, 0.78)


func layout() -> void:
	free = true
	var fine := lod == 0
	_keep(fine)
	_turret()
	_house(fine)
	_range(fine)
	_walls(fine)
	if lod < 2:
		_stairs(fine)
		_things(fine)


func _keep(fine: bool) -> void:
	var f := room(-7.2, -1.6, -7.2, -1.6)
	for i in 4:
		mason(f[i], 0 if i > 1 or lod == 2 else 2.0, K, G)
		corner(f[i], 0 if i > 1 else 5.0, K - 0.7, QUOIN)
	battlement(-7.2, -1.6, -7.2, -1.6, K, 1.0, [4, 4, 4, 4], G)
	if lod == 2:
		return
	for i in 4:
		for u: float in [1.6, 4.0]:
			if i == 1 and u > 3.0:
				continue
			on_m(ARROW_WINDOW, f[i], u, 1.05, 12.0, 13.9)
		if i > 1:
			for u: float in [1.6, 4.0]:
				on_m(ARROW_WINDOW, f[i], u, 1.05, 6.3, 8.2)
			on_m(ARROW_WINDOW, f[i], 2.8, 0.8, 9.3, 10.8)
			on_m(ARROW_WINDOW, f[i], 2.8, 0.8, 3.2, 4.7)
	# Props at the outer corner
	prop_(f[2], 5.0, 4.4, 0.8, 0.75)
	prop_(f[2], 0.6, 4.4, 0.8, 0.75)
	prop_(f[3], 0.6, 4.4, 0.8, 0.75)
	prop_(f[3], 5.0, 4.4, 0.8, 0.75)
	ivy(f[2], 4.1, 0.0, 9.6, 1.0, 7)
	ivy(f[3], 1.6, 0.0, 8.6, 1.0, 7)
	ivy(f[1], 0.7, 4.0, 11.0, 0.6, 6)
	# Weapons on the roof, along the back
	rack(SPEARS, -5.6, -6.75, 0, 2.3, 2.7, K + 0.15)
	rack(BLADES, -3.2, -6.7, 0, 2.2, 1.7, K + 0.15)
	rack(AXES, -6.8, -4.3, 90, 2.0, 2.6, K + 0.15)
	if fine:
		barrel(Vector3(-2.2, K + 0.15, -5.0), 0.35, 1.1)
	flag_(Vector3(-6.9, K + 0.2, -1.9), 6.0, FLAG_GREEN, 4.2)


func _turret() -> void:
	var c := Vector2(-0.3, -5.6)
	var n := 8 if lod == 0 else 6 if lod == 1 else 4
	var r := 1.5
	for i in n:
		var a := polar(c, r, 360.0 * i / n + 22.5)
		var b_ := polar(c, r, 360.0 * (i + 1) / n + 22.5)
		var f := frame(Vector2(b_.x, b_.z), Vector2(a.x, a.z), c)
		mason(f, 5.8, 16.4, Color(0.98, 0.97, 0.93))
		if lod == 0 and i in [0, 1, 6, 7]:
			on_m(ARROW_WINDOW, f, f.len / 2, 0.8, 13.4, 15.0)
	if lod == 0:
		round_roof(c, [[r + 0.02, 9.6], [r + 0.3, 10.0], [r + 0.3, 10.5], [r + 0.02, 10.6]], n, BOARDS, "villasolid", Color(0.9, 0.75, 0.62), 22.5)
	round_roof(c, [[r + 0.55, 16.2], [r * 0.62, 18.7], [0.0, 22.6]] if lod == 0 else [[r + 0.55, 16.2], [0.0, 22.6]], n, MIXED_SLATE, "barrackssolid", Color.WHITE, 22.5)
	flag_(Vector3(c.x, 22.2, c.y), 3.0, FLAG_RED, 4.0)


func _house(fine: bool) -> void:
	var s := room(-7.0, -2.6, -1.6, 5.4)
	for i: int in [0, 1, 3]:
		mason(s[i], 0, 3.4, Color(0.98, 0.95, 0.88))
	corner(s[0], 0, 3.4, QUOIN)
	corner(s[3], 0, 3.4, QUOIN, true, false)
	var w := storey(-7.4, -2.2, -1.6, 5.9, 3.4, 6.9, ["BLB", "LBL", "", "LBL"])
	if lod < 2:
		gable(LIT_GABLE, "barrackssolid", w[0], 6.9, 12.2)
	else:
		poly("", "plain", [P(w[0], 0, 6.9, 0), P(w[0], w[0].len, 6.9, 0), P(w[0], w[0].len / 2, 12.2, 0)], w[0].n, Color("c4ab86"))
	pitched(-7.4, -2.2, -1.6, 5.9, 6.9, 12.2, false, "shingles", Color.WHITE, 0.5, [1.0], OAK_B)
	stack(-5.5, 1.0, 8.6, 13.6, 0.6)
	if lod == 2:
		return
	at_place(-2.75, 3.9, 90, func() -> void: small_dormer(1.7, 7.7, 9.0, 10.2, 1.3))
	at_place(-2.75, 0.8, 90, func() -> void: small_dormer(1.7, 7.7, 9.0, 10.2, 1.3))
	at_place(-6.85, 3.9, 270, func() -> void: small_dormer(1.7, 7.7, 9.0, 10.2, 1.3))
	for q: float in [1.0, -1.0]:     # iron cresting, seen from both sides
		m_(CRESTING, [Vector3(-4.8, 12.2, 6.3), Vector3(-4.8, 12.2, 2.35), Vector3(-4.8, 13.2, 2.35), Vector3(-4.8, 13.2, 6.3)], Vector3(q, 0, 0))
		m_(CRESTING, [Vector3(-4.8, 12.2, 2.35), Vector3(-4.8, 12.2, -1.6), Vector3(-4.8, 13.2, -1.6), Vector3(-4.8, 13.2, 2.35)], Vector3(q, 0, 0))
	on_m(STRAP_DOOR, s[1], 1.9, 1.8, 0.0, 2.9, 0.06)
	on_m(ARROW_WINDOW, s[1], 4.0, 0.8, 1.2, 2.7)
	on_m(SMALL_WINDOW, s[0], 2.2, 1.1, 1.0, 2.6)
	on_m(SMALL_WINDOW, s[3], 1.6, 1.1, 1.0, 2.6)
	on_m(STRAP_DOOR, s[3], 4.6, 1.8, 0.0, 2.9, 0.06)
	# Bay in the gable end
	storey(-5.7, -3.9, 5.9, 6.5, 3.9, 6.1, ["L", "B", "", "B"])
	lean(SMALL_TILES, Vector3(-5.95, 6.0, 6.85), Vector3(-3.65, 6.0, 6.85), Vector3(-3.65, 7.0, 5.9), Vector3(-5.95, 7.0, 5.9), OAK_B, "granarysolid")
	if fine:
		lamp(P(s[1], 3.1, 2.2, 0.35))
		for u: float in [0.4, 3.5, 6.6]:
			pole(P(s[1], u, 2.5, 0.0), P(s[1], u, 3.4, 0.36), 0.1, 0.1, 3, OAK_B)
			pole(P(s[3], u, 2.5, 0.0), P(s[3], u, 3.4, 0.36), 0.1, 0.1, 3, OAK_B)


func _range(fine: bool) -> void:
	# From the keep to the right corner, then a block that comes forward
	var a := room(-1.6, 3.4, -7.0, -3.4)
	var b_ := room(3.4, 7.2, -7.0, -0.8)
	mason(a[0], 0, 6.2, G)
	mason(a[2], 0, 6.2, G)
	for i: int in [0, 1, 2]:
		mason(b_[i], 0, 6.2, G)
	mason(b_[3], 0, 6.2, G, b_[3].len - 2.6 if lod == 0 else 0.0)
	corner(b_[0], 0, 5.5, QUOIN)
	corner(b_[1], 0, 5.5, QUOIN)
	corner(b_[2], 0, 5.5, QUOIN, true, false)
	battlement(3.4, 7.2, -7.0, -0.8, 6.2, 0.9, [3, 4, 2, 0], G, [0, 1, 2])
	battlement(-1.6, 3.4, -7.0, -3.4, 6.2, 0.9, [3, 0, 3, 0], G, [0, 2])
	if lod == 2:
		return
	for u: float in [1.4, 4.6]:
		on_m(ARROW_WINDOW, b_[1], u, 0.85, 3.0, 4.6)
	on_m(ARROW_WINDOW, b_[2], 2.0, 0.85, 2.6, 4.2)
	for u: float in [1.0, 3.0]:
		on_m(ARROW_WINDOW, a[2], u, 0.85, 2.6, 4.2)
	on_m(STRAP_DOOR, b_[0], 1.9, 1.9, 0.0, 3.1, 0.06)
	prop_(b_[1], 0.7, 3.4, 0.7, 0.75)
	prop_(b_[1], 3.0, 3.4, 0.7, 0.75)
	ivy(a[2], 2.1, 0.0, 5.2, 0.6, 6)
	ivy(b_[2], 0.8, 0.0, 4.6, 0.5, 6)
	var y := 6.35
	rack(SPEARS, 2.3, -6.45, 0, 2.2, 2.6, y)
	crate(4.6, -6.2, y, 0.5)
	crate(6.2, -5.4, y, 0.5)
	if fine:
		crate(6.3, -4.0, y, 0.42)
		barrel(Vector3(6.4, y, -2.6), 0.45, 1.2)
		barrel(Vector3(6.3, y, -1.5), 0.32, 1.0)
		rack(BLADES, 4.4, -1.4, 20, 1.7, 1.3, y)


func _walls(fine: bool) -> void:
	# Low walls round the yard, with a tower at the front corner
	var t := room(3.7, 7.1, 3.7, 7.1)
	for i in 4:
		mason(t[i], 0, 4.6, G)
	for i: int in [0, 1]:
		corner(t[i], 0, 3.9, QUOIN)
	battlement(3.7, 7.1, 3.7, 7.1, 4.6, 0.8, [3, 3, 3, 3], G, [0, 1, 2, 3], 0.3)
	_wall(Vector2(6.5, 3.7), Vector2(6.5, -0.8), 4)
	_wall(Vector2(1.6, 6.3), Vector2(3.7, 6.3), 2)
	_wall(Vector2(-2.2, 6.3), Vector2(-0.6, 6.3), 1)
	# Gate with a small tiled roof
	if lod == 2:
		block("plain", -0.6, 1.6, 0, 3.4, 5.6, 6.9, plain_colour(G), Color("b4583a"))
		return
	for x: float in [-0.9, 1.1]:
		for f in room(x, x + 0.8, 5.7, 6.9):
			mason(f, 0, 3.2, G)
	var g := frame(Vector2(-0.1, 6.5), Vector2(1.1, 6.5), Vector2.ZERO)
	for s: float in [1.0, -1.0]:
		hall(PLANK_GATE, g if s > 0 else frame(Vector2(1.1, 6.2), Vector2(-0.1, 6.2), Vector2(0, 9)), 0, 1.2, 0.0, 3.1, 0.0, true)
	pitched(-0.9, 1.9, 5.7, 6.9, 3.2, 4.2, true, "shingles", Color.WHITE, 0.3, [-1.0, 1.0], OAK_B)
	on_m(ARROW_WINDOW, t[0], 1.7, 0.85, 1.8, 3.4)
	on_m(ARROW_WINDOW, t[1], 1.7, 0.85, 1.8, 3.4)
	for q: Array in [[t[0], 0.5], [t[0], 2.9], [t[1], 0.5], [t[1], 2.9]]:
		prop_(q[0], q[1], 2.4, 0.6, 0.7)
	if fine:
		rack(BLADES, 5.0, 4.3, 0, 1.8, 1.4, 4.75)
		barrel(Vector3(6.2, 4.75, 4.6), 0.32, 1.0)


func _wall(a: Vector2, b_: Vector2, n: int) -> void:
	var o := frame(a, b_, Vector2.ZERO)
	mason(o, 0, 2.7, G)
	var th := 0.7
	poly("", "plain", [P(o, 0, ROOT, -th), P(o, o.len, ROOT, -th), P(o, o.len, 0, -th), P(o, 0, 0, -th)], -o.n, plain_colour(G))
	if lod < 2:
		m_(part_of(RUBBLE_, 0, minf(1.0, o.len / TILE_W)), [P(o, o.len, 0, -th), P(o, 0, 0, -th), P(o, 0, 2.7, -th), P(o, o.len, 2.7, -th)], -o.n, true, false, G)
	else:
		poly("", "plain", [P(o, 0, 0, -th), P(o, o.len, 0, -th), P(o, o.len, 2.7, -th), P(o, 0, 2.7, -th)], -o.n, plain_colour(G))
	poly("", "plain", [P(o, 0, 2.7, 0), P(o, o.len, 2.7, 0), P(o, o.len, 2.7, -th), P(o, 0, 2.7, -th)], Vector3.UP, GREY_TRIM)
	if lod < 2:
		var p := P(o, 0, 0, -0.22)
		var q := P(o, o.len, 0, -0.22)
		merlons(Vector2(p.x, p.z), Vector2(q.x, q.z), 2.7, n, 0.6, 0.42, GREY_TRIM, 0.56)


func _stairs(fine: bool) -> void:
	# Landing under a small roof at the keep's upper door, and a flight down to the yard
	var y := 5.0
	hall(PLANK_GATE, frame(Vector2(-1.6, -1.8), Vector2(-1.6, -3.2), Vector2(-5, -2)), 0.1, 1.4, y, y + 2.6, 0.06, true)
	block("wood", -1.6, 1.2, y - 0.35, y, -3.4, -1.2, LOG, Color(1.0, 0.84, 0.72), "wood")
	bars(Vector3(1.15, y, -1.25), Vector3(1.15, y, -3.4), Vector3(1, 0, 0), 1.0)
	bars(Vector3(-1.6, y, -1.25), Vector3(-0.3, y, -1.25), Vector3(0, 0, 1), 1.0)
	for x: float in [-1.4, 1.05]:
		leg(x, -1.35, y + 2.6, 0.17)
	if fine:
		pole(Vector3(1.05, y - 1.5, -1.35), Vector3(0.1, y - 0.3, -1.35), 0.11, 0.11, 3, OAK_B)
	lean(SMALL_TILES, Vector3(1.6, y + 2.4, -0.8), Vector3(1.6, y + 2.4, -3.4), Vector3(-1.6, y + 3.9, -3.4), Vector3(-1.6, y + 3.9, -0.8), OAK_B, "granarysolid")
	flight(Vector3(0.45, y, -1.2), Vector3(0, 0, 1), 4.9, 1.4, 9)


func _things(fine: bool) -> void:
	# Yard: an awning at the range, a rack at the house
	var aw := [Vector3(1.6, 2.5, -1.3), Vector3(3.35, 2.5, -1.3), Vector3(3.35, 3.4, -3.35), Vector3(1.6, 3.4, -3.35)]
	m_(STRIPED_CLOTH, aw, Vector3(0, 1, 0.4), false, true)
	leg(1.7, -1.4, 2.6, 0.1)
	leg(3.25, -1.4, 2.6, 0.1)
	rack(SPEARS, -1.6, 3.9, 80, 2.0, 2.6)
	if fine:
		crate(2.5, -2.4, 0.0, 0.5)
		crate(2.9, 1.2, 0.0, 0.5)
		barrel(Vector3(-2.0, 0.0, 0.0), 0.4, 1.1)
		rack(AXES, 5.6, 1.4, 270, 2.0, 2.6)
	on_m(GREEN_BANNER, frame(Vector2(6.5, 3.7), Vector2(6.5, -0.8), Vector2.ZERO), 2.3, 1.3, 0.35, 2.95, 0.1, false, false)
	on_land(4, func() -> void:
		barrel(Vector3(-2.4, -0.2, 7.2), 0.5, 1.5)
		crate(-6.2, 6.9, -0.1, 0.5)
		barrel(Vector3(-4.9, -0.2, 7.2), 0.45, 1.4))
	on_land(3, func() -> void:
		bale(Vector3(2.6, 0, 7.3), 0)
		bale(Vector3(2.5, 0.85, 7.3), 8))
