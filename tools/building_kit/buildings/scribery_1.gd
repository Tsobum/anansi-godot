extends ScribeParts
## Clerk's Office: the watchtower with an open porch, a small hall and a long store behind it.

const T := [-4.6, 1.8, -4.0, 2.4]      # the tower
const TOP := 15.0


func layout() -> void:
	begin_scribes()
	tower_()
	porch_()
	hall_()
	store_()
	shrink(Vector2(0.65, -1.2), 0.385)


func tower_() -> void:
	var f := watchtower(T[0], T[1], T[2], T[3], TOP, 7.0)
	corner_props(T[0], T[1], T[2], T[3], 10.0)
	on_k(TWIN_LIT, f[0], 3.2, 3.0, 10.4, 13.7)
	on_k(GREAT_LIGHT, f[1], 3.2, 2.2, 10.4, 13.7)
	on_k(TWIN_DARK, f[2], 3.2, 3.0, 10.4, 13.7)
	on_k(TWIN_DARK, f[3], 3.2, 3.0, 10.4, 13.7)
	for i in 4:
		on_m(ARROW_WINDOW, f[i], 3.2, 0.9, 8.3, 9.9)


## The open porch in front of the door.
func porch_() -> void:
	var f := room(-6.4, 1.4, 2.4, 8.6)
	great_arch(f[0], 5.6)
	great_arch(f[1], 5.6)
	great_arch(f[3], 5.6)
	# Walls over the side arches follow the roof
	for i: int in [1, 3]:
		var p := [P(f[i], 0, 5.6, 0), P(f[i], f[i].len, 5.6, 0), P(f[i], f[i].len if i == 1 else 0.0, 7.9, 0)]
		poly("", "plain", p, f[i].n, plain_colour(KS))
	tiled_lean(Vector3(-6.7, 5.75, 8.3), Vector3(1.7, 5.75, 8.3), Vector3(1.7, 8.2, 2.4), Vector3(-6.7, 8.2, 2.4))
	coping(Vector3(-6.7, 5.9, 8.6), Vector3(1.7, 5.9, 8.6), Vector3(0, 0, 1), 1.0)
	if lod < 2:
		var w := frame(Vector2(T[0], T[3]), Vector2(T[1], T[3]), Vector2.ZERO)
		on_m(STRAP_DOOR, w, 4.0, 2.6, 0.0, 4.1, 0.08)
		coping(Vector3(T[0] - 0.4, 8.35, T[3] + 0.05), Vector3(T[1] + 0.3, 8.35, T[3] + 0.05), Vector3(0, 0, 1), 0.7)
	if lod == 0:
		lamp(Vector3(-2.5, 4.0, 5.6))


func hall_() -> void:
	var f := room(1.8, 9.0, -4.4, 3.2)
	raked(f[0], 8.0, 5.6)
	mason(f[1], 0, 5.6, KS)
	stones(f[1], 0, 5.0)
	stones(f[0], 0, 5.0, false)
	if lod == 0:
		for u: float in [0.45, f[1].len - 0.45]:
			box("", "plain", f[1], u - 0.65, u + 0.65, 0, 1.5, 0, 0.25, TRIM_)
	if lod == 2:
		mason(f[2], 0, 5.6, KS)
	else:
		raked(f[2], 5.6, 8.0)
	tiled_lean(Vector3(9.5, 5.5, 2.9), Vector3(9.5, 5.5, -4.2), Vector3(1.8, 8.05, -4.2), Vector3(1.8, 8.05, 2.9))
	on_k(ROUND_LIGHT, f[0], 3.6, 2.0, 4.4, 6.4)
	on_k(SLIM_LIGHT, f[0], 5.0, 1.0, 1.4, 3.8)
	on_k(GREAT_LIGHT, f[1], 3.8, 2.6, 1.2, 5.0)
	beam_lamp(f[0], 1.3, 4.6)
	on_land(3, func() -> void:
		stone_bench(3.2, 6.6, 3.8, 4.8)
		if lod < 2:
			barrel(Vector3(9.9, -0.2, 0.9), 0.6, 1.9)
		if lod == 0:
			crate(9.8, 2.4, -0.1, 0.6)
			crate(9.8, -0.6, -0.1, 0.5))


## Long store behind the tower, with a door of its own.
func store_() -> void:
	var f := room(-8.6, 5.4, -10.0, -4.4)
	for i in 4:
		if i == 0 and lod == 2:
			continue
		mason(f[i], 0, 5.0, KS)
		stones(f[i], 0, 4.7)
	for i: int in [1, 3]:
		gable_wall(f[i], 5.0, 8.4, KS)
	tiled(-8.6, 5.4, -10.0, -4.4, 5.0, 8.4, true)
	if lod < 2:
		on_m(STRAP_DOOR, f[2], 9.6, 2.2, 0.6, 4.0, 0.06)
		on_m(BARRED_WINDOW, f[2], 3.4, 1.5, 2.2, 4.1)
		on_m(ARROW_WINDOW, f[3], 2.8, 0.9, 2.0, 3.8)
		on_m(ARROW_WINDOW, f[1], 2.8, 0.9, 2.0, 3.8)
		on_m(ARROW_WINDOW, f[0], 2.0, 0.9, 2.0, 3.8)
		on_m(SMALL_WINDOW, f[2], 6.4, 1.2, 2.3, 3.9)
	on_land(1, func() -> void:
		if lod < 2:
			block("plain", -5.6, -2.8, ROOT, 0.6, -11.0, -10.0, TRIM_, TRIM_.lightened(0.15))
			log_pile(f[2], 11.2, 2.6)
			barrel(Vector3(-0.6, -0.2, -10.8), 0.6, 1.9))
	on_land(2, func() -> void:
		if lod == 0:
			crate(0.8, -10.8, -0.1, 0.6))
