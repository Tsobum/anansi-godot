extends RefCounted
## The movements of all figures: for every picture of a movement the place of every bone. Baked into a small picture, three
## pixels to a bone, one line to a moment; game/shaders/fighter.gdshader reads it back.

const BONES := 10
const MOVES := {"idle": [0, 32], "walk": [32, 24], "attack": [56, 20]} ## first line, number of lines (24 to a second)
const LINES := 76

static func about(pivot: Vector3, x: float, y := 0.0, z := 0.0) -> Transform3D:
	return Transform3D(Basis(), pivot) * Transform3D(Basis.from_euler(Vector3(x, y, z)), Vector3.ZERO) * Transform3D(Basis(), -pivot)

static func pose(move: String, t: float) -> Array[Transform3D]:
	var w := t * TAU
	var bob := 0.0
	var torso := Vector3.ZERO
	var head := Vector3.ZERO
	var arm_r := Vector3.ZERO
	var arm_l := Vector3.ZERO
	var legs := [0.0, 0.0]
	var lift := [0.0, 0.0]
	var cape := 0.0
	var staff := 0.0
	var pet := Vector3.ZERO
	match move:
		"idle":
			bob = 0.006 * sin(w)
			torso = Vector3(0.02 * sin(w), 0.0, 0.0)
			head = Vector3(0.03 * sin(w + 0.6), 0.10 * sin(w), 0.02 * sin(w))
			arm_r = Vector3(0.06 * sin(w), 0, -0.05 - 0.03 * sin(w))
			arm_l = Vector3(0.03 * sin(w), 0, 0.02 * sin(w))
			staff = -0.03 * sin(w)
			cape = -0.04 - 0.05 * sin(w - 0.8)
			pet = Vector3(0, 0.7 * signf(sin(w * 2.0)) * smoothstep(0.2, 0.6, absf(sin(w * 2.0))), 0)
		"walk":
			var s := sin(w)
			bob = 0.028 * absf(cos(w)) - 0.008
			torso = Vector3(0.10, 0.14 * s, 0.05 * cos(w))
			head = Vector3(-0.07 + 0.04 * cos(w * 2.0), -0.10 * s, -0.06 * cos(w))
			legs = [0.72 * s, -0.72 * s]
			lift = [0.045 * maxf(0.0, cos(w)), 0.045 * maxf(0.0, -cos(w))]
			arm_r = Vector3(-0.75 * s, 0, -0.10)
			arm_l = Vector3(0.38 * s, 0, 0.05)
			staff = -0.30 * s - 0.08
			cape = 0.38 + 0.12 * sin(w * 2.0 + 0.7)
			pet = Vector3(0.15 * sin(w * 2.0), 0, 0)
		"attack": # draws the staff back, swings it down, comes back
			var back := smoothstep(0.0, 0.35, t) * (1.0 - smoothstep(0.35, 0.52, t))
			var hit := smoothstep(0.38, 0.55, t) * (1.0 - smoothstep(0.68, 1.0, t))
			bob = 0.02 * back - 0.02 * hit
			torso = Vector3(-0.14 * back + 0.32 * hit, -0.45 * back + 0.40 * hit, 0.0)
			head = Vector3(0.10 * back - 0.18 * hit, 0.35 * back - 0.25 * hit, 0.0)
			arm_l = Vector3(-2.1 * back - 1.15 * hit, 0, 0.25 * back)
			arm_r = Vector3(0.5 * hit - 0.4 * back, 0, -0.35 * (back + hit))
			staff = 0.7 * back + 1.55 * hit
			legs = [0.25 * hit, -0.35 * hit]
			cape = 0.15 * back + 0.55 * hit
			pet = Vector3(-0.3 * back, 0, 0)
	var root := Transform3D(Basis(), Vector3(0, bob, 0))
	var body := root * about(Vector3(0, 0.22, 0), torso.x, torso.y, torso.z)
	var left := body * about(Vector3(0.10, 0.38, 0), arm_l.x, arm_l.y, arm_l.z)
	var stick := left * about(Vector3(0.255, 0.23, 0.085), staff)
	var out: Array[Transform3D] = [root, body,
		body * about(Vector3(0, 0.42, 0), head.x - 0.10, head.y, head.z),
		body * about(Vector3(-0.10, 0.38, 0), arm_r.x, arm_r.y, arm_r.z), left,
		Transform3D(Basis(), Vector3(0, bob * 0.4 + lift[0], 0)) * about(Vector3(-0.065, 0.19, 0), legs[0]),
		Transform3D(Basis(), Vector3(0, bob * 0.4 + lift[1], 0)) * about(Vector3(0.065, 0.19, 0), legs[1]),
		body * about(Vector3(0, 0.40, -0.09), cape), stick,
		stick * about(Vector3(0.325, 0.70, 0.09), pet.x, pet.y, pet.z)]
	return out

## mirrored: for figures that hold their weapon in the right hand.
static func bake(mirrored := false) -> Image:
	var img := Image.create_empty(BONES * 3, LINES, false, Image.FORMAT_RGBAH)
	for move: String in MOVES:
		var n: int = MOVES[move][1]
		for i in n:
			var all := pose(move, float(i) / n)
			for b in BONES:
				var m := all[b]
				if mirrored:
					var s := Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO)
					m = s * m * s
				for r in 3:
					img.set_pixel(b * 3 + r, MOVES[move][0] + i, Color(m.basis.x[r], m.basis.y[r], m.basis.z[r], m.origin[r]))
	return img
