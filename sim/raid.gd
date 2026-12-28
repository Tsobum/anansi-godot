class_name Raid
extends RefCounted
## A raid on the town: heroes, raiders, towers, step by step. No drawing: the game reads `events` and positions.
## Positions are in px around the Monolith (32 px = one tile), as in the master data.
## Checked second by second against the HTML game (tests/test_parity.gd); keep the order of dice rolls when changing it.
## Bosses come next (G2 part 2).

const TILE := 32.0
const DIRS: Dictionary[String, Vector2] = {"North": Vector2(0, -1), "Northeast": Vector2(0.71, -0.71), "East": Vector2(1, 0), "Southeast": Vector2(0.71, 0.71),
	"South": Vector2(0, 1), "Southwest": Vector2(-0.71, 0.71), "West": Vector2(-1, 0), "Northwest": Vector2(-0.71, -0.71)}
const CORE_PX := 38.0 ## this close to the Monolith raiders hit it
const CHASE_PX := 32.0
const TREE_PX := 28.0
const ROAD_PX := 14.0

enum Result { RUNNING, WON, LOST }

var data: MasterData
var rng: SimRng
var town: Town
var paths: EnemyPaths
var heroes: Array[Hero] = []
var raiders: Array[Raider] = []
var trees: Array[Vector2] = []
var monolith := 1500.0
var rank := 0
var wave := 0
var time := 0.0
var result := Result.RUNNING
var party := EffectPool.new() ## shared by every hero: auras, town bonuses
var horde := EffectPool.new() ## shared by every raider
var html_pack_bug := false ## HTML v0.14.h-j freeze the Dire Wolves' pack bonus at the first step; only for the comparison test
var food := true ## no food = no revives
var events: Array[Dictionary] = [] ## what happened, for the view: {what, x, y, ...}; the view empties it

var _half: float
var _shock_cd := 0.0
var step_dt := 0.05 ## length of the step being played
var _active: Array[Hero] = []
var _ab := {} ## ability id -> row
var _tower: Dictionary
var _charm: Dictionary
var _min_breach: float
var _walk: float
var _road_mult: float
var _melee: float
var _share: float

func _init(data_: MasterData, town_: Town, heroes_: Array[Hero], rng_: SimRng, rank_ := 0) -> void:
	data = data_
	town = town_
	rng = rng_
	rank = rank_
	heroes = heroes_
	_half = town.n * TILE * 0.5
	paths = EnemyPaths.new(town, EnemyPaths.Rule.MAZE, float(data.tuning("BREACH_DUR_PER_TILE")))
	paths.follow_wear = true
	for h in heroes:
		h.join(party)
	for id: String in ["ab_fighter_taunt_guard", "ab_mage_chain_bolt", "ab_archer_volley", "ab_thief_backstab", "ab_cleric_heal_ward",
			"ab_cleric_charm", "ab_cleric_cure_poison", "ab_cleric_revive", "ab_bld_tower_shot", "ab_bld_barracks_shot", "ab_bld_university_bolt"]:
		_ab[id] = data.row("Abilities", id)
	_tower = MasterData.params(_ab.ab_bld_tower_shot)
	_charm = MasterData.params(_ab.ab_cleric_charm)
	_min_breach = float(data.tuning("BREACH_MIN_SEC").raider)
	_walk = data.tuning("HERO_WALK_SPEED")
	_road_mult = data.tuning("ROAD_SPEED_MULT")
	_melee = data.tuning("RAIDER_MELEE_PX")
	_share = data.tuning("HERO_COMBAT_SHARE")

# ---------- start ----------

