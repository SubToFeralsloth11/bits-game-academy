extends RefCounted
## World 14 — 3D Player: CharacterBody3D, collision, CSG floors, Vector3 velocity, gravity, WASD, follow camera, jump.


static func world() -> Dictionary:
	return {
		"id": "w14",
		"title": "3D Player",
		"blurb": "Walk, jump and explore: build a 3D hero with a camera that follows.",
		"color": Color("#5c6bc0"),
		"lessons": [
			{
				"id": "w14_l1",
				"title": "Bodies in 3D",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Physics bodies have 3D twins: [code]CharacterBody3D[/code] (player), [code]StaticBody3D[/code] (walls), [code]RigidBody3D[/code] (crates, balls), [code]Area3D[/code] (trigger zones). Each needs a [code]CollisionShape3D[/code] with a box, sphere or capsule shape. Shortcut: CSG nodes have a [b]Use Collision[/b] checkbox that makes them solid on their own!",
					},
					{
						"type": "quiz",
						"q": "You built the floor from a [code]CSGBox3D[/code], but things fall right through it. What should you tick?",
						"choices": ["Use Collision", "Current", "Autoplay"],
						"answer": 0,
						"why": "Use Collision turns a CSG shape into a solid static body. Floor fixed!",
					},
					{
						"type": "editor",
						"task": "Make a solid floor and drop a ball on it.",
						"project": {
							"scenes": {"main.tscn": _base_world([])},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]CSGBox3D[/b] named [b]Floor[/b], Size [code](10, 1, 10)[/code], and tick [b]Use Collision[/b]",
								"check": func(ed): return ed.find("Floor") is CSGBox3D and ed.find("Floor").use_collision and ed.find("Floor").size.x >= 8.0,
							},
							{
								"text": "Add a [b]RigidBody3D[/b] named [b]Ball[/b] at Position [code](0, 4, 0)[/code]",
								"check": func(ed): return ed.find("Ball") is RigidBody3D and ed.find("Ball").position.y > 2.0,
							},
							{
								"text": "Give Ball a [b]MeshInstance3D[/b] with a [b]New SphereMesh[/b]",
								"check": func(ed): return _child_mesh(ed, "Ball") is SphereMesh,
							},
							{
								"text": "...and a [b]CollisionShape3D[/b] with a [b]New SphereShape3D[/b] (radius 0.5)",
								"check": func(ed): return _child_shape(ed, "Ball") is SphereShape3D,
							},
							{
								"text": "Press [b]Run Project ▶[/b] and watch it bounce down onto the floor",
								"play": true,
								"check": func(ed): return ed.play_find("Ball") != null and ed.play_find("Ball").position.y > 0.7 and ed.play_find("Ball").position.y < 1.6,
							},
						],
						"solution": func(ed): _sol_ball(ed),
						"hints": [
							"Add both Floor and Ball as children of World. Then select Ball and add its two children.",
							"Use Collision is a checkbox in the CSGBox3D's Inspector.",
							"CollisionShape3D: Inspector > Shape > New SphereShape3D. The default radius 0.5 matches the default SphereMesh.",
						],
					},
					{
						"type": "order",
						"task": "Order the Scene tree of a 3D player, from the top down: the mesh comes before the hitbox.",
						"lines": ["Player (CharacterBody3D)", "\tMeshInstance3D", "\tCollisionShape3D"],
						"distractors": ["\tCollisionShape2D"],
					},
				],
			},
			{
				"id": "w14_l2",
				"title": "Gravity Goes Down... in -y",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A CharacterBody3D works just like its 2D cousin: set [code]velocity[/code] (now a [code]Vector3[/code]) and call [code]move_and_slide()[/code]. One twist: in 3D, up is +y, so gravity [b]subtracts[/b] from [code]velocity.y[/code]. Earth gravity is about [code]9.8[/code] units per second, per second.",
					},
					{
						"type": "quiz",
						"q": "Which line adds gravity to a [b]3D[/b] character?",
						"choices": ["velocity.y -= 9.8 * delta", "velocity.y += 980 * delta", "velocity.z -= 9.8"],
						"answer": 0,
						"why": "3D: y is up, so falling means y goes [i]down[/i]. (The 2D +980 was for a y-down world in pixels.)",
					},
					{
						"type": "code",
						"task": "Write [code]apply_gravity(v: Vector3, delta: float) -> Vector3[/code] that returns v with [code]9.8 * delta[/code] taken off its y.",
						"starter": r"""
extends Node

const GRAVITY = 9.8

func apply_gravity(v: Vector3, delta: float) -> Vector3:
	return v
""",
						"solution": r"""
extends Node

const GRAVITY = 9.8

func apply_gravity(v: Vector3, delta: float) -> Vector3:
	v.y -= GRAVITY * delta
	return v
""",
						"hints": [
							"Change only the y part.",
							"[code]v.y -= GRAVITY * delta[/code] then [code]return v[/code]",
						],
						"checks": [
							{"call": "apply_gravity", "args": [Vector3(0, 0, 0), 0.5], "expect": Vector3(0, -4.9, 0)},
							{"call": "apply_gravity", "args": [Vector3(2, 9.8, 3), 1.0], "expect": Vector3(2, 0, 3), "msg": "Only y should change; x and z stay the same."},
						],
					},
					{
						"type": "editor",
						"task": "The Player hovers like a ghost. Give it gravity!",
						"project": {
							"scenes": {"main.tscn": _base_world([_floor(), _player(Vector3(0, 3, 0), "")])},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Attach a script to [b]Player[/b]",
								"check": func(ed): return ed.script_of("Player") != "",
							},
							{
								"text": "In [code]_physics_process(delta)[/code]: [code]velocity.y -= 9.8 * delta[/code] then [code]move_and_slide()[/code]",
								"check": func(ed): return ed.script_of("Player").contains("velocity.y -=") and ed.script_of("Player").contains("move_and_slide()"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: the Player should drop and stand on the Floor",
								"play": true,
								"check": func(ed): return _standing(ed),
							},
						],
						"solution": func(ed): _sol_gravity(ed),
						"hints": [
							"Keep it short: [code]extends CharacterBody3D[/code], then [code]func _physics_process(delta):[/code] with two indented lines.",
							"[code]velocity.y -= 9.8 * delta[/code] and [code]move_and_slide()[/code]",
						],
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var v = Vector3(1, 5, 0)
	for i in range(2):
		v.y -= 2
	print(v)
""",
						"choices": ["(1.0, 1.0, 0.0)", "(1.0, 9.0, 0.0)", "(-3.0, 5.0, 0.0)"],
						"answer": 0,
						"why": "Each loop takes 2 off y: 5 → 3 → 1. The jump is slowing down, about to fall!",
					},
				],
			},
			{
				"id": "w14_l3",
				"title": "WASD Walking",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Add four actions in [b]Project > Project Settings > Input Map[/b]: [code]move_left[/code] (A), [code]move_right[/code] (D), [code]move_forward[/code] (W), [code]move_back[/code] (S). Then [code]Input.get_vector(\"move_left\", \"move_right\", \"move_forward\", \"move_back\")[/code] gives a Vector2. Turn it into a 3D ground direction: [code]Vector3(input.x, 0, input.y)[/code] — the 2D y becomes the 3D z!",
					},
					{
						"type": "quiz",
						"q": "Holding [b]W[/b] makes [code]get_vector[/code] return [code](0, -1)[/code]. Which 3D direction is [code]Vector3(0, 0, -1)[/code]?",
						"choices": ["Forward, away from the camera", "Straight up", "Towards the camera"],
						"answer": 0,
						"why": "+z points at the camera, so −z is forward into the world. Godot even calls it [code]Vector3.FORWARD[/code].",
					},
					{
						"type": "code",
						"task": "Write [code]ground_direction(input: Vector2) -> Vector3[/code] that turns stick input into a 3D direction on the ground (y stays 0).",
						"starter": r"""
extends Node

func ground_direction(input: Vector2) -> Vector3:
	return Vector3.ZERO
""",
						"solution": r"""
extends Node

func ground_direction(input: Vector2) -> Vector3:
	return Vector3(input.x, 0, input.y)
""",
						"hints": [
							"x stays x. The 2D y goes into the 3D z.",
							"[code]return Vector3(input.x, 0, input.y)[/code]",
						],
						"checks": [
							{"call": "ground_direction", "args": [Vector2(0, -1)], "expect": Vector3(0, 0, -1)},
							{"call": "ground_direction", "args": [Vector2(1, 0)], "expect": Vector3(1, 0, 0)},
							{"call": "ground_direction", "args": [Vector2(-0.5, 0.5)], "expect": Vector3(-0.5, 0, 0.5)},
						],
					},
					{
						"type": "editor",
						"task": "Let the player walk with WASD.",
						"project": {
							"scenes": {"main.tscn": _base_world([_floor(), _player(Vector3(0, 1.5, 0), GRAVITY_SRC)])},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "In the Input Map add [code]move_left[/code] (A), [code]move_right[/code] (D), [code]move_forward[/code] (W), [code]move_back[/code] (S)",
								"check": func(ed): return _has_actions(ed, ["move_left", "move_right", "move_forward", "move_back"]),
							},
							{
								"text": "In Player's script read [code]Input.get_vector(\"move_left\", \"move_right\", \"move_forward\", \"move_back\")[/code]",
								"check": func(ed): return ed.script_of("Player").contains("Input.get_vector("),
							},
							{
								"text": "Set [code]velocity.x[/code] and [code]velocity.z[/code] from it (speed 5), before [code]move_and_slide()[/code]",
								"check": func(ed): return ed.script_of("Player").contains("velocity.x") and ed.script_of("Player").contains("velocity.z"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]",
								"play": true,
								"check": func(ed): return ed.times_played > 0 and _standing(ed),
							},
							{
								"text": "Walk around with WASD!",
								"manual": true,
								"check": func(ed): return ed.play_find("Player") != null and Vector2(ed.play_find("Player").position.x, ed.play_find("Player").position.z).length() > 1.0,
							},
						],
						"solution": func(ed): _sol_walk(ed),
						"hints": [
							"Input Map: type the name, Add, then + to press the key. Four times!",
							"[code]var input = Input.get_vector(\"move_left\", \"move_right\", \"move_forward\", \"move_back\")[/code]",
							"[code]velocity.x = input.x * 5[/code] and [code]velocity.z = input.y * 5[/code], above [code]move_and_slide()[/code].",
						],
					},
				],
			},
			{
				"id": "w14_l4",
				"title": "Jump & Follow Cam",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Jumping in 3D: when [code]jump[/code] is just pressed [b]and[/b] [code]is_on_floor()[/code], set [code]velocity.y[/code] to a [b]positive[/b] number (up!), like [code]4.5[/code]. For a follow camera, make the [code]Camera3D[/code] a [b]child of Player[/b], placed behind and above: Position [code](0, 3, 6)[/code], Rotation x [code]-25[/code].",
					},
					{
						"type": "code",
						"task": "Write [code]jump_velocity(vy: float, jump_pressed: bool, on_floor: bool) -> float[/code]: return [code]JUMP[/code] when jumping from the floor, otherwise return vy unchanged.",
						"starter": r"""
extends Node

const JUMP = 4.5

func jump_velocity(vy: float, jump_pressed: bool, on_floor: bool) -> float:
	if jump_pressed:
		return JUMP
	return vy
""",
						"solution": r"""
extends Node

const JUMP = 4.5

func jump_velocity(vy: float, jump_pressed: bool, on_floor: bool) -> float:
	if jump_pressed and on_floor:
		return JUMP
	return vy
""",
						"hints": [
							"The starter lets you jump in mid-air — infinite flying!",
							"Use [code]if jump_pressed and on_floor:[/code]",
						],
						"checks": [
							{"call": "jump_velocity", "args": [0.0, true, true], "expect": 4.5},
							{"call": "jump_velocity", "args": [-2.0, true, false], "expect": -2.0, "msg": "No jumping in mid-air!"},
							{"call": "jump_velocity", "args": [0.0, false, true], "expect": 0.0},
						],
					},
					{
						"type": "editor",
						"task": "Add a jump and a camera that follows the Player.",
						"project": {
							"scenes": {"main.tscn": _base_world([_floor(), _box("Step", Vector3(2, 0.5, -2), Vector3(1.5, 1, 1.5), Color("#ffb74d")), _player(Vector3(0, 1.5, 0), WALK_SRC)])},
							"open": "main.tscn",
							"actions": {"move_left": ["A"], "move_right": ["D"], "move_forward": ["W"], "move_back": ["S"]},
						},
						"goals": [
							{
								"text": "Add a [code]jump[/code] action bound to [b]Space[/b] in the Input Map",
								"check": func(ed): return "jump" in ed.input_actions(),
							},
							{
								"text": "In the script: [code]if Input.is_action_just_pressed(\"jump\") and is_on_floor():[/code] set [code]velocity.y = 4.5[/code]",
								"check": func(ed): return ed.script_of("Player").contains("is_action_just_pressed(\"jump\")") and ed.script_of("Player").contains("is_on_floor()"),
							},
							{
								"text": "Delete the old [b]Camera3D[/b] under World, then select [b]Player[/b] and add a new Camera3D child",
								"check": func(ed): return ed.find("Player/Camera3D") is Camera3D and ed.count_type("Camera3D") == 1,
							},
							{
								"text": "Place it behind and above: Position [code](0, 3, 6)[/code], Rotation x [code]-25[/code], tick [b]Current[/b]",
								"check": func(ed): return _follow_cam_ok(ed),
							},
							{
								"text": "Press [b]Run Project ▶[/b]",
								"play": true,
								"check": func(ed): return ed.play_find("Player/Camera3D") != null and _standing(ed),
							},
							{
								"text": "Walk to the orange step and jump onto it!",
								"manual": true,
								"check": func(ed): return ed.play_find("Player") != null and ed.play_find("Player").position.y > 1.8,
							},
						],
						"solution": func(ed): _sol_jump_cam(ed),
						"hints": [
							"Right-click Camera3D under World > Delete Node(s). Then select Player and press +.",
							"Camera Position (0, 3, 6) and Rotation (-25, 0, 0). Tick Current.",
							"Put the jump if-block above [code]move_and_slide()[/code].",
						],
					},
					{
						"type": "quiz",
						"q": "Why does the camera follow when it's a child of Player?",
						"choices": ["Children move along with their parent", "Cameras always chase CharacterBody3D nodes", "Because Current is ticked"],
						"answer": 0,
						"why": "Same rule as 2D: a child's position is relative to its parent.",
					},
				],
			},
			{
				"id": "w14_l5",
				"title": "Boss: Bit Goes 3D",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "bit.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] I've always wanted to be 3D! There's a little obstacle course waiting. Build my complete 3D body — mesh, collision, controls, jump and follow camera — all by yourself.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var input = Vector2(1, -1).normalized()
	var dir = Vector3(input.x, 0, input.y)
	print(dir.y)
	print(snappedf(dir.length(), 0.01))
""",
						"choices": ["0.0\n1.0", "0.0\n1.41", "-1.0\n1.0"],
						"answer": 0,
						"why": "Normalizing makes the length 1, so walking diagonally isn't faster. And y stays 0 — we walk on the ground.",
					},
					{
						"type": "editor",
						"task": "Build the 3D Bit and conquer the course.",
						"project": {
							"scenes": {"main.tscn": _base_world([
								_floor(),
								_box("Step1", Vector3(0, 0.75, -3), Vector3(2, 0.5, 2), Color("#ffb74d")),
								_box("Step2", Vector3(2.5, 1.25, -5), Vector3(2, 0.5, 2), Color("#ff8a65")),
								_box("Tower", Vector3(-2.5, 1.75, -6), Vector3(2, 0.5, 2), Color("#ba68c8")),
							])},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]CharacterBody3D[/b] named [b]Player[/b] at Position [code](0, 2, 2)[/code]",
								"check": func(ed): return ed.find("Player") is CharacterBody3D,
							},
							{
								"text": "Give Player a [b]MeshInstance3D[/b] (New CapsuleMesh, teal colour) and a [b]CollisionShape3D[/b] (New CapsuleShape3D)",
								"check": func(ed): return _child_mesh(ed, "Player") is CapsuleMesh and _child_shape(ed, "Player") is CapsuleShape3D,
							},
							{
								"text": "Move the follow camera: delete World's Camera3D and add one under Player at [code](0, 3, 6)[/code], Rotation x [code]-25[/code], Current on",
								"check": func(ed): return _follow_cam_ok(ed) and ed.count_type("Camera3D") == 1,
							},
							{
								"text": "Input Map: [code]move_left[/code], [code]move_right[/code], [code]move_forward[/code], [code]move_back[/code], [code]jump[/code]",
								"check": func(ed): return _has_actions(ed, ["move_left", "move_right", "move_forward", "move_back", "jump"]),
							},
							{
								"text": "Script Player: gravity, WASD with [code]Input.get_vector[/code], jump, [code]move_and_slide()[/code]",
								"check": func(ed): return _player3d_script_ok(ed.script_of("Player")),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: Bit should land on the floor",
								"play": true,
								"check": func(ed): return _standing(ed),
							},
							{
								"text": "Hop up the steps to the top of the purple Tower!",
								"manual": true,
								"check": func(ed): return ed.play_find("Player") != null and ed.play_find("Player").position.y > 2.6,
							},
						],
						"solution": func(ed): _sol_bit3d(ed),
						"hints": [
							"Same build as the earlier lessons: CharacterBody3D → MeshInstance3D + CollisionShape3D + Camera3D children.",
							"Default CapsuleMesh and CapsuleShape3D sizes match (radius 0.5, height 2).",
							"The script combines lessons 2-4: gravity if not on floor, jump if-block, [code]get_vector[/code] → velocity.x and velocity.z, then move_and_slide().",
						],
					},
					{
						"type": "quiz",
						"q": "Bit walks right off the edge of the floor and falls forever. What would a real game add?",
						"choices": ["A check like [code]if position.y < -10:[/code] to respawn him", "A bigger camera", "More WASD keys"],
						"answer": 0,
						"why": "A \"kill height\" check is a classic: fell too far? Back to the start!",
					},
				],
			},
		],
	}


