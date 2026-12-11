extends RefCounted
## World 16 — Full 3D Puzzle Game: levels as data, goal tile + level UI, polish, next level, boss "Crate Quest".


static func world() -> Dictionary:
	return {
		"id": "w16",
		"title": "Full 3D Puzzle Game",
		"blurb": "Levels, goals, polish and a finale: ship Crate Quest, your complete 3D puzzle game!",
		"color": Color("#ffca28"),
		"lessons": [
			{
				"id": "w16_l1",
				"title": "Levels Made of Text",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Pro puzzle designers draw levels as [b]text[/b]! Each string is a row, each character a tile: [code]#[/code] wall, [code].[/code] floor, [code]P[/code] player, [code]C[/code] crate, [code]G[/code] goal. Your code reads the map and builds the 3D world. New level? Just type a new map!",
						"example": r"""
extends Node

const LEVEL = [
	"#####",
	"#PCG#",
	"#####",
]

func _ready():
	for z in LEVEL.size():
		print("Row ", z, ": ", LEVEL[z])
	print("Tile at x 2, z 1: ", LEVEL[1][2])
""",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var rows = ["#####", "#P.G#", "#####"]
	print(rows[1][1])
	print(rows.size(), "x", rows[0].length())
""",
						"choices": ["P\n3x5", "#\n5x3", "P\n5x3"],
						"answer": 0,
						"why": "[code]rows[1][/code] is the middle row, and character 1 in it is P. 3 rows, each 5 tiles long.",
					},
					{
						"type": "code",
						"task": "Write [code]count_tiles(rows, tile)[/code] that returns how many times [code]tile[/code] appears in the whole map. Loop over every row and every character.",
						"starter": r"""
extends Node

func _ready():
	var map = ["#####", "#PCG#", "#C.G#", "#####"]
	print("Crates: ", count_tiles(map, "C"))
	print("Goals: ", count_tiles(map, "G"))

func count_tiles(rows, tile):
	return 0
""",
						"solution": r"""
extends Node

func _ready():
	var map = ["#####", "#PCG#", "#C.G#", "#####"]
	print("Crates: ", count_tiles(map, "C"))
	print("Goals: ", count_tiles(map, "G"))

func count_tiles(rows, tile):
	var n = 0
	for row in rows:
		for ch in row:
			if ch == tile:
				n += 1
	return n
""",
						"hints": [
							"A [code]for[/code] loop over a string gives you each character.",
							"Nested loops: [code]for row in rows:[/code] then [code]for ch in row:[/code]",
							"Inside: [code]if ch == tile: n += 1[/code]. Return n at the end.",
						],
						"checks": [
							{"output": ["Crates: 2", "Goals: 2"]},
							{"call": "count_tiles", "args": [["#####", "#####"], "#"], "expect": 10},
						],
					},
					{
						"type": "editor",
						"task": "Build a maze from text! Main's script already has the map — make it place a wall block on every [code]#[/code].",
						"project": {
							"scenes": {"main.tscn": _stage([], MAZE_START_SRC)},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "In [code]_ready()[/code], loop over every row ([code]z[/code]) and character ([code]x[/code]) of [code]LEVEL[/code]",
								"check": func(ed): return ed.script_of("").count("for ") >= 2,
							},
							{
								"text": "For each [code]\"#\"[/code], create a [code]CSGBox3D.new()[/code], set its [code]position = Vector3(x, 0.5, z)[/code] and [code]add_child()[/code] it",
								"check": func(ed): return ed.script_of("").contains("CSGBox3D.new()") and ed.script_of("").contains("add_child("),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: 17 walls should rise from the floor",
								"play": true,
								"check": func(ed): return _count_play(ed, "CSGBox3D") >= 18,
							},
						],
						"solution": func(ed): _sol_maze(ed),
						"hints": [
							"[code]for z in LEVEL.size():[/code] then inside [code]for x in LEVEL[z].length():[/code]",
							"[code]if LEVEL[z][x] == \"#\":[/code]",
							"[code]var wall = CSGBox3D.new()[/code], [code]wall.position = Vector3(x, 0.5, z)[/code], [code]add_child(wall)[/code]",
						],
					},
				],
			},
			{
				"id": "w16_l2",
				"title": "Goal Tile & Level UI",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A finished puzzle game needs a [b]goal[/b] and a [b]HUD[/b]. The goal is an [code]Area3D[/code] tile that reacts to [code]body_entered[/code]. The HUD is the same as in 2D: a [code]CanvasLayer[/code] with Labels — it works over 3D too, and sits flat on the screen like a sticker on the camera lens.",
					},
					{
						"type": "code",
						"task": "Write [code]level_text(index, total)[/code] for the HUD: index 0 of 5 → [code]Level 1/5[/code]. And when [code]index[/code] is past the last level, return [code]All levels done![/code]",
						"starter": r"""
extends Node

func level_text(index, total):
	return "Level %d/%d" % [index, total]
""",
						"solution": r"""
extends Node

func level_text(index, total):
	if index >= total:
		return "All levels done!"
	return "Level %d/%d" % [index + 1, total]
""",
						"hints": [
							"Players count from 1, code counts from 0: show [code]index + 1[/code].",
							"Check [code]if index >= total:[/code] first and return the done message.",
						],
						"checks": [
							{"call": "level_text", "args": [0, 5], "expect": "Level 1/5"},
							{"call": "level_text", "args": [4, 5], "expect": "Level 5/5"},
							{"call": "level_text", "args": [5, 5], "expect": "All levels done!"},
						],
					},
					{
						"type": "editor",
						"task": "Bit drops onto the goal tile. Celebrate on the HUD!",
						"project": {
							"scenes": {"main.tscn": _stage([
								{"type": "CharacterBody3D", "name": "Player", "props": {"position": Vector3(2, 3, 2)}, "script": FALL_SRC, "children": [
									{"type": "MeshInstance3D", "name": "MeshInstance3D", "props": {"mesh": "capsule", "mesh_size": Vector3(0.6, 1, 0.6), "color": Color("#26c6da")}},
									{"type": "CollisionShape3D", "name": "CollisionShape3D", "props": {"shape": "capsule", "shape_radius": 0.3, "shape_height": 1.0}},
								]},
								{"type": "Area3D", "name": "Goal", "props": {"position": Vector3(2, 0.3, 2)}, "children": [
									{"type": "CSGBox3D", "name": "Look", "props": {"size": Vector3(0.9, 0.04, 0.9), "position": Vector3(0, -0.28, 0), "color": Color("#66bb6a")}},
									{"type": "CollisionShape3D", "name": "CollisionShape3D", "props": {"shape": "box", "shape_size": Vector3(0.8, 0.3, 0.8)}},
								]},
							], MAIN_EMPTY_SRC)},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]CanvasLayer[/b] named [b]HUD[/b] with a [b]Label[/b] named [b]LevelLabel[/b] (Text: [code]Level 1[/code])",
								"check": func(ed): return ed.find("HUD") is CanvasLayer and ed.find("HUD/LevelLabel") is Label,
							},
							{
								"text": "Connect [b]Goal[/b]'s [code]body_entered[/code] to Main",
								"check": func(ed): return ed.has_connection("Goal", "body_entered"),
							},
							{
								"text": "In it: [code]if body is CharacterBody3D:[/code] set [code]$HUD/LevelLabel.text = \"LEVEL COMPLETE!\"[/code]",
								"check": func(ed): return ed.script_of("").contains("$HUD/LevelLabel.text"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]",
								"play": true,
								"check": func(ed): return ed.play_find("HUD/LevelLabel") != null and ed.play_find("HUD/LevelLabel").text == "LEVEL COMPLETE!",
							},
						],
						"solution": func(ed): _sol_goal(ed),
						"hints": [
							"Select Main, + CanvasLayer (rename HUD), then select HUD and + Label (rename LevelLabel).",
							"Goal > Node dock > Signals > body_entered > Main. Godot writes [code]_on_goal_body_entered(body)[/code].",
							"Checking [code]body is CharacterBody3D[/code] makes sure the floor doesn't count as a winner!",
						],
					},
					{
						"type": "quiz",
						"q": "Why check [code]body is CharacterBody3D[/code] in the goal function?",
						"choices": [
							"So only the player triggers the win, not the floor or crates",
							"Because Area3D only works with characters",
							"To make the player jump",
						],
						"answer": 0,
						"why": "Areas report every body that touches them. Filtering stops a crate from winning the level for you!",
					},
				],
			},
			{
				"id": "w16_l3",
				"title": "Polish & Juice",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "[b]Juice[/b] is what makes a game feel amazing: a glowing goal ([code]OmniLight3D[/code] — a light bulb that shines in all directions), floating text ([code]Label3D[/code]), soft shadows, a nice sky and a happy sound. Tiny touches, huge difference!",
					},
					{
						"type": "quiz",
						"q": "Which light would you put [i]inside[/i] a glowing goal tile?",
						"choices": ["OmniLight3D", "DirectionalLight3D", "Camera3D"],
						"answer": 0,
						"why": "Omni lights glow in every direction from one spot, like a lamp. Directional lights are the sun.",
					},
					{
						"type": "editor",
						"task": "Polish the level until it shines.",
						"project": {
							"scenes": {"main.tscn": _stage([
								{"type": "CSGBox3D", "name": "Goal", "props": {"size": Vector3(0.9, 0.04, 0.9), "position": Vector3(2, 0.02, 2), "color": Color("#66bb6a")}},
							], MAIN_EMPTY_SRC)},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add an [b]OmniLight3D[/b] just above the goal at [code](2, 1, 2)[/code], green [b]Color[/b], [b]Energy[/b] 2 or more",
								"check": func(ed): return _omni_ok(ed),
							},
							{
								"text": "Add a [b]Label3D[/b] that says [code]GOAL[/code], floating above it (y > 1)",
								"check": func(ed): return ed.find_type("Label3D") != null and ed.find_type("Label3D").text.strip_edges().to_upper() == "GOAL" and ed.find_type("Label3D").position.y > 1.0,
							},
							{
								"text": "Select the [b]Sun[/b] and tick [b]Shadow > Enabled[/b]",
								"check": func(ed): return ed.find("Sun") != null and ed.find("Sun").shadow_enabled,
							},
							{
								"text": "Add an [b]AudioStreamPlayer[/b] named [b]WinSound[/b] with [code]win.wav[/code]",
								"check": func(ed): return ed.find("WinSound") is AudioStreamPlayer and ed.find("WinSound").stream != null and ed.find("WinSound").stream.resource_path.get_file() == "win.wav",
							},
							{
								"text": "Press [b]Run Project ▶[/b] and enjoy the glow",
								"play": true,
								"check": func(ed): return ed.times_played > 0,
							},
						],
						"solution": func(ed): _sol_polish(ed),
						"hints": [
							"OmniLight3D: Light > Color and Light > Energy are in its Inspector.",
							"Label3D has a Text property, just like Label. Put it at (2, 1.6, 2).",
							"Drag win.wav from the FileSystem dock onto the AudioStreamPlayer's Stream.",
						],
					},
					{
						"type": "quiz",
						"q": "What is the difference between [code]Label[/code] and [code]Label3D[/code]?",
						"choices": [
							"Label3D floats inside the 3D world; Label sits flat on the screen (HUD)",
							"Label3D is just a bigger Label",
							"There is no difference",
						],
						"answer": 0,
						"why": "Use Label (in a CanvasLayer) for the HUD, Label3D for signs that live in the world.",
					},
				],
			},
			{
				"id": "w16_l4",
				"title": "Next Level, Please!",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Put each level in its own scene: [code]level_1.tscn[/code], [code]level_2.tscn[/code]... Main keeps a list of them and swaps them out: [code]queue_free()[/code] the old level, [code]instantiate()[/code] the next, [code]add_child()[/code] it. The HUD and sounds live in Main, so they stay put between levels.",
					},
					{
						"type": "code",
						"task": "Write [code]next_level(index, count)[/code]: return the next level index, or [code]-1[/code] when the player just finished the last level.",
						"starter": r"""
extends Node

func next_level(index, count):
	return index + 1
""",
						"solution": r"""
extends Node

func next_level(index, count):
	if index + 1 >= count:
		return -1
	return index + 1
""",
						"hints": [
							"With 3 levels, the indexes are 0, 1, 2. After 2 there's nothing left.",
							"[code]if index + 1 >= count: return -1[/code]",
						],
						"checks": [
							{"call": "next_level", "args": [0, 3], "expect": 1},
							{"call": "next_level", "args": [1, 3], "expect": 2},
							{"call": "next_level", "args": [2, 3], "expect": -1, "msg": "After the last level, return -1."},
						],
					},
					{
						"type": "editor",
						"task": "Two level scenes are ready in the FileSystem. Make Main load level 1, and switch to level 2 when the (pretend) level-complete Timer fires.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node3D",
									"name": "Main",
									"script": SWITCH_START_SRC,
									"children": [
										{"type": "Camera3D", "name": "Camera3D", "props": {"position": Vector3(2, 6, 7), "rotation_degrees": Vector3(-45, 0, 0), "current": true}},
										{"type": "DirectionalLight3D", "name": "Sun", "props": {"rotation_degrees": Vector3(-50, 30, 0), "shadow_enabled": true}},
										{"type": "WorldEnvironment", "name": "WorldEnvironment"},
										{"type": "Timer", "name": "Timer", "props": {"wait_time": 0.8, "one_shot": true, "autostart": true}},
										{"type": "CanvasLayer", "name": "HUD", "children": [
											{"type": "Label", "name": "LevelLabel", "props": {"text": "Level ?", "position": Vector2(24, 16)}},
										]},
									],
								},
								"level_1.tscn": _level_scene("Level1", Color("#7cb342"), 3),
								"level_2.tscn": _level_scene("Level2", Color("#ab47bc"), 5),
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Finish [code]load_level(i)[/code]: free [code]current[/code] if there is one, then [code]levels[i].instantiate()[/code], [code]add_child()[/code], and set [code]$HUD/LevelLabel.text[/code]",
								"check": func(ed): return ed.script_of("").contains(".instantiate()") and ed.script_of("").contains("queue_free()"),
							},
							{
								"text": "Connect the Timer's [code]timeout[/code] to Main and call [code]load_level(index + 1)[/code] in it",
								"check": func(ed): return ed.has_connection("Timer", "timeout") and ed.script_of("").contains("load_level(index + 1)"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: level 1 appears, then level 2 replaces it",
								"play": true,
								"check": func(ed): return ed.output.has("Loaded level 2") and ed.play_find("HUD/LevelLabel") != null and ed.play_find("HUD/LevelLabel").text == "Level 2",
							},
						],
						"solution": func(ed): _sol_switch(ed),
						"hints": [
							"[code]if current: current.queue_free()[/code]",
							"[code]current = levels[i].instantiate()[/code], [code]add_child(current)[/code], [code]index = i[/code], [code]$HUD/LevelLabel.text = \"Level %d\" % (i + 1)[/code] and the print.",
							"Timer > Node dock > Signals > timeout > Main. In [code]_on_timer_timeout()[/code]: [code]load_level(index + 1)[/code].",
						],
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var levels = ["forest", "cave", "castle"]
	var i = 0
	while i != -1:
		print(levels[i])
		i = i + 1 if i + 1 < levels.size() else -1
	print("THE END")
""",
						"choices": ["forest\ncave\ncastle\nTHE END", "forest\ncave\nTHE END", "forest\nTHE END"],
						"answer": 0,
						"why": "Each pass prints a level and moves on. After the last level, i becomes -1 and the loop ends. Game complete!",
					},
				],
			},
			{
				"id": "w16_l5",
				"title": "Boss: Crate Quest",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "crate.svg",
						"text": "[color=#ffd166]FINAL BOSS![/color] This is it: [b]Crate Quest[/b], a complete 3D Sokoban puzzle game. First you'll write the game's brain (load a level, push crates, detect a win). Then you'll build the real 3D game around it: player, camera, lights, HUD, sounds and controls. Let's finish this!",
					},
					{
						"type": "code",
						"task": "The brain. [code]try_move[/code] is done. Write:\n• [code]load_level(rows)[/code]: [code]clear()[/code] walls, goals and crates, then fill them from the map ([code]#[/code] wall, [code]C[/code] crate, [code]G[/code] goal, [code]P[/code] player) using [code]Vector2i(x, z)[/code]\n• [code]is_solved()[/code]: true when every goal has a crate on it",
						"starter": r"""
extends Node

var walls := []
var goals := []
var crates := []
var player := Vector2i.ZERO

func _ready():
	load_level(["#####", "#PCG#", "#####"])
	print("Crates: ", crates.size(), " Goals: ", goals.size())
	print(is_solved())
	try_move(Vector2i.RIGHT)
	print(is_solved())

func load_level(rows: Array) -> void:
	pass

func is_solved() -> bool:
	return false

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
						"solution": r"""
extends Node

var walls := []
var goals := []
var crates := []
var player := Vector2i.ZERO

func _ready():
	load_level(["#####", "#PCG#", "#####"])
	print("Crates: ", crates.size(), " Goals: ", goals.size())
	print(is_solved())
	try_move(Vector2i.RIGHT)
	print(is_solved())

func load_level(rows: Array) -> void:
	walls.clear()
	goals.clear()
	crates.clear()
	for z in rows.size():
		for x in rows[z].length():
			var cell := Vector2i(x, z)
			match rows[z][x]:
				"#":
					walls.append(cell)
				"C":
					crates.append(cell)
				"G":
					goals.append(cell)
				"P":
					player = cell

func is_solved() -> bool:
	for g in goals:
		if not g in crates:
			return false
	return true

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
							"Nested loops: [code]for z in rows.size():[/code] and [code]for x in rows[z].length():[/code]",
							"Use [code]match rows[z][x]:[/code] with branches [code]\"#\":[/code], [code]\"C\":[/code], [code]\"G\":[/code], [code]\"P\":[/code].",
							"is_solved: [code]for g in goals: if not g in crates: return false[/code], then [code]return true[/code].",
						],
						"checks": [
							{"output": ["Crates: 1 Goals: 1", "false", "true"]},
							{"custom": func(ctx): return _quest_check(ctx.node)},
						],
					},
					{
						"type": "editor",
						"task": "Build Crate Quest! Main's script already builds the walls, crates and goals from the map. Add everything around it.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node3D",
									"name": "Main",
									"script": QUEST_START_SRC,
									"children": [
										{"type": "CSGBox3D", "name": "Floor", "props": {"size": Vector3(7, 0.2, 6), "position": Vector3(3, -0.1, 2.5), "color": Color("#cfd8dc")}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Add a [b]MeshInstance3D[/b] named [b]Player[/b] with a [b]New CapsuleMesh[/b] and a bright colour",
								"check": func(ed): return ed.find("Player") is MeshInstance3D and ed.find("Player").mesh is CapsuleMesh,
							},
							{
								"text": "Add a [b]Camera3D[/b] looking down at the board: Position [code](3, 7, 8)[/code], Rotation x [code]-50[/code], Current on",
								"check": func(ed): return _board_cam_ok(ed),
							},
							{
								"text": "Add a [b]DirectionalLight3D[/b] with shadows and a [b]WorldEnvironment[/b]",
								"check": func(ed): return ed.find_type("DirectionalLight3D") != null and ed.find_type("DirectionalLight3D").shadow_enabled and ed.find_type("WorldEnvironment") != null,
							},
							{
								"text": "Add a [b]CanvasLayer[/b] named [b]HUD[/b] with two Labels: [b]Moves[/b] and [b]Status[/b] (Status at y 50, text [code]Push the crates onto the green tiles![/code])",
								"check": func(ed): return ed.find("HUD") is CanvasLayer and ed.find("HUD/Moves") is Label and ed.find("HUD/Status") is Label,
							},
							{
								"text": "Add AudioStreamPlayers [b]PushSound[/b] ([code]pop.wav[/code]) and [b]WinSound[/b] ([code]win.wav[/code])",
								"check": func(ed): return _stream_is(ed, "PushSound", "pop.wav") and _stream_is(ed, "WinSound", "win.wav"),
							},
							{
								"text": "Input Map: [code]move_left[/code], [code]move_right[/code], [code]move_forward[/code], [code]move_back[/code] (arrows or WASD)",
								"check": func(ed): return _has_actions(ed, ["move_left", "move_right", "move_forward", "move_back"]),
							},
							{
								"text": "Finish [code]is_solved()[/code] in Main's script: return false if any goal has no crate ([code]crates.has(g)[/code]), else true",
								"check": func(ed): return ed.script_of("").count("crates.has(") >= 3,
							},
							{
								"text": "Press [b]Run Project ▶[/b]: the board builds itself and the HUD shows [code]Moves: 0[/code]",
								"play": true,
								"check": func(ed): return _count_play(ed, "CSGBox3D") >= 26 and ed.play_find("HUD/Moves") != null and ed.play_find("HUD/Moves").text == "Moves: 0",
							},
							{
								"text": "Solve the puzzle! Push both crates onto the green goals.",
								"manual": true,
								"check": func(ed): return ed.play_find("HUD/Status") != null and ed.play_find("HUD/Status").text.begins_with("SOLVED"),
							},
						],
						"solution": func(ed): _sol_quest(ed),
						"hints": [
							"The script uses [code]$Player[/code], [code]$HUD/Moves[/code], [code]$HUD/Status[/code], [code]$PushSound[/code] and [code]$WinSound[/code] — the names must match exactly.",
							"Camera: Position (3, 7, 8), Rotation (-50, 0, 0), Current on. Light: rotate (-55, 30, 0), Shadow > Enabled.",
							"is_solved(): [code]for g in goals:[/code] → [code]if not crates.has(g): return false[/code], then [code]return true[/code]. Then press ▶ and use the arrows!",
						],
					},
					{
						"type": "quiz",
						"q": "You want a third level for Crate Quest. What's the least work?",
						"choices": ["Type a new text map — the code builds the rest", "Copy the whole project", "Place every wall by hand in the 3D viewport"],
						"answer": 0,
						"why": "That's the power of data-driven design. You're officially a game developer, from first node to finished 3D puzzle game. Bit is SO proud of you!",
					},
				],
			},
		],
	}