func start(wave_: int, dir: String) -> void:
	wave = wave_
	raiders.clear()
	_shock_cd = 0.0
	time = 0.0
	result = Result.RUNNING
	var v := DIRS[dir]
	var opening := wave <= 5 # the first five raids are gentle
	var grow := maxi(0, wave - 5)
	var n := int(data.tuning("FIRST_RAID_SIZE")) if wave == 1 else mini(8, 4 + wave) if opening else mini(20, 8 + grow * 2 + rank)
	var total_units := 0
	for h in heroes:
		total_units += h.units
	var hp_mult := float(data.tuning("RAIDER_HP_MULT_R3")) if rank >= 3 else 1.0 if wave == 1 else float(data.tuning("RAIDER_HP_MULT_EARLY"))
	var atk_mult := 1.0
	if not opening:
		hp_mult *= 1.0 + grow * 0.35 + rank * 0.25 + total_units * 0.02
		atk_mult = 1.0 + grow * 0.22 + rank * 0.18
	var ogres := (1 if wave >= 4 else 0) if opening else maxi(1, grow / 2 + 1)
	for i in n:
		var ogre := i < ogres
		var row: Dictionary = data.raiders["ogre" if ogre else "raider"]
		var r := Raider.new()
		r.heavy = ogre
		rng.next() # the HTML game draws an id here
		r.kind = "ogre" if ogre else _pick_variant() if rank >= 1 else "raider"
		rng.next() # and an animation phase here
		r.max_hp = Hero._round(float(row.hp) * hp_mult)
		r.hp = r.max_hp
		r.base_atk = Hero._round(float(row.atk) * atk_mult)
		r.base_speed = row.spd
		r.base_armor = row.armor
		var spread := (i - (n - 1) / 2.0) * 24.0
		r.x = v.x * (_half + 10.0) - v.y * spread
		r.y = v.y * (_half + 10.0) + v.x * spread
		# Vector2 is 32-bit; the diagonal is written out so positions match the HTML game to the last digit
		if absf(v.x) > 0.5 and absf(v.y) > 0.5:
			var sx := 0.71 * signf(v.x)
			var sy := 0.71 * signf(v.y)
			r.x = sx * (_half + 10.0) - sy * spread
			r.y = sy * (_half + 10.0) + sx * spread
		r.join(horde)
		raiders.append(r)

func _pick_variant() -> String:
	var pool: Array[String] = []
	for entry: Array in data.raiders.min_rank:
		if rank >= int(entry[1]):
			pool.append(entry[0])
	return pool[rng.range_i(0, pool.size() - 1)]

## Gives the raiders their variant's stats; called once after start().
func arm() -> void:
	for r in raiders:
		if data.raiders.variants.has(r.kind):
			r.set_variant(r.kind, data.raiders.variants[r.kind])

# ---------- one step ----------

func step(dt: float) -> void:
	if result != Result.RUNNING:
		return
	step_dt = dt
	time += dt
	party.tick(time)
	horde.tick(time)
	_traits(dt)
	_active = []
	for h in heroes:
		h.own.tick(time)
		h.refresh()
		if h.status == Hero.Status.ACTIVE:
			_active.append(h)
	for r in raiders:
		r.own.tick(time)
		r.refresh()
		r.engaged = 0
	for h in _active:
		if h.target != null:
			(h.target as Raider).engaged += 1
	for h in _active:
		_hero(h, dt)
	_buildings(dt)
	paths.refresh_if_changed()
	if _shock_cd > 0.0:
		_shock_cd -= dt
	for r in raiders:
		if r.hp > 0.0:
			_raider(r, dt)
			if result == Result.LOST:
				return
	var left: Array[Raider] = []
	for r in raiders:
		if r.hp > 0.0:
			left.append(r)
	raiders = left
	if raiders.is_empty():
		_win()

func _win() -> void:
	result = Result.WON
	for h in heroes:
		if h.status == Hero.Status.ACTIVE:
			_xp(h, (45 + wave * 15) * float(data.tuning("RAID_XP_MULT")))
		h.cc = ""
		h.cc_time = 0.0
		h.target = null
	_cleric_revives(false)

