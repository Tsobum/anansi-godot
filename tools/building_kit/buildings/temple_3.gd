extends ChapelParts
## Temple: a great copper dome over four arms, a tower with bells and a spire, a gatehouse with battlements, an apse with
## flying buttresses, and a paved court with a fountain in the front corner.

const C := Vector2(-1.2, -1.2)
const H := 2.1
const EAVE := 6.0
const TOP := 8.7
const WALL_ := Color(1.08, 1.02, 0.92)
const FLOOR := 0.06


func layout() -> void:
	var fine := lod == 0
	yard(PackedVector2Array([Vector2(-7.7, 2.0), Vector2(-7.7, 5.2), Vector2(-6.6, 6.8), Vector2(-4.6, 7.5), Vector2(3.8, 7.7), Vector2(6.4, 6.8), Vector2(7.6, 4.4), Vector2(7.8, -5.0), Vector2(6.9, -6.4), Vector2(3.8, -7.0), Vector2(-3.6, -7.3), Vector2(-6.0, -5.9), Vector2(-7.6, -3.6)]), FLOOR, "paving" if lod < 2 else "plain", Color(0.98, 0.95, 0.88) if lod < 2 else Color("bdb4a2"), Color("9b917e"))
	if fine:     # lawn behind
		poly("", "plain", [Vector3(-7.5, 0.1, -3.5), Vector3(-5.9, 0.1, -5.7), Vector3(-3.7, 0.1, -7.0), Vector3(-3.6, 0.1, -3.6)], Vector3.UP, LAWN)
	_arms(fine)
	_dome(fine)
	_apse(fine)
	_aisle(fine)
	_tower(fine)
	_gatehouse(fine)
	_court(fine)


func _arms(fine: bool) -> void:
	# front, right, back; the fourth arm ends in the apse
	var x0 := C.x - H
	var x1 := C.x + H
	var z0 := C.y - H
	var z1 := C.y + H
	var a := room(x0, x1, C.y, 4.6)
	var b_ := room(C.x, 4.5, z0, z1)
	var c := room(x0, x1, -6.3, C.y)
	var d := room(-4.4, C.x, z0, z1)
	for q: Array in [[a, 0], [b_, 1], [c, 2]]:
		var k: int = q[1]
		gable_end("stone", q[0][k], DEEP, EAVE, TOP, WALL_)
		on_(ROSE_GLASS, q[0][k], H, 2.3, 4.75 if k == 1 else 4.5, 7.05 if k == 1 else 6.8, 0.07)
		if lod < 2:
			for u: float in [0.05, q[0][k].len - 0.05]:
				var p := P(q[0][k], u, EAVE - 0.6, 0.05)
				pinnacle(p, 2.5, 0.26)
			gold_cross(P(q[0][k], H, TOP + 0.1, 0.1), 1.0)
	for q: Array in [[a, [1, 3]], [b_, [0, 2]], [c, [1, 3]], [d, [0, 2]]]:
		for i: int in q[1]:
			var f: Dictionary = q[0][i]
			wall("stone", f, DEEP, EAVE, WALL_.darkened(0.03))
			if lod == 2:
				continue
			on_wall(PIERCED, f, 0, f.len, EAVE - 0.15, EAVE + 0.65, 0.12, "chapelsolid", true)
			var away: bool = P(f, f.len, 0, 0).distance_to(v3(C, 0)) > P(f, 0, 0, 0).distance_to(v3(C, 0))
			for s: float in [1.1, 2.4]:
				on_(SLIM, f, f.len - s if away else s, 0.75, 4.1, 5.75, 0.05)
	ridged(x0, x1, C.y, 4.6, EAVE, TOP, false, COPPER_ROOF, 0.12, [1.0], PALE, 2)
	ridged(C.x, 4.5, z0, z1, EAVE, TOP, true, COPPER_ROOF, 0.12, [1.0], PALE, 2)
	ridged(x0, x1, -6.3, C.y, EAVE, TOP, false, COPPER_ROOF, 0.12, [-1.0], PALE, 2)
	ridged(-4.4, C.x, z0, z1, EAVE, TOP, true, COPPER_ROOF, 0.12, [], PALE, 1)
	on_(PORTAL, a[0], H, 2.0, FLOOR, 3.1, 0.06)
	# Back arm: portal, tall windows and piers
	on_(PORTAL, c[2], H, 2.2, FLOOR, 3.3, 0.08)
	for i: int in [1, 3]:
		on_(TWO_LIGHTS, c[i], c[i].len / 2 + (0.75 if i == 1 else -0.75), 1.4, 1.2, 3.6, 0.05)
		if lod < 2:
			pier(c[i], c[i].len - 0.25 if i == 3 else 0.25 + 0.0, 4.6)
			pier(c[i], 1.6 if i == 3 else c[i].len - 1.6, 4.6)
	if fine:
		block("plain", x0 + 0.7, x1 - 0.7, DEEP * 0.3, 0.2, -7.0, -6.3, PALE.darkened(0.1), PALE.lightened(0.1))


