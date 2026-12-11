extends RefCounted
## World 11 — Scenes & Instancing: blueprints, saving, instancing in the editor and from code, spawners, $ and groups.


static func world() -> Dictionary:
	return {
		"id": "w11",
		"title": "Scenes & Instancing",
		"blurb": "Build it once, stamp it out a hundred times: scenes are blueprints.",
		"color": Color("#a1887f"),
		"lessons": [
			{
				"id": "w11_l1",
				"title": "Scenes Are Blueprints",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Your level needs 50 coins. Build 50 coins by hand? No way! Build [b]one[/b] coin as its own scene and save it as [code]coin.tscn[/code]. That file is a [b]blueprint[/b]. Every copy you place is an [b]instance[/b] — and when you edit the blueprint, [i]every[/i] instance updates. Magic!",
					},
					{
						"type": "quiz",
						"q": "You have 50 coin instances and decide coins should be bigger. What do you do?",
						"choices": [
							"Open coin.tscn, change it once, save — all 50 update",
							"Resize all 50 coins one by one",
							"Delete the game and start again",
						],
						"answer": 0,
						"why": "That's the superpower of scenes. Change the blueprint, change them all.",
					},
					{
						"type": "editor",
						"task": "Build a reusable coin blueprint in its own scene.",
						"project": {
							"scenes": {"main.tscn": {"type": "Node2D", "name": "Main"}},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Make a new scene ([b]Scene > New Scene[/b]) and choose [b]Other Node[/b] > [b]Area2D[/b] as the root. Rename it [b]Coin[/b]",
								"check": func(ed): return _coin_scene_open(ed) or "coin.tscn" in ed.scene_names(),
							},
							{
								"text": "Add a [b]Sprite2D[/b] with [code]coin.svg[/code] under Coin",
								"check": func(ed): return _scene_has(ed, "coin.tscn", "Sprite2D") or (_coin_scene_open(ed) and ed.find_type("Sprite2D") != null and ed.texture_name(ed.find_type("Sprite2D")) == "coin.svg"),
							},
							{
								"text": "Add a [b]CollisionShape2D[/b] with a [b]New CircleShape2D[/b]",
								"check": func(ed): return _scene_has(ed, "coin.tscn", "CollisionShape2D") or (_coin_scene_open(ed) and ed.find_type("CollisionShape2D") != null and ed.find_type("CollisionShape2D").shape is CircleShape2D),
							},
							{
								"text": "Save it as [code]coin.tscn[/code] (Scene > Save Scene, Ctrl+S)",
								"check": func(ed): return _scene_root_type(ed, "coin.tscn") == "Area2D" and _scene_has(ed, "coin.tscn", "Sprite2D") and _scene_has(ed, "coin.tscn", "CollisionShape2D"),
							},
						],
						"solution": func(ed): _build_coin_scene(ed),
						"hints": [
							"Scene > New Scene opens an empty tab. Click [b]Other Node[/b] and search for Area2D.",
							"Add the Sprite2D and CollisionShape2D as children of the Coin root, just like before.",
							"Press Ctrl+S and name the file [code]coin.tscn[/code]. It appears in the FileSystem dock!",
						],
					},
					{
						"type": "quiz",
						"q": "Where can you see your saved [code]coin.tscn[/code] file?",
						"choices": ["In the FileSystem dock", "In the Output panel", "In the Input Map"],
						"answer": 0,
						"why": "Saved scenes are files, so they live in the FileSystem dock next to your pictures and sounds.",
					},
				],
			},
			{
				"id": "w11_l2",
				"title": "Instancing in the Editor",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "To place copies of a scene: select the parent in the Scene dock and click the [b]chain-link icon[/b] ([b]Instantiate Child Scene[/b]), then pick [code]coin.tscn[/code]. Or drag [code]coin.tscn[/code] from the FileSystem dock into the viewport. An instance shows up as one node with a little [b]scene icon[/b] — its insides live in the blueprint.",
					},
					{
						"type": "editor",
						"task": "Decorate the level with coins!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
									],
								},
								"coin.tscn": COIN_SCENE,
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Select Main, click the chain-link icon ([b]Instantiate Child Scene[/b]) and choose [code]coin.tscn[/code]",
								"check": func(ed): return ed.count_type("Area2D") >= 1,
							},
							{
								"text": "Add [b]three[/b] coin instances in total",
								"check": func(ed): return ed.count_type("Area2D") >= 3,
							},
							{
								"text": "Spread them out so no two coins overlap (drag them in the viewport or set Position)",
								"check": func(ed): return _spread(ed, "Area2D", 3, 40.0),
							},
							{
								"text": "Press [b]Run Project ▶[/b] and admire your shiny level",
								"play": true,
								"check": func(ed): return ed.times_played > 0,
							},
						],
						"solution": func(ed): _sol_instances(ed),
						"hints": [
							"The chain-link icon is at the top of the Scene dock, next to the + button.",
							"Each new instance appears at (0, 0) — the top-left corner. Drag it somewhere else before adding the next.",
							"Try Positions (300, 300), (576, 250) and (850, 300).",
						],
					},
					{
						"type": "quiz",
						"q": "Which icon in the Scene dock adds an instance of a saved scene?",
						"choices": ["The chain link (Instantiate Child Scene)", "The + (Add Child Node)", "The trash can"],
						"answer": 0,
						"why": "+ adds a brand-new node. The chain link adds a copy of a whole scene.",
					},
					{
						"type": "quiz",
						"q": "You placed 3 instances of coin.tscn, then opened coin.tscn and made its Sprite2D twice as big. What happens to the 3 coins?",
						"choices": [
							"All 3 get bigger",
							"Nothing — instances never change",
							"Only the first one changes",
						],
						"answer": 0,
						"why": "Instances follow their blueprint. Edit once, update everywhere!",
					},
				],
			},
			{
				"id": "w11_l3",
				"title": "Spawning From Code",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Code can create nodes too! For a single node: [code]var s = Sprite2D.new()[/code], set it up, then [code]add_child(s)[/code] to put it in the game. For a whole saved scene: [code]const COIN = preload(\"res://coin.tscn\")[/code] loads the blueprint, and [code]COIN.instantiate()[/code] builds a fresh copy.",
						"example": r"""
extends Node2D

func _ready():
	var star = Sprite2D.new()
	star.texture = load("res://star.svg")
	star.position = Vector2(100, 100)
	add_child(star)
	print("Children: ", get_child_count())
""",
					},
					{
						"type": "order",
						"task": "Spawn one coin from a saved scene. Set its position before adding it to the game.",
						"lines": ["const COIN = preload(\"res://coin.tscn\")", "func _ready():", "\tvar coin = COIN.instantiate()", "\tcoin.position = Vector2(200, 100)", "\tadd_child(coin)"],
						"distractors": ["\tvar coin = COIN.new()"],
					},
					{
						"type": "code",
						"task": "Make a row of [b]5 stars[/b] with a loop. Each one: [code]Sprite2D.new()[/code], texture [code]load(\"res://star.svg\")[/code], position x = [code]i * 64[/code], then [code]add_child[/code].",
						"starter": r"""
extends Node2D

func _ready():
	var star = Sprite2D.new()
	star.texture = load("res://star.svg")
	add_child(star)
	print("Stars: ", get_child_count())
""",
						"solution": r"""
extends Node2D

func _ready():
	for i in range(5):
		var star = Sprite2D.new()
		star.texture = load("res://star.svg")
		star.position = Vector2(i * 64, 0)
		add_child(star)
	print("Stars: ", get_child_count())
""",
						"hints": [
							"Wrap the creation lines in [code]for i in range(5):[/code] (indent them!). Keep the print outside.",
							"Set [code]star.position = Vector2(i * 64, 0)[/code] before add_child.",
						],
						"checks": [
							{"code_has": "\\bfor\\b", "msg": "Use a loop to spawn them."},
							{"output": ["Stars: 5"]},
							{"custom": func(ctx): return _row_check(ctx.node)},
						],
					},
					{
						"type": "editor",
						"task": "Let Main's script fill the sky with coins when the game starts.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "position": Vector2(576, 324)}},
									],
								},
								"coin.tscn": COIN_SCENE,
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Attach a script to [b]Main[/b]",
								"check": func(ed): return ed.script_of("") != "",
							},
							{
								"text": "Under [code]extends[/code], load the blueprint: [code]const COIN = preload(\"res://coin.tscn\")[/code]",
								"check": func(ed): return ed.script_of("").contains("preload(\"res://coin.tscn\")"),
							},
							{
								"text": "In [code]_ready()[/code], loop 8 times: [code]instantiate()[/code] a coin, set its position, [code]add_child()[/code] it",
								"check": func(ed): return ed.script_of("").contains(".instantiate()") and ed.script_of("").contains("add_child("),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: 8 coins should appear",
								"play": true,
								"check": func(ed): return _count_play(ed, "Area2D") >= 8,
							},
						],
						"solution": func(ed): ed.attach_script("", SPAWN8_SRC),
						"hints": [
							"Notice: the Scene dock doesn't show the coins — they only exist once the game runs.",
							"[code]for i in range(8):[/code] then [code]var coin = COIN.instantiate()[/code]",
							"[code]coin.position = Vector2(100 + i * 120, 200)[/code] and [code]add_child(coin)[/code]",
						],
					},
				],
			},
			{
				"id": "w11_l4",
				"title": "$Paths & Groups",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "A script often needs other nodes. [code]get_node(\"HUD/Label\")[/code] finds a node by its path below this one — and [code]$HUD/Label[/code] is the handy shortcut. [b]Groups[/b] are tags: [code]add_to_group(\"slimes\")[/code], then [code]get_tree().get_nodes_in_group(\"slimes\")[/code] finds every slime at once.",
					},
					{
						"type": "quiz",
						"q": "Main has a child [code]Player[/code], which has a child [code]Sprite2D[/code]. From Main's script, which reaches the sprite?",
						"choices": ["$Player/Sprite2D", "$Sprite2D", "$Main/Player/Sprite2D"],
						"answer": 0,
						"why": "Paths start from the node with the script and go down through children, separated by [code]/[/code].",
					},
					{
						"type": "editor",
						"task": "Use [code]$[/code] paths so Main can boss its children around.",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"script": MAIN_READY_SRC,
									"children": [
										{"type": "Sprite2D", "name": "Player", "props": {"texture": "res://bit.svg", "position": Vector2(300, 400)}},
										{"type": "CanvasLayer", "name": "HUD", "children": [
											{"type": "Label", "name": "Message", "props": {"text": "...", "position": Vector2(40, 30)}},
										]},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "In Main's [code]_ready()[/code], set the label text: [code]$HUD/Message.text = \"Ready, Player One!\"[/code]",
								"check": func(ed): return ed.script_of("").contains("$HUD/Message.text"),
							},
							{
								"text": "Make the player golden: [code]$Player.modulate = Color.GOLD[/code]",
								"check": func(ed): return ed.script_of("").contains("$Player.modulate"),
							},
							{
								"text": "Press [b]Run Project ▶[/b] and check the HUD",
								"play": true,
								"check": func(ed): return ed.play_find("HUD/Message") != null and ed.play_find("HUD/Message").text == "Ready, Player One!" and ed.play_find("Player").modulate.is_equal_approx(Color.GOLD),
							},
						],
						"solution": func(ed): _sol_paths(ed),
						"hints": [
							"Click the script icon next to Main in the Scene dock to open its script.",
							"Replace [code]pass[/code] in _ready with the two lines, each indented once.",
						],
					},
					{
						"type": "code",
						"task": "Three slimes are spawned. Tag each one with [code]add_to_group(\"slimes\")[/code] so the count at the end prints [code]Slimes: 3[/code].",
						"starter": r"""
extends Node

func _ready():
	for i in range(3):
		var slime = Node.new()
		slime.name = "Slime%d" % i
		add_child(slime)
	print("Slimes: ", get_tree().get_nodes_in_group("slimes").size())
""",
						"solution": r"""
extends Node

func _ready():
	for i in range(3):
		var slime = Node.new()
		slime.name = "Slime%d" % i
		add_child(slime)
		slime.add_to_group("slimes")
	print("Slimes: ", get_tree().get_nodes_in_group("slimes").size())
""",
						"hints": [
							"Call it on each new slime, inside the loop.",
							"[code]slime.add_to_group(\"slimes\")[/code] right after add_child.",
						],
						"checks": [
							{"code_has": "add_to_group", "msg": "Use [code]add_to_group(\"slimes\")[/code]."},
							{"output": ["Slimes: 3"]},
						],
					},
				],
			},
			{
				"id": "w11_l5",
				"title": "Boss: Slime Factory",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "slime.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Every action game has a spawner. You'll build the full pipeline: a [b]slime blueprint[/b] that tags itself and slides down, and a [b]Timer-driven factory[/b] in Main that pumps out slimes and counts them with a group.",
					},
					{
						"type": "predict",
						"code": r"""
extends Node

func _ready():
	var box = Node.new()
	add_child(box)
	for i in range(4):
		var n = Node.new()
		box.add_child(n)
		if i % 2 == 0:
			n.add_to_group("predict_evens")
	print(box.get_child_count(), " ", get_tree().get_nodes_in_group("predict_evens").size())
""",
						"choices": ["4 2", "4 4", "2 2"],
						"answer": 0,
						"why": "4 children were added, but only i = 0 and i = 2 joined the group.",
					},
					{
						"type": "editor",
						"task": "Build the Slime Factory!",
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
								"text": "New scene: [b]Area2D[/b] root named [b]Slime[/b] with a Sprite2D ([code]slime.svg[/code]) and a CollisionShape2D",
								"check": func(ed): return _slime_built(ed),
							},
							{
								"text": "Attach a script to Slime: in [code]_ready()[/code] call [code]add_to_group(\"slimes\")[/code], in [code]_process[/code] slide down with [code]position.y += 100 * delta[/code]",
								"check": func(ed): return _slime_script_ok(ed),
							},
							{
								"text": "Save it as [code]slime.tscn[/code], then open [code]main.tscn[/code] again (FileSystem dock, double-click)",
								"check": func(ed): return _scene_root_type(ed, "slime.tscn") == "Area2D" and ed.current_scene() == "main.tscn",
							},
							{
								"text": "In Main add a [b]Timer[/b] with Wait Time [code]0.5[/code] and [b]Autostart[/b] on",
								"check": func(ed): return ed.find_type("Timer") != null and absf(ed.find_type("Timer").wait_time - 0.5) < 0.01 and ed.find_type("Timer").autostart,
							},
							{
								"text": "Attach a script to Main and connect the Timer's [code]timeout[/code] to it",
								"check": func(ed): return ed.has_connection("Timer", "timeout"),
							},
							{
								"text": "On timeout: instantiate [code]preload(\"res://slime.tscn\")[/code] at a random x ([code]randf_range(100, 1050)[/code]), [code]add_child[/code] it, then [code]print(\"Slimes: \", get_tree().get_nodes_in_group(\"slimes\").size())[/code]",
								"check": func(ed): return ed.script_of("").contains("instantiate()") and ed.script_of("").contains("get_nodes_in_group"),
							},
							{
								"text": "Press [b]Run Project ▶[/b]: slimes rain down and the count climbs",
								"play": true,
								"check": func(ed): return ed.output.has("Slimes: 3"),
							},
						],
						"solution": func(ed): _sol_factory(ed),
						"hints": [
							"Build the slime like the coin in lesson 1: Scene > New Scene > Other Node > Area2D.",
							"Save with Ctrl+S as slime.tscn, then double-click main.tscn in the FileSystem dock to go back.",
							"Main's script: [code]const SLIME = preload(\"res://slime.tscn\")[/code]. In [code]_on_timer_timeout()[/code]: [code]var s = SLIME.instantiate()[/code], [code]s.position = Vector2(randf_range(100, 1050), 80)[/code], [code]add_child(s)[/code], then the print.",
						],
					},
					{
						"type": "quiz",
						"q": "Your slime script calls [code]add_to_group(\"slimes\")[/code] in [code]_ready()[/code]. Why there?",
						"choices": [
							"Every new instance tags itself the moment it enters the game",
							"_ready runs every frame",
							"Groups only work in _ready",
						],
						"answer": 0,
						"why": "Each copy runs its own _ready, so every slime — however many you spawn — joins the group automatically.",
					},
				],
			},
		],
	}


