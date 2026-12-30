extends GranaryParts
## Granary: a big barn of brick and timber on ten stone feet; tiled gables under a roof with clipped ends, a hoist over the door.

const UP := 2.9
const HALF := 4.7
const LONG := 6.6
const EAVE := 8.6
const PEAK := 14.2
const CLIP := 12.0        # height at which the clipped ends begin
const TIMBER_ := Color("88684c")


func layout() -> void:
	free = true
	for x: float in [-3.9, 3.9]:
		for z: float in ([-5.8, -1.95, 1.95, 5.8] if lod < 2 else [-5.8, 0.0, 5.8]):
			staddle(x, z, UP, 0.85)
	for z: float in ([-5.8, 5.8] if lod < 2 else []):
		staddle(0.0, z, UP, 0.8)
	var f := room(-HALF, HALF, -LONG, LONG)
	for i: int in [1, 3]:
		var n := 4 if lod < 2 else 1
		for k in n:
			var a: float = f[i].len * k / n
			var e_: float = f[i].len * (k + 1) / n
			if k == 0 and n > 1:     # the first panel is turned over, so that its bows lean on the corner
				g_(BRICK_2, [P(f[i], e_, UP, 0), P(f[i], a, UP, 0), P(f[i], a, EAVE, 0), P(f[i], e_, EAVE, 0)], f[i].n, true)
			else:
				on_g(BRICK_2 if k == 3 else BRICK_1, f[i], a, e_, UP, EAVE)
	for i: int in [0, 2]:
		var a: float = f[i].len
		g_(BRICK_2, [P(f[i], a * 0.33, UP, 0), P(f[i], 0, UP, 0), P(f[i], 0, EAVE, 0), P(f[i], a * 0.33, EAVE, 0)], f[i].n, true)
		on_g(BARN_DOOR if i == 0 else BRICK_1, f[i], a * 0.33, a * 0.67, UP, EAVE)
		on_g(BRICK_2, f[i], a * 0.67, a, UP, EAVE)
		# Gable hung with tiles, up to the clipped end
		var t := HALF * (CLIP - EAVE) / (PEAK - EAVE)
		var r := Rect2((HUNG_TILES.position + Vector2.ONE) / 512.0, (HUNG_TILES.size - Vector2(2, 2)) / 512.0)
		var p := [P(f[i], 0, EAVE, 0.06), P(f[i], a, EAVE, 0.06), P(f[i], a - t, CLIP, 0.06), P(f[i], t, CLIP, 0.06)]
		var uv := p.map(func(q: Vector3) -> Vector2: return Vector2(r.position.x + r.size.x * (q - P(f[i], 0, 0, 0)).dot(f[i].u) / a, r.end.y - r.size.y * (q.y - EAVE) / (CLIP - EAVE)))
		poly("", "granarysolid", p, f[i].n, Color.WHITE, uv)
	if lod == 0:
		poly("", "plain", [Vector3(-HALF, UP + 0.02, LONG), Vector3(HALF, UP + 0.02, LONG), Vector3(HALF, UP + 0.02, -LONG), Vector3(-HALF, UP + 0.02, -LONG)], Vector3.DOWN, LOG_D.darkened(0.3))
	# Roof with clipped ends
	var o := 0.75
	var e := LONG + 0.6
	var k := (PEAK - EAVE) / HALF
	var low := EAVE - k * o
	var t2 := (PEAK - CLIP) / k
	var back := 1.9
	for s: float in [-1.0, 1.0]:
		slope("shingles", [Vector3((HALF + o) * s, low, e), Vector3((HALF + o) * s, low, -e), Vector3(t2 * s, CLIP, -e), Vector3(0, PEAK, -e + back), Vector3(0, PEAK, e - back), Vector3(t2 * s, CLIP, e)], Color(1.02, 0.96, 0.92))
		slope("shingles", [Vector3(-t2, CLIP, e * s), Vector3(t2, CLIP, e * s), Vector3(0, PEAK, (e - back) * s)], Color(1.04, 0.98, 0.92))
		for x: float in [-t2, t2]:
			hip(Vector3(x, CLIP, e * s), Vector3(0, PEAK, (e - back) * s))
		var v := Vector3(-HALF * s, PEAK - EAVE, 0).normalized()
		for q: Array in [[5.0, 0.15, 3.2], [2.0, 0.5, 3.8], [-2.4, 0.3, 3.6], [-5.0, 0.6, 2.6], [-0.4, 0.8, 3.0]]:
			mossy_patch(Vector3((HALF + o) * s, low, q[0] * s).lerp(Vector3(0, PEAK, q[0] * s), q[1]), Vector3(0, 0, 1), v, q[2], 1.9)
	hip(Vector3(0, PEAK, e - back), Vector3(0, PEAK, -e + back))
	if lod == 0:
		for z: float in [e - 0.05, -e + 0.05]:
			for s: float in [-1.0, 1.0]:
				pole(Vector3((HALF + o) * s, low - 0.05, z), Vector3(t2 * s, CLIP - 0.1, z), 0.14, 0.14, 4, TIMBER_)
	# Hoist and stairs at the door
	if lod < 2:
		pole(Vector3(0.9, CLIP - 0.75, LONG - 0.2), Vector3(0.9, CLIP - 0.75, LONG + 1.25), 0.2, 0.2, 4, TIMBER_, true)
		pole(Vector3(0.9, 5.4, LONG + 1.0), Vector3(0.9, CLIP - 0.8, LONG + 1.0), 0.045, 0.045, 3, ROPE)
	if lod == 0:
		pole(Vector3(0.78, CLIP - 1.35, LONG + 1.0), Vector3(1.02, CLIP - 1.35, LONG + 1.0), 0.26, 0.26, 6, IRON.darkened(0.3), true)
		pole(Vector3(0.9, 5.0, LONG + 1.0), Vector3(0.9, 5.45, LONG + 1.0), 0.12, 0.05, 4, IRON.darkened(0.3))
	_stair()
	if lod == 2:
		return
	on_land(4, func() -> void:
		sack_(Vector3(-5.6, -0.15, 6.9), 1.8)
		sack_(Vector3(-4.3, -0.15, 7.2), 1.7)
		crate(-6.4, 5.2, -0.15, 0.7))
	on_land(3, func() -> void:
		barrel(Vector3(3.0, -0.2, 7.2), 0.65, 1.9)
		basket_(Vector3(6.1, -0.1, 6.4), 1.1)
		sack_(Vector3(6.0, -0.15, 1.6), 1.7)
		g_(STRAW_, [Vector3(5.0, 0.12, 4.6), Vector3(7.6, 0.12, 4.6), Vector3(7.6, 0.12, 2.8), Vector3(5.0, 0.12, 2.8)], Vector3.UP))
	on_land(2, func() -> void:
		at_place(6.2, -3.4, 100, func() -> void: big_cart(), -0.1))
	on_land(1, func() -> void:
		barrel(Vector3(-6.0, -0.2, -5.0), 0.65, 1.9)
		barrel(Vector3(-6.4, -0.2, -3.5), 0.55, 1.6)
		at_place(-6.2, -0.9, 90, func() -> void: pile(1.4, 0.65, 0.8), -0.15))


