extends RefCounted
## World 13 — Hello, 3D!: the third axis, Node3D, Vector3, meshes & materials, camera, light, environment, spinning.


static func world() -> Dictionary:
	return {
		"id": "w13",
		"title": "Hello, 3D!",
		"blurb": "Add a whole new dimension: meshes, cameras, lights and a tiny diorama world.",
		"color": Color("#26c6da"),
		"lessons": [
			{
				"id": "w13_l1",
				"title": "The Third Axis",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Welcome to [b]3D[/b]! 2D had x and y. 3D adds [b]z[/b]. In Godot 3D:\n• [color=#ef5350]x[/color] → right\n• [color=#66bb6a]y[/color] → [b]UP[/b] (yes, up again — not down like 2D!)\n• [color=#42a5f5]z[/color] → towards the camera\nPositions become [code]Vector3(x, y, z)[/code], and 3D nodes end in [code]3D[/code]: [code]Node3D[/code], [code]Camera3D[/code]...",
						"example": r"""
extends Node3D

func _ready():
	position = Vector3(1, 2, 3)
	print(position)
	position.y += 1
	print(position)
""",
					},
					{
						"type": "quiz",
						"q": "In Godot [b]3D[/b], a crate at [code]y = 5[/code] moves to [code]y = 8[/code]. Where did it go?",
						"choices": ["Up", "Down", "Towards the camera"],
						"answer": 0,
						"why": "In 3D, y points UP. (2D is the odd one out with y going down.)",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var a = Vector3(1, 0, 2)
	var b = Vector3(0, 3, -2)
	print(a + b)
	print(Vector3.UP * 4)
""",
						"choices": ["(1.0, 3.0, 0.0)\n(0.0, 4.0, 0.0)", "(1, 3, 0)\n(0, 4, 0)", "(1.0, 3.0, 4.0)\n(4.0, 4.0, 4.0)"],
						"answer": 0,
						"why": "Vector3s add part by part, just like Vector2. [code]Vector3.UP[/code] is (0, 1, 0), times 4 is (0, 4, 0).",
					},
					{
						"type": "code",
						"task": "Stack the crate! In [code]_ready()[/code], lift it [b]2 units up[/b] and slide it [b]3 units away from the camera[/b] (negative z).",
						"starter": r"""
extends Node3D

func _ready():
	position = Vector3(0, 0, 0)
	# move up 2 and away from the camera 3
	print(position)
""",
						"solution": r"""
extends Node3D

func _ready():
	position = Vector3(0, 0, 0)
	position.y += 2
	position.z -= 3
	print(position)
""",
						"hints": [
							"Up is +y. Towards the camera is +z, so [i]away[/i] is −z.",
							"[code]position.y += 2[/code] and [code]position.z -= 3[/code]",
						],
						"checks": [
							{"custom": func(ctx): return "" if ctx.node.position.is_equal_approx(Vector3(0, 2, -3)) else "The crate should end at (0, 2, -3)."},
							{"output": ["(0.0, 2.0, -3.0)"]},
						],
					},
					{
						"type": "quiz",
						"q": "Which node is the 3D version of [code]Node2D[/code]?",
						"choices": ["Node3D", "Node2D3", "Spatial2D"],
						"answer": 0,
						"why": "Most 2D nodes have a 3D twin: Node3D, Camera3D, Area3D, CharacterBody3D...",
					},
				],
			},
			{
				"id": "w13_l2",
				"title": "Meshes & Materials",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "In 3D a [code]Sprite2D[/code] becomes a [code]MeshInstance3D[/code]. Its [b]Mesh[/b] is the 3D shape: BoxMesh, SphereMesh, CylinderMesh, CapsuleMesh, PlaneMesh. A [b]material[/b] (StandardMaterial3D) gives it a look — most importantly its [b]Albedo[/b] colour.",
					},
					{
						"type": "quiz",
						"q": "You added a MeshInstance3D but see nothing in the viewport. What's missing?",
						"choices": ["Its Mesh (like a New BoxMesh)", "A Sprite2D texture", "A Timer"],
						"answer": 0,
						"why": "Same story as an empty Sprite2D: no shape assigned, nothing to draw.",
					},
					{
						"type": "editor",
						"task": "Your first 3D scene! Make a big red cube.",
						"project": {},
						"goals": [
							{
								"text": "Click [b]3D Scene[/b] (or Other Node > Node3D) to create a [b]Node3D[/b] root. Rename it [b]World[/b]",
								"check": func(ed): return ed.root() is Node3D and String(ed.root().name) == "World",
							},
							{
								"text": "Click [b]+[/b] and add a [b]MeshInstance3D[/b]",
								"check": func(ed): return ed.find_type("MeshInstance3D") != null,
							},
							{
								"text": "In the Inspector set its [b]Mesh[/b] to [b]New BoxMesh[/b]",
								"check": func(ed): return ed.find_type("MeshInstance3D") != null and ed.find_type("MeshInstance3D").mesh is BoxMesh,
							},
							{
								"text": "Give it a red [b]Albedo Color[/b] (its material colour)",
								"check": func(ed): return _reddish(_albedo(ed.find_type("MeshInstance3D"))),
							},
							{
								"text": "Make it big: [b]Scale[/b] [code](2, 2, 2)[/code]",
								"check": func(ed): return ed.find_type("MeshInstance3D") != null and ed.find_type("MeshInstance3D").scale.is_equal_approx(Vector3(2, 2, 2)),
							},
						],
						"solution": func(ed): _sol_cube(ed),
						"hints": [
							"The Scene dock offers [b]3D Scene[/b] for a brand-new scene. The centre switches to the 3D viewport.",
							"Select the MeshInstance3D, click the empty Mesh slot in the Inspector and pick New BoxMesh.",
							"Set the colour swatch to red, then Scale x/y/z to 2 under Transform.",
						],
					},
					{
						"type": "quiz",
						"q": "You want a beach ball. Which mesh?",
						"choices": ["SphereMesh", "BoxMesh", "PlaneMesh"],
						"answer": 0,
						"why": "Round things get SphereMesh. Floors get PlaneMesh (or a flat box). Crates get BoxMesh.",
					},
				],
			},
			{
				"id": "w13_l3",
				"title": "Camera, Light, Sky!",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A 3D game needs three things to look good:\n• [code]Camera3D[/code] — the player's eyes. Tick [b]Current[/b].\n• [code]DirectionalLight3D[/code] — the sun. Rotate it to aim; tick [b]Shadow > Enabled[/b].\n• [code]WorldEnvironment[/code] — sky colour and ambient light.\nNo camera = a blank window. No light = a gloomy cave.",
					},
					{
						"type": "quiz",
						"q": "You press Play on your 3D scene and the window is empty. What's the most likely problem?",
						"choices": ["There's no Camera3D (with Current on)", "The cube is red", "There's no Timer"],
						"answer": 0,
						"why": "The camera decides what the player sees. No camera, no picture.",
					},
					{
						"type": "editor",
						"task": "The cube is sitting in the dark. Set up the camera, the sun and the sky.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node3D",
									"name": "World",
									"children": [
										{"type": "MeshInstance3D", "name": "Cube", "props": {"mesh": "box", "mesh_size": Vector3(1, 1, 1), "color": Color("#ef5350")}},
										{"type": "MeshInstance3D", "name": "Ground", "props": {"mesh": "plane", "mesh_size": Vector3(10, 0, 10), "color": Color("#7cb342"), "position": Vector3(0, -0.5, 0)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]Camera3D[/b], tick [b]Current[/b], and move it back and up: Position [code](0, 2, 5)[/code]",
								"check": func(ed): return _cam_ok(ed),
							},
							{
								"text": "Tilt the camera down a bit: Rotation [code]x = -20[/code]",
								"check": func(ed): return ed.find_type("Camera3D") != null and ed.find_type("Camera3D").rotation_degrees.x < -5.0,
							},
							{
								"text": "Add a [b]DirectionalLight3D[/b], rotate it to [code](-45, 30, 0)[/code] and tick [b]Shadow > Enabled[/b]",
								"check": func(ed): return ed.find_type("DirectionalLight3D") != null and ed.find_type("DirectionalLight3D").shadow_enabled and ed.find_type("DirectionalLight3D").rotation_degrees.x < -10.0,
							},
							{
								"text": "Add a [b]WorldEnvironment[/b] for a nice sky",
								"check": func(ed): return ed.find_type("WorldEnvironment") != null,
							},
							{
								"text": "Press [b]Run Project ▶[/b] (F5)",
								"play": true,
								"check": func(ed): return ed.times_played > 0,
							},
						],
						"solution": func(ed): _sol_light(ed),
						"hints": [
							"Select World and use + for each node: Camera3D, DirectionalLight3D, WorldEnvironment.",
							"Camera3D: Current is a checkbox in the Inspector. Position and Rotation are under Transform.",
							"Light: Rotation x -45, y 30. Then open the Shadow section and tick Enabled.",
						],
					},
					{
						"type": "quiz",
						"q": "Your camera is at [code](0, 2, 5)[/code] and the cube at [code](0, 0, 0)[/code]. Where is the camera?",
						"choices": ["Above and in front of the cube", "Below the cube", "Inside the cube"],
						"answer": 0,
						"why": "y = 2 is above, z = 5 is towards the viewer. A classic \"look at the action\" spot.",
					},
				],
			},
			{
				"id": "w13_l4",
				"title": "Spin It!",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "3D nodes rotate around [b]three[/b] axes. [code]rotation_degrees.y[/code] spins like a record player (around the up axis) — perfect for collectables. Same trick as 2D: change it a little every frame in [code]_process(delta)[/code]. Or call [code]rotate_y(angle)[/code] with radians.",
						"example": r"""
extends Node3D

func _ready():
	rotation_degrees.y = 45
	print(round(rotation_degrees.y))
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var spin = Vector3(0, 90, 0)
	spin.y += 90
	print(spin.y)
""",
						"choices": ["180.0", "90.0", "180"],
						"answer": 0,
						"why": "90 + 90 = 180, and Vector3 parts are floats, so it prints 180.0. Rotations work the same way!",
					},
					{
						"type": "code",
						"task": "Make a spinning gem: turn [code]rotation_degrees.y[/code] by [code]spin_speed[/code] degrees per second.",
						"starter": r"""
extends Node3D

var spin_speed = 180.0

func _process(delta):
	pass
""",
						"solution": r"""
extends Node3D

var spin_speed = 180.0

func _process(delta):
	rotation_degrees.y += spin_speed * delta
""",
						"hints": [
							"Speed × delta, just like moving.",
							"[code]rotation_degrees.y += spin_speed * delta[/code]",
						],
						"wait": 1.0,
						"checks": [
							{"code_has": "delta", "msg": "Multiply by [code]delta[/code] for smooth, fair spinning."},
							{"custom": func(ctx): return "" if ctx.node.rotation_degrees.y > 90.0 else "The gem should spin around y (about 180° per second)."},
						],
					},
					{
						"type": "editor",
						"task": "Bring the gem to life in the editor.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node3D",
									"name": "World",
									"children": [
										{"type": "MeshInstance3D", "name": "Gem", "props": {"mesh": "box", "mesh_size": Vector3(0.6, 0.6, 0.6), "color": Color("#ab47bc"), "position": Vector3(0, 1, 0), "rotation_degrees": Vector3(45, 0, 45)}},
										{"type": "Camera3D", "name": "Camera3D", "props": {"position": Vector3(0, 1.5, 4), "current": true}},
										{"type": "DirectionalLight3D", "name": "Sun", "props": {"rotation_degrees": Vector3(-45, 30, 0)}},
										{"type": "WorldEnvironment", "name": "WorldEnvironment"},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Attach a script to [b]Gem[/b]",
								"check": func(ed): return ed.script_of("Gem") != "",
							},
							{
								"text": "In [code]_process[/code], spin it: [code]rotate_y(2.0 * delta)[/code] (or change [code]rotation_degrees.y[/code])",
								"check": func(ed): return ed.script_of("Gem").contains("rotate_y") or ed.script_of("Gem").contains("rotation_degrees.y"),
							},
							{
								"text": "Press [b]Run Project ▶[/b] and watch it twirl",
								"play": true,
								"check": func(ed): return ed.play_find("Gem") != null and not ed.play_find("Gem").transform.basis.is_equal_approx(ed.find("Gem").transform.basis),
							},
						],
						"solution": func(ed): _sol_gem(ed),
						"hints": [
							"Right-click Gem > Attach Script, then find [code]_process(delta)[/code] in the template.",
							"Replace its pass with [code]rotate_y(2.0 * delta)[/code] — that's about 115° per second.",
						],
					},
				],
			},
			{
				"id": "w13_l5",
				"title": "Boss: Tiny Diorama",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Build a tiny 3D world from nothing: a grassy island, trees, a spinning gem, and the sun. Pro tip: [b]CSG nodes[/b] ([code]CSGBox3D[/code], [code]CSGSphere3D[/code], [code]CSGCylinder3D[/code]) are quick building blocks with their size and colour right in the Inspector — perfect for prototyping levels.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var trunk_top = 1.5
	var leaves = Vector3(2, trunk_top, -1)
	leaves.y += 0.5
	print(leaves)
""",
						"choices": ["(2.0, 2.0, -1.0)", "(2.5, 1.5, -1.0)", "(2.0, 1.5, -0.5)"],
						"answer": 0,
						"why": "Only y changed: 1.5 + 0.5 = 2.0. Leaves sit on top of the trunk!",
					},
					{
						"type": "editor",
						"task": "Build the diorama from an empty project and save it.",
						"project": {},
						"goals": [
							{
								"text": "Create a [b]3D Scene[/b] root named [b]Diorama[/b]",
								"check": func(ed): return ed.root() is Node3D and String(ed.root().name) == "Diorama",
							},
							{
								"text": "Add a [b]CSGBox3D[/b] named [b]Island[/b]: Size [code](8, 1, 8)[/code], a green colour",
								"check": func(ed): return _island_ok(ed),
							},
							{
								"text": "Build [b]2 trees[/b]: each a [b]CSGCylinder3D[/b] trunk with a [b]CSGSphere3D[/b] on top",
								"check": func(ed): return ed.count_type("CSGCylinder3D") >= 2 and ed.count_type("CSGSphere3D") >= 2,
							},
							{
								"text": "Add a [b]MeshInstance3D[/b] gem (any mesh) with a script that spins it in [code]_process[/code]",
								"check": func(ed): return _spinner_ok(ed),
							},
							{
								"text": "Add a [b]Camera3D[/b] (Current on), a [b]DirectionalLight3D[/b] with shadows, and a [b]WorldEnvironment[/b]",
								"check": func(ed): return _cam_ok(ed) and ed.find_type("DirectionalLight3D") != null and ed.find_type("DirectionalLight3D").shadow_enabled and ed.find_type("WorldEnvironment") != null,
							},
							{
								"text": "Save as [code]main.tscn[/code] and press [b]Run Project ▶[/b]",
								"play": true,
								"check": func(ed): return "main.tscn" in ed.scene_names() and ed.times_played > 0,
							},
						],
						"solution": func(ed): _sol_diorama(ed),
						"hints": [
							"Island at (0, -0.5, 0) so its top is at y = 0. Trunks: radius 0.2, height 1.5, at y = 0.75. Leaves: radius 0.7, at y = 1.9.",
							"Spread the trees out, e.g. x = -2 and x = 2.5. The colour swatch is in each CSG node's Inspector.",
							"Camera at (0, 4, 9) with Rotation x -25, Current on. Light rotated (-50, 30, 0) with Shadow > Enabled. Then Ctrl+S and F5.",
						],
					},
					{
						"type": "quiz",
						"q": "Why are CSG nodes great while you design a level?",
						"choices": [
							"You can build and resize shapes instantly, right in the editor",
							"They are the only nodes that can be coloured",
							"They make the game run faster than anything else",
						],
						"answer": 0,
						"why": "CSG is like digital clay for blocking out levels. Artists can replace it with fancy models later.",
					},
				],
			},
		],
	}


