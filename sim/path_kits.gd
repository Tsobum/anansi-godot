class_name PathKits
extends RefCounted
## Subclasses and path classes: Paladin, Red Wizard, Astrologer, the three Rangers, Assassin, Pirate, Druid.
## Everything that grows "per cycle" stops growing at cycle 10 (raid.growth_cycle).

const PATHS: Array[String] = ["forest_ranger", "fire_ranger", "arctic_ranger", "assassin", "pirate", "druid"]

# ---------- every step a hero fights ----------

## Marks left on the target, stars, familiars and once-per-raid moves.
static func while_fighting(raid: Raid, h: Hero, foe: Raider, foes: Array[Raider], dt: float) -> void:
	match h.class_id:
		"astrologer":
			if raid.cycle >= 2:
				foe.stung = raid.data.tuning("SCORP_SEC")
			_stars(raid, h, foe, foes)
		"paladin":
			if raid.cycle >= 3:
				foe.smite = minf(raid.growth_cycle, foe.smite + float(raid.data.tuning("SMITE_HITS_PER_SEC")) * dt)
				foe.smite_time = raid.data.tuning("SMITE_SEC")

static func after_crit(raid: Raid, h: Hero, foes: Array[Raider], dps: float) -> void:
	if h.class_id in PATHS:
		_passives(raid, h, foes)
	elif h.class_id in ["paladin", "red_wizard", "astrologer"] and raid.cycle >= int(raid.data.tuning("SUB_ULT_CYCLE")):
		_ultimate(raid, h, foes)

static func _boss_of(foes: Array[Raider]) -> Raider:
	for r in foes:
		if r.boss:
			return r
	return null

## Taurean Fortitude, Gemini Clone, Ares Knockback: each once a minute.
static func _stars(raid: Raid, h: Hero, foe: Raider, foes: Array[Raider]) -> void:
	var fort: Dictionary = raid.abil.ab_astro_taurean_fortitude
	if h.star_cd.fortitude <= 0.0:
		h.star_cd.fortitude = fort.cooldown_sec
		for a in raid.active:
			if raid.gap(a.x, a.y, h.x, h.y) < float(fort.radius_px):
				a.fortitude = fort.duration_sec
		raid.event("fortitude_star", h.x, h.y)
	var gem: Dictionary = raid.abil.ab_astro_gemini_image
	if h.star_cd.gemini <= 0.0:
		# copies the strongest fighter nearby that isn't a boss, hero or raider
		var source: StatHolder = null
		var power := -INF
		for r in foes:
			if not r.boss and not r.clone and raid.gap(r.x, r.y, h.x, h.y) < 170.0 and r.seen_atk() > power:
				power = r.seen_atk()
				source = r
		for a in raid.active:
			if raid.gap(a.x, a.y, h.x, h.y) < 170.0:
				a.refresh()
				if a.power * raid.share > power:
					power = a.power * raid.share
					source = a
		if source != null:
			h.star_cd.gemini = gem.cooldown_sec
			_twin(raid, source, power * 0.5, float(gem.duration_sec))
	var ares: Dictionary = raid.abil.ab_astro_ares_knockback
	if h.star_cd.ares <= 0.0:
		var fx := foe.x - h.x
		var fy := foe.y - h.y
		var fl := sqrt(fx * fx + fy * fy)
		if fl == 0.0:
			fl = 1.0
		var front: Array[Raider] = []
		for r in foes:
			if not r.boss and raid.gap(r.x, r.y, h.x, h.y) < 140.0 and (r.x - h.x) * fx + (r.y - h.y) * fy > 0.0:
				front.append(r)
		if not front.is_empty():
			h.star_cd.ares = ares.cooldown_sec
			var push: float = raid.params(ares).knockback_px
			for r in front:
				r.x += fx / fl * push
				r.y += fy / fl * push
			raid.event("knockback", h.x, h.y)

static func _twin(raid: Raid, source: StatHolder, atk: float, seconds: float) -> void:
	var c: Raider
	raid.rng.next() # HTML: id
	if source is Raider:
		var r := source as Raider
		c = raid.new_raider(r.kind, maxi(1, Hero._round(r.max_hp * 0.3)), atk, r.base_armor, r.base_speed)
		c.trait_ = r.trait_
		c.heavy = r.heavy
		c.resist = r.resist
		c.rooted = r.rooted
		c.root_immune = r.root_immune
		c.trick_cd = r.trick_cd
		c.fortitude_used = r.fortitude_used
		c.paralyze_cd = r.paralyze_cd
		c.netted = r.netted
		c.stung = r.stung
		c.charm_immune = r.charm_immune
		c.smite = r.smite
		c.smite_time = r.smite_time
		c.smite_step = r.smite_step
		if raid.html_atk_bug:
			c.base_atk = r.base_atk
			c.pack = r.pack
		c.x = r.x + 14.0
		c.y = r.y + 10.0
	else:
		var a := source as Hero
		c = raid.new_raider("hero_twin", maxi(1, Hero._round(a.max_hp * 0.3)), atk, 0.0, 62.0)
		c.x = a.x + 14.0
		c.y = a.y + 10.0
	c.clone = true
	c.charmed = seconds
	raid.event("twin", c.x, c.y)

static func call_familiar(raid: Raid, h: Hero, kind: String, atk_mult: float, seconds: float) -> Raider:
	var w := raid.wave_average()
	var a := raid.rng.next() * PI * 2.0
	raid.rng.next() # HTML: id
	var p := raid.new_raider(kind, Hero._round(w[0]), w[1] * atk_mult, 0.0, 74.0)
	p.x = h.x + cos(a) * 16.0
	p.y = h.y + sin(a) * 16.0
	p.clone = true
	p.familiar = true
	p.charmed = seconds
	return p

# ---------- path classes: familiars and big moves ----------

static func _passives(raid: Raid, h: Hero, foes: Array[Raider]) -> void:
	var boss := _boss_of(foes)
	var T := raid.data
	if not h.familiar and h.class_id in ["fire_ranger", "arctic_ranger"]:
		h.familiar = true
		call_familiar(raid, h, "pet_scorpion" if h.class_id == "fire_ranger" else "pet_dire_wolf", 1.0, 1e9)
	if h.is_ranger() and boss != null and raid.once("wrath"):
		for i in mini(int(T.tuning("WRATH_MAX")), int(T.tuning("WRATH_BASE")) + raid.growth_cycle):
			call_familiar(raid, h, "pet_dire_wolf", 2.0, float(raid.abil.ab_ranger_bestial_wrath.duration_sec))
		raid.event("bestial_wrath", h.x, h.y)
	match h.class_id:
		"assassin":
			if boss != null and raid.cycle >= 3 and raid.desecrate_cd <= 0.0:
				raid.desecrate_cd = T.tuning("DESEC_CD")
				raid.contract = T.tuning("DESEC_SEC")
				raid.contract_rate = T.tuning("DESEC_PER_SEC")
				raid.event("desecrated", boss.x, boss.y)
			if boss != null and raid.cycle < 3 and raid.once("contract"):
				raid.contract = raid.abil.ab_assassin_open_contracts.duration_sec
				raid.contract_rate = raid.abil.ab_assassin_open_contracts.damage_pct_maxhp
				raid.event("open_contracts", boss.x, boss.y)
		"pirate":
			if raid.cycle >= 3 and raid.net_cd <= 0.0:
				var t := boss
				if t == null:
					for r in foes:
						if t == null or r.hp > t.hp:
							t = r
				raid.net_cd = T.tuning("NET_CD")
				t.netted = float(T.tuning("NET_BASE_SEC")) + raid.growth_cycle
				raid.event("netted", t.x, t.y)
			if boss != null and raid.once("bomb"):
				var ships := 0
				for b in raid.town.buildings:
					ships += int(b.alive and b.id == "air_docks")
				var damage := 0
				for i in maxi(1, ships) * h.level: # with no Air Docks the Pirate's own ship still comes
					damage += raid.rng.range_i(1, 8)
				for r in foes:
					raid.hit(r, damage, h)
				raid.event("bombardment", h.x, h.y, {"damage": damage})
		"druid":
			if raid.cycle >= 3 and raid.deathward_cd <= 0.0:
				raid.deathward_cd = T.tuning("DEATHWARD_CD")
				var pool: Array[Hero] = []
				for a in raid.active:
					if not a.deathward:
						pool.append(a)
				for i in int(T.tuning("DEATHWARD_BASE")) + raid.growth_cycle:
					if pool.is_empty():
						break
					pool.pop_at(raid.rng.range_i(0, pool.size() - 1)).deathward = true
				raid.event("deathward", h.x, h.y)
			_rampant_growth(raid, h, foes)

## When a fifth of the heroes sleep: some get up, everyone heals, the woods slow the enemy.
static func _rampant_growth(raid: Raid, h: Hero, foes: Array[Raider]) -> void:
	if raid.used.has("growth"):
		return
	var ab: Dictionary = raid.abil.ab_druid_rampant_growth
	var p := raid.params(ab)
	var down := raid.sleeping_by_level()
	if down.is_empty() or down.size() < float(p.trigger_sleep_share) * raid.heroes.size():
		return
	raid.once("growth")
	for a: Hero in down.slice(0, int(ab.count_max)):
		a.revive(0.5)
		a.x = h.x + (raid.rng.next() - 0.5) * 40.0
		a.y = h.y + (raid.rng.next() - 0.5) * 40.0
	for a in raid.heroes:
		if a.status == Hero.Status.ACTIVE:
			a.growth = ab.duration_sec
	for r in foes:
		if not r.clone:
			r.slow = ab.duration_sec
	raid.event("rampant_growth", h.x, h.y)

