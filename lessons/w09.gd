extends RefCounted
## World 9 — Physics Bodies: CharacterBody2D, CollisionShape2D, StaticBody2D, velocity, gravity, jump, Input Map.


static func world() -> Dictionary:
	return {
		"id": "w09",
		"title": "Physics Bodies",
		"blurb": "Gravity, floors and jumping: build a player that feels like a real platformer hero.",
		"color": Color("#90a4ae"),
		"lessons": [
			{
				"id": "w09_l1",
				"title": "Bodies & Collision Shapes",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "For things that bump into each other, Godot has [b]physics bodies[/b]:\n• [code]CharacterBody2D[/code] — the player, moved by your code\n• [code]StaticBody2D[/code] — floors and walls that never move\n• [code]RigidBody2D[/code] — crates and balls pushed around by physics\nA body is invisible and ghostly until you give it a [code]CollisionShape2D[/code] child with a [b]Shape[/b].",
					},
					{
						"type": "quiz",
						"q": "Which body should the ground of your level be?",
						"choices": ["StaticBody2D", "CharacterBody2D", "RigidBody2D"],
						"answer": 0,
						"why": "The ground never moves, so it's static. Solid as a rock (literally).",
					},
					{
						"type": "quiz",
						"q": "Your CharacterBody2D falls straight through the floor. What's the most likely cause?",
						"choices": ["It has no CollisionShape2D (or its Shape is empty)", "The sprite is too small", "You forgot a print()"],
						"answer": 0,
						"why": "No shape, no collisions. Godot even shows a yellow warning triangle in the Scene dock for this.",
					},
					{
						"type": "editor",
						"task": "Build a proper physics player: a body, a picture and a hitbox.",
						"project": {
							"scenes": {"main.tscn": {"type": "Node2D", "name": "Main"}},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Select Main, click [b]+[/b] and add a [b]CharacterBody2D[/b]. Rename it [b]Player[/b]",
								"check": func(ed): return ed.find("Player") is CharacterBody2D,
							},
							{
								"text": "Select Player and add a [b]Sprite2D[/b] child with the texture [code]bit.svg[/code]",
								"check": func(ed): return _child_with_tex(ed, "Player", "bit.svg"),
							},
							{
								"text": "Add a [b]CollisionShape2D[/b] child to Player",
								"check": func(ed): return _child_of_type(ed, "Player", "CollisionShape2D") != null,
							},
							{
								"text": "In the Inspector, click the empty [b]Shape[/b] slot and pick [b]New RectangleShape2D[/b]",
								"check": func(ed): return _shape_class(ed, "Player") == "RectangleShape2D",
							},
						],
						"solution": func(ed): _sol_body(ed),
						"hints": [
							"Select the node you want as the parent [i]before[/i] pressing + — the new node becomes its child.",
							"Drag bit.svg from the FileSystem dock onto the Sprite2D's Texture.",
							"Select the CollisionShape2D, then in the Inspector click [b]<empty>[/b] next to Shape and choose New RectangleShape2D.",
						],
					},
					{
						"type": "order",
						"task": "Order the Scene tree of a typical player, from the root down: the picture comes before the hitbox.",
						"lines": ["Player (CharacterBody2D)", "\tSprite2D", "\tCollisionShape2D"],
						"distractors": ["\tStaticBody2D"],
					},
				],
			},
			{
				"id": "w09_l2",
				"title": "Floors & Falling Crates",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"image": "crate.svg",
						"text": "Let's watch physics do its magic without writing a single line of code! A [code]RigidBody2D[/code] falls by itself thanks to gravity, and a [code]StaticBody2D[/code] floor catches it. All you need is the right nodes and shapes.",
					},
					{
						"type": "editor",
						"task": "Drop a crate onto a floor.",
						"project": {
							"scenes": {"main.tscn": {"type": "Node2D", "name": "Main"}},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]StaticBody2D[/b] named [b]Floor[/b] and set its Position to [code](576, 560)[/code]",
								"check": func(ed): return ed.find("Floor") is StaticBody2D and ed.find("Floor").position.distance_to(Vector2(576, 560)) < 20.0,
							},
							{
								"text": "Give Floor a [b]Sprite2D[/b] with [code]platform.svg[/code] and a [b]CollisionShape2D[/b] with a [b]New RectangleShape2D[/b] (size [code]192 × 32[/code])",
								"check": func(ed): return _child_with_tex(ed, "Floor", "platform.svg") and _shape_class(ed, "Floor") == "RectangleShape2D",
							},
							{
								"text": "Add a [b]RigidBody2D[/b] named [b]Crate[/b] at [code](576, 200)[/code]",
								"check": func(ed): return ed.find("Crate") is RigidBody2D and ed.find("Crate").position.y < 400.0,
							},
							{
								"text": "Give Crate a Sprite2D with [code]crate.svg[/code] and a CollisionShape2D with a RectangleShape2D (64 × 64)",
								"check": func(ed): return _child_with_tex(ed, "Crate", "crate.svg") and _shape_class(ed, "Crate") == "RectangleShape2D",
							},
							{
								"text": "Press [b]Run Project ▶[/b] and watch the crate land on the floor",
								"play": true,
								"check": func(ed): return ed.play_find("Crate") != null and ed.play_find("Crate").position.y > 400.0 and ed.play_find("Crate").position.y < 545.0,
							},
						],
						"solution": func(ed): _sol_crate(ed),
						"hints": [
							"Add Floor and Crate as children of Main, then add each one's Sprite2D and CollisionShape2D as [i]their[/i] children.",
							"For each CollisionShape2D: Inspector > Shape > New RectangleShape2D, then click the shape to edit its Size.",
							"Floor shape size: x 192, y 32. Crate shape size: x 64, y 64. Then press F5!",
						],
					},
					{
						"type": "quiz",
						"q": "You pressed Play and the crate fell [i]through[/i] the floor. Which is NOT a likely reason?",
						"choices": ["The crate's sprite is brown", "The floor has no shape", "The floor's shape is in the wrong place"],
						"answer": 0,
						"why": "Pictures don't collide — only shapes do. Colours are just for looks.",
					},
					{
						"type": "quiz",
						"q": "Which body would you use for a bouncy ball that rolls down a hill on its own?",
						"choices": ["RigidBody2D", "StaticBody2D", "CharacterBody2D"],
						"answer": 0,
						"why": "RigidBody2D is moved by the physics engine: gravity, bounces, pushes.",
					},
				],
			},
			{
				"id": "w09_l3",
				"title": "Velocity & Gravity",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [code]CharacterBody2D[/code] doesn't fall by itself — [i]you[/i] are in charge. It has a [code]velocity[/code] (pixels per second). Each physics frame in [code]_physics_process(delta)[/code]: add gravity to [code]velocity.y[/code], then call [code]move_and_slide()[/code] — it moves the body and stops it at walls and floors.",
					},
					{
						"type": "quiz",
						"q": "Where should physics movement code go?",
						"choices": ["_physics_process(delta)", "_ready()", "print()"],
						"answer": 0,
						"why": "_physics_process runs at a steady rate in step with the physics engine. Perfect for bodies.",
					},
					{
						"type": "code",
						"task": "Gravity maths! Write [code]fall(vy, gravity, delta)[/code] that returns the new falling speed: [code]vy + gravity * delta[/code].",
						"starter": r"""
extends Node

func fall(vy, gravity, delta):
	return vy
""",
						"solution": r"""
extends Node

func fall(vy, gravity, delta):
	return vy + gravity * delta
""",
						"hints": [
							"Each frame, gravity adds a little more downward speed.",
							"[code]return vy + gravity * delta[/code]",
						],
						"checks": [
							{"call": "fall", "args": [0, 980, 0.5], "expect": 490.0},
							{"call": "fall", "args": [100, 1000, 0.1], "expect": 200.0},
						],
					},
					{
						"type": "editor",
						"task": "Your Player floats in the air like a balloon. Give it gravity!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(576, 200)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
										]},
										{"type": "StaticBody2D", "name": "Floor", "props": {"position": Vector2(576, 620)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://platform.svg", "scale": Vector2(6, 2)}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(1152, 64)}},
										]},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Attach a script to [b]Player[/b]",
								"check": func(ed): return ed.script_of("Player") != "",
							},
							{
								"text": "In [code]_physics_process(delta)[/code], add gravity: [code]velocity.y += 980 * delta[/code]",
								"check": func(ed): return ed.script_of("Player").contains("velocity.y"),
							},
							{
								"text": "Then call [code]move_and_slide()[/code]",
								"check": func(ed): return ed.script_of("Player").contains("move_and_slide()"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: Player should drop and land on the Floor",
								"play": true,
								"check": func(ed): return _landed(ed),
							},
						],
						"solution": func(ed): _sol_gravity(ed),
						"hints": [
							"Godot's CharacterBody2D template is a whole platformer already! For practice, write your own small one.",
							"Your script can be just: [code]extends CharacterBody2D[/code], then [code]func _physics_process(delta):[/code] with two indented lines.",
							"[code]velocity.y += 980 * delta[/code] and [code]move_and_slide()[/code]",
						],
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var velocity = Vector2(0, 0)
	for frame in range(3):
		velocity.y += 10
	print(velocity)
