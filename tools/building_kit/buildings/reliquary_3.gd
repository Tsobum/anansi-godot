extends RelicParts
## Reliquary: a round tower of rosy stone with a folded foot, coloured glass all round, a pointed crown and a hawk on its roof.

const C := Vector2(0, -0.95)
const R := 6.85
const N := 14
const FOLD := 5.6        # up to here the wall is folded, over it are the shells
const VALE := 6.7        # the gables start here
const PEAK := 8.5
const D := 5.65          # radius of the drum
const Y_GLASS := 7.6
const Y_WALL := 12.0
const Y_VALE := 13.4
const Y_CROWN := 14.8


func layout() -> void:
	begin_relic()
	_foot()
	_drum()
	_roof()
	_porch()
	_back()
	on_land(3, func() -> void: tuft(5.6, 0, 5.2, 1.2))
	on_land(4, func() -> void: tuft(-5.7, 0, 5.0, 1.1))
	on_land(2, func() -> void: tuft(4.0, 0, -7.4, 1.1))


func _foot() -> void:
	var n := N if lod < 2 else 7
	for i in n:
		var a := 90.0 + 360.0 * (i - 0.5) / n
		var z := 90.0 + 360.0 * (i + 0.5) / n
		var m := (a + z) / 2.0
		var out := polar(O_C, 1.0, m)
		var at := func(deg: float, y: float, d := 0.0) -> Vector3: return polar(C, R, deg, y) + out * d
		var mid := func(y: float, d := 0.0) -> Vector3: return (polar(C, R, a, y) + polar(C, R, z, y)) / 2.0 + out * d
		if lod == 2:
			poly("", "plain", [at.call(z, ROOT), at.call(a, ROOT), at.call(a, VALE), mid.call(PEAK), at.call(z, VALE)], out, ROSY_T)
			poly("", "plain", [at.call(z, VALE), at.call(a, VALE), polar(C, D, a, 7.4), polar(C, D, z, 7.4)], Vector3.UP, ROSY_T.lightened(0.1))
			continue
		var deep := -0.55
		if i == 0:
			deep = 0.0     # the door stands here
		for k in 2:
			var p: Vector3 = mid.call(0.0, deep) if k == 0 else at.call(a, 0.0)
			var q: Vector3 = at.call(z, 0.0) if k == 0 else mid.call(0.0, deep)
			var e := (q - p).cross(Vector3.UP)
			e = e if e.dot(out) > 0.0 else -e
			var up := Vector3(0, FOLD, 0)
			var c := Rect2(ROSY.position + Vector2(48 * [0, 1, 2, 1][(i * 2 + k) % 4], 0), Vector2(48, 160))
			pic(c, [q, p, p + up, q + up], e, false, "relicsolid")
			var g := Vector3(0, ROOT, 0)
			poly("", "plain", [q + g, p + g, p, q], e, ROSY_T)
			if lod == 0:      # low plinth
				var h := Vector3(0, 0.9, 0)
				var op := out * 0.28 if k == 0 else polar(O_C, 0.28, a)
				var oq := polar(O_C, 0.28, z) if k == 0 else out * 0.28
				poly("", "plain", [q + oq + g * 0.1, p + op + g * 0.1, p + op + h, q + oq + h], e, ROSY_T.lightened(0.05))
				poly("", "plain", [q + oq + h, p + op + h, p + h * 1.25, q + h * 1.25], Vector3.UP, ROSY_T.lightened(0.16))
		pic(ROSY_SMOOTH, [at.call(z, FOLD), at.call(a, FOLD), at.call(a, VALE), at.call(z, VALE)], out, false, "relicsolid")
		shaped(ROSY_SMOOTH, "relicsolid", [at.call(z, VALE), at.call(a, VALE), mid.call(PEAK)], [Vector2(2, 52), Vector2(94, 52), Vector2(48, 2)], out)
		if i != 0:       # the shell over the fold
			var w: Vector3 = (at.call(a, 0.0) - at.call(z, 0.0)) * 0.44
			var s: Vector3 = mid.call(FOLD - 0.05, 0.05)
			pic(SHELL_, [s - w, s + w, s + w + Vector3(0, 1.62, 0), s - w + Vector3(0, 1.62, 0)], out, false, "relic")
			if lod == 0:
				poly("", "plain", [at.call(z, FOLD), at.call(a, FOLD), mid.call(FOLD, deep)], Vector3.DOWN, ROSY_T.darkened(0.45))
		_cap(at.call(z, VALE), mid.call(PEAK), at.call(a, VALE), out, 1.15, 0.26, i)
		poly("", "plain", [at.call(z, VALE - 0.1), at.call(a, VALE - 0.1), polar(C, D - 0.05, a, 7.3), polar(C, D - 0.05, z, 7.3)], Vector3.UP, Color("8f8a66"))


