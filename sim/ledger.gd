class_name Ledger
extends RefCounted
## What the town earns, stores and can house right now, worked out from its buildings and people.

const RUN_COST := 2 ## gold per tick for each hero who runs a building

var gold := 0 ## per tick, after wages
var food := 0 ## per tick, before upkeep
var upkeep := 0
var food_cap := 150
var pop_cap := 8
var pop_used := 0
var units := 0
var lines := {"gold": {}, "food": {}} ## where it comes from, for the info window
var best := {} ## building id -> highest tier
var count := {} ## building id -> how many

func _init(data: MasterData, town: Town, heroes: Array[Hero], season: int) -> void:
	var harvest: float = float(data.tuning("FOOD_PROD_MULT")) * float(data.tuning("SEASON_FOOD_MULT")[season])
	var farms := 0
	var tree_gold := 0
	var tree_food := 0
	var market := 0
	for b in town.buildings:
		if not b.works():
			continue
		var row := data.row("Buildings", b.id)
		var job := 1.25 if master_of(data, b.manager, b.id) else 1.0
		var g := int(at_level(row, "gold_tick", b.level))
		var f := int(at_level(row, "food_tick", b.level))
		if b.id != "farm" and g > 0:
			g = Hero._round(g * job)
		if f > 0:
			f = Hero._round(f * job * harvest)
		_line("gold", b.id, g)
		_line("food", b.id, f)
		match b.id:
			"tree":
				tree_gold += g
				tree_food += f
			"farm":
				farms += f
				gold += g
			_:
				gold += g
				food += f
		food_cap += int(at_level(row, "food_storage", b.level))
		var cold := float(data.tuning("WINTER_INN_POP_MULT")) if b.id == "inn" and season == 3 else 1.0
		pop_cap += Hero._round(at_level(row, "pop_cap", b.level) * float(data.tuning("BLD_POP_MULT")) * cold)
		best[b.id] = maxi(best.get(b.id, 0), b.tier())
		count[b.id] = int(count.get(b.id, 0)) + 1
		if b.id == "marketplace":
			market += b.tier()
	var plain := farms
	farms = Hero._round(farms * (1.0 + minf(float(data.tuning("MARKET_BONUS_CAP")), market * 0.10)))
	_line("food", "marketplace_bonus", farms - plain)
	if count.has("foresters_camp"):
		_line("gold", "forester_bonus", Hero._round(tree_gold * 1.25) - tree_gold)
		_line("food", "forester_bonus", Hero._round(tree_food * 1.25) - tree_food)
		tree_gold = Hero._round(tree_gold * 1.25)
		tree_food = Hero._round(tree_food * 1.25)
	food += farms + tree_food
	gold += tree_gold
	if count.has("air_docks"):
		gold += market
		_line("gold", "air_trade", market)
	if count.has("gambling_hall") and count.has("inn"): # the best hall counts, it never stacks
		var bets := int(data.tuning("GAMBLE_INN_LINK")[best.gambling_hall])
		gold += bets
		_line("gold", "gambling_inn", bets)
	for b in town.buildings:
		if b.alive and b.manager != null:
			gold -= RUN_COST
			_line("gold", "wages", -RUN_COST)
	for h in heroes:
		units += h.units
		pop_used += h.units - 1 if h.free else h.units
	upkeep = ceili(units * float(data.tuning("FOOD_PER_UNIT")))
	_line("food", "upkeep", -upkeep)

func tier(id: String) -> int:
	return best.get(id, 0)

func _line(what: String, key: String, amount: int) -> void:
	if amount != 0:
		lines[what][key] = int(lines[what].get(key, 0)) + amount

## The sheet has values for levels 1, 4 and 7; the levels between them come with the balance pass.
static func at_level(row: Dictionary, column: String, level: int) -> float:
	return float(row.get("%s_l%d" % [column, 7 if level >= 7 else 4 if level >= 4 else 1], 0))

static func job_of(data: MasterData, building: String) -> String:
	var job: String = data.row("Buildings", building).get("job", "")
	return data.row("Jobs", job).name if job != "" else ""

## Engineers also run Towers.
static func master_of(data: MasterData, h: Hero, building: String) -> bool:
	return h != null and h.job != "" and (h.job == job_of(data, building) or (building == "tower" and h.job == "Engineer"))