func _dome(fine: bool) -> void:
	for i in 4 if lod < 2 else 0:
		var c := polar(C, 3.1, 45.0 + 90.0 * i)
		block("plain", c.x - 0.6, c.x + 0.6, DEEP, 6.6, c.z - 0.6, c.z + 0.6, PALE, PALE)
		pole(Vector3(c.x, 6.55, c.z), Vector3(c.x, 7.4, c.z), 1.05, 0.0, 4, COPPER)
	drum(C, 2.95, 5.6, 11.0, 8, "stone", WALL_)
	for i in 8:
		var f := drum_side(C, 2.95, 8, i)
		on_(TWO_LIGHTS, f, f.len / 2, 1.6, 8.1, 10.35, 0.05)
		if lod < 2:
			on_wall(PIERCED, f, -0.12, f.len + 0.12, 10.85, 11.65, 0.28, "chapelsolid", true)
		if fine:
			var c := polar(C, 3.05, 45.0 * i + 22.5)
			pole(c + Vector3(0, 7.8, 0), c + Vector3(0, 10.9, 0), 0.17, 0.17, 4, COPPER.lightened(0.05))
			pole(c + Vector3(0, 11.5, 0) , c + Vector3(0, 12.6, 0), 0.2, 0.0, 4, COPPER)
	ring(C, 2.8, 3.2, 10.6, 10.9, 8, PALE)
	if fine:
		ring(C, 2.9, 3.12, 7.6, 7.8, 8, PALE)
	ribbed(C, 2.9, 10.9, 3.2)
	# Lantern, small dome and the glass ball
	var n := 8 if fine else 5
	ring(C, 0.0, 1.0, 13.95, 14.15, n, PALE)
	for i in n:
		var f := drum_side(C, 0.72, n, i)
		on_wall(SLIM, f, 0, f.len, 14.1, 15.5, 0.0, "chapelsolid")
	ring(C, 0.0, 0.9, 15.45, 15.65, n, PALE)
	round_roof(C, [[0.82, 15.6], [0.66, 16.05], [0.12, 16.4]] if fine else [[0.82, 15.6], [0.12, 16.4]], n, COPPER_DOME, "chapelsolid")
	var o := Vector3(C.x, 16.3, C.y)
	pole(o, o + Vector3(0, 0.7, 0), 0.09, 0.07, 3, GILT)
	var glass_ := Color("a9d8ee")
	for r: Array in ([[0.5, 0.0, 0.62, 0.36], [0.62, 0.36, 1.05, 0.58], [1.05, 0.58, 1.48, 0.36], [1.48, 0.36, 1.6, 0.0]] if fine else [[0.5, 0.0, 1.05, 0.58], [1.05, 0.58, 1.6, 0.0]]):
		pole(o + Vector3(0, r[0], 0), o + Vector3(0, r[2], 0), r[1], r[3], n, glass_.lightened(0.18 if r[2] > 1.1 else 0.0))
	if fine:
		for i in 4:
			var q := polar(O_C, 0.5, 90.0 * i + 45.0)
			pole(o + Vector3(0, 1.05, 0) + q * 0.9, o + Vector3(0, 1.05, 0) + q * 1.35, 0.06, 0.06, 3, GILT, true)