const MAIN_EMPTY_SRC := r"""extends Node3D


func _ready() -> void:
	pass
"""

const FALL_SRC := r"""extends CharacterBody3D


func _physics_process(delta: float) -> void:
	velocity.y -= 9.8 * delta
	move_and_slide()
"""

const MAZE_START_SRC := r"""extends Node3D

const LEVEL = [
	"#####",
	"#...#",
	"#.#.#",
	"#...#",
	"#####",
]


func _ready() -> void:
	pass
"""

const MAZE_DONE_SRC := r"""extends Node3D

const LEVEL = [
	"#####",
	"#...#",
	"#.#.#",
	"#...#",
	"#####",
]


func _ready() -> void:
	for z in LEVEL.size():
		for x in LEVEL[z].length():
			if LEVEL[z][x] == "#":
				var wall = CSGBox3D.new()
				wall.position = Vector3(x, 0.5, z)
				add_child(wall)
"""

const GOAL_DONE_SRC := r"""extends Node3D


func _ready() -> void:
	pass


func _on_goal_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		$HUD/LevelLabel.text = "LEVEL COMPLETE!"
		print("Level complete!")
"""

const SWITCH_START_SRC := r"""extends Node3D

var levels = [preload("res://level_1.tscn"), preload("res://level_2.tscn")]
var index = 0
var current: Node3D


func _ready() -> void:
	load_level(0)


func load_level(i: int) -> void:
	pass
"""

