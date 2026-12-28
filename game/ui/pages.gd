class_name Pages
extends RefCounted
## What the panel shows: building list, Tavern, heroes, quests, one building, one hero, one quest, the wheel, the menu.

const GROUPS: Array[String] = ["Economy", "Housing", "Military", "Arcane", "Support"]
const SHORT := {"STR": "Strength", "DEX": "Dexterity", "CON": "Constitution", "INT": "Intelligence", "WIS": "Wisdom", "CHA": "Charisma"}
const PRIZES := {"gold": ["Gold", "Gold for the treasury."], "food": ["Food", "Food for the stores. What does not fit is sold for gold."], "tavern": ["New recruits", "Everyone at the Tavern is replaced by new faces."],
	"tree": ["Wild Tree", "A Wild Tree grows. A Forester's Camp can claim it."], "repair": ["Repair all", "Every building is restored to full strength."], "quests": ["Finish quests", "Every ongoing quest succeeds at once."],
	"potions": ["Alchemist Surplus", "Healing Potions: each one heals all heroes in a raid."], "godspeed": ["Godspeed", "All ongoing quests are at once half their length closer to done."], "masonry": ["Masonry Surplus", "A random building of tier 1 or 2 is upgraded for free, at once."],
	"satos": ["Satos Blessings", "Your heroes start the next raid stronger, for one minute."], "beer": ["Beer Festival", "A new Tavern line-up with at least one of the special classes you have chosen."],
	"sanctuary": ["Sanctuary", "One more Sanctuary charge: safety for one raid."], "mine": ["Extra Mine", "Jackpot: a new Rock Node appears, so you can build one more Mine."]}

var hud: Hud
var c: Campaign:
	get:
		return hud.play.campaign

var _group := "Economy"
var _choosing := false ## a manager for the open building
var _sure := false ## asked once before demolishing
var _party: Array[Hero] = []
var _potion := false
var _disc: WheelDisc
var _wheel_text := ""
var holding := false ## the wheel stands still and shows the prize for a moment

func _init(h: Hud) -> void:
	hud = h

func opened() -> void:
	_choosing = false
	_sure = false
	_potion = false
	_wheel_text = ""
	_disc = null
	holding = false
	_party.clear()
	if hud.page == "quest":
		_party = c.quests.best_party(hud.about)

func fill(page: String, about: Variant, box: VBoxContainer) -> String:
	match page:
		"build":
			return _build(box)
		"tavern":
			return _tavern(box)
		"heroes":
			return _heroes(box)
		"quests":
			return _quests(box)
		"building":
			return _building(about, box)
		"hero":
			return _hero(about, box)
		"quest":
			return _quest(about, box)
		"wheel":
			return _wheel(box)
	return _menu(box)

func _cost(gold: int) -> String:
	return "Free" if gold == 0 else Look.num(gold) + " gold"

static func role_of(h: Hero) -> String:
	return {"DPS": "Damage"}.get(h.role(), h.role())

static func class_label(h: Hero) -> String:
	return ("Gifted " if h.gifted else "") + str(h.data.row("Classes", h.class_id).name)

func name_of(b: Town.Building) -> String:
	return c.data.row("Buildings", b.id)["name_l%d" % [1, 4, 7][b.tier() - 1]]

# ---------- build ----------

func _build(box: VBoxContainer) -> String:
	var bar := HFlowContainer.new()
	for g in GROUPS:
		var b := Look.button(g, func() -> void:
			_group = g
			hud.rebuild())
		if g == _group:
			Look.gold_button(b)
		bar.add_child(b)
	box.add_child(bar)
	var locked: Array[Dictionary] = []
	for row: Dictionary in c.data.rows("Buildings"):
		if not row.in_game or row.category != _group:
			continue
		if not c.unlocked(row.id):
			locked.append(row)
			continue
		var price := c.cost(row.id)
		var size := c.footprint(row.id)
		var have := c.town.living().filter(func(b: Town.Building) -> bool: return b.id == row.id).size()
		var can := c.gold >= price
		if row.placement == "rock_node" and not c.rocks.any(func(r: Vector2i) -> bool: return c.why_not(row.id, r) == ""):
			can = false
		var go := Look.button(_cost(price), func() -> void: hud.play.start_build(row.id), true, can)
		box.add_child(Look.entry(_model_icon(row.id), "%s%s" % [row.name_l1, " (%d)" % have if have > 0 else ""], "%dx%d. %s" % [size.x, size.y, row.get("game_text", "")], [go] as Array[Control]))
	for row in locked:
		var why := "Reach the rank of Marquis" if row.get("class_req") == "thief" else "Needs a %s" % str(c.data.row("Buildings", row.requires).name_l1) if row.get("requires") and c.how_many(row.requires) == 0 else "Comes with a class you can choose later"
		var e := Look.entry(Look.icon("lock", 34), row.name_l1, why)
		e.modulate.a = 0.65
		box.add_child(e)
	return "Build"

