class_name BuildingArt
extends RefCounted
## Finished building models. A building and tier has one as soon as its two files are in assets/buildings:
## <id>_<tier>_near.res and <id>_<tier>_mid.res (made with tools/building_kit). All share surfaces.png.
## <id>_<tier>_far.res is optional: a very simple shape for the realm view.
## Whatever has no files keeps its simple model from BuildingModels.

const NEAR := 18.0 ## camera distance below which the near version is drawn
const FAR := 55.0 ## from here on the far version is drawn, if there is one

static var _made := {}
static var _looks := {}

static func mesh(id: String, tier: int) -> ArrayMesh:
	var key := "%s_%d" % [id, tier]
	if not _made.has(key):
		var path := "res://assets/buildings/%s_%%s.res" % key
		var near: ArrayMesh = null
		if ResourceLoader.exists(path % "near") and ResourceLoader.exists(path % "mid"):
			near = _dress(_with_outline(load(path % "near")), true)
			near.set_meta("mid", _dress(load(path % "mid")))
			if ResourceLoader.exists(path % "far"):
				near.set_meta("far", _dress(load(path % "far")))
		elif tier > 1:
			near = mesh(id, tier - 1) # until it has art of its own it keeps the finished look of the tier before
		_made[key] = near
	return _made[key]

## The tier whose model is drawn: its own, or the one before if that has none yet.
static func drawn_tier(id: String, tier: int) -> int:
	while tier > 1 and not ResourceLoader.exists("res://assets/buildings/%s_%d_near.res" % [id, tier]):
		tier -= 1
	return tier

## The version of a finished model to draw at this camera distance.
static func version(near: ArrayMesh, distance: float) -> ArrayMesh:
	if distance < NEAR:
		return near
	if not near.has_meta("mid"):
		return near
	return near.get_meta("far") if distance >= FAR and near.has_meta("far") else near.get_meta("mid")

## Farms are terraced: four level steps, each lifted to the land under it (see art_opaque.gdshader).
static func is_terraced(m: Mesh) -> bool:
	return m.has_meta("steps")

const STEPS: Array[float] = [-1.0, -0.325, 0.1125, 0.55, 1.0] ## where the steps begin and end, in tiles from the middle; same as in FarmParts

## How a terraced building lies on the land: [turn, heights of the four steps above the middle]. Its front looks downhill.
static func lay(centre: Vector2, ground: Callable) -> Array:
	var mid: float = ground.call(centre)
	var fall := Vector2(ground.call(centre + Vector2.LEFT) - ground.call(centre + Vector2.RIGHT), ground.call(centre + Vector2.UP) - ground.call(centre + Vector2.DOWN))
	var turn := 0.0
	if fall.length() > 0.06:
		turn = PI * 0.5 * roundf(atan2(fall.x, fall.y) / (PI * 0.5))
	var h := [0.0, 0.0, 0.0, 0.0]
	for i in 4:
		h[i] = -INF
		for z: float in [STEPS[i], clampf(0.0, STEPS[i], STEPS[i + 1]), STEPS[i + 1]]:
			for x: float in [-1.0, 0.0, 1.0]:
				h[i] = maxf(h[i], ground.call(centre + Vector2(x, z).rotated(-turn)) - mid - 0.04) # the fields lie a little higher than their step
	for i in [2, 1, 0]: # never lower than the step in front of it
		h[i] = maxf(h[i], h[i + 1])
	return [turn, Color(h[0], h[1], h[2], h[3])]

static var _plinths := {}

