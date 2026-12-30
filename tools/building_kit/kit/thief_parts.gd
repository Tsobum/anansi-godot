class_name ThiefParts
extends JewelParts
## Thieves' houses: cracked plaster, boarded windows, roofs with holes and moss, turrets with tall spires, broken walls, street lamps.
## Drawn on a plot of 16 x 16 and made half as big (`shrink`). Pictures: tools/make_thief_layers.py.

const PEELING := Rect2(392, 256, 120, 64)
const BOARD_ARCH := Rect2(392, 322, 40, 58)
const BOARD_SQ := Rect2(434, 322, 32, 50)
const BOARD_DOOR := Rect2(468, 322, 44, 76)
const HOLE_A := Rect2(0, 374, 60, 38)
const HOLE_B := Rect2(64, 374, 52, 38)
const MOSS_CUT := Rect2(120, 372, 76, 44)
const CARVED_RAIL := Rect2(200, 372, 96, 40)
const AGED := Color(0.94, 0.90, 0.82)
const PLASTER_F := Color("cbbd9e")
const OLD_WOOD := Color("7a5c44")


func kp(cell: Rect2, f: Dictionary, u: float, w: float, y0: float, y1: float, d := 0.07) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y0, y1, d, "keep")


## Four outer walls between two heights. kind: 0 cracked plaster, 1 timber frame, 2 rough stone.
func walls_(f: Array[Dictionary], y0: float, y1: float, kind_: int) -> void:
	for w in f:
		if kind_ == 2:
			rough(w, y0, y1)
		elif lod == 2:
			poly("", "plain", [P(w, 0, y0, 0), P(w, w.len, y0, 0), P(w, w.len, y1, 0), P(w, 0, y1, 0)], w.n, PLASTER_F)
		elif kind_ == 0:
			pic(PEELING, [P(w, 0, y0, 0), P(w, w.len, y0, 0), P(w, w.len, y1, 0), P(w, 0, y1, 0)], w.n, false, "keepsolid")
		else:
			var n := maxi(1, roundi(w.len / (y1 - y0)))
			for k in n:
				pic(BARE_FRAME, [P(w, w.len * k / n, y0, 0), P(w, w.len * (k + 1) / n, y0, 0), P(w, w.len * (k + 1) / n, y1, 0), P(w, w.len * k / n, y1, 0)], w.n, false, "barrackssolid", AGED)


## Beam round the foot of a storey that stands out, with the ends of its joists.
func jetty(f: Array[Dictionary], y: float, joists := 3, out := 0.35) -> void:
	if lod > 0:
		return
	for w in f:
		timber(P(w, -0.1, y, 0.02), P(w, w.len + 0.1, y, 0.02), 0.42)
		for k in joists:
			var u: float = 0.6 + (w.len - 1.2) * k / maxf(1.0, joists - 1.0)
			pole(P(w, u, y - 0.8, -out), P(w, u, y - 0.1, 0.0), 0.15, 0.15, 3, OAK_B)


## Posts at the corners of a room.
func corners(f: Array[Dictionary], y0: float, y1: float, r := 0.26) -> void:
	if lod > 0:
		return
	for w in f:
		var p := P(w, 0, 0, 0)
		block("wood", p.x - r, p.x + r, y0, y1, p.z - r, p.z + r, Color(0.86, 0.76, 0.66), OLD_WOOD)


## Old clay roof. ends: which gables carry boards.
func old_roof(line: Array, mid: float, a0: float, a1: float, along_x: bool, col: Color, far: Color, ends: Array = [-1.0, 1.0]) -> void:
	bowed(line, mid, a0, a1, along_x, RED_CLAY, "shingles", 8.0, col, far, ends, 0.34)


## Something lying on such a roof: a hole or moss. s: which slope, k: which step of the line, a: place along the ridge, t: 0 low .. 1 high.
func on_roof(cell: Rect2, line: Array, mid: float, along_x: bool, s: float, k: int, a: float, t: float, w: float) -> void:
	if lod > 0:
		return
	var lo: Vector2 = line[k]
	var hi: Vector2 = line[k + 1]
	var up := (hi - lo).normalized()
	var out := Vector2(up.y, -up.x) * 0.07
	var m := lo.lerp(hi, t) + out
	var h := w * cell.size.y / cell.size.x / 2.0
	var at := func(b_: float, q: Vector2) -> Vector3: return Vector3(b_, q.y, mid + q.x * s) if along_x else Vector3(mid + q.x * s, q.y, b_)
	var l := -w / 2 if (s > 0) == along_x else w / 2
	var n: Vector3 = at.call(0.0, out * 10.0) - at.call(0.0, Vector2.ZERO)
	pic(cell, [at.call(a + l, m - up * h), at.call(a - l, m - up * h), at.call(a - l, m + up * h), at.call(a + l, m + up * h)], n, false, "keep")


