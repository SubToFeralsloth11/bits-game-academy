class_name EsInspector
extends VBoxContainer
## Inspector dock: curated, Godot-like property sections for the selected node.

const SPECS := {
	"CanvasItem": ["@Visibility", ["visible", "bool"], ["modulate", "color"], ["self_modulate", "color"], "@Ordering", ["z_index", "int"]],
	"Node2D": ["@Transform", ["position", "vec2"], ["rotation_degrees", "float", "Rotation", "°"], ["scale", "vec2"], ["skew", "float"]],
	"Sprite2D": [["texture", "tex"], "@Offset", ["centered", "bool"], ["offset", "vec2"], ["flip_h", "bool"], ["flip_v", "bool"],
		"@Animation", ["hframes", "int"], ["vframes", "int"], ["frame", "int"]],
	"CollisionShape2D": [["shape", "shape2d"], ["disabled", "bool"], ["one_way_collision", "bool"]],
	"CollisionObject2D": ["@Collision", ["collision_layer", "layers", "Layer"], ["collision_mask", "layers", "Mask"]],
	"CharacterBody2D": [["motion_mode", "enum", "Motion Mode", ["Grounded", "Floating"]], ["up_direction", "vec2"], ["velocity", "vec2"],
		"@Floor", ["floor_stop_on_slope", "bool", "Stop on Slope"], ["floor_snap_length", "float", "Snap Length", "px"]],
	"RigidBody2D": [["mass", "float", "Mass", "kg"], ["gravity_scale", "float"], ["lock_rotation", "bool"], ["freeze", "bool"],
		"@Solver", ["contact_monitor", "bool"], ["max_contacts_reported", "int"], "@Linear", ["linear_velocity", "vec2", "Velocity"]],
	"StaticBody2D": [["constant_linear_velocity", "vec2"]],
	"Area2D": [["monitoring", "bool"], ["monitorable", "bool"], ["priority", "int"]],
	"Camera2D": [["offset", "vec2"], ["anchor_mode", "enum", "Anchor Mode", ["Fixed TopLeft", "Drag Center"]], ["enabled", "bool"], ["zoom", "vec2"],
		"@Limit", ["limit_left", "int", "Left"], ["limit_top", "int", "Top"], ["limit_right", "int", "Right"], ["limit_bottom", "int", "Bottom"],
		"@Position Smoothing", ["position_smoothing_enabled", "bool", "Enabled"], ["position_smoothing_speed", "float", "Speed"]],
	"Timer": [["process_callback", "enum", "Process Callback", ["Physics", "Idle"]], ["wait_time", "float", "Wait Time", "s"], ["one_shot", "bool"], ["autostart", "bool"]],
	"Control": ["@Layout", ["position", "vec2"], ["size", "vec2"], ["rotation_degrees", "float", "Rotation", "°"], ["scale", "vec2"], ["pivot_offset", "vec2"],
		"@Mouse", ["mouse_filter", "enum", "Filter", ["Stop", "Pass", "Ignore"]]],
	"Label": [["text", "text"], ["horizontal_alignment", "enum", "Horizontal Alignment", ["Left", "Center", "Right", "Fill"]],
		["vertical_alignment", "enum", "Vertical Alignment", ["Top", "Center", "Bottom", "Fill"]],
		["autowrap_mode", "enum", "Autowrap Mode", ["Off", "Arbitrary", "Word", "Word (Smart)"]], ["uppercase", "bool"],
		"@Theme Overrides", ["font_color", "font_color", "Font Color"], ["font_size", "font_size", "Font Size"]],
	"BaseButton": [["disabled", "bool"], ["toggle_mode", "bool"]],
	"Button": [["text", "str"], ["icon", "tex"], ["flat", "bool"], "@Theme Overrides", ["font_color", "font_color", "Font Color"], ["font_size", "font_size", "Font Size"]],
	"ColorRect": [["color", "color"]],
	"CanvasLayer": [["layer", "int"], ["visible", "bool"], "@Transform", ["offset", "vec2"], ["scale", "vec2"]],
	"AudioStreamPlayer": [["stream", "stream"], ["volume_db", "float", "Volume dB", "dB"], ["pitch_scale", "float"], ["autoplay", "bool"]],
	"Marker2D": [["gizmo_extents", "float"]],
	"CPUParticles2D": [["emitting", "bool"], ["amount", "int"], "@Time", ["lifetime", "float", "Lifetime", "s"], ["one_shot", "bool"],
		["explosiveness", "float"], ["randomness", "float"], "@Drawing", ["texture", "tex"], "@Direction", ["direction", "vec2"], ["spread", "float", "Spread", "°"],
		"@Gravity", ["gravity", "vec2"], "@Initial Velocity", ["initial_velocity_min", "float", "Velocity Min"], ["initial_velocity_max", "float", "Velocity Max"],
		"@Scale", ["scale_amount_min", "float", "Scale Amount Min"], ["scale_amount_max", "float", "Scale Amount Max"], "@Color", ["color", "color"]],
	"AnimationPlayer": [["speed_scale", "float"]],
	"Node3D": ["@Transform", ["position", "vec3"], ["rotation_degrees", "vec3", "Rotation"], ["scale", "vec3"], "@Visibility", ["visible", "bool"]],
	"MeshInstance3D": [["mesh", "mesh"], "@Surface Material", ["color", "matcolor", "Albedo Color"]],
	"GeometryInstance3D": ["@Geometry", ["cast_shadow", "enum", "Cast Shadow", ["Off", "On", "Double-Sided", "Shadows Only"]]],
	"CSGShape3D": [["operation", "enum", "Operation", ["Union", "Intersection", "Subtraction"]], ["use_collision", "bool"], "@Material", ["color", "matcolor", "Albedo Color"]],
	"CSGBox3D": [["size", "vec3"]],
	"CSGSphere3D": [["radius", "float", "Radius", "m"], ["radial_segments", "int"], ["rings", "int"], ["smooth_faces", "bool"]],
	"CSGCylinder3D": [["radius", "float", "Radius", "m"], ["height", "float", "Height", "m"], ["sides", "int"], ["cone", "bool"]],
	"Camera3D": [["current", "bool"], ["projection", "enum", "Projection", ["Perspective", "Orthogonal", "Frustum"]], ["fov", "float", "FOV", "°"],
		["size", "float"], ["near", "float", "Near", "m"], ["far", "float", "Far", "m"]],
	"Light3D": ["@Light", ["light_color", "color", "Color"], ["light_energy", "float", "Energy"], "@Shadow", ["shadow_enabled", "bool", "Enabled"]],
	"OmniLight3D": [["omni_range", "float", "Range", "m"], ["omni_attenuation", "float", "Attenuation"]],
	"WorldEnvironment": [["environment", "env"]],
	"CollisionShape3D": [["shape", "shape3d"], ["disabled", "bool"]],
	"CollisionObject3D": ["@Collision", ["collision_layer", "layers", "Layer"], ["collision_mask", "layers", "Mask"]],
	"CharacterBody3D": [["motion_mode", "enum", "Motion Mode", ["Grounded", "Floating"]], ["velocity", "vec3"]],
	"RigidBody3D": [["mass", "float", "Mass", "kg"], ["gravity_scale", "float"], ["lock_rotation", "bool"], ["freeze", "bool"],
		"@Solver", ["contact_monitor", "bool"], ["max_contacts_reported", "int"], "@Linear", ["linear_velocity", "vec3", "Velocity"]],
	"StaticBody3D": [["constant_linear_velocity", "vec3"]],
	"Area3D": [["monitoring", "bool"], ["monitorable", "bool"], ["priority", "int"]],
	"Label3D": [["text", "text"], ["font_size", "int"], ["outline_size", "int"], ["pixel_size", "float"], ["modulate", "color"],
		["billboard", "enum", "Billboard", ["Disabled", "Enabled", "Y-Billboard"]], ["no_depth_test", "bool"]],
	"Marker3D": [["gizmo_extents", "float"]],
}