const SWITCH_DONE_SRC := r"""extends Node3D

var levels = [preload("res://level_1.tscn"), preload("res://level_2.tscn")]
var index = 0
var current: Node3D


func _ready() -> void:
	load_level(0)


func load_level(i: int) -> void:
	if current:
		current.queue_free()
	index = i
	current = levels[i].instantiate()
	add_child(current)
	$HUD/LevelLabel.text = "Level %d" % (i + 1)
	print("Loaded level ", i + 1)


func _on_timer_timeout() -> void:
	load_level(index + 1)
"""

const QUEST_HEAD := r"""extends Node3D

const LEVEL = [
	"#######",
	"#P....#",
	"#.C.G.#",
	"#.....#",
	"#.C.G.#",
	"#######",
]

var walls: Array[Vector2i] = []
var goals: Array[Vector2i] = []
var crates := {}
var player_cell := Vector2i.ZERO
var moves := 0
var won := false


func _ready() -> void:
	for z in LEVEL.size():
		var row: String = LEVEL[z]
		for x in row.length():
			var cell := Vector2i(x, z)
			match row[x]:
				"#":
					walls.append(cell)
					_block(cell, Vector3(1, 1, 1), 0.5, Color("#5c6bc0"))
				"C":
					crates[cell] = _block(cell, Vector3(0.8, 0.8, 0.8), 0.4, Color("#ffb74d"))
				"G":
					goals.append(cell)
					_block(cell, Vector3(0.9, 0.04, 0.9), 0.02, Color("#66bb6a"))
				"P":
					player_cell = cell
	$Player.position = _world(player_cell, 0.5)
	_update_hud()


func _process(_delta: float) -> void:
	if won:
		return
	if Input.is_action_just_pressed("move_left"):
		try_move(Vector2i.LEFT)
	elif Input.is_action_just_pressed("move_right"):
		try_move(Vector2i.RIGHT)
	elif Input.is_action_just_pressed("move_forward"):
		try_move(Vector2i.UP)
	elif Input.is_action_just_pressed("move_back"):
		try_move(Vector2i.DOWN)


func try_move(dir: Vector2i) -> bool:
	var next := player_cell + dir
	if next in walls:
		return false
	if crates.has(next):
		var beyond := next + dir
		if beyond in walls or crates.has(beyond):
			return false
		var crate: Node3D = crates[next]
		crates.erase(next)
		crates[beyond] = crate
		create_tween().tween_property(crate, "position", _world(beyond, 0.4), 0.12)
		$PushSound.play()
	player_cell = next
	create_tween().tween_property($Player, "position", _world(next, 0.5), 0.12)
	moves += 1
	_update_hud()
	if is_solved():
		won = true
		$HUD/Status.text = "SOLVED in %d moves!" % moves
		$WinSound.play()
	return true

"""

