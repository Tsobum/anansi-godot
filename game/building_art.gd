class_name BuildingArt
extends RefCounted
## Finished building models. A building and tier has one as soon as its two files are in assets/buildings:
## <id>_<tier>_near.res and <id>_<tier>_mid.res (made with tools/fit_building.gd). All share surfaces.png.
## Whatever has no files keeps its simple model from BuildingModels.

const NEAR := 18.0 ## camera distance below which the near version is drawn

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
		_made[key] = near
	return _made[key]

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
