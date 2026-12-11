class_name EsViewport3D
extends Control
## The 3D workspace: orbit camera, grid + axes, click to select, drag on the ground plane, shape/camera/light gizmos.

const SHAPE_COL := Color(0.25, 0.8, 0.95, 0.9)
const CAM_COL := Color("#c38bff")
const LIGHT_COL := Color("#ffd966")

var ed: EditorSim
## The edited 3D scene lives under this (never rendered directly; the view shares its World3D).
var holder: Node3D
var target := Vector3.ZERO
var yaw := -0.75
var pitch := -0.55
var dist := 12.0
var snap := false

var _world := World3D.new()
var _holder_vp: SubViewport
var _view_vp: SubViewport
var _container: SubViewportContainer
var _overlay: Control
var _cam: Camera3D
var _sun: DirectionalLight3D
var _preview_env: Environment
var _lines: MeshInstance3D
var _imesh := ImmediateMesh.new()
var _drag := ""
var _drag_node: Node3D
var _drag_plane: Plane
var _drag_hit0 := Vector3.ZERO
var _drag_start := Vector3.ZERO
var _drag_mouse := Vector2.ZERO
var _drag_moved := false


func _init() -> void:
	clip_contents = true
	focus_mode = Control.FOCUS_CLICK
	mouse_filter = Control.MOUSE_FILTER_STOP
	_holder_vp = SubViewport.new()
	_holder_vp.size = Vector2i(2, 2)
	_holder_vp.world_3d = _world
	_holder_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_holder_vp.gui_disable_input = true
	_holder_vp.audio_listener_enable_3d = false
	add_child(_holder_vp)
	holder = Node3D.new()
	holder.name = "EditRoot3D"
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	_holder_vp.add_child(holder)

	_container = SubViewportContainer.new()
	_container.stretch = true
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)
	_view_vp = SubViewport.new()
	_view_vp.world_3d = _world
	_view_vp.gui_disable_input = true
	_view_vp.msaa_3d = Viewport.MSAA_2X
	_view_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_container.add_child(_view_vp)
	_cam = Camera3D.new()
	_cam.fov = 70
	_cam.far = 2000
	_view_vp.add_child(_cam)
	_cam.current = true
	_preview_env = Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#385d8a")
	sky_mat.sky_horizon_color = Color("#8a9bb0")
	sky_mat.ground_horizon_color = Color("#8a9bb0")
	sky_mat.ground_bottom_color = Color("#2a2d33")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	_preview_env.background_mode = Environment.BG_SKY
	_preview_env.sky = sky
	_preview_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_preview_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-55, 35, 0)
	_sun.shadow_enabled = true
	_view_vp.add_child(_sun)
	_view_vp.add_child(_make_grid())
	_lines = MeshInstance3D.new()
	_lines.mesh = _imesh
	_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.vertex_color_use_as_albedo = true
	lm.no_depth_test = true
	lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lm.render_priority = 10
	_lines.material_override = lm
	_view_vp.add_child(_lines)

	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	_update_cam()


func _make_grid() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	var n := 50
	for i in range(-n, n + 1):
		var c := Color(1, 1, 1, 0.07) if i % 10 != 0 else Color(1, 1, 1, 0.16)
		if i == 0:
			continue
		st.set_color(c)
		st.add_vertex(Vector3(i, 0, -n))
		st.set_color(c)
		st.add_vertex(Vector3(i, 0, n))
		st.set_color(c)
		st.add_vertex(Vector3(-n, 0, i))
		st.set_color(c)
		st.add_vertex(Vector3(n, 0, i))
	for a in [[Vector3(-n * 4, 0, 0), Vector3(n * 4, 0, 0), Color("#ff5f6b")], [Vector3(0, 0, -n * 4), Vector3(0, 0, n * 4), Color("#5f9bff")], [Vector3(0, -n * 4, 0), Vector3(0, n * 4, 0), Color(Color("#7ce05a"), 0.5)]]:
		st.set_color(a[2])
		st.add_vertex(a[0])
		st.set_color(a[2])
		st.add_vertex(a[1])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = m
	return mi


