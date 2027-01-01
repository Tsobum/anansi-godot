extends GutTest
## The Godot rules against the HTML game's own heroes and raids (fixture: tools/make_combat_fixture.js).

var fx: Dictionary
var bosses: Dictionary
var data: MasterData

func before_all() -> void:
	fx = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/html_combat.json").replace('"Smithy"', '"Smith"')) # the HTML game keeps the old job name
	bosses = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/html_bosses.json").replace('"Smithy"', '"Smith"'))
	data = MasterData.new()

func _hero(h: Dictionary, cycle := 1) -> Hero:
	var id: String = (h.sub if h.sub != null else h.cls).to_lower().replace(" ", "_")
	var scores := PackedInt32Array()
	for s in Hero.SCORES:
		scores.append(int(h.stats[s]))
	var out := Hero.new(data, id, scores)
	out.cycle = cycle
	out.level = int(h.level)
	out.xp = h.xp
	out.units = int(h.units)
	out.job = h.job if h.job != null else ""
	for slot: String in h.gear:
		var g: Dictionary = h.gear[slot]
		out.equip(Item.new(data, g.get("uq", g.get("fam", "")), int(g.tier), int(g.enh), g.rarity))
	out.refresh()
	out.hp = h.hp
	out.x = h.x
	out.y = h.y
	out.ability_cd = h.cd
	return out

func test_280_heroes_of_all_classes_have_the_same_numbers() -> void:
	var wrong: Array[String] = []
	for row: Dictionary in fx.sheets:
		var h := _hero(row.hero)
		var pairs := {"max_hp": [h.max_hp, row.hero.max_hp], "attack": [h.attack, row.attack], "power": [h.power, row.power], "armor": [h.armor, row.armor],
			"mit": [h.armor_mit, row.armor_mit], "dodge": [h.dodge, row.dodge], "aoe": [h.aoe_dodge, row.aoe_dodge], "heal": [h.healing, row.heal],
			"dps": [h.dps_score(), row.dps], "command": [h.command, row.command], "command3": [h.command_in_cycle(3), row.command3]}
		for k: String in pairs:
			if absf(float(pairs[k][0]) - float(pairs[k][1])) > 1e-6 * maxf(1.0, absf(float(pairs[k][1]))):
				wrong.append("%s %s: %s, HTML %s" % [h.class_id, k, pairs[k][0], pairs[k][1]])
	assert_eq(wrong.size(), 0, "\n".join(wrong.slice(0, 12)))

func test_new_heroes_are_rolled_the_same() -> void:
	for row: Dictionary in fx.births:
		var rng := SimRng.new(int(row.rng))
		var h := HeroFactory.roll(data, rng, row.cls.to_lower())
		var scores := PackedInt32Array()
		for s in Hero.SCORES:
			scores.append(int(row.stats[s]))
		assert_eq(h.scores, scores)
		assert_eq([h.name, h.job, h.hire_cost, h.max_hp, rng.state], [row.name, row.job if row.job != null else "", int(row.cost), int(row.max_hp), int(row.after)])
		assert_almost_eq(h.x, float(row.x), 1e-9)

func _ready_raid(r: Dictionary) -> Raid:
	var town := Town.new(32)
	for b: Dictionary in r.buildings:
		var made := town.place(b.id, Town.Kind.TOWER if b.id == "tower" else Town.Kind.BUILDING,
			Rect2i(int((b.x + 512) / 32), int((b.y + 512) / 32), 1, 1), b.max, [1, 4, 7][int(b.tier) - 1])
		made.durability = b.dur
	var heroes: Array[Hero] = []
	for h: Dictionary in r.heroes:
		heroes.append(_hero(h, int(r.get("cycle", 1))))
	for i in r.buildings.size():
		if int(r.buildings[i].get("manager", -1)) >= 0:
			town.buildings[i].manager = heroes[int(r.buildings[i].manager)]
	var raid := Raid.new(data, town, heroes, SimRng.new(int(r.rng)), int(r.rank), int(r.get("cycle", 1)))
	raid.boss_slot = int(r.get("slot", 0))
	raid.bosses_beaten = int(r.get("beaten", 0))
	raid.monolith = r.monolith
	raid.ship_gear = false # the owner's rule since #359; the HTML game has none
	for t: Array in r.trees:
		raid.trees.append(Vector2(t[0], t[1]))
	return raid