const GEM_SRC := r"""extends MeshInstance3D


func _process(delta: float) -> void:
	rotate_y(2.0 * delta)
"""


## Albedo colour of a MeshInstance3D / CSG node's material (WHITE if none).
static func _albedo(n) -> Color:
	if n == null:
		return Color.WHITE
	var mats := []
	if n is GeometryInstance3D:
		mats.append(n.material_override)
	if n is CSGPrimitive3D:
		mats.append(n.material)
	if n is MeshInstance3D:
		if n.get_surface_override_material_count() > 0:
			mats.append(n.get_surface_override_material(0))
		if n.mesh is PrimitiveMesh:
			mats.append(n.mesh.material)
	for m in mats:
		if m is BaseMaterial3D:
			return m.albedo_color
	return Color.WHITE


static func _reddish(c: Color) -> bool:
	return c.r > 0.5 and c.g < 0.45 and c.b < 0.45


static func _greenish(c: Color) -> bool:
	return c.g > 0.35 and c.g > c.r and c.g > c.b


static func _cam_ok(ed) -> bool:
	var c = ed.find_type("Camera3D")
	return c != null and c.current and c.position.z > 1.0 and c.position.y > 0.5


static func _island_ok(ed) -> bool:
	var n = ed.find("Island")
	return n is CSGBox3D and n.size.x >= 4.0 and n.size.z >= 4.0 and _greenish(_albedo(n))


