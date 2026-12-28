class_name Effect
extends RefCounted
## One bonus or penalty on a fighter. Races, classes, jobs, gear, abilities and buildings all use this and nothing else,
## so a new race or a new buff is a line of data, not new code.
##
## Rule (owner's scaling plan): bonuses of the same kind add up, different kinds multiply.
##   final = (base + every ADD) x (1 + sum of race %) x (1 + sum of job %) x (1 + sum of gear %) ...

enum Stat { STR, DEX, CON, INT, WIS, CHA, ## ability scores: ADD only
	MAX_HP, ATTACK, DAMAGE, ATTACK_SPEED, ARMOR, DODGE, AOE_DODGE, DAMAGE_TAKEN, HEALING, MOVE_SPEED, RANGE, COMMAND, XP, CC_RESIST, CRIT_CHANCE, FLAG }
enum Op { ADD, PERCENT }
enum Kind { RACE, CLASS, JOB, GEAR, UNIQUE, ABILITY, BUILDING, WORLD }

const FOREVER := INF
const STATS := 22
const KINDS := 8
## Short names used in data ("DEX+2; damage+10%; immune:freeze").
const NAMES: Dictionary[String, int] = {"STR": Stat.STR, "DEX": Stat.DEX, "CON": Stat.CON, "INT": Stat.INT, "WIS": Stat.WIS, "CHA": Stat.CHA,
	"hp": Stat.MAX_HP, "attack": Stat.ATTACK, "damage": Stat.DAMAGE, "attack_speed": Stat.ATTACK_SPEED, "armor": Stat.ARMOR, "dodge": Stat.DODGE,
	"aoe_dodge": Stat.AOE_DODGE, "damage_taken": Stat.DAMAGE_TAKEN, "healing": Stat.HEALING, "move_speed": Stat.MOVE_SPEED, "range": Stat.RANGE,
	"command": Stat.COMMAND, "xp": Stat.XP, "cc_resist": Stat.CC_RESIST, "crit_chance": Stat.CRIT_CHANCE}
## Chances are shares of 1, so "dodge+5%" adds 0.05 instead of multiplying.
const CHANCES: Array[int] = [Stat.DODGE, Stat.AOE_DODGE, Stat.CC_RESIST, Stat.CRIT_CHANCE]
## The buff= names already used in the sheet's Abilities tab.
const SHEET_BUFFS: Dictionary[String, String] = {"atk_pct": "damage", "move_spd_pct": "move_speed", "dodge_pct": "dodge",
	"squad_atk_spd_pct": "attack_speed", "target_dmg_taken_pct": "damage_taken"}
## Sheet buffs that are special actions, not stat changes; the ability code handles each by name.
const SPECIAL_BUFFS: Array[String] = ["poison_ward", "taunt_aura", "shield_hp_pct", "cleanse_poison_ward", "revive_target", "flat_dmg_reduction",
	"clone_stat_mult", "taunt_construct", "summon_hp_per_caster_lv", "mirror_images_and_counter", "execute_non_boss_below_hp",
	"invuln_atk_spd_crit", "bear_str", "paladin_avatar_form"]

var stat: Stat
var op: Op
var value: float
var kind: Kind
var source: String ## "race:elf", "ability:war_cry": the same source never counts twice, it refreshes
var flag: String ## Stat.FLAG only, e.g. "immune:freeze"
var until := FOREVER ## battle time in seconds

func _init(stat_: Stat, op_: Op, value_: float, kind_: Kind, source_: String, until_ := FOREVER) -> void:
	stat = stat_
	op = op_
	value = value_
	kind = kind_
	source = source_
	until = until_

## "DEX+2; damage+10%; damage_taken-5%; immune:freeze" -> effects. A typo is an error, never silently ignored.
static func parse(text: String, kind_: Kind, source_: String, until_ := FOREVER) -> Array[Effect]:
	var out: Array[Effect] = []
	for raw in text.split(";", false):
		var part := raw.strip_edges()
		if part.is_empty():
			continue
		var cut := maxi(part.rfind("+"), part.rfind("-"))
		if cut < 0:
			var mark := Effect.new(Stat.FLAG, Op.ADD, 1.0, kind_, source_, until_)
			mark.flag = part
			out.append(mark)
			continue
		var stat_name := part.substr(0, cut).strip_edges()
		var number := part.substr(cut).strip_edges()
		var percent := number.ends_with("%")
		number = number.trim_suffix("%")
		if not NAMES.has(stat_name) or not number.is_valid_float():
			push_error("Effect not understood: '%s' (%s)" % [part, source_])
			continue
		var s: Stat = NAMES[stat_name] as Stat
		var v := number.to_float() / (100.0 if percent else 1.0)
		out.append(Effect.new(s, Op.PERCENT if percent and not s in CHANCES else Op.ADD, v, kind_, source_, until_))
	return out

## The sheet's "atk_pct:0.15:8s" -> an effect that ends 8 s from now; null for the special buffs.
static func from_sheet_buff(text: String, source_: String, now: float) -> Effect:
	var p := text.split(":")
	if not SHEET_BUFFS.has(p[0]):
		if not p[0] in SPECIAL_BUFFS:
			push_error("Unknown buff in the Abilities tab: " + text)
		return null
	var s: Stat = NAMES[SHEET_BUFFS[p[0]]] as Stat
	return Effect.new(s, Op.ADD if s in CHANCES else Op.PERCENT, p[1].to_float(), Kind.ABILITY, source_, now + p[2].trim_suffix("s").to_float())