const GRAVITY_SRC := r"""extends CharacterBody3D


func _physics_process(delta: float) -> void:
	velocity.y -= 9.8 * delta
	move_and_slide()
"""

const WALK_SRC := r"""extends CharacterBody3D

const SPEED = 5.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	var input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	velocity.x = input.x * SPEED
	velocity.z = input.y * SPEED
	move_and_slide()
"""

const PLAYER3D_SRC := r"""extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	velocity.x = input.x * SPEED
	velocity.z = input.y * SPEED
	move_and_slide()
"""


## Node3D "World" with camera, sun and sky plus extra children.
static func _base_world(extra: Array) -> Dictionary:
	var kids := [
		{"type": "Camera3D", "name": "Camera3D", "props": {"position": Vector3(0, 5, 9), "rotation_degrees": Vector3(-28, 0, 0), "current": true}},
		{"type": "DirectionalLight3D", "name": "Sun", "props": {"rotation_degrees": Vector3(-50, 30, 0), "shadow_enabled": true}},
		{"type": "WorldEnvironment", "name": "WorldEnvironment"},
	]
	kids.append_array(extra)
	return {"type": "Node3D", "name": "World", "children": kids}


static func _floor() -> Dictionary:
	return {"type": "CSGBox3D", "name": "Floor", "props": {"size": Vector3(16, 1, 16), "position": Vector3(0, 0, 0), "use_collision": true, "color": Color("#7cb342")}}


static func _box(nm: String, pos: Vector3, size: Vector3, col: Color) -> Dictionary:
	return {"type": "CSGBox3D", "name": nm, "props": {"size": size, "position": pos, "use_collision": true, "color": col}}


static func _player(pos: Vector3, src: String) -> Dictionary:
	var d := {"type": "CharacterBody3D", "name": "Player", "props": {"position": pos}, "children": [
		{"type": "MeshInstance3D", "name": "MeshInstance3D", "props": {"mesh": "capsule", "mesh_size": Vector3(1, 2, 1), "color": Color("#26c6da")}},
		{"type": "CollisionShape3D", "name": "CollisionShape3D", "props": {"shape": "capsule", "shape_radius": 0.5, "shape_height": 2.0}},
	]}
	if src != "":
		d["script"] = src
	return d


static func _child_mesh(ed, path: String) -> Mesh:
	var p = ed.find(path)
	if p == null:
		return null
	for c in p.get_children():
		if c is MeshInstance3D and c.mesh != null:
			return c.mesh
	return null


static func _child_shape(ed, path: String) -> Shape3D:
	var p = ed.find(path)
	if p == null:
		return null
	for c in p.get_children():
		if c is CollisionShape3D and c.shape != null:
			return c.shape
	return null


## Player (capsule, height 2) resting on the floor top (y = 0.5) has its centre near y = 1.5.
static func _standing(ed) -> bool:
	var p = ed.play_find("Player")
	return p != null and p.position.y > 1.2 and p.position.y < 1.9


