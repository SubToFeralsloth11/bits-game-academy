class_name BitFace
extends Control
## Bit, the robot mascot. Drawn procedurally: blinks, bobs, looks at the mouse, shows moods and wears hats.

@export var mood := "normal": # normal, happy, sad, think, wow, love
	set(v):
		mood = v
		queue_redraw()
@export var bob := true
var skin_override := Color(0, 0, 0, 0)
var hat_override := ""

var _t := 0.0
var _blink := 0.0
var _next_blink := 2.0
var _look := Vector2.ZERO
var _jump := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_t = randf() * 10.0


func hop() -> void:
	_jump = 1.0


func react(new_mood: String, hold := 1.6) -> void:
	mood = new_mood
	hop()
	var stamp := Time.get_ticks_msec()
	set_meta("mood_stamp", stamp)
	await get_tree().create_timer(hold).timeout
	if is_instance_valid(self) and get_meta("mood_stamp", 0) == stamp:
		mood = "normal"


func _process(delta: float) -> void:
	_t += delta
	_next_blink -= delta
	if _next_blink <= 0:
		_blink = 1.0
		_next_blink = randf_range(2.0, 4.5)
	_blink = maxf(0.0, _blink - delta * 7.0)
	_jump = maxf(0.0, _jump - delta * 2.2)
	if is_visible_in_tree():
		var m := get_local_mouse_position() - size / 2
		_look = _look.lerp((m / maxf(size.x, 1.0)).limit_length(1.0), delta * 6.0)
		queue_redraw()


