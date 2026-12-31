extends StarParts
## The pirates' airship: a sloop with a lit stern, canvas wings, screws under the keel and one behind the rudder. It flies, so it is
## seen from below as well: every part has a number from FLIES up (game/shaders/turning.gdshaderinc), which also keeps all its faces.
## Bow along +X, the main deck near y = 0. Drawn on 3 x 3 tiles. Picture: source/airship.png (layer 52), by tools/make_airship_layer.py.

const STERN_SCREW := 25.0
const LIFT_SCREWS: Array[float] = [26.0, 27.0, 28.0, 29.0]
const FLIES := 30.0
const LEFT_WINGS := 31.0
const RIGHT_WINGS := 32.0

const MAIN_CLOTH := [Rect2(0, 0, 128, 208), Rect2(535, 385, 500, 810)]      # place on the sheet, place in the picture
const MIDDLE_JIB := [Rect2(128, 0, 112, 100), Rect2(1160, 610, 500, 450)]
const OUTER_JIB := [Rect2(128, 100, 112, 90), Rect2(1290, 520, 540, 430)]
const INNER_JIB := [Rect2(240, 0, 72, 100), Rect2(1150, 700, 310, 435)]
const WING_CLOTH := [Rect2(312, 0, 160, 80), Rect2(1190, 1400, 720, 360)]
const RUDDER := [Rect2(472, 128, 32, 96), Rect2(480, 1570, 98, 318)]
const BEAK := [Rect2(448, 264, 40, 88), Rect2(1470, 1155, 125, 270)]
const SHROUDS := Rect2(472, 4, 40, 106)
const HULL_BAND := Rect2(240, 100, 160, 56)
const HULL_LOW := Rect2(240, 157, 112, 44)
const HULL_PIPES := Rect2(400, 80, 72, 48)
const GALLERY_ := Rect2(400, 128, 72, 78)
const STERN_ := Rect2(128, 192, 112, 91)
const RAIL_B := Rect2(240, 208, 128, 23)
const SCREW_6 := Rect2(240, 232, 64, 64)
const SCREW_4 := Rect2(304, 232, 64, 64)
const SKULL_FLAG := Rect2(368, 208, 72, 64)
const BRASS_C := Rect2(440, 224, 48, 40)
const DECK_ := Rect2(0, 216, 96, 48)
const HELM := Rect2(416, 272, 32, 32)

const HULL_C := Color("7c5a40")
const PLANK_D := Color("5a4230")
const DECK_C := Color("a98a62")
const GOLD_W := Color("b48a4a")
const SPAR := Color("8a5636")
const CLOTH := Color("ddcda6")
const IRON_S := Color("5c6262")
const BRASS_S := Color("b58a45")
const MAST_X := 0.6

## Where the ribs of the hull stand: x, then half width and height of the rail, the gold line, the iron band, the turn of the hull and
## the keel; the bow leans forward, so each point there has an x of its own.
const RIBS := [
	[[-6.0, 2.1, 2.8], [-6.0, 2.05, 1.0], [-5.9, 1.5, -0.5], [-5.8, 0.9, -1.4], [-5.7, 0.14, -2.3]],
	[[-2.3, 2.4, 2.7], [-2.3, 2.45, 0.6], [-2.3, 2.2, -0.95], [-2.3, 1.5, -2.1], [-2.3, 0.16, -2.9]],
	[[-1.4, 2.45, 1.35], [-1.4, 2.5, 0.55], [-1.4, 2.25, -1.0], [-1.4, 1.55, -2.15], [-1.4, 0.16, -2.95]],
	[[2.8, 2.25, 1.5], [2.8, 2.25, 0.75], [2.8, 2.0, -0.7], [2.8, 1.3, -1.9], [2.7, 0.15, -2.75]],
	[[3.7, 1.95, 2.45], [3.7, 1.95, 1.05], [3.6, 1.65, -0.5], [3.5, 1.0, -1.65], [3.3, 0.14, -2.55]],
	[[6.2, 0.22, 3.05], [5.9, 0.18, 1.7], [5.4, 0.14, 0.2], [5.0, 0.12, -1.0], [4.6, 0.1, -2.1]]]


