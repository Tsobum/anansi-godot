class_name Bars
extends MultiMeshInstance3D
## Many small bars in one draw call: begin(), add() for each, done().

var _used := 0

func setup(most: int) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 0.13)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://game/shaders/bar.gdshader")
	mat.render_priority = 5
	quad.material = mat
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = most
	multimesh.visible_instance_count = 0
	multimesh.custom_aabb = AABB(Vector3(-50, -5, -50), Vector3(200, 40, 200))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func begin() -> void:
	_used = 0

func add(at: Vector3, full: float, col: Color, size := 0.8) -> void:
	if _used >= multimesh.instance_count:
		return
	multimesh.set_instance_transform(_used, Transform3D(Basis.from_scale(Vector3(size, 1.0, 1.0)), at))
	multimesh.set_instance_custom_data(_used, Color(col, clampf(full, 0.0, 1.0)))
	_used += 1

func done() -> void:
	multimesh.visible_instance_count = _used
