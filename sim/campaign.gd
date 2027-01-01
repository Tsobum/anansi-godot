class_name Campaign
extends RefCounted
## One game of Skirmish: the clock, gold and food, buildings, heroes, quests, raids, ranks and cycles.
## The view calls frame() and the orders below, and empties `events`.

const FIRST_RAID := 14
const RAID_EVERY := 14
const OVERTIME := 180.0 ## a raid longer than this stops the economy until it ends
const WILD_TREES := 12 ## fewer than the HTML game's 22: owner, trees block building sites and claimed ones feed the town
const STROLL := 24.0 ## px per second
const HOME := 16 ## tiles from the centre to the fog in cycle 1; the balance is made for this distance
const LANES: Array[String] = ["North", "Northeast", "East", "Southeast", "South", "Southwest", "West", "Northwest"]

var data: MasterData
var rng: SimRng
var town: Town
var field: Raid ## the battlefield, the same one all game
var armoury: Armoury
var quests: Quests
var wheel: Wheel
var heroes: Array[Hero] = []
var tavern: Array[Hero] = []
var tavern_due: Array[int] = [] ## ticks until each empty place gets a visitor
var rocks: Array[Vector2i] = []
var lanes: Array[String] = [] ## roads the raids may come by
var strolls := true ## heroes walk about town between raids; off in the comparison tests, where they stand still
var sheet_rules := true ## loot and jobs by the sheet; false = as in the HTML game (comparison tests)
var real_sizes := true ## footprints from the sheet; false = one tile each, as in the HTML game

var gold := 450
var food := 160
var potions := 1
var charges := 2 ## Sanctuary
var ticks := 0
var clock := 0.0 ## seconds into the tick
var rank := 0
var razed: Array[String] = [] ## strongholds
var cycle := 1
var cycle_bosses := 0
var bosses_beaten := 0
var raids_survived := 0
var wave := 0
var next_raid := FIRST_RAID
var next_lane := "North"
var scouted := false
var scouted_next := false
var famine := false
var won := false ## this cycle; continue_cycle() goes on
var over := false
var subclass := "" ## the Archduke's path
var paths := {} ## cycle -> class picked
var last_class := "" ## the Tavern avoids long runs of one class
var streak := 0
var weather_used := false
var self_wake := 0
var played := 0.0 ## seconds, pauses not counted
var blessed := false ## Satos Blessings wait for the next raid
var rocks_owed := 0 ## won Mine rocks that found no free tile yet
var events: Array[Dictionary] = []

var _walks := {} ## hero -> [where to, seconds to stand still]
var _steps := SimRng.new(1) ## dice for strolling only, so it never changes what else happens

var _tick_sec: float

func _init(data_: MasterData, seed_value: int, size := 32) -> void:
	data = data_
	rng = SimRng.new(seed_value)
	town = Town.new(size)
	armoury = Armoury.new(data, rng)
	quests = Quests.new(self)
	wheel = Wheel.new(self)
	field = Raid.new(data, town, heroes, rng)
	field.result = Raid.Result.STOPPED
	field.on_win = _spoils
	field.reach = known_tiles() * Raid.TILE
	_tick_sec = data.tuning("TICK_SECONDS")

## A fresh town: a Plot and a Fighter house, a Fighter and a Cleric, wild trees, one rock for a Mine.
static func new_game(data_: MasterData, seed_value: int, size := 32) -> Campaign:
	var c := Campaign.new(data_, seed_value, size)
	var o := Vector2i.ONE * (size / 2 - 16)
	var all := LANES.duplicate()
	for i in 3:
		c.lanes.append(all.pop_at(c.rng.range_i(0, all.size() - 1)))
	c.next_lane = c.lanes[c.rng.range_i(0, 2)]
	c.rocks = [Vector2i(10, 12) + o]
	for start: Array in [["farm", Vector2i(12, 16)], ["fighter_house", Vector2i(16, 11)]]:
		var b := c._place(start[0], start[1] + o)
		b.built = true
		b.tutorial = true
		b.free = true
	var tries := 0
	while c.field.trees.size() < WILD_TREES and tries < 400:
		tries += 1
		var t := Vector2i(c.rng.range_i(2, 29), c.rng.range_i(2, 29)) + o
		if c.why_not("tree", t) == "" and c.trees_on(Rect2i(t, Vector2i.ONE)) == 0 and not t in c.rocks and not c._on_lane(t):
			c.field.trees.append(c._middle(t))
	for cls: String in ["fighter", "cleric"]:
		c._join(HeroFactory.roll(data_, c.rng, cls, "human", true))
	for i in c.tavern_places():
		c.tavern.append(c._visitor())
	c.quests.refill()
	return c

