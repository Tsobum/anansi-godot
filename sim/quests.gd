class_name Quests
extends RefCounted
## Contracts, strongholds, who goes and what they bring back.

class Trip:
	var quest: Dictionary
	var party: Array[Hero]
	var progress := 0.0
	var chance := 0

var c: Campaign
var board: Array[Dictionary] = []
var trips: Array[Trip] = []

func _init(campaign: Campaign) -> void:
	c = campaign

func size() -> int:
	return 4 + c.how_many("scribery", 3)

static func is_stronghold(q: Dictionary) -> bool:
	return q.get("type", "") == "stronghold"

static func _rank(q: Dictionary) -> int:
	return int(q.min_rank if is_stronghold(q) else q.get("min_rank_idx", 0))

func find(id: String) -> Dictionary:
	for q in board:
		if q.id == id:
			return q
	return c.data.row("Encounters", id) if c.data.has_row("Encounters", id) else {}

func strongholds() -> Array:
	return c.data.rows("Encounters").filter(is_stronghold)

## New contracts for free places; a scout contract waits first in line while the next raid's road is unknown.
func refill() -> void:
	var all: Array = c.data.rows("Quests")
	var on_the_way := {}
	var here := {}
	var scouting := false
	for t in trips:
		on_the_way[t.quest.id] = true
		scouting = scouting or bool(t.quest.get("is_scout", false))
	for q in board:
		here[q.id] = true
		scouting = scouting or q.is_scout
	if not c.scouted and not scouting:
		var easy := all.filter(func(q: Dictionary) -> bool: return q.is_scout and q.difficulty == "Easy")
		board.push_front(easy[c.rng.range_i(0, easy.size() - 1)])
		here[board[0].id] = true
	var open := all.filter(func(q: Dictionary) -> bool: return not q.is_scout and int(q.min_rank_idx) <= c.rank and not on_the_way.has(q.id) and not here.has(q.id))
	var near := open.filter(func(q: Dictionary) -> bool: return int(q.min_rank_idx) >= c.rank - 1)
	if near.size() < size():
		near = open
	while board.size() < size() and not near.is_empty():
		board.append(near.pop_at(c.rng.range_i(0, near.size() - 1)))
	var first := board.filter(func(q: Dictionary) -> bool: return q.is_scout)
	board.assign(first + board.filter(func(q: Dictionary) -> bool: return not q.is_scout))

# ---------- who can do it ----------

## Damage of a typical hero of the quest's level, with a full squad and, from rank 1, a common sword.
func _matched(q: Dictionary) -> float:
	var level := 1 + 2 * _rank(q)
	var weapon := 0
	if _rank(q) >= 1:
		weapon = Hero._round(Item.swing_rate(c.data, c.data.row("Equipment", "wpn_iron_sword")) * float(c.data.tuning("GEAR_WPN_SCALE")))
	var squad := maxi(1, floori(float(c.data.tuning("UNIT_CMD_BASE")) * (1.0 + level / float(c.data.tuning("UNIT_CMD_LV_DIV")))))
	var each := (float(c.data.tuning("UNIT_POWER_BASE")) + level * float(c.data.tuning("UNIT_POWER_PER_LV")) + floorf(weapon * float(c.data.tuning("UNIT_POWER_WPN")))) * float(c.data.tuning("UNIT_POWER_MULT"))
	return (float(c.data.row("Classes", "fighter").base_atk) + level * 4 + weapon + squad * each) * float(c.data.tuning("GEAR_TIER_MULT")[c.gear_tier() - 1])

## {tank, healer, job_ok, damage, need, chance}: everything the quest card shows.
func report(q: Dictionary, party: Array[Hero], potion := false) -> Dictionary:
	var hard := is_stronghold(q)
	var pair: bool = hard or q.get("needs_tank_healer", false)
	var job: String = "" if hard or not q.get("req_job") else q.req_job
	var out := {"tank": false, "healer": false, "job": job, "job_ok": job == "", "damage": 0, "chance": 0,
		"need": Hero._round(_matched(q) * (7.0 if hard else float(q.get("req_party_dps", 1.5))))}
	var charm := 0.0
	for h in party:
		out.damage += h.dps_score()
		out.tank = out.tank or h.is_tank()
		out.healer = out.healer or h.is_healer()
		out.job_ok = out.job_ok or h.job == job or h.role() == "Utility"
		charm += h.score[Effect.Stat.CHA]
	if party.is_empty() or (pair and not (out.tank and out.healer)):
		return out
	var r: float = float(out.damage) / out.need if out.need > 0 else 1.0
	out.chance = clampi(Hero._round(85.0 * minf(1.0, r) + minf(13.0, maxf(0.0, r - 1.0) * 26.0) - (0.0 if out.job_ok else float(q.get("job_weight_pct", 0)))
		+ c.ledger().tier("keep") * 5 + (5 if potion else 0) + float(c.data.tuning("STAT_QUEST_PER_PT")) * (charm / party.size() - 10.5)), 5, 98)
	return out

