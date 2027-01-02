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
var _towns := false ## Build shows Building Management
var _staff := false ## Heroes shows Building Managers
var _kind := "All" ## of the buildings listed in Building Management
var _runs := "All" ## of the buildings listed in Building Managers
var _sort := "Level" ## of the heroes
var _picking: Town.Building ## the building in the list that gets a manager
var _order: Array[Town.Building] = [] ## kept while the list is open, so that no row moves under a finger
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
	_picking = null
	_order.clear()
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
		"wild":
			return _wild(about, box)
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

## Two lists behind one tab at the bottom.
func _views(box: VBoxContainer, names: Array[String], second: bool, pick: Callable) -> void:
	var bar := HBoxContainer.new()
	for i in 2:
		var b := Look.button(names[i], func() -> void:
			pick.call(i == 1)
			_picking = null
			_order.clear()
			hud.to_top()
			hud.rebuild())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if second == (i == 1):
			Look.gold_button(b)
		bar.add_child(b)
	box.add_child(bar)

func _filter(box: VBoxContainer, names: Array[String], now: String, pick: Callable, counts := {}) -> void:
	var bar := HFlowContainer.new()
	for n in names:
		var b := Look.button("%s (%d)" % [n, counts[n]] if counts.has(n) else n, func() -> void:
			pick.call(n)
			_picking = null
			_order.clear()
			hud.to_top()
			hud.rebuild())
		if n == now:
			Look.gold_button(b)
		bar.add_child(b)
	box.add_child(bar)

## The list in its first order; what is new comes last, what is gone drops out.
func _steady(list: Array[Town.Building], rank: Callable) -> Array[Town.Building]:
	if _order.is_empty():
		_order = list.duplicate()
		_order.sort_custom(func(a: Town.Building, b: Town.Building) -> bool:
			var x: float = rank.call(a)
			var y: float = rank.call(b)
			return x < y if x != y else name_of(a) < name_of(b) if name_of(a) != name_of(b) else a.idx < b.idx)
	else:
		_order = _order.filter(func(b: Town.Building) -> bool: return b.alive)
		for b in list:
			if not b in _order:
				_order.append(b)
	return _order

func _town(box: VBoxContainer) -> String:
	var kinds: Array[String] = ["All"]
	kinds.append_array(GROUPS)
	_filter(box, kinds, _kind, func(n: String) -> void: _kind = n)
	var list: Array[Town.Building] = c.town.living().filter(func(b: Town.Building) -> bool: return _kind == "All" or c.data.row("Buildings", b.id).category == _kind)
	if list.is_empty():
		box.add_child(Look.label("Nothing of this kind stands in your town yet.", 16, Look.SOFT, true))
	for b in _steady(list, func(x: Town.Building) -> float: return x.durability / x.max_durability):
		var hurt := b.durability < b.max_durability
		var lines: Array[String] = ["Tier %d. Strength %d of %d%s" % [b.tier(), ceilf(b.durability), b.max_durability, ", damaged" if hurt else ""]]
		if not b.built or b.upgrading:
			lines.append("%s: %d seconds left" % ["Being upgraded" if b.built else "Being built", ceili(b.work_left)])
		elif b.tier() < 3:
			lines.append("Upgrade: " + _cost(c.upgrade_cost(b)))
		if b.built and b.id != "tree" and Ledger.job_of(c.data, b.id) != "":
			lines.append("Manager: " + (b.manager.name if b.manager != null else "none"))
		box.add_child(Look.entry(Look.picture(hud.play.model_picture(b.id, b.tier()), 54), name_of(b), "\n".join(lines), [Look.button("Manage", func() -> void: hud.play.show_building(b))] as Array[Control], Look.BAD if hurt else Look.SOFT))
	return "Building Management"

