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

func test_hunger_puts_heroes_to_sleep_until_there_is_food() -> void:
	var c := Campaign.new_game(data, 10)
	c.heroes.append_array(c.tavern.slice(0, 2))
	var all := c.heroes.size()
	for h in c.heroes:
		h.units = 5
	c.heroes[0].status = Hero.Status.SLEEPING # fell in a raid before
	c.heroes[0].hp = 0.0
	c.heroes[1].status = Hero.Status.QUESTING
	var famine := c.ledger()
	famine.food = 0
	famine.upkeep = 1000
	for i in 12:
		c._eat(famine)
	assert_eq(c.heroes.size(), all, "nobody is gone for good")
	assert_eq(c.heroes[0].status, Hero.Status.SLEEPING)
	assert_false(c.heroes[0].famished, "who fell in a raid still waits for a Temple or Cleric")
	assert_eq(c.heroes[1].status, Hero.Status.QUESTING)
	assert_gt(c.heroes[1].hp, 0.0)
	var hungry := c.heroes.slice(2)
	assert_gt(hungry.size(), 0)
	for h: Hero in hungry:
		assert_eq(h.status, Hero.Status.SLEEPING)
		assert_true(h.famished)
		assert_eq(h.units, 1, "units do starve")
	c.food = 5000
	c._eat(c.ledger())
	c._revive_and_heal(c.ledger(), [])
	for h: Hero in hungry:
		assert_eq(h.status, Hero.Status.ACTIVE, "food is back")
		assert_gt(h.hp, 0.0)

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

func test_wheel_sets() -> void:
	var c := Campaign.new_game(data, 21)
	var seen := {}
	for i in 200:
		c.wheel.prizes = []
		var set_ := c.wheel.look()
		assert_eq(set_.size(), 8)
		var ids := set_.map(func(p: Dictionary) -> String: return p.id)
		assert_eq(ids.count("mine"), 1)
		assert_false("beer" in ids, "nothing chosen yet, so no Beer Festival")
		var total := 0.0
		for k in 8:
			total += c.wheel.chance(k)
		assert_almost_eq(total, 1.0, 1e-9)
		assert_almost_eq(c.wheel.chance(ids.find("mine")), 0.03, 1e-9)
		seen[str(set_)] = true
	assert_gt(seen.size(), 150)
	var kept := str(c.wheel.look())
	assert_eq(str(c.wheel.look()), kept, "looking again doesn't draw a better one")
	assert_eq(c.wheel.spins_left(), 1)
	assert_gt(c.wheel.spin(), -1)
	assert_eq(c.wheel.spin(), -1, "one spin per 5 minutes")
	c.played += 300.0
	assert_eq(c.wheel.spins_left(), 1)

func test_wheel_prizes() -> void:
	var c := Campaign.new_game(data, 22)
	c.rank = 8
	c.gold = 0
	c.food = 0
	var cap := c.ledger().food_cap
	c.wheel.give("food", 5000)
	assert_eq([c.food, c.gold], [cap, 5000 - cap])
	c.wheel.give("potions", 9)
	assert_eq(c.potions, 10)
	var party: Array[Hero] = [c.heroes[0]]
	assert_true(c.quests.send(c.quests.board[0], party))
	c.wheel.give("godspeed")
	assert_almost_eq(c.quests.trips[0].progress, float(c.quests.trips[0].quest.duration_ticks) * 0.5, 1e-9)
	c.wheel.give("quests")
	assert_eq(c.quests.trips.size(), 0)
	assert_eq(c.heroes[0].status, Hero.Status.ACTIVE)
	var gold := c.gold
	var b: Town.Building = c.wheel.give("masonry").building
	assert_eq([b.tier(), c.gold, c.refund(b)], [2, gold, 0])
	c.subclass = "paladin"
	c.wheel.give("beer")
	assert_true(c.tavern.any(func(h: Hero) -> bool: return h.class_id == "paladin"))