## Thick stone slabs over a gable. l, t, r: its corners; back: how far they reach inwards.
func _cap(l: Vector3, t: Vector3, r: Vector3, out: Vector3, back: float, high: float, i: int) -> void:
	var o := out * 0.2
	var b_ := -out * back
	var up := Vector3(0, high, 0)
	for q: Array in [[l, t], [t, r]]:
		var side: Vector3 = (q[1] - q[0]) * Vector3(1, 0, 1)
		side = side * (-1.0 if q[0] == l else 1.0)
		poly("", "plain", [q[0] + o + up, q[1] + o + up, q[1] + b_ + up, q[0] + b_ + up], side + Vector3.UP, ROSY_T.lightened(0.10 - 0.05 * ((i * 5) % 3)))
		poly("", "plain", [q[0] + o - up * 0.35, q[1] + o - up * 0.35, q[1] + o + up, q[0] + o + up], out, ROSY_T.lightened(0.14))
		if lod == 0:
			poly("", "plain", [q[0] + o * 0.5 - up * 1.1, q[1] + o * 0.5 - up * 1.1, q[1] + o * 0.5 - up * 0.3, q[0] + o * 0.5 - up * 0.3], out, ROSY_T.darkened(0.16))


func _drum() -> void:
	var n: int = [24, 12, 8][lod]
	for i in n:
		var a := 90.0 + 360.0 * i / n
		var z := 90.0 + 360.0 * (i + 1) / n
		var m := (a + z) / 2.0
		var out := polar(O_C, 1.0, m)
		var q := func(y: float, e: float) -> Array: return [polar(C, D, z, y), polar(C, D, a, y), polar(C, D, a, e), polar(C, D, z, e)]
		if lod == 2:
			poly("", "plain", q.call(6.8, Y_GLASS), out, ROSY_T)
			pic(TWO_WINDOWS, q.call(Y_GLASS, Y_WALL), out, false, "relicsolid")
			poly("", "plain", q.call(Y_WALL, Y_VALE + 0.7), out, ROSY_T)
			continue
		poly("", "plain", q.call(6.8, Y_GLASS), out, ROSY_T.darkened(0.03 * (i % 3)))
		pic(TWO_WINDOWS if lod == 1 else part_of(TWO_WINDOWS, 0.5 * (i % 2), 0.5 + 0.5 * (i % 2)), q.call(Y_GLASS, Y_WALL), out, false, "relicsolid")
		pic(ROSY_SMOOTH if lod == 1 else part_of(ROSY_SMOOTH, 0.5 * (i % 2), 0.5 + 0.5 * (i % 2)), q.call(Y_WALL, Y_VALE), out, false, "relicsolid")
		var t := (polar(C, D, a, Y_CROWN) + polar(C, D, z, Y_CROWN)) / 2.0
		var l := polar(C, D, z, Y_VALE)
		var r := polar(C, D, a, Y_VALE)
		poly("", "plain", [l, r, t], out, ROSY_T.lightened(0.06))
		_cap(l, t, r, out, 0.75, 0.2, i)
		var w := out * -0.7
		poly("", "plain", [l + w, r + w, t + w], -out, ROSY_T.darkened(0.12))
		if lod == 0:       # ledge under the windows
			poly("", "plain", [polar(C, D + 0.3, z, Y_GLASS - 0.4), polar(C, D + 0.3, a, Y_GLASS - 0.4), polar(C, D + 0.3, a, Y_GLASS), polar(C, D + 0.3, z, Y_GLASS)], out, ROSY_T.lightened(0.05))
			poly("", "plain", [polar(C, D + 0.3, z, Y_GLASS), polar(C, D + 0.3, a, Y_GLASS), polar(C, D - 0.05, a, Y_GLASS + 0.05), polar(C, D - 0.05, z, Y_GLASS + 0.05)], Vector3.UP, ROSY_T.lightened(0.2))
		if lod == 0:       # raised arch over each window
			var c := (polar(C, D, a, 10.92) + polar(C, D, z, 10.92)) / 2.0 + out * 0.03
			var u := (polar(C, D, a) - polar(C, D, z)) / 2.0
			for k in 4:
				var g := PI * k / 4.0
				var h := PI * (k + 1) / 4.0
				var e1 := c - u * cos(g) + Vector3(0, sin(g) * 0.98, 0)
				var e2 := c - u * cos(h) + Vector3(0, sin(h) * 0.98, 0)
				var i1 := c - u * cos(g) * 0.8 + Vector3(0, sin(g) * 0.8, 0)
				var i2 := c - u * cos(h) * 0.8 + Vector3(0, sin(h) * 0.8, 0)
				var j := out * 0.12
				poly("", "plain", [i1 + j, i2 + j, e2 + j, e1 + j], out, ROSY_T.lightened(0.05 + 0.08 * (k % 2)))
				if k in [1, 2]:
					poly("", "plain", [e1 + j, e2 + j, e2, e1], Vector3.UP, ROSY_T.lightened(0.25))
		if lod == 0:       # columns between the windows
			var e := polar(C, D, a)
			var k := polar(O_C, 0.2, a)
			var s := polar(O_C, 0.17, a + 90.0)
			for v: Array in [[-1.0, 0.03], [1.0, 0.0]]:
				poly("", "plain", [e + s * v[0] + Vector3(0, Y_GLASS, 0), e + k + s * v[0] * 0.6 + Vector3(0, Y_GLASS, 0), e + k + s * v[0] * 0.6 + Vector3(0, 10.6, 0), e + s * v[0] + Vector3(0, 10.6, 0)], s * v[0], ROSY_T.lightened(0.08))
			poly("", "plain", [e + k - s * 0.6 + Vector3(0, Y_GLASS, 0), e + k + s * 0.6 + Vector3(0, Y_GLASS, 0), e + k + s * 0.6 + Vector3(0, 10.6, 0), e + k - s * 0.6 + Vector3(0, 10.6, 0)], k, ROSY_T.lightened(0.2))
			for y: float in [Y_GLASS, 10.6]:
				var h := Vector3(0, y, 0)
				var j := Vector3(0, 0.3, 0)
				poly("", "plain", [e + k * 1.5 - s * 1.2 + h, e + k * 1.5 + s * 1.2 + h, e + k * 1.5 + s * 1.2 + h + j, e + k * 1.5 - s * 1.2 + h + j], k, ROSY_T.lightened(0.12))
				poly("", "plain", [e + k * 1.5 - s * 1.2 + h + j, e + k * 1.5 + s * 1.2 + h + j, e + s * 1.2 + h + j, e - s * 1.2 + h + j], Vector3.UP, ROSY_T.lightened(0.25))


