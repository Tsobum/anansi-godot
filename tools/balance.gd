extends SceneTree
## Auto-player: whole campaigns through cycle 1 by the real rules, and a class test. Prints one JSON line per game.
## godot --headless -s tools/balance.gd -- mode=play from=0 to=5 every=1 tuning.KEY=value class.thief.prime_stat=DEX

var data: MasterData
var opt := {"mode": "play", "from": "0", "to": "3", "every": "1", "ticks": "420", "stop": "0", "all": "0"}
var dmg := {}
var secs := {}

const GOALS := [[0, "tower", 1], [0, "marketplace", 1], [1, "temple", 1], [1, "barracks", 1], [1, "forge", 1], [1, "granary", 1],
	[2, "armory", 1], [2, "builders_hall", 1], [2, "tower", 2], [2, "scribery", 1], [3, "gambling_hall", 1], [3, "inn", 1],
	[3, "magic_mill", 1], [3, "public_bath", 1], [3, "jeweler", 1], [4, "arena", 1], [4, "keep", 1], [4, "university", 1],
	[4, "tower", 3], [5, "SUB", 1], [5, "foresters_camp", 1], [3, "thieves_guild", 1]]
const TRAIN := {"barracks": ["fighter", "archer"], "university": ["mage", "red_wizard", "astrologer"], "temple": ["cleric", "paladin"], "thieves_guild": ["thief"]}
const SUBB := {"paladin": "reliquary", "red_wizard": "elemental_nexus", "astrologer": "prism_array"}
const UPG := ["farm", "mine", "fighter_house", "cleric_house", "mage_house", "thief_house", "tower", "forge", "armory", "temple",
	"marketplace", "barracks", "keep", "inn", "granary", "jeweler", "builders_hall", "public_bath", "arena", "scribery", "gambling_hall",
	"magic_mill", "university", "reliquary", "elemental_nexus", "prism_array", "foresters_camp", "thieves_guild"]

func _init() -> void:
	data = MasterData.new(false)
	for a in OS.get_cmdline_user_args():
		var k := a.get_slice("=", 0)
		var v := a.substr(k.length() + 1)
		var val: Variant = JSON.parse_string(v) if v.is_valid_float() or v.begins_with("[") or v.begins_with("{") else v
		if k.begins_with("tuning."):
			data._tuning[k.substr(7)] = val
		elif k.begins_with("class."):
			data.row("Classes", k.get_slice(".", 1))[k.get_slice(".", 2)] = val
		else:
			opt[k] = v
	if opt.mode == "classes":
		_classes()
	else:
		for s in range(int(opt.from), int(opt.to)):
			print("R ", JSON.stringify(_play(s)))
	quit()

func _count(c: Campaign, id: String) -> int:
	return c.town.living().filter(func(b: Town.Building) -> bool: return b.id == id).size()

func _put(c: Campaign, id: String) -> bool:
	if not c.unlocked(id):
		return false
	var t := c.free_tile(id)
	return t.x >= 0 and c.build(id, t) != null

func _free(c: Campaign) -> int:
	return c.gold - (0 if c.rank == 0 else 60)

func _row(id: String) -> Dictionary:
	return data.row("Buildings", id)

func _gold_step(b: Town.Building) -> int:
	return int(Ledger.at_level(_row(b.id), "gold_tick", b.level + 3)) - int(Ledger.at_level(_row(b.id), "gold_tick", b.level))

func _upgradable(c: Campaign, b: Town.Building) -> bool:
	return b.built and not b.upgrading and b.level < 7 and b.id != "tree" and c.upgrade_cost(b) > 0