# ---------- Paladin, Red Wizard, Astrologer: once per raid, from cycle 2, against a boss ----------

static func _ultimate(raid: Raid, h: Hero, foes: Array[Raider]) -> void:
	if raid.used.has(h.class_id) or _boss_of(foes) == null:
		return
	var T := raid.data
	match h.class_id:
		"paladin": # a second Avatar, or more time for the one on the field
			raid.once(h.class_id)
			var up: Hero = null
			for a in raid.heroes:
				if a.is_avatar():
					up = a
					break
			if up != null:
				up.avatar_time += float(raid.params(raid.abil.ab_paladin_divine_blessings).avatar_add_sec)
			elif raid.avatar_done:
				start_avatar(raid)
			raid.event("divine_blessings", h.x, h.y)
		"red_wizard": # a Djinn that throws lightning; in cycle 3+ also a Fire Ward on the toughest heroes
			raid.once(h.class_id)
			var top := h
			var power := -1
			for a in raid.active:
				if a.class_id == "red_wizard":
					a.refresh()
					if a.power > power:
						power = a.power
						top = a
			var bolts := int(T.tuning("DJINN_BOLTS_PER_CYCLE")) * raid.growth_cycle
			raid.djinn = {"left": bolts, "every": float(T.tuning("DJINN_LIFE_SEC")) / bolts,
				"damage": top.power * raid.share * float(raid.params(raid.abil.ab_red_wiz_djinn).bolt_damage_mult), "cd": 0.0}
			raid.event("djinn", h.x, h.y)
			if raid.cycle >= 3:
				var sec := minf(float(T.tuning("FIRE_WARD_MAX_SEC")), float(T.tuning("FIRE_WARD_SEC_PER_CYCLE")) * raid.growth_cycle)
				for a: Hero in raid.ranked(raid.active, func(x: Hero) -> float: return -x.max_hp).slice(0, int(T.tuning("FIRE_WARD_TARGETS"))):
					a.fire_ward = sec
		"astrologer": # Towers fire twice as fast and much harder
			for b in raid.town.buildings:
				if b.alive and b.id == "tower":
					raid.once(h.class_id)
					raid.overdrive = raid.abil.ab_astro_overdrive.duration_sec
					raid.event("overdrive", h.x, h.y)
					return

## Reliquary (level 7+): the highest-level Paladin on the field becomes an Avatar.
static func start_avatar(raid: Raid) -> void:
	var n := 0
	for b in raid.town.buildings:
		n += int(b.alive and b.id == "reliquary" and Raid.tier_of(b) >= 3)
	var best: Hero = null
	for h in raid.heroes:
		if h.class_id == "paladin" and h.status == Hero.Status.ACTIVE and (best == null or h.level > best.level):
			best = h
	if n == 0 or best == null:
		return
	var ab: Dictionary = raid.abil.ab_paladin_reliquary_avatar
	var p := raid.params(ab)
	best.start_avatar(minf(float(ab.cap), float(ab.duration_sec) + float(p.add_sec_per_extra_t3) * (n - 1)), float(p.weapon_atk) * raid.gear_tier)
	raid.event("avatar", best.x, best.y)

static func avatar_tick(raid: Raid, dt: float) -> void:
	if not raid.avatar_done and raid.time >= float(raid.abil.ab_paladin_reliquary_avatar.first_cast_sec):
		raid.avatar_done = true
		start_avatar(raid)
	for h in raid.heroes:
		if h.avatar_time <= 0.0:
			continue
		h.avatar_time -= dt
		h.cc = ""
		h.cc_time = 0.0
		if h.avatar_time <= 0.0:
			h.end_avatar()
			continue
		h.avatar_taunt_cd -= dt
		if h.avatar_taunt_cd <= 0.0:
			h.avatar_taunt_cd = 3.0
			for r in raid.raiders:
				if r.hp > 0.0:
					r.taunted_by = h
					r.taunt_time = raid.data.tuning("TAUNT_SEC")

## Any active Druid: just before a boss move, a few heroes take less damage for a while.
static func protect_from_elements(raid: Raid) -> void:
	var druid := false
	var pool: Array[Hero] = []
	for h in raid.heroes:
		if h.status == Hero.Status.ACTIVE:
			druid = druid or h.class_id == "druid"
			if h.elements <= 0.0:
				pool.append(h)
	if not druid:
		return
	for i in int(raid.data.tuning("PROT_ELEM_TARGETS")):
		if pool.is_empty():
			break
		pool.pop_at(raid.rng.range_i(0, pool.size() - 1)).elements = raid.data.tuning("PROT_ELEM_SEC")

