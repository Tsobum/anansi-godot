extends TowerParts
## Tower: a round stone keep that carries a half-timbered guard house with a gallery all around.

const R0 := 2.95
const R1 := 2.6
const DECK := 7.6
const EAVE := 11.4
const TOP := 15.6
const H := 2.35 ## half the guard house


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	_shaft(12 if fine else 9)
	# Gallery
	var a := 3.7
	var b := 2.1
	var ring := PackedVector2Array([Vector2(-b, a), Vector2(b, a), Vector2(a, b), Vector2(a, -b), Vector2(b, -a), Vector2(-b, -a), Vector2(-a, -b), Vector2(-a, b)])
	prism("", "wood", "plain", ring, DECK - 0.45, DECK, Color.WHITE, LOG_D.lightened(0.1))
	for i in 8:
		var f := frame(ring[i], ring[(i + 1) % 8], Vector2.ZERO)
		on_wall(RAILING if i % 2 == 0 else part_of(RAILING, 0, 0.5), f, 0, f.len, DECK - 0.05, DECK + 1.35, -0.1, "extras", true)
		if fine:
			var m := (ring[i] + ring[(i + 1) % 8]) / 2.0
			var out := m.normalized()
			pole(v3(out * 2.6, DECK - 1.9), v3(out * (m.length() - 0.25), DECK - 0.45), 0.2, 0.2, 4, LOG_D)
	# Guard house
	var w := walls(H)
	for i in 4:
		on_wall(TIMBER_DOOR if i == 0 else TIMBER_WINDOW, w[i], 0, w[i].len, DECK, EAVE + 0.4, 0.0, "solid")
	# Roof
	var e := [Vector3(-3.7, EAVE - 0.2, 3.7), Vector3(3.7, EAVE - 0.2, 3.7), Vector3(3.7, EAVE - 0.2, -3.7), Vector3(-3.7, EAVE - 0.2, -3.7)]
	var tip := Vector3(0, TOP, 0)
	for i in 4:
		if fine:
			roof("", tip, tip, e[i], e[(i + 1) % 4])
			ridge_caps("", e[i] + Vector3.UP * 0.12, tip + Vector3.UP * 0.1, 0.2)
		else:     # the planes share their edges, so no caps are needed
			poly("", "tiles", [e[i], e[(i + 1) % 4], tip], e[i] + e[(i + 1) % 4] + Vector3.UP, Color.WHITE, [Vector2(0, 1.67), Vector2(2.43, 1.67), Vector2(1.22, 0)])
	pole(tip - Vector3(0, 0.5, 0), tip + Vector3(0, 0.55, 0), 0.62, 0.22, 4, IRON.lightened(0.15))
	pole(tip + Vector3(0, 0.55, 0), tip + Vector3(0, 2.0, 0), 0.16, 0.0, 4 if fine else 3, IRON.lightened(0.1))
	# Chimney
	block("stone", -2.5, -1.5, EAVE + 0.4, 14.4, -0.6, 0.4, Color("cfc6b6"), DARK)
	if fine:
		block("plain", -2.65, -1.35, 14.0, 14.5, -0.75, 0.55, ROCK, DARK)
	_dormer(fine)
	var left := frame(Vector2(-1.6, 3.75), Vector2(-0.2, 3.75), Vector2.ZERO)
	on_wall(ROUND_SHIELD, left, 0, 1.3, DECK + 0.05, DECK + 1.35, 0.0)
	var right := frame(Vector2(3.75, 0.2), Vector2(3.75, -1.1), Vector2.ZERO)
	on_wall(ROUND_SHIELD, right, 0, 1.3, DECK + 0.05, DECK + 1.35, 0.0)
	if not fine:
		return
	# Hoist with a crate, over the front left corner
	pole(Vector3(-2.2, EAVE - 0.9, 2.2), Vector3(-3.5, EAVE - 0.75, 3.5), 0.17, 0.17, 4, LOG, true)
	pole(Vector3(-2.3, EAVE - 2.0, 2.3), Vector3(-3.0, EAVE - 0.9, 3.0), 0.12, 0.12, 3, LOG_D)
	pole(Vector3(-3.3, 5.0, 3.3), Vector3(-3.3, EAVE - 0.85, 3.3), 0.05, 0.05, 3, ROPE)
	block("wood", -3.75, -2.85, 4.1, 5.0, 2.85, 3.75, Color(1.15, 1.1, 1.0), LOG.lightened(0.15))
	# Lights
	for f in [left, right]:
		torch(f, 2.0, DECK + 1.5, -0.35)
	torch(_facet(30, 12), 0.72, 4.3)
	torch(_facet(60, 12), 0.72, 6.0)


