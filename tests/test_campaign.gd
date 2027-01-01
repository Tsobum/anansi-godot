extends GutTest
## Whole games recorded from the HTML build (tools/make_campaign_fixture.js), replayed order by order:
## economy, building, hiring, quests, crafting, training, raids, ranks and cycles must come out the same.

const FILE := "res://tests/fixtures/html_campaign.json"
var games: Dictionary
var data: MasterData
var _log: Array[String] = []

func before_all() -> void:
	games = JSON.parse_string(FileAccess.get_file_as_string(FILE).replace('"Smithy"', '"Smith"')) # the HTML game keeps the old job name
	data = MasterData.new()
	data.row("Classes", "archer").armor_group = "Chainmail" # as in the HTML game; here archers wear plate too

func _hero(h: Dictionary) -> Hero:
	var scores := PackedInt32Array()
	for s in Hero.SCORES:
		scores.append(int(h.stats[s]))
	var out := Hero.new(data, (h.sub if h.sub != null else h.cls).to_lower().replace(" ", "_"), scores)
	out.name = h.name
	out.level = int(h.level)
	out.xp = h.xp
	out.units = int(h.units)
	out.set_job(h.job if h.job != null else "")
	out.free = h.free
	out.hire_cost = int(h.cost)
	out.waits = int(h.waits)
	out.x = h.x
	out.y = h.y
	out.ability_cd = h.cd
	out.refresh()
	out.hp = out.max_hp # the HTML game adds the HP of a hero's units at the first tick
	return out

func _start(g: Dictionary) -> Campaign:
	var s: Dictionary = g.real
	var c := Campaign.new(data, int(s.rng))
	c.real_sizes = false
	c.sheet_rules = false
	c.strolls = false
	c.lanes.assign(s.lanes)
	c.next_lane = s.next
	c.last_class = str(s.streak.lastClass).to_lower() if s.streak.lastClass != null else ""
	c.streak = int(s.streak.count)
	var names := {"sanctuaryCharges": "charges", "rankIndex": "rank", "cycleBosses": "cycle_bosses", "bossDefeatedCount": "bosses_beaten"}
	for key: String in s.start:
		match key:
			"subclass":
				c.subclass = s.start.subclass.to_lower().replace(" ", "_")
			"paths":
				for k: String in s.start.paths:
					c.paths[int(k)] = s.start.paths[k]
			"destroyedStrongholds":
				c.razed.assign(s.start[key])
			_:
				c.set(names.get(key, key), int(s.start[key]))
	c.wave = int(g.wave)
	c.field.set_cycle(c.cycle)
	for b: Dictionary in s.buildings:
		var made := c._place(b.id, Vector2i(int(b.x), int(b.y)))
		made.built = true
		made.tutorial = true
		made.durability = b.dur
		made.max_durability = b.max
	for t: Array in s.trees:
		c.field.trees.append(Vector2(t[0], t[1]))
	for r: Array in s.rocks:
		c.rocks.append(Vector2i(int(r[0]), int(r[1])))
	for h: Dictionary in s.heroes:
		c._join(_hero(h))
		c.heroes[-1].refresh()
		c.heroes[-1].hp = c.heroes[-1].max_hp
	for h: Dictionary in s.tavern:
		c.tavern.append(_hero(h))
	for id: String in s.board:
		c.quests.board.append(data.row("Quests", id))
	return c

## Carries out a recorded order; returns what went wrong.
func _order(c: Campaign, o: Array) -> String:
	var living := c.town.living()
	match o[1]:
		"build":
			return "" if c.build(o[2], Vector2i(int(o[3]), int(o[4]))) != null else "can't build %s: %s" % [o[2], c.why_not(o[2], Vector2i(int(o[3]), int(o[4])))]
		"upgrade":
			return "" if c.upgrade(living[int(o[2])]) else "can't upgrade"
		"hire":
			return "" if c.hire(c.tavern[int(o[2])]) else "can't hire"
		"assign":
			c.assign(living[int(o[2])], c.heroes[int(o[3])] if o[3] >= 0 else null)
		"demolish":
			return "" if c.demolish(living[int(o[2])]) else "can't demolish"
		"quest", "raze":
			var q := c.quests.find(o[2])
			if q.is_empty():
				return "no such quest"
			var party: Array[Hero] = []
			for i: float in o[3]:
				party.append(c.heroes[int(i)])
			var chance: int = c.quests.report(q, party, o[4] == 1.0).chance
			if chance != int(o[5]):
				return "chance %d, HTML %d" % [chance, int(o[5])]
			if c.quests.best_party(q, int(o[6])) != party:
				return "another party"
			return "" if c.quests.send(q, party, o[4] == 1.0) else "can't send"
		"potion":
			return "" if c.use_potion() else "no potion"
		"sanctuary":
			return "" if c.sanctuary() else "no Sanctuary"
		"subclass":
			return "" if c.choose_subclass(o[2]) != null else "no subclass"
		"cycle":
			return "" if c.continue_cycle(o[2]) != null else "the cycle isn't won"
	return ""

func _short(e: Dictionary) -> String:
	if e.has("quest"):
		return "%s %s %s" % [e.quest.id, "won" if e.won else "lost", e.loot]
	if e.has("building"):
		return e.building.id
	return e.hero.name if e.get("hero") != null else str(e.get("loot", ""))

func _near(a: float, b: float) -> bool:
	return absf(a - b) <= 0.02