func test_a_won_rock_always_gets_its_own_tile() -> void:
	var c := Campaign.new_game(data, 23)
	for i in 30:
		c.wheel.give("mine")
	assert_eq(c.rocks.size(), 31)
	for i in 31:
		assert_eq(c.rocks.count(c.rocks[i]), 1)
		assert_eq(c.why_not("mine", c.rocks[i]), "")
	c.field.trees.clear()
	c.real_sizes = false
	for y in 32:
		for x in 32:
			if c.why_not("farm", Vector2i(x, y)) == "":
				c._place("farm", Vector2i(x, y))
	c.wheel.give("mine")
	assert_eq([c.rocks.size(), c.rocks_owed], [31, 1], "a full town: it waits")
	for b in c.town.living():
		if not c._on_lane(b.rect.position):
			c.town.remove(b)
			break
	c.tick()
	assert_eq([c.rocks.size(), c.rocks_owed], [32, 0])

func test_satos_blessings_last_one_minute_of_one_raid() -> void:
	var c := Campaign.new_game(data, 24)
	c.cycle = 2
	c.field.set_cycle(2)
	var h := c.heroes[0]
	h.refresh()
	h.hp = h.max_hp
	var hp := h.max_hp
	var attack := h.attack
	c.wheel.give("satos")
	assert_false(c.wheel.possible("satos"), "not stackable")
	assert_eq(h.max_hp, hp)
	c.start_raid()
	h.refresh()
	assert_eq([h.max_hp, int(h.hp)], [hp + 100, hp + 100])
	h.own.add(Effect.new(Effect.Stat.ATTACK, Effect.Op.ADD, -20.0, Effect.Kind.BUILDING, "test"))
	h.refresh()
	assert_almost_eq(h.attack, attack, 1e-6, "+10 attack per cycle")
	h.own.remove_source("test")
	c.field.party.tick(59.0)
	h.refresh()
	assert_eq(h.max_hp, hp + 100)
	c.field.party.tick(60.0)
	h.refresh()
	assert_eq(h.max_hp, hp)
	c.field.stop()
	c.blessed = true
	c.start_raid()
	c.field.stop()
	c.frame(0.05)
	h.refresh()
	assert_eq(h.max_hp, hp, "ends with the raid")

func test_loot_follows_the_sheet() -> void:
	var c := Campaign.new_game(data, 25)
	var found := 0
	for i in 60:
		found += c.armoury.haul(c.odds("Stronghold 4"), c.heroes, c).filter(func(p: Array) -> bool: return p[0].unique == "").size()
	assert_eq(found, 300, "5 items each time")
	found = 0
	for i in 2000:
		found += c.armoury.haul(c.odds("Quest: Hard"), c.heroes, c, "wpn_iron_sword").size()
	assert_almost_eq(found / 2000.0, 0.6, 0.04)
	var gold := c.gold
	c.armoury.haul(c.odds("Stronghold 1 of the cycle"), [] as Array[Hero], c, "arm_plate")
	assert_gte(c.gold, gold + 60, "nobody to wear it: sold")

func test_jobs_follow_the_sheet() -> void:
	var c := Campaign.new_game(data, 26)
	var by := {}
	for id: String in ["fighter", "archer", "paladin", "thief", "pirate"]:
		by[id] = HeroFactory.roll(data, c.rng, id)
	assert_true(c.can_learn(by.archer, "farm"))
	assert_true(c.can_learn(by.paladin, "forge"), "a Paladin fights as a Fighter")
	assert_false(c.can_learn(by.archer, "forge"))
	assert_true(c.can_learn(by.thief, "thieves_guild"))
	assert_false(c.can_learn(by.pirate, "thieves_guild"), "a signature job")
	assert_false(c.can_learn(by.fighter, "air_docks"))

