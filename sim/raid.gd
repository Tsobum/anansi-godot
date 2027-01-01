class_name Raid
extends RefCounted
## A raid on the town: heroes, raiders, towers, step by step. No drawing: the game reads `events` and positions.
## Positions are in px around the Monolith (32 px = one tile), as in the master data.
## Checked second by second against the HTML game (tests/test_parity.gd); keep the order of dice rolls when changing it.
## Boss moves are in boss_kits.gd, subclass and path class moves in path_kits.gd.

const TILE := 32.0
const DIRS: Dictionary[String, Vector2] = {"North": Vector2(0, -1), "Northeast": Vector2(0.71, -0.71), "East": Vector2(1, 0), "Southeast": Vector2(0.71, 0.71),
	"South": Vector2(0, 1), "Southwest": Vector2(-0.71, 0.71), "West": Vector2(-1, 0), "Northwest": Vector2(-0.71, -0.71)}
const CORE_PX := 38.0 ## this close to the Monolith raiders hit it
const CHASE_PX := 32.0
const TREE_PX := 28.0
const ROAD_PX := 14.0

enum Result { RUNNING, WON, LOST, STOPPED }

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
var food := true ## no food = no revives
var on_win := Callable() ## the campaign's rewards, given before fallen heroes are revived
var rescue := false ## a falling Tower ends the raid (once per game, see Campaign)
var rescued := false
var armed := false
var events: Array[Dictionary] = [] ## what happened, for the view: {what, x, y, ...}; the view empties it

var half: float
var reach: float ## from the centre to the edge of the known land: raids come out of the fog there
var cycle := 1
var growth_cycle := 1 ## "per cycle" effects stop growing at cycle 10
var gear_tier := 1.0 ## strength of this cycle's gear; shooting buildings scale with it
var bosses_beaten := 0
var boss_slot := 0 ## 0-6: which of the cycle's bosses comes after the wave
var boss: Raider
var boss_came := false
var spare := false ## owner: nobody breaks a building while a road is open. False = as in the HTML game (comparison tests)
var ship_gear := true ## the airship's bombs grow with the cycle's gear (#359); false = as in the HTML game (comparison tests)
var tally: Variant = null ## hero -> damage done; only counted when a dictionary is put here
var roster: Array[Dictionary] = [] ## the wave as it arrived (Dark Lich Resurrected calls it again)
var used := {} ## once-per-raid moves already spent
var avatar_done := false
var contract := 0.0 ## the boss loses a share of its HP per second
var contract_rate := 0.0
var desecrate_cd := 0.0
var net_cd := 0.0
var deathward_cd := 0.0
var overdrive := 0.0
var djinn := {}

var _dir := "North"
var _boss_wait := 0.0
var _average: Array[float] = []
var _params := {}
var _crit_bonus := 0.0
var _link := {}
var _link_version := -1
var _shock_cd := 0.0
var step_dt := 0.05 ## length of the step being played
var active: Array[Hero] = []
var abil := {} ## ability id -> row
var _tower: Dictionary
var _charm: Dictionary
var _min_breach: float
var _walk: float
var _road_mult: float
var _melee: float
var share: float

func _init(data_: MasterData, town_: Town, heroes_: Array[Hero], rng_: SimRng, rank_ := 0, cycle_ := 1) -> void:
	data = data_
	town = town_
	rng = rng_
	rank = rank_
	heroes = heroes_
	set_cycle(cycle_)
	half = town.n * TILE * 0.5
	reach = half
	paths = EnemyPaths.new(town, EnemyPaths.Rule.MAZE, float(data.tuning("BREACH_DUR_PER_TILE")))
	paths.follow_wear = true
	for h in heroes:
		enlist(h)
	for row: Dictionary in data.rows("Abilities"):
		abil[row.id] = row
	_tower = MasterData.params(abil.ab_bld_tower_shot)
	_charm = MasterData.params(abil.ab_cleric_charm)
	_min_breach = float(data.tuning("BREACH_MIN_SEC").raider)
	_walk = data.tuning("HERO_WALK_SPEED")
	_road_mult = data.tuning("ROAD_SPEED_MULT")
	_melee = data.tuning("RAIDER_MELEE_PX")
	share = data.tuning("HERO_COMBAT_SHARE")

func set_cycle(n: int) -> void:
	cycle = n
	growth_cycle = mini(cycle, int(data.tuning("ABIL_CYCLE_CAP")))
	gear_tier = data.tuning("GEAR_TIER_MULT")[mini(3, cycle) - 1]
	for h in heroes:
		h.cycle = cycle

## A hero who joins the town, also in the middle of a raid.
func enlist(h: Hero) -> void:
	h.join(party)
	h.cycle = cycle

# ---------- start ----------

func start(wave_: int, dir: String) -> void:
	wave = wave_
	raiders.clear()
	begin()
	_shock_cd = 0.0
	_dir = dir
	var v := _exact(dir)
	var opening := wave <= 5 # the first five raids are gentle
	var grow := maxi(0, wave - 5)
	var n := int(data.tuning("FIRST_RAID_SIZE")) if wave == 1 else mini(8, 4 + wave) if opening else mini(20, 8 + grow * 2 + rank)
	var total_units := 0
	for h in heroes:
		total_units += h.units
	var hp_mult := float(data.tuning("RAIDER_HP_MULT_R3")) if rank >= 3 else 1.0 if wave == 1 else float(data.tuning("RAIDER_HP_MULT_EARLY"))
	if bosses_beaten >= 2:
		hp_mult *= float(data.tuning("RAIDER_HP_MULT_FERAL"))
	var endless := maxi(0, cycle - 3)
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
		r.max_hp = Hero._round(float(row.hp) * hp_mult * pow(float(data.tuning("ENDLESS_RAIDER_HP")), endless))
		r.hp = r.max_hp
		r.base_atk = Hero._round(float(row.atk) * atk_mult)
		r.base_speed = float(row.spd) * pow(float(data.tuning("ENDLESS_RAIDER_SPD")), endless)
		r.base_armor = Hero._round(float(row.armor) * pow(float(data.tuning("ENDLESS_RAIDER_ARMOR")), endless))
		var spread := (i - (n - 1) / 2.0) * 24.0
		r.x = v[0] * (reach + 10.0) - v[1] * spread
		r.y = v[1] * (reach + 10.0) + v[0] * spread
		r.join(horde)
		raiders.append(r)

	roster.clear()
	for r in raiders:
		roster.append({"kind": r.kind, "heavy": r.heavy, "hp": r.max_hp, "armor": r.base_armor, "atk": r.base_atk, "speed": r.base_speed})

## Clears everything that lasts one raid.
func begin() -> void:
	time = 0.0
	result = Result.RUNNING
	rescued = false
	armed = false
	boss = null
	boss_came = false
	roster.clear()
	used.clear()
	avatar_done = false
	contract = 0.0
	desecrate_cd = 0.0
	net_cd = 0.0
	deathward_cd = 0.0
	overdrive = 0.0
	djinn = {}
	_boss_wait = 0.0
	_average = []
	town_bonuses()
	for h in heroes:
		h.reset_for_raid()

func once(move: String) -> bool:
	if used.has(move):
		return false
	used[move] = true
	return true

## An ability's params column, read once.
func params(row: Dictionary) -> Dictionary:
	if not _params.has(row.id):
		_params[row.id] = MasterData.params(row)
	return _params[row.id]

## Adds a fighter to the field.
func new_raider(kind: String, hp: float, atk: float, armor: float, speed: float) -> Raider:
	var r := Raider.new()
	r.kind = kind
	r.max_hp = hp
	r.hp = hp
	r.base_atk = atk
	r.base_armor = armor
	r.base_speed = speed
	r.join(horde)
	r.refresh()
	raiders.append(r)
	return r

