extends NexusParts
## Unstable Rift: a round tower in iron horns, with a watching eye over its door and a cold flame in a ring of runes on its roof.

const R := 4.9
const BAND_Y := 8.6
const UP_Y := 13.8
const DOOR_A := 67.5
const RIM := 5.3


func layout() -> void:
	begin_nexus()
	_walls()
	for v: Array in [[45, true], [135, true], [225, true], [315, true], [0, false], [180, false], [270, false]]:
		at_place(0, 0, 90.0 - v[0], func() -> void: storm_pier(0.46, R - 0.1, 7.1, 1.9, 6.15, 8.3 if v[1] else 4.6))
	at_place(0, 0, 90.0 - DOOR_A, _door)
	_crown()
	_brazier()
	rune_ring(4.75, 6.05, 19.1, 0.34, true)
	on_land(1, func() -> void: tuft(-2.6, 0, -6.2, 1.1))
	on_land(4, func() -> void: tuft(-2.2, 0, 6.4, 1.1))


func _walls() -> void:
	var n: int = [16, 12, 8][lod]
	stone_ring(O_C, R, 0.0, BAND_Y + 0.1, n, RIFT_BRICK, Vector2(2.4, 4.1), 0.0, 360.0, Color.WHITE, RIFT)
	stone_ring(O_C, R - 0.12, BAND_Y + 0.6, UP_Y, n, RIFT_BRICK, Vector2(2.4, 4.1), 0.0, 360.0, Color(0.95, 0.90, 0.92), RIFT.darkened(0.08))
	if lod < 2:
		hoop(O_C, R + 0.45, ROOT, R + 0.45, 1.5, n, Rect2(), 1, true, RIFT.darkened(0.06))
		hoop(O_C, R + 0.45, 1.5, R, 2.1, n, Rect2(), 1, true, RIFT_L)
	for i in n:      # iron band
		var a := 360.0 * i / n
		var z := 360.0 * (i + 1) / n
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		var p := [polar(O_C, R + 0.18, z, BAND_Y), polar(O_C, R + 0.18, a, BAND_Y), polar(O_C, R + 0.18, a, BAND_Y + 0.85), polar(O_C, R + 0.18, z, BAND_Y + 0.85)]
		if lod == 2:
			poly("", "plain", p, out, HORN)
		else:
			star_(part_of(RIVET_BAND, 0.0 if i % 2 else 0.5, 0.5 if i % 2 else 1.0), p, out)
	if lod < 2:
		hoop(O_C, R + 0.18, BAND_Y + 0.85, R - 0.2, BAND_Y + 0.86, n, Rect2(), 1, true, HORN_L)
	var c := cos(PI / n)
	for a: float in [22.5, 112.5, 157.5, 202.5, 247.5, 292.5, 337.5]:
		on_ring(LIGHT_LO, R * c + 0.06, a, 2.7, 1.25, 3.05)
	for a: float in [22.5, 112.5, 157.5, 247.5, 292.5]:
		on_ring(LIGHT_HI, (R - 0.12) * c + 0.06, a, 10.3, 0.85, 2.6)
	var i := 0
	for a: float in [45.0, 90.0, 0.0, 135.0, 180.0, 210.0, 270.0, 320.0]:
		on_ring(Rect2(SIGIL.position + Vector2(32 * (i % 4), 0), SIGIL.size), (R - 0.12) * c + 0.09, a, 10.0, 1.2, 2.4)
		i += 1


