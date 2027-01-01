class_name SaveGame
extends RefCounted
## A campaign as plain data (JSON) and back. Between raids only: a raid in progress is played again from its start.

const VERSION := 1
const PLAIN: Array[String] = ["gold", "food", "potions", "charges", "ticks", "clock", "rank", "cycle", "cycle_bosses", "bosses_beaten", "raids_survived", "wave", "next_raid", "next_lane",
	"scouted", "scouted_next", "famine", "won", "over", "subclass", "last_class", "streak", "weather_used", "self_wake", "played", "blessed", "rocks_owed", "real_sizes", "sheet_rules", "strolls"]
const RENAMED_JOBS := {"Smithy": "Smith", "Showmanship": "Showman"} ## old name -> new name, for saves from before
const HERO: Array[String] = ["name", "race", "level", "xp", "score_cap", "units", "cycle", "job", "hire_cost", "free", "gifted", "starving", "famished", "job_progress", "waits", "x", "y", "ability_cd", "revive_ticks", "stone_cure_cd", "crit_cd", "swap", "heal_swap"]
const BUILDING: Array[String] = ["level", "durability", "max_durability", "built", "upgrading", "work_left", "free", "tutorial", "revives", "revive_wait", "fire_cd", "bomb_cd"]

static func pack(c: Campaign) -> Dictionary:
	var out := {"version": VERSION, "size": c.town.n, "rng": c.rng.state, "steps": c._steps.state, "lanes": c.lanes, "razed": c.razed, "tavern_due": c.tavern_due, "paths": c.paths,
		"rocks": c.rocks.map(func(r: Vector2i) -> Array: return [r.x, r.y]), "trees": c.field.trees.map(func(t: Vector2) -> Array: return [t.x, t.y]), "monolith": c.field.monolith, "knights": c.field.knights,
		"heroes": c.heroes.map(_hero), "tavern": c.tavern.map(_hero), "wheel": {"prizes": c.wheel.prizes, "used": c.wheel.used, "opened": c.wheel.opened},
		"board": c.quests.board.map(func(q: Dictionary) -> String: return q.id)}
	for key in PLAIN:
		out[key] = c.get(key)
	out.walks = c.heroes.map(func(h: Hero) -> Array: return [c._walks[h][0].x, c._walks[h][0].y, c._walks[h][1]] if c._walks.has(h) else [])
	out.trips = c.quests.trips.map(func(t: Quests.Trip) -> Dictionary: return {"quest": t.quest.id, "progress": t.progress, "chance": t.chance, "party": t.party.map(func(h: Hero) -> int: return c.heroes.find(h))})
	out.buildings = c.town.living().map(func(b: Town.Building) -> Dictionary:
		var d := {"id": b.id, "x": b.rect.position.x, "y": b.rect.position.y, "w": b.rect.size.x, "h": b.rect.size.y, "gifts": b.gifts, "turn": b.turn, "manager": c.heroes.find(b.manager) if b.manager != null else -1}
		for key in BUILDING:
			d[key] = b.get(key)
		return d)
	return out

static func text(c: Campaign) -> String:
	return JSON.stringify(pack(c), "", false, true)

static func _hero(h: Hero) -> Dictionary:
	h.refresh()
	var d := {"class": h.class_id, "scores": Array(h.scores), "hp": h.hp, "status": h.status, "star_cd": h.star_cd, "gear": {}}
	for key in HERO:
		d[key] = h.get(key)
	for slot in h.gear:
		var it := h.gear[slot]
		d.gear[slot] = [it.unique if it.unique != "" else it.family, it.tier, it.enh, it.rarity]
	return d

