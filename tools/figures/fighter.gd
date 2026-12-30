extends "res://tools/figures/person.gd"
## Fighter: hair tied back with a red band, plate armour, red scarf and cape, sword and round shield.

const HAIR := Color("a0663a")
const STEEL := Color("cdd6e2")
const RED := Color("d83a34")

func build(level: int) -> ArrayMesh:
	mirror = true
	start(level)
	head()
	_hair()
	coat(0.92, 0.16)
	cape(1.0, 0.10)
	limbs(STEEL.darkened(0.06), STEEL.darkened(0.22), 0.85, Color("8a5a3c"))
	_armour()
	_sword()
	_shield()
	return finish()

func _hair() -> void:
	var n := 8 if lod == 0 else 6
	var low := []
	for i in n:
		var t := TAU * (i + 0.5) / n
		low.append(Vector3(sin(t) * 0.272, 0.79 if cos(t) > 0.5 else 0.68 if cos(t) > -0.1 else 0.54, cos(t) * 0.255 - 0.01))
	var mid := ring(Vector3(0, 0.87, -0.015), 0.235, 0.225, n)
	skin([low, mid], HEAD, HAIR, Callable(), MID)
	fan(mid, Vector3(0, 0.955, -0.04), HEAD, HAIR.lightened(0.06), MID)
	# Red band and tail
	var k := Vector3(0, 0.88, -0.20)
	tube(k, k + Vector3(0, 0.07, -0.07), 0.06, 0.055, 4 if lod == 0 else 3, HEAD, RED)
	if lod == 0:
		tube(k + Vector3(0, 0.07, -0.07), k + Vector3(0, 0.03, -0.20), 0.055, 0.095, 4, HEAD, HAIR.lightened(0.05))
		fan([k + Vector3(-0.08, 0.05, -0.16), k + Vector3(0.08, 0.05, -0.16), k + Vector3(0.07, -0.02, -0.26), k + Vector3(-0.07, -0.02, -0.26)], k + Vector3(0, -0.26, -0.24), HEAD, HAIR)
	else:
		fan([k + Vector3(-0.07, 0.09, -0.06), k + Vector3(0.07, 0.09, -0.06), k + Vector3(0, 0.03, -0.22)], k + Vector3(0, -0.24, -0.22), HEAD, HAIR)

func _armour() -> void:
	if lod > 0:
		return
	for s: float in [-1.0, 1.0]: # shoulder plates
		var c := Vector3(0.155 * s, 0.375, 0.0)
		var r := range(5).map(func(i: int) -> Vector3: return c + Vector3(0.03 * s + cos(TAU * i / 5.0) * 0.075, -0.045 + absf(cos(TAU * i / 5.0)) * 0.0, sin(TAU * i / 5.0) * 0.085))
		fan(r, c + Vector3(0.015 * s, 0.065, 0), ARM_L if s > 0 else ARM_R, STEEL, c)
	var n := 6
	skin([ring(Vector3(0, 0.375, 0.005), 0.125, 0.115, n), ring(Vector3(0, 0.44, 0.005), 0.11, 0.10, n)], TORSO, RED) # scarf

func _sword() -> void:
	var d := Vector3(0.10, 0.22, 0.95).normalized()
	var side := Vector3(0, 0.05, -0.012)
	var tip := HAND + d * 0.50
	var a := HAND + d * 0.07
	for s: float in [-1.0, 1.0]: # blade: two sides with a ridge
		var x := Vector3(0.014 * s, 0, 0)
		tri([a + side, a + x, tip], Vector3(s, 0.3, 0), STAFF, Color("eef4fb") if s > 0 else Color("c9d4e2"))
		tri([a - side, a + x, tip], Vector3(s, -0.3, 0), STAFF, Color("c2cddb") if s > 0 else Color("aab6c6"))
	if lod == 0:
		tube(HAND + d * 0.055 - Vector3(0, 0.085, -0.02), HAND + d * 0.055 + Vector3(0, 0.085, -0.02), 0.02, 0.02, 3, STAFF, Color("e2ac4c"), true)
		tube(HAND - d * 0.06, HAND + d * 0.05, 0.02, 0.018, 3, STAFF, Color("7a4a30"))

func _shield() -> void:
	var c := Vector3(-0.30, 0.25, 0.10)
	var o := Vector3(-0.75, 0.05, 0.66).normalized()
	var u := o.cross(Vector3.UP).normalized()
	var v := u.cross(o).normalized()
	var n := 8 if lod == 0 else 5
	var rim := range(n).map(func(i: int) -> Vector3: return c + (u * cos(TAU * i / n) + v * sin(TAU * i / n)) * 0.165)
	var map := func(p: Vector3) -> Vector2: return Vector2(0.875 + 0.118 * (p - c).dot(u) / 0.165, 0.375 - 0.118 * (p - c).dot(v) / 0.165)
	for i in n:
		var t := [rim[i], rim[(i + 1) % n], c + o * 0.05]
		tri(t, o, ARM_R, Color.WHITE, t.map(map))
	if lod == 0:
		for i in range(1, n - 1, 2):
			tri([rim[0], rim[i], rim[mini(i + 2, n - 1)]], -o, ARM_R, Color("7a5a44"))
