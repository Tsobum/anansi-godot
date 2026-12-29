extends FarmParts
## Plantation: vines and red berries behind stone walls, a manor, and a mill stream that falls from step to step.

const TOP := 0.8
const SOIL_Y := 0.65
const WALL := Color(0.84, 0.81, 0.77)
const S0 := 6.25     # the yard ends here and the stream begins


## The front is a wide curve; the back corners are a little rounded.
func half(z: float) -> float:
	if z > 0.0:
		return 7.8 * pow(1.0 - pow(z / 8.6, 3.2), 1.0 / 3.2)
	return 7.8 - maxf(0.0, -z - 7.0) * 1.2

func front(k: int, x: float) -> float:
	if k == 0:
		return -7.8
	if k == 4:
		return 7.8 - 0.012 * x * x
	return Z[k] + [0.0, 0.0, 0.5, 0.9][k] * (1.0 - (x / 7.8) * (x / 7.8)) - [0.0, 0.0, 0.25, 0.45][k]

func bends(k: int) -> Array:
	if k == 1:
		return [0.0, 0.16, 1.0]
	if k == 4:
		return [0.0, 0.5, 1.0] if lod == 0 else [0.0, 1.0]
	return [0.0, 1.0]

func pieces() -> int:
	return [5, 3, 2][lod]


## The stream along the right edge: its inner bank, water, outer bank.
func _stream(fine: bool) -> void:
	for k in [1, 2, 3, 4]:
		step = k
		var b_ := bends(k)
		for i in b_.size() - 1:
			var p := spot(k, 1.0, b_[i], 0.0)
			var q := spot(k, 1.0, b_[i + 1], 0.0)
			var w := Vector3(-1.45, 0, 0)
			var e := Vector3(-0.3, 0, 0)
			var y := Vector3(0, SOIL_Y + 0.05, 0)
			poly("", "water", [p + w + y, q + w + y, q + e + y, p + e + y], Vector3.UP, Color.WHITE)
			for side: Vector3 in [w, e * 0.6]:
				ridge(p + side + Vector3(0, SOIL_Y - 0.1, 0), q + side + Vector3(0, SOIL_Y - 0.1, 0), 0.2, 0.42, "plain", ROCK.lightened(0.1))
		if k < 4:     # it falls to the next step
			var a := spot(k, 1.0, 1.0, SOIL_Y + 0.06)
			foot_step = k + 1
			foot_y = SOIL_Y
			var l := a + Vector3(-1.4, 0, 0.12)
			var r := a + Vector3(-0.3, 0, 0.12)
			poly("", "water", [Vector3(l.x, 0.3, l.z), Vector3(r.x, 0.3, r.z), r, l], Vector3(0, 0, 1), Color(1.25, 1.25, 1.2))
			foot_step = -1.0


func layout() -> void:
	if lod == 2:
		_far()
		return
	var fine := lod == 0
	skirts("stone", TOP, WALL)
	step = 1
	field("paving", SOIL_Y, Color(0.86, 0.85, 0.83))
	for k in [1, 2, 3]:
		bank(k, TOP + 0.15, "stone", WALL, ROCK.lightened(0.2), 0.4, -8.0, -LANE)
		bank(k, TOP + 0.15, "stone", WALL, ROCK.lightened(0.2), 0.4, LANE, half(Z[k]) - 1.5)
		bank(k, SOIL_Y, "stone", WALL, ROCK, 0.1, -8.0, 8.0)
		stairs(k, SOIL_Y, ROCK.lightened(0.15))
	for k in [2, 3, 4]:
		step = k
		field("furrow", SOIL_Y)
		poly("", "soil", [Vector3(-LANE, SOIL_Y + 0.03, front(k, 0) - 0.05), Vector3(LANE, SOIL_Y + 0.03, front(k, 0) - 0.05), Vector3(LANE, SOIL_Y + 0.03, front(k - 1, 0)), Vector3(-LANE, SOIL_Y + 0.03, front(k - 1, 0))], Vector3.UP)
		var a := front(k - 1, 4.0)
		var z_ := front(k, 4.0)
		var rows: Array = [a + 1.0, z_ - 1.05] if fine else [(a + z_) / 2]
		for z: float in rows:
			var w := (0.42 if k < 4 else 0.6) if fine else 0.75
			var cell := VINES if k < 4 else BERRIES
			var h := 2.1 if k < 4 else 1.5
			var far_ := half(z + 0.6)
			if k > 2:
				hedge(cell, -far_ + 0.6, -1.3, z, SOIL_Y, h, w, clampf((far_ - 1.9) / 6.0, 0.3, 1.0))
				hedge(cell, 1.3, far_ - 1.95, z, SOIL_Y, h, w, clampf((far_ - 3.25) / 6.0, 0.3, 1.0))
			elif z == rows[-1]:
				hedge(BERRIES, -7.2, -4.9, z, SOIL_Y, 1.2, 0.5, 0.45)
				hedge(BERRIES, 3.6, 5.8, z, SOIL_Y, 1.2, 0.5, 0.45)
	_stream(fine)
	step = 2
	for x: float in [-6.2, -3.4, 2.4, 4.9]:
		tree(Vector3(x, SOIL_Y, -0.9 if absf(x) > 4 else -0.4), 3.0, 1.15)
	fences(IRONS, SOIL_Y, 1.9, true, 1.3)
	step = 1
	_manor(fine)
	_mill(fine)
	if not fine:
		return
	for b: Array in [[-2.5, -3.3], [-1.7, -3.1]]:
		barrel(Vector3(b[0], SOIL_Y, b[1]), 0.36, 0.95)
	crate(-7.0, -3.05, SOIL_Y, 0.34)


