class_name EsScriptEditor
extends HSplitContainer
## Script workspace: open scripts list, method list, GDScript CodeEdit with live error checking.

const KEYWORDS := ["if", "elif", "else", "for", "while", "match", "break", "continue", "pass", "return", "when", "await"]
const DECL := ["func", "var", "const", "class_name", "extends", "signal", "enum", "static", "in", "and", "or", "not",
	"is", "as", "self", "super", "true", "false", "null", "void", "preload", "load", "class", "breakpoint", "PI", "TAU", "INF", "NAN"]
const BUILTIN_TYPES := ["int", "float", "bool", "String", "StringName", "NodePath", "Vector2", "Vector2i", "Vector3", "Vector3i",
	"Vector4", "Color", "Rect2", "Transform2D", "Transform3D", "Basis", "Quaternion", "AABB", "Plane", "Array", "Dictionary",
	"Callable", "Signal", "PackedStringArray", "PackedVector2Array", "PackedInt32Array", "PackedFloat32Array", "Variant"]
const COMPLETIONS := ["print", "position", "global_position", "rotation", "rotation_degrees", "scale", "velocity", "move_and_slide",
	"is_on_floor", "is_on_wall", "Input", "is_action_pressed", "is_action_just_pressed", "is_action_just_released", "get_axis",
	"get_vector", "get_gravity", "move_toward", "queue_free", "get_node", "add_child", "instantiate", "emit", "connect",
	"get_tree", "create_timer", "timeout", "modulate", "visible", "text", "_ready", "_process", "_physics_process", "_input",
	"delta", "randf", "randi", "randf_range", "randi_range", "clamp", "lerp", "str", "len", "range", "append", "size",
	"normalized", "length", "distance_to", "look_at", "play", "stop", "body_entered", "area_entered", "pressed",
	"add_to_group", "is_in_group", "get_nodes_in_group", "call_group", "change_scene_to_file", "reload_current_scene",
	"translate", "rotate", "rotate_y", "transform", "basis", "global_transform", "apply_impulse", "apply_central_impulse",
	"Vector2", "Vector3", "Color", "Node", "Node2D", "Node3D", "CharacterBody2D", "CharacterBody3D", "Area2D", "Area3D",
	"Sprite2D", "Label", "Timer", "PackedScene", "@export", "@onready", "SPEED", "JUMP_VELOCITY"]

var ed: EditorSim
var current := ""
var _open: PackedStringArray = []
var _list: ItemList
var _methods: ItemList
var _code: CodeEdit
var _status: RichTextLabel
var _pos: Label
var _empty: Label
var _timer: Timer
var _complete_timer: Timer
var _loading := false
var _err_line := -1
var _title: Label


func _init() -> void:
	var left := VSplitContainer.new()
	left.custom_minimum_size.x = 170
	add_child(left)
	var lv := VBoxContainer.new()
	lv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(lv)
	var filt := LineEdit.new()
	filt.placeholder_text = "Filter Scripts"
	filt.right_icon = EsIcons.get_icon("Search")
	lv.add_child(filt)
	_list = ItemList.new()
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.item_selected.connect(func(i: int) -> void: open(_list.get_item_metadata(i)))
	lv.add_child(_list)
	filt.text_changed.connect(func(t: String) -> void: refresh_list(t))
	var mv := VBoxContainer.new()
	mv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(mv)
	var ml := Label.new()
	ml.text = "Methods"
	ml.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	mv.add_child(ml)
	_methods = ItemList.new()
	_methods.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_methods.item_selected.connect(func(i: int) -> void: goto_line(_methods.get_item_metadata(i)))
	mv.add_child(_methods)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 0)
	add_child(right)
	var menu := HBoxContainer.new()
	right.add_child(menu)
	var file_m := MenuButton.new()
	file_m.text = "File"
	file_m.get_popup().add_item("Save (Ctrl+S)", 0)
	file_m.get_popup().add_item("Close", 1)
	file_m.get_popup().id_pressed.connect(func(id: int) -> void:
		if id == 0:
			flash_saved()
		else:
			_close(current))
	menu.add_child(file_m)
	for t in ["Edit", "Search", "Go To", "Debug"]:
		var mb := MenuButton.new()
		mb.text = t
		mb.disabled = true
		menu.add_child(mb)
	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_title.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	menu.add_child(_title)

	var stack := Control.new()
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(stack)
	_code = CodeEdit.new()
	_code.set_anchors_preset(Control.PRESET_FULL_RECT)
	_code.gutters_draw_line_numbers = true
	_code.gutters_draw_fold_gutter = true
	_code.line_folding = true
	_code.indent_use_spaces = false
	_code.indent_size = 4
	_code.indent_automatic = true
	_code.auto_brace_completion_enabled = true
	_code.auto_brace_completion_highlight_matching = true
	_code.highlight_current_line = true
	_code.highlight_all_occurrences = true
	_code.draw_tabs = true
	_code.caret_blink = true
	_code.code_completion_enabled = true
	_code.code_completion_prefixes = PackedStringArray([".", "@", "$"])
	_code.scroll_past_end_of_file = true
	_code.minimap_draw = false
	_code.syntax_highlighter = _make_highlighter()
	_code.add_comment_delimiter("#", "", true)
	_code.add_string_delimiter("\"", "\"", false)
	_code.add_string_delimiter("'", "'", false)
	_code.text_changed.connect(_on_text_changed)
	_code.caret_changed.connect(_update_pos)
	_code.code_completion_requested.connect(_complete)
	_code.editable = false
	stack.add_child(_code)
	_empty = Label.new()
	_empty.set_anchors_preset(Control.PRESET_FULL_RECT)
	_empty.text = "No script open.\n\nAttach one with the scroll button in the Scene dock,\nor double-click a .gd file in the FileSystem."
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	_empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(_empty)

	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", EsTheme.sb(EsTheme.DARK2, 0, 5.0))
	right.add_child(bar)
	var bh := HBoxContainer.new()
	bar.add_child(bh)
	_status = RichTextLabel.new()
	_status.bbcode_enabled = true
	_status.fit_content = true
	_status.scroll_active = false
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.mouse_filter = Control.MOUSE_FILTER_PASS
	_status.meta_clicked.connect(func(_m) -> void:
		if _err_line > 0:
			goto_line(_err_line))
	bh.add_child(_status)
	_pos = Label.new()
	_pos.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	_pos.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	bh.add_child(_pos)

	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = 0.4
	_timer.timeout.connect(_check)
	add_child(_timer)
	_complete_timer = Timer.new()
	_complete_timer.one_shot = true
	_complete_timer.wait_time = 0.15
	_complete_timer.timeout.connect(func() -> void:
		if _code.has_focus() and _word_before_caret().length() >= 2:
			_code.request_code_completion())
	add_child(_complete_timer)


func _make_highlighter() -> CodeHighlighter:
	var h := CodeHighlighter.new()
	h.number_color = Color("#a1ffe0")
	h.symbol_color = Color("#abc9ff")
	h.function_color = Color("#57b3ff")
	h.member_variable_color = Color("#bce0ff")
	for k in KEYWORDS:
		h.add_keyword_color(k, Color("#ff8ccc"))
	for k in DECL:
		h.add_keyword_color(k, Color("#ff7085"))
	for t in BUILTIN_TYPES:
		h.add_keyword_color(t, Color("#42ffc2"))
	for c in ClassDB.get_class_list():
		if not h.has_keyword_color(c) and not c.begins_with("_"):
			h.add_keyword_color(c, Color("#8fffdb"))
	h.add_color_region("#", "", Color("#cdcfd2", 0.5), true)
	h.add_color_region("\"", "\"", Color("#ffeda1"))
	h.add_color_region("'", "'", Color("#ffeda1"))
	h.add_color_region("@", " ", Color("#ffb373"), true)
	h.add_color_region("$", " ", Color("#63c259"), true)
	return h


func open(path: String) -> void:
	if not ed.scripts.has(path):
		return
	if not _open.has(path):
		_open.append(path)
	current = path
	_loading = true
	var caret_keep := _code.get_caret_line() if _code.text == ed.scripts[path] else 0
	_code.text = ed.scripts[path]
	_code.clear_undo_history()
	_code.set_caret_line(caret_keep)
	_code.editable = true
	_loading = false
	_empty.visible = false
	_title.text = path + "  "
	refresh_list()
	_check()
	_update_pos()


func close_all() -> void:
	_open.clear()
	current = ""
	_loading = true
	_code.text = ""
	_code.editable = false
	_loading = false
	_empty.visible = true
	_title.text = ""
	_status.text = ""
	_methods.clear()
	refresh_list()


func _close(path: String) -> void:
	var i := _open.find(path)
	if i < 0:
		return
	_open.remove_at(i)
	if path == current:
		if _open.is_empty():
			close_all()
		else:
			open(_open[mini(i, _open.size() - 1)])
	else:
		refresh_list()


func reload_if_open(path: String) -> void:
	if path == current and _code.text != ed.scripts.get(path, ""):
		var line := _code.get_caret_line()
		var col := _code.get_caret_column()
		_loading = true
		_code.text = ed.scripts[path]
		_code.set_caret_line(line)
		_code.set_caret_column(col)
		_loading = false
		_check()


