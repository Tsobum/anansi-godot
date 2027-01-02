class_name Bodies
extends Node3D
## Draws all 3D characters. Everyone with the same look is one draw call; the movements are baked into one picture that the graphics card reads, so that the processor only says where each one stands and what moment of which movement it shows.
## Each frame: begin(), put() for everyone, done().

const FIGURES := "res://assets/figures/"
const LEVELS: Array[String] = ["near", "raid", "far"]
const LOOKS := {"fighter": {"m": ["plate_hero"], "f": ["fighter_2"]}, "archer": {"m": ["archer"], "f": ["archer_2"]}, "knight": {"m": ["knight_2"], "f": ["knight"]},
	"cleric": {"m": ["cleric_3"], "f": ["cleric", "cleric_2", "cleric_mail"]}, "mage": {"m": ["mage_2"], "f": ["mage"]}, "astrologer": {"m": ["astrologer_2"], "f": ["astrologer"]},
	"red_wizard": {"m": ["red_wizard_2"], "f": ["red_wizard", "red_wizard_3"]}, "thief": {"m": ["thief_2"], "f": ["thief"]}, "assassin": {"m": ["assassin_2"], "f": ["assassin"]},
	"forest_ranger": {"m": ["forest_ranger", "forest_ranger_2"], "f": ["forest_ranger_3"]}, "fire_ranger": {"m": ["fire_ranger"], "f": ["fire_ranger_2"]},
	"arctic_ranger": {"m": ["arctic_ranger_2"], "f": ["arctic_ranger"]}, "druid": {"m": ["druid"], "f": ["druid_2"]}, "pirate": {"m": ["pirate_2"], "f": ["pirate"]},
	"paladin": {"m": ["paladin_3", "paladin_4"], "f": ["paladin", "paladin_2"]}}
const WOMEN: Array[String] = ["Caelen", "Elara", "Fiora", "Helena", "Jora", "Lyra", "Nadia", "Petra", "Sera", "Talia", "Vesper", "Wren"]
const RAIDERS := {"r_ogre": "ogre", "r_hobgoblin": "hobgoblin", "r_goblin": "goblin", "r_zombie": "zombie", "r_skeleton": "skeleton", "r_troll": "troll", "r_fire_giant": "fire_giant", "r_stone_giant": "stone_giant", "r_half_giant": "half_giant"}      ## these dress by chance
const BOSSES := {"boss_frost_giant": "frost_giant", "boss_chana": "storm_giant", "boss_artur": "death_knight_2", "boss_ursula": "death_knight", "boss_wyvern_rider": "wyvern", "boss_manticore": "manticore", "boss_kosmik": "kosmik", "boss_purger": "purger", "boss_waffy": "waffy", "boss_minotaur": "minotaur", "boss_skadi": "skadi", "boss_boa": "medusa", "boss_dark_lich": "lich", "boss_dark_lich_r": "lich_2", "r_dire_wolf": "dire_wolf", "pet_dire_wolf": "dire_wolf", "r_giant_scorpion": "scorpion", "pet_scorpion": "scorpion~fire", "boss_shadow_feral": "shadow_feral", "boss_gus": "minotaur~gus", "boss_sith": "shadow_feral~sith", "boss_rathloz": "wyvern~rathloz", "boss_gored": "manticore~gored", "boss_ymir": "frost_giant~ymir"}
const BEASTS := {"shadow_feral": "beast", "wyvern": "wyvern", "manticore": "manticore", "kosmik": "kosmik", "purger": "purger", "waffy": "waffy", "scorpion": "scorpion", "dire_wolf": "dire_wolf"}      ## no human shape: how each one moves (in the place of weapons)
## The bosses of cycle 3 are those of cycle 1 in other colours (#466): "minotaur~gus". Hue (1 = once round), how colourful, how light; after their old pictures.
const RECOLOURS := {"gus": [-0.08, 1.5, 0.95], "sith": [0.2, 0.8, 1.0], "rathloz": [0.41, 2.6, 0.95], "gored": [0.31, 1.0, 0.85], "ymir": [0.12, 1.1, 1.25]}
const DYED := {"fire": Color(0.66, 0.10, 0.05, 0.82)}      ## others are dyed: the Fire Ranger's scorpion is red (#471)
const BEAST_FILES := {"beast": "beasts/beasts.glb", "wyvern": "beasts/wyvern.glb", "manticore": "beasts/manticore.glb", "kosmik": "beasts/kosmik.glb", "purger": "beasts/purger.glb", "waffy": "beasts/waffy.glb", "scorpion": "beasts/scorpion.glb", "dire_wolf": "beasts/dire_wolf.glb"}      ## each way to move has a skeleton of its own
const DRESSES := 6      ## how many different outfits walk about for each kind of raider; the first is as the owner drew him
const HIGH := 1.6       ## a model's height
const STRIKES: Array[String] = ["strike_1", "strike_2", "strike_3"]
## What a weapon of the game looks like (#375: few shapes), by its family, else by its type.
const SHAPES := {"wpn_flamberge": "great_sword", "wpn_short_sword": "leaf_blade", "wpn_iron_sword": "arming_sword", "wpn_steel_blade": "offset_sword", "wpn_rapier": "arming_sword", "wpn_cutlass": "cutlass", "wpn_scimitar": "scimitar",
	"wpn_katana": "kriegmesser", "wpn_daito": "kriegmesser", "wpn_wakizashi": "kriegmesser", "wpn_ninjato": "kriegmesser", "wpn_knife": "kukri", "wpn_dagger": "dagger", "wpn_mace_sun": "war_hammer", "wpn_hammer": "double_hammer", "wpn_morningstar": "spiked_club",
	"wpn_war_club": "macuahuitl", "wpn_great_axe": "double_axe", "wpn_spear": "spear", "wpn_lance": "flared_spear", "wpn_trident": "pitchfork", "wpn_halberd": "halberd", "wpn_oak_staff": "wizard_staff", "wpn_crystal_rod": "wizard_staff",
	"wpn_bow": "bow", "wpn_long_bow": "bow", "wpn_crossbow": "crossbow",
	"One-handed Sword": "arming_sword", "One-handed Mace / Flail": "war_hammer", "Dagger": "dagger", "Two-handed Weapon": "great_sword", "Katana": "kriegmesser", "Staff": "wizard_staff", "Bow": "bow", "Fist Weapons": ""}
