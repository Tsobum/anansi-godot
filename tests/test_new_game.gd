extends GutTest
## A new Godot game: rules the HTML game doesn't have (real building sizes, races) and the player's orders.

var data: MasterData

func before_all() -> void:
	data = MasterData.new()

func _run(c: Campaign, ticks: int) -> void:
	var until := c.ticks + ticks
	while c.ticks < until and not c.over and not c.won:
		c.frame(0.05)

func test_same_seed_same_game() -> void:
	var a := Campaign.new_game(data, 7)
	var b := Campaign.new_game(data, 7)
	_run(a, 16)
	_run(b, 16)
	assert_eq([a.gold, a.food, a.wave, a.rng.state], [b.gold, b.food, b.wave, b.rng.state])
	assert_ne(Campaign.new_game(data, 8).rng.state, Campaign.new_game(data, 7).rng.state)

func test_the_two_starters_win_the_first_raid_alone() -> void: # owner rule
	for s in 12:
		var c := Campaign.new_game(data, 100 + s)
		var guard := 0
		while c.raids_survived == 0 and not c.over and guard < 12000:
			c.frame(0.05)
			guard += 1
		assert_eq([c.raids_survived, c.over], [1, false], "seed %d" % (100 + s))

func test_buildings_use_their_real_size() -> void:
	var c := Campaign.new_game(data, 3)
	c.field.trees.clear()
	c.gold = 100000
	assert_eq(c.footprint("inn"), Vector2i(2, 2))
	var inn := c.build("inn", Vector2i(20, 20))
	assert_not_null(inn)
	assert_eq(c.why_not("farm", Vector2i(21, 21)), "occupied")
	assert_eq(c.why_not("farm", Vector2i(22, 20)), "")
	assert_eq(c.why_not("inn", Vector2i(13, 13)), "monolith")
	assert_eq(c.why_not("inn", Vector2i(31, 5)), "outside")
	assert_eq(c.why_not("mine", Vector2i(5, 5)), "needs_rock")
	assert_eq(c.why_not("farm", c.rocks[0]), "rock")
	assert_eq(c.why_not("mine", c.rocks[0]), "", "a Mine fits on its rock")
	assert_true(c.move(inn, Vector2i(21, 21)), "a building may move onto part of its old place")
	assert_eq(inn.rect.position, Vector2i(21, 21))

func test_building_takes_time_and_pays_back_a_fifth() -> void:
	var c := Campaign.new_game(data, 4)
	c.field.trees.clear()
	c.gold = 10000
	var b := c.build("inn", Vector2i(20, 20))
	assert_eq(c.gold, 9500)
	assert_false(b.built)
	assert_false(c.upgrade(b), "not while it is being built")
	for i in 165:
		c.frame(0.05)
	assert_true(b.built)
	assert_true(c.upgrade(b))
	assert_false(c.upgrade(b), "not twice at once")
	for i in 325:
		c.frame(0.05)
	assert_eq(b.tier(), 2)
	var before := c.gold
	assert_true(c.demolish(b))
	assert_eq(c.gold - before, 500, "20% of 500 + 2000")

func test_locked_buildings() -> void:
	var c := Campaign.new_game(data, 5)
	for id: String in ["thieves_guild", "elemental_nexus", "reliquary", "secret_garden", "air_docks", "stables"]:
		assert_false(c.unlocked(id), id)
	assert_true(c.unlocked("temple"))
	c.rank = 3
	assert_true(c.unlocked("thieves_guild"))
	for ranger: String in ["forest_ranger", "fire_ranger", "arctic_ranger"]:
		c.paths = {2: ranger}
		assert_true(c.unlocked("secret_garden"), ranger)

func test_quests_need_the_right_party() -> void:
	var c := Campaign.new_game(data, 6)
	var hard: Dictionary = data.rows("Quests").filter(func(q: Dictionary) -> bool: return q.needs_tank_healer)[0]
	var tank: Array[Hero] = [c.heroes[0]]
	assert_eq(c.quests.report(hard, tank).chance, 0, "no healer, no chance")
	assert_gt(c.quests.report(hard, c.heroes).chance, 0)
	c.heroes[0].status = Hero.Status.SLEEPING
	assert_false(c.quests.send(c.quests.board[0], c.heroes))

func test_new_races_and_buffs_work_in_the_whole_game() -> void:
	var elf := {"id": "test_elf", "effects": "CHA+4; healing+20%"}
	data._rows["Races"].append(elf)
	data._by_id["Races"][elf.id] = elf
	var c := Campaign.new_game(data, 9)
	var books := c.ledger()
	var h := c.heroes[1]
	h.scores[Effect.Stat.CHA] = 10
	h.touch()
	var led := c.squad_cap(h, books)
	var heals := h.healing
	h.set_race("test_elf")
	assert_gt(c.squad_cap(h, books), led, "more Charisma leads more units")
	assert_almost_eq(h.healing, heals * 1.2, 1e-9)
	c.field.party.add(Effect.new(Effect.Stat.COMMAND, Effect.Op.ADD, 3.0, Effect.Kind.JOB, "test banner")) # a job that helps everybody
	assert_eq(c.squad_cap(c.heroes[0], books) - 1 - c.heroes[0].command, 0)
	assert_gt(c.heroes[0].command, 3)

func test_hungry_towns_hire_nobody() -> void:
	var c := Campaign.new_game(data, 10)
	c.gold = 5000
	c.food = 0
	assert_false(c.hire(c.tavern[0]))
	c.food = 100
	var price := c.hire_price(c.tavern[0])
	assert_true(c.hire(c.tavern[0]))
	assert_eq(c.gold, 5000 - price)
	assert_eq(c.heroes.size(), 3)

func test_titles() -> void:
	var c := Campaign.new_game(data, 11)
	assert_eq(c.title(), "Baron")
	c.rank = 8
	assert_eq(c.title(), "Emperor")
	var seen: Array[String] = []
	for n in range(2, 12):
		c.cycle = n
		seen.append(c.title())
	assert_eq(seen[0], "Seer Emperor")
	assert_eq(seen.slice(6), ["Archmagi Emperor", "Alderman", "Councillor", "Councillor"] as Array[String])
	c.cycle = 8
	assert_eq(c.title(true), "Amagi E")
