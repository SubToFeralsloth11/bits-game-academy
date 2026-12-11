class_name EditorSim
extends Control
## An interactive mini Godot 4 editor. Edited scenes are real (non-running) nodes; Play runs them for real.

signal changed
signal output_line(text: String, is_error: bool)

const GAME_SIZE := Vector2(1152, 648)
const ASSET_DIR := "res://assets/sandbox/"
const TEX_EXT := ["svg", "png", "jpg", "jpeg", "webp"]
const AUDIO_EXT := ["wav", "ogg", "mp3"]

const META_SCRIPT := &"es_script"
const META_INSTANCE := &"es_instance"
const META_INNER := &"es_inner"
const META_CONNS := &"es_conns"
const META_OVERRIDES := &"es_overrides"
const META_FOLLOW := &"es_follow"
const META_AUTOSTART := &"es_autostart"
const META_GROUPS := &"es_groups"

const TYPES_2D := ["Node", "Node2D", "Sprite2D", "CharacterBody2D", "StaticBody2D", "RigidBody2D", "Area2D",
	"CollisionShape2D", "Camera2D", "Timer", "Control", "Label", "Button", "ColorRect", "CanvasLayer",
	"AudioStreamPlayer", "Marker2D", "CPUParticles2D", "AnimationPlayer"]
const TYPES_3D := ["Node3D", "MeshInstance3D", "Camera3D", "DirectionalLight3D", "OmniLight3D", "WorldEnvironment",
	"CharacterBody3D", "StaticBody3D", "RigidBody3D", "Area3D", "CollisionShape3D", "CSGBox3D", "CSGSphere3D",
	"CSGCylinder3D", "Label3D", "Marker3D"]

const DESCRIPTIONS := {
	"Node": "The most basic building block. Good for holding scripts or grouping other nodes.",
	"Node2D": "A 2D game object with a position, rotation and scale. Parent of all 2D nodes.",
	"Sprite2D": "Shows a picture (texture) in 2D.",
	"CharacterBody2D": "A 2D body you move with code (velocity + move_and_slide()). Perfect for players.",
	"StaticBody2D": "A 2D body that never moves: floors, walls, platforms.",
	"RigidBody2D": "A 2D body moved by physics: it falls, bounces and gets pushed.",
	"Area2D": "Detects when bodies enter or leave it (coins, triggers, damage zones).",
	"CollisionShape2D": "Gives a physics body or area its shape. Bodies need one to collide!",
	"Camera2D": "Decides which part of the 2D world is shown. Make it a child of the player to follow them.",
	"Timer": "Counts down and emits 'timeout' when done.",
	"Control": "Base of all user-interface (UI) nodes.",
	"Label": "Shows text on screen (score, lives, messages).",
	"Button": "A clickable button. Emits 'pressed'.",
	"ColorRect": "A rectangle filled with one color.",
	"CanvasLayer": "Draws its children on a separate layer, e.g. a HUD that doesn't move with the camera.",
	"AudioStreamPlayer": "Plays a sound or music.",
	"Marker2D": "An invisible point in 2D space, handy for spawn points.",
	"CPUParticles2D": "Emits lots of small particles: sparkles, smoke, explosions.",
	"AnimationPlayer": "Plays animations of node properties.",
	"Node3D": "A 3D game object with a position, rotation and scale. Parent of all 3D nodes.",
	"MeshInstance3D": "Shows a 3D model (mesh) like a box, sphere or capsule.",
	"Camera3D": "The eye of the player in a 3D world.",
	"DirectionalLight3D": "Sunlight: lights the whole world from one direction.",
	"OmniLight3D": "A light bulb that shines in all directions.",
	"WorldEnvironment": "Sky, ambient light and fog for the whole 3D world.",
	"CharacterBody3D": "A 3D body you move with code (velocity + move_and_slide()).",
	"StaticBody3D": "A 3D body that never moves: floors, walls.",
	"RigidBody3D": "A 3D body moved by physics: it falls, rolls and gets pushed.",
	"Area3D": "Detects 3D bodies entering or leaving it.",
	"CollisionShape3D": "Gives a 3D physics body or area its shape.",
	"CSGBox3D": "A quick 3D box for level blocking. Turn on Use Collision to stand on it.",
	"CSGSphere3D": "A quick 3D sphere for level blocking.",
	"CSGCylinder3D": "A quick 3D cylinder for level blocking.",
	"Label3D": "Text floating in the 3D world.",
	"Marker3D": "An invisible point in 3D space.",
}

const TEMPLATE_DEFAULT := "extends {type}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
"

const TEMPLATE_MOVE_2D := "extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed(\"ui_accept\") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis(\"ui_left\", \"ui_right\")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
"

const TEMPLATE_MOVE_3D := "extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed(\"ui_accept\") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector(\"ui_left\", \"ui_right\", \"ui_up\", \"ui_down\")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
"

## true = sandbox playground use: every node type is offered, nothing is restricted.
var free_mode := false
var is_playing := false
## True while the game called `get_tree().paused = true` (only the game window is paused).
var game_paused := false
var play_time := 0.0
var times_played := 0
## Set when a lookup only matched by ignoring capitals/spaces: [node's real name, name asked for].
var loose_name: Array = []
## Every line printed by the game (all runs).
var output: Array[String] = []

## file name -> source of every script in the project ("res://player.gd" -> "extends ...").
var scripts: Dictionary = {}
var workspace := "2D"

var _tabs: Array = []  # [{root, file, dirty, undo, redo}]
var _cur := -1
var _saved: Dictionary = {}  # "main.tscn" -> Node snapshot (out of tree)
var _actions := PackedStringArray()
var _selected: Node
var _play_root: Node
var _ui_dirty := true
var _struct_sig := ""
var _undo_key := ""
var _undo_time := 0.0
var _collapsed: Dictionary = {}
var _debug_collisions := false
var _dialogs: Array[Control] = []

# UI
var _bg: Panel
var _menu_bar: HBoxContainer
var _ws_buttons: Dictionary = {}
var _play_btn: Button
var _stop_btn: Button
var _scene_tabbar: TabBar
var _main_screen: Control
var _vp2d_box: VBoxContainer
var _vp3d_box: VBoxContainer
var vp2d: EsViewport2D
var vp3d: EsViewport3D
var script_editor: EsScriptEditor
var inspector: EsInspector
var node_dock: EsNodeDock
var _right_tabs: TabContainer
var _scene_tree: Tree
var _scene_filter: LineEdit
var _create_root_panel: Control
var _scene_menu: PopupMenu
var _fs_tree: Tree
var _fs_filter: LineEdit
var _fs_preview: HBoxContainer
var _fs_preview_tex: TextureRect
var _fs_preview_label: Label
var _fs_menu: PopupMenu
var _out_rtl: RichTextLabel
var _bottom_panel: Control
var _dialog_layer: Control
var _play_layer: Control
var _center_col: Control
var _game_offset := Vector2.ZERO
var _game_dragging := false
var _game_window: PanelContainer
var _game_area: Control
var _game_bg: ColorRect
var _game_container: SubViewportContainer
var _play_vp: SubViewport
var _play_holder: Node
var _play_packed: PackedScene
var _preview_player: AudioStreamPlayer
var _tree_updating := false


func _init() -> void:
	theme = EsTheme.build()
	clip_contents = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	custom_minimum_size = Vector2(1000, 560)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	focus_mode = Control.FOCUS_CLICK
	_build_ui()
	_tabs.append(_new_tab_data(null, ""))
	_cur = 0
	_mount()


func _ready() -> void:
	add_to_group("touch_game")
	_refresh_ui()


## Mobile's on-screen game pad shows while the game runs.
func wants_touch_pad() -> bool:
	return is_playing


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if is_playing:
			CodeRunner.stop()
		for t in _tabs:
			_free_tab(t)
		_tabs.clear()
		for f in _saved:
			if is_instance_valid(_saved[f]):
				_saved[f].free()
		_saved.clear()
		for a in _actions:
			if InputMap.has_action(a):
				InputMap.erase_action(a)


#region ===== Query API =====

func root() -> Node:
	if _cur < 0 or _cur >= _tabs.size():
		return null
	var r: Node = _tabs[_cur].root
	return r if is_instance_valid(r) else null


func find(path) -> Node:
	if path is Node:
		return path if is_instance_valid(path) else null
	var r := root()
	if r == null:
		return null
	return _find_in(r, str(path))


## Name test for goal checks: forgives capitals and stray spaces ("hero " counts as "Hero").
func is_named(n: Node, nm: String) -> bool:
	if n == null or not is_instance_valid(n):
		return false
	var have := String(n.name)
	if have == nm:
		return true
	if have.strip_edges().to_lower() != nm.strip_edges().to_lower():
		return false
	loose_name = [have, nm]
	return true


func find_type(type: String) -> Node:
	var r := root()
	if r == null:
		return null
	for n in _all_nodes(r):
		if n.get_class() == type:
			return n
	return null


func count_type(type: String) -> int:
	var r := root()
	if r == null:
		return 0
	var c := 0
	for n in _all_nodes(r):
		if n.get_class() == type:
			c += 1
	return c


func script_of(node_or_path) -> String:
	var n := find(node_or_path)
	if n == null:
		return ""
	return scripts.get(script_path_of(n), "")


func has_connection(from_path, signal_name: String, method := "") -> bool:
	var from := find(from_path)
	var r := root()
	if from == null or r == null:
		return false
	for own: Node in _conn_owners_for(from):
		for c in own.get_meta(META_CONNS, []):
			if c[1] == signal_name and own.get_node_or_null(NodePath(c[0])) == from and (method == "" or c[3] == method):
				return true
	return false


func scene_names() -> PackedStringArray:
	var out := PackedStringArray(_saved.keys())
	out.sort()
	return out


func current_scene() -> String:
	return _tabs[_cur].file if _cur >= 0 else ""


func selected() -> Node:
	return _selected if is_instance_valid(_selected) else null


func texture_name(node) -> String:
	var n := find(node) if not (node is Node) else node as Node
	if n == null or not is_instance_valid(n):
		return ""
	var tex = n.get("texture")
	if tex is Resource and (tex as Resource).resource_path != "":
		return (tex as Resource).resource_path.get_file()
	return ""


func input_actions() -> PackedStringArray:
	return _actions.duplicate()


func play_root() -> Node:
	return _play_root if is_playing and is_instance_valid(_play_root) else null


func play_find(path) -> Node:
	var r := play_root()
	if r == null:
		return null
	return _find_in(r, str(path))

#endregion


#region ===== Action API =====

## Resets everything and loads a project preset ({} = brand-new empty project).
func load_project(preset: Dictionary) -> void:
	stop()
	_close_all_dialogs()
	for t in _tabs:
		_free_tab(t)
	_tabs.clear()
	for f in _saved:
		_saved[f].free()
	_saved.clear()
	scripts.clear()
	for a in _actions:
		if InputMap.has_action(a):
			InputMap.erase_action(a)
	_actions.clear()
	output.clear()
	times_played = 0
	loose_name = []
	play_time = 0.0
	_selected = null
	_collapsed.clear()
	Sandbox.scenes.clear()
	if _out_rtl:
		_out_rtl.clear()
	script_editor.close_all()
	var specs: Dictionary = preset.get("scenes", {})
	var building := {}
	for f in specs:
		_build_saved(_norm_scene(f), specs, building)
	for a in preset.get("actions", {}):
		add_input_action(a, preset.actions[a])
	var opens = preset.get("open", "")
	if opens is String:
		opens = [opens] if opens != "" else []
	if opens.is_empty() and not specs.is_empty():
		opens = [specs.keys()[0]]
	_cur = -1
	for f in opens:
		var fn := _norm_scene(f)
		if _saved.has(fn):
			_tabs.append(_new_tab_data(_clone(_saved[fn]), fn))
	if _tabs.is_empty():
		_tabs.append(_new_tab_data(null, ""))
	_cur = _tabs.size() - 1
	_mount()
	_register_all_scenes({})
	_auto_workspace(true)
	if vp2d:
		vp2d.frame_game()
		vp3d.reset_view()
	_out_info("Godot Engine v4.7.stable - https://godotengine.org")
	_changed()


func new_scene(root_type: String, root_name := "") -> Node:
	var t: Dictionary = _tabs[_cur]
	if not (t.root == null and t.file == ""):
		_tabs.append(_new_tab_data(null, ""))
		_cur = _tabs.size() - 1
	var n := _create_node(root_type)
	if n == null:
		return null
	n.name = root_name if root_name != "" else root_type
	_tabs[_cur].root = n
	_tabs[_cur].dirty = true
	_mount()
	_auto_workspace(true)
	_select_node(n)
	if vp2d:
		vp2d.frame_game()
		vp3d.reset_view()
	_changed()
	return n


func add_node(parent_path, type: String, name := "") -> Node:
	var r := root()
	if r == null:
		return new_scene(type, name)
	var parent := find(parent_path)
	if parent == null:
		return _api_error("add_node: parent \"%s\" not found." % str(parent_path))
	var n := _create_node(type)
	if n == null:
		return null
	_push_undo()
	n.name = _unique_child_name(parent, name if name != "" else type)
	parent.add_child(n)
	_prepare_edit_node(n)
	_select_node(n)
	_after_struct_change()
	return n


func rename_node(path, new_name: String) -> void:
	var n := find(path)
	if n == null:
		_api_error("rename_node: \"%s\" not found." % str(path))
		return
	var nn := new_name.validate_node_name().strip_edges()
	if nn == "" or nn == n.name:
		return
	_push_undo()
	var snap := _conns_snapshot()
	if n == root():
		n.name = nn
	else:
		n.name = _unique_child_name(n.get_parent(), nn, n)
	_conns_restore(snap)
	_after_struct_change()


func delete_node(path) -> void:
	var n := find(path)
	if n == null:
		_api_error("delete_node: \"%s\" not found." % str(path))
		return
	if _is_inner(n):
		_out_error("Can't delete a node that is part of an instanced scene. Open that scene to change it.")
		return
	_push_undo()
	var snap := _conns_snapshot()
	if n == root():
		n.get_parent().remove_child(n)
		n.queue_free()
		_tabs[_cur].root = null
		_selected = null
	else:
		var p := n.get_parent()
		p.remove_child(n)
		n.queue_free()
		if _selected == n or (is_instance_valid(_selected) and n.is_ancestor_of(_selected)):
			_selected = p
	_conns_restore(snap)
	_after_struct_change()