const SHAPES_2D := ["RectangleShape2D", "CircleShape2D", "CapsuleShape2D"]
const SHAPES_3D := ["BoxShape3D", "SphereShape3D", "CapsuleShape3D", "CylinderShape3D"]
const MESHES := ["BoxMesh", "SphereMesh", "CylinderMesh", "CapsuleMesh", "PlaneMesh", "PrismMesh", "TorusMesh"]
const SUB_PROPS := {
	"RectangleShape2D": [["size", "vec2"]],
	"CircleShape2D": [["radius", "float"]],
	"CapsuleShape2D": [["radius", "float"], ["height", "float"]],
	"BoxShape3D": [["size", "vec3"]],
	"SphereShape3D": [["radius", "float"]],
	"CapsuleShape3D": [["radius", "float"], ["height", "float"]],
	"CylinderShape3D": [["radius", "float"], ["height", "float"]],
	"BoxMesh": [["size", "vec3"]],
	"SphereMesh": [["radius", "float"], ["height", "float"]],
	"CylinderMesh": [["top_radius", "float"], ["bottom_radius", "float"], ["height", "float"]],
	"CapsuleMesh": [["radius", "float"], ["height", "float"]],
	"PlaneMesh": [["size", "vec2"]],
	"PrismMesh": [["size", "vec3"]],
	"TorusMesh": [["inner_radius", "float"], ["outer_radius", "float"]],
}