const QUEST_SOLVED_STUB := r"""
func is_solved() -> bool:
	# Return false if any goal has no crate on it, otherwise true.
	return false

"""

const QUEST_SOLVED_DONE := r"""
func is_solved() -> bool:
	for g in goals:
		if not crates.has(g):
			return false
	return true

"""

const QUEST_TAIL := r"""
func _update_hud() -> void:
	$HUD/Moves.text = "Moves: %d" % moves


func _world(cell: Vector2i, y: float) -> Vector3:
	return Vector3(cell.x, y, cell.y)


func _block(cell: Vector2i, size: Vector3, y: float, color: Color) -> CSGBox3D:
	var b := CSGBox3D.new()
	b.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	b.material = mat
	b.position = _world(cell, y)
	add_child(b)
	return b
"""

const QUEST_START_SRC := QUEST_HEAD + QUEST_SOLVED_STUB + QUEST_TAIL
const QUEST_DONE_SRC := QUEST_HEAD + QUEST_SOLVED_DONE + QUEST_TAIL


## Node3D "Main" with camera, sun, sky and a 5x5 floor, plus extras.
static func _stage(extra: Array, src: String) -> Dictionary:
	var kids := [
		{"type": "Camera3D", "name": "Camera3D", "props": {"position": Vector3(2, 7, 8), "rotation_degrees": Vector3(-45, 0, 0), "current": true}},
		{"type": "DirectionalLight3D", "name": "Sun", "props": {"rotation_degrees": Vector3(-55, 30, 0)}},
		{"type": "WorldEnvironment", "name": "WorldEnvironment"},
		{"type": "CSGBox3D", "name": "Floor", "props": {"size": Vector3(5, 0.2, 5), "position": Vector3(2, -0.1, 2), "use_collision": true, "color": Color("#cfd8dc")}},
	]
	kids.append_array(extra)
	return {"type": "Node3D", "name": "Main", "script": src, "children": kids}