func refresh_list(filter := "") -> void:
	for p in _open.duplicate():
		if not ed.scripts.has(p):
			_open.remove_at(_open.find(p))
	if current != "" and not ed.scripts.has(current):
		close_all()
		return
	_list.clear()
	for p in _open:
		if filter != "" and not p.contains(filter):
			continue
		var i := _list.add_item(p.get_file(), EsIcons.get_icon("Script"))
		_list.set_item_metadata(i, p)
		_list.set_item_tooltip(i, p)
		if p == current:
			_list.select(i)
	_refresh_methods()


func _refresh_methods() -> void:
	_methods.clear()
	if current == "":
		return
	var lines := _code.text.split("\n")
	for i in lines.size():
		var m := RegEx.create_from_string("^func\\s+(\\w+)").search(lines[i])
		if m:
			var idx := _methods.add_item(m.get_string(1))
			_methods.set_item_metadata(idx, i + 1)


func goto_line(line: int) -> void:
	if line < 1:
		return
	_code.set_caret_line(line - 1)
	_code.set_caret_column(_code.get_line(line - 1).length())
	_code.center_viewport_to_caret()
	_code.grab_focus.call_deferred()


func goto_func(method: String) -> void:
	var lines := _code.text.split("\n")
	for i in lines.size():
		if RegEx.create_from_string("^func\\s+" + method + "\\s*\\(").search(lines[i]):
			goto_line(i + 2 if i + 1 < lines.size() else i + 1)
			return


func flash_saved() -> void:
	if current == "":
		return
	_check()
	var tw := create_tween()
	_title.text = "Saved %s  " % current
	_title.add_theme_color_override("font_color", EsTheme.SUCCESS)
	tw.tween_interval(1.2)
	tw.tween_callback(func() -> void:
		_title.text = current + "  "
		_title.add_theme_color_override("font_color", EsTheme.FONT_DIM))


func _on_text_changed() -> void:
	if _loading or current == "":
		return
	ed.scripts[current] = _code.text
	_timer.start()
	if _code.has_focus():
		_complete_timer.start()


func _check() -> void:
	if current == "":
		return
	if _err_line > 0 and _err_line - 1 < _code.get_line_count():
		_code.set_line_background_color(_err_line - 1, Color(0, 0, 0, 0))
	_err_line = -1
	var res := CodeRunner.compile(_code.text)
	if res.ok:
		_status.text = "[color=#5fff97]✔[/color] [color=#9aa1ad]No errors. Press Play ▶ to run your scene.[/color]"
	else:
		var e: Dictionary = res.errors[0]
		_err_line = e.line
		var hint := CodeRunner.friendly(e.msg)
		_status.text = "[color=#ff786b][url=err]Line %d: %s[/url][/color]%s" % [e.line, e.msg.replace("[", "[lb]"), ("\n[color=#e8d9a8]💡 " + hint + "[/color]") if hint != "" else ""]
		if e.line > 0 and e.line - 1 < _code.get_line_count():
			_code.set_line_background_color(e.line - 1, Color(1, 0.35, 0.35, 0.22))
	_refresh_methods()
	ed._changed()


func _update_pos() -> void:
	_pos.text = "%d : %d" % [_code.get_caret_line() + 1, _code.get_caret_column() + 1]


func _word_before_caret() -> String:
	var line := _code.get_line(_code.get_caret_line())
	var col := _code.get_caret_column()
	var i := col
	while i > 0 and (line[i - 1] == "_" or line[i - 1].is_valid_identifier() or line[i - 1].is_valid_int()):
		i -= 1
	return line.substr(i, col - i)


func _complete() -> void:
	var seen := {}
	var words: Array = COMPLETIONS.duplicate()
	words.append_array(KEYWORDS)
	words.append_array(DECL)
	for m in RegEx.create_from_string("[A-Za-z_]\\w{2,}").search_all(_code.text):
		words.append(m.get_string())
	for a in InputMap.get_actions():
		words.append("\"%s\"" % a)
	var prefix := _word_before_caret()
	for w in words:
		if seen.has(w) or w == prefix:
			continue
		seen[w] = true
		var kind := CodeEdit.KIND_PLAIN_TEXT
		if w in KEYWORDS or w in DECL:
			kind = CodeEdit.KIND_PLAIN_TEXT
		elif ClassDB.class_exists(w):
			kind = CodeEdit.KIND_CLASS
		elif w.begins_with("\""):
			kind = CodeEdit.KIND_CONSTANT
		else:
			kind = CodeEdit.KIND_FUNCTION if w in ["print", "move_and_slide", "is_on_floor", "queue_free", "get_node", "add_child", "instantiate", "emit", "connect", "get_tree", "str", "len", "range", "randf", "randi", "randf_range", "randi_range", "clamp", "lerp", "move_toward", "get_gravity", "look_at"] else CodeEdit.KIND_MEMBER
		_code.add_code_completion_option(kind, w, w)
	_code.update_code_completion_options(false)
