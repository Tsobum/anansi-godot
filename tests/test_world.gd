extends GutTest

func test_every_v2_tab_loads_and_references_resolve() -> void:
	var d := MasterData.new()
	assert_eq(d.rows("Classes").size(), 29)
	assert_eq(d.rows("Quests").size(), 117)
	assert_eq(float(d.tuning("BREACH_DUR_PER_TILE")), 10.0)
	assert_eq(d.row("Bosses", "goblin_king").name, "Goblin King")

func test_terrain_same_seed_same_land_flat_centre() -> void:
	var a := TerrainGen.new(100, 5)
	assert_eq(a.corner, TerrainGen.new(100, 5).corner)
	assert_ne(a.corner, TerrainGen.new(100, 6).corner)
	assert_almost_eq(a.height_at(50, 50), 0.0, 0.001)

func _roads(n := 40) -> AutoRoads:
	var flat := PackedFloat32Array()
	flat.resize(n * n)
	return AutoRoads.new(Town.new(n), flat)

func test_roads_link_and_share_a_street() -> void:
	var r := _roads()
	var a := r.town.place("farm", Town.Kind.BUILDING, Rect2i(4, 19, 2, 2), 10)
	r.add(a)
	assert_gt(r.links[a.idx].size(), 8)
	var tiles := _count(r)
	var b := r.town.place("farm", Town.Kind.BUILDING, Rect2i(4, 24, 2, 2), 10)
	r.add(b)
	assert_lt(_count(r) - tiles, 8, "the second farm joins the first road")

func test_road_moves_when_built_on_and_goes_when_removed() -> void:
	var r := _roads()
	var a := r.town.place("farm", Town.Kind.BUILDING, Rect2i(4, 19, 2, 2), 10)
	r.add(a)
	var mid: int = r.links[a.idx][5]
	var b := r.town.place("inn", Town.Kind.BUILDING, Rect2i(mid % 40, mid / 40, 1, 1), 10)
	r.add(b)
	assert_eq(r.uses[mid], 0, "no road under a building")
	assert_true(r.links.has(a.idx))
	r.remove(a)
	r.remove(b)
	assert_eq(_count(r), 0)

func _count(r: AutoRoads) -> int:
	var c := 0
	for u in r.uses:
		c += int(u > 0)
	return c

func test_unit_draw_cap() -> void:
	assert_eq(Squads.drawn(5), 5)
	assert_eq(Squads.drawn(12), 12)
	assert_false(Squads.needs_banner(12))
	assert_eq(Squads.drawn(30), 12)
	assert_true(Squads.needs_banner(30))
	assert_almost_eq(Squads.weight(30) * Squads.drawn(30), 30.0, 0.0001, "no unit is lost from the maths")

func test_monsters_tab_agrees_with_the_raid_recipe() -> void:
	var data := MasterData.new()
	for row in data.rows("Monsters"):
		var base: Dictionary = data.raiders["ogre" if row.id == "ogre" else "raider"]
		var v: Dictionary = data.raiders.variants.get(row.id, {})
		assert_eq(int(row.base_hp), Hero._round(float(base.hp) * float(v.get("hp", 1))), row.id)
		assert_eq(int(row.base_atk), Hero._round(float(base.atk) * float(v.get("atk", 1))), row.id)
		assert_eq(int(row.base_armor), int(base.armor) + int(v.get("armor", 0)), row.id)