## Level 9+ Clerics bring fallen heroes back, highest level first. In a raid each needs a rest afterwards;
## when the raid is over every one of them revives one hero at once.
func _cleric_revives(in_raid: bool) -> void:
	if not food:
		return
	var rule := MasterData.params(_ab.ab_cleric_revive)
	var fallen: Array[Hero] = []
	for h in heroes:
		if h.status == Hero.Status.SLEEPING:
			var at := fallen.size()
			while at > 0 and fallen[at - 1].level < h.level:
				at -= 1
			fallen.insert(at, h)
	for c in heroes:
		if fallen.is_empty():
			return
		if c.base_class != "cleric" or c.level < int(rule.min_level) or c.status != Hero.Status.ACTIVE or (in_raid and c.revive_ticks > 0):
			continue
		var h: Hero = fallen.pop_front()
		h.revive(0.75)
		if in_raid:
			h.x = c.x + (rng.next() - 0.5) * 24.0
			h.y = c.y + (rng.next() - 0.5) * 24.0
			c.revive_ticks = int(rule.cooldown_ticks)
		else:
			c.revive_ticks = 1
		_event("revived", h.x, h.y, {"hero": h})

func _xp(h: Hero, amount: float) -> void:
	if h.gain_xp(amount):
		_event("level_up", h.x, h.y, {"hero": h})

func _event(what: String, x: float, y: float, more := {}) -> void:
	if events.size() < 400:
		more["what"] = what
		more["x"] = x
		more["y"] = y
		events.append(more)

static func _d(ax: float, ay: float, bx: float, by: float) -> float:
	return sqrt((ax - bx) * (ax - bx) + (ay - by) * (ay - by))

# ---------- heroes ----------

func _hero(h: Hero, dt: float) -> void:
	if h.cc_time > 0.0:
		h.cc_time -= dt
		if h.cc_time <= 0.0:
			h.cc = ""
			h.cc_time = 0.0
	if h.poison_ward > 0.0:
		h.poison_ward -= dt
	if h.ability_cd > 0.0:
		h.ability_cd -= dt * h.ability_rate
	h.attacking = false
	var held := h.cc == "frozen" or h.cc == "paralyzed" or h.cc == "stunned"
	if h.base_class == "cleric" and not held and h.ability_cd <= 0.0:
		_cure(h)
	var speed := (_road_mult if _on_road(h.x, h.y) else 1.0) * h.move_speed
	if held:
		return
	if h.cc == "feared":
		var away := _d(h.x, h.y, 0, 0)
		if away > 25.0:
			var run := float(data.tuning("FEAR_SPEED")) * speed * dt
			h.x -= h.x / away * run
			h.y -= h.y / away * run
		return
	var foes := _hostiles()
	if foes.is_empty():
		return
	# spread out: a foe others already fight counts as further away
	var best: Raider = null
	var best_score := INF
	for r in foes:
		var others := r.engaged - (1 if h.target == r else 0)
		var s := _d(r.x, r.y, 0, 0) * 0.8 + _d(r.x, r.y, h.x, h.y) + others * 170.0
		if s < best_score:
			best_score = s
			best = r
	if h.target != best:
		if h.target != null:
			(h.target as Raider).engaged -= 1
		best.engaged += 1
		h.target = best
	var dx := best.x - h.x
	var dy := best.y - h.y
	var dist := sqrt(dx * dx + dy * dy)
	if dist > h.attack_range:
		h.x += dx / dist * _walk * speed * dt
		h.y += dy / dist * _walk * speed * dt
		return
	h.attacking = true
	var dps := h.power * _share
	var twice := h.has_flag("double") and rng.next() < 0.1
	_hit(best, dps * dt * (2.0 if twice else 1.0), h)
	_crit(h, best, dps, dt)
	if h.ability_cd <= 0.0:
		_ability(h, best, foes, dps)

func _hostiles() -> Array[Raider]:
	var out: Array[Raider] = []
	for r in raiders:
		if r.hp > 0.0 and r.charmed <= 0.0:
			out.append(r)
	return out

