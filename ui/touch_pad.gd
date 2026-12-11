extends Control
## On-screen game pad for touch devices, shown while a learner's game runs (any node in the
## "touch_game" group whose `wants_touch_pad()` is true). Buttons hold the input actions bound
## to their keys, so arrow-key, WASD and Space controls all work. Multi-touch: one thumb on
## the arrows, the other on JUMP.

const PAD := [
	# label, keys, anchor corner, offset from that corner (logical px)
	["◀", [KEY_LEFT, KEY_A], "left", Vector2(16, -112)],
	["▶", [KEY_RIGHT, KEY_D], "left", Vector2(160, -112)],
	["▲", [KEY_UP, KEY_W], "left", Vector2(88, -184)],
	["▼", [KEY_DOWN, KEY_S], "left", Vector2(88, -40)],
	["JUMP", [KEY_SPACE], "right", Vector2(-136, -112)],
]
const SIZE := 68.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	for p in PAD:
		var b := _PadButton.new()
		b.text = p[0]
		b.keys = p[1]
		var right: bool = p[2] == "right"
		b.anchor_left = 1.0 if right else 0.0
		b.anchor_right = b.anchor_left
		b.anchor_top = 1.0
		b.anchor_bottom = 1.0
		var w := SIZE * (1.8 if p[0] == "JUMP" else 1.0)
		b.offset_left = p[3].x - (w - SIZE if right else 0.0)
		b.offset_top = p[3].y - SIZE + 40
		b.offset_right = b.offset_left + w
		b.offset_bottom = b.offset_top + SIZE
		add_child(b)
	var t := Timer.new()
	t.wait_time = 0.25
	t.autostart = true
	t.timeout.connect(_poll)
	add_child(t)


func _poll() -> void:
	var want := false
	for n in get_tree().get_nodes_in_group("touch_game"):
		if n.wants_touch_pad():
			want = true
			break
	if want != visible:
		visible = want
		if not want:
			for b in get_children():
				if b is _PadButton:
					b.release()


class _PadButton extends Control:
	var text := ""
	var keys: Array = []
	var _held: Array[StringName] = []
	var _down := {}

	## Built-in ui_ actions a game may read; the rest (ui_text_*, ui_focus_*) are editor keys.
	const UI_GAME := ["ui_left", "ui_right", "ui_up", "ui_down", "ui_accept"]

	static func _actions_for(codes: Array) -> Array[StringName]:
		var out: Array[StringName] = []
		for a in InputMap.get_actions():
			if str(a).begins_with("ui_") and not str(a) in UI_GAME:
				continue
			for ev in InputMap.action_get_events(a):
				if ev is InputEventKey and (ev.keycode in codes or ev.physical_keycode in codes):
					out.append(a)
					break
		return out

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventScreenTouch:
			if e.pressed:
				_down[e.index] = true
				if _held.is_empty():
					_press()
			else:
				_down.erase(e.index)
				if _down.is_empty():
					release()
			accept_event()
		elif e is InputEventMouse:
			accept_event() # the emulated mouse copy of the touch must not reach the game behind

	func _press() -> void:
		_held = _actions_for(keys)
		for a in _held:
			if str(a).begins_with("ui_"):
				Input.action_press(a) # no event: ui_accept would also click the focused button
			else:
				var ev := InputEventAction.new()
				ev.action = a
				ev.pressed = true
				ev.strength = 1.0
				Input.parse_input_event(ev)
		queue_redraw()

	func release() -> void:
		_down.clear()
		for a in _held:
			if str(a).begins_with("ui_"):
				Input.action_release(a)
			else:
				var ev := InputEventAction.new()
				ev.action = a
				ev.pressed = false
				Input.parse_input_event(ev)
		_held.clear()
		queue_redraw()

	func _draw() -> void:
		var on := not _held.is_empty()
		var r := Rect2(Vector2.ZERO, size)
		var sb := UI.box(Color(1, 1, 1, 0.32 if on else 0.14), int(size.y / 2), 2, Color(1, 1, 1, 0.45), 0)
		sb.draw(get_canvas_item(), r)
		var f := UI.black()
		var fs := 22 if text.length() > 1 else 28
		var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, Vector2((size.x - w) / 2, size.y / 2 + fs * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.9))
