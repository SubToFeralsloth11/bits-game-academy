extends Node
## Phone / tablet support (autoload "Mobile").
##
## On a touch device the UI is zoomed so text and buttons are thumb-sized: the logical screen is
## kept near LANDSCAPE_MIN / PORTRAIT_MIN units instead of the 1440x860 desktop design. Screens
## that host the mini Godot editor ask for `dense` mode, which zooms less so the editor fits.
## Also turns touch into the mouse gestures the app expects (two-finger drag = pan, pinch = zoom,
## long-press = right-click), shows a game pad while a learner's game runs and a coding key bar
## while a code field has focus. Desktop is untouched. Run with `-- --phone` to try it on desktop.

signal layout_changed

const LANDSCAPE_MIN := Vector2(960, 440)
const PORTRAIT_MIN := Vector2(500, 760)
const DENSE_LANDSCAPE_MIN := Vector2(1280, 580)
const DENSE_PORTRAIT_MIN := Vector2(720, 1100)
## Logical widths below this get stacked (one-column) layouts.
const NARROW_W := 760.0
const LONG_PRESS_SEC := 0.5
const TAP_SLOP := 14.0

var web := OS.has_feature("web")
## Touch-first device (phone or tablet): bigger UI, gestures, game pad, key bar.
var touch := false
## The logical screen is too narrow for side-by-side layouts.
var narrow := false
## A screen hosting the mini editor is up: zoom less so the editor fits.
var dense := false
var _dense_users := 0

var _design := Vector2(1440, 860)
var _touches := {}
var _pinch_dist := 0.0
var _pinch_center := Vector2.ZERO
var _keys_layer: CanvasLayer
var _rotate: Control
var _logical := Vector2.ZERO
var _press_pos := Vector2.ZERO
var _press_index := -1
var _long := false
var _long_timer: SceneTreeTimer


func _ready() -> void:
	set_process(false) # only runs for a scroll fling
	var args := OS.get_cmdline_user_args()
	var css := Vector2(get_window().size) / maxf(DisplayServer.screen_get_scale(), 1.0)
	touch = OS.has_feature("web_android") or OS.has_feature("web_ios") or args.has("--phone") \
			or (DisplayServer.is_touchscreen_available() and minf(css.x, css.y) < 900.0)
	if web:
		# Only redraw when something changed: a still lesson costs no GPU time.
		OS.low_processor_usage_mode = true
	if not touch:
		set_process_input(false)
		return
	_design = Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height"))
	get_window().size_changed.connect(_fit)
	_fit()
	_keys_layer = CanvasLayer.new()
	_keys_layer.layer = 100
	add_child(_keys_layer)
	_keys_layer.add_child(preload("res://ui/touch_pad.gd").new())
	_keys_layer.add_child(preload("res://ui/code_keys.gd").new())
	_build_rotate()


## The mini editor needs a wide screen: in portrait it asks for the phone to be turned.
func _build_rotate() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 110
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	_rotate = bg
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)
	var v := UI.vbox(24)
	v.custom_minimum_size.x = 420
	center.add_child(v)
	var title := UI.label("Turn your phone sideways", 46, UI.TEXT, UI.black())
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(title)
	var sub := UI.label("The Godot editor needs a wide screen. If it doesn't turn, switch off rotation lock.", 28, UI.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub)
	var back := UI.button("Back to the map", UI.PANEL2, 28)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func(): AppMain.I.go("map"))
	v.add_child(back)
	_update_rotate()


func _update_rotate() -> void:
	if _rotate:
		var win := get_window().size
		_rotate.visible = dense and win.y > win.x


func _fit() -> void:
	if not touch:
		return
	var win := Vector2(get_window().size)
	if win.x < 1.0 or win.y < 1.0:
		return
	var target: Vector2
	if win.y > win.x:
		target = DENSE_PORTRAIT_MIN if dense else PORTRAIT_MIN
	else:
		target = DENSE_LANDSCAPE_MIN if dense else LANDSCAPE_MIN
	var want := minf(win.x / target.x, win.y / target.y)
	var base := minf(win.x / _design.x, win.y / _design.y)
	var factor := maxf(1.0, want / base)
	get_window().content_scale_factor = factor
	var logical := (win / (base * factor)).round()
	_update_rotate()
	narrow = logical.x < NARROW_W
	if logical != _logical:
		_logical = logical
		layout_changed.emit()