""",
						"choices": ["(0.0, 30.0)", "(0.0, 10.0)", "(30.0, 0.0)"],
						"answer": 0,
						"why": "Gravity keeps [i]adding[/i] speed every frame, so falls get faster and faster.",
					},
				],
			},
			{
				"id": "w09_l4",
				"title": "Jump & the Input Map",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Pros don't hard-code keys. They make [b]actions[/b] in [b]Project > Project Settings > Input Map[/b]: type a name like [code]jump[/code], click [b]Add[/b], then press [b]+[/b] to bind Space. In code: [code]Input.is_action_just_pressed(\"jump\")[/code] is true only on the frame the key goes down.",
					},
					{
						"type": "quiz",
						"q": "Why check [code]is_on_floor()[/code] before jumping?",
						"choices": ["So Bit can't jump again in mid-air forever", "So the floor jumps too", "It makes the jump higher"],
						"answer": 0,
						"why": "Without it, mashing Space lets you fly to the moon. (Fun, but not a platformer.)",
					},
					{
						"type": "quiz",
						"q": "What's the difference between [code]is_action_pressed[/code] and [code]is_action_just_pressed[/code]?",
						"choices": [
							"pressed = held down; just_pressed = only the first frame",
							"They are exactly the same",
							"just_pressed works only for the mouse",
						],
						"answer": 0,
						"why": "Use [i]pressed[/i] for walking (hold) and [i]just_pressed[/i] for jumping (tap).",
					},
					{
						"type": "editor",
						"task": "Teach Player to jump!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(576, 450)}, "script": GRAVITY_SRC, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
										]},
										{"type": "StaticBody2D", "name": "Floor", "props": {"position": Vector2(576, 620)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://platform.svg", "scale": Vector2(6, 2)}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(1152, 64)}},
										]},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Open [b]Project > Project Settings > Input Map[/b], add an action called [code]jump[/code] and bind it to [b]Space[/b]",
								"check": func(ed): return "jump" in ed.input_actions(),
							},
							{
								"text": "In Player's script, inside [code]_physics_process[/code]: [code]if Input.is_action_just_pressed(\"jump\") and is_on_floor():[/code]",
								"check": func(ed): return ed.script_of("Player").contains("is_action_just_pressed(\"jump\")") and ed.script_of("Player").contains("is_on_floor()"),
							},
							{
								"text": "...set [code]velocity.y = -500[/code] (negative = up!) — before [code]move_and_slide()[/code]",
								"check": func(ed): return ed.script_of("Player").contains("velocity.y = -"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]",
								"play": true,
								"check": func(ed): return ed.times_played > 0 and ed.play_find("Player") != null,
							},
							{
								"text": "Press Space in the game window and jump!",
								"manual": true,
								"check": func(ed): return ed.play_find("Player") != null and ed.play_find("Player").position.y < 480.0,
							},
						],
						"solution": func(ed): _sol_jump(ed),
						"hints": [
							"In Input Map: type [code]jump[/code] in the [i]Add New Action[/i] box, press Add, then click the [b]+[/b] next to it and press Space.",
							"Click the script icon next to Player in the Scene dock to open its script.",
							"Add, above move_and_slide(): [code]if Input.is_action_just_pressed(\"jump\") and is_on_floor():[/code] and indented under it [code]velocity.y = -500[/code]",
						],
					},
				],
			},
			{
				"id": "w09_l5",
				"title": "Boss: Platformer Player",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "platform.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Time to build the heart of every platformer: a player that runs, falls and jumps. First the brain (pure maths), then the full body in the editor. [code]Input.get_axis(\"move_left\", \"move_right\")[/code] gives -1, 0 or 1 — perfect for walking.",
					},
					{
						"type": "code",
						"task": "Write the movement brain [code]next_velocity(v, dir, jump, on_floor, delta)[/code]:\n1. [code]v.x = dir * SPEED[/code]\n2. if [b]not[/b] on_floor, add [code]GRAVITY * delta[/code] to [code]v.y[/code]\n3. if jump [b]and[/b] on_floor, set [code]v.y = JUMP[/code]\n4. return v",
						"starter": r"""
