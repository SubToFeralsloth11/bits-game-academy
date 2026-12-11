extends Node
## Runtime support for learner code: loop guard, res:// asset lookup, sandbox scenes.

const ASSET_DIR := "res://assets/sandbox/"
const LOOP_LIMIT := 1_000_000
## The built-in art is vector (SVG). It is rasterized at this many times its size (capped at
## SHARP_MAX_PX) and shown at its normal size, so it stays crisp when scaled, zoomed or on HiDPI screens.
const SHARP_SCALE := 4.0
const SHARP_MAX_PX := 2048.0

## Scenes saved in the editor simulator: "coin.tscn" -> PackedScene (scripts attached, ready to instantiate).
var scenes: Dictionary = {}
## The editor simulator whose game is running (set by EditorSim on Play), or null.
var play_host: Node = null
var _ticks := 0
## Keeps the sharp textures alive so the resource cache keeps serving them.
var _sharp: Array[ImageTexture] = []

## get_tree().current_scene in learner code: the running game's scene.
var current_scene: Node:
	get:
		if is_instance_valid(play_host):
			return play_host.play_root()
		_note("get_tree().current_scene")
		return null
	set(_value):
		_note("Setting get_tree().current_scene")

## get_tree().paused in learner code: pauses only the game window.
var paused: bool:
	get:
		return play_host.game_paused if is_instance_valid(play_host) else false
	set(value):
		if is_instance_valid(play_host):
			play_host.set_game_paused(value)
		else:
			_note("get_tree().paused")


func _ready() -> void:
	_sharpen_assets()


## Replaces each imported SVG texture with a high-resolution, mipmapped copy of the same size, under the
## same path: every load("res://assets/sandbox/x.svg") (and texture-name checks) gets the sharp version.
func _sharpen_assets() -> void:
	for f in asset_files():
		if f.get_extension() != "svg":
			continue
		var path := ASSET_DIR + f
		var bytes := FileAccess.get_file_as_bytes(path)
		if bytes.is_empty():
			continue
		var base := Image.new()
		if base.load_svg_from_buffer(bytes) != OK:
			continue
		var size := Vector2(base.get_size())
		var s := minf(SHARP_SCALE, SHARP_MAX_PX / maxf(size.x, size.y))
		if s <= 1.0:
			continue
		var img := Image.new()
		img.load_svg_from_buffer(bytes, s)
		img.fix_alpha_edges()
		img.generate_mipmaps()
		var tex := ImageTexture.create_from_image(img)
		tex.set_size_override(Vector2i(size))
		tex.take_over_path(path)
		_sharp.append(tex)


func _process(_delta: float) -> void:
	_ticks = 0


func reset_ticks() -> void:
	_ticks = 0


## Called by every rewritten while-loop. Returns false (and reports) once a loop runs away.
func tick() -> bool:
	_ticks += 1
	if _ticks == LOOP_LIMIT:
		push_error("INFINITE_LOOP")
	return _ticks < LOOP_LIMIT


## Replacement for load()/preload() of "res://name" in learner code.
func res(path: String) -> Resource:
	if scenes.has(path):
		return scenes[path]
	var real := ASSET_DIR + path
	if ResourceLoader.exists(real):
		return load(real)
	push_error("File not found: res://" + path)
	return null


## Names of the built-in sandbox asset files (as shown in the FileSystem dock).
func asset_files() -> PackedStringArray:
	var out := PackedStringArray()
	for f in ResourceLoader.list_directory(ASSET_DIR):
		if not f.ends_with("/"):
			out.append(f)
	out.sort()
	return out


# --- Scene-tree calls in learner code are routed here so they only affect the game window. ---

func reload_current_scene() -> Error:
	if is_instance_valid(play_host):
		play_host.restart_game.call_deferred()
	else:
		_note("get_tree().reload_current_scene()")
	return OK


func change_scene_to_file(path: String) -> Error:
	var p := path.trim_prefix("res://")
	if not scenes.has(p):
		push_error("File not found: res://" + p)
		return ERR_CANT_OPEN
	return change_scene_to_packed(scenes[p])


func change_scene_to_packed(scene: PackedScene) -> Error:
	if scene == null:
		push_error("change_scene_to_packed: the scene is null.")
		return ERR_INVALID_PARAMETER
	if is_instance_valid(play_host):
		play_host.swap_game_scene.call_deferred(scene)
	else:
		_note("get_tree().change_scene_to_packed()")
	return OK


func quit(_exit_code := 0) -> void:
	if is_instance_valid(play_host):
		play_host.stop.call_deferred()
	else:
		_note("get_tree().quit()")


func _note(what: String) -> void:
	print("(Note: %s only works when your game runs in the editor's game window.)" % what)
