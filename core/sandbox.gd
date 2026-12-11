extends Node
## Runtime support for learner code: loop guard, res:// asset lookup, sandbox scenes.

const ASSET_DIR := "res://assets/sandbox/"
const LOOP_LIMIT := 1_000_000

## Scenes saved in the editor simulator: "coin.tscn" -> PackedScene (scripts attached, ready to instantiate).
var scenes: Dictionary = {}
var _ticks := 0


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