func _door() -> void:
	var z := R + 0.12
	var y := 1.7
	if lod == 2:
		var f := frame(Vector2(-1.3, z), Vector2(1.3, z), Vector2.ZERO)
		poly("", "plain", [P(f, 0, 0, 0.1), P(f, 2.6, 0, 0.1), P(f, 2.6, 4.6, 0.1), P(f, 1.3, 6.2, 0.1), P(f, 0, 4.6, 0.1)], f.n, HORN)
		return
	block("plain", -1.75, 1.75, ROOT, y, R - 0.6, 6.15, RIFT, RIFT_L)
	var f := frame(Vector2(-1.5, z), Vector2(1.5, z), Vector2.ZERO)
	star_(RIFT_DOOR, [P(f, 0, y, 0.2), P(f, 3.0, y, 0.2), P(f, 3.0, y + 4.9, 0.2), P(f, 0, y + 4.9, 0.2)], f.n, false)
	var arch_ := [Vector2(-1.5, 0), Vector2(-1.48, 2.7), Vector2(-1.2, 3.6), Vector2(-0.68, 4.42), Vector2(0, 4.88), Vector2(0.68, 4.42), Vector2(1.2, 3.6), Vector2(1.48, 2.7), Vector2(1.5, 0)]
	for i in arch_.size() - 1:      # thickness of the iron arch
		var a: Vector2 = arch_[i]
		var b_: Vector2 = arch_[i + 1]
		poly("", "plain", [Vector3(a.x, y + a.y, z + 0.2), Vector3(b_.x, y + b_.y, z + 0.2), Vector3(b_.x, y + b_.y, z - 0.5), Vector3(a.x, y + a.y, z - 0.5)], Vector3(a.x + b_.x, (a.y + b_.y) * 0.5 - 2.0, 0), HORN)
	if lod == 0:
		for i in range(1, 8):      # thorns
			var a: Vector2 = arch_[i]
			var d := (a - Vector2(0, 2.4)).normalized()
			var at := Vector3(a.x * 0.96, y + a.y * 0.98, z + 0.12)
			pole(at, at + Vector3(d.x, d.y, 0.25) * (1.25 if i == 4 else 0.7), 0.2, 0.0, 4, HORN_L if i % 2 else HORN)
	# The eye
	var e := Vector3(0, 11.5, R + 0.12)
	if lod < 2:
		var k := 10 if lod == 0 else 6
		pole(e - Vector3(0, 0, 0.4), e, 1.12, 1.12, k, HORN)
		star_(EYE_, [e + Vector3(-1.12, -1.12, 0.03), e + Vector3(1.12, -1.12, 0.03), e + Vector3(1.12, 1.12, 0.03), e + Vector3(-1.12, 1.12, 0.03)], Vector3(0, 0, 1), false)
		for i in 12 if lod == 0 else 4:
			var a := TAU * i / (12.0 if lod == 0 else 4.0)
			var d := Vector3(cos(a), sin(a), 0)
			pole(e + d * 1.0, e + d * (1.95 if i % 3 == 0 else 1.45), 0.17, 0.0, 3, HORN_L if i % 2 else HORN)
	# Stairs with spear heads on their walls
	var n := 5 if lod == 0 else 2
	for i in n:
		block("plain", -1.5, 1.5, ROOT, y * (n - i) / (n + 1), 6.15 + 1.5 * i / n, 6.15 + 1.5 * (i + 1) / n, RIFT, RIFT_L.lightened(0.05))
	for s: float in [-1.0, 1.0]:
		var x0 := 1.45 * s
		var x1 := 1.85 * s
		var side := [Vector3(x1, ROOT, 5.0), Vector3(x1, ROOT, 7.7), Vector3(x1, 0.95, 7.7), Vector3(x1, 2.35, 6.0), Vector3(x1, 2.35, 5.0)]
		poly("", "plain", side, Vector3(s, 0, 0), RIFT.darkened(0.08))
		poly("", "plain", side.map(func(v: Vector3) -> Vector3: return Vector3(x0, v.y, v.z)), Vector3(-s, 0, 0), RIFT.darkened(0.15))
		poly("", "plain", [Vector3(x0, 0.95, 7.7), Vector3(x1, 0.95, 7.7), Vector3(x1, 2.35, 6.0), Vector3(x0, 2.35, 6.0)], Vector3(0, 1, 0.8), RIFT_L)
		poly("", "plain", [Vector3(x0, 2.35, 6.0), Vector3(x1, 2.35, 6.0), Vector3(x1, 2.35, 5.0), Vector3(x0, 2.35, 5.0)], Vector3.UP, RIFT_L)
		poly("", "plain", [Vector3(x0, ROOT, 7.7), Vector3(x1, ROOT, 7.7), Vector3(x1, 0.95, 7.7), Vector3(x0, 0.95, 7.7)], Vector3(0, 0, 1), RIFT)
		if lod == 0:
			for i in 4:
				var at := Vector3(1.65 * s, lerpf(0.95, 2.35, i / 3.0), lerpf(7.5, 5.9, i / 3.0))
				pole(at - Vector3(0, 0.1, 0), at + Vector3(0, 0.6, 0), 0.07, 0.07, 3, HORN)
				pole(at + Vector3(0, 0.55, 0), at + Vector3(0, 1.25, 0), 0.2, 0.0, 4, HORN_L)


