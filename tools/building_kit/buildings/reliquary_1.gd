extends RelicParts
## Memorial Hall: a chapel of mossy rubble under crimson slates, painted panels in gold frames between its buttresses, a bell over the door.

const HALF := 3.9
const Z0 := -6.3
const Z1 := 5.7
const EAVE := 7.2
const TOP := 13.7


func layout() -> void:
	begin_relic()
	var g := room(-HALF, HALF, Z0, Z1)
	for f in g:
		mason(f, 0.0, EAVE, MOSS_WALL)
	for i: int in [0, 2]:
		mason_gable(g[i], EAVE, TOP, MOSS_WALL)
	holy_roof(HALF, Z0 - 0.35, Z1 + 0.35, EAVE, TOP, CRIMSON, CRIMSON_F, GOLD_ if lod < 2 else CRIMSON_F, 0.35)
	pierced_gold(GOLD_CREST, Vector3(0, TOP + 0.1, Z0 + 0.2), Vector3(0, TOP + 0.1, Z1 - 1.9), 1.15)
	for i: int in [1, 3]:
		_side(g[i])
	for q: Array in [[0, 0.65], [0, HALF * 2 - 0.65], [2, 0.65], [2, HALF * 2 - 0.65]]:
		buttress_(g[q[0]], q[1], 5.6)
	_front(g[0])
	_back(g[2])
	on_land(3, func() -> void: tuft(5.6, 0, 6.6, 1.1))
	on_land(4, func() -> void: tuft(-5.9, 0, 6.5, 1.0))
	on_land(1, func() -> void: tuft(-4.6, 0, -7.4, 1.1))


## Buttress of grey stone with two sloping, mossy shoulders.
func buttress_(f: Dictionary, u: float, y: float, w := 1.15, out := 1.45) -> void:
	if lod == 2:
		return
	var a := u - w / 2
	var b_ := u + w / 2
	var k := out * 0.62
	var rows := [[ROOT, out + 0.18], [0.9, out + 0.18], [1.05, out], [y * 0.5, out], [y * 0.5 + 0.85, k], [y - 1.2, k], [y, 0.0]] if lod == 0 else [[ROOT, out], [y - 1.6, k], [y, 0.0]]
	for i in rows.size() - 1:
		var p: Array = rows[i]
		var q: Array = rows[i + 1]
		var steep: bool = q[1] < p[1]
		var c := [P(f, a, p[0], p[1]), P(f, b_, p[0], p[1]), P(f, b_, q[0], q[1]), P(f, a, q[0], q[1])]
		if not steep and i > 0 and lod == 0:
			pic(Rect2(4 if i == 3 else 100, 4, 38, 78 if i == 3 else 44), c, f.n, false, "barrackssolid", MOSS_WALL)
		else:
			poly("", "plain", c, f.n + (Vector3.UP if steep else Vector3.ZERO), Color("93977a") if steep and i > 1 else MOSS_TRIM)
		for s: float in [a, b_]:
			poly("", "plain", [P(f, s, p[0], 0), P(f, s, p[0], p[1]), P(f, s, q[0], q[1]), P(f, s, q[0], 0)], f.u * (-1.0 if s == a else 1.0), MOSS_TRIM.darkened(0.10))


func _side(f: Dictionary) -> void:
	for i in 3:
		var u: float = f.len * (0.5 + 0.315 * (i - 1))
		on_relic(MURALS[i], f, u, 0.9, 2.15, 3.95, 0.12)
		on_relic(LANCET_, f, u, 5.0, 0.8, 1.55)
		if lod == 0:
			box("", "plain", f, u - 1.2, u + 1.2, 0.68, 0.95, 0.0, 0.34, GOLD_)
			for s: float in [-1.0, 1.0]:
				pole(P(f, u + 0.95 * s, 0.95, 0.2), P(f, u + 0.95 * s, 3.2, 0.2), 0.12, 0.10, 4, GOLD_L)
	for t: float in [0.05, 0.345, 0.655, 0.95]:
		buttress_(f, f.len * t, 5.2)
	if lod == 0:
		for i in 8:     # stones that carry the eave
			var u: float = f.len * (i + 0.5) / 8.0
			box("", "plain", f, u - 0.12, u + 0.12, EAVE - 1.0, EAVE - 0.62, 0.0, 0.3, MOSS_TRIM.darkened(0.25))
	creeper(f, f.len * 0.45, 0.0, 1.0, 0.14, 1.9)