func layout() -> void:
	begin_keeps()
	sheet_ = "ship"
	turning = FLIES
	_hull()
	_stern()
	_masts()
	_sails()
	for s: float in [-1.0, 1.0]:
		turning = RIGHT_WINGS if s > 0.0 else LEFT_WINGS
		_wing(Vector3(3.9, 1.0, 1.85 * s), s, 1.24, [[-3.0, 0.25], [-2.1, 1.9], [-1.0, 3.4], [0.6, 4.7], [2.6, 5.0]], 0)
		_wing(Vector3(-3.3, 0.1, 2.3 * s), s, 1.0, [[-2.5, 0.3], [-2.6, 1.7], [-1.7, 3.1]], 1)
		turning = FLIES
	_screws()
	if lod == 0:
		_deck_things()


func w_(cell: Rect2, p: Array, out: Vector3, solid := true, both := false, col := Color.WHITE) -> void:
	pic(cell, p, out, both, "shipsolid" if solid else "ship", col)


## A flat or bent piece cut along its outline out of the picture: corners in space, and the same corners in the picture.
func cut_out(cell: Array, p: Array, at: Array, out: Vector3, col := Color.WHITE, far := CLOTH) -> void:
	if lod == 2:
		poly("", "plain", p, out, far)
		return
	poly("", "shipsolid", p, out, col, at.map(func(v: Vector2) -> Vector2: return _spot_of(cell, v)))


func _spot_of(cell: Array, v: Vector2) -> Vector2:
	var c: Rect2 = cell[0]
	var s: Rect2 = cell[1]
	return (c.position + (v - s.position) / s.size * c.size) / 512.0


## Point of the picture in the plane of mast and keel.
func aloft(v: Vector2, z := 0.0) -> Vector3:
	return Vector3(MAST_X + (v.x - 1040.0) * 0.0125, 2.6 + (1350.0 - v.y) * 0.0095, z)


func rib(i: int, k: int, s: float) -> Vector3:
	var v: Array = RIBS[i][k]
	return Vector3(v[0], v[2], v[1] * s)