static func _has_actions(ed, names: Array) -> bool:
	var have = ed.input_actions()
	for n in names:
		if not n in have:
			return false
	return true


static func _follow_cam_ok(ed) -> bool:
	var c = ed.find("Player/Camera3D")
	return c is Camera3D and c.current and c.position.z > 2.0 and c.position.y > 1.0 and c.rotation_degrees.x < -5.0


static func _player3d_script_ok(src: String) -> bool:
	return src.contains("move_and_slide()") and src.contains("Input.get_vector(") and src.contains("is_action_just_pressed(\"jump\")") and src.contains("velocity.y")


static func _sol_ball(ed) -> void:
	ed.add_node("", "CSGBox3D", "Floor")
	ed.set_prop("Floor", "size", Vector3(10, 1, 10))
	ed.set_prop("Floor", "use_collision", true)
	ed.set_prop("Floor", "color", Color("#7cb342"))
	ed.add_node("", "RigidBody3D", "Ball")
	ed.set_prop("Ball", "position", Vector3(0, 4, 0))
	ed.add_node("Ball", "MeshInstance3D")
	ed.set_prop("Ball/MeshInstance3D", "mesh", "sphere")
	ed.set_prop("Ball/MeshInstance3D", "mesh_size", Vector3(1, 1, 1))
	ed.set_prop("Ball/MeshInstance3D", "color", Color("#ef5350"))
	ed.add_node("Ball", "CollisionShape3D")
	ed.set_prop("Ball/CollisionShape3D", "shape", "sphere")
	ed.set_prop("Ball/CollisionShape3D", "shape_radius", 0.5)
	ed.play()