## Iron points along a ridge.
func ridge_spikes(a: Vector3, b_: Vector3, n: int) -> void:
	if lod > 0:
		return
	for i in n:
		var p := a.lerp(b_, float(i) / maxf(1.0, n - 1.0))
		pole(p, p + Vector3(0, 1.7 if i == 0 else 0.95, 0), 0.09 if i > 0 else 0.13, 0.0, 3, IRON)
	pole(a + Vector3(0, 0.45, 0), b_ + Vector3(0, 0.45, 0), 0.04, 0.04, 3, IRON)


## Round body of a tower. mat: "" plaster with a frame, "stone".
func tower_drum(c: Vector2, r: float, y0: float, y1: float, stone: bool, k := 1.0, low := Color("b9ae98")) -> void:
	var n := [8, 6, 4][lod] as int
	for i in n:
		var a := 360.0 * i / n + 22.5
		var z := 360.0 * (i + 1) / n + 22.5
		var p := [polar(c, r, z, y0), polar(c, r, a, y0), polar(c, r * k, a, y1), polar(c, r * k, z, y1)]
		var out := polar(O_C, 1.0, (a + z) / 2)
		if lod == 2:
			poly("", "plain", p, out, low)
		elif stone:
			face("fieldstone", p, out)
		else:
			pic(part_of(PEELING, 0.3 + 0.1 * (i % 4), 0.4 + 0.1 * (i % 4)), p, out, false, "keepsolid")


## Tall spire of clay tiles that flares at its foot, with a leaden tip.
func spire(c: Vector2, r: float, y: float, h: float, col := Color.WHITE, far := Color("a85a3e")) -> void:
	var n := [8, 6, 4][lod] as int
	var row := [[r, y], [r * 0.66, y + h * 0.26], [r * 0.16, y + h * 0.86]] if lod == 0 else [[r, y], [r * 0.10, y + h * 0.9]]
	for j in row.size() - 1:
		for i in n:
			var a := 360.0 * i / n + 22.5
			var z := 360.0 * (i + 1) / n + 22.5
			var p := [polar(c, row[j][0], z, row[j][1]), polar(c, row[j][0], a, row[j][1]), polar(c, row[j + 1][0], a, row[j + 1][1]), polar(c, row[j + 1][0], z, row[j + 1][1])]
			var out := polar(O_C, 1.0, (a + z) / 2, 0.4)
			if lod == 2:
				poly("", "plain", p, out, far)
			else:
				var u := (i % 4) / 4.0
				var w := 0.25 * float(row[j + 1][0]) / float(row[j][0]) / 2.0
				var v0 := 1.0 - 0.25 * j
				var tall := clampf((row[j + 1][1] - row[j][1]) / 9.0, 0.1, 0.7)
				poly("", "shingles", p, out, col, [Vector2(u, v0), Vector2(u + 0.25, v0), Vector2(u + 0.125 + w, v0 - tall), Vector2(u + 0.125 - w, v0 - tall)])
	if lod == 0:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(c, r, 360.0 * i / n + 22.5, y)), Vector3.DOWN, OAK_B.darkened(0.3))
		pole(Vector3(c.x, y + h * 0.82, c.y), Vector3(c.x, y + h, c.y), r * 0.21, r * 0.07, 5, IRON.darkened(0.15))
	if lod < 2:
		pole(Vector3(c.x, y + h * 0.97, c.y), Vector3(c.x, y + h * 1.32, c.y), 0.11, 0.0, 3, IRON.darkened(0.15))


## What is left of a garden wall, along local x, falling away towards +x.
func ruin(l: float, h: float, n := 4) -> void:
	if lod == 2:
		return
	n = n if lod == 0 else 2
	for i in n:
		var y := h * (1.0 - 0.78 * i / (n - 1.0))
		var x := l * i / n
		for f in room(x, x + l / n, -0.35, 0.35):
			if f.n.x < 0.0 and i > 0:
				continue
			face("fieldstone", [P(f, 0, -1.0, 0), P(f, f.len, -1.0, 0), P(f, f.len, y, 0), P(f, 0, y, 0)], f.n)
		poly("", "plain", [Vector3(x, y, 0.35), Vector3(x + l / n, y, 0.35), Vector3(x + l / n, y, -0.35), Vector3(x, y, -0.35)], Vector3.UP, Color("b4afa3"))
	if lod == 0:
		for q: Array in [[l + 0.4, 0.3, 0.3], [l * 0.8, 0.8, 0.24], [l * 0.55, -0.8, 0.26]]:
			boulder(Vector3(q[0], 0, q[1]), q[2], false)