## How far the land is known: the fog moves back in cycles 2 and 3, then stays.
func known_tiles() -> int:
	return mini(town.n / 2, HOME + 3 * clampi(cycle - 1, 0, 2))

func known(area: Rect2i) -> bool:
	var k := known_tiles()
	return Rect2i(town.n / 2 - k, town.n / 2 - k, 2 * k, 2 * k).encloses(area)

func event(what: String, more := {}) -> void:
	more["what"] = what
	events.append(more)

func in_raid() -> bool:
	return field.result == Raid.Result.RUNNING

func gear_tier() -> int:
	return mini(3, cycle)

func season() -> int: ## 0 spring .. 3 winter
	return ticks / int(data.tuning("SEASON_TICKS")) % 4

func ledger() -> Ledger:
	return Ledger.new(data, town, heroes, season())

func odds(source: String) -> Dictionary:
	for row: Dictionary in data.rows("Loot"):
		if row.source == source:
			return row
	return {}

func how_many(id: String, min_tier := 1) -> int:
	var n := 0
	for b in town.buildings:
		n += int(b.works() and b.id == id and b.tier() >= min_tier)
	return n

# ---------- time ----------

func frame(dt: float) -> void:
	if over or won:
		return
	played += dt
	if not (in_raid() and field.time > OVERTIME):
		clock += dt
	field.hooks(dt)
	if clock >= _tick_sec:
		clock -= _tick_sec
		tick()
	_construction(dt)
	if in_raid():
		field.act(dt)
		if field.rescued:
			_weatherman()
		elif field.result == Raid.Result.LOST:
			over = true
			event("game_over")
	else:
		field.calm(dt)
		if strolls:
			_stroll(dt)

func _construction(dt: float) -> void:
	for b in town.buildings:
		if not b.alive or not (b.upgrading or not b.built):
			continue
		b.work_left -= dt
		if b.work_left > 1e-9:
			continue
		if b.built:
			finish_upgrade(b)
		else:
			b.built = true
			event("built", {"building": b})
			_town_changed()

func finish_upgrade(b: Town.Building) -> void:
	b.upgrading = false
	b.level += 3
	b.max_durability = Ledger.at_level(data.row("Buildings", b.id), "durability", b.level)
	b.durability = b.max_durability
	if b.id == "temple":
		b.revives += 1
	event("upgraded", {"building": b})
	_town_changed()
	_check_rank()

## From tile to free tile, near the building a hero runs or the Monolith. A raid starts from where they stand.
func _stroll(dt: float) -> void:
	for h in heroes:
		if h.status != Hero.Status.ACTIVE:
			_walks.erase(h)
			continue
		if not _walks.has(h):
			_walks[h] = [Vector2(h.x, h.y), _steps.range_f(0.0, 3.0)]
		var walk: Array = _walks[h]
		if walk[1] > 0.0:
			walk[1] -= dt
			continue
		var gap: Vector2 = walk[0] - Vector2(h.x, h.y)
		if gap.length() > 1.0:
			var step := gap.limit_length(STROLL * dt)
			h.x += step.x
			h.y += step.y
			continue
		var job := managed_by(h)
		var home := Vector2(0, 84) if job == null else _centre(job) + Vector2(0, (job.rect.size.y * 0.5 + 0.6) * Raid.TILE)
		var here := _tile(Vector2(h.x, h.y))
		var best := INF
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var t := here + d
			if not known(Rect2i(t, Vector2i.ONE)) or town.in_core(t) or (town.building_at(t) != null and town.building_at(t).blocks()):
				continue
			var p := _middle(t) + Vector2(_steps.range_f(-9.0, 9.0), _steps.range_f(-9.0, 9.0))
			var far := maxf(0.0, p.distance_to(home) - 80.0) + _steps.range_f(0.0, 60.0)
			if far < best:
				best = far
				walk[0] = p
		if _steps.next() < 0.4:
			walk[1] = _steps.range_f(1.0, 5.0)

func _town_changed() -> void:
	town.changed()
	if in_raid():
		field.town_bonuses()