const COIN_SCENE := {
	"type": "Area2D",
	"name": "Coin",
	"children": [
		{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://coin.svg"}},
		{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "circle", "shape_radius": 16.0}},
	],
}

const SPAWN8_SRC := r"""extends Node2D

const COIN = preload("res://coin.tscn")


func _ready() -> void:
	for i in range(8):
		var coin = COIN.instantiate()
		coin.position = Vector2(100 + i * 120, 200)
		add_child(coin)
"""

const MAIN_READY_SRC := r"""extends Node2D


func _ready() -> void:
	pass
"""

const PATHS_SRC := r"""extends Node2D


func _ready() -> void:
	$HUD/Message.text = "Ready, Player One!"
	$Player.modulate = Color.GOLD
"""

const SLIME_SRC := r"""extends Area2D


func _ready() -> void:
	add_to_group("slimes")


func _process(delta: float) -> void:
	position.y += 100 * delta
"""

const FACTORY_SRC := r"""extends Node2D

const SLIME = preload("res://slime.tscn")


func _on_timer_timeout() -> void:
	var s = SLIME.instantiate()
	s.position = Vector2(randf_range(100, 1050), 80)
	add_child(s)
	print("Slimes: ", get_tree().get_nodes_in_group("slimes").size())
"""


static func _coin_scene_open(ed) -> bool:
	return ed.root() is Area2D and String(ed.root().name) == "Coin"