func _draw() -> void:
	var s := minf(size.x, size.y)
	if s <= 4:
		return
	var skin: Color = skin_override if skin_override.a > 0 else Game.skin_color()
	var hat: String = hat_override if hat_override != "" else str(Game.data.get("hat", "none"))
	var hop_y := -sin(_jump * PI) * s * 0.18
	var bob_y := sin(_t * 2.4) * s * 0.025 if bob else 0.0
	var o := Vector2((size.x - s) / 2, (size.y - s) / 2 + bob_y + hop_y)
	var outline := Color("#1d2b44")
	var lw := maxf(1.5, s * 0.035)
	# shadow
	var sh_w := s * 0.55 * (1.0 - _jump * 0.3)
	draw_set_transform(Vector2(size.x / 2, (size.y + s) / 2 - s * 0.03), 0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, sh_w / 2, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	# antenna
	var top := o + Vector2(s * 0.5, s * 0.2)
	var tip := o + Vector2(s * 0.5 + sin(_t * 3.0) * s * 0.03, s * 0.06)
	draw_line(top, tip, outline, lw, true)
	var glow := Color("#ffd166").lerp(Color.WHITE, 0.35 + 0.35 * sin(_t * 4.0))
	draw_circle(tip, s * 0.085, Color(glow, 0.25))
	draw_circle(tip, s * 0.055, glow)
	# legs
	for lx in [0.3, 0.6]:
		var leg := StyleBoxFlat.new()
		leg.bg_color = skin.darkened(0.25)
		leg.set_corner_radius_all(int(s * 0.05))
		leg.border_color = outline
		leg.set_border_width_all(int(lw))
		leg.draw(get_canvas_item(), Rect2(o + Vector2(s * lx, s * 0.74), Vector2(s * 0.12, s * 0.18)))
	# head/body
	var body := StyleBoxFlat.new()
	body.bg_color = skin
	body.set_corner_radius_all(int(s * 0.19))
	body.border_color = outline
	body.set_border_width_all(int(lw * 1.2))
	body.anti_aliasing = true
	var head_rect := Rect2(o + Vector2(s * 0.12, s * 0.18), Vector2(s * 0.76, s * 0.6))
	body.draw(get_canvas_item(), head_rect)
	# cheeks highlight
	draw_circle(o + Vector2(s * 0.22, s * 0.3), s * 0.03, Color(1, 1, 1, 0.45))
	# screen
	var scr := StyleBoxFlat.new()
	scr.bg_color = Color("#1d2b44")
	scr.set_corner_radius_all(int(s * 0.12))
	scr.anti_aliasing = true
	var screen := Rect2(o + Vector2(s * 0.23, s * 0.29), Vector2(s * 0.54, s * 0.36))
	scr.draw(get_canvas_item(), screen)
	var eye_col := Color("#7ff5ff")
	var look := _look * s * 0.035
	var le := screen.position + Vector2(screen.size.x * 0.3, screen.size.y * 0.45) + look
	var re := screen.position + Vector2(screen.size.x * 0.7, screen.size.y * 0.45) + look
	var ew := s * 0.06
	var eh := s * 0.085 * (1.0 - _blink)
	match mood:
		"happy", "love":
			for e in [le, re]:
				_arc(e + Vector2(0, eh * 0.3), ew, PI, TAU, eye_col if mood == "happy" else Color("#ff7aa8"), lw * 1.4)
		"sad":
			for i in 2:
				var e: Vector2 = [le, re][i]
				draw_rect(Rect2(e - Vector2(ew, eh * 0.4), Vector2(ew * 2, maxf(eh * 0.9, 1.0))), eye_col)
				var d := -1 if i == 0 else 1
				draw_line(e + Vector2(-ew * 1.1, -eh * 0.6 + d * ew * 0.4), e + Vector2(ew * 1.1, -eh * 0.6 - d * ew * 0.4), Color("#1d2b44"), lw * 1.6)
		"wow":
			for e in [le, re]:
				draw_circle(e, ew * 1.25, eye_col)
				draw_circle(e - Vector2(ew * 0.3, ew * 0.4), ew * 0.4, Color.WHITE)
		"think":
			_ellipse(le, ew, eh, eye_col)
			draw_rect(Rect2(re - Vector2(ew, lw * 0.6), Vector2(ew * 2, lw * 1.4)), eye_col)
		_:
			_ellipse(le, ew, eh, eye_col)
			_ellipse(re, ew, eh, eye_col)
			if eh > ew * 0.6:
				draw_circle(le + Vector2(ew * 0.35, -eh * 0.35), ew * 0.32, Color.WHITE)
				draw_circle(re + Vector2(ew * 0.35, -eh * 0.35), ew * 0.32, Color.WHITE)
	# mouth
	var mc := screen.position + Vector2(screen.size.x * 0.5, screen.size.y * 0.8) + look * 0.5
	match mood:
		"happy", "love":
			_arc(mc - Vector2(0, s * 0.03), s * 0.06, 0, PI, eye_col, lw * 1.2)
		"sad":
			_arc(mc + Vector2(0, s * 0.03), s * 0.05, PI, TAU, eye_col, lw * 1.2)
		"wow":
			draw_circle(mc, s * 0.03, eye_col)
		"think":
			draw_line(mc - Vector2(s * 0.04, 0), mc + Vector2(s * 0.04, -s * 0.015), eye_col, lw)
	if mood == "love":
		for i in 3:
			var hp := o + Vector2(s * (0.15 + i * 0.35), s * (0.12 - fmod(_t * 0.3 + i * 0.3, 1.0) * 0.15))
			draw_circle(hp, s * 0.03, Color("#ff7aa8"))
	_draw_hat(hat, o, s, outline, lw)


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	if ry < 1.0:
		draw_line(c - Vector2(rx, 0), c + Vector2(rx, 0), col, 2.0)
		return
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _arc(c: Vector2, r: float, a0: float, a1: float, col: Color, w: float) -> void:
	draw_arc(c, r, a0, a1, 16, col, w, true)


func _draw_hat(hat: String, o: Vector2, s: float, outline: Color, lw: float) -> void:
	var top := o + Vector2(s * 0.5, s * 0.19)
	match hat:
		"cap":
			draw_colored_polygon(_half_disc(top + Vector2(0, s * 0.02), s * 0.3), Color("#ef476f"))
			draw_rect(Rect2(top + Vector2(-s * 0.02, -s * 0.01), Vector2(s * 0.42, s * 0.06)), Color("#c9184a"))
			draw_circle(top - Vector2(0, s * 0.27), s * 0.03, Color("#ffd166"))
		"party":
			var pts := PackedVector2Array([top + Vector2(-s * 0.17, s * 0.02), top + Vector2(s * 0.17, s * 0.02), top + Vector2(0, -s * 0.36)])
			draw_colored_polygon(pts, Color("#9b5de5"))
			draw_line(top + Vector2(-s * 0.1, -s * 0.08), top + Vector2(s * 0.06, -s * 0.14), Color("#ffd166"), lw * 1.5)
			draw_line(top + Vector2(-s * 0.05, -s * 0.2), top + Vector2(s * 0.04, -s * 0.24), Color("#00f5d4"), lw * 1.5)
			draw_circle(top + Vector2(0, -s * 0.37), s * 0.05, Color("#ffd166"))
		"crown":
			var b := top + Vector2(0, s * 0.03)
			var pts := PackedVector2Array([b + Vector2(-s * 0.22, 0), b + Vector2(-s * 0.24, -s * 0.2), b + Vector2(-s * 0.11, -s * 0.09),
				b + Vector2(0, -s * 0.25), b + Vector2(s * 0.11, -s * 0.09), b + Vector2(s * 0.24, -s * 0.2), b + Vector2(s * 0.22, 0)])
			draw_colored_polygon(pts, Color("#f4b400"))
			draw_polyline(pts + PackedVector2Array([pts[0]]), Color("#8a5a00"), lw, true)
			draw_circle(b + Vector2(0, -s * 0.07), s * 0.03, Color("#ef476f"))
		"wizard":
			var b := top + Vector2(0, s * 0.03)
			draw_colored_polygon(PackedVector2Array([b + Vector2(-s * 0.2, 0), b + Vector2(s * 0.2, 0), b + Vector2(s * 0.12, -s * 0.45)]), Color("#3a0ca3"))
			draw_rect(Rect2(b + Vector2(-s * 0.3, -s * 0.02), Vector2(s * 0.6, s * 0.05)), Color("#4361ee"))
			draw_colored_polygon(UI.star_points(b + Vector2(0, -s * 0.18), s * 0.06, s * 0.025), Color("#ffd166"))
		"headphones":
			draw_arc(o + Vector2(s * 0.5, s * 0.42), s * 0.43, PI * 1.08, PI * 1.92, 24, Color("#2b2d42"), lw * 2.4, true)
			for x in [0.08, 0.92]:
				var sb := StyleBoxFlat.new()
				sb.bg_color = Color("#ef476f")
				sb.set_corner_radius_all(int(s * 0.05))
				sb.draw(get_canvas_item(), Rect2(o + Vector2(s * x - s * 0.06, s * 0.34), Vector2(s * 0.12, s * 0.2)))
		"propeller":
			draw_colored_polygon(_half_disc(top + Vector2(0, s * 0.02), s * 0.2), Color("#06d6a0"))
			draw_line(top + Vector2(0, -s * 0.17), top + Vector2(0, -s * 0.24), outline, lw)
			var spin := _t * 14.0
			var blade := Vector2(cos(spin), 0) * s * 0.18
			draw_line(top + Vector2(0, -s * 0.25) - blade, top + Vector2(0, -s * 0.25) + blade, Color("#ef476f"), lw * 2.0)


func _half_disc(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts
