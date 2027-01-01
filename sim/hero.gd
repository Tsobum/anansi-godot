class_name Hero
extends StatHolder
## A hero: class + race + scores + level + gear + effects -> the numbers combat uses.

enum Status { ACTIVE, SLEEPING, QUESTING }
const SCORES: Array[String] = ["STR", "DEX", "CON", "INT", "WIS", "CHA"]

var data: MasterData
var id := 0
var name := ""
var class_id: String
var base_class: String ## the class it fights as (a Paladin fights as a Fighter)
var race := "human"
var level := 1:
	set(v):
		level = v
		touch()
var xp := 0.0
var scores: PackedInt32Array ## as rolled, before race and effects
var score_cap := 15
var gear: Dictionary[String, Item] = {}
var units := 1: ## the hero included
	set(v):
		units = v
		touch()
var cycle := 1: ## the campaign's cycle: squads grow with it
	set(v):
		cycle = v
		touch()
var job := ""
var hire_cost := 0
var free := false ## doesn't count against the population cap (its units do)
var gifted := false
var starving := false
var famished := false ## asleep from hunger: gets up when there is food again
var job_progress := 0 ## ticks spent learning the job of the building it runs
var waits := 30 ## ticks until it leaves the Tavern
var hp := 0.0
var status := Status.ACTIVE

# worked out by _recount(); read them after refresh()
var score := PackedInt32Array([0, 0, 0, 0, 0, 0])
var max_hp := 0
var weapon := 0.0
var armor := 0.0
var armor_mit := 1.0
var attack := 0.0
var power := 0
var ability_rate := 1.0
var dodge := 0.0
var aoe_dodge := 0.0
var healing := 1.0
var damage_taken := 1.0
var move_speed := 1.0
var attack_range := 0.0
var command := 1
var xp_rate := 1.0

# battle state
var x := 0.0
var y := 0.0
var ability_cd := 0.0
var revive_ticks := 0 ## game ticks until this Cleric can revive again in a raid
var cc := ""
var cc_time := 0.0
var poison_ward := 0.0
var crit_cd := 0.0
var target: RefCounted ## the Raider it is fighting
var swap := false ## classes with two attacks use them in turn
var heal_swap := false
var avatar_time := 0.0
var avatar_taunt_cd := 0.0
var bonus_weapon := 0.0: ## the Avatar's Holy Avenger
	set(v):
		bonus_weapon = v
		touch()
var bear := false
var fortitude := 0.0 ## Taurean Fortitude, seconds left
var elements := 0.0 ## Protection from Elements
var fire_ward := 0.0
var deathward := false
var growth := 0.0
var petrified := 0.0
var petrified_for := 0.0
var burn := 0.0
var burn_dps := 0.0
var asleep := 0.0 ## Gored's lullaby
var slowed := 0.0
var forced_time := 0.0
var forced: RefCounted ## the Raider that taunts this hero
var stone_cure_cd := 0.0
var reborn := false
var familiar := false ## already called in this raid
var star_cd: Dictionary[String, float] = {"fortitude": 0.0, "gemini": 0.0, "ares": 0.0}
var attacking := false

var _c: Dictionary

func _init(data_: MasterData, class_: String, scores_: PackedInt32Array, race_ := "human") -> void:
	data = data_
	scores = scores_
	set_class(class_)
	set_race(race_)
	refresh()
	hp = max_hp

func set_class(class_: String) -> void:
	class_id = class_
	_c = data.row("Classes", class_)
	base_class = _c.base_class
	own.remove_source("class")
	own.add_all(Effect.parse(_c.get("effects", ""), Effect.Kind.CLASS, "class"))
	touch()

## Races come from the sheet's Races tab once it exists: id, name, effects ("DEX+2; dodge+5%"). Humans have none.
func set_race(race_: String) -> void:
	own.remove_source("race:" + race)
	race = race_
	if data.has_row("Races", race_):
		own.add_all(Effect.parse(data.row("Races", race_).get("effects", ""), Effect.Kind.RACE, "race:" + race_))

## Jobs give personal bonuses through an "effects" column in the Jobs tab, once the sheet has one.
func set_job(job_: String) -> void:
	own.remove_source("job")
	job = job_
	for row: Dictionary in data.rows("Jobs"):
		if row.name == job_:
			own.add_all(Effect.parse(row.get("effects", ""), Effect.Kind.JOB, "job"))

func equip(item: Item) -> void:
	if gear.has(item.slot):
		own.remove_source("gear:" + item.slot)
	gear[item.slot] = item
	for tag in item.fx:
		own.add_all(Effect.parse(Item.FX[tag], Effect.Kind.UNIQUE, "gear:" + item.slot))
	touch()

