class_name Hud
extends CanvasLayer
## The frame around the game: numbers on top, four tabs below, one panel for whatever is open (a sheet from below on an
## upright phone, a column on the right on a wide screen), messages and dialogs. The pages themselves are in pages.gd.

const TABS: Array[Array] = [["build", "Build", "B"], ["tavern", "Tavern", "T"], ["heroes", "Heroes", "H"], ["quests", "Quests", "J"]]

var play: Node ## the game screen (play.gd)
var pages: Pages
var page := ""
var about: Variant ## the building, hero or quest the page is about

var _root := Control.new()
var _top := PanelContainer.new()
var _pills := {}
var _strip := PanelContainer.new()
var _strip_text := Look.label("", 15, Look.TEXT, true)
var _side := VBoxContainer.new()
var _wheel: Button
var _dock := HBoxContainer.new()
var _tabs := {}
var _panel := PanelContainer.new()
var _head := Label.new()
var _head_bar: Control
var _back: Button
var _from := "" ## the list this page was opened from
var _from_scroll := 0
var _scroll := ScrollContainer.new()
var _content := VBoxContainer.new()
var _toasts := VBoxContainer.new()
var _speech := PanelContainer.new()
var _speech_text := Look.label("", 19, Look.NIGHT)
var _place := PanelContainer.new()
var _place_text := Look.label("", 15, Look.TEXT, true)
var _place_ok: Button
var _shade := ColorRect.new()
var _dialogs: Array[Callable] = []
var _speed: Button
var _pause: Button
var _menu: Button
var _route: Button
var _controls: Array[Button] = []
var _wide := true
var _compass := Compass.new()
var _badges := {} ## tab or "wheel" -> the small number on it
var _raid_bar := HBoxContainer.new()
var _heal: Button
var _safe: Button
var _monolith := ProgressBar.new()
var _alarm := ColorRect.new() ## the countdown to a boss: red over the map, a big number, nothing to click
var _alarm_box := VBoxContainer.new()
var _alarm_number := Look.title("", 84)
var _alarm_last := 0
var _spin_ready := false
var _wheel_pulse: Tween

func setup(p: Node) -> void:
	play = p
	pages = Pages.new(self)
	_root.theme = Look.theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_make_alarm()
	_make_top()
	_make_strip()
	_make_side()
	_make_dock()
	_make_panel()
	_make_placing()
	_make_raid_bar()
	_speech.add_theme_stylebox_override("panel", Look.box(Color("faf3e0", 0.96), Color("7d6236"), 9, 12, 6))
	_speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech.visible = false
	_speech.add_child(_speech_text)
	_root.add_child(_speech)
	_root.move_child(_speech, 0) # under everything that can be touched
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_theme_constant_override("separation", 4)
	_root.add_child(_toasts)
	_shade.color = Color(0.03, 0.02, 0.01, 0.72)
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.visible = false
	_root.add_child(_shade)
	get_window().size_changed.connect(_fit)
	_fit()

# ---------- parts ----------

func _make_top() -> void:
	_top.add_theme_stylebox_override("panel", Look.box(Color(Look.NIGHT, 0.94), Color(Look.THREAD, 0.5), 0, 8, 5))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_top.add_child(row)
	for id: Array in [["gold", "prize_gold", "Gold, and what each tick brings"], ["food", "prize_food", "Food and storage, and what each tick brings"], ["people", "people", "Heroes and units, and how many the town can house"], ["rank", "crown", "Your rank and strongholds razed"]]:
		var pill := HBoxContainer.new()
		pill.add_theme_constant_override("separation", 4)
		pill.tooltip_text = id[2]
		pill.mouse_filter = Control.MOUSE_FILTER_STOP
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pill.add_child(Look.icon(id[1], 22))
		var words := VBoxContainer.new()
		words.add_theme_constant_override("separation", -5)
		var big := Look.label("", 16, Look.SPUN)
		big.add_theme_font_override("font", preload("res://assets/fonts/sans700.woff2"))
		var small := Look.label("", 14, Look.SOFT)
		words.add_child(big)
		words.add_child(small)
		pill.add_child(words)
		row.add_child(pill)
		_pills[id[0]] = [big, small]
		for l: Control in [words, big, small]:
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pause = Look.icon_button("pause", func() -> void: play.toggle_pause(), "Pause (Space)")
	_speed = Look.button("1x", func() -> void: play.next_speed())
	_speed.tooltip_text = "Game speed"
	_menu = Look.icon_button("menu", func() -> void: open("menu"), "Menu")
	_controls = [_speed, _pause, _menu]
	for b in _controls:
		row.add_child(b)
	_root.add_child(_top)

