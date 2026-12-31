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

## Stands on feet of its own, without ground or base (granaries). What lies around it follows the land: four spots, each lifted
## to the ground under it.
static func stands_free(m: Mesh) -> bool:
	return m.has_meta("free")

const SPOTS: Array[Vector2] = [Vector2(-0.6, -0.6), Vector2(0.6, -0.6), Vector2(0.6, 0.6), Vector2(-0.6, 0.6)] ## in tiles from the middle; steps 1 to 4 of the kit

## Heights of the four spots against the building's own.
static func spots(centre: Vector2, height: float, ground: Callable, turn := 0.0) -> Color:
	var h := SPOTS.map(func(p: Vector2) -> float: return ground.call(centre + p.rotated(-turn)) - height)
	return Color(h[0], h[1], h[2], h[3])

const STEPS: Array[float] = [-1.0, -0.325, 0.1125, 0.55, 1.0] ## where the steps begin and end, in tiles from the middle; same as in FarmParts

## How a terraced building lies on the land: [turn, heights of the four steps above the middle]. Its front looks downhill,
## unless the player turned it by `more`.
static func lay(centre: Vector2, ground: Callable, more := 0.0) -> Array:
	var mid: float = ground.call(centre)
	var fall := Vector2(ground.call(centre + Vector2.LEFT) - ground.call(centre + Vector2.RIGHT), ground.call(centre + Vector2.UP) - ground.call(centre + Vector2.DOWN))
	var turn := 0.0
	if fall.length() > 0.06:
		turn = PI * 0.5 * roundf(atan2(fall.x, fall.y) / (PI * 0.5))
	turn += more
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

## Stone base for a building on a slope. Under a finished model it follows the model's own outline, round or slanting;
## only the simple models, which are square themselves, get a square one.
static func plinth(size: Vector2i, building: ArrayMesh = null) -> ArrayMesh:
	var key: Variant = building if building != null and building.has_meta("mid") else size
	if not _plinths.has(key):
		var x := size.x * 0.5 - 0.02
		var z := size.y * 0.5 - 0.02
		var line := PackedVector2Array([Vector2(-x, z), Vector2(x, z), Vector2(x, -z), Vector2(-x, -z)])
		var from := 0.0 # height of its top
		if key is ArrayMesh:
			from = -0.23 # finished models reach into the ground themselves; the extra stone starts where they end
			var foot := outline(building)
			if foot.size() > 2:
				for i in foot.size():
					foot[i] *= 0.992 # just behind the model's own walls, so that the two don't flicker
				line = foot
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var add := func(p: Vector3, n: Vector3, uv: Vector2, layer: int) -> void:
			st.set_normal(n)
			st.set_color(Color(0.80, 0.78, 0.74, 0.95))
			st.set_uv(uv)
			st.set_uv2(Vector2(layer, 0))
			st.add_vertex(p)
		if Geometry2D.is_polygon_clockwise(line): # seen from above with z downwards
			line.reverse()
		var along := 0.0
		for i in line.size():
			var p := line[i]
			var q := line[(i + 1) % line.size()]
			var n := Vector3(q.y - p.y, 0, p.x - q.x).normalized()
			var next := along + p.distance_to(q) * 4.0
			var a := [Vector3(p.x, from, p.y), Vector3(q.x, from, q.y), Vector3(q.x, -2.6, q.y), Vector3(p.x, -2.6, p.y)]
			var uv := [Vector2(along, 0), Vector2(next, 0), Vector2(next, 10.4), Vector2(along, 10.4)]
			for k: int in ([0, 1, 2, 0, 2, 3] if (a[1] - a[0]).cross(a[2] - a[0]).dot(n) < 0.0 else [0, 2, 1, 0, 3, 2]):
				add.call(a[k], n, uv[k], 2)
			along = next
		var top := Geometry2D.triangulate_polygon(line)
		for i in range(0, top.size(), 3):
			var t := [line[top[i]], line[top[i + 1]], line[top[i + 2]]]
			if (t[1] - t[0]).cross(t[2] - t[0]) < 0.0: # clockwise from above
				t.reverse()
			for v: Vector2 in t:
				add.call(Vector3(v.x, from, v.y), Vector3.UP, v * 4.0, 5)
		var m := st.commit()
		m.surface_set_material(0, _look("opaque distant"))
		m.set_meta("plinth", true)
		_plinths[key] = m
	return _plinths[key]

## The line around everything of a model that goes into the ground.
static func outline(m: ArrayMesh) -> PackedVector2Array:
	var foot := PackedVector2Array()
	for i in m.get_surface_count():
		for v: Vector3 in m.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			if v.y < -0.12:
				foot.append(Vector2(v.x, v.z))
	var hull := Geometry2D.convex_hull(foot)
	if hull.size() > 1 and hull[0].is_equal_approx(hull[-1]): # the first point comes twice
		hull.remove_at(hull.size() - 1)
	return hull

## Wild trees by kind; each has near, mid and far versions, its own colours and no tint.
const TREES := {"leafy": "wild_tree_1", "leafy2": "wild_tree_2", "leafy3": "wild_tree_3", "pine": "wild_pine_1", "maple": "wild_maple_1", "blossom": "wild_blossom_1",
	"willow": "wild_willow_1", "palm": "wild_palm_1", "birch": "wild_birch_1"}
## How often each kind stands in a mixed wood.
const WOOD: Array[String] = ["leafy", "pine", "leafy2", "leafy3", "pine", "maple", "leafy", "blossom", "pine", "leafy2", "birch", "willow", "palm"]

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
