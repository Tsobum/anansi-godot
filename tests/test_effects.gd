extends GutTest
## Races, jobs, gear and buffs all go through one effect system. Race and job numbers here are made up for the test.

var data: MasterData

func before_all() -> void:
	data = MasterData.new()
	for r: Dictionary in [{"id": "elf", "effects": "DEX+2; CON-1; immune:sleep"}, {"id": "dwarf", "effects": "CON+2; hp+10%; move_speed-10%"},
			{"id": "halfling", "effects": "dodge+5%; damage-10%"}]:
		data._rows["Races"].append(r)
		data._by_id["Races"][r.id] = r
	data._rows["Jobs"].append({"id": "job_test", "name": "Test Captain", "effects": "damage+10%"})

func _fighter(race := "human", dex := 13) -> Hero:
	return Hero.new(data, "fighter", PackedInt32Array([14, dex, 13, 10, 10, 10]), race)

func test_races_change_scores_and_stats() -> void:
	var human := _fighter()
	var elf := _fighter("elf")
	assert_eq(elf.score[1], 15)
	assert_eq(elf.max_hp, roundi(140 * 0.975) + 2)
	assert_true(elf.has_flag("immune:sleep"))
	var dwarf := _fighter("dwarf")
	assert_eq(dwarf.max_hp, roundi((roundi(140 * 1.05) + 2) * 1.1))
	assert_almost_eq(dwarf.move_speed, 0.9, 1e-9)
	var halfling := _fighter("halfling")
	assert_almost_eq(halfling.dodge, human.dodge + 0.05, 1e-9)
	assert_almost_eq(halfling.attack, human.attack * 0.9, 1e-6)

func test_a_race_never_lifts_a_new_hero_above_the_cap() -> void:
	assert_eq(_fighter("elf", 14).score[1], 15)
	assert_eq(_fighter("elf", 15).score[1], 15)

func test_same_kind_adds_different_kinds_multiply() -> void:
	var h := _fighter()
	var plain := h.attack
	h.own.add_all(Effect.parse("damage+10%", Effect.Kind.ABILITY, "a"))
	h.own.add_all(Effect.parse("damage+20%", Effect.Kind.ABILITY, "b"))
	h.set_job("Test Captain")
	h.refresh()
	assert_almost_eq(h.attack, plain * 1.3 * 1.1, 1e-6)
	h.set_job("")
	h.own.remove_source("a")
	h.refresh()
	assert_almost_eq(h.attack, plain * 1.2, 1e-6)

func test_recasting_refreshes_and_buffs_end_without_leftovers() -> void:
	var h := _fighter()
	var plain := h.attack
	var cast := func(now: float) -> void: h.own.add(Effect.from_sheet_buff("atk_pct:0.15:8s", "war_cry", now))
	cast.call(0.0)
	cast.call(5.0)
	h.own.tick(10.0)
	h.refresh()
	assert_almost_eq(h.attack, plain * 1.15, 1e-6, "refreshed at 5 s, so it runs to 13 s, and only once")
	h.own.tick(13.0)
	h.refresh()
	assert_eq(h.attack, plain, "exactly the old value, no rounding left behind")

func test_max_hp_buff_gives_and_takes_hp_fairly() -> void:
	var h := _fighter()
	h.own.add(Effect.new(Effect.Stat.MAX_HP, Effect.Op.ADD, 50, Effect.Kind.ABILITY, "x", 5.0))
	h.refresh()
	assert_eq(h.hp, 192.0)
	h.hp = 20.0
	h.own.tick(5.0)
	h.refresh()
	assert_eq([h.hp, h.max_hp], [20.0, 142])

func test_an_aura_is_stored_once_and_reaches_everyone() -> void:
	var aura := EffectPool.new()
	var heroes: Array[Hero] = []
	for i in 40:
		heroes.append(_fighter())
		heroes[i].join(aura)
		heroes[i].refresh()
	var plain := heroes[0].attack
	aura.add_all(Effect.parse("attack_speed+15%", Effect.Kind.ABILITY, "rally", 7.0))
	for h in heroes:
		h.refresh()
		assert_almost_eq(h.attack, plain * 1.15, 1e-6)
	heroes[3].leave(aura)
	heroes[3].refresh()
	assert_almost_eq(heroes[3].attack, plain, 1e-6)

func test_every_buff_in_the_sheet_is_known() -> void:
	var found := 0
	for ab: Dictionary in data.rows("Abilities"):
		var text: String = MasterData.params(ab).get("buff", "")
		if text != "":
			found += 1
			var special := text.get_slice(":", 0) in Effect.SPECIAL_BUFFS
			assert_eq(Effect.from_sheet_buff(text, ab.id, 0.0) == null, special, text)
	assert_eq(found, 19)

func test_many_changes_in_a_step_cost_one_recount() -> void:
	var h := _fighter()
	var before := h.recounts
	for i in 10:
		h.own.add_all(Effect.parse("damage+1%", Effect.Kind.ABILITY, "b%d" % i))
	h.own.remove_source("b3")
	for i in 5:
		h.refresh()
	assert_eq(h.recounts, before + 1)

func test_constant_buffs_on_40_heroes_stay_within_budget() -> void:
	# every hero gets 3 new short buffs every step: far worse than a real fight
	var heroes: Array[Hero] = []
	for i in 40:
		var h := _fighter("elf")
		for g: String in ["wpn_iron_sword", "arm_iron_shield", "arm_leather"]:
			h.equip(Item.new(data, g, 2, 1, "Rare"))
		heroes.append(h)
	var times: Array[float] = []
	for step in 200:
		var t := Time.get_ticks_usec()
		var now := step * 0.05
		for h in heroes:
			for k in 3:
				h.own.add(Effect.new(Effect.Stat.DAMAGE, Effect.Op.PERCENT, 0.05, Effect.Kind.ABILITY, "s%d" % ((step * 3 + k) % 24), now + 0.3))
			h.own.tick(now)
			h.refresh()
		times.append((Time.get_ticks_usec() - t) / 1000.0)
	times.sort()
	gut.p("40 heroes, 3 new buffs each per step: %.2f ms per step" % times[100])
	assert_lt(times[100], 8.0, "a step is 50 ms; heroes' stats may take 8 at most, even on a slow machine")

func test_dire_wolves_gain_and_lose_their_pack_bonus() -> void:
	var raid := Raid.new(data, Town.new(32), [] as Array[Hero], SimRng.new(1), 2)
	raid.start(1, "North")
	for r in raid.raiders:
		r.kind = "dire_wolf"
	raid.arm()
	raid.step(0.05)
	var wolf := raid.raiders[0]
	assert_eq(wolf.atk, float(roundi(wolf.base_atk * 1.2)))
	for r in raid.raiders.slice(1):
		r.hp = 0.0
	raid.step(0.05)
	raid.step(0.05)
	assert_eq(wolf.atk, wolf.base_atk)

func test_archers_wear_plate_and_chain_mail() -> void:
	var fresh := MasterData.new()
	var armoury := Armoury.new(fresh, SimRng.new(1))
	var able := func(id: String, type: String) -> bool:
		return armoury.can_wear(Hero.new(fresh, id, PackedInt32Array([15, 15, 15, 15, 15, 15])), type)
	assert_true(able.call("archer", "Plate Armor"), "archer in plate")
	assert_true(able.call("archer", "Chain Mail"), "archer in chain mail")
	assert_false(able.call("forest_ranger", "Plate Armor"), "ranger in plate")
