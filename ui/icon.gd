class_name Icon
extends Control
## Small vector icons drawn in code (no emoji/font dependence).

var kind := "star"
var color := Color.WHITE
var animate := false
var _t := 0.0


static func make(k: String, px := 28, col := Color(0, 0, 0, 0), anim := false) -> Icon:
	var i := Icon.new()
	i.kind = k
	i.custom_minimum_size = Vector2(px, px)
	i.color = col
	i.animate = anim
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _process(delta: float) -> void:
	if animate:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var s := minf(size.x, size.y)
	var c := size / 2
	match kind:
		"star", "star_empty":
			var col := UI.GOLD if kind == "star" else Color("#3a4166")
			if color.a > 0:
				col = color
			var pts := UI.star_points(c + Vector2(0, s * 0.04), s * 0.5, s * 0.22)
			draw_colored_polygon(pts, col)
			draw_polyline(pts + PackedVector2Array([pts[0]]), col.darkened(0.35), maxf(1.5, s * 0.06), true)
			if kind == "star":
				draw_circle(c + Vector2(-s * 0.1, -s * 0.06), s * 0.06, Color(1, 1, 1, 0.6))
		"coin":
			draw_circle(c, s * 0.48, Color("#c98a00"))
			draw_circle(c, s * 0.4, Color("#ffd54f"))
			draw_rect(Rect2(c + Vector2(-s * 0.06, -s * 0.2), Vector2(s * 0.12, s * 0.4)), Color("#c98a00"))
		"flame":
			var flick := sin(_t * 12.0) * s * 0.03
			var col := color if color.a > 0 else Color("#ff9f1c")
			var outer := PackedVector2Array()
			var inner := PackedVector2Array()
			for i in 24:
				var a := TAU * i / 24.0
				var r := s * 0.32
				var p := Vector2(cos(a) * r, sin(a) * r * 1.0)
				if p.y < 0:
					p.x *= 1.0 + p.y / (s * 0.32) * 0.9
					p.y *= 1.9
				outer.append(c + Vector2(0, s * 0.12) + p + Vector2(flick * (1 if p.y < -s * 0.2 else 0), 0))
				inner.append(c + Vector2(0, s * 0.22) + p * 0.55)
			draw_colored_polygon(outer, col)
			draw_colored_polygon(inner, Color("#ffd166") if color.a == 0 else col.lightened(0.5))
		"lock":
			var col := color if color.a > 0 else Color("#6b7499")
			draw_arc(c + Vector2(0, -s * 0.08), s * 0.2, PI, TAU, 16, col, s * 0.09, true)
			var sb := StyleBoxFlat.new()
			sb.bg_color = col
			sb.set_corner_radius_all(int(s * 0.08))
			sb.draw(get_canvas_item(), Rect2(c + Vector2(-s * 0.3, -s * 0.08), Vector2(s * 0.6, s * 0.46)))
			draw_circle(c + Vector2(0, s * 0.13), s * 0.06, UI.BG)
		"trophy":
			var g := Color("#f4b400")
			draw_rect(Rect2(c + Vector2(-s * 0.06, s * 0.1), Vector2(s * 0.12, s * 0.2)), g.darkened(0.2))
			draw_rect(Rect2(c + Vector2(-s * 0.24, s * 0.3), Vector2(s * 0.48, s * 0.12)), g.darkened(0.3))
			var cup := PackedVector2Array()
			for i in 17:
				var a := PI * i / 16.0
				cup.append(c + Vector2(cos(a) * s * 0.3, -s * 0.38 + sin(a) * s * 0.5))
			draw_colored_polygon(cup, g)
			draw_arc(c + Vector2(-s * 0.3, -s * 0.18), s * 0.12, PI * 0.5, PI * 1.5, 12, g, s * 0.06)
			draw_arc(c + Vector2(s * 0.3, -s * 0.18), s * 0.12, -PI * 0.5, PI * 0.5, 12, g, s * 0.06)
			draw_circle(c + Vector2(-s * 0.1, -s * 0.22), s * 0.05, Color(1, 1, 1, 0.5))
		"play":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.25, -s * 0.32), c + Vector2(s * 0.33, 0), c + Vector2(-s * 0.25, s * 0.32)]), color if color.a > 0 else Color.WHITE)
		"bolt":
			var col := color if color.a > 0 else UI.GOLD
			draw_colored_polygon(PackedVector2Array([c + Vector2(s * 0.08, -s * 0.48), c + Vector2(-s * 0.28, s * 0.06), c + Vector2(-s * 0.02, s * 0.06),
				c + Vector2(-s * 0.1, s * 0.48), c + Vector2(s * 0.28, -s * 0.08), c + Vector2(s * 0.02, -s * 0.08)]), col)
		"crown":
			var col := color if color.a > 0 else UI.GOLD
			var b := c + Vector2(0, s * 0.22)
			draw_colored_polygon(PackedVector2Array([b + Vector2(-s * 0.4, 0), b + Vector2(-s * 0.44, -s * 0.5), b + Vector2(-s * 0.2, -s * 0.25),
				b + Vector2(0, -s * 0.6), b + Vector2(s * 0.2, -s * 0.25), b + Vector2(s * 0.44, -s * 0.5), b + Vector2(s * 0.4, 0)]), col)
		"check":
			var col := color if color.a > 0 else UI.GOOD
			draw_polyline(PackedVector2Array([c + Vector2(-s * 0.3, 0), c + Vector2(-s * 0.08, s * 0.24), c + Vector2(s * 0.32, -s * 0.24)]), col, s * 0.14, true)
		"cross":
			var col := color if color.a > 0 else UI.BAD
			draw_line(c + Vector2(-s * 0.26, -s * 0.26), c + Vector2(s * 0.26, s * 0.26), col, s * 0.13, true)
			draw_line(c + Vector2(s * 0.26, -s * 0.26), c + Vector2(-s * 0.26, s * 0.26), col, s * 0.13, true)
		"bulb":
			var col := color if color.a > 0 else UI.GOLD
			draw_circle(c + Vector2(0, -s * 0.08), s * 0.3, col)
			draw_rect(Rect2(c + Vector2(-s * 0.14, s * 0.2), Vector2(s * 0.28, s * 0.18)), Color("#b0b8e0"))
			draw_line(c + Vector2(-s * 0.08, s * 0.05), c + Vector2(0, -s * 0.12), Color(1, 1, 1, 0.7), s * 0.05)
		"gear":
			var col := color if color.a > 0 else UI.MUTED
			for i in 8:
				var a := TAU * i / 8.0 + _t
				draw_line(c, c + Vector2(cos(a), sin(a)) * s * 0.46, col, s * 0.16)
			draw_circle(c, s * 0.32, col)
			draw_circle(c, s * 0.13, UI.PANEL2)
		"back":
			var col := color if color.a > 0 else UI.TEXT
			draw_polyline(PackedVector2Array([c + Vector2(s * 0.14, -s * 0.3), c + Vector2(-s * 0.16, 0), c + Vector2(s * 0.14, s * 0.3)]), col, s * 0.12, true)
		"cube":
			var col := color if color.a > 0 else UI.TEAL
			var t := c + Vector2(0, -s * 0.42)
			var l := c + Vector2(-s * 0.38, -s * 0.2)
			var r := c + Vector2(s * 0.38, -s * 0.2)
			var m := c
			draw_colored_polygon(PackedVector2Array([t, r, m, l]), col.lightened(0.25))
			draw_colored_polygon(PackedVector2Array([l, m, m + Vector2(0, s * 0.44), l + Vector2(0, s * 0.44)]), col)
			draw_colored_polygon(PackedVector2Array([m, r, r + Vector2(0, s * 0.44), m + Vector2(0, s * 0.44)]), col.darkened(0.3))