## Someone the boss calls to its side.
func minion(b: Raider, kind: String, hp: float, atk: float, armor: float, speed: float) -> Raider:
	var a := rng.next() * PI * 2.0
	var d := 20.0 + rng.next() * 30.0
	rng.next() # HTML: id
	rng.next() # HTML: animation phase
	var r := new_raider(kind, hp, atk, armor, speed)
	r.x = b.x + cos(a) * d
	r.y = b.y + sin(a) * d
	r.summoned = true
	return r

var knights := 0 ## Death Knights so far

func call_boss() -> void:
	var row := BossBook.pick(data, rng, cycle, boss_slot)
	var st := BossBook.stats(data, row, cycle, boss_slot, rank)
	rng.next() # HTML: id
	var v := _exact(_dir)
	boss = new_raider("boss_" + str(row.id), st.hp, st.atk, st.armor, float(row.move_spd))
	boss.boss = true
	boss_came = true
	boss.boss_id = row.id
	var called: String = data.row("Bosses", "frost_giant" if row.id == "tarasque" else row.id).name if cycle >= 4 else row.name
	if row.id == "artur": # the two Death Knights take turns (#455); they fight alike
		if knights % 2 == 1:
			boss.kind = "boss_ursula"
			called = "Ursula the Death Knight"
		knights += 1
	boss.kit = str(row.get("base_template", "")) if row.get("base_template") else str(row.id)
	if row.id == "tarasque": # its own moves are still to be designed; until then it fights like a Frost Giant
		boss.boss_id = "frost_giant"
		boss.kit = "frost_giant"
		boss.base_speed = float(data.row("Bosses", "frost_giant").move_spd)
	if row.id == "waffy":
		var hide := params(abil.ab_boss_waffy_resist)
		boss.resist = minf(float(hide.resist_cap), float(hide.resist_base) + float(hide.resist_per_cycle) * (cycle - 1))
	boss.x = v[0] * reach
	boss.y = v[1] * reach
	boss.ability_cd = float(abil.ab_boss_summon_swarm.first_cast_sec) if row.id in ["goblin_king", "ops"] else float(abil.ab_boss_boa_petrify.first_cast_sec) if row.id == "boa" else 3.5
	boss.second_cd = BossKits.first_second_cd(self, row.id)
	boss.touch()
	event("boss_arrives", boss.x, boss.y, {"boss": boss, "name": "Elder " + called if cycle >= 4 else called})

## Average raider of the wave as [HP, attack]: called minions and familiars are as strong as the wave.
func wave_average() -> Array[float]:
	var n := 0
	var hp := 0.0
	var atk := 0.0
	for r in raiders:
		if not r.boss and not r.clone:
			n += 1
			hp += r.max_hp
			atk += r.atk
	if n > 0:
		_average = [hp / n, atk / n]
	return ([60.0 + 12 * wave, 8.0 + wave] as Array[float]) if _average.is_empty() else _average

## Bloodied Coins line: crits and healing for every hero.
func town_bonuses() -> void:
	var t := 0
	for b in town.buildings:
		if b.works() and b.id == "continental":
			t += tier_of(b)
	_crit_bonus = minf(0.09, 0.01 * t)
	party.remove_source("continental")
	if t > 0:
		party.add(Effect.new(Effect.Stat.CRIT_CHANCE, Effect.Op.ADD, _crit_bonus, Effect.Kind.BUILDING, "continental"))
		party.add(Effect.new(Effect.Stat.HEALING, Effect.Op.PERCENT, minf(0.18, 0.02 * t), Effect.Kind.BUILDING, "continental"))

func _pick_variant() -> String:
	var pool: Array[String] = []
	for entry: Array in data.raiders.min_rank:
		if rank >= int(entry[1]):
			pool.append(entry[0])
	return pool[rng.range_i(0, pool.size() - 1)]

## Vector2 is 32-bit; positions are worked out in full precision so they match the HTML game.
static func _exact(dir: String) -> Array[float]:
	var v := DIRS[dir]
	if v.x != 0.0 and v.y != 0.0:
		return [0.71 * signf(v.x), 0.71 * signf(v.y)]
	return [float(v.x), float(v.y)]

## Gives the raiders their variant's stats; called once after start().
func arm() -> void:
	armed = true
	for r in raiders:
		if data.raiders.variants.has(r.kind):
			r.set_variant(r.kind, data.raiders.variants[r.kind])

# ---------- one step ----------

func step(dt: float) -> void:
	hooks(dt)
	act(dt)

## First half of a step: buffs run out, raider traits. The town's tick comes between the halves.
func hooks(dt: float) -> void:
	if result != Result.RUNNING:
		return
	step_dt = dt
	party.tick(time)
	horde.tick(time)
	if not armed:
		arm()
	_traits(dt)

## No raid: heroes only recover (cooldowns, ailments).
func calm(dt: float) -> void:
	party.remove_source("satos") # a blessing ends with its raid
	step_dt = dt
	time += dt
	party.tick(time)
	active = []
	for h in heroes:
		h.own.tick(time)
		if h.avatar_time > 0.0:
			h.end_avatar()
		h.refresh()
		if h.status == Hero.Status.ACTIVE:
			active.append(h)
	for h in active:
		_hero(h, dt)

## Ends the raid without a winner (Sanctuary, the Weatherman).
func stop() -> void:
	result = Result.STOPPED
	raiders = []
	for h in heroes:
		h.target = null
		h.forced = null

func act(dt: float) -> void:
	if result != Result.RUNNING:
		return
	PathKits.avatar_tick(self, dt)
	active = []
	for h in heroes:
		h.own.tick(time)
		h.refresh()
		if h.status == Hero.Status.ACTIVE:
			active.append(h)
	for r in raiders:
		r.own.tick(time)
		r.refresh()
		r.engaged = 0
	for h in active:
		if h.target != null:
			(h.target as Raider).engaged += 1
	for h in active:
		_hero(h, dt)
	if not raiders.is_empty():
		_buildings(dt)
	paths.refresh_if_changed()
	if _shock_cd > 0.0:
		_shock_cd -= dt
	for r in raiders:
		if r.hp > 0.0:
			_raider(r, dt)
			if result != Result.RUNNING:
				return
	time += dt
	var left: Array[Raider] = []
	var enemies := 0
	for r in raiders:
		if r.hp > 0.0 and not (r.clone and r.charmed <= 0.0):
			left.append(r)
			enemies += int(not r.clone)
	raiders = left
	if enemies > 0:
		return
	if boss_came or rank < 3:
		_win()
		return
	# wave cleared: the heroes catch their breath, then the boss comes
	raiders = []
	if _boss_wait <= 0.0:
		_boss_wait = 3.0
	else:
		_boss_wait -= dt
		if _boss_wait <= 0.0:
			_boss_wait = 0.0
			call_boss()

## Seconds until the boss of this raid comes, once its wave is beaten; 0 = none on the way.
func boss_in() -> float:
	return maxf(0.0, _boss_wait)

func _win() -> void:
	result = Result.WON
	for h in heroes:
		if h.status == Hero.Status.ACTIVE:
			xp(h, (45 + wave * 15) * (2.0 if boss_came else 1.0) * float(data.tuning("RAID_XP_MULT")))
		h.cc = ""
		h.cc_time = 0.0
		h.target = null
		if h.avatar_time > 0.0:
			h.end_avatar()
	if on_win.is_valid():
		on_win.call()
	cleric_revives(false, false)