func _managers(box: VBoxContainer) -> String:
	var all: Array[Town.Building] = c.town.living().filter(func(b: Town.Building) -> bool: return b.built and b.id != "tree" and Ledger.job_of(c.data, b.id) != "")
	var none := func(b: Town.Building) -> bool: return b.manager == null
	var raw := func(b: Town.Building) -> bool: return b.manager != null and not Ledger.master_of(c.data, b.manager, b.id)
	_filter(box, ["All", "No manager", "Unskilled"], _runs, func(n: String) -> void: _runs = n, {"All": all.size(), "No manager": all.filter(none).size(), "Unskilled": all.filter(raw).size()})
	var list := all if _runs == "All" else all.filter(none if _runs == "No manager" else raw)
	if list.is_empty() and _order.is_empty():
		box.add_child(Look.label("No building to show here.", 16, Look.SOFT, true))
	box.add_child(Look.label("A manager is paid 2 gold per tick. One who knows the work brings 25% more.", 14, Look.SOFT, true))
	var idle := c.idle_heroes()
	for b in _steady(list, func(x: Town.Building) -> float: return 0.0 if x.manager == null else 1.0 if raw.call(x) else 2.0):
		var fit := c.best_fit(b, idle)
		var words := "%s: %s" % [Ledger.job_of(c.data, b.id), "no manager" if b.manager == null else "%s. %s" % [b.manager.name, _skill(b, b.manager)]]
		var acts := VBoxContainer.new()
		acts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if fit != b.manager:
			words += "\nBest fit: %s, %s" % [fit.name, "knows this work" if Ledger.master_of(c.data, fit, b.id) else "can learn it"]
			acts.add_child(Look.button("Best fit", func() -> void:
				_picking = null
				hud.play.order("assign", [b, fit]), true))
		elif b.manager == null:
			words += "\nNo free hero can do this work"
		acts.add_child(Look.button("Cancel" if _picking == b else "Choose" if b.manager == null else "Change", func() -> void:
			_picking = null if _picking == b else b
			hud.rebuild()))
		box.add_child(Look.entry(Look.picture(hud.play.model_picture(b.id, b.tier()), 54), name_of(b), words, [acts] as Array[Control], Look.GOOD if b.manager != null and not raw.call(b) else Look.SOFT))
		if _picking == b:
			_candidates(b, box)
	return "Building Managers"

func _build(box: VBoxContainer) -> String:
	_views(box, ["Build", "Building Management"], _towns, func(on: bool) -> void: _towns = on)
	if _towns:
		return _town(box)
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
		var why := "Reach the rank of Marquis" if row.get("class_req") == "thief" else "Needs %s" % Look.a(c.data.row("Buildings", row.requires).name_l1) if row.get("requires") and c.how_many(row.requires) == 0 else "Comes with a class you can choose later"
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
		box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 54), h.name, "%s, %s%s\n%s\nLeaves in %s" % [class_label(h), role_of(h), ", knows the work of " + Look.a(h.job) if h.job != "" else "", scores.strip_edges(), Look.time(h.waits * 14.0 - c.clock)], [hire] as Array[Control]))
	for t in c.tavern_due:
		box.add_child(Look.entry(null, "An empty chair", "Somebody new arrives in %s" % Look.time(t * 14.0 - c.clock)))
	return "Tavern"

# ---------- heroes ----------

func _state(h: Hero) -> String:
	if h.status == Hero.Status.QUESTING:
		return "On a quest"
	if h.status == Hero.Status.SLEEPING:
		return "Asleep from hunger until there is food" if h.famished else "Fallen, waiting to be revived"
	var job := c.managed_by(h)
	return "Runs the " + name_of(job) if job != null else "Free"

func _heroes(box: VBoxContainer) -> String:
	_views(box, ["Heroes", "Building Managers"], _staff, func(on: bool) -> void: _staff = on)
	if _staff:
		return _managers(box)
	var sorts: Array[String] = ["Level", "Class", "Job"]
	box.add_child(Look.label("Sort by", 15, Look.SOFT))
	_filter(box, sorts, _sort, func(n: String) -> void: _sort = n)
	var group := func(h: Hero) -> String: return class_label(h) if _sort == "Class" else h.job if h.job != "" else "No job yet"
	var groups := {}
	if _sort != "Level":
		for h in c.heroes:
			groups[group.call(h)] = groups.get(group.call(h), 0) + 1
	var list := c.heroes.duplicate()
	list.sort_custom(func(a: Hero, b: Hero) -> bool:
		if _sort != "Level" and group.call(a) != group.call(b):
			if _sort == "Job" and (a.job == "") != (b.job == ""): # who has none comes last
				return a.job != ""
			return group.call(a) < group.call(b)
		return a.level > b.level if a.level != b.level else a.name < b.name)
	var last := ""
	for h: Hero in list:
		if _sort != "Level" and group.call(h) != last:
			last = group.call(h)
			box.add_child(Look.title("%s (%d)" % [last, groups[last]], 19))
		var see := Look.button("Open", func() -> void: hud.play.show_hero(h, true))
		var e := Look.entry(Look.picture(Crowd.portrait(h.class_id), 50), h.name, "%s, level %d, %d units\nJob: %s\nHealth %d of %d. %s" % [class_label(h), h.level, h.units - 1, h.job if h.job != "" else "none yet", ceilf(h.hp), h.max_hp, _state(h)], [see] as Array[Control], Look.BAD if h.status == Hero.Status.SLEEPING else Look.SOFT)
		box.add_child(e)
	return "Heroes (%d)" % c.heroes.size()

