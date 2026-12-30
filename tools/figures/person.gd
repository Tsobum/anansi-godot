extends "res://tools/figures/figure_maker.gd"
## The body that all classes share: head with a painted face, coat, cape, arms and legs. A class adds hair, hat and weapon.

const SKIN := Color("f6caa8")
const MID := Vector3(0, 0.63, 0)
const HAND := Vector3(0.255, 0.23, 0.085) ## where the weapon is held

func _face(v: Vector3, out: Vector3) -> Vector2:
	if out.z < 0.05:
		return Vector2(0.27, 0.02) # plain skin
	return Vector2(0.25 + 0.5 * clampf((v.x + 0.26) / 0.52, 0.0, 1.0), 0.5 * clampf((0.86 - v.y) / 0.46, 0.0, 1.0))

func head(ears := true) -> void:
	var n := 8 if lod == 0 else 6
	var a := ring(Vector3(0, 0.425, 0.02), 0.13, 0.13, n)
	skin([a, ring(Vector3(0, 0.55, 0.01), 0.25, 0.23, n), ring(Vector3(0, 0.80, -0.01), 0.222, 0.205, n)], HEAD, Color.WHITE, _face, MID)
	if lod == 0 and ears:
		for s: float in [-1.0, 1.0]:
			tri([Vector3(0.225 * s, 0.66, 0.03), Vector3(0.225 * s, 0.54, 0.03), Vector3(0.32 * s, 0.63, 0.0)], Vector3(0, 0, 1), HEAD, SKIN)

func _coat(v: Vector3, out: Vector3) -> Vector2:
	var u := clampf((v.x + 0.2) / 0.4, 0.0, 1.0)
	return Vector2(0.5 * u + (0.0 if out.z > -0.02 else 0.5), 0.5 + 0.5 * clampf((0.42 - v.y) / 0.28, 0.0, 1.0))

## hem: how wide the coat is at the knees.
func coat(hem := 1.0, low := 0.145) -> void:
	var n := 8 if lod == 0 else 5
	var foot := ring(Vector3(0, low, 0), 0.185 * hem, 0.165 * hem, n)
	var neck := ring(Vector3(0, 0.42, 0), 0.085, 0.075, n)
	skin([foot, ring(Vector3(0, 0.27, 0), 0.128, 0.112, n), neck] if lod == 0 else [foot, neck], TORSO, Color.WHITE, _coat)

## Collar over the shoulders, open in front.
func mantle(col: Color, wide := 1.0) -> void:
	if lod > 0:
		return
	var n := 8
	var up := ring(Vector3(0, 0.435, 0), 0.10, 0.09, n)
	var down := ring(Vector3(0, 0.315, -0.005), 0.215 * wide, 0.18 * wide, n)
	for i in n:
		var j := (i + 1) % n
		if up[i].z > 0.07 and up[j].z > 0.07:
			continue
		quad([down[i], down[j], up[j], up[i]], (down[i] + down[j]) * Vector3(1, 0, 1) + Vector3(0, 0.1, 0), TORSO, col if i % 2 else col.lightened(0.05))

func cape(wide := 1.0, low := 0.085) -> void:
	var rows := [[0.40, 0.10, -0.095], [0.25, 0.20 * wide, -0.17], [low, 0.25 * wide, -0.215]] if lod == 0 else [[0.40, 0.12, -0.10], [low, 0.25 * wide, -0.215]]
	for k in rows.size() - 1:
		for s: float in [-1.0, 1.0]:
			var p := [Vector3(0, rows[k][0], rows[k][2] - 0.025), Vector3(rows[k][1] * s, rows[k][0], rows[k][2] + 0.03), Vector3(rows[k + 1][1] * s, rows[k + 1][0], rows[k + 1][2] + 0.04), Vector3(0, rows[k + 1][0], rows[k + 1][2] - 0.025)]
			quad(p, Vector3(s * 0.3, 0.2, -1), CAPE, Color.WHITE, p.map(func(v: Vector3) -> Vector2: return Vector2(0.76 + 0.23 * minf(1.0, absf(v.x) / 0.30), 0.01 + 0.23 * clampf((0.40 - v.y) / 0.32, 0.0, 1.0))))

func limbs(sleeve: Color, boot: Color, sleeve_wide := 1.0, hands := SKIN) -> void:
	var n := 4 if lod == 0 else 3
	for s: float in [-1.0, 1.0]:
		var arm := ARM_L if s > 0 else ARM_R
		var leg := LEG_L if s > 0 else LEG_R
		tube(Vector3(0.10 * s, 0.385, 0.0), Vector3(0.225 * s, 0.255, 0.055), 0.045, 0.066 * sleeve_wide, n, arm, sleeve)
		if lod == 0:
			tube(Vector3(0.212 * s, 0.27, 0.05), Vector3(0.253 * s, 0.205, 0.072), 0.044, 0.050, n, arm, hands, true)
			tube(Vector3(0.065 * s, 0.20, 0.0), Vector3(0.075 * s, 0.03, 0.0), 0.05, 0.054, n, leg, Color.WHITE, false, func(v: Vector3, _o: Vector3) -> Vector2: return Vector2(0.02 + 0.2 * clampf((absf(v.x) - 0.01) / 0.13, 0.0, 1.0), 0.14 + 0.2 * clampf((0.2 - v.y) / 0.17, 0.0, 1.0)))
			tube(Vector3(0.075 * s, 0.045, -0.045), Vector3(0.08 * s, 0.035, 0.095), 0.056, 0.042, n, leg, boot, true)
		else:
			tube(Vector3(0.07 * s, 0.19, 0.0), Vector3(0.08 * s, 0.0, 0.03), 0.05, 0.065, n, leg, boot)