## What they carry before they own a weapon.
const FIRST := {"fighter": "arming_sword", "knight": "great_sword", "paladin": "great_sword", "cleric": "war_hammer", "mage": "wizard_staff", "astrologer": "wizard_staff", "red_wizard": "wizard_staff", "druid": "wizard_staff",
	"thief": "dagger", "assassin": "kukri", "pirate": "cutlass", "archer": "bow", "forest_ranger": "bow", "fire_ranger": "bow", "arctic_ranger": "bow"}
const PAIRS: Array[String] = ["thief", "assassin"]      ## one blade in each hand
## How a shape is held; all others as a blade.
const HELD := {"great_sword": "heavy", "double_axe": "heavy", "macuahuitl": "heavy", "double_hammer": "blade", "spear": "pole", "flared_spear": "pole", "pitchfork": "pole", "halberd": "pole", "wizard_staff": "staff", "bow": "bow", "crossbow": "crossbow"}
const HITS := {"": STRIKES, "blade": STRIKES, "heavy": STRIKES, "pair": ["strike_1", "strike_4", "strike_2", "strike_4", "strike_3"], "pole": ["thrust"], "staff": ["cast"], "bow": ["shoot"], "crossbow": ["bolt"], "beast": ["beast_strike_1", "beast_strike_2"], "wyvern": ["wyvern_strike_1", "wyvern_strike_2"], "manticore": ["manticore_strike_1", "manticore_strike_2"], "kosmik": ["kosmik_strike_1", "kosmik_strike_2"], "purger": ["purger_strike_1", "purger_strike_2"], "waffy": ["waffy_strike_1", "waffy_strike_2"], "scorpion": ["scorpion_strike_1", "scorpion_strike_2"], "dire_wolf": ["dire_wolf_strike_1", "dire_wolf_strike_2"]}
const ONCE := {"hurt": ["hurt_1", "hurt_2"], "fall": ["fall_1", "fall_2"], "call": ["call"], "slump": ["fall_coil"]}      ## played once, whatever they hold; who has fallen stays down. Beasts have one of their own for each. "call": a boss uses its power; "slump": how Medusa falls, whose coil stays on the ground
const FPS := 30.0
const COLUMN := 2048     ## rows of movements below each other in the picture of all poses; further ones stand in the next column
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
	var arms: Array = NONE      ## how the weapon is held, what is in the right hand, what in the left

