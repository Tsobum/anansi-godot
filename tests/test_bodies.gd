extends GutTest
## 3D characters in the game: every look can be built at every distance, movements run on, and everyone in a raid is drawn once.

func after_each() -> void:
	Bodies.flat = false

func test_every_look_has_a_mesh() -> void:
	var looks: Array[String] = ["shadow_feral", "wyvern", "manticore", "kosmik", "purger", "waffy", "scorpion", "scorpion~fire", "dire_wolf", "knight_2", "frost_giant", "storm_giant", "death_knight", "death_knight_2", "lich", "lich_2", "minotaur", "skadi", "medusa"]
	for c: String in Bodies.LOOKS:
		looks.append_array(Bodies.LOOKS[c].m + Bodies.LOOKS[c].f)
	for skin in ["ogre", "hobgoblin", "goblin", "zombie", "skeleton", "troll", "fire_giant", "stone_giant", "half_giant"]:
		for i in Bodies.DRESSES:
			looks.append("%s#%d" % [skin, i])
	for look in looks:
		var last := 100000
		for level in [0, 1, 2]:
			var n: int = Bodies.mesh_of(look, level).get_meta("triangles")
			assert_between(n, 100, last, "%s at level %d" % [look, level])
			last = n
		assert_lt(Bodies.mesh_of(look, 0).get_meta("triangles"), 3600, look)

func test_names_choose_the_look() -> void:
	assert_eq(Bodies.look_of("mage", "Elara the Keen", 1), "mage")
	assert_eq(Bodies.look_of("mage", "Bram the Keen", 1), "mage_2")
	assert_eq(Bodies.look_of("knight", "Bram the Keen", 1), "knight_2")
	assert_eq(Bodies.look_of("knight", "Elara the Keen", 1), "knight")
	assert_eq(Bodies.look_of("boss_frost_giant", "", 4), "frost_giant")
	assert_eq(Bodies.look_of("boss_chana", "", 4), "storm_giant")
	assert_eq(Bodies.look_of("boss_dark_lich", "", 4), "lich")
	assert_eq(Bodies.look_of("boss_boa", "", 4), "medusa")
	assert_eq(Bodies.look_of("boss_skadi", "", 4), "skadi")
	assert_eq(Bodies.look_of("boss_minotaur", "", 4), "minotaur")
	assert_eq(Bodies.look_of("boss_dark_lich_r", "", 4), "lich_2")
	assert_eq(Bodies.look_of("boss_artur", "", 4), "death_knight_2")
	assert_eq(Bodies.look_of("r_ogre", "", 0), "ogre#0")
	assert_eq(Bodies.look_of("r_goblin", "", 7), "goblin#1")
	for n in Bodies.DRESSES:
		var giant := Bodies.pieces_of("fire_giant#%d" % n)
		assert_eq([giant.helmet.shape, giant.collar.shape], ["helmet-flames", "collar-fire"], "the fire giant keeps his hair and beard in any armour")
		var stone := Bodies.pieces_of("stone_giant#%d" % n)
		assert_eq([stone.helmet.shape, stone.beard.shape], ["helmet-rock", "beard-rock"], "and so does the stone giant")
		assert_eq(Bodies.pieces_of("half_giant#%d" % n).helmet.shape, "helmet-arena", "the half-giant never shows his face")
	assert_eq(Bodies.look_of("r_wood_golem", "", 0), "", "no model yet: the picture stays")
	Bodies.flat = true
	assert_eq(Bodies.look_of("mage", "Elara the Keen", 1), "")

