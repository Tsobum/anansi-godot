extends "res://tools/characters/character_maker.gd"
## Weapons and shields, held in the resting pose. Most come trimmed from weapons.json (trim_weapons.py); mace, pistol and shields are made here.

const KINDS := {"Metal": STEEL, "Dark Metal": GOLD, "Wood": WOOD, "Chord": LEATHER, "Gem": GEM, "?": WOOD}
const MADE := ["mace", "pistol", "round_shield", "tall_shield"]
var _data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/characters/weapons.json"))

func names() -> Array:
	return _data.keys() + MADE

func weapon(id: String, level: int) -> ArrayMesh:
	start(level)
	match id:
		"mace": _mace()
		"pistol": _pistol()
		"round_shield": _round_shield()
		"tall_shield": _tall_shield()
		_: _trimmed(id)
	return mesh()

## Where a weapon is held: +Y runs along the weapon, +X is its edge.
static func grip(id: String) -> Transform3D:
	var p := side(PALM, -1.0)
	match id:
		"staff", "polearm":
			return Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), p + Vector3(0, 0, 0.004))
		"bow":
			return Transform3D(Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)), PALM + Vector3(0, 0, 0.01))
		"pistol":
			return Transform3D(Basis(), p + Vector3(0, 0, 0.004))
	var y := Vector3(-0.12, 0.42, 0.90).normalized() # forward and up
	var z := Vector3(-1, 0, 0)
	var x := y.cross(z).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), p)

func _trimmed(id: String) -> void:
	var at := grip(id)
	var bone := HAND_L if id == "bow" else HAND_R
	var w := fixed(bone)
	var d: Dictionary = _data[id][lod]
	var pts: Array = d.points.map(func(q: Array) -> Vector3: return at * Vector3(q[0], q[1], q[2]))
	for t: Array in d.tris:
		var p := [pts[t[0][0]], pts[t[0][1]], pts[t[0][2]]]
		var kind: int = KINDS.get(t[1], STRING)
		if kind == GOLD and id in ["axe", "hammer", "polearm"]:
			kind = STEEL
		tri(p, (p[1] - p[0]).cross(p[2] - p[0]) * (1.0 if at.basis.determinant() > 0.0 else -1.0), kind, [w, w, w], 0.15)

func _mace() -> void:
	var at := grip("mace")
	var n: int = pick(8, 5, 3)
	rod(at * Vector3(0, -0.10, 0), at * Vector3(0, 0.34, 0), 0.015, 0.014, n, HAND_R, WOOD, lod == NEAR)
	if lod == NEAR:
		rod(at * Vector3(0, -0.13, 0), at * Vector3(0, -0.095, 0), 0.022, 0.024, n, HAND_R, GOLD)
		rod(at * Vector3(0, 0.27, 0), at * Vector3(0, 0.31, 0), 0.026, 0.030, n, HAND_R, GOLD)
	ball(at * Vector3(0, 0.375, 0), 0.075, pick(12, 7, 4), pick(7, 4, 2), HAND_R, STEEL)

func _pistol() -> void:
	var p := side(PALM, -1.0)
	var n: int = pick(8, 4, 3)
	rod(p + Vector3(0, -0.055, -0.022), p + Vector3(0, 0.032, 0.014), 0.022, 0.020, n, HAND_R, WOOD)
	rod(p + Vector3(0, 0.040, -0.006), p + Vector3(0, 0.054, 0.235), 0.022, 0.018, n, HAND_R, STEEL)
	if lod < FAR:
		rod(p + Vector3(0, 0.022, 0.0), p + Vector3(0, 0.030, 0.150), 0.017, 0.013, n, HAND_R, WOOD)
	if lod == NEAR:
		rod(p + Vector3(0, 0.052, 0.225), p + Vector3(0, 0.055, 0.250), 0.024, 0.026, n, HAND_R, GOLD)
		rod(p + Vector3(0, 0.058, 0.010), p + Vector3(0, 0.090, -0.012), 0.008, 0.010, 4, HAND_R, GOLD)

## A bowl of rings around the middle c, facing o. outline: from an angle to a point in the plane (x across, y up).
func _shield(c: Vector3, o: Vector3, n: int, outline: Callable, deep: float, boss: bool) -> void:
	var u := Vector3.UP.cross(o).normalized()
	var v := o.cross(u).normalized()
	var w := fixed(FORE_L)
	var ring_ := func(size: float, out: float) -> Array: return range(n).map(func(i: int) -> Vector3:
		var q: Vector2 = outline.call(TAU * (i + 0.5) / n) * size
		return c + u * q.x + v * q.y + o * out)
	var steps: Array = pick([[1.0, 0.0, STEEL], [0.99, 0.014, STEEL], [0.86, 0.018, CLOTH], [0.5, deep * 0.7, CLOTH], [0.26, deep, STEEL if boss else CLOTH]], [[1.0, 0.006, STEEL], [0.85, 0.016, CLOTH]], [[1.0, 0.006, CLOTH]])
	var rings := steps.map(func(s: Array) -> Dictionary: return {"p": ring_.call(s[0], s[1]), "w": w, "s": 1.0, "k": s[2]})
	for k in rings.size() - 1:
		for i in n:
			var j := (i + 1) % n
			var q := [rings[k].p[i], rings[k].p[j], rings[k + 1].p[j], rings[k + 1].p[i]]
			var out: Vector3 = o + ((q[0] + q[1]) / 2.0 - c) * 3.0
			tri([q[0], q[1], q[2]], out, rings[k].k, [w, w, w], 0.5)
			tri([q[0], q[2], q[3]], out, rings[k].k, [w, w, w], 0.5)
	var last: Dictionary = rings[-1]
	cap(last, c + o * (deep * 1.35 if boss or lod > NEAR else deep * 1.1), o, 0.6)
	if lod < FAR: # the back
		var b := {"p": rings[0].p, "w": w, "s": 0.8, "k": WOOD}
		cap(b, c + o * 0.004, -o, 0.0)

func _hold() -> Array: ## middle and direction of a shield on the left forearm
	return [(ELBOW + WRIST) / 2.0 + Vector3(0.050, -0.005, 0.045), Vector3(0.72, 0.10, 0.68).normalized()]

func _round_shield() -> void:
	var h := _hold()
	_shield(h[0], h[1], pick(16, 9, 5), func(t: float) -> Vector2: return Vector2(sin(t), cos(t)) * 0.150, 0.045, true)

func _tall_shield() -> void:
	var h := _hold()
	_shield(h[0], h[1], pick(16, 10, 6), func(t: float) -> Vector2:
		var c := Vector2(sin(t), cos(t))
		if c.y > 0.0: # broad and nearly flat at the top, pointed below
			c /= lerpf(1.0, maxf(absf(c.x), absf(c.y)), 0.75)
			return Vector2(c.x * 0.135, c.y * 0.165)
		return Vector2(signf(c.x) * pow(absf(c.x), 0.85) * 0.135, c.y * 0.225), 0.040, false)
