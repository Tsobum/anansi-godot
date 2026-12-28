class_name BossKits
extends RefCounted
## What each boss does. cast() is its main move, tick() its second one. Numbers come from the Abilities tab.
## The order of dice rolls follows the HTML game (tests/test_parity.gd).

## The main move. Sets the next cooldown.
static func cast(raid: Raid, b: Raider) -> void:
	var foes: Array[Hero] = []
	for h in raid.heroes:
		if h.status == Hero.Status.ACTIVE and h.petrified <= 0.0 and h.asleep <= 0.0:
			foes.append(h)
	b.ability_cd = 6.5
	b.casts += 1
	PathKits.protect_from_elements(raid)
	if not (b.boss_id == "chana" and b.casts > 1):
		raid.event("boss_cast", b.x, b.y, {"boss": b})
	match b.boss_id:
		"kosmik": _copies(raid, b)
		"boa": _petrify(raid, b, foes)
		"purger": _lava(raid, b, foes)
		"skadi": _frost_blast(raid, b, foes)
		"waffy": pass # its maul and thick hide are always on; the cast is a roar
		"chana": b.ability_cd = raid.abil.ab_boss_chana_cloud.cooldown_sec # the cloud strikes in tick()
		"artur": _raise_dead(raid, b)
		"ops": _horde_roar(raid, b, foes)
		_:
			match b.kit:
				"goblin_king": _swarm(raid, b)
				"minotaur_champ": _cleave(raid, b, foes)
				"shadow_feral": _blink(raid, b, foes)
				"wyvern_rider": _gale(raid, b, foes)
				"manticore": _venom(raid, b, foes)
				"lich": _dread_fire(raid, b, foes)
				"frost_giant": _glacial_slam(raid, b, foes)

## Timers that run beside the main move.
static func tick(raid: Raid, b: Raider, dt: float) -> void:
	var up: Array[Hero] = []
	for h in raid.heroes:
		if h.status == Hero.Status.ACTIVE:
			up.append(h)
	if b.second_cd > 0.0:
		b.second_cd -= dt
	match b.boss_id:
		"waffy":
			if b.maul > 0.0:
				b.maul -= dt
			if b.second_cd <= 0.0:
				b.second_cd = 1.0
				if raid.rng.next() < float(raid.abil.ab_boss_waffy_maul.chance):
					b.maul = 1.0
		"chana":
			if b.ability_cd <= dt:
				_storm_cloud(raid, b, up)
		"purger":
			if b.second_cd <= 0.0:
				_elementals(raid, b)
		"skadi":
			if b.second_cd <= 0.0:
				var ab: Dictionary = raid.abil.ab_boss_skadi_whirlwind
				var p := raid.params(ab)
				b.second_cd = ab.cooldown_sec
				for h in up:
					if raid.gap(h.x, h.y, b.x, b.y) <= float(ab.radius_px):
						raid.hurt(h, float(p.hit_frozen if h.cc == "frozen" else p.hit) * (b.atk / float(p.atk_ref)))
		"artur":
			if b.second_cd <= 0.0:
				_drain(raid, b, up)
		"gored":
			if b.second_cd <= 0.0:
				_lullaby(raid, b, up)
		"mind_dark_r":
			_dead_march(raid, b)

static func first_second_cd(raid: Raid, id: String) -> float:
	match id:
		"purger": return 4.0
		"skadi": return raid.abil.ab_boss_skadi_whirlwind.cooldown_sec
		"artur": return raid.abil.ab_boss_artur_drain.cooldown_sec
		"gored": return raid.abil.ab_boss_gored_lullaby.cooldown_sec
		"waffy": return 1.0
	return 0.0

# ---------- cycle 1 ----------

static func _swarm(raid: Raid, b: Raider) -> void:
	var ab: Dictionary = raid.abil.ab_boss_summon_swarm
	var n := _call_size(raid, ab, int(ab.cap))
	var g := _goblin(raid)
	for i in n:
		raid.rng.next() # HTML: id
		raid.rng.next() # HTML: animation phase
		var r := raid.new_raider("goblin", g.hp, g.atk, g.armor, g.speed)
		r.x = b.x + (raid.rng.next() - 0.5) * 45.0
		r.y = b.y + (raid.rng.next() - 0.5) * 45.0
		r.summoned = true
	raid.event("summon", b.x, b.y, {"count": n})

static func _goblin(raid: Raid) -> Dictionary:
	var p := raid.params(raid.abil.ab_boss_summon_swarm)
	var strong := float(raid.data.tuning("RAIDER_HP_MULT_R3")) if raid.rank >= 3 else 1.0
	return {"hp": (float(p.minion_hp) + raid.rank * float(p.minion_hp_per_rank)) * strong * float(p.minion_power),
		"atk": (float(p.minion_atk) + raid.rank * float(p.minion_atk_per_rank)) * float(p.minion_power), "armor": float(p.minion_armor), "speed": float(p.minion_speed)}

static func _call_size(raid: Raid, size: Dictionary, cap: int) -> int:
	var alive := 0
	for r in raid.raiders:
		alive += int(r.summoned and r.hp > 0.0)
	return mini(raid.rng.range_i(int(size.count_min), int(size.count_max)), maxi(0, cap - alive))

static func _cleave(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_sweeping_cleave
	var push: float = raid.params(ab).knockback_px
	var knocked: Array[Hero] = []
	for h in foes:
		var dx := h.x - b.x
		var dy := h.y - b.y
		var d := sqrt(dx * dx + dy * dy)
		if d >= float(ab.radius_px):
			continue
		if raid.rng.next() < h.aoe_dodge:
			raid.event("dodged", h.x, h.y)
		else:
			h.hp -= Hero._round(b.atk * float(ab.damage_mult) * raid.taken(h))
		if not h.is_avatar() and not h.has_flag("immune:knockback"):
			var to := raid.free_spot(h.x + dx / maxf(1.0, d) * push, h.y + dy / maxf(1.0, d) * push, 45.0)
			raid.throw(h, to[0], to[1])
		if h.hp <= 0.0:
			raid.fall(h)
			continue
		if b.boss_id == "gus":
			h.hp -= Hero._round(h.max_hp * float(raid.abil.ab_boss_gus_knockback.damage_pct_maxhp))
			if h.hp <= 0.0:
				raid.fall(h)
				continue
		knocked.append(h)
	raid.control(knocked, "stunned", float(ab.duration_sec))
	if b.boss_id == "gus":
		b.ability_cd = raid.abil.ab_boss_gus_knockback.cooldown_sec

static func _blink(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_phase_shift
	var p := raid.params(ab)
	var dist := raid.gap(b.x, b.y, 0, 0)
	if dist > 60.0:
		var ratio := maxf(float(p.stop_px), dist * (1.0 - float(p.blink_share))) / dist
		if raid.blocked(b.x * ratio, b.y * ratio) == null:
			b.x *= ratio
			b.y *= ratio
	b.blur = 1.5
	var fear_r := float(ab.radius_px)
	var soft: Array[Hero] = []
	for h in foes:
		if h.base_class in ["cleric", "mage"] and raid.gap(h.x, h.y, b.x, b.y) < fear_r:
			soft.append(h)
	raid.control(soft, "feared", float(ab.duration_sec))
	# every blink slays one hero near it, or any hero when none is near
	var near: Array[Hero] = []
	var any: Array[Hero] = []
	for h in foes:
		if h.hp > 0.0 and h.status == Hero.Status.ACTIVE:
			any.append(h)
			if raid.gap(h.x, h.y, b.x, b.y) < fear_r * float(p.slay_reach):
				near.append(h)
	var pool := near if not near.is_empty() else any
	var roll := raid.rng.next()
	if not pool.is_empty():
		var victim := pool[int(roll * pool.size())]
		if victim.is_avatar() or victim.class_id == "paladin":
			raid.event("immune", victim.x, victim.y)
		elif victim.base_class == "thief" and raid.rng.next() < 0.3:
			raid.event("dodged", victim.x, victim.y)
		else:
			raid.event("slain", victim.x, victim.y)
			raid.fall(victim)
	if b.boss_id == "sith":
		var far: Array[Hero] = []
		for h in foes:
			if h.status == Hero.Status.ACTIVE and h.base_class in ["archer", "mage", "cleric"] and raid.gap(h.x, h.y, b.x, b.y) < fear_r * float(p.slay_reach):
				far.append(h)
		far = raid.shuffled(far)
		raid.control(far.slice(0, 3 + raid.rng.range_i(0, 5)), "feared", float(raid.abil.ab_boss_sith_fear.duration_sec))

static func _gale(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_gale_gust
	var land: float = raid.params(ab).land_min_px
	var throws: Dictionary = raid.abil.ab_boss_rathloz_throw
	var edge := b.boss_id == "rathloz"
	for h in foes:
		if raid.gap(h.x, h.y, b.x, b.y) >= float(ab.radius_px):
			continue
		if h.is_avatar() or h.has_flag("immune:knockback"):
			raid.event("immune", h.x, h.y)
			continue
		if edge and raid.rng.next() >= float(throws.chance):
			raid.event("holds_on", h.x, h.y)
			continue
		var to := raid.free_spot(0, 0, land)
		if edge:
			var a := atan2(h.y - b.y, h.x - b.x)
			var far := raid.reach - 40.0
			to = raid.free_spot(clampf(cos(a) * far, -far, far), clampf(sin(a) * far, -far, far), land)
			h.slowed = throws.duration_sec
		raid.throw(h, to[0], to[1])
	if edge:
		b.ability_cd = throws.cooldown_sec

static func _venom(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_venom_volley
	b.ability_cd = ab.cooldown_sec
	var struck: Array[Hero] = []
	for h in foes:
		if raid.gap(h.x, h.y, b.x, b.y) < float(ab.radius_px):
			struck.append(h)
	for h in struck:
		var warded := h.poison_ward > 0.0
		if raid.rng.next() < h.aoe_dodge:
			raid.event("dodged", h.x, h.y)
		else:
			h.hp -= Hero._round(b.atk * float(raid.params(ab).warded_mult if warded else ab.damage_mult) * raid.taken(h))
		if h.hp <= 0.0:
			raid.fall(h)
	var standing: Array[Hero] = []
	for h in struck:
		if h.status == Hero.Status.ACTIVE:
			standing.append(h)
	raid.control_most(standing, "paralyzed", float(ab.duration_sec))

static func _dread_fire(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_dread_gaze_fire
	var p := raid.params(ab)
	var near: Array[Hero] = []
	for h in foes:
		if raid.gap(h.x, h.y, b.x, b.y) < float(ab.radius_px):
			near.append(h)
	near = raid.shuffled(near)
	for h: Hero in near.slice(0, Hero._round(near.size() * float(p.target_share))):
		if raid.rng.next() < h.aoe_dodge:
			raid.event("dodged", h.x, h.y)
		else:
			h.hp -= Hero._round(b.atk * float(ab.damage_mult) * raid.taken(h) * raid.fire_share(h))
		if h.hp <= 0.0:
			raid.fall(h)
		elif not h.is_avatar() and raid.rng.next() < float(p.fear_chance):
			h.cc = "feared"
			h.cc_time = ab.duration_sec

static func _glacial_slam(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_glacial_slam
	var sizes: Array = raid.params(ab).targets
	var count := int(sizes[raid.rng.range_i(0, sizes.size() - 1)])
	var picked: Array[Hero] = []
	for h: Hero in raid.shuffled(foes).slice(0, count):
		if h.class_id != "arctic_ranger": # never frozen
			picked.append(h)
	if b.boss_id != "ymir":
		raid.control_most(picked, "frozen", float(ab.duration_sec))
		return
	var y := raid.params(raid.abil.ab_boss_ymir_freeze)
	var warm: Array[Hero] = []
	for h in picked:
		if h.cc != "frozen":
			warm.append(h)
	raid.freeze(warm, minf(float(y.freeze_cap_sec), float(y.base_sec) * (1.0 + float(y.grow_per_cast) * (b.casts - 1))), 0.3)

# ---------- cycle 2 ----------

static func _copies(raid: Raid, b: Raider) -> void:
	var ab: Dictionary = raid.abil.ab_boss_kosmik_copies
	var have: Array[float] = []
	for r in raid.raiders:
		if r.tag == "copy" and r.hp > 0.0 and r.owner == b:
			have.append(r.copy_share)
	for part: float in raid.params(ab).shares:
		if part in have:
			continue
		var c := raid.minion(b, "goblin", Hero._round(b.max_hp * part), b.atk * part, 0.0, b.base_speed)
		c.tag = "copy"
		c.owner = b
		c.copy_share = part
		c.summoned = false
	b.ability_cd = ab.cooldown_sec

## Kosmik's copies: vanish with him, and taunt heroes nearby. Returns true when gone.
static func copy_tick(raid: Raid, c: Raider, dt: float) -> bool:
	if c.owner.hp <= 0.0 or not c.owner in raid.raiders:
		c.hp = 0.0
		return true
	c.copy_taunt_cd -= dt
	if c.copy_taunt_cd <= 0.0:
		var ab: Dictionary = raid.abil.ab_boss_kosmik_copies
		c.copy_taunt_cd = raid.params(ab).taunt_cd_sec
		for h in raid.heroes:
			if h.status == Hero.Status.ACTIVE and not h.is_avatar() and raid.gap(h.x, h.y, c.x, c.y) < float(ab.radius_px):
				h.forced = c
				h.forced_time = ab.duration_sec
	return false

static func _petrify(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_boa_petrify
	for h in foes:
		if h.is_avatar() or h.class_id == "paladin" or h.has_flag("immune:petrify"):
			raid.event("immune", h.x, h.y)
			continue
		h.petrified = ab.duration_sec
		h.petrified_for = 0.0
	b.ability_cd = ab.cooldown_sec

static func _lava(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_purger_lava
	var p := raid.params(ab)
	var k := b.atk / float(p.atk_ref)
	var c := raid.thickest(foes, float(ab.radius_px))
	b.ability_cd = ab.cooldown_sec
	if c == null:
		return
	var cx := c.x
	var cy := c.y
	raid.event("lava", cx, cy)
	for h in foes:
		# a hero that falls moves home, so the centre can move with it, as in the HTML game
		if raid.gap(h.x, h.y, c.x, c.y) > float(ab.radius_px):
			continue
		if raid.rng.next() < h.aoe_dodge:
			raid.event("dodged", h.x, h.y)
			continue
		raid.hurt(h, (float(p.hit_min) + raid.rng.next() * (float(p.hit_max) - float(p.hit_min))) * k, true)
		h.burn = ab.duration_sec
		h.burn_dps = float(p.burn_dps) * k

static func _elementals(raid: Raid, b: Raider) -> void:
	var ab: Dictionary = raid.abil.ab_boss_purger_elementals
	b.second_cd = ab.cooldown_sec
	var w := raid.wave_average()
	var alive := 0
	for r in raid.raiders:
		alive += int(r.tag == "elemental" and r.hp > 0.0)
	var n := mini(raid.rng.range_i(int(ab.count_min), int(ab.count_max)), maxi(0, int(ab.cap) - alive))
	for i in n:
		raid.minion(b, "fire_elemental", Hero._round(w[0]), w[1], 0.0, 48.0).tag = "elemental"
	raid.event("summon", b.x, b.y, {"count": n})

static func _frost_blast(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_skadi_freeze
	var near: Array[Hero] = []
	for h in foes:
		if raid.gap(h.x, h.y, b.x, b.y) <= float(ab.radius_px) and h.cc != "frozen":
			near.append(h)
	raid.freeze(near, float(ab.duration_sec), float(raid.params(ab).fail_chance))
	b.ability_cd = ab.cooldown_sec

static func _storm_cloud(raid: Raid, b: Raider, up: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_chana_cloud
	var k := b.atk / float(raid.params(ab).atk_ref)
	var c := raid.thickest(up, float(ab.radius_px))
	for h in up:
		var cx := c.x if c != null else b.x
		var cy := c.y if c != null else b.y
		if raid.gap(h.x, h.y, cx, cy) <= float(ab.radius_px):
			var d := raid.dice(ab.dice)
			raid.event("bolt", h.x, h.y - 110.0, {"to_x": h.x, "to_y": h.y})
			raid.hurt(h, d * k + h.max_hp * float(ab.damage_pct_maxhp))

static func _raise_dead(raid: Raid, b: Raider) -> void:
	var ab: Dictionary = raid.abil.ab_boss_artur_skeletons
	var alive := 0
	for r in raid.raiders:
		alive += int(r.tag == "skeleton" and r.hp > 0.0)
	var w := raid.wave_average()
	for i in mini(int(ab.count_max), maxi(0, int(ab.cap) - alive)):
		var s := raid.minion(b, "skeleton", Hero._round(w[0]), w[1], 0.0, 48.0)
		s.tag = "skeleton"
		s.unarmed = true
	b.ability_cd = ab.cooldown_sec

static func _drain(raid: Raid, b: Raider, up: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_artur_drain
	var p := raid.params(ab)
	b.second_cd = ab.cooldown_sec
	var drained := 0.0
	for h in up:
		if not h.is_avatar():
			var left := maxf(1.0, h.hp * (1.0 - float(p.hero_hp_lost_pct)))
			drained += h.hp - left
			h.hp = left
	b.hp = minf(b.max_hp, b.hp + minf(b.max_hp * float(p.boss_heal_pct), drained * float(raid.data.tuning("ARTUR_HEAL_PER_DRAIN"))))
	raid.event("drain", b.x, b.y)

# ---------- cycle 3 ----------

static func _horde_roar(raid: Raid, b: Raider, foes: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_ops_fear
	var near: Array[Hero] = []
	for h in foes:
		if raid.gap(h.x, h.y, b.x, b.y) < float(ab.radius_px):
			near.append(h)
	raid.control(near, "feared", float(ab.duration_sec))
	var n := _call_size(raid, raid.abil.ab_boss_summon_swarm, int(ab.cap))
	var g := _goblin(raid)
	for i in n:
		var e := raid.minion(b, "goblin", g.hp * float(raid.params(ab).elite_hp_mult), g.atk, g.armor, 48.0)
		e.tag = "elite"
		e.cc_immune = true
		e.charm_immune = 1e9
	b.ability_cd = ab.cooldown_sec

static func _lullaby(raid: Raid, b: Raider, up: Array[Hero]) -> void:
	var ab: Dictionary = raid.abil.ab_boss_gored_lullaby
	b.second_cd = ab.cooldown_sec
	var awake: Array[Hero] = []
	for h in up:
		if not h.is_avatar():
			awake.append(h)
	for h: Hero in raid.shuffled(awake).slice(0, Hero._round(up.size() * float(raid.params(ab).hero_share))):
		h.asleep = ab.duration_sec
		var home := raid.managed_by(h)
		if home != null:
			h.x = raid.px(home.rect.position.x, home.rect.size.x)
			h.y = raid.px(home.rect.position.y, home.rect.size.y) + 18.0
		raid.event("asleep", h.x, h.y)

static func _dead_march(raid: Raid, b: Raider) -> void:
	var p := raid.params(raid.abil.ab_boss_mdr_waves)
	if b.waves_done >= p.hp_thresholds.size() or raid.roster.is_empty() or b.hp > b.max_hp * float(p.hp_thresholds[b.waves_done]):
		return
	b.waves_done += 1
	var n := maxi(1, Hero._round(raid.roster.size() * float(p.wave_share)))
	for i in n:
		var o: Dictionary = raid.roster[i % raid.roster.size()]
		var r := raid.minion(b, o.kind, o.hp, o.atk, o.armor, o.speed)
		r.heavy = o.heavy
		r.summoned = false
		r.unarmed = true
	raid.event("summon", b.x, b.y, {"count": n})