func tick() -> void:
	ticks += 1
	var books := ledger()
	gold = maxi(0, gold + books.gold)
	_eat(books)
	if rocks_owed > 0:
		rocks_owed -= 1
		new_rock()
	_claim_tree()
	_run_buildings()
	if in_raid() and not weather_used and rank < 5 and town.buildings.any(func(b: Town.Building) -> bool: return b.alive and b.id == "tower" and b.durability <= 0.0):
		_weatherman()
		return
	for b in town.buildings:
		if b.alive and b.durability <= 0.0:
			town.remove(b)
			event("collapsed", {"building": b})
			_town_changed()
	_recruit(books)
	if ticks % 4 == 0:
		potions += how_many("magic_mill")
	var temples := _temples()
	_revive_and_heal(books, temples)
	_train(books)
	if ticks % int(data.tuning("CRAFT_TICKS")) == 0:
		for b in town.living():
			armoury.work(b, heroes, gear_tier())
	if not temples.is_empty() and charges < 3 and ticks % 20 == 0:
		charges += 1
	_tavern_tick(1 + int(books.tier("keep") > 0))
	quests.tick(books)
	if not in_raid() and ticks >= next_raid:
		start_raid()
	_check_rank()
	event("tick")

func _eat(books: Ledger) -> void:
	var stock := food + books.food
	famine = stock < books.upkeep
	if not famine:
		food = clampi(stock - books.upkeep, 0, books.food_cap)
		return
	food = 0
	var each: float = data.tuning("FOOD_PER_UNIT")
	var missing := float(books.upkeep - stock)
	while missing > 0.0: # units starve first, from the largest squads
		var big: Hero = null
		for h in heroes:
			if h.units > 1 and (big == null or h.units > big.units):
				big = h
		if big == null:
			break
		big.units -= 1
		missing -= each
	event("famine")
	if missing <= 0.0:
		return
	var weak := Raid.ranked(heroes, func(h: Hero) -> float: return h.hp)
	for h in weak.slice(0, ceili(missing / each)):
		h.starving = true
		if sheet_rules and h.status == Hero.Status.SLEEPING:
			continue
		h.hp -= Hero._round(h.max_hp * float(data.tuning("STARVE_HP_PCT")))
		if not sheet_rules: # the HTML game loses them for good
			if h.hp <= 0.0:
				_lost_for_good(h)
		elif h.status == Hero.Status.QUESTING: # holds out until the quest is over
			h.hp = maxf(h.hp, 1.0)
		elif h.hp <= 0.0:
			_famished(h)

func _lost_for_good(h: Hero) -> void:
	assign(managed_by(h), null)
	heroes.erase(h)
	for t in quests.trips:
		t.party.erase(h)

## Hunger kills no hero: they sleep at their building until there is food again (#466).
func _famished(h: Hero) -> void:
	field.fall(h)
	if h.status == Hero.Status.SLEEPING:
		h.famished = true
		event("famished", {"hero": h})

func managed_by(h: Hero) -> Town.Building:
	return field.managed_by(h)

## Each tick one wild tree near a staffed Forester's Camp becomes a grove of the town.
func _claim_tree() -> void:
	for camp in town.living():
		if not camp.built or camp.id != "foresters_camp" or camp.manager == null:
			continue
		for i in field.trees.size():
			if field.trees[i].distance_to(_centre(camp)) <= 155.0 + camp.tier() * 55.0:
				rng.next() # HTML: id
				var b := _place("tree", _tile(field.trees[i]))
				field.trees.remove_at(i)
				b.built = true
				b.free = sheet_rules # it cost nothing, so chopping it pays nothing
				b.max_durability = 15.0
				b.durability = 15.0
				event("grove", {"building": b})
				_town_changed()
				return

func _run_buildings() -> void:
	var builder := 0
	for b in town.buildings:
		if b.works() and b.id == "builders_hall":
			builder = maxi(builder, b.tier())
	for b in town.buildings:
		if not b.works():
			continue
		var h := b.manager
		if h != null and not Ledger.master_of(data, h, b.id) and can_learn(h, b.id):
			h.job_progress += 1
			if h.job_progress >= _learning_time(b.id):
				h.set_job(Ledger.job_of(data, b.id))
				h.job_progress = 0
				event("job", {"hero": h})
				town.changed()
		if builder >= 2 and b.durability < b.max_durability:
			b.durability = minf(b.max_durability, b.durability + builder * 1.5)
		if builder >= 3 and b.tier() < 3 and not b.upgrading and b.id != "tree" and gold > upgrade_cost(b) * 2.5 and rng.next() < 0.08:
			gold -= upgrade_cost(b)
			_begin_upgrade(b)

## A job is learned only by the class the sheet names for it; signature jobs belong to their class alone.
func can_learn(h: Hero, id: String) -> bool:
	if not sheet_rules:
		return true
	var job := data.row("Jobs", data.row("Buildings", id).job)
	var classes: PackedStringArray = str(job.get("required_class", "any")).split(",")
	return "any" in classes or h.class_id in classes or (int(job.mastery_ticks) > 0 and h.base_class in classes)

func _learning_time(id: String) -> int:
	var t := int(data.row("Jobs", data.row("Buildings", id).job).mastery_ticks)
	return t if t > 0 else 20

