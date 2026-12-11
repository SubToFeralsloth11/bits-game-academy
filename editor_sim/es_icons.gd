class_name EsIcons
extends RefCounted
## Godot-style editor icons drawn procedurally (16x16, supersampled).

const S := 4  # supersampling factor
const N := 16 * S

const C2D := Color("#8da5f3")
const C3D := Color("#fc7f7f")
const CUI := Color("#8eef97")
const CW := Color("#e0e0e0")
const CS := Color("#ffb373")  # scene / instance
const CG := Color("#5fff97")
const CR := Color("#ff6b6b")

static var _cache: Dictionary = {}
static var _img: Image


## Icon for a node class (falls back through parent classes).
static func for_class(cls: String) -> Texture2D:
	var c := cls
	while c != "":
		if _has_recipe(c):
			return get_icon(c)
		c = ClassDB.get_parent_class(c)
	return get_icon("Node")


static func _has_recipe(name: String) -> bool:
	return name in ["Node", "Node2D", "Sprite2D", "CharacterBody2D", "StaticBody2D", "RigidBody2D", "Area2D",
		"CollisionShape2D", "Camera2D", "Timer", "Label", "Button", "ColorRect", "CanvasLayer", "AudioStreamPlayer",
		"Marker2D", "CPUParticles2D", "AnimationPlayer", "Control", "Node3D", "MeshInstance3D", "Camera3D",
		"DirectionalLight3D", "OmniLight3D", "WorldEnvironment", "CharacterBody3D", "StaticBody3D", "RigidBody3D",
		"Area3D", "CollisionShape3D", "CSGBox3D", "CSGSphere3D", "CSGCylinder3D", "Label3D", "Marker3D",
		"CanvasItem", "TextureRect", "Panel", "CollisionPolygon2D", "Light3D", "CSGShape3D", "Container"]


static func get_icon(name: String) -> Texture2D:
	if _cache.has(name):
		return _cache[name]
	_img = Image.create(N, N, false, Image.FORMAT_RGBA8)
	_img.fill(Color(0, 0, 0, 0))
	_draw(name)
	_img.resize(16, 16, Image.INTERPOLATE_LANCZOS)
	var tex := ImageTexture.create_from_image(_img)
	_cache[name] = tex
	return tex


# --- primitives (coordinates in 16x16 icon space) ---

static func _blend(x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= N or y >= N:
		return
	var d := _img.get_pixel(x, y)
	_img.set_pixel(x, y, d.blend(c) if d.a > 0.0 else c)


static func circle(cx: float, cy: float, r: float, c: Color) -> void:
	var x0 := int((cx - r) * S)
	var x1 := int(ceil((cx + r) * S))
	var y0 := int((cy - r) * S)
	var y1 := int(ceil((cy + r) * S))
	var rr := r * S
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if Vector2(x + 0.5, y + 0.5).distance_to(Vector2(cx * S, cy * S)) <= rr:
				_blend(x, y, c)


static func ring(cx: float, cy: float, r: float, w: float, c: Color) -> void:
	var x0 := int((cx - r - w) * S)
	var x1 := int(ceil((cx + r + w) * S))
	var y0 := int((cy - r - w) * S)
	var y1 := int(ceil((cy + r + w) * S))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(cx * S, cy * S)) / S
			if absf(d - r) <= w * 0.5:
				_blend(x, y, c)


static func rect(x: float, y: float, w: float, h: float, c: Color) -> void:
	for py in range(int(y * S), int((y + h) * S)):
		for px in range(int(x * S), int((x + w) * S)):
			_blend(px, py, c)


static func frame(x: float, y: float, w: float, h: float, t: float, c: Color) -> void:
	rect(x, y, w, t, c)
	rect(x, y + h - t, w, t, c)
	rect(x, y + t, t, h - 2 * t, c)
	rect(x + w - t, y + t, t, h - 2 * t, c)