func reparent_node(path, new_parent_path) -> void:
	var n := find(path)
	var p := find(new_parent_path)
	if n == null or p == null:
		_api_error("reparent_node: node or new parent not found.")
		return
	if n == root() or n == p or n.is_ancestor_of(p) or _is_inner(n):
		_out_error("Can't move \"%s\" there." % n.name)
		return
	if n.get_parent() == p:
		return
	_push_undo()
	var snap := _conns_snapshot()
	var nm := _unique_child_name(p, n.name, n)
	n.reparent(p, true)
	n.name = nm
	_conns_restore(snap)
	_after_struct_change()


func set_prop(path, prop: String, value) -> void:
	var n := find(path)
	if n == null:
		_api_error("set_prop: \"%s\" not found." % str(path))
		return
	apply_prop(n, prop, value)


func select(path) -> void:
	var n := find(path)
	_select_node(n)


func attach_script(path, source := "") -> void:
	var n := find(path)
	if n == null:
		_api_error("attach_script: \"%s\" not found." % str(path))
		return
	var src := source if source != "" else template_for(n.get_class(), "Default")
	var file := _unique_script_path(_snake(n.name))
	scripts[file] = src
	n.set_meta(META_SCRIPT, file)
	_tabs[_cur].dirty = true
	_after_struct_change()


func set_script_source(path, source: String) -> void:
	var n := find(path)
	if n == null:
		_api_error("set_script_source: \"%s\" not found." % str(path))
		return
	var sp := script_path_of(n)
	if sp == "":
		attach_script(n, source)
		return
	scripts[sp] = source
	script_editor.reload_if_open(sp)
	_changed()


func connect_signal(from_path, signal_name: String, to_path, method := "") -> void:
	var from := find(from_path)
	var to := find(to_path)
	var r := root()
	if from == null or to == null or r == null:
		_api_error("connect_signal: node not found.")
		return
	var sig := signal_info(from, signal_name)
	if sig.is_empty():
		_out_error("%s has no signal called \"%s\"." % [from.name, signal_name])
		return
	if method == "":
		method = default_method_name(from, signal_name)
	if script_path_of(to) == "":
		attach_script(to, "")
	var sp := script_path_of(to)
	var src: String = scripts[sp]
	if not RegEx.create_from_string("(?m)^func\\s+" + method + "\\s*\\(").search(src):
		src = src.rstrip("\n") + "\n\n\nfunc %s(%s) -> void:\n\tpass # Replace with function body.\n" % [method, _signal_params(sig)]
		scripts[sp] = src
		script_editor.reload_if_open(sp)
	var conns: Array = r.get_meta(META_CONNS, []).duplicate()
	var entry := [str(r.get_path_to(from)), signal_name, str(r.get_path_to(to)), method]
	if not conns.has(entry):
		_push_undo()
		conns.append(entry)
		r.set_meta(META_CONNS, conns)
	_tabs[_cur].dirty = true
	_changed()


func save_scene(file_name: String) -> void:
	var r := root()
	if r == null:
		_out_error("Nothing to save: the scene is empty.")
		return
	var file := _norm_scene(file_name)
	for n in _all_nodes(r):
		if n != r and _instance_depends_on(n.get_meta(META_INSTANCE, ""), file):
			_out_error("Can't save as %s: the scene would contain itself!" % file)
			return
	if _saved.has(file):
		_saved[file].free()
	_saved[file] = _clone(r)
	_tabs[_cur].file = file
	_tabs[_cur].dirty = false
	_refresh_instances(file)
	_register_all_scenes({})
	_changed()


func open_scene(file_name: String) -> void:
	var file := _norm_scene(file_name)
	if not _saved.has(file):
		_api_error("open_scene: res://%s doesn't exist." % file)
		return
	for i in _tabs.size():
		if _tabs[i].file == file:
			_switch_tab(i)
			return
	var t: Dictionary = _tabs[_cur]
	if t.root == null and t.file == "":
		t.root = _clone(_saved[file])
		t.file = file
		t.dirty = false
	else:
		_tabs.append(_new_tab_data(_clone(_saved[file]), file))
		_cur = _tabs.size() - 1
	_selected = null
	_mount()
	_auto_workspace(true)
	if vp2d:
		vp2d.frame_game()
		vp3d.reset_view()
	_changed()


func instantiate_scene(file_name: String, parent_path) -> Node:
	var file := _norm_scene(file_name)
	var r := root()
	if r == null:
		return _api_error("instantiate_scene: create a root node first.")
	var parent := find(parent_path)
	if parent == null:
		return _api_error("instantiate_scene: parent \"%s\" not found." % str(parent_path))
	if not _saved.has(file):
		return _api_error("instantiate_scene: res://%s doesn't exist (save it first)." % file)
	if file == current_scene() or _instance_depends_on(file, current_scene()):
		_out_error("Can't instantiate %s inside itself!" % file)
		return null
	_push_undo()
	var n := _make_instance(file)
	n.name = _unique_child_name(parent, n.name)
	parent.add_child(n)
	_prepare_edit_node(n)
	_select_node(n)
	_after_struct_change()
	return n


func add_input_action(action_name: String, keys: Array) -> void:
	var a := action_name.strip_edges()
	if a == "":
		return
	if not InputMap.has_action(a):
		InputMap.add_action(a, 0.5)
	if not _actions.has(a):
		_actions.append(a)
	for k in keys:
		var ev: InputEvent = k if k is InputEvent else key_event(str(k))
		if ev and not InputMap.action_has_event(a, ev):
			InputMap.action_add_event(a, ev)
	_changed()


func play() -> void:
	if is_playing:
		stop()
	var r := root()
	if r == null:
		_out_error("There's no scene to run yet. Create a root node first!")
		return
	if not is_inside_tree():
		_out_error("The editor must be on screen to play.")
		return
	_out_info("--- Debugging process started ---")
	var cache := {}
	_register_all_scenes(cache)
	var errs: Array = []
	var copy := _build_play_copy(r, cache, errs)
	if not errs.is_empty():
		copy.free()
		for e in errs:
			_report_error(e)
		_out_info("--- Debugging process stopped ---")
		var first: Dictionary = errs[0]
		if first.get("script", "") != "":
			open_script(first.script)
			script_editor.goto_line(first.get("line", 1))
		_changed()
		return
	for n in _all_nodes(copy):
		if n != copy:
			n.owner = copy
	var packed := PackedScene.new()
	packed.pack(copy)
	copy.free()
	# A transparent 2D game shows the grey backdrop; 3D needs an opaque viewport so the sky/environment draws.
	_play_vp.transparent_bg = not _wants_3d(r)
	is_playing = true
	play_time = 0.0
	times_played += 1
	_game_window.visible = true
	_layout_game_window()
	if _debug_collisions:
		get_tree().debug_collisions_hint = true
	get_viewport().gui_release_focus()
	Sandbox.play_host = self
	CodeRunner.start()
	_start_game_scene(packed)
	_drain_output()
	_changed()


## Restarts the running game scene (get_tree().reload_current_scene() in game code).
func restart_game() -> void:
	if is_playing and _play_packed:
		_start_game_scene(_play_packed)


## Replaces the running game scene (get_tree().change_scene_to_*() in game code).
func swap_game_scene(scene: PackedScene) -> void:
	if is_playing and scene:
		_start_game_scene(scene)


## Pauses/unpauses only the game window (get_tree().paused in game code).
func set_game_paused(on: bool) -> void:
	if on == game_paused:
		return
	game_paused = on
	_play_holder.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	if is_instance_valid(_play_root):
		for n in _all_nodes(_play_root):
			if on and n.process_mode == Node.PROCESS_MODE_WHEN_PAUSED:
				n.set_meta(&"es_when_paused", true)
				n.process_mode = Node.PROCESS_MODE_ALWAYS
			elif not on and n.has_meta(&"es_when_paused"):
				n.remove_meta(&"es_when_paused")
				n.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
			elif on and n.process_mode == Node.PROCESS_MODE_PAUSABLE:
				n.set_meta(&"es_pausable", true)
				n.process_mode = Node.PROCESS_MODE_INHERIT
			elif not on and n.has_meta(&"es_pausable"):
				n.remove_meta(&"es_pausable")
				n.process_mode = Node.PROCESS_MODE_PAUSABLE


func _start_game_scene(scene: PackedScene) -> void:
	set_game_paused(false)
	if is_instance_valid(_play_root):
		if _play_root.get_parent():
			_play_root.get_parent().remove_child(_play_root)
		_play_root.queue_free()
	_play_packed = scene
	_play_root = scene.instantiate()
	if _play_root == null:
		_out_error("That scene couldn't be loaded.")
		return
	_play_holder.add_child(_play_root)


func stop() -> void:
	if not is_playing:
		return
	is_playing = false
	if is_instance_valid(_play_root):
		if _play_root.get_parent():
			_play_root.get_parent().remove_child(_play_root)
		_play_root.queue_free()
	_play_root = null
	_play_packed = null
	set_game_paused(false)
	if Sandbox.play_host == self:
		Sandbox.play_host = null
	_drain_output()
	var rest := CodeRunner.stop()
	_emit_output(rest)
	if is_inside_tree():
		get_tree().debug_collisions_hint = false
	_game_window.visible = false
	_out_info("--- Debugging process stopped ---")
	_changed()

#endregion


#region ===== Helpers used by the editor UI =====

func script_path_of(n: Node) -> String:
	return String(n.get_meta(META_SCRIPT, "")) if is_instance_valid(n) else ""


func is_3d_scene() -> bool:
	var r := root()
	return r != null and _wants_3d(r)


func is_instance_root(n: Node) -> bool:
	return n != root() and n.has_meta(META_INSTANCE)


func default_method_name(from: Node, signal_name: String) -> String:
	return "_on_%s_%s" % [_snake(from.name), signal_name]


func template_for(type: String, template: String) -> String:
	match template:
		"Basic Movement":
			if ClassDB.is_parent_class(type, "CharacterBody3D"):
				return TEMPLATE_MOVE_3D
			return TEMPLATE_MOVE_2D
		"Empty":
			return "extends %s\n" % _script_base(type)
	return TEMPLATE_DEFAULT.replace("{type}", _script_base(type))


func templates_for(type: String) -> PackedStringArray:
	if ClassDB.is_parent_class(type, "CharacterBody2D") or ClassDB.is_parent_class(type, "CharacterBody3D"):
		return PackedStringArray(["Basic Movement", "Default", "Empty"])
	return PackedStringArray(["Default", "Empty"])


## Signal dictionary of a node (class or script signal); {} if missing.
func signal_info(n: Node, signal_name: String) -> Dictionary:
	for s in n.get_signal_list():
		if s.name == signal_name:
			return s
	for s in script_signals(n):
		if s.name == signal_name:
			return s
	return {}


## Custom `signal` declarations in the node's script: [{name, args:[{name,type:0,class_name:""}]}].
func script_signals(n: Node) -> Array:
	var out := []
	var src: String = scripts.get(script_path_of(n), "")
	if src == "":
		return out
	var re := RegEx.create_from_string("(?m)^signal\\s+(\\w+)\\s*(?:\\(([^)]*)\\))?")
	for m in re.search_all(src):
		var args := []
		for a in m.get_string(2).split(",", false):
			var parts := a.strip_edges().split(":")
			args.append({"name": parts[0].strip_edges(), "type": TYPE_NIL, "class_name": parts[1].strip_edges() if parts.size() > 1 else ""})
		out.append({"name": m.get_string(1), "args": args})
	return out


func connections_from(n: Node) -> Array:
	## [[signal, target_node, method], ...] made in the current scene (or inside n's instance).
	var out := []
	for own: Node in _conn_owners_for(n):
		for c in own.get_meta(META_CONNS, []):
			if own.get_node_or_null(NodePath(c[0])) == n:
				var to := own.get_node_or_null(NodePath(c[2]))
				if to:
					out.append([c[1], to, c[3], own == root()])
	return out


func disconnect_signal(from: Node, signal_name: String, to: Node, method: String) -> void:
	var r := root()
	var conns: Array = r.get_meta(META_CONNS, []).duplicate()
	for i in range(conns.size() - 1, -1, -1):
		var c: Array = conns[i]
		if c[1] == signal_name and c[3] == method and r.get_node_or_null(NodePath(c[0])) == from and r.get_node_or_null(NodePath(c[2])) == to:
			_push_undo()
			conns.remove_at(i)
	r.set_meta(META_CONNS, conns)
	_tabs[_cur].dirty = true
	_changed()


## Groups set in the editor (stored in meta so get_nodes_in_group() during play only sees running nodes).
func groups_of(n: Node) -> PackedStringArray:
	return PackedStringArray(n.get_meta(META_GROUPS, []))


func add_group(n: Node, g: String) -> void:
	var gs := groups_of(n)
	if not gs.has(g):
		gs.append(g)
		n.set_meta(META_GROUPS, gs)


func remove_group(n: Node, g: String) -> void:
	var gs := groups_of(n)
	var i := gs.find(g)
	if i >= 0:
		gs.remove_at(i)
		if gs.is_empty():
			n.remove_meta(META_GROUPS)
		else:
			n.set_meta(META_GROUPS, gs)


func asset_files() -> PackedStringArray:
	return Sandbox.asset_files()


func load_asset(path: String) -> Resource:
	var f := path.trim_prefix("res://").get_file()
	var real := ASSET_DIR + f
	if ResourceLoader.exists(real):
		return load(real)
	_out_error("File not found: res://" + f)
	return null


func is_texture_file(f: String) -> bool:
	return f.get_extension().to_lower() in TEX_EXT


func is_audio_file(f: String) -> bool:
	return f.get_extension().to_lower() in AUDIO_EXT


func available_types() -> Array:
	if not free_mode:
		return TYPES_2D + TYPES_3D
	var out := []
	for c in ClassDB.get_inheriters_from_class("Node"):
		if ClassDB.can_instantiate(c) and ClassDB.is_class_enabled(c) and not c.begins_with("Editor") \
				and not c.begins_with("_") and not c.contains("OpenXR") and not c.begins_with("XR"):
			out.append(c)
	out.append("Node")
	return out


