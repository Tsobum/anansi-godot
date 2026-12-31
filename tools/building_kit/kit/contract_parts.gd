class_name ContractParts
extends StarParts
## The assassins' houses: a dome of scales with stone ribs, barrel roofs, half timber, a bell tower over red roofs.
## No ground of its own (`free`). Pictures: source/continental.png (layer 51), put in the sheet by tools/make_contract_layers.py.

const SCALE_GORE := Rect2(0, 0, 64, 128)
const BARREL_T := Rect2(64, 0, 96, 128)
const RED_TILES_C := Rect2(160, 0, 80, 96)
const WINE_ROOF := Rect2(240, 0, 96, 96)
const OCT_PANEL := Rect2(368, 0, 80, 104)
const LANCET_G := Rect2(448, 0, 40, 80)
const DAGGER_FLAG := Rect2(488, 0, 24, 56)
const TIMBER_END := Rect2(0, 128, 112, 160)
const TIMBER_SIDE := Rect2(112, 128, 96, 64)
const ROUND_GATE := Rect2(208, 128, 96, 104)
const SHUTTERS_ := Rect2(304, 128, 64, 56)
const LUNETTE_W := Rect2(368, 104, 128, 80)
const LUNETTE_S := Rect2(368, 184, 128, 80)
const CROSS_WALL := Rect2(112, 200, 96, 88)
const BRICK_STONE := Rect2(0, 288, 128, 128)
const PIER_ST := Rect2(128, 320, 48, 64)
const PIER_BR := Rect2(176, 320, 32, 56)
const GOLD_DOOR := Rect2(208, 320, 72, 120)
const TWO_PANES := Rect2(280, 320, 48, 24)
const ONE_PANE := Rect2(280, 344, 32, 40)
const DAGGER_SHIELD := Rect2(312, 344, 32, 40)
const RUST_CLOTH := Rect2(280, 384, 64, 40)
const TEAL_SAIL := Rect2(280, 424, 64, 40)
const TRIPLE_LIGHT := Rect2(352, 264, 96, 96)
const TWIN_GATE := Rect2(352, 360, 112, 112)
const LANCET_B := Rect2(464, 264, 48, 88)
const LANCET_BAR := Rect2(464, 352, 48, 88)
const TIMBER_HEAD := Rect2(0, 416, 112, 96)
const LAMP_END := Rect2(112, 416, 96, 96)
const CLOCK_ := Rect2(208, 440, 64, 64)
const BELFRY_ := Rect2(304, 184, 48, 80)
const GREY_BRICK := Rect2(208, 232, 96, 48)
const BALUSTRADE := Rect2(208, 280, 72, 24)
const RIDGE_IRON := Rect2(112, 288, 96, 32)

const BONE := Color("c6bda9")
const BONE_L := Color("d8d0bd")
const SCALE_F := Color("8e3b38")
const BARREL_F := Color("a85a46")
const RED_F := Color("8f3a30")
const MAROON_F := Color("74353a")
const PLASTER_C := Color("d0c2a2")
const BRICK_F := Color("a5613f")
const GREY_F := Color("9c978a")
const BEAM_B := Color("76543a")


func begin_contracts() -> void:
	begin_keeps()
	sheet_ = "contract"


func ct_(cell: Rect2, p: Array, out: Vector3, solid := true, both := false) -> void:
	pic(cell, p, out, both, "contractsolid" if solid else "contract")


func on_ct(cell: Rect2, f: Dictionary, u: float, y: float, w: float, d := 0.06, h := 0.0) -> void:
	if lod < 2:
		on_wall(cell, f, u - w / 2, u + w / 2, y, y + (h if h > 0.0 else w * cell.size.y / cell.size.x), d, "contract")


## A wall of pictures next to each other, each about `unit` wide.
func clad_k(f: Dictionary, y0: float, y1: float, cell: Rect2, unit: float, far: Color, u0 := 0.0, u1 := NAN) -> void:
	var e: float = f.len if is_nan(u1) else u1
	if y0 <= 0.0:
		poly("", "plain", [P(f, u0, ROOT, 0), P(f, e, ROOT, 0), P(f, e, 0, 0), P(f, u0, 0, 0)], f.n, far)
	var n := maxi(1, roundi((e - u0) / unit)) if lod == 0 else maxi(1, roundi((e - u0) / unit / 1.6))
	if lod == 2:
		poly("", "plain", [P(f, u0, y0, 0), P(f, e, y0, 0), P(f, e, y1, 0), P(f, u0, y1, 0)], f.n, far)
		return
	for i in n:
		var a := lerpf(u0, e, float(i) / n)
		var b_ := lerpf(u0, e, float(i + 1) / n)
		ct_(cell, [P(f, a, y0, 0), P(f, b_, y0, 0), P(f, b_, y1, 0), P(f, a, y1, 0)], f.n)


