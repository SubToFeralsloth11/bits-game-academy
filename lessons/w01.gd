extends RefCounted
## World 1 — Welcome to Godot: engines, nodes, scenes, the editor, Sprite2D, Play.


static func world() -> Dictionary:
	return {
		"id": "w01",
		"title": "Welcome to Godot",
		"blurb": "Meet the engine, poke the editor, and put your first robot on screen.",
		"color": Color("#4fc3f7"),
		"lessons": [
			{
				"id": "w01_l1",
				"title": "Hello, Game Engine!",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"image": "bit.svg",
						"text": "Beep boop! I'm [b]Bit[/b], your robot guide. Together we're going to learn [color=#ffd166]Godot[/color] — a free [b]game engine[/b] used to make real games. By the end of this course you'll build your own platformer. Ready? Let's go!",
					},
					{
						"type": "read",
						"text": "A [b]game engine[/b] is a giant toolbox. It already knows how to draw pictures, play sounds, read the keyboard and do physics. You just tell it [i]what[/i] your game is. No need to invent gravity yourself — Godot did the homework.",
					},
					{
						"type": "quiz",
						"q": "What does a game engine like Godot do for you?",
						"choices": [
							"Handles drawing, sound, input and physics so you can focus on your game",
							"Invents the whole game idea for you",
							"Only lets you play games other people made",
						],
						"answer": 0,
						"why": "Exactly! The engine is the toolbox. [i]You[/i] are the designer.",
					},
					{
						"type": "read",
						"text": "Godot games are built from [b]nodes[/b]. A node is one small building block with one job: [code]Sprite2D[/code] shows a picture, [code]Label[/code] shows text, [code]Timer[/code] counts time. Snap nodes together into a tree and you get a [b]scene[/b] — like a player, a coin, or a whole level.",
					},
					{
						"type": "quiz",
						"q": "In Godot, what is a [b]scene[/b]?",
						"choices": [
							"A tree of nodes saved together, like a player or a level",
							"A single picture file",
							"The music that plays in the menu",
						],
						"answer": 0,
						"why": "Yes! Nodes are the LEGO bricks, scenes are the things you build with them.",
					},
				],
			},
			{
				"id": "w01_l2",
				"title": "Nodes & the Scene Tree",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "Every scene has one [b]root node[/b] at the top. Other nodes hang below it as [b]children[/b]. For 2D games the usual root is a [code]Node2D[/code] — a node with a position on screen. You'll see this tree in the [b]Scene dock[/b] in the top-left of the editor.",
					},
					{
						"type": "quiz",
						"q": "Which node would you use to show a picture of your hero?",
						"choices": ["Sprite2D", "Timer", "Label", "AudioStreamPlayer"],
						"answer": 0,
						"why": "[code]Sprite2D[/code] draws a picture (a [i]texture[/i]). The others count time, show text and play sounds.",
					},
					{
						"type": "quiz",
						"q": "A Player scene has a [code]Player[/code] node with [code]Sprite2D[/code] and [code]Camera2D[/code] below it. Which one is the root?",
						"choices": ["Player", "Sprite2D", "Camera2D"],
						"answer": 0,
						"why": "The node at the very top of the tree is the root. Everything else is its child.",
					},
					{
						"type": "editor",
						"task": "This is a brand-new project. Let's make our very first scene!",
						"project": {},
						"goals": [
							{
								"text": "In the Scene dock, click [b]2D Scene[/b] to create a Node2D root",
								"check": func(ed): return ed.root() is Node2D,
							},
							{
								"text": "Rename the root to [b]Main[/b] (double-click it in the Scene dock, or press F2)",
								"check": func(ed): return _named(ed.root(), "Main"),
							},
						],
						"solution": func(ed): ed.new_scene("Node2D", "Main"),
						"hints": [
							"Look at the Scene dock on the left. It offers three buttons for the root node.",
							"Click [b]2D Scene[/b]. Then double-click the new [code]Node2D[/code] and type [code]Main[/code], then press Enter.",
						],
					},
					{
						"type": "order",
						"task": "Put these from the top of the Scene tree to the bottom: the root first, then its child, then the child's child.",
						"lines": ["Level (root)", "Player (child of Level)", "Sprite2D (child of Player)"],
					},
				],
			},
			{
				"id": "w01_l3",
				"title": "Tour of the Editor",
				"xp": 30,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"text": "The Godot editor has 5 spots to know:\n• [b]Scene dock[/b] (top-left): your node tree\n• [b]FileSystem[/b] (bottom-left): your files and pictures\n• [b]Viewport[/b] (middle): your game world\n• [b]Inspector[/b] (right): settings of the selected node\n• [b]Output panel[/b] (bottom): messages from your game",
					},
					{
						"type": "quiz",
						"q": "You want to change where a node sits on screen by typing numbers. Where do you go?",
						"choices": ["The Inspector", "The FileSystem dock", "The Output panel"],
						"answer": 0,
						"why": "The Inspector shows every setting (property) of the node you selected.",
					},
					{
						"type": "quiz",
						"q": "Where would you find the picture file [code]coin.svg[/code]?",
						"choices": ["The FileSystem dock", "The Inspector", "The Scene dock"],
						"answer": 0,
						"why": "FileSystem lists all files in your project. Pictures, sounds, scenes, scripts — all there.",
					},
					{
						"type": "editor",
						"task": "Bit is hiding on the left. Use the Inspector to slide him into the middle of the screen!",
						"project": {
							"scenes": {
								"main.tscn": {
									"type": "Node2D",
									"name": "Main",
									"children": [
										{"type": "Sprite2D", "name": "Hero", "props": {"texture": "res://bit.svg", "position": Vector2(120, 324)}},
									],
								},
							},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Click [b]Hero[/b] in the Scene dock to select it",
								"check": func(ed): return _named(ed.selected(), "Hero"),
							},
							{
								"text": "In the Inspector, open [b]Transform[/b] and set [b]Position x[/b] to [code]576[/code]",
								"check": func(ed): return ed.find("Hero") != null and absf(ed.find("Hero").position.x - 576.0) < 1.0,
							},
							{
								"text": "Make Hero huge: set [b]Scale[/b] to [code](3, 3)[/code]",
								"check": func(ed): return ed.find("Hero") != null and ed.find("Hero").scale.is_equal_approx(Vector2(3, 3)),
							},
						],
						"solution": func(ed): _sol_tour(ed),
						"hints": [
							"Click the word [b]Hero[/b] in the Scene dock. The Inspector on the right now shows Hero's properties.",
							"In the Inspector, click [b]Transform[/b] to expand it. Type 576 into the x box of Position.",
							"Scale is right below Position: type 3 into both x and y.",
						],
					},
				],
			},
			{
				"id": "w01_l4",
				"title": "Your First Sprite",
				"xp": 40,
				"boss": false,
				"steps": [
					{
						"type": "read",
						"image": "coin.svg",
						"text": "A [code]Sprite2D[/code] is empty until you give it a [b]Texture[/b] (a picture). The trick: drag a file like [code]coin.svg[/code] from the [b]FileSystem[/b] dock and drop it on the [b]Texture[/b] slot in the Inspector. Ta-da, shiny!",
					},
					{
						"type": "quiz",
						"q": "You added a Sprite2D but nothing shows up. Why?",
						"choices": [
							"It has no Texture yet",
							"Sprite2D can only show text",
							"You must restart Godot first",
						],
						"answer": 0,
						"why": "No texture = nothing to draw. Drop a picture onto [b]Texture[/b] in the Inspector.",
					},
					{
						"type": "editor",
						"task": "Put a shiny coin in the middle of the game window.",
						"project": {
							"scenes": {"main.tscn": {"type": "Node2D", "name": "Main"}},
							"open": "main.tscn",
						},
						"goals": [
							{
								"text": "Select [b]Main[/b], click the [b]+[/b] button in the Scene dock and add a [b]Sprite2D[/b]",
								"check": func(ed): return ed.find_type("Sprite2D") != null,
							},
							{
								"text": "Drag [code]coin.svg[/code] from the FileSystem dock onto the Sprite2D's [b]Texture[/b] in the Inspector",
								"check": func(ed): return _tex(ed, "Sprite2D", "coin.svg"),
							},
							{
								"text": "Move it near the middle of the blue game-window frame (around 576, 324) — drag it in the viewport or type the Position",
								"check": func(ed): return ed.find_type("Sprite2D") != null and ed.find_type("Sprite2D").position.distance_to(Vector2(576, 324)) < 60.0,
							},
						],
						"solution": func(ed): _sol_sprite(ed),
						"hints": [
							"With Main selected, press the [b]+[/b] at the top of the Scene dock. Type [code]Sprite2D[/code] in the search box and click Create.",
							"Find [code]coin.svg[/code] in the FileSystem dock (bottom-left) and drag it onto the empty [b]Texture[/b] box in the Inspector.",
							"In the Inspector open Transform and set Position to x 576, y 324.",
						],
					},
					{
						"type": "order",
						"task": "Put the steps for showing a picture in your game in the right order.",
						"lines": [
							"Create a scene with a Node2D root",
							"Click + and add a Sprite2D",
							"Drop a picture onto its Texture in the Inspector",
							"Press Run Project ▶ (F5)",
						],
					},
				],
			},
			{
				"id": "w01_l5",
				"title": "Boss: Build a Title Screen",
				"xp": 80,
				"boss": true,
				"steps": [
					{
						"type": "read",
						"image": "sky.svg",
						"text": "[color=#ffd166]BOSS LEVEL![/color] Every great game starts with a title screen. You'll build one from nothing: a sky, a giant Bit and a title. Pro tip from Bit: nodes [b]lower[/b] in the Scene dock are drawn [b]on top[/b]. So the sky goes first!",
					},
					{
						"type": "quiz",
						"q": "In the Scene dock, [code]Sky[/code] is above [code]Hero[/code]. Which one is drawn in front?",
						"choices": ["Hero", "Sky", "Neither, they blink"],
						"answer": 0,
						"why": "Godot draws from top to bottom of the tree, so later nodes paint over earlier ones. Hero wins!",
					},
					{
						"type": "editor",
						"task": "Build the title screen for [b]Bit's Adventure[/b] from an empty project, save it, and run it!",
						"project": {},
						"goals": [
							{
								"text": "Create a [b]2D Scene[/b] and rename the root to [b]Main[/b]",
								"check": func(ed): return ed.root() is Node2D and _named(ed.root(), "Main"),
							},
							{
								"text": "Add a Sprite2D named [b]Sky[/b] with the texture [code]sky.svg[/code]",
								"check": func(ed): return ed.find("Sky") is Sprite2D and ed.texture_name(ed.find("Sky")) == "sky.svg",
							},
							{
								"text": "Set Sky's Position to [code](576, 324)[/code] so it fills the game window",
								"check": func(ed): return ed.find("Sky") != null and ed.find("Sky").position.distance_to(Vector2(576, 324)) < 2.0,
							},
							{
								"text": "Add a Sprite2D named [b]Hero[/b] [i]below[/i] Sky with texture [code]bit.svg[/code] and Scale [code](2, 2)[/code]",
								"check": func(ed): return _hero_ok(ed),
							},
							{
								"text": "Add a [b]Label[/b] and type a title in its [b]Text[/b] property in the Inspector",
								"check": func(ed): return ed.find_type("Label") != null and ed.find_type("Label").text.strip_edges() != "",
							},
							{
								"text": "Save the scene as [code]main.tscn[/code] (Scene > Save Scene, or Ctrl+S)",
								"check": func(ed): return "main.tscn" in ed.scene_names(),
							},
							{
								"text": "Press [b]Run Project ▶[/b] (F5) and admire your work!",
								"play": true,
								"check": func(ed): return ed.times_played > 0,
							},
						],
						"solution": func(ed): _sol_title(ed),
						"hints": [
							"Start with [b]2D Scene[/b] in the Scene dock, then rename it Main. Add each Sprite2D with the [b]+[/b] button while Main is selected.",
							"Rename nodes with a double-click. Drag [code]sky.svg[/code] and [code]bit.svg[/code] from FileSystem onto each Texture. Set Position and Scale under Transform in the Inspector.",
							"Add a Label, type [code]Bit's Adventure[/code] into Text, press Ctrl+S and save as main.tscn, then hit the ▶ button in the top-right.",
						],
					},
					{
						"type": "quiz",
						"q": "You just pressed ▶ and a window opened showing your scene. What did Godot do?",
						"choices": [
							"It ran your project — that window is your actual game",
							"It exported the game to a phone",
							"It deleted the editor",
						],
						"answer": 0,
						"why": "Run Project (F5) launches your game for real. You're officially a game developer!",
					},
				],
			},
		],
	}


static func _named(n, nm: String) -> bool:
	return n != null and String(n.name) == nm


static func _tex(ed, type: String, file: String) -> bool:
	var n = ed.find_type(type)
	return n != null and ed.texture_name(n) == file


static func _hero_ok(ed) -> bool:
	var sky = ed.find("Sky")
	var hero = ed.find("Hero")
	if not (hero is Sprite2D) or sky == null:
		return false
	return ed.texture_name(hero) == "bit.svg" and hero.scale.is_equal_approx(Vector2(2, 2)) and hero.get_index() > sky.get_index()


static func _sol_tour(ed) -> void:
	ed.select("Hero")
	ed.set_prop("Hero", "position", Vector2(576, 324))
	ed.set_prop("Hero", "scale", Vector2(3, 3))


static func _sol_sprite(ed) -> void:
	ed.add_node("", "Sprite2D")
	ed.set_prop("Sprite2D", "texture", "res://coin.svg")
	ed.set_prop("Sprite2D", "position", Vector2(576, 324))


static func _sol_title(ed) -> void:
	ed.new_scene("Node2D", "Main")
	ed.add_node("", "Sprite2D", "Sky")
	ed.set_prop("Sky", "texture", "res://sky.svg")
	ed.set_prop("Sky", "position", Vector2(576, 324))
	ed.add_node("", "Sprite2D", "Hero")
	ed.set_prop("Hero", "texture", "res://bit.svg")
	ed.set_prop("Hero", "position", Vector2(576, 380))
	ed.set_prop("Hero", "scale", Vector2(2, 2))
	ed.add_node("", "Label", "Title")
	ed.set_prop("Title", "text", "Bit's Adventure")
	ed.set_prop("Title", "position", Vector2(440, 120))
	ed.save_scene("main.tscn")
	ed.play()