func key_event(key: String) -> InputEventKey:
	var code := OS.find_keycode_from_string(key)
	if code == KEY_NONE:
		match key.to_lower():
			"spacebar":
				code = KEY_SPACE
			"return":
				code = KEY_ENTER
			"esc":
				code = KEY_ESCAPE
	if code == KEY_NONE:
		_out_error("Unknown key \"%s\"." % key)
		return null
	var ev := InputEventKey.new()
	ev.keycode = code
	return ev


func remove_input_action(a: String) -> void:
	if InputMap.has_action(a):
		InputMap.erase_action(a)
	var i := _actions.find(a)
	if i >= 0:
		_actions.remove_at(i)
	_changed()


## Sets a property the way the Inspector does (supports pseudo-props; records undo + instance overrides).
func apply_prop(n: Node, prop: String, value, undo_key := "") -> void:
	if not is_instance_valid(n):
		return
	_push_undo(undo_key)
	_set_prop_raw(n, prop, value)
	var ir := _instance_root_of(n)
	if ir:
		var ov: Dictionary = ir.get_meta(META_OVERRIDES, {}).duplicate()
		var key := str(ir.get_path_to(n))
		var d: Dictionary = ov.get(key, {}).duplicate()
		d[prop] = value
		ov[key] = d
		ir.set_meta(META_OVERRIDES, ov)
	_tabs[_cur].dirty = true
	_changed()


func select_node(n: Node) -> void:
	_select_node(n)


func open_script(path: String) -> void:
	if not scripts.has(path):
		return
	script_editor.open(path)
	set_workspace("Script")


func set_workspace(ws: String) -> void:
	workspace = ws
	if _vp2d_box == null:
		return
	_vp2d_box.visible = ws == "2D"
	_vp3d_box.visible = ws == "3D"
	script_editor.visible = ws == "Script"
	for k in _ws_buttons:
		_ws_buttons[k].button_pressed = k == ws


func undo() -> void:
	var t: Dictionary = _tabs[_cur]
	if t.undo.is_empty():
		return
	var snap: Dictionary = t.undo.pop_back()
	t.redo.append(_snapshot())
	_restore(snap)


func redo() -> void:
	var t: Dictionary = _tabs[_cur]
	if t.redo.is_empty():
		return
	var snap: Dictionary = t.redo.pop_back()
	t.undo.append(_snapshot())
	_restore(snap)


func duplicate_node(n: Node) -> Node:
	if n == null or n == root() or _is_inner(n):
		return null
	_push_undo()
	var c := _clone(n)
	c.name = _unique_child_name(n.get_parent(), n.name)
	n.get_parent().add_child(c)
	n.get_parent().move_child(c, n.get_index() + 1)
	_prepare_edit_node(c)
	_select_node(c)
	_after_struct_change()
	return c


func move_node_to(n: Node, parent: Node, index: int) -> void:
	if n == null or parent == null or n == root() or n == parent or n.is_ancestor_of(parent) or _is_inner(n):
		return
	_push_undo()
	var snap := _conns_snapshot()
	if n.get_parent() != parent:
		var nm := _unique_child_name(parent, n.name, n)
		n.reparent(parent, true)
		n.name = nm
	if index >= 0:
		parent.move_child(n, clampi(index if index <= n.get_index() else index - 1, 0, parent.get_child_count() - 1))
	_conns_restore(snap)
	_after_struct_change()


func save_branch_as_scene(n: Node, file: String) -> void:
	if n == null or n == root() or _is_inner(n):
		return
	file = _norm_scene(file)
	if _saved.has(file):
		_out_error("res://%s already exists." % file)
		return
	_push_undo()
	var branch := _clone(n)
	for d in _all_nodes(branch):
		d.remove_meta(META_OVERRIDES)
	branch.remove_meta(META_INSTANCE)
	branch.remove_meta(META_INNER)
	_saved[file] = branch
	var p := n.get_parent()
	var idx := n.get_index()
	var snap := _conns_snapshot()
	var inst := _make_instance(file)
	inst.name = n.name
	p.remove_child(n)
	n.queue_free()
	p.add_child(inst)
	p.move_child(inst, idx)
	_prepare_edit_node(inst)
	_conns_restore(snap)
	_selected = inst
	_register_all_scenes({})
	_after_struct_change()

#endregion


#region ===== Model internals =====

func _new_tab_data(r: Node, file: String) -> Dictionary:
	return {"root": r, "file": file, "dirty": false, "undo": [], "redo": []}


func _free_tab(t: Dictionary) -> void:
	if is_instance_valid(t.root):
		if t.root.get_parent():
			t.root.get_parent().remove_child(t.root)
		t.root.free()
	for s in t.undo + t.redo:
		if is_instance_valid(s.root):
			s.root.free()


func _find_in(r: Node, p: String) -> Node:
	p = p.strip_edges()
	if p == "" or p == "." or p == str(r.name):
		return r
	var n := r.get_node_or_null(NodePath(p))
	if n == null and p.begins_with(str(r.name) + "/"):
		n = r.get_node_or_null(NodePath(p.substr(str(r.name).length() + 1)))
	if n != null:
		return n
	var parts := p.split("/", false)
	if not parts.is_empty():
		n = _find_loose(r, parts, 0)
		if n == null and is_named(r, parts[0]):
			n = _find_loose(r, parts, 1)
	return n


## Path lookup that matches each part with is_named (exact lookups failed).
func _find_loose(at: Node, parts: PackedStringArray, i: int) -> Node:
	if i == parts.size():
		return at
	for c in at.get_children():
		if is_named(c, parts[i]):
			var hit := _find_loose(c, parts, i + 1)
			if hit:
				return hit
	return null


func _all_nodes(n: Node) -> Array[Node]:
	var out: Array[Node] = [n]
	var i := 0
	while i < out.size():
		out.append_array(out[i].get_children())
		i += 1
	return out


func _api_error(msg: String) -> Node:
	push_warning("EditorSim: " + msg)
	_out_error(msg)
	return null


func _norm_scene(f: String) -> String:
	var s := f.strip_edges().trim_prefix("res://")
	if not s.ends_with(".tscn"):
		s += ".tscn"
	return s


func _snake(s: String) -> String:
	return s.to_snake_case().replace(" ", "_")


func _script_base(type: String) -> String:
	return type if ClassDB.class_exists(type) else "Node"


func _unique_script_path(stem: String) -> String:
	var p := "res://%s.gd" % stem
	var i := 2
	while scripts.has(p):
		p = "res://%s_%d.gd" % [stem, i]
		i += 1
	return p


func _unique_child_name(parent: Node, base: String, except: Node = null) -> String:
	base = base.validate_node_name()
	var taken := func(nm: String) -> bool:
		var c := parent.get_node_or_null(NodePath(nm))
		return c != null and c != except
	if not taken.call(base):
		return base
	var stem := base
	var num := 2
	var re := RegEx.create_from_string("^(.*?)(\\d+)$")
	var m := re.search(base)
	if m and m.get_string(1) != "":
		stem = m.get_string(1)
		num = m.get_string(2).to_int() + 1
	while taken.call(stem + str(num)):
		num += 1
	return stem + str(num)


func _create_node(type: String) -> Node:
	if not ClassDB.class_exists(type) or not ClassDB.can_instantiate(type) or not ClassDB.is_parent_class(type, "Node"):
		_api_error("Unknown node type \"%s\"." % type)
		return null
	var n: Node = ClassDB.instantiate(type)
	n.name = type
	if n is Timer:
		n.set_meta(META_AUTOSTART, false)
	# Editor-like defaults
	if n is ColorRect:
		n.size = Vector2(64, 64)
	if n is WorldEnvironment:
		n.environment = _default_environment()
	elif n is DirectionalLight3D:
		n.rotation_degrees = Vector3(-50, -30, 0)
		n.shadow_enabled = true
	elif n is Label3D:
		n.text = "Label3D"
	elif n is Camera3D:
		n.position = Vector3(0, 2, 6)
	return n


func _default_environment() -> Environment:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#3d7fc7")
	sky_mat.sky_horizon_color = Color("#a9c6e8")
	sky_mat.ground_horizon_color = Color("#a9c6e8")
	sky_mat.ground_bottom_color = Color("#3b3f47")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	return env


func _signal_params(sig: Dictionary) -> String:
	var parts := PackedStringArray()
	for a in sig.get("args", []):
		var t: String = a.get("class_name", "")
		if t == "" and a.get("type", TYPE_NIL) != TYPE_NIL:
			t = type_string(a.type)
		parts.append(a.name + (": " + t if t != "" else ""))
	return ", ".join(parts)


func _wants_3d(r: Node) -> bool:
	if r is Node3D:
		return true
	if r is CanvasItem:
		return false
	var has3 := false
	for n in _all_nodes(r):
		if n is CanvasItem:
			return false
		if n is Node3D:
			has3 = true
	return has3


## Applies any property incl. the contract's pseudo-props.
func _set_prop_raw(n: Node, prop: String, value) -> void:
	match prop:
		"shape":
			if value is Shape2D or value is Shape3D or value == null:
				n.set("shape", value)
			else:
				n.set("shape", _new_shape(n, str(value)))
			return
		"shape_size":
			var s = n.get("shape")
			if n is CollisionShape3D:
				if not (s is BoxShape3D):
					s = BoxShape3D.new()
					n.shape = s
				s.size = value
			else:
				if not (s is RectangleShape2D):
					s = RectangleShape2D.new()
					n.set("shape", s)
				s.size = value
			return
		"shape_radius":
			var s = n.get("shape")
			if s == null or not ("radius" in s):
				s = SphereShape3D.new() if n is CollisionShape3D else CircleShape2D.new()
				n.set("shape", s)
			s.radius = value
			return
		"shape_height":
			var s = n.get("shape")
			if s == null or not ("height" in s):
				s = CapsuleShape3D.new() if n is CollisionShape3D else CapsuleShape2D.new()
				n.set("shape", s)
			s.height = value
			return
		"mesh":
			if value is Mesh or value == null:
				n.set("mesh", value)
			else:
				n.set("mesh", _new_mesh(str(value)))
			return
		"mesh_size":
			var m = n.get("mesh")
			if m == null:
				m = BoxMesh.new()
				n.set("mesh", m)
			_apply_mesh_size(m, value)
			return
		"color":
			if n is ColorRect or n is CPUParticles2D:
				n.set("color", value)
			elif n is MeshInstance3D:
				var mat := StandardMaterial3D.new()
				mat.albedo_color = value
				n.material_override = mat
			elif n is CSGShape3D:
				var mat := StandardMaterial3D.new()
				mat.albedo_color = value
				n.material = mat
			elif n is Label or n is Button:
				n.add_theme_color_override("font_color", value)
			elif n is Light3D:
				n.light_color = value
			elif n is CanvasItem:
				n.modulate = value
			return
		"font_size":
			if n is Control:
				n.add_theme_font_size_override("font_size", int(value))
				return
		"font_color":
			if n is Control:
				n.add_theme_color_override("font_color", value)
				return
		"texture", "stream", "texture_normal":
			if value is String:
				value = load_asset(value) if value != "" else null
		"groups":
			for g in value:
				add_group(n, g)
			return
		"autostart":
			if n is Timer:
				n.set_meta(META_AUTOSTART, bool(value))
	if value is String and n.get(prop) is Resource and (value as String).begins_with("res://"):
		value = load_asset(value)
	if prop.contains(":"):
		n.set_indexed(NodePath(prop), value)
	else:
		n.set(prop, value)


func _new_shape(n: Node, kind: String) -> Resource:
	var k := kind.to_lower()
	if n is CollisionShape3D:
		match k:
			"sphere", "circle":
				return SphereShape3D.new()
			"capsule":
				return CapsuleShape3D.new()
			"cylinder":
				return CylinderShape3D.new()
			"plane", "world_boundary":
				return WorldBoundaryShape3D.new()
			_:
				return BoxShape3D.new()
	match k:
		"circle", "sphere":
			return CircleShape2D.new()
		"capsule":
			return CapsuleShape2D.new()
		"segment", "line":
			return SegmentShape2D.new()
		_:
			return RectangleShape2D.new()


func _new_mesh(kind: String) -> Mesh:
	match kind.to_lower():
		"sphere":
			return SphereMesh.new()
		"cylinder":
			return CylinderMesh.new()
		"capsule":
			return CapsuleMesh.new()
		"plane":
			return PlaneMesh.new()
		"prism":
			return PrismMesh.new()
		"torus":
			return TorusMesh.new()
	return BoxMesh.new()


func _apply_mesh_size(m: Mesh, v: Vector3) -> void:
	if m is BoxMesh:
		m.size = v
	elif m is PlaneMesh:
		m.size = Vector2(v.x, v.z)
	elif m is SphereMesh:
		m.radius = v.x / 2.0
		m.height = v.y
	elif m is CapsuleMesh:
		m.radius = v.x / 2.0
		m.height = v.y
	elif m is CylinderMesh:
		m.top_radius = v.x / 2.0
		m.bottom_radius = v.x / 2.0
		m.height = v.y
	elif m is PrismMesh:
		m.size = v


## Deep-enough copy: duplicates nodes + mutable sub-resources (shapes, meshes, materials, environments).
func _clone(n: Node) -> Node:
	var c := n.duplicate(Node.DUPLICATE_GROUPS)
	for d in _all_nodes(c):
		for p in ["shape", "mesh", "material_override", "material", "environment"]:
			if p in d:
				var r = d.get(p)
				if r is Resource and (r as Resource).resource_path == "":
					d.set(p, (r as Resource).duplicate(true))
	return c


func _make_instance(file: String) -> Node:
	var n := _clone(_saved[file])
	n.set_meta(META_INSTANCE, file)
	n.remove_meta(META_INNER)
	for d in _all_nodes(n):
		if d != n:
			d.set_meta(META_INNER, true)
	return n


func _is_inner(n: Node) -> bool:
	return n.get_meta(META_INNER, false)


## The instanced-scene root that owns n's properties (n itself if it is an instance root), or null.
func _instance_root_of(n: Node) -> Node:
	var r := root()
	var cur := n
	while cur and cur != r:
		if cur.has_meta(META_INSTANCE):
			return cur
		cur = cur.get_parent()
	return null