func _manor(fine: bool) -> void:
	# Left wing, gable to the front
	var a := room(-7.3, -3.5, -7.5, -3.6)
	for i in 4:
		if i == 0:
			on_wall(GROUND_FLOOR, a[i], 0, a[i].len, 0.4, 3.0, 0.0, "cropsolid")
		else:
			plain_wall("stone", a[i], 0.0, 3.0, WALL.lightened(0.3))
		on_wall(TIMBER_WINDOW, a[i], 0, a[i].len, 3.0, 5.4, 0.0, "solid")
	gables(-7.3, -3.5, -7.5, -3.6, 5.4, 8.6, false)
	gable_roof(-7.3, -3.5, -7.5, -3.6, 5.4, 8.6, false, false, 0.4)
	# Gallery over an arcade
	var g := room(-3.5, -0.2, -7.3, -4.9)
	on_wall(ARCADE, g[0], 0, g[0].len, 0.4, 3.0, 0.0, "cropsolid")
	poly("", "plain", [P(g[0], 0, 3.0, 0), P(g[0], g[0].len, 3.0, 0), P(g[0], g[0].len, 5.0, 0), P(g[0], 0, 5.0, 0)], g[0].n, Color("4a3429"))
	on_wall(part_of(RAILING, 0, 0.75), g[0], 0, g[0].len, 3.0, 4.0, 0.12)
	plain_wall("plaster", g[2], 0.0, 5.0)
	gable_roof(-3.6, -0.1, -7.3, -4.9, 5.0, 6.6, true, false, 0.35)
	# Main house, long side to the front
	var m := room(-0.2, 4.7, -7.5, -4.0)
	for i in [0, 1, 2]:
		plain_wall("stone", m[i], 0.0, 3.0, WALL.lightened(0.3))
		if i == 0:
			decal("decals", DOOR, m[i], 1.6, 3.2, SOIL_Y, 2.95, 0.06)
			for u: float in [0.75, 4.1]:
				on_wall(SHUTTERS, m[i], u - 0.55, u + 0.55, 1.4, 2.5, 0.05, "crops")
		on_wall(TIMBER_DOOR if i == 0 else TIMBER_WINDOW, m[i], 0, m[i].len, 3.0, 5.2, 0.0, "solid")
	plain_wall("stone", m[3], 0.0, 5.2, WALL.lightened(0.3))
	gables(-0.2, 4.7, -7.5, -4.0, 5.2, 8.0, true)
	gable_roof(-0.2, 4.7, -7.5, -4.0, 5.2, 8.0, true, false, 0.4)
	# The side towards the hill: windows, a kitchen door, ivy
	for v: Array in ([[a[2], 1.0], [a[2], 2.9], [a[3], 1.0], [a[3], 2.8], [m[2], 1.0], [m[2], 3.9], [g[2], 1.6]] if fine else [[a[2], 1.9], [a[3], 1.9], [m[2], 1.0]]):
		on_wall(SHUTTERS, v[0], v[1] - 0.55, v[1] + 0.55, 1.4, 2.6, 0.05, "crops")
	decal("decals", DOOR, m[2], 1.8, 3.2, SOIL_Y, 2.95, 0.06)
	on_wall(SHUTTERS, g[2], 1.1, 2.2, 3.3, 4.5, 0.05, "crops")
	if fine:
		ivy(a[2], 3.3, 0.6, 4.6, 0.4, 5)
		ivy(m[2], 4.5, 0.6, 4.2, 0.36, 5)
	chimney(-4.3, -6.6, 6.2, 9.2)
	chimney(3.7, -6.7, 6.0, 9.0)
	if not fine:
		return
	for x: float in [1.0, 3.5]:     # dormers
		var y := 5.75
		var z := -4.25
		pic(GABLE, [Vector3(x - 0.55, y, z), Vector3(x + 0.55, y, z), Vector3(x + 0.55, y + 1.3, z), Vector3(x - 0.55, y + 1.3, z)], Vector3(0, 0, 1))
		for s: float in [-1.0, 1.0]:
			poly("", "plaster", [Vector3(x + 0.52 * s, y, z), Vector3(x + 0.52 * s, y + 0.8, z), Vector3(x + 0.52 * s, y + 0.8, z - 0.6)], Vector3(s, 0, 0), Color.WHITE)
			poly("", "tiles", [Vector3(x + 0.72 * s, y + 0.62, z + 0.15), Vector3(x + 0.72 * s, y + 0.62, z - 0.6), Vector3(x, y + 1.4, z - 1.1), Vector3(x, y + 1.4, z + 0.15)], Vector3(s, 1, 0), Color.WHITE, [Vector2(0, 0.3), Vector2(0.25, 0.3), Vector2(0.4, 0), Vector2(0, 0)])
	# Balcony on two posts over the door
	block("wood", 1.2, 3.3, 2.85, 3.05, -4.0, -3.1, Color.WHITE, Color.WHITE, "wood")
	for x: float in [1.3, 3.2]:
		pole(Vector3(x, SOIL_Y, -3.2), Vector3(x, 2.9, -3.2), 0.13, 0.13, 4, ROCK.lightened(0.15))
	var b := room(1.2, 3.3, -4.0, -3.1)
	for i in [0, 1, 3]:
		on_wall(part_of(RAILING, 0, 0.5 if i == 0 else 0.25), b[i], 0, b[i].len, 3.0, 3.85, -0.03, "extras", true)
	# Oriel on the left wing
	block("plaster", -6.1, -4.7, 3.5, 4.8, -3.6, -3.2, Color.WHITE, LOG)
	var o := frame(Vector2(-6.1, -3.2), Vector2(-4.7, -3.2), Vector2(-5.4, -5))
	on_wall(SHUTTERS, o, 0.0, 1.4, 3.5, 4.8, 0.03, "crops")
	poly("", "tiles", [Vector3(-6.3, 4.7, -3.0), Vector3(-4.5, 4.7, -3.0), Vector3(-4.7, 5.4, -3.6), Vector3(-6.1, 5.4, -3.6)], Vector3(0, 1, 1), Color.WHITE, [Vector2(0, 0.33), Vector2(0.6, 0.33), Vector2(0.53, 0), Vector2(0.07, 0)])