static func _spinner_ok(ed) -> bool:
	var r = ed.root()
	if r == null:
		return false
	for c in r.get_children():
		if c is MeshInstance3D and c.mesh != null:
			var src: String = ed.script_of(c)
			if src.contains("_process") and (src.contains("rotate") or src.contains("rotation")):
				return true
	return false


static func _sol_cube(ed) -> void:
	ed.new_scene("Node3D", "World")
	ed.add_node("", "MeshInstance3D")
	ed.set_prop("MeshInstance3D", "mesh", "box")
	ed.set_prop("MeshInstance3D", "color", Color("#e53935"))
	ed.set_prop("MeshInstance3D", "scale", Vector3(2, 2, 2))


static func _sol_light(ed) -> void:
	ed.add_node("", "Camera3D")
	ed.set_prop("Camera3D", "current", true)
	ed.set_prop("Camera3D", "position", Vector3(0, 2, 5))
	ed.set_prop("Camera3D", "rotation_degrees", Vector3(-20, 0, 0))
	ed.add_node("", "DirectionalLight3D")
	ed.set_prop("DirectionalLight3D", "rotation_degrees", Vector3(-45, 30, 0))
	ed.set_prop("DirectionalLight3D", "shadow_enabled", true)
	ed.add_node("", "WorldEnvironment")
	ed.play()