## Scene roots whose connection lists may mention n: the current root + instance roots above n.
func _conn_owners_for(n: Node) -> Array:
	var r := root()
	var out := [r]
	var cur := n
	while cur and cur != r:
		if cur.has_meta(META_INSTANCE):
			out.append(cur)
		cur = cur.get_parent()
	return out


func _instance_depends_on(file: String, target: String) -> bool:
	if file == "" or target == "":
		return false
	if file == target:
		return true
	if not _saved.has(file):
		return false
	for n in _all_nodes(_saved[file]):
		var f: String = n.get_meta(META_INSTANCE, "")
		if f != "" and f != file and _instance_depends_on(f, target):
			return true
	return false


func _conns_snapshot() -> Array:
	var r := root()
	var out := []
	if r == null:
		return out
	for c in r.get_meta(META_CONNS, []):
		out.append([r.get_node_or_null(NodePath(c[0])), c[1], r.get_node_or_null(NodePath(c[2])), c[3]])
	return out


func _conns_restore(snap: Array) -> void:
	var r := root()
	if r == null:
		return
	var conns := []
	for c in snap:
		var a: Node = c[0]
		var b: Node = c[2]
		if is_instance_valid(a) and is_instance_valid(b) and (a == r or r.is_ancestor_of(a)) and (b == r or r.is_ancestor_of(b)):
			conns.append([str(r.get_path_to(a)), c[1], str(r.get_path_to(b)), c[3]])
	if conns.is_empty():
		r.remove_meta(META_CONNS)
	else:
		r.set_meta(META_CONNS, conns)


## Re-creates every instance of `file` (in open tabs and saved scenes) from its saved version.
func _refresh_instances(file: String) -> void:
	var roots := []
	for t in _tabs:
		if is_instance_valid(t.root):
			roots.append(t.root)
	for f in _saved:
		if f != file:
			roots.append(_saved[f])
	for r in roots:
		var found := []
		for n in _all_nodes(r):
			if n != r and n.get_meta(META_INSTANCE, "") == file:
				found.append(n)
		for old in found:
			if not is_instance_valid(old) or old.get_parent() == null:
				continue
			_replace_instance(old, file)


func _replace_instance(old: Node, file: String) -> void:
	var p := old.get_parent()
	if p == null:
		return
	var inst := _make_instance(file)
	inst.name = old.name
	var ov: Dictionary = old.get_meta(META_OVERRIDES, {})
	for key in ov:
		var target := inst.get_node_or_null(NodePath(key))
		if target:
			for prop in ov[key]:
				_set_prop_raw(target, prop, ov[key][prop])
	if not ov.is_empty():
		inst.set_meta(META_OVERRIDES, ov)
	if old.has_meta(META_INNER):
		inst.set_meta(META_INNER, true)
	for k in [META_SCRIPT]:
		if old.has_meta(k) and not inst.has_meta(k):
			inst.set_meta(k, old.get_meta(k))
	# keep children the outer scene added
	for c in old.get_children():
		if not c.get_meta(META_INNER, false):
			old.remove_child(c)
			inst.add_child(c)
	var idx := old.get_index()
	var was_sel := _selected == old
	p.remove_child(old)
	p.add_child(inst)
	p.move_child(inst, idx)
	old.queue_free()
	if inst.is_inside_tree():
		_prepare_edit_node(inst)
	if was_sel:
		_selected = inst


func _build_saved(file: String, specs: Dictionary, building: Dictionary) -> void:
	if _saved.has(file) or building.has(file):
		return
	var spec = null
	for k in specs:
		if _norm_scene(k) == file:
			spec = specs[k]
	if spec == null:
		return
	building[file] = true
	var r := _build_spec(spec, specs, building)
	if r:
		_saved[file] = r
		for n in _all_nodes(r):
			_prepare_edit_node(n)


func _build_spec(spec: Dictionary, specs: Dictionary, building: Dictionary) -> Node:
	var n: Node
	if spec.has("instance"):
		var f := _norm_scene(spec.instance)
		_build_saved(f, specs, building)
		if not _saved.has(f):
			_api_error("Preset: scene %s not found." % f)
			return null
		n = _make_instance(f)
		if spec.has("name"):
			n.name = spec.name
		var ov := {}
		for p in spec.get("props", {}):
			_set_prop_raw(n, p, spec.props[p])
			ov[p] = spec.props[p]
		if not ov.is_empty():
			n.set_meta(META_OVERRIDES, {".": ov})
	else:
		n = _create_node(spec.get("type", "Node"))
		if n == null:
			return null
		n.name = spec.get("name", spec.get("type", "Node"))
		for p in spec.get("props", {}):
			_set_prop_raw(n, p, spec.props[p])
		if spec.has("script"):
			var file := _unique_script_path(_snake(n.name))
			var src: String = spec.script
			scripts[file] = src.strip_edges() + "\n"
			n.set_meta(META_SCRIPT, file)
	for g in spec.get("groups", []):
		add_group(n, g)
	for c in spec.get("children", []):
		var cn := _build_spec(c, specs, building)
		if cn:
			cn.name = _unique_child_name(n, cn.name)
			n.add_child(cn)
	return n


## Edit nodes sit in the real SceneTree but must behave like Godot's (non-running) edited scene.
func _prepare_edit_node(n: Node) -> void:
	for d in _all_nodes(n):
		if d is CanvasLayer and not d.has_meta(META_FOLLOW):
			d.set_meta(META_FOLLOW, d.follow_viewport_enabled)
			d.follow_viewport_enabled = true
		elif d is Timer:
			# Timer clears `autostart` when it enters the tree; keep the real value in meta.
			if d.has_meta(META_AUTOSTART):
				d.autostart = d.get_meta(META_AUTOSTART)
			else:
				d.set_meta(META_AUTOSTART, d.autostart)


func _select_node(n: Node) -> void:
	if n != null and not is_instance_valid(n):
		n = null
	if n and _is_inner(n):
		var ir := _instance_root_of(n)
		while ir and _is_inner(ir):
			ir = _instance_root_of(ir.get_parent())
		if ir:
			n = ir
	if n == _selected:
		return
	_selected = n
	_changed()


func _after_struct_change() -> void:
	_tabs[_cur].dirty = true
	_mount()
	_changed()


func _snapshot() -> Dictionary:
	var r := root()
	var sel := ""
	if r and is_instance_valid(_selected) and (_selected == r or r.is_ancestor_of(_selected)):
		sel = str(r.get_path_to(_selected))
	return {"root": _clone(r) if r else null, "sel": sel}


func _push_undo(key := "") -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if key != "" and key == _undo_key and now - _undo_time < 1.5:
		_undo_time = now
		return
	_undo_key = key
	_undo_time = now
	var t: Dictionary = _tabs[_cur]
	t.undo.append(_snapshot())
	if t.undo.size() > 40:
		var old: Dictionary = t.undo.pop_front()
		if is_instance_valid(old.root):
			old.root.free()
	for s in t.redo:
		if is_instance_valid(s.root):
			s.root.free()
	t.redo.clear()


func _restore(snap: Dictionary) -> void:
	var t: Dictionary = _tabs[_cur]
	var old: Node = t.root
	if is_instance_valid(old):
		if old.get_parent():
			old.get_parent().remove_child(old)
		old.queue_free()
	t.root = snap.root
	t.dirty = true
	_undo_key = ""
	_mount()
	var r := root()
	_selected = r.get_node_or_null(NodePath(snap.sel)) if r and snap.sel != "" else r
	_changed()


func _switch_tab(i: int) -> void:
	if i == _cur or i < 0 or i >= _tabs.size():
		return
	_cur = i
	_selected = null
	_mount()
	_auto_workspace()
	_changed()


func _close_tab(i: int) -> void:
	_free_tab(_tabs[i])
	_tabs.remove_at(i)
	if _tabs.is_empty():
		_tabs.append(_new_tab_data(null, ""))
	_cur = clampi(_cur if i > _cur else _cur - 1, 0, _tabs.size() - 1)
	_selected = null
	_mount()
	_auto_workspace()
	_changed()


## Puts the current tab's root into the 2D or 3D edit holder (others are kept out of the tree).
func _mount() -> void:
	if vp2d == null:
		return
	for t in _tabs:
		var r: Node = t.root
		if is_instance_valid(r) and r.get_parent() and t != _tabs[_cur]:
			r.get_parent().remove_child(r)
	var r := root()
	if r == null:
		return
	var holder: Node = vp3d.holder if _wants_3d(r) else vp2d.holder
	if r.get_parent() != holder:
		if r.get_parent():
			r.get_parent().remove_child(r)
		holder.add_child(r)
		_prepare_edit_node(r)


func _auto_workspace(force := false) -> void:
	if workspace == "Script" and not force:
		return
	set_workspace("3D" if is_3d_scene() else "2D")


func _changed() -> void:
	var r := root()
	if r:
		_prepare_edit_node(r)
	_ui_dirty = true
	changed.emit()

#endregion


#region ===== Play =====

func _compile_script(path: String, cache: Dictionary) -> Dictionary:
	if not cache.has(path):
		cache[path] = CodeRunner.compile(scripts.get(path, ""))
	return cache[path]


func _build_play_copy(src_root: Node, cache: Dictionary, errs: Array) -> Node:
	var copy := _clone(src_root)
	var bad := {}
	for n in _all_nodes(copy):
		if n is CanvasLayer and n.has_meta(META_FOLLOW):
			n.follow_viewport_enabled = n.get_meta(META_FOLLOW)
		if n is Timer and n.has_meta(META_AUTOSTART):
			n.autostart = n.get_meta(META_AUTOSTART)
		for g in n.get_meta(META_GROUPS, []):
			n.add_to_group(g, true)
		var sp := String(n.get_meta(META_SCRIPT, ""))
		if sp == "":
			continue
		var res := _compile_script(sp, cache)
		if not res.ok:
			if not bad.has(sp):
				bad[sp] = true
				for e in res.errors:
					errs.append({"script": sp, "line": e.line, "msg": e.msg})
			continue
		var base: String = res.script.get_instance_base_type()
		if not ClassDB.is_parent_class(n.get_class(), base):
			errs.append({"script": sp, "line": 1, "msg": "Script inherits from native type '%s', so it can't be assigned to an object of type: '%s' (node \"%s\")." % [base, n.get_class(), n.name]})
			continue
		n.set_script(res.script)
	if not errs.is_empty():
		return copy
	for n in _all_nodes(copy):
		for c in n.get_meta(META_CONNS, []):
			var from := n.get_node_or_null(NodePath(c[0]))
			var to := n.get_node_or_null(NodePath(c[2]))
			if from == null or to == null:
				continue
			if not to.has_method(c[3]):
				_out_error("Connection error: method \"%s\" not found in the script of \"%s\" (signal %s from \"%s\")." % [c[3], to.name, c[1], from.name])
				continue
			if from.has_signal(c[1]) and not from.is_connected(c[1], Callable(to, c[3])):
				from.connect(c[1], Callable(to, c[3]), CONNECT_PERSIST)
	return copy


func _register_all_scenes(cache: Dictionary) -> void:
	# Placeholders first, so scripts that preload another scene while attaching find it whatever the order.
	Sandbox.scenes.clear()
	for f in _saved:
		Sandbox.scenes[f] = PackedScene.new()
	for f in _saved:
		var errs := []
		var copy := _build_play_copy(_saved[f], cache, errs)
		if errs.is_empty():
			for n in _all_nodes(copy):
				if n != copy:
					n.owner = copy
			if Sandbox.scenes[f].pack(copy) != OK:
				Sandbox.scenes.erase(f)
		else:
			Sandbox.scenes.erase(f)
		copy.free()


func _drain_output() -> void:
	if CodeRunner.capture and CodeRunner.capture.active:
		_emit_output(CodeRunner.drain())


func _emit_output(got: Dictionary) -> void:
	for l in got.get("lines", []):
		output.append(l)
		_out_print(l)
		output_line.emit(l, false)
	for e in got.get("errors", []):
		_report_error(e)


func _report_error(e: Dictionary) -> void:
	var where := ""
	if e.get("script", "") != "":
		where = "%s:%d - " % [e.script, e.line] if e.get("line", -1) > 0 else e.script + " - "
	elif e.get("line", -1) > 0:
		where = "Line %d - " % e.line
	var text := "ERROR: " + where + String(e.msg)
	_out_error(text, CodeRunner.friendly(e.msg))
	output_line.emit(text, true)


func _layout_game_window() -> void:
	if not _game_window.visible:
		return
	# Fill most of the center column (viewport + Output), 16:9, like a real game window.
	var area := Rect2(_center_col.global_position - _play_layer.global_position, _center_col.size)
	var avail := area.size - Vector2(24, 60)
	var s := clampf(minf(avail.x / GAME_SIZE.x, avail.y / GAME_SIZE.y), 0.2, 1.0)
	var gsize := (GAME_SIZE * s).floor()
	# Render the game at the pixels it covers on screen (HiDPI), capped at 2x; it keeps GAME_SIZE units.
	var px := (get_viewport().get_final_transform() * _game_area.get_global_transform_with_canvas()).get_scale().x
	var vp_px := Vector2i((GAME_SIZE * clampf(s * px, 1.0, 2.0)).round())
	if _game_area.custom_minimum_size != gsize or _play_vp.size != vp_px:
		_game_area.custom_minimum_size = gsize
		_play_vp.size = vp_px
		_game_container.size = Vector2(vp_px)
		_game_container.scale = Vector2(s, s) * (GAME_SIZE.x / vp_px.x)
		_game_window.size = Vector2.ZERO
		_game_window.reset_size()
	var pos := area.position + (area.size - _game_window.size) / 2.0 + _game_offset
	pos = pos.clamp(Vector2.ZERO, (_play_layer.size - _game_window.size).max(Vector2.ZERO))
	_game_window.position = pos.floor()

#endregion


#region ===== Output =====

func _out_print(text: String) -> void:
	if _out_rtl == null:
		return
	_out_rtl.push_color(EsTheme.FONT)
	_out_rtl.add_text(text)
	_out_rtl.pop()
	_out_rtl.newline()


func _out_info(text: String) -> void:
	if _out_rtl == null:
		return
	_out_rtl.push_color(EsTheme.FONT_DIM)
	_out_rtl.add_text(text)
	_out_rtl.pop()
	_out_rtl.newline()