func _front(f: Dictionary) -> void:
	on_relic(CHAPEL_DOOR, f, HALF, 0.35, 3.0, 4.3, 0.10)
	on_relic(TWO_LIGHT, f, HALF, 6.5, 1.9, 3.3)
	on_relic(FOIL, f, HALF, 4.95, 0.95, 0.95)
	for s: float in [-1.0, 1.0]:
		on_relic(NICHE_, f, HALF + 2.0 * s, 4.1, 0.85, 1.9)
	door_steps(f, HALF, 3.4, 0.36, 2)
	if lod < 2:      # gold lace under the edge of the roof
		var slope := (TOP - EAVE) / HALF
		var y := TOP + 0.05
		for s: float in [-1.0, 1.0]:
			var x0 := 0.0
			var x1 := (HALF + 0.1) * s
			var k := 0.047
			var drop := slope * (HALF + 0.1) - 108.0 * k
			var z := Z1 + 0.42
			var p := [Vector3(x0, y - 176.0 * k, z), Vector3(x1, y - 176.0 * k - drop, z), Vector3(x1, y - drop, z), Vector3(x0, y, z)]
			pic(LACE, p, Vector3(0, 0, 1), true, "relic")
	for s: float in [-1.0, 1.0]:
		gold_pier(Vector3((HALF + 0.35) * s, EAVE - 0.9, Z1 + 0.15), 0.42, 3.0, 2.3)
	# The bell over the gable
	at_place(0, Z1 - 0.75, 0, func() -> void: _bell(), TOP - 1.6)


func _bell() -> void:
	var w := 1.15
	block("plain", -w, w, -1.0, 1.7, -0.7, 0.7, MOSS_TRIM, MOSS_TRIM.lightened(0.15))
	if lod == 2:
		poly("", "plain", [Vector3(-w, 1.7, 0.4), Vector3(w, 1.7, 0.4), Vector3(0, 5.6, 0.4)], Vector3(0, 0, 1), MOSS_TRIM)
		poly("", "plain", [Vector3(-w, 1.7, -0.4), Vector3(w, 1.7, -0.4), Vector3(0, 5.6, -0.4)], Vector3(0, 0, -1), MOSS_TRIM)
		return
	for s: float in [-1.0, 1.0]:
		block("plain", w * s - 0.28, w * s + 0.28, 1.7, 4.0, -0.5, 0.5, MOSS_TRIM.lightened(0.05), MOSS_TRIM)
		poly("", "plain", [Vector3(1.6 * s, 3.8, 0.75), Vector3(1.6 * s, 3.8, -0.75), Vector3(0, 5.7, -0.75), Vector3(0, 5.7, 0.75)], Vector3(s, 1, 0), Color("8b8e76"))
		poly("", "plain", [Vector3(-1.45, 4.0, 0.6 * s), Vector3(1.45, 4.0, 0.6 * s), Vector3(0, 5.6, 0.6 * s)], Vector3(0, 0, s), MOSS_TRIM.lightened(0.12))
		if lod == 0:
			for q: float in [-1.0, 1.0]:      # thick edge of the little roof, haunches of the arch
				poly("", "plain", [Vector3(1.6 * q, 3.8, 0.75 * s), Vector3(0, 5.7, 0.75 * s), Vector3(0, 5.42, 0.75 * s), Vector3(1.6 * q, 3.5, 0.75 * s)], Vector3(0, 0, s), MOSS_TRIM.lightened(0.25))
				poly("", "plain", [Vector3(0.88 * q, 3.2, 0.5 * s), Vector3(0.88 * q, 4.0, 0.5 * s), Vector3(0, 4.0, 0.5 * s), Vector3(0.45 * q, 3.8, 0.5 * s)], Vector3(0, 0, s), MOSS_TRIM.lightened(0.05))
	if lod == 0:
		slab(Vector3(0, 1.6, 0), 0.0, 0.0, MOSS_TRIM)
		block("plain", -w - 0.4, w + 0.4, 1.62, 1.86, -0.8, 0.8, MOSS_TRIM.lightened(0.1), MOSS_TRIM.lightened(0.25))
		pole(Vector3(-1.0, 3.7, 0), Vector3(1.0, 3.7, 0), 0.1, 0.1, 4, LOG_D)
	var n := 8 if lod == 0 else 4
	var brass := Color("c08a48")
	pole(Vector3(0, 2.35, 0), Vector3(0, 2.6, 0), 0.62, 0.46, n, brass)
	pole(Vector3(0, 2.6, 0), Vector3(0, 3.3, 0), 0.46, 0.34, n, brass.lightened(0.1))
	pole(Vector3(0, 3.3, 0), Vector3(0, 3.55, 0), 0.34, 0.08, n, brass.lightened(0.2))
	gold_sun(Vector3(0, 7.5, 0), 0.95)


func _back(f: Dictionary) -> void:
	on_relic(TALL_GLASS, f, HALF, 2.0, 2.9, 5.6, 0.10)
	on_relic(NICHE_, f, HALF, 9.0, 0.8, 1.8)
	creeper(f, 1.9, 0.0, 1.3, 0.14, 3.4)
	at_place(0, Z0 - 0.1, 180, func() -> void: hawk(1.0, false), TOP + 0.4)
