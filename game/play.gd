extends Node3D
## The game screen: runs a Campaign (the rules), shows it, and turns taps, clicks and keys into orders.
## Command line, for screenshots: -- --shot=file.png [--scene=start|town|raid|boss] [--page=build|tavern|...] [--models[=farms|houses|gardens|arenas|markets|woods|temples|clerics|mages|inns|docks|granaries|barracks|mills|schools|scribes|keeps|mines|forges|armories|foresters|jewelers|thieves|guilds|casinos|reliquaries|observatories|nexuses|contracts|airship|trees]] [--turn=degrees] [--beaten=bosses so far] [--on=hero|raider|boss [--nth=number]] [--kind=goblin|...: every raider drawn as this kind] [--sprites: the old pictures instead of 3D characters]

const STEP := 0.05
const SIZE := 80
const RAID_PACE := 0.6 ## raids are shown slower than they are reckoned, so the eye can follow; the rules stay the same
const VIEW_YAW := 0.42 ## North nearly up, turned a little so buildings show two sides
const SPEEDS: Array[int] = [1, 2, 4]
const CLASS_TEXT := {
	"paladin": "Fights up front and heals with a touch. Opens the Reliquary.", "red_wizard": "Throws a Frozen Orb, then a Fireball. Opens the Elemental Nexus.",
	"astrologer": "Shields nearby heroes and copies the strongest fighter around. Opens the Prism Array, which links your towers.",
	"forest_ranger": "Bow from afar, sword up close, with Magic Missile and Web.", "fire_ranger": "Resists fire and calls a giant scorpion.", "arctic_ranger": "Can never be frozen. Once a raid, a dire wolf joins the fight.",
	"assassin": "A critical hit slays any weaker raider on the spot.", "pirate": "Fights with cutlass and pistol, and calls in airships.", "druid": "Slows raiders with a cyclone, turns into a bear up close and raises fallen heroes."}

var data := MasterData.new(false)
var campaign: Campaign
var view: TownView
var crowd: Crowd
var airships: Airships
var rig := CameraRig.new()
var hud := Hud.new()
var paused := false
var speed := 1
var boss_name := "The boss"

var _acc := 0.0
var _seed := 0
var _placing := "" ## building id, or "move"
var _facing := 0 ## quarter turns of the building being placed; the next one starts the same way
var _moving: Town.Building
var _spot := Vector2i(-1, -1)
var _routes := false
var _follow: Hero
var _press := Vector2.INF
var _dragged := false
var _pictures := {}
var _numbers := 0.0
var sfx := Sfx.new()
var music := Music.new()
var settings_path := "user://settings.json"
var brightness := 1.0: ## of the whole picture
	set(v):
		brightness = clampf(v, 0.7, 1.2)
		if view != null:
			view.set_brightness(brightness)
var _clash := 0.0
var _losses := {} ## name -> how many buildings fell in this raid
var save_path := "user://town.json"
var _saved_tick := -1
var shouting: Raider ## the boss whose line is shown
var _shout_time := 0.0
var farm_hill := Vector2.ZERO ## where the test town has its terraced farms
var testing := false ## the test town: nothing is saved

func _ready() -> void:
	rig.fov = 38.0
	rig.nearest = 9.0
	rig.farthest = 62.0
	add_child(rig)
	add_child(sfx)
	add_child(music)
	get_tree().node_added.connect(_hear_button)
	add_child(hud)
	hud.setup(self)
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	Bodies.flat = args.has("sprites")
	if not args.has("shot"):
		load_settings()
	if args.has("shot"):
		save_path = ""
		settings_path = ""
		_take_shot(args)
	elif _load():
		hud.banner("Welcome back", "Your town is as you left it.", 5.0)
	else:
		new_game()

var house_row := Vector2i(-1, -1) ## where the test town shows halls and residences
var garden_row := Vector2i(-1, -1) ## and the gardens in the trees
var arena_row := Vector2i(-1, -1) ## and the arenas
var market_row := Vector2i(-1, -1) ## and the markets
var wood_row := Vector2i(-1, -1) ## and the druids' wood
var cleric_row := Vector2i(-1, -1) ## and the clerics' houses
var mage_row := Vector2i(-1, -1) ## and the mages' cottages
var inn_row := Vector2i(-1, -1) ## and the guest house, tavern and inn
var dock_row := Vector2i(-1, -1) ## and the pirates' air docks
var granary_row := Vector2i(-1, -1) ## and the granaries
var barracks_row := Vector2i(-1, -1) ## and the barracks
var mill_row := Vector2i(-1, -1) ## and the magic mills
var school_row := Vector2i(-1, -1) ## and the mages' school, college and university
var scribe_row := Vector2i(-1, -1) ## and the scribes' three houses
var armory_row := Vector2i(-1, -1) ## and the three armories
var forester_row := Vector2i(-1, -1) ## and the three forester's camps
var thief_row := Vector2i(-1, -1) ## and the thieves' three houses
var guild_row := Vector2i(-1, -1) ## and the three thieves' guilds
var contract_row := Vector2i(-1, -1) ## and the assassins' three houses
var nexus_row := Vector2i(-1, -1) ## and the rift, the pylon and the nexus
var star_row := Vector2i(-1, -1) ## and the star station, the observatory and the prism array
var relic_row := Vector2i(-1, -1) ## and the memorial hall, the sacred grounds and the reliquary
var gamble_row := Vector2i(-1, -1) ## and the dice den, the gambling hall and the casino
var jewel_row := Vector2i(-1, -1) ## and the three jewellers
var forge_row := Vector2i(-1, -1) ## and the three forges
var mine_row := Vector2i(-1, -1) ## and the three mines
var keep_row := Vector2i(-1, -1) ## and the three keeps
var temple_row := Vector2i(-1, -1) ## and the shrine, church and temple

## A finished town to look at new buildings, and to see how fast the device draws them. The player's own town waits.
func test_town(baths := 0) -> void:
	save()
	testing = true
	_show(Campaign.new_game(data, 7, SIZE), 7)
	_sample_town("town")
	var c := campaign
	var rng := SimRng.new(9)
	var size := c.footprint("public_bath")
	for i in 6000:
		if c.town.living().filter(func(b: Town.Building) -> bool: return b.id == "public_bath").size() >= baths:
			break
		var t := Vector2i(rng.range_i(24, 54), rng.range_i(24, 54))
		if c.why_not("public_bath", t) == "":
			c.chop(Rect2i(t, size))
			c._place("public_bath", t).built = true
	for b in c.town.living():
		if b.id == "public_bath" and baths > 0:
			b.level = 7
			if rig.focus.x == SIZE * 0.5:
				rig.focus = Vector3(b.centre().x, view.ground(b.centre()), b.centre().y)
	if baths == 0:
		_show_row()
	_show_farms()
	c.town.changed()
	rig.zoom_to(12.0 if baths == 0 else 34.0, true)
	hud.show_numbers()
	hud.toast("Test town. Menu: back to your own town.", Look.SPUN)

