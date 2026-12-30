extends "res://tools/figures/person.gd"
## Mage: a wide blue hat with a bent tip and a golden band, blue coat and cloak, a staff with a glowing crystal.

const HAIR := Color("9a5a38")
const BLUE := Color("4f74c4")
const GOLD := Color("f0b440")
const WOOD := Color("9a5e3a")
const CRYSTAL := Color("7fe6ff")

func build(level: int) -> ArrayMesh:
	mirror = true
	start(level)
	head()
	_hair()
	_hat()
	coat(1.05, 0.13)
	mantle(BLUE.lightened(0.08), 1.02)
	cape(1.15, 0.10)
	limbs(BLUE, Color("6e4630"), 1.15)
	_staff()
	return finish()

func _hair() -> void:
	var n := 8 if lod == 0 else 6
	var low := []
	for i in n:
		var t := TAU * (i + 0.5) / n
		low.append(Vector3(sin(t) * 0.27, 0.76 if cos(t) > 0.5 else 0.60 if cos(t) > -0.1 else 0.47, cos(t) * 0.255 - 0.01))
	skin([low, ring(Vector3(0, 0.83, -0.01), 0.255, 0.24, n)], HEAD, HAIR, Callable(), MID)
	if lod == 0:
		for q: Array in [[-0.20, -0.04, -0.13], [-0.05, 0.11, 0.05], [0.09, 0.21, 0.18]]: # fringe
			lock(Vector3(q[0], 0.80, 0.215), Vector3(q[1], 0.80, 0.215), Vector3(q[2], 0.69, 0.25), Vector3(0, 0, 0.03), HEAD, HAIR.lightened(0.05))

func _hat() -> void:
	var n := 8 if lod == 0 else 6
	var brim := ring(Vector3(0, 0.815, -0.03), 0.42, 0.36, n).map(func(p: Vector3) -> Vector3: return p + Vector3(0, 0.16 * (p.z + 0.03) - 0.04 * absf(p.x), 0))
	var base := ring(Vector3(0, 0.85, -0.02), 0.225, 0.215, n)
	skin([brim, base], HEAD, BLUE, Callable())
	for i in n: # underside
		quad([brim[i], brim[(i + 1) % n], base[(i + 1) % n] - Vector3(0, 0.05, 0), base[i] - Vector3(0, 0.05, 0)], Vector3.DOWN, HEAD, BLUE.darkened(0.45))
	var band := ring(Vector3(0, 0.915, -0.02), 0.20, 0.19, n)
	skin([base, band], HEAD, GOLD)
	var top := ring(Vector3(0.0, 1.07, -0.045), 0.105, 0.10, n) if lod == 0 else []
	if lod == 0:
		skin([band, top], HEAD, BLUE.lightened(0.05))
		fan(top, Vector3(0.17, 1.13, -0.10), HEAD, BLUE.lightened(0.02))
		fan(ring(Vector3(0.18, 1.115, -0.10), 0.032, 0.032, 3), Vector3(0.18, 1.16, -0.10), HEAD, GOLD)
	else:
		fan(band, Vector3(0.10, 1.13, -0.08), HEAD, BLUE.lightened(0.05))

func _staff() -> void:
	var top := HAND + Vector3(0.05, 0.42, 0.0)
	tube(HAND + Vector3(-0.03, -0.23, 0.0), top, 0.024, 0.027, 3, STAFF, WOOD)
	var c := top + Vector3(0.01, 0.12, 0)
	var girdle := ring(c, 0.062, 0.05, 4, 0.0)
	fan(girdle, c + Vector3(0, 0.105, 0), PET, CRYSTAL, c)
	fan(girdle, c - Vector3(0, 0.095, 0), PET, CRYSTAL.darkened(0.12), c)
	if lod == 0:
		for s: float in [-1.0, 1.0]:
			for i in 3:
				var a := PI * (0.05 + 0.27 * i)
				var b := PI * (0.05 + 0.27 * (i + 1))
				tube(c + Vector3(sin(a) * 0.115 * s, -cos(a) * 0.135, 0), c + Vector3(sin(b) * 0.115 * s, -cos(b) * 0.135, 0), 0.024, 0.022, 3, STAFF, WOOD.lightened(0.05))