func _out_error(text: String, hint := "") -> void:
	if _out_rtl == null:
		return
	_out_rtl.push_color(EsTheme.ERROR)
	_out_rtl.add_image(EsIcons.get_icon("Error"), 14, 14)
	_out_rtl.add_text(" " + text)
	_out_rtl.pop()
	_out_rtl.newline()
	if hint != "":
		_out_rtl.push_color(Color("#ffd166"))
		_out_rtl.add_text("    💡 ")
		_out_rtl.pop()
		_out_rtl.append_text("[color=#e8d9a8]" + hint + "[/color]")
		_out_rtl.newline()

#endregion


#region ===== Frame loop =====

func _process(delta: float) -> void:
	if is_playing:
		play_time += delta
		_drain_output()
		_layout_game_window()
	if _ui_dirty:
		_ui_dirty = false
		_refresh_ui()


func _refresh_ui() -> void:
	_mount()
	_refresh_tabs()
	_rebuild_scene_tree()
	_rebuild_fs()
	inspector.refresh()
	node_dock.refresh()
	script_editor.refresh_list()
	vp2d.queue_redraw_all()
	vp3d.refresh()
	_play_btn.disabled = false
	_stop_btn.disabled = not is_playing
	_play_btn.modulate = Color("#8ec3ef") if is_playing else Color.WHITE


func _shortcut_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not (event is InputEventKey) or not event.pressed:
		return
	var k := event as InputEventKey
	if not _dialogs.is_empty():
		if k.keycode == KEY_ESCAPE:
			_close_dialog(_dialogs.back())
			accept_event()
		return
	var cmd := k.is_command_or_control_pressed()
	match k.keycode:
		KEY_F5, KEY_F6:
			play()
		KEY_F8:
			stop()
		KEY_S when cmd:
			if workspace == "Script":
				script_editor.flash_saved()
			_save_current_ui()
		KEY_Z when cmd and not k.shift_pressed:
			undo()
		KEY_Z when cmd and k.shift_pressed:
			redo()
		KEY_Y when cmd:
			redo()
		KEY_A when cmd:
			_open_create_dialog(false)
		KEY_D when cmd:
			duplicate_node(selected())
		KEY_N when cmd:
			_ui_new_scene()
		_:
			return
	get_viewport().set_input_as_handled()

#endregion


#region ===== UI construction =====

func _build_ui() -> void:
	_bg = Panel.new()
	_bg.add_theme_stylebox_override("panel", EsTheme.sb(EsTheme.DARK3, 0, 0.0))
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	var main := VBoxContainer.new()
	main.set_anchors_preset(Control.PRESET_FULL_RECT)
	main.offset_left = 4
	main.offset_right = -4
	main.offset_top = 2
	main.offset_bottom = -2
	main.add_theme_constant_override("separation", 3)
	add_child(main)

	main.add_child(_build_top_bar())

	var body := HSplitContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(body)

	# Left docks
	var left := VSplitContainer.new()
	left.custom_minimum_size.x = 230
	left.size_flags_horizontal = Control.SIZE_FILL
	body.add_child(left)
	var scene_tabs := _dock_tabs()
	scene_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(scene_tabs)
	var scene_dock := _build_scene_dock()
	scene_dock.name = "Scene"
	scene_tabs.add_child(scene_dock)
	var imp := Label.new()
	imp.name = "Import"
	imp.text = "Select a resource file in the\nFileSystem to edit import settings."
	imp.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	imp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	imp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scene_tabs.add_child(imp)
	var fs_tabs := _dock_tabs()
	fs_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(fs_tabs)
	var fs := _build_filesystem()
	fs.name = "FileSystem"
	fs_tabs.add_child(fs)

	var rest := HSplitContainer.new()
	rest.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(rest)

	# Center
	var center := VSplitContainer.new()
	_center_col = center
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rest.add_child(center)
	var center_top := VBoxContainer.new()
	center_top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_top.add_theme_constant_override("separation", 0)
	center.add_child(center_top)
	center_top.add_child(_build_scene_tabbar())
	_main_screen = Control.new()
	_main_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_main_screen.clip_contents = true
	center_top.add_child(_main_screen)

	_vp2d_box = VBoxContainer.new()
	_vp2d_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vp2d_box.add_theme_constant_override("separation", 0)
	_main_screen.add_child(_vp2d_box)
	vp2d = EsViewport2D.new()
	vp2d.ed = self
	_vp2d_box.add_child(vp2d.build_toolbar())
	vp2d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_vp2d_box.add_child(vp2d)

	_vp3d_box = VBoxContainer.new()
	_vp3d_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vp3d_box.add_theme_constant_override("separation", 0)
	_vp3d_box.visible = false
	_main_screen.add_child(_vp3d_box)
	vp3d = EsViewport3D.new()
	vp3d.ed = self
	_vp3d_box.add_child(vp3d.build_toolbar())
	vp3d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_vp3d_box.add_child(vp3d)

	script_editor = EsScriptEditor.new()
	script_editor.ed = self
	script_editor.set_anchors_preset(Control.PRESET_FULL_RECT)
	script_editor.visible = false
	_main_screen.add_child(script_editor)

	_build_game_window()

	_bottom_panel = _build_output()
	center.add_child(_bottom_panel)

	# Right docks
	_right_tabs = _dock_tabs()
	_right_tabs.custom_minimum_size.x = 280
	_right_tabs.size_flags_horizontal = Control.SIZE_FILL
	rest.add_child(_right_tabs)
	inspector = EsInspector.new()
	inspector.ed = self
	inspector.name = "Inspector"
	_right_tabs.add_child(inspector)
	node_dock = EsNodeDock.new()
	node_dock.ed = self
	node_dock.name = "Node"
	_right_tabs.add_child(node_dock)

	# status bar
	var status := HBoxContainer.new()
	main.add_child(status)
	var out_toggle := Button.new()
	out_toggle.text = "Output"
	out_toggle.theme_type_variation = "FlatButton"
	out_toggle.toggle_mode = true
	out_toggle.button_pressed = true
	out_toggle.toggled.connect(func(on: bool) -> void: _bottom_panel.visible = on)
	status.add_child(out_toggle)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.add_child(sp)
	var ver := Label.new()
	ver.text = "4.7.stable"
	ver.add_theme_color_override("font_color", EsTheme.FONT_DIS)
	ver.add_theme_font_size_override("font_size", 12)
	status.add_child(ver)

	_dialog_layer = Control.new()
	_dialog_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialog_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dialog_layer)

	_preview_player = AudioStreamPlayer.new()
	add_child(_preview_player)


func _dock_tabs() -> TabContainer:
	var t := TabContainer.new()
	t.drag_to_rearrange_enabled = false
	t.add_theme_font_size_override("font_size", 14)
	return t


func _icon_button(icon: String, tip: String, cb: Callable, toggle := false) -> Button:
	var b := Button.new()
	b.icon = EsIcons.get_icon(icon)
	b.tooltip_text = tip
	b.theme_type_variation = "FlatButton"
	b.toggle_mode = toggle
	b.focus_mode = Control.FOCUS_NONE
	if toggle:
		b.toggled.connect(func(_on: bool) -> void: cb.call())
	else:
		b.pressed.connect(cb)
	return b


func _build_top_bar() -> Control:
	var bar := HBoxContainer.new()
	bar.custom_minimum_size.y = 32
	_menu_bar = bar
	var logo := TextureRect.new()
	logo.texture = EsIcons.get_icon("Godot")
	logo.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	logo.custom_minimum_size = Vector2(24, 24)
	bar.add_child(logo)

	var scene_m := _menu("Scene", [["New Scene", "Ctrl+N"], ["Open Scene...", ""], ["-", ""], ["Save Scene", "Ctrl+S"],
		["Save Scene As...", ""], ["-", ""], ["Close Scene", ""], ["-", ""], ["Undo", "Ctrl+Z"], ["Redo", "Ctrl+Shift+Z"]])
	scene_m.get_popup().id_pressed.connect(_on_scene_main_menu)
	bar.add_child(scene_m)
	var proj := _menu("Project", [["Project Settings...", ""], ["-", ""], ["Reload Current Project", ""]])
	proj.get_popup().id_pressed.connect(func(id: int) -> void:
		if id == 0:
			_open_project_settings(1))
	bar.add_child(proj)
	var dbg := _menu("Debug", [["Visible Collision Shapes", ""]])
	dbg.get_popup().set_item_as_checkable(0, true)
	dbg.get_popup().id_pressed.connect(func(_id: int) -> void:
		_debug_collisions = not _debug_collisions
		dbg.get_popup().set_item_checked(0, _debug_collisions))
	bar.add_child(dbg)
	var edm := _menu("Editor", [["Editor Settings...", ""], ["Toggle Fullscreen", ""]])
	edm.get_popup().set_item_disabled(0, true)
	edm.get_popup().set_item_disabled(1, true)
	bar.add_child(edm)
	var help := _menu("Help", [["Search Help...", ""], ["About Godot...", ""]])
	help.get_popup().set_item_disabled(0, true)
	help.get_popup().id_pressed.connect(func(id: int) -> void:
		if id == 1:
			var l := Label.new()
			l.text = "Godot Engine 4 editor — practice edition.\nEverything you learn here works in the real Godot!"
			_dialog("About Godot", l, "OK", func() -> bool: return true, Vector2(380, 120)))
	bar.add_child(help)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(sp)
	for ws in [["2D", "Node2D"], ["3D", "Node3D"], ["Script", "Script"]]:
		var b := Button.new()
		b.text = ws[0]
		b.icon = EsIcons.get_icon(ws[1])
		b.theme_type_variation = "FlatButton"
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.button_pressed = ws[0] == "2D"
		var w: String = ws[0]
		b.pressed.connect(func() -> void: set_workspace(w))
		bar.add_child(b)
		_ws_buttons[w] = b
	var lib := Button.new()
	lib.text = "AssetLib"
	lib.icon = EsIcons.get_icon("PackedScene")
	lib.theme_type_variation = "FlatButton"
	lib.disabled = true
	lib.focus_mode = Control.FOCUS_NONE
	bar.add_child(lib)
	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(sp2)

	var pbox := PanelContainer.new()
	pbox.add_theme_stylebox_override("panel", EsTheme.sb(EsTheme.DARK2, 4, 2.0))
	var ph := HBoxContainer.new()
	pbox.add_child(ph)
	_play_btn = _icon_button("Play", "Run Current Scene (F5)", play)
	ph.add_child(_play_btn)
	_stop_btn = _icon_button("Stop", "Stop Running Project (F8)", stop)
	_stop_btn.disabled = true
	ph.add_child(_stop_btn)
	ph.add_child(_icon_button("PlayScene", "Run Current Scene (F6)", play))
	bar.add_child(pbox)
	var rend := Label.new()
	rend.text = "  Compatibility "
	rend.add_theme_color_override("font_color", Color("#5fb2ff"))
	rend.add_theme_font_size_override("font_size", 13)
	bar.add_child(rend)
	return bar


func _on_scene_main_menu(id: int) -> void:
	match id:
		0:
			_ui_new_scene()
		1:
			_open_scene_dialog()
		3:
			_save_current_ui()
		4:
			_save_as_dialog()
		6:
			_close_tab(_cur)
		8:
			undo()
		9:
			redo()


func _menu(title: String, items: Array) -> MenuButton:
	var m := MenuButton.new()
	m.text = title
	m.focus_mode = Control.FOCUS_NONE
	m.flat = false
	var p := m.get_popup()
	for i in items.size():
		if items[i][0] == "-":
			p.add_separator("", i)
		else:
			p.add_item(items[i][0], i)
			if items[i][1] != "":
				p.set_item_tooltip(p.get_item_index(i), items[i][1])
	return m


func _build_scene_tabbar() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	var bgp := PanelContainer.new()
	bgp.add_theme_stylebox_override("panel", EsTheme.sb(EsTheme.DARK2, 0, 0.0))
	bgp.add_child(row)
	_scene_tabbar = TabBar.new()
	_scene_tabbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scene_tabbar.tab_close_display_policy = TabBar.CLOSE_BUTTON_SHOW_ACTIVE_ONLY
	_scene_tabbar.clip_tabs = true
	_scene_tabbar.focus_mode = Control.FOCUS_NONE
	_scene_tabbar.tab_changed.connect(func(i: int) -> void:
		if not _tree_updating:
			_switch_tab(i))
	_scene_tabbar.tab_close_pressed.connect(func(i: int) -> void: _close_tab(i))
	row.add_child(_scene_tabbar)
	row.add_child(_icon_button("Add", "Add a new scene.", _ui_new_scene))
	return bgp


func _refresh_tabs() -> void:
	_tree_updating = true
	_scene_tabbar.clear_tabs()
	for t in _tabs:
		var title := "[empty]"
		if t.file != "":
			title = t.file.get_basename()
		elif is_instance_valid(t.root):
			title = "[unsaved]"
		if t.dirty and is_instance_valid(t.root):
			title += "(*)"
		_scene_tabbar.add_tab(title, EsIcons.for_class(t.root.get_class()) if is_instance_valid(t.root) else null)
	_scene_tabbar.current_tab = _cur
	_tree_updating = false


func _ui_new_scene() -> void:
	var t: Dictionary = _tabs[_cur]
	if t.root == null and t.file == "":
		return
	_tabs.append(_new_tab_data(null, ""))
	_cur = _tabs.size() - 1
	_selected = null
	_mount()
	_changed()


func _save_current_ui() -> void:
	if root() == null:
		return
	if current_scene() != "":
		save_scene(current_scene())
	else:
		_save_as_dialog()

#endregion


#region ===== Scene dock =====

enum { BTN_SCRIPT, BTN_SIGNALS, BTN_OPEN, BTN_VIS }