## Finished buildings in rows on open land, with nothing in front of them.
func _show_row() -> void:
	campaign.cycle = 3 # the fog is as far back as it goes
	var first := _line_up(Vector2i(13, 7), [["public_bath", 0, 7], ["public_bath", 3, 4], ["tower", 6, 1], ["tower", 8, 4], ["tower", 10, 7]])
	house_row = _line_up(Vector2i(15, 5), [["public_bath", 0, 1], ["builders_hall", 3, 1], ["builders_hall", 5, 4], ["builders_hall", 7, 7], ["fighter_house", 9, 1], ["fighter_house", 11, 4], ["fighter_house", 13, 7]])
	cleric_row = _line_up(Vector2i(7, 5), [["cleric_house", 0, 1], ["cleric_house", 2, 4], ["cleric_house", 4, 7]])
	mage_row = _line_up(Vector2i(7, 5), [["mage_house", 0, 1], ["mage_house", 2, 4], ["mage_house", 4, 7]])
	inn_row = _line_up(Vector2i(9, 5), [["inn", 0, 1], ["inn", 3, 4], ["inn", 6, 7]])
	dock_row = _line_up(Vector2i(9, 5), [["air_docks", 0, 1], ["air_docks", 3, 4], ["air_docks", 6, 7]])
	granary_row = _line_up(Vector2i(9, 5), [["granary", 0, 1], ["granary", 3, 4], ["granary", 6, 7]])
	barracks_row = _line_up(Vector2i(9, 5), [["barracks", 0, 1], ["barracks", 3, 4], ["barracks", 6, 7]])
	mill_row = _line_up(Vector2i(9, 5), [["magic_mill", 0, 1], ["magic_mill", 3, 4], ["magic_mill", 6, 7]])
	school_row = _line_up(Vector2i(12, 6), [["university", 0, 1], ["university", 4, 4], ["university", 8, 7]])
	scribe_row = _line_up(Vector2i(7, 5), [["scribery", 0, 1], ["scribery", 2, 4], ["scribery", 4, 7]])
	keep_row = _line_up(Vector2i(12, 6), [["keep", 0, 1], ["keep", 4, 4], ["keep", 8, 7]])
	garden_row = _line_up(Vector2i(9, 5), [["secret_garden", 0, 1], ["secret_garden", 3, 4], ["secret_garden", 6, 7]])
	arena_row = _line_up(Vector2i(15, 8), [["arena", 0, 1], ["arena", 5, 4], ["arena", 10, 7]])
	market_row = _line_up(Vector2i(9, 5), [["marketplace", 0, 1], ["marketplace", 3, 4], ["marketplace", 6, 7]])
	wood_row = _line_up(Vector2i(9, 5), [["enchanted_woods", 0, 1], ["enchanted_woods", 3, 4], ["enchanted_woods", 6, 7]])
	temple_row = _line_up(Vector2i(9, 5), [["temple", 0, 1], ["temple", 3, 4], ["temple", 6, 7]])
	armory_row = _line_up(Vector2i(9, 5), [["armory", 0, 1], ["armory", 3, 4], ["armory", 6, 7]])
	forge_row = _line_up(Vector2i(9, 5), [["forge", 0, 1], ["forge", 3, 4], ["forge", 6, 7]])
	mine_row = _line_up(Vector2i(7, 6), [["mine", 0, 1], ["mine", 2, 4], ["mine", 4, 7]])
	forester_row = _line_up(Vector2i(7, 6), [["foresters_camp", 0, 1], ["foresters_camp", 2, 4], ["foresters_camp", 4, 7]])
	jewel_row = _line_up(Vector2i(6, 5), [["jeweler", 0, 1], ["jeweler", 2, 4], ["jeweler", 4, 7]])
	guild_row = _line_up(Vector2i(9, 5), [["thieves_guild", 0, 1], ["thieves_guild", 3, 4], ["thieves_guild", 6, 7]])
	thief_row = _line_up(Vector2i(6, 5), [["thief_house", 0, 1], ["thief_house", 2, 4], ["thief_house", 4, 7]])
	gamble_row = _line_up(Vector2i(9, 5), [["gambling_hall", 0, 1], ["gambling_hall", 3, 4], ["gambling_hall", 6, 7]])
	relic_row = _line_up(Vector2i(9, 5), [["reliquary", 0, 1], ["reliquary", 3, 4], ["reliquary", 6, 7]])
	star_row = _line_up(Vector2i(9, 5), [["prism_array", 0, 1], ["prism_array", 3, 4], ["prism_array", 6, 7]])
	nexus_row = _line_up(Vector2i(9, 5), [["elemental_nexus", 0, 1], ["elemental_nexus", 3, 4], ["elemental_nexus", 6, 7]])
	contract_row = _line_up(Vector2i(8, 5), [["continental", 0, 1], ["continental", 3, 4], ["continental", 6, 7]])
	if first.x >= 0:
		rig.focus = Vector3(first.x + 5.0, 0.0, first.y + 3.2)
		rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z))

## Puts buildings ([id, place in the row, level]) on the open land nearest to the middle. Returns its corner, or x = -1 without room.
func _line_up(size: Vector2i, what: Array) -> Vector2i:
	var c := campaign
	var k := c.known_tiles()
	var best := Vector2i(-1, -1)
	var near := INF
	for y in range(SIZE / 2 - k, SIZE / 2 + k - size.y):
		for x in range(SIZE / 2 - k, SIZE / 2 + k - size.x):
			var far := (Vector2(x, y) + Vector2(size) * 0.5).distance_to(Vector2.ONE * SIZE * 0.5)
			if far < near and c.town.can_place(Rect2i(Vector2i(x, y), size)):
				near = far
				best = Vector2i(x, y)
	if best.x < 0:
		return best
	c.chop(Rect2i(best, size))
	for w: Array in what:
		var b := c._place(w[0], best + Vector2i(w[1], 2))
		b.built = true
		b.level = w[2]
	return best

## Farms of every tier where the test town's hills fall most evenly, so that their terraces show.
func _show_farms() -> void:
	campaign.cycle = 3 # the fog is as far back as it goes
	var spots := []
	var k := campaign.known_tiles()
	for y in range(SIZE / 2 - k, SIZE / 2 + k - 1):
		for x in range(SIZE / 2 - k, SIZE / 2 + k - 1):
			var h: Color = BuildingArt.lay(Vector2(x + 1, y + 1), view.ground)[1]
			spots.append([h.r - h.a, Vector2i(x, y)])
	spots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var done := 0
	var first := Vector2i.ZERO
	farm_hill = Vector2.ZERO
	for s: Array in spots:
		var t: Vector2i = s[1]
		if done >= 6 or (done > 0 and Vector2(t).distance_to(first) > 7.0) or campaign.why_not("farm", t) != "" or not campaign.town.can_place(Rect2i(t, Vector2i(2, 2)).grow(1)):
			continue
		if done == 0:
			first = t
		campaign.chop(Rect2i(t, Vector2i(2, 2)))
		var b := campaign._place("farm", t)
		b.built = true
		b.level = 1 + 3 * (done % 3)
		done += 1
		farm_hill += Vector2(t) + Vector2.ONE
	farm_hill /= maxf(1.0, done)