func _recruit(books: Ledger) -> void:
	for roll in 2:
		if books.pop_used + roll >= books.pop_cap or food <= 20 or famine:
			continue
		if rng.next() >= 0.45 + books.tier("keep") * 0.15:
			continue
		var open := heroes.filter(func(h: Hero) -> bool: return h.status != Hero.Status.SLEEPING and h.units < squad_cap(h, books))
		if not open.is_empty():
			open[rng.range_i(0, open.size() - 1)].units += 1

## The hero included.
func squad_cap(h: Hero, books: Ledger) -> int:
	h.refresh()
	return 1 + h.command + books.tier("public_bath") + books.tier("keep") * 2

func _temples() -> Array[Town.Building]:
	var out: Array[Town.Building] = []
	for b in town.buildings:
		if b.works() and b.id == "temple":
			out.append(b)
			if b.revives < b.tier():
				b.revive_wait += 1
				if b.revive_wait >= (10 if b.tier() == 1 else 5):
					b.revive_wait = 0
					b.revives += 1
	return out

func _reviver(h: Hero) -> bool:
	return h.base_class == "cleric" and h.level >= int(field.params(data.row("Abilities", "ab_cleric_revive")).min_level)

## Those who can be woken: Clerics who can wake others first, then by level.
func _sleepers() -> Array[Hero]:
	return Raid.ranked(heroes.filter(func(h: Hero) -> bool: return h.status == Hero.Status.SLEEPING and not h.starving and h.asleep <= 0.0),
		func(h: Hero) -> float: return -h.level - (1000.0 if _reviver(h) else 0.0))

func _revive_and_heal(books: Ledger, temples: Array[Town.Building]) -> void:
	for h in heroes:
		h.revive_ticks = maxi(0, h.revive_ticks - 1)
	field.food = food > 0 and not famine
	if food > 0:
		for h in _sleepers():
			var ready := temples.filter(func(b: Town.Building) -> bool: return b.revives > 0)
			if ready.is_empty():
				break
			ready[0].revives -= 1
			h.revive(0.75)
			event("revived", {"hero": h})
	for h in heroes:
		if not famine:
			h.starving = false
			if h.famished:
				h.famished = false
				if h.status == Hero.Status.SLEEPING:
					h.revive(float(data.tuning("REVIVE_MIN_HP")))
					event("revived", {"hero": h})
		h.refresh()
		if not h.starving and h.status == Hero.Status.ACTIVE:
			h.hp = minf(h.max_hp, h.hp + (5 if temples.is_empty() else 15 + books.tier("temple") * 10))
	field.cleric_revives(true, false)
	# a wiped town recovers: when nobody can revive, one hero gets up alone every few ticks
	var down := _sleepers()
	var help := temples.any(func(b: Town.Building) -> bool: return b.revives > 0) or heroes.any(func(h: Hero) -> bool: return _reviver(h) and h.status == Hero.Status.ACTIVE)
	if down.is_empty() or help or not field.food:
		self_wake = 0
		return
	self_wake += 1
	if self_wake >= int(data.tuning("SELF_WAKE_TICKS")):
		self_wake = 0
		down[0].revive(float(data.tuning("REVIVE_MIN_HP")))
		event("revived", {"hero": down[0]})

## Schools share a pool of XP among the heroes of their classes; an Arena trains everybody and helps the schools.
func _train(books: Ledger) -> void:
	for school: Dictionary in training(books).values():
		for h: Hero in school.heads:
			field.xp(h, school.pool / school.heads.size())

## Who trains where: building id -> {pool, heads}. Also for the building's info window.
func training(books: Ledger) -> Dictionary:
	var schools := {}
	var awake := heroes.filter(func(h: Hero) -> bool: return h.status == Hero.Status.ACTIVE)
	for row: Dictionary in data.rows("Buildings"):
		if row.id == "arena" or not row.get("trains") or not books.count.has(row.id):
			continue
		var classes: PackedStringArray = str(row.trains).split(",")
		var heads := awake.filter(func(h: Hero) -> bool: return h.class_id in classes)
		if not heads.is_empty():
			schools[row.id] = {"pool": _pool("TRAIN_POOL", row.id, books) * (1.0 + 0.10 * books.tier("arena")), "heads": heads}
	if books.count.has("arena") and not awake.is_empty():
		schools["arena"] = {"pool": _pool("ARENA_POOL", "arena", books), "heads": awake}
	return schools

func _pool(key: String, id: String, books: Ledger) -> float:
	var tiers := 0
	for b in town.buildings:
		if b.works() and b.id == id:
			tiers += b.tier()
	return float(data.tuning(key)[books.tier(id)]) * (1.0 + 0.10 * (tiers - books.tier(id)))

