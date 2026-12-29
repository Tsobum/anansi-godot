class_name Paint
extends RefCounted
## The watercolour look of buildings, land and trees (shaders/wash.gdshaderinc). Can be turned off, to compare looks and speed.

static var on := true
static var _known: Array[Array] = [] ## [weak material, uses the texture sheet, has an ink outline]
static var _ink: ShaderMaterial

static func add(mat: ShaderMaterial, sheet := false, outline := false) -> void:
	_known = _known.filter(func(k: Array) -> bool: return (k[0] as WeakRef).get_ref() != null)
	_known.append([weakref(mat), sheet, outline])
	_apply(_known[-1])

static func turn(to: bool) -> void:
	on = to
	for k in _known:
		_apply(k)

static func _apply(k: Array) -> void:
	var mat: ShaderMaterial = (k[0] as WeakRef).get_ref()
	if mat == null:
		return
	mat.set_shader_parameter("wet", on)
	mat.set_shader_parameter("wash", load("res://assets/paint/wash.png") if on else null)
	if k[1]:
		mat.set_shader_parameter("surfaces", load("res://assets/buildings/surfaces_wet.png" if on else "res://assets/buildings/surfaces.png"))
	if k[2]:
		mat.next_pass = _outline() if on else null

static func _outline() -> ShaderMaterial:
	if _ink == null:
		_ink = ShaderMaterial.new()
		_ink.shader = load("res://game/shaders/ink.gdshader")
	return _ink
