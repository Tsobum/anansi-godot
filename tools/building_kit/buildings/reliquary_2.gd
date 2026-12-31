extends RelicParts
## Sacred Grounds: a cathedral with four towers before it, mosaics and a rose window, painted walls and a painted roof, and an apse with a ring of chapels.

const HALF := 6.0          # the painted walls
const XR := 5.1         # the foot of the high roof
const Z0 := -1.3
const Z1 := 6.2
const EAVE := 5.9
const RIDGE := 12.0
const C := Vector2(0, -1.25)          # middle of the apse


func layout() -> void:
	begin_relic(true)
	_nave()
	_front()
	_apse()


func _nave() -> void:
	var g := room(-HALF, HALF, Z0, Z1)
	for i: int in [1, 3]:
		var f := g[i]
		mason(f, 0.0, EAVE - 0.9, WARM_WALL)
		if lod < 2:
			on_wall(MURAL_3, f, 0.9 if i == 3 else 0.7, f.len - (0.7 if i == 3 else 0.9), 0.75, EAVE - 1.0, 0.10, "shrinesolid")
		else:
			pic(MURAL_3, [P(f, 0.8, 0.75, 0.1), P(f, f.len - 0.8, 0.75, 0.1), P(f, f.len - 0.8, 4.9, 0.1), P(f, 0.8, 4.9, 0.1)], f.n, false, "shrinesolid")
		var s := 1.0 if i == 1 else -1.0
		if lod == 0:
			box("", "plain", f, 0.4, f.len - 0.4, 0.45, 0.78, 0.0, 0.4, WARM_TRIM)
		# Slates between the painted wall and the high roof, then the gold parapet
		var a := Vector3((HALF + 0.4) * s, EAVE - 1.0, Z1 if s > 0.0 else Z0)
		var b_ := Vector3((HALF + 0.4) * s, EAVE - 1.0, Z0 if s > 0.0 else Z1)
		var c := Vector3((XR - 0.1) * s, EAVE + 0.15, b_.z)
		var d := Vector3((XR - 0.1) * s, EAVE + 0.15, a.z)
		laid(GREY_SLATES, "shrinesolid", [a, b_, c, d], Vector3(s, 1.0, 0), 5.0, Color.WHITE, SLATE_F)
		if lod == 0:
			poly("", "plain", [a, b_, b_ - Vector3(0, 0.25, 0), a - Vector3(0, 0.25, 0)], Vector3(s, 0, 0), WARM_TRIM)
		pierced_gold(FRETWORK, Vector3((XR + 0.12) * s, EAVE - 0.1, Z0), Vector3((XR + 0.12) * s, EAVE - 0.1, Z1), 1.75)
		stepped_pier(f, f.len - 0.5 if i == 1 else 0.5, 5.3, 1.0, 0.9)
		gold_pier(Vector3((XR + 0.1) * s, EAVE - 0.6, Z0 + 0.1), 0.42, 3.0, 2.2)
	holy_roof(XR, Z0, Z1, EAVE, RIDGE, PAINTED, GOLD_, GOLD_, 0.0, true)
	pierced_gold(FRETWORK, Vector3(0, RIDGE - 0.1, Z0), Vector3(0, RIDGE - 0.1, Z1), 1.8)
	mason(g[2], 0.0, EAVE - 0.9, WARM_WALL)
	var r := room(-XR, XR, Z0, Z1)[2]
	mason(r, EAVE - 1.0, EAVE, WARM_WALL)
	mason_gable(r, EAVE, RIDGE, WARM_WALL)
	if lod == 0:      # gold leaves up the edges of the gable
		for s: float in [-1.0, 1.0]:
			for k in 4:
				var t := (k + 0.7) / 4.6
				bud(Vector3(XR * s * (1.0 - t), lerpf(EAVE, RIDGE, t) + 0.35, Z0), 0.17, GOLD_L)


