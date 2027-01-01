class_name Bodies
extends Node3D
## Draws all 3D characters. Everyone with the same look is one draw call; the movements are baked into one picture that the graphics card reads, so that the processor only says where each one stands and what moment of which movement it shows.
## Each frame: begin(), put() for everyone, done().

const FIGURES := "res://assets/figures/"
const LEVELS: Array[String] = ["near", "raid", "far"]
const LOOKS := {"fighter": {"m": ["plate_hero"], "f": ["fighter_2"]}, "archer": {"m": ["archer"], "f": ["archer_2"]}, "knight": {"m": ["knight"], "f": ["knight"]},
	"cleric": {"m": ["cleric_3"], "f": ["cleric", "cleric_2", "cleric_mail"]}, "mage": {"m": ["mage_2"], "f": ["mage"]}, "astrologer": {"m": ["astrologer_2"], "f": ["astrologer"]},
	"red_wizard": {"m": ["red_wizard_2"], "f": ["red_wizard", "red_wizard_3"]}, "thief": {"m": ["thief_2"], "f": ["thief"]}, "assassin": {"m": ["assassin_2"], "f": ["assassin"]},
	"forest_ranger": {"m": ["forest_ranger", "forest_ranger_2"], "f": ["forest_ranger_3"]}, "fire_ranger": {"m": ["fire_ranger"], "f": ["fire_ranger_2"]},
	"arctic_ranger": {"m": ["arctic_ranger_2"], "f": ["arctic_ranger"]}, "druid": {"m": ["druid"], "f": ["druid_2"]}, "pirate": {"m": ["pirate_2"], "f": ["pirate"]},
	"paladin": {"m": ["paladin_3", "paladin_4"], "f": ["paladin", "paladin_2"]}}
const WOMEN: Array[String] = ["Caelen", "Elara", "Fiora", "Helena", "Jora", "Lyra", "Nadia", "Petra", "Sera", "Talia", "Vesper", "Wren"]
const RAIDERS := {"r_ogre": "ogre", "r_hobgoblin": "hobgoblin"}      ## these dress by chance
const BOSSES := {"boss_frost_giant": "frost_giant"}
const DRESSES := 6      ## how many different outfits walk about for each kind of raider; the first is as the owner drew him
const HIGH := 1.6       ## a model's height
const STRIKES: Array[String] = ["strike_1", "strike_2", "strike_3"]
const FPS := 30.0
const BLEND := 0.16     ## seconds from one movement into the next

static var flat := false      ## draw the old pictures instead, to compare

## What one character is doing. Whoever draws it keeps this from frame to frame.
class Act:
	var clip := ""
	var t := 0.0
	var row := 0.0
	var old := 0.0
	var left := 0.0
	var yaw := INF

class Group:
	var multi: MultiMesh
	var buffer := PackedFloat32Array()
	var used := 0

static var _box: Wardrobe
static var _files := {}       ## model file -> {bytes, json, mesh by name}
static var _clips := {}       ## movement -> [first row, rows]
static var _rows := 0
static var _poses: ImageTexture
static var _sheets := {}      ## names and level -> Texture2DArray
static var _light := {}       ## piece and sheet -> how light it is painted

var triangles := 0            ## of everyone drawn in this frame
var drawn := 0
var _groups := {}
var _sides: Array[Plane] = []
var _eye := Vector3.ZERO
var _scale_px := 0.0          ## pixels on the screen for one metre, one metre away
var _loaded := false          ## a big sheet was read this frame: the next one waits

static func wardrobe() -> Wardrobe:
	if _box == null:
		_box = Wardrobe.new()
	return _box

## The 3D look for a picture's name, or "" if it has none yet. `who`: the hero's name, `n`: any number that stays the same for this one.
static func look_of(sprite: String, who: String, n: int) -> String:
	if flat:
		return ""
	if LOOKS.has(sprite):
		var some: Array = LOOKS[sprite]["f" if who.get_slice(" ", 0) in WOMEN else "m"]
		return some[posmod(n, some.size())]
	if RAIDERS.has(sprite):
		return "%s#%d" % [RAIDERS[sprite], posmod(n, DRESSES)]
	return BOSSES.get(sprite, "")

static func pieces_of(look: String) -> Dictionary:
	if look.contains("#"):
		var skin := look.get_slice("#", 0)
		var n := int(look.get_slice("#", 1))
		return wardrobe().raider(skin) if n == 0 else wardrobe().random_raider(skin, n)
	return wardrobe().hero(look) if look in wardrobe().hero_names() else wardrobe().raider(look)

