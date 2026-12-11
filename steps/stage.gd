class_name Stage
extends Node2D
## Mini world for "stage" steps: Bit (driven by learner code), coins and a goal flag.

signal coin_collected(coins_left: int)
signal goal_reached

const SIZE := Vector2(640, 360)

var coins_left := 0
var goal_hit := false
var elapsed := 0.0
var running := false
var bit: Node2D
var _coins: Array[Sprite2D] = []
var _goal: Sprite2D
var _setup: Dictionary = {}
var _trail: Array = []
var _fx: Array = [] # [pos, t, color]


func _ready() -> void:
	add_to_group("touch_game")


## Mobile's on-screen game pad shows while a stage that reads input runs.
func wants_touch_pad() -> bool:
	return running and _setup.get("input", false)


func reset(setup: Dictionary) -> void:
	_setup = setup
	running = false
	if is_instance_valid(bit):
		bit.queue_free()
	bit = null
	for c in _coins:
		c.queue_free()
	_coins.clear()
	if _goal:
		_goal.queue_free()
		_goal = null
	_trail.clear()
	coins_left = 0
	goal_hit = false
	elapsed = 0.0
	for p in setup.get("coins", []):
		var s := Sprite2D.new()
		s.texture = load(Sandbox.ASSET_DIR + "coin.svg")
		s.position = p
		add_child(s)
		_coins.append(s)
	coins_left = _coins.size()
	if setup.has("goal"):
		_goal = Sprite2D.new()
		_goal.texture = load(Sandbox.ASSET_DIR + "flag.svg")
		_goal.position = setup.goal
		_goal.offset = Vector2(8, -20)
		add_child(_goal)
	_ghost_preview()
	queue_redraw()


func _ghost_preview() -> void:
	# Show where Bit starts before the code runs.
	var ghost := Sprite2D.new()
	ghost.name = "Ghost"
	ghost.texture = load(Sandbox.ASSET_DIR + "bit.svg")
	ghost.position = _setup.get("start", Vector2(80, 180))
	ghost.modulate = Color(1, 1, 1, 0.9)
	add_child(ghost)
	bit = ghost


## Attaches learner object `node` (a Node2D with script) as Bit and starts the simulation.
func start(node: Node2D) -> void:
	if is_instance_valid(bit):
		bit.queue_free()
	bit = node
	bit.position = _setup.get("start", Vector2(80, 180))
	var body := Sprite2D.new()
	body.name = "BitBody"
	body.texture = load(Sandbox.ASSET_DIR + "bit.svg")
	bit.add_child(body)
	elapsed = 0.0
	running = true
	add_child(bit)


func stop() -> void:
	running = false
	if is_instance_valid(bit):
		bit.process_mode = Node.PROCESS_MODE_DISABLED


func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in _coins.size():
		var c := _coins[i]
		if is_instance_valid(c):
			c.scale.x = absf(cos(t * 3.0 + i))
			c.offset.y = sin(t * 4.0 + i) * 3.0
	if _goal:
		_goal.skew = sin(t * 3.0) * 0.06
	for f in _fx:
		f[1] += delta
	_fx = _fx.filter(func(f): return f[1] < 0.6)
	if running and is_instance_valid(bit):
		elapsed += delta
		var bp := bit.global_position
		if _trail.is_empty() or _trail[-1].distance_to(bp) > 6:
			_trail.append(bp)
			if _trail.size() > 40:
				_trail.pop_front()
		for c in _coins.duplicate():
			if is_instance_valid(c) and c.global_position.distance_to(bp) < 28:
				_coins.erase(c)
				_fx.append([c.position, 0.0, Color("#ffd166")])
				c.queue_free()
				coins_left -= 1
				Sfx.play("coin", 0.05)
				coin_collected.emit(coins_left)
		if _goal and not goal_hit and _goal.global_position.distance_to(bp) < 36:
			goal_hit = true
			_fx.append([_goal.position, 0.0, Color("#4ade80")])
			Sfx.play("correct")
			goal_reached.emit()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#1a2140"))
	var cell := 40.0
	for x in int(SIZE.x / cell) + 1:
		draw_line(Vector2(x * cell, 0), Vector2(x * cell, SIZE.y), Color(1, 1, 1, 0.05), 1)
	for y in int(SIZE.y / cell) + 1:
		draw_line(Vector2(0, y * cell), Vector2(SIZE.x, y * cell), Color(1, 1, 1, 0.05), 1)
	# axis hints
	draw_string(UI.mono(), Vector2(6, 16), "(0, 0)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.35))
	draw_string(UI.mono(), Vector2(SIZE.x - 92, SIZE.y - 8), "(640, 360)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.35))
	draw_string(UI.mono(), Vector2(SIZE.x - 48, 16), "x →", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.35))
	draw_string(UI.mono(), Vector2(6, SIZE.y - 8), "y ↓", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.35))
	for i in _trail.size():
		draw_circle(_trail[i], 3.0 * i / _trail.size(), Color(0.5, 0.95, 1.0, 0.35 * i / _trail.size()))
	for f in _fx:
		var k: float = f[1] / 0.6
		draw_arc(f[0], 10 + 40 * k, 0, TAU, 24, Color(f[2], 1.0 - k), 4)
	if goal_hit and _goal:
		draw_string(UI.black(), _goal.position + Vector2(-30, -60), "GOAL!", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.GOOD)