var ed: EditorSim
var _node: Node
var _sig := ""
var _updaters: Array[Callable] = []
var _header: HBoxContainer
var _filter: LineEdit
var _scroll: ScrollContainer
var _box: VBoxContainer
var _closed_groups: Dictionary = {}
var _cur_box: VBoxContainer
var _cur_group := ""


func _init() -> void:
	add_theme_constant_override("separation", 4)
	_header = HBoxContainer.new()
	add_child(_header)
	_filter = LineEdit.new()
	_filter.placeholder_text = "Filter Properties"
	_filter.right_icon = EsIcons.get_icon("Search")
	_filter.clear_button_enabled = true
	_filter.text_changed.connect(func(_t: String) -> void:
		_sig = ""
		refresh())
	add_child(_filter)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 2)
	_scroll.add_child(_box)


func _signature(n: Node) -> String:
	if n == null:
		return "none"
	var s := "%d|%s|%s|%s" % [n.get_instance_id(), n.get_class(), ed.script_path_of(n), _filter.text]
	for p in ["shape", "mesh", "environment"]:
		if p in n:
			var r = n.get(p)
			s += "|" + (r.get_class() if r else "-")
	return s


func refresh() -> void:
	var n := ed.selected()
	var sig := _signature(n)
	if n == _node and sig == _sig:
		for u in _updaters:
			u.call()
		return
	_node = n
	_sig = sig
	_rebuild()


func _rebuild() -> void:
	var keep_scroll := _scroll.scroll_vertical
	for c in _header.get_children():
		c.queue_free()
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	_updaters.clear()
	var n := _node
	if n == null:
		var l := Label.new()
		l.text = "Select a node in the Scene dock\nto see and edit its properties."
		l.add_theme_color_override("font_color", EsTheme.FONT_DIM)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_box.add_child(l)
		return
	var ic := TextureRect.new()
	ic.texture = EsIcons.for_class(n.get_class())
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_header.add_child(ic)
	var nl := Label.new()
	nl.text = n.name
	nl.add_theme_color_override("font_color", EsTheme.FONT_HL)
	_header.add_child(nl)
	var cl := Label.new()
	cl.text = "(%s)" % n.get_class()
	cl.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cl.clip_text = true
	_header.add_child(cl)
	if ed.is_instance_root(n):
		var ib := Button.new()
		ib.icon = EsIcons.get_icon("PackedScene")
		ib.theme_type_variation = "FlatButton"
		ib.tooltip_text = "Instance of res://%s — click to open it." % n.get_meta(EditorSim.META_INSTANCE)
		ib.focus_mode = Control.FOCUS_NONE
		ib.pressed.connect(func() -> void: ed.open_scene(n.get_meta(EditorSim.META_INSTANCE)))
		_header.add_child(ib)
	# class chain, most derived first
	var chain: Array[String] = []
	var c := n.get_class()
	while c != "" and c != "Object":
		chain.append(c)
		c = ClassDB.get_parent_class(c)
	for cls in chain:
		var spec: Array = SPECS.get(cls, [])
		if spec.is_empty() and ed.free_mode and cls != "Node":
			spec = _generic_spec(cls)
		if spec.is_empty() and cls != "Node":
			continue
		_category(cls)
		for e in spec:
			if e is String:
				_group(e.substr(1))
			else:
				_prop_row(n, e)
		if cls == "Node":
			_script_row(n)
	_scroll.set_deferred("scroll_vertical", keep_scroll)


