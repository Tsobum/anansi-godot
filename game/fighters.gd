class_name Fighters
extends RefCounted
## STAND-INS, FOR TESTS ONLY: the owner is changing the design of the heroes (2026-12-30), so the game itself never shows these.
## Heroes as 3D figures (tools/figures/): which classes have one, their materials, and how one figure is written into a crowd's
## buffer. No skeletons: the movements are baked into a small picture that the shader reads.

static var on := false ## only the raid test turns this on, and off again when it closes

const WHO := {"druid": "moves", "fighter": "moves_right", "mage": "moves_right"} ## class -> its movements
const MOVES := [[0, 32], [32, 24], [56, 20]] ## idle, walk, attack: first line, number of lines; as in tools/figures/moves.gd
const FLOATS := 20 ## 12 transform, 4 colour, 4 custom
const FAR := 26.0 ## camera distance from which the simple figure is enough
const TALL := 1.15

static var _materials := {}

static func has(id: String) -> bool:
	return on and WHO.has(id)

static func mesh(id: String, distance: float) -> Mesh:
	return load("res://assets/figures/%s_%s.res" % [id, "far" if distance > FAR else "near"])

static func material(id: String) -> ShaderMaterial:
	if not _materials.has(id):
		var moves: Texture2D = load("res://assets/figures/%s.res" % WHO[id])
		var m := ShaderMaterial.new()
		m.shader = preload("res://game/shaders/fighter.gdshader")
		m.set_shader_parameter("moves", moves)
		m.set_shader_parameter("paint", load("res://assets/figures/%s.png" % id))
		m.set_shader_parameter("wet", true)
		m.set_shader_parameter("fine", false)
		m.set_shader_parameter("wash", preload("res://assets/paint/wash.png"))
		var ink := ShaderMaterial.new()
		ink.shader = preload("res://game/shaders/fighter_ink.gdshader")
		ink.set_shader_parameter("moves", moves)
		m.next_pass = ink
		_materials[id] = m
	return _materials[id]

static func node(id: String, n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh(id, 0.0)
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(-10, -5, -10), Vector3(120, 30, 120))
	var out := MultiMeshInstance3D.new()
	out.multimesh = mm
	out.material_override = material(id)
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return out

## move: 0 idle, 1 walk, 2 attack. o: where in the buffer. face: where it looks on the ground.
static func write(buf: PackedFloat32Array, o: int, at: Vector3, face: Vector2, size: float, move: int, time: float, tint: float) -> void:
	var f := (face.normalized() if face.length_squared() > 0.0001 else Vector2(0, 1)) * TALL * size
	buf[o] = f.y
	buf[o + 1] = 0.0
	buf[o + 2] = f.x
	buf[o + 3] = at.x
	buf[o + 4] = 0.0
	buf[o + 5] = TALL * size
	buf[o + 6] = 0.0
	buf[o + 7] = at.y
	buf[o + 8] = -f.x
	buf[o + 9] = 0.0
	buf[o + 10] = f.y
	buf[o + 11] = at.z
	for i in 4:
		buf[o + 12 + i] = 1.0
	var line: Array = MOVES[move]
	var t := fposmod(time * 24.0, line[1])
	buf[o + 16] = line[0] + int(t)
	buf[o + 17] = line[0] + (int(t) + 1) % int(line[1])
	buf[o + 18] = fmod(t, 1.0)
	buf[o + 19] = tint
