extends BarracksParts
## Barracks: a long hall of honey-coloured stone under slates, higher in the middle, with a wooden platform before the upper door and
## open arches under it. The training yard lies around it. No ground of its own.

const BACK := -6.6
const FRONT := -0.4
const H_WING := 7.6
const H_MID := 8.9
const QUOIN := Color(0.92, 0.82, 0.66)


func layout() -> void:
	free = true
	var fine := lod == 0
	var l := room(-7.4, -3.6, BACK + 0.4, FRONT - 0.5)
	var r := room(3.6, 7.4, BACK + 0.4, FRONT - 0.5)
	var c := room(-3.6, 3.6, BACK, FRONT)
	for i: int in [0, 2, 3]:
		mason(l[i], 0, H_WING, HONEY_WALL)
	for i: int in [0, 1, 2]:
		mason(r[i], 0, H_WING, HONEY_WALL)
	for i in 4:
		if lod == 2 and i % 2 == 1:
			continue
		mason(c[i], 0, H_MID, HONEY_WALL)     # the sides show where the wings stand back
	corner(l[0], 0, H_WING, QUOIN, true, false)
	corner(l[2], 0, H_WING, QUOIN, false, true)
	corner(l[3], 0, H_WING, QUOIN)
	corner(r[0], 0, H_WING, QUOIN, false, true)
	corner(r[2], 0, H_WING, QUOIN, true, false)
	corner(r[1], 0, H_WING, QUOIN)
	for i: int in [0, 2]:
		corner(c[i], 0, H_MID, QUOIN, true, true, 0.75)
	gable_wall(l[3], H_WING, 11.0, HONEY_WALL)
	gable_wall(r[1], H_WING, 11.0, HONEY_WALL)
	gable_wall(c[1], H_MID, 13.2, HONEY_WALL)
	gable_wall(c[3], H_MID, 13.2, HONEY_WALL)
	rimmed_roof(-7.4, -3.6, BACK + 0.4, FRONT - 0.5, H_WING, 11.0, 1, [-7.3], HONEY_TRIM)
	rimmed_roof(3.6, 7.4, BACK + 0.4, FRONT - 0.5, H_WING, 11.0, 1, [7.3], HONEY_TRIM)
	rimmed_roof(-3.6, 3.6, BACK, FRONT, H_MID, 13.2, 2, [-3.5, 3.5], HONEY_TRIM)
	stack(2.0, -4.3, 11.0, 14.8, 0.65)
	flag_(Vector3(-3.5, 13.3, -3.5), 4.4, FLAG_SLATE, 4.0)
	if lod == 2:
		block("plain", -3.4, 3.4, 3.6, 4.1, FRONT, 2.2, LOG, LOG.lightened(0.12))
		return
	# Beam around the wings
	for q: Dictionary in [l[0], l[3], l[2], r[0], r[1], r[2]]:
		poly("", "plain", [P(q, 0, 3.7, 0.08), P(q, q.len, 3.7, 0.08), P(q, q.len, 4.15, 0.08), P(q, 0, 4.15, 0.08)], q.n, OAK_B.lightened(0.06))
	# Windows and doors: front
	for u: float in [1.1, 2.7]:
		on_m(SMALL_WINDOW, l[0], u, 1.05, 5.1, 6.7)
		on_m(SMALL_WINDOW, r[0], u, 1.05, 5.1, 6.7)
	for u: float in [1.35, 5.85]:
		on_m(SMALL_WINDOW, c[0], u, 1.05, 5.7, 7.3)
	on_m(STRAP_DOOR, c[0], 3.6, 2.3, 4.0, 7.5, 0.08)
	on_m(DARK_ARCH, c[0], 1.7, 2.1, 0.0, 2.9, 0.06)
	on_m(DARK_ARCH, c[0], 5.0, 2.1, 0.0, 2.9, 0.06)
	# Ends
	on_m(SMALL_WINDOW, r[1], 2.65, 1.05, 5.1, 6.7)
	on_m(STRAP_DOOR, r[1], 2.65, 1.9, 0.0, 3.1, 0.06)
	on_m(SMALL_WINDOW, l[3], 2.65, 1.05, 5.1, 6.7)
	on_m(STRAP_DOOR, l[3], 2.65, 1.9, 0.0, 3.1, 0.06)
	# Back
	for u: float in [1.7, 2.9, 4.6, 5.8]:
		on_m(BARRED_WINDOW, c[2], u, 1.05, 5.8, 7.4)
	on_m(STRAP_DOOR, c[2], 2.6, 1.9, 0.0, 3.0, 0.06)
	on_m(SMALL_WINDOW, c[2], 5.6, 1.0, 1.9, 3.4)
	for q: Array in [[l[2], 1.2], [l[2], 2.6], [r[2], 1.2], [r[2], 2.6]]:
		on_m(SMALL_WINDOW, q[0], q[1], 1.05, 5.1, 6.7)
	on_m(ARROW_WINDOW, r[2], 1.8, 0.95, 1.5, 3.2)
	prop_(c[2], 0.5, 4.6, 0.8, 1.0, HONEY_TRIM)
	prop_(c[2], 3.95, 8.2, 0.7, 1.0, HONEY_TRIM)
	prop_(c[2], 6.7, 4.6, 0.8, 1.0, HONEY_TRIM)
	ivy(c[2], 1.3, 0.0, 6.2, 0.5, 6)
	ivy(c[2], 6.1, 0.0, 5.2, 0.5, 6)
	# Platform before the upper door, with stairs
	var y := 3.95
	block("wood", -3.4, 3.4, y - 0.4, y, FRONT, 1.8, LOG, Color(1.0, 0.84, 0.72), "wood")
	if fine:
		poly("", "plain", [Vector3(-3.4, y - 0.4, 1.8), Vector3(3.4, y - 0.4, 1.8), Vector3(3.4, y - 0.4, FRONT), Vector3(-3.4, y - 0.4, FRONT)], Vector3.DOWN, LOG_D)
	bars(Vector3(-3.35, y, FRONT), Vector3(-3.35, y, 1.75), Vector3(-1, 0, 0), 1.1)
	bars(Vector3(-3.35, y, 1.75), Vector3(-0.1, y, 1.75), Vector3(0, 0, 1), 1.1)
	bars(Vector3(1.7, y, 1.75), Vector3(3.35, y, 1.75), Vector3(0, 0, 1), 1.1)
	bars(Vector3(3.35, y, 1.75), Vector3(3.35, y, FRONT), Vector3(1, 0, 0), 1.1)
	for x: float in [-3.2, -0.3, 1.9, 3.2]:
		leg(x, 1.6, y - 0.3)
		if fine:
			pole(Vector3(x, y, 1.7), Vector3(x, y + 1.25, 1.7), 0.13, 0.13, 4, OAK_B, true)
			var s := 1.0 if x < 0.8 else -1.0
			if absf(x) > 3.0:
				pole(Vector3(x, y - 1.4, 1.6), Vector3(x + 0.95 * s, y - 0.35, 1.6), 0.12, 0.12, 3, OAK_B)
	flight(Vector3(0.8, y, 1.8), Vector3(0, 0, 1), 3.7, 1.7, 8)
	_yard(fine)