func test_bigger_map_with_fog_plays_like_the_small_one() -> void:
	for s in 6:
		var c := Campaign.new_game(data, 300 + s, 60)
		assert_eq(c.known_tiles(), 16)
		assert_eq(c.field.reach, 512.0)
		assert_eq(c.why_not("farm", Vector2i(3, 30)), "fog")
		assert_true(c.known(Rect2i(c.rocks[0], Vector2i.ONE)))
		var guard := 0
		while c.raids_survived == 0 and not c.over and guard < 12000:
			c.frame(0.05)
			guard += 1
		assert_eq(c.raids_survived, 1)
	var big := Campaign.new_game(data, 1, 60)
	big.cycle = 3
	assert_eq(big.known_tiles(), 22)
	big.cycle = 9
	assert_eq(big.known_tiles(), 22, "endless cycles add no land")

func test_trees_can_be_cut_and_make_room() -> void:
	var c := Campaign.new_game(data, 31)
	assert_eq(c.field.trees.size(), 12)
	var tile := c._tile(c.field.trees[0])
	var gold := c.gold
	assert_eq(c.chop(Rect2i(tile, Vector2i.ONE)), 1)
	assert_eq([c.field.trees.size(), c.gold], [11, gold], "it brings nothing")
	c.gold = 5000
	c.field.trees.clear()
	c.field.trees.append(c._middle(Vector2i(21, 21)))
	assert_eq(c.why_not("inn", Vector2i(20, 20)), "", "a tree is no obstacle")
	assert_not_null(c.build("inn", Vector2i(20, 20)))
	assert_eq(c.field.trees.size(), 0)

func test_heroes_really_walk_between_raids() -> void:
	var c := Campaign.new_game(data, 32)
	var h := c.heroes[0]
	var was := Vector2(h.x, h.y)
	var most := 0.0
	var moved := 0.0
	for i in 1200:
		c.frame(0.05)
		var now := Vector2(h.x, h.y)
		most = maxf(most, now.distance_to(was))
		moved += now.distance_to(was)
		was = now
	assert_gt(moved, 60.0)
	assert_lt(most, 24.0 * 0.05 + 0.01, "never a jump")

func test_a_saved_game_goes_on_exactly_as_the_original() -> void:
	for s in 3:
		var c := Campaign.new_game(data, 40 + s, 80)
		c.gold = 30000
		c.food = 2000
		c.rank = 5
		c.choose_subclass("paladin")
		c.rank = 1
		for h in c.heroes:
			h.level = 9
		for id: String in ["inn", "forge", "temple", "tower", "barracks", "farm", "farm", "foresters_camp", "gambling_hall"]:
			c.build(id, c.free_tile(id))
		for h: Hero in c.tavern.duplicate():
			c.hire(h)
		c.assign(c.town.buildings[0], c.heroes[0])
		var guard := 0
		while (c.ticks < 17 or c.in_raid()) and guard < 9000:
			guard += 1
			c.frame(0.05)
			if c.ticks == 6 and c.quests.trips.is_empty():
				c.upgrade(c.town.buildings[2])
				c.quests.send(c.quests.board[0], c.quests.best_party(c.quests.board[0]))
		c.wheel.look()
		var copy := SaveGame.unpack(data, JSON.parse_string(SaveGame.text(c)))
		assert_not_null(copy)
		var a := SaveGame.pack(c)
		var b := SaveGame.pack(copy)
		for key: String in a:
			if str(a[key]) != str(b[key]):
				fail_test("%s: %s, was %s" % [key, str(b[key]).left(300), str(a[key]).left(300)])
		assert_false(c.over or c.won or c.in_raid(), "at peace when it is saved")
		for i in 280 * 18:
			c.frame(0.05)
			copy.frame(0.05)
		assert_gt(c.wave, 1)
		assert_eq([copy.rng.state, copy.gold, copy.food, copy.wave, copy.heroes.size(), copy.score()], [c.rng.state, c.gold, c.food, c.wave, c.heroes.size(), c.score()], "seed %d" % (40 + s))
	assert_null(SaveGame.unpack(data, {"version": 99}))
	assert_null(SaveGame.unpack(data, null))