func _model_icon(id: String) -> TextureRect:
	return Look.picture(hud.play.model_picture(id), 54)

# ---------- tavern ----------

func _tavern(box: VBoxContainer) -> String:
	var books := c.ledger()
	if c.food <= 0:
		box.add_child(Look.label("No food left: nobody will join until the stores are filled.", 15, Look.BAD, true))
	elif books.pop_used >= books.pop_cap:
		box.add_child(Look.label("The town is full. Build houses or an inn to make room.", 15, Look.BAD, true))
	for h in c.tavern:
		var price := c.hire_price(h)
		var can := c.gold >= price and c.food > 0 and books.pop_used < books.pop_cap
		var hire := Look.button(_cost(price), func() -> void: hud.play.order("hire", h), true, can)
		var scores := ""
		for i in 6:
			scores += "%s %d  " % [Hero.SCORES[i], h.scores[i]]
		box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 54), h.name, "%s, %s%s\n%s\nStays %d more ticks" % [class_label(h), role_of(h), ", knows the work of a " + h.job if h.job != "" else "", scores.strip_edges(), h.waits], [hire] as Array[Control]))
	for t in c.tavern_due:
		box.add_child(Look.entry(null, "An empty chair", "Somebody new arrives in %d ticks" % t))
	return "Tavern"

# ---------- heroes ----------

func _state(h: Hero) -> String:
	if h.status == Hero.Status.QUESTING:
		return "On a quest"
	if h.status == Hero.Status.SLEEPING:
		return "Fallen, waiting to be revived"
	var job := c.managed_by(h)
	return "Runs the " + name_of(job) if job != null else "Free"

func _heroes(box: VBoxContainer) -> String:
	var list := c.heroes.duplicate()
	list.sort_custom(func(a: Hero, b: Hero) -> bool: return a.level > b.level)
	for h: Hero in list:
		var see := Look.button("Open", func() -> void: hud.play.show_hero(h))
		var e := Look.entry(Look.picture(Crowd.portrait(h.class_id), 50), h.name, "%s, level %d, %d units\nHealth %d of %d. %s" % [class_label(h), h.level, h.units - 1, ceilf(h.hp), h.max_hp, _state(h)], [see] as Array[Control], Look.BAD if h.status == Hero.Status.SLEEPING else Look.SOFT)
		box.add_child(e)
	return "Heroes (%d)" % c.heroes.size()

func _hero(h: Hero, box: VBoxContainer) -> String:
	if not h in c.heroes:
		hud.close()
		return ""
	h.refresh()
	box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 84), "%s, level %d" % [class_label(h), h.level], "%s. %s.%s" % [role_of(h), _state(h), "\nKnows the work of a " + h.job if h.job != "" else ""]))
	var need := h.level * int(c.data.tuning("XP_PER_LEVEL"))
	var books := c.ledger()
	var facts := "Health %d of %d\nDamage score %d\nArmour %d\nUnits %d of %d\n%s" % [ceilf(h.hp), h.max_hp, h.dps_score(), h.armor, h.units - 1, c.squad_cap(h, books) - 1,
		"Highest level reached" if h.level >= int(c.data.tuning("HERO_LEVEL_CAP")) else "Experience %d of %d" % [h.xp, need]]
	box.add_child(Look.label(facts, 16, Look.TEXT, true))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 22)
	for i in 6:
		var l := Look.label("%s %d" % [Hero.SCORES[i], h.score[i]], 16, Look.SPUN)
		l.tooltip_text = SHORT[Hero.SCORES[i]]
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		grid.add_child(l)
	box.add_child(grid)
	box.add_child(Look.title("Gear", 19))
	for slot in Item.SLOTS:
		var it: Item = h.gear.get(slot)
		if it == null:
			box.add_child(Look.label("%s: none" % slot, 15, Look.SOFT, true))
		else:
			box.add_child(Look.label("%s: %s" % [slot, item_text(it)], 15, Look.TEXT, true))
	box.add_child(Look.button("Follow on the map", func() -> void: hud.play.follow(h)))
	return h.name