func leave_test_town() -> void:
	testing = false
	if not _load():
		new_game()

func new_game() -> void:
	testing = false
	_begin(randi() & 0x7FFFFFFF)
	hud.banner("Welcome to the Ventura", "Raiders are on their way to your Monolith. Build a Plot for food, hire a hero at the Tavern and send a party on a quest. Tap anything on the map to see what it does.", 20.0)

func _begin(seed_value: int) -> void:
	_show(Campaign.new_game(data, seed_value, SIZE), seed_value)

func _show(c: Campaign, seed_value: int) -> void:
	_seed = seed_value
	for n: Node in [view, crowd, airships]:
		if n != null:
			n.queue_free()
	campaign = c
	view = TownView.new()
	add_child(view)
	view.show_campaign(campaign, seed_value)
	view.set_brightness(brightness)
	crowd = Crowd.new()
	add_child(crowd)
	crowd.setup(campaign, view)
	airships = Airships.new()
	add_child(airships)
	airships.setup(campaign, view)
	rig.limit = SIZE
	rig.ground = view.ground
	rig.focus = Vector3(SIZE * 0.5, 0, SIZE * 0.5 + 1.0)
	rig.yaw = VIEW_YAW
	rig.tilt = 0.0
	rig.zoom_to(24.0, true)
	paused = false
	_acc = 0.0
	_follow = null
	_routes = false
	_saved_tick = c.ticks
	hud.close()
	hud.show_numbers()
	hud.update_badges()

# ---------- saving ----------

## Between raids, once a tick and after every order.
func save() -> void:
	if save_path == "" or testing or campaign.in_raid():
		return
	if campaign.over:
		DirAccess.remove_absolute(save_path)
		return
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"seed": _seed, "town": SaveGame.pack(campaign)}, "", false, true))

func _load() -> bool:
	if save_path == "" or not FileAccess.file_exists(save_path):
		return false
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not d is Dictionary or not d.has("town"):
		return false
	var c := SaveGame.unpack(data, d.town)
	if c == null or c.over or c.town.n != SIZE:
		return false
	_show(c, int(d.seed))
	if c.won: # it was closed before the choice was made
		_cycle_won()
	elif c.rank >= 5 and c.subclass == "":
		_ask_path()
	return true

# ---------- time ----------

func _process(delta: float) -> void:
	if not paused and not hud.busy() and not campaign.over:
		_acc = minf(_acc + delta * speed * (RAID_PACE if campaign.in_raid() else 1.0), 0.4) # never spiral after a hitch
		while _acc >= STEP:
			_acc -= STEP
			campaign.frame(STEP)
			_field_events()
			if campaign.events.size() > 0:
				_town_events()
		if campaign.ticks != _saved_tick and not campaign.in_raid():
			_saved_tick = campaign.ticks
			save()
	music.want("" if campaign.over else "raid" if campaign.in_raid() else "peace")
	if campaign.in_raid() and not paused and not hud.busy():
		_swords(delta)
	view.refresh()
	hud._compass.show_state(rig.yaw, campaign.lanes, campaign.next_lane if campaign.in_raid() or campaign.scouted else "")
	crowd.yaw = rig.yaw
	crowd.draw(delta if not paused and not hud.busy() else 0.0)
	_speak(delta if not paused and not hud.busy() else 0.0)
	airships.fly(delta * speed if not paused and not hud.busy() else 0.0)
	if _follow != null:
		if _follow in campaign.heroes and _follow.status != Hero.Status.QUESTING:
			var p := crowd.where(_follow)
			rig.go_to(Vector3(p.x, view.ground(p), p.y))
		else:
			_follow = null
	_pass_time(delta if not paused and not hud.busy() else 0.0)
	hud.show_alarm(campaign.field.boss_in() if campaign.in_raid() else 0.0)
	_numbers -= delta
	if _numbers <= 0.0:
		_numbers = 0.25
		hud.show_numbers()

## Shows a new choice of season, hour or weather at once.
func look_at_sky() -> void:
	_pass_time(0.0)
	view.weather.settle()
	hud.rebuild()

## Season, time of day and weather follow the campaign's clock.
func _pass_time(delta: float) -> void:
	view.weather.run(campaign.ticks + campaign.clock / float(data.tuning("TICK_SECONDS")), float(data.tuning("SEASON_TICKS")), delta * speed)
	view.set_clock(view.weather.clock)

func _exit_tree() -> void:
	get_tree().node_added.disconnect(_hear_button)

func _hear_button(n: Node) -> void:
	if n is Button and not n.has_meta("heard"): # a button may leave the tree and come back
		n.set_meta("heard", true)
		(n as Button).pressed.connect(sfx.play.bind("click"))

## How well a spot on the map can be heard: near the middle of the view and close to it is loudest.
func hears(at: Vector3) -> float:
	var away := Vector2(at.x - rig.focus.x, at.z - rig.focus.z).length()
	return clampf(1.0 - away / (rig.distance * 1.1), 0.0, 1.0) * clampf(22.0 / rig.distance, 0.35, 1.0)

## Blades meet wherever a hero stands next to a raider.
func _swords(delta: float) -> void:
	_clash -= delta
	if _clash > 0.0:
		return
	_clash = randf_range(0.18, 0.40)
	for i in 6:
		var h: Hero = campaign.heroes.pick_random()
		if h.status == Hero.Status.ACTIVE and campaign.field.raiders.any(func(r: Raider) -> bool: return r.hp > 0.0 and absf(r.x - h.x) + absf(r.y - h.y) < 48.0):
			sfx.play("hit", hears(view.to_world(h.x, h.y)))
			return

func load_settings() -> void:
	if settings_path == "" or not FileAccess.file_exists(settings_path):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(settings_path))
	if d is Dictionary:
		music.volume = float(d.get("music", music.volume))
		sfx.volume = float(d.get("sounds", sfx.volume))
		brightness = float(d.get("brightness", brightness))
		Weather.on = bool(d.get("weather", Weather.on))

func save_settings() -> void:
	if settings_path == "":
		return
	var f := FileAccess.open(settings_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"music": music.volume, "sounds": sfx.volume, "brightness": brightness, "weather": Weather.on}))

func toggle_pause() -> void:
	paused = not paused
	hud.show_numbers()

