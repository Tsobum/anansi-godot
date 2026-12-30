extends KeepParts
## Keep: a tall stone house with an overhanging timber storey under blue slates, a round stair turret behind and a gate with a portcullis.

const X0 := -7.6
const X1 := 7.4
const Z0 := -6.6
const Z1 := 7.8
const TOP := 15.5      # end of the stone


func layout() -> void:
	begin_keeps()
	var f := square_tower(X0, X1, Z0, Z1, 0, TOP - 0.9)
	_timber(f)
	_turret()
	if lod < 2:
		_front(f)
		_sides(f)


func _timber(f: Array[Dictionary]) -> void:
	var o := 0.95
	var g := room(X0 - o, X1 + o, Z0 - o, Z1 + o)
	for i in 4:
		if lod == 2:
			poly("", "plain", [P(g[i], 0, TOP, 0), P(g[i], g[i].len, TOP, 0), P(g[i], g[i].len, TOP + 4.6, 0), P(g[i], 0, TOP + 4.6, 0)], g[i].n, Color("c9b48e"))
			continue
		band(WOOD_CORBELS, [P(f[i], 0, TOP - 1.7, 0.03), P(f[i], f[i].len, TOP - 1.7, 0.03), P(g[i], g[i].len, TOP, 0), P(g[i], 0, TOP, 0)], f[i].n + Vector3.DOWN * 0.4, 7.5)
		band(FRAMED, [P(g[i], 0, TOP, 0), P(g[i], g[i].len, TOP, 0), P(g[i], g[i].len, TOP + 4.6, 0), P(g[i], 0, TOP + 4.6, 0)], g[i].n, 5.6)
	if lod < 2:      # the right side's far half steps out a little more
		var j := room(X1 + o, X1 + o + 0.8, Z0 - o, 0.8)
		for i: int in [0, 1, 2]:
			if i == 1:
				band(FRAMED, [P(j[i], 0, TOP + 0.3, 0), P(j[i], j[i].len, TOP + 0.3, 0), P(j[i], j[i].len, TOP + 4.4, 0), P(j[i], 0, TOP + 4.4, 0)], j[i].n, 4.6)
			else:
				poly("", "plain", [P(j[i], 0, TOP + 0.3, 0), P(j[i], 0.8, TOP + 0.3, 0), P(j[i], 0.8, TOP + 4.4, 0), P(j[i], 0, TOP + 4.4, 0)], j[i].n, OAK_B)
		poly("", "plain", [P(j[1], 0, TOP + 0.3, 0), P(j[1], j[1].len, TOP + 0.3, 0), P(j[1], j[1].len, TOP - 0.9, -1.5), P(j[1], 0, TOP - 0.9, -1.5)], Vector3(1, -1, 0), OAK_B.darkened(0.2))
	var e := o + 1.1
	hipped(X0 - e, X1 + e, Z0 - e, Z1 + e, TOP + 4.5, 10.2, true, 2.6)
	# Dormers on every slope
	for d: Array in [[-3.4, Z1 - 0.6, 0.0], [3.2, Z1 - 0.6, 0.0], [X1 - 0.6, 3.2, 90.0], [X1 - 0.6, -3.0, 90.0], [3.0, Z0 + 0.6, 180.0], [X0 + 0.6, 1.0, 270.0]]:
		at_place(d[0], d[1], d[2], func() -> void: slate_dormer(2.1, TOP + 6.6, 1.9, 2.4))
	# Two chimneys
	for c: Array in [[4.6, 3.6, TOP + 14.0], [-3.8, -3.6, TOP + 14.6]]:
		if lod == 2:
			block("plain", c[0] - 0.9, c[0] + 0.9, TOP + 7, c[2], c[1] - 0.7, c[1] + 0.7, LIME_T, LIME_T)
			continue
		for g_ in room(c[0] - 1.0, c[0] + 1.0, c[1] - 0.75, c[1] + 0.75):
			c_(part_of(LIMESTONE, 0.0, 0.3), [P(g_, 0, TOP + 7, 0), P(g_, g_.len, TOP + 7, 0), P(g_, g_.len, c[2], 0), P(g_, 0, c[2], 0)], g_.n, true)
		block("plain", c[0] - 1.2, c[0] + 1.2, c[2], c[2] + 0.45, c[1] - 0.95, c[1] + 0.95, LIME_T, LIME_T.lightened(0.2))
		for s: float in [-0.5, 0.5]:
			pole(Vector3(c[0] + s, c[2] + 0.4, c[1]), Vector3(c[0] + s, c[2] + 1.5, c[1]), 0.36, 0.3, 5 if lod == 0 else 3, Color("b56a45"), true)
	pennant(Vector3(X0 - e + 0.5, TOP + 4.4, Z1 + e - 0.5), 7.0, 5.6, 0.0)
	pennant(Vector3(X1 + e - 0.5, TOP + 4.4, Z0 - e + 0.5), 7.0, 3.0, 0.0)