func _hull() -> void:
	var use := [0, 1, 2, 3, 4, 5] if lod < 2 else [0, 1, 2, 5]
	var rows := [0, 1, 2, 3, 4] if lod == 0 else [0, 1, 2, 4]
	for s: float in [-1.0, 1.0]:
		for n in use.size() - 1:
			var i: int = use[n]
			var j: int = use[n + 1]
			for m in rows.size() - 1:
				var a: int = rows[m]
				var b_: int = rows[m + 1]
				var p := [rib(i, b_, s), rib(j, b_, s), rib(j, a, s), rib(i, a, s)]
				var out := Vector3(0.35 if j == 5 else 0.0, [0.0, -0.25, -0.6, -1.2, -1.2][a], s)
				if lod == 2:
					poly("", "plain", p, out, [PLANK_D, HULL_C, PLANK_D][mini(m, 2)])
					continue
				var c := HULL_PIPES if a == 0 else HULL_BAND if a == 1 else HULL_LOW
				if a == 0 and i > 0:
					c = Rect2(HULL_LOW.position, Vector2(112, 20))
				elif a == 1:      # each stretch of the hull its own piece of the band
					var r: Vector2 = [Vector2(0, 0.66), Vector2(0.2, 0.36), Vector2(0, 1), Vector2(0.52, 0.72), Vector2(0.52, 0.86)][i]
					c = part_of(HULL_BAND, r.x, r.y)
				elif a >= 2:
					var y := 0.0 if a == 2 else 0.5
					c = Rect2(HULL_LOW.position + Vector2(0, HULL_LOW.size.y * y), HULL_LOW.size * Vector2(1.0, 0.5 if rows.size() == 5 else 1.0))
				w_(c, p, out)
			# Gold rail and the planks behind it
			var e := rib(i, 0, s)
			var g := rib(j, 0, s)
			var u := Vector3(0, 0.14, 0)
			var o := Vector3(0, 0, 0.14 * s)
			var w := Vector3(0, 0, -0.18 * s)
			if lod < 2:
				poly("", "plain", [e + u + o, g + u + o, g + u + w, e + u + w], Vector3.UP, GOLD_W.lightened(0.12))
			if lod == 0:
				poly("", "plain", [e + o - u, g + o - u, g + o + u, e + o + u], Vector3(0, 0, s), GOLD_W)
			if lod < 2 and i in [1, 2, 3]:
				var d := Vector3(0, -1.35 if i < 3 else -1.6, 0)
				poly("", "plain", [e + w + d, g + w + d, g + w + u, e + w + u], Vector3(0, 0, -s), PLANK_D.lightened(0.12))
	# Keel, stem and the carved beak
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(-5.7, -2.2, 0.12 * s), Vector3(-5.6, -3.4, 0.12 * s), Vector3(3.6, -3.1, 0.1 * s), Vector3(4.7, -2.0, 0.1 * s)], Vector3(0, -0.1, s), PLANK_D)
		if lod < 2:
			var at := [Vector2(1478, 1240), Vector2(1545, 1205), Vector2(1572, 1162), Vector2(1590, 1180), Vector2(1585, 1225), Vector2(1555, 1285), Vector2(1505, 1345), Vector2(1480, 1410)]
			cut_out(BEAK, [Vector3(5.9, 2.5, 0.1 * s), Vector3(6.9, 2.9, 0.1 * s), Vector3(7.35, 3.6, 0.1 * s), Vector3(7.7, 3.4, 0.1 * s), Vector3(7.6, 2.7, 0.1 * s), Vector3(7.1, 1.7, 0.1 * s), Vector3(6.2, 0.5, 0.1 * s), Vector3(5.2, -0.7, 0.1 * s)], at, Vector3(0, 0, s))
	poly("", "plain", [Vector3(-5.6, -3.4, 0.12), Vector3(3.6, -3.1, 0.1), Vector3(3.6, -3.1, -0.1), Vector3(-5.6, -3.4, -0.12)], Vector3.DOWN, PLANK_D.darkened(0.2))
	# Decks
	deck_([[-6.0, 2.0], [-2.0, 2.25]], 2.2)
	deck_([[-2.0, 2.3], [2.9, 2.1]], 0.1)
	deck_([[2.9, 2.05], [3.7, 1.8], [5.9, 0.2]], 1.55)
	for v: Array in [[-2.0, 2.3, 2.2, 1.0], [2.9, 2.05, 1.55, -1.0]]:      # walls between them
		var out := Vector3(v[3], 0, 0)
		var p := [Vector3(v[0], 0.1, v[1]), Vector3(v[0], 0.1, -v[1]), Vector3(v[0], v[2], -v[1]), Vector3(v[0], v[2], v[1])]
		if lod == 2:
			poly("", "plain", p, out, HULL_C)
		else:
			w_(Rect2(HULL_LOW.position, Vector2(112, 26)), p, out)


func deck_(line: Array, y: float) -> void:
	var p := line.map(func(v: Array) -> Vector3: return Vector3(v[0], y, v[1]))
	for i in range(line.size() - 1, -1, -1):
		p.append(Vector3(line[i][0], y, -line[i][1]))
	if lod == 2:
		poly("", "plain", p, Vector3.UP, DECK_C)
		return
	for i in line.size() - 1:      # planks run along the ship; each stretch gets its share of the picture
		var a: Array = line[i]
		var b_: Array = line[i + 1]
		var n := maxi(1, roundi((b_[0] - a[0]) / 2.6)) if lod == 0 else 1
		for k in n:
			var q := func(t: float, s: float) -> Vector3: return Vector3(lerpf(a[0], b_[0], t), y, lerpf(a[1], b_[1], t) * s)
			w_(DECK_, [q.call(float(k) / n, 1.0), q.call(float(k + 1) / n, 1.0), q.call(float(k + 1) / n, -1.0), q.call(float(k) / n, -1.0)], Vector3.UP)