func _roof() -> void:
	var n: int = [24, 12, 8][lod]
	var o := Vector3(C.x, 0, C.y)
	for i in n:
		var a := 90.0 + 360.0 * i / n
		var z := 90.0 + 360.0 * (i + 1) / n
		var out := polar(O_C, 1.0, (a + z) / 2.0) + Vector3.UP * 4.0
		poly("", "plain", [polar(C, D - 0.6, z, Y_VALE - 0.05), polar(C, D - 0.6, a, Y_VALE - 0.05), polar(C, 1.3, a, 14.2), polar(C, 1.3, z, 14.2)], out, Color("bda792").darkened(0.05 * ((i * 3) % 4) / 2.0))
	var s := 10 if lod == 0 else 6 if lod == 1 else 4
	pole(o + Vector3(0, 13.9, 0), o + Vector3(0, 14.7, 0), 1.7, 1.7, s, ROSY_T, true)
	if lod < 2:
		pole(o + Vector3(0, 14.7, 0), o + Vector3(0, 15.4, 0), 1.35, 1.35, s, ROSY_T.lightened(0.06), true)
	at_place(C.x, C.y, 20, func() -> void:
		hawk(1.25, true)
		if lod == 0:      # the rat under its feet
			var fur := Color("83705f")
			pole(Vector3(-0.75, 0.16, 0.2), Vector3(0.15, 0.2, 0.25), 0.14, 0.26, 5, fur, true)
			pole(Vector3(0.15, 0.2, 0.25), Vector3(0.75, 0.14, 0.35), 0.24, 0.04, 5, fur)
			pole(Vector3(-0.75, 0.14, 0.2), Vector3(-1.2, 0.06, 0.6), 0.05, 0.02, 3, Color("a68d7c")), 15.42 if lod < 2 else 14.7)


