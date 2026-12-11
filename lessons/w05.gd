extends RefCounted
## World 5 — Loops: for/range, start & step, looping lists, while, break/continue, nested loops.


static func world() -> Dictionary:
	return {
		"id": "w05",
		"title": "Loops",
		"blurb": "Make the computer do the boring repeating so you don't have to.",
		"color": Color("#ba68c8"),
		"lessons": [
			{
				"id": "w05_l1",
				"title": "The for Loop",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Want to do something 100 times? Don't copy-paste 100 lines! A [code]for[/code] loop repeats its indented lines. [code]for i in range(3):[/code] runs 3 times, and [code]i[/code] counts [code]0, 1, 2[/code] — programmers start counting at zero.",
						"example": r"""
extends Node

func _ready():
	for i in range(3):
		print("Lap ", i)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	for i in range(3):
		print(i)
""",
						"choices": ["0\n1\n2", "1\n2\n3", "0\n1\n2\n3"],
						"answer": 0,
						"why": "[code]range(3)[/code] gives 0, 1, 2 — three numbers, starting at zero.",
					},
					{
						"type": "code",
						"task": "Bit is collecting coins! Use a [code]for[/code] loop to print [code]Coin![/code] [b]4 times[/b].",
						"starter": r"""
extends Node

func _ready():
	print("Coin!")
""",
						"solution": r"""
extends Node

func _ready():
	for i in range(4):
		print("Coin!")
""",
						"hints": [
							"Put [code]for i in range(4):[/code] above the print.",
							"The print must be indented one more Tab so it's [i]inside[/i] the loop.",
						],
						"checks": [
							{"code_has": "\\bfor\\b", "msg": "Use a [code]for[/code] loop — no copy-pasting!"},
							{"output": ["Coin!", "Coin!", "Coin!", "Coin!"]},
						],
					},
					{
						"type": "code",
						"task": "Each of the 10 slimes drops 5 gold. Use a loop to add 5 to [code]gold[/code] 10 times.",
						"starter": r"""
extends Node

var gold = 0

func _ready():
	# loop 10 times, adding 5 each time
	print("Gold: ", gold)
""",
						"solution": r"""
extends Node

var gold = 0

func _ready():
	for i in range(10):
		gold += 5
	print("Gold: ", gold)
""",
						"hints": [
							"Loop with [code]for i in range(10):[/code]",
							"Inside the loop: [code]gold += 5[/code]. Keep the print [i]outside[/i] (less indented) so it prints once.",
						],
						"checks": [
							{"code_has": "\\bfor\\b", "msg": "Use a [code]for[/code] loop."},
							{"var": "gold", "expect": 50},
							{"output": ["Gold: 50"]},
						],
					},
					{
						"type": "quiz",
						"q": "How many times does [code]for i in range(10):[/code] loop?",
						"choices": ["10", "9", "11"],
						"answer": 0,
						"why": "10 times — with [code]i[/code] going from 0 up to 9.",
					},
				],
			},
			{
				"id": "w05_l2",
				"title": "Counting Tricks",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "[code]range[/code] has more tricks: [code]range(1, 4)[/code] → 1, 2, 3 (start, stop before). [code]range(0, 10, 5)[/code] → 0, 5 (count by 5). [code]range(3, 0, -1)[/code] → 3, 2, 1 (count down!).",
						"example": r"""
extends Node

func _ready():
	for n in range(3, 0, -1):
		print(n, "...")
	print("GO!")
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	for i in range(2, 10, 3):
		print(i)
""",
						"choices": ["2\n5\n8", "2\n5\n8\n11", "3\n6\n9"],
						"answer": 0,
						"why": "Start at 2, add 3 each time, stop before 10: 2, 5, 8.",
					},
					{
						"type": "code",
						"task": "Rocket launch! Count down [code]5 4 3 2 1[/code] (one per line) with a loop, then print [code]Liftoff![/code]",
						"starter": r"""
extends Node

func _ready():
	# count down from 5 to 1
	print("Liftoff!")
""",
						"solution": r"""
extends Node

func _ready():
	for n in range(5, 0, -1):
		print(n)
	print("Liftoff!")
""",
						"hints": [
							"Count down with a negative step: [code]range(start, stop, -1)[/code]",
							"The stop number is never reached, so to end at 1 you stop at 0: [code]for n in range(5, 0, -1):[/code]",
						],
						"checks": [
							{"code_has": "\\bfor\\b", "msg": "Use a [code]for[/code] loop."},
							{"output": ["5", "4", "3", "2", "1", "Liftoff!"]},
						],
					},
					{
						"type": "fix",
						"task": "The level select should list [code]Level 1[/code] to [code]Level 10[/code], but it starts at 0 and stops at 9. Fix the range!",
						"starter": r"""
extends Node

func _ready():
	for level in range(10):
		print("Level ", level)
""",
						"solution": r"""
extends Node

func _ready():
	for level in range(1, 11):
		print("Level ", level)
""",
						"hints": [
							"Give range a start number.",
							"[code]range(1, 11)[/code] counts 1 up to 10.",
						],
						"checks": [
							{"output": ["Level 1", "Level 2", "Level 3", "Level 4", "Level 5", "Level 6", "Level 7", "Level 8", "Level 9", "Level 10"]},
						],
					},
					{
						"type": "code",
						"task": "Legend says a young mathematician added 1 to 100 in seconds. Bit can do it faster! Add every number from 1 to 100 into [code]total[/code].",
						"starter": r"""
extends Node

var total = 0

func _ready():
	# add 1 + 2 + 3 + ... + 100
	print(total)
""",
						"solution": r"""
extends Node

var total = 0

func _ready():
	for n in range(1, 101):
		total += n
	print(total)
""",
						"hints": [
							"Loop over [code]range(1, 101)[/code] — that's 1 up to 100.",
							"Inside the loop add the loop number: [code]total += n[/code]",
						],
						"checks": [
							{"code_has": "\\bfor\\b", "msg": "Use a loop — no typing 100 numbers!"},
							{"var": "total", "expect": 5050},
							{"output": ["5050"]},
						],
					},
				],
			},
			{
				"id": "w05_l3",
				"title": "Looping Through Lists",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A list of values in square brackets is an [b]array[/b]: [code][\"sword\", \"shield\", \"potion\"][/code]. A [code]for[/code] loop can walk through it, giving you one item at a time. (Much more on arrays in World 7!)",
						"example": r"""
extends Node

func _ready():
	var party = ["Bit", "Byte", "Pixel"]
	for hero in party:
		print(hero, " joins the party!")
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var loot = ["sword", "shield", "potion"]
	for item in loot:
		print("Got ", item)
""",
						"choices": ["Got sword\nGot shield\nGot potion", "Got loot", "Got 0\nGot 1\nGot 2"],
						"answer": 0,
						"why": "[code]item[/code] becomes each element in turn, in order.",
					},
					{
						"type": "code",
						"task": "Add up all the coin piles in [code]piles[/code] into [code]total[/code], then print [code]Total: 41[/code].",
						"starter": r"""
extends Node

var piles = [5, 10, 25, 1]
var total = 0

func _ready():
	# loop through piles
	print("Total: ", total)
""",
						"solution": r"""
extends Node

var piles = [5, 10, 25, 1]
var total = 0

func _ready():
	for pile in piles:
		total += pile
	print("Total: ", total)
""",
						"hints": [
							"[code]for pile in piles:[/code] gives you each number.",
							"Inside the loop: [code]total += pile[/code]",
						],
						"checks": [
							{"code_has": "for\\s+\\w+\\s+in\\s+piles", "msg": "Loop through [code]piles[/code] with [code]for ... in piles:[/code]"},
							{"var": "total", "expect": 41},
							{"output": ["Total: 41"]},
						],
					},
					{
						"type": "code",
						"task": "How many slimes are in this wave? Loop through [code]enemies[/code] and count only the [code]\"slime\"[/code]s, then print [code]Slimes: 3[/code].",
						"starter": r"""
extends Node

var enemies = ["slime", "bat", "slime", "ghost", "slime"]
var slimes = 0

func _ready():
	# loop + if
	print("Slimes: ", slimes)
""",
						"solution": r"""
extends Node

var enemies = ["slime", "bat", "slime", "ghost", "slime"]
var slimes = 0

func _ready():
	for enemy in enemies:
		if enemy == "slime":
			slimes += 1
	print("Slimes: ", slimes)
""",
						"hints": [
							"Loop: [code]for enemy in enemies:[/code]",
							"Inside: [code]if enemy == \"slime\":[/code] and inside that, [code]slimes += 1[/code] (two Tabs deeper than the for).",
						],
						"checks": [
							{"code_has": "\\bif\\b", "msg": "Use an [code]if[/code] inside the loop to spot slimes."},
							{"var": "slimes", "expect": 3},
							{"output": ["Slimes: 3"]},
						],
					},
					{
						"type": "order",
						"task": "Print every item in the backpack, then [code]Done![/code] once at the end.",
						"lines": ["\tvar bag = [\"rope\", \"map\"]", "\tfor thing in bag:", "\t\tprint(thing)", "\tprint(\"Done!\")"],
						"distractors": ["\t\tprint(\"Done!\")"],
					},
				],
			},
			{
				"id": "w05_l4",
				"title": "while, break & continue",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [code]while[/code] loop keeps going [i]while[/i] a condition is true — great when you don't know how many times. Inside any loop, [code]break[/code] stops the loop right away, and [code]continue[/code] skips to the next round. Warning: a while that never becomes false runs forever!",
						"example": r"""
extends Node

func _ready():
	var hp = 100
	while hp > 0:
		hp -= 40
		print("Ouch! hp = ", hp)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var hp = 100
	var hits = 0
	while hp > 0:
		hp -= 30
		hits += 1
	print(hits)
""",
						"choices": ["4", "3", "5"],
						"answer": 0,
						"why": "100 → 70 → 40 → 10 → -20. After 4 hits hp isn't above 0 any more.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	for i in range(10):
		if i == 4:
			break
		if i % 2 == 0:
			continue
		print(i)
""",
						"choices": ["1\n3", "1\n3\n5\n7\n9", "0\n2"],
						"answer": 0,
						"why": "Even numbers are skipped by [code]continue[/code], and at 4 [code]break[/code] ends everything.",
					},
					{
						"type": "code",
						"task": "Bit is climbing a 100 m tower. Each jump gains 15 m. Use a [code]while[/code] loop to count [code]jumps[/code] until [code]height[/code] reaches at least 100.",
						"starter": r"""
extends Node

var height = 0
var jumps = 0

func _ready():
	# while height is less than 100...
	print("Jumps: ", jumps)
""",
						"solution": r"""
extends Node

var height = 0
var jumps = 0

func _ready():
	while height < 100:
		height += 15
		jumps += 1
	print("Jumps: ", jumps)
""",
						"hints": [
							"[code]while height < 100:[/code]",
							"Inside: [code]height += 15[/code] and [code]jumps += 1[/code]",
						],
						"checks": [
							{"code_has": "\\bwhile\\b", "msg": "Use a [code]while[/code] loop."},
							{"var": "jumps", "expect": 7},
							{"output": ["Jumps: 7"]},
						],
					},
					{
						"type": "fix",
						"task": "This loop never ends — the car never runs out of fuel! Fix it so it prints [code]Trips: 3[/code].",
						"starter": r"""
extends Node

func _ready():
	var fuel = 3
	var trips = 0
	while fuel > 0:
		trips += 1
	print("Trips: ", trips)
""",
						"solution": r"""
extends Node

func _ready():
	var fuel = 3
	var trips = 0
	while fuel > 0:
		trips += 1
		fuel -= 1
	print("Trips: ", trips)
""",
						"hints": [
							"What has to change for [code]fuel > 0[/code] to become false?",
							"Each trip uses fuel: add [code]fuel -= 1[/code] inside the loop.",
						],
						"checks": [
							{"output": ["Trips: 3"]},
						],
					},
				],
			},
			{
				"id": "w05_l5",
				"title": "Boss: Draw a Dungeon",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Real games build maps with [b]nested loops[/b] — a loop inside a loop. The outer loop walks the rows ([code]y[/code]), the inner loop walks each tile in the row ([code]x[/code]). Tile maps, inventories, chess boards... all grids!",
						"example": r"""
extends Node

func _ready():
	for y in range(3):
		var row = ""
		for x in range(4):
			row += "#"
		print(row)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	for y in range(2):
		for x in range(3):
			print(x, ",", y)
""",
						"choices": ["0,0\n1,0\n2,0\n0,1\n1,1\n2,1", "0,0\n0,1\n1,0\n1,1\n2,0\n2,1", "0,0\n1,1\n2,2"],
						"answer": 0,
						"why": "The inner loop (x) runs all the way through for each single step of the outer loop (y).",
					},
					{
						"type": "code",
						"task": "Draw a 7×4 dungeon room! Walls ([code]#[/code]) on the edges, floor ([code].[/code]) inside, and treasure ([code]$[/code]) at x 5, y 2:\n[code]#######[/code]\n[code]#.....#[/code]\n[code]#....$#[/code]\n[code]#######[/code]",
						"starter": r"""
extends Node

func _ready():
	for y in range(4):
		var row = ""
		# inner loop over x from 0 to 6
		# edges get "#", treasure spot gets "$", else "."
		print(row)
""",
						"solution": r"""
extends Node

func _ready():
	for y in range(4):
		var row = ""
		for x in range(7):
			if x == 0 or x == 6 or y == 0 or y == 3:
				row += "#"
			elif x == 5 and y == 2:
				row += "$"
			else:
				row += "."
		print(row)
""",
						"hints": [
							"Add [code]for x in range(7):[/code] inside the y loop, before the print.",
							"A tile is a wall if [code]x == 0 or x == 6 or y == 0 or y == 3[/code].",
							"Then [code]elif x == 5 and y == 2:[/code] adds [code]\"$\"[/code], and [code]else:[/code] adds [code]\".\"[/code].",
						],
						"checks": [
							{"code_has": "for[\\s\\S]*for", "msg": "Use a loop inside a loop."},
							{"output": ["#######", "#.....#", "#....$#", "#######"]},
						],
					},
					{
						"type": "code",
						"task": "Monster waves! Loop through [code]waves[/code]: print [code]Wave X: N slimes[/code] for each, but if a wave has more than 50 slimes print [code]RUN AWAY![/code] and [code]break[/code].",
						"starter": r"""
extends Node

var waves = [3, 8, 20, 99, 5]

func _ready():
	for i in range(waves.size()):
		var n = waves[i]
		# check n, maybe break
		print("Wave ", i + 1, ": ", n, " slimes")
""",
						"solution": r"""
extends Node

var waves = [3, 8, 20, 99, 5]

func _ready():
	for i in range(waves.size()):
		var n = waves[i]
		if n > 50:
			print("RUN AWAY!")
			break
		print("Wave ", i + 1, ": ", n, " slimes")
""",
						"hints": [
							"Put an [code]if n > 50:[/code] check before the print.",
							"Inside the if: [code]print(\"RUN AWAY!\")[/code] and then [code]break[/code].",
						],
						"checks": [
							{"code_has": "\\bbreak\\b", "msg": "Use [code]break[/code] to escape."},
							{"output": ["Wave 1: 3 slimes", "Wave 2: 8 slimes", "Wave 3: 20 slimes", "RUN AWAY!"]},
						],
					},
					{
						"type": "quiz",
						"q": "A grid has an outer loop of 5 rows and an inner loop of 8 columns. How many tiles get visited?",
						"choices": ["40", "13", "8"],
						"answer": 0,
						"why": "8 tiles per row × 5 rows = 40. Nested loops multiply!",
					},
				],
			},
		],
	}