func _mill(fine: bool) -> void:
	var w := room(4.7, 6.15, -7.0, -4.4)
	for i in [0, 1, 2]:
		plain_wall("plaster", w[i], 0.0, 3.0)
	poly("", "tiles", [Vector3(6.4, 2.75, -4.1), Vector3(6.4, 2.75, -7.3), Vector3(4.7, 4.3, -7.3), Vector3(4.7, 4.3, -4.1)], Vector3(1, 1, 0), Color.WHITE, [Vector2(0, 0.7), Vector2(1.05, 0.7), Vector2(1.05, 0), Vector2(0, 0)])
	for z: float in [-7.0, -4.4]:
		poly("", "plaster", [Vector3(4.7, 3.0, z), Vector3(6.15, 3.0, z), Vector3(4.7, 4.2, z)], Vector3(0, 0, 1 if z > -5 else -1), Color.WHITE)
	var c := Vector3(6.95, 1.9, -5.4)
	var r := 1.65
	for s: float in [-1.0, 1.0]:
		var x := c.x + 0.36 * s
		crop(WHEEL, [Vector3(x, c.y - r, c.z + r * s), Vector3(x, c.y - r, c.z - r * s), Vector3(x, c.y + r, c.z - r * s), Vector3(x, c.y + r, c.z + r * s)], Vector3(s, 0, 0), true)
	pole(Vector3(6.1, c.y, c.z), Vector3(7.5, c.y, c.z), 0.16, 0.16, 4 if fine else 3, LOG_D, true)
	if fine:
		for i in 8:
			var a := TAU * i / 8
			var d := Vector3(0, sin(a), cos(a))
			poly("", "plain", [c + d * r * 0.72 + Vector3(-0.34, 0, 0), c + d * r * 0.72 + Vector3(0.34, 0, 0), c + d * r * 0.98 + Vector3(0.34, 0, 0), c + d * r * 0.98 + Vector3(-0.34, 0, 0)], Vector3(0, d.z, -d.y) * (1.0 if d.z >= 0 else -1.0), LOG)
	decal("decals", DOOR, w[0], 0.15, 1.3, SOIL_Y, 2.7, 0.05)