func _stern() -> void:
	var x := -6.35
	var h := 2.45
	var y0 := -0.35
	var y1 := 4.5
	var line := [Vector2(1, 90), Vector2(111, 90), Vector2(111, 34), Vector2(98, 24), Vector2(80, 10), Vector2(56, 1), Vector2(32, 10), Vector2(14, 24), Vector2(1, 34)]
	var at := func(v: Vector2) -> Vector3: return Vector3(x, y1 - v.y / 91.0 * (y1 - y0), -h + v.x / 112.0 * 2.0 * h)
	var p := line.map(at)
	if lod == 2:
		poly("", "plain", p, Vector3(-1, 0, 0), Color("9a6a40"))
	else:
		shaped(STERN_, "shipsolid", p, line, Vector3(-1, 0, 0))
		var back := p.slice(2).map(func(v: Vector3) -> Vector3: return v + Vector3(0.3, 0, 0))      # its back above the deck, and its gold edge
		poly("", "plain", back, Vector3(1, 0, 0), PLANK_D)
		for i in range(2, 8) if lod == 0 else [2, 5, 7]:
			poly("", "plain", [p[i], p[i + 1], p[i + 1] + Vector3(0.3, 0, 0), p[i] + Vector3(0.3, 0, 0)], Vector3(0, 1, (p[i].z + p[i + 1].z) * 0.3), GOLD_W)
	poly("", "plain", [Vector3(x, y0, h), Vector3(x, y0, -h), Vector3(-5.8, -1.4, -0.9), Vector3(-5.8, -1.4, 0.9)], Vector3(-0.6, -1, 0), PLANK_D)
	poly("", "plain", [Vector3(-5.8, -1.4, 0.9), Vector3(-5.8, -1.4, -0.9), Vector3(-5.7, -2.3, -0.12), Vector3(-5.7, -2.3, 0.12)], Vector3(-1, 0, 0), PLANK_D)
	# Lit room on each side
	for s: float in [-1.0, 1.0]:
		var z := h * s
		var a := x
		var e := -3.9
		var q := [Vector3(a, y0, z), Vector3(e, y0 + 0.1, z * 1.03), Vector3(e, 2.45, z * 1.03), Vector3(a, 2.45, z)]
		if lod == 2:
			poly("", "plain", q, Vector3(0, 0, s), Color("8f653f"))
			continue
		w_(GALLERY_, q, Vector3(0, 0, s))
		poly("", "plain", [q[1], q[2], Vector3(e, 2.45, 2.2 * s), Vector3(e, y0 + 0.1, 1.9 * s)], Vector3(1, 0, 0), PLANK_D)
		poly("", "plain", [q[3], q[2], Vector3(e, 2.95, 2.2 * s), Vector3(a, 2.95, 2.15 * s)], Vector3(0, 1, s), GOLD_W)
		poly("", "plain", [q[0], q[1], Vector3(e, y0 - 0.4, 1.9 * s), Vector3(a, y0, 1.4 * s)], Vector3(0, -1, 0), PLANK_D)
		var r := [Vector3(-6.0, 2.85, 2.2 * s), Vector3(-2.1, 2.75, 2.4 * s)]      # railing of the high deck
		w_(RAIL_B, [r[0], r[1], r[1] + Vector3(0, 0.8, 0), r[0] + Vector3(0, 0.85, 0)], Vector3(0, 0, s), true, true)
		if lod == 0:
			poly("", "plain", [r[0] + Vector3(0, 0.85, 0.1), r[1] + Vector3(0, 0.8, 0.1), r[1] + Vector3(0, 0.8, -0.1), r[0] + Vector3(0, 0.85, -0.1)], Vector3.UP, GOLD_W.lightened(0.12))
			pole(Vector3(x + 0.15, 3.0, 2.25 * s), Vector3(x + 0.15, 3.75, 2.25 * s), 0.1, 0.07, 4, IRON_S)
			pole(Vector3(x + 0.15, 3.75, 2.25 * s), Vector3(x + 0.15, 4.35, 2.25 * s), 0.17, 0.24, 4, TowerParts.FIRE)
			pole(Vector3(x + 0.15, 4.35, 2.25 * s), Vector3(x + 0.15, 4.75, 2.25 * s), 0.32, 0.03, 4, IRON_S)
	# Rudder
	var line2 := [Vector2(487, 1583), Vector2(520, 1577), Vector2(531, 1690), Vector2(568, 1864), Vector2(503, 1878), Vector2(493, 1710)]
	for s: float in [-1.0, 1.0] if lod < 2 else []:
		cut_out(RUDDER, line2.map(func(v: Vector2) -> Vector3: return Vector3(-5.5 - (570.0 - v.x) * 0.012, -0.55 - (v.y - 1577.0) * 0.0097, 0.1 * s)), line2, Vector3(0, 0, s))
	# Flag on its staff
	var foot := Vector3(-6.2, 4.3, 0)
	var tip := Vector3(-6.75, 7.7, 0)
	pole(foot, tip, 0.09, 0.07, 4 if lod == 0 else 3, SPAR)
	var m := foot.lerp(tip, 0.38)
	if lod == 2:
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [m, tip, tip + Vector3(-2.3, -0.5, 0.2), m + Vector3(-2.3, 0, 0.2)], Vector3(0, 0, s), Color("34332f"))
	else:
		w_(SKULL_FLAG, [m + Vector3(-2.5, -0.35, 0.3), m + Vector3(0, -0.35, 0), tip, tip + Vector3(-2.5, 0, 0.3)], Vector3(0, 0, 1), false, true)


