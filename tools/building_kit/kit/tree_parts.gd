class_name TreeParts
extends TowerParts
## Trees of faceted leaf clumps on a winding trunk, after the owner's watercolour tree. It has two sides: fresh green with
## touches of yellow towards +Z, amber and deep teal towards -Z. Every tree in the game is turned differently, so a wood shows both.

const GREEN: Array[Color] = [Color("8fb765"), Color("77a653"), Color("a5c67c"), Color("5f9148"), Color("b7cf8a")]
const YELLOW: Array[Color] = [Color("e0bf62"), Color("d3c265"), Color("e3a94e")]
const AMBER: Array[Color] = [Color("c99550"), Color("b27a42"), Color("d9b468"), Color("8c6440")]
const TEAL: Array[Color] = [Color("4a746b"), Color("5f8770"), Color("3c5f63"), Color("7a9168")]
const BARK_SUN := Color("bd7a48")
const BARK := Color("9a5a35")
const BARK_SHADE := Color("5d3a3c")

const _ICO: Array[Vector3] = [Vector3(-0.526, 0.851, 0), Vector3(0.526, 0.851, 0), Vector3(-0.526, -0.851, 0), Vector3(0.526, -0.851, 0),
	Vector3(0, -0.526, 0.851), Vector3(0, 0.526, 0.851), Vector3(0, -0.526, -0.851), Vector3(0, 0.526, -0.851),
	Vector3(0.851, 0, -0.526), Vector3(0.851, 0, 0.526), Vector3(-0.851, 0, -0.526), Vector3(-0.851, 0, 0.526)]
const _FACES := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
	[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]


## Colour of a clump: which side of the tree it is on (-1 to 1), and how high (0 to 1).
func _clump_colour(side: float, high: float) -> Color:
	var warm := rng.randf()
	if side + rng.randf_range(-0.2, 0.2) > 0.0:
		return YELLOW[rng.randi() % 3] if warm < 0.06 + 0.2 * high else GREEN[rng.randi() % 5]
	return AMBER[rng.randi() % 4] if warm < 0.38 + 0.25 * high else TEAL[rng.randi() % 4]


## A faceted clump of leaves in one colour: light above, deep below, here and there a facet where the next colour has run in.
func clump(at: Vector3, r: float, centre: Vector3, reach: float, squash := 1.0, two_sided := false) -> void:
	var spin := Basis(Vector3(rng.randf() - 0.5, 1.0, rng.randf() - 0.5).normalized(), rng.randf() * TAU)
	var pts: Array[Vector3] = []
	for v in _ICO:
		var q := spin * v * r * rng.randf_range(0.86, 1.14)
		pts.append(at + Vector3(q.x, q.y * squash, q.z))
	var high := clampf((at.y - centre.y) / reach, 0.0, 1.0)
	var own := _clump_colour((at.z - centre.z) / reach, high)
	var other := _clump_colour((at.z - centre.z) / reach + 0.25, high)
	for f: Array in _FACES:
		var m := (pts[f[0]] + pts[f[1]] + pts[f[2]]) / 3.0
		var n := (pts[f[1]] - pts[f[0]]).cross(pts[f[2]] - pts[f[0]]).normalized()
		if n.dot(m - at) < 0.0:
			n = -n
		var c := own.lerp(other, 0.6 if rng.randf() < 0.16 else rng.randf_range(0.0, 0.18))
		if two_sided:     # one crown for the far view
			c = _clump_colour(n.z * 1.3, n.y * 0.5).lerp(Color("7fa65c") if n.z > 0.0 else Color("8a7a4c"), 0.55)
		# The sun lights the tops anyway; without this they would burn out next to the grass
		c = c.lightened(clampf(n.y * 0.10 + rng.randf_range(-0.03, 0.05), 0.0, 0.14)).darkened(clampf(0.16 - n.y * 0.20, 0.0, 0.38) + (0.0 if lod == 0 else 0.06 if lod == 1 else 0.16))
		leaf = 1.0
		poly("", "plain", [pts[f[0]], pts[f[1]], pts[f[2]]], n, c)
		leaf = 0.0