func next_speed() -> void:
	speed = SPEEDS[(SPEEDS.find(speed) + 1) % SPEEDS.size()]
	hud.show_numbers()

## Another scene that measures how fast this device draws a big fight; its "game" button comes back here.
func speed_test() -> void:
	if not testing and not campaign.in_raid():
		save()
	get_tree().change_scene_to_file("res://game/spike.tscn")

# ---------- orders ----------

func order(what: String, with: Variant = null) -> void:
	match what:
		"hire":
			if campaign.hire(with):
				hud.toast("%s joins you." % with.name, Look.GOOD)
		"upgrade":
			campaign.upgrade(with)
		"turn":
			campaign.turn(with, with.turn + 1)
		"demolish":
			campaign.demolish(with)
			hud.close()
		"assign":
			campaign.assign(with[0], with[1])
		"sanctuary":
			campaign.sanctuary()
		"potion":
			if campaign.use_potion():
				hud.toast("Every hero in the fight is healed.", Look.GOOD)
		"send":
			if campaign.quests.send(with[0], with[1], with[2]):
				hud.toast("The party has left: %s." % with[0].name)
				hud.open("quests")
		"chop":
			campaign.chop(Rect2i(with, Vector2i.ONE))
			hud.close()
			hud.toast("The tree is down.")
		"send_all":
			var sent := 0
			for q: Dictionary in campaign.quests.board.duplicate():
				var party := campaign.quests.best_party(q)
				if campaign.food >= int(q.food_cost) and campaign.quests.report(q, party).chance >= 60 and campaign.quests.send(q, party):
					sent += 1
			hud.toast("%d %s sent out." % [sent, "party" if sent == 1 else "parties"] if sent > 0 else "No free party is strong enough for these quests.")
	after_order()

func after_order() -> void:
	_town_events()
	_field_events()
	view.refresh()
	hud.show_numbers()
	hud.rebuild()
	hud.update_badges()
	if _routes:
		view.show_routes(true)
	save()

# ---------- what happened ----------

func _town_events() -> void:
	if hud.spinning():
		return # kept until the wheel stands still
	var list := campaign.events.duplicate()
	campaign.events.clear()
	var redraw := false
	for e in list:
		redraw = true
		match e.what:
			"built":
				hud.toast("%s is ready." % hud.pages.name_of(e.building), Look.GOOD)
				sfx.play("ready")
			"upgraded":
				hud.toast("Now %s." % Look.a(hud.pages.name_of(e.building)), Look.GOOD)
				sfx.play("ready")
			"collapsed":
				_lost(e.building, "The shock waves at the Monolith brought it down.")
			"famine":
				hud.toast("Famine! Build farms, or your units will starve and your heroes fall asleep.", Look.BAD)
			"famished":
				hud.toast("%s is too hungry to go on and sleeps until there is food." % e.hero.name, Look.BAD)
			"job":
				hud.toast("%s has learned the work of %s." % [e.hero.name, Look.a(e.hero.job)], Look.GOOD)
			"rock":
				hud.toast("A new Rock Node: you can build one more Mine.", Look.SPUN)
			"blessed":
				hud.toast("Satos Blessings: your heroes are stronger for one minute!", Look.SPUN)
			"raid":
				hud.toast("Raid from the %s!" % e.lane, Look.BAD)
				_losses.clear()
				view.ruins.clear()
				sfx.play("alarm")
				view.mark_danger(e.lane)
				boss_name = "The boss"
			"raid_won":
				hud.toast("Raid beaten: +%s gold.%s" % [Look.num(e.gold), _loot(e.loot)], Look.GOOD)
				_count_losses()
				sfx.play("chime")
				view.mark_danger("")
			"sanctuary":
				sfx.play("shield")
				hud.toast("Sanctuary: the raid is over and the timer for the next one has started.", Look.SPUN)
				view.mark_danger("")
			"quest":
				if e.won and Quests.is_stronghold(e.quest):
					hud.banner("%s has fallen" % e.quest.name, "Your heroes razed the stronghold and bring home %s.%s" % [hud.pages.reward(e.quest), _loot(e.loot)])
					sfx.play("chime")
				elif e.won:
					hud.toast("Quest done: %s. +%s gold.%s" % [e.quest.name, Look.num(e.quest.reward_gold), _loot(e.loot)], Look.GOOD)
					sfx.play("coin")
				else:
					hud.toast("Quest failed: %s. The party is back, wounded." % e.quest.name, Look.BAD)
			"weatherman":
				hud.banner("The Weatherman steps in", "As your tower falls, a storm sweeps the raiders away and mends your town to half its strength. This happens only once.")
				view.mark_danger("")
			"rank":
				var text := "Your town has made you %s.\n\n+%s gold and +%s food." % [e.rank.name, Look.num(e.rank.reward_gold), Look.num(e.rank.reward_food)]
				if e.hero != null:
					text += "\n%s, %s, joins you for free." % [e.hero.name, Look.a(Pages.class_label(e.hero))]
				if int(e.rank.order) == 3:
					text += "\n\nFrom now on, raids end with a boss."
				hud.banner("You are now %s" % e.rank.name, text)
				sfx.play("chime")
				if e.pick_subclass:
					_ask_path()
			"cycle_won":
				_cycle_won()
			"game_over":
				sfx.play("lost")
				hud.ask("The Monolith has fallen", "You survived %d raids and reached the rank of %s." % [campaign.raids_survived, campaign.title()], [["Start a new game", func() -> void: new_game()]])
	if redraw:
		hud.rebuild()
		hud.update_badges()

## A building is gone: never without a word, its name, the reason and rubble where it stood.
func _lost(b: Town.Building, why: String) -> void:
	var name_ := hud.pages.name_of(b)
	_losses[name_] = _losses.get(name_, 0) + 1
	view.ruins.append(b.rect)
	hud.banner("%s destroyed" % name_, why)
	sfx.play("breach", 1.0)

func _count_losses() -> void:
	if _losses.is_empty():
		return
	var list: Array[String] = []
	for name_: String in _losses:
		list.append("%d x %s" % [_losses[name_], name_])
	hud.banner("Lost in this raid", ", ".join(list) + ". Rubble marks the places.", 20.0)
	_losses.clear()

func _ask_path() -> void:
	_ask_class("Choose your path", "This choice stays for the whole game. A free hero of this class joins you.", ["paladin", "red_wizard", "astrologer"], func(id: String) -> void: campaign.choose_subclass(id))

func _ask_class(head: String, text: String, ids: Array[String], act: Callable) -> void:
	var choices: Array[Array] = []
	for id in ids:
		choices.append([data.row("Classes", id).name, func() -> void:
			act.call(id)
			after_order(), id, CLASS_TEXT[id]])
	hud.ask(head, text, choices)