static func _level_scene(nm: String, col: Color, blocks: int) -> Dictionary:
	var kids := [{"type": "CSGBox3D", "name": "Ground", "props": {"size": Vector3(5, 0.2, 5), "position": Vector3(2, -0.1, 2), "color": col}}]
	for i in blocks:
		kids.append({"type": "CSGBox3D", "name": "Block%d" % (i + 1), "props": {"size": Vector3(0.8, 0.8, 0.8), "position": Vector3(i, 0.4, (i * 2) % 5), "color": Color("#ffb74d")}})
	return {"type": "Node3D", "name": nm, "children": kids}


static func _count_play(ed, type: String) -> int:
	var r = ed.play_root()
	if r == null:
		return 0
	var n := 0
	for c in r.get_children():
		if c.get_class() == type:
			n += 1
	return n


static func _has_actions(ed, names: Array) -> bool:
	var have = ed.input_actions()
	for n in names:
		if not n in have:
			return false
	return true


static func _stream_is(ed, path: String, file: String) -> bool:
	var n = ed.find(path)
	return n is AudioStreamPlayer and n.stream != null and n.stream.resource_path.get_file() == file


static func _omni_ok(ed) -> bool:
	var l = ed.find_type("OmniLight3D")
	if l == null:
		return false
	var c: Color = l.light_color
	return l.light_energy >= 2.0 and c.g > c.r and c.g > c.b and l.position.distance_to(Vector3(2, 1, 2)) < 1.0


