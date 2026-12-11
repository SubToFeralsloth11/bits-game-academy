extends RefCounted
## World 8 — Making Things Move: _process, position, Vector2, delta, rotation/scale/modulate, input, direction.


static func world() -> Dictionary:
	return {
		"id": "w08",
		"title": "Making Things Move",
		"blurb": "Roll, spin, grow and steer: your code finally drives Bit around.",
		"color": Color("#ffd54f"),
		"lessons": [
			{
				"id": "w08_l1",
				"title": "Every Frame: _process()",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Games are flipbooks: about 60 pictures ([b]frames[/b]) per second. Godot calls [code]_process(delta)[/code] on your script [b]every frame[/b]. Change [code]position[/code] a tiny bit each frame and — boom — movement!",
						"example": r"""
extends Node2D

func _ready():
	position = Vector2(100, 50)
	print(position)
	position.x += 25
	print(position)
""",
					},
					{
						"type": "quiz",
						"q": "How often does Godot call [code]_process()[/code]?",
						"choices": ["Every frame (about 60 times a second)", "Once, at the start", "Only when you click"],
						"answer": 0,
						"why": "That's why it's the place for anything that changes over time: movement, timers, animations.",
					},
					{
						"type": "stage",
						"task": "Roll Bit to the flag! In [code]_process[/code], add 5 to [code]position.x[/code] every frame.",
						"setup": {"start": Vector2(80, 180), "goal": Vector2(560, 180)},
						"seconds": 10,
						"starter": r"""
extends Node2D

func _process(delta):
	pass
""",
						"solution": r"""
extends Node2D

func _process(delta):
	position.x += 5
""",
						"hints": [
							"x grows to the right.",
							"Replace [code]pass[/code] with [code]position.x += 5[/code]",
						],
						"checks": [
							{"reach_goal": true, "msg": "Bit needs to reach the flag on the right."},
						],
					},
					{
						"type": "read",
						"text": "Plot twist: in Godot, [b]y grows DOWNWARD[/b]. The top of the screen is y = 0. So to go [i]up[/i], you make y [i]smaller[/i]. Screens have worked like this since the old days of TVs.",
					},
					{
						"type": "stage",
						"task": "The flag is way up high. Make Bit fly [b]up[/b] to it!",
						"setup": {"start": Vector2(320, 320), "goal": Vector2(320, 50)},
						"seconds": 10,
						"starter": r"""
extends Node2D

func _process(delta):
	position.y += 5
""",
						"solution": r"""
extends Node2D

func _process(delta):
	position.y -= 5
""",
						"hints": [
							"Right now Bit sinks. Up means y gets smaller.",
							"Use [code]position.y -= 5[/code]",
						],
						"checks": [
							{"reach_goal": true, "msg": "Up, up and away! (y must get smaller.)"},
						],
					},
				],
			},
			{
				"id": "w08_l2",
				"title": "Speed × delta",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Problem: a fast computer runs more frames, so \"+5 per frame\" moves faster on it! Fix: multiply by [code]delta[/code], the seconds since the last frame (about 0.016). [code]position.x += 200 * delta[/code] means [b]200 pixels per second[/b] on every computer.",
					},
					{
						"type": "quiz",
						"q": "Why multiply speed by [code]delta[/code]?",
						"choices": [
							"So movement is the same speed on slow and fast computers",
							"So Bit moves only once",
							"Because Godot crashes otherwise",
						],
						"answer": 0,
						"why": "Speed × time = distance. That's literally physics class, and now it's game dev class too.",
					},
					{
						"type": "stage",
						"task": "Collect all 3 coins. Move right at [code]speed[/code] pixels per second using [code]delta[/code].",
						"setup": {"start": Vector2(80, 180), "coins": [Vector2(200, 180), Vector2(340, 180), Vector2(480, 180)]},
						"seconds": 8,
						"starter": r"""
extends Node2D

var speed = 200

func _process(delta):
	pass
""",
						"solution": r"""
extends Node2D

var speed = 200

func _process(delta):
	position.x += speed * delta
""",
						"hints": [
							"Distance this frame = speed × delta.",
							"[code]position.x += speed * delta[/code]",
						],
						"checks": [
							{"code_has": "delta", "msg": "Multiply by [code]delta[/code]!"},
							{"all_coins": true, "msg": "Grab every coin!"},
						],
					},
					{
						"type": "predict",
						"code": r"""
extends Node2D

func _ready():
	position = Vector2(10, 20)
	position += Vector2(5, -20)
	print(position)
""",
						"choices": ["(15.0, 0.0)", "(15, 0)", "(5.0, -20.0)"],
						"answer": 0,
						"why": "Vectors add x with x and y with y: (10+5, 20−20). Godot prints vector parts as floats.",
					},
					{
						"type": "stage",
						"task": "Coins on a slope! Use a [code]Vector2[/code] velocity to move [b]right and up at once[/b]: grab all coins and reach the flag.",
						"setup": {"start": Vector2(80, 300), "coins": [Vector2(200, 240), Vector2(320, 180), Vector2(440, 120)], "goal": Vector2(560, 60)},
						"seconds": 8,
						"starter": r"""
extends Node2D

var velocity = Vector2(200, 0)

func _process(delta):
	position += velocity * delta
""",
						"solution": r"""
extends Node2D

var velocity = Vector2(200, -100)

func _process(delta):
	position += velocity * delta
""",
						"hints": [
							"For every 2 pixels right, the coins go 1 pixel up.",
							"Up is negative y. Try [code]Vector2(200, -100)[/code].",
						],
						"checks": [
							{"all_coins": true, "msg": "Aim the velocity so Bit rolls over every coin."},
							{"reach_goal": true},
						],
					},
					{
						"type": "editor",
						"task": "Same trick in the real editor: make the Hero cruise across the game window.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Hero", "props": {"texture": "res://bit.svg", "position": Vector2(150, 324)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Attach a script to [b]Hero[/b] (right-click > Attach Script)",
								"check": func(ed): return ed.script_of("Hero") != "",
							},
							{
								"text": "In [code]_process(delta)[/code], move right: [code]position.x += 300 * delta[/code]",
								"check": func(ed): return ed.script_of("Hero").contains("delta") and ed.script_of("Hero").contains("position"),
							},
							{
								"text": "Press [b]Run Project ▶[/b] (F5) and watch Hero zoom off",
								"play": true,
								"check": func(ed): return ed.play_find("Hero") != null and ed.play_find("Hero").position.x > 300.0,
							},
						],
						"solution": func(ed): _sol_cruise(ed),
						"hints": [
							"Godot's script template already has [code]func _process(delta: float) -> void:[/code] for you.",
							"Replace its [code]pass[/code] with [code]position.x += 300 * delta[/code], then press ▶.",
						],
					},
				],
			},
			{
				"id": "w08_l3",
				"title": "Spin, Grow & Glow",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Position isn't the only thing you can change! [code]rotation_degrees[/code] spins a node, [code]scale[/code] (a Vector2) resizes it, and [code]modulate[/code] tints its colour: [code]modulate = Color.GOLD[/code]. Mix them for power-ups and juicy effects.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node2D

func _ready():
	scale = Vector2(2, 2)
	scale *= 1.5
	print(scale)
""",
						"choices": ["(3.0, 3.0)", "(3.5, 3.5)", "(2.0, 2.0)"],
						"answer": 0,
						"why": "Multiplying a Vector2 by 1.5 scales both parts: 2 × 1.5 = 3.",
					},
					{
						"type": "stage",
						"task": "Victory dance! Spin Bit at 360 degrees per second until he's done [b]two full spins[/b] (720°).",
						"setup": {"start": Vector2(320, 180)},
						"seconds": 6,
						"starter": r"""
extends Node2D

func _process(delta):
	pass
""",
						"solution": r"""
extends Node2D

func _process(delta):
	rotation_degrees += 360 * delta
""",
						"hints": [
							"Add to [code]rotation_degrees[/code] every frame.",
							"[code]rotation_degrees += 360 * delta[/code]",
						],
						"checks": [
							{"custom": func(ctx): return "" if ctx.node.rotation_degrees >= 720.0 else "Keep spinning: %d° so far, 720° needed." % int(ctx.node.rotation_degrees)},
						],
					},
					{
						"type": "stage",
						"task": "Power-up! Turn Bit [code]Color.GOLD[/code] in [code]_ready()[/code], then grow him in [code]_process[/code] until his scale reaches 2.",
						"setup": {"start": Vector2(320, 180)},
						"seconds": 6,
						"starter": r"""
extends Node2D

func _ready():
	pass

func _process(delta):
	pass
""",
						"solution": r"""
extends Node2D

func _ready():
	modulate = Color.GOLD

func _process(delta):
	if scale.x < 2.0:
		scale += Vector2(1, 1) * delta
""",
						"hints": [
							"[code]modulate = Color.GOLD[/code] in _ready.",
							"In _process: [code]if scale.x < 2.0:[/code] then [code]scale += Vector2(1, 1) * delta[/code]",
						],
						"checks": [
							{"custom": func(ctx): return "" if ctx.node.modulate.is_equal_approx(Color.GOLD) else "Set [code]modulate = Color.GOLD[/code]."},
							{"custom": func(ctx): return "" if ctx.node.scale.x >= 1.95 else "Grow until scale.x reaches 2."},
						],
					},
					{
						"type": "quiz",
						"q": "Which line makes a sprite twice as big?",
						"choices": ["scale = Vector2(2, 2)", "position = Vector2(2, 2)", "rotation_degrees = 2"],
						"answer": 0,
						"why": "Scale multiplies the size. (1, 1) is normal, (2, 2) is double, (0.5, 0.5) is half.",
					},
				],
			},
			{
				"id": "w08_l4",
				"title": "Keyboard Control",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Time to take the wheel! [code]Input.is_action_pressed(\"ui_right\")[/code] is [code]true[/code] while the right arrow is held. Godot has built-in actions [code]ui_left[/code], [code]ui_right[/code], [code]ui_up[/code] and [code]ui_down[/code] for the arrow keys.",
					},
					{
						"type": "quiz",
						"q": "Holding the [b]up[/b] arrow should move Bit up. Which line goes inside [code]if Input.is_action_pressed(\"ui_up\"):[/code]?",
						"choices": ["position.y -= speed * delta", "position.y += speed * delta", "position.x -= speed * delta"],
						"answer": 0,
						"why": "Up = smaller y. Remember the upside-down screen!",
					},
					{
						"type": "stage",
						"task": "Drive Bit with the arrow keys! Handle [b]all four[/b] arrows, then grab the coins (or just cruise around for 15 seconds).",
						"setup": {"start": Vector2(320, 180), "coins": [Vector2(100, 60), Vector2(540, 60), Vector2(100, 300), Vector2(540, 300)], "input": true},
						"seconds": 20,
						"starter": r"""
extends Node2D

var speed = 250

func _process(delta):
	if Input.is_action_pressed("ui_right"):
		position.x += speed * delta
""",
						"solution": r"""
extends Node2D

var speed = 250

func _process(delta):
	if Input.is_action_pressed("ui_right"):
		position.x += speed * delta
	if Input.is_action_pressed("ui_left"):
		position.x -= speed * delta
	if Input.is_action_pressed("ui_down"):
		position.y += speed * delta
	if Input.is_action_pressed("ui_up"):
		position.y -= speed * delta
""",
						"hints": [
							"Copy the ui_right block three times and change the action and the sign.",
							"Left is [code]x -=[/code], down is [code]y +=[/code], up is [code]y -=[/code].",
						],
						"checks": [
							{"code_has": "ui_left", "msg": "Handle the left arrow ([code]ui_left[/code])."},
							{"code_has": "ui_up", "msg": "Handle the up arrow ([code]ui_up[/code])."},
							{"code_has": "ui_down", "msg": "Handle the down arrow ([code]ui_down[/code])."},
							{"custom": func(ctx): return "" if ctx.stage.coins_left == 0 or ctx.time > 15.0 else "Drive around and grab the coins!"},
						],
					},
					{
						"type": "fix",
						"task": "Bit's controls are reversed! Pressing left moves him right. Fix [code]move_left[/code] so it [b]returns[/b] the new x position: x minus speed × delta.",
						"starter": r"""
extends Node

func move_left(x, speed, delta):
	return x + speed * delta
""",
						"solution": r"""
extends Node

func move_left(x, speed, delta):
	return x - speed * delta
""",
						"hints": [
							"Left means x gets smaller.",
							"Change the [code]+[/code] to a [code]-[/code].",
						],
						"checks": [
							{"call": "move_left", "args": [100, 50, 0.5], "expect": 75.0},
							{"call": "move_left", "args": [10, 100, 0.1], "expect": 0.0},
						],
					},
				],
			},
			{
				"id": "w08_l5",
				"title": "Boss: Robo Rally",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"text": "[color=#ffd166]BOSS LEVEL![/color] To move [i]towards[/i] something, subtract positions: [code]target - position[/code] points at it. [code].normalized()[/code] shrinks that arrow to length 1 (a pure [b]direction[/b]), so multiplying by speed is fair in every direction — even diagonals. [code]position.move_toward(target, step)[/code] does it all and never overshoots.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print(Vector2(3, 4).length())
	print(Vector2(0, 7).normalized())
""",
						"choices": ["5.0\n(0.0, 1.0)", "7.0\n(0.0, 7.0)", "5\n(0, 1)"],
						"answer": 0,
						"why": "A 3-4-5 triangle! And normalizing (0, 7) keeps the direction (straight down) with length 1.",
					},
					{
						"type": "code",
						"task": "Write [code]direction_to(from, to)[/code] that returns the [b]normalized[/b] direction from one point to another.",
						"starter": r"""
extends Node

func direction_to(from, to):
	return to - from
""",
						"solution": r"""
extends Node

func direction_to(from, to):
	return (to - from).normalized()
""",
						"hints": [
							"The arrow is [code]to - from[/code]. Now make its length 1.",
							"[code]return (to - from).normalized()[/code]",
						],
						"checks": [
							{"call": "direction_to", "args": [Vector2(0, 0), Vector2(0, 5)], "expect": Vector2(0, 1)},
							{"call": "direction_to", "args": [Vector2(10, 0), Vector2(4, 0)], "expect": Vector2(-1, 0)},
						],
					},
					{
						"type": "stage",
						"task": "Robo Rally! Visit each point in [code]targets[/code] in order (that grabs every coin and ends at the flag). Use [code]move_toward[/code] towards [code]targets[0][/code], and [code]remove_at(0)[/code] once you arrive.",
						"setup": {"start": Vector2(80, 180), "coins": [Vector2(200, 70), Vector2(360, 300), Vector2(480, 80)], "goal": Vector2(580, 300)},
						"seconds": 12,
						"starter": r"""
extends Node2D

var targets = [Vector2(200, 70), Vector2(360, 300), Vector2(480, 80), Vector2(580, 300)]
var speed = 300.0

func _process(delta):
	if targets.is_empty():
		return
	var target = targets[0]
	# move towards target, then remove it once reached
""",
						"solution": r"""
extends Node2D

var targets = [Vector2(200, 70), Vector2(360, 300), Vector2(480, 80), Vector2(580, 300)]
var speed = 300.0

func _process(delta):
	if targets.is_empty():
		return
	var target = targets[0]
	position = position.move_toward(target, speed * delta)
	if position == target:
		targets.remove_at(0)
""",
						"hints": [
							"[code]position = position.move_toward(target, speed * delta)[/code]",
							"Then [code]if position == target:[/code] remove the first target with [code]targets.remove_at(0)[/code].",
						],
						"checks": [
							{"code_has": "move_toward|normalized", "msg": "Steer with [code]move_toward[/code] (or a normalized direction)."},
							{"all_coins": true, "msg": "Visit every coin."},
							{"reach_goal": true, "msg": "Finish at the flag!"},
						],
					},
					{
						"type": "editor",
						"task": "Final lap: give the Hero real keyboard controls in the editor, with one tidy line for direction.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
										{"type": "Sprite2D", "name": "Hero", "props": {"texture": "res://bit.svg", "position": Vector2(576, 324)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Attach a script to [b]Hero[/b]",
								"check": func(ed): return ed.script_of("Hero") != "",
							},
							{
								"text": "In [code]_process[/code], read the arrows with [code]Input.get_vector(\"ui_left\", \"ui_right\", \"ui_up\", \"ui_down\")[/code]",
								"check": func(ed): return ed.script_of("Hero").contains("Input.get_vector"),
							},
							{
								"text": "Move with [code]position += direction * speed * delta[/code]",
								"check": func(ed): return ed.script_of("Hero").contains("delta") and ed.script_of("Hero").contains("position"),
							},
							{
								"text": "Press [b]Run Project ▶[/b] (F5)",
								"play": true,
								"check": func(ed): return ed.times_played > 0 and ed.play_find("Hero") != null,
							},
							{
								"text": "Drive Hero around with the arrow keys!",
								"manual": true,
								"check": func(ed): return ed.play_find("Hero") != null and ed.play_find("Hero").position.distance_to(Vector2(576, 324)) > 50.0,
							},
						],
						"solution": func(ed): _sol_drive(ed),
						"hints": [
							"[code]Input.get_vector[/code] gives a ready-made normalized Vector2 from four actions.",
							"Inside _process: [code]var direction = Input.get_vector(\"ui_left\", \"ui_right\", \"ui_up\", \"ui_down\")[/code]",
							"Next line: [code]position += direction * 300 * delta[/code]. Then ▶ and use the arrows in the game window.",
						],
					},
				],
			},
		],
	}


const CRUISE_SRC := r"""extends Sprite2D


func _process(delta: float) -> void:
	position.x += 300 * delta
"""

const DRIVE_SRC := r"""extends Sprite2D

var speed = 300


func _process(delta: float) -> void:
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	position += direction * speed * delta
"""


static func _sol_cruise(ed) -> void:
	ed.attach_script("Hero", CRUISE_SRC)
	ed.play()


static func _sol_drive(ed) -> void:
	ed.attach_script("Hero", DRIVE_SRC)
	ed.play()