func _cycle_won() -> void:
	var next := campaign.cycle + 1
	var go := func() -> void:
		if next == 2 or next == 3:
			var ids: Array[String] = ["forest_ranger", "fire_ranger", "arctic_ranger"]
			if next == 3:
				ids = ["assassin", "pirate", "druid"]
			_ask_class("Choose who joins you", "A Gifted hero of this class comes at once, and more will visit the Tavern.", ids, func(id: String) -> void: campaign.continue_cycle(id))
		else:
			campaign.continue_cycle()
			after_order()
	hud.ask("Victory! Cycle %d is won" % campaign.cycle, "Everything stays: heroes, buildings, gear and gold.%s The raids grow stronger, and so do you." % (" The fog moves back and shows new land." if next <= 3 else ""), [["Continue playing", go], ["Start a new game", func() -> void: new_game()]])

func _loot(loot: Array) -> String:
	var out := ""
	for l: Variant in loot:
		if l is String:
			out += " And a potion."
		elif l is Array and l.size() == 2:
			out += _item(l[0], l[1])
	if loot.size() == 2 and loot[0] is Item: # a contract's own item
		out = _item(loot[0], loot[1])
	return out

func _item(it: Item, who: Hero) -> String:
	var row := data.row("Equipment", it.unique if it.unique != "" else it.family)
	return " %s goes to %s." % [row.name, who.name] if who != null else " %s was sold." % row.name

func _field_events() -> void:
	var words := 0
	for e: Dictionary in campaign.field.events:
		var at := view.to_world(e.x, e.y)
		if HEARD.has(e.what):
			sfx.play(HEARD[e.what], hears(at))
		match e.what:
			"arrow":
				crowd.shoot(at + Vector3(0, 0.9, 0), view.to_world(e.to_x, e.to_y) + Vector3(0, 0.6, 0), Color(1.0, 0.92, 0.7))
			"bolt":
				crowd.shoot(at + Vector3(0, 1.2, 0), view.to_world(e.to_x, e.to_y) + Vector3(0, 0.6, 0), Color(0.62, 0.80, 1.0), 1.6)
			"tower":
				crowd.shoot(at + Vector3(0, 1.6 + 0.4 * e.tier, 0), view.to_world(e.to_x, e.to_y) + Vector3(0, 0.6, 0), Color(1.0, 0.86, 0.5) if e.tier == 1 else Color(0.55, 0.88, 1.0), 1.8)
			"bomb" when e.has("by") and airships.bomb(at):
				pass # it falls from the ship
			"bomb", "boulder":
				crowd.shoot(at + Vector3(0, 7, 0), at, Color(1.0, 0.6, 0.3), 3.0)
			"boss_arrives":
				boss_name = e.name
				hud.toast("%s has come!" % e.name, Look.BAD)
				sfx.play("roar")
			"boss_cast":
				crowd.call_out(e.boss)
				_shout(e.boss)
			"razed":
				_lost(e.building, "There was no open road, so the raiders broke through it.")
				sfx.play("breach")
			"hero_down":
				hud.toast("%s has fallen." % e.hero.name, Look.BAD)
			"killed":
				crowd.say("×", at, Color(1, 1, 1, 0.8), 20)
			_:
				if WORDS.has(e.what) and words < 6:
					words += 1
					crowd.say(WORDS[e.what][0], at, WORDS[e.what][1])
	campaign.field.events.clear()

## A boss says its line from the sheet whenever it uses its power (#159).
func _shout(boss: Raider) -> void:
	shouting = boss
	_shout_time = float(data.tuning("BOSS_SHOUT_SEC"))
	hud.speech(str(data.row("Bosses", boss.boss_id).get("shout", "")))

func _speak(delta: float) -> void:
	if shouting == null:
		return
	_shout_time -= delta
	if _shout_time <= 0.0 or shouting.hp <= 0.0 or not campaign.in_raid():
		shouting = null
		hud.speech("")
		return
	hud.speech_at(get_viewport().get_camera_3d(), crowd.above(shouting))

const HEARD := {"arrow": "arrow", "bolt": "bolt", "tower": "tower", "bomb": "boom", "boulder": "boom", "bombardment": "boom", "shockwave": "boom", "lava": "boom", "killed": "kill", "heal": "heal", "revived": "heal", "cure": "heal",
	"level_up": "level", "hero_down": "fall", "boss_cast": "cast", "summon": "cast", "cyclone": "cast", "djinn": "cast", "avatar": "shield", "rebirth": "shield", "deathward": "shield", "divine_blessings": "shield", "crit": "hit", "backstab": "hit"}
const WORDS := {"level_up": ["Level up!", Color("ffe08a")], "heal": ["Healed", Color("9fe08a")], "revived": ["Back up!", Color("9fe08a")], "crit": ["Critical!", Color("ffcf5a")], "dodged": ["Dodged", Color("cfe6ff")],
	"immune": ["Immune", Color("cfe6ff")], "stunned": ["Stunned", Color("ffb08a")], "paralyzed": ["Paralysed", Color("ffb08a")], "frozen": ["Frozen", Color("a8e4ff")], "charm": ["Charmed", Color("ffa8e0")], "taunt": ["Taunt!", Color("ffcf5a")],
	"backstab": ["Backstab!", Color("ffcf5a")], "assassinated": ["Assassinated!", Color("ff9a8a")], "breach": ["Breaking through!", Color("ff8f78")], "cure": ["Cured", Color("9fe08a")],
	"avatar": ["Aveshan Defender!", Color("ffe08a")], "rebirth": ["Reborn!", Color("ffe08a")], "deathward": ["Saved from death", Color("9fe08a")], "slain": ["Slain", Color("ff8f78")], "bear_form": ["Bear form!", Color("c8a070")]}

# ---------- looking around ----------

func show_hero(h: Hero, listed := false) -> void:
	crowd.picked = h
	hud.open("hero", h, "heroes" if listed else "")
	if h.status != Hero.Status.QUESTING:
		var p := crowd.where(h)
		rig.go_to(Vector3(p.x, 0, p.y))

## From a list: its page opens, the map shows it, and Back leads to the list again.
func show_building(b: Town.Building) -> void:
	hud.open("building", b, hud.page)
	var p := Vector2(b.rect.position) + Vector2(b.rect.size) * 0.5
	rig.go_to(Vector3(p.x, 0, p.y))

func follow(h: Hero) -> void:
	_follow = h
	hud.close()
	crowd.picked = h
	rig.zoom_to(12.0)

func toggle_routes() -> void:
	_routes = not _routes
	view.show_routes(_routes)
	if _routes:
		hud.toast("Dots show the way raiders will walk. Red: they are shut out and will break through.")