const NONE := ["", "", ""]

class Group:
	var multi: MultiMesh
	var buffer := PackedFloat32Array()
	var used := 0
	var weapon := false

static var _box: Wardrobe
static var _files := {}       ## model file -> {bytes, json, mesh by name}
static var _clips := {}       ## movement -> [first row, rows]
static var _rows := 0
static var _poses: ImageTexture
static var _wide := 0      ## width of one column of that picture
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

## What a hero holds: how, in the right hand, in the left. `gear`: what they own, by slot.
static func arms_of(class_id: String, gear: Dictionary = {}) -> Array:
	var shape: String = FIRST.get(class_id, "")
	var left := ""
	if gear.has(Item.WEAPON):
		var it: Item = gear[Item.WEAPON]
		shape = SHAPES.get(it.family, SHAPES.get(it.type, shape))
	var held: String = HELD.get(shape, "blade" if shape != "" else "")
	if held == "blade":
		var other: Item = gear.get(Item.OFF_HAND)
		if other != null:
			left = SHAPES.get(other.family, SHAPES.get(other.type, ""))
		elif class_id in PAIRS:
			left = shape
		if left != "":
			held = "pair"
	return [held, shape, left]

static func pieces_of(look: String) -> Dictionary:
	var all := _pieces_of(look if look.get_slice("~", 1) in DYED else plain(look))
	for slot: String in all.keys():      # swords painted on the back: now they are held
		if slot == "sword" or all[slot].shape in ["back-great_sword", "back-hip_sword"]:
			all.erase(slot)
	return all

static func _pieces_of(look: String) -> Dictionary:
	if is_beast(look):
		return {"body": {"shape": "body-" + plain(look), "paint": plain(look), "dye": DYED.get(look.get_slice("~", 1) if look.contains("~") else "", Color(0, 0, 0, 0))}}
	if look.contains("#"):
		var skin := look.get_slice("#", 0)
		var n := int(look.get_slice("#", 1))
		return wardrobe().raider(skin) if n == 0 else wardrobe().random_raider(skin, n)
	return wardrobe().hero(look) if look in wardrobe().hero_names() else wardrobe().raider(look)

## A model and movements of its own.
static func is_beast(look: String) -> bool:
	return plain(look) in BEASTS

## The look without its other colours.
static func plain(look: String) -> String:
	return look.get_slice("~", 0)

static func paws(look: String) -> Array:
	return [BEASTS[plain(look)], "", ""]

static func is_raider(look: String) -> bool:
	return plain(look).get_slice("#", 0) in wardrobe().raider_names()

# ---------- every frame ----------

func begin() -> void:
	triangles = 0
	drawn = 0
	_loaded = false
	for g: Group in _groups.values():
		g.buffer.clear()
	_sides.clear()
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		_eye = cam.global_position
		_scale_px = get_viewport().get_visible_rect().size.y * get_viewport().get_screen_transform().get_scale().y / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
		for p in cam.get_frustum():
			_sides.append(p)

## How long a movement takes, in seconds.
static func length(clip: String) -> float:
	if _clips.is_empty():
		_bake()
	return (int(_clips[clip][1]) - 1) / FPS