extends Node

const SPEED = 300.0
const GRAVITY = 980.0
const JUMP = -450.0

func next_velocity(v: Vector2, dir: float, jump: bool, on_floor: bool, delta: float) -> Vector2:
	return v
""",
						"solution": r"""
extends Node

const SPEED = 300.0
const GRAVITY = 980.0
const JUMP = -450.0

func next_velocity(v: Vector2, dir: float, jump: bool, on_floor: bool, delta: float) -> Vector2:
	v.x = dir * SPEED
	if not on_floor:
		v.y += GRAVITY * delta
	if jump and on_floor:
		v.y = JUMP
	return v
""",
						"hints": [
							"Do the four steps in order, each on its own line or if-block.",
							"[code]if not on_floor:[/code] → [code]v.y += GRAVITY * delta[/code]",
							"[code]if jump and on_floor:[/code] → [code]v.y = JUMP[/code], then [code]return v[/code]",
						],
						"checks": [
							{"call": "next_velocity", "args": [Vector2(0, 0), 1.0, false, false, 0.5], "expect": Vector2(300, 490), "msg": "Walking right in mid-air: x = 300, and gravity adds 490 to y."},
							{"call": "next_velocity", "args": [Vector2(0, 0), -1.0, true, true, 0.5], "expect": Vector2(-300, -450), "msg": "Jumping from the floor should set y to JUMP."},
							{"call": "next_velocity", "args": [Vector2(0, 100), 0.0, true, false, 0.5], "expect": Vector2(0, 590), "msg": "No double jumps in mid-air!"},
						],
					},
					{
						"type": "editor",
						"task": "Build a complete platformer player from scratch, with a floor to stand on.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]CharacterBody2D[/b] named [b]Player[/b] near the top, with a Sprite2D ([code]bit.svg[/code]) and a CollisionShape2D (RectangleShape2D)",
								"check": func(ed): return ed.find("Player") is CharacterBody2D and _child_with_tex(ed, "Player", "bit.svg") and _shape_class(ed, "Player") != "",
							},
							{
								"text": "Add a [b]StaticBody2D[/b] named [b]Floor[/b] below Player, with a CollisionShape2D (RectangleShape2D, wide!)",
								"check": func(ed): return ed.find("Floor") is StaticBody2D and _shape_class(ed, "Floor") != "" and ed.find("Player") != null and ed.find("Floor").position.y > ed.find("Player").position.y + 60.0,
							},
							{
								"text": "In the Input Map add [code]move_left[/code] (A), [code]move_right[/code] (D) and [code]jump[/code] (Space)",
								"check": func(ed): return "move_left" in ed.input_actions() and "move_right" in ed.input_actions() and "jump" in ed.input_actions(),
							},
							{
								"text": "Script Player: gravity, [code]Input.get_axis(\"move_left\", \"move_right\")[/code] for velocity.x, jump on [code]is_action_just_pressed(\"jump\")[/code], and [code]move_and_slide()[/code]",
								"check": func(ed): return _platformer_script_ok(ed.script_of("Player")),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: Player should land and stand on the Floor",
								"play": true,
								"check": func(ed): return ed.play_find("Player") != null and ed.play_find("Player").is_on_floor(),
							},
							{
								"text": "Run left and right with A/D and jump with Space!",
								"manual": true,
								"check": func(ed): return ed.play_find("Player") != null and absf(ed.play_find("Player").velocity.x) > 1.0,
							},
						],
						"solution": func(ed): _sol_platformer(ed),
						"hints": [
							"Build Player like in lesson 1 and Floor like in lesson 2. Make the Floor shape wide, e.g. 1152 × 40, at Position (576, 560).",
							"Input Map: add each action, then press + to bind its key.",
							"Script: [code]velocity.x = Input.get_axis(\"move_left\", \"move_right\") * 300[/code], gravity [code]if not is_on_floor(): velocity.y += 980 * delta[/code], the jump if-block, then [code]move_and_slide()[/code].",
						],
					},
					{
						"type": "quiz",
						"q": "[code]Input.get_axis(\"move_left\", \"move_right\")[/code] returns what while you hold only [b]A[/b] (move_left)?",
						"choices": ["-1", "1", "0"],
						"answer": 0,
						"why": "Negative side = first action. Multiply by your speed and you're walking left!",
					},
				],
			},
		],
	}


const GRAVITY_SRC := r"""extends CharacterBody2D