func _generic_spec(cls: String) -> Array:
	var out := []
	for p in ClassDB.class_get_property_list(cls, true):
		if not (p.usage & PROPERTY_USAGE_EDITOR) or p.name.begins_with("_"):
			continue
		match p.type:
			TYPE_BOOL:
				out.append([p.name, "bool"])
			TYPE_INT:
				if p.hint == PROPERTY_HINT_ENUM:
					var items := []
					for s in String(p.hint_string).split(","):
						items.append(s.split(":")[0])
					out.append([p.name, "enum", p.name.capitalize(), items])
				elif p.hint != PROPERTY_HINT_FLAGS and p.hint != PROPERTY_HINT_LAYERS_2D_PHYSICS:
					out.append([p.name, "int"])
			TYPE_FLOAT:
				out.append([p.name, "float"])
			TYPE_STRING:
				out.append([p.name, "str"])
			TYPE_VECTOR2:
				out.append([p.name, "vec2"])
			TYPE_VECTOR3:
				out.append([p.name, "vec3"])
			TYPE_COLOR:
				out.append([p.name, "color"])
	return out


func _category(cls: String) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", EsTheme.sb(Color("#414a5a"), 3, 4.0))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(h)
	var ic := TextureRect.new()
	ic.texture = EsIcons.for_class(cls)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	h.add_child(ic)
	var l := Label.new()
	l.text = cls
	l.add_theme_color_override("font_color", EsTheme.FONT_HL)
	h.add_child(l)
	_box.add_child(p)
	_cur_box = VBoxContainer.new()
	_cur_box.add_theme_constant_override("separation", 2)
	_box.add_child(_cur_box)
	_cur_group = cls


func _group(title: String) -> void:
	var key := _cur_group.get_slice("/", 0) + "/" + title
	var b := Button.new()
	b.text = title
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.theme_type_variation = "FlatButton"
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_color_override("font_color", EsTheme.FONT)
	var open: bool = not _closed_groups.get(key, false)
	b.icon = EsIcons.get_icon("ArrowDown" if open else "ArrowRight")
	var parent_box := _box
	parent_box.add_child(b)
	var gb := VBoxContainer.new()
	gb.add_theme_constant_override("separation", 2)
	gb.visible = open
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 10)
	m.add_child(gb)
	parent_box.add_child(m)
	b.pressed.connect(func() -> void:
		gb.visible = not gb.visible
		_closed_groups[key] = not gb.visible
		b.icon = EsIcons.get_icon("ArrowDown" if gb.visible else "ArrowRight"))
	_cur_box = gb


func _label(text: String, tip: String) -> Label:
	var l := Label.new()
	l.text = text
	l.tooltip_text = tip
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	l.clip_text = true
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_stretch_ratio = 0.8
	l.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	return l


func _add_row(label: String, tip: String, editor: Control) -> void:
	var f := _filter.text.strip_edges().to_lower()
	if f != "" and not label.to_lower().contains(f) and not tip.to_lower().contains(f):
		return
	var h := HBoxContainer.new()
	h.add_child(_label(label, tip))
	editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(editor)
	_cur_box.add_child(h)


