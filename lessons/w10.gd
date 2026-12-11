extends RefCounted
## World 10 — Signals: Node dock connections, Button/Timer/Area2D, custom signals, emit/connect, queue_free.


static func world() -> Dictionary:
	return {
		"id": "w10",
		"title": "Signals",
		"blurb": "Ding! Let nodes shout news to each other: clicks, timers, and coin pickups.",
		"color": Color("#7986cb"),
		"lessons": [
			{
				"id": "w10_l1",
				"title": "Buttons Talk",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [b]signal[/b] is a node shouting \"Something happened!\". A Button emits [code]pressed[/code] when clicked, a Timer emits [code]timeout[/code], an Area2D emits [code]body_entered[/code]. You [b]connect[/b] a signal to a function, and Godot calls that function every time the signal fires.",
					},
					{
						"type": "quiz",
						"q": "Which signal fires when a Button is clicked?",
						"choices": ["pressed", "timeout", "body_entered"],
						"answer": 0,
						"why": "Buttons get [i]pressed[/i]. Timers [i]time out[/i]. Areas get [i]entered[/i].",
					},
					{
						"type": "read",
						"text": "To connect in the editor: select the node, open the [b]Node[/b] dock (tab next to the Inspector) > [b]Signals[/b], double-click the signal, pick the node whose script should receive it, and press [b]Connect[/b]. Godot writes a function like [code]_on_button_pressed()[/code] into that script for you.",
					},
					{
						"type": "editor",
						"task": "Make a button that says hi when clicked.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": MAIN_EMPTY_SRC,
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Select Main and add a [b]Button[/b]. In the Inspector set its [b]Text[/b] to [code]Click me![/code]",
								"check": func(ed): return ed.find("Button") is Button and ed.find("Button").text != "",
							},
							{
								"text": "With Button selected, open [b]Node[/b] dock > [b]Signals[/b], double-click [code]pressed()[/code] and connect it to [b]Main[/b]",
								"check": func(ed): return ed.has_connection("Button", "pressed"),
							},
							{
								"text": "In [code]_on_button_pressed()[/code] write [code]print(\"Hi there!\")[/code]",
								"check": func(ed): return ed.script_of("").contains("print(\"Hi there!\")"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]",
								"play": true,
								"check": func(ed): return ed.times_played > 0,
							},
							{
								"text": "Click your button in the game window and watch the Output panel",
								"manual": true,
								"check": func(ed): return ed.output.has("Hi there!"),
							},
						],
						"solution": func(ed): _sol_button(ed),
						"hints": [
							"Main already has a script, so it can receive the signal.",
							"The Node dock is a tab next to the Inspector on the right. Signals are listed there — double-click [code]pressed()[/code].",
							"Godot adds [code]func _on_button_pressed():[/code] to Main's script. Replace its [code]pass[/code] with the print.",
						],
					},
					{
						"type": "quiz",
						"q": "You connected Button's [code]pressed[/code] to Main. When does [code]_on_button_pressed()[/code] run?",
						"choices": ["Every time the button is clicked", "Once at the start of the game", "Every frame"],
						"answer": 0,
						"why": "Signals are event-driven: no click, no call. No checking every frame needed!",
					},
				],
			},
			{
				"id": "w10_l2",
				"title": "Tick Tock Timers",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [code]Timer[/code] node counts down [b]Wait Time[/b] seconds, then emits [code]timeout[/code]. Tick [b]Autostart[/b] so it starts with the game, and it repeats unless [b]One Shot[/b] is on. Great for spawning enemies, countdowns, and blinking lights.",
					},
					{
						"type": "quiz",
						"q": "A Timer has Wait Time 0.5 and One Shot off. How many times does it time out in 2 seconds?",
						"choices": ["4", "1", "2"],
						"answer": 0,
						"why": "Every half second, again and again: 0.5, 1.0, 1.5, 2.0.",
					},
					{
						"type": "editor",
						"task": "Build a ticking bomb (a friendly one). It should print [code]Tick![/code] every half second.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": MAIN_EMPTY_SRC,
									"children": [
										{"type": "Sprite2D", "name": "Bomb", "props": {"texture": "res://star.svg", "position": Vector2(576, 324), "scale": Vector2(3, 3)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]Timer[/b] to Main",
								"check": func(ed): return ed.find_type("Timer") != null,
							},
							{
								"text": "In the Inspector set [b]Wait Time[/b] to [code]0.5[/code] and tick [b]Autostart[/b]",
								"check": func(ed): return ed.find_type("Timer") != null and absf(ed.find_type("Timer").wait_time - 0.5) < 0.01 and ed.find_type("Timer").autostart,
							},
							{
								"text": "Connect the Timer's [code]timeout[/code] signal to Main (Node dock > Signals)",
								"check": func(ed): return ed.has_connection("Timer", "timeout"),
							},
							{
								"text": "In [code]_on_timer_timeout()[/code], print [code]Tick![/code]",
								"check": func(ed): return ed.script_of("").contains("print(\"Tick!\")"),
							},
							{
								"text": "Press [b]Run Project ▶[/b] and count the ticks in the Output panel",
								"play": true,
								"check": func(ed): return ed.output.count("Tick!") >= 2,
							},
						],
						"solution": func(ed): _sol_timer(ed),
						"hints": [
							"Select Main, press +, search [code]Timer[/code].",
							"Autostart is a checkbox in the Timer's Inspector.",
							"After connecting, Godot adds [code]func _on_timer_timeout():[/code] to Main's script — put [code]print(\"Tick!\")[/code] inside.",
						],
					},
					{
						"type": "code",
						"task": "Timers in code! [code]get_tree().create_timer(0.3)[/code] makes a one-shot timer. Connect its [code]timeout[/code] to [code]_boom[/code], which prints [code]BOOM![/code]",
						"starter": r"""
extends Node

func _ready():
	print("Fuse lit...")
	var t = get_tree().create_timer(0.3)
	# connect t.timeout to _boom

func _boom():
	pass
""",
						"solution": r"""
extends Node

func _ready():
	print("Fuse lit...")
	var t = get_tree().create_timer(0.3)
	t.timeout.connect(_boom)

func _boom():
	print("BOOM!")
""",
						"hints": [
							"Signals have a [code].connect()[/code] function. Pass the function name without brackets.",
							"[code]t.timeout.connect(_boom)[/code], and in [code]_boom()[/code] print [code]BOOM![/code]",
						],
						"wait": 0.6,
						"checks": [
							{"code_has": "\\.connect\\(", "msg": "Use [code].connect()[/code]."},
							{"output": ["Fuse lit...", "BOOM!"]},
						],
					},
				],
			},
			{
				"id": "w10_l3",
				"title": "Your Own Signals",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Make your own signal with [code]signal died[/code] at the top of a script. Fire it with [code]died.emit()[/code]. Anyone interested listens with [code]died.connect(some_function)[/code]. Signals can carry values: [code]signal hurt(amount)[/code] → [code]hurt.emit(5)[/code].",
						"example": r"""
extends Node

signal hurt(amount)

func _ready():
	hurt.connect(_on_hurt)
	hurt.emit(5)
	hurt.emit(2)

func _on_hurt(amount):
	print("Ouch! -", amount)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

signal level_up(level)

func _ready():
	level_up.connect(_cheer)
	print("Fighting...")
	level_up.emit(2)
	print("Done")

func _cheer(level):
	print("Level ", level, "!")
""",
						"choices": ["Fighting...\nLevel 2!\nDone", "Fighting...\nDone\nLevel 2!", "Level 2!\nFighting...\nDone"],
						"answer": 0,
						"why": "[code]emit()[/code] calls every connected function right away, then your code continues.",
					},
					{
						"type": "code",
						"task": "Declare [code]signal coin_collected(value)[/code]. Connect it to [code]_on_coin_collected[/code], which adds [code]value[/code] to [code]score[/code]. Then emit it three times with 1, 5 and 10.",
						"starter": r"""
extends Node

var score = 0

func _ready():
	# connect, then emit 3 times
	print("Score: ", score)

func _on_coin_collected(value):
	pass
""",
						"solution": r"""
extends Node

signal coin_collected(value)

var score = 0

func _ready():
	coin_collected.connect(_on_coin_collected)
	coin_collected.emit(1)
	coin_collected.emit(5)
	coin_collected.emit(10)
	print("Score: ", score)

func _on_coin_collected(value):
	score += value
""",
						"hints": [
							"Put [code]signal coin_collected(value)[/code] near the top, under extends.",
							"[code]coin_collected.connect(_on_coin_collected)[/code] then [code]coin_collected.emit(1)[/code] etc.",
							"In [code]_on_coin_collected[/code]: [code]score += value[/code]",
						],
						"checks": [
							{"code_has": "signal\\s+coin_collected", "msg": "Declare [code]signal coin_collected(value)[/code]."},
							{"code_has": "\\.emit\\(", "msg": "Fire it with [code].emit()[/code]."},
							{"var": "score", "expect": 16},
							{"output": ["Score: 16"]},
						],
					},
					{
						"type": "fix",
						"task": "The game-over screen never shows up. The signal is connected... but is it ever fired? Make it print [code]GAME OVER[/code].",
						"starter": r"""
extends Node

signal died

var hp = 10

func _ready():
	died.connect(_on_died)
	take_damage(15)

func take_damage(amount):
	hp -= amount
	if hp <= 0:
		pass

func _on_died():
	print("GAME OVER")
""",
						"solution": r"""
extends Node

signal died

var hp = 10

func _ready():
	died.connect(_on_died)
	take_damage(15)

func take_damage(amount):
	hp -= amount
	if hp <= 0:
		died.emit()

func _on_died():
	print("GAME OVER")
""",
						"hints": [
							"Look at what happens when hp drops to 0 or below.",
							"Replace that [code]pass[/code] with [code]died.emit()[/code]",
						],
						"checks": [
							{"output": ["GAME OVER"]},
						],
					},
					{
						"type": "order",
						"task": "Make a script that announces a boss with its own signal. Put [code]_ready()[/code] before [code]_alarm()[/code].",
						"lines": ["extends Node", "signal boss_spawned", "func _ready():", "\tboss_spawned.connect(_alarm)", "\tboss_spawned.emit()", "func _alarm():", "\tprint(\"WARNING: BOSS!\")"],
					},
				],
			},
			{
				"id": "w10_l4",
				"title": "Coin Pickups",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"image": "coin.svg",
						"text": "An [code]Area2D[/code] is an invisible zone (it still needs a CollisionShape2D). It doesn't block anything — it just notices: [code]body_entered(body)[/code] fires when a body walks in. To make a node vanish, call [code]queue_free()[/code] — Godot deletes it safely at the end of the frame.",
					},
					{
						"type": "quiz",
						"q": "Bit touches a coin. Which line makes the coin disappear for good?",
						"choices": ["queue_free()", "hide_forever()", "print(\"gone\")"],
						"answer": 0,
						"why": "[code]queue_free()[/code] removes the node from the game and frees its memory.",
					},
					{
						"type": "editor",
						"task": "Bit is about to fall onto a coin. Make the coin collectable!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(576, 150)}, "script": FALL_SRC, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
										]},
										{"type": "Area2D", "name": "Coin", "props": {"position": Vector2(576, 400)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://coin.svg"}},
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
								"text": "Coin has no hitbox! Add a [b]CollisionShape2D[/b] under Coin with a [b]New CircleShape2D[/b] (radius 16)",
								"check": func(ed): return ed.find("Coin/CollisionShape2D") is CollisionShape2D and ed.find("Coin/CollisionShape2D").shape is CircleShape2D,
							},
							{
								"text": "Attach a script to [b]Coin[/b]",
								"check": func(ed): return ed.script_of("Coin") != "",
							},
							{
								"text": "Connect Coin's [code]body_entered[/code] signal to Coin itself",
								"check": func(ed): return ed.has_connection("Coin", "body_entered"),
							},
							{
								"text": "In the new function: [code]print(\"Coin collected!\")[/code] and [code]queue_free()[/code]",
								"check": func(ed): return ed.script_of("Coin").contains("queue_free()") and ed.script_of("Coin").contains("print("),
							},
							{
								"text": "Press [b]Run Project ▶[/b] — the coin should vanish when Bit lands on it",
								"play": true,
								"check": func(ed): return ed.output.has("Coin collected!") and ed.play_find("Coin") == null,
							},
						],
						"solution": func(ed): _sol_pickup(ed),
						"hints": [
							"Select Coin, press +, add CollisionShape2D, then Inspector > Shape > New CircleShape2D.",
							"Right-click Coin > Attach Script. Then Node dock > Signals > double-click [code]body_entered(body: Node2D)[/code] and pick Coin in the dialog.",
							"Inside [code]_on_body_entered(body)[/code]: [code]print(\"Coin collected!\")[/code] then [code]queue_free()[/code].",
						],
					},
					{
						"type": "code",
						"task": "Coins should only be picked up by the [b]Player[/b], not by slimes! Finish [code]_on_body_entered(body)[/code]: if [code]body.name == \"Player\"[/code], add 1 to [code]coins[/code] and print [code]Ka-ching![/code]",
						"starter": r"""
extends Node

var coins = 0

func _ready():
	var slime = Node.new()
	slime.name = "Slime"
	var player = Node.new()
	player.name = "Player"
	_on_body_entered(slime)
	_on_body_entered(player)
	slime.free()
	player.free()

func _on_body_entered(body):
	coins += 1
	print("Ka-ching!")
""",
						"solution": r"""
extends Node

var coins = 0

func _ready():
	var slime = Node.new()
	slime.name = "Slime"
	var player = Node.new()
	player.name = "Player"
	_on_body_entered(slime)
	_on_body_entered(player)
	slime.free()
	player.free()

func _on_body_entered(body):
	if body.name == "Player":
		coins += 1
		print("Ka-ching!")
""",
						"hints": [
							"Wrap the two lines in an if.",
							"[code]if body.name == \"Player\":[/code] and indent the two lines below it.",
						],
						"checks": [
							{"var": "coins", "expect": 1, "msg": "Only the Player should collect the coin (coins should be 1)."},
							{"output": ["Ka-ching!"]},
						],
					},
				],
			},
			{
				"id": "w10_l5",
				"title": "Boss: Treasure Rush",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Treasure Rush: Bit drops into a room of coins against the clock. You'll write a signal-powered score keeper, then wire up the whole scene in the editor: coin pickups [b]and[/b] a countdown timer.",
					},
					{
						"type": "code",
						"task": "Write a score keeper with two signals:\n• [code]signal score_changed(new_score)[/code] — emit it from [code]add_points(n)[/code] after adding\n• [code]signal high_score(points)[/code] — also emit it when the score reaches [code]100[/code] or more ([b]only once![/b])\nThe [code]_ready()[/code] code is already listening.",
						"starter": r"""
extends Node

var score = 0
var celebrated = false

func _ready():
	score_changed.connect(func(s): print("Score: ", s))
	high_score.connect(func(s): print("NEW HIGH SCORE: ", s))
	add_points(50)
	add_points(60)
	add_points(10)

func add_points(n):
	score += n
""",
						"solution": r"""
extends Node

signal score_changed(new_score)
signal high_score(points)

var score = 0
var celebrated = false

func _ready():
	score_changed.connect(func(s): print("Score: ", s))
	high_score.connect(func(s): print("NEW HIGH SCORE: ", s))
	add_points(50)
	add_points(60)
	add_points(10)

func add_points(n):
	score += n
	score_changed.emit(score)
	if score >= 100 and not celebrated:
		celebrated = true
		high_score.emit(score)
""",
						"hints": [
							"Declare both signals under [code]extends Node[/code].",
							"In add_points, after adding: [code]score_changed.emit(score)[/code]",
							"Then [code]if score >= 100 and not celebrated:[/code] → set [code]celebrated = true[/code] and [code]high_score.emit(score)[/code]",
						],
						"checks": [
							{"code_has": "signal\\s+score_changed", "msg": "Declare [code]signal score_changed(new_score)[/code]."},
							{"code_has": "signal\\s+high_score", "msg": "Declare [code]signal high_score(points)[/code]."},
							{"output": ["Score: 50", "Score: 110", "NEW HIGH SCORE: 110", "Score: 120"]},
						],
					},
					{
						"type": "editor",
						"task": "Wire up Treasure Rush! Bit falls through two coins. Make them collectable, count them on Main, and add a 1-second countdown timer.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": RUSH_MAIN_SRC,
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
										{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(576, 100)}, "script": FALL_SRC, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(56, 64)}},
										]},
										{"type": "Area2D", "name": "Coin1", "props": {"position": Vector2(576, 280)}, "children": [
											{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://coin.svg"}},
											{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "circle", "shape_radius": 16.0}},
										]},
										{"type": "Area2D", "name": "Coin2", "props": {"position": Vector2(576, 440)}, "children": [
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
								"text": "Connect [b]Coin1[/b]'s [code]body_entered[/code] to [b]Main[/b], method [code]_on_coin_1_body_entered[/code]",
								"check": func(ed): return ed.has_connection("Coin1", "body_entered"),
							},
							{
								"text": "Connect [b]Coin2[/b]'s [code]body_entered[/code] to [b]Main[/b] too",
								"check": func(ed): return ed.has_connection("Coin2", "body_entered"),
							},
							{
								"text": "In each new function call [code]collect($Coin1)[/code] / [code]collect($Coin2)[/code] (the [code]collect[/code] function is already written)",
								"check": func(ed): return ed.script_of("").contains("collect($Coin1)") and ed.script_of("").contains("collect($Coin2)"),
							},
							{
								"text": "Add a [b]Timer[/b] with Wait Time [code]1[/code], [b]One Shot[/b] and [b]Autostart[/b] on",
								"check": func(ed): return _timer_ok(ed),
							},
							{
								"text": "Connect the Timer's [code]timeout[/code] to Main and call [code]times_up()[/code] in it",
								"check": func(ed): return ed.has_connection("Timer", "timeout") and ed.script_of("").contains("\ttimes_up()"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: Output should show both coins and [code]TIME'S UP! Coins: 2[/code]",
								"play": true,
								"check": func(ed): return ed.output.has("TIME'S UP! Coins: 2"),
							},
						],
						"solution": func(ed): _sol_rush(ed),
						"hints": [
							"Select Coin1, Node dock > Signals > double-click body_entered, choose Main. Godot names the function [code]_on_coin_1_body_entered[/code].",
							"Replace each new function's [code]pass[/code] with [code]collect($Coin1)[/code] or [code]collect($Coin2)[/code]. [code]$Coin1[/code] grabs the child node named Coin1.",
							"Add a Timer, set Wait Time 1, tick One Shot and Autostart, connect timeout to Main and write [code]times_up()[/code] inside.",
						],
					},
					{
						"type": "quiz",
						"q": "A Coin emits [code]body_entered[/code] but nothing happens. What should you check first?",
						"choices": [
							"Is the signal connected (Node dock > Signals shows it)?",
							"Is the coin the right colour?",
							"Is the Output panel open?",
						],
						"answer": 0,
						"why": "An unconnected signal is like shouting in an empty room. Connected signals show a little icon in the Scene dock.",
					},
				],
			},
		],
	}


