class_name Nature
extends RefCounted
## Small shapes of the land: rocks, plants, a bridge. Trees are finished models (BuildingArt.TREES). Colours with alpha 1 take the tint of each copy.

static var _made := {}

static func mesh(id: String) -> ArrayMesh:
	if not _made.has(id):
		var lp := LowPoly.new()
		match id:
			"bush":
				_blob(lp, Vector3(0, 0.12, 0), Vector3(0.24, 0.17, 0.24), Color.WHITE, 6)
				_blob(lp, Vector3(0.17, 0.09, 0.06), Vector3(0.15, 0.12, 0.15), Color(0.9, 0.92, 0.9), 7)
			"grass":
				for i in 5:
					var a := i * 1.31
					var foot := Vector3(cos(a), 0, sin(a)) * 0.05
					var across := Vector3(-sin(a), 0, cos(a)) * 0.025
					var tip := foot * 3.0 + Vector3(0, 0.17 + 0.03 * (i % 3), 0)
					lp.tri(foot - across, foot + across, tip, Color.WHITE).tri(foot + across, foot - across, tip, Color(0.92, 0.94, 0.92))
			"flower":
				for i in 4:
					var a := i * 1.9 + 0.3
					var f := Vector3(cos(a) * 0.11, 0.09 + 0.02 * (i % 2), sin(a) * 0.11)
					lp.box(Vector3(f.x - 0.008, 0, f.z - 0.008), Vector3(f.x + 0.008, f.y, f.z + 0.008), Color(0.42, 0.52, 0.26))
					_cone(lp, f, 0.045, -0.035, Color.WHITE, 5, a)
					_cone(lp, f, 0.045, 0.018, Color.WHITE, 5, a)
			"mushroom":
				for m: Array in [[0.0, 0.0, 1.0], [0.11, 0.05, 0.65]]:
					var k: float = m[2]
					lp.box(Vector3(m[0] - 0.018 * k, 0, m[1] - 0.018 * k), Vector3(m[0] + 0.018 * k, 0.09 * k, m[1] + 0.018 * k), Color(0.90, 0.86, 0.76))
					_cone(lp, Vector3(m[0], 0.075 * k, m[1]), 0.07 * k, 0.06 * k, Color.WHITE, 6, 0.0)
			"log":
				lp.box(Vector3(-0.36, 0.01, -0.07), Vector3(0.36, 0.15, 0.07), Color(0.44, 0.32, 0.22))
				lp.box(Vector3(-0.37, 0.03, -0.05), Vector3(0.37, 0.13, 0.05), Color(0.72, 0.58, 0.40))
				lp.box(Vector3(0.05, 0.13, -0.03), Vector3(0.12, 0.23, 0.03), Color(0.40, 0.29, 0.20))
			"stones":
				for m: Array in [[-0.16, -0.05, 0.12], [0.10, 0.10, 0.15], [0.14, -0.16, 0.09]]:
					_blob(lp, Vector3(m[0], 0.0, m[1]), Vector3(m[2], 0.035, m[2] * 0.8), Color.WHITE, int(m[2] * 100))
			"rock":
				_blob(lp, Vector3(0, 0.12, 0), Vector3(0.42, 0.34, 0.36), Color.WHITE, 11)
				_blob(lp, Vector3(0.34, 0.04, 0.16), Vector3(0.22, 0.18, 0.20), Color(0.92, 0.92, 0.94), 12)
			"crag":
				_blob(lp, Vector3(0, 0.35, 0), Vector3(0.40, 0.85, 0.36), Color.WHITE, 13)
				_blob(lp, Vector3(0.36, 0.15, 0.10), Vector3(0.30, 0.52, 0.28), Color(0.90, 0.90, 0.93), 14)
				_blob(lp, Vector3(-0.32, 0.08, 0.18), Vector3(0.26, 0.34, 0.26), Color(0.95, 0.94, 0.95), 15)
			"reed":
				for i in 6:
					var a := i * 1.05
					var foot := Vector3(cos(a), 0, sin(a)) * 0.07
					var across := Vector3(-sin(a), 0, cos(a)) * 0.014
					var tip := foot * 1.7 + Vector3(0, 0.34 + 0.07 * (i % 3), 0)
					lp.tri(foot - across, foot + across, tip, Color.WHITE).tri(foot + across, foot - across, tip, Color.WHITE)
			"bridge": # one tile long along x, planks and rails; stretched to fit
				lp.box(Vector3(-0.5, -0.10, -0.62), Vector3(0.5, 0.0, 0.62), Color(0.55, 0.41, 0.28))
				for i in 9:
					lp.box(Vector3(-0.5 + i * 0.111, 0.0, -0.66), Vector3(-0.405 + i * 0.111, 0.035, 0.66), Color(0.62, 0.48, 0.33) if i % 2 == 0 else Color(0.56, 0.42, 0.29))
				for z: float in [-0.62, 0.56]:
					lp.box(Vector3(-0.5, 0.26, z), Vector3(0.5, 0.31, z + 0.06), Color(0.48, 0.35, 0.23))
					for x: float in [-0.49, -0.17, 0.15, 0.45]:
						lp.box(Vector3(x, -0.7, z), Vector3(x + 0.04, 0.33, z + 0.06), Color(0.44, 0.32, 0.21))
		_made[id] = lp.mesh()
	return _made[id]

static func _cone(lp: LowPoly, at: Vector3, r: float, h: float, col: Color, sides: int, turn: float) -> void:
	for i in sides:
		var p := at + Vector3(cos(turn + TAU * i / sides), 0, sin(turn + TAU * i / sides)) * r * (1.0 if i % 2 == 0 else 0.86)
		var q := at + Vector3(cos(turn + TAU * (i + 1) / sides), 0, sin(turn + TAU * (i + 1) / sides)) * r * (1.0 if (i + 1) % 2 == 0 else 0.86)
		if h > 0.0:
			lp.tri(at + Vector3(0, h, 0), p, q, col)
			lp.tri(at + Vector3(0, h * 0.18, 0), q, p, Color(col.darkened(0.25), col.a))
		else:
			lp.tri(at + Vector3(0, h, 0), q, p, col)

## A lumpy ball of 20 faces; every lump number gives another shape.
static func _blob(lp: LowPoly, at: Vector3, r: Vector3, col: Color, lump: int) -> void:
	const T := 1.618
	var v: Array[Vector3] = [Vector3(-1, T, 0), Vector3(1, T, 0), Vector3(-1, -T, 0), Vector3(1, -T, 0), Vector3(0, -1, T), Vector3(0, 1, T),
		Vector3(0, -1, -T), Vector3(0, 1, -T), Vector3(T, 0, -1), Vector3(T, 0, 1), Vector3(-T, 0, -1), Vector3(-T, 0, 1)]
	var dice := RandomNumberGenerator.new()
	dice.seed = lump * 7919
	for i in 12:
		v[i] = at + v[i].normalized() * r * dice.randf_range(0.84, 1.14)
	for f: Array in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
			[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
		var a := v[f[0]]
		var b := v[f[1]]
		var c := v[f[2]]
		if (c - a).cross(b - a).dot((a + b + c) / 3.0 - at) < 0.0:
			var x := b
			b = c
			c = x
		lp.tri(a, b, c, col)