func _porch() -> void:
	var w := 1.95
	var z1 := 7.05
	var z0 := 4.9
	var eave := 3.7
	var top := 6.3
	var p := [Vector3(-w, 0.7, z1), Vector3(w, 0.7, z1), Vector3(w, eave, z1), Vector3(0, top, z1), Vector3(-w, eave, z1)]
	shaped(PORCH_, "relicsolid", p, [Vector2(4, 170), Vector2(95, 170), Vector2(95, 71), Vector2(49, 9), Vector2(4, 71)], Vector3(0, 0, 1))
	for s: float in [-1.0, 1.0]:
		poly("", "plain", [Vector3(w * s, ROOT, z1), Vector3(w * s, ROOT, z0), Vector3(w * s, eave, z0), Vector3(w * s, eave, z1)], Vector3(s, 0, 0), ROSY_T)
		var a := Vector3((w + 0.4) * s, eave - 0.4, z1 + 0.25)
		var b_ := Vector3(0, top + 0.12, z1 + 0.25)
		var d := Vector3(0, 0, z0 - z1 - 0.25)
		poly("", "plain", [a, b_, b_ + d, a + d], Vector3(s, 0.8, 0), ROSY_T.darkened(0.12))
		if lod < 2:
			poly("", "plain", [a, b_, b_ - Vector3(0, 0.36, 0), a - Vector3(0, 0.36, 0)], Vector3(0, 0, 1), ROSY_T.lightened(0.18))
			poly("", "plain", [a - Vector3(0, 0.36, 0), b_ - Vector3(0, 0.36, 0), b_ - Vector3(0, 0.36, 0.25), a - Vector3(0, 0.36, 0.25)], Vector3(-s, -0.8, 0), ROSY_T.darkened(0.35))
			poly("", "plain", [a, a + d, a + d - Vector3(0, 0.3, 0), a - Vector3(0, 0.3, 0)], Vector3(s, 0, 0), ROSY_T.darkened(0.05))
		if lod == 0:
			for e: float in [0.98, 1.72]:
				pole(Vector3(e * s, 0.7, z1 + 0.1), Vector3(e * s, 3.0, z1 + 0.1), 0.17, 0.15, 5, ROSY_T.lightened(0.15))
				block("plain", e * s - 0.24, e * s + 0.24, 2.95, 3.35, z1, z1 + 0.34, ROSY_T.lightened(0.1), ROSY_T.lightened(0.2))
	# Steps
	if lod < 2:
		for k in 3 if lod == 0 else 1:
			var y := 0.7 - 0.23 * k
			block("plain", -2.25 - 0.22 * k, 2.25 + 0.22 * k, -0.8, y, z0, z1 + 0.32 + 0.21 * k, Color("a99680"), Color("c2ae97"))
	poly("", "plain", [Vector3(-w, ROOT, z1), Vector3(w, ROOT, z1), Vector3(w, 0.7, z1), Vector3(-w, 0.7, z1)], Vector3(0, 0, 1), ROSY_T)
	_sword(Vector3(0, 0, z1 + 0.42))
	if lod == 0:
		for s: float in [-1.0, 1.0]:      # candles beside the door
			var at := polar(C, R + 0.1, 90.0 + 21.0 * s, 2.7)
			pole(at + Vector3(0, -0.7, -0.1), at + Vector3(0, 0, 0.2), 0.07, 0.1, 4, IRON.darkened(0.3))
			pole(at + Vector3(0, 0, 0.2), at + Vector3(0, 0.1, 0.2), 0.27, 0.27, 6, IRON.darkened(0.2), true)
			pole(at + Vector3(0, 0.1, 0.2), at + Vector3(0, 0.7, 0.2), 0.13, 0.13, 5, Color("efe4cb"), true)
			flame(at + Vector3(0, 0.72, 0.2), 0.11)


