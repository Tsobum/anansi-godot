class_name Hud
extends CanvasLayer
## The frame around the game: numbers on top, four tabs below, one panel for whatever is open (a sheet from below on an
## upright phone, a column on the right on a wide screen), messages and dialogs. The pages themselves are in pages.gd.

const TABS: Array[Array] = [["build", "Build"], ["tavern", "Tavern"], ["heroes", "Heroes"], ["quests", "Quests"]]

var play: Node ## the game screen (play.gd)
var pages: Pages
var page := ""
var about: Variant ## the building, hero or quest the page is about

var _root := Control.new()
var _top := PanelContainer.new()
var _pills := {}
var _strip := PanelContainer.new()
var _strip_text := Look.label("", 15, Look.TEXT, true)
var _strip_buttons := HBoxContainer.new()
var _side := VBoxContainer.new()
var _wheel: Button
var _dock := HBoxContainer.new()
var _tabs := {}
var _panel := PanelContainer.new()
var _head := Label.new()
var _scroll := ScrollContainer.new()
var _content := VBoxContainer.new()
var _toasts := VBoxContainer.new()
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
var _strip_kind := ""

func setup(p: Node) -> void:
	play = p
	pages = Pages.new(self)
	_root.theme = Look.theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_make_top()
	_make_strip()
	_make_side()
	_make_dock()
	_make_panel()
	_make_placing()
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
		var small := Look.label("", 13, Look.SOFT)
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

func _make_strip() -> void:
	_strip.add_theme_stylebox_override("panel", Look.box(Color(Look.BARK, 0.92), Color(Look.THREAD, 0.35), 4, 10, 4))
	var row := HBoxContainer.new()
	_strip.add_child(row)
	_strip_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_strip_text.max_lines_visible = 3
	row.add_child(_strip_text)
	row.add_child(_strip_buttons)
	_root.add_child(_strip)

func _make_side() -> void:
	_wheel = Look.icon_button("wheel", func() -> void: open("wheel"), "Fortune Wheel")
	_wheel.custom_minimum_size = Vector2(52, 52)
	_side.add_child(_wheel)
	_route = Look.icon_button("route", func() -> void: play.toggle_routes(), "Show the way raiders will take (R)")
	_route.custom_minimum_size = Vector2(52, 52)
	_side.add_child(_route)
	_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_side)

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
		b.custom_minimum_size = Vector2(80, 64)
		_dock.add_child(b)
		_tabs[t[0]] = b
	_root.add_child(_dock)

func _make_panel() -> void:
	var col := VBoxContainer.new()
	_panel.add_child(col)
	var bar := HBoxContainer.new()
	_head = Look.title("", 23)
	_head.autowrap_mode = TextServer.AUTOWRAP_OFF
	_head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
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
	_place_text.max_lines_visible = 2 # before its width is known a wrapped text counts as very tall
	row.add_child(_place_text)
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
	var f := 1280.0 / 430.0 if tall else 720.0 / 430.0 if touch and px.x > px.y * 1.5 else 1.0
	if absf(win.content_scale_factor - f) > 0.01:
		win.content_scale_factor = f
	_wide = not tall
	# time and menu sit in the top bar where there is room, else in the column at the side
	for i in _controls.size():
		var b := _controls[i]
		b.custom_minimum_size = Vector2(44, 44) if _wide else Vector2(52, 48)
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
	_dock.size = Vector2(dock_w, 64)
	_dock.position = Vector2(0.0 if not _wide else 8.0, s.y - 64.0 - (0.0 if not _wide else 8.0))
	if _wide:
		_panel.size = Vector2(400, s.y - y - 8)
		_panel.position = Vector2(s.x - 408, y)
		_strip.size = Vector2(420, 0)
	else:
		_panel.size = Vector2(s.x, s.y * 0.56)
		_panel.position = Vector2(0, s.y - 64.0 - _panel.size.y)
		_strip.size = Vector2(s.x - 12, 0)
	_strip.position = Vector2(6, y)
	_wheel.visible = _wide or not _panel.visible
	_route.visible = _wide or not _panel.visible
	_side.position = Vector2(s.x - 58.0, y + 56.0) if not _wide or not _panel.visible else Vector2(s.x - 470.0, y)
	_toasts.position = Vector2(8, y + 56.0)
	_toasts.size = Vector2(minf(440.0, s.x - 74.0), 0)
	_place.size = Vector2(minf(520.0, s.x), 0)
	_place.position = Vector2(0.0 if not _wide else 8.0, _dock.position.y - _place.get_combined_minimum_size().y - 6.0)