func _masts() -> void:
	var n: int = [6, 4, 3][lod]
	var y := func(py: float) -> float: return aloft(Vector2(0, py)).y
	var x := MAST_X
	pole(Vector3(x, 0.1, 0), Vector3(x, y.call(430), 0), 0.3, 0.2, n, SPAR)
	pole(Vector3(x, y.call(430), 0), Vector3(x, y.call(115), 0), 0.15, 0.06, maxi(3, n - 2), SPAR)
	pole(aloft(Vector2(1000, 1200), 0.1), aloft(Vector2(490, 1138), 0.1), 0.13, 0.1, 4 if lod == 0 else 3, SPAR)      # boom and gaff
	pole(aloft(Vector2(1010, 612), 0.1), aloft(Vector2(648, 358), 0.1), 0.12, 0.08, 4 if lod == 0 else 3, SPAR)
	pole(Vector3(4.7, 2.55, 0), aloft(Vector2(1850, 920)), 0.24, 0.1, maxi(3, n - 1), SPAR)
	if lod == 2:
		return
	pole(Vector3(x, y.call(530), 0), Vector3(x, y.call(512), 0), 0.75, 0.9, 8 if lod == 0 else 5, HULL_C, true)      # crow's nest
	poly("", "plain", range(6).map(func(i: int) -> Vector3: return Vector3(x + cos(TAU * i / 6.0) * 0.75, y.call(530), sin(TAU * i / 6.0) * 0.75)), Vector3.DOWN, PLANK_D)
	for s: float in [-1.0, 1.0]:      # rope ladders
		var top := Vector3(x + 0.1, y.call(540), 0.45 * s)
		w_(SHROUDS, [Vector3(x - 0.1, 1.0, 2.6 * s), Vector3(x + 1.9, 1.0, 2.55 * s), top + Vector3(0.45, 0, 0), top - Vector3(0.2, 0, 0)], Vector3(0, 0.2, s), false, true)
		block("plain", x - 0.4, x + 2.1, 0.75, 0.95, minf(2.2 * s, 2.8 * s), maxf(2.2 * s, 2.8 * s), GOLD_W.darkened(0.2), GOLD_W)
	if lod > 0:
		return
	for py: float in [430.0, 600.0, 1090.0, 1200.0, 1290.0]:      # iron rings
		pole(Vector3(x, y.call(py) - 0.13, 0), Vector3(x, y.call(py) + 0.13, 0), 0.36, 0.34, 6, IRON_S)
	for i in 5:
		pole(Vector3(x, y.call(512), 0) + polar(O_C, 0.75, 72.0 * i), Vector3(x, y.call(470), 0) + polar(O_C, 0.75, 72.0 * i), 0.06, 0.04, 3, BONE_W)
	for v: Array in [[Vector2(1030, 210), Vector2(1830, 945)], [Vector2(1030, 210), Vector2(1312, 541)], [Vector2(1040, 535), Vector2(1190, 640)], [Vector2(1040, 535), Vector2(1480, 1165)],
			[Vector2(1025, 215), Vector2(680, 372)], [Vector2(1030, 390), Vector2(690, 375)], [Vector2(672, 395), Vector2(530, 1130)]]:
		rope_(aloft(v[0]), aloft(v[1]))
	for s: float in [-1.0, 1.0]:
		rope_(aloft(Vector2(1040, 215)), Vector3(x - 1.3, 1.4, 2.4 * s))
		rope_(aloft(Vector2(1650, 1060)), Vector3(5.2, 2.9, 0.9 * s))


