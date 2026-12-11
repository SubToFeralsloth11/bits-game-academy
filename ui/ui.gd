class_name UI
extends RefCounted
## Shared palette, fonts, theme, widget factories and juicy tween helpers.

const BG := Color("#12141f")
const PANEL := Color("#1c2033")
const PANEL2 := Color("#262c45")
const LINE := Color("#323a5c")
const TEXT := Color("#eef1ff")
const MUTED := Color("#8f98bf")
const ACCENT := Color("#6c8cff")
const GOOD := Color("#4ade80")
const BAD := Color("#ff5d73")
const GOLD := Color("#ffd166")
const TEAL := Color("#4ecdc4")
const PURPLE := Color("#9b5de5")

static var _font: Font
static var _bold: Font
static var _black: Font
static var _mono: Font
static var _theme: Theme


static func font() -> Font:
	if _font == null:
		_font = _sys(["Avenir Next", "Helvetica Neue", "Arial"], 500)
	return _font


static func bold() -> Font:
	if _bold == null:
		_bold = _sys(["Avenir Next", "Helvetica Neue", "Arial"], 700)
	return _bold


static func black() -> Font:
	if _black == null:
		_black = _sys(["Avenir Next", "Arial Rounded MT Bold", "Helvetica Neue"], 800)
	return _black


static func mono() -> Font:
	if _mono == null:
		_mono = _sys(["SF Mono", "Menlo", "Monaco", "Courier New"], 400)
	return _mono


static func _sys(names: Array, weight: int) -> Font:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(names)
	f.font_weight = weight
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.hinting = TextServer.HINTING_LIGHT
	return f


