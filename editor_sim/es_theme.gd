class_name EsTheme
extends RefCounted
## Godot 4 default-editor look (dark slate + blue accent), built in code.

const BASE := Color("#363d4a")
const DARK1 := Color("#2e3440")
const DARK2 := Color("#262c36")
const DARK3 := Color("#1f232b")
const LIGHT := Color("#414a59")
const ACCENT := Color("#478cbf")
const FONT := Color("#cdcfd2")
const FONT_DIM := Color("#9aa1ad")
const FONT_DIS := Color("#646b78")
const FONT_HL := Color("#ffffff")
const BORDER := Color("#4b5466")
const ERROR := Color("#ff786b")
const WARN := Color("#ffdd65")
const SUCCESS := Color("#5fff97")
const C2D := Color("#8da5f3")
const C3D := Color("#fc7f7f")
const CUI := Color("#8eef97")
const CNODE := Color("#e0e0e0")
const SELECT := Color("#ff9a3c")

static var _theme: Theme
static var _mono: Font


static func sb(bg: Color, radius := 3, margin := 4.0, border := Color(0, 0, 0, 0), bw := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin * 0.6
	s.content_margin_bottom = margin * 0.6
	if bw > 0:
		s.border_color = border
		s.set_border_width_all(bw)
	return s


static func empty(margin := 0.0) -> StyleBoxEmpty:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin
	s.content_margin_bottom = margin
	return s


static func mono() -> Font:
	if _mono == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["JetBrains Mono", "SF Mono", "Menlo", "Consolas", "DejaVu Sans Mono", "monospace"])
		_mono = f
	return _mono


