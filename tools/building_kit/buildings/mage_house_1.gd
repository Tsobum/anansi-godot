extends CottageParts
## Room: a small stone cottage under a roof of turf, with shuttered windows, ivy, ferns and a stout chimney.

const GREY_WALL := Color(1.02, 1.02, 0.98)


func layout() -> void:
	yard(PackedVector2Array([Vector2(-3.6, -1.6), Vector2(-3.8, 1.8), Vector2(-2.6, 3.3), Vector2(0.4, 3.5), Vector2(2.8, 3.4), Vector2(3.8, 1.9), Vector2(3.85, -1.2), Vector2(2.9, -3.0), Vector2(0.2, -3.4), Vector2(-2.6, -3.2)]), 0.04, "plain", GARDEN, Color("8d7650"))
	var w := room(-3.0, 2.3, -2.5, 2.5)
	for i in 4:
		if i % 2:
			gable_end("fieldstone" if lod < 2 else "plain", w[i], DEEP, 2.8, 7.1, GREY_WALL if lod < 2 else Color("a9a698"))
		else:
			wall("fieldstone" if lod < 2 else "plain", w[i], DEEP, 2.8, GREY_WALL if lod < 2 else Color("a9a698"))
	ridged(-3.0, 2.3, -2.5, 2.5, 2.8, 7.1, true, TURF_ROOF, 0.5, [-1.0, 1.0], LOG, 1, "cottage" if lod < 2 else "cottagesolid", Color("7d9446"))
	chimney_stack(-1.0, 0.95, 4.6, 9.0, 0.55, GREY_WALL)
	# Gable with the door
	var f: Dictionary = w[1]
	on_k(ARCHED_DOOR, f, 2.5, 1.45, 0.3 if lod < 2 else 0.05, 2.45, 0.06)
	on_k(SHUTTERED, f, 0.92, 1.6, 0.75, 2.4)
	on_k(SHUTTERED, f, 4.08, 1.6, 0.75, 2.4)
	on_k(SHUTTERED, f, 2.5, 1.85, 3.2, 5.05)
	if lod == 2:
		return
	for i in 2 if lod == 0 else 1:
		box("", "plain", f, 1.75 - 0.15 * i, 3.25 + 0.15 * i, 0.0, 0.32 - 0.15 * i, 0.0, 0.5 + 0.3 * i, FLAGSTONE)
	# Back and sides
	on_k(CASEMENT, w[3], 2.5, 1.05, 3.4, 4.9)
	on_k(LEADED, w[3], 1.2, 1.1, 0.8, 2.15)
	on_k(ARCHED_DOOR, w[3], 3.7, 1.25, 0.05, 2.0)
	on_k(CASEMENT, w[2], 1.6, 0.95, 0.9, 2.35)
	on_k(CASEMENT, w[2], 3.9, 0.95, 0.9, 2.35)
	on_k(LEADED, w[0], 2.7, 1.1, 0.8, 2.15)
	ivy(f, 0.15, 0.0, 3.3, 0.5, 5)
	ivy(f, 4.9, 0.0, 2.9, 0.4, 5)
	ivy(w[0], 1.0, 0.0, 2.6, 0.6, 5)
	ivy(w[0], 4.7, 0.0, 2.6, 0.5, 5)
	ivy(w[3], 0.2, 0.0, 3.0, 0.5, 5)
	ivy(w[2], 2.75, 0.0, 2.5, 0.5, 5)
	for z: float in [2.9, -2.9]:     # what hangs from the eaves
		k_(IVY_EAVE, [Vector3(-3.2, 1.25, z), Vector3(-0.4, 1.25, z), Vector3(-0.4, 2.35, z), Vector3(-3.2, 2.35, z)], Vector3(0, 0, z), false, true)
	# Garden
	plant(BIG_FERN, Vector3(3.0, 0.04, 2.75), 1.5, 1.0, 20.0)
	plant(BIG_FERN, Vector3(-3.05, 0.04, 2.6), 1.3, 1.0, 60.0)
	plant(BIG_FERN, Vector3(2.8, 0.04, -2.6), 1.4, 1.0, 45.0)
	border(EDGING, Vector2(3.1, 2.6), Vector2(3.4, 0.9), 0.36)
	border(EDGING, Vector2(3.4, -0.9), Vector2(3.1, -2.5), 0.36)
	border(LOW_FLOWERS, Vector2(2.75, 2.3), Vector2(2.85, 0.95), 0.62)
	border(LOW_FLOWERS, Vector2(2.85, -0.95), Vector2(2.75, -2.3), 0.62)
	if lod > 0:
		return
	small_lamp(f, 1.72, 1.8)
	small_lamp(f, 3.28, 1.8)
	stone(Vector3(3.05, 0.0, 3.0), 0.45, 0.42)
	stone(Vector3(-3.3, 0.0, 1.9), 0.4, 0.5)
	stone(Vector3(-2.5, 0.0, 2.95), 0.3, 0.28)
	stone(Vector3(3.3, 0.0, -2.0), 0.32, 0.34)
	for i in 3:     # purlins under the gable
		for s: float in [-1.0, 1.0]:
			if i == 0 and s < 0:
				continue
			var y := 6.7 - 1.75 * i
			var z := 1.05 * i * s
			pole(Vector3(2.2, y, z), Vector3(2.75, y, z), 0.12, 0.12, 4, LOG_D, true)
	slabs([[3.45, 0.2, 0.32], [3.5, -0.45, 0.28]], 0.07)
	barrel(Vector3(-3.3, 0.0, 0.4), 0.27, 0.75)
