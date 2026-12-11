extends RefCounted
## World 4 — Making Decisions: bools, comparisons, if/elif/else, and/or/not, match.


static func world() -> Dictionary:
	return {
		"id": "w04",
		"title": "Making Decisions",
		"blurb": "Teach your game to choose: open the door, or say game over?",
		"color": Color("#e57373"),
		"lessons": [
			{
				"id": "w04_l1",
				"title": "True or False?",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [b]bool[/b] is a value that's either [code]true[/code] or [code]false[/code]. Comparisons make bools: [code]==[/code] equal, [code]!=[/code] not equal, [code]<[/code] [code]>[/code] [code]<=[/code] [code]>=[/code]. Careful: [code]=[/code] [i]stores[/i] a value, [code]==[/code] [i]asks[/i] a question.",
						"example": r"""
extends Node

func _ready():
	var coins = 12
	print(coins > 10)
	print(coins == 5)
	print(coins != 5)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var hp = 30
	print(hp > 0)
	print(hp == 100)
""",
						"choices": ["true\nfalse", "false\ntrue", "30\n100"],
						"answer": 0,
						"why": "30 is more than 0 (true) but it isn't 100 (false).",
					},
					{
						"type": "quiz",
						"q": "Which line [b]asks[/b] whether score equals 10?",
						"choices": ["score == 10", "score = 10", "score := 10"],
						"answer": 0,
						"why": "Two equals signs compare. One equals sign stores. Classic bug — now you know it!",
					},
					{
						"type": "code",
						"task": "Set [code]is_alive[/code] to the answer of [code]hp > 0[/code], then print it.",
						"starter": r"""
extends Node

var hp := 0
var is_alive := true

func _ready():
	# is_alive = ...
	print(is_alive)
""",
						"solution": r"""
extends Node

var hp := 0
var is_alive := true

func _ready():
	is_alive = hp > 0
	print(is_alive)
""",
						"hints": [
							"A comparison [i]is[/i] a value — you can store it.",
							"Write [code]is_alive = hp > 0[/code] above the print.",
						],
						"checks": [
							{"code_has": "hp\\s*>\\s*0", "msg": "Compare with [code]hp > 0[/code]."},
							{"var": "is_alive", "expect": false},
							{"output": ["false"]},
						],
					},
				],
			},
			{
				"id": "w04_l2",
				"title": "if & else",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "[code]if[/code] runs its indented lines only when the condition is [code]true[/code]. Add [code]else:[/code] for the other case. Don't forget the colons!",
						"example": r"""
extends Node

func _ready():
	var has_key = true
	if has_key:
		print("The door creaks open...")
	else:
		print("It's locked.")
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var coins = 12
	if coins >= 10:
		print("Shop unlocked!")
	else:
		print("Need more coins")
""",
						"choices": ["Shop unlocked!", "Need more coins", "Shop unlocked!\nNeed more coins"],
						"answer": 0,
						"why": "12 >= 10 is true, so only the [code]if[/code] part runs. [code]else[/code] is skipped.",
					},
					{
						"type": "code",
						"task": "If [code]hp[/code] is 0 or less, print [code]Game Over[/code]. Otherwise print [code]Keep going![/code]",
						"starter": r"""
extends Node

var hp = 0

func _ready():
	# if ... else ...
	pass
""",
						"solution": r"""
extends Node

var hp = 0

func _ready():
	if hp <= 0:
		print("Game Over")
	else:
		print("Keep going!")
""",
						"hints": [
							"\"0 or less\" is [code]hp <= 0[/code].",
							"[code]if hp <= 0:[/code] then an indented print, then [code]else:[/code] and another indented print.",
						],
						"checks": [
							{"code_has": "\\bif\\b", "msg": "Use an [code]if[/code]."},
							{"code_has": "\\belse\\b", "msg": "Add an [code]else:[/code] for the other case."},
							{"output": ["Game Over"]},
						],
					},
					{
						"type": "fix",
						"task": "Bug hunt! This should print [code]Perfect score![/code]",
						"starter": r"""
extends Node

var score = 100

func _ready():
	if score = 100:
		print("Perfect score!")
""",
						"solution": r"""
extends Node

var score = 100

func _ready():
	if score == 100:
		print("Perfect score!")
""",
						"hints": [
							"Is the [code]if[/code] [i]storing[/i] or [i]asking[/i]?",
							"Use [code]==[/code] to compare.",
						],
						"checks": [
							{"output": ["Perfect score!"]},
						],
					},
					{
						"type": "quiz",
						"q": "The condition of an [code]if[/code] is false and there's no [code]else[/code]. What happens?",
						"choices": ["The indented lines are skipped", "The game crashes", "The lines run anyway"],
						"answer": 0,
						"why": "Nothing happens — the code simply carries on after the if.",
					},
				],
			},
			{
				"id": "w04_l3",
				"title": "elif, and, or, not",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Need more than two paths? Chain [code]elif[/code] (\"else if\"). Godot checks top to bottom and runs the [b]first[/b] match only. Combine conditions with [code]and[/code] (both true), [code]or[/code] (at least one) and [code]not[/code] (flip it).",
						"example": r"""
extends Node

func _ready():
	var hp = 40
	if hp > 70:
		print("Healthy")
	elif hp > 20:
		print("Hurt")
	else:
		print("Danger!")
	print(hp > 20 and hp < 50)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var score = 75
	if score >= 90:
		print("Rank S")
	elif score >= 70:
		print("Rank A")
	elif score >= 50:
		print("Rank B")
	else:
		print("Rank C")
""",
						"choices": ["Rank A", "Rank A\nRank B", "Rank S"],
						"answer": 0,
						"why": "75 >= 70 is the first true check. After that, Godot skips the rest of the chain.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var has_key = true
	var is_locked = true
	print(has_key and is_locked)
	print(not has_key)
	print(has_key or false)
""",
						"choices": ["true\nfalse\ntrue", "true\ntrue\ntrue", "false\nfalse\ntrue"],
						"answer": 0,
						"why": "Both are true → [code]and[/code] is true. [code]not true[/code] is false. [code]or[/code] needs just one true.",
					},
					{
						"type": "code",
						"task": "The chest opens if Bit [code]has_key[/code] [b]and[/b] has at least 5 [code]coins[/code]. Set [code]can_open[/code], then print [code]Chest opened![/code] or [code]Locked![/code]",
						"starter": r"""
extends Node

var has_key = true
var coins = 7
var can_open = false

func _ready():
	# can_open = ...
	# if can_open: ... else: ...
	pass
""",
						"solution": r"""
extends Node

var has_key = true
var coins = 7
var can_open = false

func _ready():
	can_open = has_key and coins >= 5
	if can_open:
		print("Chest opened!")
	else:
		print("Locked!")
""",
						"hints": [
							"\"At least 5\" is [code]coins >= 5[/code].",
							"[code]can_open = has_key and coins >= 5[/code], then an if/else that prints.",
						],
						"checks": [
							{"code_has": "\\band\\b", "msg": "Use [code]and[/code] to combine the two conditions."},
							{"var": "can_open", "expect": true},
							{"output": ["Chest opened!"]},
						],
					},
					{
						"type": "fix",
						"task": "Bit has 80 HP but the game says [i]Hurt[/i]. The checks are in the wrong order — fix it so it prints [code]Healthy[/code].",
						"starter": r"""
extends Node

var hp = 80

func _ready():
	if hp > 0:
		print("Hurt")
	elif hp > 50:
		print("Healthy")
	else:
		print("Knocked out")
""",
						"solution": r"""
extends Node

var hp = 80

func _ready():
	if hp > 50:
		print("Healthy")
	elif hp > 0:
		print("Hurt")
	else:
		print("Knocked out")
""",
						"hints": [
							"80 > 0 is true, so the first branch wins before Godot even looks at the second.",
							"Put the stricter check first: [code]if hp > 50[/code] → Healthy, [code]elif hp > 0[/code] → Hurt.",
						],
						"checks": [
							{"code_has": "\\belif\\b", "msg": "Keep the [code]elif[/code] in the chain."},
							{"output": ["Healthy"]},
						],
					},
				],
			},
			{
				"id": "w04_l4",
				"title": "match",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "When one value can be many things, [code]match[/code] is neater than a long elif chain. List the possible values; [code]_[/code] catches everything else. Separate several values with commas.",
						"example": r"""
extends Node

func _ready():
	var weapon = "bow"
	match weapon:
		"sword":
			print("Slash!")
		"bow", "crossbow":
			print("Pew pew!")
		_:
			print("Bonk.")
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var item = "potion"
	match item:
		"sword":
			print("Slash!")
		"potion":
			print("Glug glug")
		_:
			print("Huh?")
""",
						"choices": ["Glug glug", "Huh?", "Slash!\nGlug glug"],
						"answer": 0,
						"why": "[code]item[/code] matches the [code]\"potion\"[/code] branch, and only that one runs.",
					},
					{
						"type": "quiz",
						"q": "What does [code]_:[/code] mean inside a match?",
						"choices": ["Anything that didn't match above", "Nothing, it's a typo", "Only empty text"],
						"answer": 0,
						"why": "It's the wildcard — like the [code]else[/code] of a match.",
					},
					{
						"type": "code",
						"task": "Use [code]match[/code] on [code]dir[/code]: [code]\"up\"[/code] → [code]Jump![/code], [code]\"down\"[/code] → [code]Crouch![/code], [code]\"left\"[/code] or [code]\"right\"[/code] → [code]Walk![/code], anything else → [code]Idle[/code].",
						"starter": r"""
extends Node

var dir = "left"

func _ready():
	# match dir:
	pass
""",
						"solution": r"""
extends Node

var dir = "left"

func _ready():
	match dir:
		"up":
			print("Jump!")
		"down":
			print("Crouch!")
		"left", "right":
			print("Walk!")
		_:
			print("Idle")
""",
						"hints": [
							"Start with [code]match dir:[/code] — each value goes on its own indented line ending in a colon.",
							"Use [code]\"left\", \"right\":[/code] for two values sharing one branch.",
							"Finish with [code]_:[/code] and an indented [code]print(\"Idle\")[/code].",
						],
						"checks": [
							{"code_has": "\\bmatch\\b", "msg": "Use a [code]match[/code] statement."},
							{"code_has": "_\\s*:", "msg": "Add a [code]_:[/code] branch for everything else."},
							{"output": ["Walk!"]},
						],
					},
					{
						"type": "order",
						"task": "Put this match together so a [code]\"slime\"[/code] prints [code]Boing![/code]",
						"lines": ["\tmatch enemy:", "\t\t\"slime\":", "\t\t\tprint(\"Boing!\")", "\t\t_:", "\t\t\tprint(\"Who's that?\")"],
					},
				],
			},
			{
				"id": "w04_l5",
				"title": "Boss: The Gatekeeper",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "flag.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] A grumpy stone gatekeeper blocks the path. It checks every hero's level, sword and class before choosing which gate to open. Your job: write its brain!",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var level = 4
	var has_map = false
	if level > 3 and not has_map:
		print("Lost but strong")
	elif level > 3:
		print("Ready")
	else:
		print("Too weak")
""",
						"choices": ["Lost but strong", "Ready", "Too weak"],
						"answer": 0,
						"why": "4 > 3 is true and [code]not false[/code] is true, so the first branch wins.",
					},
					{
						"type": "code",
						"task": "Print 4 lines:\n1. [code]Level OK[/code] if level >= 10, else [code]Too weak[/code]\n2. [code]Sword OK[/code] if has_sword and not cursed, else [code]No sword[/code]\n3. match hero_class: knight → [code]Gate: front door[/code], mage → [code]Gate: magic portal[/code], anything else → [code]Gate: back door[/code]\n4. [code]The gate opens![/code] if level >= 10 and has_sword, else [code]Go away![/code]",
						"starter": r"""
extends Node

var level = 12
var has_sword = true
var cursed = false
var hero_class = "mage"

func _ready():
	# 1. level check
	# 2. sword check
	# 3. match hero_class
	# 4. final verdict
	pass
""",
						"solution": r"""
extends Node

var level = 12
var has_sword = true
var cursed = false
var hero_class = "mage"

func _ready():
	if level >= 10:
		print("Level OK")
	else:
		print("Too weak")
	if has_sword and not cursed:
		print("Sword OK")
	else:
		print("No sword")
	match hero_class:
		"knight":
			print("Gate: front door")
		"mage":
			print("Gate: magic portal")
		_:
			print("Gate: back door")
	if level >= 10 and has_sword:
		print("The gate opens!")
	else:
		print("Go away!")
""",
						"hints": [
							"Do it in four separate blocks, one after another.",
							"Block 2 is [code]if has_sword and not cursed:[/code]",
							"Block 3: [code]match hero_class:[/code] with [code]\"knight\":[/code], [code]\"mage\":[/code] and [code]_:[/code] branches.",
						],
						"checks": [
							{"code_has": "\\bmatch\\b", "msg": "Use [code]match[/code] for the hero class."},
							{"code_has": "\\bnot\\b", "msg": "Use [code]not cursed[/code] in the sword check."},
							{"output": ["Level OK", "Sword OK", "Gate: magic portal", "The gate opens!"]},
						],
					},
					{
						"type": "fix",
						"task": "The gatekeeper's door code is broken. It should print [code]Welcome, friend[/code] when the password is right.",
						"starter": r"""
extends Node

var password = "boop"

func _ready():
	if password == "boop"
		print("Welcome, friend")
	else:
		print("Intruder!")
""",
						"solution": r"""
extends Node

var password = "boop"

func _ready():
	if password == "boop":
		print("Welcome, friend")
	else:
		print("Intruder!")
""",
						"hints": [
							"Every [code]if[/code] line must end with something...",
							"Add a colon [code]:[/code] at the end of the if line.",
						],
						"checks": [
							{"output": ["Welcome, friend"]},
						],
					},
					{
						"type": "quiz",
						"q": "[code]level = 15[/code], [code]has_sword = false[/code]. What does [code]level >= 10 or has_sword[/code] give?",
						"choices": ["true", "false", "An error"],
						"answer": 0,
						"why": "[code]or[/code] only needs one side to be true, and 15 >= 10 is. The gate creaks open!",
					},
				],
			},
		],
	}
