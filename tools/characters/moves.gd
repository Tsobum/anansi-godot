extends RefCounted
## The movements all characters share: the place of every bone at every moment. Baked into a small picture, three pixels to a
## bone, one line to a moment, 24 to a second; game/shaders/character.gdshader reads it back.

const Maker := preload("res://tools/characters/character_maker.gd")
const BONES := 16
const MOVES := {"stand": [0, 1], "idle": [1, 32], "walk": [33, 24], "swing": [57, 20]} ## first line, number of lines
const LINES := 77

static func about(p: Vector3, r: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(r), p) * Transform3D(Basis(), -p)

static func pose(move: String, t: float) -> Array[Transform3D]:
	var w := t * TAU
	var up := 0.0
	var hip := Vector3.ZERO
	var chest := Vector3.ZERO
	var head := Vector3.ZERO
	var cape := 0.0
	# Shoulder, elbow, wrist; hip, knee, ankle. 0 = right, 1 = left. Negative x lifts forwards.
	var arm := [[Vector3.ZERO, Vector3.ZERO, Vector3.ZERO], [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]]
	var leg := [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
	match move:
		"idle":
			var b := sin(w)
			up = 0.004 * b - 0.003
			chest = Vector3(0.02 + 0.015 * b, 0, 0)
			head = Vector3(-0.02 + 0.02 * sin(w + 0.7), 0.05 * sin(w), 0)
			arm = [[Vector3(0.05 * b, 0, 0.20 - 0.03 * b), Vector3(-0.35, 0, 0), Vector3(0.25, 0, 0)], [Vector3(-0.04 * b, 0, -0.20 + 0.03 * b), Vector3(-0.35, 0, 0), Vector3(0.10, 0, 0)]]
			cape = -0.03 - 0.03 * sin(w - 0.8)
		"walk":
			var s := sin(w)
			up = 0.018 * absf(cos(w)) - 0.010
			hip = Vector3(0.04, 0.10 * s, 0)
			chest = Vector3(0.07, -0.20 * s, 0.03 * cos(w))
			head = Vector3(-0.08, 0.10 * s, 0)
			arm = [[Vector3(0.65 * s, 0, 0.22), Vector3(-0.45 - 0.25 * s, 0, 0), Vector3(0.2, 0, 0)], [Vector3(-0.65 * s, 0, -0.22), Vector3(-0.45 + 0.25 * s, 0, 0), Vector3(0.1, 0, 0)]]
			for i in 2:
				var q := w + PI * i
				var bend := maxf(0.0, cos(q)) * 0.85 + 0.10
				var thigh := -0.60 * sin(q) - 0.10
				leg[i] = [thigh, bend, -(thigh + bend) * 0.55]
			cape = 0.30 + 0.08 * sin(w * 2.0 + 0.7)
		"swing": # one hand: over the shoulder, down across, back
			var back := smoothstep(0.0, 0.35, t) * (1.0 - smoothstep(0.36, 0.50, t))
			var hit := smoothstep(0.38, 0.54, t) * (1.0 - smoothstep(0.66, 1.0, t))
			var rest := 1.0 - maxf(back, hit)
			up = -0.012 * hit
			hip = Vector3(0.03 * hit, 0.12 * hit - 0.10 * back, 0)
			chest = Vector3(-0.10 * back + 0.20 * hit, -0.40 * back + 0.45 * hit, 0)
			head = Vector3(0.05 * back - 0.12 * hit, 0.32 * back - 0.35 * hit, 0)
			arm = [[Vector3(-2.45 * back - 1.15 * hit, 0, 0.20 * rest + 0.10 * back), Vector3(-1.05 * back - 0.15 * hit - 0.35 * rest, 0, 0), Vector3(0.10 * back + 1.05 * hit + 0.25 * rest, 0, 0)],
				[Vector3(-0.45 * back + 0.25 * hit, 0, -0.20), Vector3(-0.35 - 0.35 * back, 0, 0), Vector3(0.1, 0, 0)]]
			leg = [[0.10 * back - 0.32 * hit, 0.25 * hit, 0.07 * hit], [-0.12 * back + 0.25 * hit, 0.06 * hit, -0.2 * hit]]
			cape = 0.10 * back + 0.35 * hit
	var out: Array[Transform3D] = []
	out.resize(BONES)
	var root := Transform3D(Basis(), Vector3(0, up, 0)) * about(Vector3(0, 0.22, 0), hip)
	out[Maker.HIP] = root
	var body := root * about(Vector3(0, 0.29, 0), chest)
	out[Maker.CHEST] = body
	out[Maker.HEAD] = body * about(Maker.NECK, head)
	out[Maker.CAPE] = body * about(Vector3(0, 0.43, -0.07), Vector3(cape, 0, 0))
	for i in 2:
		var s := 1.0 if i else -1.0
		var a := body * about(Maker.side(Maker.SHOULDER, s), arm[i][0])
		var f := a * about(Maker.side(Maker.ELBOW, s), arm[i][1])
		var k: int = [Maker.ARM_R, Maker.ARM_L][i]
		out[k] = a
		out[k + 1] = f
		out[k + 2] = f * about(Maker.side(Maker.PALM, s), arm[i][2])
		var g := root * about(Maker.side(Maker.GROIN, s), Vector3(leg[i][0], 0, 0))
		var n := g * about(Maker.side(Maker.KNEE, s), Vector3(leg[i][1], 0, 0))
		k = [Maker.LEG_R, Maker.LEG_L][i]
		out[k] = g
		out[k + 1] = n
		out[k + 2] = n * about(Maker.side(Maker.ANKLE, s), Vector3(leg[i][2], 0, 0))
	return out

static func bake() -> Image:
	var img := Image.create_empty(BONES * 3, LINES, false, Image.FORMAT_RGBAH)
	for move: String in MOVES:
		for i: int in MOVES[move][1]:
			var all := pose(move, float(i) / MOVES[move][1])
			for b in BONES:
				var m := all[b]
				for r in 3:
					img.set_pixel(b * 3 + r, MOVES[move][0] + i, Color(m.basis.x[r], m.basis.y[r], m.basis.z[r], m.origin[r]))
	return img
