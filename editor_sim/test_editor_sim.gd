extends SceneTree
## Headless test for the editor simulator:
##   gt godot <project> -- -s res://editor_sim/test_editor_sim.gd

var fails: Array[String] = []


func check(cond: bool, msg: String) -> void:
	if not cond:
		fails.append(msg)
		printerr("FAIL: " + msg)


func _initialize() -> void:
	create_timer(90.0).timeout.connect(func() -> void:
		print("FAILED: test timed out")
		quit(1))
	_run.call_deferred()


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _run() -> void:
	var ed = load("res://editor_sim/editor_sim.gd").new()
	root.add_child(ed)
	await process_frame

	# --- empty project ---
	ed.load_project({})
	await process_frame
	check(ed.root() == null, "empty project has no root")
	check(ed.current_scene() == "", "empty project has no current scene")
	check(ed.scene_names().is_empty(), "no saved scenes yet")

	# --- coin scene: Area2D + shape + sprite + body_entered -> own script ---
	ed.new_scene("Area2D", "Coin")
	check(ed.root() is Area2D and ed.root().name == "Coin", "new_scene creates Area2D root")
	ed.add_node("", "CollisionShape2D")
	ed.set_prop("CollisionShape2D", "shape", "circle")
	ed.set_prop("CollisionShape2D", "shape_radius", 24.0)
	check((ed.find("CollisionShape2D") as CollisionShape2D).shape is CircleShape2D, "circle shape set")
	check(is_equal_approx(ed.find("CollisionShape2D").shape.radius, 24.0), "circle radius set")
	ed.add_node(".", "Sprite2D")
	ed.set_prop("Sprite2D", "texture", "res://coin.svg")
	check(ed.texture_name("Sprite2D") == "coin.svg", "texture_name by path")
	check(ed.texture_name(ed.find("Sprite2D")) == "coin.svg", "texture_name by node")
	ed.attach_script(".", "")
	check(ed.script_of(".").begins_with("extends Area2D"), "default template extends Area2D")
	ed.connect_signal(".", "body_entered", ".")
	check(ed.has_connection(".", "body_entered"), "has_connection without method")
	check(ed.has_connection("", "body_entered", "_on_coin_body_entered"), "auto method name _on_coin_body_entered")
	check(not ed.has_connection(".", "body_exited"), "no body_exited connection")
	var src: String = ed.script_of(".")
	check(src.contains("func _on_coin_body_entered(body: Node2D) -> void:"), "stub func generated")
	var head: String = src.substr(0, src.find("func _on_coin_body_entered"))
	ed.set_script_source(".", head + "func _on_coin_body_entered(body: Node2D) -> void:\n\tprint(\"coin!\")\n")
	ed.save_scene("coin.tscn")
	check(ed.current_scene() == "coin.tscn", "current_scene after save")
	check(root.get_node("Sandbox").scenes.has("coin.tscn"), "coin registered in Sandbox.scenes")

	# --- player scene ---
	ed.new_scene("CharacterBody2D", "Player")
	ed.add_node(".", "Sprite2D")
	ed.set_prop("Sprite2D", "texture", "res://bit.svg")
	ed.add_node(".", "CollisionShape2D")
	ed.set_prop("CollisionShape2D", "shape", "rect")
	ed.set_prop("CollisionShape2D", "shape_size", Vector2(50, 60))
	check((ed.find("CollisionShape2D") as CollisionShape2D).shape is RectangleShape2D, "rect shape")
	check(ed.templates_for("CharacterBody2D")[0] == "Basic Movement", "Basic Movement template offered")
	ed.attach_script(".", ed.template_for("CharacterBody2D", "Basic Movement"))
	check(ed.script_of(".").contains("JUMP_VELOCITY = -400.0") and ed.script_of(".").contains("get_gravity()"), "basic movement template")
	ed.save_scene("player.tscn")

	# --- main scene ---
	ed.new_scene("Node2D", "Main")
	ed.attach_script(".", "extends Node2D\n\nfunc _ready() -> void:\n\tprint(\"hello from main\")\n\tvar scene = preload(\"res://coin.tscn\")\n\tvar c = scene.instantiate()\n\tprint(\"spawned \", c.has_method(\"_on_coin_body_entered\"))\n\tc.free()\n\nfunc _on_ticker_timeout() -> void:\n\tpass\n")
	var p: Node = ed.instantiate_scene("player.tscn", ".")
	check(p != null and p.name == "Player", "instantiate player")
	ed.set_prop("Player", "position", Vector2(576, 300))
	ed.add_node(".", "StaticBody2D", "Floor")
	ed.set_prop("Floor", "position", Vector2(576, 600))
	ed.add_node("Floor", "CollisionShape2D")
	ed.set_prop("Floor/CollisionShape2D", "shape", "rect")
	ed.set_prop("Floor/CollisionShape2D", "shape_size", Vector2(1000, 40))
	var coin: Node = ed.instantiate_scene("coin.tscn", ".")
	check(coin != null and coin is Area2D, "instantiate coin")
	ed.set_prop("Coin", "position", Vector2(576, 560))
	check(ed.has_connection("Coin", "body_entered"), "instanced coin keeps its connection")
	ed.add_node(".", "Timer", "Tick")
	ed.connect_signal("Tick", "timeout", ".", "_on_ticker_timeout")
	ed.rename_node("Tick", "Ticker")
	check(ed.has_connection("Ticker", "timeout", "_on_ticker_timeout"), "connection survives rename")
	ed.add_node(".", "Sprite2D")
	ed.add_node(".", "Sprite2D")
	check(ed.find("Sprite2D2") != null, "Godot-style unique naming Sprite2D2")
	ed.delete_node("Sprite2D2")
	check(ed.find("Sprite2D2") == null, "delete_node")
	ed.undo()
	check(ed.find("Sprite2D2") != null, "undo restores deleted node")
	ed.add_node(".", "Node2D", "Holder")
	ed.reparent_node("Sprite2D2", "Holder")
	check(ed.find("Holder/Sprite2D2") != null, "reparent_node")
	ed.delete_node("Holder")
	ed.delete_node("Sprite2D")
	ed.add_input_action("jump", ["Space", "W"])
	check(ed.input_actions().has("jump") and InputMap.has_action("jump"), "input action added")
	check(InputMap.action_get_events("jump").size() == 2, "two key events bound")
	ed.save_scene("main.tscn")
	check(ed.scene_names() == PackedStringArray(["coin.tscn", "main.tscn", "player.tscn"]), "scene_names: %s" % str(ed.scene_names()))
	check(ed.count_type("Sprite2D") == 2, "count_type Sprite2D (inside instances) = %d" % ed.count_type("Sprite2D"))
	check(ed.count_type("CollisionShape2D") == 3, "count_type CollisionShape2D")
	check(ed.find_type("CharacterBody2D") == ed.find("Player"), "find_type CharacterBody2D")
	check(ed.find_type("Camera2D") == null, "find_type missing")
	check(ed.find("Main/Player") == ed.find("Player"), "find tolerates root name")
	ed.select("Floor")
	check(ed.selected() == ed.find("Floor"), "select / selected")
	check(ed.script_of("Player").contains("move_and_slide"), "script_of instanced player")
	check(ed.output.is_empty(), "editing never runs scripts")

	# open another scene and come back
	ed.open_scene("coin.tscn")
	check(ed.current_scene() == "coin.tscn" and ed.root().name == "Coin", "open_scene switches")
	ed.open_scene("main.tscn")
	check(ed.current_scene() == "main.tscn", "back to main")

	# --- play 2D ---
	ed.play()
	check(ed.is_playing, "is_playing after play()")
	check(ed.times_played == 1, "times_played == 1")
	await _wait(2.0)
	var pl := ed.play_find("Player") as CharacterBody2D
	check(pl != null, "play_find Player")
	if pl:
		check(pl.position.y > 450, "player fell (y=%.1f)" % pl.position.y)
		check(pl.is_on_floor(), "player is_on_floor")
	check(ed.play_time > 1.5, "play_time advanced (%.2f)" % ed.play_time)
	check(ed.output.has("hello from main"), "output has main print: %s" % str(ed.output))
	check(ed.output.has("spawned true"), "preload of saved scene from code works")
	check(ed.output.has("coin!"), "coin body_entered fired")
	check(ed.play_root() != null and ed.play_root().name == "Main", "play_root")
	ed.play()
	check(ed.is_playing and ed.times_played == 2, "play() while playing restarts")
	await process_frame
	ed.stop()
	check(not ed.is_playing and ed.play_root() == null, "stop()")
	check(ed.find("Player").position == Vector2(576, 300), "stop restores edit state")

	# compile error blocks play
	ed.set_script_source(".", "extends Node2D\n\nfunc _ready() -> void:\n\tprint(\"x\"\n")
	ed.play()
	check(not ed.is_playing, "compile error prevents play")
	ed.set_script_source(".", "extends Node2D\n")

	# --- 3D ---
	ed.new_scene("Node3D", "World")
	check(ed.is_3d_scene() and ed.workspace == "3D", "3D workspace auto-selected")
	ed.add_node(".", "CSGBox3D", "Floor")
	ed.set_prop("Floor", "size", Vector3(20, 1, 20))
	ed.set_prop("Floor", "use_collision", true)
	ed.set_prop("Floor", "color", Color.DARK_GREEN)
	check((ed.find("Floor") as CSGBox3D).material is StandardMaterial3D, "CSG color material")
	ed.add_node(".", "Camera3D")
	ed.set_prop("Camera3D", "position", Vector3(0, 4, 10))
	ed.add_node(".", "DirectionalLight3D")
	ed.add_node(".", "WorldEnvironment")
	check((ed.find("WorldEnvironment") as WorldEnvironment).environment != null, "WorldEnvironment default env")
	ed.add_node(".", "CharacterBody3D", "Player")
	ed.set_prop("Player", "position", Vector3(0, 5, 0))
	ed.add_node("Player", "CollisionShape3D")
	ed.set_prop("Player/CollisionShape3D", "shape", "capsule")
	ed.set_prop("Player/CollisionShape3D", "shape_radius", 0.5)
	ed.set_prop("Player/CollisionShape3D", "shape_height", 2.0)
	check(ed.find("Player/CollisionShape3D").shape is CapsuleShape3D, "capsule shape")
	ed.add_node("Player", "MeshInstance3D")
	ed.set_prop("Player/MeshInstance3D", "mesh", "capsule")
	ed.set_prop("Player/MeshInstance3D", "color", Color.RED)
	check(ed.find("Player/MeshInstance3D").mesh is CapsuleMesh, "capsule mesh")
	check(ed.find("Player/MeshInstance3D").material_override.albedo_color == Color.RED, "mesh color")
	ed.attach_script("Player", ed.template_for("CharacterBody3D", "Basic Movement"))
	ed.save_scene("world.tscn")
	check(ed.find_type("Camera3D") != null and ed.find_type("DirectionalLight3D") != null, "camera + light present")
	ed.play()
	check(ed.is_playing, "3D play started")
	await _wait(2.5)
	var p3 := ed.play_find("Player") as CharacterBody3D
	check(p3 != null, "play_find 3D player")
	if p3:
		check(p3.position.y < 2.5, "3D player fell (y=%.2f)" % p3.position.y)
		check(p3.is_on_floor(), "3D player landed on CSG floor")
	ed.stop()

	# reload resets
	ed.load_project({"scenes": {"main.tscn": {"type": "Node2D", "name": "Main", "script": "extends Node2D\n\nfunc _ready():\n\tprint(\"preset\")",
		"children": [{"instance": "coin.tscn", "name": "Coin", "props": {"position": Vector2(10, 20)}}]},
		"coin.tscn": {"type": "Area2D", "name": "Coin", "children": [{"type": "CollisionShape2D", "props": {"shape": "circle", "shape_radius": 10.0}}]}},
		"open": "main.tscn", "actions": {"left": ["A", "Left"]}})
	check(not InputMap.has_action("jump"), "load_project erases old actions")
	check(ed.input_actions() == PackedStringArray(["left"]), "preset actions")
	check(ed.current_scene() == "main.tscn" and ed.find("Coin") is Area2D, "preset loaded with instance")
	check(ed.find("Coin").position == Vector2(10, 20), "instance props")
	check(root.get_node("Sandbox").scenes.has("coin.tscn") and root.get_node("Sandbox").scenes.has("main.tscn"), "preset scenes registered")
	check(ed.output.is_empty() and ed.times_played == 0, "load_project resets output/times_played")
	ed.play()
	await process_frame
	await process_frame
	check(ed.output.has("preset"), "preset script runs on play")
	ed.stop()

	await _tree_escapes(ed)
	await _ui_smoke(ed)

	ed.queue_free()
	await process_frame
	if fails.is_empty():
		print("PASS")
	else:
		print("FAILED (%d): %s" % [fails.size(), ", ".join(fails)])
	quit(0 if fails.is_empty() else 1)