## Zooms out (dense mode) while `node` is in the tree. For screens that host the mini editor.
func want_dense(node: Node) -> void:
	if not touch:
		return
	_dense_users += 1
	_set_dense()
	node.tree_exited.connect(func():
		_dense_users -= 1
		_set_dense(), CONNECT_ONE_SHOT)


func _set_dense() -> void:
	if dense != (_dense_users > 0):
		dense = _dense_users > 0
		_fit()


## Calls `apply(narrow)` now and whenever the logical screen changes, while `owner_node` is in the tree.
func adapt(owner_node: Node, apply: Callable) -> void:
	apply.call(narrow)
	if touch:
		var cb := func(): apply.call(narrow)
		layout_changed.connect(cb)
		owner_node.tree_exiting.connect(func(): layout_changed.disconnect(cb), CONNECT_ONE_SHOT)


# ---------------------------------------------------------------- gestures

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var t := e as InputEventScreenTouch
		if t.pressed:
			_touches[t.index] = t.position
		else:
			_touches.erase(t.index)
		if _touches.size() == 2 and t.pressed:
			_start_pinch()
		if t.pressed and _touches.size() == 1:
			_press_index = t.index
			_press_pos = t.position
			_long = false
			var timer := get_tree().create_timer(LONG_PRESS_SEC)
			_long_timer = timer
			timer.timeout.connect(func():
				if _long_timer == timer and _press_index >= 0 and _touches.size() == 1:
					_long = true)
			_scroll_press(t)
		elif not t.pressed:
			if t.index == _scroll_index:
				_scroll_release()
			if t.index == _press_index:
				_press_index = -1
				_long_timer = null
				if _long:
					_long = false
					_right_click.call_deferred(t.position)
	elif e is InputEventScreenDrag:
		var d := e as InputEventScreenDrag
		_touches[d.index] = d.position
		if d.index == _press_index and d.position.distance_to(_press_pos) > TAP_SLOP:
			_press_index = -1
			_long_timer = null
			_long = false
		if _touches.size() >= 2:
			_scroll_state = SCROLL_NONE
			_move_pinch()
		elif d.index == _scroll_index:
			_scroll_drag(d)


# ---------------------------------------------------------------- drag scrolling
# Godot's ScrollContainer only drag-scrolls when the touch lands on its own background; a drag
# that starts on a button, panel or text inside it never reaches it. This scrolls the
# ScrollContainer (or code editor) under the finger in that case, with a little fling.

const SCROLL_NONE := 0
const SCROLL_WATCH := 1 # finger down over a scrollable; not decided yet
const SCROLL_OURS := 2
const SCROLL_START := 22.0 # past Godot's own drag dead zone, so its scrolling shows first

var _scroll_target: Control
var _scroll_state := SCROLL_NONE
var _scroll_index := -1
var _scroll_from := Vector2.ZERO
var _scroll_seen := Vector2.ZERO
var _scroll_vel := Vector2.ZERO
var _scroll_t := 0


func _scroll_press(t: InputEventScreenTouch) -> void:
	set_process(false)
	_scroll_target = _scrollable_at(t.position)
	_scroll_state = SCROLL_WATCH if _scroll_target else SCROLL_NONE
	_scroll_index = t.index
	_scroll_from = t.position
	_scroll_vel = Vector2.ZERO
	if _scroll_target:
		_scroll_seen = _scroll_pos(_scroll_target)


func _scroll_drag(d: InputEventScreenDrag) -> void:
	if _scroll_state == SCROLL_NONE or not is_instance_valid(_scroll_target):
		return
	if _scroll_state == SCROLL_WATCH:
		if _scroll_pos(_scroll_target) != _scroll_seen:
			_scroll_state = SCROLL_NONE # the container is scrolling itself
			return
		var moved := d.position - _scroll_from
		if moved.length() < SCROLL_START:
			return
		var along_v := absf(moved.y) >= absf(moved.x)
		if (along_v and not _can_scroll(_scroll_target, true)) or (not along_v and not _can_scroll(_scroll_target, false)):
			_scroll_state = SCROLL_NONE # e.g. a sideways slider drag inside a vertical list
			return
		_scroll_state = SCROLL_OURS
		_scroll_t = Time.get_ticks_msec()
		# Cancel the press the finger started on (a button would fire when it lifts).
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		_send(up, Vector2(-10000, -10000))
	var now := Time.get_ticks_msec()
	var dt := maxf((now - _scroll_t) / 1000.0, 0.001)
	_scroll_t = now
	_scroll_by(_scroll_target, -d.relative)
	_scroll_vel = _scroll_vel.lerp(-d.relative / dt, 0.5)