# ---------- the Tavern ----------

func tavern_places() -> int:
	return 3 + how_many("inn", 3)

func _tavern_tick(pace: int) -> void:
	for i in range(tavern.size() - 1, -1, -1):
		tavern[i].waits -= pace
		if tavern[i].waits <= 0:
			tavern[i] = _visitor()
	var left: Array[int] = []
	var due := 0
	for t in tavern_due:
		if t - pace > 0:
			left.append(t - pace)
		else:
			due += 1
	tavern_due = left
	for i in due:
		if tavern.size() < tavern_places():
			tavern.append(_visitor())
	while tavern.size() < tavern_places() - tavern_due.size():
		tavern.append(_visitor())

func _pick_class() -> String:
	var open: Array[String] = ["fighter", "cleric", "mage"]
	if rank >= 3:
		open.append("thief")
	var weights: Array[float] = []
	var total := 0.0
	for id in open:
		weights.append(maxf(0.15, 1.0 - streak * 0.42) if id == last_class else 1.0)
		total += weights[-1]
	var r := rng.next() * total
	var pick := "fighter"
	for i in open.size():
		r -= weights[i]
		if r <= 0.0:
			pick = open[i]
			break
	streak = streak + 1 if pick == last_class else 1
	last_class = pick
	return "archer" if pick == "fighter" and rng.next() < 0.3 else pick

func _base(id: String) -> String:
	return data.row("Classes", id).base_class

## Someone new at the Tavern; now and then one of the classes the player chose.
func _visitor(free := false) -> Hero:
	var cls := _pick_class()
	var odds_: float = data.tuning("SUB_TAVERN_CHANCE")
	var special := ""
	if subclass != "" and rng.next() < odds_ and (cls == "cleric" if subclass == "paladin" else cls == "mage"):
		special = subclass
	if special == "" and rng.next() < odds_:
		var picks := paths.values().filter(func(id: String) -> bool: return _base(id) == cls)
		if not picks.is_empty():
			special = picks[rng.range_i(0, picks.size() - 1)]
	return HeroFactory.roll(data, rng, special if special != "" else cls, "human", free)

## The classes this player picked: Archduke's path and the cycle paths.
func chosen_classes() -> Array[String]:
	var out: Array[String] = []
	if subclass != "":
		out.append(subclass)
	out.append_array(paths.values())
	return out

func refill_tavern() -> void:
	tavern.clear()
	for i in tavern_places():
		tavern.append(_visitor())

func _join(h: Hero) -> void:
	heroes.append(h)
	field.enlist(h)

func hire_price(h: Hero) -> int:
	return Hero._round(h.hire_cost * pow(float(data.tuning("HIRE_COST_STEP")), heroes.size()))

func hire(h: Hero) -> bool:
	var books := ledger()
	if food <= 0 or gold < hire_price(h) or books.pop_used >= books.pop_cap or not h in tavern:
		return false
	gold -= hire_price(h)
	h.x = 0.0
	h.y = 48.0
	tavern.erase(h)
	_join(h)
	tavern_due.append(int(data.tuning("TAVERN_REFILL_TICKS")))
	_check_rank()
	return true

# ---------- building ----------

func _middle(t: Vector2i) -> Vector2:
	return Vector2(field.px(t.x, 1), field.px(t.y, 1))

func _tile(at: Vector2) -> Vector2i:
	return Vector2i(((at + Vector2.ONE * field.half) / Raid.TILE).floor())

func _centre(b: Town.Building) -> Vector2:
	return Vector2(field.px(b.rect.position.x, b.rect.size.x), field.px(b.rect.position.y, b.rect.size.y))

func _on_lane(t: Vector2i) -> bool:
	return lanes.any(func(d: String) -> bool: return Geometry2D.get_closest_point_to_segment(_middle(t), Vector2.ZERO, Raid.DIRS[d] * field.half * 1.5).distance_to(_middle(t)) < 26.0)

func footprint(id: String) -> Vector2i:
	var text: String = data.row("Buildings", id).get("footprint", "") if data.row("Buildings", id).get("footprint") else "1x1"
	return Vector2i(int(text.get_slice("x", 0)), int(text.get_slice("x", 1))) if real_sizes else Vector2i.ONE

## May the player build this yet?
func unlocked(id: String) -> bool:
	var row := data.row("Buildings", id)
	if not row.in_game or (row.get("requires") and how_many(row.requires) == 0):
		return false
	if not row.get("class_req"):
		return true
	for cls: String in str(row.class_req).split(","):
		if cls in ["fighter", "cleric", "mage"] or (cls == "thief" and rank >= 3) or cls == subclass or cls in paths.values():
			return true
		if cls != "thief" and heroes.any(func(h: Hero) -> bool: return h.class_id == cls):
			return true
	return false