func _apse(fine: bool) -> void:
	var c := Vector2(-4.4, C.y)
	var r := Rect2((COPPER_ROOF.position + Vector2.ONE) / 512.0, (COPPER_ROOF.size - Vector2(2, 2)) / 512.0)
	var n := 5 if lod < 2 else 3
	var w := 180.0 / n
	for i in n:
		var a := 90.0 + w * i
		var z := a + w
		var up := frame(Vector2(polar(c, 2.1, z).x, polar(c, 2.1, z).z), Vector2(polar(c, 2.1, a).x, polar(c, 2.1, a).z), c)
		wall("stone", up, 2.6, EAVE, WALL_)
		poly("", "chapelsolid", [polar(c, 2.25, a, EAVE), polar(c, 2.25, z, EAVE), Vector3(c.x, TOP, c.y)], polar(O_C, 1.0, a + w / 2, 0.8), Color.WHITE, [Vector2(r.position.x, r.end.y), r.end, Vector2(r.get_center().x, r.position.y)])
		# The lower ring
		var low := frame(Vector2(polar(c, 3.05, z).x, polar(c, 3.05, z).z), Vector2(polar(c, 3.05, a).x, polar(c, 3.05, a).z), c)
		wall("stone", low, DEEP, 3.2, WALL_)
		c_(COPPER_ROOF, [polar(c, 3.2, z, 3.2), polar(c, 3.2, a, 3.2), polar(c, 2.1, a, 4.1), polar(c, 2.1, z, 4.1)], polar(O_C, 1.0, a + w / 2, 1.0), true)
		on_(TWO_LIGHTS, low, low.len / 2, 1.3, 0.9, 2.95, 0.05)
		if lod < 2:
			on_(SLIM, up, up.len / 2, 0.75, 4.2, 5.7, 0.05)
			on_wall(PIERCED, up, 0, up.len, EAVE - 0.15, EAVE + 0.6, 0.12, "chapelsolid", true)
	if lod == 2:
		return
	for i in range(0, 6):     # piers with coils, and what they hold up
		var a := 90.0 + 36.0 * i
		var p := polar(c, 3.12, a)
		pole(Vector3(p.x, DEEP, p.z), Vector3(p.x, 4.3, p.z), 0.32, 0.24, 4, PALE)
		if i in [1, 2, 3, 4]:
			flyer(polar(c, 3.05, a, 4.2), polar(c, 2.05, a, 5.6), 0.14)
		coil(Vector3(p.x, 4.3, p.z))
	for s: float in [-1.0, 1.0]:     # close the ring against the wall of the arm
		var z := C.y + 3.05 * s
		face("stone", [Vector3(-4.4, DEEP, z), Vector3(-4.4, DEEP, C.y + 2.0 * s), Vector3(-4.4, 4.1, C.y + 2.0 * s), Vector3(-4.4, 3.2, z)], Vector3(1, 0, 0), WALL_)
	if fine:
		gold_cross(Vector3(-4.6, TOP, C.y), 1.0)


## Low side aisle between the front arm and the court.
func _aisle(fine: bool) -> void:
	var x := C.x + H
	var f := frame(Vector2(x + 1.6, 4.4), Vector2(x + 1.6, 0.9), Vector2(x, 2.0))
	wall("stone", f, DEEP, 3.1, WALL_)
	wall("stone", frame(Vector2(x, 4.4), Vector2(x + 1.6, 4.4), Vector2(x, 2.0)), DEEP, 3.1, WALL_)
	face("stone", [Vector3(x, 3.1, 4.4), Vector3(x + 1.6, 3.1, 4.4), Vector3(x + 1.6, 3.12, 4.4), Vector3(x, 4.2, 4.4)], Vector3(0, 0, 1), WALL_)
	lean(COPPER_ROOF, Vector3(x + 1.75, 3.05, 4.5), Vector3(x + 1.75, 3.05, 0.9), Vector3(x, 4.2, 0.9), Vector3(x, 4.2, 4.5), PALE)
	for i in 2:
		on_(TWO_LIGHTS, f, 1.0 + 1.55 * i, 1.15, 0.8, 2.85, 0.05)
	if lod == 2:
		return
	for i in 3:
		var u := 0.2 + 1.55 * i
		var p := P(f, u, 0, 0.2)
		pole(Vector3(p.x, DEEP, p.z), Vector3(p.x, 4.4, p.z), 0.34, 0.24, 4, PALE)
		flyer(Vector3(p.x, 4.3, p.z), Vector3(x, 5.7, p.z), 0.14)
		coil(Vector3(p.x, 4.4, p.z))
	if fine:
		pic(ROSES, [P(f, 0.5, 0.2, 0.7), P(f, 1.5, 0.2, 0.7), P(f, 1.5, 0.95, 0.35), P(f, 0.5, 0.95, 0.35)], f.n + Vector3.UP, false, "hall")