func _scroll_release() -> void:
	_scroll_index = -1
	if _scroll_state == SCROLL_OURS and is_instance_valid(_scroll_target) and Time.get_ticks_msec() - _scroll_t < 80:
		set_process(true) # fling
	_scroll_state = SCROLL_NONE


func _process(delta: float) -> void:
	if not is_instance_valid(_scroll_target) or _scroll_vel.length() < 20.0:
		set_process(false)
		return
	_scroll_by(_scroll_target, _scroll_vel * delta)
	_scroll_vel *= pow(0.04, delta)


func _scrollable_at(pos: Vector2) -> Control:
	var best: Control = null
	var popup_up := is_instance_valid(AppMain.I) and AppMain.I.overlay.mouse_filter == Control.MOUSE_FILTER_STOP
	for c in get_tree().root.find_children("*", "ScrollContainer", true, false) \
			+ get_tree().root.find_children("*", "TextEdit", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree() or not ctl.get_global_rect().has_point(pos):
			continue
		if popup_up and not AppMain.I.overlay.is_ancestor_of(ctl):
			continue # behind a popup
		if not (_can_scroll(ctl, true) or _can_scroll(ctl, false)):
			continue
		if best == null or best.is_ancestor_of(ctl):
			best = ctl
	return best


func _can_scroll(c: Control, vertical: bool) -> bool:
	if c is ScrollContainer:
		var sc := c as ScrollContainer
		var bar: ScrollBar = sc.get_v_scroll_bar() if vertical else sc.get_h_scroll_bar()
		var mode := sc.vertical_scroll_mode if vertical else sc.horizontal_scroll_mode
		return mode != ScrollContainer.SCROLL_MODE_DISABLED and bar.max_value - bar.page > 1.0
	var te := c as TextEdit
	return te.get_v_scroll_bar().max_value - te.get_v_scroll_bar().page > 0.0 if vertical \
		else te.get_h_scroll_bar().max_value - te.get_h_scroll_bar().page > 1.0


func _scroll_pos(c: Control) -> Vector2:
	if c is ScrollContainer:
		return Vector2((c as ScrollContainer).scroll_horizontal, (c as ScrollContainer).scroll_vertical)
	return Vector2((c as TextEdit).scroll_horizontal, (c as TextEdit).scroll_vertical)


func _scroll_by(c: Control, by: Vector2) -> void:
	if c is ScrollContainer:
		var sc := c as ScrollContainer
		sc.scroll_vertical += roundi(by.y)
		sc.scroll_horizontal += roundi(by.x)
	else:
		var te := c as TextEdit
		te.scroll_vertical += by.y / maxf(te.get_line_height(), 1.0)
		te.scroll_horizontal += roundi(by.x)
	_scroll_seen = _scroll_pos(c)


func _two() -> Array:
	var k: Array = _touches.keys()
	k.sort()
	return [_touches[k[0]], _touches[k[1]]]


func _start_pinch() -> void:
	_press_index = -1
	_long = false
	var p := _two()
	_pinch_dist = maxf(p[0].distance_to(p[1]), 1.0)
	_pinch_center = (p[0] + p[1]) / 2.0
	# The first finger already sent a left-button press; end it so nothing gets dragged.
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	_send(up, p[0])


func _move_pinch() -> void:
	var p := _two()
	var dist := maxf(p[0].distance_to(p[1]), 1.0)
	var center: Vector2 = (p[0] + p[1]) / 2.0
	if absf(dist / _pinch_dist - 1.0) > 0.01:
		var mag := InputEventMagnifyGesture.new()
		mag.factor = dist / _pinch_dist
		_send(mag, center)
		_pinch_dist = dist
	if center.distance_to(_pinch_center) > 0.5:
		var pan := InputEventPanGesture.new()
		# Viewports pan by -delta * 12: this makes the content follow the fingers.
		pan.delta = -(center - _pinch_center) / 12.0
		_send(pan, center)
		_pinch_center = center


func _right_click(at: Vector2) -> void:
	for down in [true, false]:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_RIGHT
		mb.pressed = down
		mb.button_mask = MOUSE_BUTTON_MASK_RIGHT if down else 0
		_send(mb, at)


## Feeds a synthetic event at a logical position (events are parsed in window pixels).
func _send(ev: InputEvent, at: Vector2) -> void:
	var win_pos: Vector2 = get_tree().root.get_final_transform() * at
	ev.set("position", win_pos)
	if ev is InputEventMouse:
		ev.global_position = win_pos
	Input.parse_input_event(ev)