func _build_scene_dock() -> Control:
	var v := VBoxContainer.new()
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 2)
	v.add_child(bar)
	bar.add_child(_icon_button("Add", "Add Child Node... (Ctrl+A)", func() -> void: _open_create_dialog(false)))
	bar.add_child(_icon_button("Instance", "Instantiate Child Scene...", _open_instantiate_dialog))
	_scene_filter = LineEdit.new()
	_scene_filter.placeholder_text = "Filter: name, t:type"
	_scene_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scene_filter.clear_button_enabled = true
	_scene_filter.right_icon = EsIcons.get_icon("Search")
	_scene_filter.text_changed.connect(func(_t: String) -> void: _rebuild_scene_tree())
	bar.add_child(_scene_filter)
	bar.add_child(_icon_button("ScriptAttach", "Attach a new or existing script to the selected node.", func() -> void:
		if selected():
			_open_attach_dialog(selected())))

	_create_root_panel = _build_create_root()
	_create_root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_create_root_panel)

	_scene_tree = Tree.new()
	_scene_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scene_tree.hide_root = false
	_scene_tree.allow_rmb_select = true
	_scene_tree.allow_reselect = true
	_scene_tree.drop_mode_flags = Tree.DROP_MODE_ON_ITEM | Tree.DROP_MODE_INBETWEEN
	_scene_tree.item_selected.connect(func() -> void:
		if _tree_updating:
			return
		var it := _scene_tree.get_selected()
		if it:
			_select_node(it.get_metadata(0)))
	_scene_tree.item_mouse_selected.connect(func(pos: Vector2, btn: int) -> void:
		if btn == MOUSE_BUTTON_RIGHT:
			_show_scene_menu(_scene_tree.get_screen_position() + pos))
	_scene_tree.empty_clicked.connect(func(pos: Vector2, btn: int) -> void:
		if btn == MOUSE_BUTTON_RIGHT and root():
			_show_scene_menu(_scene_tree.get_screen_position() + pos))
	_scene_tree.item_activated.connect(_begin_rename)
	_scene_tree.item_edited.connect(func() -> void:
		var it := _scene_tree.get_edited()
		if it:
			var n: Node = it.get_metadata(0)
			it.set_editable(0, false)
			rename_node(n, it.get_text(0)))
	_scene_tree.item_collapsed.connect(func(it: TreeItem) -> void:
		if not _tree_updating and is_instance_valid(it.get_metadata(0)):
			_collapsed[str(root().get_path_to(it.get_metadata(0)))] = it.collapsed)
	_scene_tree.button_clicked.connect(_on_tree_button)
	_scene_tree.gui_input.connect(_on_scene_tree_input)
	_scene_tree.set_drag_forwarding(_tree_get_drag, _tree_can_drop, _tree_drop)
	v.add_child(_scene_tree)

	_scene_menu = PopupMenu.new()
	_scene_menu.id_pressed.connect(_on_scene_menu)
	v.add_child(_scene_menu)
	return v


func _on_scene_tree_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey) or not ev.pressed:
		return
	if ev.keycode == KEY_DELETE or ev.keycode == KEY_BACKSPACE:
		if selected():
			delete_node(selected())
			_scene_tree.accept_event()
	elif ev.keycode == KEY_F2:
		_begin_rename()
		_scene_tree.accept_event()


func _build_create_root() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	var l := Label.new()
	l.text = "Create Root Node:"
	v.add_child(l)
	for e in [["2D Scene", "Node2D", "Node2D"], ["3D Scene", "Node3D", "Node3D"], ["User Interface", "Control", "Control"], ["Other Node", "Add", ""]]:
		var b := Button.new()
		b.text = e[0]
		b.icon = EsIcons.get_icon(e[1])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		var type: String = e[2]
		b.pressed.connect(func() -> void:
			if type == "":
				_open_create_dialog(true)
			else:
				var n := new_scene(type)
				if n is Control:
					n.set_anchors_preset(Control.PRESET_FULL_RECT))
		v.add_child(b)
	return v


func _tree_signature() -> String:
	var r := root()
	if r == null:
		return ""
	var parts := PackedStringArray([_scene_filter.text, str(r.get_instance_id()), str(r.get_meta(META_CONNS, []))])
	for n in _all_nodes(r):
		if _is_inner(n):
			continue
		parts.append("%d:%s:%s:%s:%s" % [n.get_instance_id(), n.name, n.get_index(), script_path_of(n), n.get("visible")])
		parts.append(str(n.get_meta(META_CONNS, [])))
	return "|".join(parts)


func _rebuild_scene_tree() -> void:
	var sig := _tree_signature()
	if sig == _struct_sig and sig != "":
		_tree_updating = true
		var it := _scene_tree.get_root()
		while it:
			if it.get_metadata(0) == _selected:
				if not it.is_selected(0):
					it.select(0)
					_scene_tree.scroll_to_item(it)
				break
			it = it.get_next_in_tree()
		if _selected == null and _scene_tree.get_selected():
			_scene_tree.deselect_all()
		_tree_updating = false
		return
	_struct_sig = sig
	_tree_updating = true
	_scene_tree.clear()
	var r := root()
	_create_root_panel.visible = r == null
	_scene_tree.visible = r != null
	if r:
		_add_tree_item(r, null, _scene_filter.text.strip_edges().to_lower())
	_tree_updating = false


func _matches_filter(n: Node, f: String) -> bool:
	if f.begins_with("t:"):
		return n.get_class().to_lower().contains(f.substr(2))
	return str(n.name).to_lower().contains(f)


func _subtree_matches(n: Node, f: String) -> bool:
	if _matches_filter(n, f):
		return true
	for c in n.get_children():
		if not _is_inner(c) and _subtree_matches(c, f):
			return true
	return false


func _add_tree_item(n: Node, parent: TreeItem, f: String) -> void:
	if f != "" and not _subtree_matches(n, f):
		return
	var it := _scene_tree.create_item(parent)
	it.set_text(0, n.name)
	it.set_icon(0, EsIcons.for_class(n.get_class()))
	it.set_icon_max_width(0, 16)
	it.set_metadata(0, n)
	it.set_tooltip_text(0, "%s\nType: %s" % [n.name, n.get_class()])
	if f != "" and not _matches_filter(n, f):
		it.set_custom_color(0, EsTheme.FONT_DIS)
	var conns := connections_from(n)
	if not conns.is_empty():
		it.add_button(0, EsIcons.get_icon("Signal"), BTN_SIGNALS, false, "Node has %d connection(s).\nClick to show signals dock." % conns.size())
	var sp := script_path_of(n)
	if sp != "":
		it.add_button(0, EsIcons.get_icon("Script"), BTN_SCRIPT, false, "Open Script: " + sp)
	if is_instance_root(n):
		it.add_button(0, EsIcons.get_icon("PackedScene"), BTN_OPEN, false, "Open in Editor: res://" + n.get_meta(META_INSTANCE))
	if n is CanvasItem or n is Node3D:
		var vis: bool = n.visible
		it.add_button(0, EsIcons.get_icon("GuiVisible" if vis else "GuiHidden"), BTN_VIS, false, "Toggle Visibility")
	if n != root():
		it.collapsed = _collapsed.get(str(root().get_path_to(n)), false)
	if n == _selected:
		it.select(0)
		_scene_tree.scroll_to_item.call_deferred(it)
	for c in n.get_children():
		if not _is_inner(c):
			_add_tree_item(c, it, f)


func _on_tree_button(it: TreeItem, _col: int, id: int, _mb: int) -> void:
	var n: Node = it.get_metadata(0)
	if not is_instance_valid(n):
		return
	match id:
		BTN_SCRIPT:
			open_script(script_path_of(n))
		BTN_SIGNALS:
			_select_node(n)
			_right_tabs.current_tab = 1
		BTN_OPEN:
			open_scene(n.get_meta(META_INSTANCE))
		BTN_VIS:
			apply_prop(n, "visible", not n.visible)


func _begin_rename() -> void:
	var it := _scene_tree.get_selected()
	if it == null:
		return
	it.set_editable(0, true)
	_scene_tree.edit_selected(true)


func _show_scene_menu(at: Vector2) -> void:
	var n := selected()
	_scene_menu.clear()
	_scene_menu.add_icon_item(EsIcons.get_icon("Add"), "Add Child Node...", 0)
	_scene_menu.add_icon_item(EsIcons.get_icon("Instance"), "Instantiate Child Scene...", 1)
	if n:
		_scene_menu.add_separator()
		_scene_menu.add_icon_item(EsIcons.get_icon("Edit"), "Rename", 2)
		_scene_menu.add_icon_item(EsIcons.get_icon("Instance"), "Duplicate", 7)
		if script_path_of(n) == "":
			_scene_menu.add_icon_item(EsIcons.get_icon("ScriptAttach"), "Attach Script", 3)
		else:
			_scene_menu.add_icon_item(EsIcons.get_icon("ScriptRemove"), "Detach Script", 6)
		if n != root():
			_scene_menu.add_icon_item(EsIcons.get_icon("PackedScene"), "Save Branch as Scene...", 4)
		if is_instance_root(n):
			_scene_menu.add_icon_item(EsIcons.get_icon("PackedScene"), "Open in Editor", 8)
		_scene_menu.add_separator()
		_scene_menu.add_icon_item(EsIcons.get_icon("Remove"), "Delete Node(s)", 5)
	_scene_menu.position = Vector2i(at)
	_scene_menu.reset_size()
	_scene_menu.popup()


func _on_scene_menu(id: int) -> void:
	var n := selected()
	match id:
		0:
			_open_create_dialog(false)
		1:
			_open_instantiate_dialog()
		2:
			_begin_rename()
		3:
			_open_attach_dialog(n)
		4:
			_save_branch_dialog(n)
		5:
			delete_node(n)
		6:
			_push_undo()
			n.remove_meta(META_SCRIPT)
			_after_struct_change()
		7:
			duplicate_node(n)
		8:
			open_scene(n.get_meta(META_INSTANCE))


func _tree_get_drag(at: Vector2) -> Variant:
	var it := _scene_tree.get_item_at_position(at)
	if it == null:
		return null
	var n: Node = it.get_metadata(0)
	if n == root():
		return null
	var l := Label.new()
	l.text = "  " + n.name
	_scene_tree.set_drag_preview(l)
	return {"type": "nodes", "nodes": [n]}


func _tree_can_drop(at: Vector2, data: Variant) -> bool:
	if not (data is Dictionary):
		return false
	var it := _scene_tree.get_item_at_position(at)
	if data.get("type") == "files":
		return root() != null and it != null
	if data.get("type") != "nodes" or it == null:
		return false
	var target: Node = it.get_metadata(0)
	for n in data.nodes:
		if not is_instance_valid(n) or n == target or n.is_ancestor_of(target):
			return false
	return true


func _tree_drop(at: Vector2, data: Variant) -> void:
	var it := _scene_tree.get_item_at_position(at)
	if it == null:
		return
	var target: Node = it.get_metadata(0)
	var section := _scene_tree.get_drop_section_at_position(at)
	if data.type == "files":
		for f in data.files:
			_drop_file(f, target, null)
		return
	for n in data.nodes:
		if section == 0 or target == root():
			move_node_to(n, target, -1)
		else:
			move_node_to(n, target.get_parent(), target.get_index() + (1 if section > 0 else 0))


## The texture/stream property a dropped file would fill on this node ("" = none, or it's already set).
func file_slot(n: Node, f: String) -> String:
	if not is_instance_valid(n):
		return ""
	var prop := "texture" if is_texture_file(f) else "stream" if is_audio_file(f) else ""
	return prop if prop != "" and prop in n and n.get(prop) == null else ""


## Drops a FileSystem file onto a node: an empty Texture/Stream slot on it is filled,
## otherwise textures become Sprite2D children and scenes become instances.
func _drop_file(f: String, parent: Node, at2d) -> Node:
	var name := f.get_file()
	var slot := file_slot(parent, f)
	if slot != "":
		apply_prop(parent, slot, f)
		if at2d != null and parent is Node2D:
			apply_prop(parent, "global_position", at2d)
		_select_node(parent)
		return parent
	if name.ends_with(".tscn"):
		var inst := instantiate_scene(name, parent)
		if inst and at2d != null and inst is Node2D:
			apply_prop(inst, "global_position", at2d)
		elif inst and at2d != null and inst is Node3D:
			apply_prop(inst, "position", at2d)
		return inst
	if is_texture_file(name):
		var s := add_node(parent, "Sprite2D", name.get_basename().to_pascal_case())
		if s:
			apply_prop(s, "texture", f)
			if at2d != null:
				apply_prop(s, "global_position", at2d)
		return s
	if is_audio_file(name):
		var a := add_node(parent, "AudioStreamPlayer", name.get_basename().to_pascal_case())
		if a:
			apply_prop(a, "stream", f)
		return a
	return null

#endregion


#region ===== FileSystem dock =====

func _build_filesystem() -> Control:
	var v := VBoxContainer.new()
	var path := LineEdit.new()
	path.text = "res://"
	path.editable = false
	v.add_child(path)
	_fs_filter = LineEdit.new()
	_fs_filter.placeholder_text = "Filter Files"
	_fs_filter.clear_button_enabled = true
	_fs_filter.right_icon = EsIcons.get_icon("Search")
	_fs_filter.text_changed.connect(func(_t: String) -> void: _rebuild_fs())
	v.add_child(_fs_filter)
	_fs_tree = Tree.new()
	_fs_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_fs_tree.allow_rmb_select = true
	_fs_tree.item_activated.connect(func() -> void:
		var it := _fs_tree.get_selected()
		if it and it.get_metadata(0) is String:
			_fs_open(it.get_metadata(0)))
	_fs_tree.item_selected.connect(_fs_update_preview)
	_fs_tree.item_mouse_selected.connect(func(pos: Vector2, btn: int) -> void:
		if btn == MOUSE_BUTTON_RIGHT:
			var it := _fs_tree.get_selected()
			if it == null or not (it.get_metadata(0) is String):
				return
			var f: String = it.get_metadata(0)
			_fs_menu.clear()
			_fs_menu.add_item("Open", 0)
			if f.ends_with(".tscn"):
				_fs_menu.add_item("Instantiate", 1)
			_fs_menu.add_item("Copy Path", 2)
			_fs_menu.set_meta("file", f)
			_fs_menu.position = Vector2i(_fs_tree.get_screen_position() + pos)
			_fs_menu.reset_size()
			_fs_menu.popup())
	_fs_tree.set_drag_forwarding(func(at: Vector2) -> Variant:
		var it := _fs_tree.get_item_at_position(at)
		if it == null or not (it.get_metadata(0) is String):
			return null
		var f: String = it.get_metadata(0)
		var prev := HBoxContainer.new()
		var ic := TextureRect.new()
		ic.texture = it.get_icon(0)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.custom_minimum_size = Vector2(32, 32)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		prev.add_child(ic)
		var l := Label.new()
		l.text = f.get_file()
		prev.add_child(l)
		_fs_tree.set_drag_preview(prev)
		return {"type": "files", "files": [f]}, Callable(), Callable())
	v.add_child(_fs_tree)
	_fs_preview = HBoxContainer.new()
	_fs_preview.visible = false
	_fs_preview_tex = TextureRect.new()
	_fs_preview_tex.custom_minimum_size = Vector2(64, 64)
	_fs_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fs_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_fs_preview.add_child(_fs_preview_tex)
	_fs_preview_label = Label.new()
	_fs_preview_label.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	_fs_preview_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fs_preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fs_preview.add_child(_fs_preview_label)
	v.add_child(_fs_preview)
	_fs_menu = PopupMenu.new()
	_fs_menu.id_pressed.connect(_on_fs_menu)
	v.add_child(_fs_menu)
	return v


