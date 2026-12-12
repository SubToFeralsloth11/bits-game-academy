class_name Confetti
extends Control
## Full-screen particle layer: confetti bursts, sparkles and floating "+XP" texts.

const COLORS := [Color("#ffd166"), Color("#ef476f"), Color("#06d6a0"), Color("#118ab2"), Color("#9b5de5"), Color("#4ecdc4"), Color("#ff9f1c")]

var _parts: Array = [] # [pos, vel, rot, spin, color, size, life, max_life, kind]
var _texts: Array = [] # [pos, text, color, life, size]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Already in the tree here: plain set_anchors_preset() would keep the old 0x0 rect, so rain()
	# spawned every piece at x = 0 and it all fell in a clump down the left edge.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Pops confetti upwards from `at` in a cone, so it rains back down around that spot.
func burst(at: Vector2, count := 80, power := 650.0) -> void:
	for i in count:
		var a := -PI / 2.0 + randf_range(-0.9, 0.9)
		var v := Vector2(cos(a), sin(a)) * randf_range(power * 0.45, power)
		_parts.append([at, v, randf() * TAU, randf_range(-12, 12), COLORS.pick_random(), randf_range(6, 12), 0.0, randf_range(1.4, 2.4), randi() % 3])


func rain(count := 140) -> void:
	for i in count:
		var p := Vector2(randf() * size.x, randf_range(-size.y * 0.6, -10))
		_parts.append([p, Vector2(randf_range(-60, 60), randf_range(150, 320)), randf() * TAU, randf_range(-8, 8), COLORS.pick_random(), randf_range(6, 12), 0.0, randf_range(3.0, 4.5), randi() % 3])


func sparkle(at: Vector2, count := 14, color := Color("#ffd166")) -> void:
	for i in count:
		var a := randf() * TAU
		_parts.append([at, Vector2(cos(a), sin(a)) * randf_range(80, 260), 0.0, 0.0, color, randf_range(3, 6), 0.0, randf_range(0.4, 0.8), 3])


func float_text(at: Vector2, text: String, color := Color("#ffd166"), font_size := 30) -> void:
	_texts.append([at, text, color, 0.0, font_size])


func _process(delta: float) -> void:
	if _parts.is_empty() and _texts.is_empty():
		return
	for p in _parts:
		p[6] += delta
		if p[8] == 3:
			p[1] *= 0.9
		else:
			p[1].y += 900.0 * delta
			# Air drag (frame-rate independent): sideways speed dies out within about a second.
			p[1].x *= exp(-2.5 * delta)
			p[1].y = minf(p[1].y, 420.0 if p[8] != 2 else 260.0)
		p[0] += p[1] * delta
		p[2] += p[3] * delta
	_parts = _parts.filter(func(p): return p[6] < p[7])
	for t in _texts:
		t[3] += delta
		t[0].y -= 60.0 * delta
	_texts = _texts.filter(func(t): return t[3] < 1.2)
	queue_redraw()


func _draw() -> void:
	for p in _parts:
		var alpha := clampf((p[7] - p[6]) / 0.4, 0.0, 1.0)
		var c: Color = p[4]
		c.a = alpha
		var s: float = p[5]
		match p[8]:
			0:
				draw_set_transform(p[0], p[2], Vector2(1, absf(sin(p[2] * 2.0)) + 0.2))
				draw_rect(Rect2(-s / 2, -s / 4, s, s / 2), c)
			1:
				draw_set_transform(p[0], p[2], Vector2.ONE)
				draw_circle(Vector2.ZERO, s * 0.4, c)
			2:
				draw_set_transform(p[0], p[2], Vector2.ONE)
				draw_colored_polygon(UI.star_points(Vector2.ZERO, s * 0.7, s * 0.3), c)
			3:
				draw_set_transform(p[0], 0, Vector2.ONE)
				draw_circle(Vector2.ZERO, s * alpha, c)
	draw_set_transform(Vector2.ZERO)
	for t in _texts:
		var a := clampf(1.2 - t[3], 0.0, 1.0)
		var f := UI.black()
		var sz: int = t[4]
		var w := f.get_string_size(t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		var pos: Vector2 = t[0] - Vector2(w / 2, 0)
		draw_string_outline(f, pos, t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 6, Color(0, 0, 0, a * 0.7))
		var c: Color = t[2]
		c.a = a
		draw_string(f, pos, t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)