func item_text(it: Item) -> String:
	var row := c.data.row("Equipment", it.unique if it.unique != "" else it.family)
	var name_: String = row.name if it.tier == 1 or it.unique != "" else row.get("name_t%d" % it.tier, row.name)
	var gives: Array[String] = []
	if it.attack > 0:
		gives.append("+%d attack" % it.attack)
	if it.armor > 0:
		gives.append("+%d armour" % it.armor)
	if it.hp > 0:
		gives.append("+%d health" % it.hp)
	return "%s%s%s (%s)" % [name_, " +%d" % it.enh if it.enh > 0 else "", ", " + it.rarity if it.rarity != "Common" else "", ", ".join(gives)]

# ---------- quests ----------

func _quests(box: VBoxContainer) -> String:
	box.add_child(Look.button("Send all good parties (60% or better)", func() -> void: hud.play.order("send_all"), true, not c.quests.board.is_empty()))
	for t in c.quests.trips:
		var left := ceili((float(t.quest.duration_ticks) - t.progress) / (1.0 + c.ledger().tier("tower") * 0.12))
		box.add_child(Look.entry(Look.icon("quests", 34), t.quest.name, "On the way: %d heroes, %d%% chance, back in %d ticks" % [t.party.size(), t.chance, maxi(1, left)], [] as Array[Control], Look.GOOD))
	for q: Dictionary in c.quests.strongholds():
		if q.id in c.razed or c.quests.trips.any(func(t: Quests.Trip) -> bool: return t.quest.id == q.id):
			continue
		var open := int(q.min_rank) <= c.rank
		var act: Array[Control] = []
		if open:
			act.append(Look.button("Plan", func() -> void: hud.open("quest", q), true))
		var e := Look.entry(Look.icon("prize_sanctuary" if open else "lock", 34), q.name, "Enemy stronghold. %s" % ("Raze it to rise in rank." if open else "Opens at the rank of %s." % c.ranks()[int(q.min_rank)].name), act)
		e.modulate.a = 1.0 if open else 0.6
		box.add_child(e)
	for q in c.quests.board:
		box.add_child(Look.entry(Look.icon("quests", 34), q.name, "%s, %d ticks. %s" % [q.difficulty, q.duration_ticks, "Shows where the next raid comes from." if q.is_scout else reward(q)], [Look.button("Plan", func() -> void: hud.open("quest", q))] as Array[Control]))
	return "Quests"

func reward(q: Dictionary) -> String:
	return "%s gold, %s food, %s experience" % [Look.num(q.reward_gold), Look.num(q.get("reward_food", 0)), Look.num(float(q.reward_xp) * float(c.data.tuning("QUEST_XP_MULT")))]

func _quest(q: Dictionary, box: VBoxContainer) -> String:
	if not Quests.is_stronghold(q) and not q in c.quests.board:
		hud.close()
		return ""
	_party = _party.filter(func(h: Hero) -> bool: return h in c.heroes and h.status == Hero.Status.ACTIVE)
	var r := c.quests.report(q, _party, _potion)
	box.add_child(Look.label(str(q.get("notes", "")), 15, Look.SOFT, true))
	box.add_child(Look.label("Brings %s.\nTakes %d ticks and %d food." % [reward(q), q.duration_ticks, q.food_cost], 15, Look.TEXT, true))
	var good := Look.GOOD if r.chance >= 75 else Look.SPUN if r.chance >= 50 else Look.BAD
	var big := Look.title("%d%% chance" % r.chance, 26)
	big.add_theme_color_override("font_color", good)
	box.add_child(big)
	var lines: Array[String] = ["Damage %s of %s needed" % [Look.num(r.damage), Look.num(r.need)]]
	if Quests.is_stronghold(q) or q.get("needs_tank_healer", false):
		lines.append("Tank: %s. Healer: %s" % ["yes" if r.tank else "missing", "yes" if r.healer else "missing"])
	if r.job != "":
		lines.append("Someone who knows the work of a %s: %s" % [r.job, "yes" if r.job_ok else "no, that costs %d%%" % int(q.job_weight_pct)])
	box.add_child(Look.label("\n".join(lines), 15, Look.TEXT, true))
	var bar := HFlowContainer.new()
	var can: bool = r.chance > 0 and _party.size() >= int(q.min_heroes) and c.food >= int(q.food_cost)
	bar.add_child(Look.button("Send %d" % _party.size(), func() -> void: hud.play.order("send", [q, _party.duplicate(), _potion]), true, can))
	bar.add_child(Look.button("Best party", func() -> void:
		_party = c.quests.best_party(q)
		hud.rebuild()))
	if c.potions > 0:
		bar.add_child(Look.button("Potion: yes" if _potion else "Potion: no", func() -> void:
			_potion = not _potion
			hud.rebuild()))
	box.add_child(bar)
	box.add_child(Look.label("Party: %d of %d to %d heroes" % [_party.size(), q.min_heroes, q.max_heroes], 16, Look.SPUN, true))
	for h in Raid.ranked(c.heroes.filter(func(x: Hero) -> bool: return x.status == Hero.Status.ACTIVE), func(x: Hero) -> float: return -x.dps_score()):
		var in_ := h in _party
		var b := Look.button("Leave" if in_ else "Join", func() -> void:
			if in_:
				_party.erase(h)
			else:
				_party.append(h)
			hud.rebuild(), in_, in_ or _party.size() < int(q.max_heroes))
		box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 40), h.name, "%s, level %d, damage %d%s" % [role_of(h), h.level, h.dps_score(), ", " + h.job if h.job != "" else ""], [b] as Array[Control]))
	return q.name

