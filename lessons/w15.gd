extends RefCounted
## World 15 — Puzzle Mechanics: grids, Vector3i, pushing crates, pressure plates, doors + Tween, groups, win checks, reset.


static func world() -> Dictionary:
	return {
		"id": "w15",
		"title": "Puzzle Mechanics",
		"blurb": "Grids, pushable crates, pressure plates and secret doors: the toolkit of every puzzle game.",
		"color": Color("#9ccc65"),
		"lessons": [
			{
				"id": "w15_l1",
				"title": "Thinking in Grids",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Puzzle games like Sokoban live on a [b]grid[/b]: things sit on whole tiles, never in between. Godot has [code]Vector3i[/code] / [code]Vector2i[/code] — vectors of whole numbers, perfect for grid [b]cells[/b]. To snap a messy position to the nearest cell, use [code].round()[/code] and convert: [code]Vector3i(pos.round())[/code].",
						"example": r"""
extends Node

func _ready():
	var messy = Vector3(2.7, 0.1, -0.8)
	var cell = Vector3i(messy.round())
	print(cell)
	print(cell + Vector3i(1, 0, 0))
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	print(Vector3(2.6, 0, -1.4).round())
	print(Vector3i(2, 0, 5) + Vector3i(0, 0, -1))
""",
						"choices": ["(3.0, 0.0, -1.0)\n(2, 0, 4)", "(3, 0, -1)\n(2, 0, 4)", "(2.0, 0.0, -1.0)\n(2.0, 0.0, 4.0)"],
						"answer": 0,
						"why": "[code]round()[/code] keeps a float Vector3 (so it prints .0), while Vector3i is all whole numbers.",
					},
					{
						"type": "code",
						"task": "Write [code]to_cell(pos: Vector3) -> Vector3i[/code] that snaps a world position to the nearest grid cell.",
						"starter": r"""
extends Node

func to_cell(pos: Vector3) -> Vector3i:
	return Vector3i(pos)
""",
						"solution": r"""
extends Node

func to_cell(pos: Vector3) -> Vector3i:
	return Vector3i(pos.round())
""",
						"hints": [
							"[code]Vector3i(pos)[/code] just chops off decimals: 2.9 becomes 2. We want the [i]nearest[/i] cell.",
							"Round first: [code]return Vector3i(pos.round())[/code]",
						],
						"checks": [
							{"call": "to_cell", "args": [Vector3(2.9, 0, 1.2)], "expect": Vector3i(3, 0, 1), "msg": "2.9 should snap to 3, not 2."},
							{"call": "to_cell", "args": [Vector3(-0.7, 1, 4)], "expect": Vector3i(-1, 1, 4)},
						],
					},
					{
						"type": "code",
						"task": "Tiles are [code]TILE = 2.0[/code] units wide. Write [code]to_world(cell: Vector3i) -> Vector3[/code] that returns the cell's position in the world.",
						"starter": r"""
extends Node

const TILE = 2.0

func to_world(cell: Vector3i) -> Vector3:
	return Vector3.ZERO
""",
						"solution": r"""
extends Node

const TILE = 2.0

func to_world(cell: Vector3i) -> Vector3:
	return Vector3(cell) * TILE
""",
						"hints": [
							"Turn the cell into a float vector with [code]Vector3(cell)[/code].",
							"Then multiply: [code]return Vector3(cell) * TILE[/code]",
						],
						"checks": [
							{"call": "to_world", "args": [Vector3i(1, 0, 3)], "expect": Vector3(2, 0, 6)},
							{"call": "to_world", "args": [Vector3i(-2, 1, 0)], "expect": Vector3(-4, 2, 0)},
						],
					},
					{
						"type": "quiz",
						"q": "Why store puzzle positions as [code]Vector3i[/code] instead of [code]Vector3[/code]?",
						"choices": [
							"Whole numbers compare exactly, so \"is a crate on this tile?\" is always reliable",
							"Vector3i draws faster on screen",
							"Vector3 can't hold negative numbers",
						],
						"answer": 0,
						"why": "Floats can end up as 2.0000001. Cells are exact: (2, 0, 3) is (2, 0, 3). No surprises.",
					},
				],
			},
			{
				"id": "w15_l2",
				"title": "Push the Crate",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"image": "crate.svg",
						"text": "The Sokoban rules, as code:\n1. [code]next = player + dir[/code]\n2. Wall at next? Can't move.\n3. Crate at next? Look one tile [i]further[/i] ([code]next + dir[/code]). If that's a wall or another crate, blocked! Otherwise slide the crate there.\n4. Move the player to next.\nOn a flat floor we only need x and z, so [code]Vector2i[/code] cells do the job.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var walls = [Vector2i(0, 0), Vector2i(1, 0)]
	var player = Vector2i(1, 1)
	var dir = Vector2i(0, -1)
	print(player + dir)
	print((player + dir) in walls)
""",
						"choices": ["(1, 0)\ntrue", "(1, 2)\nfalse", "(1, 0)\nfalse"],
						"answer": 0,
						"why": "(1, 1) + (0, −1) = (1, 0), and that cell is in the walls list. Bonk!",
					},
					{
						"type": "code",
						"task": "Write [code]try_move(dir)[/code] following the 4 rules. Return [code]true[/code] if the player moved. Use [code]in[/code] to check the arrays, and move a crate with [code]erase[/code] + [code]append[/code].",
						"starter": r"""
extends Node

var player := Vector2i(1, 1)
var walls := [Vector2i(0, 1), Vector2i(4, 1)]
var crates := [Vector2i(2, 1)]

func try_move(dir: Vector2i) -> bool:
	player += dir
	return true
""",
						"solution": r"""
extends Node

var player := Vector2i(1, 1)
var walls := [Vector2i(0, 1), Vector2i(4, 1)]
var crates := [Vector2i(2, 1)]

func try_move(dir: Vector2i) -> bool:
	var next := player + dir
	if next in walls:
		return false
	if next in crates:
		var beyond := next + dir
		if beyond in walls or beyond in crates:
			return false
		crates.erase(next)
		crates.append(beyond)
	player = next
	return true
""",
						"hints": [
							"Start with [code]var next := player + dir[/code] and [code]if next in walls: return false[/code].",
							"If [code]next in crates[/code]: compute [code]var beyond := next + dir[/code]; blocked if beyond is in walls or crates.",
							"Otherwise [code]crates.erase(next)[/code], [code]crates.append(beyond)[/code]. Finally [code]player = next[/code] and [code]return true[/code].",
						],
						"checks": [
							{"custom": func(ctx): return _push_check(ctx.node)},
						],
					},
					{
						"type": "fix",
						"task": "Bug report: \"I pushed a crate INTO another crate and they merged into one!\" Fix [code]try_move[/code] so a crate can't be pushed into a crate.",
						"starter": r"""
extends Node

var player := Vector2i(0, 0)
var walls := []
var crates := [Vector2i(1, 0), Vector2i(2, 0)]

func _ready():
	print(try_move(Vector2i(1, 0)))
	print(crates.size())

func try_move(dir: Vector2i) -> bool:
	var next := player + dir
	if next in walls:
		return false
	if next in crates:
		var beyond := next + dir
		if beyond in walls:
			return false
		crates.erase(next)
		crates.append(beyond)
	player = next
	return true
""",
						"solution": r"""
extends Node

var player := Vector2i(0, 0)
var walls := []
var crates := [Vector2i(1, 0), Vector2i(2, 0)]

func _ready():
	print(try_move(Vector2i(1, 0)))
	print(crates.size())

func try_move(dir: Vector2i) -> bool:
	var next := player + dir
	if next in walls:
		return false
	if next in crates:
		var beyond := next + dir
		if beyond in walls or beyond in crates:
			return false
		crates.erase(next)
		crates.append(beyond)
	player = next
	return true
""",
						"hints": [
							"Look at the check for the tile [i]beyond[/i] the crate.",
							"[code]if beyond in walls or beyond in crates:[/code]",
						],
						"checks": [
							{"output": ["false", "2"]},
						],
					},
				],
			},
			{
				"id": "w15_l3",
				"title": "Plates & Sliding Doors",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A [b]pressure plate[/b] is an [code]Area3D[/code]: [code]body_entered[/code] when something lands on it, [code]body_exited[/code] when it leaves. To open a door smoothly, use a [b]Tween[/b] — it animates a property for you:\n[code]create_tween().tween_property($Door, \"position:y\", 4.0, 0.5)[/code]\nmeans \"slide Door's y to 4 over half a second\".",
						"example": r"""
extends Node3D

func _ready():
	var tw = create_tween()
	tw.tween_property(self, "position:x", 5.0, 0.2)
	tw.tween_callback(func(): print("Arrived at ", position.x))
""",
					},
					{
						"type": "quiz",
						"q": "In [code]tween_property($Door, \"position:y\", 4.0, 0.5)[/code], what is [code]0.5[/code]?",
						"choices": ["How many seconds the animation takes", "The final y position", "How many doors to move"],
						"answer": 0,
						"why": "Target property, final value, duration. Tweens do all the in-between frames for you!",
					},
					{
						"type": "code",
						"task": "Make a lift! In [code]_ready()[/code], tween this node's [code]\"position:y\"[/code] up to [code]3.0[/code] in [code]0.3[/code] seconds.",
						"starter": r"""
extends Node3D

func _ready():
	position.y = 0.0
	# tween position:y to 3.0 over 0.3 seconds
""",
						"solution": r"""
extends Node3D

func _ready():
	position.y = 0.0
	create_tween().tween_property(self, "position:y", 3.0, 0.3)
""",
						"hints": [
							"[code]create_tween()[/code] makes a tween. The node to animate here is [code]self[/code].",
							"[code]create_tween().tween_property(self, \"position:y\", 3.0, 0.3)[/code]",
						],
						"wait": 0.6,
						"checks": [
							{"code_has": "tween_property", "msg": "Use [code]tween_property[/code]."},
							{"custom": func(ctx): return "" if absf(ctx.node.position.y - 3.0) < 0.01 else "The lift should end at y = 3."},
						],
					},
					{
						"type": "code",
						"task": "Two crates can sit on one plate! Count bodies: [code]_on_plate_body_entered[/code] adds 1 to [code]weight[/code], [code]_on_plate_body_exited[/code] takes 1 away, and [code]is_pressed()[/code] returns true while weight > 0.",
						"starter": r"""
extends Node

var weight = 0

func _on_plate_body_entered(body):
	weight = 1

func _on_plate_body_exited(body):
	weight = 0

func is_pressed() -> bool:
	return weight == 1
""",
						"solution": r"""
extends Node

var weight = 0

func _on_plate_body_entered(body):
	weight += 1

func _on_plate_body_exited(body):
	weight -= 1

func is_pressed() -> bool:
	return weight > 0
""",
						"hints": [
							"Setting [code]weight = 0[/code] when [i]one[/i] crate leaves forgets the other crate still on the plate.",
							"Use [code]weight += 1[/code], [code]weight -= 1[/code] and [code]return weight > 0[/code].",
						],
						"checks": [
							{"custom": func(ctx): return _plate_check(ctx.node)},
						],
					},
					{
						"type": "editor",
						"task": "A crate is about to drop onto the plate. Make the plate open the door!",
						"project": {
							"scenes": {"main.tscn": _room([_crate("Crate", Vector3(-2, 3, 0))], 1, MAIN_EMPTY_SRC)},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Select [b]Plate1[/b], open [b]Node[/b] dock > [b]Signals[/b] and connect [code]body_entered[/code] to [b]Room[/b]",
								"check": func(ed): return ed.has_connection("Plate1", "body_entered"),
							},
							{
								"text": "In the new function tween the door up: [code]create_tween().tween_property($Door, \"position:y\", 4.0, 0.5)[/code]",
								"check": func(ed): return ed.script_of("").contains("tween_property($Door"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: the crate lands and the door slides up",
								"play": true,
								"check": func(ed): return ed.play_find("Door") != null and ed.play_find("Door").position.y > 3.0,
							},
						],
						"solution": func(ed): _sol_plate(ed),
						"hints": [
							"Room already has a script, so it can receive the signal.",
							"Godot creates [code]_on_plate_1_body_entered(body)[/code]. Replace its pass with the tween line.",
						],
					},
				],
			},
			{
				"id": "w15_l4",
				"title": "Groups & Winning",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "How does a puzzle know it's solved? Tag every plate with a group ([code]add_to_group(\"plates\")[/code]), then loop over [code]get_tree().get_nodes_in_group(\"plates\")[/code]: if [b]every[/b] plate has a crate on it, you win! Stuck? Puzzle games always have a [b]reset[/b] button: [code]get_tree().reload_current_scene()[/code] restarts the level from scratch.",
					},
					{
						"type": "quiz",
						"q": "When should [code]check_win()[/code] return [code]false[/code]?",
						"choices": ["As soon as it finds one plate without a crate", "Only if every plate is empty", "Never — puzzles always win"],
						"answer": 0,
						"why": "One empty plate is enough to say \"not yet\". Only when the loop finds none do we return true.",
					},
					{
						"type": "code",
						"task": "Finish [code]check_win(crate_cells)[/code]: loop over the [code]\"plates\"[/code] group, return [code]false[/code] if a plate's cell isn't in [code]crate_cells[/code], and [code]true[/code] at the end.",
						"starter": r"""
extends Node

func _ready():
	for x in [0, 2, 4]:
		var plate = Node3D.new()
		plate.position = Vector3(x, 0, 1)
		add_child(plate)
		plate.add_to_group("plates")
	print(check_win([Vector3i(0, 0, 1), Vector3i(2, 0, 1), Vector3i(4, 0, 1)]))
	print(check_win([Vector3i(0, 0, 1), Vector3i(3, 0, 1)]))

func check_win(crate_cells: Array) -> bool:
	return true
""",
						"solution": r"""
extends Node

func _ready():
	for x in [0, 2, 4]:
		var plate = Node3D.new()
		plate.position = Vector3(x, 0, 1)
		add_child(plate)
		plate.add_to_group("plates")
	print(check_win([Vector3i(0, 0, 1), Vector3i(2, 0, 1), Vector3i(4, 0, 1)]))
	print(check_win([Vector3i(0, 0, 1), Vector3i(3, 0, 1)]))

func check_win(crate_cells: Array) -> bool:
	for plate in get_tree().get_nodes_in_group("plates"):
		var cell = Vector3i(plate.position.round())
		if not cell in crate_cells:
			return false
	return true
""",
						"hints": [
							"[code]for plate in get_tree().get_nodes_in_group(\"plates\"):[/code]",
							"Snap each plate to a cell: [code]var cell = Vector3i(plate.position.round())[/code]",
							"[code]if not cell in crate_cells: return false[/code] — and after the loop, [code]return true[/code].",
						],
						"checks": [
							{"code_has": "get_nodes_in_group", "msg": "Loop over the plates group."},
							{"output": ["true", "false"]},
						],
					},
					{
						"type": "order",
						"task": "Put the win check together.",
						"lines": [
							"func check_win() -> bool:",
							"\tfor plate in get_tree().get_nodes_in_group(\"plates\"):",
							"\t\tif not plate.is_pressed():",
							"\t\t\treturn false",
							"\treturn true",
						],
						"distractors": ["\t\t\treturn true"],
					},
					{
						"type": "quiz",
						"q": "The player pushed a crate into a corner and can't win any more. What's the friendliest fix?",
						"choices": ["A reset key that calls get_tree().reload_current_scene()", "Quit the game", "Delete the crate with queue_free()"],
						"answer": 0,
						"why": "Every good puzzle game has a quick restart. One line, many saved tempers!",
					},
				],
			},
			{
				"id": "w15_l5",
				"title": "Boss: The Vault",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"text": "[color=#ffd166]BOSS LEVEL![/color] The Vault has [b]two[/b] pressure plates and a heavy door. Only when both plates are pressed at the same time will it open. Two crates are already falling. Write the counter, wire every plate, and crack the vault!",
					},
					{
						"type": "code",
						"task": "Write the vault brain. [code]plate_on()[/code] adds 1 to [code]pressed[/code] and prints [code]Plates: N/2[/code]; when [code]pressed[/code] reaches [code]PLATES[/code] it calls [code]open_door()[/code]. [code]plate_off()[/code] takes 1 away.",
						"starter": r"""
extends Node

const PLATES = 2
var pressed = 0

func _ready():
	plate_on()
	plate_off()
	plate_on()
	plate_on()

func plate_on():
	pass

func plate_off():
	pass

func open_door():
	print("VAULT OPEN!")
""",
						"solution": r"""
extends Node

const PLATES = 2
var pressed = 0

func _ready():
	plate_on()
	plate_off()
	plate_on()
	plate_on()

func plate_on():
	pressed += 1
	print("Plates: ", pressed, "/", PLATES)
	if pressed == PLATES:
		open_door()

func plate_off():
	pressed -= 1

func open_door():
	print("VAULT OPEN!")
""",
						"hints": [
							"plate_on: [code]pressed += 1[/code], then the print.",
							"[code]print(\"Plates: \", pressed, \"/\", PLATES)[/code]",
							"[code]if pressed == PLATES: open_door()[/code]. plate_off is just [code]pressed -= 1[/code].",
						],
						"checks": [
							{"output": ["Plates: 1/2", "Plates: 1/2", "Plates: 2/2", "VAULT OPEN!"]},
						],
					},
					{
						"type": "editor",
						"task": "Wire up the real vault. Room's script has [code]plate_on()[/code], [code]plate_off()[/code] and [code]open_door()[/code] ready.",
						"project": {
							"scenes": {"main.tscn": _room([_crate("Crate1", Vector3(-2, 3, 0)), _crate("Crate2", Vector3(2, 4, 0))], 2, VAULT_START_SRC)},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Connect [b]Plate1[/b]'s [code]body_entered[/code] [i]and[/i] [code]body_exited[/code] to Room",
								"check": func(ed): return ed.has_connection("Plate1", "body_entered") and ed.has_connection("Plate1", "body_exited"),
							},
							{
								"text": "Connect [b]Plate2[/b]'s [code]body_entered[/code] and [code]body_exited[/code] to Room",
								"check": func(ed): return ed.has_connection("Plate2", "body_entered") and ed.has_connection("Plate2", "body_exited"),
							},
							{
								"text": "In the entered functions call [code]plate_on()[/code], in the exited ones [code]plate_off()[/code] — only for crates: [code]if body is RigidBody3D:[/code]",
								"check": func(ed): return ed.script_of("").count("plate_on()") >= 3 and ed.script_of("").count("plate_off()") >= 3,
							},
							{
								"text": "In [code]open_door()[/code], tween [code]$Door[/code]'s [code]position:y[/code] to [code]4.0[/code]",
								"check": func(ed): return ed.script_of("").contains("tween_property($Door"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: both crates land and the vault opens!",
								"play": true,
								"check": func(ed): return ed.output.has("VAULT OPEN!") and ed.play_find("Door") != null and ed.play_find("Door").position.y > 3.0,
							},
						],
						"solution": func(ed): _sol_vault(ed),
						"hints": [
							"Each plate needs two connections. Godot names them like [code]_on_plate_1_body_entered[/code] and [code]_on_plate_1_body_exited[/code].",
							"Inside each: [code]if body is RigidBody3D:[/code] then [code]plate_on()[/code] (or [code]plate_off()[/code]).",
							"open_door(): [code]create_tween().tween_property($Door, \"position:y\", 4.0, 0.6)[/code]",
						],
					},
					{
						"type": "quiz",
						"q": "Why do the plate functions check [code]if body is RigidBody3D[/code]?",
						"choices": ["So only crates count, not the floor or other bodies", "RigidBody3D is the only body that has a name", "It makes crates heavier"],
						"answer": 0,
						"why": "Areas notice [i]every[/i] body. Filtering keeps your counter honest.",
					},
				],
			},
		],
	}


const MAIN_EMPTY_SRC := r"""extends Node3D


func _ready() -> void:
	pass
"""

const PLATE_DONE_SRC := r"""extends Node3D


func _ready() -> void:
	pass


func _on_plate_1_body_entered(body: Node3D) -> void:
	create_tween().tween_property($Door, "position:y", 4.0, 0.5)
"""

const VAULT_START_SRC := r"""extends Node3D

const PLATES = 2
var pressed = 0


func plate_on() -> void:
	pressed += 1
	print("Plates: ", pressed, "/", PLATES)
	if pressed == PLATES:
		open_door()


func plate_off() -> void:
	pressed -= 1


func open_door() -> void:
	print("VAULT OPEN!")
"""

const VAULT_DONE_SRC := r"""extends Node3D

const PLATES = 2
var pressed = 0


func plate_on() -> void:
	pressed += 1
	print("Plates: ", pressed, "/", PLATES)
	if pressed == PLATES:
		open_door()


func plate_off() -> void:
	pressed -= 1


func open_door() -> void:
	print("VAULT OPEN!")
	create_tween().tween_property($Door, "position:y", 4.0, 0.6)


func _on_plate_1_body_entered(body: Node3D) -> void:
	if body is RigidBody3D:
		plate_on()


func _on_plate_1_body_exited(body: Node3D) -> void:
	if body is RigidBody3D:
		plate_off()


func _on_plate_2_body_entered(body: Node3D) -> void:
	if body is RigidBody3D:
		plate_on()


func _on_plate_2_body_exited(body: Node3D) -> void:
	if body is RigidBody3D:
		plate_off()
"""


## A walled room: floor, camera, sun, sky, a door, `plates` pressure plates (Plate1 at x=-2, Plate2 at x=2) and extras.
static func _room(extra: Array, plates: int, src: String) -> Dictionary:
	var kids := [
		{"type": "Camera3D", "name": "Camera3D", "props": {"position": Vector3(0, 6, 8), "rotation_degrees": Vector3(-35, 0, 0), "current": true}},
		{"type": "DirectionalLight3D", "name": "Sun", "props": {"rotation_degrees": Vector3(-50, 30, 0), "shadow_enabled": true}},
		{"type": "WorldEnvironment", "name": "WorldEnvironment"},
		{"type": "CSGBox3D", "name": "Floor", "props": {"size": Vector3(10, 1, 8), "use_collision": true, "color": Color("#90a4ae")}},
		{"type": "CSGBox3D", "name": "Door", "props": {"size": Vector3(3, 2.5, 0.5), "position": Vector3(0, 1.75, -3), "use_collision": true, "color": Color("#8d6e63")}},
	]
	var xs := [-2.0, 2.0]
	for i in plates:
		kids.append({"type": "Area3D", "name": "Plate%d" % (i + 1), "props": {"position": Vector3(xs[i], 0.75, 0)}, "children": [
			{"type": "CSGBox3D", "name": "Look", "props": {"size": Vector3(1.6, 0.1, 1.6), "position": Vector3(0, -0.2, 0), "color": Color("#ffd54f")}},
			{"type": "CollisionShape3D", "name": "CollisionShape3D", "props": {"shape": "box", "shape_size": Vector3(1.4, 0.2, 1.4)}},
		]})
	kids.append_array(extra)
	return {"type": "Node3D", "name": "Room", "script": src, "children": kids}


static func _crate(nm: String, pos: Vector3) -> Dictionary:
	return {"type": "RigidBody3D", "name": nm, "props": {"position": pos}, "children": [
		{"type": "MeshInstance3D", "name": "MeshInstance3D", "props": {"mesh": "box", "mesh_size": Vector3(1, 1, 1), "color": Color("#ffb74d")}},
		{"type": "CollisionShape3D", "name": "CollisionShape3D", "props": {"shape": "box", "shape_size": Vector3(1, 1, 1)}},
	]}


static func _push_check(n) -> String:
	var cases := [
		# [player, walls, crates, dir, expect_moved, expect_player, expect_crates, message]
		[Vector2i(1, 1), [Vector2i(0, 1)], [], Vector2i(-1, 0), false, Vector2i(1, 1), [], "Walking into a wall should fail (return false, player stays)."],
		[Vector2i(1, 1), [], [], Vector2i(0, 1), true, Vector2i(1, 2), [], "Walking onto an empty tile should work."],
		[Vector2i(1, 1), [], [Vector2i(2, 1)], Vector2i(1, 0), true, Vector2i(2, 1), [Vector2i(3, 1)], "Pushing a crate should slide it one tile further."],
		[Vector2i(1, 1), [Vector2i(3, 1)], [Vector2i(2, 1)], Vector2i(1, 0), false, Vector2i(1, 1), [Vector2i(2, 1)], "A crate against a wall can't be pushed."],
		[Vector2i(1, 1), [], [Vector2i(2, 1), Vector2i(3, 1)], Vector2i(1, 0), false, Vector2i(1, 1), [Vector2i(2, 1), Vector2i(3, 1)], "A crate can't be pushed into another crate."],
	]
	for c in cases:
		n.player = c[0]
		n.walls = c[1].duplicate()
		n.crates = c[2].duplicate()
		var moved = n.try_move(c[3])
		if moved != c[4] or n.player != c[5]:
			return c[7]
		var got: Array = n.crates.duplicate()
		var want: Array = c[6].duplicate()
		got.sort()
		want.sort()
		if got != want:
			return c[7]
	return ""


static func _plate_check(n) -> String:
	n.weight = 0
	if n.is_pressed():
		return "An empty plate shouldn't be pressed."
	n._on_plate_body_entered(null)
	n._on_plate_body_entered(null)
	if not n.is_pressed():
		return "With two crates on it, the plate should be pressed."
	n._on_plate_body_exited(null)
	if not n.is_pressed():
		return "One crate left, but one is still on the plate — it should stay pressed!"
	n._on_plate_body_exited(null)
	if n.is_pressed():
		return "Both crates are gone, so the plate should pop back up."
	return ""


static func _sol_plate(ed) -> void:
	ed.connect_signal("Plate1", "body_entered", "", "_on_plate_1_body_entered")
	ed.set_script_source("", PLATE_DONE_SRC)
	ed.play()


static func _sol_vault(ed) -> void:
	for p in ["Plate1", "Plate2"]:
		var snake: String = "plate_" + p.right(1)
		ed.connect_signal(p, "body_entered", "", "_on_%s_body_entered" % snake)
		ed.connect_signal(p, "body_exited", "", "_on_%s_body_exited" % snake)
	ed.set_script_source("", VAULT_DONE_SRC)
	ed.play()
