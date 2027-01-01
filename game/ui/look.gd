class_name Look
extends RefCounted
## The game's dress: dark bark, a thin gold thread, Alegreya. One theme for every screen, and small helpers to build them.

const LETTERS := 1.18 ## owner: the letters were too small; one place to size them all
const NIGHT := Color("15120e")
const BARK := Color("201a14")
const LOOM := Color("2a2219")
const THREAD := Color("d4aa58")
const SPUN := Color("f0d898")
const TEXT := Color("eadfc9")
const SOFT := Color("c9b997")
const BAD := Color("ff8f78")
const GOOD := Color("9fe08a")

static var _theme: Theme

static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = preload("res://assets/fonts/sans400.woff2")
	t.default_font_size = 19
	t.set_color("font_color", "Label", TEXT)
	for type: String in ["Button", "CheckBox"]:
		t.set_font("font", type, preload("res://assets/fonts/sans700.woff2"))
		t.set_color("font_color", type, SPUN)
		t.set_color("font_hover_color", type, Color.WHITE)
		t.set_color("font_pressed_color", type, NIGHT)
		t.set_color("font_disabled_color", type, Color(SOFT, 0.55))
	t.set_stylebox("normal", "Button", box(LOOM, Color(THREAD, 0.45), 4, 10, 6))
	t.set_stylebox("hover", "Button", box(LOOM.lightened(0.08), THREAD, 4, 10, 6))
	t.set_stylebox("pressed", "Button", box(THREAD, SPUN, 4, 10, 6))
	t.set_stylebox("disabled", "Button", box(Color(LOOM, 0.6), Color(THREAD, 0.15), 4, 10, 6))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", box(BARK, THREAD, 5, 12, 10))
	t.set_stylebox("grabber", "VScrollBar", box(Color(THREAD, 0.5), Color.TRANSPARENT, 3, 0, 0))
	t.set_stylebox("scroll", "VScrollBar", box(Color(0, 0, 0, 0.2), Color.TRANSPARENT, 3, 3, 0))
	t.set_constant("separation", "HBoxContainer", 8)
	t.set_constant("separation", "VBoxContainer", 8)
	_theme = t
	return t

static func box(fill: Color, line: Color, radius: int, side: int, top: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = line
	s.set_border_width_all(0 if line.a == 0.0 else 1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = side
	s.content_margin_right = side
	s.content_margin_top = top
	s.content_margin_bottom = top
	return s

static func gold_button(b: Button) -> Button:
	b.add_theme_stylebox_override("normal", box(THREAD, SPUN, 4, 12, 7))
	b.add_theme_stylebox_override("hover", box(SPUN, Color.WHITE, 4, 12, 7))
	b.add_theme_color_override("font_color", NIGHT)
	b.add_theme_color_override("font_hover_color", NIGHT)
	return b

static func label(text: String, size := 16, col := TEXT, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", roundi(size * LETTERS))
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func title(text: String, size := 22) -> Label:
	var l := label(text, size, SPUN, true)
	l.add_theme_font_override("font", preload("res://assets/fonts/sc700.woff2"))
	return l

static func icon(name_: String, size := 22) -> TextureRect:
	return picture(load("res://assets/ui/%s.svg" % name_), size)

static func picture(tex: Texture2D, size: int) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func button(text: String, act: Callable, gold := false, enabled := true) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(44, 42)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if act.is_valid():
		b.pressed.connect(act)
	return gold_button(b) if gold and enabled else b

static func icon_button(name_: String, act: Callable, tip: String) -> Button:
	var b := button("", act)
	b.icon = load("res://assets/ui/%s.svg" % name_)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(44, 44)
	return b

## A list entry: picture, a name with a line below it, and what you can do with it.
static func entry(pic: TextureRect, head: String, sub: String, right: Array[Control] = [], sub_color := SOFT) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(LOOM, Color(THREAD, 0.14), 4, 8, 6))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	var row := HBoxContainer.new()
	p.add_child(row)
	if pic != null:
		row.add_child(pic)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := label(head, 17, SPUN, true)
	h.add_theme_font_override("font", preload("res://assets/fonts/sans700.woff2"))
	words.add_child(h)
	if sub != "":
		words.add_child(label(sub, 14, sub_color, true))
	row.add_child(words)
	for c in right:
		row.add_child(c)
	for l in words.get_children():
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

## For places with little room: 12,300 -> 12.3k
static func brief(v: float) -> String:
	return num(v) if absf(v) < 10000.0 else "%.1fk" % (v / 1000.0) if absf(v) < 1000000.0 else "%.1fM" % (v / 1000000.0)

## "0:42", "3:05"
static func time(seconds: float) -> String:
	var s := maxi(0, ceili(seconds))
	return "%d:%02d" % [s / 60, s % 60]

static func num(v: float) -> String:
	var s := str(absi(int(v)))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(-3)
	return ("-" if v < 0 else "") + s + out

static func signed(v: int) -> String:
	return ("+" if v >= 0 else "") + num(v)

## The name with "a" or "an" in front: a Farmer, an Oathsworn, a University.
static func a(name_: String) -> String:
	var low := name_.to_lower()
	return ("an " if low.left(1) in ["a", "e", "i", "o", "u"] and not low.begins_with("univ") else "a ") + name_