## Trunk or branch through all its points without gaps; the bark is lit towards +Z and dusky towards -Z.
func _bark(line: Array[Vector3], thick: Array, k: float, sides: int) -> void:
	var ring := func(i: int, j: int) -> Vector3:
		var a := TAU * (j + 0.5) / sides
		return line[i] + Vector3(cos(a), 0, sin(a)) * thick[i] * k
	for i in line.size() - 1:
		for j in sides:
			var a := TAU * (j + 1.0) / sides
			var n := Vector3(cos(a), 0, sin(a))
			var c := BARK.lerp(BARK_SUN, clampf(n.z + 0.35 * -n.x, 0, 1)) if n.z > -0.1 else BARK.lerp(BARK_SHADE, clampf(-n.z * 1.4, 0, 1))
			var p := [ring.call(i, j), ring.call(i, j + 1), ring.call(i + 1, j + 1), ring.call(i + 1, j)]
			poly("", "plain", [p[0], p[1], p[2]], n, c)
			poly("", "plain", [p[0], p[2], p[3]], n, c.lightened(0.04))


## seed_: its shape. h: height. w: half the width of the crown. clumps: how many in the near version.
func one_tree(at: Vector3, seed_: int, h: float, w: float, clumps: int) -> void:
	rng.seed = seed_
	var k := h / 12.0
	var bend := rng.randf_range(0.75, 1.15) * (1.0 if rng.randf() < 0.5 else -1.0)
	var turn := Basis(Vector3.UP, rng.randf_range(-0.5, 0.5))
	var line: Array[Vector3] = []
	for v: Vector3 in [Vector3(-0.35, -0.12, 0), Vector3(-0.55, 0.14, 0.1), Vector3(-0.2, 0.27, 0.15), Vector3(0.5, 0.40, 0), Vector3(0.1, 0.55, -0.1), Vector3(-0.05, 0.72, 0)]:
		line.append(at + turn * Vector3(v.x * bend * k, v.y * h, v.z * k))
	var thick := [0.62, 0.48, 0.40, 0.36, 0.30, 0.2]
	var centre := at + Vector3(0, h * 0.71, 0)
	if lod == 2:
		_bark([line[0], line[3], line[5]] as Array[Vector3], [0.55, 0.36, 0.2], k, 3)
		clump(centre, w * 0.93, centre, w, clampf(h * 0.25 / w, 0.8, 1.3), true)
		return
	if lod == 0:
		_bark(line, thick, k, 6)
		for b: Array in [[4, Vector3(-0.7, 0.09, 0.2)], [4, Vector3(0.62, 0.13, 0.25)], [3, Vector3(-0.72, 0.13, -0.1)], [4, Vector3(0.62, 0.05, -0.3)]]:
			var v: Vector3 = b[1]
			_bark([line[b[0]], line[b[0]] + turn * Vector3(v.x * w, v.y * h, v.z * w)] as Array[Vector3], [0.19, 0.08], k, 3)
	else:
		_bark([line[0], line[1], line[3], line[5]] as Array[Vector3], [0.6, 0.46, 0.36, 0.2], k, 4)
	# Clumps over a wide cap: dense on top, hanging at the rim, open in the middle below, so that the trunk and its arms show
	var n := clumps if lod == 0 else maxi(4, clumps / 5)
	for i in n:
		var u := (i + 0.5) / n
		var y := lerpf(1.0, -0.78, u)
		var ring := sqrt(maxf(0.0, 1.0 - y * y)) if y > 0.0 else 1.0 - 0.1 * absf(y)
		var a := i * 2.39996 + rng.randf_range(-0.25, 0.25)
		if y < 0.15 and absf(cos(a)) < 0.62:     # leave the middle open below, on both sides: the fork of the trunk shows there
			a = acos(0.62 * signf(cos(a))) * (1.0 if sin(a) > 0.0 else -1.0)
		var r := w * (0.30 if lod == 0 else 0.56) * rng.randf_range(0.80, 1.18)
		clump(centre + Vector3(cos(a) * ring * (w - r * 1.1), y * h * (0.20 if lod == 0 else 0.15), sin(a) * ring * (w - r * 1.1)), r, centre, w)
	if lod == 0:     # shade inside the crown
		clump(centre + Vector3(0, h * 0.09, 0), w * 0.46, centre + Vector3(0, w, 0), w * 0.5)