func _act(c: Campaign, every: int) -> void:
	if c.rank >= 5 and c.subclass == "":
		c.choose_subclass(["paladin", "red_wizard", "astrologer"][c.rng.state % 3])
	for b in c.town.living():
		if b.built and b.id != "tree" and b.manager == null:
			var idle := c.heroes.filter(func(h: Hero) -> bool: return h.status != Hero.Status.SLEEPING and c.managed_by(h) == null)
			if idle.is_empty():
				break
			c.assign(b, idle[0])
	var k := c.ledger()
	if k.food - k.upkeep < 6 or c.food < 40:
		var farm := c.town.living().filter(func(b: Town.Building) -> bool: return b.id == "farm" and _upgradable(c, b) and b.level < 4)
		if not farm.is_empty() and c.upgrade_cost(farm[0]) <= _free(c):
			c.upgrade(farm[0])
		elif c.cost("farm") <= _free(c):
			_put(c, "farm")
	if c.ticks % every != 0:
		return
	if c.cost("mine") <= _free(c):
		for r in c.rocks:
			if c.why_not("mine", r) == "":
				c.build("mine", r)
				break
	k = c.ledger()
	if k.pop_used < k.pop_cap and k.food - k.upkeep > 2:
		var can := c.tavern.filter(func(h: Hero) -> bool: return c.hire_price(h) <= c.gold - 40)
		can.sort_custom(func(a: Hero, b: Hero) -> bool: return a.power > b.power)
		if not can.is_empty():
			c.hire(can[0])
	k = c.ledger()
	if k.pop_cap - k.pop_used <= 1:
		var house: String = ["fighter_house", "cleric_house", "mage_house"][0]
		for h: String in ["fighter_house", "cleric_house", "mage_house"] + (["thief_house"] if c.rank >= 3 else []):
			if _count(c, h) < _count(c, house):
				house = h
		var up := c.town.living().filter(func(b: Town.Building) -> bool: return b.id.ends_with("_house") and _upgradable(c, b))
		up.sort_custom(func(a: Town.Building, b: Town.Building) -> bool: return c.upgrade_cost(a) < c.upgrade_cost(b))
		if _count(c, house) < 3 and c.cost(house) <= _free(c):
			_put(c, house)
		elif not up.is_empty() and c.upgrade_cost(up[0]) <= _free(c):
			c.upgrade(up[0])
	k = c.ledger()
	for g: Array in GOALS:
		var id: String = SUBB.get(c.subclass, "") if g[1] == "SUB" else g[1]
		if c.rank < g[0] or id == "" or not c.unlocked(id) or _count(c, id) >= g[2]:
			continue
		if c.cost(id) <= _free(c) and k.gold + int(_row(id).gold_tick_l1) >= 8:
			_put(c, id)
		break
	for id: String in TRAIN:
		var heads := c.heroes.filter(func(h: Hero) -> bool: return h.class_id in TRAIN[id]).size()
		if c.unlocked(id) and heads > 0 and _count(c, id) < ceili(heads / 5.0) and c.cost(id) <= _free(c) and c.ledger().gold + int(_row(id).gold_tick_l1) >= 8:
			_put(c, id)
			break
	k = c.ledger()
	var cand := c.town.living().filter(func(b: Town.Building) -> bool: return _upgradable(c, b) and c.upgrade_cost(b) <= _free(c) - 100 and k.gold + _gold_step(b) >= 8)
	cand.sort_custom(func(a: Town.Building, b: Town.Building) -> bool:
		var x := UPG.find(a.id) * 100000 + c.upgrade_cost(a)
		var y := UPG.find(b.id) * 100000 + c.upgrade_cost(b)
		return x < y)
	if not cand.is_empty():
		c.upgrade(cand[0])
	if not c.in_raid():
		_send(c)

func _send(c: Campaign) -> void:
	var pace := 1.0 + c.ledger().tier("tower") * 0.12
	var left := c.next_raid - c.ticks - 1
	var all: Array = []
	for q: Dictionary in c.quests.strongholds():
		if not q.id in c.razed and c.rank >= int(q.min_rank) and not c.quests.trips.any(func(t: Quests.Trip) -> bool: return t.quest.id == q.id):
			all.append([q, 80])
	var easy := c.quests.board.filter(func(q: Dictionary) -> bool: return not q.get("is_scout", false))
	easy.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.reward_gold) > int(b.reward_gold))
	for q: Dictionary in easy:
		all.append([q, 85])
	for e: Array in all:
		var q: Dictionary = e[0]
		var home := c.heroes.filter(func(h: Hero) -> bool: return h.status == Hero.Status.ACTIVE).size()
		if e[1] == 85 and home <= maxi(2, ceili(c.heroes.size() * 0.4)):
			break
		if ceili(int(q.duration_ticks) / pace) > left or c.food < int(q.food_cost) + 30:
			continue
		var party := c.quests.best_party(q, e[1])
		if party.size() >= int(q.min_heroes) and c.quests.report(q, party).chance >= e[1]:
			c.quests.send(q, party)