## Eight painted walls under small gables, and over them the dome with its ribs. a: from the middle to a wall. skip: gables that something hides.
func scale_dome(c: Vector2, a: float, y0: float, y1: float, h: float, ribs := true) -> void:
	var r := a / cos(PI / 8.0)
	var gable_h := 1.15
	for i in 8:
		var m := 45.0 * i
		var z := m + 22.5
		var q := m - 22.5
		var out := polar(O_C, 1.0, m)
		var t := polar(c, a, m, y1 + gable_h)
		var p := [polar(c, r, z, y0), polar(c, r, q, y0), polar(c, r, q, y1), t, polar(c, r, z, y1)]
		if lod == 2:
			poly("", "plain", [p[0], p[1], p[2], p[4]], out, PLASTER_C)
		else:
			shaped(OCT_PANEL, "contractsolid", p, [Vector2(1, 103), Vector2(79, 103), Vector2(79, 17), Vector2(40, 2), Vector2(1, 17)], out)
			for s: Array in [[p[4], t], [t, p[2]]]:      # little roof over each wall
				var o := out * 0.35
				var b_ := -out * 1.0
				var u := Vector3(0, 0.12, 0)
				poly("", "plain", [s[0] + o + u, s[1] + o + u, s[1] + b_ + u, s[0] + b_ + u], (s[0] + s[1]) / 2.0 - t + Vector3.UP * 0.8, SCALE_F.lightened(0.05))
				if lod == 0:
					timber(s[0] + o, s[1] + o, 0.3)
			if lod == 0:
				timber(polar(c, r + 0.03, z, y0), polar(c, r + 0.03, z, y1), 0.3)
	var steps: int = [5, 3, 2][lod]
	var rows := []
	var top := deg_to_rad(80.0)
	for k in steps + 1:
		var e := top * k / steps
		rows.append(Vector2(r * 1.02 * cos(e), y1 - 0.1 + h * sin(e) / sin(top)))
	for i in 8:
		var z := 45.0 * i + 22.5
		var q := z - 45.0
		var out := polar(O_C, 1.0, 45.0 * i)
		for k in steps:
			var g := Rect2(SCALE_GORE.position + Vector2(0, SCALE_GORE.size.y * (1.0 - float(k + 1) / steps)), Vector2(SCALE_GORE.size.x, SCALE_GORE.size.y / steps))
			var p := [polar(c, rows[k].x, z, rows[k].y), polar(c, rows[k].x, q, rows[k].y), polar(c, rows[k + 1].x, q, rows[k + 1].y), polar(c, rows[k + 1].x, z, rows[k + 1].y)]
			var n: Vector3 = out * (rows[k + 1].y - rows[k].y) + Vector3.UP * (rows[k].x - rows[k + 1].x)
			if lod == 2:
				poly("", "plain", p, n, SCALE_F)
			else:
				ct_(g, p, n)
		if ribs and lod < 2:
			rib_(c, z, rows, 0.2)
	var t := Vector3(c.x, y1 - 0.1 + h, c.y)
	var m: int = [8, 5, 4][lod]
	pole(t - Vector3(0, 0.35, 0), t + Vector3(0, 0.35, 0), 0.95, 0.6, m, BONE)
	if lod == 0:
		pole(t + Vector3(0, 0.35, 0), t + Vector3(0, 0.85, 0), 0.45, 0.7, m, BONE_L)
		pole(t + Vector3(0, 0.85, 0), t + Vector3(0, 1.4, 0), 0.7, 0.2, m, BONE_L)
		bud(t + Vector3(0, 1.6, 0), 0.24, BONE_L)
	else:
		pole(t + Vector3(0, 0.35, 0), t + Vector3(0, 1.7, 0), 0.6, 0.0, m, BONE_L)