func cost(id: String) -> int:
	var row := data.row("Buildings", id)
	return 0 if row.tutorial_free and not town.living().any(func(b: Town.Building) -> bool: return b.id == id) else int(row.cost_l1)

## "" when the building fits there, else the reason.
func why_not(id: String, at: Vector2i) -> String:
	var area := Rect2i(at, footprint(id))
	if not Rect2i(0, 0, town.n, town.n).encloses(area):
		return "outside"
	if not known(area):
		return "fog"
	if area.intersects(Rect2i(town.n / 2 - 2, town.n / 2 - 2, 4, 4)):
		return "monolith"
	var mine: bool = data.row("Buildings", id).placement == "rock_node"
	if mine and not at in rocks:
		return "needs_rock"
	if not mine and rocks.any(func(r: Vector2i) -> bool: return area.has_point(r)):
		return "rock"
	if not town.can_place(area):
		return "occupied"
	if not sheet_rules and trees_on(area) > 0:
		return "tree" # as in the HTML game; here building clears them
	return ""

func trees_on(area: Rect2i) -> int:
	return field.trees.filter(func(t: Vector2) -> bool: return area.has_point(_tile(t))).size()

## Owner: wild trees may be cut down. It costs nothing and brings nothing. Returns how many fell.
func chop(area: Rect2i) -> int:
	var before := field.trees.size()
	field.trees = field.trees.filter(func(t: Vector2) -> bool: return not area.has_point(_tile(t)))
	return before - field.trees.size()

func _place(id: String, at: Vector2i) -> Town.Building:
	var row := data.row("Buildings", id)
	var b := town.place(id, Town.Kind.TOWER if id == "tower" else Town.Kind.BUILDING, Rect2i(at, footprint(id)), float(row.durability_l1))
	b.built = false
	b.work_left = float(row.build_sec_l1)
	b.revives = int(id == "temple")
	return b

func build(id: String, at: Vector2i) -> Town.Building:
	var price := cost(id)
	if not unlocked(id) or gold < price or why_not(id, at) != "":
		return null
	gold -= price
	rng.next() # HTML: id
	chop(Rect2i(at, footprint(id)))
	var b := _place(id, at)
	b.free = price == 0
	_check_rank()
	return b

func upgrade_cost(b: Town.Building) -> int:
	return int(data.row("Buildings", b.id)["cost_l%d" % (b.level + 3)]) if b.tier() < 3 else 0

func upgrade(b: Town.Building) -> bool:
	if not b.fights() or b.tier() >= 3 or gold < upgrade_cost(b):
		return false
	gold -= upgrade_cost(b)
	_begin_upgrade(b)
	return true

func _begin_upgrade(b: Town.Building) -> void:
	b.upgrading = true
	b.work_left = maxf(2.0, float(data.row("Buildings", b.id)["build_sec_l%d" % (b.level + 3)]))

func refund(b: Town.Building) -> int:
	var row := data.row("Buildings", b.id)
	var paid := 0 if b.free else int(row.cost_l1)
	for t in range(1, b.tier()):
		if t in b.gifts:
			continue
		paid += int(row["cost_l%d" % (1 + 3 * t)])
	return floori(paid * float(data.tuning("DEMOLISH_REFUND")))

## A random free tile, close to the Monolith if there is one; (-1, -1) in a full town.
func free_tile(id: String, near := 11.0) -> Vector2i:
	var close: Array[Vector2i] = []
	var far: Array[Vector2i] = []
	for y in town.n:
		for x in town.n:
			var t := Vector2i(x, y)
			if t in rocks or _on_lane(t) or why_not(id, t) != "" or trees_on(Rect2i(t, Vector2i.ONE)) > 0:
				continue
			(close if _middle(t).length() < near * Raid.TILE else far).append(t)
	var list := far if close.is_empty() else close
	return Vector2i(-1, -1) if list.is_empty() else list[rng.range_i(0, list.size() - 1)]

## A rock for one more Mine: on free grass, else where a wild tree stands, else as soon as a tile is free.
func new_rock() -> Vector2i:
	var at := free_tile("tree")
	if at.x < 0 and not field.trees.is_empty():
		var i := rng.range_i(0, field.trees.size() - 1)
		at = _tile(field.trees[i])
		field.trees.remove_at(i)
	if at.x < 0:
		rocks_owed += 1
	else:
		rocks.append(at)
		event("rock", {"at": at})
	return at

func demolish(b: Town.Building) -> bool:
	if in_raid() or not b.alive:
		return false
	gold += refund(b)
	town.remove(b)
	return true