func _raid(r: Dictionary) -> Raid:
	var raid := _ready_raid(r)
	raid.start(int(r.wave), r.dir)
	if r.variants != null:
		for i in raid.raiders.size():
			if not raid.raiders[i].heavy:
				raid.raiders[i].kind = r.variants[i % r.variants.size()]
	raid.arm()
	return raid

func test_raids_match_second_by_second(p: Array = use_parameters(_ids("html_combat"))) -> void:
	_replay(p[0], fx.raids[p[0]], _raid(fx.raids[p[0]]), 4800)

func test_bosses_match_second_by_second(p: Array = use_parameters(_ids("html_bosses"))) -> void:
	var r: Dictionary = bosses[p[0]]
	var raid := _ready_raid(r)
	if r.whole:
		raid.start(int(r.wave), r.dir)
		raid.arm()
	else:
		raid.begin()
		raid.wave = int(r.wave)
		raid._dir = r.dir
		raid.call_boss()
		assert_eq([raid.boss.max_hp, int(raid.boss.atk), int(raid.boss.armor)], [int(r.boss.hp), int(r.boss.atk), int(r.boss.armor)], r.boss.name)
	_replay(p[0], r, raid, int(r.end.steps))

func _replay(id: String, r: Dictionary, raid: Raid, limit: int) -> void:
	var steps := 0
	var mark := 0
	while steps < limit and raid.result == Raid.Result.RUNNING:
		raid.step(0.05)
		raid.events.clear()
		steps += 1
		if mark < r.trace.size() and int(r.trace[mark].t) == steps:
			var why := _diff(raid, r.trace[mark])
			if why != "":
				fail_test("%s differs at %.1f s: %s" % [id, steps * 0.05, why])
				return
			mark += 1
	assert_eq([steps, raid.result == Raid.Result.WON], [int(r.end.steps), r.end.won], "%s: length and winner" % id)
	assert_almost_eq(raid.monolith, float(r.end.monolith), 0.01)
	for i in raid.heroes.size():
		var h := raid.heroes[i]
		var e: Dictionary = r.end.heroes[i]
		assert_true(h.level == int(e.level) and h.max_hp == int(e.max_hp) and absf(h.hp - e.hp) < 0.01 and absf(h.xp - e.xp) < 0.01 and (h.status == Hero.Status.ACTIVE) == e.active,
			"%s hero %d (%s): Lv %d %.2f/%d xp %.1f, HTML %s" % [id, i, h.class_id, h.level, h.hp, h.max_hp, h.xp, e])
	for i in r.end.standing.size():
		assert_eq(int(raid.town.buildings[i].alive), int(r.end.standing[i]))

func _ids(file: String) -> Array:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/%s.json" % file))
	var out := []
	for id: String in all.get("raids", all):
		out.append([id])
	return out

func _diff(raid: Raid, t: Dictionary) -> String:
	if raid.raiders.size() != t.e.size() and raid.result == Raid.Result.RUNNING:
		return "%d raiders, HTML %d" % [raid.raiders.size(), t.e.size()]
	for i in raid.heroes.size():
		var h := raid.heroes[i]
		if absf(h.x - t.h[i][0]) > 0.01 or absf(h.y - t.h[i][1]) > 0.01 or absf(h.hp - t.h[i][2]) > 0.01:
			return "hero %d (%s) at %.3f,%.3f hp %.3f, HTML %s" % [i, h.class_id, h.x, h.y, h.hp, t.h[i]]
	for i in raid.raiders.size():
		var e := raid.raiders[i]
		if absf(e.x - t.e[i][0]) > 0.01 or absf(e.y - t.e[i][1]) > 0.01 or absf(e.hp - t.e[i][2]) > 0.01:
			return "raider %d (%s) at %.3f,%.3f hp %.3f, HTML %s" % [i, e.kind, e.x, e.y, e.hp, t.e[i]]
	if raid.rng.state != int(t.rng):
		return "a different number of dice rolls"
	return ""