## Great sword that hangs over the door, point down.
func _sword(at: Vector3) -> void:
	if lod == 2:
		return
	var steel := Color("d9d7cf")
	var y := 4.75
	var tip := at + Vector3(0, y, 0)
	var e := Vector3(0, 0.55, 0)
	var top := at + Vector3(0, 8.1, 0)
	for s: float in [-1.0, 1.0]:      # each half of the blade slopes to its edge
		var x := Vector3(0.24 * s, 0, 0)
		var m := Vector3(0, 0, 0.1)
		poly("", "plain", [tip + e + m, tip + e + x, top + x, top + m], Vector3(s, 0, 2), steel.darkened(0.0 if s > 0.0 else 0.16))
		poly("", "plain", [tip, tip + e + x, tip + e + m], Vector3(s, 0, 2), steel.darkened(0.05))
		poly("", "plain", [tip, tip + e + x, top + x, top, ], Vector3(0, 0, -1), steel.darkened(0.3))
	pole(top + Vector3(-0.85, 0, 0), top + Vector3(0.85, 0, 0), 0.13, 0.13, 4, Color("9b8d78"), true)
	pole(top, top + Vector3(0, 1.0, 0), 0.11, 0.1, 5, Color("7a5a44"))
	pole(top + Vector3(0, 1.0, 0), top + Vector3(0, 1.25, 0), 0.1, 0.23, 5, Color("9b8d78"))
	pole(top + Vector3(0, 1.25, 0), top + Vector3(0, 1.5, 0), 0.23, 0.0, 5, Color("b3a58e"))


func _back() -> void:
	at_place(0, -7.75, 180, func() -> void:
		var f := frame(Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1))
		if lod < 2:
			block("plain", -1.0, 1.0, ROOT, 3.3, -0.9, -0.1, ROSY_T.lightened(0.05), ROSY_T.lightened(0.15))
			on_u(NAILED_DOOR, f, 1.0, 0.05, 1.3, -0.04, 2.5)
			block("plain", -1.15, 1.15, 2.6, 3.1, -0.4, 0.0, ROSY_T.lightened(0.16), ROSY_T.lightened(0.25)))
	for i: Array in [[-1.0, 228.0], [1.0, 20.0], [1.0, 150.0]]:
		on_round(IVY_, C, R + 0.12, i[1], 0.0, 1.4, 3.6)