## Stone rib down a dome in the direction `deg`, with a curl at its foot. rows: (radius, height), foot first.
func rib_(c: Vector2, deg: float, rows: Array, w: float) -> void:
	var s := polar(O_C, w, deg + 90.0)
	var d := polar(O_C, 1.0, deg)
	for k in rows.size() - 1:
		var u := Vector3(0, 0.1, 0) + d * 0.2
		var a := polar(c, rows[k].x, deg, rows[k].y)
		var b_ := polar(c, rows[k + 1].x, deg, rows[k + 1].y)
		if lod == 1:
			poly("", "plain", [a - s + u, a + s + u, b_ + s + u, b_ - s + u], d + Vector3.UP * 0.5, BONE_L)
			continue
		for e: float in [-1.0, 1.0]:      # two faces that meet in a ridge
			poly("", "plain", [a + u * 1.3, b_ + u * 1.3, b_ + s * e * 1.25 - u * 0.2, a + s * e * 1.25 - u * 0.2], d + Vector3.UP * 0.5 + s * e * 4.0, BONE_L.darkened(0.03 if e > 0.0 else 0.12))
	if lod == 0:
		var f := polar(c, rows[0].x, deg, rows[0].y)
		poly("", "plain", [f - s + d * 0.2, f + s + d * 0.2, f + s + d * 0.75 - Vector3(0, 0.42, 0), f - s + d * 0.75 - Vector3(0, 0.42, 0)], d * 0.4 + Vector3.UP, BONE_L)
		var g := f + d * 0.78 - Vector3(0, 0.2, 0)
		pole(g - s * 1.25, g + s * 1.25, 0.3, 0.3, 5, BONE, true)
		poly("", "plain", range(5).map(func(i: int) -> Vector3: return g - s * 1.25 + d * cos(TAU * i / 5.0) * 0.3 + Vector3(0, sin(TAU * i / 5.0) * 0.3, 0)), -s, BONE_L)


## Barrel roof along z, with an edge at its foot.
func barrel_roof(line: Array, z0: float, z1: float, unit: float) -> void:
	var l := line if lod == 0 else [line[0], line[2], line[3], line[-1]] if lod == 1 else [line[0], line[2], line[-1]]
	for s: float in [-1.0, 1.0]:
		var y := 0.0
		for k in l.size() - 1:
			var a: Vector2 = l[k]
			var b_: Vector2 = l[k + 1]
			var p := [Vector3(a.x * s, a.y, z1), Vector3(a.x * s, a.y, z0), Vector3(b_.x * s, b_.y, z0), Vector3(b_.x * s, b_.y, z1)]
			var out := Vector3((b_.y - a.y) * s, a.x - b_.x, 0)
			if lod == 2:
				poly("", "plain", p, out, BARREL_F)
				continue
			var n := maxi(1, roundi((z1 - z0) / unit))
			var h := a.distance_to(b_) / unit * BARREL_T.size.x
			y = y if y + h < BARREL_T.size.y else 0.0
			var c := Rect2(BARREL_T.position + Vector2(0, maxf(0.0, BARREL_T.size.y - y - h)), Vector2(BARREL_T.size.x, minf(h, BARREL_T.size.y)))
			y += h
			for i in n:
				var e := float(i) / n
				var g := float(i + 1) / n
				var q := [p[0].lerp(p[1], e), p[0].lerp(p[1], g), p[3].lerp(p[2], g), p[3].lerp(p[2], e)]
				ct_(c, q if i % 2 == 0 else [q[1], q[0], q[3], q[2]], out)
			if k == 0:
				var d := Vector3(0, -0.24, 0)
				poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], Vector3(s, 0, 0), BARREL_F.darkened(0.25))
				poly("", "plain", [p[0] + d, p[1] + d, p[1] + Vector3(-0.6 * s, -0.24, 0), p[0] + Vector3(-0.6 * s, -0.24, 0)], Vector3.DOWN, BEAM_B.darkened(0.4))


## Curved stone edge before a barrel roof at z; line: half of its outline, foot first. front: 1 or -1.
func stone_bow(line: Array, z: float, front: float, w := 0.5, key := true) -> void:
	if lod == 2:
		return
	var l := line if lod == 0 else [line[0], line[line.size() / 2], line[-1]]
	for s: float in [-1.0, 1.0]:
		for k in l.size() - 1:
			var a := Vector3(l[k].x * s, l[k].y, z)
			var b_ := Vector3(l[k + 1].x * s, l[k + 1].y, z)
			var na := Vector3(l[k].x * s, maxf(0.0, l[k].y - l[0].y) * 0.8, 0).normalized()
			var nb := Vector3(l[k + 1].x * s, (l[k + 1].y - l[0].y) * 0.8, 0).normalized()
			var o := Vector3(0, 0, 0.5 * front)
			var p := [a + na * 0.2 + o, b_ + nb * 0.2 + o, b_ - nb * w + o, a - na * w + o]
			poly("", "plain", p, o, BONE_L)
			poly("", "plain", [p[0], p[1], p[1] - o * 1.7, p[0] - o * 1.7], na + nb, BONE_L.lightened(0.12))
	if key:
		var t: float = line[-1].y
		var zf := z + 0.75 * front
		block("plain", -0.5, 0.5, t - 0.85, t + 0.45, minf(zf, z - 0.4 * front), maxf(zf, z - 0.4 * front), BONE, BONE_L)