## Wall frame of the shaft's face that looks towards `deg` (0 = front, 90 = right), at its foot.
func _facet(deg: float, sides: int) -> Dictionary:
	var a := deg_to_rad(deg - 180.0 / sides)
	var b := deg_to_rad(deg + 180.0 / sides)
	return frame(Vector2(sin(a), cos(a)) * R0, Vector2(sin(b), cos(b)) * R0, Vector2.ZERO)


func _shaft(sides: int) -> void:
	var steps := [[DEEP, -0.2], [-0.2, 3.6], [3.6, DECK - 0.3]]
	for s: Array in steps:
		for i in sides:
			var p := []
			for q: Array in [[i, s[0]], [i + 1, s[0]], [i + 1, s[1]], [i, s[1]]]:
				var ang: float = TAU * (q[0] - 0.5) / sides
				var r: float = lerpf(R0, R1, clampf(q[1] / DECK, 0, 1))
				p.append(Vector3(sin(ang) * r, q[1], cos(ang) * r))
			var share := 3.0 / sides     # the picture goes round three times
			var from := (i % (sides / 3)) * share
			var cell := part_of(RUBBLE, from, from + share)
			if s[1] <= 0.0:
				cell.size.y *= 0.4
			pic(cell, p, p[0] + p[1] - Vector3.UP * p[0].y * 2.0, false, "solid")
	# Buttresses
	for deg in [45.0, 135.0, 225.0, 290.0]:
		var f := _facet(deg, 12)
		buttress(f, f.len / 2.0, 0.42, 4.4 if deg != 45.0 else 3.6, 0.85, 0.3)
	# Doors: one up the stairs, one at ground level
	arch_door(_facet(-30, 12), 0.76, 0.85, 2.0, 2.6, 0.5, 0.15)
	arch_door(_facet(90, 12), 0.76, 1.05, 0.0, 3.1, 0.3, 0.2)
	for spot in [[0, 3.7], [60, 4.6], [180, 3.0], [150, 5.2], [240, 4.6]]:
		var f := _facet(spot[0], 12)
		var lean: float = (R0 - R1) * spot[1] / DECK
		on_wall(SLIT, f, 0.36, 1.16, spot[1] - 0.2, spot[1] + 1.2, 0.1 - lean + 0.05)
	# Stairs along the front, down to the right
	var z0 := 2.0
	var z1 := 3.85
	block("stone", -3.1, -0.7, DEEP, 2.0, z0, z1, Color("cfc6b6"), Color.WHITE, "paving")
	if lod > 0:
		hexa("", "stone", [Vector3(-0.7, DEEP, z0), Vector3(1.6, DEEP, z0), Vector3(1.6, DEEP, z1), Vector3(-0.7, DEEP, z1), Vector3(-0.7, 2.0, z0), Vector3(1.6, 0.1, z0), Vector3(1.6, 0.1, z1), Vector3(-0.7, 2.0, z1)], Color("cfc6b6"))
		return
	for i in 4:
		var x := -0.7 + i * 0.6
		var y := 1.6 - i * 0.4
		poly("", "plain", [Vector3(x, y, z0), Vector3(x + 0.6, y, z0), Vector3(x + 0.6, y, z1), Vector3(x, y, z1)], Vector3.UP, ROCK.lightened(0.2))
		poly("", "plain", [Vector3(x, y, z0), Vector3(x, y + 0.4, z0), Vector3(x, y + 0.4, z1), Vector3(x, y, z1)], Vector3.RIGHT, ROCK.darkened(0.2))
	hexa("", "stone", [Vector3(-0.7, DEEP, z1 - 0.35), Vector3(1.7, DEEP, z1 - 0.35), Vector3(1.7, DEEP, z1), Vector3(-0.7, DEEP, z1), Vector3(-0.7, 2.6, z1 - 0.35), Vector3(1.7, 0.75, z1 - 0.35), Vector3(1.7, 0.75, z1), Vector3(-0.7, 2.6, z1)], Color("cfc6b6"))
	block("stone", -3.1, -0.7, 2.0, 2.6, z1 - 0.35, z1, Color("cfc6b6"), ROCK.lightened(0.2))
	block("stone", -3.1, -2.75, 2.0, 2.6, z0, z1 - 0.35, Color("cfc6b6"), ROCK.lightened(0.2))