## Drives the UI paths (dialogs, inspector for every node type, docks, viewports) to catch runtime errors.
func _ui_smoke(ed) -> void:
	ed.load_project({})
	await process_frame
	ed.new_scene("Node2D", "Main")
	for t in ed.TYPES_2D:
		var n: Node = ed.add_node(".", t)
		ed.select(n)
		await process_frame
	ed.set_prop("CollisionShape2D", "shape", "rect")
	ed.set_prop("Sprite2D", "texture", "res://star.svg")
	ed.set_prop("Label", "font_size", 32)
	ed.set_prop("Label", "text", "Score: 0")
	ed.select("CollisionShape2D")
	await process_frame
	ed.attach_script("Button", "")
	ed._open_create_dialog(false)
	await process_frame
	ed._close_all_dialogs()
	ed.free_mode = true
	ed._open_create_dialog(false)
	await process_frame
	ed._close_all_dialogs()
	ed.free_mode = false
	ed._open_attach_dialog(ed.find("Sprite2D"))
	await process_frame
	ed._close_all_dialogs()
	ed.open_connect_dialog(ed.find("Button"), "pressed")
	await process_frame
	ed._close_all_dialogs()
	ed._open_project_settings(1)
	await process_frame
	ed._close_all_dialogs()
	ed.save_scene("ui_test.tscn")
	ed.new_scene("Node2D", "Other")
	ed._open_instantiate_dialog()
	await process_frame
	ed._close_all_dialogs()
	ed._save_as_dialog()
	ed._open_scene_dialog()
	await process_frame
	ed._close_all_dialogs()
	ed.open_scene("ui_test.tscn")
	ed.select("Button")
	ed._right_tabs.current_tab = 1
	await process_frame
	ed.open_script(ed.script_path_of(ed.find("Button")))
	await process_frame
	check(ed.workspace == "Script", "open_script switches to Script workspace")
	ed.script_editor._check()
	ed.set_workspace("2D")
	ed.select("Sprite2D")
	ed._show_scene_menu(Vector2(10, 10))
	await process_frame
	ed._scene_menu.hide()
	var vp = ed.vp2d
	vp.size = Vector2(800, 500)
	vp.frame_game()
	var at: Vector2 = vp.canvas_xform() * Vector2(0, 0)
	var picked: Node = vp._pick(at)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = at
	vp._gui_input(press)
	var mm := InputEventMouseMotion.new()
	mm.position = at + Vector2(40, 20)
	mm.relative = Vector2(40, 20)
	vp._gui_input(mm)
	press.pressed = false
	vp._gui_input(press)
	await process_frame
	check(picked != null, "2D viewport pick finds a node")
	ed.undo()
	ed.redo()
	ed.duplicate_node(ed.find("Sprite2D"))
	ed._drop_file("res://coin.svg", ed.root(), Vector2(100, 100))
	check(ed.find("Coin") is Sprite2D and ed.texture_name("Coin") == "coin.svg", "dropping a texture makes a Sprite2D")
	ed.save_branch_as_scene(ed.find("Label"), "label.tscn")
	check(ed.find("Label").has_meta(&"es_instance") and ed.scene_names().has("label.tscn"), "save branch as scene")
	await process_frame
	# 3D scene with every 3D node type
	ed.new_scene("Node3D", "World")
	for t in ed.TYPES_3D:
		if t == "Node3D":
			continue
		var n: Node = ed.add_node(".", t)
		ed.select(n)
		await process_frame
	ed.set_prop("MeshInstance3D", "mesh", "box")
	ed.set_prop("MeshInstance3D", "mesh_size", Vector3(2, 1, 3))
	check(ed.find("MeshInstance3D").mesh.size == Vector3(2, 1, 3), "mesh_size on box")
	ed.set_prop("CollisionShape3D", "shape", "box")
	ed.set_prop("CollisionShape3D", "shape_size", Vector3(2, 2, 2))
	ed.set_prop("OmniLight3D", "light_energy", 2.0)
	ed.select("MeshInstance3D")
	await process_frame
	ed.select("WorldEnvironment")
	await process_frame
	var v3 = ed.vp3d
	v3.size = Vector2(800, 500)
	v3._pick(Vector2(400, 250))
	v3.focus_selection()
	await process_frame
	print("ui smoke done: ", ed.count_type("CSGBox3D"), " ", ed.scene_names())