## Corner pier in four parts: a sloping foot, cut stone, bricks between wooden brackets, a stone head with a point.
func corner_pier(x: float, z: float, y: float, r := 0.95, cap := 0) -> void:
	var at := Vector2(x, z)
	if lod == 2:
		block("plain", x - r, x + r, ROOT, y, z - r, z + r, GREY_F, BONE)
		return
	slope_foot(at, r * 1.28, 0.0, r, 1.7, GREY_F)
	var f := room(x - r, x + r, z - r, z + r)
	var b_ := room(x - r + 0.06, x + r - 0.06, z - r + 0.06, z + r - 0.06)
	var m := y - 2.9
	for i in 4:
		if lod == 0 and i % 2 == 0:
			for u: float in [0.06, f[i].len - 0.06]:
				timber(P(f[i], u, m - 0.2, 0.0), P(f[i], u, y - 1.3, 0.1), 0.26)
		ct_(PIER_ST, [P(f[i], 0, 1.6, 0), P(f[i], f[i].len, 1.6, 0), P(f[i], f[i].len, m, 0), P(f[i], 0, m, 0)], f[i].n)
		ct_(PIER_BR, [P(b_[i], 0, m, 0), P(b_[i], b_[i].len, m, 0), P(b_[i], b_[i].len, y - 1.2, 0), P(b_[i], 0, y - 1.2, 0)], b_[i].n)
	slab(Vector3(x, y - 1.15, z), r + 0.05, 0.8, BONE)
	if lod == 0:
		slab(Vector3(x, y - 0.36, z), r + 0.22, 0.36, BONE_L.darkened(0.05))
	if cap == 1:
		if lod == 0:
			slab(Vector3(x, y, z), 0.34, 0.45, BONE)
		pole(Vector3(x, y + (0.45 if lod == 0 else 0.0), z), Vector3(x, y + 1.6, z), 0.4, 0.1, 4, BONE_L)
		if lod == 0:
			bud(Vector3(x, y + 1.7, z), 0.14, BONE_L)
	elif cap == 2:      # small green roof between four points
		slab(Vector3(x, y, z), r * 0.8, 0.9, BONE)
		pole(Vector3(x, y + 0.9, z), Vector3(x, y + 1.6, z), r * 1.05, r * 0.4, 4, Color("5f7f55"), true)
		for i in 4 if lod == 0 else 0:
			var p := Vector3(x + r * 0.82 * [-1, 1, 1, -1][i], y, z + r * 0.82 * [1, 1, -1, -1][i])
			pole(p, p + Vector3(0, 1.1, 0), 0.17, 0.17, 4, BONE_L)
			pole(p + Vector3(0, 1.1, 0), p + Vector3(0, 2.0, 0), 0.24, 0.0, 4, BONE_L)


## Square foot that grows narrower.
func slope_foot(c: Vector2, r0: float, y0: float, r1: float, y1: float, col: Color) -> void:
	var q := func(k: int, r: float, y: float) -> Vector3: return Vector3(c.x + r * [-1, 1, 1, -1][k % 4], y, c.y + r * [1, 1, -1, -1][k % 4])
	for k in 4:
		var out := Vector3([0, 1, 0, -1][k], 0.15, [1, 0, -1, 0][k])
		if lod == 0:
			poly("", "plain", [q.call(k, r0, ROOT), q.call(k + 1, r0, ROOT), q.call(k + 1, r0, y0), q.call(k, r0, y0)], out, col.darkened(0.08))
		poly("", "plain", [q.call(k, r0, y0 if lod == 0 else ROOT), q.call(k + 1, r0, y0 if lod == 0 else ROOT), q.call(k + 1, r1, y1), q.call(k, r1, y1)], out, col)


