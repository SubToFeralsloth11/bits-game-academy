class_name EsViewport2D
extends Control
## The 2D workspace: grid, game frame, select / move / rotate / scale, zoom & pan, drag-and-drop.

enum Tool { SELECT, MOVE, ROTATE, SCALE }

const GRID_COLOR := Color(1, 1, 1, 0.07)
const GRID_MAJOR := Color(1, 1, 1, 0.13)
const AXIS_X := Color("#ff6b81")
const AXIS_Y := Color("#82e05a")
const FRAME := Color("#a98bff")
const SHAPE_COL := Color(0.0, 0.6, 0.7, 0.42)
const SHAPE_LINE := Color(0.25, 0.8, 0.95, 0.9)
const RULER := 16.0

var ed: EditorSim
var holder: Control
var zoom := 0.5
var pan := Vector2(40, 40)
var tool := Tool.SELECT
var snap := false

var _svp: SubViewport
## Shows the SubViewport. It renders at screen pixels (not the UI's logical size) so sprites stay sharp
## on HiDPI screens and zoomed-in, then is drawn back at this control's size.
var _view: TextureRect
var _overlay: Control
var _zoom_label: Button
var _tool_btns: Array[Button] = []
var _drag := ""
var _drag_node: Node
var _drag_mouse := Vector2.ZERO
var _drag_start
var _drag_moved := false
var _space := false
var _framed := false


func _init() -> void:
	clip_contents = true
	focus_mode = Control.FOCUS_CLICK
	mouse_filter = Control.MOUSE_FILTER_STOP
	_svp = SubViewport.new()
	_svp.transparent_bg = true
	_svp.gui_disable_input = true
	_svp.handle_input_locally = false
	_svp.size_2d_override_stretch = true
	_svp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_svp.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	add_child(_svp)
	_view = TextureRect.new()
	_view.texture = _svp.get_texture()
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.stretch_mode = TextureRect.STRETCH_SCALE
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	holder = Control.new()
	holder.name = "EditRoot2D"
	holder.size = EditorSim.GAME_SIZE
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	_svp.add_child(holder)
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	var zb := HBoxContainer.new()
	zb.position = Vector2(RULER + 6, RULER + 6)
	zb.add_theme_constant_override("separation", 0)
	add_child(zb)
	var minus := _flat("−", "Zoom Out", func() -> void: _zoom_at(size / 2.0, 1.0 / 1.25))
	zb.add_child(minus)
	_zoom_label = _flat("50.0 %", "Zoom to 100%", func() -> void: _set_zoom_at(size / 2.0, 1.0))
	zb.add_child(_zoom_label)
	zb.add_child(_flat("+", "Zoom In", func() -> void: _zoom_at(size / 2.0, 1.25)))
	resized.connect(func() -> void:
		if not _framed and size.x > 10:
			frame_game())