func _tower(fine: bool) -> void:
	var c := Vector2(-5.05, 3.7)
	var r := 1.65
	var w := room(c.x - r, c.x + r, c.y - r, c.y + r)
	for i in 4:
		wall("stone", w[i], DEEP, 11.6, WALL_)
		on_(OPEN_GALLERY, w[i], r, 2.3, 6.4, 8.2, 0.05, true)
		on_(BELL, w[i], r, 2.7, 8.9, 11.5, 0.05, true)
		if i != 1:
			on_(SLIM if i else TWO_LIGHTS, w[i], r, 0.8 if i else 1.3, 3.9, 5.9, 0.05)
		if lod < 2:
			on_wall(SMALL_ARCHES, w[i], -0.1, w[i].len + 0.1, 8.25, 8.85, 0.14, "chapelsolid")
			# gable over the bells
			var p := [P(w[i], 0.2, 11.5, 0.12), P(w[i], w[i].len - 0.2, 11.5, 0.12), P(w[i], r, 13.1, 0.12)]
			poly("", "plain", p, w[i].n, PALE.lightened(0.05))
			var tip := Vector3(c.x, 13.1, c.y)
			for s: int in [0, 1]:
				poly("", "plain", [p[s] + w[i].n * 0.1, p[2] + w[i].n * 0.1, tip], w[i].u * (s * 2 - 1) + Vector3.UP, COPPER.darkened(0.06 * s))
	if lod < 2:
		for i in 4:
			var p := Vector2(c.x + r * (1 if i % 3 == 0 else -1), c.y + r * (1 if i < 2 else -1))
			pole(v3(p, DEEP), v3(p, 6.2), 0.42, 0.34, 4, PALE)
			pole(v3(p, 6.2), v3(p, 11.6), 0.3, 0.26, 4, PALE.lightened(0.04))
			pinnacle(v3(p, 11.5), 2.6, 0.27)
	# Spire
	round_roof(c, [[1.75, 11.9], [0.95, 14.6], [0.16, 17.4]] if fine else [[1.9, 11.6], [0.16, 17.4]], 8 if fine else 6 if lod == 1 else 4, COPPER_ROOF, "chapelsolid", Color(1.02, 0.98, 0.96), 22.5 if lod < 2 else 45.0)
	rod(Vector3(c.x, 17.2, c.y), 3)
	# Portal with a gable of its own
	var f: Dictionary = w[0]
	on_(PORTAL, f, r, 2.5, 0.25, 3.3, 0.34 if lod < 2 else 0.05)
	if lod == 2:
		return
	var g := [P(f, r - 1.45, 2.4, 0.32), P(f, r + 1.45, 2.4, 0.32), P(f, r, 4.3, 0.32)]
	poly("", "plain", g, f.n, PALE.lightened(0.06))
	poly("", "plain", [P(f, r - 1.45, FLOOR, 0.32), P(f, r + 1.45, FLOOR, 0.32), g[1], g[0]], f.n, PALE.lightened(0.06))
	for s: int in [0, 1]:
		var e: Vector3 = g[s]
		poly("", "plain", [e + f.n * 0.12, g[2] + f.n * 0.12, g[2] - f.n * 0.32, e - f.n * 0.32], f.u * (s * 2 - 1) + Vector3.UP, COPPER)
		poly("", "plain", [e + f.n * 0.12, g[2] + f.n * 0.12, g[2] + f.n * 0.12 - Vector3(0, 0.34, 0), e + f.n * 0.12 - Vector3(0, 0.34, 0)], f.n, COPPER.lightened(0.06))
		poly("", "plain", [Vector3(e.x, FLOOR, e.z), e, e - f.n * 0.32, Vector3(e.x, FLOOR, e.z) - f.n * 0.32], f.u * (s * 2 - 1), PALE.darkened(0.08))
	gold_cross(g[2], 0.8)
	for i in 2 if fine else 1:
		box("", "plain", f, r - 1.3 - 0.25 * i, r + 1.3 + 0.25 * i, FLOOR, 0.3 - 0.12 * i, 0.0, 0.9 + 0.35 * i, CHALK.lightened(0.08 - 0.05 * i))
	if fine:
		lamp(P(f, 0.1, 2.3, 0.45))
		lamp(P(f, f.len - 0.1, 2.3, 0.45))
		on_(PLAIN_BANNER, w[3], r, 0.9, 1.4, 3.4, 0.08)