# ---------- abilities on cooldown ----------

## Returns false when the class has no kit of its own (it then uses its base class's ability).
static func ability(raid: Raid, h: Hero, foe: Raider, foes: Array[Raider], dps: float) -> bool:
	match h.class_id:
		"forest_ranger", "fire_ranger", "arctic_ranger":
			h.swap = not h.swap
			if h.swap:
				_strike(raid, h, foe, dps, raid.abil.ab_ranger_magic_missile, "missile")
			else:
				_burst(raid, h, foe.x, foe.y, foes, dps, raid.abil.ab_ranger_web_shot, "web")
		"druid":
			_druid(raid, h, foe, foes, dps)
		"pirate":
			h.swap = not h.swap
			if h.swap:
				_strike(raid, h, _weakest(raid, h, foes, float(raid.abil.ab_pirate_pistol.range_px), foe), dps, raid.abil.ab_pirate_pistol, "pistol")
			else:
				_strike(raid, h, foe, dps, raid.abil.ab_pirate_cutlass, "cutlass")
		"assassin":
			_strike(raid, h, _weakest(raid, h, foes, float(raid.abil.ab_assassin_backstab.range_px), foe), dps, raid.abil.ab_assassin_backstab, "backstab")
		"paladin":
			_lay_on_hands(raid, h, foes)
		"red_wizard":
			h.swap = not h.swap
			_burst(raid, h, foe.x, foe.y, foes, dps, raid.abil.ab_red_wiz_frozen_orb if h.swap else raid.abil.ab_red_wiz_fireball, "orb" if h.swap else "fireball")
		_:
			return false
	return true

static func _strike(raid: Raid, h: Hero, r: Raider, dps: float, ab: Dictionary, what: String) -> void:
	h.ability_cd = ab.cooldown_sec
	raid.hit(r, dps * float(ab.damage_mult), h)
	raid.event(what, h.x, h.y, {"to_x": r.x, "to_y": r.y})

## Hits everything around a point; slows what isn't a boss when the ability has a duration.
static func _burst(raid: Raid, h: Hero, cx: float, cy: float, foes: Array[Raider], dps: float, ab: Dictionary, what: String) -> void:
	h.ability_cd = ab.cooldown_sec
	var boss_mult := float(raid.params(ab).get("boss_damage_mult", 1.0))
	for r in foes:
		if raid.gap(r.x, r.y, cx, cy) < float(ab.radius_px):
			raid.hit(r, dps * float(ab.damage_mult) * (boss_mult if r.boss else 1.0), h)
			if not r.boss and float(ab.get("duration_sec", 0)) > 0.0:
				r.slow = ab.duration_sec
	raid.event(what, h.x, h.y, {"to_x": cx, "to_y": cy})

static func _weakest(raid: Raid, h: Hero, foes: Array[Raider], reach: float, otherwise: Raider) -> Raider:
	var out := otherwise
	var low := INF
	for r in foes:
		if raid.gap(r.x, r.y, h.x, h.y) < reach and r.hp < low:
			low = r.hp
			out = r
	return out

static func _druid(raid: Raid, h: Hero, foe: Raider, foes: Array[Raider], dps: float) -> void:
	if h.bear:
		_burst(raid, h, h.x, h.y, foes, dps, raid.abil.ab_druid_bear_swipe, "bear_swipe")
		return
	h.heal_swap = not h.heal_swap
	if h.heal_swap:
		var ab: Dictionary = raid.abil.ab_druid_rejuvenate
		var w := raid.most_hurt(raid.heroes, float(raid.params(ab).below_hp))
		if w != null:
			h.ability_cd = ab.cooldown_sec
			raid.mend(h, w, ab)
			return
	_burst(raid, h, foe.x, foe.y, foes, dps, raid.abil.ab_druid_cyclone, "cyclone")

static func shift(raid: Raid, h: Hero, dist: float) -> void:
	var p := raid.params(raid.abil.ab_druid_bear_form)
	if not h.bear and dist < float(p.enter_px):
		h.set_bear(true)
		raid.event("bear_form", h.x, h.y)
	elif h.bear and dist > float(p.leave_px):
		h.set_bear(false)

static func _lay_on_hands(raid: Raid, h: Hero, foes: Array[Raider]) -> void:
	var ab: Dictionary = raid.abil.ab_paladin_lay_on_hands
	h.ability_cd = ab.cooldown_sec
	var w := raid.most_hurt(raid.active, 1.0)
	if w != null:
		raid.mend(h, w, ab)
	for r in foes:
		if raid.gap(r.x, r.y, h.x, h.y) < float(ab.radius_px):
			r.taunted_by = h
			r.taunt_time = raid.data.tuning("TAUNT_SEC")