static func is_raider(look: String) -> bool:
	return look.get_slice("#", 0) in wardrobe().raider_names()

# ---------- every frame ----------

func begin() -> void:
	triangles = 0
	drawn = 0
	_loaded = false
	for g: Group in _groups.values():
		g.used = 0
	_sides.clear()
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		_eye = cam.global_position
		_scale_px = get_viewport().get_visible_rect().size.y * get_viewport().get_screen_transform().get_scale().y / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
		for p in cam.get_frustum():
			_sides.append(p)

## Moves on: what it wants to do now, how fast (1 = as recorded) and where it looks.
func step(a: Act, raider: bool, want: String, pace: float, face: Vector2, delta: float, n: int) -> void:
	if _clips.is_empty():
		_bake()
	a.t += delta * pace
	if want == "strike":
		want = a.clip if a.clip.begins_with("strike") and a.t * FPS < _clips[a.clip][1] - 1 else STRIKES[posmod(n + int(a.t * 7.0), 3)]
		if want == a.clip and a.t * FPS >= _clips[want][1] - 1:
			a.t = 0.0
	if want != a.clip:
		a.old = a.row
		a.left = BLEND if a.clip != "" else 0.0
		a.t = 0.0 if want.begins_with("strike") else fposmod(n * 0.37, 1.0) if a.clip == "" else 0.0
		a.clip = want
	a.left = maxf(0.0, a.left - delta)
	var clip: Array = _clips[want]
	a.row = clip[0] + int(a.t * FPS) % (int(clip[1]) - 1) + (_rows if raider else 0)
	var yaw := atan2(face.x, face.y)
	a.yaw = yaw if a.yaw == INF else lerp_angle(a.yaw, yaw, 1.0 - exp(-12.0 * delta))

func put(look: String, a: Act, at: Vector3, tall: float, tint: float, lying := false) -> void:
	for p in _sides:
		if p.distance_to(at) > tall * 1.6:
			return
	var px := tall * _scale_px / maxf(0.1, _eye.distance_to(at))
	var level := 1 if _scale_px == 0.0 else 0 if px > 150.0 else 1 if px > 48.0 else 2
	var g := _group(look, level)
	if g.used >= g.multi.instance_count:
		g.multi.instance_count *= 2
		g.buffer.resize(g.multi.instance_count * 16)
	var o := g.used * 16
	g.used += 1
	var turn := Basis(Vector3.UP, a.yaw)
	if lying:
		turn = turn * Basis(Vector3.RIGHT, -PI * 0.5)
		at.y += 0.16 * tall
	turn = turn.scaled(Vector3.ONE * tall / HIGH)
	var buf := g.buffer
	buf[o] = turn.x.x
	buf[o + 1] = turn.y.x
	buf[o + 2] = turn.z.x
	buf[o + 3] = at.x
	buf[o + 4] = turn.x.y
	buf[o + 5] = turn.y.y
	buf[o + 6] = turn.z.y
	buf[o + 7] = at.y
	buf[o + 8] = turn.x.z
	buf[o + 9] = turn.y.z
	buf[o + 10] = turn.z.z
	buf[o + 11] = at.z
	buf[o + 12] = a.row
	buf[o + 13] = a.old
	buf[o + 14] = a.left / BLEND
	buf[o + 15] = tint

func done() -> void:
	for g: Group in _groups.values():
		g.multi.visible_instance_count = g.used
		if g.used > 0:
			g.multi.buffer = g.buffer
			drawn += g.used
			triangles += g.used * int(g.multi.mesh.get_meta("triangles"))

# ---------- looks ----------

func _group(look: String, level: int) -> Group:
	var key := "%s/%d" % [look, level]
	if not _groups.has(key):
		if level == 0 and not _sheets.has(_sheet_key(look, 0)):      # big sheets one at a time, so that zooming in never stutters
			if _loaded:
				return _group(look, 1)
			_loaded = true
		var g := Group.new()
		g.multi = MultiMesh.new()
		g.multi.transform_format = MultiMesh.TRANSFORM_3D
		g.multi.use_custom_data = true
		g.multi.mesh = mesh_of(look, level)
		g.multi.instance_count = 8
		g.multi.visible_instance_count = 0
		g.multi.custom_aabb = AABB(Vector3(-10, -5, -10), Vector3(120, 30, 120))
		g.buffer.resize(8 * 16)
		var node := MultiMeshInstance3D.new()
		node.multimesh = g.multi
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_groups[key] = g
	return _groups[key]

