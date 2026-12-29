class_name BossBook
extends RefCounted
## Which boss comes when, and how strong it is (Bosses tab + the cycle rule).

const SLOTS := 7

static func lineup(data: MasterData, cycle: int) -> Array:
	var out := data.rows("Bosses").filter(func(b: Dictionary) -> bool: return int(b.cycle) == cycle)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.slot) < int(b.slot))
	return out

## slot 0-6. Cycles 1-3 have their own bosses; after that random ones, with Dark Lich or Artur last. Cycle 10 ends with a tougher Elder.
static func pick(data: MasterData, rng: SimRng, cycle: int, slot: int) -> Dictionary:
	if cycle <= 3:
		return lineup(data, cycle)[slot]
	if cycle == int(data.tuning("FINAL_CYCLE")) and slot == SLOTS - 1:
		return data.row("Bosses", "tarasque")
	if slot == SLOTS - 1:
		return data.row("Bosses", "lich" if rng.next() < 0.5 else "artur")
	var all := lineup(data, 1) + lineup(data, 2) + lineup(data, 3)
	return all[rng.range_i(0, all.size() - 1)]

static func rank_mult(rank: int) -> float:
	return 1.0 if rank < 3 else 1.0 + (rank - 2) * 0.22

## {hp, atk, armor}
static func stats(data: MasterData, boss: Dictionary, cycle: int, slot: int, rank: int) -> Dictionary:
	var hp: float
	var atk: float
	var armor := 25.0 * rank_mult(rank)
	if cycle < 2:
		var own := _first_cycle(data, boss, rank)
		hp = own.hp * float((data.tuning("BOSS_HP_CYCLE_1") as Array)[int(boss.slot) - 1]) # cycle 1 only: later cycles grow from the plain numbers
		atk = own.atk
	else:
		# each cycle starts a little above the last one's final boss, then climbs slot by slot
		var last := _first_cycle(data, data.row("Bosses", "lich"), rank)
		var f := 1.0
		for c in range(2, cycle + 1):
			var step := float(data.tuning("CYCLE_SLOT_STEP" if c <= 3 else "ENDLESS_SLOT_STEP"))
			f *= float(data.tuning("CYCLE_FIRST_OVER_LAST")) * pow(step, SLOTS - 1 if c < cycle else slot)
		hp = last.hp * f
		atk = last.atk * f
		armor *= pow(1.25, cycle - 1)
	return {"hp": Hero._round(hp * _mult(boss, "hp_mult")), "atk": Hero._round(atk * _mult(boss, "atk_mult")), "armor": Hero._round(armor * _mult(boss, "armor_mult"))}

static func _mult(boss: Dictionary, col: String) -> float:
	var v: Variant = boss.get(col)
	return 1.0 if v == null or str(v) == "" else float(v)

static func _first_cycle(data: MasterData, boss: Dictionary, rank: int) -> Dictionary:
	var slot := int(boss.slot)
	var late: bool = boss.id != "goblin_king"
	var tier := float(data.tuning("BOSS_HP_MULT_TOP")) if slot >= 5 else float(data.tuning("BOSS_HP_MULT_MID")) if slot >= 2 else 1.0
	return {"hp": Hero._round(float(boss.base_hp) * rank_mult(rank) * float(data.tuning("BOSS_HP_MULT")) * (float(data.tuning("BOSS_HP_MULT_LATE")) if late else 1.0) * tier),
		"atk": Hero._round(float(boss.base_atk) * rank_mult(rank) * float(data.tuning("BOSS_ATK_MULT")) * (float(data.tuning("BOSS_ATK_MULT_LATE")) if late else 1.0))}
