extends RefCounted
## Builds small figures out of plain shapes. Every corner belongs to one bone (UV2.x); the movements are baked once for all
## figures (see moves.gd), so a class only needs a body of its own. A figure is 1 unit tall and looks along +Z.

enum { HIP, TORSO, HEAD, ARM_R, ARM_L, LEG_R, LEG_L, CAPE, STAFF, PET }

var lod := 0 ## 0 near, 1 far
var mirror := false ## built with the weapon in the left hand, then turned over
var _list: Array[Dictionary] = []
var count := 0
var white := Vector2(0.06, 0.06)

func start(level: int) -> void:
	lod = level
	count = 0
	_list.clear()

func finish() -> ArrayMesh:
	# The outline pushes every corner outwards: along the mean of all faces that meet there
	var mean := {}
	for t in _list:
		for i in 3:
			var key := "%d %s" % [t.bone, (t.p[i] as Vector3).snappedf(0.001)]
			mean[key] = mean.get(key, Vector3.ZERO) + (t.away[i] if t.away.size() > 0 else t.flat)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGB_FLOAT)
	var s := Vector3(-1, 1, 1) if mirror else Vector3.ONE
	for t in _list:
		for i: int in ([0, 2, 1] if mirror else [0, 1, 2]):
			var d: Vector3 = (mean["%d %s" % [t.bone, (t.p[i] as Vector3).snappedf(0.001)]] as Vector3).normalized() * s
			st.set_normal((t.n[i] as Vector3) * s)
			st.set_color(t.col)
			st.set_uv(t.uv[i])
			st.set_uv2(Vector2(t.bone, 0))
			st.set_custom(0, Color(d.x, d.y, d.z))
			st.add_vertex((t.p[i] as Vector3) * s)
	st.index()
	return st.commit()

## One triangle that faces `out`. round_: middle of a round shape, for softer shading.
func tri(p: Array, out: Vector3, bone: int, col: Color, uv: Array = [], round_: Variant = null, soft := 0.7, away: Array = []) -> void:
	var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0]).normalized()
	var order := [0, 1, 2]
	if n.dot(out) < 0.0:
		n = -n
		order = [0, 2, 1]
	_list.append({"p": order.map(func(i: int) -> Vector3: return p[i]), "flat": n, "bone": bone, "col": col, "away": [] if away.is_empty() else order.map(func(i: int) -> Vector3: return away[i]),
		"uv": order.map(func(i: int) -> Vector2: return uv[i] if not uv.is_empty() else white),
		"n": order.map(func(i: int) -> Vector3: return n if round_ == null else n.lerp((p[i] - (round_ as Vector3)).normalized(), soft).normalized())})
	count += 1

func quad(p: Array, out: Vector3, bone: int, col: Color, uv: Array = [], round_: Variant = null) -> void:
	tri([p[0], p[1], p[2]], out, bone, col, [] if uv.is_empty() else [uv[0], uv[1], uv[2]], round_)
	tri([p[0], p[2], p[3]], out, bone, col, [] if uv.is_empty() else [uv[0], uv[2], uv[3]], round_)

## Skin around rings of points (all rings have the same number of points). map: from a point to its place in the picture.
func skin(rings: Array, bone: int, col: Color, map := Callable(), round_: Variant = null) -> void:
	for k in rings.size() - 1:
		var n: int = rings[k].size()
		var mid := Vector3.ZERO
		for q: Vector3 in rings[k] + rings[k + 1]:
			mid += q / (n * 2.0)
		for i in n:
			var j := (i + 1) % n
			var p := [rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]
			var out: Vector3 = (p[0] + p[1] + p[2] + p[3]) / 4.0 - mid
			quad(p, out, bone, col, p.map(func(v: Vector3) -> Vector2: return map.call(v, out)) if map.is_valid() else [], round_)

func ring(c: Vector3, rx: float, rz: float, n: int, turn := 0.5) -> Array:
	return range(n).map(func(i: int) -> Vector3: return c + Vector3(sin(TAU * (i + turn) / n) * rx, 0, cos(TAU * (i + turn) / n) * rz))

func fan(points: Array, tip: Vector3, bone: int, col: Color, round_: Variant = null, map := Callable()) -> void:
	var mid := tip
	for q: Vector3 in points:
		mid += (q - tip) / (points.size() + 1.0)
	for i in points.size():
		var p := [points[i], points[(i + 1) % points.size()], tip]
		var out: Vector3 = (p[0] + p[1] + p[2]) / 3.0 - mid
		tri(p, out, bone, col, p.map(func(v: Vector3) -> Vector2: return map.call(v, out)) if map.is_valid() else [], round_)

## Tube between two points; closed: with a flat end.
func tube(a: Vector3, b: Vector3, ra: float, rb: float, n: int, bone: int, col: Color, closed := false, map := Callable()) -> void:
	var d := (b - a).normalized()
	var u := d.cross(Vector3.FORWARD if absf(d.z) < 0.8 else Vector3.UP).normalized()
	var v := d.cross(u)
	var r := func(c: Vector3, s: float) -> Array: return range(n).map(func(i: int) -> Vector3: return c + (u * cos(TAU * (i + 0.5) / n) + v * sin(TAU * (i + 0.5) / n)) * s)
	var end: Array = r.call(b, rb)
	skin([r.call(a, ra), end], bone, col, map)
	if closed:
		for i in range(1, n - 1):
			tri([end[0], end[i], end[i + 1]], d, bone, col)

## Pointed lock of hair: wide at a..b, with its tip at c, bulging by `out`.
func lock(a: Vector3, b: Vector3, tip: Vector3, out: Vector3, bone: int, col: Color) -> void:
	var m := (a + b) / 2.0 + out
	tri([a, m, tip], (a - b).normalized() * 0.6 + out.normalized(), bone, col)
	tri([m, b, tip], (b - a).normalized() * 0.6 + out.normalized(), bone, col.darkened(0.08))

## Folded leaf of two triangles.
func leaf(at: Vector3, along: Vector3, side: Vector3, up: Vector3, bone: int, col: Color) -> void:
	var m := at + along * 0.45
	tri([at, m + side + up, at + along], up + side * 0.5 + Vector3(0, 0.01, 0), bone, col, [], null, 0.7, [-along, side, along])
	tri([at, m - side + up, at + along], up - side * 0.5 + Vector3(0, 0.01, 0), bone, col.darkened(0.10), [], null, 0.7, [-along, -side, along])