func _on_fs_menu(id: int) -> void:
	var f: String = _fs_menu.get_meta("file")
	match id:
		0:
			_fs_open(f)
		1:
			if root():
				instantiate_scene(f, selected() if selected() else root())
		2:
			DisplayServer.clipboard_set(f)


func _rebuild_fs() -> void:
	var keep := ""
	var sel := _fs_tree.get_selected()
	if sel and sel.get_metadata(0) is String:
		keep = sel.get_metadata(0)
	_fs_tree.clear()
	var top := _fs_tree.create_item()
	top.set_text(0, "res://")
	top.set_icon(0, EsIcons.get_icon("Folder"))
	top.set_metadata(0, null)
	var f := _fs_filter.text.strip_edges().to_lower()
	var files := []
	for s in _saved:
		files.append(s)
	for s in scripts:
		files.append(s.trim_prefix("res://"))
	for a in asset_files():
		files.append(a)
	files.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
	for file in files:
		if f != "" and not file.to_lower().contains(f):
			continue
		var it := _fs_tree.create_item(top)
		it.set_text(0, file)
		it.set_metadata(0, "res://" + file)
		it.set_icon_max_width(0, 18)
		if file.ends_with(".tscn"):
			it.set_icon(0, EsIcons.get_icon("PackedScene"))
		elif file.ends_with(".gd"):
			it.set_icon(0, EsIcons.get_icon("Script"))
		elif is_texture_file(file):
			it.set_icon(0, load(ASSET_DIR + file))
		elif is_audio_file(file):
			it.set_icon(0, EsIcons.get_icon("Audio"))
		else:
			it.set_icon(0, EsIcons.get_icon("File"))
		it.set_tooltip_text(0, "res://" + file)
		if "res://" + file == keep:
			it.select(0)


func _fs_update_preview() -> void:
	var it := _fs_tree.get_selected()
	_fs_preview.visible = false
	if it == null or not (it.get_metadata(0) is String):
		return
	var f: String = it.get_metadata(0)
	if is_texture_file(f):
		var tex: Texture2D = load(ASSET_DIR + f.get_file())
		_fs_preview_tex.texture = tex
		_fs_preview_label.text = "%s\n%d × %d px\nDrag me onto a Sprite2D!" % [f.get_file(), tex.get_width(), tex.get_height()]
		_fs_preview.visible = true
	elif f.ends_with(".tscn"):
		_fs_preview_tex.texture = EsIcons.get_icon("PackedScene")
		_fs_preview_label.text = "%s\nDouble-click to open,\ndrag into the scene to instance." % f.get_file()
		_fs_preview.visible = true


func _fs_open(f: String) -> void:
	var name := f.get_file()
	if name.ends_with(".tscn"):
		open_scene(name)
	elif name.ends_with(".gd"):
		open_script(f)
	elif is_audio_file(name):
		_preview_player.stream = load(ASSET_DIR + name)
		_preview_player.play()

#endregion


#region ===== Output panel =====

func _build_output() -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size.y = 140
	p.size_flags_vertical = Control.SIZE_FILL
	p.add_theme_stylebox_override("panel", EsTheme.sb(EsTheme.BASE, 0, 4.0))
	var h := HBoxContainer.new()
	p.add_child(h)
	_out_rtl = RichTextLabel.new()
	_out_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_out_rtl.scroll_following = true
	_out_rtl.selection_enabled = true
	_out_rtl.context_menu_enabled = true
	_out_rtl.add_theme_stylebox_override("normal", EsTheme.sb(EsTheme.DARK2, 2, 6.0))
	_out_rtl.add_theme_font_override("normal_font", EsTheme.mono())
	_out_rtl.add_theme_font_size_override("normal_font_size", 13)
	h.add_child(_out_rtl)
	var side := VBoxContainer.new()
	h.add_child(side)
	var t := Label.new()
	t.text = "Output"
	t.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	side.add_child(t)
	var clear := Button.new()
	clear.icon = EsIcons.get_icon("Clear")
	clear.text = "Clear"
	clear.theme_type_variation = "FlatButton"
	clear.focus_mode = Control.FOCUS_NONE
	clear.tooltip_text = "Clear Output"
	clear.pressed.connect(func() -> void: _out_rtl.clear())
	side.add_child(clear)
	return p

#endregion


#region ===== Game window =====

func _build_game_window() -> void:
	_play_layer = Control.new()
	_play_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_play_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_play_layer)
	_play_layer.resized.connect(_layout_game_window)

	_game_window = PanelContainer.new()
	var st := EsTheme.sb(Color("#1b1f26"), 6, 0.0, Color("#5a6375"), 1)
	st.shadow_color = Color(0, 0, 0, 0.55)
	st.shadow_size = 18
	_game_window.add_theme_stylebox_override("panel", st)
	_game_window.visible = false
	_play_layer.add_child(_game_window)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	_game_window.add_child(v)
	var title := PanelContainer.new()
	var tst := EsTheme.sb(Color("#2b303b"), 0, 6.0)
	tst.corner_radius_top_left = 6
	tst.corner_radius_top_right = 6
	title.add_theme_stylebox_override("panel", tst)
	title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.tooltip_text = "Drag to move the game window."
	title.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			_game_dragging = ev.pressed
		elif ev is InputEventMouseMotion and _game_dragging:
			_game_offset += ev.relative
			_layout_game_window())
	v.add_child(title)
	var th := HBoxContainer.new()
	title.add_child(th)
	var ic := TextureRect.new()
	ic.texture = load(ASSET_DIR + "bit.svg")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(18, 18)
	th.add_child(ic)
	var tl := Label.new()
	tl.text = "Bit's Game (DEBUG)"
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(tl)
	var close := Button.new()
	close.icon = EsIcons.get_icon("Close")
	close.theme_type_variation = "FlatButton"
	close.focus_mode = Control.FOCUS_NONE
	close.tooltip_text = "Close (stops the game)"
	close.pressed.connect(stop)
	th.add_child(close)

	_game_area = Control.new()
	_game_area.clip_contents = true
	v.add_child(_game_area)
	_game_bg = ColorRect.new()
	_game_bg.color = Color("#4d4d4d")
	_game_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_area.add_child(_game_bg)
	_game_container = SubViewportContainer.new()
	_game_container.stretch = false
	_game_container.size = GAME_SIZE
	_game_container.focus_mode = Control.FOCUS_CLICK
	_game_area.add_child(_game_container)
	_play_vp = SubViewport.new()
	_play_vp.size = Vector2i(GAME_SIZE)
	_play_vp.size_2d_override = Vector2i(GAME_SIZE)
	_play_vp.size_2d_override_stretch = true
	_play_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_play_vp.transparent_bg = true
	_play_vp.own_world_3d = true
	_play_vp.physics_object_picking = true
	_play_vp.audio_listener_enable_2d = true
	_play_vp.audio_listener_enable_3d = true
	_play_vp.process_mode = Node.PROCESS_MODE_PAUSABLE
	_play_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_game_container.add_child(_play_vp)
	_play_holder = Node.new()
	_play_holder.name = "Game"
	_play_vp.add_child(_play_holder)

#endregion


#region ===== Dialogs =====

## Shows a modal dialog. on_ok returns true to close. Returns the dialog panel.
func _dialog(title: String, content: Control, ok_text: String, on_ok: Callable, min_size := Vector2(420, 300), cancel := true) -> Control:
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_dialog_layer.add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var panel := PanelContainer.new()
	var st := EsTheme.sb(EsTheme.BASE, 6, 0.0, EsTheme.BORDER, 1)
	st.shadow_color = Color(0, 0, 0, 0.5)
	st.shadow_size = 16
	panel.add_theme_stylebox_override("panel", st)
	layer.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	panel.add_child(v)
	var tb := PanelContainer.new()
	var tst := EsTheme.sb(EsTheme.DARK1, 0, 8.0)
	tst.corner_radius_top_left = 6
	tst.corner_radius_top_right = 6
	tb.add_theme_stylebox_override("panel", tst)
	v.add_child(tb)
	var th := HBoxContainer.new()
	tb.add_child(th)
	var tl := Label.new()
	tl.text = title
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	th.add_child(tl)
	var x := Button.new()
	x.icon = EsIcons.get_icon("Close")
	x.theme_type_variation = "FlatButton"
	x.focus_mode = Control.FOCUS_NONE
	x.pressed.connect(func() -> void: _close_dialog(layer))
	th.add_child(x)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 10)
	m.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(m)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.add_child(content)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 16)
	var bm := MarginContainer.new()
	bm.add_theme_constant_override("margin_bottom", 10)
	bm.add_child(btns)
	v.add_child(bm)
	var ok := Button.new()
	ok.text = ok_text
	ok.custom_minimum_size.x = 90
	ok.theme_type_variation = "AccentButton"
	ok.pressed.connect(func() -> void:
		if on_ok.call():
			_close_dialog(layer))
	btns.add_child(ok)
	if cancel:
		var c := Button.new()
		c.text = "Cancel"
		c.custom_minimum_size.x = 90
		c.pressed.connect(func() -> void: _close_dialog(layer))
		btns.add_child(c)
	layer.set_meta("ok", ok)
	panel.custom_minimum_size = min_size
	var place := func() -> void:
		var s := panel.get_combined_minimum_size()
		panel.size = s
		panel.position = ((layer.size - s) / 2.0).floor()
	layer.resized.connect(place)
	panel.minimum_size_changed.connect(place)
	place.call_deferred()
	_dialogs.append(layer)
	return layer


func _close_dialog(layer: Control) -> void:
	_dialogs.erase(layer)
	if layer.has_meta("on_close"):
		layer.get_meta("on_close").call()
	layer.queue_free()


func _close_all_dialogs() -> void:
	for d in _dialogs.duplicate():
		_close_dialog(d)


func _row(label: String, ctrl: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.custom_minimum_size.x = 110
	l.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	h.add_child(l)
	ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(ctrl)
	return h


func _open_create_dialog(as_root: bool) -> void:
	if not as_root and root() == null:
		as_root = true
	var parent := selected() if selected() else root()
	var v := VBoxContainer.new()
	var search := LineEdit.new()
	search.placeholder_text = "Search..."
	search.right_icon = EsIcons.get_icon("Search")
	search.clear_button_enabled = true
	v.add_child(search)
	var ml := Label.new()
	ml.text = "Matches:"
	ml.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	v.add_child(ml)
	var tree := Tree.new()
	tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree.hide_root = true
	v.add_child(tree)
	var desc := RichTextLabel.new()
	desc.fit_content = true
	desc.bbcode_enabled = true
	desc.custom_minimum_size.y = 48
	desc.add_theme_stylebox_override("normal", EsTheme.sb(EsTheme.DARK2, 3, 8.0))
	v.add_child(desc)
	var types := available_types()
	var chosen := [""]
	var fill := func() -> void:
		tree.clear()
		var top := tree.create_item()
		var items := {}
		var q := search.text.strip_edges().to_lower()
		var make_item := func(cls: String, recurse: Callable) -> TreeItem:
			if items.has(cls):
				return items[cls]
			var p := ClassDB.get_parent_class(cls)
			var parent_item: TreeItem = top
			if cls != "Node" and p != "" and p != "Object":
				parent_item = recurse.call(p, recurse)
			var it := tree.create_item(parent_item)
			it.set_text(0, cls)
			it.set_icon(0, EsIcons.for_class(cls))
			it.set_icon_max_width(0, 16)
			it.set_metadata(0, cls)
			if not types.has(cls):
				it.set_selectable(0, false)
				it.set_custom_color(0, EsTheme.FONT_DIS)
			items[cls] = it
			return it
		var best: TreeItem = null
		for cls in types:
			if q != "" and not cls.to_lower().contains(q):
				continue
			var it: TreeItem = make_item.call(cls, make_item)
			if best == null or (q != "" and cls.to_lower() == q) or (q != "" and cls.to_lower().begins_with(q) and not best.get_text(0).to_lower().begins_with(q)):
				best = it
		if best:
			best.select(0)
			tree.scroll_to_item(best)
	var on_sel := func() -> void:
		var it := tree.get_selected()
		chosen[0] = it.get_metadata(0) if it else ""
		desc.text = "[b]%s[/b]\n%s" % [chosen[0], DESCRIPTIONS.get(chosen[0], "Inherits " + ClassDB.get_parent_class(chosen[0]) + ".")] if chosen[0] != "" else ""
	tree.item_selected.connect(on_sel)
	search.text_changed.connect(func(_t: String) -> void: fill.call())
	var create := func() -> bool:
		if chosen[0] == "":
			return false
		if as_root:
			var n := new_scene(chosen[0])
			if n is Control:
				n.set_anchors_preset(Control.PRESET_FULL_RECT)
		else:
			add_node(parent, chosen[0])
		return true
	var layer := _dialog("Create New Node" if not as_root else "Create Root Node", v, "Create", create, Vector2(460, 520))
	search.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventKey and ev.pressed and ev.keycode in [KEY_UP, KEY_DOWN]:
			tree.grab_focus()
			tree.gui_input.emit(ev))
	search.text_submitted.connect(func(_t: String) -> void:
		if create.call():
			_close_dialog(layer))
	tree.item_activated.connect(func() -> void:
		if create.call():
			_close_dialog(layer))
	fill.call()
	search.grab_focus.call_deferred()


