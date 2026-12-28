class_name Armoury
extends RefCounted
## Who may wear what, what workshops make, and what drops.

const DUAL: Array[String] = ["One-handed Sword", "Dagger", "Katana", "Pistol", "Instrument"]
const BIG := "Two-handed Weapon"
const MAGES_ONLY := "jeweler"

var data: MasterData
var rng: SimRng
var families: Array[String] = []
var uniques: Array[String] = []

var _plain := {} ## family -> the ordinary tier 1 item
var _groups := {}
var _best := {}
var _crafts := {} ## building -> item types it makes

func _init(data_: MasterData, rng_: SimRng) -> void:
	data = data_
	rng = rng_
	for row: Dictionary in data.rows("Equipment"):
		(families if row.kind == "family" else uniques).append(row.id)
	for id in families:
		_plain[id] = Item.new(data, id)
	for row: Dictionary in data.rows("Buildings"):
		_crafts[row.id] = _list(row.get("crafts", ""))
	for row: Dictionary in data.rows("Equip_Groups"):
		_groups[row.group] = {"types": _list(row.allowed_types), "dual": row.get("dual_wield", false)}

static func _list(text: Variant) -> PackedStringArray:
	var out := PackedStringArray()
	for part in str(text).split(",", false):
		out.append(part.strip_edges())
	return out

func _wields(h: Hero) -> Dictionary:
	return _groups[data.row("Classes", h.class_id).weapon_group]

## In its own slot.
func can_wear(h: Hero, type: String) -> bool:
	match Item.slot_of(type):
		Item.ACCESSORY:
			return true
		Item.ARMOR:
			return type in _groups[data.row("Classes", h.class_id).armor_group].types
		Item.WEAPON:
			return type in _wields(h).types
	return false

## Off-hand: a shield, or a second one-handed weapon for classes that fight with two.
func can_hold(h: Hero, type: String) -> bool:
	var w := _wields(h)
	return type in w.types and (type == "Shield" or (w.dual and type in DUAL))

func can_wear_unique(h: Hero, id: String) -> bool:
	var row := data.row("Equipment", id)
	var lock: String = row.get("class_lock", "") if row.get("class_lock") else ""
	if lock != "" and not data.row("Classes", h.class_id).gear_class in lock.split(","):
		return false
	var type: String = row.equipment_type
	return can_hold(h, type) if Item.slot_of(type) == Item.OFF_HAND else can_wear(h, type)

static func score(item: Item) -> float:
	return item.attack + item.armor + item.hp * 0.2 if item != null else -1.0

static func _big(h: Hero, slot: String) -> bool:
	return h.gear.has(slot) and h.gear[slot].two_handed()

## A sword fits next to a shield, a two-hander doesn't.
static func _clash(h: Hero, item: Item) -> bool:
	return (item.slot == Item.OFF_HAND and _big(h, Item.WEAPON)) or (item.slot == Item.WEAPON and h.gear.has(Item.OFF_HAND) and item.two_handed())

# ---------- drops ----------

func rarity(odds: Dictionary) -> String:
	var r := rng.next() * 100.0
	return "Common" if r < float(odds.common_pct) else "Magic" if r < float(odds.common_pct) + float(odds.magic_pct) else "Rare"

## Goes to the hero it improves most; null when nobody can use it.
func give(item: Item, heroes: Array[Hero]) -> Hero:
	var best: Hero = null
	var gain := 0.0
	for h in heroes:
		if item.unique != "":
			if h.unique() != null or not can_wear_unique(h, item.unique):
				continue
		elif not (can_hold(h, item.type) if item.slot == Item.OFF_HAND else can_wear(h, item.type)):
			continue
		if _clash(h, item):
			continue
		var d := score(item) - score(h.gear.get(item.slot)) + (1.0 if item.unique != "" else 0.0)
		if d > gain:
			gain = d
			best = h
	if best != null:
		best.equip(item)
	return best

func drop_gear(odds: Dictionary, heroes: Array[Hero], tier: int) -> Array: ## [Item, Hero] or []
	var pool: Array[String] = []
	for id in families:
		var type := _plain[id].type as String
		if heroes.any(func(h: Hero) -> bool: return can_wear(h, type)):
			pool.append(id)
	if pool.is_empty():
		return []
	var id := pool[rng.range_i(0, pool.size() - 1)]
	var item := Item.new(data, id, tier, 0, rarity(odds))
	var h := give(item, heroes)
	return [item, h] if h != null else []

func drop_unique(odds: Dictionary, heroes: Array[Hero], tier: int, cycle: int) -> Array:
	var r := rng.next() * 100.0
	var legend := float(odds.legendary_roll_pct)
	var kind := "Legendary" if r < legend else "Unique" if r < legend + float(odds.unique_roll_pct) else ""
	if kind == "":
		return []
	var pool: Array[String] = []
	for id in uniques:
		var row := data.row("Equipment", id)
		if row.rarity == kind and int(row.cycle_available) <= cycle and heroes.any(func(h: Hero) -> bool: return h.unique() == null and can_wear_unique(h, id)):
			pool.append(id)
	if pool.is_empty():
		return []
	var id := pool[rng.range_i(0, pool.size() - 1)]
	var item := Item.new(data, id, mini(3, maxi(int(data.row("Equipment", id).cycle_available), tier)), 0, kind)
	var h := give(item, heroes)
	return [item, h] if h != null else []