# ---------- one building ----------

func _building(b: Town.Building, box: VBoxContainer) -> String:
	if not b.alive:
		hud.close()
		return ""
	var row := c.data.row("Buildings", b.id)
	box.add_child(Look.label(str(row.get("game_text", "")), 15, Look.SOFT, true))
	var facts: Array[String] = ["Tier %d of 3. Strength %d of %d" % [b.tier(), ceilf(b.durability), b.max_durability]]
	for pair: Array in [["gold_tick", "%s gold per tick"], ["food_tick", "%s food per tick"], ["food_storage", "%s food storage"], ["pop_cap", "%s people housed"]]:
		var v := Ledger.at_level(row, pair[0], b.level)
		if pair[0] == "pop_cap":
			v = Hero._round(v * float(c.data.tuning("BLD_POP_MULT")))
		elif pair[0] == "food_tick" and v > 0:
			v = Hero._round(v * float(c.data.tuning("FOOD_PROD_MULT")) * float(c.data.tuning("SEASON_FOOD_MULT")[c.season()]))
		if v != 0:
			facts.append(pair[1] % Look.signed(int(v)))
	if b.id == "temple":
		facts.append("%d revives ready" % b.revives)
	var schools := c.training(c.ledger())
	if schools.has(b.id):
		facts.append("Trains %d heroes: %d experience each per tick" % [schools[b.id].heads.size(), schools[b.id].pool / schools[b.id].heads.size()])
	box.add_child(Look.label("\n".join(facts), 16, Look.TEXT, true))
	if not b.built or b.upgrading:
		box.add_child(Look.label("%s: %d seconds left" % ["Being upgraded" if b.built else "Being built", ceili(b.work_left)], 16, Look.SPUN, true))
	elif b.tier() < 3:
		var price := c.upgrade_cost(b)
		box.add_child(Look.button("Upgrade to %s: %s" % [row["name_l%d" % (b.level + 3)], _cost(price)], func() -> void: hud.play.order("upgrade", b), true, c.gold >= price))
	if b.built and b.id != "tree":
		_manager(b, box)
	var bar := HFlowContainer.new()
	if row.placement != "rock_node":
		bar.add_child(Look.button("Move", func() -> void: hud.play.start_move(b), false, not c.in_raid()))
	bar.add_child(Look.button("Really demolish: +%d gold" % c.refund(b) if _sure else "Demolish", func() -> void:
		if _sure:
			hud.play.order("demolish", b)
		else:
			_sure = true
			hud.rebuild(), false, not c.in_raid()))
	box.add_child(bar)
	return name_of(b)

func _manager(b: Town.Building, box: VBoxContainer) -> void:
	var job := Ledger.job_of(c.data, b.id)
	if job == "":
		return
	if b.manager != null and not _choosing:
		var h := b.manager
		var how := "Knows the work: 25% more" if Ledger.master_of(c.data, h, b.id) else "Learning: %d ticks to go" % (c._learning_time(b.id) - h.job_progress) if c.can_learn(h, b.id) else "Cannot learn this work"
		box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 44), h.name, "Runs it for 2 gold per tick. " + how, [Look.button("Change", func() -> void:
			_choosing = true
			hud.rebuild())] as Array[Control]))
		return
	if not _choosing:
		box.add_child(Look.button("Put a hero in charge (%s)" % job, func() -> void:
			_choosing = true
			hud.rebuild()))
		return
	box.add_child(Look.title("Who runs it?", 19))
	if b.manager != null:
		box.add_child(Look.button("Nobody", func() -> void: hud.play.order("assign", [b, null])))
	var fits := func(h: Hero) -> float: return (0.0 if Ledger.master_of(c.data, h, b.id) else 10.0 if c.can_learn(h, b.id) else 20.0) + (5.0 if c.managed_by(h) != null else 0.0)
	for h in Raid.ranked(c.heroes, fits):
		if h == b.manager:
			continue
		var knows := "Knows this work" if Ledger.master_of(c.data, h, b.id) else "Can learn it" if c.can_learn(h, b.id) else "Cannot learn it"
		var now := c.managed_by(h)
		box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 40), h.name, knows + (". Now runs the " + name_of(now) if now != null else ""), [Look.button("Choose", func() -> void:
			_choosing = false
			hud.play.order("assign", [b, h]), now == null)] as Array[Control]))

