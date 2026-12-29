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
			near = _dress(load(path % "near"))
			near.set_meta("mid", _dress(load(path % "mid")))
			if ResourceLoader.exists(path % "far"):
				near.set_meta("far", _dress(load(path % "far")))
		_made[key] = near
	return _made[key]

## The version of a finished model to draw at this camera distance.
static func version(near: ArrayMesh, distance: float) -> ArrayMesh:
	if distance < NEAR:
		return near
	return near.get_meta("far") if distance >= FAR and near.has_meta("far") else near.get_meta("mid")

static func is_art(m: Mesh) -> bool:
	return m.has_meta("mid")

static func _dress(m: ArrayMesh) -> ArrayMesh:
	for s in m.get_surface_count():
		m.surface_set_material(s, _look(m.surface_get_name(s)))
	return m

static func _look(kind: String) -> ShaderMaterial:
	if not _looks.has(kind):
		var mat := ShaderMaterial.new()
		mat.shader = load("res://game/shaders/art_%s.gdshader" % kind)
		mat.set_shader_parameter("surfaces", load("res://assets/buildings/surfaces.png"))
		_looks[kind] = mat
	return _looks[kind]
