extends RefCounted
## World 3 — Variables & Math.


static func world() -> Dictionary:
	return {
		"id": "w03",
		"title": "Variables & Math",
		"blurb": "Store health, count coins and crunch damage numbers.",
		"color": Color("#ffb74d"),
		"lessons": [
			{
				"id": "w03_l1",
				"title": "Variables Are Boxes",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [b]variable[/b] is a labelled box that holds a value. [code]var coins = 10[/code] makes a box called [code]coins[/code] with 10 inside. Change it any time: [code]coins = 15[/code]. Shortcut: [code]coins += 5[/code] adds 5, [code]coins -= 1[/code] takes 1 away.",
						"example": r"""
extends Node

var coins = 10

func _ready():
	print(coins)
	coins += 5
	print(coins)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var coins = 10
	coins = coins + 5
	print(coins)
""",
						"choices": ["15", "10", "coins + 5"],
						"answer": 0,
						"why": "Godot works out [code]coins + 5[/code] (that's 15) and puts it back in the box.",
					},
					{
						"type": "code",
						"task": "Bit needs health! Create a variable [code]health[/code] that starts at [code]100[/code]. Put it [b]above[/b] [code]_ready()[/code].",
						"starter": r"""
extends Node

# Create your health variable here

func _ready():
	print(health)
""",
						"solution": r"""
extends Node

var health = 100

func _ready():
	print(health)
""",
						"hints": [
							"Variables start with the word [code]var[/code].",
							"Write [code]var health = 100[/code] on its own line, above [code]func _ready():[/code]",
						],
						"checks": [
							{"var": "health", "expect": 100, "msg": "Make a variable called [code]health[/code] set to 100."},
							{"output": ["100"]},
						],
					},
					{
						"type": "code",
						"task": "Bit grabbed 3 coins! Use [code]+=[/code] to add 3 to [code]coins[/code] before it gets printed.",
						"starter": r"""
extends Node

var coins = 0

func _ready():
	# Add 3 to coins here using +=
	print("Coins: ", coins)
""",
						"solution": r"""
extends Node

var coins = 0

func _ready():
	coins += 3
	print("Coins: ", coins)
""",
						"hints": [
							"The line goes [i]above[/i] the print, so the coins are added before printing.",
							"Write [code]coins += 3[/code] (with a Tab in front).",
						],
						"checks": [
							{"code_has": "\\+=", "msg": "Use the [code]+=[/code] shortcut."},
							{"var": "coins", "expect": 3},
							{"output": ["Coins: 3"]},
						],
					},
					{
						"type": "quiz",
						"q": "[code]lives[/code] is 3. What is it after [code]lives -= 1[/code]?",
						"choices": ["2", "4", "-1"],
						"answer": 0,
						"why": "[code]-=[/code] subtracts and stores. Ouch, one life down!",
					},
				],
			},
			{
				"id": "w03_l2",
				"title": "Math Time",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Godot is a super-fast calculator: [code]+[/code] add, [code]-[/code] subtract, [code]*[/code] multiply, [code]/[/code] divide, and [code]%[/code] gives the [b]remainder[/b] after dividing. Brackets go first, just like in maths class.",
						"example": r"""
extends Node

func _ready():
	print(10 + 5)
	print(4 * 3)
	print(10 % 3)
	print((2 + 3) * 4)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print(7 / 2)
	print(7 % 2)
""",
						"choices": ["3\n1", "3.5\n1", "3.5\n0"],
						"answer": 0,
						"why": "7 and 2 are whole numbers, so [code]/[/code] chops off the .5. And 7 split by 2 leaves a remainder of 1.",
					},
					{
						"type": "code",
						"task": "A slime has 50 HP. Your sword hits [b]3 times[/b] for [code]damage[/code] each. Subtract [code]damage * 3[/code] from [code]slime_hp[/code].",
						"starter": r"""
extends Node

var slime_hp = 50
var damage = 12

func _ready():
	# Hit the slime 3 times!
	print(slime_hp)
""",
						"solution": r"""
extends Node

var slime_hp = 50
var damage = 12

func _ready():
	slime_hp -= damage * 3
	print(slime_hp)
""",
						"hints": [
							"You need [code]-=[/code] and [code]*[/code] in the same line.",
							"Write [code]slime_hp -= damage * 3[/code] above the print.",
						],
						"checks": [
							{"code_has": "\\*", "msg": "Use [code]*[/code] to multiply the damage by 3."},
							{"var": "slime_hp", "expect": 14},
							{"output": ["14"]},
						],
					},
					{
						"type": "fix",
						"task": "Bit wants the [b]average[/b] of two scores, 80 and 90. That should be 85, but this prints 125! Fix it.",
						"starter": r"""
extends Node

func _ready():
	print(80 + 90 / 2)
""",
						"solution": r"""
extends Node

func _ready():
	print((80 + 90) / 2)
""",
						"hints": [
							"Division happens before addition. So this does 90 / 2 first.",
							"Wrap the addition in brackets: [code](80 + 90) / 2[/code]",
						],
						"checks": [
							{"output": ["85"]},
						],
					},
					{
						"type": "quiz",
						"q": "What is [code]10 % 3[/code]?",
						"choices": ["1", "3", "3.33"],
						"answer": 0,
						"why": "3 goes into 10 three times (9), leaving [b]1[/b]. Great for things like \"every 3rd turn\".",
					},
				],
			},
			{
				"id": "w03_l3",
				"title": "Ints, Floats & Text",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Numbers come in two flavours: [b]int[/b] (whole: [code]5[/code]) and [b]float[/b] (with a dot: [code]2.5[/code], [code]5.0[/code]). If one side of a sum is a float, the answer is a float. And to glue a number onto text with [code]+[/code], first turn it into text with [code]str()[/code].",
						"example": r"""
extends Node

func _ready():
	print(5 / 2)
	print(5 / 2.0)
	print("Gold: " + str(99))
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print(7 / 2.0)
	print(2.5 * 2)
""",
						"choices": ["3.5\n5.0", "3\n5", "3.5\n5"],
						"answer": 0,
						"why": "Floats stay floats: [code]2.5 * 2[/code] is [code]5.0[/code], with the .0 to prove it.",
					},
					{
						"type": "fix",
						"task": "This crashes with [i]Invalid operands[/i]. Make it print [code]Score: 250[/code].",
						"starter": r"""
extends Node

var score = 250

func _ready():
	print("Score: " + score)
""",
						"solution": r"""
extends Node

var score = 250

func _ready():
	print("Score: " + str(score))
""",
						"hints": [
							"You can't add text and a number with [code]+[/code].",
							"Wrap the number: [code]str(score)[/code]",
						],
						"checks": [
							{"code_has": "str\\(", "msg": "Turn the number into text with [code]str()[/code]."},
							{"output": ["Score: 250"]},
						],
					},
					{
						"type": "code",
						"task": "Bit found a speed boost! Double [code]speed[/code] (multiply it by 2) before it's printed.",
						"starter": r"""
extends Node

var speed = 4.5

func _ready():
	# Double the speed here
	print(speed)
""",
						"solution": r"""
extends Node

var speed = 4.5

func _ready():
	speed *= 2
	print(speed)
""",
						"hints": [
							"There's a shortcut like [code]+=[/code] for multiplying too.",
							"Write [code]speed *= 2[/code] (or [code]speed = speed * 2[/code]).",
						],
						"checks": [
							{"var": "speed", "expect": 9.0},
							{"output": ["9.0"]},
						],
					},
					{
						"type": "quiz",
						"q": "Which of these is a [b]float[/b]?",
						"choices": ["3.0", "3", "\"3\""],
						"answer": 0,
						"why": "The dot makes it a float. [code]3[/code] is an int and [code]\"3\"[/code] is text (a string).",
					},
				],
			},
			{
				"id": "w03_l4",
				"title": "Types, := and const",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "You can tell Godot what [b]type[/b] a variable holds: [code]var hp: int = 100[/code]. Now Godot shouts if you put text in it — bugs caught early! Lazy version: [code]var hp := 100[/code] (Godot guesses int). And [code]const MAX_HP = 100[/code] is a value that can [b]never[/b] change.",
						"example": r"""
extends Node

const MAX_HP = 100
var hp: int = 80
var hero_name := "Bit"

func _ready():
	print(hero_name, " has ", hp, "/", MAX_HP)
""",
					},
					{
						"type": "quiz",
						"q": "[code]var lives: int = 3[/code]. What happens with [code]lives = \"three\"[/code]?",
						"choices": ["Godot shows an error", "lives becomes 3", "It works fine"],
						"answer": 0,
						"why": "[code]lives[/code] promised to hold an [code]int[/code], so text isn't allowed. Types are your bug shield!",
					},
					{
						"type": "fix",
						"task": "Godot refuses to run this. Keep the [code]: int[/code] type, but set [code]hp[/code] to [code]100[/code].",
						"starter": r"""
extends Node

var hp: int = "full"

func _ready():
	print(hp)
""",
						"solution": r"""
extends Node

var hp: int = 100

func _ready():
	print(hp)
""",
						"hints": [
							"\"full\" is text. An int variable needs a whole number.",
							"Change it to [code]var hp: int = 100[/code]",
						],
						"checks": [
							{"code_has": "hp\\s*:\\s*int", "msg": "Keep the [code]: int[/code] type on hp."},
							{"var": "hp", "expect": 100},
						],
					},
					{
						"type": "read",
						"text": "Gluing lots of values into text gets messy. Use a [b]format string[/b]: put [code]%s[/code] (any value) or [code]%d[/code] (whole number) where values go, then [code]%[/code] and a list of values in [code][ ][/code].",
						"example": r"""
extends Node

func _ready():
	print("%s has %d hp" % ["Bit", 5])
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

const MAX_HP = 100
var hp := 75

func _ready():
	print("%d/%d HP" % [hp, MAX_HP])
""",
						"choices": ["75/100 HP", "%d/%d HP", "75 / 100 HP"],
						"answer": 0,
						"why": "Each [code]%d[/code] is replaced by the next value in the list, in order.",
					},
					{
						"type": "code",
						"task": "Use one format string to print [code]Bit is level 7 with 1200 gold[/code] from the three variables.",
						"starter": r"""
extends Node

var hero := "Bit"
var level := 7
var gold := 1200

func _ready():
	# print("%s is level %d with %d gold" % [ ... ])
	pass
""",
						"solution": r"""
extends Node

var hero := "Bit"
var level := 7
var gold := 1200

func _ready():
	print("%s is level %d with %d gold" % [hero, level, gold])
""",
						"hints": [
							"The text is [code]\"%s is level %d with %d gold\"[/code].",
							"After the text comes [code]%[/code] and the list [code][hero, level, gold][/code].",
						],
						"checks": [
							{"code_has": "%\\s*\\[", "msg": "Use a format string with [code]% [...][/code]."},
							{"output": ["Bit is level 7 with 1200 gold"]},
						],
					},
				],
			},
			{
				"id": "w03_l5",
				"title": "Boss: Loot Calculator",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "coin.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] The party just looted a dragon's cave! Every game with a shop needs a loot calculator. Use variables, constants, maths and printing to count the treasure.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var x := 10
	x += 5
	x *= 2
	x %= 7
	print(x)
""",
						"choices": ["2", "30", "4"],
						"answer": 0,
						"why": "10 → 15 → 30 → remainder of 30 ÷ 7, which is 2. Warm-up done!",
					},
					{
						"type": "code",
						"task": "1. Set [code]total_gold[/code] to [code]coins * GOLD_PER_COIN[/code]\n2. Make [code]gem_gold[/code] = [code]gems * gem_value[/code]\n3. Print [code]Coins worth: 115[/code], [code]Gems worth: 10.0[/code] and [code]Split 4 ways: 28[/code] (total_gold / 4)",
						"starter": r"""
extends Node

const GOLD_PER_COIN = 5
var coins := 23
var gems := 4
var gem_value := 2.5
var total_gold := 0

func _ready():
	# Your loot maths here!
	pass
""",
						"solution": r"""
extends Node

const GOLD_PER_COIN = 5
var coins := 23
var gems := 4
var gem_value := 2.5
var total_gold := 0

func _ready():
	total_gold = coins * GOLD_PER_COIN
	var gem_gold = gems * gem_value
	print("Coins worth: ", total_gold)
	print("Gems worth: ", gem_gold)
	print("Split 4 ways: ", total_gold / 4)
""",
						"hints": [
							"Start with [code]total_gold = coins * GOLD_PER_COIN[/code] (no [code]var[/code] — the box already exists).",
							"[code]var gem_gold = gems * gem_value[/code] is a float, so it prints as 10.0.",
							"Print with commas: [code]print(\"Split 4 ways: \", total_gold / 4)[/code] — int division drops the remainder.",
						],
						"checks": [
							{"var": "total_gold", "expect": 115, "msg": "[code]total_gold[/code] should be 23 × 5 = 115."},
							{"output": ["Coins worth: 115", "Gems worth: 10.0", "Split 4 ways: 28"]},
						],
					},
					{
						"type": "fix",
						"task": "The shop is broken! Buying a 30-gold item should leave [code]Wallet: 70[/code]. There are [b]two[/b] bugs.",
						"starter": r"""
extends Node

var price: int = 30
var wallet: int = 100

func _ready():
	wallet - price
	print("Wallet: " + wallet)
""",
						"solution": r"""
extends Node

var price: int = 30
var wallet: int = 100

func _ready():
	wallet -= price
	print("Wallet: " + str(wallet))
""",
						"hints": [
							"[code]wallet - price[/code] does the maths but never stores the answer.",
							"Use [code]wallet -= price[/code], then print with [code]str(wallet)[/code].",
						],
						"checks": [
							{"var": "wallet", "expect": 70, "msg": "The wallet should drop to 70 after buying."},
							{"output": ["Wallet: 70"]},
						],
					},
					{
						"type": "order",
						"task": "Bit drinks a potion: start [code]hp[/code] at 40, heal 25, then print the result.",
						"lines": ["extends Node", "var hp := 40", "func _ready():", "\thp += 25", "\tprint(\"HP: \", hp)"],
						"distractors": ["\thp = + 25"],
					},
				],
			},
		],
	}