## Moves on: what it wants to do now, how fast (1 = as recorded) and where it looks.
func step(a: Act, raider: bool, want: String, pace: float, face: Vector2, delta: float, n: int) -> void:
	if _clips.is_empty():
		_bake()
	a.t += delta * pace
	var held: String = a.arms[0]
	var hits: Array = HITS[held]
	var once := ONCE.has(want)
	if once:
		var some: Array = ONCE[want] if held not in BEAST_FILES else [held + "_" + want]
		want = a.clip if a.clip in some else some[posmod(n, some.size())]
	elif want == "strike":
		want = a.clip if a.clip in hits and a.t * FPS < _clips[a.clip][1] - 1 else hits[posmod(n + int(a.t * 7.0), hits.size())]
		if want == a.clip and a.t * FPS >= _clips[want][1] - 1:
			a.t = 0.0
	elif held != "":
		want = ("pole" if held == "staff" else held) + "_" + want
	if want != a.clip:
		a.old = a.row
		a.left = BLEND if a.clip != "" else 0.0
		a.t = fposmod(n * 0.37, 1.0) if a.clip == "" else 0.0
		a.clip = want
	a.left = maxf(0.0, a.left - delta)
	var clip: Array = _clips[want]
	var at := int(a.t * FPS)
	at = mini(at, int(clip[1]) - 1) if once else at % (int(clip[1]) - 1)
	a.row = clip[0] + at + (_rows if raider else 0)
	var yaw := atan2(face.x, face.y)
	a.yaw = yaw if a.yaw == INF else lerp_angle(a.yaw, yaw, 1.0 - exp(-12.0 * delta))

## plain: always the lightest model, however close, for the many who only follow.
func put(look: String, a: Act, at: Vector3, tall: float, tint: float, lying := false, plain := false) -> void:
	for p in _sides:
		if p.distance_to(at) > tall * 1.6:
			return
	var px := tall * _scale_px / maxf(0.1, _eye.distance_to(at))
	var level := 2 if plain else 1 if _scale_px == 0.0 else 0 if px > 150.0 else 1 if px > 48.0 else 2
	var turn := Basis(Vector3.UP, a.yaw)
	if lying:
		turn = turn * Basis(Vector3.RIGHT, -PI * 0.5)
		at.y += 0.16 * tall
	turn = turn.scaled(Vector3.ONE * tall / HIGH)
	var x := turn.x
	var y := turn.y
	var z := turn.z
	var one := PackedFloat32Array([x.x, y.x, z.x, at.x, x.y, y.y, z.y, at.y, x.z, y.z, z.z, at.z, a.row, a.old, a.left / BLEND, tint])
	_group(look, level).buffer.append_array(one)
	if a.arms[1] != "":      # weapons follow the same bones, so they take the same place
		_group("right:" + a.arms[1], level).buffer.append_array(one)
	if a.arms[2] != "":
		_group("left:" + a.arms[2], level).buffer.append_array(one)

func done() -> void:
	for g: Group in _groups.values():
		g.used = g.buffer.size() / 16
		if g.used > g.multi.instance_count:
			g.multi.instance_count = nearest_po2(g.used)
		g.multi.visible_instance_count = g.used
		if g.used > 0:
			g.buffer.resize(g.multi.instance_count * 16)
			g.multi.buffer = g.buffer
			drawn += 0 if g.weapon else g.used
			triangles += g.used * int(g.multi.mesh.get_meta("triangles"))

# ---------- looks ----------

func _group(look: String, level: int) -> Group:
	var key := "%s/%d" % [look, level]
	if not _groups.has(key):
		if level == 0 and not look.contains(":") and not _sheets.has(_sheet_key(look, 0)):      # big sheets one at a time, so that zooming in never stutters
			if _loaded:
				return _group(look, 1)
			_loaded = true
		var g := Group.new()
		g.weapon = look.contains(":")
		g.multi = MultiMesh.new()
		g.multi.transform_format = MultiMesh.TRANSFORM_3D
		g.multi.use_custom_data = true
		g.multi.mesh = weapon_mesh(look.get_slice(":", 1), look.begins_with("left"), level) if g.weapon else mesh_of(look, level)
		g.multi.instance_count = 8
		g.multi.visible_instance_count = 0
		g.multi.custom_aabb = AABB(Vector3(-10, -5, -10), Vector3(120, 30, 120))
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

## The sheet of all headgear (or weapons), as a stack of one.
static func _gear(level: int, which := "headgear") -> Texture2DArray:
	var key := which + "/" + LEVELS[level]
	if not _sheets.has(key):
		var tex := Texture2DArray.new()
		tex.create_from_images([_picture("fighter", which, level)])
		_sheets[key] = tex
	return _sheets[key]