func _yard(fine: bool) -> void:
	on_land(4, func() -> void:
		rack(SPEARS, -6.3, 3.4, 62, 3.2, 3.6)
		rack(AXES, -5.6, 0.9, 40, 2.4, 3.3)
		stump(Vector3(-4.7, 0, 6.4))
		anvil(Vector3(-2.7, 0, 3.4)))
	on_land(3, func() -> void:
		rack(BLADES, -0.9, 6.9, 15, 3.0, 2.3)
		crate(2.6, 7.1, -0.1, 0.55)
		crate(3.9, 7.0, -0.1, 0.55)
		if fine:
			crate(3.2, 7.05, 1.0, 0.48)
		barrel(Vector3(4.6, -0.2, 4.2), 0.62, 1.8)
		target(6.5, 4.6, 40)
		target(6.7, 1.7, 55)
		if fine:
			for q: Array in [[0.1, 0.1], [-0.2, 0.15], [0.05, -0.2]]:
				pole(Vector3(4.6 + q[0], 1.4, 4.2 + q[1]), Vector3(4.6 + q[0] * 3, 2.8, 4.2 + q[1] * 3), 0.05, 0.05, 3, LOG.lightened(0.3)))
	on_land(2, func() -> void:
		barrel(Vector3(4.6, -0.2, 0.3), 0.55, 1.6)
		# Woodshed behind
		at_place(5.6, -6.2, 180, func() -> void:
			for x: float in [-1.4, 1.4]:
				leg(x, 1.35, 2.2, 0.13)
			lean(PLANK_GATE, Vector3(-1.7, 2.1, 1.6), Vector3(1.7, 2.1, 1.6), Vector3(1.7, 3.1, -0.05), Vector3(-1.7, 3.1, -0.05), OAK_B, "hallsolid")
			logs(room(-1.3, 1.3, -1.0, 0.0)[0], 1.3, 2.4, 1.5, 0.9)))
	on_land(1, func() -> void:
		barrel(Vector3(-4.4, -0.2, -7.0), 0.55, 1.7)
		crate(-5.8, -6.95, -0.1, 0.5)
		if fine:
			crate(-7.0, -7.0, -0.1, 0.45))