func _crown() -> void:
	var n: int = [16, 12, 8][lod]
	if lod < 2:
		hoop(O_C, R - 0.12, UP_Y - 0.5, RIM, UP_Y, n, Rect2(), 1, true, RIFT.darkened(0.3))
	hoop(O_C, RIM, UP_Y, RIM, UP_Y + 0.85, n, Rect2(), 1, true, HORN.lightened(0.12))
	hoop(O_C, RIM, UP_Y + 0.85, 4.5, UP_Y + 0.86, n, Rect2(), 1, true, RIFT_L)
	if lod < 2:
		hoop(O_C, 4.5, UP_Y + 0.4, 4.5, UP_Y + 0.86, n, Rect2(), 1, true, RIFT)      # seen from inside
		for i in n:
			var a := 360.0 * i / n
			var z := 360.0 * (i + 1) / n
			var m := polar(O_C, 1.0, (a + z) / 2.0)
			poly("", "plain", [polar(O_C, 4.5, a, UP_Y + 0.4), polar(O_C, 4.5, z, UP_Y + 0.4), polar(O_C, 4.5, z, UP_Y + 0.86), polar(O_C, 4.5, a, UP_Y + 0.86)], -m, RIFT.darkened(0.1))
			var uv := func(q: Vector3) -> Vector2: return (ROOF_DISC.position + Vector2(48, 48) + Vector2(q.x, q.z) / 4.55 * 47.0) / 512.0
			var t := [Vector3(0, UP_Y + 0.4, 0), polar(O_C, 4.5, a, UP_Y + 0.4), polar(O_C, 4.5, z, UP_Y + 0.4)]
			poly("", "nexussolid", t, Vector3.UP, Color.WHITE, t.map(uv))
	else:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(O_C, 4.5, 360.0 * i / n, UP_Y + 0.8)), Vector3.UP, RIFT_L)
	for i in 16 if lod == 0 else 8 if lod == 1 else 4:
		var a := 45.0 + 360.0 * i / (16.0 if lod == 0 else 8.0 if lod == 1 else 4.0)
		var big := lod == 2 or i % (4 if lod == 0 else 2) == 0
		var d := polar(O_C, 1.0, a)
		horn(d * (RIM + 0.02) + Vector3(0, UP_Y + 0.35, 0), d, 0.5 if big else 0.27, 2.9 if big else 1.35, 2.5 if big else 1.3)


func _brazier() -> void:
	var y := UP_Y + 0.4
	var k: int = [8, 6, 4][lod]
	pole(Vector3(0, y, 0), Vector3(0, y + 0.5, 0), 1.35, 1.15, k, HORN, true)
	if lod < 2:
		for i in 6 if lod == 0 else 4:
			var a := 360.0 * i / (6.0 if lod == 0 else 4.0) + 15.0
			var b_ := polar(O_C, 1.0, a)
			pole(b_ * 1.35 + Vector3(0, y, 0), b_ * 0.72 + Vector3(0, y + 2.4, 0), 0.17, 0.12, 4 if lod == 0 else 3, HORN_L if i % 2 else HORN)
			if lod == 0:
				pole(b_ * 1.7 + Vector3(0, y, 0), b_ * 1.15 + Vector3(0, y + 0.95, 0), 0.22, 0.0, 3, HORN)
	else:
		pole(Vector3(0, y, 0), Vector3(0, y + 2.4, 0), 0.8, 0.7, 4, HORN)
	pole(Vector3(0, y + 2.2, 0), Vector3(0, y + 3.1, 0), 0.75, 1.35, k, HORN, true)
	for i in 6 if lod == 0 else 0:
		var d := polar(O_C, 1.0, 60.0 * i)
		horn(d * 1.32 + Vector3(0, y + 3.0, 0), d, 0.24, 1.15, 0.7)
	fire_(Vector3(0, y + 2.95, 0), 1.15, 4.9, COLD_FIRE)