static func _picture(look: String, who: String, level: int) -> Image:
	var img := Image.new()
	img.load_webp_from_buffer(FileAccess.get_file_as_bytes(FIGURES + ("beasts/" if is_beast(look) else "raiders/" if is_raider(look) else "shared/") + who + "_" + LEVELS[level] + ".webp"))
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return img

## All pieces of a look as one mesh.
static func mesh_of(look: String, level: int) -> ArrayMesh:
	if _clips.is_empty():
		_bake()
	var file: String = BEAST_FILES[BEASTS[plain(look)]] if is_beast(look) else "raiders/humanoid.glb" if is_raider(look) else "shared/shared_heroes.glb"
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
	var mesh := _finish(arrays, flags, level, _stack(look, level), _gear(level))
	if look.contains("~") and not look.get_slice("~", 1) in DYED:
		var c: Array = RECOLOURS[look.get_slice("~", 1)]
		(mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("recolour", Vector3(c[0], c[1], c[2]))
	return mesh

## A weapon as a mesh that follows the hand. All are made for the right hand, the bow for the left; the other hand's is its mirror image.
static func weapon_mesh(shape: String, left: bool, level: int) -> ArrayMesh:
	if _clips.is_empty():
		_bake()
	var m := _mesh("shared/weapons.glb", shape + "_" + LEVELS[level])
	var spots: PackedVector3Array = m.spots
	var normals: PackedVector3Array = m.normals
	var joints: PackedByteArray = m.joints
	var ways: PackedFloat32Array = m.ways
	var index: PackedInt32Array = m.index
	var uv2 := PackedVector2Array()
	for i in spots.size():
		uv2.append(Vector2(-1, m.shade[i * 4] / 255.0))
	if left:
		var hand := _bone("Hand.L")
		for i in spots.size():
			spots[i].x = -spots[i].x
			normals[i].x = -normals[i].x
			ways[i * 4] = -ways[i * 4]
			joints[i * 4] = hand
	else:
		for i in range(0, index.size(), 3):
			var k := index[i + 1]
			index[i + 1] = index[i + 2]
			index[i + 2] = k
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = spots
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = m.uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_CUSTOM0] = joints
	arrays[Mesh.ARRAY_CUSTOM1] = m.shares
	arrays[Mesh.ARRAY_INDEX] = index
	var flags := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	var dyes := PackedByteArray()
	dyes.resize(spots.size() * 4)
	arrays[Mesh.ARRAY_CUSTOM3] = dyes
	flags |= Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT
	if level == 0:
		arrays[Mesh.ARRAY_CUSTOM2] = ways
		flags |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
	return _finish(arrays, flags, level, _gear(level, "weapons"), _gear(level, "weapons"))

static func _finish(arrays: Array, flags: int, level: int, paint: Texture2DArray, gear: Texture2DArray) -> ArrayMesh:
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	mesh.set_meta("triangles", index.size() / 3)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://game/shaders/body.gdshader")
	mat.set_shader_parameter("poses", _poses)
	mat.set_shader_parameter("poses_wide", _wide)
	mat.set_shader_parameter("paint", paint)
	mat.set_shader_parameter("gear", gear)
	if level == 0:
		var ink := ShaderMaterial.new()
		ink.shader = preload("res://game/shaders/body_ink.gdshader")
		ink.set_shader_parameter("poses", _poses)
		ink.set_shader_parameter("poses_wide", _wide)
		ink.set_shader_parameter("paint", paint)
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

static func _bone(name_: String) -> int:
	var nodes: Array = _open("hero_moves.glb").json.nodes
	for i in nodes.size():
		if nodes[i].name == name_:
			return i
	return -1

