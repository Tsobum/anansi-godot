class_name Wardrobe
extends RefCounted
## What a hero or raider wears, piece by piece. A look is a dictionary: slot -> {shape, paint, dye}.
## `shape` is a model in shared_heroes.glb or humanoid.glb, `paint` the character whose sheet colours it, `dye` another colour (alpha: how strongly; none if see-through).
## Every sheet of a kind has the same layout, so any piece can take its paint from any character who has that shape.

const HEROES := "res://assets/figures/shared/"
const RAIDERS := "res://assets/figures/raiders/"
## Hair that stays under a hood or helmet.
const UNDER_HOOD: Array[String] = ["archer", "cleric_2", "forest_ranger", "forest_ranger_3", "red_wizard", "assassin_2", "astrologer", "fire_ranger_2", "plate_hero"]
## Of these, the ones that are open or thin on top: never without a hood.
const ONLY_HOOD: Array[String] = ["archer", "forest_ranger", "assassin_2", "plate_hero"]
const NO_DYE := Color(0, 0, 0, 0)
const METALS: Array[Color] = [NO_DYE, NO_DYE, Color(0.52, 0.31, 0.2, 0.6), Color(0.6, 0.47, 0.25, 0.6), Color(0.25, 0.27, 0.33, 0.7)]     # as painted (twice as often), rust, bronze, dark

var _heroes: Dictionary
var _wears: Dictionary      # hoods, hats, quivers: models of their own that share the sheet "headgear"
var _raiders: Dictionary
var _box: Dictionary      # the raiders' pieces

func _init() -> void:
	_heroes = _json(HEROES + "looks.json")
	_wears = _json(HEROES + "wears.json")
	_raiders = _json(RAIDERS + "looks.json")
	_box = _json(RAIDERS + "wardrobe.json")

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func hero_names() -> Array:
	return _heroes.keys()

func raider_names() -> Array:
	return _raiders.keys()

## The raiders who swap gear with each other; a boss keeps his own.
func common_raiders() -> Array:
	return _box.skins

## As the owner drew them.
func hero(who: String) -> Dictionary:
	var look := _own(_heroes[who], who)
	for shape: String in _wears.get(who, []):
		look[shape.get_slice("-", 0)] = _piece(shape, "headgear")
	return look

func raider(who: String) -> Dictionary:
	return _own(_raiders[who], who)

func _own(shapes: Array, who: String) -> Dictionary:
	var look := {}
	for shape: String in shapes:
		look[_slot(shape, who)] = _piece(shape, who)
	return look

func _piece(shape: String, paint: String, dye := NO_DYE) -> Dictionary:
	return {"shape": shape, "paint": paint, "dye": dye}

## The slot of a shape; for raiders the same shape can be two things (a collar, or hair at the neck).
func _slot(shape: String, who: String) -> String:
	if _raiders.has(who) and not _heroes.has(who):
		for slot: String in _box.pieces:
			for one: Array in _box.pieces[slot]:
				if one[0] == shape and one[1] == who:
					return slot
	return shape.get_slice("-", 0)

## All hair styles that fit: the characters whose hair it is. Under a hood or helmet only the flat ones.
func hair_styles(hooded := false) -> Array[String]:
	var out: Array[String] = []
	for who: String in _heroes:
		if _hair(who) != "" and (who in UNDER_HOOD if hooded else not who in ONLY_HOOD) and not who in ["knight", "cleric_mail"]:     # these two are recolours
			out.append(who)
	return out

func _hair(who: String) -> String:
	for shape: String in _heroes[who]:
		if shape.begins_with("hair-"):
			return shape
	return ""

## The same hero with the hair of `style`, dyed if wanted. Bald heroes have another head, without room for hair: they stay as they are.
func with_hair(look: Dictionary, style: String, dye := NO_DYE) -> Dictionary:
	var shape := _hair(style)
	if shape == "" or not look.has("hair"):
		return look
	var out := look.duplicate(true)
	out.hair = _piece(shape, style, dye)
	return out

## What a raider can wear in a slot: [shape, paint, set]. A bare chest goes only with its own skin.
func raider_pieces(slot: String, skin: String) -> Array:
	return _box.pieces.get(slot, []).filter(func(one: Array) -> bool: return one.size() < 4 or one[3] == skin)

func raider_slots() -> Array:
	return _box.pieces.keys()

## The same raider with another piece in a slot; an empty piece takes it off.
func with_piece(look: Dictionary, slot: String, one: Array, dye := NO_DYE) -> Dictionary:
	var out := look.duplicate(true)
	if one.is_empty():
		out.erase(slot)
	else:
		out[slot] = _piece(one[0], one[1], dye)
	return out

## A raider of this skin in gear by chance; the same seed always gives the same look. Most pieces come from one set, so that they fit together.
func random_raider(skin: String, seed_: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([skin, seed_])
	var main: String = ["bone", "leather", "iron", "rust", "grave", "ember", "stone", "arena"][rng.randi() % 8]
	var metal: Color = METALS[rng.randi() % METALS.size()]
	var own: Array = _box.shapes.get(skin, ["body-humanoid", "head-humanoid"])
	var look := {"body": _piece(own[0], skin), "head": _piece(own[1], skin)}
	const OFTEN := {"chest": 1.0, "cloth": 1.0, "bracer": 0.85, "heavy_bracer": 0.3, "helmet": 0.7, "shoulder": 0.8, "collar": 0.4, "hair": 0.5, "feet": 0.7, "hand": 0.6}
	for slot: String in raider_slots():
		var born := raider_pieces(slot, skin).filter(func(one: Array) -> bool: return one.size() > 3 and slot in ["helmet", "collar", "beard"])
		if not born.is_empty(): # his own hair and beard, or the helmet he never takes off
			look[slot] = _piece(born[0][0], born[0][1], NO_DYE)
			continue
		if rng.randf() > OFTEN.get(slot, 0.5):
			continue
		var all := raider_pieces(slot, skin)
		var fitting := all.filter(func(one: Array) -> bool: return one[2] == main)
		if all.is_empty() or (slot == "hair" and look.has("collar")):
			continue
		var from := fitting if not fitting.is_empty() and rng.randf() < 0.65 else all
		var one: Array = from[rng.randi() % from.size()]
		var bare := one.size() > 3
		look[slot] = _piece(one[0], one[1], NO_DYE if bare or slot in ["cloth", "hair", "bracer", "hand"] or one[1] == "goblin" and slot in ["collar", "feet"] else metal)
	return look