static func _sol_gravity(ed) -> void:
	ed.attach_script("Player", GRAVITY_SRC)
	ed.play()


static func _sol_walk(ed) -> void:
	ed.add_input_action("move_left", ["A"])
	ed.add_input_action("move_right", ["D"])
	ed.add_input_action("move_forward", ["W"])
	ed.add_input_action("move_back", ["S"])
	ed.set_script_source("Player", WALK_SRC)
	ed.play()


static func _add_follow_cam(ed) -> void:
	ed.delete_node("Camera3D")
	ed.add_node("Player", "Camera3D")
	ed.set_prop("Player/Camera3D", "position", Vector3(0, 3, 6))
	ed.set_prop("Player/Camera3D", "rotation_degrees", Vector3(-25, 0, 0))
	ed.set_prop("Player/Camera3D", "current", true)


static func _sol_jump_cam(ed) -> void:
	ed.add_input_action("jump", ["Space"])
	ed.set_script_source("Player", PLAYER3D_SRC)
	_add_follow_cam(ed)
	ed.play()


static func _sol_bit3d(ed) -> void:
	ed.add_node("", "CharacterBody3D", "Player")
	ed.set_prop("Player", "position", Vector3(0, 2, 2))
	ed.add_node("Player", "MeshInstance3D")
	ed.set_prop("Player/MeshInstance3D", "mesh", "capsule")
	ed.set_prop("Player/MeshInstance3D", "mesh_size", Vector3(1, 2, 1))
	ed.set_prop("Player/MeshInstance3D", "color", Color("#26c6da"))
	ed.add_node("Player", "CollisionShape3D")
	ed.set_prop("Player/CollisionShape3D", "shape", "capsule")
	ed.set_prop("Player/CollisionShape3D", "shape_radius", 0.5)
	ed.set_prop("Player/CollisionShape3D", "shape_height", 2.0)
	_add_follow_cam(ed)
	ed.add_input_action("move_left", ["A"])
	ed.add_input_action("move_right", ["D"])
	ed.add_input_action("move_forward", ["W"])
	ed.add_input_action("move_back", ["S"])
	ed.add_input_action("jump", ["Space"])
	ed.attach_script("Player", PLAYER3D_SRC)
	ed.play()