## Damage after armour. by = the hero who gets the experience for a last hit.
func _hit(r: Raider, raw: float, by: Hero = null) -> void:
	var was_alive := r.hp > 0.0
	r.hp -= raw * (100.0 / (100.0 + r.armor)) * r.damage_taken
	if not was_alive or r.hp > 0.0:
		return
	if r.trait_.has("fortitude") and not r.fortitude_used:
		r.fortitude_used = true
		if rng.next() < float(r.trait_.fortitude):
			r.hp = 1.0
			_event("fortitude", r.x, r.y)
			return
	_event("killed", r.x, r.y, {"raider": r})
	if by != null:
		_xp(by, float(data.tuning("KILL_XP_BOSS" if r.boss else "KILL_XP_RAIDER")))

## Once a second. Only effects give base classes a crit chance (Continental, races, jobs); class crits come with the path classes.
func _crit(h: Hero, r: Raider, dps: float, dt: float) -> void:
	h.crit_cd -= dt
	if h.crit_cd > 0.0:
		return
	h.crit_cd = 1.0
	var chance := h._add[Effect.Stat.CRIT_CHANCE]
	if chance > 0.0 and rng.next() < chance:
		_hit(r, dps * float(data.tuning("CRIT_MULT")), h)
		_event("crit", r.x, r.y)

func _cure(h: Hero) -> void:
	var near: Hero = null
	var nd := INF
	for a in _active:
		if a.cc == "paralyzed" and _d(a.x, a.y, h.x, h.y) < nd:
			nd = _d(a.x, a.y, h.x, h.y)
			near = a
	if near == null:
		return
	var ab: Dictionary = _ab.ab_cleric_cure_poison
	h.ability_cd = ab.cooldown_sec
	near.cc = ""
	near.cc_time = 0.0
	near.poison_ward = 1.5
	near.heal(Hero._round((float(ab.heal_flat) + h.level * float(ab.heal_per_lv)) * h.healing))
	_event("cure", near.x, near.y)

func _ability(h: Hero, foe: Raider, foes: Array[Raider], dps: float) -> void:
	match h.base_class:
		"fighter":
			var ab: Dictionary = _ab.ab_fighter_taunt_guard
			h.ability_cd = ab.cooldown_sec
			for r in foes:
				if _d(r.x, r.y, h.x, h.y) < float(ab.radius_px):
					r.taunted_by = h
					r.taunt_time = data.tuning("TAUNT_SEC")
			_event("taunt", h.x, h.y)
		"mage":
			var ab: Dictionary = _ab.ab_mage_chain_bolt
			h.ability_cd = ab.cooldown_sec
			var struck: Array[Raider] = []
			for r in foes:
				if struck.size() < int(ab.count_max) and _d(r.x, r.y, foe.x, foe.y) < float(ab.radius_px):
					struck.append(r)
			for r in struck:
				_hit(r, dps * float(ab.damage_mult), h)
				_event("bolt", h.x, h.y, {"to_x": r.x, "to_y": r.y})
		"archer":
			var ab: Dictionary = _ab.ab_archer_volley
			h.ability_cd = ab.cooldown_sec
			for r in _closest(foes, h, float(ab.range_px), int(ab.count_max)):
				_hit(r, dps * float(ab.damage_mult), h)
				_event("arrow", h.x, h.y, {"to_x": r.x, "to_y": r.y})
		"thief":
			var ab: Dictionary = _ab.ab_thief_backstab
			h.ability_cd = ab.cooldown_sec
			var mark := foe
			var low := INF
			for r in foes:
				if _d(r.x, r.y, h.x, h.y) < float(ab.range_px) and r.hp < low:
					low = r.hp
					mark = r
			_hit(mark, dps * float(ab.damage_mult), h)
			_event("backstab", mark.x, mark.y)
		"cleric":
			_heal_and_charm(h, foes)

func _closest(foes: Array[Raider], h: Hero, reach: float, count: int) -> Array[Raider]:
	var out: Array[Raider] = []
	var gaps: Array[float] = []
	for r in foes:
		var d := _d(r.x, r.y, h.x, h.y)
		if d >= reach:
			continue
		var at := gaps.size()
		while at > 0 and gaps[at - 1] > d:
			at -= 1
		gaps.insert(at, d)
		out.insert(at, r)
	return out.slice(0, count)