static func build() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font_size = 14

	# Buttons
	for type in ["Button", "MenuButton", "OptionButton", "ColorPickerButton"]:
		t.set_stylebox("normal", type, sb(Color("#3d4553"), 3, 8.0))
		t.set_stylebox("hover", type, sb(Color("#4a5364"), 3, 8.0))
		t.set_stylebox("pressed", type, sb(Color("#2a4a66"), 3, 8.0))
		t.set_stylebox("hover_pressed", type, sb(Color("#335a7c"), 3, 8.0))
		t.set_stylebox("disabled", type, sb(Color("#323844"), 3, 8.0))
		t.set_stylebox("focus", type, sb(Color(0, 0, 0, 0), 3, 8.0, Color(1, 1, 1, 0.25), 1))
		t.set_color("font_color", type, FONT)
		t.set_color("font_hover_color", type, FONT_HL)
		t.set_color("font_pressed_color", type, Color("#8ec3ef"))
		t.set_color("font_hover_pressed_color", type, Color("#a6d1f5"))
		t.set_color("font_disabled_color", type, FONT_DIS)
		t.set_color("icon_normal_color", type, Color(1, 1, 1, 0.9))
		t.set_color("icon_pressed_color", type, Color("#8ec3ef"))
		t.set_constant("h_separation", type, 5)
	t.set_stylebox("normal", "MenuButton", empty(7))
	t.set_stylebox("hover", "MenuButton", sb(Color(1, 1, 1, 0.08), 3, 7.0))
	t.set_stylebox("pressed", "MenuButton", sb(Color(1, 1, 1, 0.12), 3, 7.0))
	t.set_type_variation("FlatButton", "Button")
	t.set_stylebox("normal", "FlatButton", empty(4))
	t.set_stylebox("hover", "FlatButton", sb(Color(1, 1, 1, 0.08), 3, 4.0))
	t.set_stylebox("pressed", "FlatButton", sb(Color(ACCENT, 0.3), 3, 4.0))
	t.set_stylebox("hover_pressed", "FlatButton", sb(Color(ACCENT, 0.4), 3, 4.0))
	t.set_stylebox("disabled", "FlatButton", empty(4))
	t.set_stylebox("focus", "FlatButton", empty(4))
	t.set_type_variation("AccentButton", "Button")
	t.set_stylebox("normal", "AccentButton", sb(ACCENT.darkened(0.15), 3, 10.0))
	t.set_stylebox("hover", "AccentButton", sb(ACCENT, 3, 10.0))
	t.set_stylebox("pressed", "AccentButton", sb(ACCENT.darkened(0.3), 3, 10.0))
	t.set_color("font_color", "AccentButton", Color.WHITE)
	t.set_color("font_hover_color", "AccentButton", Color.WHITE)

	t.set_stylebox("normal", "CheckBox", empty(3))
	t.set_stylebox("hover", "CheckBox", sb(Color(1, 1, 1, 0.06), 3, 3.0))
	t.set_stylebox("pressed", "CheckBox", empty(3))
	t.set_stylebox("hover_pressed", "CheckBox", sb(Color(1, 1, 1, 0.06), 3, 3.0))
	t.set_stylebox("focus", "CheckBox", empty(3))
	t.set_color("font_color", "CheckBox", FONT)
	t.set_color("font_pressed_color", "CheckBox", FONT)
	t.set_color("font_hover_color", "CheckBox", FONT_HL)
	t.set_color("font_hover_pressed_color", "CheckBox", FONT_HL)
	t.set_icon("checked", "CheckBox", EsIcons.get_icon("CheckOn"))
	t.set_icon("unchecked", "CheckBox", EsIcons.get_icon("CheckOff"))
	t.set_stylebox("normal", "CheckButton", empty(3))
	t.set_stylebox("hover", "CheckButton", empty(3))
	t.set_stylebox("pressed", "CheckButton", empty(3))
	t.set_stylebox("hover_pressed", "CheckButton", empty(3))
	t.set_stylebox("focus", "CheckButton", empty(3))
	t.set_color("font_color", "CheckButton", FONT)

	# Text fields
	for type in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", type, sb(DARK3, 3, 6.0, Color(1, 1, 1, 0.06), 1))
		t.set_stylebox("focus", type, sb(Color(0, 0, 0, 0), 3, 6.0, ACCENT, 1))
		t.set_stylebox("read_only", type, sb(DARK2, 3, 6.0))
		t.set_color("font_color", type, FONT)
		t.set_color("font_placeholder_color", type, FONT_DIS)
		t.set_color("caret_color", type, FONT_HL)
		t.set_color("selection_color", type, Color(ACCENT, 0.45))
		t.set_color("font_readonly_color", type, FONT_DIM)
	var ce := sb(Color("#1d2229"), 0, 4.0)
	t.set_stylebox("normal", "CodeEdit", ce)
	t.set_stylebox("focus", "CodeEdit", empty())
	t.set_font("font", "CodeEdit", mono())
	t.set_font_size("font_size", "CodeEdit", 14)
	t.set_color("font_color", "CodeEdit", FONT)
	t.set_color("current_line_color", "CodeEdit", Color(1, 1, 1, 0.05))
	t.set_color("line_number_color", "CodeEdit", Color(FONT, 0.35))
	t.set_color("caret_color", "CodeEdit", FONT_HL)
	t.set_color("selection_color", "CodeEdit", Color(ACCENT, 0.4))
	t.set_color("brace_mismatch_color", "CodeEdit", ERROR)
	t.set_color("completion_background_color", "CodeEdit", DARK1)
	t.set_color("completion_selected_color", "CodeEdit", Color(ACCENT, 0.4))
	t.set_color("completion_existing_color", "CodeEdit", Color(ACCENT, 0.2))
	t.set_color("word_highlighted_color", "CodeEdit", Color(1, 1, 1, 0.07))
	t.set_constant("line_spacing", "CodeEdit", 4)

	# Containers
	t.set_stylebox("panel", "PanelContainer", sb(BASE, 0, 0.0))
	t.set_stylebox("panel", "Panel", sb(BASE, 0, 0.0))
	t.set_constant("separation", "HSplitContainer", 4)
	t.set_constant("separation", "VSplitContainer", 4)
	t.set_constant("separation", "HBoxContainer", 4)
	t.set_constant("separation", "VBoxContainer", 4)
	t.set_constant("minimum_grab_thickness", "HSplitContainer", 6)
	t.set_constant("minimum_grab_thickness", "VSplitContainer", 6)
	t.set_icon("grabber", "HSplitContainer", ImageTexture.new())
	t.set_icon("grabber", "VSplitContainer", ImageTexture.new())
	t.set_stylebox("separator", "HSeparator", sb(Color(1, 1, 1, 0.08), 0, 0.0))
	t.set_constant("separation", "HSeparator", 6)

	# Tabs
	var tsel := sb(BASE, 0, 10.0)
	tsel.border_width_top = 2
	tsel.border_color = ACCENT
	tsel.corner_radius_top_left = 3
	tsel.corner_radius_top_right = 3
	tsel.corner_radius_bottom_left = 0
	tsel.corner_radius_bottom_right = 0
	var tun := sb(DARK2, 0, 10.0)
	tun.border_width_top = 2
	tun.border_color = DARK2
	var thv := sb(Color("#30363f"), 0, 10.0)
	thv.border_width_top = 2
	thv.border_color = Color("#30363f")
	for type in ["TabContainer", "TabBar"]:
		t.set_stylebox("tab_selected", type, tsel)
		t.set_stylebox("tab_unselected", type, tun)
		t.set_stylebox("tab_hovered", type, thv)
		t.set_stylebox("tab_focus", type, empty())
		t.set_stylebox("tab_disabled", type, tun)
		t.set_color("font_selected_color", type, FONT_HL)
		t.set_color("font_unselected_color", type, FONT_DIM)
		t.set_color("font_hovered_color", type, FONT)
		t.set_constant("h_separation", type, 4)
	t.set_stylebox("panel", "TabContainer", sb(BASE, 0, 4.0))
	t.set_stylebox("tabbar_background", "TabContainer", sb(DARK2, 0, 0.0))
	t.set_icon("close", "TabBar", EsIcons.get_icon("Close"))

	# Tree / ItemList
	for type in ["Tree", "ItemList"]:
		t.set_stylebox("panel", type, sb(DARK2, 2, 3.0))
		t.set_stylebox("focus", type, empty())
		t.set_stylebox("selected", type, sb(Color(ACCENT, 0.32), 2, 2.0))
		t.set_stylebox("selected_focus", type, sb(Color(ACCENT, 0.42), 2, 2.0, Color(ACCENT, 0.7), 1))
		t.set_stylebox("hovered", type, sb(Color(1, 1, 1, 0.05), 2, 2.0))
		t.set_stylebox("cursor", type, empty())
		t.set_stylebox("cursor_unfocused", type, empty())
		t.set_color("font_color", type, FONT)
		t.set_color("font_selected_color", type, FONT_HL)
		t.set_color("guide_color", type, Color(1, 1, 1, 0.05))
		t.set_constant("v_separation", type, 3)
		t.set_constant("h_separation", type, 5)
	t.set_stylebox("hovered_selected", "ItemList", sb(Color(ACCENT, 0.42), 2, 2.0))
	t.set_stylebox("hovered_selected_focus", "ItemList", sb(Color(ACCENT, 0.42), 2, 2.0))
	t.set_stylebox("hovered_dimmed", "Tree", sb(Color(1, 1, 1, 0.05), 2, 2.0))
	t.set_constant("draw_relationship_lines", "Tree", 1)
	t.set_constant("relationship_line_width", "Tree", 1)
	t.set_constant("draw_guides", "Tree", 0)
	t.set_constant("item_margin", "Tree", 14)
	t.set_color("relationship_line_color", "Tree", Color(1, 1, 1, 0.12))
	t.set_color("parent_hl_line_color", "Tree", Color(1, 1, 1, 0.22))
	t.set_color("children_hl_line_color", "Tree", Color(1, 1, 1, 0.12))
	t.set_color("drop_position_color", "Tree", ACCENT)
	t.set_stylebox("button_pressed", "Tree", sb(Color(1, 1, 1, 0.1), 2, 0.0))
	t.set_stylebox("button_hover", "Tree", sb(Color(1, 1, 1, 0.08), 2, 0.0))
	t.set_icon("arrow", "Tree", EsIcons.get_icon("ArrowDown"))
	t.set_icon("arrow_collapsed", "Tree", EsIcons.get_icon("ArrowRight"))
	t.set_icon("checked", "Tree", EsIcons.get_icon("CheckOn"))
	t.set_icon("unchecked", "Tree", EsIcons.get_icon("CheckOff"))

	# Popups
	var pp := sb(DARK1, 4, 6.0, BORDER, 1)
	pp.shadow_color = Color(0, 0, 0, 0.4)
	pp.shadow_size = 6
	t.set_stylebox("panel", "PopupMenu", pp)
	t.set_stylebox("hover", "PopupMenu", sb(Color(ACCENT, 0.35), 3, 4.0))
	t.set_stylebox("separator", "PopupMenu", sb(Color(1, 1, 1, 0.08), 0, 0.0))
	t.set_color("font_color", "PopupMenu", FONT)
	t.set_color("font_hover_color", "PopupMenu", FONT_HL)
	t.set_color("font_disabled_color", "PopupMenu", FONT_DIS)
	t.set_color("font_accelerator_color", "PopupMenu", FONT_DIS)
	t.set_constant("v_separation", "PopupMenu", 6)
	t.set_stylebox("panel", "PopupPanel", pp)
	t.set_stylebox("panel", "TooltipPanel", sb(DARK1, 3, 6.0, BORDER, 1))
	t.set_color("font_color", "TooltipLabel", FONT)

	# Text
	t.set_color("font_color", "Label", FONT)
	t.set_color("default_color", "RichTextLabel", FONT)
	t.set_stylebox("normal", "RichTextLabel", empty())
	t.set_stylebox("focus", "RichTextLabel", empty())
	t.set_font("mono_font", "RichTextLabel", mono())
	t.set_color("selection_color", "RichTextLabel", Color(ACCENT, 0.4))

	# Scrollbars
	for type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", type, empty(2))
		t.set_stylebox("scroll_focus", type, empty(2))
		t.set_stylebox("grabber", type, sb(Color(1, 1, 1, 0.16), 4, 3.0))
		t.set_stylebox("grabber_highlight", type, sb(Color(1, 1, 1, 0.26), 4, 3.0))
		t.set_stylebox("grabber_pressed", type, sb(Color(1, 1, 1, 0.34), 4, 3.0))
	t.set_stylebox("panel", "ScrollContainer", empty())

	_theme = t
	return t