## Loot by the sheet's Loot tab: several items per event, each with its chance, and one roll for something special.
## named: the item a contract promised. What helps nobody is sold. Returns [Item, Hero or null] pairs.
func haul(odds: Dictionary, heroes: Array[Hero], c: Campaign, named := "") -> Array:
	var out := []
	var later := mini(c.cycle, 10) - 1
	var shift := minf(float(odds.common_pct), later * float(data.tuning("LOOT_RARITY_SHIFT_PER_CYCLE"))) # from Common to Magic and Rare
	var better := {"common_pct": float(odds.common_pct) - shift, "magic_pct": float(odds.magic_pct) + shift * 0.5}
	for i in int(odds.items_per_event):
		if rng.next() * 100.0 >= float(odds.chance_per_item_pct):
			continue
		var id := named
		if id == "":
			var pool := families.filter(func(f: String) -> bool: return heroes.any(func(h: Hero) -> bool: return can_wear(h, _plain[f].type)))
			if pool.is_empty():
				continue
			id = pool[rng.range_i(0, pool.size() - 1)]
		var item := Item.new(data, id, c.gear_tier(), int(rng.next() * 100.0 < float(odds.plus1_chance_pct)), rarity(better))
		var who := give(item, heroes)
		if who == null:
			c.gold += int(data.tuning("SALE_VALUE")[item.rarity]) * item.tier
		out.append([item, who])
	if float(odds.unique_roll_pct) > 0.0:
		var special := odds.duplicate()
		special.unique_roll_pct = float(odds.unique_roll_pct) + later * float(data.tuning("LOOT_UNIQUE_BONUS_PER_CYCLE"))
		var found := drop_unique(special, heroes, c.gear_tier(), c.cycle)
		if not found.is_empty():
			out.append(found)
	return out

# ---------- workshops ----------

## The best ordinary item this workshop makes for this hero's slot, or null.
func best_craft(h: Hero, building: String, slot: String) -> Item:
	# it depends on the class and on what the hands hold, so each case is worked out once
	var key := "%s %s %s %d" % [h.class_id, building, slot, int(_big(h, Item.WEAPON)) + 2 * int(h.gear.has(Item.OFF_HAND))]
	if not _best.has(key):
		_best[key] = _find_craft(h, building, slot)
	return _best[key]

func _find_craft(h: Hero, building: String, slot: String) -> Item:
	if building == MAGES_ONLY and h.base_class != "mage":
		return null
	var makes: PackedStringArray = _crafts[building]
	var best: Item = null
	var top := -1.0
	var shield := -1.0
	for id in families:
		var it: Item = _plain[id]
		if not it.type in makes:
			continue
		if slot == Item.OFF_HAND:
			if not can_hold(h, it.type) or _big(h, Item.WEAPON):
				continue
		elif it.slot != slot or not can_wear(h, it.type):
			continue
		if h.gear.has(Item.OFF_HAND) and it.type == BIG:
			continue # keeps the shield hand free
		var s := score(it)
		if it.slot == Item.WEAPON and it.type != BIG:
			if shield < 0.0:
				shield = _shield_worth(h)
			s += shield
		if s > top:
			top = s
			best = it
	return best

func _shield_worth(h: Hero) -> float:
	var v := 0.0
	for id in families:
		if _plain[id].type == "Shield" and can_hold(h, "Shield"):
			v = maxf(v, score(_plain[id]))
	return v

## One round of work: fill an empty slot first (highest level first), else improve an item (lowest level first).
func work(b: Town.Building, heroes: Array[Hero], tier: int) -> void:
	var makes: PackedStringArray = _crafts[b.id]
	if makes.is_empty() or not b.fights():
		return
	var who: Hero = null
	var item: Item = null
	var where := ""
	for h in heroes:
		if h.status == Hero.Status.QUESTING or (who != null and h.level <= who.level):
			continue
		for slot in Item.SLOTS:
			if h.gear.has(slot):
				continue
			var it := best_craft(h, b.id, slot)
			if it != null:
				who = h
				item = it
				where = slot
				break
	if who != null:
		var made := Item.new(data, item.family, tier)
		made.slot = where # a second blade goes to the off-hand
		who.equip(made)
		return
	if b.tier() < 2:
		return
	var top := mini(int(data.tuning("GEAR_ENH_MAX")), b.tier() - 1)
	for h in heroes:
		if h.status == Hero.Status.QUESTING or (who != null and h.level >= who.level):
			continue
		for slot: String in h.gear:
			var it := h.gear[slot]
			if it.unique == "" and it.type in makes and (it.enh < top or (b.tier() >= 3 and it.tier < tier)):
				who = h
				item = it
				break
	if who != null:
		var better := Item.new(data, item.family, item.tier if item.enh < top else tier, item.enh + 1 if item.enh < top else item.enh, item.rarity)
		better.slot = item.slot
		who.equip(better)