## Tank and healer if needed, someone for the job, then the strongest until the chance is good enough.
func best_party(q: Dictionary, target := 90, without := {}) -> Array[Hero]:
	var free := Raid.ranked(c.heroes.filter(func(h: Hero) -> bool: return h.status == Hero.Status.ACTIVE and not without.has(h)), func(h: Hero) -> float: return -h.dps_score())
	var party: Array[Hero] = []
	var top := int(q.max_heroes)
	var take := func(fits: Callable) -> void:
		for h in free:
			if fits.call(h):
				if not h in party and party.size() < top:
					party.append(h)
				return
	if is_stronghold(q) or q.get("needs_tank_healer", false):
		take.call(func(h: Hero) -> bool: return h.is_tank())
		take.call(func(h: Hero) -> bool: return h.is_healer())
	var job: String = "" if is_stronghold(q) or not q.get("req_job") else q.req_job
	var utility := func(h: Hero) -> bool: return h.role() == "Utility"
	if job != "" and not party.any(func(h: Hero) -> bool: return h.job == job or h.role() == "Utility"):
		var holds := func(h: Hero) -> bool: return h.job == job
		take.call(holds if free.any(holds) else utility)
	for h in free:
		if party.size() >= top or (party.size() >= int(q.min_heroes) and report(q, party).chance >= target):
			break
		if not h in party:
			party.append(h)
	return party

## Who would leave if every contract with at least this chance went at once: [contract, party, chance] each.
## A hero goes only once, so later parties are weaker than their cards say (#473).
func share_out(least := 60) -> Array[Array]:
	var out: Array[Array] = []
	var taken := {}
	var stock := c.food
	for q in board:
		var party := best_party(q, 90, taken)
		var odds: int = report(q, party).chance
		if stock < int(q.food_cost) or odds < least or party.size() < int(q.min_heroes):
			continue
		stock -= int(q.food_cost)
		for h in party:
			taken[h] = true
		out.append([q, party, odds])
	return out

func send(q: Dictionary, party: Array[Hero], potion := false) -> bool:
	if party.size() < int(q.min_heroes) or party.size() > int(q.max_heroes) or c.food < int(q.food_cost) or (potion and c.potions <= 0):
		return false
	if party.any(func(h: Hero) -> bool: return h.status != Hero.Status.ACTIVE) or (is_stronghold(q) and (_rank(q) > c.rank or q.id in c.razed)):
		return false
	var t := Trip.new()
	t.quest = q
	t.party = party.duplicate()
	t.chance = report(q, party, potion).chance
	c.potions -= int(potion)
	c.food -= int(q.food_cost)
	for h in party:
		h.status = Hero.Status.QUESTING
	trips.append(t)
	board.erase(q)
	return true

# ---------- coming home ----------

func tick(books: Ledger) -> void:
	for i in range(trips.size() - 1, -1, -1):
		var t := trips[i]
		t.progress += 1.0 + books.tier("tower") * 0.12
		if t.progress >= float(t.quest.duration_ticks):
			_home(t, books)
			trips.remove_at(i)
	refill()

## The wheel's prize: everyone comes home at once, successful.
func finish_all() -> void:
	var books := c.ledger()
	for t in trips.duplicate():
		t.chance = 100
		_home(t, books)
	trips.clear()
	refill()

func _home(t: Trip, books: Ledger) -> void:
	var q := t.quest
	for h in t.party:
		if h.status == Hero.Status.QUESTING:
			h.status = Hero.Status.ACTIVE
	var luck: float = c.data.tuning("QUEST_XP_MULT")
	var won := c.rng.next() * 100.0 <= t.chance
	var loot := []
	if won:
		c.gold += int(q.reward_gold)
		c.food = mini(books.food_cap, c.food + int(q.reward_food))
		for h in t.party:
			h.gain_xp(float(q.reward_xp) * luck)
		if is_stronghold(q):
			if not q.id in c.razed:
				c.razed.append(q.id)
			var odds := c.odds("Stronghold 1 of the cycle")
			if c.sheet_rules:
				loot = c.armoury.haul(odds if q.id == "sh_1" else c.odds("Stronghold " + str(q.id).trim_prefix("sh_")), t.party, c)
			else:
				loot = [c.armoury.drop_gear(odds, t.party, c.gear_tier()), c.armoury.drop_unique(odds, t.party, c.gear_tier(), c.cycle)]
		elif q.get("loot_item_id"):
			loot = c.armoury.haul(c.odds("Quest: " + q.difficulty), t.party, c, q.loot_item_id) if c.sheet_rules and c.data.quest_loot.has(q.loot_item_id) else _bring(q.loot_item_id, t.party)
		if q.get("is_scout", false):
			if c.in_raid():
				c.scouted_next = true
			else:
				c.scouted = true
	else:
		for h in t.party:
			h.refresh()
			h.hp = maxf(15.0, Hero._round(h.hp * 0.35))
			h.gain_xp(Hero._round(float(q.reward_xp) * 0.25 * luck))
	c.event("quest", {"quest": q, "won": won, "party": t.party, "loot": loot, "chance": t.chance})

## The item a contract promises: worn by whoever in the party it helps most, else sold.
func _bring(id: String, party: Array[Hero]) -> Array:
	if not c.data.quest_loot.has(id):
		c.potions += 1
		return ["potion"]
	var deal: Array = c.data.quest_loot[id]
	var item := Item.new(c.data, id, c.gear_tier(), int(deal[1]), c.armoury.rarity(c.odds("Quest: Easy")))
	var who := c.armoury.give(item, party)
	if who == null:
		c.gold += int(deal[0])
	return [item, who]