func test_steps_and_strikes() -> void:
	var b: Bodies = autofree(Bodies.new())
	var a := Bodies.Act.new()
	b.step(a, false, "idle", 1.0, Vector2(0, 1), 0.05, 3)
	assert_eq(a.left, 0.0, "nothing to come from")
	b.step(a, false, "walk", 1.0, Vector2(1, 0), 0.05, 3)
	assert_gt(a.left, 0.0, "glides into the next movement")
	var seen := {}
	for i in 200:
		b.step(a, false, "strike", 1.2, Vector2(1, 0), 0.05, 3)
		assert_true(a.clip.begins_with("strike"))
		seen[a.row] = true
	assert_gt(seen.size(), 20, "a strike goes on")
	assert_almost_eq(a.yaw, PI * 0.5, 0.01)
	var high := Bodies.Act.new()
	b.step(high, true, "idle", 1.0, Vector2(0, 1), 0.05, 3)
	assert_gt(high.row, float(Bodies._rows) - 1.0, "raiders have their own skeleton")

func test_hurt_and_fall_play_once() -> void:
	var b: Bodies = autofree(Bodies.new())
	for raider in [false, true]:
		for want in ["hurt", "fall"]:
			var kinds := {}
			for n in 2:
				var a := Bodies.Act.new()
				a.arms = ["bow", "bow", ""]
				var last := -1.0
				for i in 80:
					b.step(a, raider, want, 1.0, Vector2(0, 1), 0.05, n)
					assert_gte(a.row, last, "never starts again")
					last = a.row
				kinds[a.clip] = true
				assert_eq(int(a.row), int(Bodies._clips[a.clip][0]) + int(Bodies._clips[a.clip][1]) - 1 + (Bodies._rows if raider else 0), "stays at its end")
				var hips := Bodies._poses.get_image().get_region(Rect2i(Bodies.place_of(int(a.row)), Vector2i(3, 1)))
				var upright := hips.get_pixel(1, 0).g
				assert_true(upright < 0.5 if want == "fall" else upright > 0.8, "%s: %f" % [a.clip, upright])
			assert_eq(kinds.size(), 2, "not all the same way")

func test_everyone_is_drawn() -> void:
	var b: Bodies = add_child_autofree(Bodies.new())
	b.begin()
	for i in 30:
		var a := Bodies.Act.new()
		b.step(a, false, "walk", 1.0, Vector2(0, 1), 0.05, i)
		b.put("thief" if i % 3 == 0 else "pirate", a, Vector3(i, 0, 0), 1.15, 0.0)
	b.done()
	assert_eq(b.drawn, 30)
	assert_gt(b.triangles, 10000)

func test_weapons_in_hand() -> void:
	var shapes := Bodies.SHAPES.values() + Bodies.FIRST.values()
	for shape: String in shapes:
		if shape == "":
			continue
		for level in [0, 1, 2]:
			assert_between(Bodies.weapon_mesh(shape, false, level).get_meta("triangles"), 10, [401, 101, 61][level], shape)
	for c: String in Bodies.LOOKS:
		assert_ne(Bodies.arms_of(c)[1], "", c + " starts with a weapon")
	assert_eq(Bodies.arms_of("thief"), ["pair", "dagger", "dagger"])
	assert_eq(Bodies.arms_of("archer"), ["bow", "bow", ""])
	var data := MasterData.new()
	for row: Dictionary in data.rows("Equipment"):
		if Item.slot_of(row.equipment_type) == Item.WEAPON:
			assert_has(Bodies.SHAPES, row.equipment_type, row.id)
			if row.kind == "family" and row.equipment_type != "Fist Weapons":
				assert_has(Bodies.SHAPES, row.id)
	assert_eq(Bodies.arms_of("fighter", {Item.WEAPON: Item.new(data, "wpn_halberd")}), ["pole", "halberd", ""])
	assert_eq(Bodies.arms_of("thief", {Item.WEAPON: Item.new(data, "wpn_knife"), Item.OFF_HAND: Item.new(data, "wpn_short_sword")}), ["pair", "kukri", "leaf_blade"])