func _gatehouse(fine: bool) -> void:
	var y := 4.5
	var w := room(3.9, 7.3, -5.6, 0.9)
	for i in 4:
		wall("stone", w[i], DEEP, y + 0.35, WALL_.darkened(0.04))
		if lod < 2:
			on_wall(SMALL_ARCHES, w[i], -0.05, w[i].len + 0.05, y - 0.4, y + 0.35, 0.16, "chapelsolid")
			for u: float in [0.0, w[i].len]:
				var s := 1.0 if u == 0.0 else -1.0
				quad("quoins", Rect2(0, 0, 1, 1), [P(w[i], u, 0.0, 0.05), P(w[i], u + 0.5 * s, 0.0, 0.05), P(w[i], u + 0.5 * s, y - 0.4, 0.05), P(w[i], u, y - 0.4, 0.05)], w[i].n, Color(0.95, 0.92, 0.86))
	poly("", "paving" if lod < 2 else "plain", [Vector3(3.9, y, 0.9), Vector3(7.3, y, 0.9), Vector3(7.3, y, -5.6), Vector3(3.9, y, -5.6)], Vector3.UP, Color("cbbfa8"))
	for i in 4 if lod < 2 else 0:
		if i == 3:
			continue
		var p := P(w[i], 0, 0, -0.05)
		var q := P(w[i], w[i].len, 0, -0.05)
		merlons(Vector2(p.x, p.z), Vector2(q.x, q.z), y + 0.3, 7 if i == 1 else 4, 0.6, 0.34, PALE)
		parapet(w[i], y, 0.35, -0.3, 0.05, PALE)
	on_(PORTAL, w[0], 1.7, 2.5, FLOOR, 3.5, 0.06)
	for u: float in [2.1, 4.9]:
		on_(PLAIN_BANNER, w[1], u, 1.1, 1.5, 3.7, 0.08)
	on_(PLAIN_BANNER, w[2], 0.85, 0.9, 1.7, 3.6, 0.08)
	on_(SMALL_DOOR, w[2], 2.2, 1.5, FLOOR, 2.3, 0.07)
	on_(SLIM, w[3], 1.1, 0.8, 1.4, 3.0, 0.06)
	for z: float in [-4.9, -4.1]:     # brick chimneys
		pole(Vector3(5.9, y, z), Vector3(5.9, y + 2.4, z), 0.3, 0.22, 6 if fine else 4, Color("a5523a"))
		if fine:
			pole(Vector3(5.9, y + 2.3, z), Vector3(5.9, y + 2.55, z), 0.32, 0.3, 6, COPPER, true)
	if lod < 2:
		on_(WORKS, w[1], 3.5, 1.5, 0.0, 1.8, 0.2)
	if fine:
		lamp(P(w[0], 0.25, 2.4, 0.25))
		lamp(P(w[0], w[0].len - 0.25, 2.4, 0.25))


func _court(fine: bool) -> void:
	fountain(Vector2(4.3, 4.5), 1.25, FLOOR)
	low_wall([Vector2(-1.6, 7.3), Vector2(1.2, 7.35), Vector2(3.8, 7.3), Vector2(6.1, 6.5), Vector2(7.2, 4.3), Vector2(7.3, 1.6)], FLOOR, 0.75)
	low_wall([Vector2(-7.3, -3.4), Vector2(-5.8, -5.6), Vector2(-3.6, -6.9)], FLOOR, 0.75)
	if lod == 2:
		return
	low_wall([Vector2(-7.35, 5.3), Vector2(-6.4, 6.6)], FLOOR, 0.75)
	for q: Array in [[Vector2(6.1, 6.5), 45.0], [Vector2(-1.6, 7.3), 0.0], [Vector2(-6.4, 6.6), -20.0]]:
		if fine:
			figure(v3(q[0], FLOOR + 0.95), q[1])
	if not fine:
		return
	for q: Vector2 in [Vector2(1.2, 7.35), Vector2(3.8, 7.3), Vector2(7.2, 4.3)]:
		flower_urn(v3(q, FLOOR + 0.95), Color("d8657a"))
	block("plain", 3.25, 3.85, FLOOR, 0.95, 1.9, 2.5, PALE.darkened(0.08), PALE.lightened(0.15))
	figure(Vector3(3.55, 0.95, 2.2), 45.0)
	for q: Array in [[-5.4, -4.6, 0.6], [-3.9, -6.0, 0.55]]:
		shrub(Vector3(q[0], 0.08, q[1]), q[2])
	pot(Vector3(2.0, FLOOR, 5.0), 1.1)
	pot(Vector3(-3.1, FLOOR, 5.9), 1.1)
	slabs([[-4.4, -5.2, 0.45], [-5.2, -5.0 + 0.9, 0.42]], 0.13)