func big_cart() -> void:
	if lod > 0:
		return
	var from: int = tris.size()
	small_cart(Color("8a6a40"))
	for i in range(from, tris.size()):
		tris[i].p = tris[i].p.map(func(v: Vector3) -> Vector3: return v * 1.45)


## Open wooden stairs; the strings go on under the ground, for a slope.
func _stair() -> void:
	var top := Vector3(-0.2, UP + 0.1, LONG + 0.1)
	var foot := Vector3(-0.2, 0.0, 7.65)
	if lod == 2:
		return
	for x: float in [-1.35, 1.0]:
		var a := Vector3(x, top.y + 0.3, top.z)
		var b_ := Vector3(x, -1.2, foot.z)
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [b_, Vector3(x, -1.2, foot.z - 0.6), a - Vector3(0, 0.5, 0), a], Vector3(s, 0, 0), LOG)
		poly("", "plain", [b_ - Vector3(0.09, 0, 0), b_ + Vector3(0.09, 0, 0), a + Vector3(0.09, 0, 0), a - Vector3(0.09, 0, 0)], Vector3(0, 0.3, 1), LOG.lightened(0.12))
	for i in range(-1, 4) if lod == 0 else range(0, 2):
		var t: float = (i + 0.5) / (4.0 if lod == 0 else 2.0)
		var p := foot.lerp(top, t)
		block("plain", -1.35, 1.0, p.y - 0.06, p.y + 0.06, p.z - 0.35, p.z + 0.05, LOG_D, LOG.lightened(0.2))
