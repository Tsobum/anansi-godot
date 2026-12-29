class_name LowPoly
extends RefCounted
## Tiny flat-shaded mesh builder: boxes, gables, pyramids. Alpha codes: see building.gdshader.

const TINT := 1.0
const GLOW := 0.5
const PLAIN := 0.0

var _st := SurfaceTool.new()

func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)

func tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> LowPoly:
	var normal := (c - a).cross(b - a).normalized()
	for v: Vector3 in [a, b, c]:
		_st.set_normal(normal)
		_st.set_color(col)
		_st.add_vertex(v)
	return self

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> LowPoly:
	return tri(a, b, c, col).tri(a, c, d, col)

func box(from: Vector3, to: Vector3, col: Color, mode := PLAIN) -> LowPoly:
	var c := Color(col, mode)
	var a := from
	var b := to
	quad(Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z), c)
	quad(Vector3(a.x, b.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z), c)
	quad(Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), c)
	quad(Vector3(b.x, b.y, b.z), Vector3(b.x, b.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), c)
	quad(Vector3(a.x, b.y, a.z), Vector3(a.x, b.y, b.z), Vector3(a.x, a.y, b.z), Vector3(a.x, a.y, a.z), c)
	return self

func gable(from: Vector3, to: Vector3, col: Color) -> LowPoly:
	var c := Color(col, TINT)
	var a := from
	var b := to
	var m := (a.x + b.x) * 0.5
	quad(Vector3(m, b.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(m, b.y, b.z), c)
	quad(Vector3(m, b.y, b.z), Vector3(a.x, a.y, b.z), Vector3(a.x, a.y, a.z), Vector3(m, b.y, a.z), c)
	tri(Vector3(m, b.y, b.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z), c)
	tri(Vector3(m, b.y, a.z), Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), c)
	return self

func pyramid(centre: Vector3, half: float, h: float, col: Color, mode := TINT, sides := 4) -> LowPoly:
	var c := Color(col, mode)
	for i in sides:
		var p := centre + Vector3(cos(TAU * (i + 0.5) / sides), 0, sin(TAU * (i + 0.5) / sides)) * half
		var q := centre + Vector3(cos(TAU * (i + 1.5) / sides), 0, sin(TAU * (i + 1.5) / sides)) * half
		tri(centre + Vector3(0, h, 0), p, q, c)
	return self

func mesh() -> ArrayMesh:
	return _st.commit()

## Unit-footprint meshes (x, z in -0.5..0.5), scaled per building.
static func house() -> ArrayMesh:
	var wall := Color(0.78, 0.70, 0.56)
	var beam := Color(0.33, 0.23, 0.15)
	var lp := LowPoly.new()
	lp.box(Vector3(-0.42, -0.6, -0.42), Vector3(0.42, 0.08, 0.42), Color(0.45, 0.44, 0.43))
	lp.box(Vector3(-0.38, 0.08, -0.38), Vector3(0.38, 0.62, 0.38), wall)
	for x: float in [-0.395, 0.345]: # stands proud of the wall on every side, or the faces flicker
		for z: float in [-0.395, 0.345]:
			lp.box(Vector3(x, 0.08, z), Vector3(x + 0.05, 0.62, z + 0.05), beam)
	lp.box(Vector3(-0.07, 0.08, 0.37), Vector3(0.07, 0.38, 0.40), beam)
	for x: float in [-0.27, 0.17]:
		lp.box(Vector3(x, 0.28, 0.36), Vector3(x + 0.11, 0.44, 0.395), Color(0.25, 0.28, 0.33), GLOW)
		lp.box(Vector3(0.36, 0.28, x), Vector3(0.395, 0.44, x + 0.11), Color(0.25, 0.28, 0.33), GLOW)
	lp.gable(Vector3(-0.48, 0.60, -0.46), Vector3(0.48, 1.05, 0.46), Color.WHITE)
	lp.box(Vector3(0.18, 0.7, -0.25), Vector3(0.28, 1.08, -0.15), Color(0.4, 0.36, 0.34))
	return lp.mesh()

static func hall() -> ArrayMesh:
	var stone := Color(0.62, 0.61, 0.60)
	var lp := LowPoly.new()
	lp.box(Vector3(-0.44, -0.6, -0.44), Vector3(0.44, 0.10, 0.44), Color(0.42, 0.42, 0.44))
	lp.box(Vector3(-0.36, 0.10, -0.36), Vector3(0.36, 0.72, 0.36), stone)
	for x: float in [-0.42, 0.26]:
		for z: float in [-0.42, 0.26]:
			lp.box(Vector3(x, 0.10, z), Vector3(x + 0.16, 0.92, z + 0.16), stone.darkened(0.1))
			lp.pyramid(Vector3(x + 0.08, 0.92, z + 0.08), 0.15, 0.26, Color.WHITE)
	for x: float in [-0.18, 0.08]:
		lp.box(Vector3(x, 0.36, 0.34), Vector3(x + 0.10, 0.58, 0.375), Color(0.25, 0.28, 0.33), GLOW)
		lp.box(Vector3(0.34, 0.36, x), Vector3(0.375, 0.58, x + 0.10), Color(0.25, 0.28, 0.33), GLOW)
	lp.pyramid(Vector3(0, 0.72, 0), 0.50, 0.55, Color.WHITE)
	return lp.mesh()