func test_every_hold_moves() -> void:
	var b: Bodies = add_child_autofree(Bodies.new())
	for held: String in Bodies.HITS:
		var a := Bodies.Act.new()
		a.arms = [held, "arming_sword" if held != "" else "", ""]
		for want in ["idle", "walk", "strike"]:
			b.step(a, false, want, 1.0, Vector2(0, 1), 0.05, 1)
			assert_has(Bodies._clips, a.clip)
			if want == "strike":
				assert_has(Bodies.HITS[held], a.clip)
		b.begin()
		b.put("knight", a, Vector3.ZERO, 1.15, 0.0)
		b.done()
		assert_eq(b.drawn, 1, "a weapon is not a fighter")

func test_the_copies_of_kosmik_look_like_him() -> void:
	var he := Raider.new()
	he.boss = true
	he.boss_id = "kosmik"
	var copy := Raider.new()
	copy.kind = "goblin"
	copy.tag = "copy"
	Crowd._meta = JSON.parse_string(FileAccess.get_file_as_string(Crowd.ATLAS + "meta.json"))
	assert_eq(Crowd.sprite_of(copy), Crowd.sprite_of(he), "the same look")
	assert_eq(Crowd._tall(Crowd.sprite_of(copy)), Crowd._tall(Crowd.sprite_of(he)), "and the same size")
	assert_eq(Bodies.look_of("boss_kosmik", "", 0), "kosmik")
	assert_eq(Bodies.look_of("boss_purger", "", 0), "purger")
	assert_eq(Bodies.look_of("boss_waffy", "", 0), "waffy")

func test_the_rangers_familiars() -> void:
	assert_eq(Bodies.look_of("r_dire_wolf", "", 0), "dire_wolf")
	assert_eq(Bodies.look_of("pet_dire_wolf", "", 0), "dire_wolf")
	assert_eq(Bodies.look_of("r_giant_scorpion", "", 0), "scorpion")
	assert_eq(Bodies.look_of("pet_scorpion", "", 0), "scorpion~fire")
	assert_eq(Bodies.pieces_of("scorpion~fire").body.shape, Bodies.pieces_of("scorpion").body.shape, "one model")
	assert_eq(Bodies.pieces_of("scorpion").body.dye.a, 0.0, "as drawn")
	assert_gt(Bodies.pieces_of("scorpion~fire").body.dye.r, 0.5, "the Fire Ranger's is red")

func test_a_beast_walks_on_its_own_legs() -> void:
	assert_eq(Bodies.look_of("boss_shadow_feral", "", 0), "shadow_feral")
	assert_false(Bodies.is_raider("shadow_feral"), "it wears nothing of theirs")
	var b: Bodies = add_child_autofree(Bodies.new())
	assert_eq(Bodies.look_of("boss_wyvern_rider", "", 0), "wyvern")
	var a := Bodies.Act.new()
	a.arms = Bodies.paws("manticore")
	b.step(a, false, "strike", 1.0, Vector2(0, 1), 0.05, 1)
	assert_true(a.clip.begins_with("manticore_strike"), "it bites or stings")
	a = Bodies.Act.new()
	a.arms = Bodies.paws("wyvern")
	b.step(a, false, "walk", 1.0, Vector2(0, 1), 0.05, 1)
	assert_eq(a.clip, "wyvern_walk", "the Wyvern flies with its rider")
	a = Bodies.Act.new()
	a.arms = Bodies.paws("shadow_feral")
	for want in ["idle", "walk", "strike"]:
		b.step(a, false, want, 1.0, Vector2(0, 1), 0.05, 1)
		assert_true(a.clip.begins_with("beast_"), a.clip)
		var bones := Bodies._poses.get_image().get_region(Rect2i(Bodies.place_of(int(a.row)), Vector2i(63, 1)))
		assert_almost_eq(Vector3(bones.get_pixel(0, 0).r, bones.get_pixel(1, 0).r, bones.get_pixel(2, 0).r).length(), 1.0, 0.01, "its movements are in the picture of poses")
	b.begin()
	b.put("shadow_feral", a, Vector3.ZERO, 3.0, 0.0)
	b.done()
	assert_eq(b.drawn, 1)