func _dormer(fine: bool) -> void:
	var y := EAVE + 0.35
	var x := 3.05
	pic(GABLE, [Vector3(x, y, 0.85), Vector3(x, y, -0.85), Vector3(x, y + 1.75, -0.85), Vector3(x, y + 1.75, 0.85)], Vector3.RIGHT)
	for s: float in [-1.0, 1.0]:
		poly("", "plaster", [Vector3(x - 0.03, y, 0.8 * s), Vector3(1.6, y + 1.0, 0.8 * s), Vector3(x - 0.03, y + 1.0, 0.8 * s)], Vector3(0, 0, s), Color.WHITE)
		var c := [Vector3(x + 0.25, y + 1.85, 0), Vector3(1.2, y + 1.85, 0), Vector3(1.75, y + 0.85, 1.1 * s), Vector3(x + 0.25, y + 0.85, 1.1 * s)]
		poly("", "tiles", c, Vector3(0, 1, s), Color.WHITE, [Vector2(0.6, 0), Vector2(0, 0), Vector2(0.12, 0.5), Vector2(0.6, 0.5)])
	if not fine:
		return
	# Weather vane with the alarm bell
	var p := Vector3(2.6, y + 1.7, 0)
	pole(p, p + Vector3(0, 2.4, 0), 0.07, 0.05, 3, IRON.darkened(0.2))
	pole(p + Vector3(0, 1.9, 0.9), p + Vector3(0, 1.9, -0.9), 0.06, 0.06, 3, IRON.darkened(0.2))
	pole(p + Vector3(0, 1.9, -0.8), p + Vector3(0, 1.9, -1.35), 0.2, 0.0, 3, IRON)
	pole(p + Vector3(0, 1.05, 0.62), p + Vector3(0, 1.75, 0.62), 0.32, 0.14, 5, Color("d8a94a"), true)


func _far() -> void:
	for i in 6:
		var a := TAU * i / 6
		var b := TAU * (i + 1) / 6
		var p := Vector3(sin(a), 0, cos(a))
		var q := Vector3(sin(b), 0, cos(b))
		poly("", "plain", [p * 3.0 + Vector3.UP * DEEP, q * 3.0 + Vector3.UP * DEEP, q * 2.75 + Vector3.UP * DECK, p * 2.75 + Vector3.UP * DECK], p + q, Color("a79b87"))
	block("plain", -3.4, 3.4, DECK - 0.4, DECK + 1.0, -3.4, 3.4, LOG, LOG_D)
	block("plain", -H, H, DECK + 1.0, EAVE + 0.4, -H, H, Color("bfa986"), LOG_D)
	var e := [Vector3(-3.7, EAVE - 0.2, 3.7), Vector3(3.7, EAVE - 0.2, 3.7), Vector3(3.7, EAVE - 0.2, -3.7), Vector3(-3.7, EAVE - 0.2, -3.7)]
	for i in 4:
		poly("", "plain", [e[i], e[(i + 1) % 4], Vector3(0, TOP + 0.4, 0)], e[i] + e[(i + 1) % 4], Color("b4562f"))
	block("plain", -3.1, -0.4, DEEP, 1.9, 2.0, 3.8, ROCK, ROCK.lightened(0.2))