## Loose boards that lean against a wall.
func leaning(f: Dictionary, u: float, h: float) -> void:
	if lod > 0:
		return
	timber(P(f, u, -0.2, 0.9), P(f, u + 0.25, h, 0.1), 0.34)
	timber(P(f, u + 0.6, -0.2, 0.8), P(f, u + 0.5, h * 0.8, 0.1), 0.3)


func street_lamp(x: float, z: float, h: float, dir: Vector3) -> void:
	pole(Vector3(x, -2.5, z), Vector3(x, 0.9, z), 0.24, 0.17, 5 if lod == 0 else 3, IRON.darkened(0.4))
	pole(Vector3(x, 0.9, z), Vector3(x, h, z), 0.11, 0.09, 4 if lod == 0 else 3, IRON.darkened(0.4))
	if lod == 0:
		pole(Vector3(x, h, z), Vector3(x, h + 0.7, z), 0.13, 0.0, 4, IRON.darkened(0.3))
		pole(Vector3(x, h - 0.15, z) - dir * 0.35, Vector3(x, h - 0.15, z) + dir * 1.1, 0.06, 0.06, 3, IRON.darkened(0.4))
		lamp(Vector3(x, h - 1.1, z) + dir * 0.95)


## Chimney of old plaster with an iron cap on legs.
func capped_stack(x: float, z: float, y0: float, y1: float, r: float) -> void:
	for f in room(x - r, x + r, z - r, z + r):
		if lod == 2:
			poly("", "plain", [P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n, PLASTER_F)
		else:
			pic(part_of(PEELING, 0.70, 1.0), [P(f, 0, y0, 0), P(f, f.len, y0, 0), P(f, f.len, y1, 0), P(f, 0, y1, 0)], f.n, false, "keepsolid")
	block("plain", x - r - 0.15, x + r + 0.15, y1 - 0.35, y1, z - r - 0.15, z + r + 0.15, Color("b9b2a2"), Color("c8c1b0"))
	if lod < 2:
		pole(Vector3(x, y1, z), Vector3(x, y1 + 0.9, z), r * 0.62, r * 0.42, 5, Color("8a5a44"), true)
		pole(Vector3(x, y1 + 1.25, z), Vector3(x, y1 + 1.75, z), r * 0.95, 0.0, 5, Color("7a4e3c"))
	if lod == 0:
		for i in 3:
			var p := polar(Vector2(x, z), r * 0.4, 120.0 * i, 0.0)
			pole(p + Vector3(0, y1 + 0.85, 0), p + Vector3(0, y1 + 1.3, 0), 0.05, 0.05, 3, IRON)


## Steps before a door; f: its wall, h: height of the sill.
func door_steps(f: Dictionary, u: float, w: float, h: float, n := 3) -> void:
	n = n if lod == 0 else 1
	if lod == 2:
		return
	for k in n:
		var y := h * (n - k) / n
		var d := 0.55 + 0.5 * k
		poly("", "plain", [P(f, u - w / 2, y, d), P(f, u + w / 2, y, d), P(f, u + w / 2, y, 0), P(f, u - w / 2, y, 0)], Vector3.UP, Color("bdb8ab"))
		poly("", "plain", [P(f, u - w / 2, -0.8, d), P(f, u + w / 2, -0.8, d), P(f, u + w / 2, y, d), P(f, u - w / 2, y, d)], f.n, Color("9c978b"))
		for s: float in [-1.0, 1.0]:
			poly("", "plain", [P(f, u + s * w / 2, -0.8, 0), P(f, u + s * w / 2, -0.8, d), P(f, u + s * w / 2, y, d), P(f, u + s * w / 2, y, 0)], f.u * s, Color("918c81"))


## Carved railing between two points, seen from both sides.
func carved_rail(a: Vector3, b_: Vector3, h := 1.3) -> void:
	if lod == 2:
		return
	pic(CARVED_RAIL, [a, b_, b_ + Vector3(0, h, 0), a + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), true, "keep")


## Stone post with an iron spearhead.
func stone_post(x: float, z: float, y: float, h: float, r := 0.42) -> void:
	if lod == 2:
		return
	block("plain", x - r, x + r, y, y + h, z - r, z + r, Color("a39e92"), Color("c2bdb0"))
	if lod == 0:
		block("plain", x - r - 0.12, x + r + 0.12, y + h, y + h + 0.22, z - r - 0.12, z + r + 0.12, Color("b4afa2"), Color("cbc6b9"))
		pole(Vector3(x, y + h + 0.2, z), Vector3(x, y + h + 0.6, z), 0.07, 0.24, 4, IRON.darkened(0.1))
		pole(Vector3(x, y + h + 0.6, z), Vector3(x, y + h + 1.25, z), 0.24, 0.0, 4, IRON.darkened(0.1))