## Root class of a saved scene ("" if missing).
static func _scene_root_type(ed, file: String) -> String:
	if not file in ed.scene_names() or not Sandbox.scenes.has(file):
		return ""
	var st: SceneState = Sandbox.scenes[file].get_state()
	return String(st.get_node_type(0)) if st.get_node_count() > 0 else ""


static func _scene_has(ed, file: String, type: String) -> bool:
	if not file in ed.scene_names() or not Sandbox.scenes.has(file):
		return false
	var st: SceneState = Sandbox.scenes[file].get_state()
	for i in st.get_node_count():
		if String(st.get_node_type(i)) == type:
			return true
	return false


static func _direct_children(ed, type: String) -> Array:
	var out := []
	var r = ed.root()
	if r == null:
		return out
	for c in r.get_children():
		if c.get_class() == type:
			out.append(c)
	return out


static func _spread(ed, type: String, need: int, gap: float) -> bool:
	var nodes := _direct_children(ed, type)
	if nodes.size() < need:
		return false
	for i in nodes.size():
		for j in range(i + 1, nodes.size()):
			if nodes[i].position.distance_to(nodes[j].position) < gap:
				return false
	return true


static func _count_play(ed, type: String) -> int:
	var r = ed.play_root()
	if r == null:
		return 0
	var n := 0
	for c in r.get_children():
		if c.get_class() == type:
			n += 1
	return n