## Under all other parts, so that Heal All and the panels stay as they are.
func _make_alarm() -> void:
	_alarm.set_anchors_preset(Control.PRESET_FULL_RECT)
	_alarm.color = Color(0.86, 0.15, 0.15, 0.0)
	_alarm.visible = false
	_alarm_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_alarm_box.add_theme_constant_override("separation", -14)
	var words := Look.title("Raid boss approaching", 24)
	for l: Label in [_alarm_number, words]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_outline_color", Look.NIGHT)
		l.add_theme_constant_override("outline_size", 14)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_alarm_box.add_child(l)
	for part: Control in [_alarm, _alarm_box]:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alarm.add_child(_alarm_box)
	_root.add_child(_alarm)

## Every frame. One soft pulse of red for each number: quick flashes are hard on the eyes.
func show_alarm(left: float) -> void:
	_alarm.visible = left > 0.0
	var n := ceili(left)
	if n != _alarm_last:
		_alarm_last = n
		if n > 0:
			_alarm_number.text = str(n)
			play.sfx.play("boom")
	if n > 0:
		_alarm.color.a = 0.10 + 0.26 * (left - floorf(left) if left != floorf(left) else 1.0)
		var top := _strip.position.y + _strip.size.y
		var foot := _panel.position.y if _panel.visible and not _wide else _dock.position.y
		_alarm_box.position = Vector2(0, top)
		_alarm_box.size = Vector2(_panel.position.x if _panel.visible and _wide else _root.size.x, maxf(0.0, foot - top))

func _make_strip() -> void:
	_strip.add_theme_stylebox_override("panel", Look.box(Color(Look.BARK, 0.92), Color(Look.THREAD, 0.35), 4, 10, 4))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	_strip.add_child(col)
	_strip_text.max_lines_visible = 3
	col.add_child(_strip_text)
	_monolith.show_percentage = false
	_monolith.custom_minimum_size.y = 12
	_monolith.add_theme_stylebox_override("background", Look.box(Look.NIGHT, Color(Look.THREAD, 0.4), 3, 0, 0))
	_monolith.add_theme_stylebox_override("fill", Look.box(Color("4fd08a"), Color.TRANSPARENT, 3, 0, 0))
	_monolith.visible = false
	col.add_child(_monolith)
	_root.add_child(_strip)

func _make_side() -> void:
	_side.alignment = BoxContainer.ALIGNMENT_BEGIN
	_compass.tapped.connect(func() -> void: play.rig.face(0.0))
	_side.add_child(_compass)
	_wheel = Look.icon_button("wheel", func() -> void: open("wheel"), "Fortune Wheel")
	_wheel.custom_minimum_size = Vector2(62, 62)
	for state: String in ["normal", "hover", "pressed"]:
		_wheel.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_side.add_child(_wheel)
	_badges["wheel"] = _badge(_wheel)
	_route = Look.icon_button("route", func() -> void: play.toggle_routes(), "Show the way raiders will take (R)")
	_route.custom_minimum_size = Vector2(52, 52)
	for b: Button in [_wheel, _route]:
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
	_side.add_child(_route)
	_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_side)

## A small number in the corner of a button: something here is worth a look.
func _badge(on: Control) -> Label:
	var l := Look.label("", 14, Look.NIGHT)
	l.add_theme_font_override("font", preload("res://assets/fonts/sans700.woff2"))
	l.add_theme_stylebox_override("normal", Look.box(Look.SPUN, Look.NIGHT, 11, 7, 0))
	l.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	l.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	l.offset_top = 2
	l.offset_right = -2
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.visible = false
	on.add_child(l)
	return l

func _mark(id: String, text: String) -> void:
	_badges[id].text = text
	_badges[id].visible = text != ""