## Level 9+ Clerics bring fallen heroes back, highest level first. rested: only those whose rest is over (not at the
## end of a raid). beside: the hero gets up next to the Cleric, in the middle of the fight.
func cleric_revives(rested: bool, beside: bool) -> void:
	if not food:
		return
	var rule := params(abil.ab_cleric_revive)
	var fallen: Array[Hero] = []
	for h in heroes:
		if h.status == Hero.Status.SLEEPING and not h.starving:
			var at := fallen.size()
			while at > 0 and fallen[at - 1].level < h.level:
				at -= 1
			fallen.insert(at, h)
	for c in heroes:
		if fallen.is_empty():
			return
		if c.base_class != "cleric" or c.level < int(rule.min_level) or c.status != Hero.Status.ACTIVE or c.starving or (rested and c.revive_ticks > 0):
			continue
		var h: Hero = fallen.pop_front()
		h.revive(0.75)
		if beside:
			h.x = c.x + (rng.next() - 0.5) * 24.0
			h.y = c.y + (rng.next() - 0.5) * 24.0
		c.revive_ticks = int(rule.cooldown_ticks) if result == Result.RUNNING else 1
		event("revived", h.x, h.y, {"hero": h})

func xp(h: Hero, amount: float) -> void:
	if h.gain_xp(amount):
		event("level_up", h.x, h.y, {"hero": h})

func event(what: String, x: float, y: float, more := {}) -> void:
	if events.size() < 400:
		more["what"] = what
		more["x"] = x
		more["y"] = y
		events.append(more)

static func gap(ax: float, ay: float, bx: float, by: float) -> float:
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
	if h.fortitude > 0.0:
		h.fortitude -= dt
	if h.class_id == "astrologer":
		for k in h.star_cd:
			if h.star_cd[k] > 0.0:
				h.star_cd[k] -= dt
	h.attacking = false
	var held := h.cc == "frozen" or h.cc == "paralyzed" or h.cc == "stunned"
	if h.base_class == "cleric" and not held and h.ability_cd <= 0.0:
		_cure(h)
	var slow := 0.5 if h.slowed > 0.0 else 1.0
	if _ailments(h, dt):
		return
	held = h.cc == "frozen" or h.cc == "paralyzed" or h.cc == "stunned"
	if held:
		return
	if h.cc == "feared":
		var away := gap(h.x, h.y, 0, 0)
		if away > 25.0:
			var run := float(data.tuning("FEAR_SPEED")) * _pace(h) * slow * dt
			h.x -= h.x / away * run
			h.y -= h.y / away * run
		return
	var foes := hostiles()
	if foes.is_empty():
		return
	# spread out: a foe others already fight counts as further away
	var best: Raider = null
	var best_score := INF
	for r in foes:
		var others := r.engaged - (1 if h.target == r else 0)
		var s := gap(r.x, r.y, 0, 0) * 0.8 + gap(r.x, r.y, h.x, h.y) + others * 170.0
		if s < best_score:
			best_score = s
			best = r
	if h.forced_time > 0.0:
		h.forced_time -= dt
		if h.forced in foes:
			best = h.forced
	if h.target != best:
		if h.target != null:
			(h.target as Raider).engaged -= 1
		best.engaged += 1
		h.target = best
	if h.growth > 0.0:
		h.growth -= dt
		h.hp = minf(h.max_hp, h.hp + h.max_hp * float(params(abil.ab_druid_rampant_growth).regen_pct_per_sec) * dt)
	var dx := best.x - h.x
	var dy := best.y - h.y
	var dist := sqrt(dx * dx + dy * dy)
	if h.class_id == "druid":
		PathKits.shift(self, h, dist)
	var reach := h.attack_range
	if h.bear:
		reach += 28.0 - float(h.data.row("Classes", "druid").attack_range_px)
	if dist > reach:
		var speed := _pace(h) * slow
		h.x += dx / dist * _walk * speed * dt
		h.y += dy / dist * _walk * speed * dt
		return
	h.attacking = true
	h.refresh()
	var dps := h.power * share * (2.0 if h.is_avatar() else 1.0)
	var twice := h.has_flag("double") and rng.next() < 0.1
	hit(best, dps * dt * (2.0 if twice else 1.0), h)
	PathKits.while_fighting(self, h, best, foes, dt)
	_crit(h, best, dps, dt)
	PathKits.after_crit(self, h, foes, dps)
	if h.ability_cd <= 0.0:
		_ability(h, best, foes, dps)

## Burning, sleeping, turned to stone. Returns true when the hero can't act this step.
func _ailments(h: Hero, dt: float) -> bool:
	if h.elements > 0.0:
		h.elements -= dt
	if h.slowed > 0.0:
		h.slowed -= dt
	if h.burn > 0.0:
		h.burn -= dt
		hurt(h, h.burn_dps * dt, true)
		if h.status != Hero.Status.ACTIVE:
			return true
	if h.asleep > 0.0:
		h.asleep -= dt
		return true
	var cure: Dictionary = abil.ab_cleric_cure_poison
	if h.petrified > 0.0:
		h.petrified -= dt
		h.petrified_for += dt
		hurt(h, h.max_hp * float(params(abil.ab_boss_boa_petrify).poison_pct_per_sec) * dt)
		if h.status != Hero.Status.ACTIVE:
			h.petrified = 0.0
		elif h.base_class == "cleric" and h.petrified_for >= float(params(cure).self_break_sec):
			h.petrified = 0.0
			h.stone_cure_cd = 0.0
			event("breaks_free", h.x, h.y)
		elif h.petrified <= 0.0:
			event("turned_to_stone", h.x, h.y)
			fall(h)
		return true
	if h.base_class == "cleric":
		h.stone_cure_cd -= dt
		if h.stone_cure_cd <= 0.0:
			var worst: Hero = null
			for a in active:
				if a.petrified > 0.0 and gap(a.x, a.y, h.x, h.y) <= float(cure.range_px) and (worst == null or a.petrified < worst.petrified):
					worst = a
			if worst != null:
				worst.petrified = 0.0
				h.stone_cure_cd = params(cure).stone_cure_sec
				event("cure", worst.x, worst.y)
	return false

func hostiles() -> Array[Raider]:
	var out: Array[Raider] = []
	for r in raiders:
		if r.hp > 0.0 and r.charmed <= 0.0:
			out.append(r)
	return out

enum By { HERO, TOWER, FAMILIAR }

## Damage after armour. by = the hero who gets the experience for a last hit. plain = reflected damage, nothing adds to it.
func hit(r: Raider, raw: float, by: Hero = null, from := By.HERO, plain := false) -> void:
	if r.blur > 0.0 and rng.next() < 0.45:
		return
	var extra := 0.0 # "damage taken" bonuses add up, they never multiply
	if not plain:
		if r.netted > 0.0:
			extra += float(data.tuning("NET_TAKEN"))
		if from == By.TOWER and r.stung > 0.0:
			extra += float(data.tuning("SCORP_BASE")) + (float(data.tuning("SCORP_PER_CYCLE")) * growth_cycle if cycle >= 3 else 0.0)
		if from == By.FAMILIAR and r.rooted > 0.0 and cycle >= 3:
			extra += float(data.tuning("FERO_ROOT_TAKEN"))
	var was_alive := r.hp > 0.0
	var lost := raw * (1.0 + extra) * (100.0 / (100.0 + r.armor)) * (1.0 - r.resist) * r.damage_taken
	r.hp -= lost
	if tally != null and by != null:
		tally[by] = tally.get(by, 0.0) + lost
	if not was_alive or r.hp > 0.0:
		return
	if r.trait_.has("fortitude") and not r.fortitude_used:
		r.fortitude_used = true
		if rng.next() < float(r.trait_.fortitude):
			r.hp = 1.0
			event("fortitude", r.x, r.y)
			return
	event("killed", r.x, r.y, {"raider": r})
	if by != null:
		xp(by, float(data.tuning("KILL_XP_BOSS" if r.boss else "KILL_XP_RAIDER")))