func _prop_row(n: Node, e: Array) -> void:
	var prop: String = e[0]
	var kind: String = e[1]
	var label: String = e[2] if e.size() > 2 else prop.capitalize()
	var extra = e[3] if e.size() > 3 else null
	if not (prop in n) and kind not in ["matcolor", "font_size", "font_color"]:
		return
	var ed_ctrl := _make_editor(n, prop, kind, extra)
	if ed_ctrl:
		_add_row(label, prop, ed_ctrl)
	if kind in ["shape2d", "shape3d", "mesh"]:
		var res = n.get(prop)
		if res:
			for sp in SUB_PROPS.get(res.get_class(), []):
				var sub := _make_editor(n, prop + ":" + sp[0], sp[1], null)
				if sub:
					_add_row("    " + String(sp[0]).capitalize(), prop + ":" + sp[0], sub)
	elif kind == "env":
		var env: Environment = n.get(prop)
		if env:
			var subs := [["environment:background_mode", "enum", "Background", ["Clear Color", "Custom Color", "Sky", "Canvas", "Keep", "Camera Feed"]],
				["environment:ambient_light_energy", "float", "Ambient Energy"], ["environment:fog_enabled", "bool", "Fog"],
				["environment:fog_density", "float", "Fog Density"], ["environment:glow_enabled", "bool", "Glow"],
				["environment:tonemap_exposure", "float", "Exposure"]]
			if env.sky and env.sky.sky_material is ProceduralSkyMaterial:
				subs.insert(1, ["environment:sky:sky_material:sky_top_color", "color", "Sky Top Color"])
				subs.insert(2, ["environment:sky:sky_material:sky_horizon_color", "color", "Sky Horizon Color"])
			for s in subs:
				var sub := _make_editor(n, s[0], s[1], s[3] if s.size() > 3 else null)
				_add_row("    " + s[2], s[0], sub)


func _pget(n: Node, prop: String):
	if prop.contains(":"):
		return n.get_indexed(NodePath(prop))
	return n.get(prop)


func _pset(n: Node, prop: String, v) -> void:
	if is_instance_valid(n):
		ed.apply_prop(n, prop, v, "insp:%d:%s" % [n.get_instance_id(), prop])


func _spin(is_int: bool, suffix := "") -> SpinBox:
	var s := SpinBox.new()
	s.allow_greater = true
	s.allow_lesser = true
	s.min_value = -1e9
	s.max_value = 1e9
	s.step = 1.0 if is_int else 0.001
	s.custom_arrow_step = 1.0
	s.suffix = suffix
	s.select_all_on_focus = true
	s.update_on_text_changed = false
	s.custom_minimum_size.x = 60
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return s