## Only during a raid. Heal All is the everyday one; Sanctuary costs the raid's reward, so it stands apart and asks first.
func _make_raid_bar() -> void:
	_heal = Look.button("", func() -> void: play.order("potion"), true)
	_heal.icon = load("res://assets/ui/prize_potions.svg")
	_safe = Look.button("", func() -> void:
		ask("Use Sanctuary?", "It grants safety for this raid: the raid ends immediately and the timer for the next one starts.\n\nYou get no gold, experience or loot for this raid, and it does not count as survived.", [["Use Sanctuary", func() -> void: play.order("sanctuary")], ["Keep fighting", Callable()]]))
	_safe.icon = load("res://assets/ui/prize_sanctuary.svg")
	for b: Button in [_heal, _safe]:
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 30)
		b.custom_minimum_size = Vector2(150, 54)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raid_bar.add_child(_heal)
	_raid_bar.add_child(gap)
	_raid_bar.add_child(_safe)
	_raid_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raid_bar.visible = false
	_root.add_child(_raid_bar)

func _make_dock() -> void:
	_dock.add_theme_constant_override("separation", 0)
	for t in TABS:
		var b := Look.button(t[1], func() -> void: open(t[0]))
		b.icon = load("res://assets/ui/%s.svg" % t[0])
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_font_override("font", preload("res://assets/fonts/sc700.woff2"))
		b.add_theme_font_size_override("font_size", 16)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(80, 72)
		_dock.add_child(b)
		b.tooltip_text = "%s (%s)" % [t[1], t[2]]
		_tabs[t[0]] = b
		_badges[t[0]] = _badge(b)
	_root.add_child(_dock)

func _make_panel() -> void:
	var col := VBoxContainer.new()
	_panel.add_child(col)
	var bar := HBoxContainer.new()
	_head_bar = bar
	_head = Look.title("", 23)
	_head.autowrap_mode = TextServer.AUTOWRAP_OFF
	_head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_back = Look.button("Back", back)
	bar.add_child(_back)
	bar.add_child(_head)
	bar.add_child(Look.button("Close", close))
	col.add_child(bar)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 6)
	_scroll.add_child(_content)
	col.add_child(_scroll)
	_panel.visible = false
	_root.add_child(_panel)

func _make_placing() -> void:
	var row := HBoxContainer.new()
	_place.add_child(row)
	_place_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_place_text.max_lines_visible = 3 # before its width is known a wrapped text counts as very tall
	row.add_child(_place_text)
	row.add_child(Look.button("Turn", func() -> void: play.turn_building()))
	_place_ok = Look.button("Build here", func() -> void: play.confirm_place(), true)
	row.add_child(_place_ok)
	row.add_child(Look.button("Cancel", func() -> void: play.stop_placing()))
	_place.visible = false
	_root.add_child(_place)

## Upright phones, phones on their side, and big screens: same parts, other places. Sizes are in points, not pixels.
func _fit() -> void:
	var win := get_window()
	var px := Vector2(win.size)
	var tall := px.y > px.x
	var touch := DisplayServer.is_touchscreen_available()
	# the stretch mode makes 1280x720 fit; the factor then sets how many points the short side gets
	var f := 1280.0 / 412.0 if tall else 720.0 / 412.0 if touch and px.x > px.y * 1.5 else 1.0
	if absf(win.content_scale_factor - f) > 0.01:
		win.content_scale_factor = f
	_wide = not tall
	# time and menu sit in the top bar where there is room, else in the column at the side
	for i in _controls.size():
		var b := _controls[i]
		b.custom_minimum_size = Vector2(44, 44) if _wide else Vector2(52, 48)
		b.size_flags_horizontal = Control.SIZE_FILL if _wide else Control.SIZE_SHRINK_END
		var home: Node = _top.get_child(0) if _wide else _side
		if b.get_parent() != home:
			b.reparent(home, false)
	_lay_out.call_deferred()