## Rolled once a second. Assassins finish off any raider weaker than themselves.
func _crit(h: Hero, r: Raider, dps: float, dt: float) -> void:
	h.crit_cd -= dt
	if h.crit_cd > 0.0:
		return
	h.crit_cd = 1.0
	var killer := h.class_id == "assassin"
	var chance := h._add[Effect.Stat.CRIT_CHANCE]
	if killer:
		chance = float(data.row("Classes", "assassin").base_crit_pct) / 100.0 + chance
	if chance <= 0.0 or rng.next() >= chance:
		return
	if killer and not r.boss and r.hp < h.hp:
		hit(r, r.hp * 10.0 + 1e4, h)
		r.hp = minf(r.hp, 0.0)
		event("assassinated", r.x, r.y)
		return
	hit(r, dps * (float(data.tuning("CRIT_MULT")) + _crit_bonus), h)
	event("crit", r.x, r.y)

func _cure(h: Hero) -> void:
	var near: Hero = null
	var nd := INF
	for a in active:
		if a.cc == "paralyzed" and gap(a.x, a.y, h.x, h.y) < nd:
			nd = gap(a.x, a.y, h.x, h.y)
			near = a
	if near == null:
		return
	var ab: Dictionary = abil.ab_cleric_cure_poison
	h.ability_cd = ab.cooldown_sec
	near.cc = ""
	near.cc_time = 0.0
	near.poison_ward = 1.5
	near.heal(Hero._round((float(ab.heal_flat) + h.level * float(ab.heal_per_lv)) * h.healing))
	event("cure", near.x, near.y)

func _ability(h: Hero, foe: Raider, foes: Array[Raider], dps: float) -> void:
	if PathKits.ability(self, h, foe, foes, dps):
		return
	match h.base_class:
		"fighter":
			var ab: Dictionary = abil.ab_fighter_taunt_guard
			h.ability_cd = ab.cooldown_sec
			for r in foes:
				if gap(r.x, r.y, h.x, h.y) < float(ab.radius_px):
					r.taunted_by = h
					r.taunt_time = data.tuning("TAUNT_SEC")
			event("taunt", h.x, h.y)
		"mage":
			var ab: Dictionary = abil.ab_mage_chain_bolt
			h.ability_cd = ab.cooldown_sec
			var struck: Array[Raider] = []
			for r in foes:
				if struck.size() < int(ab.count_max) and gap(r.x, r.y, foe.x, foe.y) < float(ab.radius_px):
					struck.append(r)
			for r in struck:
				hit(r, dps * float(ab.damage_mult), h)
				event("bolt", h.x, h.y, {"to_x": r.x, "to_y": r.y})
		"archer":
			var ab: Dictionary = abil.ab_archer_volley
			h.ability_cd = ab.cooldown_sec
			for r in _closest(foes, h, float(ab.range_px), int(ab.count_max)):
				hit(r, dps * float(ab.damage_mult), h)
				event("arrow", h.x, h.y, {"to_x": r.x, "to_y": r.y})
		"thief":
			var ab: Dictionary = abil.ab_thief_backstab
			h.ability_cd = ab.cooldown_sec
			var mark := foe
			var low := INF
			for r in foes:
				if gap(r.x, r.y, h.x, h.y) < float(ab.range_px) and r.hp < low:
					low = r.hp
					mark = r
			hit(mark, dps * float(ab.damage_mult), h)
			event("backstab", mark.x, mark.y)
		"cleric":
			_heal_and_charm(h, foes)

func _closest(foes: Array[Raider], h: Hero, reach: float, count: int) -> Array[Raider]:
	var out: Array[Raider] = []
	var gaps: Array[float] = []
	for r in foes:
		var d := gap(r.x, r.y, h.x, h.y)
		if d >= reach:
			continue
		var at := gaps.size()
		while at > 0 and gaps[at - 1] > d:
			at -= 1
		gaps.insert(at, d)
		out.insert(at, r)
	return out.slice(0, count)

func _heal_and_charm(h: Hero, foes: Array[Raider]) -> void:
	var ab: Dictionary = abil.ab_cleric_heal_ward
	h.ability_cd = ab.cooldown_sec
	var worst := most_hurt(active, 1.0)
	if worst != null:
		mend(h, worst, ab)
		worst.poison_ward = 3.0
	if foes.size() <= 1:
		return # never charm the last one
	ab = abil.ab_cleric_charm
	if rng.next() >= (1.0 if rank < int(_charm.full_strength_before_rank) else float(ab.chance)):
		return
	for r in foes:
		if not r.boss and r.tag != "copy" and not r.kind in _charm.immune_monsters and r.charm_immune <= 0.0 and gap(r.x, r.y, h.x, h.y) < float(ab.range_px):
			r.charmed = ab.duration_sec
			event("charm", r.x, r.y)
			return

## The hero with the smallest share of HP left, below the given share.
func most_hurt(among: Array[Hero], below: float) -> Hero:
	var worst: Hero = null
	var low := INF
	for a in among:
		if a.hp < a.max_hp * below and a.hp / a.max_hp < low and (below == 1.0 or a.status == Hero.Status.ACTIVE):
			low = a.hp / a.max_hp
			worst = a
	return worst

func mend(by: Hero, who: Hero, ab: Dictionary) -> void:
	by.refresh()
	var twice := rng.next() < _crit_bonus * 2.0 # the Bloodied Coins line's heal crits
	who.heal(Hero._round((float(ab.heal_flat) + by.level * float(ab.heal_per_lv)) * by.healing * (2.0 if twice else 1.0)))
	event("heal", who.x, who.y)

func sleeping_by_level() -> Array[Hero]:
	var down: Array[Hero] = []
	for h in heroes:
		if h.status == Hero.Status.SLEEPING:
			down.append(h)
	return ranked(down, func(x: Hero) -> float: return -x.level)

## Sorted by key, smallest first; equals keep their order.
static func ranked(list: Array[Hero], key: Callable) -> Array[Hero]:
	var out: Array[Hero] = []
	var keys: Array[float] = []
	for h in list:
		var k: float = key.call(h)
		var at := keys.size()
		while at > 0 and keys[at - 1] > k:
			at -= 1
		keys.insert(at, k)
		out.insert(at, h)
	return out

## The HTML game shuffles by sorting with random answers. This is the same sort the recorder installs in the browser
## (one natural run, then binary insertion), so the same dice give the same order.
func shuffled(list: Array[Hero]) -> Array[Hero]:
	var a: Array[Hero] = list.duplicate()
	var n := a.size()
	if n < 2:
		return a
	var falling := rng.next() - 0.5 < 0.0
	var run := 2
	while run < n:
		if (rng.next() - 0.5 < 0.0) != falling:
			break
		run += 1
	if falling:
		var head := a.slice(0, run)
		head.reverse()
		for i in run:
			a[i] = head[i]
	for start_ in range(run, n):
		var lo := 0
		var hi := start_
		while lo < hi:
			var mid := lo + (hi - lo) / 2
			if rng.next() - 0.5 < 0.0:
				hi = mid
			else:
				lo = mid + 1
		var h: Hero = a.pop_at(start_)
		a.insert(lo, h)
	return a

## The hero with most others around: where area moves land.
func thickest(list: Array[Hero], radius: float) -> Hero:
	var best: Hero = null
	var most := 0
	for h in list:
		var n := 0
		for o in list:
			n += int(gap(o.x, o.y, h.x, h.y) <= radius)
		if n > most:
			most = n
			best = h
	return best

## "6d8" -> a roll
func dice(text: String) -> int:
	var p := text.split("d")
	var total := 0
	for i in int(p[0]):
		total += rng.range_i(1, int(p[1]))
	return total