func _make_editor(n: Node, prop: String, kind: String, extra) -> Control:
	match kind:
		"bool":
			var cb := CheckBox.new()
			cb.text = "On"
			cb.focus_mode = Control.FOCUS_NONE
			var upd := func() -> void:
				if is_instance_valid(n):
					cb.set_pressed_no_signal(bool(_pget(n, prop)))
			upd.call()
			_updaters.append(upd)
			cb.toggled.connect(func(on: bool) -> void: _pset(n, prop, on))
			return cb
		"int", "float":
			var s := _spin(kind == "int", (" " + extra) if extra is String else "")
			var upd := func() -> void:
				if is_instance_valid(n) and not s.get_line_edit().has_focus():
					s.set_value_no_signal(float(_pget(n, prop)))
			upd.call()
			_updaters.append(upd)
			s.value_changed.connect(func(v: float) -> void: _pset(n, prop, int(v) if kind == "int" else v))
			return s
		"vec2", "vec3":
			var dims := 2 if kind == "vec2" else 3
			var box: BoxContainer = HBoxContainer.new() if dims == 2 else VBoxContainer.new()
			box.add_theme_constant_override("separation", 2)
			var spins: Array[SpinBox] = []
			var axes := ["x", "y", "z"]
			var cols := [Color("#ff7a8a"), Color("#8ee07a"), Color("#7aa8ff")]
			for i in dims:
				var h := HBoxContainer.new()
				h.add_theme_constant_override("separation", 1)
				h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var l := Label.new()
				l.text = axes[i]
				l.add_theme_color_override("font_color", cols[i])
				h.add_child(l)
				var s := _spin(false)
				h.add_child(s)
				box.add_child(h)
				spins.append(s)
			var upd := func() -> void:
				if not is_instance_valid(n):
					return
				var v = _pget(n, prop)
				for i in dims:
					if not spins[i].get_line_edit().has_focus():
						spins[i].set_value_no_signal(v[i])
			upd.call()
			_updaters.append(upd)
			for i in dims:
				var idx := i
				spins[i].value_changed.connect(func(val: float) -> void:
					var v = _pget(n, prop)
					v[idx] = val
					_pset(n, prop, v))
			return box
		"color", "matcolor", "font_color":
			var cp := ColorPickerButton.new()
			cp.custom_minimum_size = Vector2(60, 26)
			cp.edit_alpha = true
			var getter := func() -> Color:
				if kind == "matcolor":
					var mat = n.get("material_override") if n is MeshInstance3D else n.get("material")
					return mat.albedo_color if mat is BaseMaterial3D else Color.WHITE
				if kind == "font_color":
					return (n as Control).get_theme_color("font_color")
				return _pget(n, prop)
			var upd := func() -> void:
				if is_instance_valid(n) and not cp.get_popup().visible:
					cp.color = getter.call()
			upd.call()
			_updaters.append(upd)
			cp.color_changed.connect(func(c: Color) -> void: _pset(n, "color" if kind == "matcolor" else prop, c))
			return cp
		"font_size":
			var s := _spin(true)
			var upd := func() -> void:
				if is_instance_valid(n) and not s.get_line_edit().has_focus():
					s.set_value_no_signal((n as Control).get_theme_font_size("font_size"))
			upd.call()
			_updaters.append(upd)
			s.value_changed.connect(func(v: float) -> void: _pset(n, "font_size", int(v)))
			return s
		"str":
			var le := LineEdit.new()
			var upd := func() -> void:
				if is_instance_valid(n) and not le.has_focus():
					le.text = str(_pget(n, prop))
			upd.call()
			_updaters.append(upd)
			le.text_changed.connect(func(t: String) -> void: _pset(n, prop, t))
			return le
		"text":
			var te := TextEdit.new()
			te.custom_minimum_size.y = 56
			te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
			var upd := func() -> void:
				if is_instance_valid(n) and not te.has_focus():
					te.text = str(_pget(n, prop))
			upd.call()
			_updaters.append(upd)
			te.text_changed.connect(func() -> void: _pset(n, prop, te.text))
			return te
		"enum":
			var ob := OptionButton.new()
			ob.focus_mode = Control.FOCUS_NONE
			ob.clip_text = true
			for it in extra:
				ob.add_item(it)
			var upd := func() -> void:
				if is_instance_valid(n):
					ob.select(clampi(int(_pget(n, prop)), 0, ob.item_count - 1))
			upd.call()
			_updaters.append(upd)
			ob.item_selected.connect(func(i: int) -> void: _pset(n, prop, i))
			return ob
		"layers":
			var g := GridContainer.new()
			g.columns = 8
			g.add_theme_constant_override("h_separation", 1)
			g.add_theme_constant_override("v_separation", 1)
			var btns: Array[Button] = []
			for i in 16:
				var b := Button.new()
				b.text = str(i + 1)
				b.toggle_mode = true
				b.focus_mode = Control.FOCUS_NONE
				b.custom_minimum_size = Vector2(18, 18)
				b.add_theme_font_size_override("font_size", 10)
				b.add_theme_stylebox_override("normal", EsTheme.sb(Color("#2a2f38"), 2, 1.0))
				b.add_theme_stylebox_override("pressed", EsTheme.sb(EsTheme.ACCENT, 2, 1.0))
				b.add_theme_stylebox_override("hover_pressed", EsTheme.sb(EsTheme.ACCENT.lightened(0.15), 2, 1.0))
				b.add_theme_color_override("font_pressed_color", Color.WHITE)
				b.tooltip_text = "Layer %d" % (i + 1)
				var bit := i
				b.toggled.connect(func(on: bool) -> void:
					var v := int(_pget(n, prop))
					v = (v | (1 << bit)) if on else (v & ~(1 << bit))
					_pset(n, prop, v))
				g.add_child(b)
				btns.append(b)
			var upd := func() -> void:
				if is_instance_valid(n):
					var v := int(_pget(n, prop))
					for i in 16:
						btns[i].set_pressed_no_signal(v & (1 << i) != 0)
			upd.call()
			_updaters.append(upd)
			return g
		"tex", "stream":
			return _resource_picker(n, prop, kind)
		"shape2d", "shape3d", "mesh":
			var kinds: Array = SHAPES_2D if kind == "shape2d" else (SHAPES_3D if kind == "shape3d" else MESHES)
			var mb := MenuButton.new()
			mb.flat = false
			mb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			mb.clip_text = true
			mb.add_theme_stylebox_override("normal", EsTheme.sb(EsTheme.DARK3, 3, 6.0))
			var cur = n.get(prop)
			mb.text = cur.get_class() if cur else "<empty>"
			if cur:
				mb.icon = EsIcons.get_icon("CollisionShape2D" if kind == "shape2d" else "MeshInstance3D")
			var pop := mb.get_popup()
			for i in kinds.size():
				pop.add_item("New " + kinds[i], i)
			pop.add_separator()
			pop.add_item("Clear", 100)
			pop.id_pressed.connect(func(id: int) -> void:
				if id == 100:
					ed.apply_prop(n, prop, null)
				else:
					ed.apply_prop(n, prop, ClassDB.instantiate(kinds[id])))
			return mb
		"env":
			var b := Button.new()
			var cur = n.get(prop)
			b.text = "Environment" if cur else "<empty> (click: New Environment)"
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.pressed.connect(func() -> void:
				if n.get(prop) == null:
					ed.apply_prop(n, prop, ed._default_environment()))
			return b
	return null