const MAIN_EMPTY_SRC := r"""extends Node2D


func _ready() -> void:
	pass
"""

const BUTTON_SRC := r"""extends Node2D


func _ready() -> void:
	pass


func _on_button_pressed() -> void:
	print("Hi there!")
"""

const TIMER_SRC := r"""extends Node2D


func _ready() -> void:
	pass


func _on_timer_timeout() -> void:
	print("Tick!")
"""

const FALL_SRC := r"""extends CharacterBody2D


func _physics_process(delta: float) -> void:
	velocity.y += 980 * delta
	move_and_slide()
"""

const COIN_SRC := r"""extends Area2D


func _on_body_entered(body: Node2D) -> void:
	print("Coin collected!")
	queue_free()
"""

const RUSH_MAIN_SRC := r"""extends Node2D

var coins = 0


func collect(coin):
	coins += 1
	print("Coin! Total: ", coins)
	coin.queue_free()


func times_up():
	print("TIME'S UP! Coins: ", coins)
"""

const RUSH_DONE_SRC := r"""extends Node2D

var coins = 0


func collect(coin):
	coins += 1
	print("Coin! Total: ", coins)
	coin.queue_free()


func times_up():
	print("TIME'S UP! Coins: ", coins)


func _on_coin_1_body_entered(body: Node2D) -> void:
	collect($Coin1)


func _on_coin_2_body_entered(body: Node2D) -> void:
	collect($Coin2)


func _on_timer_timeout() -> void:
	times_up()
"""