func _flat(t: String, tip: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.tooltip_text = tip
	b.theme_type_variation = "FlatButton"
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	b.add_theme_constant_override("outline_size", 3)
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	b.pressed.connect(cb)
	return b


func build_toolbar() -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", EsTheme.sb(EsTheme.BASE, 0, 3.0))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	p.add_child(h)
	var tools := [["ToolSelect", "Select Mode (Q)\nClick to select, drag to move."], ["ToolMove", "Move Mode (W)"],
		["ToolRotate", "Rotate Mode (E)"], ["ToolScale", "Scale Mode (S)"]]
	for i in tools.size():
		var b := Button.new()
		b.icon = EsIcons.get_icon(tools[i][0])
		b.tooltip_text = tools[i][1]
		b.theme_type_variation = "FlatButton"
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.button_pressed = i == 0
		var idx := i
		b.pressed.connect(func() -> void: _set_tool(idx))
		h.add_child(b)
		_tool_btns.append(b)
	h.add_child(VSeparator.new())
	var sn := Button.new()
	sn.icon = EsIcons.get_icon("Snap")
	sn.tooltip_text = "Use Grid Snap (8 px)"
	sn.theme_type_variation = "FlatButton"
	sn.toggle_mode = true
	sn.focus_mode = Control.FOCUS_NONE
	sn.toggled.connect(func(on: bool) -> void: snap = on)
	h.add_child(sn)
	h.add_child(VSeparator.new())
	var center := Button.new()
	center.text = "Center View"
	center.theme_type_variation = "FlatButton"
	center.focus_mode = Control.FOCUS_NONE
	center.pressed.connect(frame_game)
	h.add_child(center)
	var hint := Label.new()
	hint.text = "  Wheel: zoom · Middle-drag / Space+drag: pan"
	hint.add_theme_color_override("font_color", EsTheme.FONT_DIS)
	hint.add_theme_font_size_override("font_size", 12)
	hint.clip_text = true
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(hint)
	return p


func _set_tool(i: int) -> void:
	tool = i as Tool
	for j in _tool_btns.size():
		_tool_btns[j].button_pressed = j == i


func frame_game() -> void:
	if size.x < 10:
		return
	_framed = true
	var avail := size - Vector2(RULER, RULER) - Vector2(40, 40)
	zoom = clampf(minf(avail.x / EditorSim.GAME_SIZE.x, avail.y / EditorSim.GAME_SIZE.y), 0.05, 4.0)
	pan = Vector2(RULER, RULER) + (size - Vector2(RULER, RULER) - EditorSim.GAME_SIZE * zoom) / 2.0
	_apply_view()


func queue_redraw_all() -> void:
	queue_redraw()
	_overlay.queue_redraw()


func canvas_xform() -> Transform2D:
	return Transform2D(0.0, Vector2(zoom, zoom), 0.0, pan)


func _apply_view() -> void:
	_svp.canvas_transform = canvas_xform()
	_zoom_label.text = "%.1f %%" % (zoom * 100.0)
	queue_redraw_all()


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	_fit_svp()
	# Cameras in the edited scene must not move the editor view.
	if _svp.canvas_transform != canvas_xform():
		_svp.canvas_transform = canvas_xform()
	_overlay.queue_redraw()


## Sizes the SubViewport to this control's on-screen pixel size; its 2D content keeps logical units.
func _fit_svp() -> void:
	var logical := size.max(Vector2.ONE)
	var px_scale := (get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale()
	var px := Vector2i((logical * px_scale.max(Vector2.ONE)).ceil())
	if _svp.size != px or _svp.size_2d_override != Vector2i(logical.ceil()):
		_svp.size = px
		_svp.size_2d_override = Vector2i(logical.ceil())


#region drawing

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#4a4a4a"))
	var step := 8.0
	while step * zoom < 10.0:
		step *= 2.0
	var inv := canvas_xform().affine_inverse()
	var tl: Vector2 = inv * Vector2.ZERO
	var br: Vector2 = inv * size
	var x := floorf(tl.x / step) * step
	while x <= br.x:
		var sx := x * zoom + pan.x
		var major := is_zero_approx(fmod(absf(x), step * 8.0))
		draw_line(Vector2(sx, 0), Vector2(sx, size.y), GRID_MAJOR if major else GRID_COLOR)
		x += step
	var y := floorf(tl.y / step) * step
	while y <= br.y:
		var sy := y * zoom + pan.y
		var major := is_zero_approx(fmod(absf(y), step * 8.0))
		draw_line(Vector2(0, sy), Vector2(size.x, sy), GRID_MAJOR if major else GRID_COLOR)
		y += step
	draw_line(Vector2(0, pan.y), Vector2(size.x, pan.y), Color(AXIS_X, 0.55), 1.0)
	draw_line(Vector2(pan.x, 0), Vector2(pan.x, size.y), Color(AXIS_Y, 0.55), 1.0)


func _draw_overlay() -> void:
	var o := _overlay
	var xf := canvas_xform()
	# game window frame
	o.draw_rect(Rect2(xf * Vector2.ZERO, EditorSim.GAME_SIZE * zoom), FRAME, false, 1.5)
	var r := ed.root() if ed else null
	if r and r.is_inside_tree() and r.get_parent() == holder:
		for n in ed._all_nodes(r):
			if n is CanvasItem and not n.is_visible_in_tree():
				continue
			if n is CollisionShape2D:
				_draw_shape(n)
			elif n is Camera2D:
				var cxf: Transform2D = n.get_global_transform_with_canvas()
				var z: Vector2 = n.zoom
				var sz := EditorSim.GAME_SIZE / z
				var off := -sz / 2.0 if n.anchor_mode == Camera2D.ANCHOR_MODE_DRAG_CENTER else Vector2.ZERO
				_poly_outline(cxf, Rect2(off + n.offset, sz), Color(FRAME, 0.8), 1.0)
			elif n is Node2D and _is_empty_2d(n):
				var p: Vector2 = n.get_global_transform_with_canvas().origin
				var col := Color(1, 1, 1, 0.35)
				o.draw_line(p - Vector2(7, 0), p + Vector2(7, 0), col)
				o.draw_line(p - Vector2(0, 7), p + Vector2(0, 7), col)
				if n is CPUParticles2D:
					o.draw_texture_rect(EsIcons.get_icon("CPUParticles2D"), Rect2(p - Vector2(8, 8), Vector2(16, 16)), false)
		var sel := ed.selected()
		if sel and sel is CanvasItem and sel.is_inside_tree() and (sel == r or r.is_ancestor_of(sel)):
			_draw_selection(sel)
	_draw_rulers()


func _is_empty_2d(n: Node2D) -> bool:
	return not (n is Sprite2D or n is CollisionShape2D or n is Camera2D or n is AnimatedSprite2D or n is Polygon2D or n is Line2D)


func _poly_outline(xf: Transform2D, rect: Rect2, col: Color, w: float) -> void:
	var pts := PackedVector2Array([xf * rect.position, xf * Vector2(rect.end.x, rect.position.y), xf * rect.end, xf * Vector2(rect.position.x, rect.end.y)])
	pts.append(pts[0])
	_overlay.draw_polyline(pts, col, w, true)


func _draw_shape(n: CollisionShape2D) -> void:
	var s := n.shape
	if s == null:
		return
	var xf: Transform2D = n.get_global_transform_with_canvas()
	var col := SHAPE_COL if not n.disabled else Color(0.5, 0.5, 0.5, 0.3)
	_overlay.draw_set_transform_matrix(xf)
	if s is RectangleShape2D:
		_overlay.draw_rect(Rect2(-s.size / 2.0, s.size), col)
		_overlay.draw_rect(Rect2(-s.size / 2.0, s.size), SHAPE_LINE, false, 1.0 / maxf(xf.get_scale().x, 0.01))
	elif s is CircleShape2D:
		_overlay.draw_circle(Vector2.ZERO, s.radius, col)
		_overlay.draw_arc(Vector2.ZERO, s.radius, 0, TAU, 48, SHAPE_LINE, 1.0 / maxf(xf.get_scale().x, 0.01))
	elif s is CapsuleShape2D:
		var rad: float = s.radius
		var h: float = maxf(s.height / 2.0 - rad, 0.0)
		_overlay.draw_rect(Rect2(-rad, -h, rad * 2, h * 2), col)
		_overlay.draw_circle(Vector2(0, -h), rad, col)
		_overlay.draw_circle(Vector2(0, h), rad, col)
	else:
		s.draw(_overlay.get_canvas_item(), col)
	_overlay.draw_set_transform_matrix(Transform2D.IDENTITY)


func _local_bounds(n: CanvasItem) -> Rect2:
	if n is Sprite2D:
		return n.get_rect() if n.texture else Rect2(-8, -8, 16, 16)
	if n is Control:
		return Rect2(Vector2.ZERO, n.size)
	if n is CollisionShape2D and n.shape:
		var r: Rect2 = n.shape.get_rect()
		return r
	return Rect2()


func _draw_selection(n: CanvasItem) -> void:
	var xf := n.get_global_transform_with_canvas()
	var b := _local_bounds(n)
	if b.size == Vector2.ZERO and n is Node2D:
		var acc := _subtree_bounds(n)
		if acc.size != Vector2.ZERO:
			_poly_outline(Transform2D.IDENTITY, acc, Color(EsTheme.SELECT, 0.45), 1.0)
		var p := xf.origin
		_overlay.draw_circle(p, 6, Color(EsTheme.SELECT, 0.25))
		_overlay.draw_line(p - Vector2(10, 0), p + Vector2(10, 0), EsTheme.SELECT, 2)
		_overlay.draw_line(p - Vector2(0, 10), p + Vector2(0, 10), EsTheme.SELECT, 2)
	else:
		_poly_outline(xf, b, EsTheme.SELECT, 2.0)
		for c in [b.position, Vector2(b.end.x, b.position.y), b.end, Vector2(b.position.x, b.end.y)]:
			var sp: Vector2 = xf * c
			_overlay.draw_rect(Rect2(sp - Vector2(3.5, 3.5), Vector2(7, 7)), Color.WHITE)
			_overlay.draw_rect(Rect2(sp - Vector2(3.5, 3.5), Vector2(7, 7)), EsTheme.SELECT, false, 1.5)
	if n is Node2D:
		var p := xf.origin
		match tool:
			Tool.MOVE:
				_overlay.draw_line(p, p + Vector2(40, 0), AXIS_X, 2)
				_overlay.draw_line(p, p + Vector2(0, 40), AXIS_Y, 2)
				_overlay.draw_colored_polygon(PackedVector2Array([p + Vector2(48, 0), p + Vector2(38, -5), p + Vector2(38, 5)]), AXIS_X)
				_overlay.draw_colored_polygon(PackedVector2Array([p + Vector2(0, 48), p + Vector2(-5, 38), p + Vector2(5, 38)]), AXIS_Y)
			Tool.ROTATE:
				_overlay.draw_arc(p, 30, 0, TAU, 48, Color(EsTheme.SELECT, 0.8), 1.5)
			Tool.SCALE:
				_overlay.draw_line(p, p + Vector2(36, 0), AXIS_X, 2)
				_overlay.draw_line(p, p + Vector2(0, 36), AXIS_Y, 2)
				_overlay.draw_rect(Rect2(p + Vector2(34, -4), Vector2(8, 8)), AXIS_X)
				_overlay.draw_rect(Rect2(p + Vector2(-4, 34), Vector2(8, 8)), AXIS_Y)


## Screen-space bounds of everything visible under n.
func _subtree_bounds(n: Node) -> Rect2:
	var acc := Rect2()
	var first := true
	for d in ed._all_nodes(n):
		if d is CanvasItem and d != n:
			var b := _local_bounds(d)
			if b.size == Vector2.ZERO:
				continue
			var xf: Transform2D = d.get_global_transform_with_canvas()
			for c in [b.position, b.end, Vector2(b.end.x, b.position.y), Vector2(b.position.x, b.end.y)]:
				var p: Vector2 = xf * c
				if first:
					acc = Rect2(p, Vector2.ZERO)
					first = false
				else:
					acc = acc.expand(p)
	return acc


func _draw_rulers() -> void:
	var o := _overlay
	var bg := Color("#2b303b")
	o.draw_rect(Rect2(0, 0, size.x, RULER), bg)
	o.draw_rect(Rect2(0, 0, RULER, size.y), bg)
	var step := 8.0
	while step * zoom < 60.0:
		step *= 2.0
	var font := get_theme_default_font()
	var col := Color(1, 1, 1, 0.45)
	var inv := canvas_xform().affine_inverse()
	var tl: Vector2 = inv * Vector2.ZERO
	var br: Vector2 = inv * size
	var x := floorf(tl.x / step) * step
	while x <= br.x:
		var sx := x * zoom + pan.x
		if sx > RULER:
			o.draw_line(Vector2(sx, 0), Vector2(sx, RULER), col)
			o.draw_string(font, Vector2(sx + 2, 11), str(int(x)), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)
			for k in range(1, 4):
				var t := sx + step * zoom * k / 4.0
				o.draw_line(Vector2(t, RULER - 4), Vector2(t, RULER), Color(col, 0.25))
		x += step
	var y := floorf(tl.y / step) * step
	while y <= br.y:
		var sy := y * zoom + pan.y
		if sy > RULER:
			o.draw_line(Vector2(0, sy), Vector2(RULER, sy), col)
			o.draw_set_transform(Vector2(11, sy + 2), -PI / 2.0)
			o.draw_string(font, Vector2(-30, 0), str(int(y)), HORIZONTAL_ALIGNMENT_RIGHT, 28, 10, col)
			o.draw_set_transform_matrix(Transform2D.IDENTITY)
		y += step
	o.draw_rect(Rect2(0, 0, RULER, RULER), Color("#363d4a"))

#endregion


#region input

func _zoom_at(at: Vector2, factor: float) -> void:
	_set_zoom_at(at, zoom * factor)


func _set_zoom_at(at: Vector2, z: float) -> void:
	z = clampf(z, 0.05, 16.0)
	pan = at - (at - pan) * (z / zoom)
	zoom = z
	_apply_view()


func _pick(at: Vector2) -> Node:
	var r := ed.root()
	if r == null or r.get_parent() != holder:
		return null
	var nodes := ed._all_nodes(r)
	var hit: Node = null
	for i in range(nodes.size() - 1, -1, -1):
		var n := nodes[i]
		if not (n is CanvasItem) or not n.is_visible_in_tree():
			continue
		var b := _local_bounds(n)
		if b.size == Vector2.ZERO:
			continue
		if n is Control and n == r and (n as Control).size == EditorSim.GAME_SIZE:
			continue
		var local: Vector2 = (n as CanvasItem).get_global_transform_with_canvas().affine_inverse() * at
		if b.has_point(local):
			hit = n
			break
	if hit == null:
		var best := 12.0
		for n in nodes:
			if n is Node2D and n.is_visible_in_tree():
				var d: float = (n as Node2D).get_global_transform_with_canvas().origin.distance_to(at)
				if d < best:
					best = d
					hit = n
	if hit == null and r is Control:
		hit = r
	return hit


func _parent_xf(n: Node) -> Transform2D:
	var p := n.get_parent()
	while p:
		if p is CanvasItem:
			return (p as CanvasItem).get_global_transform_with_canvas()
		if p is CanvasLayer:
			return (p as CanvasLayer).get_final_transform()
		p = p.get_parent()
	return canvas_xform()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			grab_focus()
		match mb.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if mb.pressed:
					_zoom_at(mb.position, 1.1 if not mb.ctrl_pressed else 1.02)
				accept_event()
			MOUSE_BUTTON_WHEEL_DOWN:
				if mb.pressed:
					_zoom_at(mb.position, 1.0 / 1.1 if not mb.ctrl_pressed else 1.0 / 1.02)
				accept_event()
			MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT:
				_drag = "pan" if mb.pressed else ""
				_drag_mouse = mb.position
				accept_event()
			MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_press(mb.position, mb)
				else:
					_drag = ""
					_drag_node = null
				accept_event()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _drag == "pan":
			pan += mm.relative
			_apply_view()
		elif _drag != "" and is_instance_valid(_drag_node):
			_drag_to(mm.position)
	elif event is InputEventPanGesture:
		pan -= (event as InputEventPanGesture).delta * 12.0
		_apply_view()
		accept_event()
	elif event is InputEventMagnifyGesture:
		_zoom_at((event as InputEventMagnifyGesture).position, (event as InputEventMagnifyGesture).factor)
		accept_event()
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.keycode == KEY_SPACE:
			_space = k.pressed
			accept_event()
			return
		if not k.pressed or k.is_command_or_control_pressed():
			return
		match k.keycode:
			KEY_Q:
				_set_tool(Tool.SELECT)
			KEY_W:
				_set_tool(Tool.MOVE)
			KEY_E:
				_set_tool(Tool.ROTATE)
			KEY_S:
				_set_tool(Tool.SCALE)
			KEY_F:
				frame_game()
			KEY_DELETE, KEY_BACKSPACE:
				if ed.selected():
					ed.delete_node(ed.selected())
			KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
				var s := ed.selected()
				if s is Node2D or s is Control:
					var d := Vector2(int(k.keycode == KEY_RIGHT) - int(k.keycode == KEY_LEFT), int(k.keycode == KEY_DOWN) - int(k.keycode == KEY_UP))
					ed.apply_prop(s, "position", s.position + d * (8.0 if k.shift_pressed else 1.0), "nudge")
			_:
				return
		accept_event()


func _press(at: Vector2, mb: InputEventMouseButton) -> void:
	if _space:
		_drag = "pan"
		_drag_mouse = at
		return
	var sel := ed.selected()
	var picked := _pick(at)
	var target: Node = sel
	if tool == Tool.SELECT or sel == null or not (sel is CanvasItem):
		if picked != null and not mb.alt_pressed:
			ed.select_node(picked)
			target = ed.selected()
		elif picked == null:
			ed.select_node(null)
			return
	if not (target is Node2D or target is Control) or target == null:
		return
	_drag_node = target
	_drag_mouse = at
	_drag_moved = false
	match tool:
		Tool.ROTATE:
			_drag = "rotate"
			_drag_start = target.rotation
		Tool.SCALE:
			_drag = "scale"
			_drag_start = target.scale
		_:
			_drag = "move"
			_drag_start = target.position


func _drag_to(at: Vector2) -> void:
	var n := _drag_node
	if at.distance_to(_drag_mouse) < 3 and not _drag_moved:
		return
	_drag_moved = true
	var key := "drag%d" % n.get_instance_id()
	match _drag:
		"move":
			var pxf := _parent_xf(n)
			var delta: Vector2 = pxf.affine_inverse().basis_xform(at - _drag_mouse)
			var p: Vector2 = _drag_start + delta
			if snap:
				p = p.snapped(Vector2(8, 8))
			else:
				p = p.round()
			ed.apply_prop(n, "position", p, key)
		"rotate":
			var c: Vector2 = (n as CanvasItem).get_global_transform_with_canvas().origin
			var a := (at - c).angle() - (_drag_mouse - c).angle()
			var rot: float = _drag_start + a
			if snap:
				rot = snappedf(rot, deg_to_rad(15))
			ed.apply_prop(n, "rotation", rot, key)
		"scale":
			var c: Vector2 = (n as CanvasItem).get_global_transform_with_canvas().origin
			var d0 := maxf((_drag_mouse - c).length(), 4.0)
			var f := (at - c).length() / d0
			var s: Vector2 = _drag_start * f
			if snap:
				s = s.snapped(Vector2(0.1, 0.1))
			ed.apply_prop(n, "scale", s, key)


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type") == "files" and ed.root() != null


func _drop_data(at: Vector2, data: Variant) -> void:
	for f in data.files:
		var file: String = f
		var picked := _pick(at)
		if ed.is_texture_file(file) and picked is Sprite2D:
			ed.apply_prop(picked, "texture", file)
			ed.select_node(picked)
			continue
		var parent: Node = ed.selected() if ed.selected() else ed.root()
		if ed.file_slot(parent, file) == "" and (parent is Sprite2D or parent is CollisionShape2D):
			parent = ed.root()
		ed._drop_file(file, parent, (canvas_xform().affine_inverse() * at).round())

#endregion