## null when the data is not a save this version understands.
static func unpack(data: MasterData, d: Variant) -> Campaign:
	if not d is Dictionary or int(d.get("version", 0)) != VERSION:
		return null
	var c := Campaign.new(data, 1, int(d.size))
	c.rng.state = int(d.rng)
	c._steps.state = int(d.steps)
	for key in PLAIN:
		c.set(key, type_convert(d[key], typeof(c.get(key))))
	c.lanes.assign(d.lanes)
	c.razed.assign(d.razed)
	for t: float in d.tavern_due:
		c.tavern_due.append(int(t))
	for k: Variant in d.paths:
		c.paths[int(k)] = d.paths[k]
	for r: Array in d.rocks:
		c.rocks.append(Vector2i(int(r[0]), int(r[1])))
	for t: Array in d.trees:
		c.field.trees.append(Vector2(t[0], t[1]))
	c.field.monolith = d.monolith
	c.field.knights = int(d.get("knights", 0))
	c.field.rank = c.rank
	c.field.set_cycle(c.cycle)
	c.field.reach = c.known_tiles() * Raid.TILE
	for h: Dictionary in d.heroes:
		c._join(_make_hero(data, h))
		_settle(c.heroes[-1], h)
	for i in c.heroes.size():
		var w: Array = d.walks[i]
		if w.size() == 3:
			c._walks[c.heroes[i]] = [Vector2(w[0], w[1]), w[2]]
	for h: Dictionary in d.tavern:
		c.tavern.append(_make_hero(data, h))
		_settle(c.tavern[-1], h)
	for b: Dictionary in d.buildings:
		var made := c.town.place(b.id, Town.Kind.TOWER if b.id == "tower" else Town.Kind.BUILDING, Rect2i(int(b.x), int(b.y), int(b.w), int(b.h)), b.max_durability)
		if made == null:
			continue
		for key in BUILDING:
			made.set(key, type_convert(b[key], typeof(made.get(key))))
		made.turn = posmod(int(b.get("turn", 0)), 4) # older towns don't have it
		for g: float in b.gifts:
			made.gifts.append(int(g))
		if int(b.manager) >= 0:
			made.manager = c.heroes[int(b.manager)]
	for id: String in d.board:
		if data.has_row("Quests", id):
			c.quests.board.append(data.row("Quests", id))
	for t: Dictionary in d.trips:
		var trip := Quests.Trip.new()
		trip.quest = c.quests.find(t.quest) if data.has_row("Encounters", t.quest) else data.row("Quests", t.quest)
		trip.progress = t.progress
		trip.chance = int(t.chance)
		for i: float in t.party:
			if i >= 0:
				trip.party.append(c.heroes[int(i)])
		c.quests.trips.append(trip)
	for p: Dictionary in d.wheel.prizes:
		c.wheel.prizes.append({"id": p.id, "amount": int(p.amount)})
	c.wheel.used = int(d.wheel.used)
	c.wheel.opened = d.wheel.opened
	c.town.changed()
	return c

static func _make_hero(data: MasterData, d: Dictionary) -> Hero:
	var scores := PackedInt32Array()
	for s: float in d.scores:
		scores.append(int(s))
	var h := Hero.new(data, d["class"], scores, d.race)
	d.job = RENAMED_JOBS.get(d.job, d.job)
	var known: bool = d.job == null or str(d.job) == "" or data.rows("Jobs").any(func(j: Dictionary) -> bool: return j.name == d.job)
	d.job = d.job if known else data.row("Classes", d["class"]).get("signature_job", "") # a save from before a job was renamed
	h.set_job(d.job)
	for key in HERO:
		h.set(key, type_convert(d[key], typeof(h.get(key))))
	for slot: String in d.gear:
		var g: Array = d.gear[slot]
		var it := Item.new(data, g[0], int(g[1]), int(g[2]), g[3])
		it.slot = slot
		h.equip(it)
	for k: String in d.star_cd:
		h.star_cd[k] = d.star_cd[k]
	return h

static func _settle(h: Hero, d: Dictionary) -> void:
	h.status = int(d.status) as Hero.Status
	h.refresh()
	h.hp = d.hp