static func _timer_ok(ed) -> bool:
	var t = ed.find_type("Timer")
	return t != null and absf(t.wait_time - 1.0) < 0.01 and t.one_shot and t.autostart


static func _sol_button(ed) -> void:
	ed.add_node("", "Button")
	ed.set_prop("Button", "text", "Click me!")
	ed.set_prop("Button", "position", Vector2(500, 300))
	ed.connect_signal("Button", "pressed", "", "_on_button_pressed")
	ed.set_script_source("", BUTTON_SRC)
	ed.play()


static func _sol_timer(ed) -> void:
	ed.add_node("", "Timer")
	ed.set_prop("Timer", "wait_time", 0.5)
	ed.set_prop("Timer", "autostart", true)
	ed.connect_signal("Timer", "timeout", "", "_on_timer_timeout")
	ed.set_script_source("", TIMER_SRC)
	ed.play()


static func _sol_pickup(ed) -> void:
	ed.add_node("Coin", "CollisionShape2D")
	ed.set_prop("Coin/CollisionShape2D", "shape", "circle")
	ed.set_prop("Coin/CollisionShape2D", "shape_radius", 16.0)
	ed.attach_script("Coin")
	ed.connect_signal("Coin", "body_entered", "Coin", "_on_body_entered")
	ed.set_script_source("Coin", COIN_SRC)
	ed.play()


static func _sol_rush(ed) -> void:
	ed.connect_signal("Coin1", "body_entered", "", "_on_coin_1_body_entered")
	ed.connect_signal("Coin2", "body_entered", "", "_on_coin_2_body_entered")
	ed.add_node("", "Timer")
	ed.set_prop("Timer", "wait_time", 1.0)
	ed.set_prop("Timer", "one_shot", true)
	ed.set_prop("Timer", "autostart", true)
	ed.connect_signal("Timer", "timeout", "", "_on_timer_timeout")
	ed.set_script_source("", RUSH_DONE_SRC)
	ed.play()