const BONE_W := Color("d9ccb0")


func rope_(a: Vector3, b_: Vector3) -> void:
	pole(a, b_, 0.035, 0.035, 3, Color("7d5a3e"))


## Bellied cloth from its outline in the picture; both sides.
func cloth_(cell: Array, line: Array, mid: Vector2, belly: float) -> void:
	var c := aloft(mid, belly)
	for s: float in [-1.0, 1.0]:
		for i in line.size():
			var a: Vector2 = line[i]
			var b_: Vector2 = line[(i + 1) % line.size()]
			cut_out(cell, [c, aloft(a), aloft(b_)], [mid, a, b_], Vector3(0, 0, s), Color.WHITE if s > 0.0 else Color(0.92, 0.91, 0.92))


func _sails() -> void:
	var main := [Vector2(683, 402), Vector2(760, 456), Vector2(890, 548), Vector2(1015, 622), Vector2(1022, 900), Vector2(1030, 1182), Vector2(800, 1150), Vector2(552, 1128), Vector2(645, 925), Vector2(694, 660)]
	var mid := [Vector2(1172, 624), Vector2(1330, 728), Vector2(1480, 868), Vector2(1645, 1044), Vector2(1510, 1024), Vector2(1408, 1048), Vector2(1372, 890), Vector2(1290, 750)]
	var outer := [Vector2(1302, 535), Vector2(1480, 645), Vector2(1660, 785), Vector2(1800, 930), Vector2(1660, 902), Vector2(1540, 908), Vector2(1508, 800), Vector2(1420, 660)]
	var inner := [Vector2(1158, 712), Vector2(1240, 832), Vector2(1330, 985), Vector2(1445, 1128), Vector2(1330, 1110), Vector2(1232, 1118), Vector2(1230, 980), Vector2(1200, 840)]
	if lod > 0:
		var thin := func(l: Array, keep: Array) -> Array: return keep.map(func(i: int) -> Vector2: return l[i])
		main = thin.call(main, [0, 3, 5, 7, 9] if lod == 1 else [0, 3, 5, 7])
		mid = thin.call(mid, [0, 3, 5, 7] if lod == 1 else [0, 3, 5])
		outer = thin.call(outer, [0, 3, 5, 7] if lod == 1 else [0, 3, 5])
		inner = thin.call(inner, [0, 3, 5, 7] if lod == 1 else [0, 3, 5])
	if lod == 2:
		for l: Array in [main, mid, outer, inner]:
			for s: float in [-1.0, 1.0]:
				poly("", "plain", l.map(func(v: Vector2) -> Vector3: return aloft(v)), Vector3(0, 0, s), CLOTH)
		return
	cloth_(MAIN_CLOTH, main, Vector2(860, 850), 0.95)
	cloth_(MIDDLE_JIB, mid, Vector2(1440, 930), 0.55)
	cloth_(OUTER_JIB, outer, Vector2(1590, 815), 0.55)
	cloth_(INNER_JIB, inner, Vector2(1280, 1000), 0.45)


