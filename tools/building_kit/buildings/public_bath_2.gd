extends FarmParts
## Bath House, tier 2: only its far version. The near and mid ones came from the older kit (tools/fit_building.gd).

func layout() -> void:
	if lod < 2:
		return
	var stone := Color("d9cbab")
	var clay := Color("b4562f")
	block("plain", -7.8, 7.8, DEEP, 0.9, -7.8, 7.8, stone, stone.lightened(0.1))
	poly("", "plain", range(8).map(func(i): return Vector3(1.0 + cos(TAU * i / 8) * 3.0, 0.95, 1.4 + sin(TAU * i / 8) * 2.4)), Vector3.UP, Color("2f8f8a"))
	# Two wings that meet at the back left corner, and the hall at the right
	for w: Array in [[-7.4, -3.9, -6.6, 2.4, 6.2, 8.2, false], [-4.6, 3.6, -7.4, -4.0, 6.2, 8.2, true], [3.2, 7.4, -7.4, -2.2, 5.4, 7.8, true]]:
		block("plain", w[0], w[1], 0.9, w[4], w[2], w[3], Color("b8664c"), clay)
		var mx: float = (w[0] + w[1]) / 2.0
		var mz: float = (w[2] + w[3]) / 2.0
		for s: float in [-1.0, 1.0]:
			if w[6]:
				var z: float = mz + ((w[3] - w[2]) / 2.0 + 0.3) * s
				poly("", "plain", [Vector3(w[0] - 0.2, w[4] - 0.2, z), Vector3(w[1] + 0.2, w[4] - 0.2, z), Vector3(w[1] + 0.2, w[5], mz), Vector3(w[0] - 0.2, w[5], mz)], Vector3(0, 1, s), clay)
				var x: float = w[1] if s > 0 else w[0]
				poly("", "plain", [Vector3(x, w[4], w[2]), Vector3(x, w[4], w[3]), Vector3(x, w[5], mz)], Vector3(s, 0, 0), stone)
			else:
				var x: float = mx + ((w[1] - w[0]) / 2.0 + 0.3) * s
				poly("", "plain", [Vector3(x, w[4] - 0.2, w[2] - 0.2), Vector3(x, w[4] - 0.2, w[3] + 0.2), Vector3(mx, w[5], w[3] + 0.2), Vector3(mx, w[5], w[2] - 0.2)], Vector3(s, 1, 0), clay)
				var z: float = w[3] if s > 0 else w[2]
				poly("", "plain", [Vector3(w[0], w[4], z), Vector3(w[1], w[4], z), Vector3(mx, w[5], z)], Vector3(0, 0, s), stone)
	poly("", "plain", [Vector3(-5.6, 2.9, 7.2), Vector3(1.4, 2.9, 7.2), Vector3(1.4, 3.6, 4.4), Vector3(-5.6, 3.6, 4.4)], Vector3(0, 1, 0.3), Color("c9a9a4"))
	for f: Array in [[-7.8, 1.2, 7.3], [4.6, 7.8, 7.3]]:
		block("plain", f[0], f[1], 0.9, 2.0, f[2], 7.8, stone, stone.lightened(0.15))
	block("plain", 7.3, 7.8, 0.9, 2.0, -2.0, 7.8, stone, stone.lightened(0.15))
