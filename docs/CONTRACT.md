# Bit's Game Dev Academy — developer contract

A Godot 4.7 app (this repo) that teaches a total beginner **how to make games in Godot**: the editor (scenes, nodes,
inspector, signals, play button) and GDScript, through short, playful, interactive lessons. Learner code is compiled
and run **for real** at runtime (`GDScript.new()` + `reload()`), so everything they write is genuine Godot.

Scope: from zero knowledge, to a finished simple 2D platformer, all the way to a finished full **3D puzzle game**.

Mascot: **Bit**, a small teal robot (asset `bit.svg`). Tone: upbeat, short, game-dev flavoured, never condescending.

## Core pieces (already written)

- `core/code_runner.gd` — `class_name CodeRunner` (all static):
  - `compile(src) -> {"ok": bool, "script": GDScript|null, "errors": [{"line": int, "msg": String, "parse": bool}]}`
  - `instantiate(script) -> Object` (creates the script's native base type and attaches the script)
  - `start()` begin capturing print output/errors, `drain() -> {"lines": Array[String], "errors": Array}`, `stop() -> same`
  - `friendly(msg) -> String` beginner-friendly BBCode explanation of a Godot error ("" if unknown)
  - `code_only(src)` source without comments/string contents.
  - Learner source is rewritten line-for-line (line numbers preserved): `while` loops get a runaway guard,
    `load("res://x")`/`preload("res://x")` become `Sandbox.res("x")`.
- `core/sandbox.gd` autoload **Sandbox**: `res(path)`, `scenes: Dictionary` (file name -> PackedScene saved by the
  editor simulator, already play-ready), `asset_files()`.
- Sandbox assets in `res://assets/sandbox/` (learner code refers to them as `res://<name>`):
  `bit.svg` (64x64 player robot), `coin.svg` (32), `slime.svg` (48x40 enemy), `ground.svg` (64 tile), `platform.svg`
  (192x32), `crate.svg` (64), `star.svg` (32), `heart.svg` (32), `spike.svg` (64x32), `flag.svg` (48x64),
  `sky.svg` (1152x648 background), `icon.svg` (128), sounds `jump.wav`, `coin.wav`, `hurt.wav`, `win.wav`, `pop.wav`.

## Lesson data files

`res://lessons/w01.gd` … `res://lessons/w16.gd`. Each file:

```gdscript
extends RefCounted

static func world() -> Dictionary:
	return {
		"id": "w01",
		"title": "Welcome to Godot",
		"blurb": "One short sentence teaser.",
		"color": Color("#4fc3f7"),
		"lessons": [ ...lesson dicts... ],
	}
```

Lesson dict: `{"id": "w01_l1", "title": "...", "xp": 30, "boss": false, "steps": [...]}`.
5 lessons per world; the last is the **boss** (`"boss": true`, `"xp": 80`): a bigger build that combines the world.
4–7 steps per lesson, mixing step types; every lesson after the very first has at least one hands-on step
(`code`, `fix`, `stage`, `editor`, `order`).

### Text

All text fields are Godot BBCode: `[b]`, `[i]`, `[color=#ffd166]…[/color]`, `[code]inline code[/code]`. Keep each text
short (≤ ~70 words). Bit speaks to the learner as "you".

### Code strings

Write code in raw triple-quoted strings so backslashes stay literal, flush-left, indented with **real TAB characters**:

```gdscript
"starter": r"""
extends Node

func _ready():
	print("Hello")
""",
```
(Leading/trailing blank lines are stripped by the app.) Never use `class_name` in learner code.

### Step types

| type | fields | behaviour |
|---|---|---|
| `read` | `text`, optional `example` (full runnable script), optional `image` (sandbox asset name) | Explanation card. If `example` is given it's shown syntax-highlighted with a **Run it** button. Example must run without errors. |
| `quiz` | `q`, optional `code` (display only), `choices` (2–4 strings), `answer` (index), `why` | Multiple choice (shuffled at runtime). `why` shown after the right answer. |
| `predict` | `code` (full runnable script), `choices`, `answer`, `why` | "What does this print?" The app **verifies** that running `code` prints exactly `choices[answer]` (lines joined by `\n`). |
| `order` | `task`, `lines` (correct order; use `"\t"` for indentation), optional `distractors` | Learner taps lines into the right order. Make the order unambiguous. |
| `code` | `task`, `starter`, `solution`, `hints` (2–3, progressive; last nearly gives it away), `checks`, optional `wait` (seconds to wait after `_ready` before checking) | Write code, press Run. |
| `fix` | same as `code` | "Bug hunt": `starter` contains a bug to fix. |
| `stage` | `task`, `starter`, `solution`, `hints`, `checks`, `seconds` (time limit, default 4), `setup` | Script controls Bit in a live mini-stage (see below). |
| `editor` | `task`, `project` (preset), `goals`, `solution`, `hints` | Interactive copy of the **real Godot editor** (see below). |

Rules for `code`/`fix`: the script is instantiated (base type from `extends`, so use `extends Node`), added to the tree
so `_ready()` runs, then checks run. **The `solution` must pass all checks and the `starter` must fail at least one** —
a validator enforces this.

### Checks (for `code`, `fix`, `stage`)

Evaluated in order; the first failure's message is shown to the learner (write friendly `msg`s).

- `{"output": ["line 1", "line 2"]}` — printed lines must match exactly (trailing spaces/blank lines ignored).
- `{"output_has": "text"}`
- `{"code_has": "regex", "msg": "Use a for loop!"}` / `{"code_lacks": "regex", "msg": "..."}` — regex on the code with comments removed (string contents are kept).
- `{"call": "func_name", "args": [2, 3], "expect": 5, "msg": "optional"}` — calls the learner's function (numbers compared approximately).
- `{"var": "health", "expect": 100}` — member variable value after `_ready`.
- `{"custom": func(ctx): return "" if ok else "failure message"}` — `ctx` keys: `output` (Array[String]),
  `code` (String), `node` (the learner's object), `stage` (stage node or null), `time` (float).
- Stage only: `{"reach_goal": true}`, `{"all_coins": true}` (optional `"msg"`).

Godot facts to get expected output right: `print(a, b)` joins **without** spaces; `7 / 2` → `3`; `7 / 2.0` → `3.5`;
`print(3.0)` → `3.0`; `print(true)` → `true`; `print([1, 2])` → `[1, 2]`; `print({"a": 1})` → `{ "a": 1 }`;
`print(Vector2(1, 2))` → `(1.0, 2.0)`; `"%s has %d hp" % ["Bit", 5]` → `Bit has 5 hp`.

### Stage steps

A 640x360 stage (origin top-left, y grows **down**). The learner's script (`extends Node2D`) is attached to **Bit**,
a 64x64 robot drawn centred on its position. Its parent is the Stage node:
- `get_parent().coins_left: int`, `get_parent().goal_hit: bool`, `get_parent().elapsed: float`
- signals `get_parent().coin_collected(coins_left: int)`, `get_parent().goal_reached()`
- Coins are collected when Bit is within 28 px; the goal flag within 36 px.

`setup`: `{"start": Vector2(80, 180), "goal": Vector2(560, 180) (optional), "coins": [Vector2, ...] (optional),
"input": true (optional: shows "use arrow keys" — input works via Input.is_action_pressed("ui_left") etc.)}`.
The run passes as soon as every check passes, fails if `seconds` runs out. Learner-input steps should use
`seconds` ~20 and a custom check the solution can't satisfy without keys are NOT allowed — the validator runs the
solution without a keyboard, so input-based steps must still pass with the solution alone (e.g. check that the code
uses `Input.is_action_pressed` via `code_has`, and that something observable happens). Prefer non-input checks.

### Editor steps (Godot editor simulator)

`editor_sim/editor_sim.gd` — `class_name EditorSim extends Control` — a faithful, interactive mini Godot 4 editor:
Scene dock (tree, Add Node `+` dialog with search, instantiate scene, attach script), FileSystem dock (sandbox assets +
saved scenes, drag onto Inspector fields), 2D viewport (select, drag to move, zoom/pan, game-window frame 1152x648),
Script editor, Inspector (curated real properties), Node dock (signals → connect dialog, auto-creates
`_on_<node>_<signal>` like Godot), Output panel, Project Settings > Input Map, Play/Stop (runs the scene for real in a
game window with physics, input, scripts, signals).

Supported 2D/general node types: Node, Node2D, Sprite2D, CharacterBody2D, StaticBody2D, RigidBody2D, Area2D,
CollisionShape2D, Camera2D, Timer, Label, Button, ColorRect, CanvasLayer, AudioStreamPlayer, Marker2D, CPUParticles2D,
AnimationPlayer (bonus).

**3D** (the editor switches the center to a 3D viewport like Godot's "3D" workspace when the scene root is a Node3D):
Node3D, MeshInstance3D, Camera3D, DirectionalLight3D, OmniLight3D, WorldEnvironment, CharacterBody3D, StaticBody3D,
RigidBody3D, Area3D, CollisionShape3D, CSGBox3D, CSGSphere3D, CSGCylinder3D, Label3D, Marker3D.
3D props: `position`/`rotation_degrees`/`scale` (Vector3); MeshInstance3D `"mesh": "box" | "sphere" | "cylinder" |
"capsule" | "plane"` plus `"mesh_size": Vector3` (box/plane use x,z; sphere/capsule/cylinder use x as radius*2 and y as
height) and `"color": Color` (sets a StandardMaterial3D albedo); CSG* nodes: `size`/`radius`/`height`, `"color"`,
`use_collision`; CollisionShape3D `"shape": "box" | "sphere" | "capsule"` plus `"shape_size": Vector3` /
`"shape_radius"` / `"shape_height"`; lights `light_energy`, `light_color`, `shadow_enabled`; Camera3D `current`, `fov`;
WorldEnvironment gets a default sky environment automatically. The 3D viewport: orbit with right/middle drag,
zoom with wheel, click to select, move gizmo-free by dragging selected node on the ground plane (bonus), grid + axes.
3D play runs real 3D physics (default gravity 9.8) in the game window.

Editor step fields:
- `project`: preset `{"scenes": {"main.tscn": NODE, ...}, "open": "main.tscn", "actions": {"jump": ["Space"]}}`
  where NODE = `{"type": "Node2D", "name": "Main", "props": {"position": Vector2(100, 50)}, "script": "src",
  "children": [NODE...]}` or `{"instance": "coin.tscn", "name": "Coin", "props": {...}}`.
  `{}` = brand-new empty project (editor shows "Create Root Node: 2D Scene / User Interface / Other Node").
  Texture/stream props accept a sandbox file path string: `"texture": "res://coin.svg"`.
  Collision shapes: `"shape": "rect"` or `"circle"` plus `"shape_size": Vector2` / `"shape_radius": float`.
- `goals`: `[{"text": "Add a Sprite2D under Player", "check": func(ed): return ed.find("Player/Sprite2D") is Sprite2D}, ...]`
  shown as a live checklist; the step passes when all are true. Add `"play": true` to a goal that needs the game
  running (validator presses Play and waits ~2 s before testing it). Add `"manual": true` for goals that need the
  keyboard during play (validator skips them; keep them rare).
- `solution`: `func(ed): ...` performs the whole task with the action API below (used by the validator and the
  "Show me" button). It must make every non-manual goal pass.

EditorSim query API (for goal checks; paths are relative to the current scene's root, `""`/`"."` = root):
`root() -> Node`, `find(path) -> Node|null`, `find_type(type) -> Node|null` (any depth incl. root),
`count_type(type) -> int`, `script_of(node_or_path) -> String`, `has_connection(from_path, signal_name, method := "") -> bool`,
`scene_names() -> PackedStringArray`, `current_scene() -> String`, `selected() -> Node`, `texture_name(node) -> String`
(e.g. "coin.svg" or ""), `input_actions() -> PackedStringArray`, `is_playing: bool`, `play_time: float`,
`times_played: int`, `play_root() -> Node`, `play_find(path) -> Node`, `output: Array[String]` (all lines printed).
Edited nodes are real Godot nodes (scripts are stored, not running), so checks may read real properties
(`ed.find("Player").position.x > 300`, `(ed.find("Player/CollisionShape2D") as CollisionShape2D).shape is RectangleShape2D`).

EditorSim action API (for solutions): `new_scene(root_type, root_name := "")`, `add_node(parent_path, type, name := "") -> Node`,
`rename_node(path, new_name)`, `delete_node(path)`, `reparent_node(path, new_parent_path)`, `set_prop(path, prop, value)`
(also `"shape"`, `"shape_size"`, `"shape_radius"`, path strings for textures/streams), `select(path)`,
`attach_script(path, source := "")` (`""` = Godot's default template for that type), `set_script_source(path, source)`,
`connect_signal(from_path, signal_name, to_path, method := "")`, `save_scene(file_name)`, `open_scene(file_name)`,
`instantiate_scene(file_name, parent_path) -> Node`, `add_input_action(name, keys: Array)` (keys like `"Space"`, `"A"`,
`"Left"`), `play()`, `stop()`.

## Curriculum (16 worlds: simple 2D game → full 3D puzzle game)

1. **w01 Welcome to Godot** — what an engine is; nodes & scenes; the editor layout; create a 2D scene; add a Sprite2D, give it a texture, move it with the Inspector; press Play. (mostly `read`/`quiz`/`editor`)
2. **w02 Your First Script** — attach a script, `extends`, `func _ready():`, `print()`, strings, comments, the Output panel, indentation.
3. **w03 Variables & Math** — `var`, changing values, `+ - * / %`, int vs float, text + `str()`, typed vars `: int`, `:=`, `const`, `%` formatting.
4. **w04 Making Decisions** — bools, comparisons, `if/elif/else`, `and/or/not`, `match`.
5. **w05 Loops** — `for i in range()`, ranges with start/step, looping arrays, `while`, `break/continue`, nested loops.
6. **w06 Functions** — define/call, parameters, `return`, typed params & defaults, functions calling functions.
7. **w07 Arrays & Dictionaries** — arrays (index, append, size, has, erase, sort, loops), dictionaries (keys, update, loop), inventory boss.
8. **w08 Making Things Move** — `_process(delta)`, `position`, `Vector2`, speed × delta, rotation/scale/modulate, `Input.is_action_pressed`, normalized direction. (`stage` + `editor`)
9. **w09 Physics Bodies** — CharacterBody2D + CollisionShape2D, StaticBody2D floor, `velocity`, gravity, `move_and_slide()`, `is_on_floor()`, jump, Input Map actions.
10. **w10 Signals** — what signals are; Node dock connect (Button `pressed`, Timer `timeout`, Area2D `body_entered`); custom `signal`, `.emit()`, `.connect()`; coin pickup with `queue_free()`.
11. **w11 Scenes & Instancing** — scenes as blueprints; save a scene; instantiate in the editor; `preload` + `instantiate()` + `add_child()` from code; spawner with Timer; `get_node`/`$`; groups.
12. **w12 Make a Real 2D Game** — UI with CanvasLayer + Label score, AudioStreamPlayer sounds, Camera2D follow, win/lose; boss: build "Coin Climber" (player, platforms, coins, score, sounds) end to end.
13. **w13 Hello, 3D!** — the third axis; Node3D, Vector3 (x right, y UP, z toward camera), MeshInstance3D + meshes + materials, Camera3D, DirectionalLight3D, WorldEnvironment; build a little diorama; rotate things in `_process`.
14. **w14 3D Player** — CharacterBody3D + CollisionShape3D, StaticBody3D/CSG floor with `use_collision`, velocity with Vector3, gravity, `move_and_slide()`, WASD via Input Map + `Input.get_vector()`, camera that follows, jump.
15. **w15 Puzzle Mechanics** — grid thinking (snapping positions, `Vector3i`), pushable crates, pressure plates with Area3D `body_entered`/`body_exited`, doors that open via signals + Tween (`create_tween().tween_property`), groups (`add_to_group`, `get_tree().get_nodes_in_group`), checking a win condition, undo/reset with `get_tree().reload_current_scene()` concept.
16. **w16 Full 3D Puzzle Game** — level design, a goal tile, level counter UI (CanvasLayer/Label over 3D), sounds, moving to the next level (instancing level scenes), polish (lights, colours, particles); boss: build "Crate Quest", a complete 3D sokoban-style puzzle game end to end.

## Fun & feel guidelines

Short steps; frequent wins; game-themed examples (health, coins, slimes, jumping, loot); celebrate; every concept is
used right away; boss lessons feel like building something real; sprinkle jokes and "pro tips" from Bit sparingly.