func _play(s: int) -> Dictionary:
	var c := Campaign.new_game(data, 1000 + s, 60)
	var out := {"seed": s, "bosses": [], "ranks": {}, "sanct": 0, "won": false, "over": false, "falls": {}, "seen": {}}
	var last := -1
	var fight := {}
	var down := {}
	while not (opt.all == "1" and out.bosses.size() >= 7) and not c.over and (opt.all == "1" or not c.won) and c.ticks < int(opt.ticks) and (opt.stop == "0" or out.bosses.size() < int(opt.stop)):
		c.frame(0.05)
		if opt.all == "1" and c.won:
			c.won = false
			out.won_at = out.get("won_at", c.ticks)
		c.events.clear()
		c.field.events.clear()
		if c.ticks != last:
			last = c.ticks
			_act(c, int(opt.every))
			if not out.ranks.has(c.rank):
				out.ranks[c.rank] = c.ticks
		if not c.in_raid():
			if not fight.is_empty():
				fight.won = not fight.sanct
				out.bosses.append(fight)
				fight = {}
			down.clear()
			continue
		var act := c.heroes.filter(func(h: Hero) -> bool: return h.status == Hero.Status.ACTIVE)
		for h in c.heroes:
			if h.status == Hero.Status.SLEEPING and not down.has(h):
				down[h] = true
				out.falls[h.class_id] = out.falls.get(h.class_id, 0) + 1
				if not fight.is_empty():
					fight.falls += 1
			elif h.status == Hero.Status.ACTIVE:
				down.erase(h)
		var b := c.field.boss
		if b != null:
			if fight.is_empty():
				fight = {"n": c.cycle_bosses, "id": b.boss_id, "t0": c.field.time, "sec": 0.0, "hp": b.max_hp, "heroes": act.size(), "lv": snappedf(act.reduce(func(a: float, h: Hero) -> float: return a + h.level, 0.0) / maxi(1, act.size()), 0.1), "rank": c.rank, "falls": 0, "mono0": c.field.monolith, "sanct": false}
				for h in act:
					out.seen[h.class_id] = out.seen.get(h.class_id, 0) + 1
			fight.hp_left = b.hp
			fight.sec = snappedf(c.field.time - fight.t0, 0.1)
			fight.mono = c.field.monolith
		if c.potions > 0 and act.size() >= 2 and act.filter(func(h: Hero) -> bool: return h.hp < h.max_hp * 0.4).size() >= act.size() * 0.4:
			c.use_potion()
		if c.field.monolith < 375.0 and c.charges > 0:
			out.sanct += 1
			if not fight.is_empty():
				fight.sanct = true
			c.sanctuary()
	out.won = c.won
	out.over = c.over
	out.ticks = c.ticks
	out.raids = c.raids_survived
	out.heroes = c.heroes.size()
	out.rank = c.rank
	return out

## Every class side by side against one boss that doesn't die: damage per hero compared with the average.
func _classes() -> void:
	var ids: Array[String] = []
	for r: Dictionary in data.rows("Classes"):
		if r.get("in_game", false):
			ids.append(r.id)
	for setup: Array in [[1, 5, 1], [1, 10, 5], [2, 14, 3], [3, 18, 3], [5, 20, 3]]: # cycle, level, slot
		var total := {}
		var fell := {}
		for s in int(opt.to):
			var rng := SimRng.new(500 + s)
			var town := Town.new(32)
			var heroes: Array[Hero] = []
			for id in ids:
				for i in 3:
					var h := HeroFactory.roll(data, rng, data.row("Classes", id).base_class)
					h.set_class(id)
					h.cycle = setup[0]
					h.set_level(setup[1])
					h.units = 1 + h.command
					heroes.append(h)
			var arm := Armoury.new(data, rng)
			for h in heroes:
				var w := arm.best_craft(h, "forge", "Weapon")
				if w != null:
					h.equip(w)
				h.refresh()
				h.hp = h.max_hp
			var raid := Raid.new(data, town, heroes, rng, 7 if setup[0] > 1 or setup[1] > 6 else 3, setup[0])
			raid.boss_slot = setup[2]
			raid.tally = {}
			raid.begin()
			raid.wave = 8
			raid._dir = "North"
			raid.call_boss()
			for i in 1200:
				raid.boss.hp = raid.boss.max_hp
				raid.monolith = 1500.0
				raid.step(0.05)
				raid.events.clear()
				for h in heroes:
					if h.status != Hero.Status.ACTIVE:
						fell[h.class_id] = fell.get(h.class_id, 0) + 1
						h.revive(1.0)
			for h in heroes:
				total[h.class_id] = total.get(h.class_id, 0.0) + raid.tally.get(h, 0.0)
		var mean := 0.0
		for id in ids:
			mean += total.get(id, 0.0) / ids.size()
		var row := {}
		for id in ids:
			row[id] = snappedf(total.get(id, 0.0) / mean, 0.01)
		print("C ", JSON.stringify({"cycle": setup[0], "level": setup[1], "share": row, "falls": fell}))