func _resource_picker(n: Node, prop: String, kind: String) -> Control:
	var b := Button.new()
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.expand_icon = false
	b.custom_minimum_size.y = 34
	b.add_theme_stylebox_override("normal", EsTheme.sb(EsTheme.DARK3, 3, 6.0, Color(1, 1, 1, 0.08), 1))
	b.add_theme_constant_override("icon_max_width", 28)
	b.tooltip_text = "Click to pick a file, or drag one here from the FileSystem dock."
	var upd := func() -> void:
		if not is_instance_valid(n):
			return
		var r = n.get(prop)
		if r is Resource and r.resource_path != "":
			b.text = r.resource_path.get_file()
			b.icon = r if r is Texture2D else EsIcons.get_icon("Audio")
		elif r:
			b.text = r.get_class()
			b.icon = null
		else:
			b.text = "<empty>"
			b.icon = null
	upd.call()
	_updaters.append(upd)
	var pop := PopupMenu.new()
	b.add_child(pop)
	var files := []
	b.pressed.connect(func() -> void:
		pop.clear()
		files.clear()
		for f in ed.asset_files():
			if (kind == "tex" and ed.is_texture_file(f)) or (kind == "stream" and ed.is_audio_file(f)):
				files.append(f)
				if kind == "tex":
					pop.add_icon_item(load(EditorSim.ASSET_DIR + f), "res://" + f, files.size() - 1)
				else:
					pop.add_icon_item(EsIcons.get_icon("Audio"), "res://" + f, files.size() - 1)
		pop.add_separator()
		pop.add_icon_item(EsIcons.get_icon("Clear"), "Clear", 1000)
		for i in pop.item_count:
			pop.set_item_icon_max_width(i, 24)
		pop.position = Vector2i(b.get_screen_position() + Vector2(0, b.size.y))
		pop.reset_size()
		pop.popup())
	pop.id_pressed.connect(func(id: int) -> void:
		if id == 1000:
			ed.apply_prop(n, prop, null)
		else:
			ed.apply_prop(n, prop, "res://" + files[id]))
	b.set_drag_forwarding(Callable(), func(_at: Vector2, data: Variant) -> bool:
		if not (data is Dictionary) or data.get("type") != "files" or data.files.is_empty():
			return false
		var f: String = data.files[0]
		return ed.is_texture_file(f) if kind == "tex" else ed.is_audio_file(f), func(_at: Vector2, data: Variant) -> void:
		ed.apply_prop(n, prop, data.files[0]))
	return b


func _script_row(n: Node) -> void:
	var sp := ed.script_path_of(n)
	var b := Button.new()
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.add_theme_stylebox_override("normal", EsTheme.sb(EsTheme.DARK3, 3, 6.0, Color(1, 1, 1, 0.08), 1))
	if sp != "":
		b.text = sp.get_file()
		b.icon = EsIcons.get_icon("Script")
		b.tooltip_text = "Click to open " + sp
		b.pressed.connect(func() -> void: ed.open_script(sp))
	else:
		b.text = "<empty>"
		b.tooltip_text = "Click to attach a new script."
		b.pressed.connect(func() -> void: ed._open_attach_dialog(n))
	_add_row("Script", "script", b)