func test_the_last_boss_keeps_coming_until_the_cycle_is_won() -> void:
	var c := Campaign.new_game(data, 77)
	c.rank = 5
	c.field.rank = 5
	c.bosses_beaten = 7
	c.start_raid()
	c.field.raiders.clear()
	c.field.call_boss()
	assert_eq(c.field.boss.boss_id, "lich")

func test_the_two_death_knights_take_turns() -> void:
	var c := Campaign.new_game(data, 77)
	c.cycle = 2
	c.field.cycle = 2
	c.field.boss_slot = 6
	var who := []
	for i in 3:
		if i == 2: # a saved game remembers whose turn it is
			c = SaveGame.unpack(data, JSON.parse_string(SaveGame.text(c)))
			c.field.cycle = 2
			c.field.boss_slot = 6
		c.field.events.clear()
		c.field.call_boss()
		who.append(c.field.events[-1].name)
		assert_eq(c.field.boss.boss_id, "artur", "both fight by the same rules")
	assert_eq(who, ["Artur the Death Knight", "Ursula the Death Knight", "Artur the Death Knight"])
	assert_eq(Bodies.look_of("boss_ursula", "", 0), "death_knight")

func test_a_ring_of_might_makes_its_wearer_stronger() -> void:
	var own := MasterData.new(false)
	assert_eq([1, 2, 3].map(func(tier: int) -> int: return Item.new(own, "acc_ring_might", tier).attack), [2, 3, 5])
	assert_eq(Item.new(data, "acc_ring_might").attack, 0, "not in the HTML game")
	assert_eq(Item.new(own, "uniq_mindlance").attack, 6)
	for id: String in ["acc_ring_might", "uniq_mindlance"]:
		var h := Campaign.new_game(own, 7).heroes[0]
		h.refresh()
		var before := h.attack
		h.equip(Item.new(own, id))
		h.refresh()
		assert_gt(h.attack, before, id)

func test_balance_pass_changes_cycle_1_only() -> void:
	var ours := MasterData.new(false)
	var html := MasterData.new()
	for slot in 7:
		var a := BossBook.stats(ours, BossBook.lineup(ours, 1)[slot], 1, slot, 5)
		var b := BossBook.stats(html, BossBook.lineup(html, 1)[slot], 1, slot, 5)
		assert_almost_eq(float(a.hp) / b.hp, [4.0, 2.0, 1.6, 2.0, 1.8, 2.0, 2.0][slot], 0.001)
		assert_eq(a.atk, b.atk)
		for cycle in [2, 3]:
			assert_eq(BossBook.stats(ours, BossBook.lineup(ours, cycle)[slot], cycle, slot, 7), BossBook.stats(html, BossBook.lineup(html, cycle)[slot], cycle, slot, 7))
	assert_eq(ours.row("Classes", "thief").prime_stat, "DEX")
	assert_eq(html.row("Classes", "thief").prime_stat, "STR")

func test_a_save_with_an_old_job_name_gets_the_new_one() -> void:
	var h := Hero.new(data, "assassin", PackedInt32Array([10, 16, 12, 10, 10, 10]), "human")
	h.set_job("Bounty Hunter")
	var d := SaveGame._hero(h)
	for old: String in SaveGame.RENAMED_JOBS:
		d.job = old
		assert_eq(SaveGame._make_hero(data, d).job, SaveGame.RENAMED_JOBS[old])
		assert_true(data.rows("Jobs").any(func(j: Dictionary) -> bool: return j.name == SaveGame.RENAMED_JOBS[old]), "the sheet has the new name")
	d.job = "Baba Yaga"
	assert_eq(SaveGame._make_hero(data, d).job, "Bounty Hunter")
	d.job = ""
	assert_eq(SaveGame._make_hero(data, d).job, "")