func _hero(h: Hero, box: VBoxContainer) -> String:
	if not h in c.heroes:
		hud.close()
		return ""
	h.refresh()
	box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 84), "%s, level %d" % [class_label(h), h.level], "%s. %s.%s" % [role_of(h), _state(h), "\nKnows the work of " + Look.a(h.job) if h.job != "" else ""]))
	var need := h.level * int(c.data.tuning("XP_PER_LEVEL"))
	var books := c.ledger()
	var facts := GridContainer.new()
	facts.columns = 2
	facts.add_theme_constant_override("h_separation", 22)
	facts.add_theme_constant_override("v_separation", 0)
	for fact: String in ["Health %d of %d" % [ceilf(h.hp), h.max_hp], "Damage score %d" % h.dps_score(), "Armour %d" % h.armor, "Units %d of %d" % [h.units - 1, c.squad_cap(h, books) - 1],
			"Highest level reached" if h.level >= int(c.data.tuning("HERO_LEVEL_CAP")) else "Experience %d of %d" % [h.xp, need]]:
		facts.add_child(Look.label(fact, 16, Look.TEXT))
	box.add_child(facts)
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
			var words := item_words(it)
			box.add_child(Look.entry(item_picture(it), words[0], "%s. %s" % [slot, words[1]] if words[1] != "" else slot))
	box.add_child(Look.button("Follow on the map", func() -> void: hud.play.follow(h)))
	return h.name

## On paper, so that dark steel stands out from the dark page.
func item_picture(it: Item, size := 42) -> TextureRect:
	var r := Look.picture(ItemArt.picture(it.unique if it.unique != "" else it.family), size)
	var paper := Panel.new()
	paper.show_behind_parent = true
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	paper.add_theme_stylebox_override("panel", Look.box(Look.TEXT, Color(Look.THREAD, 0.6), 4, 0, 0))
	r.add_child(paper)
	return r

## Its name, and what it gives.
func item_words(it: Item) -> Array[String]:
	var row := c.data.row("Equipment", it.unique if it.unique != "" else it.family)
	var name_: String = row.name if it.tier == 1 or it.unique != "" else row.get("name_t%d" % it.tier, row.name)
	var gives: Array[String] = []
	if it.attack > 0:
		gives.append("+%d attack" % it.attack)
	if it.armor > 0:
		gives.append("+%d armour" % it.armor)
	if it.hp > 0:
		gives.append("+%d health" % it.hp)
	return ["%s%s%s" % [name_, " +%d" % it.enh if it.enh > 0 else "", ", " + it.rarity if it.rarity != "Common" else ""], ", ".join(gives)]

# ---------- quests ----------

## The best party for every quest and its chance. Worked out when something changed, not on every look.
var plans := {}

func plan() -> void:
	plans.clear()
	for q: Dictionary in c.quests.board + open_raids():
		var party := c.quests.best_party(q)
		plans[q.id] = [party, c.quests.report(q, party)]

## Strongholds the player may attack now.
func open_raids() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q: Dictionary in c.quests.strongholds():
		if int(q.min_rank) <= c.rank and not q.id in c.razed and not c.quests.trips.any(func(t: Quests.Trip) -> bool: return t.quest.id == q.id):
			out.append(q)
	return out

func ready_quests(least := 60) -> int:
	return c.quests.board.filter(func(q: Dictionary) -> bool: return plans.has(q.id) and plans[q.id][1].chance >= least and c.food >= int(q.food_cost)).size()

var _show_rest := false

func _quests(box: VBoxContainer) -> String:
	plan()
	if not c.quests.trips.is_empty():
		box.add_child(Look.title("Active Quests", 19))
		for t in c.quests.trips:
			box.add_child(_trip(t))
	var by_chance := func(a: Dictionary, b: Dictionary) -> bool: return plans[a.id][1].chance > plans[b.id][1].chance
	var raids := open_raids()
	box.add_child(Look.title("Stronghold Raids", 19))
	for q in raids:
		box.add_child(_quest_card(q))
	var next: Array = c.quests.strongholds().filter(func(q: Dictionary) -> bool: return int(q.min_rank) > c.rank and not q.id in c.razed)
	var state := "%d of 4 strongholds razed." % c.razed.size()
	if not next.is_empty():
		state += " %s opens at the rank of %s." % [next[0].name, c.ranks()[int(next[0].min_rank)].name]
	box.add_child(Look.label(state, 14, Look.SOFT, true))
	var board := c.quests.board.duplicate()
	board.sort_custom(by_chance)
	var can: Array = board.filter(func(q: Dictionary) -> bool: return plans[q.id][1].chance > 0)
	var cannot: Array = board.filter(func(q: Dictionary) -> bool: return plans[q.id][1].chance == 0)
	box.add_child(Look.title("Available Quests", 19))
	var together := c.quests.share_out()
	if together.size() > 1:
		box.add_child(Look.button("Send all with 60% or more", func() -> void: hud.play.order("send_all")))
		box.add_child(Look.label("Sent together, %d parties share your heroes. Success: %s." % [together.size(), ", ".join(together.map(func(one: Array) -> String: return "%d%%" % one[2]))], 15, Look.TEXT, true))
	for q: Dictionary in can:
		box.add_child(_quest_card(q))
	if can.is_empty():
		box.add_child(Look.label("No free party can win a quest right now.", 15, Look.SOFT, true))
	if not cannot.is_empty():
		box.add_child(Look.button("%s %d quests your free heroes cannot do" % ["Hide" if _show_rest else "Show", cannot.size()], func() -> void:
			_show_rest = not _show_rest
			hud.rebuild()))
		if _show_rest:
			for q: Dictionary in cannot:
				box.add_child(_quest_card(q))
	return "Quests & Stronghold Raids"