func _ground_at(screen: Vector2) -> Vector2:
	var from := rig.project_ray_origin(screen)
	var dir := rig.project_ray_normal(screen)
	var t := -from.y / dir.y
	for i in 3: # a few steps toward the real height of the land
		var p := from + dir * t
		t = (view.ground(Vector2(p.x, p.z)) - from.y) / dir.y
	return Vector2(from.x + dir.x * t, from.z + dir.z * t)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: # a finger arrives here too, as a pretend mouse
		if e.pressed:
			_press = e.position
			_dragged = false
		elif _press != Vector2.INF:
			_press = Vector2.INF
			if not _dragged and not rig.gesture:
				_tap(e.position, e.device == InputEvent.DEVICE_ID_EMULATION)
	elif e is InputEventMouseMotion:
		if _press != Vector2.INF and e.position.distance_to(_press) > 10.0:
			_dragged = true
			_follow = null
		elif _placing != "" and e.device != InputEvent.DEVICE_ID_EMULATION and _press == Vector2.INF:
			_aim(e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE:
				toggle_pause()
			KEY_1, KEY_2, KEY_3:
				speed = SPEEDS[e.keycode - KEY_1]
				hud.show_numbers()
			KEY_R:
				toggle_routes()
			KEY_F:
				turn_building()
			KEY_ESCAPE:
				if _placing != "":
					stop_placing()
				elif hud.page != "":
					hud.close()
				else:
					hud.open("menu")
			KEY_B, KEY_T, KEY_H, KEY_J:
				hud.open({KEY_B: "build", KEY_T: "tavern", KEY_H: "heroes", KEY_J: "quests"}[e.keycode])

## The building seen at a point of the screen, else the one whose plot is there, else one just beside a finger's tip.
func building_under(at: Vector2) -> Town.Building:
	var b := view.building_on_ray(rig.project_ray_origin(at), rig.project_ray_normal(at))
	if b == null:
		b = campaign.town.building_at(Vector2i(_ground_at(at).floor()))
	for reach: float in [7.0, 14.0]:
		for i in 8:
			if b == null:
				var by := at + Vector2.from_angle(TAU * i / 8.0) * reach
				b = view.building_on_ray(rig.project_ray_origin(by), rig.project_ray_normal(by))
	return b

func _tap(at: Vector2, finger: bool) -> void:
	if _placing != "":
		var before := _spot
		_aim(at)
		if not finger or before == _spot: # a second tap on the same spot builds
			confirm_place()
		return
	var p := _ground_at(at)
	var h := crowd.hero_near(p + Vector2(0.25, 0.25)) # people are taller than the ground they stand on
	if h != null:
		show_hero(h)
		return
	var tile := Vector2i(p.floor())
	var b := building_under(at)
	if b != null:
		hud.open("building", b)
		return
	for i in 4:
		var camps := campaign.quests.strongholds()
		if view.camp_at(i).distance_to(p) < 3.0 and int(camps[i].min_rank) <= campaign.rank and not camps[i].id in campaign.razed:
			hud.open("quest", camps[i])
			return
	for around: Vector2 in [Vector2.ZERO, Vector2(0.5, 0.6), Vector2(-0.3, 0.6)]: # a tree is taller than its tile
		var t := Vector2i((p + around).floor())
		if campaign.trees_on(Rect2i(t, Vector2i.ONE)) > 0:
			hud.open("wild", t)
			return
	if tile in campaign.rocks:
		hud.toast("A Rock Node. Build a Mine here for gold.")
	elif not campaign.known(Rect2i(tile, Vector2i.ONE)):
		hud.toast("Unknown land. The fog moves back when you win a cycle.")
	else:
		hud.close()

# ---------- building ----------

func start_build(id: String) -> void:
	hud.close()
	_placing = id
	_first_spot(id)

func start_move(b: Town.Building) -> void:
	hud.close()
	_placing = "move"
	_moving = b
	_facing = b.turn
	_spot = b.rect.position
	_show_spot()

## Starts with a place that fits, near what the player is looking at.
func _first_spot(id: String) -> void:
	var want := Vector2(rig.focus.x, rig.focus.z)
	var best := INF
	_spot = Vector2i(want.floor())
	for y in SIZE:
		for x in SIZE:
			var gap := (Vector2(x, y) + Vector2(campaign.footprint(id)) * 0.5).distance_to(want)
			if gap < best and campaign.why_not(id, Vector2i(x, y)) == "":
				best = gap
				_spot = Vector2i(x, y)
	_show_spot()

func _size() -> Vector2i:
	return _moving.rect.size if _placing == "move" else campaign.footprint(_placing)

func _aim(screen: Vector2) -> void:
	var p := _ground_at(screen) - Vector2(_size()) * 0.5 # the finger holds the middle of the building
	var spot := Vector2i(p.round())
	if _placing != "move" and data.row("Buildings", _placing).placement == "rock_node":
		for r in campaign.rocks:
			if Vector2(r).distance_to(p) < 2.5:
				spot = r
	if spot != _spot:
		_spot = spot
		_show_spot()

func _why() -> String:
	if _placing != "move":
		return campaign.why_not(_placing, _spot)
	if _spot == _moving.rect.position:
		return "same" if _facing == _moving.turn else ""
	# as if the building were not there
	var area := Rect2i(_spot, _size())
	campaign.town._mark(_moving, -1)
	var why := campaign.why_not(_moving.id, _spot)
	campaign.town._mark(_moving, _moving.idx)
	return why if area.size == campaign.footprint(_moving.id) else "outside"

const WHY := {"": "", "same": "Tap its new place, or turn it", "outside": "Outside the map", "fog": "Unknown land", "monolith": "Too close to the Monolith", "needs_rock": "A Mine needs a Rock Node", "rock": "Only a Mine can stand here", "occupied": "Something stands here", "tree": "A Wild Tree grows here"}

func _show_spot() -> void:
	var why := _why()
	var id := _moving.id if _placing == "move" else _placing
	view.show_ghost(id, _spot, _size(), why == "", _facing, _moving.tier() if _placing == "move" and _moving.built else 1)
	var name_: String = data.row("Buildings", id).name_l1
	var fells := campaign.trees_on(Rect2i(_spot, _size()))
	hud.show_placing("%s. %s" % [name_, WHY[why] if why != "" else "Tap the map to choose a place." if fells == 0 else "%d %s will be cut down." % [fells, "tree" if fells == 1 else "trees"]], "Move here" if _placing == "move" else "Build here", why == "")

## A quarter turn for the building being placed, else for the one whose page is open.
func turn_building() -> void:
	if _placing != "":
		_facing = posmod(_facing + 1, 4)
		_show_spot()
	elif hud.page == "building":
		order("turn", hud.about)

func confirm_place() -> void:
	if _placing == "" or _why() != "":
		return
	if _placing == "move":
		if _spot != _moving.rect.position:
			campaign.move(_moving, _spot)
		campaign.turn(_moving, _facing)
		stop_placing()
	else:
		var id := _placing
		var made := campaign.build(id, _spot)
		if made == null:
			return
		campaign.turn(made, _facing)
		sfx.play("build")
		if campaign.gold >= campaign.cost(id) and Input.is_key_pressed(KEY_SHIFT):
			_first_spot(id)
		else:
			stop_placing()
	after_order()

func stop_placing() -> void:
	_placing = ""
	_moving = null
	if view != null:
		view.hide_ghost()
	hud.hide_placing()

# ---------- little pictures of the buildings for the list ----------

func model_picture(id: String, tier := 1) -> Texture2D:
	var key := "%s %d" % [id, tier]
	if _pictures.has(key):
		return _pictures[key]
	var size := campaign.footprint(id)
	var port := SubViewport.new()
	port.size = Vector2i(112, 112)
	port.transparent_bg = true
	port.own_world_3d = true
	port.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(port)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = BuildingModels.mesh(id, tier, size)
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D())
	mm.set_instance_color(0, Color.WHITE)
	mm.set_instance_custom_data(0, Color(0, 0, 0, 0) if BuildingArt.is_terraced(mm.mesh) or BuildingArt.stands_free(mm.mesh) else BuildingModels.roof(id, data.row("Buildings", id).category))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = null if BuildingArt.is_art(mm.mesh) else view._mat
	port.add_child(node)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, 20, 0)
	light.light_energy = 2.0
	port.add_child(light)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.78, 0.88)
	env.environment.ambient_light_energy = 1.1
	port.add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(1.7, size.x * 1.45)
	port.add_child(cam)
	var mid := Vector3(0, 0.28 + 0.12 * size.x, 0)
	cam.look_at_from_position(mid + Vector3(5, 5, 5), mid)
	_pictures[key] = port.get_texture()
	return _pictures[key]