## Stone base for a building on a slope.
static func plinth(size: Vector2i) -> ArrayMesh:
	if not _plinths.has(size):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var x := size.x * 0.5 - 0.02
		var z := size.y * 0.5 - 0.02
		var c := [Vector2(-x, z), Vector2(x, z), Vector2(x, -z), Vector2(-x, -z)]
		for i in 5:
			var p: Vector2 = c[i % 4]
			var q: Vector2 = c[(i + 1) % 4]
			var a := [Vector3(p.x, 0, p.y), Vector3(q.x, 0, q.y), Vector3(q.x, -2.6, q.y), Vector3(p.x, -2.6, p.y)] if i < 4 else [Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(x, 0, z), Vector3(-x, 0, z)]
			var across := p.distance_to(q) * 4.0 if i < 4 else x * 8.0
			var down := 10.4 if i < 4 else z * 8.0
			var uv := [Vector2.ZERO, Vector2(across, 0), Vector2(across, down), Vector2(0, down)]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_normal((a[1] - a[0]).cross(a[0] - a[2]).normalized() if i < 4 else Vector3.UP)
				st.set_color(Color(0.80, 0.78, 0.74, 0.95))
				st.set_uv(uv[k])
				st.set_uv2(Vector2(2 if i < 4 else 5, 0))
				st.add_vertex(a[k])
		var m := st.commit()
		m.surface_set_material(0, _look("opaque distant"))
		m.set_meta("plinth", true)
		_plinths[size] = m
	return _plinths[size]

## Wild trees by kind; each has near, mid and far versions, its own colours and no tint.
const TREES := {"leafy": "wild_tree_1", "leafy2": "wild_tree_2", "leafy3": "wild_tree_3", "pine": "wild_pine_1", "maple": "wild_maple_1", "blossom": "wild_blossom_1"}
## How often each kind stands in a mixed wood.
const WOOD: Array[String] = ["leafy", "pine", "leafy2", "leafy3", "pine", "maple", "leafy", "blossom", "pine", "leafy2"]

static func tree(kind: String) -> ArrayMesh:
	var file: String = TREES[kind]
	return mesh(file.left(-2), int(file.right(1)))

## A tree for a place: the same place always gives the same kind, also when others are felled.
static func kind_at(p: Vector2) -> String:
	return WOOD[posmod(int(p.x * 3.7) * 7 + int(p.y * 3.1) * 3, WOOD.size())]

## The same tree one version lighter, for the hundreds in the unknown land around the town.
static func far_tree(kind: String) -> ArrayMesh:
	var key := "far " + kind
	if not _made.has(key):
		var near := tree(kind)
		var m := (near.get_meta("mid") as ArrayMesh).duplicate() as ArrayMesh
		m.set_meta("mid", near.get_meta("far"))
		_made[key] = m
	return _made[key]

static func is_art(m: Mesh) -> bool:
	return m.has_meta("mid") or m.has_meta("plinth")

static func _dress(m: ArrayMesh, near := false) -> ArrayMesh:
	for s in m.get_surface_count():
		m.surface_set_material(s, _look(m.surface_get_name(s) + ("" if near else " distant")))
	return m

## A copy of a near model that knows which way each corner points, for its ink outline.
static func _with_outline(m: ArrayMesh) -> ArrayMesh:
	var sum := {}
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		for i in a[Mesh.ARRAY_VERTEX].size():
			var k: Vector3 = (a[Mesh.ARRAY_VERTEX][i] as Vector3).snappedf(0.002)
			sum[k] = sum.get(k, Vector3.ZERO) + a[Mesh.ARRAY_NORMAL][i]
	var out := ArrayMesh.new()
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var dir := PackedFloat32Array()
		for v: Vector3 in a[Mesh.ARRAY_VERTEX]:
			var n: Vector3 = sum[v.snappedf(0.002)].normalized()
			dir.append_array([n.x, n.y, n.z])
		a[Mesh.ARRAY_CUSTOM0] = dir
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		out.surface_set_name(s, m.surface_get_name(s))
	for k in m.get_meta_list():
		out.set_meta(k, m.get_meta(k))
	return out

static func _look(kind: String) -> ShaderMaterial:
	if not _looks.has(kind):
		var mat := ShaderMaterial.new()
		mat.shader = load("res://game/shaders/art_%s.gdshader" % kind.get_slice(" ", 0))
		mat.set_shader_parameter("fine", not kind.ends_with("distant"))
		_looks[kind] = mat
		Paint.add(mat, true, kind == "opaque")
	return _looks[kind]