static func chance_word(chance: int) -> Array: ## [word, colour]
	return ["Very likely", Look.GOOD] if chance >= 85 else ["Likely", Look.GOOD] if chance >= 70 else ["Risky", Look.SPUN] if chance >= 45 else ["Unlikely", Look.BAD] if chance > 0 else ["Not possible", Look.BAD]

func _amount(icon: String, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.add_child(Look.icon(icon, 20))
	row.add_child(Look.label(text, 16, Look.SPUN))
	return row

func _trip(t: Quests.Trip) -> PanelContainer:
	var pace := 1.0 + c.ledger().tier("tower") * 0.12
	var left := ceili((float(t.quest.duration_ticks) - t.progress) / pace) * 14.0 - c.clock
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Look.LOOM, Color(Look.THREAD, 0.14), 4, 10, 6))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	p.add_child(col)
	col.add_child(Look.label(_title(t.quest), 16, Look.SPUN, true))
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 10
	bar.add_theme_stylebox_override("background", Look.box(Look.NIGHT, Color(Look.THREAD, 0.3), 3, 0, 0))
	bar.add_theme_stylebox_override("fill", Look.box(Look.THREAD, Color.TRANSPARENT, 3, 0, 0))
	bar.value = 100.0 * t.progress / float(t.quest.duration_ticks)
	col.add_child(bar)
	col.add_child(Look.label("Back in %s. Success: %d%%. %d heroes away." % [Look.time(left), t.chance, t.party.size()], 15, Look.TEXT, true))
	return p

func _title(q: Dictionary) -> String:
	return ("Raid on " + str(q.name)) if Quests.is_stronghold(q) else str(q.name)

## Everything needed to decide, without opening anything: chance, reward, time, cost, what is missing, who would go.
func _quest_card(q: Dictionary) -> PanelContainer:
	var party: Array[Hero] = plans[q.id][0]
	var r: Dictionary = plans[q.id][1]
	var word := chance_word(r.chance)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Look.LOOM, Color(Look.THREAD, 0.22), 4, 10, 8))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	p.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	col.add_child(top)
	var odds := VBoxContainer.new()
	odds.add_theme_constant_override("separation", -4)
	odds.custom_minimum_size.x = 92
	var big := Look.title("%d%%" % r.chance, 30)
	big.add_theme_color_override("font_color", word[1])
	odds.add_child(big)
	odds.add_child(Look.label(word[0], 14, word[1]))
	top.add_child(odds)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_ := Look.label(_title(q), 17, Look.SPUN, true)
	name_.add_theme_font_override("font", preload("res://assets/fonts/sans700.woff2"))
	words.add_child(name_)
	var short_food := c.food < int(q.food_cost)
	words.add_child(Look.label("%s%s, costs %d food" % ["" if Quests.is_stronghold(q) else str(q.difficulty) + ", ", Look.time(float(q.duration_ticks) * 14.0) + " min", q.food_cost], 15, Look.BAD if short_food else Look.TEXT, true))
	top.add_child(words)
	var gifts := HFlowContainer.new()
	gifts.add_theme_constant_override("h_separation", 14)
	gifts.add_child(_amount("prize_gold", Look.num(q.reward_gold)))
	if int(q.get("reward_food", 0)) > 0:
		gifts.add_child(_amount("prize_food", Look.num(q.reward_food)))
	gifts.add_child(_amount("star", "%s XP" % Look.num(float(q.reward_xp) * float(c.data.tuning("QUEST_XP_MULT")))))
	if q.get("is_scout", false):
		gifts.add_child(_amount("route", "Next raid's direction"))
	elif Quests.is_stronghold(q):
		gifts.add_child(_amount("crown", "Rank and loot"))
	elif q.get("loot_item_id"):
		gifts.add_child(_amount("prize_potions" if q.loot_item_id == "con_poultice" else "chest", "Potion" if q.loot_item_id == "con_poultice" else "Maybe loot"))
	col.add_child(gifts)
	var missing := lacking(q, r, party)
	if missing != "":
		col.add_child(Look.label(missing, 15, Look.BAD, true))
	var row := HBoxContainer.new()
	var faces := HBoxContainer.new()
	faces.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	faces.add_theme_constant_override("separation", 2)
	for h in party.slice(0, 5):
		var f := Look.picture(Crowd.portrait(h.class_id), 30)
		faces.add_child(f)
	if party.size() > 5:
		faces.add_child(Look.label("+%d" % (party.size() - 5), 15))
	row.add_child(faces)
	row.add_child(Look.button("Choose", func() -> void: hud.open("quest", q)))
	row.add_child(Look.button("Send %d" % party.size(), func() -> void: hud.play.order("send", [q, party, false]), true, r.chance > 0 and party.size() >= int(q.min_heroes) and not short_food))
	col.add_child(row)
	return p