func _front() -> void:
	var z := Z1 + 0.9
	var w := room(-6.6, 6.6, Z1 - 0.6, z)
	# Wall of the portals, with the lit gallery over them
	mason(w[0], 0.0, 7.0, WARM_WALL)
	mason(w[2], 5.0, 7.0, WARM_WALL)
	for i: int in [1, 3]:
		mason(w[i], 0.0, 7.0, WARM_WALL)
	poly("", "plain", [Vector3(-6.6, 7.0, z), Vector3(6.6, 7.0, z), Vector3(6.6, 7.0, Z1 - 0.6), Vector3(-6.6, 7.0, Z1 - 0.6)], Vector3.UP, WARM_TRIM)
	var f := w[0]
	var m: float = f.len / 2.0
	doorway_(GREAT_PORTAL, f, m, 4.5, 6.0, 0.5)
	for s: float in [-1.0, 1.0]:
		doorway_(SIDE_PORTAL, f, m + 4.62 * s, 2.35, 5.7, 0.36, s > 0.0)
		if lod < 2:
			for k in 1 if lod == 1 else 2:
				var u := m + (3.45 + 1.17 * k) * s
				var n := m + (3.45 + (2.34 if lod == 1 else 1.17 * (k + 1))) * s
				on_wall(LIT_ARCADE, f, minf(u, n), maxf(u, n), 5.95, 6.95, 0.12, "shrinesolid")
	if lod < 2:
		for k in 2:
			on_wall(LIT_ARCADE, f, m - 2.25 + 2.25 * k, m + 2.25 * k, 6.05, 7.1, 0.14, "shrinesolid")
	# The rose window and the great gable
	var c := room(-2.35, 2.35, Z1 - 0.5, z - 0.1)
	for i: int in [1, 3]:
		mason(c[i], 7.0, 11.9, WARM_WALL)
	mason(c[2], 7.0, 11.9, WARM_WALL)
	on_wall(ROSE_PANEL, c[0], 0.0, 4.7, 7.0, 11.9, 0.0, "shrinesolid")
	crowned(GREAT_GABLE, 0.0, 2.5, 11.9, 4.1, Z1 - 0.5, z, [Vector2(1, 110), Vector2(127, 110), Vector2(127, 96), Vector2(64, 1), Vector2(1, 96)], 0.6)
	gold_sun(Vector3(0, 17.6, z - 0.4), 0.8)
	for s: float in [-1.0, 1.0]:
		crowned(SIDE_GABLE, 4.62 * s, 1.35, 7.0, 4.6, Z1 - 0.2, z - 0.05, [Vector2(2, 110), Vector2(62, 110), Vector2(33, 1)], 0.0)
		if lod == 0:
			bud(Vector3(4.62 * s, 11.7, z - 0.3), 0.24, GOLD_L)
		spire_tower(2.92 * s, z - 0.35, 0.62, 14.2, 4.6)
		spire_tower(6.75 * s, z - 0.45, 0.72, 10.8, 4.0)
	if lod < 2:
		block("plain", -1.5, 1.5, -0.6, 0.3, z, z + 0.7, WARM_TRIM.darkened(0.1), WARM_TRIM.lightened(0.15))
		block("plain", -1.8, 1.8, -0.6, 0.15, z, z + 0.88, WARM_TRIM.darkened(0.12), WARM_TRIM.lightened(0.1))


## Doorway picture that stands before the wall; `flip`: mirrored.
func doorway_(cell: Rect2, f: Dictionary, u: float, w: float, h: float, d: float, flip := false) -> void:
	var p := [P(f, u - w / 2, 0.0, d), P(f, u + w / 2, 0.0, d), P(f, u + w / 2, h, d), P(f, u - w / 2, h, d)]
	if flip:
		p = [p[1], p[0], p[3], p[2]]
	pic(cell, p, f.n, false, "shrinesolid")
	if lod == 2:
		return
	for s: float in [-1.0, 1.0]:
		var e := u + w / 2 * s
		poly("", "plain", [P(f, e, -0.6, 0), P(f, e, -0.6, d), P(f, e, h, d), P(f, e, h, 0)], f.u * s, WARM_TRIM.darkened(0.06))
	poly("", "plain", [P(f, u - w / 2, h, d), P(f, u + w / 2, h, d), P(f, u + w / 2, h, 0), P(f, u - w / 2, h, 0)], Vector3.UP, WARM_TRIM.lightened(0.1))
	poly("", "plain", [P(f, u - w / 2, ROOT, d), P(f, u + w / 2, ROOT, d), P(f, u + w / 2, 0, d), P(f, u - w / 2, 0, d)], f.n, WARM_TRIM)


