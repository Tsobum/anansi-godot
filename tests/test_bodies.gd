extends GutTest
## 3D characters in the game: every look can be built at every distance, movements run on, and everyone in a raid is drawn once.

func after_each() -> void:
	Bodies.flat = false

func test_every_look_has_a_mesh() -> void:
	var looks: Array[String] = ["frost_giant"]
	for c: String in Bodies.LOOKS:
		looks.append_array(Bodies.LOOKS[c].m + Bodies.LOOKS[c].f)
	for skin in ["ogre", "hobgoblin"]:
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
	assert_eq(Bodies.look_of("boss_frost_giant", "", 4), "frost_giant")
	assert_eq(Bodies.look_of("r_ogre", "", 0), "ogre#0")
	assert_eq(Bodies.look_of("r_goblin", "", 0), "", "no model yet: the picture stays")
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