func _heal_and_charm(h: Hero, foes: Array[Raider]) -> void:
	var ab: Dictionary = _ab.ab_cleric_heal_ward
	h.ability_cd = ab.cooldown_sec
	var worst: Hero = null
	var share := INF
	for a in _active:
		if a.hp < a.max_hp and a.hp / a.max_hp < share:
			share = a.hp / a.max_hp
			worst = a
	if worst != null:
		rng.next() # heal-crit roll: its chance is 0 until the Continental line is ported
		worst.heal(Hero._round((float(ab.heal_flat) + h.level * float(ab.heal_per_lv)) * h.healing))
		worst.poison_ward = 3.0
		_event("heal", worst.x, worst.y)
	if foes.size() <= 1:
		return # never charm the last one
	ab = _ab.ab_cleric_charm
	if rng.next() >= (1.0 if rank < int(_charm.full_strength_before_rank) else float(ab.chance)):
		return
	for r in foes:
		if not r.boss and not r.kind in _charm.immune_monsters and r.charm_immune <= 0.0 and _d(r.x, r.y, h.x, h.y) < float(ab.range_px):
			r.charmed = ab.duration_sec
			_event("charm", r.x, r.y)
			return

func _on_road(x: float, y: float) -> bool:
	for b in town.buildings:
		if not b.alive or b.id == "tree":
			continue
		var bx := _px(b.rect.position.x, b.rect.size.x)
		var by := _px(b.rect.position.y, b.rect.size.y)
		var len2 := bx * bx + by * by
		if len2 < 1.0:
			continue
		var t := clampf((x * bx + y * by) / len2, 0.0, 1.0)
		if _d(x, y, t * bx, t * by) <= ROAD_PX:
			return true
	return false

func _px(tile: int, size: int) -> float:
	return (tile + size * 0.5) * TILE - _half

func _fall(h: Hero) -> void:
	h.hp = 0.0
	h.status = Hero.Status.SLEEPING
	h.cc = ""
	h.cc_time = 0.0
	h.x = 0.0
	h.y = 48.0
	for b in town.buildings:
		if b.alive and b.manager == h:
			h.x = _px(b.rect.position.x, b.rect.size.x)
			h.y = _px(b.rect.position.y, b.rect.size.y) + 10.0
	_event("hero_down", h.x, h.y, {"hero": h})

## Gives an ability's buff (the sheet's buff=name:value:seconds) to fighters. Recasting refreshes it, it never stacks with itself.
func give_buff(ability_id: String, to: Array) -> void:
	var text: String = MasterData.params(data.row("Abilities", ability_id)).get("buff", "")
	if text.is_empty():
		return
	var e := Effect.from_sheet_buff(text, "ability:" + ability_id, time)
	if e != null:
		for f: StatHolder in to:
			f.own.add(e)

# ---------- buildings that shoot ----------

func _buildings(dt: float) -> void:
	_cleric_revives(true)
	var foes := _hostiles() # as they stand now; later shots may still hit one that just fell
	for b in town.buildings:
		if not b.alive:
			continue
		b.fire_cd -= dt
		if b.fire_cd > 0.0 or foes.is_empty():
			continue
		var bx := _px(b.rect.position.x, b.rect.size.x)
		var by := _px(b.rect.position.y, b.rect.size.y)
		match b.id:
			"tower":
				_tower_shot(b, bx, by, foes)
			"barracks", "university":
				var ab: Dictionary = _ab.ab_bld_barracks_shot if b.id == "barracks" else _ab.ab_bld_university_bolt
				for r in foes:
					if _d(r.x, r.y, bx, by) <= float(ab.range_px):
						b.fire_cd = ab.cooldown_sec
						_hit(r, float(MasterData.params(ab).damage_per_tier) * tier_of(b))
						_event("arrow" if b.id == "barracks" else "bolt", bx, by, {"to_x": r.x, "to_y": r.y})
						break