## Gable with a mosaic: the picture in front, stone behind, gold edges. foot: height of its straight sides.
func crowned(cell: Rect2, x: float, half_: float, y: float, h: float, z0: float, z1: float, at: Array, foot: float) -> void:
	var side := func(z: float) -> Array:
		var a := [Vector3(x - half_, y, z), Vector3(x + half_, y, z), Vector3(x, y + h, z)]
		if foot > 0.0:
			a = [a[0], a[1], a[1] + Vector3(0, foot, 0), a[2], a[0] + Vector3(0, foot, 0)]
		return a
	shaped(cell, "shrinesolid", side.call(z1), at, Vector3(0, 0, 1))
	var b := frame(Vector2(x + half_, z0), Vector2(x - half_, z0), Vector2(x, z1))
	if foot > 0.0 and lod < 2:
		mason(b, y, y + foot, WARM_WALL)
	mason_gable(b, y + (foot if lod < 2 else 0.0), y + h, WARM_WALL)
	for s: float in [-1.0, 1.0]:
		var a := Vector3(x + half_ * s, y + foot, z1)
		var b_ := Vector3(x, y + h, z1)
		var d := Vector3(0, 0, z0 - z1)
		poly("", "plain", [a, b_, b_ + d, a + d], Vector3(s, 0.6, 0), GOLD_)
		if foot > 0.0:
			poly("", "plain", [a, a + d, a + d - Vector3(0, foot, 0), a - Vector3(0, foot, 0)], Vector3(s, 0, 0), WARM_TRIM)
		if lod == 0:
			rake(a, b_, 1.0, GOLD_L.darkened(0.08), 0.3, 0.16)
			for k in 3:
				bud(a.lerp(b_, (k + 0.6) / 3.4) + Vector3(0, 0.22, -0.15), 0.13, GOLD_L)


func _apse() -> void:
	var n := 10 if lod < 2 else 6
	var r := 3.25
	var y0 := 4.2
	var y1 := 9.0
	var t := 90.0
	for i in n:
		var a := 360.0 * i / n + t
		var z := 360.0 * (i + 1) / n + t
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		if out.z > 0.4:
			continue
		var p := [polar(C, r, z, y0), polar(C, r, a, y0), polar(C, r, a, y1), polar(C, r, z, y1)]
		if lod == 2:
			poly("", "plain", p, out, WARM_TRIM)
		else:
			pic(APSE_BAY, p, out, false, "shrinesolid")
		if lod == 0:
			var c := polar(C, r + 0.05, z, y1 - 0.9)
			pole(c, c + Vector3(0, 1.1, 0), 0.2, 0.2, 4, WARM_TRIM)
			pole(c + Vector3(0, 1.0, 0), c + Vector3(0, 2.3, 0), 0.26, 0.0, 4, WARM_TRIM)
	var top := 12.3
	for i in n:      # the great cone
		var a := 360.0 * i / n + t
		var z := 360.0 * (i + 1) / n + t
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		if out.z > 0.7:
			continue
		cone_side(C, r + 0.1, a, z, y1 - 0.1, top, i)
		if lod == 0:
			pole(polar(C, r + 0.12, z, y1 - 0.05), Vector3(C.x, top + 0.05, C.y), 0.09, 0.07, 3, GOLD_L)
	pole(Vector3(C.x, top - 0.5, C.y), Vector3(C.x, top + 0.6, C.y), 0.42, 0.2, 6 if lod == 0 else 4, GOLD_)
	if lod < 2:
		for d: float in [0.0, 90.0]:
			at_place(C.x, C.y, d + 45.0, func() -> void: pic(BIG_FINIAL, [Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0), Vector3(0.95, 2.7, 0), Vector3(-0.95, 2.7, 0)], Vector3(0, 0, 1), true, "shrine"), top + 0.3)
	# The walk round the apse and its chapels
	var q := 4.7
	var m := 8 if lod < 2 else 3
	for i in m:
		var a := 180.0 + 180.0 * i / m
		var z := 180.0 + 180.0 * (i + 1) / m
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		mason(frame(Vector2(polar(C, q, z).x, polar(C, q, z).z), Vector2(polar(C, q, a).x, polar(C, q, a).z), C), 0.0, 4.0, WARM_WALL)
		poly("", "plain", [polar(C, q + 0.1, z, 3.95), polar(C, q + 0.1, a, 3.95), polar(C, r - 0.1, a, 4.9), polar(C, r - 0.1, z, 4.9)], out + Vector3.UP * 2.0, SLATE_F.lightened(0.04 * (i % 2)))
	for d: float in [270.0, 216.0, 324.0]:
		var o := polar(C, 4.55, d)
		chapel_(Vector2(o.x, o.z), 1.85, d)
	for d: float in [243.0, 297.0, 190.0, 350.0] if lod < 2 else [243.0, 297.0]:
		_pier(d)