static func _board_cam_ok(ed) -> bool:
	var c = ed.find_type("Camera3D")
	return c != null and c.current and c.position.y > 4.0 and c.rotation_degrees.x < -30.0


static func _quest_check(n) -> String:
	n.load_level(["######", "#P.CG#", "#..C.#", "#...G#", "######"])
	if n.walls.size() != 18:
		return "load_level should find 18 walls in the test map (found %d). Did you clear() the old ones first?" % n.walls.size()
	if n.crates.size() != 2 or n.goals.size() != 2:
		return "The test map has 2 crates and 2 goals."
	if n.player != Vector2i(1, 1):
		return "The player should start at Vector2i(1, 1) — x is the column, z is the row."
	if n.is_solved():
		return "is_solved() should be false while a goal is empty."
	for d in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN]:
		n.try_move(d)
	if n.is_solved():
		return "Only one crate is on a goal — is_solved() must check [i]every[/i] goal."
	for d in [Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]:
		n.try_move(d)
	if not n.is_solved():
		return "Both crates are on goals now — is_solved() should return true."
	return ""


static func _sol_maze(ed) -> void:
	ed.set_script_source("", MAZE_DONE_SRC)
	ed.play()


static func _sol_goal(ed) -> void:
	ed.add_node("", "CanvasLayer", "HUD")
	ed.add_node("HUD", "Label", "LevelLabel")
	ed.set_prop("HUD/LevelLabel", "text", "Level 1")
	ed.set_prop("HUD/LevelLabel", "position", Vector2(24, 16))
	ed.connect_signal("Goal", "body_entered", "", "_on_goal_body_entered")
	ed.set_script_source("", GOAL_DONE_SRC)
	ed.play()