func move(b: Town.Building, to: Vector2i) -> bool:
	if in_raid() or not b.alive or data.row("Buildings", b.id).placement == "rock_node":
		return false
	if not known(Rect2i(to, b.rect.size)) or Rect2i(to, b.rect.size).intersects(Rect2i(town.n / 2 - 2, town.n / 2 - 2, 4, 4)) or to in rocks:
		return false
	if not town.move(b, to):
		return false
	chop(b.rect)
	return true

## Which way a building faces changes nothing but its looks, so it may turn at any time and for free.
func turn(b: Town.Building, quarters: int) -> void:
	b.turn = posmod(quarters, 4)

## h = null: nobody runs it any more.
func assign(b: Town.Building, h: Hero) -> void:
	if b == null:
		return
	if h != null:
		var old := managed_by(h)
		if old != null:
			old.manager = null
		h.job_progress = 0
	b.manager = h
	town.changed()

## Who runs nothing yet.
func idle_heroes() -> Array[Hero]:
	var busy := {}
	for b in town.buildings:
		if b.alive and b.manager != null:
			busy[b.manager] = true
	return heroes.filter(func(h: Hero) -> bool: return not busy.has(h) and h.status != Hero.Status.QUESTING)

## The best manager for a building without taking anyone from another one: a hero who knows the work, else the present
## one, else somebody without a job who can learn it, else anybody who can. null: nobody fits.
func best_fit(b: Town.Building, idle: Array[Hero]) -> Hero:
	if Ledger.master_of(data, b.manager, b.id):
		return b.manager
	var best: Hero = null
	var top := -INF
	for h in idle:
		var knows := Ledger.master_of(data, h, b.id)
		if not knows and (not can_learn(h, b.id) or b.manager != null and can_learn(b.manager, b.id)):
			continue
		var worth := (4000.0 if knows else 2000.0 if h.job == "" else 0.0) + (1000.0 if h.status == Hero.Status.ACTIVE else 0.0) + h.level
		if worth > top:
			best = h
			top = worth
	return best if best != null else b.manager

# ---------- raids ----------

func start_raid() -> void:
	wave += 1
	field.rank = rank
	field.bosses_beaten = bosses_beaten
	field.spare = sheet_rules
	field.ship_gear = sheet_rules
	field.boss_slot = mini(BossBook.SLOTS - 1, bosses_beaten if cycle == 1 else cycle_bosses) # the last one keeps coming until the cycle is won
	field.rescue = not weather_used and rank < 5
	field.food = food > 0 and not famine
	field.start(wave, next_lane)
	if blessed: # Satos Blessings: stronger for the first minute of this raid
		blessed = false
		var c := mini(cycle, int(data.tuning("ABIL_CYCLE_CAP")))
		var ends: float = data.tuning("SATOS_SEC")
		for gift: Array in [[Effect.Stat.MAX_HP, "SATOS_HP"], [Effect.Stat.ATTACK, "SATOS_ATK"]]:
			field.party.add(Effect.new(gift[0], Effect.Op.ADD, float(data.tuning(gift[1])) * c, Effect.Kind.BUILDING, "satos", ends))
		event("blessed")
	event("raid", {"lane": next_lane, "wave": wave})

func _spoils() -> void:
	raids_survived += 1
	var boss := field.boss_came
	if boss:
		bosses_beaten += 1
		cycle_bosses += 1
	var reward := 140 + wave * 65 + (250 if boss else 0)
	gold += reward
	var loot := []
	if boss:
		var o := odds("Boss raid: slot 1")
		loot = armoury.haul(odds("Boss raid: slot %d" % clampi(field.boss_slot + 1, 1, 7)), heroes, self) if sheet_rules else [armoury.drop_gear(o, heroes, gear_tier()), armoury.drop_unique(o, heroes, gear_tier(), cycle)]
	elif sheet_rules:
		loot = armoury.haul(odds("Raid wave cleared (no boss)"), heroes, self)
	_plan_raid()
	event("raid_won", {"gold": reward, "boss": boss, "loot": loot})

func _plan_raid() -> void:
	next_raid = ticks + RAID_EVERY
	next_lane = lanes[rng.range_i(0, lanes.size() - 1)]
	scouted = scouted_next
	scouted_next = false

## Safety for one raid: it ends immediately without a reward, doesn't count as survived, and the next raid's timer starts.
func sanctuary() -> bool:
	if not in_raid() or charges <= 0:
		return false
	charges -= 1
	field.stop()
	_plan_raid()
	field.cleric_revives(false, false)
	event("sanctuary")
	return true