## Canvas wing on ribs that spread from one hub. tips: forward and outward from the hub; first: which panel of the picture comes first.
func _wing(hub: Vector3, s: float, k: float, tips: Array, first: int) -> void:
	var at := [Vector2(1208, 1518), Vector2(1347, 1606), Vector2(1510, 1692), Vector2(1703, 1738), Vector2(1890, 1702)]
	var dip := [Vector2(1286, 1540), Vector2(1436, 1624), Vector2(1602, 1688), Vector2(1775, 1702)]
	var o := Vector2(1462, 1414)
	var tip := func(i: int) -> Vector3: return hub + Vector3(tips[i][0], -0.17 * tips[i][1], tips[i][1] * s) * k
	for i in tips.size() - 1:
		var a: Vector3 = tip.call(i)
		var b_: Vector3 = tip.call(i + 1)
		var m := (a + b_) / 2.0 + ((hub - (a + b_) / 2.0) * 0.16) + Vector3(0, 0.38 * k, 0)
		var j := i + first
		for up: float in [1.0, -1.0]:
			var col := Color.WHITE if up > 0.0 else Color(0.86, 0.85, 0.86)
			if lod == 2:
				poly("", "plain", [hub, a, b_], Vector3(0, up, 0), CLOTH)
				continue
			cut_out(WING_CLOTH, [hub, a, m], [o, at[j], dip[j]], Vector3(0, up, 0), col)
			cut_out(WING_CLOTH, [hub, m, b_], [o, dip[j], at[j + 1]], Vector3(0, up, 0), col)
	if lod == 2:
		return
	for i in tips.size():
		if lod == 0 or i == tips.size() - 1:
			var t: Vector3 = tip.call(i)
			pole(hub, hub + (t - hub) * 1.06, 0.1, 0.06, 3, SPAR)
	pole(hub - Vector3(0, 0.22, 0), hub + Vector3(0, 0.22, 0), 0.32, 0.32, 5 if lod == 0 else 4, IRON_S, true)