## Dormer with a flat sloping roof; it faces local +z, its foot is at y.
func shed_dormer(w: float, y: float, back: float, tiles: Rect2, far: Color) -> void:
	if lod == 2:
		return
	var h := 0.95
	var f := frame(Vector2(-w / 2, 0), Vector2(w / 2, 0), Vector2(0, -1))
	ct_(TWO_PANES, [P(f, 0, y, 0), P(f, w, y, 0), P(f, w, y + h, 0), P(f, 0, y + h, 0)], f.n)
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(w / 2 * s, y, 0), Vector3(w / 2 * s, y + h, 0), Vector3(w / 2 * s, y + h + 0.6, -back), Vector3(w / 2 * s, y, -back)], Vector3(s, 0, 0), PLASTER_C.darkened(0.08))
	var o := w / 2 + 0.3
	var p := [Vector3(-o, y + h - 0.12, 0.45), Vector3(o, y + h - 0.12, 0.45), Vector3(o, y + h + 0.75, -back), Vector3(-o, y + h + 0.75, -back)]
	ct_(Rect2(tiles.position, tiles.size * Vector2(0.7, 0.45)), p, Vector3(0, back, 0.8))
	if lod == 0:
		var d := Vector3(0, -0.2, 0)
		poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], Vector3(0, 0, 1), far.darkened(0.15))
		poly("", "plain", [p[0] + d, p[1] + d, p[1] + Vector3(0, -0.1, -0.5), p[0] + Vector3(0, -0.1, -0.5)], Vector3.DOWN, BEAM_B.darkened(0.4))


## Iron points along a ridge, seen from both sides.
func cresting(a: Vector3, b_: Vector3, h := 0.75) -> void:
	if lod == 2:
		return
	var n := maxi(1, roundi(a.distance_to(b_) / (h * 3.0)))
	for i in n:
		var p := a.lerp(b_, float(i) / n)
		var q := a.lerp(b_, float(i + 1) / n)
		ct_(RIDGE_IRON, [p, q, q + Vector3(0, h, 0), p + Vector3(0, h, 0)], (b_ - a).cross(Vector3.UP), false, true)


## Stone point on a small foot.
func stone_point(at: Vector3, r: float, h: float) -> void:
	if lod == 2:
		return
	if lod == 0:
		slab(at - Vector3(0, 0.3, 0), r, 0.3 + h * 0.22, BONE)
	pole(at + Vector3(0, h * 0.24 if lod == 0 else 0.0, 0), at + Vector3(0, h, 0), r, 0.0, 4, BONE_L)


## Stone rail of balusters, from both sides, with a plain back.
func stone_rail(a: Vector3, b_: Vector3, h := 1.1) -> void:
	if lod == 2:
		return
	var out := (b_ - a).cross(Vector3.UP).normalized()
	var u := Vector3(0, h, 0)
	var n := maxi(1, roundi(a.distance_to(b_) / 3.3)) if lod == 0 else 1
	for s: float in [-1.0, 1.0]:
		for i in n:
			var p := a.lerp(b_, float(i) / n) + out * 0.14 * s
			var q := a.lerp(b_, float(i + 1) / n) + out * 0.14 * s
			ct_(BALUSTRADE, [p, q, q + u, p + u] if s < 0.0 else [q, p, p + u, q + u], out * s)
	var w := out * 0.22
	poly("", "plain", [a + u + w, b_ + u + w, b_ + u - w, a + u - w], Vector3.UP, BONE_L)