## Stun or fear: dodge, then immunity, then a saving throw.
func control(who: Array[Hero], cc: String, seconds: float) -> void:
	for h in who:
		if h.status != Hero.Status.ACTIVE:
			continue
		if h.is_avatar():
			event("immune", h.x, h.y)
		elif rng.next() < h.aoe_dodge:
			event("dodged", h.x, h.y)
		elif cc == "stunned" and h.has_flag("immune:knockback"):
			event("immune", h.x, h.y)
		elif rng.next() < 0.30 + h._add[Effect.Stat.CC_RESIST]:
			event("saved", h.x, h.y)
		else:
			h.cc = cc
			h.cc_time = seconds
			event(cc, h.x, h.y)

## Paralysis or ice on a group: 30% of them shake it off. Older ice and paralysis end.
func control_most(who: Array[Hero], cc: String, seconds: float) -> void:
	if who.is_empty():
		return
	for h in heroes:
		if h.cc == "frozen" or h.cc == "paralyzed":
			h.cc = ""
			h.cc_time = 0.0
	var pool: Array[Hero] = []
	for h in who:
		if h.is_avatar() or (cc == "paralyzed" and h.poison_ward > 0.0) or (h.base_class == "thief" and rng.next() < 0.3):
			continue
		pool.append(h)
	pool = shuffled(pool)
	var saved := Hero._round(pool.size() * 0.30)
	if pool.size() == 1 and rng.next() < 0.30:
		saved = 1
	for h: Hero in pool.slice(saved):
		h.cc = cc
		h.cc_time = seconds
		event(cc, h.x, h.y)

func freeze(who: Array[Hero], seconds: float, fail: float) -> void:
	for h in who:
		if h.is_avatar() or h.class_id == "arctic_ranger" or h.has_flag("immune:freeze"):
			continue
		if rng.next() < fail:
			event("saved", h.x, h.y)
			continue
		h.cc = "frozen"
		h.cc_time = seconds
		event("frozen", h.x, h.y)

## A walkable spot near (tx, ty), at least so far from the Monolith.
func free_spot(tx: float, ty: float, from_centre: float) -> Array[float]:
	var edge := reach - 40.0
	for i in 25:
		var a := rng.next() * PI * 2.0
		var d := from_centre + rng.next() * 160.0
		var nx := clampf(tx + cos(a) * d * 0.4, -edge, edge)
		var ny := clampf(ty + sin(a) * d * 0.4, -edge, edge)
		if gap(nx, ny, 0, 0) >= from_centre and blocked(nx, ny, 8.0) == null:
			return [nx, ny]
	return [0.0, 120.0]

## Thrown through the air: lands at once, the view draws the arc.
func throw(h: Hero, tx: float, ty: float) -> void:
	event("thrown", h.x, h.y, {"hero": h, "to_x": tx, "to_y": ty})
	h.x = tx
	h.y = ty

func managed_by(h: Hero) -> Town.Building:
	for b in town.buildings:
		if b.alive and b.manager == h:
			return b
	return null

## Share of damage that gets through all protection.
func taken(h: Hero) -> float:
	h.refresh()
	var m := h.damage_taken
	if h.elements > 0.0:
		m *= 1.0 - float(data.tuning("PROT_ELEM_RESIST"))
	if h.is_avatar():
		m *= 0.8 * (1.0 - minf(float(data.tuning("AVATAR_DR_CAP")), float(data.tuning("AVATAR_DR_PER_CYCLE")) * cycle))
	if h.fortitude > 0.0:
		m *= 0.7
	return m

func fire_share(h: Hero) -> float:
	return 1.0 - 0.3 if h.class_id == "fire_ranger" else 1.0

## Roads are looked up only for heroes who really walk: it's the costly part of a hero's step.
func _pace(h: Hero) -> float:
	return (_road_mult if _on_road(h.x, h.y) else 1.0) * h.move_speed

func _on_road(x: float, y: float) -> bool:
	for b in town.buildings:
		if not b.alive or b.id == "tree":
			continue
		var bx := px(b.rect.position.x, b.rect.size.x)
		var by := px(b.rect.position.y, b.rect.size.y)
		var len2 := bx * bx + by * by
		if len2 < 1.0:
			continue
		var t := clampf((x * bx + y * by) / len2, 0.0, 1.0)
		if gap(x, y, t * bx, t * by) <= ROAD_PX:
			return true
	return false

func px(tile: int, size: int) -> float:
	return (tile + size * 0.5) * TILE - half

func fall(h: Hero) -> void:
	if h.deathward and h.hp <= 0.0 and result == Result.RUNNING:
		h.deathward = false
		h.hp = Hero._round(h.max_hp * maxf(float(data.tuning("DEATHWARD_HP")), float(data.tuning("REVIVE_MIN_HP"))))
		event("deathward", h.x, h.y)
		return
	if h.has_flag("rebirth") and not h.reborn and result == Result.RUNNING:
		h.reborn = true
		h.hp = Hero._round(h.max_hp * maxf(0.4, float(data.tuning("REVIVE_MIN_HP"))))
		event("rebirth", h.x, h.y)
		return
	if h.avatar_time > 0.0:
		h.end_avatar()
	h.hp = 0.0
	h.status = Hero.Status.SLEEPING
	h.cc = ""
	h.cc_time = 0.0
	h.x = 0.0
	h.y = 48.0
	var home := managed_by(h)
	if home != null:
		h.x = px(home.rect.position.x, home.rect.size.x)
		h.y = px(home.rect.position.y, home.rect.size.y) + 10.0
	event("hero_down", h.x, h.y, {"hero": h})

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
	var foes := hostiles() # as they stand now; later shots may still hit one that just fell
	_timers(dt, foes)
	cleric_revives(true, true)
	_find_links()
	var ship_docks := town.airship_docks()
	for b in town.buildings:
		if not b.fights():
			continue
		b.fire_cd -= dt
		var bx := px(b.rect.position.x, b.rect.size.x)
		var by := px(b.rect.position.y, b.rect.size.y)
		var tier := tier_of(b)
		if not ship_docks.is_empty() and b == ship_docks[0] and not foes.is_empty():
			_airship(b, ship_docks.size(), foes, dt)
		if b.id == "enchanted_woods":
			_grove_healing(bx, by, tier, dt)
		if b.fire_cd > 0.0 or foes.is_empty():
			continue
		match b.id:
			"tower":
				_tower_shot(b, bx, by, foes)
			"barracks", "university":
				var ab: Dictionary = abil.ab_bld_barracks_shot if b.id == "barracks" else abil.ab_bld_university_bolt
				for r in foes:
					if gap(r.x, r.y, bx, by) <= float(ab.range_px):
						b.fire_cd = ab.cooldown_sec
						hit(r, float(params(ab).damage_per_tier) * tier, null, By.TOWER)
						event("arrow" if b.id == "barracks" else "bolt", bx, by, {"to_x": r.x, "to_y": r.y})
						break
			"elemental_nexus":
				if tier >= 3:
					_nexus(b, bx, by, foes)
			"air_docks":
				_docks_shot(b, bx, by, tier, foes)
			"secret_garden":
				_vines(b, bx, by, tier, foes)
			"enchanted_woods":
				_grove_cyclone(b, bx, by, tier, foes)

