extends GutTest

func _battle(rule: EnemyPaths.Rule, close_gaps := false, heroes := 40, raiders := 150) -> StressBattle:
	var data := MasterData.new()
	var town := StressTown.build(data, 100, rule, 3)
	if close_gaps:
		for k in range(39, 62):
			for p in [Vector2i(k, 39), Vector2i(k, 60), Vector2i(39, k), Vector2i(60, k)]:
				town.place("wall", Town.Kind.WALL, Rect2i(p, Vector2i.ONE), 40)
	var sizes := PackedInt32Array()
	for h in heroes:
		sizes.append(24 if h % 4 == 0 else 6)
	return StressBattle.new(data, town, TerrainGen.new(100, 3), rule, heroes, sizes, raiders, 9)

func test_counts_and_maze_is_open_for_every_raider() -> void:
	var b := _battle(EnemyPaths.Rule.MAZE)
	assert_eq(b.count, 40 + 300 + 150 + 1)
	for x in 3:
		assert_true(b.paths.route.reachable(int(b._gates[x].x), int(b._gates[x].y)))
	assert_gt(b.route_length(b._gates[0]), 150.0, "the maze is long")
	for i in 400:
		b.tick()
	assert_gt(b.kills, 0)
	assert_eq(b.breaches, 0, "an open maze is never broken into")
	assert_false(b.enraged)

func test_boxed_in_town_is_breached() -> void:
	var b := _battle(EnemyPaths.Rule.MAZE, true)
	assert_false(b.paths.route.reachable(1, 50))
	for i in 800:
		b.tick()
	assert_gt(b.breaches, 0)

func test_boxed_in_boss_enrages_and_needs_3_seconds_per_wall() -> void:
	var b := _battle(EnemyPaths.Rule.MAZE, true, 0, 0)
	b.pos[0] = Vector2(37.5, 50.5)
	var atk := b.atk[0]
	var began := -1
	for i in 400:
		b.hp[0] = b.max_hp[0]
		b.tick()
		if began < 0 and b.enraged:
			began = i
			assert_almost_eq(b.atk[0], atk * 2.0, 0.01, "double damage")
			b.atk[0] = 100000.0
		if b.breaches > 0:
			assert_almost_eq((i - began) * StressBattle.DT, 3.0, 0.15, "however strong, a full wall takes 3 s")
			break
	assert_true(b.enraged)
	assert_eq(b.breaches, 1)

func test_beeline_razes_buildings() -> void:
	var b := _battle(EnemyPaths.Rule.BEELINE)
	for i in 600:
		b.tick()
	assert_gt(b.breaches, 0)

func test_same_seed_same_battle() -> void:
	var a := _battle(EnemyPaths.Rule.MAZE)
	var b := _battle(EnemyPaths.Rule.MAZE)
	for i in 200:
		a.tick()
		b.tick()
	assert_eq(a.pos, b.pos)
	assert_eq(a.hp, b.hp)