func _screws() -> void:
	# Behind the rudder: a brass engine with four blades
	var y := -0.95
	var n: int = [7, 5, 4][lod]
	var rows := [[-6.75, 0.35], [-6.95, 0.62], [-7.75, 0.62], [-8.05, 0.3]] if lod == 0 else [[-6.75, 0.55], [-7.9, 0.5]]
	for i in rows.size() - 1:
		for j in n:
			var q := func(r: Array, a: int) -> Vector3: return Vector3(r[0], y + sin(TAU * a / n) * r[1], cos(TAU * a / n) * r[1])
			var p := [q.call(rows[i + 1], j), q.call(rows[i], j), q.call(rows[i], j + 1), q.call(rows[i + 1], j + 1)]
			var out: Vector3 = Vector3(-0.3 if i == rows.size() - 2 else 0.0, sin(TAU * (j + 0.5) / n), cos(TAU * (j + 0.5) / n))
			if lod == 0 and i == 1:
				w_(part_of(BRASS_C, 0.45, 1.0), p, out)
			else:
				poly("", "plain", p, out, BRASS_S)
	if lod == 0:
		for s: float in [-1.0, 1.0]:      # copper pipes to the hull
			pole(Vector3(-7.2, y + 0.55, 0.2 * s), Vector3(-7.2, y + 1.15, 0.5 * s), 0.12, 0.12, 4, COPPER_R)
			pole(Vector3(-7.2, y + 1.1, 0.5 * s), Vector3(-5.9, y + 0.9, 0.8 * s), 0.12, 0.12, 4, COPPER_R)
	pole(Vector3(-6.8, y, 0), Vector3(-5.7, y, 0), 0.16, 0.16, 4 if lod == 0 else 3, IRON_S)
	turning = STERN_SCREW
	screw(Vector3(-8.2, y, 0), Vector3(0, 0, 1.5), Vector3(0, 1.5, 0), SCREW_4)
	turning = FLIES
	# Four under the hull that carry it
	for i in 4:
		var c := Vector3([-3.2, -3.2, 2.6, 2.6][i], -4.0, [-1.7, 1.7, -1.7, 1.7][i])
		var s := signf(c.z)
		if lod < 2:
			timber_i(Vector3(c.x, -1.6, 1.75 * s), Vector3(c.x, -2.9, c.z), 0.14)
			if lod == 0:
				timber_i(Vector3(c.x, -2.95, 0.1 * s), Vector3(c.x, -2.95, c.z + 0.15 * s), 0.15)
			pole(Vector3(c.x, -2.9, c.z), c, 0.11, 0.14, 4 if lod == 0 else 3, BRASS_S)
		turning = LIFT_SCREWS[i]
		screw(c, Vector3(1.35, 0, 0), Vector3(0, 0, 1.35), SCREW_6)
		turning = FLIES


func timber_i(a: Vector3, b_: Vector3, r: float) -> void:
	pole(a, b_, r, r, 4 if lod == 0 else 3, IRON_S)


func screw(c: Vector3, u: Vector3, v: Vector3, cell: Rect2) -> void:
	if lod == 2:
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [c - u, c - v * 0.2, c + u, c + v * 0.2], u.cross(v) * s, BRASS_S)
		return
	w_(cell, [c - u - v, c + u - v, c + u + v, c - u + v], u.cross(v), false, true)


func _deck_things() -> void:
	# Helm
	pole(Vector3(-3.2, 2.2, 0), Vector3(-3.2, 2.9, 0), 0.16, 0.12, 4, SPAR)
	w_(HELM, [Vector3(-3.35, 2.35, 0.75), Vector3(-3.35, 2.35, -0.75), Vector3(-3.35, 3.85, -0.75), Vector3(-3.35, 3.85, 0.75)], Vector3(-1, 0, 0), false, true)
	barrel(Vector3(-4.9, 2.2, 1.3), 0.32, 0.8)
	barrel(Vector3(-4.7, 2.2, -1.4), 0.32, 0.8)
	barrel(Vector3(1.9, 0.1, -1.4), 0.32, 0.8)
	block("plain", -1.2, -0.3, 0.1, 0.22, -0.6, 0.6, PLANK_D, Color("4a3a2c"))      # hatch
	for s: float in [-1.0, 1.0]:      # stairs to the front deck
		for k in 3:
			block("plain", 2.0 + 0.3 * k, 2.95, 0.1, 0.5 + 0.38 * k, minf(0.7 * s, 1.5 * s), maxf(0.7 * s, 1.5 * s), HULL_C, DECK_C)
		# Swivel guns on the rail
		var g := Vector3(4.6, 3.05, 1.45 * s)
		pole(g - Vector3(0, 0.45, 0), g, 0.09, 0.09, 4, IRON_S)
		pole(g + Vector3(-0.55, 0.05, -0.1 * s), g + Vector3(0.95, 0.12, 0.25 * s), 0.17, 0.12, 5, Color("3f4648"), true)
	pole(Vector3(4.0, 1.55, 0), Vector3(4.0, 2.2, 0), 0.34, 0.2, 6, SPAR)      # capstan
	pole(Vector3(4.0, 2.2, 0), Vector3(4.0, 2.42, 0), 0.34, 0.34, 6, SPAR.lightened(0.1), true)