func build_toolbar() -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", EsTheme.sb(EsTheme.BASE, 0, 3.0))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	p.add_child(h)
	var sel := Button.new()
	sel.icon = EsIcons.get_icon("ToolSelect")
	sel.tooltip_text = "Select Mode: click to select, drag the selected node to move it on the ground."
	sel.theme_type_variation = "FlatButton"
	sel.toggle_mode = true
	sel.button_pressed = true
	sel.focus_mode = Control.FOCUS_NONE
	h.add_child(sel)
	var sn := Button.new()
	sn.icon = EsIcons.get_icon("Snap")
	sn.tooltip_text = "Use Snap (0.5 m)"
	sn.theme_type_variation = "FlatButton"
	sn.toggle_mode = true
	sn.focus_mode = Control.FOCUS_NONE
	sn.toggled.connect(func(on: bool) -> void: snap = on)
	h.add_child(sn)
	h.add_child(VSeparator.new())
	var fr := Button.new()
	fr.text = "Focus Selection"
	fr.theme_type_variation = "FlatButton"
	fr.focus_mode = Control.FOCUS_NONE
	fr.pressed.connect(focus_selection)
	h.add_child(fr)
	var hint := Label.new()
	hint.text = "  Right/Middle-drag: orbit · Shift+drag: pan · Wheel: zoom · F: focus"
	hint.add_theme_color_override("font_color", EsTheme.FONT_DIS)
	hint.add_theme_font_size_override("font_size", 12)
	hint.clip_text = true
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(hint)
	return p


func reset_view() -> void:
	target = Vector3.ZERO
	yaw = -0.75
	pitch = -0.55
	dist = 12.0
	_update_cam()


func focus_selection() -> void:
	var s := ed.selected()
	if s is Node3D and s.is_inside_tree():
		target = (s as Node3D).global_position
		var aabb := _world_aabb(s)
		dist = clampf(aabb.size.length() * 1.6, 3.0, 200.0) if aabb.size != Vector3.ZERO else 6.0
		_update_cam()


func _update_cam() -> void:
	var b := Basis.from_euler(Vector3(pitch, yaw, 0))
	_cam.transform = Transform3D(b, target + b * Vector3(0, 0, dist))
	_overlay.queue_redraw()


func refresh() -> void:
	_overlay.queue_redraw()


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	var r := ed.root()
	var has_env := false
	var has_sun := false
	if r and r.get_parent() == holder:
		for n in ed._all_nodes(r):
			if n is WorldEnvironment and n.environment:
				has_env = true
			elif n is DirectionalLight3D and n.visible:
				has_sun = true
	_cam.environment = null if has_env else _preview_env
	_sun.visible = not has_sun
	_draw_lines()
	_overlay.queue_redraw()


#region gizmos

func _line(a: Vector3, b: Vector3, c: Color) -> void:
	_imesh.surface_set_color(c)
	_imesh.surface_add_vertex(a)
	_imesh.surface_set_color(c)
	_imesh.surface_add_vertex(b)


func _box_lines(xf: Transform3D, aabb: AABB, c: Color) -> void:
	for i in 12:
		var e := _aabb_edge(aabb, i)
		_line(xf * e[0], xf * e[1], c)


func _aabb_edge(a: AABB, i: int) -> Array:
	var p := a.position
	var s := a.size
	var corners := [p, p + Vector3(s.x, 0, 0), p + Vector3(s.x, 0, s.z), p + Vector3(0, 0, s.z),
		p + Vector3(0, s.y, 0), p + Vector3(s.x, s.y, 0), p + s, p + Vector3(0, s.y, s.z)]
	var edges := [[0, 1], [1, 2], [2, 3], [3, 0], [4, 5], [5, 6], [6, 7], [7, 4], [0, 4], [1, 5], [2, 6], [3, 7]]
	return [corners[edges[i][0]], corners[edges[i][1]]]


func _circle(xf: Transform3D, center: Vector3, radius: float, axis: int, c: Color) -> void:
	var seg := 32
	for i in seg:
		var a0 := TAU * i / seg
		var a1 := TAU * (i + 1) / seg
		_line(xf * (center + _circ_pt(a0, radius, axis)), xf * (center + _circ_pt(a1, radius, axis)), c)