static func _sol_polish(ed) -> void:
	ed.add_node("", "OmniLight3D")
	ed.set_prop("OmniLight3D", "position", Vector3(2, 1, 2))
	ed.set_prop("OmniLight3D", "light_color", Color("#69f0ae"))
	ed.set_prop("OmniLight3D", "light_energy", 3.0)
	ed.add_node("", "Label3D")
	ed.set_prop("Label3D", "text", "GOAL")
	ed.set_prop("Label3D", "position", Vector3(2, 1.6, 2))
	ed.set_prop("Sun", "shadow_enabled", true)
	ed.add_node("", "AudioStreamPlayer", "WinSound")
	ed.set_prop("WinSound", "stream", "res://win.wav")
	ed.play()


static func _sol_switch(ed) -> void:
	ed.connect_signal("Timer", "timeout", "", "_on_timer_timeout")
	ed.set_script_source("", SWITCH_DONE_SRC)
	ed.play()


static func _sol_quest(ed) -> void:
	ed.add_node("", "MeshInstance3D", "Player")
	ed.set_prop("Player", "mesh", "capsule")
	ed.set_prop("Player", "mesh_size", Vector3(0.6, 1, 0.6))
	ed.set_prop("Player", "color", Color("#26c6da"))
	ed.set_prop("Player", "position", Vector3(1, 0.5, 1))
	ed.add_node("", "Camera3D")
	ed.set_prop("Camera3D", "position", Vector3(3, 7, 8))
	ed.set_prop("Camera3D", "rotation_degrees", Vector3(-50, 0, 0))
	ed.set_prop("Camera3D", "current", true)
	ed.add_node("", "DirectionalLight3D")
	ed.set_prop("DirectionalLight3D", "rotation_degrees", Vector3(-55, 30, 0))
	ed.set_prop("DirectionalLight3D", "shadow_enabled", true)
	ed.add_node("", "WorldEnvironment")
	ed.add_node("", "CanvasLayer", "HUD")
	ed.add_node("HUD", "Label", "Moves")
	ed.set_prop("HUD/Moves", "position", Vector2(24, 16))
	ed.add_node("HUD", "Label", "Status")
	ed.set_prop("HUD/Status", "position", Vector2(24, 50))
	ed.set_prop("HUD/Status", "text", "Push the crates onto the green tiles!")
	ed.add_node("", "AudioStreamPlayer", "PushSound")
	ed.set_prop("PushSound", "stream", "res://pop.wav")
	ed.add_node("", "AudioStreamPlayer", "WinSound")
	ed.set_prop("WinSound", "stream", "res://win.wav")
	ed.add_input_action("move_left", ["Left"])
	ed.add_input_action("move_right", ["Right"])
	ed.add_input_action("move_forward", ["Up"])
	ed.add_input_action("move_back", ["Down"])
	ed.set_script_source("", QUEST_DONE_SRC)
	ed.play()