## Moves that run on their own once started.
func _timers(dt: float, foes: Array[Raider]) -> void:
	if desecrate_cd > 0.0:
		desecrate_cd -= dt
	if net_cd > 0.0:
		net_cd -= dt
	if deathward_cd > 0.0:
		deathward_cd -= dt
	for h in heroes:
		if h.fire_ward > 0.0:
			h.fire_ward -= dt
	if overdrive > 0.0:
		overdrive -= dt
	if djinn.is_empty() or djinn.left <= 0 or foes.is_empty():
		return
	djinn.cd -= dt
	while djinn.cd <= 0.0 and djinn.left > 0:
		djinn.cd += djinn.every
		djinn.left -= 1
		var r := foes[rng.range_i(0, foes.size() - 1)]
		hit(r, djinn.damage)
		event("bolt", r.x + 8.0, r.y - 120.0, {"to_x": r.x, "to_y": r.y})

## The foe closest to the Monolith within reach.
func _front_foe(bx: float, by: float, reach: float, foes: Array[Raider]) -> Raider:
	var best: Raider = null
	var near := INF
	for r in foes:
		if gap(r.x, r.y, bx, by) <= reach and gap(r.x, r.y, 0, 0) < near:
			near = gap(r.x, r.y, 0, 0)
			best = r
	return best

func _mastered(b: Town.Building, jobs: Array) -> float:
	return 1.25 if b.manager != null and b.manager.job in jobs else 1.0

## Prism Arrays (level 7+) link Towers, Nexuses and each other: linked ones hit harder per member.
func _find_links() -> void:
	if _link_version == town.version:
		return
	_link_version = town.version
	_link = {}
	var p := params(abil.ab_bld_prism_link)
	var prisms: Array[Town.Building] = []
	var engineer := false
	for b in town.buildings:
		if b.works() and b.id == "prism_array" and tier_of(b) >= 3:
			prisms.append(b)
			engineer = engineer or (b.manager != null and b.manager.job == "Engineer")
	var members: Array[Town.Building] = []
	for b in town.buildings:
		if not b.works() or not (b.id == "tower" or (b.id in ["elemental_nexus", "prism_array"] and tier_of(b) >= 3)):
			continue
		for q in prisms:
			if b.centre().distance_to(q.centre()) <= float(p.range_tiles):
				members.append(b)
				break
	for b in members:
		_link[b.idx] = 1.0 + float(p.damage_per_member) * (float(p.engineer_mult) if engineer else 1.0) * members.size()

## The town has one airship, however many tier 3 air docks. Each further one makes it bomb a little faster and harder;
## they shoot for themselves as well. Its damage grows with the cycle's gear like that of the towers.
func _airship(b: Town.Building, docks: int, foes: Array[Raider], dt: float) -> void:
	var ab: Dictionary = abil.ab_bld_airship_bomb
	b.bomb_cd -= dt
	if b.bomb_cd > 0.0:
		return
	var p := params(ab)
	var wait := float(ab.cooldown_sec) / (1.0 + float(p.speed_per_extra_dock) * (docks - 1))
	b.bomb_cd = wait + (b.bomb_cd if docks > 1 else 0.0) # short waits don't lose the part of a step
	var mark := foes[rng.range_i(0, foes.size() - 1)]
	var damage := float(p.wave_atk_mult) * wave_average()[1] * (gear_tier if ship_gear else 1.0) * (1.0 + float(p.damage_per_extra_dock) * (docks - 1))
	event("bomb", mark.x, mark.y, {"by": b.idx})
	for r in foes:
		if gap(r.x, r.y, mark.x, mark.y) <= float(ab.radius_px):
			hit(r, damage, null, By.TOWER)

func _docks_shot(b: Town.Building, bx: float, by: float, tier: int, foes: Array[Raider]) -> void:
	var ab: Dictionary = abil.ab_bld_air_docks_shot
	var p := params(ab)
	var r := _front_foe(bx, by, float(p.range_by_tier[tier]), foes)
	if r == null:
		return
	b.fire_cd = ab.cooldown_sec
	hit(r, float(p.damage_by_tier[tier]) * gear_tier * (2.0 if r.kit in p.flyer_bosses else 1.0) * _mastered(b, ["Swashbuckler"]), null, By.TOWER)
	event("arrow", bx, by, {"to_x": r.x, "to_y": r.y})

func _nexus(b: Town.Building, bx: float, by: float, foes: Array[Raider]) -> void:
	var ab: Dictionary = abil.ab_bld_nexus_chain
	var p := params(ab)
	var first := _front_foe(bx, by, float(ab.range_px), foes)
	if first == null:
		return
	b.fire_cd = ab.cooldown_sec
	var struck: Array[Raider] = [first]
	while struck.size() < p.chain.size():
		var last: Raider = struck[-1]
		var next: Raider = null
		var near := INF
		for r in foes:
			var d := gap(r.x, r.y, last.x, last.y)
			if not r in struck and d <= float(p.chain_px) and d < near:
				near = d
				next = r
		if next == null:
			break
		struck.append(next)
	for i in struck.size():
		hit(struck[i], float(p.damage) * gear_tier * float(_link.get(b.idx, 1.0)) * float(p.chain[i]), null, By.TOWER)
		event("bolt", bx, by, {"to_x": struck[i].x, "to_y": struck[i].y})

## Ranger gardens: thorn vines on the boss, or else the toughest foe.
func _vines(b: Town.Building, bx: float, by: float, tier: int, foes: Array[Raider]) -> void:
	var ab: Dictionary = abil.ab_bld_thorn_vines
	var p := params(ab)
	var mark: Raider = null
	for r in foes:
		if gap(r.x, r.y, bx, by) > float(p.range_by_tier[tier]):
			continue
		if r.boss:
			mark = r
			break
		if mark == null or r.hp > mark.hp:
			mark = r
	if mark == null:
		return
	b.fire_cd = ab.cooldown_sec
	var damage := float(p.damage_by_tier[tier]) * gear_tier * _mastered(b, ["Woodsman"])
	event("vines", bx, by, {"to_x": mark.x, "to_y": mark.y})
	for r in (foes if tier >= 3 else ([mark] as Array[Raider])):
		if tier >= 3 and gap(r.x, r.y, mark.x, mark.y) > float(ab.radius_px):
			continue
		hit(r, damage, null, By.TOWER)
		if not r.cc_immune and r.root_immune <= 0.0:
			r.rooted = float(p.boss_root_sec_by_tier[tier] if r.boss else p.root_sec_by_tier[tier])
			r.root_immune = r.rooted + float(data.tuning("ROOT_IMMUNE_SEC"))

func _grove_healing(bx: float, by: float, tier: int, dt: float) -> void:
	var p := params(abil.ab_bld_grove_cyclone)
	var part := float(p.heal_pct_by_tier[tier])
	if part <= 0.0:
		return
	for h in heroes:
		if h.status == Hero.Status.ACTIVE and h.hp > 0.0 and h.hp < h.max_hp and gap(h.x, h.y, bx, by) <= float(p.heal_radius_px):
			h.hp = minf(h.max_hp, h.hp + h.max_hp * part * dt)

func _grove_cyclone(b: Town.Building, bx: float, by: float, tier: int, foes: Array[Raider]) -> void:
	var ab: Dictionary = abil.ab_bld_grove_cyclone
	var p := params(ab)
	var radius := float(p.radius_by_tier[tier])
	var near: Array[Raider] = []
	for r in foes:
		if gap(r.x, r.y, bx, by) <= float(ab.range_px):
			near.append(r)
	var best: Raider = null
	var most := 0
	for r in near:
		var n := 0
		for o in near:
			n += int(gap(o.x, o.y, r.x, r.y) <= radius)
		if n > most:
			most = n
			best = r
	if best == null:
		return
	b.fire_cd = float(p.cooldown_by_tier[tier])
	var damage := float(p.damage_by_tier[tier]) * gear_tier * _mastered(b, ["Grovekeeper"])
	event("cyclone", bx, by, {"to_x": best.x, "to_y": best.y})
	for r in near:
		# the centre moves when it is itself pushed, as in the HTML game
		if gap(r.x, r.y, best.x, best.y) > radius:
			continue
		hit(r, damage, null, By.TOWER)
		if not r.boss:
			var d := gap(r.x, r.y, 0, 0)
			if d == 0.0:
				d = 1.0
			var ux := r.x / d
			var uy := r.y / d
			r.x += ux * float(p.push_px)
			r.y += uy * float(p.push_px)
		elif tier >= 2 and not r.cc_immune:
			r.slow = maxf(r.slow, float(ab.duration_sec))