static func _sol_gem(ed) -> void:
	ed.attach_script("Gem", GEM_SRC)
	ed.play()


static func _sol_diorama(ed) -> void:
	ed.new_scene("Node3D", "Diorama")
	ed.add_node("", "CSGBox3D", "Island")
	ed.set_prop("Island", "size", Vector3(8, 1, 8))
	ed.set_prop("Island", "position", Vector3(0, -0.5, 0))
	ed.set_prop("Island", "color", Color("#7cb342"))
	var spots := [Vector3(-2, 0, -1), Vector3(2.5, 0, 1)]
	for i in spots.size():
		var t: String = "Trunk%d" % (i + 1)
		var l: String = "Leaves%d" % (i + 1)
		ed.add_node("", "CSGCylinder3D", t)
		ed.set_prop(t, "radius", 0.2)
		ed.set_prop(t, "height", 1.5)
		ed.set_prop(t, "position", spots[i] + Vector3(0, 0.75, 0))
		ed.set_prop(t, "color", Color("#8d6e63"))
		ed.add_node("", "CSGSphere3D", l)
		ed.set_prop(l, "radius", 0.7)
		ed.set_prop(l, "position", spots[i] + Vector3(0, 1.9, 0))
		ed.set_prop(l, "color", Color("#43a047"))
	ed.add_node("", "MeshInstance3D", "Gem")
	ed.set_prop("Gem", "mesh", "box")
	ed.set_prop("Gem", "mesh_size", Vector3(0.5, 0.5, 0.5))
	ed.set_prop("Gem", "color", Color("#ab47bc"))
	ed.set_prop("Gem", "position", Vector3(0, 1, 1))
	ed.attach_script("Gem", GEM_SRC)
	ed.add_node("", "Camera3D")
	ed.set_prop("Camera3D", "current", true)
	ed.set_prop("Camera3D", "position", Vector3(0, 4, 9))
	ed.set_prop("Camera3D", "rotation_degrees", Vector3(-25, 0, 0))
	ed.add_node("", "DirectionalLight3D")
	ed.set_prop("DirectionalLight3D", "rotation_degrees", Vector3(-50, 30, 0))
	ed.set_prop("DirectionalLight3D", "shadow_enabled", true)
	ed.add_node("", "WorldEnvironment")
	ed.save_scene("main.tscn")
	ed.play()
