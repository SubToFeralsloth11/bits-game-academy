class_name SandboxScreen
extends Control
## Free-play mini Godot editor: build anything, with starter templates.

const SIM_PATH := "res://editor_sim/editor_sim.gd"

const TEMPLATES := {
	"Empty project": {},
	"2D platformer starter": {
		"scenes": {"main.tscn": {"type": "Node2D", "name": "Main", "children": [
			{"type": "Sprite2D", "name": "Sky", "props": {"texture": "res://sky.svg", "centered": false}},
			{"type": "CharacterBody2D", "name": "Player", "props": {"position": Vector2(200, 300)}, "children": [
				{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://bit.svg"}},
				{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(48, 60)}},
			]},
			{"type": "StaticBody2D", "name": "Floor", "props": {"position": Vector2(576, 600)}, "children": [
				{"type": "Sprite2D", "name": "Sprite2D", "props": {"texture": "res://platform.svg", "scale": Vector2(6, 2)}},
				{"type": "CollisionShape2D", "name": "CollisionShape2D", "props": {"shape": "rect", "shape_size": Vector2(1152, 64)}},
			]},
		]}},
		"open": "main.tscn",
	},
	"3D starter": {
		"scenes": {"main.tscn": {"type": "Node3D", "name": "Main", "children": [
			{"type": "WorldEnvironment", "name": "WorldEnvironment"},
			{"type": "DirectionalLight3D", "name": "Sun", "props": {"rotation_degrees": Vector3(-50, 30, 0), "shadow_enabled": true}},
			{"type": "Camera3D", "name": "Camera3D", "props": {"position": Vector3(0, 6, 9), "rotation_degrees": Vector3(-30, 0, 0)}},
			{"type": "CSGBox3D", "name": "Floor", "props": {"size": Vector3(12, 1, 12), "position": Vector3(0, -0.5, 0), "use_collision": true, "color": Color("#5cc85c")}},
			{"type": "MeshInstance3D", "name": "Crate", "props": {"mesh": "box", "mesh_size": Vector3(1, 1, 1), "position": Vector3(0, 0.5, 0), "color": Color("#d9a05b")}},
		]}},
		"open": "main.tscn",
	},
}

var _sim: Control


func _ready() -> void:
	Mobile.want_dense(self)
	var root := UI.vbox(8)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 10
	root.offset_right = -10
	root.offset_top = 10
	root.offset_bottom = -10
	add_child(root)
	var top := UI.hbox(12)
	var back := UI.button("Back", UI.PANEL2, 15)
	back.pressed.connect(func(): AppMain.I.go("map"))
	top.add_child(back)
	top.add_child(UI.label("SANDBOX", 24, UI.TEAL, UI.black()))
	if not Mobile.touch:
		top.add_child(UI.label("A mini Godot editor. Build whatever you want!", 15, UI.MUTED))
	top.add_child(UI.spacer())
	if not Mobile.touch:
		top.add_child(UI.label("Start from:", 15, UI.MUTED))
	for name in TEMPLATES:
		var b := UI.button(name, UI.PANEL2, 14)
		b.pressed.connect(_load.bind(name))
		top.add_child(b)
	root.add_child(top)
	if not ResourceLoader.exists(SIM_PATH):
		root.add_child(UI.rich("[center]The editor is still being built![/center]"))
		return
	_sim = load(SIM_PATH).new()
	_sim.set("free_mode", true)
	_sim.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_sim)
	if _sim.has_signal("changed"):
		_sim.changed.connect(func():
			if _sim.get("is_playing"):
				Game.unlock("sandbox"))
	_load("2D platformer starter")


func _load(name: String) -> void:
	if _sim:
		_sim.load_project(TEMPLATES[name].duplicate(true))
		Sfx.play("pop")


func _exit_tree() -> void:
	if _sim and _sim.get("is_playing"):
		_sim.stop()