static func _row_check(node) -> String:
	if node.get_child_count() != 5:
		return "Spawn exactly 5 stars."
	for i in 5:
		var c = node.get_child(i)
		if not (c is Sprite2D) or c.texture == null:
			return "Each star should be a Sprite2D with the star.svg texture."
		if absf(c.position.x - i * 64.0) > 0.5:
			return "Star %d should sit at x = %d." % [i, i * 64]
	return ""


static func _slime_built(ed) -> bool:
	if _scene_root_type(ed, "slime.tscn") == "Area2D":
		return _scene_has(ed, "slime.tscn", "Sprite2D") and _scene_has(ed, "slime.tscn", "CollisionShape2D")
	var r = ed.root()
	return r is Area2D and String(r.name) == "Slime" and ed.find_type("Sprite2D") != null and ed.texture_name(ed.find_type("Sprite2D")) == "slime.svg" and ed.find_type("CollisionShape2D") != null


static func _slime_script_ok(ed) -> bool:
	var src := ""
	if ed.root() is Area2D:
		src = ed.script_of("")
	elif Sandbox.scenes.has("slime.tscn"):
		var inst: Node = Sandbox.scenes["slime.tscn"].instantiate()
		var s = inst.get_script()
		if s != null:
			src = s.source_code
		inst.free()
	return src.contains("add_to_group(\"slimes\")") and src.contains("position.y")