func _far() -> void:
	var stone := Color("aa9d88")
	skirts("plain", TOP, stone)
	step = 1
	field("plain", TOP, Color("bdb097"))
	for k in [1, 2, 3]:
		bank(k, TOP, "plain", stone, ROCK.lightened(0.15), 0.5)
	for k in [2, 3, 4]:
		step = k
		field("plain", SOIL_Y, Color("8a6343"))
		var p := spot(k, 1.0, 0.0, SOIL_Y + 0.05)
		var q := spot(k, 1.0, 1.0, SOIL_Y + 0.05)
		poly("", "plain", [p - Vector3(1.4, 0, 0), q - Vector3(1.4, 0, 0), q, p], Vector3.UP, Color("6fa9a4"))
		var c := Color("6d9440") if k < 4 else Color("77672f")
		for i in 2:
			for z: float in [front(k - 1, 4) + 1.0, front(k, 4) - 1.05]:
				var w := half(z + 0.6)
				var x0 := -w + 0.6 if i == 0 else 1.3
				var x1 := -1.3 if i == 0 else w - 1.9
				block("plain", x0, x1, SOIL_Y, SOIL_Y + 1.4, z - 0.55, z + 0.55, c.darkened(0.15), c)
	step = 1
	var red := Color("b4562f")
	block("plain", -7.3, -3.5, TOP, 5.4, -7.5, -3.6, Color("c9b692"), LOG_D)
	block("plain", -3.5, -0.2, TOP, 5.6, -7.3, -4.9, Color("8f7a63"), red)
	block("plain", -0.2, 4.7, TOP, 5.2, -7.5, -4.0, Color("c9b692"), LOG_D)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-5.4 + 2.3 * s, 4.7, -7.9), Vector3(-5.4 + 2.3 * s, 4.7, -3.2), Vector3(-5.4, 8.6, -3.2), Vector3(-5.4, 8.6, -7.9)], Vector3(s, 1, 0), red)
		poly("", "plain", [Vector3(-0.6, 4.5, -5.75 + 2.2 * s), Vector3(5.1, 4.5, -5.75 + 2.2 * s), Vector3(5.1, 8.0, -5.75), Vector3(-0.6, 8.0, -5.75)], Vector3(0, 1, s), red)
		poly("", "plain", [Vector3(-7.3, 5.4, -5.55 + 1.95 * s), Vector3(-3.5, 5.4, -5.55 + 1.95 * s), Vector3(-5.4, 8.6, -5.55 + 1.95 * s)], Vector3(0, 0, s), Color("b59c78"))
		poly("", "plain", [Vector3(2.25 + 2.45 * s, 5.2, -7.5), Vector3(2.25 + 2.45 * s, 5.2, -4.0), Vector3(2.25 + 2.45 * s, 8.0, -5.75)], Vector3(s, 0, 0), Color("b59c78"))
	block("plain", 4.7, 6.2, TOP, 3.4, -7.0, -4.4, Color("c9b692"), red)