func _circ_pt(a: float, r: float, axis: int) -> Vector3:
	match axis:
		0:
			return Vector3(0, cos(a) * r, sin(a) * r)
		1:
			return Vector3(cos(a) * r, 0, sin(a) * r)
	return Vector3(cos(a) * r, sin(a) * r, 0)


func _draw_lines() -> void:
	_imesh.clear_surfaces()
	var r := ed.root()
	if r == null or r.get_parent() != holder:
		return
	_imesh.surface_begin(Mesh.PRIMITIVE_LINES)
	var count := 0
	for n in ed._all_nodes(r):
		if not (n is Node3D) or not n.is_visible_in_tree():
			continue
		var xf: Transform3D = n.global_transform
		if n is CollisionShape3D and n.shape:
			count += 1
			var s: Shape3D = n.shape
			if s is BoxShape3D:
				_box_lines(xf, AABB(-s.size / 2.0, s.size), SHAPE_COL)
			elif s is SphereShape3D:
				for ax in 3:
					_circle(xf, Vector3.ZERO, s.radius, ax, SHAPE_COL)
			elif s is CapsuleShape3D or s is CylinderShape3D:
				var h: float = s.height / 2.0
				var rad: float = s.radius
				var inner := h - rad if s is CapsuleShape3D else h
				_circle(xf, Vector3(0, inner, 0), rad, 1, SHAPE_COL)
				_circle(xf, Vector3(0, -inner, 0), rad, 1, SHAPE_COL)
				for k in 4:
					var a := TAU * k / 4.0
					var o := Vector3(cos(a) * rad, 0, sin(a) * rad)
					_line(xf * (o + Vector3(0, inner, 0)), xf * (o - Vector3(0, inner, 0)), SHAPE_COL)
				if s is CapsuleShape3D:
					_circle(xf, Vector3(0, inner, 0), rad, 0, SHAPE_COL)
					_circle(xf, Vector3(0, -inner, 0), rad, 0, SHAPE_COL)
					_circle(xf, Vector3(0, inner, 0), rad, 2, SHAPE_COL)
					_circle(xf, Vector3(0, -inner, 0), rad, 2, SHAPE_COL)
			else:
				var dm := s.get_debug_mesh()
				if dm:
					_box_lines(xf, dm.get_aabb(), SHAPE_COL)
		elif n is Camera3D:
			count += 1
			var d := 1.2
			var hh := tan(deg_to_rad(n.fov) / 2.0) * d
			var ww := hh * 16.0 / 9.0
			var pts := [Vector3(-ww, -hh, -d), Vector3(ww, -hh, -d), Vector3(ww, hh, -d), Vector3(-ww, hh, -d)]
			for i in 4:
				_line(xf.origin, xf * pts[i], CAM_COL)
				_line(xf * pts[i], xf * pts[(i + 1) % 4], CAM_COL)
			_line(xf * Vector3(-ww * 0.4, hh * 1.1, -d), xf * Vector3(0, hh * 1.5, -d), CAM_COL)
			_line(xf * Vector3(ww * 0.4, hh * 1.1, -d), xf * Vector3(0, hh * 1.5, -d), CAM_COL)
		elif n is DirectionalLight3D:
			count += 1
			_line(xf.origin, xf * Vector3(0, 0, -1.5), LIGHT_COL)
			_circle(xf, Vector3.ZERO, 0.3, 2, LIGHT_COL)
		elif n is OmniLight3D:
			count += 1
			_circle(Transform3D(Basis(), xf.origin), Vector3.ZERO, n.omni_range, 1, Color(LIGHT_COL, 0.35))
	var sel := ed.selected()
	if sel is Node3D and sel.is_inside_tree() and (sel == r or r.is_ancestor_of(sel)):
		var aabb := _world_aabb(sel)
		if aabb.size == Vector3.ZERO:
			aabb = AABB((sel as Node3D).global_position - Vector3.ONE * 0.25, Vector3.ONE * 0.5)
		_box_lines(Transform3D.IDENTITY, aabb.grow(0.02), EsTheme.SELECT)
		count += 1
		var o: Vector3 = (sel as Node3D).global_position
		_line(o, o + Vector3(0.8, 0, 0), Color("#ff5f6b"))
		_line(o, o + Vector3(0, 0.8, 0), Color("#7ce05a"))
		_line(o, o + Vector3(0, 0, 0.8), Color("#5f9bff"))
	if count == 0:
		_line(Vector3.ZERO, Vector3.ZERO, Color.TRANSPARENT)
	_imesh.surface_end()


