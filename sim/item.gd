class_name Item
extends RefCounted
## A weapon, armour piece, shield or accessory a hero owns. family = Equipment id, or unique = the Unique's id.

const WEAPON := "Weapon"
const ARMOR := "Armor"
const OFF_HAND := "Off-hand"
const ACCESSORY := "Accessory"
const SLOTS: Array[String] = [WEAPON, ARMOR, OFF_HAND, ACCESSORY]
const BODY: Array[String] = ["Plate Armor", "Chain Mail", "Leather Armor", "Robes (Cloth)"]
const JEWELS: Array[String] = ["Ring", "Amulet", "Cloak"]
const OFF: Array[String] = ["Shield", "Pistol", "Instrument"]
const HEAL_FAMILIES: Array[String] = ["acc_holy_symbol", "acc_totem"]
## The fx tags of the Equipment tab as effects; "rebirth", "double" and "tank" stay flags.
const FX: Dictionary[String, String] = {"noFreeze": "immune:freeze", "noKnock": "immune:knockback", "noPetrify": "immune:petrify", "dr5": "damage_taken-5%",
	"ccRes": "cc_resist+35%", "range20": "range+20", "range25": "range+25", "heal20": "healing+20%", "tank": "tank", "double": "double", "rebirth": "rebirth"}

var family: String
var unique: String
var tier: int
var enh: int
var rarity: String
var slot: String
var type: String
var attack: int
var armor: int
var hp: int
var hp_share: float ## of the hero's base HP
var heal_bonus: float
var fx: Array[String] = []

func _init(data: MasterData, id: String, tier_ := 1, enh_ := 0, rarity_ := "Common") -> void:
	var row := data.row("Equipment", id)
	tier = tier_
	enh = enh_
	rarity = rarity_
	type = row.equipment_type
	slot = slot_of(type)
	var power: float = data.tuning("GEAR_TIER_MULT")[tier - 1] * (1.0 + float(data.tuning("GEAR_ENH_PER")) * enh) * float(data.tuning("RARITY_MULT")[rarity])
	var base := row
	if row.kind == "family":
		family = id
		attack = _round(float(row.get("atk_bonus", 0)) * power)
	else:
		unique = id
		base = best_family(data, type)
		attack = int(row.get("atk_bonus", 0))
		armor = _round(float(row.get("armor_bonus", 0)) * float(data.tuning("GEAR_ARM_SCALE")))
		hp = int(row.get("hp_bonus", 0))
		for tag in str(row.get("fx", "")).split(",", false):
			fx.append(tag.strip_edges())
	var rate := swing_rate(data, base)
	if rate > 0.0:
		attack += _round(rate * power * float(data.tuning("GEAR_WPN_SCALE")))
	else:
		armor += _round(float(base.get("armor", 0)) * power * float(data.tuning("GEAR_ARM_SCALE")))
	var chest: float = data.tuning("ARMOR_HP_PCT")[tier - 1]
	hp_share = chest if type in BODY else chest / 2.0 if type == "Shield" or type == "Cloak" else 0.0
	if family in HEAL_FAMILIES:
		heal_bonus = 0.1 * float(data.tuning("GEAR_TIER_MULT")[tier - 1])

static func slot_of(type_: String) -> String:
	return ARMOR if type_ in BODY else ACCESSORY if type_ in JEWELS else OFF_HAND if type_ in OFF else WEAPON

## Weapon damage per second; staves and fist weapons hit at a share of a sword's rate.
static func swing_rate(data: MasterData, row: Dictionary) -> float:
	if row.equipment_type in ["Staff", "Fist Weapons"]:
		return swing_rate(data, data.row("Equipment", "wpn_iron_sword")) * float(data.tuning("STAFF_RATE"))
	return float(row.get("swing_damage", 0)) * float(row.get("weapon_speed", 0))

static func best_family(data: MasterData, type_: String) -> Dictionary:
	var best := {}
	var score := -1.0
	for row: Dictionary in data.rows("Equipment"):
		if row.kind == "family" and row.equipment_type == type_:
			var s := float(row.get("swing_damage", 0)) * float(row.get("weapon_speed", 0)) + float(row.get("armor", 0))
			if s > score:
				score = s
				best = row
	return best

func two_handed() -> bool:
	return type == "Two-handed Weapon" or type == "Bow"

static func _round(v: float) -> int:
	return floori(v + 0.5)