## get_tree() calls in game code only affect the game window; editor groups never leak into play.
func _tree_escapes(ed) -> void:
	ed.load_project({"scenes": {
		"game.tscn": {"type": "Node2D", "name": "Game", "script": "extends Node2D\n\nfunc _ready():\n\tprint(\"ready \", get_tree().current_scene == self, \" \", get_tree().get_nodes_in_group(\"enemies\").size())\n\nfunc _on_timer_timeout():\n\tprint(\"reloading\")\n\tget_tree().reload_current_scene()\n",
			"children": [{"type": "Timer", "name": "Timer", "props": {"wait_time": 0.3, "one_shot": true, "autostart": true}},
				{"type": "Node2D", "name": "Enemy", "groups": ["enemies"]}]},
		"menu.tscn": {"type": "Node2D", "name": "Menu", "script": "extends Node2D\n\nfunc _ready():\n\tget_tree().change_scene_to_file(\"res://level2.tscn\")\n"},
		"level2.tscn": {"type": "Node2D", "name": "Level2", "script": "extends Node2D\n\nfunc _ready():\n\tget_tree().paused = true\n\tprint(\"paused \", get_tree().paused)\n"},
		"quit.tscn": {"type": "Node2D", "name": "Quitter", "script": "extends Node2D\n\nfunc _ready():\n\tget_tree().quit()\n"}},
		"open": "game.tscn"})
	ed.connect_signal("Timer", "timeout", "", "_on_timer_timeout")
	check(ed.find("Timer").autostart, "Timer autostart survives entering the edit tree")
	check(ed.find("Enemy").get_groups().is_empty() and ed.groups_of(ed.find("Enemy")) == PackedStringArray(["enemies"]), "editor groups kept out of the live tree")
	ed.play()
	await _wait(1.0)
	var readies: int = ed.output.filter(func(l): return l == "ready true 1").size()
	check(readies >= 2, "reload_current_scene restarted the game (ready lines: %s)" % str(ed.output))
	check(ed.output.has("reloading"), "timer fired in play")
	check(is_instance_valid(root.get_node_or_null("Sandbox")), "app survives reload_current_scene")
	ed.stop()
	ed.open_scene("menu.tscn")
	ed.play()
	await process_frame
	await process_frame
	check(ed.play_root() != null and ed.play_root().name == "Level2", "change_scene_to_file swaps the game scene")
	check(ed.output.has("paused true") and ed.game_paused and not paused, "get_tree().paused pauses only the game")
	ed.stop()
	check(not ed.game_paused, "stop unpauses")
	ed.open_scene("quit.tscn")
	ed.play()
	await process_frame
	await process_frame
	check(not ed.is_playing, "get_tree().quit() stops the game, not the app")
	# outside play: harmless no-ops
	var cr = load("res://core/code_runner.gd")
	var res: Dictionary = cr.compile("extends Node\n\nfunc go():\n\tget_tree().reload_current_scene()\n\tget_tree().paused = true\n\tget_tree().quit()\n\treturn get_tree().current_scene\n")
	check(res.ok, "escape rewrites compile")
	if res.ok:
		var obj: Node = cr.instantiate(res.script)
		root.add_child(obj)
		check(obj.go() == null and not paused, "outside play the calls are no-ops")
		obj.queue_free()
	await process_frame