## Why the chance is not better, in one line; "" when all is well.
func lacking(q: Dictionary, r: Dictionary, party: Array[Hero]) -> String:
	var out: Array[String] = []
	if c.food < int(q.food_cost):
		out.append("%d more food" % (int(q.food_cost) - c.food))
	if party.size() < int(q.min_heroes):
		out.append("%d free heroes (you have %d)" % [q.min_heroes, party.size()])
	if Quests.is_stronghold(q) or q.get("needs_tank_healer", false):
		if not r.tank:
			out.append("a tank")
		if not r.healer:
			out.append("a healer")
	if not r.job_ok:
		out.append("%s (without: %d%% less)" % [Look.a(r.job), q.job_weight_pct])
	if r.damage < r.need:
		out.append("more damage (%s of %s)" % [Look.num(r.damage), Look.num(r.need)])
	return "Needs " + ", ".join(out) if not out.is_empty() else ""

func reward(q: Dictionary) -> String:
	return "%s gold, %s food, %s experience" % [Look.num(q.reward_gold), Look.num(q.get("reward_food", 0)), Look.num(float(q.reward_xp) * float(c.data.tuning("QUEST_XP_MULT")))]

func _quest(q: Dictionary, box: VBoxContainer) -> String:
	if not Quests.is_stronghold(q) and not q in c.quests.board:
		hud.close()
		return ""
	_party = _party.filter(func(h: Hero) -> bool: return h in c.heroes and h.status == Hero.Status.ACTIVE)
	var r := c.quests.report(q, _party, _potion)
	box.add_child(Look.label(str(q.get("notes", "")), 15, Look.SOFT, true))
	box.add_child(Look.label("Brings %s.\nTakes %s minutes and %d food." % [reward(q), Look.time(float(q.duration_ticks) * 14.0), q.food_cost], 15, Look.TEXT, true))
	var good := Look.GOOD if r.chance >= 75 else Look.SPUN if r.chance >= 50 else Look.BAD
	var big := Look.title("%d%% success: %s" % [r.chance, str(chance_word(r.chance)[0]).to_lower()], 24)
	big.add_theme_color_override("font_color", good)
	box.add_child(big)
	var lines: Array[String] = ["Damage %s of %s needed" % [Look.num(r.damage), Look.num(r.need)]]
	if Quests.is_stronghold(q) or q.get("needs_tank_healer", false):
		lines.append("Tank: %s. Healer: %s" % ["yes" if r.tank else "missing", "yes" if r.healer else "missing"])
	if r.job != "":
		lines.append("Someone who knows the work of %s: %s" % [Look.a(r.job), "yes" if r.job_ok else "no, that costs %d%%" % int(q.job_weight_pct)])
	box.add_child(Look.label("\n".join(lines), 15, Look.TEXT, true))
	box.add_child(Look.button("Back to all quests", func() -> void: hud.open("quests")))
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
	return _title(q)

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
	bar.add_child(Look.button("Turn", func() -> void: hud.play.order("turn", b)))
	bar.add_child(Look.button(("Really cut it down" if b.id == "tree" else "Really demolish: +%d gold" % c.refund(b)) if _sure else "Cut down" if b.id == "tree" else "Demolish", func() -> void:
		if _sure:
			hud.play.order("demolish", b)
		else:
			_sure = true
			hud.rebuild(), false, not c.in_raid()))
	box.add_child(bar)
	return name_of(b)

