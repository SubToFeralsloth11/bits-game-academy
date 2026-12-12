extends RefCounted
## World 2 — Your First Script: attach scripts, extends, _ready, print, strings, comments, indentation.


static func world() -> Dictionary:
	return {
		"id": "w02",
		"title": "Your First Script",
		"blurb": "Teach your nodes to talk with GDScript, Godot's own language.",
		"color": Color("#81c784"),
		"lessons": [
			{
				"id": "w02_l1",
				"title": "Attach a Script",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Nodes on their own just sit there. A [b]script[/b] gives a node a brain! Godot's language is [b]GDScript[/b] — short, friendly, and made for games. To give a node a script: right-click it in the Scene dock and pick [b]Attach Script[/b] (or click the little scroll icon).",
					},
					{
						"type": "quiz",
						"q": "How do you give a node its own script in the editor?",
						"choices": [
							"Right-click it in the Scene dock and choose Attach Script",
							"Drag it into the Output panel",
							"Rename it to [code]script[/code]",
						],
						"answer": 0,
						"why": "Attach Script creates a new [code].gd[/code] file and plugs it into that node.",
					},
					{
						"type": "editor",
						"task": "Give Main a brain and make it say hello in the Output panel.",
						"project": {
							"scenes": {"main.tscn": {"type": "Node2D", "name": "Main"}},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Right-click [b]Main[/b] in the Scene dock, choose [b]Attach Script[/b], then press [b]Create[/b]",
								"check": func(ed): return ed.script_of("") != "",
							},
							{
								"text": "In the script, replace [code]pass[/code] inside [code]func _ready():[/code] with [code]print(\"Hello, Godot!\")[/code]",
								"check": func(ed): return ed.script_of("").contains("print("),
							},
							{
								"text": "Press [b]Run Project ▶[/b] (F5) and spot [code]Hello, Godot![/code] in the Output panel",
								"play": true,
								"check": func(ed): return ed.output.has("Hello, Godot!"),
							},
						],
						"solution": func(ed): ed.attach_script("", HELLO_SRC),
						"hints": [
							"Right-click Main. The menu has [b]Attach Script[/b]. The dialog's defaults are fine — just press Create.",
							"In the script editor find [code]func _ready():[/code]. Delete the [code]pass[/code] line under it and type the print line, keeping the Tab in front.",
							"Your line should be exactly: [code]print(\"Hello, Godot!\")[/code]. Then press ▶ in the top-right corner.",
						],
					},
					{
						"type": "quiz",
						"q": "Where do your [code]print()[/code] messages show up?",
						"choices": ["In the Output panel at the bottom", "On the game screen", "In the FileSystem dock"],
						"answer": 0,
						"why": "print() talks to [i]you[/i], the developer, in the Output panel. Players never see it.",
					},
				],
			},
			{
				"id": "w02_l2",
				"title": "extends & _ready()",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Every script starts with [code]extends[/code] — it says what kind of node the script powers. Then comes [code]func _ready():[/code], a function Godot calls [b]once[/b], when the node appears in the game. The lines indented under it are what happens.",
						"example": r"""
extends Node

func _ready():
	print("Bit is ready to roll!")
""",
					},
					{
						"type": "quiz",
						"q": "What does [code]extends Node2D[/code] at the top of a script mean?",
						"choices": [
							"This script powers a Node2D",
							"The game window gets bigger",
							"The script runs two times",
						],
						"answer": 0,
						"why": "The script [i]extends[/i] (adds to) a Node2D, so it can use everything a Node2D can do.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print("Power on")
	print("Systems go")
""",
						"choices": ["Power on\nSystems go", "Systems go\nPower on", "Power on Systems go"],
						"answer": 0,
						"why": "Lines run from top to bottom, and each print() starts a new line.",
					},
					{
						"type": "code",
						"task": "Add a [code]_ready()[/code] function that prints [code]Bit online![/code]",
						"starter": r"""
extends Node

# Write func _ready(): below, then an indented print line.
""",
						"solution": r"""
extends Node

func _ready():
	print("Bit online!")
""",
						"hints": [
							"A function starts with [code]func _ready():[/code] — don't forget the colon.",
							"The next line needs a Tab in front: [code]	print(\"Bit online!\")[/code]",
						],
						"checks": [
							{"code_has": "func\\s+_ready\\s*\\(", "msg": "Create a function called [code]_ready()[/code]."},
							{"output": ["Bit online!"]},
						],
					},
					{
						"type": "quiz",
						"q": "When does Godot run [code]_ready()[/code]?",
						"choices": [
							"Once, when the node enters the game",
							"Every single frame",
							"Only when you press Space",
						],
						"answer": 0,
						"why": "It's the node's \"I've arrived!\" moment. Perfect for setting things up.",
					},
				],
			},
			{
				"id": "w02_l3",
				"title": "print() & Strings",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Text in quotes is called a [b]string[/b]: [code]\"Hello\"[/code]. You can give print() several things separated by commas — Godot glues them together with [b]no spaces[/b]. So add your own space inside the quotes!",
						"example": r"""
extends Node

func _ready():
	print("Coins: ", 5)
	print("Level", 2)
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print("Lv", 3, "!")
""",
						"choices": ["Lv3!", "Lv 3 !", "Lv, 3, !"],
						"answer": 0,
						"why": "print() sticks the pieces together with no spaces in between.",
					},
					{
						"type": "code",
						"task": "Print this game intro, one line each:\n[code]Welcome, hero![/code]\n[code]Your quest: find 3 stars.[/code]\n[code]Good luck![/code]",
						"starter": r"""
extends Node

func _ready():
	print("Welcome, hero!")
	# Print the other two lines here
""",
						"solution": r"""
extends Node

func _ready():
	print("Welcome, hero!")
	print("Your quest: find 3 stars.")
	print("Good luck!")
""",
						"hints": [
							"Each line needs its own [code]print()[/code].",
							"Copy the text exactly, including the colon and the full stop.",
							"Add: [code]print(\"Your quest: find 3 stars.\")[/code] and [code]print(\"Good luck!\")[/code]",
						],
						"checks": [
							{"output": ["Welcome, hero!", "Your quest: find 3 stars.", "Good luck!"]},
						],
					},
					{
						"type": "fix",
						"task": "Bug hunt! This script won't even start. Find the bug and squash it.",
						"starter": r"""
extends Node

func _ready():
	print("Game over!)
""",
						"solution": r"""
extends Node

func _ready():
	print("Game over!")
""",
						"hints": [
							"Look closely at the quotes. Strings need one at the start [i]and[/i] one at the end.",
							"The closing [code]\"[/code] is missing before the [code])[/code].",
						],
						"checks": [
							{"output": ["Game over!"]},
						],
					},
					{
						"type": "quiz",
						"q": "Which one of these is a string?",
						"choices": ["\"42\"", "42", "print"],
						"answer": 0,
						"why": "Anything inside quotes is a string — even if it looks like a number.",
					},
				],
			},
			{
				"id": "w02_l4",
				"title": "Comments & Indentation",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A line starting with [code]#[/code] is a [b]comment[/b]: notes for humans, ignored by Godot.\n\n[b]Indentation[/b] is the gap at the start of a line, made with the [b]Tab[/b] key. It's how Godot knows which lines [i]belong[/i] to what. A line ending in a colon [b]:[/b] (like [code]func _ready():[/code]) starts a block, and the lines pushed in by one Tab under it [i]are[/i] that block: they run when it runs. The first line back at the left edge ends the block. No Tab = not inside!",
						"example": r"""
extends Node

# This whole line is a note for humans.
func _ready():
	print("I'm inside _ready!")  # notes can go here too
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	# print("Self destruct!")
	print("Phew, safe.")
""",
						"choices": ["Phew, safe.", "Self destruct!\nPhew, safe.", "Self destruct!"],
						"answer": 0,
						"why": "The # turned the self-destruct line into a comment. Godot skips it. Phew indeed!",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print("Bit wakes up")
	print("Bit waves")

func nap():
	print("Bit sleeps")
""",
						"choices": ["Bit wakes up\nBit waves", "Bit wakes up\nBit waves\nBit sleeps", "Bit sleeps"],
						"answer": 0,
						"why": "Indentation decides who owns a line. The first two prints are indented under [code]func _ready():[/code], so they run when the game starts. [code]Bit sleeps[/code] is indented under [code]func nap():[/code], so it only runs if someone calls [code]nap()[/code], and nobody did.",
					},
					{
						"type": "fix",
						"task": "This print line has escaped from its function. Put it back inside!",
						"starter": r"""
extends Node

func _ready():
print("I need a tab!")
""",
						"solution": r"""
extends Node

func _ready():
	print("I need a tab!")
""",
						"hints": [
							"Lines inside a function must be indented.",
							"Put your cursor at the start of the print line and press Tab.",
						],
						"checks": [
							{"output": ["I need a tab!"]},
						],
					},
					{
						"type": "order",
						"task": "Build a script that prints [code]Ready...[/code] and then [code]Jump![/code]",
						"lines": ["extends Node", "func _ready():", "\tprint(\"Ready...\")", "\tprint(\"Jump!\")"],
						"distractors": ["func _ready()", "extends Jump"],
					},
					{
						"type": "quiz",
						"q": "What does Godot do with [code]# make Bit faster later[/code]?",
						"choices": ["Ignores it — it's a comment", "Makes Bit faster", "Shows an error"],
						"answer": 0,
						"why": "Comments are sticky notes for you and your team. Godot doesn't read them.",
					},
				],
			},
			{
				"id": "w02_l5",
				"title": "Boss: Robot Boot Sequence",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "bit.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Uh-oh, I just rebooted and my startup program is gone! Help me write my [b]boot sequence[/b], fix my broken backup, and then plug the script into my node in the editor.",
					},
					{
						"type": "code",
						"task": "Write my boot sequence. Print exactly:\n[code][BOOT] Bit OS v1.0[/code]\n[code][CHECK] Wheels... OK[/code]\n[code][CHECK] Laser... OK[/code]\n[code][READY] Let's make games![/code]",
						"starter": r"""
extends Node

func _ready():
	print("[BOOT] Bit OS v1.0")
	# Now the two checks and the ready line
""",
						"solution": r"""
extends Node

func _ready():
	print("[BOOT] Bit OS v1.0")
	print("[CHECK] Wheels... OK")
	print("[CHECK] Laser... OK")
	print("[READY] Let's make games!")
""",
						"hints": [
							"Four lines means four print() calls, top to bottom.",
							"Copy carefully: the square brackets and the three dots are part of the text.",
							"Last line: [code]print(\"[READY] Let's make games!\")[/code]",
						],
						"checks": [
							{"output": ["[BOOT] Bit OS v1.0", "[CHECK] Wheels... OK", "[CHECK] Laser... OK", "[READY] Let's make games!"]},
						],
					},
					{
						"type": "fix",
						"task": "My backup script has [b]two[/b] bugs. Fix both so it prints [code]Backup loaded[/code] then [code]All good[/code].",
						"starter": r"""
extends Node

func _ready()
	print("Backup loaded")
print("All good")
""",
						"solution": r"""
extends Node

func _ready():
	print("Backup loaded")
	print("All good")
""",
						"hints": [
							"One bug is on the [code]func[/code] line, one is on the last line.",
							"[code]func _ready()[/code] needs a colon at the end. The last print needs a Tab in front.",
						],
						"checks": [
							{"output": ["Backup loaded", "All good"]},
						],
					},
					{
						"type": "editor",
						"task": "Plug a script into the [b]Bit[/b] node and bring me to life!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Bit", "props": {"texture": "res://bit.svg", "position": Vector2(576, 324), "scale": Vector2(2, 2)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Right-click [b]Bit[/b] (not Main!) in the Scene dock and choose [b]Attach Script[/b]",
								"check": func(ed): return ed.script_of("Bit") != "",
							},
							{
								"text": "In [code]_ready()[/code], print [code]Bit is ALIVE![/code]",
								"check": func(ed): return ed.script_of("Bit").contains("print("),
							},
							{
								"text": "Press [b]Run Project ▶[/b] and check the Output panel",
								"play": true,
								"check": func(ed): return ed.output.has("Bit is ALIVE!"),
							},
						],
						"solution": func(ed): ed.attach_script("Bit", ALIVE_SRC),
						"hints": [
							"Make sure you right-click the [b]Bit[/b] node, the child under Main.",
							"Replace [code]pass[/code] in [code]_ready()[/code] with [code]print(\"Bit is ALIVE!\")[/code]",
						],
					},
					{
						"type": "quiz",
						"q": "Your script is attached to a Sprite2D. What should its first line be?",
						"choices": ["extends Sprite2D", "extends Label", "func _ready():"],
						"answer": 0,
						"why": "The script extends the type of node it's attached to. Godot writes this line for you when you Attach Script.",
					},
				],
			},
		],
	}


const HELLO_SRC := r"""extends Node2D


func _ready() -> void:
	print("Hello, Godot!")
"""

const ALIVE_SRC := r"""extends Sprite2D


func _ready() -> void:
	print("Bit is ALIVE!")
"""