## Building levels 1-10 keep the HTML tiers' strength at 1, 4 and 7 until the level curve is designed.
static func tier_of(b: Town.Building) -> int:
	return 1 if b.level < 4 else 2 if b.level < 7 else 3

func _tower_shot(b: Town.Building, bx: float, by: float, foes: Array[Raider]) -> void:
	var tier := tier_of(b)
	var mark: Raider = null
	var near := INF
	for r in foes:
		if _d(r.x, r.y, bx, by) <= float(_tower.range_by_tier[tier]) and _d(r.x, r.y, 0, 0) < near:
			near = _d(r.x, r.y, 0, 0)
			mark = r
	if mark == null:
		return
	b.fire_cd = _ab.ab_bld_tower_shot.cooldown_sec
	var damage := float(_tower.damage_per_tier) * tier
	if b.manager != null and b.manager.job in ["Lookout", "Engineer"]:
		damage *= 1.25
	_event("tower", bx, by, {"to_x": mark.x, "to_y": mark.y, "tier": tier})
	if tier == 1:
		_hit(mark, damage)
		return
	for r in foes:
		if _d(r.x, r.y, mark.x, mark.y) <= float(_tower.splash_by_tier[tier]):
			_hit(r, damage)
			r.slow = _tower.slow_sec_by_tier[tier]

# ---------- raiders ----------

func _traits(dt: float) -> void:
	for r in raiders:
		if r.hp <= 0.0 or r.trait_.is_empty():
			continue
		var t := r.trait_
		if t.has("regen"):
			r.hp = minf(r.max_hp, r.hp + r.max_hp * float(t.regen) * dt)
		if t.has("pack") and not (html_pack_bug and time > dt * 1.5):
			var with_pack := false
			for o in raiders:
				if o != r and o.hp > 0.0 and o.kind == r.kind and _d(o.x, o.y, r.x, r.y) < 70.0:
					with_pack = true
					break
			var bonus: float = t.pack if with_pack else 1.0
			if bonus != r.pack:
				r.pack = bonus
				r.touch()
		if t.has("stun_chance") or t.has("boulder"):
			if r.trick_cd == -1.0:
				r.trick_cd = 2.0 + rng.next() * 3.0
			r.trick_cd -= dt
			if r.trick_cd <= 0.0:
				var victim := _nearest_hero(r, 170.0 if t.has("boulder") else 40.0)
				r.trick_cd = 6.0 if t.has("boulder") else 5.0
				if victim != null:
					r.refresh()
					if t.has("boulder"):
						_hurt(victim, r.atk * float(t.boulder))
						_event("boulder", victim.x, victim.y)
					elif rng.next() < float(t.stun_chance) and victim.cc == "" and not victim.has_flag("immune:knockback"):
						victim.cc = "stunned"
						victim.cc_time = t.stun_sec
						_event("stunned", victim.x, victim.y)
		if t.has("venom_dps") or t.has("paralyze_chance"):
			var victim := _nearest_hero(r, 34.0)
			if victim == null:
				continue
			if t.has("venom_dps") and victim.poison_ward <= 0.0:
				victim.hp -= float(t.venom_dps) * dt
			if t.has("paralyze_chance"):
				r.paralyze_cd -= dt
				if r.paralyze_cd <= 0.0:
					r.paralyze_cd = 4.0
					if rng.next() < float(t.paralyze_chance) and victim.cc == "":
						victim.cc = "paralyzed"
						victim.cc_time = t.paralyze_sec
						_event("paralyzed", victim.x, victim.y)

func _nearest_hero(r: Raider, reach: float) -> Hero:
	var best: Hero = null
	for h in heroes:
		if h.status == Hero.Status.ACTIVE:
			var d := _d(h.x, h.y, r.x, r.y)
			if d < reach:
				reach = d
				best = h
	return best

func _hurt(h: Hero, amount: float) -> void:
	if h.status != Hero.Status.ACTIVE:
		return
	h.refresh()
	h.hp -= amount * h.damage_taken
	if h.hp <= 0.0:
		_fall(h)