func _diff(c: Campaign, t: Array) -> String:
	var living := c.town.living()
	var books := c.ledger()
	var out: Array[String] = []
	var same := func(what: String, mine: Variant, html: Variant) -> void:
		if mine != html:
			out.append("%s %s, HTML %s" % [what, mine, html])
	same.call("tick", c.ticks, int(t[1]))
	for pair: Array in [["gold", c.gold, 3], ["potions", c.potions, 5], ["Sanctuary", c.charges, 6], ["rank", c.rank, 7], ["cycle", c.cycle, 8], ["raid", int(c.in_raid()), 9], ["wave", c.wave, 10],
			["bosses", c.bosses_beaten, 12], ["gold per tick", books.gold, 13], ["food per tick", books.food - books.upkeep, 14], ["pop cap", books.pop_cap, 15], ["score", c.score(), 16]]:
		same.call(pair[0], pair[1], int(t[pair[2]]))
	if not _near(c.food, t[4]):
		out.append("food %s, HTML %s" % [c.food, t[4]])
	if not _near(c.field.monolith, t[11]):
		out.append("Monolith %s, HTML %s" % [c.field.monolith, t[11]])
	same.call("board", ",".join(c.quests.board.map(func(q: Dictionary) -> String: return q.id)), t[17])
	same.call("Tavern", ",".join(c.tavern.map(func(h: Hero) -> String: return h.name)), t[18])
	same.call("town", ",".join(living.map(func(b: Town.Building) -> String: return b.id + str(b.tier()) + ("" if b.built else "?") + ("+" if b.upgrading else ""))), t[19])
	var wear := 0.0
	for b in living:
		wear += b.durability
	if not _near(wear, t[20]):
		out.append("durability %s, HTML %s" % [wear, t[20]])
	if c.heroes.size() != t[21].size():
		out.append("%d heroes, HTML %d" % [c.heroes.size(), t[21].size()])
		return "; ".join(out)
	for i in c.heroes.size():
		var h := c.heroes[i]
		var e: Array = t[21][i]
		h.refresh()
		if e.size() == 4:
			if h.name != e[0] or h.level != int(e[1]) or not _near(h.hp, e[2]) or h.units != int(e[3]):
				out.append("%s (%s) Lv %d %.2f hp %d units, HTML %s" % [h.name, h.class_id, h.level, h.hp, h.units, e])
			continue
		var gear: Array[String] = []
		for slot in h.gear:
			var g := h.gear[slot]
			gear.append(slot[0] + (g.unique if g.unique != "" else g.family) + str(g.tier) + str(g.enh) + g.rarity[0])
		gear.sort()
		if h.name != e[0] or h.level != int(e[1]) or not _near(h.xp, e[2]) or not _near(h.hp, e[3]) or h.max_hp != int(e[4]) or h.units != int(e[5]) \
				or ["A", "S", "Q"][h.status] != e[6] or h.job != e[7] or ",".join(gear) != e[8]:
			out.append("%s (%s) Lv %d xp %.3f hp %.3f/%d units %d %s %s %s, HTML %s" % [h.name, h.class_id, h.level, h.xp, h.hp, h.max_hp, h.units, h.status, h.job, ",".join(gear), e])
	if c.rng.state != int(t[2]):
		var ahead := ((c.rng.state - int(t[2])) & 0xFFFFFFFF) * 0xdc58aa5d & 0xFFFFFFFF # rolls more than HTML
		out.append("%d dice rolls too many" % (ahead if ahead < 0x80000000 else ahead - 0x100000000))
	return "; ".join(out.slice(0, 5))

func test_the_recordings_cover_the_rare_events() -> void:
	var seen := {}
	for g: Dictionary in games.values():
		for k: String in g.seen:
			seen[k] = true
		if g.end.storm:
			seen["storm"] = true
		if g.end.over:
			seen["game_over"] = true
		if g.end.cycle >= 4:
			seen["endless"] = true
	for k: String in ["build", "upgrade", "hire", "assign", "demolish", "quest", "raze", "potion", "sanctuary", "subclass", "cycle", "raid", "boss_raid", "storm", "game_over", "endless"]:
		assert_true(seen.has(k), k)

func _ids() -> Array:
	var one := OS.get_environment("ANANSI_GAME") # one game only: lets a slow run be split over processes
	var all: Array = JSON.parse_string(FileAccess.get_file_as_string(FILE)).keys()
	return all.filter(func(id: String) -> bool: return one == "" or id == one).map(func(id: String) -> Array: return [id])

func test_whole_games_match(p: Array = use_parameters(_ids())) -> void:
	var g: Dictionary = games[p[0]]
	var c := _start(g)
	_log.clear()
	var frame := 0
	var order := 0
	var mark := 0
	while true:
		while mark < g.trace.size() and int(g.trace[mark][0]) == frame:
			var why := _diff(c, g.trace[mark])
			if why != "":
				fail_test("%s differs after tick %d: %s\nlast events: %s" % [p[0], c.ticks, why, _log.slice(-6)])
				return
			mark += 1
		while order < g.orders.size() and int(g.orders[order][0]) == frame:
			var bad := _order(c, g.orders[order])
			if bad != "":
				fail_test("%s, tick %d, order %s: %s" % [p[0], c.ticks, g.orders[order], bad])
				return
			order += 1
		if frame >= int(g.end.frame):
			break
		frame += 1
		c.frame(0.05)
		for e in c.events:
			if e.what != "tick":
				_log.append("%d %s %s" % [c.ticks, e.what, _short(e)])
		c.events.clear()
		c.field.events.clear()
	assert_eq([c.over, c.ticks, c.rank, c.cycle, c.heroes.size(), order], [g.end.over, int(g.end.ticks), int(g.end.rank), int(g.end.cycle), int(g.end.heroes), g.orders.size()], p[0])