## Building levels 1-10 keep the HTML tiers' strength at 1, 4 and 7 until the level curve is designed.
static func tier_of(b: Town.Building) -> int:
	return 1 if b.level < 4 else 2 if b.level < 7 else 3

func _tower_shot(b: Town.Building, bx: float, by: float, foes: Array[Raider]) -> void:
	var tier := tier_of(b)
	var mark: Raider = null
	var near := INF
	for r in foes:
		if gap(r.x, r.y, bx, by) <= float(_tower.range_by_tier[tier]) and gap(r.x, r.y, 0, 0) < near:
			near = gap(r.x, r.y, 0, 0)
			mark = r
	if mark == null:
		return
	b.fire_cd = float(abil.ab_bld_tower_shot.cooldown_sec) / (2.0 if overdrive > 0.0 else 1.0)
	var damage := float(_tower.damage_per_tier) * tier * gear_tier * float(_link.get(b.idx, 1.0)) * _mastered(b, ["Lookout", "Engineer"])
	if overdrive > 0.0:
		damage *= (1.0 + cycle) * (2.0 if rng.next() < 0.1 else 1.0)
	event("tower", bx, by, {"to_x": mark.x, "to_y": mark.y, "tier": tier})
	if tier == 1:
		hit(mark, damage, null, By.TOWER)
		return
	for r in foes:
		if gap(r.x, r.y, mark.x, mark.y) <= float(_tower.splash_by_tier[tier]):
			hit(r, damage, null, By.TOWER)
			r.slow = _tower.slow_sec_by_tier[tier]

# ---------- raiders ----------

func _traits(dt: float) -> void:
	for r in raiders:
		if r.unarmed:
			r.unarmed = false
			if data.raiders.variants.has(r.kind):
				r.set_variant(r.kind, data.raiders.variants[r.kind])
				r.refresh()
		if r.hp <= 0.0 or r.trait_.is_empty():
			continue
		var t := r.trait_
		if t.has("regen"):
			r.hp = minf(r.max_hp, r.hp + r.max_hp * float(t.regen) * dt)
		if t.has("pack"):
			var with_pack := false
			for o in raiders:
				if o != r and o.hp > 0.0 and o.kind == r.kind and gap(o.x, o.y, r.x, r.y) < 70.0:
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
						hurt(victim, r.atk * float(t.boulder))
						event("boulder", victim.x, victim.y)
					elif rng.next() < float(t.stun_chance) and victim.cc == "" and not victim.has_flag("immune:knockback"):
						victim.cc = "stunned"
						victim.cc_time = t.stun_sec
						event("stunned", victim.x, victim.y)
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
						event("paralyzed", victim.x, victim.y)

func _nearest_hero(r: Raider, reach: float) -> Hero:
	var best: Hero = null
	for h in heroes:
		if h.status == Hero.Status.ACTIVE:
			var d := gap(h.x, h.y, r.x, r.y)
			if d < reach:
				reach = d
				best = h
	return best

func hurt(h: Hero, amount: float, fire := false) -> void:
	if h.status != Hero.Status.ACTIVE:
		return
	h.refresh()
	h.hp -= amount * taken(h) * (fire_share(h) if fire else 1.0)
	if h.hp <= 0.0:
		fall(h)

func _raider(r: Raider, dt: float) -> void:
	r.attacking = false
	if r.slow > 0.0:
		r.slow -= dt
	if r.rooted > 0.0:
		r.rooted -= dt
	if r.root_immune > 0.0:
		r.root_immune -= dt
	if r.stung > 0.0:
		r.stung -= dt
	if r.netted > 0.0:
		r.netted -= dt
	if r.smite_time > 0.0:
		r.smite_time -= dt
		if r.smite_time <= 0.0:
			r.smite = 0.0
		r.smite_step = data.tuning("SMITE_PER_STACK")
		r.touch()
	r.refresh()
	if r.blur > 0.0:
		r.blur -= dt
	if r.charm_immune > 0.0:
		r.charm_immune -= dt
	if r.charmed > 0.0 and _charmed(r, dt):
		return
	if r.cc_immune:
		r.slow = 0.0
		r.rooted = 0.0
	if r.tag == "copy" and BossKits.copy_tick(self, r, dt):
		return
	if r.boss:
		BossKits.tick(self, r, dt)
		if contract > 0.0:
			contract -= dt
			r.hp -= r.max_hp * contract_rate * dt # lost health, not damage: nothing raises or lowers it
			if r.hp <= 0.0:
				r.hp = 0.0
				return
		r.ability_cd -= dt
		if r.ability_cd <= 0.0:
			BossKits.cast(self, r)
	if r.taunt_time > 0.0:
		r.taunt_time -= dt
		if r.taunt_time <= 0.0:
			r.taunted_by = null
	var prey: Hero = r.taunted_by if r.taunted_by in active else null
	if prey != null and gap(prey.x, prey.y, r.x, r.y) > float(data.tuning("TAUNT_MAX_DIST")):
		prey = null # too far: keep walking the maze
	if prey == null:
		for h in active:
			if gap(h.x, h.y, r.x, r.y) < CHASE_PX:
				prey = h
				break
	if r.route_time > 0.0:
		r.route_time -= dt
		if prey != null and gap(prey.x, prey.y, r.x, r.y) >= _melee:
			prey = null
	var speed := r.speed * (0.5 if r.slow > 0.0 else 1.0) * (0.55 if _in_trees(r.x, r.y) else 1.0) * (0.0 if r.rooted > 0.0 or r.netted > 0.0 else 1.0)
	if prey != null and gap(prey.x, prey.y, r.x, r.y) < _melee:
		r.stuck = 0.0
		r.breaching = null
		r.attacking = true
		prey.refresh()
		var blow := r.atk / prey.armor_mit * dt * taken(prey) * (1.0 - prey.dodge) * (float(abil.ab_boss_waffy_maul.damage_mult) if r.maul > 0.0 else 1.0)
		prey.hp -= blow
		if prey.fire_ward > 0.0:
			hit(r, blow * float(data.tuning("FIRE_WARD_REFLECT")), null, By.HERO, true)
		if prey.hp <= 0.0:
			fall(prey)
		return
	if r.breaching != null and not r.breaching.alive:
		r.breaching = null
		r.stuck = 0.0
	if r.breaching != null and spare and _way(r.x, r.y).x >= 0: # someone else has opened a road
		r.breaching = null
		r.stuck = 0.0
	if r.breaching != null:
		_breach(r, speed, dt)
		return
	var tx := prey.x if prey != null else 0.0
	var ty := prey.y if prey != null else 0.0
	var home := gap(r.x, r.y, 0, 0)
	if prey == null and home > CORE_PX:
		var tile := _tile(r.x, r.y)
		var next := paths.step_from(tile)
		if next.x >= 0:
			if next != tile:
				tx = px(next.x, 1)
				ty = px(next.y, 1)
		elif spare and _way(r.x, r.y).x >= 0:
			_step_out(r, speed * dt)
			return
		else:
			var wall := paths.target_from(tile)
			if wall != null:
				r.breaching = wall
				r.stuck = 0.0
				if r.boss and not r.enraged:
					r.enraged = true
					r.own.add_all(Effect.parse("attack+100%", Effect.Kind.ABILITY, "enraged"))
				event("breach", r.x, r.y)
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
	if r.clone and r.charmed <= 0.0:
		r.hp = 0.0
		return true
	var other: Raider = null
	for o in raiders:
		if o != r and o.hp > 0.0 and o.charmed <= 0.0:
			other = o
			break
	if other == null and not r.clone:
		r.charmed = 0.0
	if r.charmed <= 0.0 and not r.clone:
		r.charm_immune = _charm.recharm_immune_sec
	if other != null:
		var dx := other.x - r.x
		var dy := other.y - r.y
		var d := sqrt(dx * dx + dy * dy)
		if d > 20.0:
			r.x += dx / d * r.speed * dt
			r.y += dy / d * r.speed * dt
		elif r.familiar:
			hit(other, r.atk * dt * (1.0 + float(data.tuning("FERO_PER_CYCLE")) * growth_cycle if cycle >= 3 else 1.0), null, By.FAMILIAR)
		else:
			hit(other, r.atk * dt * (1.0 if rank < int(_charm.full_strength_before_rank) else float(_charm.charmed_damage_mult)))
	if r.charmed > 0.0 or r.clone:
		return true
	r.charmed = 0.0
	return false