func _lay_out() -> void:
	var s := _root.size
	var dock_w := s.x if not _wide else minf(460.0, s.x * 0.5)
	_top.position = Vector2.ZERO
	_top.size = Vector2(s.x, 0)
	for k: String in _pills:
		(_pills[k][0] as Label).get_parent().get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL if not _wide else Control.SIZE_FILL
		(_pills[k][0] as Label).get_parent().custom_minimum_size.x = 0.0 if not _wide else 120.0
	var y := _top.get_combined_minimum_size().y + 6.0
	const DOCK := 72.0
	_dock.size = Vector2(dock_w, DOCK)
	_dock.position = Vector2(0.0 if not _wide else 8.0, s.y - DOCK - (0.0 if not _wide else 8.0))
	if _wide:
		_panel.size = Vector2(430, s.y - y - 8)
		_panel.position = Vector2(s.x - 438, y)
		_strip.size = Vector2(420, 0)
	else:
		_panel.size = Vector2(s.x, s.y * (0.70 if page in ["quests", "quest"] else 0.60))
		_panel.position = Vector2(0, s.y - DOCK - _panel.size.y)
		_strip.size = Vector2(s.x - 12, 0)
	if page == "wheel":
		_panel.size = Vector2(minf(s.x, 400.0), 470)
		_panel.position = Vector2((s.x - _panel.size.x) * 0.5, s.y - (DOCK if not _wide else 0.0) - _panel.size.y - 6.0)
	_strip.position = Vector2(6, y)
	_wheel.visible = _wide or not _panel.visible
	var docked := _wide and _panel.visible and page != "wheel"
	_route.visible = _wide or not _panel.visible
	var small := not _wide and _panel.visible # little map left above the sheet: only the compass, pause and speed
	_menu.visible = not small
	_side.reset_size()
	_side.position = Vector2(s.x - 90.0 - (438.0 if docked else 0.0), y + (0.0 if _wide else _strip.get_combined_minimum_size().y + 6.0))
	_raid_bar.size = Vector2(dock_w - 12.0, 54)
	_raid_bar.position = Vector2(_dock.position.x + 6.0, (_panel.position.y if not _wide and _panel.visible else _dock.position.y) - 62.0)
	_toasts.position = Vector2(8, y + _strip.get_combined_minimum_size().y + 6.0)
	_toasts.size = Vector2(minf(440.0, s.x - 106.0), 0)
	_place.size = Vector2(minf(520.0, s.x), 0)
	_place.position = Vector2(0.0 if not _wide else 8.0, _dock.position.y - _place.get_combined_minimum_size().y - 6.0)

func insets_changed() -> void:
	_lay_out()

## The part of the screen the map can be seen in, as a share: where a followed hero should stand.
func covers(at: Vector2) -> bool:
	for c: Control in [_top, _strip, _dock, _panel, _place]:
		if c.visible and c.get_global_rect().has_point(at):
			return true
	return _shade.visible

# ---------- the open page ----------

func open(what: String, subject: Variant = null, from := "") -> void:
	if page == what and subject == about and what in ["build", "tavern", "heroes", "quests", "menu"]:
		close()
		return
	play.stop_placing()
	for t in _toasts.get_children(): # read news must not lie over the page
		if t.has_meta("banner"):
			t.queue_free()
	_from = from
	if from != "":
		_from_scroll = _scroll.scroll_vertical
	_back.visible = from != ""
	page = what
	about = subject
	_panel.visible = true
	# the wheel hangs over the map without a box or a title
	if what == "wheel":
		_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		_panel.remove_theme_stylebox_override("panel")
	_head_bar.visible = what != "wheel"
	_scroll.scroll_vertical = 0
	pages.opened()
	rebuild()
	_lay_out()

func back() -> void:
	var at := _from_scroll
	open(_from)
	await get_tree().process_frame # the list needs its height first
	_scroll.scroll_vertical = at

func to_top() -> void:
	_scroll.scroll_vertical = 0

func close() -> void:
	page = ""
	about = null
	_panel.visible = false
	play.crowd.picked = null
	_mark_tabs()
	_lay_out()

func _mark_tabs() -> void:
	for id: String in _tabs:
		_tabs[id].modulate = Color.WHITE if page == id else Color(0.80, 0.78, 0.74)

func rebuild() -> void:
	_mark_tabs()
	if page == "" or page == "wheel" and (spinning() or pages.holding):
		return
	var at := _scroll.scroll_vertical
	for c in _content.get_children():
		_content.remove_child(c)
		c.queue_free()
	_head.text = pages.fill(page, about, _content)
	_head.add_theme_font_size_override("font_size", 27 if _head.text.length() < 20 else 22)
	if page == "": # the page closed itself: what it showed is gone
		return
	_scroll.set_deferred("scroll_vertical", at)

# ---------- numbers ----------