## Every moment of every movement as places of the bones: a row for each, first on the heroes' skeleton, then on the raiders' (only the movements they use).
## Two more bones for bows: the middle of the string, which goes to the right hand while the bow is drawn, and the arrow, which is only there then.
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
	var common := 0
	for clip in ["idle", "walk"] + STRIKES + ONCE.hurt + ONCE.fall + ONCE.call + ONCE.slump:
		common = maxi(common, int(_clips[clip][0]) + int(_clips[clip][1]))
	var beast := _rows + common
	var more_rows := 0
	for file: String in BEAST_FILES.values():
		var wild := _open(file)
		for a: Dictionary in wild.json.animations:
			more_rows += int(wild.json.accessors[int(a.samplers[0].output)].count)
	out.resize((beast + more_rows) * (bones + 2) * 12)
	var more: Dictionary = f.json.extras
	var grip_l := Vector3(more.grip_l[0], more.grip_l[1], more.grip_l[2])
	var grip_r := Vector3(more.grip_r[0], more.grip_r[1], more.grip_r[2])
	var left := _bone("Hand.L")
	var right := _bone("Hand.R")
	var nock := Vector3(more.nock[0], more.nock[1], more.nock[2])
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
			if o >= _rows * (bones + 2) * 12 and int(_clips[clip][0]) >= common:
				continue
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
				var hand := Transform3D(now[left].basis, now[left] * -home[left])
				var drawn_: bool = clip == "shoot" and more.drawn[t] > 0
				var nocked := Transform3D(now[right].basis, now[right] * -home[right]) * grip_r
				var string := hand
				var arrow := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), nocked)
				if drawn_:
					string.origin += nocked - hand * nock
					arrow.basis = Basis.looking_at(hand * grip_l - nocked, Vector3.UP, true)
				for w: Transform3D in [string, arrow]:
					for axis in 3:
						out[o] = w.basis.x[axis]
						out[o + 1] = w.basis.y[axis]
						out[o + 2] = w.basis.z[axis]
						out[o + 3] = w.origin[axis]
						o += 4
	var row := beast
	for file: String in BEAST_FILES.values():
		row = _bake_beasts(file, out, row, (bones + 2) * 12)
	_wide = (bones + 2) * 3
	var all := beast + more_rows
	var long := Image.create_from_data(_wide, all, false, Image.FORMAT_RGBAF, out.to_byte_array())
	var columns := ceili(all / float(COLUMN))
	var picture := Image.create_empty(_wide * columns, COLUMN, false, Image.FORMAT_RGBAF)
	for i in columns:
		picture.blit_rect(long, Rect2i(0, i * COLUMN, _wide, mini(COLUMN, all - i * COLUMN)), Vector2i(i * _wide, 0))
	_poses = ImageTexture.create_from_image(picture)

## Where a row of movements begins in the picture of all poses.
static func place_of(row: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(row / COLUMN * _wide, row % COLUMN)

## The movements of one kind of beast on its own skeleton (up to 24 bones), in the rows after all others. Returns the next free row.
static func _bake_beasts(file: String, out: PackedFloat32Array, row: int, wide: int) -> int:
	var f := _open(file)
	var nodes: Array = f.json.nodes
	var rest: Array[Vector3] = []
	var home: Array[Vector3] = []
	var from: Array[int] = []
	for n: Dictionary in nodes:
		if n.has("translation"):
			rest.append(Vector3(n.translation[0], n.translation[1], n.translation[2]))
			from.append(-1)
	for i in rest.size():
		for k: float in nodes[i].get("children", []):
			from[int(k)] = i
	for i in rest.size():      # parents come first in the file
		home.append(rest[i] + (home[from[i]] if from[i] >= 0 else Vector3.ZERO))
	for a: Dictionary in f.json.animations:
		var turns := {}
		var hips := PackedVector3Array()
		for ch: Dictionary in a.channels:
			var values := _part(f, a.samplers[int(ch.sampler)].output)
			if ch.target.path == "rotation":
				turns[int(ch.target.node)] = values.to_vector4_array()
			else:
				hips = values.to_vector3_array()
		_clips[a.name] = [row, hips.size()]
		for t in hips.size():
			var now: Array[Transform3D] = []
			for i in rest.size():
				var v: Vector4 = turns[i][t]
				var mine := Transform3D(Basis(Quaternion(v.x, v.y, v.z, v.w).normalized()), hips[t] if i == 0 else rest[i])
				now.append(now[from[i]] * mine if from[i] >= 0 else mine)
				var b := now[i].basis
				var w := now[i] * -home[i]
				for axis in 3:
					var o := row * wide + (i * 3 + axis) * 4
					out[o] = b.x[axis]
					out[o + 1] = b.y[axis]
					out[o + 2] = b.z[axis]
					out[o + 3] = w[axis]
			row += 1
	return row