# ---------- the wheel ----------

func _wheel(box: VBoxContainer) -> String:
	var w := c.wheel
	var disc := WheelDisc.new()
	disc.custom_minimum_size = Vector2(0, 318)
	disc.prizes = w.look()
	box.add_child(disc)
	_disc = disc
	var ready := w.spins_left() > 0
	var wait := int(ceilf(w.seconds_to_wait()))
	var words := Look.label(_wheel_text if _wheel_text != "" else "These are your prizes. The next spin gets new ones.", 16, Look.SPUN if _wheel_text != "" else Look.TEXT, true)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var spin := Look.button("Spin" if ready else "Next spin in %d:%02d" % [wait / 60, wait % 60], Callable(), true, ready)
	spin.pressed.connect(func() -> void:
		spin.disabled = true
		var shown := disc.prizes.duplicate()
		var before := c.events.size()
		var i := w.spin()
		if i < 0:
			return
		var more := {}
		for e in c.events.slice(before):
			if e.what == "wheel":
				more = e
		disc.prizes = shown
		disc.turn(i)
		disc.stopped.connect(func() -> void:
			_wheel_text = won_text(more)
			words.text = _wheel_text
			words.add_theme_color_override("font_color", Look.SPUN)
			holding = true
			hud.play.after_order()
			hud.get_tree().create_timer(2.4).timeout.connect(func() -> void:
				holding = false
				if hud.page == "wheel":
					hud.rebuild()), CONNECT_ONE_SHOT))
	box.add_child(words)
	box.add_child(spin)
	for p in disc.prizes:
		var text: Array = PRIZES[p.id]
		box.add_child(Look.entry(Look.icon("prize_" + p.id, 30), text[0] + (": " + Look.num(p.amount) if p.amount > 0 else "") + (": 3% chance" if p.id == "mine" else ""), text[1]))
	return "Fortune Wheel"

func won_text(e: Dictionary) -> String:
	if e.is_empty():
		return ""
	var p: Dictionary = e.prize
	if e.get("instead", 0) > 0:
		return "Nothing to use it on: %s gold instead!" % Look.num(e.instead)
	match p.id:
		"gold":
			return "Won %s gold!" % Look.num(p.amount)
		"food":
			return "Won %s food!%s" % [Look.num(p.amount), " The stores are full: %s of it was sold." % Look.num(e.sold) if e.get("sold", 0) > 0 else ""]
		"potions":
			return "Alchemist Surplus: %d potions!" % p.amount
		"masonry":
			return "Masonry Surplus: now a %s!" % name_of(e.building)
		"mine":
			return "Jackpot! A new Rock Node." if (e.at as Vector2i).x >= 0 else "Jackpot! The Rock Node appears as soon as a tile is free."
	return "%s! %s" % [PRIZES[p.id][0], PRIZES[p.id][1]]

# ---------- menu ----------

func _menu(box: VBoxContainer) -> String:
	box.add_child(Look.label("Build a town, gather heroes and hold the Monolith. Raiders walk around your buildings, so make their way long. Rise to Emperor and raze all four strongholds to win.", 16, Look.TEXT, true))
	box.add_child(Look.label("Move: drag, or W A S D\nZoom: pinch, or the mouse wheel\nTurn: two fingers, right mouse button, or Q and E\nPause: Space. Speed: 1, 2, 3. Raid route: R", 15, Look.SOFT, true))
	box.add_child(Look.button("Raids survived: %d. Rank score: %s" % [c.raids_survived, Look.num(c.score())], Callable(func() -> void: pass), false, false))
	box.add_child(Look.button("Start a new game", func() -> void: hud.ask("Start a new game?", "This town will be gone.", [["New game", func() -> void: hud.play.new_game()], ["Keep playing", Callable()]])))
	box.add_child(Look.button("Speed test", func() -> void: hud.play.get_tree().change_scene_to_file("res://game/spike.tscn")))
	box.add_child(Look.label("Test build %s. The game is not saved yet: closing it ends this town." % ProjectSettings.get_setting("application/config/version"), 14, Look.SOFT, true))
	return "Menu"
