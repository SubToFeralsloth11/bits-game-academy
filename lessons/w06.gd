extends RefCounted
## World 6 — Functions: define/call, parameters, return, typed params & defaults, composition.


static func world() -> Dictionary:
	return {
		"id": "w06",
		"title": "Functions",
		"blurb": "Package your code into reusable moves, like a fighter's special attacks.",
		"color": Color("#4db6ac"),
		"lessons": [
			{
				"id": "w06_l1",
				"title": "Make Your Own Function",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [b]function[/b] is a named bundle of code. Define it once with [code]func jump():[/code], then [b]call[/b] it as often as you like with [code]jump()[/code]. You've been using one all along: [code]_ready()[/code] is a function Godot calls for you!",
						"example": r"""
extends Node

func _ready():
	jump()
	jump()

func jump():
	print("Boing!")
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print("Start")
	beep()
	beep()
	print("End")

func beep():
	print("beep")
""",
						"choices": ["Start\nbeep\nbeep\nEnd", "Start\nEnd\nbeep", "beep\nStart\nEnd"],
						"answer": 0,
						"why": "Calling [code]beep()[/code] jumps into the function, runs it, then comes right back.",
					},
					{
						"type": "code",
						"task": "Make a function [code]cheer()[/code] that prints [code]Go Bit, go![/code] — then call it [b]3 times[/b] from [code]_ready()[/code].",
						"starter": r"""
extends Node

func _ready():
	# call cheer() three times
	pass

# define func cheer(): here
""",
						"solution": r"""
extends Node

func _ready():
	cheer()
	cheer()
	cheer()

func cheer():
	print("Go Bit, go!")
""",
						"hints": [
							"Define it at the left edge (no Tab): [code]func cheer():[/code] with an indented print below.",
							"In [code]_ready()[/code], replace pass with [code]cheer()[/code] three times.",
						],
						"checks": [
							{"code_has": "func\\s+cheer\\s*\\(", "msg": "Define a function called [code]cheer[/code]."},
							{"output": ["Go Bit, go!", "Go Bit, go!", "Go Bit, go!"]},
						],
					},
					{
						"type": "fix",
						"task": "Bit tripped over a typo. Make it print [code]Whoosh![/code]",
						"starter": r"""
extends Node

func _ready():
	jmup()

func jump():
	print("Whoosh!")
""",
						"solution": r"""
extends Node

func _ready():
	jump()

func jump():
	print("Whoosh!")
""",
						"hints": [
							"Compare the name you call with the name you defined, letter by letter.",
							"[code]jmup[/code] should be [code]jump[/code].",
						],
						"checks": [
							{"output": ["Whoosh!"]},
						],
					},
					{
						"type": "quiz",
						"q": "You define [code]func dance():[/code] but never write [code]dance()[/code] anywhere. What happens?",
						"choices": ["Nothing — it never runs", "It runs once automatically", "Godot crashes"],
						"answer": 0,
						"why": "A function is a recipe. No one calls it, no one cooks it. (Only special ones like [code]_ready[/code] are called by Godot.)",
					},
				],
			},
			{
				"id": "w06_l2",
				"title": "Parameters",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Functions can take inputs called [b]parameters[/b]. [code]func hit(damage):[/code] gets a value each time it's called: [code]hit(5)[/code], [code]hit(99)[/code]. Several? Separate with commas.",
						"example": r"""
extends Node

func _ready():
	greet("Bit")
	greet("Slime")

func greet(who):
	print("Hello, ", who, "!")
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	hit(5)
	hit(12)

func hit(dmg):
	print("Took ", dmg, " damage")
""",
						"choices": ["Took 5 damage\nTook 12 damage", "Took dmg damage\nTook dmg damage", "Took 17 damage"],
						"answer": 0,
						"why": "[code]dmg[/code] is 5 the first time and 12 the second time.",
					},
					{
						"type": "code",
						"task": "Write [code]heal(amount)[/code] so it prints [code]Healed X HP[/code]. [code]_ready()[/code] is already calling it.",
						"starter": r"""
extends Node

func _ready():
	heal(20)
	heal(5)

# write func heal(amount): here
""",
						"solution": r"""
extends Node

func _ready():
	heal(20)
	heal(5)

func heal(amount):
	print("Healed ", amount, " HP")
""",
						"hints": [
							"Start with [code]func heal(amount):[/code]",
							"Inside: [code]print(\"Healed \", amount, \" HP\")[/code] — mind the spaces inside the quotes.",
						],
						"checks": [
							{"output": ["Healed 20 HP", "Healed 5 HP"]},
						],
					},
					{
						"type": "code",
						"task": "Write [code]attack(who, target, dmg)[/code] that prints like [code]Bit hits Slime for 7![/code]",
						"starter": r"""
extends Node

func _ready():
	attack("Bit", "Slime", 7)
	attack("Slime", "Bit", 1)

func attack(who, target, dmg):
	pass
""",
						"solution": r"""
extends Node

func _ready():
	attack("Bit", "Slime", 7)
	attack("Slime", "Bit", 1)

func attack(who, target, dmg):
	print(who, " hits ", target, " for ", dmg, "!")
""",
						"hints": [
							"Use all three parameters inside one print.",
							"[code]print(who, \" hits \", target, \" for \", dmg, \"!\")[/code]",
						],
						"checks": [
							{"output": ["Bit hits Slime for 7!", "Slime hits Bit for 1!"]},
						],
					},
					{
						"type": "order",
						"task": "Build a function that prints [code]Level up! Now level N[/code] and call it with 5. Put [code]_ready()[/code] first.",
						"lines": ["func _ready():", "\tlevel_up(5)", "func level_up(n):", "\tprint(\"Level up! Now level \", n)"],
					},
				],
			},
			{
				"id": "w06_l3",
				"title": "return",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Functions can hand a value back with [code]return[/code]. The call then [i]becomes[/i] that value, so you can store it or use it in maths. [code]return[/code] also ends the function immediately.",
						"example": r"""
extends Node

func _ready():
	var d = double(21)
	print(d)

func double(n):
	return n * 2
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print(double(4) + 1)

func double(n):
	return n * 2
""",
						"choices": ["9", "10", "41"],
						"answer": 0,
						"why": "[code]double(4)[/code] becomes 8, and 8 + 1 = 9.",
					},
					{
						"type": "code",
						"task": "Write [code]area(w, h)[/code] that [b]returns[/b] the size of a room: width × height.",
						"starter": r"""
extends Node

func _ready():
	print(area(3, 4))

func area(w, h):
	pass
""",
						"solution": r"""
extends Node

func _ready():
	print(area(3, 4))

func area(w, h):
	return w * h
""",
						"hints": [
							"Replace [code]pass[/code] with a return line.",
							"[code]return w * h[/code]",
						],
						"checks": [
							{"call": "area", "args": [3, 4], "expect": 12},
							{"call": "area", "args": [5, 5], "expect": 25},
							{"call": "area", "args": [10, 2], "expect": 20},
						],
					},
					{
						"type": "code",
						"task": "Write [code]is_dead(hp)[/code] that returns [code]true[/code] when hp is 0 or below, otherwise [code]false[/code].",
						"starter": r"""
extends Node

func is_dead(hp):
	return false
""",
						"solution": r"""
extends Node

func is_dead(hp):
	return hp <= 0
""",
						"hints": [
							"A comparison is already true or false — you can return it directly.",
							"[code]return hp <= 0[/code]",
						],
						"checks": [
							{"call": "is_dead", "args": [0], "expect": true, "msg": "With 0 hp, Bit is knocked out (true)."},
							{"call": "is_dead", "args": [-5], "expect": true},
							{"call": "is_dead", "args": [10], "expect": false, "msg": "With 10 hp Bit is still fine (false)."},
						],
					},
					{
						"type": "fix",
						"task": "[code]total(a, b)[/code] does the maths but the answer gets lost! Make it return the sum.",
						"starter": r"""
extends Node

func total(a, b):
	var sum = a + b
""",
						"solution": r"""
extends Node

func total(a, b):
	var sum = a + b
	return sum
""",
						"hints": [
							"The function computes [code]sum[/code]... and then?",
							"Add [code]return sum[/code] at the end.",
						],
						"checks": [
							{"call": "total", "args": [2, 3], "expect": 5},
							{"call": "total", "args": [10, 20], "expect": 30},
						],
					},
				],
			},
			{
				"id": "w06_l4",
				"title": "Typed Params & Defaults",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Pro functions say what they take and give: [code]func damage(base: int) -> int:[/code]. A parameter can have a [b]default[/b] used when it's left out: [code]crit: bool = false[/code]. Defaults go last.",
						"example": r"""
extends Node

func _ready():
	print(damage(10))
	print(damage(10, true))

func damage(base: int, crit: bool = false) -> int:
	if crit:
		return base * 2
	return base
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	greet()
	greet("Bit")

func greet(who: String = "stranger"):
	print("Hi, ", who)
""",
						"choices": ["Hi, stranger\nHi, Bit", "Hi, \nHi, Bit", "Hi, Bit\nHi, Bit"],
						"answer": 0,
						"why": "No value given → the default [code]\"stranger\"[/code] is used.",
					},
					{
						"type": "code",
						"task": "Write [code]coins_for(enemies: int, bonus: int = 0) -> int[/code]: each enemy is worth 10 coins, plus the bonus.",
						"starter": r"""
extends Node

func coins_for(enemies: int) -> int:
	return enemies * 10
""",
						"solution": r"""
extends Node

func coins_for(enemies: int, bonus: int = 0) -> int:
	return enemies * 10 + bonus
""",
						"hints": [
							"Add a second parameter with a default: [code]bonus: int = 0[/code]",
							"Return [code]enemies * 10 + bonus[/code]",
						],
						"checks": [
							{"code_has": "->\\s*int", "msg": "Keep the [code]-> int[/code] return type."},
							{"call": "coins_for", "args": [3], "expect": 30},
							{"call": "coins_for", "args": [3, 5], "expect": 35, "msg": "With a bonus of 5, 3 enemies give 35."},
						],
					},
					{
						"type": "quiz",
						"q": "[code]func heal(amount: int):[/code] — what happens with [code]heal(\"lots\")[/code]?",
						"choices": ["Godot reports an error", "It heals a lot", "It heals 0"],
						"answer": 0,
						"why": "The type says int. Text isn't an int, so Godot stops you before the bug sneaks in.",
					},
					{
						"type": "fix",
						"task": "This won't compile: a parameter with a default must come [b]after[/b] the ones without. Fix the order so [code]shoot(3)[/code] prints [code]Pew x3 at speed 10[/code].",
						"starter": r"""
extends Node

func _ready():
	shoot(3)

func shoot(speed: int = 10, count: int):
	print("Pew x", count, " at speed ", speed)
""",
						"solution": r"""
extends Node

func _ready():
	shoot(3)

func shoot(count: int, speed: int = 10):
	print("Pew x", count, " at speed ", speed)
""",
						"hints": [
							"Swap the two parameters.",
							"[code]func shoot(count: int, speed: int = 10):[/code]",
						],
						"checks": [
							{"output": ["Pew x3 at speed 10"]},
						],
					},
				],
			},
			{
				"id": "w06_l5",
				"title": "Boss: Battle System",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "slime.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Every RPG has a battle formula hidden inside. Big systems are just small functions calling each other. Build three: the attack power, the damage after armour, and how many hits a fight takes.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print(triple(add_one(2)))

func add_one(n):
	return n + 1

func triple(n):
	return n * 3
""",
						"choices": ["9", "7", "6"],
						"answer": 0,
						"why": "Inside first: [code]add_one(2)[/code] is 3, then [code]triple(3)[/code] is 9.",
					},
					{
						"type": "code",
						"task": "1. [code]attack_power(level)[/code] → level × 3\n2. [code]damage_after_armor(power, armor)[/code] → power − armor, but never less than 1 (use [code]max[/code])\n3. [code]hits_to_defeat(hp, level, armor)[/code] → how many hits to bring hp to 0 or below. Use your other two functions!",
						"starter": r"""
extends Node

func attack_power(level: int) -> int:
	return 0

func damage_after_armor(power: int, armor: int) -> int:
	return 0

func hits_to_defeat(hp: int, level: int, armor: int) -> int:
	return 0
""",
						"solution": r"""
extends Node

func attack_power(level: int) -> int:
	return level * 3

func damage_after_armor(power: int, armor: int) -> int:
	return max(power - armor, 1)

func hits_to_defeat(hp: int, level: int, armor: int) -> int:
	var dmg = damage_after_armor(attack_power(level), armor)
	var hits = 0
	while hp > 0:
		hp -= dmg
		hits += 1
	return hits
""",
						"hints": [
							"[code]max(a, b)[/code] gives the bigger of two numbers, so [code]max(power - armor, 1)[/code] is never below 1.",
							"In hits_to_defeat, first work out [code]var dmg = damage_after_armor(attack_power(level), armor)[/code].",
							"Then count with a while loop: [code]while hp > 0:[/code] subtract dmg and add 1 to a hits counter. Return hits.",
						],
						"checks": [
							{"call": "attack_power", "args": [4], "expect": 12},
							{"call": "damage_after_armor", "args": [12, 5], "expect": 7},
							{"call": "damage_after_armor", "args": [3, 10], "expect": 1, "msg": "Damage should never drop below 1 — use max()."},
							{"code_has": "func\\s+hits_to_defeat[\\s\\S]*damage_after_armor\\s*\\(", "msg": "Make hits_to_defeat call your other functions."},
							{"call": "hits_to_defeat", "args": [50, 4, 5], "expect": 8, "msg": "50 hp, 7 damage per hit → 8 hits."},
							{"call": "hits_to_defeat", "args": [10, 10, 0], "expect": 1},
						],
					},
					{
						"type": "code",
						"task": "Now narrate the fight! Write [code]battle_report(who, hp, level)[/code] that returns text like [code]Slime falls in 3 hits![/code], or [code]Slime falls in 1 hit![/code] when it's one hit. Damage per hit is [code]level * 3[/code].",
						"starter": r"""
extends Node

func _ready():
	print(battle_report("Slime", 20, 3))
	print(battle_report("Bat", 5, 3))

func battle_report(who, hp, level):
	return ""
""",
						"solution": r"""
extends Node

func _ready():
	print(battle_report("Slime", 20, 3))
	print(battle_report("Bat", 5, 3))

func battle_report(who, hp, level):
	var dmg = level * 3
	var hits = 0
	while hp > 0:
		hp -= dmg
		hits += 1
	if hits == 1:
		return who + " falls in 1 hit!"
	return "%s falls in %d hits!" % [who, hits]
""",
						"hints": [
							"Count the hits like before, with damage [code]level * 3[/code].",
							"Use an [code]if hits == 1:[/code] to return the singular version early.",
							"Otherwise: [code]return \"%s falls in %d hits!\" % [who, hits][/code]",
						],
						"checks": [
							{"call": "battle_report", "args": ["Slime", 20, 3], "expect": "Slime falls in 3 hits!"},
							{"call": "battle_report", "args": ["Bat", 5, 3], "expect": "Bat falls in 1 hit!", "msg": "One hit should say [code]1 hit![/code], not hits."},
							{"output": ["Slime falls in 3 hits!", "Bat falls in 1 hit!"]},
						],
					},
					{
						"type": "quiz",
						"q": "Why split a battle system into small functions?",
						"choices": [
							"Each piece is easy to test, reuse and fix",
							"Godot runs small functions faster than big ones",
							"Functions can only have 3 lines",
						],
						"answer": 0,
						"why": "Small named pieces = fewer bugs and less copy-paste. That's how real games stay sane.",
					},
				],
			},
		],
	}