# ---------- screenshots ----------

func _take_shot(args: Dictionary) -> void:
	_begin(7)
	var scene: String = args.get("scene", "start")
	if scene != "start":
		_sample_town(scene, int(args.get("beaten", "3")), args.get("kind", ""))
	if scene == "airraid":
		paused = true # keep that moment
		var ship_at: Vector3 = airships.ship.node.position
		rig.focus = ship_at.lerp(airships.bombs[-1].to, 0.6) if not airships.bombs.is_empty() else ship_at
	if args.has("models"):
		test_town()
		if args.models == "trees":
			var wild := campaign.field.trees[0]
			rig.focus = Vector3((wild.x + campaign.field.half) / Raid.TILE, 0.4, (wild.y + campaign.field.half) / Raid.TILE)
		if args.models == "houses":
			rig.focus = Vector3(house_row.x + 7.0, 0.0, house_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z))
		if args.models == "gardens":
			rig.focus = Vector3(garden_row.x + 4.0, 0.0, garden_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		if args.models == "arenas":
			rig.focus = Vector3(arena_row.x + 7.0, 0.0, arena_row.y + 4.5)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z))
		if args.models == "markets":
			rig.focus = Vector3(market_row.x + 4.0, 0.0, market_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z))
		if args.models == "woods":
			rig.focus = Vector3(wood_row.x + 4.0, 0.0, wood_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.4
		if args.models == "temples":
			rig.focus = Vector3(temple_row.x + 4.0, 0.0, temple_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		if args.models == "clerics":
			rig.focus = Vector3(cleric_row.x + 2.5, 0.0, cleric_row.y + 2.5)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.4
		if args.models == "mages":
			rig.focus = Vector3(mage_row.x + 2.5, 0.0, mage_row.y + 2.5)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.4
		if args.models == "inns":
			rig.focus = Vector3(inn_row.x + 4.0, 0.0, inn_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		if args.models == "barracks":
			rig.focus = Vector3(barracks_row.x + 4.0, 0.0, barracks_row.y + 3.0)
		if args.models == "mills":
			rig.focus = Vector3(mill_row.x + 4.0, 0.0, mill_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		if args.models == "schools":
			rig.focus = Vector3(school_row.x + 5.5, 0.0, school_row.y + 3.6)
		if args.models == "armories":
			rig.focus = Vector3(armory_row.x + 4.0, 0.0, armory_row.y + 3.6)
		if args.models == "forges":
			rig.focus = Vector3(forge_row.x + 4.0, 0.0, forge_row.y + 3.6)
		if args.models == "mines":
			rig.focus = Vector3(mine_row.x + 2.5, 0.0, mine_row.y + 2.6)
		if args.models == "foresters":
			rig.focus = Vector3(forester_row.x + 2.5, 0.0, forester_row.y + 2.2)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		if args.models == "jewelers":
			rig.focus = Vector3(jewel_row.x + 2.5, 0.0, jewel_row.y + 2.2)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		if args.models == "thieves":
			rig.focus = Vector3(thief_row.x + 2.5, 0.0, thief_row.y + 2.2)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		if args.models == "guilds":
			rig.focus = Vector3(guild_row.x + 4.0, 0.0, guild_row.y + 3.6)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.8
		if args.models == "casinos":
			rig.focus = Vector3(gamble_row.x + 4.0, 0.0, gamble_row.y + 3.6)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.8
		if args.models == "contracts":
			rig.focus = Vector3(contract_row.x + 4.0, 0.0, contract_row.y + 3.6)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 1.0
		if args.models == "nexuses":
			rig.focus = Vector3(nexus_row.x + 4.0, 0.0, nexus_row.y + 3.6)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 1.0
		if args.models == "observatories":
			rig.focus = Vector3(star_row.x + 4.0, 0.0, star_row.y + 3.6)
		if args.models == "reliquaries":
			rig.focus = Vector3(relic_row.x + 4.0, 0.0, relic_row.y + 3.6)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.8
		if args.models == "keeps":
			rig.focus = Vector3(keep_row.x + 5.5, 0.0, keep_row.y + 3.0)
		if args.models == "scribes":
			rig.focus = Vector3(scribe_row.x + 2.5, 0.0, scribe_row.y + 2.6)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.9
		if args.models == "granaries":
			rig.focus = Vector3(granary_row.x + 4.0, 0.0, granary_row.y + 3.0)
		if args.models == "docks":
			rig.focus = Vector3(dock_row.x + 4.0, 0.0, dock_row.y + 3.0)
			rig.focus.y = view.ground(Vector2(rig.focus.x, rig.focus.z)) + 0.6
		airships.fly(0.0)
		if args.models == "airship" and not airships.ship.is_empty():
			var ship: Node3D = airships.ship.node
			rig.focus = ship.position + Vector3(0, 0.3, 0)
		if args.models == "farms":
			rig.focus = Vector3(farm_hill.x, view.ground(farm_hill), farm_hill.y)
			rig.yaw = BuildingArt.lay(farm_hill, view.ground)[0] + 0.5 # from the foot of the hill
	if args.has("face"): # every building turned by so many quarters
		for b in campaign.town.living():
			campaign.turn(b, int(args.face))
		view.refresh()
	if args.has("dry"):
		Paint.turn(false)
		view.set_clock(view.clock)
	if args.has("river"): # looks over the town's edge at the river and the mountains
		var out: Vector2 = view.land.side
		var p := view.land.river_point(float(args.river), -7.0)
		rig.focus = Vector3(p.x, view.ground(p), p.y)
		rig.yaw = atan2(-out.x, -out.y)
	if args.has("season"):
		view.weather.fixed_season = int(args.season)
	if args.has("clock"):
		view.weather.fixed_clock = float(args.clock)
	if args.has("sky"):
		view.weather.fixed_kind = args.sky
	_pass_time(0.0)
	view.weather.settle()
	if args.has("bright"):
		brightness = float(args.bright)
	if args.has("tilt"):
		rig.tilt = float(args.tilt)
	if args.has("turn"):
		rig.yaw += deg_to_rad(float(args.turn))
	if args.has("gear"): # ids of the Equipment tab, for a picture of the hero's page
		for id: String in args.gear.split(","):
			var it := Item.new(campaign.data, id, 2, 3)
			campaign.heroes[0].gear[it.slot] = it
	if args.has("sort"):
		hud.pages._sort = args.sort
	if args.has("tab"): # the second list of Build and Heroes
		hud.pages._towns = true
		hud.pages._staff = true
	if args.has("page"):
		hud.open(args.page, campaign.town.buildings[int(args.get("of", "2"))] if args.page == "building" else campaign.heroes[0] if args.page == "hero" else campaign.quests.board[1] if args.page == "quest" else null)
	if args.has("place"):
		start_build(args.place)
	if args.has("routes"):
		toggle_routes()
	if args.has("zoom"):
		rig.zoom_to(float(args.zoom), true)
	for i in 12:
		await get_tree().process_frame
	paused = true
	if args.has("form"): # Paladins as the Reliquary makes them
		for h in campaign.heroes:
			if h.class_id == "paladin":
				h.start_avatar(30.0, 0.0)
		for i in 30:
			crowd.draw(STEP)
	if args.has("on"): # look at a fighter: hero, raider or boss
		var who: Array = campaign.heroes if args.on == "hero" else campaign.field.raiders.filter(func(r: Raider) -> bool: return r.boss or args.on != "boss")
		var one := crowd.where(who[int(args.get("nth", "0")) % who.size()]) if args.on != "fallen" else crowd.grave()
		rig.focus = Vector3(one.x, view.ground(one), one.y)
		hud.visible = args.has("hud")
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args.shot)
	get_tree().quit()

func _sample_town(scene: String, beaten := 3, kind := "") -> void:
	var c := campaign
	c.gold = 900000
	c.food = 3000
	c.rank = 4 if scene != "gallery" else 8
	c.subclass = "astrologer"
	c.paths = {2: "fire_ranger", 3: "druid"}
	var ids: Array[String] = []
	for row: Dictionary in data.rows("Buildings"):
		if row.in_game and row.placement != "rock_node" and row.id != "tree":
			ids.append(row.id)
	var rng := SimRng.new(4)
	var mid := Vector2.ONE * SIZE * 0.5
	for id in ids + ["tower", "tower", "farm", "farm", "tower", "fighter_house", "mage_house", "cleric_house"]:
		var best := Vector2i(-1, -1)
		var score := INF
		for i in 500:
			var t := Vector2i(rng.range_i(25, 53), rng.range_i(25, 53))
			var s := Vector2(t).distance_to(mid) + rng.next() * 5.0
			if s < score and c.why_not(id, t) == "" and c.town.can_place(Rect2i(t - Vector2i.ONE, c.footprint(id) + Vector2i(2, 2))) and view._lanes[t.y * SIZE + t.x] == 0:
				score = s
				best = t
		if best.x >= 0:
			c.chop(Rect2i(best, c.footprint(id)))
			var b := c._place(id, best)
			b.built = true
			b.level = [1, 4, 7][rng.range_i(0, 2)]
	for i in 12:
		var h := HeroFactory.roll(data, c.rng, ["fighter", "cleric", "mage", "archer", "thief", "paladin", "astrologer", "fire_ranger", "red_wizard", "druid", "pirate", "assassin"][i])
		h.level = 9 + i % 5
		h.units = 4 + i * 2
		c._join(h)
		h.refresh()
		h.hp = h.max_hp
	if scene == "airraid": # a raid under the pirates' airship, at the moment one of its bombs goes off
		for b in c.town.living():
			if b.id == "air_docks":
				b.level = 7
		c.wave = 7
		c.bosses_beaten = 3
		c.start_raid()
		for i in 2400:
			c.frame(STEP)
			if not c.in_raid():
				break
			_field_events()
			crowd.draw(STEP)
			airships.fly(STEP)
			if i > 600 and airships.bombs.any(func(b: Dictionary) -> bool: return b.t > 0.42 and b.t < 0.51 and (b.from as Vector3).distance_to(b.to) < 6.0 and (b.to as Vector3).z > (b.from as Vector3).z):
				break
	if scene in ["raid", "boss", "countdown", "fallen", "bossfall", "bosscall"]:
		c.wave = 7
		c.bosses_beaten = beaten
		if beaten >= BossBook.SLOTS:
			c.cycle = 1 + beaten / BossBook.SLOTS
			c.cycle_bosses = beaten % BossBook.SLOTS
			c.field.cycle = c.cycle
		if scene in ["boss", "bossfall", "bosscall"]:
			c.start_raid()
			c.field.raiders.clear()
			c.field.call_boss()
		elif scene == "countdown":
			c.start_raid()
			c.field.raiders.clear()
		else:
			c.start_raid()
		for i in 4000 if scene == "fallen" else 200 if scene == "raid" else 25 if scene == "countdown" else 150:
			c.frame(STEP)
			for r in c.field.raiders:
				r.kind = r.kind if r.boss or kind == "" else kind
			if not c.in_raid():
				break
			_field_events()
			crowd.draw(STEP)
			airships.fly(STEP)
			if scene in ["bossfall", "bosscall"] and i == 149: # a boss uses its power or has just been beaten
				var boss: Raider = c.field.raiders.filter(func(r: Raider) -> bool: return r.boss)[0]
				crowd._bodies[boss].hurt = 0.0
				if scene == "bosscall":
					crowd.call_out(boss)
					_shout(boss)
				else:
					boss.hp = 0.0
					c.field.raiders.erase(boss)
				for k in 15 if scene == "bosscall" else 45:
					crowd.draw(STEP)
				paused = true
			if scene == "fallen" and crowd.fallen() >= 4 and crowd.open_grave() > 1.6: # a raid at the moment when one lies where all can see it
				paused = true
				break
	c.events.clear()
