extends RefCounted
## World 12 — Make a Real 2D Game: HUD, sounds, camera, win/lose, boss "Coin Climber".


static func world() -> Dictionary:
	return {
		"id": "w12",
		"title": "Make a Real 2D Game",
		"blurb": "Score, sounds, camera, victory: ship your first complete platformer, Coin Climber!",
		"color": Color("#ff8a65"),
		"lessons": [
			{
				"id": "w12_l1",
				"title": "HUD: Score on Screen",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [b]HUD[/b] (heads-up display) shows score, hearts and timers. Put a [code]Label[/code] inside a [code]CanvasLayer[/code]: a CanvasLayer is drawn on top of the game and [b]doesn't move with the camera[/b] — so your score stays glued to the corner.",
					},
					{
						"type": "quiz",
						"q": "Why put the score Label inside a CanvasLayer?",
						"choices": ["So it stays on screen even when the camera moves", "So it can collide with coins", "Labels only work inside CanvasLayers"],
						"answer": 0,
						"why": "Without it, the score would scroll away the moment Bit runs off to the right.",
					},
					{
						"type": "code",
						"task": "Arcade style! Write [code]score_text(n)[/code] that returns [code]SCORE 007[/code] for 7 — always 3 digits, padded with zeros. Tip: [code]%03d[/code] pads to 3 digits.",
						"starter": r"""
extends Node

func score_text(n):
	return "SCORE " + str(n)
""",
						"solution": r"""
extends Node

func score_text(n):
	return "SCORE %03d" % n
""",
						"hints": [
							"Format strings can pad: [code]\"%03d\" % 7[/code] gives [code]007[/code].",
							"[code]return \"SCORE %03d\" % n[/code]",
						],
						"checks": [
							{"call": "score_text", "args": [7], "expect": "SCORE 007"},
							{"call": "score_text", "args": [42], "expect": "SCORE 042"},
							{"call": "score_text", "args": [999], "expect": "SCORE 999"},
						],
					},
					{
						"type": "editor",
						"task": "Give the game a score display that updates from code.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": HUD_START_SRC,
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]CanvasLayer[/b] to Main and rename it [b]HUD[/b]",
								"check": func(ed): return ed.find("HUD") is CanvasLayer,
							},
							{
								"text": "Add a [b]Label[/b] under HUD named [b]ScoreLabel[/b], Text [code]Score: 0[/code]",
								"check": func(ed): return ed.find("HUD/ScoreLabel") is Label,
							},
							{
								"text": "In Main's [code]add_points()[/code], update the label: [code]$HUD/ScoreLabel.text = \"Score: %d\" % score[/code]",
								"check": func(ed): return ed.script_of("").contains("$HUD/ScoreLabel.text"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: the label should read [code]Score: 30[/code]",
								"play": true,
								"check": func(ed): return ed.play_find("HUD/ScoreLabel") != null and ed.play_find("HUD/ScoreLabel").text == "Score: 30",
							},
						],
						"solution": func(ed): _sol_hud(ed),
						"hints": [
							"Select Main, +, CanvasLayer. Rename with F2. Then select HUD and add the Label.",
							"Main's script already calls add_points(10) three times. Add one line at the end of add_points.",
							"[code]$HUD/ScoreLabel.text = \"Score: %d\" % score[/code] — mind the Tab.",
						],
					},
				],
			},
			{
				"id": "w12_l2",
				"title": "Sound Effects",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Sound makes games [i]feel[/i] good. Add an [code]AudioStreamPlayer[/code], drag a sound like [code]coin.wav[/code] from the FileSystem onto its [b]Stream[/b] property, then call [code]$CoinSound.play()[/code] whenever it should ring. Tick [b]Autoplay[/b] for sounds that start right away, like music.",
					},
					{
						"type": "quiz",
						"q": "Your coin sound never plays. The node and stream are set. What's missing?",
						"choices": ["Calling .play() on it when a coin is collected", "A CollisionShape2D", "A Camera2D"],
						"answer": 0,
						"why": "An AudioStreamPlayer waits quietly until you call [code]play()[/code] (or Autoplay is on).",
					},
					{
						"type": "editor",
						"task": "Bit is about to land on a coin. Make it go [i]ka-ching[/i]!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": SOUND_START_SRC,
									"children": [
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(576, 150)}, "script": FALL_SRC, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
										]},
										{"type": "Area2D", "name": "Coin", "props": {"position": Vector2(576, 400)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://coin.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "circle", "shape_radius": 16.0}},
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
								"text": "Add an [b]AudioStreamPlayer[/b] to Main named [b]CoinSound[/b]",
								"check": func(ed): return ed.find("CoinSound") is AudioStreamPlayer,
							},
							{
								"text": "Drag [code]coin.wav[/code] from the FileSystem dock onto its [b]Stream[/b] in the Inspector",
								"check": func(ed): return _stream_is(ed, "CoinSound", "coin.wav"),
							},
							{
								"text": "Add an AudioStreamPlayer named [b]Music[/b] with [code]win.wav[/code] and tick [b]Autoplay[/b]",
								"check": func(ed): return _stream_is(ed, "Music", "win.wav") and ed.find("Music").autoplay,
							},
							{
								"text": "In [code]_on_coin_body_entered[/code], call [code]$CoinSound.play()[/code]",
								"check": func(ed): return ed.script_of("").contains("$CoinSound.play()"),
							},
							{
								"text": "Press [b]Run Project ▶[/b] and listen!",
								"play": true,
								"check": func(ed): return ed.output.has("Coin!"),
							},
						],
						"solution": func(ed): _sol_sound(ed),
						"hints": [
							"Select Main, +, search [code]AudioStreamPlayer[/code]. Rename it with F2.",
							"Autoplay is a checkbox in the Inspector of the Music node.",
							"Main's script already has [code]_on_coin_body_entered[/code]. Add [code]$CoinSound.play()[/code] inside it.",
						],
					},
					{
						"type": "quiz",
						"q": "Which sound should use [b]Autoplay[/b]?",
						"choices": ["Background music", "The jump sound", "The coin sound"],
						"answer": 0,
						"why": "Music starts with the level. Jump and coin sounds wait for their moment.",
					},
				],
			},
			{
				"id": "w12_l3",
				"title": "Camera2D: Follow That Robot",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Levels are often bigger than the screen. Make a [code]Camera2D[/code] a [b]child of the Player[/b] and it follows Bit everywhere — children move with their parent! Tick [b]Position Smoothing > Enabled[/b] in the Inspector for a buttery smooth follow.",
					},
					{
						"type": "quiz",
						"q": "Where should the Camera2D go so it follows the player?",
						"choices": ["As a child of Player", "As a child of the Floor", "Inside the HUD CanvasLayer"],
						"answer": 0,
						"why": "Children ride along with their parent. Camera under Player = camera follows Player.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var cam_x = 0.0
	var player_x = 100.0
	for frame in range(2):
		cam_x = lerp(cam_x, player_x, 0.5)
		print(cam_x)
""",
						"choices": ["50.0\n75.0", "50.0\n100.0", "100.0\n100.0"],
						"answer": 0,
						"why": "[code]lerp[/code] moves halfway each time: 0 → 50 → 75. That's how smoothing catches up gently!",
					},
					{
						"type": "editor",
						"task": "The level is wide and Bit runs off-screen. Give him a camera!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(200, 480)}, "script": RUN_SRC, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
										]},
										{"type": "StaticBody2D", "name": "Floor", "props": {"position": Vector2(1500, 620)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://platform.svg", "scale": Vector2(16, 2)}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(3072, 64)}},
										]},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Select [b]Player[/b] and add a [b]Camera2D[/b] child",
								"check": func(ed): return ed.find("Player/Camera2D") is Camera2D,
							},
							{
								"text": "In the Inspector, tick [b]Position Smoothing > Enabled[/b]",
								"check": func(ed): return ed.find("Player/Camera2D") != null and ed.find("Player/Camera2D").position_smoothing_enabled,
							},
							{
								"text": "Press [b]Run Project ▶[/b] and watch the camera chase Bit",
								"play": true,
								"check": func(ed): return ed.play_find("Player/Camera2D") != null and ed.play_find("Player").position.x > 300.0,
							},
						],
						"solution": func(ed): _sol_camera(ed),
						"hints": [
							"Click Player first, so the new node becomes its child.",
							"Position Smoothing is a section in the Camera2D's Inspector — expand it and tick Enabled.",
						],
					},
				],
			},
			{
				"id": "w12_l4",
				"title": "Win & Lose",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"image": "flag.svg",
						"text": "A game needs an ending! Typical rules: touch the [b]flag[/b] → you win; fall off the world or lose all hearts → game over. Each rule is just an [code]if[/code] or a signal, plus a message on the HUD. Bonus pro move: [code]get_tree().reload_current_scene()[/code] restarts the level.",
					},
					{
						"type": "code",
						"task": "Write the referee: [code]game_state(coins_left, hp, fell)[/code] returns [code]\"lose\"[/code] if hp <= 0 [b]or[/b] fell is true, [code]\"win\"[/code] if coins_left is 0, otherwise [code]\"playing\"[/code]. Losing beats winning!",
						"starter": r"""
extends Node

func game_state(coins_left, hp, fell):
	return "playing"
""",
						"solution": r"""
extends Node

func game_state(coins_left, hp, fell):
	if hp <= 0 or fell:
		return "lose"
	if coins_left == 0:
		return "win"
	return "playing"
""",
						"hints": [
							"Check losing first, then winning, then return \"playing\".",
							"[code]if hp <= 0 or fell:[/code] → [code]return \"lose\"[/code]",
							"[code]if coins_left == 0:[/code] → [code]return \"win\"[/code]",
						],
						"checks": [
							{"call": "game_state", "args": [3, 2, false], "expect": "playing"},
							{"call": "game_state", "args": [0, 2, false], "expect": "win"},
							{"call": "game_state", "args": [0, 0, false], "expect": "lose", "msg": "Losing beats winning: 0 hp means lose."},
							{"call": "game_state", "args": [5, 3, true], "expect": "lose", "msg": "Falling off the world is a loss."},
						],
					},
					{
						"type": "editor",
						"task": "Bit drops right onto the goal flag. Make touching it win the game!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": WIN_START_SRC,
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(576, 150)}, "script": FALL_SRC, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
										]},
										{"type": "Area2D", "name": "Flag", "props": {"position": Vector2(576, 520)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://flag.svg"}},
										]},
										{"type": "StaticBody2D", "name": "Floor", "props": {"position": Vector2(576, 620)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://platform.svg", "scale": Vector2(6, 2)}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(1152, 64)}},
										]},
										{"type": "CanvasLayer", "name": "HUD", "children": [
											{"type": "Label", "name": "Message", "props": {"text": "", "position": Vector2(500, 60)}},
										]},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Give [b]Flag[/b] a CollisionShape2D with a RectangleShape2D (about 48 × 64)",
								"check": func(ed): return ed.find("Flag/CollisionShape2D") is CollisionShape2D and ed.find("Flag/CollisionShape2D").shape is RectangleShape2D,
							},
							{
								"text": "Connect Flag's [code]body_entered[/code] to [b]Main[/b]",
								"check": func(ed): return ed.has_connection("Flag", "body_entered"),
							},
							{
								"text": "In the new function call [code]win()[/code] (already written in Main's script)",
								"check": func(ed): return ed.script_of("").contains("\twin()"),
							},
							{
								"text": "Press [b]Run Project ▶[/b] — the HUD should shout [code]YOU WIN![/code]",
								"play": true,
								"check": func(ed): return ed.play_find("HUD/Message") != null and ed.play_find("HUD/Message").text == "YOU WIN!",
							},
						],
						"solution": func(ed): _sol_win(ed),
						"hints": [
							"Select Flag, +, CollisionShape2D, then Inspector > Shape > New RectangleShape2D.",
							"Node dock > Signals > double-click [code]body_entered[/code] > pick Main > Connect.",
							"Godot creates [code]_on_flag_body_entered(body)[/code]. Replace its pass with [code]win()[/code].",
						],
					},
					{
						"type": "quiz",
						"q": "Bit fell into a pit. Which line restarts the level from scratch?",
						"choices": [
							"get_tree().reload_current_scene()",
							"queue_free()",
							"print(\"restart\")",
						],
						"answer": 0,
						"why": "It reloads the whole scene — every coin, slime and score back to the start.",
					},
				],
			},
			{
				"id": "w12_l5",
				"title": "Boss: Coin Climber",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "coin.svg",
						"text": "[color=#ffd166]FINAL 2D BOSS![/color] Time to ship [b]Coin Climber[/b]: a hero who runs and jumps across platforms, a coin blueprint, a score HUD and a ka-ching sound. Two big build steps — everything you've learned, in one real game. Let's go!",
					},
					{
						"type": "editor",
						"task": "[b]Part 1: the level.[/b] Build the player, the controls and the platforms.",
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
								"text": "Add a [b]CharacterBody2D[/b] named [b]Player[/b] with a Sprite2D ([code]bit.svg[/code]) and a CollisionShape2D (RectangleShape2D)",
								"check": func(ed): return ed.find("Player") is CharacterBody2D and _has_child(ed, "Player", "Sprite2D") and _has_shape(ed, "Player"),
							},
							{
								"text": "Give Player a [b]Camera2D[/b] child",
								"check": func(ed): return _has_child(ed, "Player", "Camera2D"),
							},
							{
								"text": "Add at least [b]3 platforms[/b]: StaticBody2D, each with a Sprite2D ([code]platform.svg[/code]) and a CollisionShape2D (192 × 32)",
								"check": func(ed): return _platform_count(ed) >= 3,
							},
							{
								"text": "In the Input Map add [code]move_left[/code], [code]move_right[/code] and [code]jump[/code]",
								"check": func(ed): return "move_left" in ed.input_actions() and "move_right" in ed.input_actions() and "jump" in ed.input_actions(),
							},
							{
								"text": "Script Player: gravity, [code]Input.get_axis[/code] running, jump when on the floor, [code]move_and_slide()[/code]",
								"check": func(ed): return _platformer_script_ok(ed.script_of("Player")),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: Bit should land on a platform",
								"play": true,
								"check": func(ed): return ed.play_find("Player") != null and ed.play_find("Player").is_on_floor(),
							},
						],
						"solution": func(ed): _sol_climber_level(ed),
						"hints": [
							"Put Player right above the first platform so he lands on it.",
							"Platforms like steps: (200, 560), (520, 440), (840, 320). Make each a StaticBody2D with a Sprite2D and a 192 × 32 RectangleShape2D.",
							"Input Map: A/D/Space. Script: [code]velocity.x = Input.get_axis(\"move_left\", \"move_right\") * 300[/code], gravity when not on floor, jump with [code]velocity.y = -500[/code], then [code]move_and_slide()[/code].",
						],
					},
					{
						"type": "editor",
						"task": "[b]Part 2: coins, score and sound.[/b] The level from Part 1 is ready. Add the treasure!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": CLIMBER_MAIN_START_SRC,
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(200, 300)}, "script": PLATFORMER_SRC, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
											{"type": "Camera2D", "name": "Camera2D", "props": {"position_smoothing_enabled": true}},
										]},
										_platform("Platform1", Vector2(200, 560)),
										_platform("Platform2", Vector2(520, 440)),
										_platform("Platform3", Vector2(840, 320)),
									],
								},
							},
							"open": "main.tscn",
							"actions": {"move_left": ["A", "Left"], "move_right": ["D", "Right"], "jump": ["Space"]},
						},
						"goals": [
							{
								"text": "Build a coin scene: [b]Area2D[/b] root [b]Coin[/b] + Sprite2D ([code]coin.svg[/code]) + CollisionShape2D (circle). Attach a script, connect its own [code]body_entered[/code] to it, and in the function: [code]if body.name == \"Player\":[/code] call [code]get_parent().add_coin()[/code] and [code]queue_free()[/code]. Save as [code]coin.tscn[/code]",
								"check": func(ed): return _coin_ready(ed),
							},
							{
								"text": "Back in [code]main.tscn[/code], instance [b]5 or more[/b] coins over the platforms",
								"check": func(ed): return ed.current_scene() == "main.tscn" and ed.count_type("Area2D") >= 5,
							},
							{
								"text": "Put one coin right [b]below Bit[/b] (x = 200, y between 340 and 500) so he grabs it when he lands",
								"check": func(ed): return _coin_below_bit(ed),
							},
							{
								"text": "Add a [b]CanvasLayer[/b] named [b]HUD[/b] with a [b]Label[/b] named [b]CoinLabel[/b]",
								"check": func(ed): return ed.find("HUD") is CanvasLayer and ed.find("HUD/CoinLabel") is Label,
							},
							{
								"text": "Add an [b]AudioStreamPlayer[/b] named [b]CoinSound[/b] with [code]coin.wav[/code]",
								"check": func(ed): return _stream_is(ed, "CoinSound", "coin.wav"),
							},
							{
								"text": "Finish Main's [code]add_coin()[/code]: add 1 to [code]coins[/code], set [code]$HUD/CoinLabel.text = \"Coins: %d\" % coins[/code] and [code]$CoinSound.play()[/code]",
								"check": func(ed): return ed.script_of("").contains("$HUD/CoinLabel.text") and ed.script_of("").contains("$CoinSound.play()"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: the HUD should say [code]Coins: 1[/code] right after landing",
								"play": true,
								"check": func(ed): return ed.play_find("HUD/CoinLabel") != null and ed.play_find("HUD/CoinLabel").text == "Coins: 1",
							},
							{
								"text": "Climb the platforms and collect every coin. You made a game!",
								"manual": true,
								"check": func(ed): return _count_play(ed, "Area2D") == 0,
							},
						],
						"solution": func(ed): _sol_climber_coins(ed),
						"hints": [
							"Coin scene: Scene > New Scene > Other Node > Area2D, like in World 11. Connect body_entered from Coin to Coin itself in the Node dock.",
							"Save it, reopen main.tscn, use the chain-link icon 5 times and move each coin above a platform. One goes at (200, 420).",
							"HUD: CanvasLayer + Label. Sound: AudioStreamPlayer + coin.wav. Then in add_coin(): [code]coins += 1[/code], the label line and [code]$CoinSound.play()[/code].",
						],
					},
					{
						"type": "quiz",
						"q": "You just built Coin Climber. Which of these did [b]not[/b] appear in your game?",
						"choices": ["A 3D camera", "Signals", "Instanced scenes"],
						"answer": 0,
						"why": "Everything was 2D... for now. Next stop: the [b]third dimension[/b]!",
					},
				],
			},
		],
	}


const FALL_SRC := r"""extends CharacterBody2D


func _physics_process(delta: float) -> void:
	velocity.y += 980 * delta
	move_and_slide()
"""

const RUN_SRC := r"""extends CharacterBody2D


func _physics_process(delta: float) -> void:
	velocity.x = 250
	velocity.y += 980 * delta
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

const HUD_START_SRC := r"""extends Node2D

var score = 0


func _ready() -> void:
	add_points(10)
	add_points(10)
	add_points(10)


func add_points(n: int) -> void:
	score += n
"""

const HUD_DONE_SRC := r"""extends Node2D

var score = 0


func _ready() -> void:
	add_points(10)
	add_points(10)
	add_points(10)


func add_points(n: int) -> void:
	score += n
	$HUD/ScoreLabel.text = "Score: %d" % score
"""

const SOUND_START_SRC := r"""extends Node2D


func _ready() -> void:
	$Coin.body_entered.connect(_on_coin_body_entered)


func _on_coin_body_entered(body: Node2D) -> void:
	print("Coin!")
	$Coin.queue_free()
"""

const SOUND_DONE_SRC := r"""extends Node2D


func _ready() -> void:
	$Coin.body_entered.connect(_on_coin_body_entered)


func _on_coin_body_entered(body: Node2D) -> void:
	print("Coin!")
	$CoinSound.play()
	$Coin.queue_free()
"""

const WIN_START_SRC := r"""extends Node2D


func win() -> void:
	$HUD/Message.text = "YOU WIN!"
	print("You win!")
"""

const WIN_DONE_SRC := r"""extends Node2D


func win() -> void:
	$HUD/Message.text = "YOU WIN!"
	print("You win!")


func _on_flag_body_entered(body: Node2D) -> void:
	win()
"""

const CLIMBER_MAIN_START_SRC := r"""extends Node2D

var coins = 0


func add_coin() -> void:
	pass
"""

const CLIMBER_MAIN_DONE_SRC := r"""extends Node2D

var coins = 0


func _ready() -> void:
	$HUD/CoinLabel.text = "Coins: 0"


func add_coin() -> void:
	coins += 1
	$HUD/CoinLabel.text = "Coins: %d" % coins
	$CoinSound.play()
"""

const COIN_SRC := r"""extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		get_parent().add_coin()
		queue_free()
"""


static func _platform(nm: String, pos: Vector2) -> Dictionary:
	return {"type": "StaticBody2D", "name": nm, "props": {"position": pos}, "children": [
		{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://platform.svg"}},
		{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(192, 32)}},
	]}


static func _stream_is(ed, path: String, file: String) -> bool:
	var n = ed.find(path)
	return n is AudioStreamPlayer and n.stream != null and n.stream.resource_path.get_file() == file


static func _has_child(ed, path: String, type: String) -> bool:
	var p = ed.find(path)
	if p == null:
		return false
	for c in p.get_children():
		if c.get_class() == type:
			return true
	return false


static func _has_shape(ed, path: String) -> bool:
	var p = ed.find(path)
	if p == null:
		return false
	for c in p.get_children():
		if c is CollisionShape2D and c.shape != null:
			return true
	return false


static func _platform_count(ed) -> int:
	var n := 0
	var r = ed.root()
	if r == null:
		return 0
	for c in r.get_children():
		if c is StaticBody2D and _has_shape(ed, String(c.name)) and _has_child(ed, String(c.name), "Sprite2D"):
			n += 1
	return n


static func _platformer_script_ok(src: String) -> bool:
	return src.contains("move_and_slide()") and src.contains("get_axis") and src.contains("is_on_floor()") and src.contains("velocity.y")


static func _count_play(ed, type: String) -> int:
	var r = ed.play_root()
	if r == null:
		return 0
	var n := 0
	for c in r.get_children():
		if c.get_class() == type:
			n += 1
	return n


static func _coin_ready(ed) -> bool:
	if not "coin.tscn" in ed.scene_names() or not Sandbox.scenes.has("coin.tscn"):
		return false
	var st: SceneState = Sandbox.scenes["coin.tscn"].get_state()
	if st.get_node_count() == 0 or String(st.get_node_type(0)) != "Area2D":
		return false
	var types := []
	for i in st.get_node_count():
		types.append(String(st.get_node_type(i)))
	if not ("Sprite2D" in types and "CollisionShape2D" in types):
		return false
	var inst: Node = Sandbox.scenes["coin.tscn"].instantiate()
	var s = inst.get_script()
	var src: String = s.source_code if s != null else ""
	inst.free()
	return src.contains("add_coin()") and src.contains("queue_free()")


static func _coin_below_bit(ed) -> bool:
	var r = ed.root()
	if r == null:
		return false
	for c in r.get_children():
		if c is Area2D and absf(c.position.x - 200.0) < 30.0 and c.position.y > 340.0 and c.position.y < 500.0:
			return true
	return false


static func _sol_hud(ed) -> void:
	ed.add_node("", "CanvasLayer", "HUD")
	ed.add_node("HUD", "Label", "ScoreLabel")
	ed.set_prop("HUD/ScoreLabel", "text", "Score: 0")
	ed.set_prop("HUD/ScoreLabel", "position", Vector2(24, 16))
	ed.set_script_source("", HUD_DONE_SRC)
	ed.play()


static func _sol_sound(ed) -> void:
	ed.add_node("", "AudioStreamPlayer", "CoinSound")
	ed.set_prop("CoinSound", "stream", "res://coin.wav")
	ed.add_node("", "AudioStreamPlayer", "Music")
	ed.set_prop("Music", "stream", "res://win.wav")
	ed.set_prop("Music", "autoplay", true)
	ed.set_script_source("", SOUND_DONE_SRC)
	ed.play()


static func _sol_camera(ed) -> void:
	ed.add_node("Player", "Camera2D")
	ed.set_prop("Player/Camera2D", "position_smoothing_enabled", true)
	ed.play()


static func _sol_win(ed) -> void:
	ed.add_node("Flag", "CollisionShape2D")
	ed.set_prop("Flag/CollisionShape2D", "shape", "rect")
	ed.set_prop("Flag/CollisionShape2D", "shape_size", Vector2(48, 64))
	ed.connect_signal("Flag", "body_entered", "", "_on_flag_body_entered")
	ed.set_script_source("", WIN_DONE_SRC)
	ed.play()


static func _add_platform(ed, nm: String, pos: Vector2) -> void:
	ed.add_node("", "StaticBody2D", nm)
	ed.set_prop(nm, "position", pos)
	ed.add_node(nm, "Sprite2D")
	ed.set_prop(nm + "/Sprite2D", "texture", "res://platform.svg")
	ed.add_node(nm, "CollisionShape2D")
	ed.set_prop(nm + "/CollisionShape2D", "shape", "rect")
	ed.set_prop(nm + "/CollisionShape2D", "shape_size", Vector2(192, 32))


static func _sol_climber_level(ed) -> void:
	ed.add_node("", "CharacterBody2D", "Player")
	ed.set_prop("Player", "position", Vector2(200, 400))
	ed.add_node("Player", "Sprite2D")
	ed.set_prop("Player/Sprite2D", "texture", "res://bit.svg")
	ed.add_node("Player", "CollisionShape2D")
	ed.set_prop("Player/CollisionShape2D", "shape", "rect")
	ed.set_prop("Player/CollisionShape2D", "shape_size", Vector2(56, 64))
	ed.add_node("Player", "Camera2D")
	ed.set_prop("Player/Camera2D", "position_smoothing_enabled", true)
	_add_platform(ed, "Platform1", Vector2(200, 560))
	_add_platform(ed, "Platform2", Vector2(520, 440))
	_add_platform(ed, "Platform3", Vector2(840, 320))
	ed.add_input_action("move_left", ["A"])
	ed.add_input_action("move_right", ["D"])
	ed.add_input_action("jump", ["Space"])
	ed.attach_script("Player", PLATFORMER_SRC)
	ed.play()


static func _sol_climber_coins(ed) -> void:
	ed.new_scene("Area2D", "Coin")
	ed.add_node("", "Sprite2D")
	ed.set_prop("Sprite2D", "texture", "res://coin.svg")
	ed.add_node("", "CollisionShape2D")
	ed.set_prop("CollisionShape2D", "shape", "circle")
	ed.set_prop("CollisionShape2D", "shape_radius", 16.0)
	ed.attach_script("")
	ed.connect_signal("", "body_entered", "", "_on_body_entered")
	ed.set_script_source("", COIN_SRC)
	ed.save_scene("coin.tscn")
	ed.open_scene("main.tscn")
	var spots := [Vector2(200, 420), Vector2(520, 380), Vector2(840, 260), Vector2(680, 300), Vector2(980, 200)]
	for p in spots:
		var n = ed.instantiate_scene("coin.tscn", "")
		ed.set_prop(String(n.name), "position", p)
	ed.add_node("", "CanvasLayer", "HUD")
	ed.add_node("HUD", "Label", "CoinLabel")
	ed.set_prop("HUD/CoinLabel", "position", Vector2(24, 16))
	ed.add_node("", "AudioStreamPlayer", "CoinSound")
	ed.set_prop("CoinSound", "stream", "res://coin.wav")
	ed.set_script_source("", CLIMBER_MAIN_DONE_SRC)
	ed.play()