func insets_changed() -> void:
	_lay_out()

## The part of the screen the map can be seen in, as a share: where a followed hero should stand.
func covers(at: Vector2) -> bool:
	for c: Control in [_top, _strip, _dock, _panel, _place, _side]:
		if c.visible and c.get_global_rect().has_point(at) and c != _side:
			return true
	return _shade.visible

# ---------- the open page ----------

func open(what: String, subject: Variant = null) -> void:
	if page == what and subject == about and what in ["build", "tavern", "heroes", "quests", "menu"]:
		close()
		return
	play.stop_placing()
	page = what
	about = subject
	_panel.visible = true
	_scroll.scroll_vertical = 0
	pages.opened()
	rebuild()
	_lay_out()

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
	if page == "": # the page closed itself: what it showed is gone
		return
	_scroll.set_deferred("scroll_vertical", at)

# ---------- numbers ----------

func show_numbers() -> void:
	if spinning():
		return
	var c: Campaign = play.campaign
	var books := c.ledger()
	_pill("gold", Look.num(c.gold), Look.signed(books.gold), books.gold < 0)
	_pill("food", "%s/%s" % [Look.num(c.food), Look.num(books.food_cap)], Look.signed(books.food - books.upkeep), books.food < books.upkeep)
	_pill("people", "%d/%d" % [books.pop_used, books.pop_cap], "%d heroes" % c.heroes.size(), books.pop_used >= books.pop_cap)
	_pill("rank", c.title(true), "%d/4 razed" % c.razed.size())
	_pause.icon = load("res://assets/ui/%s.svg" % ("play" if play.paused else "pause"))
	_speed.text = "%dx" % play.speed
	_wheel.modulate = Color.WHITE if c.wheel.spins_left() > 0 else Color(0.6, 0.6, 0.6)
	_show_strip(c)

func _pill(id: String, big: String, small: String, bad := false) -> void:
	_pills[id][0].text = big
	_pills[id][1].text = small
	_pills[id][1].add_theme_color_override("font_color", Look.BAD if bad else Look.SOFT)

func _show_strip(c: Campaign) -> void:
	var fight := c.in_raid()
	var kind := "raid %d %d" % [c.charges, c.potions] if fight else "calm"
	if kind != _strip_kind:
		_strip_kind = kind
		for b in _strip_buttons.get_children():
			b.queue_free()
		if fight:
			var s := Look.icon_button("prize_sanctuary", func() -> void: play.order("sanctuary"), "Sanctuary: safety for one raid. The raid ends immediately, without a reward")
			s.text = str(c.charges)
			s.disabled = c.charges <= 0
			var p := Look.icon_button("prize_potions", func() -> void: play.order("potion"), "Healing Potion: heals every hero in the fight")
			p.text = str(c.potions)
			p.disabled = c.potions <= 0
			for b: Button in [s, p]:
				b.custom_minimum_size = Vector2(62, 42)
				b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
				_strip_buttons.add_child(b)
	var text := ""
	if play.paused:
		text = "Paused. "
	if fight:
		var f := c.field
		if f.boss != null and f.boss.hp > 0.0:
			text += "%s: %s of %s health" % [play.boss_name, Look.num(ceilf(f.boss.hp)), Look.num(f.boss.max_hp)]
		else:
			text += "Raid %d from the %s: %d raiders" % [c.wave, c.next_lane, f.raiders.size()] if not f.raiders.is_empty() else "The wave is beaten. Something bigger is coming..."
		text += "\nMonolith %d of 1,500" % ceilf(f.monolith)
	else:
		var left := maxf(0.0, (c.next_raid - c.ticks) * 14.0 - c.clock)
		text += "%s. Next raid in %d:%02d, %s" % [["Spring", "Summer", "Autumn", "Winter"][c.season()], int(left) / 60, int(left) % 60, ("from the " + c.next_lane) if c.scouted else "direction unknown"]
	_strip_text.text = text
	_strip.size.y = 0.0 # as low as its text allows
	_toasts.position.y = _strip.position.y + _strip.get_combined_minimum_size().y + 6.0

# ---------- messages ----------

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

## Pauses the game. choices: [[text, what it does], ...]; pics may show a portrait per choice.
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
			col.add_child(Look.button(ch[0], act, true))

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