func _skill(b: Town.Building, h: Hero) -> String:
	return "Knows the work: 25% more" if Ledger.master_of(c.data, h, b.id) else "Learning: %d ticks to go" % (c._learning_time(b.id) - h.job_progress) if c.can_learn(h, b.id) else "Cannot learn this work"

func _manager(b: Town.Building, box: VBoxContainer) -> void:
	var job := Ledger.job_of(c.data, b.id)
	if job == "":
		return
	if b.manager != null and not _choosing:
		var h := b.manager
		box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 44), h.name, "Runs it for 2 gold per tick. " + _skill(b, h), [Look.button("Change", func() -> void:
			_choosing = true
			hud.rebuild())] as Array[Control]))
		return
	if not _choosing:
		box.add_child(Look.button("Put a hero in charge (%s)" % job, func() -> void:
			_choosing = true
			hud.rebuild()))
		return
	_candidates(b, box)

func _candidates(b: Town.Building, box: VBoxContainer) -> void:
	box.add_child(Look.title("Who runs it?", 19))
	if b.manager != null:
		box.add_child(Look.button("Nobody", func() -> void:
			_picking = null
			hud.play.order("assign", [b, null])))
	var fits := func(h: Hero) -> float: return (0.0 if Ledger.master_of(c.data, h, b.id) else 10.0 if c.can_learn(h, b.id) else 20.0) + (5.0 if c.managed_by(h) != null else 0.0)
	for h in Raid.ranked(c.heroes, fits):
		if h == b.manager:
			continue
		var knows := "Knows this work" if Ledger.master_of(c.data, h, b.id) else "Can learn it" if c.can_learn(h, b.id) else "Cannot learn it"
		var now := c.managed_by(h)
		box.add_child(Look.entry(Look.picture(Crowd.portrait(h.class_id), 40), h.name, knows + (". Now runs the " + name_of(now) if now != null else ""), [Look.button("Choose", func() -> void:
			_choosing = false
			_picking = null
			hud.play.order("assign", [b, h]), now == null)] as Array[Control]))

func _wild(tile: Vector2i, box: VBoxContainer) -> String:
	if c.trees_on(Rect2i(tile, Vector2i.ONE)) == 0:
		hud.close()
		return ""
	box.add_child(Look.label("Raiders walk slower past trees. A Forester's Camp with a hero in charge turns it into a grove that brings gold and food.", 16, Look.TEXT, true))
	box.add_child(Look.button("Cut it down", func() -> void: hud.play.order("chop", tile), true))
	box.add_child(Look.label("Brings nothing. Building on a tree cuts it down too.", 14, Look.SOFT, true))
	return "Wild Tree"

# ---------- the wheel ----------

func _wheel(box: VBoxContainer) -> String:
	var w := c.wheel
	var disc := WheelDisc.new()
	disc.custom_minimum_size = Vector2(0, 392)
	disc.prizes = w.look()
	disc.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_child(disc)
	_disc = disc
	var ready := w.spins_left() > 0
	var wait := int(ceilf(w.seconds_to_wait()))
	var words := Look.label(_wheel_text if _wheel_text != "" else "Tap a prize to see what it does.", 18, Look.SPUN if _wheel_text != "" else Look.TEXT, true)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_theme_color_override("font_outline_color", Look.NIGHT) # it stands on the map, not in a box
	words.add_theme_constant_override("outline_size", 12)
	disc.asked.connect(func(k: int) -> void:
		var pr: Dictionary = disc.prizes[k]
		words.text = "%s%s%s. %s" % [PRIZES[pr.id][0], ": " + Look.num(pr.amount) if pr.amount > 0 else "", " (3% chance)" if pr.id == "mine" else "", PRIZES[pr.id][1]])
	var spin := Look.button("Spin" if ready else "Next in\n" + Look.time(wait), Callable(), true, ready)
	_round(spin, ready)
	var hide_ := Look.icon_button("close", hud.close, "Close")
	disc.add_child(spin)
	disc.add_child(hide_)
	disc.resized.connect(func() -> void:
		var r := disc.radius()
		spin.size = Vector2.ONE * r * 0.58
		spin.position = disc.middle() - spin.size * 0.5
		hide_.size = Vector2(44, 44)
		hide_.position = disc.middle() + Vector2(r * 0.80, -r - 6.0))
	disc.ticked.connect(func() -> void: hud.play.sfx.play("tick"))
	spin.pressed.connect(func() -> void:
		spin.disabled = true
		spin.text = "..."
		words.text = ""
		Input.vibrate_handheld(20)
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
			words.add_theme_font_size_override("font_size", 25)
			words.pivot_offset = words.size * 0.5
			words.scale = Vector2(0.6, 0.6)
			words.create_tween().tween_property(words, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			spin.text = "Won!"
			hud.play.sfx.play("chime")
			hud.toast(_wheel_text, Look.SPUN)
			Input.vibrate_handheld(60)
			holding = true
			hud.play.after_order()
			hud.get_tree().create_timer(3.4).timeout.connect(func() -> void:
				holding = false
				if is_instance_valid(hud) and hud.page == "wheel":
					hud.rebuild()), CONNECT_ONE_SHOT))
	box.add_child(words)
	return ""