func _breach(r: Raider, speed: float, dt: float) -> void:
	var b := r.breaching
	var dx := px(b.rect.position.x, b.rect.size.x) - r.x
	var dy := px(b.rect.position.y, b.rect.size.y) - r.y
	var d := sqrt(dx * dx + dy * dy)
	if d > 28.0 + (maxi(b.rect.size.x, b.rect.size.y) - 1) * TILE * 0.5:
		r.x += dx / d * speed * dt
		r.y += dy / d * speed * dt
		return
	r.attacking = true
	var siege := 2.0 if r.boss or r.kind in data.raiders.breach_x2 else 1.5 if r.kind in data.raiders["breach_x1_5"] else 1.0
	var harm := minf(r.atk * 0.16 * siege, b.max_durability / _min_breach) * dt
	if rescue and b.id == "tower" and b.durability <= harm:
		b.durability = 0.0
		rescued = true
		stop()
		return
	if town.damage(b, harm):
		paths.refresh()
		town_bonuses()
		r.breaching = null
		r.stuck = 0.0
		event("razed", r.x, r.y, {"building": b})

func _siege(r: Raider, dt: float) -> void:
	r.stuck = 0.0
	r.attacking = true
	monolith = maxf(0.0, monolith - r.atk * dt)
	if _shock_cd <= 0.0:
		_shock_cd = 3.0
		for b in town.buildings:
			if b.alive:
				b.durability = maxf(0.0, b.durability - b.max_durability * (0.03 if r.boss else 0.01))
				if b.durability <= 0.0:
					town.changed() # a ruin no longer blocks the way; it is cleared at the next tick
		town.wear += 1
		event("shockwave", 0, 0)
	if monolith <= 0.0:
		result = Result.LOST

func _move(r: Raider, prey: Hero, tx: float, ty: float, dx: float, dy: float, dist: float, step_px: float) -> void:
	var nx := r.x + dx / dist * step_px
	var ny := r.y + dy / dist * step_px
	var wall := blocked(nx, ny)
	if wall == null:
		r.x = nx
		r.y = ny
		r.stuck = maxf(0.0, r.stuck - step_dt * 0.5)
		return
	var tile := _tile(r.x, r.y)
	if spare and (r.stuck >= 1.0 or town.building_at(tile) != null) and _way(r.x, r.y).x >= 0:
		_step_out(r, step_px)
		return
	var next := paths.step_from(tile)
	if next.x >= 0:
		# a way round exists: back to the middle of this tile, then along the route
		var goal := next
		var gx := px(tile.x, 1) - r.x
		var gy := px(tile.y, 1) - r.y
		if sqrt(gx * gx + gy * gy) <= 2.0:
			gx = (0.0 if goal == tile else px(goal.x, 1)) - r.x
			gy = (0.0 if goal == tile else px(goal.y, 1)) - r.y
		var gd := sqrt(gx * gx + gy * gy)
		if gd == 0.0:
			gd = 1.0
		var go := minf(gd, step_px)
		if blocked(r.x + gx / gd * go, r.y + gy / gd * go) == null:
			r.x += gx / gd * go
			r.y += gy / gd * go
			r.stuck = maxf(0.0, r.stuck - step_dt * 0.5)
		else:
			r.stuck += step_dt
		if prey != null:
			r.route_time = 2.0
		if r.stuck >= 6.0:
			r.breaching = wall
			event("breach", r.x, r.y)
		return
	# boxed in and chasing someone: slide along the wall, then break it
	for side: float in [1.0, -1.0]:
		var sx := r.x - side * dy / dist * step_px
		var sy := r.y + side * dx / dist * step_px
		if blocked(sx, sy) == null:
			r.x = sx
			r.y = sy
			break
	if gap(tx, ty, r.x, r.y) >= dist - 0.15:
		r.stuck += step_dt
		if r.stuck >= 0.75:
			r.breaching = wall
			event("breach", r.x, r.y)

## Where this raider's road starts: its own tile, or for one that was thrown onto a building the nearest free tile (of two equally
## near ones the outer: no short cuts). (-1, -1) = no road from there: boxed in.
func _way(x: float, y: float) -> Vector2i:
	var t := _tile(x, y)
	var on := town.building_at(t)
	if on == null or not on.blocks():
		return t if paths.route.reachable(t.x, t.y) else Vector2i(-1, -1)
	var best := Vector2i(-1, -1)
	var least := INF
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			var o := t + Vector2i(dx, dy)
			if o.x < 0 or o.y < 0 or o.x >= town.n or o.y >= town.n:
				continue
			var b := town.building_at(o)
			if b != null and b.blocks():
				continue
			var far := gap(px(o.x, 1), px(o.y, 1), x, y) - 0.01 * gap(px(o.x, 1), px(o.y, 1), 0, 0)
			if far < least:
				least = far
				best = o
	return best if best.x >= 0 and paths.route.reachable(best.x, best.y) else Vector2i(-1, -1)

## Straight to the middle of that tile, past whatever is in between.
func _step_out(r: Raider, step_px: float) -> void:
	var t := _way(r.x, r.y)
	var dx := px(t.x, 1) - r.x
	var dy := px(t.y, 1) - r.y
	var d := sqrt(dx * dx + dy * dy)
	if d <= step_px or d < 1.0:
		r.x += dx
		r.y += dy
		r.stuck = 0.0
		r.route_time = maxf(r.route_time, 1.0) # then along the road for a moment, not back after a hero
		return
	r.x += dx / d * step_px
	r.y += dy / d * step_px

func _tile(x: float, y: float) -> Vector2i:
	return Vector2i(clampi(floori((x + half) / TILE), 0, town.n - 1), clampi(floori((y + half) / TILE), 0, town.n - 1))

func blocked(x: float, y: float, extra := 6.0) -> Town.Building:
	for b in town.buildings:
		if b.alive and b.id != "tree" and absf(x - px(b.rect.position.x, b.rect.size.x)) < b.rect.size.x * TILE * 0.5 + extra \
				and absf(y - px(b.rect.position.y, b.rect.size.y)) < b.rect.size.y * TILE * 0.5 + extra:
			return b
	return null

func _in_trees(x: float, y: float) -> bool:
	for t in trees:
		if gap(x, y, t.x, t.y) < TREE_PX:
			return true
	for b in town.buildings:
		if b.alive and b.id == "tree" and gap(x, y, px(b.rect.position.x, 1), px(b.rect.position.y, 1)) < TREE_PX:
			return true
	return false