func _raider(r: Raider, dt: float) -> void:
	r.attacking = false
	if r.slow > 0.0:
		r.slow -= dt
	if r.charm_immune > 0.0:
		r.charm_immune -= dt
	if r.charmed > 0.0 and _charmed(r, dt):
		return
	if r.taunt_time > 0.0:
		r.taunt_time -= dt
		if r.taunt_time <= 0.0:
			r.taunted_by = null
	var prey: Hero = r.taunted_by if r.taunted_by in _active else null
	if prey != null and _d(prey.x, prey.y, r.x, r.y) > float(data.tuning("TAUNT_MAX_DIST")):
		prey = null # too far: keep walking the maze
	if prey == null:
		for h in _active:
			if _d(h.x, h.y, r.x, r.y) < CHASE_PX:
				prey = h
				break
	if r.route_time > 0.0:
		r.route_time -= dt
		if prey != null and _d(prey.x, prey.y, r.x, r.y) >= _melee:
			prey = null
	var speed := r.speed * (0.5 if r.slow > 0.0 else 1.0) * (0.55 if _in_trees(r.x, r.y) else 1.0)
	if prey != null and _d(prey.x, prey.y, r.x, r.y) < _melee:
		r.stuck = 0.0
		r.breaching = null
		r.attacking = true
		prey.refresh()
		prey.hp -= r.atk / prey.armor_mit * dt * prey.damage_taken * (1.0 - prey.dodge)
		if prey.hp <= 0.0:
			_fall(prey)
		return
	if r.breaching != null and not r.breaching.alive:
		r.breaching = null
		r.stuck = 0.0
	if r.breaching != null:
		_breach(r, speed, dt)
		return
	var tx := prey.x if prey != null else 0.0
	var ty := prey.y if prey != null else 0.0
	var home := _d(r.x, r.y, 0, 0)
	if prey == null and home > CORE_PX:
		var tile := _tile(r.x, r.y)
		var next := paths.step_from(tile)
		if next.x >= 0:
			if next != tile:
				tx = _px(next.x, 1)
				ty = _px(next.y, 1)
		else:
			var wall := paths.target_from(tile)
			if wall != null:
				r.breaching = wall
				r.stuck = 0.0
				if r.boss and not r.enraged:
					r.enraged = true
					r.own.add_all(Effect.parse("attack+100%", Effect.Kind.ABILITY, "enraged"))
				_event("breach", r.x, r.y)
				return
	var dx := tx - r.x
	var dy := ty - r.y
	var dist := sqrt(dx * dx + dy * dy)
	if prey == null and home <= CORE_PX:
		_siege(r, dt)
	elif dist > (4.0 if prey != null else 1.0):
		_move(r, prey, tx, ty, dx, dy, dist, speed * dt)

## Charmed raiders fight their own side. Returns true while the charm lasts.
func _charmed(r: Raider, dt: float) -> bool:
	r.charmed -= dt
	var other: Raider = null
	for o in raiders:
		if o != r and o.hp > 0.0 and o.charmed <= 0.0:
			other = o
			break
	if other == null:
		r.charmed = 0.0
	if r.charmed <= 0.0:
		r.charm_immune = _charm.recharm_immune_sec
	if other != null:
		var dx := other.x - r.x
		var dy := other.y - r.y
		var d := sqrt(dx * dx + dy * dy)
		if d > 20.0:
			r.x += dx / d * r.speed * dt
			r.y += dy / d * r.speed * dt
		else:
			_hit(other, r.atk * dt * (1.0 if rank < int(_charm.full_strength_before_rank) else float(_charm.charmed_damage_mult)))
	if r.charmed > 0.0:
		return true
	r.charmed = 0.0
	return false

