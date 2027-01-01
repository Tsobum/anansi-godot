class_name Figures
extends Node3D
## Draws every fighter: one MultiMesh (one draw call) per character sheet, moved smoothly between sim ticks.
## Uses the PixelLab sheets of the HTML build as they are (5 drawn headings, west side mirrored).

const ATLAS := "res://assets/pix/"
const FLOATS := 16 ## 12 transform + 4 custom
const HEIGHTS := {"boss_goblin_king": 3.0, "r_ogre": 1.65, "r_troll": 1.75}
const ANIMS: Array[String] = ["idle", "walk", "attack"]
const HEADINGS: Array[String] = ["S", "SE", "E", "NE", "N"]

class Sheet:
	var ids: PackedInt32Array
	var buffer: PackedFloat32Array
	var multi: MultiMesh
	var frames: Array[PackedVector2Array] = [] ## [anim * 5 + heading] -> uv of each frame

static var _meta: Dictionary

var battle: StressBattle
var _sheets: Array[Sheet] = []
var _shadow: MultiMesh
var _shadow_buf: PackedFloat32Array
var _bodies: Bodies
var _looks: PackedStringArray ## for each fighter, "" = only a picture
var _acts: Array[Bodies.Act] = []
var _last := 0.0

func show_battle(b: StressBattle) -> void:
	battle = b
	for c in get_children():
		c.queue_free()
	_sheets.clear()
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string(ATLAS + "meta.json"))
	var groups := {}
	_bodies = Bodies.new()
	add_child(_bodies)
	_looks.resize(b.count)
	_acts.clear()
	for i in b.count:
		_looks[i] = Bodies.look_of(b.sprite[i], "Wren" if i % 2 == 0 else "Bram", i)
		_acts.append(Bodies.Act.new())
		if Bodies.LOOKS.has(b.sprite[i]):
			_acts[i].arms = Bodies.arms_of(b.sprite[i])
		if _looks[i] != "":
			continue
		if not groups.has(b.sprite[i]):
			groups[b.sprite[i]] = PackedInt32Array()
		groups[b.sprite[i]].append(i)
	for key: String in groups:
		_sheets.append(_make_sheet(key, groups[key]))
	_make_shadows()

func _make_sheet(key: String, ids: PackedInt32Array) -> Sheet:
	var m: Dictionary = _meta[key]
	var tex := Crowd.sheet_texture(key)
	var px := tex.get_size()
	var s := Sheet.new()
	s.ids = ids
	for anim in ANIMS:
		var set_: Dictionary = m.a.get(anim, m.a.walk)
		for h in HEADINGS:
			var uv := PackedVector2Array()
			for f: Array in set_[h]:
				uv.append(Vector2(f[0], f[1]) / px)
			s.frames.append(uv)
	var tall: float = HEIGHTS.get(key, 1.15)
	var scale_px := tall / (float(m.foot) - float(m.top))
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://game/shaders/figure.gdshader")
	mat.set_shader_parameter("atlas", tex)
	mat.set_shader_parameter("atlas_px", px)
	mat.set_shader_parameter("cell_uv", Vector2(m.cw, m.ch) / px)
	mat.set_shader_parameter("size", Vector2(m.cw, m.ch) * scale_px)
	mat.set_shader_parameter("foot", float(m.foot) / float(m.ch))
	var quad := QuadMesh.new()
	quad.material = mat
	s.multi = _multi(quad, ids.size(), true)
	s.buffer = _blank(ids.size(), FLOATS)
	return s

func _make_shadows() -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 0.30
	disc.bottom_radius = 0.30
	disc.height = 0.01
	disc.radial_segments = 8
	disc.rings = 0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0, 0, 0, 0.32)
	disc.material = mat
	_shadow = _multi(disc, battle.count, false)
	_shadow_buf = _blank(battle.count, 12)

func _multi(mesh: Mesh, n: int, custom: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = custom
	mm.mesh = mesh
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(0, -5, 0), Vector3(battle.town.n, 20, battle.town.n))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mm

func _blank(n: int, stride: int) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(n * stride)
	for i in n:
		buf[i * stride] = 1.0
		buf[i * stride + 5] = 1.0
		buf[i * stride + 10] = 1.0
	return buf

## alpha: how far between the last two sim ticks; yaw: camera heading; units off = realm view
func draw(alpha: float, time: float, yaw: float, units: bool) -> void:
	var b := battle
	for s in _sheets:
		var buf := s.buffer
		for n in s.ids.size():
			var i := s.ids[n]
			var o := n * FLOATS
			if b.down[i] > 0.0 or (not units and b.kind[i] == StressBattle.UNIT):
				buf[o + 7] = -1000.0
				_shadow_buf[i * 12 + 7] = -1000.0
				continue
			var p := b.prev[i].lerp(b.pos[i], alpha)
			var h := lerpf(b.prev_height[i], b.height[i], alpha)
			buf[o + 3] = p.x
			buf[o + 7] = h
			buf[o + 11] = p.y
			_shadow_buf[i * 12 + 3] = p.x
			_shadow_buf[i * 12 + 7] = h + 0.03
			_shadow_buf[i * 12 + 11] = p.y
			# heading seen from the camera: 0 = toward us (S), 4 = away (N), clockwise
			var octant := wrapi(roundi((PI * 0.5 - b.face[i].angle() - yaw) / (PI * 0.25)), 0, 8)
			var mirrored := octant > 4
			var act := b.acting[i]
			var uv := s.frames[act * 5 + (8 - octant if mirrored else octant)]
			var cell := uv[int(time * (6.0 if act == 0 else 11.0) + i * 0.37) % uv.size()]
			buf[o + 12] = cell.x
			buf[o + 13] = cell.y
			buf[o + 14] = 1.0 if mirrored else 0.0
			buf[o + 15] = 1.0 if b.enraged and b.kind[i] == StressBattle.BOSS else 0.0
		s.multi.buffer = buf
	var delta := clampf(time - _last, 0.0, 0.1)
	_last = time
	_bodies.begin()
	for i in b.count:
		if _looks[i] == "":
			continue
		if b.down[i] > 0.0 or (not units and b.kind[i] == StressBattle.UNIT):
			_shadow_buf[i * 12 + 7] = -1000.0
			continue
		var p := b.prev[i].lerp(b.pos[i], alpha)
		var h := lerpf(b.prev_height[i], b.height[i], alpha)
		_shadow_buf[i * 12 + 3] = p.x
		_shadow_buf[i * 12 + 7] = h + 0.03
		_shadow_buf[i * 12 + 11] = p.y
		var act := b.acting[i]
		_bodies.step(_acts[i], Bodies.is_raider(_looks[i]), ["idle", "walk", "strike"][act], 1.5, b.face[i], delta, i)
		_bodies.put(_looks[i], _acts[i], Vector3(p.x, h, p.y), HEIGHTS.get(b.sprite[i], 1.15), 0.0)
	_bodies.done()
	_shadow.buffer = _shadow_buf