func show_numbers() -> void:
	if spinning():
		return
	var c: Campaign = play.campaign
	var books := c.ledger()
	_pill("gold", Look.brief(c.gold), Look.signed(books.gold), books.gold < 0)
	var full := c.food >= books.food_cap
	_pill("food", Look.brief(c.food), "of %s, %s" % [Look.brief(books.food_cap), "full" if full else Look.signed(books.food - books.upkeep)], books.food < books.upkeep or full)
	_pill("people", "%d/%d" % [books.pop_used, books.pop_cap], "%d heroes" % c.heroes.size(), books.pop_used >= books.pop_cap)
	_pill("rank", c.title(true), "%d/4 razed" % c.razed.size())
	_pause.icon = load("res://assets/ui/%s.svg" % ("play" if play.paused else "pause"))
	_speed.text = "%dx" % play.speed
	_compass.show_state(play.rig.yaw, c.lanes, c.next_lane if c.in_raid() or c.scouted else "")
	var spins := c.wheel.spins_left()
	_mark("wheel", str(spins) if spins > 0 else "")
	_wheel.modulate = Color.WHITE if spins > 0 else Color(0.62, 0.62, 0.62)
	if (spins > 0) != _spin_ready:
		_spin_ready = spins > 0
		if _wheel_pulse != null:
			_wheel_pulse.kill()
		_wheel.self_modulate = Color.WHITE
		if _spin_ready:
			toast("The Fortune Wheel is ready: %d free %s." % [spins, "spin" if spins == 1 else "spins"], Look.SPUN)
			_wheel_pulse = create_tween().set_loops()
			_wheel_pulse.tween_property(_wheel, "self_modulate", Color(1.9, 1.6, 0.9), 0.7)
			_wheel_pulse.tween_property(_wheel, "self_modulate", Color.WHITE, 0.7)
	_show_strip(c)

func _pill(id: String, big: String, small: String, bad := false) -> void:
	_pills[id][0].text = big
	_pills[id][1].text = small
	_pills[id][1].add_theme_color_override("font_color", Look.BAD if bad else Look.SOFT)

## What waits behind each tab. Worked out after something changed, because the best parties take a moment to find.
func update_badges() -> void:
	var c: Campaign = play.campaign
	pages.plan()
	var ready := pages.ready_quests()
	_mark("quests", str(ready) if ready > 0 else "")
	var books := c.ledger()
	var hire := c.tavern.filter(func(h: Hero) -> bool: return c.gold >= c.hire_price(h)).size() if c.food > 0 and books.pop_used < books.pop_cap else 0
	_mark("tavern", str(hire) if hire > 0 else "")
	var down := c.heroes.filter(func(h: Hero) -> bool: return h.status == Hero.Status.SLEEPING).size()
	_mark("heroes", "%d down" % down if down > 0 else "")

func _show_strip(c: Campaign) -> void:
	var fight := c.in_raid()
	_raid_bar.visible = fight
	_monolith.visible = fight
	var text := "Paused. " if play.paused else ""
	if play.testing:
		text = "Test town: %d pictures per second. " % Engine.get_frames_per_second() + text
	if fight:
		var f := c.field
		_heal.text = " Heal All (%d)" % c.potions
		_heal.disabled = c.potions <= 0
		_safe.text = " Sanctuary (%d)" % c.charges
		_safe.disabled = c.charges <= 0
		if f.boss != null and f.boss.hp > 0.0:
			text += "Raid from the %s. %s: %d%% health" % [c.next_lane, play.boss_name, ceili(100.0 * f.boss.hp / f.boss.max_hp)]
		elif f.boss_in() > 0.0:
			text += "The wave is beaten. Boss arriving in %d..." % ceili(f.boss_in())
		else:
			text += "Raid from the %s: %d raiders" % [c.next_lane, f.raiders.size()]
		text += "\nMonolith: %s of 1,500" % Look.num(ceilf(f.monolith))
		_monolith.max_value = 1500.0
		_monolith.value = f.monolith
	else:
		text += "%s. Next raid in %s, %s" % [["Spring", "Summer", "Autumn", "Winter"][c.season()], Look.time((c.next_raid - c.ticks) * 14.0 - c.clock), ("from the " + c.next_lane) if c.scouted else "direction unknown"]
	if _strip_text.text != text:
		_strip_text.text = text
		_strip.size.y = 0.0 # as low as its text allows
		_lay_out.call_deferred()