static func _build_coin_scene(ed) -> void:
	ed.new_scene("Area2D", "Coin")
	ed.add_node("", "Sprite2D")
	ed.set_prop("Sprite2D", "texture", "res://coin.svg")
	ed.add_node("", "CollisionShape2D")
	ed.set_prop("CollisionShape2D", "shape", "circle")
	ed.set_prop("CollisionShape2D", "shape_radius", 16.0)
	ed.save_scene("coin.tscn")


static func _sol_instances(ed) -> void:
	var spots := [Vector2(300, 300), Vector2(576, 250), Vector2(850, 300)]
	for p in spots:
		var n = ed.instantiate_scene("coin.tscn", "")
		ed.set_prop(String(n.name), "position", p)
	ed.play()


static func _sol_paths(ed) -> void:
	ed.set_script_source("", PATHS_SRC)
	ed.play()


static func _sol_factory(ed) -> void:
	ed.new_scene("Area2D", "Slime")
	ed.add_node("", "Sprite2D")
	ed.set_prop("Sprite2D", "texture", "res://slime.svg")
	ed.add_node("", "CollisionShape2D")
	ed.set_prop("CollisionShape2D", "shape", "rect")
	ed.set_prop("CollisionShape2D", "shape_size", Vector2(48, 40))
	ed.attach_script("", SLIME_SRC)
	ed.save_scene("slime.tscn")
	ed.open_scene("main.tscn")
	ed.add_node("", "Timer")
	ed.set_prop("Timer", "wait_time", 0.5)
	ed.set_prop("Timer", "autostart", true)
	ed.attach_script("")
	ed.connect_signal("Timer", "timeout", "", "_on_timer_timeout")
	ed.set_script_source("", FACTORY_SRC)
	ed.play()