static func _names(look: String) -> Array[String]:
	var out: Array[String] = []
	var pieces := pieces_of(look)
	for slot: String in pieces:
		if not pieces[slot].paint in out and pieces[slot].paint != "headgear":
			out.append(pieces[slot].paint)
	if look.contains("#"):      # all who dress by chance share one stack of sheets
		out.assign(wardrobe().common_raiders())
	return out

static func _sheet_key(look: String, level: int) -> String:
	return ",".join(_names(look)) + "/" + LEVELS[level]

static func _stack(look: String, level: int) -> Texture2DArray:
	var key := _sheet_key(look, level)
	if not _sheets.has(key):
		var all: Array[Image] = []
		for who in _names(look):
			all.append(_picture(look, who, level))
		var tex := Texture2DArray.new()
		tex.create_from_images(all)
		_sheets[key] = tex
	return _sheets[key]

## The sheet of all headgear, as a stack of one.
static func _gear(level: int) -> Texture2DArray:
	var key := "headgear/" + LEVELS[level]
	if not _sheets.has(key):
		var tex := Texture2DArray.new()
		tex.create_from_images([_picture("fighter", "headgear", level)])
		_sheets[key] = tex
	return _sheets[key]

static func _picture(look: String, who: String, level: int) -> Image:
	var img := Image.new()
	img.load_webp_from_buffer(FileAccess.get_file_as_bytes(FIGURES + ("raiders/" if is_raider(look) else "shared/") + who + "_" + LEVELS[level] + ".webp"))
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return img

## All pieces of a look as one mesh.
static func mesh_of(look: String, level: int) -> ArrayMesh:
	if _clips.is_empty():
		_bake()
	var file := "raiders/humanoid.glb" if is_raider(look) else "shared/shared_heroes.glb"
	var names := _names(look)
	var spots := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var dyes := PackedByteArray()
	var joints := PackedByteArray()
	var shares := PackedFloat32Array()
	var ways := PackedFloat32Array()
	var index := PackedInt32Array()
	var pieces := pieces_of(look)
	for slot: String in pieces:
		var one: Dictionary = pieces[slot]
		var worn: bool = one.paint == "headgear"
		var m := _mesh("shared/headgear.glb" if worn else file, one.shape + "_" + LEVELS[level])
		if m.is_empty():      # small pieces are left out from afar
			continue
		var first := spots.size()
		var n: int = m.spots.size()
		spots.append_array(m.spots)
		normals.append_array(m.normals)
		uv.append_array(m.uv)
		joints.append_array(m.joints)
		shares.append_array(m.shares)
		ways.append_array(m.ways)
		if worn:
			var shade: PackedByteArray = m.shade
			for i in n:
				uv2.append(Vector2(-1, shade[i * 4] / 255.0))
		var mark := PackedVector2Array()
		mark.resize(0 if worn else n)
		mark.fill(Vector2(names.find(one.paint), _lightness(look, one, m) if one.dye.a > 0.0 else 1.0))
		uv2.append_array(mark)
		var c := PackedInt32Array()
		c.resize(n)
		c.fill((one.dye as Color).to_abgr32())
		dyes.append_array(c.to_byte_array())
		var ix: PackedInt32Array = m.index
		for i in range(0, ix.size(), 3):      # the other way round than in the file
			index.append_array([first + ix[i], first + ix[i + 2], first + ix[i + 1]])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = spots
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_CUSTOM0] = joints
	arrays[Mesh.ARRAY_CUSTOM1] = shares
	arrays[Mesh.ARRAY_CUSTOM3] = dyes
	var flags := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT)
	if level == 0:
		arrays[Mesh.ARRAY_CUSTOM2] = ways
		flags |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	mesh.set_meta("triangles", index.size() / 3)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://game/shaders/body.gdshader")
	mat.set_shader_parameter("poses", _poses)
	mat.set_shader_parameter("paint", _stack(look, level))
	mat.set_shader_parameter("gear", _gear(level))
	if level == 0:
		var ink := ShaderMaterial.new()
		ink.shader = preload("res://game/shaders/body_ink.gdshader")
		ink.set_shader_parameter("poses", _poses)
		ink.set_shader_parameter("paint", _stack(look, level))
		mat.next_pass = ink
	mesh.surface_set_material(0, mat)
	return mesh

## How light a piece is painted on average, so that a dye looks the same on dark and on bright gear.
static func _lightness(look: String, one: Dictionary, m: Dictionary) -> float:
	var key: String = one.shape + "@" + one.paint
	if not _light.has(key):
		var img := _picture(look, one.paint, 2)
		img.clear_mipmaps()
		var size := Vector2(img.get_size())
		var sum := 0.0
		var n := 0
		for p: Vector2 in m.uv:
			var c := img.get_pixelv(Vector2i((p * size).clamp(Vector2.ZERO, size - Vector2.ONE)))
			if c.a > 0.5:
				sum += c.r * 0.3 + c.g * 0.59 + c.b * 0.11
				n += 1
		_light[key] = sum / maxi(n, 1)
	return _light[key]