static func tower() -> ArrayMesh:
	var stone := Color(0.60, 0.59, 0.60)
	var lp := LowPoly.new()
	lp.box(Vector3(-0.36, -0.6, -0.36), Vector3(0.36, 1.7, 0.36), stone)
	lp.box(Vector3(-0.46, 1.7, -0.46), Vector3(0.46, 1.9, 0.46), stone.darkened(0.12))
	for x: float in [-0.46, -0.1, 0.26]:
		for z: float in [-0.46, 0.26]:
			lp.box(Vector3(x, 1.9, z), Vector3(x + 0.2, 2.1, z + 0.2), stone.darkened(0.12))
	lp.box(Vector3(-0.07, 0.9, 0.34), Vector3(0.07, 1.25, 0.37), Color(0.2, 0.2, 0.24), GLOW)
	lp.box(Vector3(-0.28, 1.9, -0.28), Vector3(0.28, 1.98, 0.28), Color.WHITE, TINT)
	return lp.mesh()

static func wall() -> ArrayMesh:
	var stone := Color(0.55, 0.54, 0.54)
	var lp := LowPoly.new()
	lp.box(Vector3(-0.5, -0.6, -0.5), Vector3(0.5, 0.75, 0.5), stone)
	for p: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.2, -0.5), Vector2(-0.5, 0.2), Vector2(0.2, 0.2)]:
		lp.box(Vector3(p.x, 0.75, p.y), Vector3(p.x + 0.3, 0.95, p.y + 0.3), stone.lightened(0.08))
	return lp.mesh()

static func field() -> ArrayMesh:
	var lp := LowPoly.new()
	lp.box(Vector3(-0.48, -0.5, -0.48), Vector3(0.48, 0.04, 0.48), Color(0.36, 0.25, 0.15))
	for i in 5:
		var x := -0.42 + i * 0.18
		lp.box(Vector3(x, 0.04, -0.44), Vector3(x + 0.10, 0.17, 0.44), Color.WHITE, TINT)
	return lp.mesh()

static func tree() -> ArrayMesh:
	var lp := LowPoly.new()
	lp.box(Vector3(-0.07, -0.3, -0.07), Vector3(0.07, 0.4, 0.07), Color(0.32, 0.22, 0.14))
	lp.pyramid(Vector3(0, 0.3, 0), 0.48, 0.8, Color.WHITE, TINT, 6)
	lp.pyramid(Vector3(0, 0.75, 0), 0.36, 0.75, Color(1.1, 1.1, 1.1), TINT, 6)
	return lp.mesh()

## Pale stone, copper bands and glowing green crystals.
static func monolith() -> ArrayMesh:
	var lp := LowPoly.new()
	var stone := Color(0.80, 0.78, 0.72)
	var copper := Color(0.72, 0.42, 0.26)
	lp.box(Vector3(-0.95, -0.6, -0.95), Vector3(0.95, 0.12, 0.95), Color(0.52, 0.51, 0.50))
	lp.box(Vector3(-0.66, 0.12, -0.66), Vector3(0.66, 0.30, 0.66), stone.darkened(0.12))
	for i in 3: # narrower toward the top
		var r := 0.36 - 0.07 * i
		lp.box(Vector3(-r, 0.30 + i * 0.85, -r), Vector3(r, 1.15 + i * 0.85, r), stone.lightened(0.05 * i))
		lp.box(Vector3(-r - 0.03, 1.06 + i * 0.85, -r - 0.03), Vector3(r + 0.03, 1.15 + i * 0.85, r + 0.03), copper)
	for z: float in [-0.46, 0.40]: # pipes
		for x: float in [-0.46, 0.40]:
			lp.box(Vector3(x, 0.30, z), Vector3(x + 0.06, 0.95, z + 0.06), copper)
	for i in 3:
		var r := 0.37 - 0.07 * i
		lp.box(Vector3(-0.07, 0.50 + i * 0.85, r - 0.02), Vector3(0.07, 0.86 + i * 0.85, r + 0.02), Color(0.30, 0.95, 0.60), GLOW)
		lp.box(Vector3(r - 0.02, 0.50 + i * 0.85, -0.07), Vector3(r + 0.02, 0.86 + i * 0.85, 0.07), Color(0.30, 0.95, 0.60), GLOW)
	lp.pyramid(Vector3(0, 2.85, 0), 0.20, 0.55, Color(0.35, 1.0, 0.66), GLOW, 5)
	return lp.mesh()
