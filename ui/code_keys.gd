extends PanelContainer
## Coding key bar for touch devices: shown across the top of the screen while a code editor has
## focus, with the keys phone keyboards hide (Tab, brackets, quotes...) and arrows to move the
## caret. Its buttons never take focus, so the editor and the on-screen keyboard stay up.

const KEYS := [
	["Tab", KEY_TAB, ""], ["⇤", KEY_TAB, "shift"], ["◀", KEY_LEFT, ""], ["▶", KEY_RIGHT, ""],
	["▲", KEY_UP, ""], ["▼", KEY_DOWN, ""], ["(", 0, "("], [")", 0, ")"], [":", 0, ":"], ["\"", 0, "\""],
	["=", 0, "="], [".", 0, "."], ["_", 0, "_"], ["[", 0, "["], ["]", 0, "]"], ["{", 0, "{"], ["}", 0, "}"],
	["+", 0, "+"], ["-", 0, "-"], ["*", 0, "*"], ["/", 0, "/"], ["<", 0, "<"], [">", 0, ">"], ["#", 0, "#"],
	["$", 0, "$"], [",", 0, ","], ["⌫", KEY_BACKSPACE, ""], ["↵", KEY_ENTER, ""],
]

var _target: TextEdit


func _ready() -> void:
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_theme_stylebox_override("panel", UI.box(Color(UI.PANEL, 0.97), 0, 0, Color.TRANSPARENT, 6))
	visible = false
	var h := UI.hbox(6)
	add_child(h)
	var scroll := ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(scroll)
	var row := UI.hbox(6)
	scroll.add_child(row)
	for k in KEYS:
		var b := _key(k[0], UI.PANEL2)
		b.pressed.connect(_send.bind(k[1], k[2]))
		row.add_child(b)
	var done := _key("Done", UI.ACCENT)
	done.pressed.connect(func():
		if is_instance_valid(_target):
			_target.release_focus()
		DisplayServer.virtual_keyboard_hide()
		visible = false)
	h.add_child(done)
	var t := Timer.new()
	t.wait_time = 0.2
	t.autostart = true
	t.timeout.connect(_poll)
	add_child(t)


func _key(text: String, col: Color) -> Button:
	var b := UI.button(text, col, 20, 52)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 50
	return b


func _poll() -> void:
	var f := get_viewport().gui_get_focus_owner()
	_target = f as TextEdit if f is TextEdit and (f as TextEdit).editable and f.is_visible_in_tree() else null
	visible = _target != null


func _send(code: int, extra: String) -> void:
	if not is_instance_valid(_target):
		return
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.pressed = down
		if code == 0:
			ev.unicode = extra.unicode_at(0)
		else:
			ev.keycode = code
			ev.physical_keycode = code
			ev.shift_pressed = extra == "shift"
		Input.parse_input_event(ev)