# ---------- files ----------

static func _open(file: String) -> Dictionary:
	if not _files.has(file):
		var all := FileAccess.get_file_as_bytes(FIGURES + file)
		var n := all.decode_u32(12)
		var json: Dictionary = JSON.parse_string(all.slice(20, 20 + n).get_string_from_utf8())
		var at := {}
		for m: Dictionary in json.get("meshes", []):
			at[m.name] = m.primitives[0]
		_files[file] = {"bytes": all.slice(28 + n), "json": json, "at": at}
	return _files[file]

static func _part(f: Dictionary, which: float) -> PackedByteArray:
	var v: Dictionary = f.json.bufferViews[int(f.json.accessors[int(which)].bufferView)]
	return (f.bytes as PackedByteArray).slice(int(v.byteOffset), int(v.byteOffset) + int(v.byteLength))

static func _mesh(file: String, name_: String) -> Dictionary:
	var f := _open(file)
	if not f.at.has(name_):
		return {}
	var p: Dictionary = f.at[name_]
	var at: Dictionary = p.attributes
	var short := _part(f, p.indices)
	var index := PackedInt32Array()
	index.resize(short.size() / 2)
	for i in index.size():
		index[i] = short.decode_u16(i * 2)
	return {"spots": _part(f, at.POSITION).to_vector3_array(), "normals": _part(f, at.NORMAL).to_vector3_array(), "uv": _part(f, at.TEXCOORD_0).to_vector2_array(),
		"joints": _part(f, at.JOINTS_0), "shares": _part(f, at.WEIGHTS_0).to_float32_array(), "ways": _part(f, at.TANGENT).to_float32_array(), "shade": _part(f, at.COLOR_0), "index": index}

## Every moment of every movement as places of the bones: a row for each, first on the heroes' skeleton, then on the raiders'.
static func _bake() -> void:
	var f := _open("hero_moves.glb")
	var bones := 0
	for n: Dictionary in f.json.nodes:
		if n.has("translation"):
			bones += 1
	var turns := {}      # movement -> for each bone its turns
	var hips := {}
	_rows = 0
	for a: Dictionary in f.json.animations:
		var q: Array[PackedVector4Array] = []
		q.resize(bones)
		for ch: Dictionary in a.channels:
			var values := _part(f, a.samplers[int(ch.sampler)].output)
			if ch.target.path == "rotation":
				q[int(ch.target.node)] = values.to_vector4_array()
			else:
				hips[a.name] = values.to_vector3_array()
		turns[a.name] = q
		_clips[a.name] = [_rows, q[0].size()]
		_rows += q[0].size()
	var out := PackedFloat32Array()
	out.resize(_rows * 2 * bones * 12)
	var o := 0
	for file: String in ["shared/shared_heroes.glb", "raiders/humanoid.glb"]:
		var nodes: Array = _open(file).json.nodes
		var rest: Array[Vector3] = []
		var from: Array[int] = []
		rest.resize(bones)
		from.resize(bones)
		from.fill(-1)
		for i in bones:
			rest[i] = Vector3(nodes[i].translation[0], nodes[i].translation[1], nodes[i].translation[2])
			for k: float in nodes[i].get("children", []):
				from[int(k)] = i
		var home: Array[Vector3] = []
		for i in bones:
			home.append(rest[i] + (home[from[i]] if from[i] >= 0 else Vector3.ZERO))
		var now: Array[Transform3D] = []
		now.resize(bones)
		for clip: String in _clips:
			for t in int(_clips[clip][1]):
				for i in bones:
					var v: Vector4 = turns[clip][i][t]
					var mine := Transform3D(Basis(Quaternion(v.x, v.y, v.z, v.w).normalized()), hips[clip][t] if i == 0 else rest[i])
					now[i] = now[from[i]] * mine if from[i] >= 0 else mine
					var b := now[i].basis
					var w := now[i] * -home[i]
					for axis in 3:
						out[o] = b.x[axis]
						out[o + 1] = b.y[axis]
						out[o + 2] = b.z[axis]
						out[o + 3] = w[axis]
						o += 4
	_poses = ImageTexture.create_from_image(Image.create_from_data(bones * 3, _rows * 2, false, Image.FORMAT_RGBAF, out.to_byte_array()))