static func line(x0: float, y0: float, x1: float, y1: float, w: float, c: Color) -> void:
	var a := Vector2(x0, y0) * S
	var b := Vector2(x1, y1) * S
	var hw := w * S * 0.5
	var mn := Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(hw, hw)
	var mx := Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(hw, hw)
	for y in range(int(mn.y), int(ceil(mx.y)) + 1):
		for x in range(int(mn.x), int(ceil(mx.x)) + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var ab := b - a
			var tt := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
			if p.distance_to(a + ab * tt) <= hw:
				_blend(x, y, c)


static func poly(pts: PackedVector2Array, c: Color) -> void:
	var sp := PackedVector2Array()
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for p in pts:
		sp.append(p * S)
		mn = mn.min(p * S)
		mx = mx.max(p * S)
	for y in range(int(mn.y), int(ceil(mx.y)) + 1):
		for x in range(int(mn.x), int(ceil(mx.x)) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), sp):
				_blend(x, y, c)


static func pl(arr: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, arr.size(), 2):
		out.append(Vector2(arr[i], arr[i + 1]))
	return out


# --- glyph recipes ---

static func _person(c: Color) -> void:
	circle(8, 4.5, 3, c)
	poly(pl([2.5, 15, 3.5, 10, 6, 8.2, 10, 8.2, 12.5, 10, 13.5, 15]), c)


static func _cube(c: Color, filled: bool) -> void:
	var top := pl([8, 1.5, 14, 4.5, 8, 7.5, 2, 4.5])
	var left := pl([2, 4.5, 8, 7.5, 8, 14.5, 2, 11.5])
	var right := pl([8, 7.5, 14, 4.5, 14, 11.5, 8, 14.5])
	if filled:
		poly(top, c.lightened(0.25))
		poly(left, c)
		poly(right, c.darkened(0.25))
	else:
		for f in [top, left, right]:
			for i in f.size():
				var a: Vector2 = f[i]
				var b: Vector2 = f[(i + 1) % f.size()]
				line(a.x, a.y, b.x, b.y, 1.5, c)


static func _camera(c: Color) -> void:
	rect(1.5, 5, 9, 7.5, c)
	poly(pl([10.5, 8.7, 14.5, 5.5, 14.5, 12]), c)
	circle(4.5, 3.5, 2, c)
	circle(8.5, 3.5, 2, c)


static func _dashed(c: Color) -> void:
	rect(1.5, 1.5, 4, 1.6, c)
	rect(1.5, 1.5, 1.6, 4, c)
	rect(10.5, 1.5, 4, 1.6, c)
	rect(12.9, 1.5, 1.6, 4, c)
	rect(1.5, 12.9, 4, 1.6, c)
	rect(1.5, 10.5, 1.6, 4, c)
	rect(10.5, 12.9, 4, 1.6, c)
	rect(12.9, 10.5, 1.6, 4, c)
	rect(6.8, 1.5, 2.4, 1.6, c)
	rect(6.8, 12.9, 2.4, 1.6, c)
	rect(1.5, 6.8, 1.6, 2.4, c)
	rect(12.9, 6.8, 1.6, 2.4, c)


static func _static_body(c: Color) -> void:
	frame(1.5, 1.5, 13, 13, 1.8, c)
	rect(5, 5, 6, 6, c)


static func _rigid(c: Color) -> void:
	ring(8, 8, 5.8, 1.8, c)
	circle(6, 6, 2, c)


static func _marker(c: Color) -> void:
	line(8, 1, 8, 15, 1.8, c)
	line(1, 8, 15, 8, 1.8, c)
	ring(8, 8, 3.5, 1.5, c)