func _breach(r: Raider, speed: float, dt: float) -> void:
	var b := r.breaching
	var dx := _px(b.rect.position.x, b.rect.size.x) - r.x
	var dy := _px(b.rect.position.y, b.rect.size.y) - r.y
	var d := sqrt(dx * dx + dy * dy)
	if d > 28.0 + (maxi(b.rect.size.x, b.rect.size.y) - 1) * TILE * 0.5:
		r.x += dx / d * speed * dt
		r.y += dy / d * speed * dt
		return
	r.attacking = true
	var siege := 2.0 if r.boss or r.kind in data.raiders.breach_x2 else 1.5 if r.kind in data.raiders["breach_x1_5"] else 1.0
	if town.damage(b, minf(r.atk * 0.16 * siege, b.max_durability / _min_breach) * dt):
		paths.refresh()
		r.breaching = null
		r.stuck = 0.0
		_event("razed", r.x, r.y, {"building": b})

func _siege(r: Raider, dt: float) -> void:
	r.stuck = 0.0
	r.attacking = true
	monolith = maxf(0.0, monolith - r.atk * dt)
	if _shock_cd <= 0.0:
		_shock_cd = 3.0
		for b in town.buildings:
			if b.alive:
				b.durability = maxf(0.0, b.durability - b.max_durability * (0.03 if r.boss else 0.01))
		town.wear += 1
		_event("shockwave", 0, 0)
	if monolith <= 0.0:
		result = Result.LOST

func _move(r: Raider, prey: Hero, tx: float, ty: float, dx: float, dy: float, dist: float, step_px: float) -> void:
	var nx := r.x + dx / dist * step_px
	var ny := r.y + dy / dist * step_px
	var wall := _blocked(nx, ny)
	if wall == null:
		r.x = nx
		r.y = ny
		r.stuck = maxf(0.0, r.stuck - step_dt * 0.5)
		return
	var tile := _tile(r.x, r.y)
	var next := paths.step_from(tile)
	if next.x >= 0:
		# a way round exists: back to the middle of this tile, then along the route
		var goal := next
		var gx := _px(tile.x, 1) - r.x
		var gy := _px(tile.y, 1) - r.y
		if sqrt(gx * gx + gy * gy) <= 2.0:
			gx = (0.0 if goal == tile else _px(goal.x, 1)) - r.x
			gy = (0.0 if goal == tile else _px(goal.y, 1)) - r.y
		var gd := sqrt(gx * gx + gy * gy)
		if gd == 0.0:
			gd = 1.0
		var go := minf(gd, step_px)
		if _blocked(r.x + gx / gd * go, r.y + gy / gd * go) == null:
			r.x += gx / gd * go
			r.y += gy / gd * go
			r.stuck = maxf(0.0, r.stuck - step_dt * 0.5)
		else:
			r.stuck += step_dt
		if prey != null:
			r.route_time = 2.0
		if r.stuck >= 6.0:
			r.breaching = wall
			_event("breach", r.x, r.y)
		return
	# boxed in and chasing someone: slide along the wall, then break it
	for side: float in [1.0, -1.0]:
		var sx := r.x - side * dy / dist * step_px
		var sy := r.y + side * dx / dist * step_px
		if _blocked(sx, sy) == null:
			r.x = sx
			r.y = sy
			break
	if _d(tx, ty, r.x, r.y) >= dist - 0.15:
		r.stuck += step_dt
		if r.stuck >= 0.75:
			r.breaching = wall
			_event("breach", r.x, r.y)

func _tile(x: float, y: float) -> Vector2i:
	return Vector2i(clampi(floori((x + _half) / TILE), 0, town.n - 1), clampi(floori((y + _half) / TILE), 0, town.n - 1))

func _blocked(x: float, y: float) -> Town.Building:
	for b in town.buildings:
		if b.alive and b.id != "tree" and absf(x - _px(b.rect.position.x, b.rect.size.x)) < b.rect.size.x * TILE * 0.5 + 6.0 \
				and absf(y - _px(b.rect.position.y, b.rect.size.y)) < b.rect.size.y * TILE * 0.5 + 6.0:
			return b
	return null

func _in_trees(x: float, y: float) -> bool:
	for t in trees:
		if _d(x, y, t.x, t.y) < TREE_PX:
			return true
	return false