func _local_aabb(n: Node3D) -> AABB:
	if n is VisualInstance3D and not (n is Light3D) and not (n is GPUParticles3D):
		return (n as VisualInstance3D).get_aabb()
	if n is CollisionShape3D and n.shape:
		var dm: ArrayMesh = n.shape.get_debug_mesh()
		return dm.get_aabb() if dm else AABB()
	return AABB()


func _world_aabb(n: Node) -> AABB:
	var acc := AABB()
	var first := true
	for d in ed._all_nodes(n):
		if d is Node3D and d.is_visible_in_tree():
			var a := _local_aabb(d)
			if a.size == Vector3.ZERO:
				continue
			var w: AABB = d.global_transform * a
			if first:
				acc = w
				first = false
			else:
				acc = acc.merge(w)
	return acc


func _draw_overlay() -> void:
	var o := _overlay
	var r := ed.root() if ed else null
	if r and r.get_parent() == holder:
		for n in ed._all_nodes(r):
			if not (n is Node3D) or not n.is_visible_in_tree():
				continue
			if n is Light3D or n is Camera3D or n is Marker3D or n is WorldEnvironment or n is AudioListener3D \
					or (n.get_class() == "Node3D") or n is Area3D or n is CharacterBody3D or n is RigidBody3D or n is StaticBody3D:
				var p: Vector3 = n.global_position
				if _cam.is_position_behind(p):
					continue
				var sp := _cam.unproject_position(p)
				if n is Light3D or n is Camera3D:
					o.draw_circle(sp, 11, Color(0, 0, 0, 0.35))
					o.draw_texture_rect(EsIcons.for_class(n.get_class()), Rect2(sp - Vector2(8, 8), Vector2(16, 16)), false)
				else:
					var c := Color(1, 1, 1, 0.4)
					o.draw_line(sp - Vector2(6, 0), sp + Vector2(6, 0), c)
					o.draw_line(sp - Vector2(0, 6), sp + Vector2(0, 6), c)
	# view label + orientation gizmo
	var font := get_theme_default_font()
	o.draw_string(font, Vector2(10, 20), "Perspective", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, 0.7))
	var c := Vector2(size.x - 50, 50)
	o.draw_circle(c, 40, Color(0, 0, 0, 0.15))
	var axes := [[Vector3.RIGHT, Color("#ff5f6b"), "X"], [Vector3.UP, Color("#7ce05a"), "Y"], [Vector3.BACK, Color("#5f9bff"), "Z"]]
	var cb := _cam.global_transform.basis.inverse()
	axes.sort_custom(func(a, b) -> bool: return (cb * a[0]).z < (cb * b[0]).z)
	for a in axes:
		var v: Vector3 = cb * a[0]
		var p := c + Vector2(v.x, -v.y) * 30
		o.draw_line(c, p, a[1], 2.0)
		o.draw_circle(p, 8, a[1])
		o.draw_string(font, p + Vector2(-4, 5), a[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0, 0, 0, 0.8))

#endregion


#region input

func _ray(at: Vector2) -> Array:
	var vp_pos := at * Vector2(_view_vp.size) / size
	return [_cam.project_ray_origin(vp_pos), _cam.project_ray_normal(vp_pos)]