var gravity = 980.0


func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	move_and_slide()
"""

const JUMP_SRC := r"""extends CharacterBody2D

var gravity = 980.0


func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -500
	move_and_slide()
"""

const PLATFORMER_SRC := r"""extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -500.0
var gravity = 980.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	velocity.x = Input.get_axis("move_left", "move_right") * SPEED
	move_and_slide()
"""


static func _child_of_type(ed, parent_path: String, type: String) -> Node:
	var p = ed.find(parent_path)
	if p == null:
		return null
	for c in p.get_children():
		if c.get_class() == type:
			return c
	return null


static func _child_with_tex(ed, parent_path: String, file: String) -> bool:
	var p = ed.find(parent_path)
	if p == null:
		return false
	for c in p.get_children():
		if c is Sprite2D and ed.texture_name(c) == file:
			return true
	return false


## Class name of the first CollisionShape2D child's shape ("" if none).
static func _shape_class(ed, parent_path: String) -> String:
	var cs = _child_of_type(ed, parent_path, "CollisionShape2D")
	if cs == null or cs.shape == null:
		return ""
	return cs.shape.get_class()


static func _landed(ed) -> bool:
	var p = ed.play_find("Player")
	return p != null and p.position.y > 450.0 and p.position.y < 590.0


static func _platformer_script_ok(src: String) -> bool:
	return src.contains("move_and_slide()") and src.contains("get_axis") and src.contains("is_action_just_pressed(\"jump\")") and src.contains("velocity.y")


static func _sol_body(ed) -> void:
	ed.add_node("", "CharacterBody2D", "Player")
	ed.add_node("Player", "Sprite2D")
	ed.set_prop("Player/Sprite2D", "texture", "res://bit.svg")
	ed.add_node("Player", "CollisionShape2D")
	ed.set_prop("Player/CollisionShape2D", "shape", "rect")
	ed.set_prop("Player/CollisionShape2D", "shape_size", Vector2(56, 64))


static func _sol_crate(ed) -> void:
	ed.add_node("", "StaticBody2D", "Floor")
	ed.set_prop("Floor", "position", Vector2(576, 560))
	ed.add_node("Floor", "Sprite2D")
	ed.set_prop("Floor/Sprite2D", "texture", "res://platform.svg")
	ed.add_node("Floor", "CollisionShape2D")
	ed.set_prop("Floor/CollisionShape2D", "shape", "rect")
	ed.set_prop("Floor/CollisionShape2D", "shape_size", Vector2(192, 32))
	ed.add_node("", "RigidBody2D", "Crate")
	ed.set_prop("Crate", "position", Vector2(576, 200))
	ed.add_node("Crate", "Sprite2D")
	ed.set_prop("Crate/Sprite2D", "texture", "res://crate.svg")
	ed.add_node("Crate", "CollisionShape2D")
	ed.set_prop("Crate/CollisionShape2D", "shape", "rect")
	ed.set_prop("Crate/CollisionShape2D", "shape_size", Vector2(64, 64))
	ed.play()


static func _sol_gravity(ed) -> void:
	ed.attach_script("Player", GRAVITY_SRC)
	ed.play()


static func _sol_jump(ed) -> void:
	ed.add_input_action("jump", ["Space"])
	ed.set_script_source("Player", JUMP_SRC)
	ed.play()


static func _sol_platformer(ed) -> void:
	ed.add_node("", "CharacterBody2D", "Player")
	ed.set_prop("Player", "position", Vector2(300, 300))
	ed.add_node("Player", "Sprite2D")
	ed.set_prop("Player/Sprite2D", "texture", "res://bit.svg")
	ed.add_node("Player", "CollisionShape2D")
	ed.set_prop("Player/CollisionShape2D", "shape", "rect")
	ed.set_prop("Player/CollisionShape2D", "shape_size", Vector2(56, 64))
	ed.add_node("", "StaticBody2D", "Floor")
	ed.set_prop("Floor", "position", Vector2(576, 560))
	ed.add_node("Floor", "Sprite2D")
	ed.set_prop("Floor/Sprite2D", "texture", "res://platform.svg")
	ed.set_prop("Floor/Sprite2D", "scale", Vector2(6, 1.25))
	ed.add_node("Floor", "CollisionShape2D")
	ed.set_prop("Floor/CollisionShape2D", "shape", "rect")
	ed.set_prop("Floor/CollisionShape2D", "shape_size", Vector2(1152, 40))
	ed.add_input_action("move_left", ["A"])
	ed.add_input_action("move_right", ["D"])
	ed.add_input_action("jump", ["Space"])
	ed.attach_script("Player", PLATFORMER_SRC)
	ed.play()