func test_the_bosses_of_cycle_3_are_recoloured() -> void:
	var pairs := {"gus": "minotaur", "sith": "shadow_feral", "rathloz": "wyvern", "gored": "manticore", "ymir": "frost_giant"}
	for who: String in pairs:
		var look := Bodies.look_of("boss_" + who, "", 0)
		assert_eq(look, pairs[who] + "~" + who)
		assert_eq(Bodies.is_beast(look), Bodies.is_beast(pairs[who]))
		assert_eq(Bodies.is_raider(look), Bodies.is_raider(pairs[who]))
		var theirs := Bodies.mesh_of(look, 2)
		var first := Bodies.mesh_of(pairs[who], 2)
		assert_eq(theirs.get_meta("triangles"), first.get_meta("triangles"), "the same model")
		var a: ShaderMaterial = theirs.surface_get_material(0)
		var b: ShaderMaterial = first.surface_get_material(0)
		assert_eq(a.get_shader_parameter("paint"), b.get_shader_parameter("paint"), "and the same sheet")
		assert_not_null(a.get_shader_parameter("recolour"), "in other colours")
		assert_null(b.get_shader_parameter("recolour"))

func test_every_boss_is_hurt_calls_and_falls() -> void:
	var b: Bodies = autofree(Bodies.new())
	for look: String in Bodies.BEASTS.keys() + ["lich"]:
		for want in ["hurt", "call", "fall"]:
			var a := Bodies.Act.new()
			if Bodies.is_beast(look):
				a.arms = Bodies.paws(look)
			for i in 80:
				b.step(a, Bodies.is_raider(look), want, 1.0, Vector2(0, 1), 0.05, 1)
			assert_string_contains(a.clip, want)
			if Bodies.is_beast(look):
				assert_eq(a.clip, Bodies.BEASTS[look] + "_" + want)
			assert_eq(int(a.row), int(Bodies._clips[a.clip][0]) + int(Bodies._clips[a.clip][1]) - 1 + (Bodies._rows if Bodies.is_raider(look) else 0), "stays at its end")
			assert_lt(Bodies.place_of(int(a.row)).x, Bodies._poses.get_width())
	var coil := Bodies.Act.new()
	for i in 80:
		b.step(coil, true, "slump", 1.0, Vector2(0, 1), 0.05, 1)
	assert_gt(Bodies._poses.get_image().get_pixelv(Bodies.place_of(int(coil.row)) + Vector2i(1, 0)).g, 0.9, "Medusa's coil stays flat on the ground")
	assert_lte(Bodies._poses.get_height(), 4096, "no phone reads a taller picture for sure")
	assert_lte(Bodies._poses.get_width(), 4096, "nor a wider one")

func test_who_follows_is_always_light() -> void:
	var b: Bodies = add_child_autofree(Bodies.new())
	b.begin()
	b.put("fighter_2", Bodies.Act.new(), Vector3.ZERO, 1.0, 0.0, false, true)
	b.done()
	assert_eq(b.triangles, int(Bodies.mesh_of("fighter_2", 2).get_meta("triangles")))

func test_the_files_of_figures_go_into_the_export_as_they_are() -> void:
	for folder in ["beasts/", "raiders/", "shared/"]:
		for file in DirAccess.get_files_at(Bodies.FIGURES + folder):
			if file.ends_with(".import"):
				assert_string_contains(FileAccess.get_file_as_string(Bodies.FIGURES + folder + file), 'importer="keep"', folder + file + ": Godot would leave the file itself out")
			elif file.get_extension() in ["glb", "webp"]:
				assert_true(FileAccess.file_exists(Bodies.FIGURES + folder + file + ".import"), folder + file + " needs an .import file with keep")