func unequip(slot: String) -> void:
	gear.erase(slot)
	own.remove_source("gear:" + slot)
	touch()

func set_level(n: int) -> void:
	level = mini(n, int(data.tuning("HERO_LEVEL_CAP")))
	refresh()
	hp = max_hp

## Returns true on a level-up (which also heals the hero).
func gain_xp(amount: float) -> bool:
	refresh()
	var cap := int(data.tuning("HERO_LEVEL_CAP"))
	var per_level := float(data.tuning("XP_PER_LEVEL"))
	if level >= cap:
		xp = 0.0
		return false
	xp += amount * float(data.tuning("XP_RATE")) * xp_rate
	var rose := false
	while level < cap and xp >= level * per_level:
		xp -= level * per_level
		set_level(level + 1)
		rose = true
	if level >= cap:
		xp = 0.0
	return rose

func heal(amount: float) -> void:
	refresh()
	hp = minf(max_hp, hp + amount)

## A new raid begins: nothing carries over from the last one.
func reset_for_raid() -> void:
	petrified = 0.0
	burn = 0.0
	asleep = 0.0
	slowed = 0.0
	forced_time = 0.0
	fire_ward = 0.0
	deathward = false
	reborn = false
	familiar = false
	target = null
	forced = null
	set_bear(false)

## Bear form: more HP while it lasts.
func set_bear(on: bool) -> void:
	if bear == on:
		return
	bear = on
	if on:
		own.add(Effect.new(Effect.Stat.MAX_HP, Effect.Op.ADD, float(MasterData.params(data.row("Abilities", "ab_druid_bear_form")).hp_per_level) * level, Effect.Kind.ABILITY, "bear"))
	else:
		own.remove_source("bear")
	refresh()

func is_avatar() -> bool:
	return avatar_time > 0.0

func start_avatar(seconds: float, weapon_bonus: float) -> void:
	refresh()
	avatar_time = seconds
	avatar_taunt_cd = 0.0
	cc = ""
	cc_time = 0.0
	own.add(Effect.new(Effect.Stat.MAX_HP, Effect.Op.ADD, max_hp, Effect.Kind.ABILITY, "avatar"))
	bonus_weapon = weapon_bonus
	refresh()

func end_avatar() -> void:
	avatar_time = 0.0
	own.remove_source("avatar")
	bonus_weapon = 0.0
	refresh()

func is_ranger() -> bool:
	return class_id.ends_with("_ranger")

func role() -> String:
	return "Healer" if is_healer() else "Tank" if is_tank() else "Utility" if _c.role == "Utility" else "DPS"

func unique() -> Item:
	for slot in gear:
		if gear[slot].unique != "":
			return gear[slot]
	return null

func is_healer() -> bool:
	return base_class == "cleric" or class_id == "druid"

func is_tank() -> bool:
	return base_class == "fighter" and (not gear.has(Item.WEAPON) or not gear[Item.WEAPON].two_handed() or has_flag("tank"))

## Damage score used by quests.
func dps_score() -> int:
	refresh()
	return _round(attack * float(data.tuning("DPS_TIER_W")["C" if is_tank() else _c.dps_tier]))