static func box(color: Color, radius := 14, border := 0, border_color := Color.TRANSPARENT, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = border_color
	s.set_content_margin_all(pad)
	s.anti_aliasing = true
	return s


## Chunky "3D" button style: a darker bottom lip that shrinks when pressed.
static func chunky(color: Color, pressed := false, radius := 14) -> StyleBoxFlat:
	var s := box(color, radius, 0, Color.TRANSPARENT, 10)
	s.border_color = color.darkened(0.35)
	s.border_width_bottom = 2 if pressed else 5
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10 + (3 if pressed else 0)
	s.content_margin_bottom = 10 if pressed else 13
	return s


static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = font()
	t.default_font_size = 18
	t.set_color("font_color", "Label", TEXT)
	t.set_color("default_color", "RichTextLabel", TEXT)
	t.set_font("normal_font", "RichTextLabel", font())
	t.set_font("bold_font", "RichTextLabel", bold())
	t.set_font("mono_font", "RichTextLabel", mono())
	t.set_font_size("mono_font_size", "RichTextLabel", 17)
	t.set_constant("line_separation", "RichTextLabel", 4)
	# Buttons
	t.set_font("font", "Button", bold())
	t.set_stylebox("normal", "Button", chunky(PANEL2))
	t.set_stylebox("hover", "Button", chunky(PANEL2.lightened(0.08)))
	t.set_stylebox("pressed", "Button", chunky(PANEL2.darkened(0.05), true))
	t.set_stylebox("disabled", "Button", chunky(PANEL2.darkened(0.25)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(st, "Button", TEXT)
	t.set_color("font_disabled_color", "Button", MUTED.darkened(0.3))
	t.set_stylebox("panel", "PanelContainer", box(PANEL, 18, 0, Color.TRANSPARENT, 18))
	t.set_stylebox("panel", "Panel", box(PANEL, 18))
	# Progress bars
	t.set_stylebox("background", "ProgressBar", box(PANEL2, 10, 0, Color.TRANSPARENT, 0))
	t.set_stylebox("fill", "ProgressBar", box(GOOD, 10, 0, Color.TRANSPARENT, 0))
	t.set_constant("outline_size", "ProgressBar", 0)
	# Scrollbars: slim
	var grab := box(LINE, 6, 0, Color.TRANSPARENT, 0)
	t.set_stylebox("grabber", "VScrollBar", grab)
	t.set_stylebox("grabber_highlight", "VScrollBar", box(MUTED, 6, 0, Color.TRANSPARENT, 0))
	t.set_stylebox("grabber_pressed", "VScrollBar", box(MUTED, 6, 0, Color.TRANSPARENT, 0))
	t.set_stylebox("scroll", "VScrollBar", box(Color(0, 0, 0, 0.15), 6, 0, Color.TRANSPARENT, 4))
	# Code editor
	t.set_font("font", "CodeEdit", mono())
	t.set_font_size("font_size", "CodeEdit", 19)
	t.set_stylebox("normal", "CodeEdit", box(Color("#151826"), 14, 2, LINE, 14))
	t.set_stylebox("focus", "CodeEdit", box(Color("#151826"), 14, 2, ACCENT.darkened(0.2), 14))
	t.set_stylebox("read_only", "CodeEdit", box(Color("#151826"), 14, 2, LINE, 14))
	t.set_color("font_color", "CodeEdit", Color("#e6e9f8"))
	t.set_color("font_readonly_color", "CodeEdit", Color("#e6e9f8"))
	t.set_color("current_line_color", "CodeEdit", Color(1, 1, 1, 0.04))
	t.set_color("selection_color", "CodeEdit", Color(ACCENT, 0.35))
	t.set_color("caret_color", "CodeEdit", GOLD)
	t.set_color("line_number_color", "CodeEdit", Color("#4b5378"))
	t.set_color("background_color", "CodeEdit", Color.TRANSPARENT)
	t.set_constant("line_spacing", "CodeEdit", 6)
	# LineEdit
	t.set_stylebox("normal", "LineEdit", box(PANEL2, 10, 2, LINE, 10))
	t.set_stylebox("focus", "LineEdit", box(PANEL2, 10, 2, ACCENT, 10))
	# Tooltip
	t.set_stylebox("panel", "TooltipPanel", box(PANEL2, 8, 1, LINE, 8))
	t.set_color("font_color", "TooltipLabel", TEXT)
	_theme = t
	return t


# ---------------------------------------------------------------- factories

static func label(text: String, size := 18, color := TEXT, f: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if f:
		l.add_theme_font_override("font", f)
	return l


static func rich(bb: String, size := 19) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.selection_enabled = false
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_font_size_override("mono_font_size", size - 1)
	r.text = style_bb(bb)
	return r


## Makes [code] spans stand out in the app's colours.
static func style_bb(bb: String) -> String:
	return bb.replace("[code]", "[bgcolor=#2a3152][color=#ffd166][code]").replace("[/code]", "[/code][/color][/bgcolor]")


static func button(text: String, color := PANEL2, size := 18, min_w := 0) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_stylebox_override("normal", chunky(color))
	b.add_theme_stylebox_override("hover", chunky(color.lightened(0.1)))
	b.add_theme_stylebox_override("pressed", chunky(color.darkened(0.08), true))
	b.add_theme_stylebox_override("disabled", chunky(color.darkened(0.45)))
	var dark := color.get_luminance() > 0.6
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(st, Color("#1a1d2e") if dark else Color.WHITE)
	b.custom_minimum_size.x = min_w
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	juice(b)
	return b


## Hover bounce + click sound on any button (no hover effects on touch screens: a tap leaves
## the emulated mouse parked over the button, so it would stay enlarged).
static func juice(b: BaseButton) -> void:
	b.pressed.connect(func(): Sfx.play("click"))
	if Mobile.touch:
		return
	b.mouse_entered.connect(func():
		if b.disabled:
			return
		Sfx.play("hover")
		b.pivot_offset = b.size / 2
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2(1.04, 1.04), 0.08)
	)
	b.mouse_exited.connect(func():
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE, 0.1)
	)


## Gives `c` a minimum width of `width`, shrunk to fit the screen (less `margin`) on phones.
static func fit(c: Control, width: float, margin := 24.0) -> void:
	c.custom_minimum_size.x = width
	if not Mobile.touch:
		return
	var apply := func(_narrow: bool):
		if c.is_inside_tree():
			c.custom_minimum_size.x = minf(width, c.get_viewport_rect().size.x - margin)
	c.tree_entered.connect(apply.bind(false))
	Mobile.adapt(c, apply)


static func panel(color := PANEL, radius := 18, pad := 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(color, radius, 0, Color.TRANSPARENT, pad))
	return p


static func vbox(sep := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


## Horizontal row that layouts may flip to vertical (HBoxContainer can't change orientation).
static func row(sep := 12) -> BoxContainer:
	var b := BoxContainer.new()
	b.add_theme_constant_override("separation", sep)
	return b


static func hbox(sep := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func spacer(expand_h := true) -> Control:
	var c := Control.new()
	if expand_h:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c



## Beginner-friendly autocomplete for keywords, built-ins and types.
static func _add_completion(c: CodeEdit) -> void:
	c.code_completion_enabled = true
	c.code_completion_prefixes = ["."]
	c.text_changed.connect(func():
		var line := c.get_line(c.get_caret_line())
		var col := c.get_caret_column()
		var start := col
		while start > 0 and (line[start - 1] == "_" or line[start - 1].is_valid_identifier() or line[start - 1].is_valid_int()):
			start -= 1
		if col - start >= 2:
			c.request_code_completion()
	)
	c.code_completion_requested.connect(func():
		var line := c.get_line(c.get_caret_line())
		var col := c.get_caret_column()
		var start := col
		while start > 0 and (line[start - 1] == "_" or line[start - 1].is_valid_identifier() or line[start - 1].is_valid_int()):
			start -= 1
		var prefix := line.substr(start, col - start)
		var words := {}
		for w in KEYWORDS + LITERALS + BUILTINS + TYPES:
			words[w] = true
		for m in RegEx.create_from_string("[A-Za-z_][A-Za-z0-9_]{2,}").search_all(c.text):
			words[m.get_string()] = true
		var any := false
		for w: String in words:
			if w.begins_with(prefix) and w != prefix:
				var kind := CodeEdit.KIND_FUNCTION if w in BUILTINS else (CodeEdit.KIND_CLASS if w in TYPES else CodeEdit.KIND_PLAIN_TEXT)
				c.add_code_completion_option(kind, w, w)
				any = true
		if any:
			c.update_code_completion_options(false)
	)


## A CodeEdit with GDScript colouring, tab indentation, auto-indent and autocomplete.
static func code_edit(editable := true) -> CodeEdit:
	var c := CodeEdit.new()
	c.syntax_highlighter = highlighter()
	c.editable = editable
	c.gutters_draw_line_numbers = true
	c.indent_use_spaces = false
	c.indent_size = 4
	c.indent_automatic = true
	c.auto_brace_completion_enabled = true
	c.auto_brace_completion_highlight_matching = true
	c.draw_tabs = false
	c.scroll_past_end_of_file = false
	c.caret_blink = true
	c.highlight_current_line = editable
	c.minimap_draw = false
	c.wrap_mode = TextEdit.LINE_WRAPPING_NONE
	c.add_theme_constant_override("line_spacing", 6)
	if editable:
		_add_completion(c)
	return c


const KEYWORDS := ["func", "var", "const", "if", "elif", "else", "for", "while", "in", "return", "pass", "break",
	"continue", "match", "and", "or", "not", "extends", "signal", "class", "static", "await", "is", "as", "enum",
	"self", "super", "when"]
const LITERALS := ["true", "false", "null", "PI", "TAU", "INF", "NAN"]
const BUILTINS := ["print", "str", "int", "float", "len", "range", "randi", "randf", "randi_range", "randf_range",
	"abs", "min", "max", "clamp", "lerp", "sqrt", "pow", "round", "floor", "ceil", "preload", "load", "typeof",
	"push_error", "print_rich", "is_instance_valid", "sin", "cos", "deg_to_rad", "rad_to_deg", "snapped", "move_toward",
	"get_node", "add_child", "queue_free", "move_and_slide", "is_on_floor", "get_gravity", "emit", "connect",
	"instantiate", "get_parent", "get_tree", "has", "append", "size", "erase", "sort", "keys", "values", "find"]
const TYPES := ["int", "float", "String", "bool", "Array", "Dictionary", "Vector2", "Vector2i", "Color", "Node",
	"Node2D", "Sprite2D", "CharacterBody2D", "StaticBody2D", "RigidBody2D", "Area2D", "CollisionShape2D", "Camera2D",
	"Timer", "Label", "Button", "ColorRect", "CanvasLayer", "AudioStreamPlayer", "Marker2D", "Input", "PackedScene",
	"Object", "RefCounted", "Control", "Texture2D", "Callable", "Signal", "CPUParticles2D"]


static func highlighter() -> CodeHighlighter:
	var h := CodeHighlighter.new()
	h.number_color = Color("#a1e8a0")
	h.symbol_color = Color("#b0b8e0")
	h.function_color = Color("#66e6ff")
	h.member_variable_color = Color("#bce0ff")
	for k in KEYWORDS:
		h.add_keyword_color(k, Color("#ff7085"))
	for k in LITERALS:
		h.add_keyword_color(k, Color("#ff9f6e"))
	for k in TYPES:
		h.add_keyword_color(k, Color("#8effda"))
	h.add_color_region("#", "", Color("#7a83a8"), true)
	h.add_color_region("\"", "\"", Color("#ffeca0"))
	h.add_color_region("'", "'", Color("#ffeca0"))
	h.add_color_region("$", " ", Color("#8fd16b"))
	h.add_color_region("@", " ", Color("#ffb373"))
	return h


# ---------------------------------------------------------------- juice

static func pop_in(c: CanvasItem, delay := 0.0, from := 0.6) -> void:
	if c is Control:
		var ctl := c as Control
		ctl.pivot_offset = ctl.size / 2
	c.scale = Vector2(from, from)
	c.modulate.a = 0.0
	var tw := c.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if delay > 0:
		tw.tween_interval(delay)
	tw.tween_property(c, "scale", Vector2.ONE, 0.35)
	tw.parallel().tween_property(c, "modulate:a", 1.0, 0.2)


static func slide_in(c: Control, from := Vector2(60, 0), delay := 0.0) -> void:
	c.modulate.a = 0.0
	var tw := c.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if delay > 0:
		tw.tween_interval(delay)
	tw.tween_callback(func(): c.position += from)
	tw.tween_property(c, "position", c.position, 0.35).from(c.position + from)
	tw.parallel().tween_property(c, "modulate:a", 1.0, 0.25)


static func shake(c: CanvasItem, strength := 10.0) -> void:
	var base: Vector2 = c.position
	var tw := c.create_tween()
	for i in 6:
		tw.tween_property(c, "position", base + Vector2(strength * (1 if i % 2 == 0 else -1) * (1.0 - i / 6.0), 0), 0.04)
	tw.tween_property(c, "position", base, 0.04)


static func pulse(c: Control, amount := 1.06, time := 0.7) -> Tween:
	c.pivot_offset = c.size / 2
	var tw := c.create_tween().set_loops()
	tw.tween_property(c, "scale", Vector2(amount, amount), time).set_trans(Tween.TRANS_SINE)
	tw.tween_property(c, "scale", Vector2.ONE, time).set_trans(Tween.TRANS_SINE)
	return tw


## Draws a 5-point star polygon.
static func star_points(center: Vector2, r_outer: float, r_inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + i * PI / 5
		var r := r_outer if i % 2 == 0 else r_inner
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	return pts