static func _draw(name: String) -> void:
	match name:
		"Node", "Object":
			ring(8, 8, 5.5, 2.2, CW)
		"CanvasItem":
			ring(8, 8, 5.5, 2.2, C2D)
		"Node2D":
			ring(8, 8, 5.5, 2.2, C2D)
		"Node3D":
			ring(8, 8, 5.5, 2.2, C3D)
		"Control", "Container", "Panel":
			ring(8, 8, 5.5, 2.2, CUI)
		"Sprite2D":
			rect(2, 2, 12, 12, C2D)
			rect(4.5, 5, 2.5, 3, Color("#1d2229"))
			rect(9, 5, 2.5, 3, Color("#1d2229"))
			rect(5, 10.5, 6, 1.5, Color("#1d2229"))
		"TextureRect":
			frame(1.5, 2.5, 13, 11, 1.5, CUI)
			poly(pl([3, 12, 7, 7, 9.5, 10, 11, 8.5, 13, 12]), CUI)
		"CharacterBody2D":
			_person(C2D)
		"CharacterBody3D":
			_person(C3D)
		"StaticBody2D":
			_static_body(C2D)
		"StaticBody3D":
			_static_body(C3D)
		"RigidBody2D":
			_rigid(C2D)
		"RigidBody3D":
			_rigid(C3D)
		"Area2D":
			_dashed(C2D)
		"Area3D":
			_dashed(C3D)
		"CollisionShape2D", "CollisionPolygon2D":
			rect(2, 2, 12, 12, Color(C2D, 0.35))
			frame(2, 2, 12, 12, 1.6, C2D)
		"CollisionShape3D":
			_cube(C3D, false)
		"Camera2D":
			_camera(C2D)
		"Camera3D":
			_camera(C3D)
		"Timer":
			ring(8, 8.5, 5.5, 1.8, CW)
			line(8, 8.5, 8, 5, 1.6, CW)
			line(8, 8.5, 10.5, 10, 1.6, CW)
			rect(6.5, 1, 3, 1.5, CW)
		"Label":
			rect(3, 2.5, 10, 2.2, CUI)
			rect(6.9, 2.5, 2.2, 11, CUI)
		"Label3D":
			rect(3, 2.5, 10, 2.2, C3D)
			rect(6.9, 2.5, 2.2, 11, C3D)
		"Button":
			frame(1, 4, 14, 8.5, 1.6, CUI)
			rect(4, 7.5, 8, 1.6, CUI)
		"ColorRect":
			rect(2, 2, 12, 12, CUI)
		"CanvasLayer":
			poly(pl([8, 2, 14.5, 5.5, 8, 9, 1.5, 5.5]), CW)
			poly(pl([1.5, 8.5, 8, 12, 14.5, 8.5, 14.5, 10.5, 8, 14, 1.5, 10.5]), Color(CW, 0.6))
		"AudioStreamPlayer", "Audio":
			rect(2, 6, 3.5, 4, CW)
			poly(pl([5.5, 6, 9.5, 2.5, 9.5, 13.5, 5.5, 10]), CW)
			line(11.5, 5.5, 12.3, 8, 1.4, CW)
			line(12.3, 8, 11.5, 10.5, 1.4, CW)
			line(13.6, 4, 14.6, 8, 1.4, CW)
			line(14.6, 8, 13.6, 12, 1.4, CW)
		"Marker2D":
			_marker(C2D)
		"Marker3D":
			_marker(C3D)
		"CPUParticles2D":
			for p in [[4, 4, 1.8], [11, 3.5, 1.5], [7.5, 8, 2.2], [3.5, 12, 1.5], [12, 11.5, 2], [12.5, 7, 1.0]]:
				circle(p[0], p[1], p[2], C2D)
		"AnimationPlayer":
			frame(1.5, 2.5, 13, 11, 1.5, CW)
			poly(pl([6, 5.3, 11.2, 8, 6, 10.7]), CW)
		"MeshInstance3D":
			_cube(C3D, false)
		"CSGShape3D", "CSGBox3D":
			_cube(C3D, true)
		"CSGSphere3D":
			circle(8, 8, 6.3, C3D)
			circle(6, 6, 2.5, C3D.lightened(0.35))
		"CSGCylinder3D":
			rect(3, 4, 10, 9, C3D)
			circle(8, 13, 5, C3D.darkened(0.15))
			rect(3, 4, 10, 8, C3D)
			circle(8, 4, 5, C3D.lightened(0.3))
		"DirectionalLight3D", "Light3D":
			circle(8, 8, 3.2, C3D)
			for i in 8:
				var a := TAU * i / 8.0
				line(8 + cos(a) * 5, 8 + sin(a) * 5, 8 + cos(a) * 7, 8 + sin(a) * 7, 1.6, C3D)
		"OmniLight3D":
			circle(8, 6.5, 4.8, C3D)
			rect(6, 10.5, 4, 2, C3D)
			rect(6.5, 13, 3, 1.5, C3D)
		"WorldEnvironment":
			ring(8, 8, 6, 1.6, C3D)
			line(2, 8, 14, 8, 1.4, C3D)
			line(8, 2, 8, 14, 1.4, C3D)
			line(5.5, 3, 5.5, 13, 1.2, C3D)
			line(10.5, 3, 10.5, 13, 1.2, C3D)
		# --- UI icons ---
		"Add":
			rect(7, 2, 2, 12, CW)
			rect(2, 7, 12, 2, CW)
		"Instance":
			ring(5.5, 10.5, 3.2, 1.8, CW)
			ring(10.5, 5.5, 3.2, 1.8, CW)
			line(6.5, 9.5, 9.5, 6.5, 1.8, CW)
		"Script":
			poly(pl([3, 1.5, 12, 1.5, 12, 12, 10, 14.5, 3, 14.5]), CW)
			for y in [4.5, 7, 9.5]:
				rect(5, y, 5, 1.2, Color("#1d2229"))
		"ScriptAttach":
			poly(pl([2, 1.5, 10, 1.5, 10, 14.5, 2, 14.5]), CW)
			for y in [4.5, 7, 9.5]:
				rect(4, y, 4, 1.2, Color("#1d2229"))
			rect(11.7, 8, 1.8, 7, CG)
			rect(9.2, 10.6, 6.8, 1.8, CG)
		"ScriptRemove":
			poly(pl([2, 1.5, 10, 1.5, 10, 14.5, 2, 14.5]), CW)
			rect(9.2, 10.6, 6.8, 1.8, CR)
		"Folder":
			poly(pl([1, 3, 6, 3, 7.5, 4.5, 15, 4.5, 15, 13.5, 1, 13.5]), Color("#88b6dd"))
		"PackedScene":
			rect(1.5, 6, 13, 8.5, CS)
			poly(pl([1.5, 2.5, 13.5, 1, 14, 4, 2, 5.5]), CS)
			rect(4, 8, 2, 4.5, Color("#1d2229"))
		"File":
			poly(pl([3, 1.5, 10, 1.5, 13, 4.5, 13, 14.5, 3, 14.5]), CW)
		"Play":
			poly(pl([3.5, 2, 13.5, 8, 3.5, 14]), CW)
		"Stop":
			rect(3, 3, 10, 10, CW)
		"PlayScene":
			rect(1.5, 6, 9, 8, CW)
			poly(pl([1.5, 3, 10, 1.5, 10.5, 4.3, 2, 5.6]), CW)
			poly(pl([9.5, 7, 15, 10.5, 9.5, 14]), CS)
		"Signal":
			line(2, 8, 10, 8, 1.8, CW)
			poly(pl([9, 4, 14.5, 8, 9, 12]), CW)
			rect(1.5, 4, 1.8, 8, CW)
		"Slot":
			line(2, 8, 10, 8, 1.8, CG)
			poly(pl([9, 4, 14.5, 8, 9, 12]), CG)
		"Search":
			ring(6.5, 6.5, 4, 1.8, CW)
			line(9.5, 9.5, 14, 14, 2.2, CW)
		"ToolSelect":
			poly(pl([3, 1.5, 13, 9, 8.5, 9.5, 11, 14, 9, 15, 6.5, 10.5, 3, 13.5]), CW)
		"ToolMove":
			line(8, 1.5, 8, 14.5, 1.6, CW)
			line(1.5, 8, 14.5, 8, 1.6, CW)
			poly(pl([8, 0.5, 10.5, 3.5, 5.5, 3.5]), CW)
			poly(pl([8, 15.5, 10.5, 12.5, 5.5, 12.5]), CW)
			poly(pl([0.5, 8, 3.5, 5.5, 3.5, 10.5]), CW)
			poly(pl([15.5, 8, 12.5, 5.5, 12.5, 10.5]), CW)
		"ToolRotate":
			for i in 20:
				var a := lerpf(-0.5, 4.3, i / 19.0)
				circle(8 + cos(a) * 5.5, 8 + sin(a) * 5.5, 0.9, CW)
			poly(pl([12, 1, 14.5, 5.5, 9.5, 5]), CW)
		"ToolScale":
			frame(1.5, 8, 6.5, 6.5, 1.5, CW)
			line(6, 10, 13, 3, 1.6, CW)
			poly(pl([14.5, 1.5, 14.5, 7, 9, 1.5]), CW)
		"Snap":
			ring(8, 9, 5, 2.6, CW)
			_img_clear_rect(0, 0, 16, 8.5)
			rect(3.7, 3, 2.6, 6, CW)
			rect(9.7, 3, 2.6, 6, CW)
			rect(3.7, 3, 2.6, 2, CR)
			rect(9.7, 3, 2.6, 2, CR)
		"Close":
			line(4, 4, 12, 12, 1.8, CW)
			line(12, 4, 4, 12, 1.8, CW)
		"Remove":
			rect(3, 3, 10, 1.8, CW)
			rect(6, 1.5, 4, 1.5, CW)
			poly(pl([4, 5.5, 12, 5.5, 11, 14.5, 5, 14.5]), CW)
		"GuiVisible":
			poly(pl([1, 8, 4, 4.5, 8, 3.5, 12, 4.5, 15, 8, 12, 11.5, 8, 12.5, 4, 11.5]), CW)
			circle(8, 8, 2.8, Color("#1d2229"))
			circle(8, 8, 1.4, CW)
		"GuiHidden":
			line(1.5, 7, 4.5, 10, 1.4, Color(CW, 0.6))
			line(4.5, 10, 11.5, 10, 1.4, Color(CW, 0.6))
			line(11.5, 10, 14.5, 7, 1.4, Color(CW, 0.6))
		"Groups":
			ring(8, 8, 5.5, 1.6, CW)
			circle(8, 8, 2, CW)
		"ArrowDown":
			poly(pl([4, 6, 12, 6, 8, 11]), Color(CW, 0.7))
		"ArrowRight":
			poly(pl([6, 4, 11, 8, 6, 12]), Color(CW, 0.7))
		"CheckOn":
			rect(2, 2, 12, 12, Color("#478cbf"))
			line(4.5, 8, 7, 10.5, 1.8, Color.WHITE)
			line(7, 10.5, 11.5, 5, 1.8, Color.WHITE)
		"CheckOff":
			rect(2, 2, 12, 12, Color(1, 1, 1, 0.08))
			frame(2, 2, 12, 12, 1.2, Color(1, 1, 1, 0.35))
		"Error":
			circle(8, 8, 6.5, CR)
			rect(7, 3.8, 2, 5.5, Color.WHITE)
			rect(7, 10.6, 2, 2, Color.WHITE)
		"Gear":
			for i in 8:
				var a := TAU * i / 8.0
				line(8 + cos(a) * 4, 8 + sin(a) * 4, 8 + cos(a) * 6.5, 8 + sin(a) * 6.5, 2.4, CW)
			ring(8, 8, 4, 2.4, CW)
		"Edit":
			line(3, 13, 12, 4, 2.6, CW)
			poly(pl([1.5, 14.5, 2, 11.5, 4.5, 14]), CW)
		"Clear":
			line(3, 13, 9, 3, 2, CW)
			poly(pl([2, 14.5, 4, 9.5, 14, 9.5, 12, 14.5]), CW)
		"Godot":
			circle(8, 8.5, 6.5, Color("#478cbf"))
			circle(5.5, 7.5, 1.8, Color.WHITE)
			circle(10.5, 7.5, 1.8, Color.WHITE)
			circle(5.5, 7.5, 0.9, Color("#1d2229"))
			circle(10.5, 7.5, 0.9, Color("#1d2229"))
		"Key":
			ring(5, 8, 2.8, 1.8, CW)
			rect(7.5, 7.1, 7, 1.8, CW)
			rect(12, 8.5, 1.8, 3, CW)
		_:
			ring(8, 8, 5.5, 2.2, CW)


static func _img_clear_rect(x: float, y: float, w: float, h: float) -> void:
	_img.fill_rect(Rect2i(int(x * S), int(y * S), int(w * S), int(h * S)), Color(0, 0, 0, 0))