## Stair turret at the back.
func _turret() -> void:
	var c := Vector2(-3.4, -8.3)
	var r := 2.5
	var n := sides(10, 6, 4)
	round_tower(c, r, 0.0, 22.6, n)
	if lod < 2:
		hoop(c, r, 21.8, r + 0.35, 22.4, n, Rect2(), 1, true, LIME_T, 22.5, 382.5)
		for k: Array in [[270.0, 4.0], [234.0, 8.5], [306.0, 12.0], [270.0, 17.5]]:
			on_cone(LANCET, c, Vector2(r, r), n, k[0], 1.1, k[1], k[1] + 2.6, "keep")
	round_roof(c, [[r + 0.7, 22.3], [r * 0.62, 26.0], [0.0, 31.0]] if lod == 0 else [[r + 0.7, 22.3], [0.0, 31.0]], n, Rect2(352, 32, 50, 96), "keepsolid", Color.WHITE, 22.5)
	lead_point(Vector3(c.x, 30.6, c.y), 2.4)
	if lod == 0:      # weathervane
		pole(Vector3(c.x - 0.9, 32.4, c.y), Vector3(c.x + 0.9, 32.4, c.y), 0.06, 0.06, 3, IRON)
		c_(part_of(PENNANT, 0.6, 1.0), [Vector3(c.x + 0.2, 32.1, c.y), Vector3(c.x + 1.3, 32.1, c.y), Vector3(c.x + 1.3, 32.8, c.y), Vector3(c.x + 0.2, 32.8, c.y)], Vector3(0, 0, 1), false, true)


func _front(f: Array[Dictionary]) -> void:
	on_c(PORTCULLIS, f[0], 7.8, 0.0, 6.2)
	if lod == 0:      # the arch stands out of the wall
		for s: float in [-1.0, 1.0]:
			box("", "plain", f[0], 7.8 + 2.35 * s - 0.45, 7.8 + 2.35 * s + 0.45, -0.5, 2.6, 0.0, 0.4, LIME_T)
	for u: float in [2.6, 7.6, 12.4]:
		on_c(LANCET, f[0], u, 9.4, 1.25)
	on_c(LANCET, f[0], 2.6, 3.6, 1.25)
	on_c(LANCET, f[0], 12.4, 3.6, 1.25)
	banner(CHEVRON_CLOTH, f[0], 5.1, 13.4)
	banner(SUN_CLOTH, f[0], 10.1, 13.4)
	stepped_pier(f[0], 0.75, 7.0)
	stepped_pier(f[0], f[0].len - 0.75, 7.0)


func _sides(f: Array[Dictionary]) -> void:
	# Right: an oriel under slates, a small door, buttresses
	stepped_pier(f[1], 0.75, 7.0)
	stepped_pier(f[1], f[1].len - 0.75, 7.0)
	var a := 6.4
	var b_ := 9.0
	var o := 1.5
	var g := room(X1, X1 + o, Z1 - b_, Z1 - a)
	for i: int in [0, 1, 2]:
		c_(part_of(LIMESTONE, 0.0, 0.3), [P(g[i], 0, 6.6, 0), P(g[i], g[i].len, 6.6, 0), P(g[i], g[i].len, 10.2, 0), P(g[i], 0, 10.2, 0)], g[i].n, true)
	on_c(LANCET, g[1], 1.3, 7.2, 0.95)
	poly("", "plain", [P(f[1], a, 6.6, o), P(f[1], b_, 6.6, o), P(f[1], b_ - 0.4, 5.0, 0), P(f[1], a + 0.4, 5.0, 0)], Vector3(1, -1, 0), LIME_T.darkened(0.15))
	for s: float in [a, b_]:
		poly("", "plain", [P(f[1], s, 6.6, 0), P(f[1], s, 6.6, o), P(f[1], s + (0.4 if s == a else -0.4), 5.0, 0)], f[1].u * (-1.0 if s == a else 1.0), LIME_T.darkened(0.1))
		poly("", "plain", [P(f[1], s, 10.2, 0), P(f[1], s, 10.2, o), P(f[1], s, 11.9, 0)], f[1].u * (-1.0 if s == a else 1.0), LIME_T)
	c_(Rect2(KEEP_SLATE.position, Vector2(80, 60)), [P(f[1], a - 0.3, 10.0, o + 0.35), P(f[1], b_ + 0.3, 10.0, o + 0.35), P(f[1], b_ + 0.3, 12.1, 0.05), P(f[1], a - 0.3, 12.1, 0.05)], Vector3(1, 1, 0), true)
	on_c(PLANK_DOOR, f[1], 4.2, 0.0, 2.7)
	on_c(BARRED_LIGHT, f[1], 11.4, 3.4, 1.7)
	on_c(PAIR, f[1], 4.0, 8.4, 2.4)
	on_c(LANCET, f[1], 11.4, 8.8, 1.25)
	ivy(f[1], 13.0, 0.0, 8.0, 0.8, 7)
	# Back, beside the turret
	stepped_pier(f[2], 0.75, 7.0)
	stepped_pier(f[2], f[2].len - 0.75, 7.0)
	on_c(PLANK_DOOR, f[2], 4.4, 0.0, 2.7)
	on_c(PAIR, f[2], 4.4, 8.4, 2.4)
	on_c(LANCET, f[2], 7.0, 4.2, 1.2)
	on_c(LANCET, f[2], 14.0, 8.6, 1.2)
	# Left
	stepped_pier(f[3], 0.75, 7.0)
	stepped_pier(f[3], f[3].len - 0.75, 7.0)
	stepped_pier(f[3], 7.2, 8.6)
	on_c(BARRED_LIGHT, f[3], 3.8, 2.6, 1.7)
	on_c(PLANK_DOOR, f[3], 10.6, 0.0, 2.7)
	on_c(LANCET, f[3], 3.8, 8.8, 1.25)
	on_c(PAIR, f[3], 10.6, 8.6, 2.4)
	ivy(f[3], 13.0, 0.0, 9.0, 0.8, 7)
	on_land(3, func() -> void:
		barrel(Vector3(X1 + 1.0, -0.2, 1.2), 0.7, 2.0)
		barrel(Vector3(X1 + 1.1, -0.2, -0.4), 0.55, 1.7))
	on_land(2, func() -> void:
		crate(X1 + 1.1, -3.6, -0.1, 0.7))
