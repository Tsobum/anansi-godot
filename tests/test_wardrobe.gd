extends GutTest
## Swapping gear and hair: every piece must exist as a model and be painted on the sheet it names.

var box := Wardrobe.new()
var shapes := {}      # model file -> names of its nodes

func before_all() -> void:
	for file: String in [Wardrobe.HEROES + "shared_heroes.glb", Wardrobe.RAIDERS + "humanoid.glb", Wardrobe.HEROES + "headgear.glb"]:
		var bytes := FileAccess.get_file_as_bytes(file)
		var json: Dictionary = JSON.parse_string(bytes.slice(20, 20 + bytes.decode_u32(12)).get_string_from_utf8())
		shapes["headgear" if file.ends_with("headgear.glb") else file.get_base_dir() + "/"] = json.nodes.map(func(n: Dictionary) -> String: return n.name)

func _check(look: Dictionary, folder: String, owners: Callable) -> void:
	for slot: String in look:
		var one: Dictionary = look[slot]
		if one.paint == "headgear":
			for level: String in ["near", "raid", "far"]:
				assert_true(one.shape + "_" + level in shapes.headgear, one.shape)
			continue
		for level: String in ["near", "raid", "far"]:
			if level != "far" or slot in ["body", "head", "hair", "cape"]:      # small pieces may be left out from afar
				assert_true(one.shape + "_" + level in shapes[folder], "%s_%s is a model" % [one.shape, level])
			assert_file_exists(folder + one.paint + "_" + level + ".webp")
		assert_true(one.shape in owners.call(one.paint).values().map(func(p: Dictionary) -> String: return p.shape), "%s is painted for %s" % [one.shape, one.paint])

func test_own_looks() -> void:
	for who: String in box.hero_names():
		_check(box.hero(who), Wardrobe.HEROES, box.hero)
	for who: String in box.raider_names():
		_check(box.raider(who), Wardrobe.RAIDERS, box.raider)
	assert_has(box.raider("hobgoblin"), "hair")
	assert_has(box.raider("orc"), "collar")

func test_hair() -> void:
	var before := box.hero("paladin_2")
	var after := box.with_hair(before, "thief", Color.RED)
	assert_eq(after.hair.paint, "thief")
	assert_eq(after.hair.dye, Color.RED)
	assert_eq(before.hair.paint, "paladin_2", "the look given stays as it was")
	assert_eq(after.body, before.body)
	assert_eq(box.with_hair(box.hero("red_wizard_2"), "thief"), box.hero("red_wizard_2"), "bald stays bald")
	assert_false("plate_hero" in box.hair_styles(), "open on top: only under a helmet")
	assert_true("plate_hero" in box.hair_styles(true))
	for style in box.hair_styles() + box.hair_styles(true):
		_check(box.with_hair(before, style), Wardrobe.HEROES, box.hero)

func test_raiders_by_chance() -> void:
	var seen := {}
	for skin: String in box.raider_names():
		for i in 40:
			var look := box.random_raider(skin, i)
			seen[JSON.stringify(look)] = true
			assert_eq(look, box.random_raider(skin, i), "same seed, same look")
			assert_true(look.has("chest") and look.has("cloth"))
			assert_eq(look.head.paint, skin)
			if look.chest.paint == "ogre":
				assert_eq(skin, "ogre", "no blue chest on another skin")
			_check(look, Wardrobe.RAIDERS, box.raider)
	assert_gt(seen.size(), 100)

func test_take_off() -> void:
	var look := box.with_piece(box.raider("orc"), "helmet", [])
	assert_false(look.has("helmet"))
	look = box.with_piece(look, "helmet", box.raider_pieces("helmet", "orc")[1])
	assert_eq(look.helmet.paint, "hobgoblin")