func _open_instantiate_dialog() -> void:
	if root() == null:
		_out_error("Create a root node before instancing scenes.")
		return
	var parent := selected() if selected() else root()
	var v := VBoxContainer.new()
	var search := LineEdit.new()
	search.placeholder_text = "Search..."
	search.clear_button_enabled = true
	v.add_child(search)
	var list := ItemList.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(list)
	var fill := func() -> void:
		list.clear()
		for f in scene_names():
			if f != current_scene() and (search.text == "" or f.contains(search.text)):
				var i := list.add_item("res://" + f, EsIcons.get_icon("PackedScene"))
				list.set_item_metadata(i, f)
		if list.item_count > 0:
			list.select(0)
		else:
			list.add_item("(No saved scenes yet. Save one with Scene > Save Scene!)")
			list.set_item_disabled(0, true)
	search.text_changed.connect(func(_t: String) -> void: fill.call())
	var go := func() -> bool:
		var s := list.get_selected_items()
		if s.is_empty() or list.get_item_metadata(s[0]) == null:
			return false
		instantiate_scene(list.get_item_metadata(s[0]), parent)
		return true
	var layer := _dialog("Instantiate Child Scene", v, "Open", go, Vector2(400, 360))
	list.item_activated.connect(func(_i: int) -> void:
		if go.call():
			_close_dialog(layer))
	fill.call()


func _open_scene_dialog() -> void:
	var list := ItemList.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for f in scene_names():
		var i := list.add_item("res://" + f, EsIcons.get_icon("PackedScene"))
		list.set_item_metadata(i, f)
	var go := func() -> bool:
		var s := list.get_selected_items()
		if s.is_empty():
			return false
		open_scene(list.get_item_metadata(s[0]))
		return true
	var layer := _dialog("Open a Scene", list, "Open", go, Vector2(400, 320))
	list.item_activated.connect(func(_i: int) -> void:
		if go.call():
			_close_dialog(layer))


func _save_as_dialog() -> void:
	var r := root()
	if r == null:
		return
	_file_name_dialog("Save Scene As...", _snake(r.name) + ".tscn", func(f: String) -> void: save_scene(f))


func _save_branch_dialog(n: Node) -> void:
	_file_name_dialog("Save New Scene As...", _snake(n.name) + ".tscn", func(f: String) -> void: save_branch_as_scene(n, f))


func _file_name_dialog(title: String, default: String, cb: Callable) -> void:
	var v := VBoxContainer.new()
	var existing := ItemList.new()
	existing.size_flags_vertical = Control.SIZE_EXPAND_FILL
	existing.custom_minimum_size.y = 140
	for f in scene_names():
		existing.add_item(f, EsIcons.get_icon("PackedScene"))
	v.add_child(_row("Path:", _ro_line("res://")))
	v.add_child(existing)
	var le := LineEdit.new()
	le.text = default
	v.add_child(_row("File:", le))
	var warn := Label.new()
	warn.add_theme_color_override("font_color", EsTheme.WARN)
	v.add_child(warn)
	var upd := func(_t := "") -> void:
		var f := _norm_scene(le.text)
		warn.text = ("res://%s already exists and will be replaced." % f) if _saved.has(f) else ""
	le.text_changed.connect(upd)
	existing.item_selected.connect(func(i: int) -> void:
		le.text = existing.get_item_text(i)
		upd.call())
	upd.call()
	var go := func() -> bool:
		if le.text.strip_edges().trim_suffix(".tscn") == "":
			return false
		cb.call(le.text)
		return true
	var layer := _dialog(title, v, "Save", go, Vector2(420, 320))
	le.text_submitted.connect(func(_t: String) -> void:
		if go.call():
			_close_dialog(layer))
	le.grab_focus.call_deferred()
	le.select.call_deferred(0, le.text.length() - 5)


func _ro_line(text: String) -> LineEdit:
	var l := LineEdit.new()
	l.text = text
	l.editable = false
	return l


func _open_attach_dialog(n: Node) -> void:
	if n == null:
		return
	var v := VBoxContainer.new()
	var lang := OptionButton.new()
	lang.add_icon_item(EsIcons.get_icon("Script"), "GDScript")
	v.add_child(_row("Language:", lang))
	v.add_child(_row("Inherits:", _ro_line(_script_base(n.get_class()))))
	var cn := LineEdit.new()
	cn.placeholder_text = "N/A"
	cn.editable = false
	v.add_child(_row("Class Name:", cn))
	var tpl := OptionButton.new()
	var names := templates_for(n.get_class())
	for t in names:
		tpl.add_item(("%s: %s" % [n.get_class() if t != "Empty" else "Object", t]))
	v.add_child(_row("Template:", tpl))
	var builtin := CheckBox.new()
	builtin.text = "On"
	builtin.disabled = true
	v.add_child(_row("Built-in Script:", builtin))
	var path := LineEdit.new()
	path.text = "res://%s.gd" % _snake(n.name)
	v.add_child(_row("Path:", path))
	var info := RichTextLabel.new()
	info.bbcode_enabled = true
	info.fit_content = true
	info.add_theme_stylebox_override("normal", EsTheme.sb(EsTheme.DARK2, 3, 8.0))
	v.add_child(info)
	var layer_ref := [null]
	var upd := func(_t = null) -> void:
		var p := path.text.strip_edges()
		var ok_btn: Button = layer_ref[0].get_meta("ok") if layer_ref[0] else null
		if not p.begins_with("res://") or not p.ends_with(".gd") or p.get_file().get_basename() == "":
			info.text = "[color=#ff786b]• Invalid path. Use res://name.gd[/color]"
		elif scripts.has(p):
			info.text = "[color=#5fff97]• File exists, it will be reused.[/color]\n[color=#9aa1ad]• Script path/name is valid.[/color]"
			if ok_btn:
				ok_btn.text = "Load"
		else:
			info.text = "[color=#5fff97]• Script path/name is valid.\n• Will create a new script file.[/color]"
			if ok_btn:
				ok_btn.text = "Create"
	path.text_changed.connect(upd)
	var go := func() -> bool:
		var p := path.text.strip_edges()
		if not p.begins_with("res://") or not p.ends_with(".gd"):
			return false
		_push_undo()
		if not scripts.has(p):
			scripts[p] = template_for(n.get_class(), names[tpl.selected])
		n.set_meta(META_SCRIPT, p)
		_after_struct_change()
		open_script(p)
		return true
	layer_ref[0] = _dialog("Attach Node Script", v, "Create", go, Vector2(480, 330))
	upd.call()


func open_connect_dialog(from: Node, signal_name: String) -> void:
	var r := root()
	if r == null or from == null:
		return
	var v := VBoxContainer.new()
	var fl := RichTextLabel.new()
	fl.bbcode_enabled = true
	fl.fit_content = true
	fl.text = "From Signal: [b][color=#8ec3ef]%s[/color][/b]   (%s)" % [signal_name, from.name]
	v.add_child(fl)
	var l := Label.new()
	l.text = "Connect to Script:"
	l.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	v.add_child(l)
	var tree := Tree.new()
	tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree.custom_minimum_size.y = 220
	v.add_child(tree)
	var default_target: Node = from
	while default_target and default_target != r and script_path_of(default_target) == "":
		default_target = default_target.get_parent()
	if default_target == null or script_path_of(default_target) == "":
		default_target = r
	var add := func(n: Node, parent: TreeItem, rec: Callable) -> void:
		var it := tree.create_item(parent)
		it.set_text(0, n.name)
		it.set_icon(0, EsIcons.for_class(n.get_class()))
		it.set_icon_max_width(0, 16)
		it.set_metadata(0, n)
		if script_path_of(n) != "":
			it.add_button(0, EsIcons.get_icon("Script"), 0, true, script_path_of(n))
		else:
			it.set_custom_color(0, EsTheme.FONT_DIM)
		if n == default_target:
			it.select(0)
		for c in n.get_children():
			if not _is_inner(c):
				rec.call(c, it, rec)
	add.call(r, null, add)
	var method := LineEdit.new()
	method.text = default_method_name(from, signal_name)
	v.add_child(_row("Receiver Method:", method))
	var hint := Label.new()
	hint.add_theme_color_override("font_color", EsTheme.FONT_DIM)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(hint)
	var upd := func() -> void:
		var it := tree.get_selected()
		if it and script_path_of(it.get_metadata(0)) == "":
			hint.text = "This node has no script yet: one will be attached for you."
		else:
			hint.text = "A new function will be added to the script if it doesn't exist."
	tree.item_selected.connect(upd)
	upd.call()
	var go := func() -> bool:
		var it := tree.get_selected()
		var m := method.text.strip_edges()
		if it == null or not m.is_valid_ascii_identifier():
			hint.text = "Pick a node and type a valid method name."
			return false
		var to: Node = it.get_metadata(0)
		connect_signal(from, signal_name, to, m)
		open_script(script_path_of(to))
		script_editor.goto_func(m)
		return true
	_dialog("Connect a Signal to a Method", v, "Connect", go, Vector2(460, 470))


func _open_project_settings(tab := 0) -> void:
	var v := VBoxContainer.new()
	var tabs := TabBar.new()
	for t in ["General", "Input Map", "Localization", "Globals", "Plugins"]:
		tabs.add_tab(t)
	for i in [2, 3, 4]:
		tabs.set_tab_disabled(i, true)
	v.add_child(tabs)
	var general := Tree.new()
	general.size_flags_vertical = Control.SIZE_EXPAND_FILL
	general.columns = 2
	general.hide_root = true
	var groot := general.create_item()
	for e in [["Application > Config > Name", "Bit's Game"], ["Display > Window > Viewport Width", "1152"],
			["Display > Window > Viewport Height", "648"], ["Physics > 2D > Default Gravity", "980"],
			["Physics > 3D > Default Gravity", "9.8"], ["Rendering > Renderer", "Compatibility"]]:
		var it := general.create_item(groot)
		it.set_text(0, e[0])
		it.set_text(1, e[1])
		it.set_custom_color(1, EsTheme.FONT_DIM)
	v.add_child(general)
	var im := _build_input_map()
	v.add_child(im)
	var show := func(i: int) -> void:
		general.visible = i == 0
		im.visible = i == 1
	tabs.tab_changed.connect(show)
	tabs.current_tab = tab
	show.call(tab)
	_dialog("Project Settings (project.godot)", v, "Close", func() -> bool: return true, Vector2(720, 480), false)


func _build_input_map() -> Control:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var top := HBoxContainer.new()
	v.add_child(top)
	var name_le := LineEdit.new()
	name_le.placeholder_text = "Add New Action"
	name_le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_le)
	var add := Button.new()
	add.text = "+ Add"
	add.disabled = true
	top.add_child(add)
	var builtin := CheckButton.new()
	builtin.text = "Show Built-in Actions"
	top.add_child(builtin)
	var tree := Tree.new()
	tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree.columns = 2
	tree.column_titles_visible = true
	tree.set_column_title(0, "Action")
	tree.set_column_title(1, "Deadzone")
	tree.set_column_expand(1, false)
	tree.set_column_custom_minimum_width(1, 90)
	tree.hide_root = true
	v.add_child(tree)
	var fill := func() -> void:
		tree.clear()
		var r := tree.create_item()
		var acts: Array = Array(_actions)
		if builtin.button_pressed:
			for a in InputMap.get_actions():
				if String(a).begins_with("ui_") and not acts.has(String(a)):
					acts.append(String(a))
		for a in acts:
			if not InputMap.has_action(a):
				continue
			var it := tree.create_item(r)
			it.set_text(0, a)
			it.set_metadata(0, a)
			it.set_text(1, "%.1f" % InputMap.action_get_deadzone(a))
			it.set_custom_color(1, EsTheme.FONT_DIM)
			it.add_button(1, EsIcons.get_icon("Add"), 0, false, "Add Event")
			if _actions.has(a):
				it.add_button(1, EsIcons.get_icon("Remove"), 1, false, "Remove Action")
			if not _actions.has(a):
				it.set_custom_color(0, EsTheme.FONT_DIM)
			for ev in InputMap.action_get_events(a):
				var e := tree.create_item(it)
				e.set_text(0, ev.as_text())
				e.set_icon(0, EsIcons.get_icon("Key"))
				e.set_metadata(0, ev)
				if _actions.has(a):
					e.add_button(1, EsIcons.get_icon("Remove"), 2, false, "Remove Event")
	var refill := [fill]
	name_le.text_changed.connect(func(t: String) -> void:
		add.disabled = t.strip_edges() == "" or InputMap.has_action(t.strip_edges()))
	var do_add := func(_t = null) -> void:
		var a := name_le.text.strip_edges()
		if a == "" or InputMap.has_action(a):
			return
		add_input_action(a, [])
		name_le.clear()
		add.disabled = true
		fill.call()
	add.pressed.connect(do_add)
	name_le.text_submitted.connect(do_add)
	builtin.toggled.connect(func(_on: bool) -> void: fill.call())
	tree.button_clicked.connect(func(it: TreeItem, _c: int, id: int, _mb: int) -> void:
		if id == 0:
			_open_key_listener(it.get_metadata(0), refill[0])
		elif id == 1:
			remove_input_action(it.get_metadata(0))
			fill.call()
		else:
			InputMap.action_erase_event(it.get_parent().get_metadata(0), it.get_metadata(0))
			_changed()
			fill.call())
	fill.call()
	return v


func _open_key_listener(action: String, on_done: Callable) -> void:
	var v := VBoxContainer.new()
	var l := Label.new()
	l.text = "Listening for Input...\nPress any key now."
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var got := Label.new()
	got.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	got.add_theme_font_size_override("font_size", 22)
	got.add_theme_color_override("font_color", Color("#8ec3ef"))
	v.add_child(got)
	var catcher := Control.new()
	catcher.focus_mode = Control.FOCUS_ALL
	catcher.custom_minimum_size = Vector2(10, 10)
	v.add_child(catcher)
	var ev_ref := [null]
	catcher.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventKey and ev.pressed and not ev.echo:
			var k := InputEventKey.new()
			k.keycode = ev.keycode if ev.keycode != KEY_NONE else ev.physical_keycode
			ev_ref[0] = k
			got.text = k.as_text()
			catcher.accept_event())
	var go := func() -> bool:
		if ev_ref[0] == null:
			return false
		add_input_action(action, [ev_ref[0]])
		on_done.call()
		return true
	_dialog("Event Configuration: " + action, v, "OK", go, Vector2(360, 180))
	catcher.grab_focus.call_deferred()

#endregion