func cone_side(c: Vector2, r: float, a: float, z: float, y: float, top: float, i: int) -> void:
	var out := polar(O_C, top - y, (a + z) / 2.0) + Vector3.UP * r
	var p := [polar(c, r, z, y), polar(c, r, a, y), Vector3(c.x, top, c.y)]
	if lod == 2:
		poly("", "plain", p, out, SLATE_F)
		return
	var x := 32.0 * (i % 3)
	shaped(GREY_SLATES, "shrinesolid", p, [Vector2(2 + x, 126), Vector2(60 + x, 126), Vector2(31 + x, 2)], out)


## Small chapel with eight sides; `deg`: where it looks.
func chapel_(c: Vector2, r: float, deg: float) -> void:
	if lod == 2:
		pole(Vector3(c.x, 0, c.y), Vector3(c.x, 4.3, c.y), r, r, 4, WARM_TRIM)
		pole(Vector3(c.x, 4.3, c.y), Vector3(c.x, 5.6, c.y), r, 0.0, 4, SLATE_F)
		return
	var n := 8
	var h := 4.3
	for i in n:
		var a := deg + 360.0 * (i - 0.5) / n
		var z := a + 360.0 / n
		var out := polar(O_C, 1.0, (a + z) / 2.0)
		if out.dot(polar(O_C, 1.0, deg)) > -0.2:
			var p := [polar(c, r, z, 0.0), polar(c, r, a, 0.0), polar(c, r, a, h), polar(c, r, z, h)]
			var g := Vector3(0, ROOT, 0)
			poly("", "plain", [p[0] + g, p[1] + g, p[1] if lod < 2 else p[2], p[0] if lod < 2 else p[3]], out, WARM_TRIM)
			if lod < 2:
				pic(CHAPEL_BAY, p, out, false, "shrinesolid")
			if lod == 0:
				var e := polar(c, r + 0.04, z)
				pole(e + Vector3(0, -0.5, 0), e + Vector3(0, h * 0.7, 0), 0.24, 0.19, 4, WARM_TRIM)
				pole(e + Vector3(0, h * 0.7, 0), e + Vector3(0, h + 0.9, 0), 0.19, 0.0, 4, WARM_TRIM.lightened(0.05))
		cone_side(c, r + 0.08, a, z, h - 0.35, h + 1.35, i)
	if lod == 0:
		bud(Vector3(c.x, h + 1.4, c.y), 0.14, GOLD_L)


## Pier with a pinnacle, and two flying arches from it to the apse.
func _pier(d: float) -> void:
	var at := polar(C, 6.0, d)
	var r := 0.5
	if lod == 2:
		pole(at, at + Vector3(0, 9.6, 0), r, 0.0, 3, WARM_TRIM)
		return
	at_place(at.x, at.z, 90.0 - d, func() -> void:
		block("plain", -r, r, ROOT, 0.6, -r, r, WARM_TRIM, WARM_TRIM.lightened(0.2))
		for f: Dictionary in room(-r * 0.85, r * 0.85, -r * 0.85, r * 0.85):
			mason(f, 0.6, 5.3, WARM_WALL)
			pic(FLUTED, [P(f, 0, 5.3, 0), P(f, f.len, 5.3, 0), P(f, f.len, 7.3, 0), P(f, 0, 7.3, 0)], f.n, false, "shrinesolid")
		if lod == 0:
			slab(Vector3(0, 5.2, 0), r, 0.22, WARM_TRIM)
			slab(Vector3(0, 7.2, 0), r, 0.22, WARM_TRIM)
		pole(Vector3(0, 7.4, 0), Vector3(0, 9.9, 0), 0.42, 0.0, 4, WARM_TRIM.lightened(0.05))
		if lod == 0:
			bud(Vector3(0, 9.9, 0), 0.12, GOLD_L))
	for y: float in [6.6, 5.2]:
		if lod == 0 or y > 6.0:
			flyer(polar(C, 5.7, d, y), polar(C, 3.2, d, y + 1.3), 0.17, WARM_TRIM)