func _recount() -> void:
	for i in 6:
		var s := scores[i]
		var race_add := 0.0
		for e in own.effects:
			if e.stat == i and e.kind == Effect.Kind.RACE:
				race_add += e.value
		# owner rule: a hero is never created above the cap, whatever the race; gear and buffs may go past it
		var born := s if race_add <= 0.0 else maxi(s, mini(s + int(race_add), score_cap))
		if race_add < 0.0:
			born = maxi(3, s + int(race_add))
		score[i] = born + int(_add[i] - race_add)
	var centre := _t("STAT_CENTER")
	var dex := score[Effect.Stat.DEX] - centre
	var con := 1.0 + _t("STAT_HP_PER_PT") * (score[Effect.Stat.CON] - centre)
	var wis := 1.0 + _t("STAT_HEAL_PER_PT") * (score[Effect.Stat.WIS] - centre)
	var prime: String = _c.get("prime_stat", "")

	# gear
	weapon = bonus_weapon
	armor = 0.0
	var gear_hp := 0.0
	var gear_heal := 1.0
	var base_hp := _round((float(_c.base_hp) + float(_c.hp_per_level) * (level - 1)) * con)
	for slot in Item.SLOTS:
		if not gear.has(slot):
			continue
		var it := gear[slot]
		if slot == Item.WEAPON:
			weapon += it.attack
		elif slot == Item.OFF_HAND:
			weapon += _round(it.attack * _t("OFFHAND_SHARE"))
		elif not data.html: # there, attack on jewels and cloaks is shown but never counted
			weapon += it.attack
		armor += it.armor
		gear_hp += it.hp + base_hp * it.hp_share
		gear_heal += it.heal_bonus
	gear_hp = minf(_round(base_hp * _t("GEAR_HP_CAP")), _round(gear_hp))

	# HP: class and CON at every level, CON compounding, gear, effects
	var rolled := _round(float(_c.base_hp) * con) + (level - 1) * _round(float(_c.hp_per_level) * con)
	var compound := _round(base_hp * (_compound(Effect.Stat.CON) - 1.0))
	var unit_hp := _round(_t("UNIT_HP_PER_CYCLE") * minf(cycle, _t("UNIT_CMD_CYCLE_CAP")) * units)
	var new_max := maxi(1, _round(_final(Effect.Stat.MAX_HP, rolled + compound + gear_hp + unit_hp)))
	if max_hp > 0:
		hp = hp + new_max - max_hp if new_max > max_hp and status != Status.SLEEPING else minf(hp, new_max)
	max_hp = new_max

	# attack: hero + weapon + squad, times main score, level growth and DEX
	var each := (_t("UNIT_POWER_BASE") + level * _t("UNIT_POWER_PER_LV") + floorf(weapon * _t("UNIT_POWER_WPN"))) * _t("UNIT_POWER_MULT")
	var squad := (units - 1) * each + each / _t("UNIT_POWER_MULT") # the hero's own share keeps full strength
	var main := 1.0
	if prime != "":
		main += _t("STAT_DMG_PER_PT") * (score[SCORES.find(prime)] - centre)
	var grow: String = prime if prime != "" else _c.get("level_stat", "DEX")
	ability_rate = (1.0 + _t("STAT_SPD_PER_PT") * dex + _add[Effect.Stat.ATTACK_SPEED]) * _times(Effect.Stat.ATTACK_SPEED)
	attack = (float(_c.base_atk) + level * 4 + weapon + squad + _add[Effect.Stat.ATTACK]) * (main * _compound(SCORES.find(grow))) * ability_rate \
		* _times(Effect.Stat.ATTACK) * _times(Effect.Stat.DAMAGE)

	armor = _final(Effect.Stat.ARMOR, armor)
	armor_mit = 1.0 + armor * float(_c.mitigation) / 9.0
	power = _round((attack + max_hp * 0.12) * (1.0 + armor / 20.0))
	var natural := clampf(_t("STAT_DODGE_PER_PT") * dex, 0.0, _t("STAT_DODGE_CAP"))
	dodge = clampf(natural + _add[Effect.Stat.DODGE], 0.0, 0.9)
	aoe_dodge = clampf(float(_c.aoe_dodge_pct) + natural + _add[Effect.Stat.DODGE] + _add[Effect.Stat.AOE_DODGE], 0.0, 0.95)
	healing = (1.0 + _t("HEAL_PER_LV") * (level - 1)) * wis * gear_heal * _final(Effect.Stat.HEALING, 1.0)
	damage_taken = maxf(0.0, _final(Effect.Stat.DAMAGE_TAKEN, 1.0))
	move_speed = maxf(0.0, _final(Effect.Stat.MOVE_SPEED, 1.0))
	attack_range = _final(Effect.Stat.RANGE, float(_c.attack_range_px))
	xp_rate = _final(Effect.Stat.XP, 1.0)
	command = command_in_cycle(cycle)

## Back on their feet with at least the owner's minimum share of HP.
func revive(share: float) -> void:
	status = Status.ACTIVE
	refresh()
	hp = _round(max_hp * maxf(share, _t("REVIVE_MIN_HP")))
	cc = ""
	cc_time = 0.0

## Units this hero can lead (Public Bath and Keep bonuses come with the economy).
func command_in_cycle(cycle: int) -> int:
	var raw := _t("UNIT_CMD_BASE") * (1.0 + level / _t("UNIT_CMD_LV_DIV") + (score[Effect.Stat.CHA] - 10) / _t("UNIT_CMD_CHA_DIV"))
	return maxi(1, floori(_final(Effect.Stat.COMMAND, raw * minf(cycle, _t("UNIT_CMD_CYCLE_CAP")))))

## Scores above 10 grow a little stronger with every level.
func _compound(stat: int) -> float:
	return pow(1.0 + float(data.tuning("STAT_COMP_PER_PT")) * maxf(0.0, score[stat] - 10), level - 1)

static func _round(v: float) -> int:
	return floori(v + 0.5)

func _t(key: String) -> float:
	return data.tuning(key)
