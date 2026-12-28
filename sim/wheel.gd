class_name Wheel
extends RefCounted
## The fortune wheel: every spin has its own set of 8 prizes, drawn before the spin and kept until it is spun.
## The extra Mine is always in it at exactly WHEEL_MINE_PCT. Prizes: {id, amount}.

const WINDOW := 300.0 ## seconds of played time per round of spins
const INSTEAD := 800 ## gold when a prize has nothing to work on

var c: Campaign
var prizes: Array[Dictionary] = []
var used := 0
var opened := -WINDOW ## played time when this round of spins began

func _init(campaign: Campaign) -> void:
	c = campaign

func most_spins() -> int:
	return 1 + c.how_many("gambling_hall", 3)

func spins_left() -> int:
	return most_spins() if c.played - opened >= WINDOW else maxi(0, most_spins() - used)

func seconds_to_wait() -> float:
	return maxf(0.0, WINDOW - (c.played - opened))

func _t(key: String) -> Variant:
	return c.data.tuning(key)

func possible(id: String) -> bool:
	match id:
		"repair":
			return c.town.living().any(func(b: Town.Building) -> bool: return b.durability < b.max_durability)
		"quests", "godspeed":
			return not c.quests.trips.is_empty()
		"masonry":
			return not _upgradable().is_empty()
		"satos":
			return not c.blessed
		"beer":
			return not c.chosen_classes().is_empty()
		"sanctuary":
			return c.ticks >= 300 and c.charges < 3
	return true

func _upgradable() -> Array[Town.Building]:
	return c.town.living().filter(func(b: Town.Building) -> bool: return b.fights() and b.tier() < 3 and b.id != "tree")

func _weighted(list: Array, weights: Array) -> Variant:
	var total := 0.0
	for w: float in weights:
		total += w
	var r := c.rng.next() * total
	for i in list.size():
		r -= weights[i]
		if r < 0.0:
			return list[i]
	return list[-1]

## How the town is doing: 0 well, 1 normally, 2 badly. A poor town wins more.
func _need() -> int:
	var books := c.ledger()
	var net := books.food - books.upkeep
	var hurt := c.town.living().filter(func(b: Town.Building) -> bool: return b.durability < b.max_durability * 0.75).size()
	var luck := 1.0 + 0.25 * (int(c.ticks < 60) + int(c.gold < 150) + int(net < 0 or c.food < 60)) + (0.2 if hurt >= 2 else 0.0)
	if c.gold > 1200 and net > 15 and hurt == 0:
		luck -= 0.35
	return 2 if luck >= 1.2 else 0 if luck <= 0.8 else 1

func _prize(id: String) -> Dictionary:
	if id == "gold" or id == "food":
		return {"id": id, "amount": int(_weighted(_t("WHEEL_AMOUNTS"), _t("WHEEL_AMOUNT_WEIGHTS")[_need()]))}
	return {"id": id, "amount": int(_weighted(_t("WHEEL_POTIONS"), _t("WHEEL_POTION_WEIGHTS")))} if id == "potions" else {"id": id, "amount": 0}

func _draw() -> Dictionary:
	var weights: Dictionary = _t("WHEEL_WEIGHTS")
	var have := prizes.map(func(p: Dictionary) -> String: return p.id)
	var pool := weights.keys().filter(func(id: String) -> bool: return possible(id) and not id in have)
	if pool.is_empty():
		return _prize("gold" if c.rng.next() < 0.5 else "food")
	return _prize(_weighted(pool, pool.map(func(id: String) -> float: return weights[id])))

## The set to show. Prizes that stopped making sense since it was drawn are swapped.
func look() -> Array[Dictionary]:
	if prizes.is_empty():
		while prizes.size() < int(_t("WHEEL_SLOTS")) - 1:
			prizes.append(_draw())
		prizes.insert(c.rng.range_i(0, prizes.size()), {"id": "mine", "amount": 0})
	for i in prizes.size():
		if not possible(prizes[i].id):
			prizes[i] = _draw()
	return prizes

func chance(i: int) -> float:
	var mine := float(_t("WHEEL_MINE_PCT")) / 100.0
	if prizes[i].id == "mine":
		return mine
	var weights: Dictionary = _t("WHEEL_WEIGHTS")
	var total := 0.0
	for p in prizes:
		total += float(weights.get(p.id, 0))
	return float(weights[prizes[i].id]) / total * (1.0 - mine)

## Returns where the wheel stops (-1: no spin left) and gives the prize; more is in the "wheel" event.
func spin() -> int:
	if spins_left() <= 0:
		return -1
	if c.played - opened >= WINDOW:
		opened = c.played
		used = 0
	used += 1
	look()
	var i: int = _weighted(range(prizes.size()), range(prizes.size()).map(chance))
	var won := prizes[i]
	var more := give(won.id, won.amount)
	more.prize = won
	prizes = []
	c.event("wheel", more)
	return i

func give(id: String, amount := 0) -> Dictionary:
	match id:
		"gold":
			c.gold += amount
		"food": # what doesn't fit in the stores is sold
			var fits := clampi(c.ledger().food_cap - c.food, 0, amount)
			c.food += fits
			c.gold += amount - fits
			return {"sold": amount - fits}
		"potions":
			c.potions += amount
		"tavern":
			c.refill_tavern()
		"beer":
			c.refill_tavern()
			if not c.tavern.any(func(h: Hero) -> bool: return h.class_id in c.chosen_classes()):
				var picks := c.chosen_classes()
				c.tavern[c.rng.range_i(0, c.tavern.size() - 1)] = HeroFactory.roll(c.data, c.rng, picks[c.rng.range_i(0, picks.size() - 1)])
		"tree":
			var at := c.free_tile("tree")
			if at.x >= 0:
				c.field.trees.append(c._middle(at))
				return {"at": at}
			c.gold += INSTEAD
			return {"instead": INSTEAD}
		"repair":
			for b in c.town.living():
				b.durability = b.max_durability
			c.town.wear += 1
		"godspeed", "quests":
			if c.quests.trips.is_empty():
				c.gold += INSTEAD
				return {"instead": INSTEAD}
			if id == "godspeed":
				for t in c.quests.trips:
					t.progress += float(t.quest.duration_ticks) * float(_t("WHEEL_GODSPEED"))
			else:
				c.quests.finish_all()
		"masonry":
			var list := _upgradable()
			if list.is_empty():
				c.gold += INSTEAD
				return {"instead": INSTEAD}
			var b := list[c.rng.range_i(0, list.size() - 1)]
			b.gifts.append(b.tier())
			c.finish_upgrade(b)
			return {"building": b}
		"satos":
			c.blessed = true
		"sanctuary":
			c.charges = mini(3, c.charges + 1)
		"mine":
			return {"at": c.new_rock()}
	return {}
