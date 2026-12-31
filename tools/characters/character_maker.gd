extends RefCounted
## Builds the parts of the 3D characters: rounded, chunky shapes on one shared skeleton. A figure is 1 unit tall and looks
## along +Z, so its right hand is at -X. Every corner follows one or two bones (UV2.x = first + 16 * second, UV2.y = how much
## of the second); the movements are in moves.gd. COLOR.rgb is the shade, COLOR.a the kind of material: the colour of each
## kind is chosen in the shader, so one model serves every armour and hero.

enum { HIP, CHEST, HEAD, ARM_R, FORE_R, HAND_R, ARM_L, FORE_L, HAND_L, LEG_R, SHIN_R, FOOT_R, LEG_L, SHIN_L, FOOT_L, CAPE }
enum { SKIN, HAIR, CLOTH, TRIM, LEATHER, STEEL, GOLD, WOOD, GEM, STRING }

const NEAR := 0 ## close-up
const RAID := 1
const FAR := 2
## The joints for the left side (+X); the right side is their mirror image.
const SHOULDER := Vector3(0.100, 0.402, 0.0)
const ELBOW := Vector3(0.178, 0.330, 0.0)
const WRIST := Vector3(0.232, 0.262, 0.012)
const PALM := Vector3(0.258, 0.228, 0.022)
const GROIN := Vector3(0.062, 0.215, 0.0)
const KNEE := Vector3(0.074, 0.128, 0.008)
const ANKLE := Vector3(0.080, 0.050, -0.004)
const NECK := Vector3(0.0, 0.452, 0.0)

var lod := 0
var count := 0
var _tris: Array[Dictionary] = []

func pick(near: Variant, raid: Variant, far: Variant) -> Variant:
	return [near, raid, far][lod]

func start(level: int) -> void:
	lod = level
	count = 0
	_tris.clear()

## w: one [first bone, second bone, share of the second] for each corner.
func tri(p: Array, out: Vector3, kind: int, w: Array, smooth := 0.75, shade: Array = [1.0, 1.0, 1.0], uv: Array = []) -> void:
	var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0])
	if n.length() < 1e-7:
		return
	var o := [0, 1, 2]
	if n.dot(out) < 0.0:
		n = -n
		o = [0, 2, 1]
	_tris.append({"p": o.map(func(i: int) -> Vector3: return p[i]), "n": n.normalized(), "big": n, "kind": kind, "smooth": smooth,
		"w": o.map(func(i: int) -> Array: return w[i]), "shade": o.map(func(i: int) -> float: return shade[i]),
		"uv": o.map(func(i: int) -> Vector2: return uv[i] if uv else Vector2(-1, -1))})
	count += 1

func mesh() -> ArrayMesh:
	var mean := {}
	for t in _tris:
		for q: Vector3 in t.p:
			var k := "%d %s" % [t.kind, q.snappedf(0.0005)]
			mean[k] = mean.get(k, Vector3.ZERO) + t.big
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in _tris:
		for i in 3:
			var q: Vector3 = t.p[i]
			var round_: Vector3 = (mean["%d %s" % [t.kind, q.snappedf(0.0005)]] as Vector3).normalized()
			var s: float = t.shade[i]
			st.set_normal((t.n as Vector3).lerp(round_, t.smooth).normalized())
			st.set_color(Color(s, s, s, (t.kind + 0.5) / 16.0))
			st.set_uv(t.uv[i])
			st.set_uv2(Vector2(t.w[i][0] + 16 * t.w[i][1], t.w[i][2]))
			st.add_vertex(q)
	st.index()
	return st.commit()

static func fixed(b: int) -> Array:
	return [b, b, 0.0]

## Rounded skin over rings. ring: {"p": points, "w": bone weights, "s": shade, "k": kind of the band that starts here}
func loft(rings: Array, smooth := 0.75, uv := Callable(), closed := true) -> void:
	for k in rings.size() - 1:
		var a: Dictionary = rings[k]
		var b: Dictionary = rings[k + 1]
		var n: int = a.p.size()
		var mid := Vector3.ZERO
		for i in n:
			mid += (a.p[i] + b.p[i]) / (2.0 * n)
		for i in (n if closed else n - 1):
			var j := (i + 1) % n
			var c := [a.p[i], a.p[j], b.p[j], b.p[i]]
			var out: Vector3 = (c[0] + c[1] + c[2] + c[3]) / 4.0 - mid
			var m: Array = c.map(func(q: Vector3) -> Vector2: return uv.call(q, out)) if uv.is_valid() else []
			for t: Array in [[0, 1, 2], [0, 2, 3]]:
				tri(t.map(func(x: int) -> Vector3: return c[x]), out, a.k, t.map(func(x: int) -> Array: return a.w if x < 2 else b.w), smooth,
					t.map(func(x: int) -> float: return a.s if x < 2 else b.s), t.map(func(x: int) -> Vector2: return m[x]) if m else [])

func cap(ring_: Dictionary, tip: Vector3, out: Vector3, smooth := 0.75) -> void:
	var n: int = ring_.p.size()
	for i in n:
		tri([ring_.p[i], ring_.p[(i + 1) % n], tip], out + (ring_.p[i] - tip) * 0.5, ring_.k, [ring_.w, ring_.w, ring_.w], smooth, [ring_.s, ring_.s, ring_.s])

## Level ring; square > 0 makes it boxier.
func level_ring(y: float, rx: float, rz: float, z: float, n: int, w: Array, kind: int, shade := 1.0, square := 0.0) -> Dictionary:
	var p := []
	for i in n:
		var t := TAU * (i + 0.5) / n
		var c := Vector2(sin(t), cos(t))
		c *= lerpf(1.0, 1.0 / maxf(absf(c.x), absf(c.y)), square)
		p.append(Vector3(c.x * rx, y, z + c.y * rz))
	return {"p": p, "w": w, "s": shade, "k": kind}

## Ring across a limb that runs along d.
func limb_ring(c: Vector3, d: Vector3, r: float, n: int, w: Array, kind: int, shade := 1.0, deep := 1.0) -> Dictionary:
	d = d.normalized()
	var u := Vector3(0, 0, 1).cross(d).normalized()
	var v := d.cross(u)
	return {"p": range(n).map(func(i: int) -> Vector3: return c + (u * cos(TAU * (i + 0.5) / n) + v * sin(TAU * (i + 0.5) / n) * deep) * r), "w": w, "s": shade, "k": kind}

static func side(v: Vector3, s: float) -> Vector3:
	return Vector3(v.x * s, v.y, v.z)

func rod(a: Vector3, b: Vector3, ra: float, rb: float, n: int, bone: int, kind: int, ends := true, smooth := 0.6) -> void:
	var r := [limb_ring(a, b - a, ra, n, fixed(bone), kind), limb_ring(b, b - a, rb, n, fixed(bone), kind)]
	loft(r, smooth)
	if ends:
		cap(r[0], a, a - b, 0.0)
		cap(r[1], b, b - a, 0.0)

func ball(c: Vector3, r: float, n: int, rows: int, bone: int, kind: int) -> void:
	var rings := []
	for k in range(1, rows):
		var t := PI * k / rows
		rings.append(limb_ring(c - Vector3(0, cos(t) * r, 0), Vector3.UP, sin(t) * r, n, fixed(bone), kind))
	loft(rings, 1.0)
	cap(rings[0], c - Vector3(0, r, 0), Vector3.DOWN, 1.0)
	cap(rings[-1], c + Vector3(0, r, 0), Vector3.UP, 1.0)