## Round arches of stone on columns along a wall line, open behind. y0: where the columns stand, y1: top of the wall.
func stone_arches(f: Dictionary, u0: float, u1: float, y0: float, y1: float, n: int) -> void:
	if lod == 2:
		for i in n + 1:
			var u := lerpf(u0, u1, float(i) / n)
			poly("", "plain", [P(f, u - 0.25, y0, 0), P(f, u + 0.25, y0, 0), P(f, u + 0.25, y1, 0), P(f, u - 0.25, y1, 0)], f.n, BONE)
		poly("", "plain", [P(f, u0, y1 - 1.0, 0), P(f, u1, y1 - 1.0, 0), P(f, u1, y1, 0), P(f, u0, y1, 0)], f.n, BONE)
		return
	var w := (u1 - u0) / n
	var r := w / 2.0 - 0.24
	var s := y1 - 0.35 - r * 1.05
	var m := 5 if lod == 0 else 4
	for i in n:
		var c := u0 + w * (i + 0.5)
		for j in m:
			var a := PI * j / m
			var b_ := PI * (j + 1) / m
			var p := [Vector2(c - cos(a) * r, s + sin(a) * r * 1.05), Vector2(c - cos(b_) * r, s + sin(b_) * r * 1.05)]
			var x0 := lerpf(c - w / 2, c + w / 2, float(j) / m)
			var x1 := lerpf(c - w / 2, c + w / 2, float(j + 1) / m)
			poly("", "plain", [P(f, p[0].x, p[0].y, 0), P(f, p[1].x, p[1].y, 0), P(f, x1, y1, 0), P(f, x0, y1, 0)], f.n, BONE_L.darkened(0.04 + 0.05 * (j % 2)))
			if lod == 0:
				poly("", "plain", [P(f, p[0].x, p[0].y, 0), P(f, p[1].x, p[1].y, 0), P(f, p[1].x, p[1].y, -0.5), P(f, p[0].x, p[0].y, -0.5)], P(f, c, s, 0) - P(f, (p[0].x + p[1].x) / 2, (p[0].y + p[1].y) / 2, 0), BONE.darkened(0.2))
	for i in range(0, n + 1):
		var at := P(f, u0 + w * i, y0, -0.24)
		pole(at, at + Vector3(0, s - y0, 0), 0.25, 0.21, 6 if lod == 0 else 4, BONE_L)
		if lod == 0:
			slab(at, 0.36, 0.3, BONE)
			slab(at + Vector3(0, s - y0 - 0.35, 0), 0.34, 0.37, BONE_L)


## Cloth that slopes down from a wall.
func cloth_k(cell: Rect2, f: Dictionary, u0: float, u1: float, y: float, out: float, drop: float) -> void:
	if lod == 2:
		return
	var p := [P(f, u0, y - drop, out), P(f, u1, y - drop, out), P(f, u1, y, 0.05), P(f, u0, y, 0.05)]
	ct_(cell, p, f.n * drop + Vector3.UP * out, true)
	var col := Color("8a4a33") if cell == RUST_CLOTH else Color("4f7676")
	var d := Vector3(0, -0.32, 0)
	poly("", "plain", [p[0] + d, p[1] + d, p[1], p[0]], f.n, col)
	if lod == 0:
		poly("", "plain", [p[0], p[1], p[2], p[3]].map(func(v: Vector3) -> Vector3: return v - Vector3(0, 0.05, 0)), Vector3.DOWN, col.darkened(0.35))
		for u: float in [u0 + 0.08, u1 - 0.08]:
			pole(P(f, u, y - drop - 1.3, 0.0), P(f, u, y - drop, out - 0.1), 0.05, 0.05, 3, IRON)


## Pointed roof of scales on a round or many-sided tower.
func scale_cone(c: Vector2, r: float, y: float, h: float, n: int, turn := 0.0) -> void:
	var rows := [Vector2(r, y), Vector2(r * 0.62, y + h * 0.32), Vector2(0.06, y + h)] if lod == 0 else [Vector2(r, y), Vector2(0.06, y + h)]
	for k in rows.size() - 1:
		for i in n:
			var a := turn + 360.0 * i / n
			var z := turn + 360.0 * (i + 1) / n
			var p := [polar(c, rows[k].x, z, rows[k].y), polar(c, rows[k].x, a, rows[k].y), polar(c, rows[k + 1].x, a, rows[k + 1].y), polar(c, rows[k + 1].x, z, rows[k + 1].y)]
			var o := polar(O_C, 1.0, (a + z) / 2.0, 0.5)
			if lod == 2:
				poly("", "plain", p, o, SCALE_F)
			else:
				ct_(Rect2(SCALE_GORE.position + Vector2(0, 40.0 if k == 0 else 0.0), Vector2(64, 28 if k == 0 and lod == 0 else 48)), p, o)
	if lod == 0:
		poly("", "plain", range(n).map(func(i: int) -> Vector3: return polar(c, r, turn + 360.0 * i / n, y)), Vector3.DOWN, BEAM_B.darkened(0.4))
		bud(Vector3(c.x, y + h, c.y), 0.16, BONE_L)
		pole(Vector3(c.x, y + h + 0.2, c.y), Vector3(c.x, y + h + 1.2, c.y), 0.08, 0.0, 3, BONE_L)


## Lantern on an iron arm on a wall.
func arm_lamp(f: Dictionary, u: float, y: float) -> void:
	if lod > 0:
		return
	timber(P(f, u, y + 0.95, 0.0), P(f, u, y + 0.95, 0.5), 0.1)
	lamp(P(f, u, y, 0.45))