func use_potion() -> bool:
	if potions <= 0:
		return false
	potions -= 1
	for h in heroes:
		if h.status == Hero.Status.ACTIVE:
			h.refresh()
			h.hp = h.max_hp
			h.cc = ""
			h.cc_time = 0.0
	return true

## Once per game, before Archduke: a falling Tower brings a storm that ends the raid.
func _weatherman() -> void:
	weather_used = true
	field.rescued = false
	for b in town.buildings:
		if b.alive:
			b.durability = maxf(b.durability, ceilf(b.max_durability * 0.5))
	town.wear += 1
	field.stop()
	field.cleric_revives(false, false)
	_plan_raid()
	event("weatherman")

# ---------- ranks and cycles ----------

func score() -> int:
	var s := maxi(0, ledger().pop_cap - 8) * 2 + razed.size() * 260
	for b in town.buildings:
		if b.works() and b.id != "tree" and not b.tutorial:
			s += b.tier() * 22
	for h in heroes:
		if not h.free:
			s += h.level * 12 + h.units * 8
	return s

func ranks() -> Array:
	return data.rows("Progression").filter(func(r: Dictionary) -> bool: return r.kind == "rank")

## Baron to Emperor in cycle 1, then one title per cycle. short: for places with little room.
func title(short := false) -> String:
	if cycle <= 1:
		return ranks()[rank].name
	var all: Array = data.tuning("CYCLE_TITLES")
	return all[mini(cycle - 2, all.size() - 1)][int(short)]

func _check_rank() -> void:
	var all := ranks()
	var s := score()
	while rank < all.size() - 1 and s >= int(all[rank + 1].score_req) and razed.size() >= int(all[rank + 1].strongholds_req):
		rank += 1
		field.rank = rank
		field.rescue = field.rescue and rank < 5
		gold += int(all[rank].reward_gold)
		food += int(all[rank].reward_food)
		var gift: Hero = null
		if rank == 3:
			gift = HeroFactory.roll(data, rng, "thief", "human", true)
		elif all[rank].free_hero:
			gift = _visitor(true)
		if gift != null:
			_join(gift)
		event("rank", {"rank": all[rank], "hero": gift, "pick_subclass": rank == 5 and subclass == ""})
	if not won and (rank == all.size() - 1 and razed.size() >= quests.strongholds().size() if cycle == 1 else cycle_bosses >= 7):
		won = true
		event("cycle_won", {"cycle": cycle})

## The Archduke's path: Paladin, Red Wizard or Astrologer. A free hero of that class joins.
func choose_subclass(id: String) -> Hero:
	if subclass != "" or rank < 5:
		return null
	subclass = id
	var h := HeroFactory.roll(data, rng, _base(id), "human", true)
	_change_class(h, id)
	h.set_level(int(data.tuning("SUB_START_LEVEL")))
	h.name = "%s %s" % [data.row("Classes", id).name, h.name.get_slice(" ", h.name.get_slice_count(" ") - 1)]
	_join(h)
	h.refresh()
	return h

static func _change_class(h: Hero, id: String) -> void:
	h.set_class(id)
	h.set_job(h.data.row("Classes", id).signature_job)

## On to the next cycle. Cycles 2 and 3 start with a path pick; later ones send a hero of any class of this game.
func continue_cycle(path := "") -> Hero:
	if not won:
		return null
	won = false
	cycle += 1
	cycle_bosses = 0
	field.set_cycle(cycle)
	field.reach = known_tiles() * Raid.TILE
	if path != "":
		paths[cycle] = path
	return _gifted(path)

func _gifted(path: String) -> Hero:
	var id := path
	if id == "":
		var pool: Array[String] = ["fighter", "archer", "cleric", "mage", "thief"]
		if subclass != "":
			pool.append(subclass)
		pool.append_array(paths.values())
		id = pool[rng.range_i(0, pool.size() - 1)]
	var h := HeroFactory.roll(data, rng, _base(id), "human", true)
	h.gifted = true
	h.score_cap = int(data.tuning("GIFTED_STAT_CAP"))
	for i in 6:
		var d: Array[int] = []
		for k in 4:
			d.append(rng.range_i(1, 6))
		d.sort()
		h.scores[i] = maxi(h.scores[i], mini(h.score_cap, d[1] + d[2] + d[3]))
	if id != h.class_id:
		_change_class(h, id)
	var row := data.row("Classes", id)
	var main := Hero.SCORES.find(row.prime_stat if row.get("prime_stat") else row.level_stat)
	h.scores[main] = maxi(h.scores[main], 16)
	var top := 1
	for other in heroes:
		top = maxi(top, other.level)
	_join(h)
	h.touch()
	h.set_level(maxi(int(data.tuning("GIFTED_MIN_LEVEL")), top - 2))
	return h