# ---------- messages ----------

## What a boss shouts, in a bubble over its head; "" ends it.
func speech(text: String) -> void:
	_speech_text.text = text
	_speech.visible = false

func speech_at(cam: Camera3D, spot: Vector3) -> void:
	_speech.visible = _speech_text.text != "" and not cam.is_position_behind(spot)
	if not _speech.visible:
		return
	_speech.size = _speech.get_combined_minimum_size()
	var p := _root.get_global_transform().affine_inverse() * (get_viewport().get_canvas_transform().affine_inverse() * cam.unproject_position(spot))
	var room := _root.size - _speech.size
	var top := _toasts.position.y # clear of the messages and of the buttons on the right
	if _toasts.get_child_count() > 0:
		top += _toasts.get_combined_minimum_size().y + 6.0
	_speech.position = Vector2(clampf(p.x - _speech.size.x * 0.5, 6.0, maxf(6.0, room.x - 96.0)), clampf(p.y - _speech.size.y, top, maxf(top, room.y - 200.0)))

func toast(text: String, col := Look.TEXT) -> void:
	while _toasts.get_child_count() >= 4:
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.BARK, 0.93), Color(Look.THREAD, 0.3), 4, 10, 4))
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Look.label(text, 15, col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if text.length() > 44:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = minf(420.0, _toasts.size.x - 24.0)
	p.add_child(l)
	_toasts.add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(4.5)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)

## News worth more than a line. It never stops the game: it fades by itself, or at a tap.
func banner(head: String, text: String, seconds := 12.0) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Look.box(Color(Look.BARK, 0.97), Look.THREAD, 5, 12, 8))
	p.custom_minimum_size.x = _toasts.size.x
	p.set_meta("banner", true)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	p.add_child(col)
	col.add_child(Look.title(head, 21))
	col.add_child(Look.label(text, 16, Look.TEXT, true))
	for c in col.get_children():
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			p.queue_free())
	_toasts.add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(seconds)
	tw.tween_property(p, "modulate:a", 0.0, 0.8)
	tw.tween_callback(p.queue_free)

## Pauses the game: only for a decision that must come first. choices: [[text, what it does], ...]; pics may show a portrait per choice.
func ask(head: String, text: String, choices: Array[Array]) -> void:
	_dialogs.append(func() -> void: _show_dialog(head, text, choices))
	if not _shade.visible:
		_dialogs.pop_front().call()

## The wheel is turning: nothing may give the prize away yet.
func spinning() -> bool:
	return page == "wheel" and pages._disc != null and is_instance_valid(pages._disc) and pages._disc.spinning

func busy() -> bool:
	return _shade.visible

func _show_dialog(head: String, text: String, choices: Array[Array]) -> void:
	for c in _shade.get_children():
		_shade.remove_child(c)
		c.queue_free()
	_shade.visible = true
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.add_child(mid)
	var p := PanelContainer.new()
	p.custom_minimum_size.x = minf(400.0, _root.size.x - 24.0)
	mid.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	p.add_child(col)
	col.add_child(Look.title(head, 25))
	if text != "":
		col.add_child(Look.label(text, 16, Look.TEXT, true))
	for ch in choices:
		var act := func() -> void:
			_shade.visible = false
			if ch[1] is Callable and (ch[1] as Callable).is_valid():
				ch[1].call()
			if not _shade.visible and not _dialogs.is_empty():
				_dialogs.pop_front().call()
		if ch.size() > 2: # a class to pick: portrait and what it does
			var e := Look.entry(Look.picture(Crowd.portrait(ch[2]), 58), ch[0], ch[3], [Look.button("Choose", act, true)] as Array[Control], Look.TEXT)
			col.add_child(e)
		else:
			col.add_child(Look.button(ch[0], act, ch == choices[0]))

# ---------- placing ----------

func show_placing(text: String, ok: String, fits: bool) -> void:
	_place.visible = true
	_place_text.text = text
	_place_ok.text = ok
	_place_ok.disabled = not fits
	_place_ok.modulate.a = 1.0 if fits else 0.4
	_lay_out()

func hide_placing() -> void:
	_place.visible = false