## The round button in the middle of the wheel.
func _round(b: Button, ready: bool) -> void:
	b.custom_minimum_size = Vector2.ZERO
	b.add_theme_font_size_override("font_size", 25 if ready else 17)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var o := StyleBoxFlat.new()
		o.bg_color = {"normal": Look.THREAD, "hover": Look.SPUN, "pressed": Look.THREAD.darkened(0.25), "disabled": Look.LOOM}[state]
		o.border_color = Look.SPUN
		o.set_border_width_all(2)
		o.set_corner_radius_all(200)
		o.corner_detail = 24
		o.anti_aliasing_size = 0.6
		b.add_theme_stylebox_override(state, o)
	b.add_theme_color_override("font_disabled_color", Look.TEXT)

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
			return "Masonry Surplus: now %s!" % Look.a(name_of(e.building))
		"mine":
			return "Jackpot! A new Rock Node." if (e.at as Vector2i).x >= 0 else "Jackpot! The Rock Node appears as soon as a tile is free."
	return "%s! %s" % [PRIZES[p.id][0], PRIZES[p.id][1]]

# ---------- menu ----------

## "Music 70%" with a quieter and a louder button.
func _loudness(what: String, node: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	var v := roundi(node.volume * 10.0)
	var l := Look.label("%s: %s" % [what, "off" if v == 0 else "%d%%" % (v * 10)], 17, Look.SPUN)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	for step: Array in [["Quieter", -1, v > 0], ["Louder", 1, v < 10]]:
		row.add_child(Look.button(step[0], func() -> void:
			node.volume = clampf((v + step[1]) / 10.0, 0.0, 1.0)
			hud.play.save_settings()
			hud.rebuild(), false, step[2]))
	return row

## Test town: hold season, hour and weather still to look at them.
func _sky_buttons(box: VBoxContainer) -> void:
	var w: Weather = hud.play.view.weather
	var names: Array[String] = ["Spring", "Summer", "Autumn", "Winter"]
	box.add_child(Look.button("Season: %s" % ("as it comes" if w.fixed_season < 0 else names[w.fixed_season]), func() -> void:
		w.fixed_season = w.fixed_season + 1 if w.fixed_season < 3 else -1
		hud.play.look_at_sky()))
	var hours := {-1.0: "as it comes", 0.5: "Noon", 0.72: "Dusk", 0.0: "Night", 0.28: "Dawn"}
	box.add_child(Look.button("Hour: %s" % hours.get(w.fixed_clock, "as it comes"), func() -> void:
		var all := hours.keys()
		w.fixed_clock = all[(all.find(w.fixed_clock) + 1) % all.size()]
		hud.play.look_at_sky()))
	var skies := {"": "as it comes", "clear": "Clear", "rain": "Rain (snow in winter)", "fog": "Fog"}
	box.add_child(Look.button("Weather: %s" % skies.get(w.fixed_kind, "as it comes"), func() -> void:
		var all := skies.keys()
		w.fixed_kind = all[(all.find(w.fixed_kind) + 1) % all.size()]
		hud.play.look_at_sky()))

## Rows of finished buildings in the test town, newest first: name, where `play` keeps their corner, the middle of the row from there.
const ROWS := [
	["the assassins' houses", "contract_row", Vector2(4.0, 3.6)],
	["the elemental nexus", "nexus_row", Vector2(4.0, 3.6)],
	["the observatories", "star_row", Vector2(4.0, 3.6)],
	["the reliquaries", "relic_row", Vector2(4.0, 3.6)],
	["the gambling halls", "gamble_row", Vector2(4.0, 3.6)],
	["the thieves' guilds", "guild_row", Vector2(4.0, 3.6)],
	["the thieves", "thief_row", Vector2(2.5, 2.6)],
	["the jewelers", "jewel_row", Vector2(2.5, 2.6)],
	["the foresters", "forester_row", Vector2(2.5, 2.6)],
	["the armories", "armory_row", Vector2(4.0, 3.6)],
	["the forges", "forge_row", Vector2(4.0, 3.6)],
	["the mines", "mine_row", Vector2(2.5, 2.6)],
	["the keeps", "keep_row", Vector2(5.5, 3.0)],
	["the scribes", "scribe_row", Vector2(2.5, 2.6)],
	["the mage schools", "school_row", Vector2(5.5, 3.6)],
	["the magic mills", "mill_row", Vector2(4.0, 3.0)],
	["the barracks", "barracks_row", Vector2(4.0, 3.0)],
	["the granaries", "granary_row", Vector2(4.0, 3.0)],
	["the air docks", "dock_row", Vector2(4.0, 3.0)],
	["the guest house and inn", "inn_row", Vector2(4.0, 3.0)],
	["the mages' cottages", "mage_row", Vector2(2.5, 2.5)],
	["the clerics' houses", "cleric_row", Vector2(2.5, 2.5)],
	["the shrine and temple", "temple_row", Vector2(4.0, 3.0)],
	["the enchanted woods", "wood_row", Vector2(4.0, 3.0)],
	["the markets", "market_row", Vector2(4.0, 3.0)],
	["the arenas", "arena_row", Vector2(7.0, 4.5)],
	["the gardens in the trees", "garden_row", Vector2(4.0, 3.0)],
	["the halls and residences", "house_row", Vector2(7.0, 3.0)],
]

func _menu(box: VBoxContainer) -> String:
	box.add_child(Look.label("Build a town, gather heroes and hold the Monolith. Raiders walk around your buildings, so make their way long. Rise to Emperor and raze all four strongholds to win.", 16, Look.TEXT, true))
	box.add_child(Look.label("Move: drag, or W A S D\nZoom: pinch, or the mouse wheel\nTurn the view: twist two fingers, right mouse button, or Q and E\nTurn a building: tap it, then Turn, or F\nTilt: slide two fingers up or down, or the right mouse button\nPause: Space. Speed: 1, 2, 3. Raid route: R", 15, Look.SOFT, true))
	box.add_child(Look.label("Raids survived: %d. Rank score: %s" % [c.raids_survived, Look.num(c.score())], 17, Look.SPUN, true))
	box.add_child(Look.button("Start a new game", func() -> void: hud.ask("Start a new game?", "This town will be gone.", [["New game", func() -> void: hud.play.new_game()], ["Keep playing", Callable()]])))
	box.add_child(Look.button("Day, night and weather: %s" % ("on" if Weather.on else "off"), func() -> void:
		Weather.on = not Weather.on
		hud.play.save_settings()
		hud.rebuild()))
	if hud.play.testing:
		_sky_buttons(box)
		box.add_child(Look.button("Back to my town", func() -> void: hud.play.leave_test_town(), true))
		box.add_child(Look.button("Watercolour: on" if Paint.on else "Watercolour: off", func() -> void:
			Paint.turn(not Paint.on)
			hud.play.view.set_clock(hud.play.view.clock)
			hud.rebuild()))
		for row: Array in ROWS:
			var corner: Vector2i = hud.play.get(row[1])
			box.add_child(Look.button("Go to " + row[0], func() -> void:
				var at: Vector2 = Vector2(corner) + row[2]
				hud.play.rig.go_to(Vector3(at.x, hud.play.view.ground(at), at.y))
				hud.close(), false, corner.x >= 0))
		box.add_child(Look.button("Go to the farms on the hill", func() -> void:
			hud.play.rig.go_to(Vector3(hud.play.farm_hill.x, hud.play.view.ground(hud.play.farm_hill), hud.play.farm_hill.y))
			hud.close()))
		box.add_child(Look.button("Speed test: a town with 40 Public Baths", func() -> void: hud.play.test_town(40)))
	else:
		box.add_child(Look.button("See the new buildings in a test town", func() -> void: hud.play.test_town()))
	box.add_child(Look.button("Speed test: 300 fighters, old pictures against 3D", func() -> void: hud.play.speed_test()))
	box.add_child(_loudness("Music", hud.play.music))
	box.add_child(_loudness("Sounds", hud.play.sfx))
	var bright := HBoxContainer.new()
	var share := roundi(hud.play.brightness * 10.0)
	var l := Look.label("Brightness: %d%%" % (share * 10), 17, Look.SPUN)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bright.add_child(l)
	for step: Array in [["Darker", -1, share > 7], ["Brighter", 1, share < 12]]:
		bright.add_child(Look.button(step[0], func() -> void:
			hud.play.brightness = (share + step[1]) / 10.0
			hud.play.save_settings()
			hud.rebuild(), false, step[2]))
	box.add_child(bright)
	box.add_child(Look.label("Special thanks to David Joiner, aka Talin, for letting us use his music composition for game tracks such as \"Brand New Day\" and \"Battle Theme\".", 15, Look.TEXT, true))
	box.add_child(Look.label("Test build %s. The town is saved on this device every tick between raids." % ProjectSettings.get_setting("application/config/version"), 14, Look.SOFT, true))
	return "Menu"