func _pick(at: Vector2) -> Node:
	var r := ed.root()
	if r == null or r.get_parent() != holder:
		return null
	var ray := _ray(at)
	var best: Node = null
	var best_d := INF
	for n in ed._all_nodes(r):
		if not (n is Node3D) or not n.is_visible_in_tree():
			continue
		var a := _local_aabb(n)
		if a.size != Vector3.ZERO:
			var inv: Transform3D = (n as Node3D).global_transform.affine_inverse()
			var lo: Vector3 = inv * ray[0]
			var ld: Vector3 = (inv.basis * ray[1]).normalized()
			var hit = a.intersects_ray(lo, ld)
			if hit != null:
				var d: float = ((n as Node3D).global_transform * hit).distance_to(ray[0])
				if n is CollisionShape3D:
					d += 0.01
				if d < best_d:
					best_d = d
					best = n
	if best == null:
		var best_px := 14.0
		for n in ed._all_nodes(r):
			if n is Node3D and n.is_visible_in_tree() and not _cam.is_position_behind(n.global_position):
				var d := _cam.unproject_position(n.global_position).distance_to(at * Vector2(_view_vp.size) / size)
				if d < best_px:
					best_px = d
					best = n
	return best


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			grab_focus()
		match mb.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if mb.pressed:
					dist = maxf(dist / 1.12, 0.5)
					_update_cam()
			MOUSE_BUTTON_WHEEL_DOWN:
				if mb.pressed:
					dist = minf(dist * 1.12, 500.0)
					_update_cam()
			MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT:
				_drag = ("pan" if mb.shift_pressed else "orbit") if mb.pressed else ""
			MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_press(mb.position)
				else:
					_drag = ""
		accept_event()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		match _drag:
			"orbit":
				yaw -= mm.relative.x * 0.008
				pitch = clampf(pitch - mm.relative.y * 0.008, -1.55, 1.55)
				_update_cam()
			"pan":
				var k := dist * 0.0018
				target += (-_cam.global_transform.basis.x * mm.relative.x + _cam.global_transform.basis.y * mm.relative.y) * k
				_update_cam()
			"move":
				_drag_to(mm.position)
	elif event is InputEventPanGesture:
		var pg := event as InputEventPanGesture
		if pg.shift_pressed:
			target += (-_cam.global_transform.basis.x * pg.delta.x + _cam.global_transform.basis.y * pg.delta.y) * dist * 0.02
		else:
			yaw -= pg.delta.x * 0.05
			pitch = clampf(pitch - pg.delta.y * 0.05, -1.55, 1.55)
		_update_cam()
		accept_event()
	elif event is InputEventMagnifyGesture:
		dist = clampf(dist / (event as InputEventMagnifyGesture).factor, 0.5, 500.0)
		_update_cam()
		accept_event()
	elif event is InputEventKey and event.pressed and not event.is_command_or_control_pressed():
		match (event as InputEventKey).keycode:
			KEY_F:
				focus_selection()
			KEY_DELETE, KEY_BACKSPACE:
				if ed.selected():
					ed.delete_node(ed.selected())
			_:
				return
		accept_event()


func _press(at: Vector2) -> void:
	var picked := _pick(at)
	var prev := ed.selected()
	ed.select_node(picked)
	var sel := ed.selected()
	if sel is Node3D and sel == prev and sel != ed.root():
		_drag_node = sel
		_drag_start = (sel as Node3D).global_position
		_drag_plane = Plane(Vector3.UP, _drag_start.y)
		var ray := _ray(at)
		var h = _drag_plane.intersects_ray(ray[0], ray[1])
		if h != null:
			_drag_hit0 = h
			_drag = "move"
			_drag_mouse = at
			_drag_moved = false


func _drag_to(at: Vector2) -> void:
	if not is_instance_valid(_drag_node):
		return
	if not _drag_moved and at.distance_to(_drag_mouse) < 3:
		return
	_drag_moved = true
	var ray := _ray(at)
	var h = _drag_plane.intersects_ray(ray[0], ray[1])
	if h == null:
		return
	var p: Vector3 = _drag_start + (h - _drag_hit0)
	if snap:
		p = Vector3(snappedf(p.x, 0.5), p.y, snappedf(p.z, 0.5))
	var parent := _drag_node.get_parent()
	var local := p
	if parent is Node3D:
		local = (parent as Node3D).global_transform.affine_inverse() * p
	ed.apply_prop(_drag_node, "position", local, "drag3d%d" % _drag_node.get_instance_id())


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type") == "files" and ed.root() != null


func _drop_data(at: Vector2, data: Variant) -> void:
	var ray := _ray(at)
	var h = Plane(Vector3.UP, 0).intersects_ray(ray[0], ray[1])
	var pos: Vector3 = h if h != null else Vector3.ZERO
	for f in data.files:
		if String(f).ends_with(".tscn"):
			ed._drop_file(f, ed.root(), pos)

#endregion
