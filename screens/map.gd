class_name MapScreen
extends Control
## The adventure map: worlds as banners, lessons as a winding path of nodes.

const COL_W := 820

var _col_w := float(COL_W)

var _scroll: ScrollContainer
var _current_node: Control
var _xp_bar: ProgressBar
var _xp_label: Label
var _lvl_label: Label
var _coin_label: Label
var _bit: BitFace


class LessonNode extends Control:
	var lesson: Dictionary
	var color: Color
	var state := "locked" # locked, open, current, done
	var hovered := false
	var _t := 0.0
	var _press_at := Vector2.INF
	signal clicked

	func _ready() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		# Only the current lesson animates; the rest redraw when hovered or not.
		set_process(state == "current")
		if Mobile.touch:
			# Let a drag that starts on a node scroll the map.
			mouse_filter = Control.MOUSE_FILTER_PASS
			return
		mouse_entered.connect(func():
			hovered = true
			queue_redraw()
			Sfx.play("hover"))
		mouse_exited.connect(func():
			hovered = false
			queue_redraw())

	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
			return
		if not Mobile.touch:
			if e.pressed:
				clicked.emit()
		elif e.pressed:
			_press_at = e.global_position
		elif e.global_position.distance_to(_press_at) < Mobile.TAP_SLOP:
			# Touch: open on release, and only if the finger didn't drag (scroll) in between.
			_press_at = Vector2.INF
			clicked.emit()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var boss: bool = lesson.get("boss", false)
		var r := 46.0 if boss else 38.0
		var c := Vector2(size.x / 2, r + 10)
		if hovered:
			r *= 1.06
		var base := color if state != "locked" else Color("#2c3352")
		if state == "current":
			var pr := r + 10 + sin(_t * 4.0) * 4
			draw_arc(c, pr, 0, TAU, 48, Color(color, 0.5), 5, true)
		# lip
		draw_circle(c + Vector2(0, 7), r, base.darkened(0.4))
		draw_circle(c, r, base)
		draw_circle(c + Vector2(-r * 0.3, -r * 0.35), r * 0.22, Color(1, 1, 1, 0.18 if state != "locked" else 0.05))
		var ic := r * 0.9
		match state:
			"locked":
				_icon("crown" if boss else "lock", c, ic, Color("#59618a"))
			"done":
				_icon("crown" if boss else "check", c, ic, Color.WHITE)
			_:
				_icon("crown" if boss else "play", c, ic, Color.WHITE)
		if state == "done":
			var st: int = Game.stars(lesson.id)
			for i in 3:
				var sp := c + Vector2((i - 1) * 22, r + 8 - (6 if i == 1 else 0))
				var pts := UI.star_points(sp, 10, 4.5)
				draw_colored_polygon(pts, UI.GOLD if i < st else Color("#3a4166"))
		var f := UI.bold()
		var title: String = lesson.title
		var fs := 16
		var w := f.get_string_size(title, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		var ty := c.y + r + (36 if state == "done" else 26)
		draw_string(f, Vector2(size.x / 2 - w / 2, ty), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.TEXT if state != "locked" else UI.MUTED)
		if state == "current":
			var label := "START" if not Game.is_done(lesson.id) else "REPLAY"
			var bw := 92.0
			var by := c.y - r - 46 + sin(_t * 3.0) * 4
			var sb := UI.box(Color.WHITE, 10)
			sb.draw(get_canvas_item(), Rect2(Vector2(size.x / 2 - bw / 2, by), Vector2(bw, 32)))
			draw_colored_polygon(PackedVector2Array([Vector2(size.x / 2 - 8, by + 31), Vector2(size.x / 2 + 8, by + 31), Vector2(size.x / 2, by + 40)]), Color.WHITE)
			var lw := UI.black().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			draw_string(UI.black(), Vector2(size.x / 2 - lw / 2, by + 22), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color.darkened(0.3))

	func _icon(k: String, c: Vector2, s: float, col: Color) -> void:
		match k:
			"play":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.22, -s * 0.3), c + Vector2(s * 0.32, 0), c + Vector2(-s * 0.22, s * 0.3)]), col)
			"check":
				draw_polyline(PackedVector2Array([c + Vector2(-s * 0.28, 0), c + Vector2(-s * 0.08, s * 0.22), c + Vector2(s * 0.3, -s * 0.22)]), col, s * 0.13, true)
			"lock":
				draw_arc(c + Vector2(0, -s * 0.08), s * 0.18, PI, TAU, 16, col, s * 0.08, true)
				draw_rect(Rect2(c + Vector2(-s * 0.26, -s * 0.08), Vector2(s * 0.52, s * 0.38)), col)
			"crown":
				var b := c + Vector2(0, s * 0.2)
				draw_colored_polygon(PackedVector2Array([b + Vector2(-s * 0.36, 0), b + Vector2(-s * 0.4, -s * 0.44), b + Vector2(-s * 0.18, -s * 0.22),
					b + Vector2(0, -s * 0.52), b + Vector2(s * 0.18, -s * 0.22), b + Vector2(s * 0.4, -s * 0.44), b + Vector2(s * 0.36, 0)]), col if state != "locked" else col)


class PathDrawer extends Control:
	var points: PackedVector2Array
	var colors: Array
	func _draw() -> void:
		for i in points.size() - 1:
			var a := points[i]
			var b := points[i + 1]
			var steps := 14
			for k in steps:
				if k % 2 == 1:
					continue
				var t0 := float(k) / steps
				var t1 := float(k + 1) / steps
				draw_line(_curve(a, b, t0), _curve(a, b, t1), colors[i], 8, true)

	func _curve(a: Vector2, b: Vector2, t: float) -> Vector2:
		var m := Vector2((a.x + b.x) / 2, (a.y + b.y) / 2)
		var c1 := Vector2(a.x, m.y)
		var c2 := Vector2(b.x, m.y)
		return a.bezier_interpolate(c1, c2, b, t)


func _ready() -> void:
	var root := UI.vbox(0)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	root.add_child(_top_bar())
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(center)
	var col := UI.vbox(18)
	_col_w = COL_W
	if Mobile.touch:
		_col_w = minf(COL_W, get_viewport_rect().size.x - 24)
		# Rebuild the map when the phone turns and the column no longer fits.
		Mobile.adapt(self, func(_narrow: bool):
			var w := minf(COL_W, get_viewport_rect().size.x - 24)
			if w != _col_w:
				_col_w = w
				AppMain.I.go("map"))
	col.custom_minimum_size.x = _col_w
	center.add_child(col)
	col.add_child(_hero())
	if Game.worlds.is_empty():
		col.add_child(UI.rich("[center]Lessons are still being written. Check back soon![/center]"))
	var current := Game.next_lesson()
	for w in Game.worlds:
		if w.index == 0:
			col.add_child(_chapter("CHAPTER 1", "Godot Basics & Your First 2D Game", UI.ACCENT))
		elif w.index == 12:
			col.add_child(_chapter("CHAPTER 2", "Into the Third Dimension: 3D Puzzle Games", UI.PURPLE))
		col.add_child(_world_banner(w))
		col.add_child(_lesson_path(w, current))
	var pad := Control.new()
	pad.custom_minimum_size.y = 160
	col.add_child(pad)
	_scroll_to_current.call_deferred()


func _top_bar() -> Control:
	var bar := UI.panel(Color(UI.PANEL, 0.92), 0, 8 if Mobile.touch else 12)
	var h := UI.hbox(16)
	# Phones: the screen buttons get their own (wrapping) row under the stats.
	var nav: Container = h
	# Portrait phones: streak, coins and settings join the wrapping row too, so the top row fits.
	var stats: Container = h
	if Mobile.touch:
		var rows := UI.vbox(8)
		rows.add_child(h)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 10)
		flow.add_theme_constant_override("v_separation", 8)
		flow.alignment = FlowContainer.ALIGNMENT_CENTER
		rows.add_child(flow)
		nav = flow
		if Mobile.narrow:
			stats = flow
		bar.add_child(rows)
	else:
		bar.add_child(h)
	var face := BitFace.new()
	face.custom_minimum_size = Vector2(60, 60)
	h.add_child(face)
	_bit = face
	var v := UI.vbox(4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_lvl_label = UI.label("", 19, UI.TEXT, UI.black())
	v.add_child(_lvl_label)
	var xp_row := UI.hbox(10)
	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size = Vector2(220, 14)
	_xp_bar.show_percentage = false
	_xp_bar.max_value = 1.0
	_xp_bar.step = 0.001
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_xp_bar.add_theme_stylebox_override("fill", UI.box(UI.GOLD, 10, 0, Color.TRANSPARENT, 0))
	xp_row.add_child(_xp_bar)
	_xp_label = UI.label("", 14, UI.MUTED)
	xp_row.add_child(_xp_label)
	v.add_child(xp_row)
	h.add_child(v)
	h.add_child(UI.spacer())
	var streak := UI.hbox(4)
	streak.add_child(Icon.make("flame", 30, Color(0, 0, 0, 0) if Game.live_streak() > 0 else Color("#4a5070"), true))
	streak.add_child(UI.label(str(Game.live_streak()), 22, UI.GOLD if Game.live_streak() > 0 else UI.MUTED, UI.black()))
	streak.tooltip_text = "Daily streak: finish a lesson every day to keep the flame alive!"
	streak.mouse_filter = Control.MOUSE_FILTER_PASS
	stats.add_child(streak)
	var coins := UI.hbox(6)
	coins.add_child(Icon.make("coin", 28))
	_coin_label = UI.label("", 22, UI.GOLD, UI.black())
	coins.add_child(_coin_label)
	stats.add_child(coins)
	if stats == h:
		var sep := Control.new()
		sep.custom_minimum_size.x = 8
		h.add_child(sep)
	var notes := UI.button("Notebook", Color("#6b5520"), 17)
	notes.tooltip_text = "Every coding idea explained, with memory tricks and self-tests"
	notes.pressed.connect(func(): Help.open({}, "symbols", "Notebook", "Close"))
	nav.add_child(notes)
	var rush := UI.button("Code Rush", Color("#ff9f1c"), 17)
	rush.tooltip_text = "60-second quiz arcade. Beat your high score!"
	rush.pressed.connect(func(): AppMain.I.go("arcade"))
	nav.add_child(rush)
	var sand := UI.button("Sandbox", UI.TEAL, 17)
	sand.tooltip_text = "A mini Godot editor to build anything you like"
	sand.pressed.connect(func(): AppMain.I.go("sandbox"))
	nav.add_child(sand)
	var shop := UI.button("Bit's Closet", UI.PURPLE, 17)
	shop.pressed.connect(func(): AppMain.I.go("shop"))
	nav.add_child(shop)
	var tro := UI.button("Trophies", UI.PANEL2, 17)
	tro.pressed.connect(func(): AppMain.I.go("trophies"))
	nav.add_child(tro)
	var gear := UI.button("", UI.PANEL2, 17)
	gear.icon = null
	var gi := Icon.make("gear", 24)
	gear.add_child(gi)
	gear.custom_minimum_size = Vector2(52, 48)
	gi.set_anchors_preset(Control.PRESET_FULL_RECT)
	gi.offset_left = 14
	gi.offset_right = -14
	gi.offset_top = 10
	gi.offset_bottom = -14
	gear.pressed.connect(_settings)
	stats.add_child(gear)
	_refresh_stats()
	return bar


func _refresh_stats() -> void:
	var l := Game.level()
	_lvl_label.text = "Level %d  ·  %s" % [l, Game.level_title(l)]
	_xp_bar.value = Game.level_progress()
	_xp_label.text = "%d / %d XP" % [Game.data.xp, Game.xp_for_level(l + 1)]
	_coin_label.text = str(Game.data.coins)


func _hero() -> Control:
	var p := UI.panel(UI.PANEL, 22, 22)
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 22, 2, UI.LINE, 22))
	var h := UI.row(20)
	p.add_child(h)
	var face := BitFace.new()
	face.custom_minimum_size = Vector2(120, 120)
	face.mood = "happy" if Game.data.stats.lessons > 0 else "wow"
	h.add_child(face)
	if Mobile.narrow:
		# Portrait phone: Bit, then the text, then the button, stacked.
		h.vertical = true
		face.custom_minimum_size = Vector2(84, 84)
		face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var v := UI.vbox(8)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := UI.label("Bit's Game Dev Academy", 28 if Mobile.narrow else 32, UI.TEXT, UI.black())
	if Mobile.narrow:
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var nxt := Game.next_lesson()
	var msg := ""
	if Game.lessons.is_empty():
		msg = "Hi! I'm Bit. Lessons are loading..."
	elif Game.data.stats.lessons == 0:
		msg = "Hi, I'm [color=#4ecdc4][b]Bit[/b][/color]! Together we'll go from zero to a [b]2D platformer[/b] and then a full [b]3D puzzle game[/b]. No experience needed. Ready?"
	elif nxt.is_empty():
		msg = "You finished EVERYTHING. You're a real game developer now! Try the [b]Sandbox[/b] and build your dream game."
	else:
		msg = "Welcome back! Next up: [color=#ffd166][b]%s[/b][/color]. %s" % [nxt.title, ["Let's go!", "You've got this!", "One step at a time!", "Your future games thank you."].pick_random()]
	v.add_child(UI.rich(msg, 18))
	h.add_child(v)
	if not nxt.is_empty():
		var go_btn := UI.button("Continue  ▶" if Game.data.stats.lessons > 0 else "Start learning  ▶", UI.GOOD, 20)
		go_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		go_btn.pressed.connect(func(): AppMain.I.go("lesson", nxt))
		h.add_child(go_btn)
		UI.pulse.call_deferred(go_btn, 1.04, 0.8)
	return p


func _chapter(tag: String, title: String, col: Color) -> Control:
	var v := UI.vbox(2)
	var sp := Control.new()
	sp.custom_minimum_size.y = 18
	v.add_child(sp)
	var t := UI.label(tag, 15, col, UI.black())
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var l := UI.label(title, 26, UI.TEXT, UI.black())
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if Mobile.touch:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(l)
	return v


func _world_banner(w: Dictionary) -> Control:
	var col: Color = w.color
	var p := UI.panel(col.darkened(0.55), 20, 18)
	p.add_theme_stylebox_override("panel", UI.box(col.darkened(0.6), 20, 3, col.darkened(0.15), 18))
	var h := UI.hbox(16)
	p.add_child(h)
	var badge := Icon.make("cube" if w.index >= 12 else "star", 52, col)
	h.add_child(badge)
	var v := UI.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UI.label("WORLD %d" % (w.index + 1), 14, col.lightened(0.3), UI.black()))
	var wt := UI.label(w.title, 26, UI.TEXT, UI.black())
	if Mobile.touch:
		wt.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(wt)
	var blurb := UI.label(w.get("blurb", ""), 16, Color(UI.TEXT, 0.75))
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(blurb)
	h.add_child(v)
	var st := Game.world_stars(w.index)
	var sv := UI.vbox(2)
	sv.alignment = BoxContainer.ALIGNMENT_CENTER
	var sr := UI.hbox(6)
	sr.add_child(Icon.make("star", 24))
	sr.add_child(UI.label("%d/%d" % [st.x, st.y], 18, UI.GOLD, UI.black()))
	sv.add_child(sr)
	if Game.world_done(w.index):
		sv.add_child(UI.label("COMPLETE!", 13, UI.GOOD, UI.black()))
	h.add_child(sv)
	return p


func _lesson_path(w: Dictionary, current: Dictionary) -> Control:
	var holder := Control.new()
	var n: int = w.lessons.size()
	var row_h := 150.0
	holder.custom_minimum_size = Vector2(_col_w, n * row_h + 10)
	var swing := minf(170.0, (_col_w - 230.0) / 2.0)
	var path := PathDrawer.new()
	path.set_anchors_preset(Control.PRESET_FULL_RECT)
	path.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(path)
	var pts := PackedVector2Array()
	var cols := []
	for i in n:
		var l: Dictionary = w.lessons[i]
		var node := LessonNode.new()
		node.lesson = l
		node.color = w.color
		if Game.is_done(l.id):
			node.state = "done"
		elif Game.is_unlocked(l):
			node.state = "open"
		if not current.is_empty() and current.id == l.id:
			node.state = "current"
		var x := _col_w / 2.0 + sin(i * 1.15 + w.index) * swing
		var nw := 230.0
		node.size = Vector2(nw, row_h)
		node.position = Vector2(x - nw / 2, i * row_h)
		node.clicked.connect(_open_lesson_card.bind(l, node.state))
		holder.add_child(node)
		var cy := (56.0 if l.get("boss", false) else 48.0) + i * row_h
		pts.append(Vector2(x, cy))
		cols.append(Color(w.color, 0.55) if node.state == "done" else Color("#2c3352"))
		if node.state == "current":
			_current_node = node
			var bit := BitFace.new()
			bit.size = Vector2(80, 80)
			bit.position = Vector2(x + (60 if x < _col_w / 2.0 else -140), i * row_h + 4)
			holder.add_child(bit)
	path.points = pts
	path.colors = cols
	return holder


func _scroll_to_current() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if _current_node:
		var y := _current_node.global_position.y - _scroll.global_position.y + _scroll.scroll_vertical
		var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(_scroll, "scroll_vertical", int(maxf(0.0, y - _scroll.size.y * 0.45)), 0.7)


func _open_lesson_card(l: Dictionary, state: String) -> void:
	var w: Dictionary = Game.worlds[l.world]
	var v := AppMain.I.popup(500)
	var tag := UI.label(("BOSS LEVEL  ·  " if l.get("boss", false) else "") + "WORLD %d  ·  LESSON %d" % [l.world + 1, l.index_in_world + 1], 14, w.color.lightened(0.2), UI.black())
	v.add_child(tag)
	var t := UI.label(l.title, 30, UI.TEXT, UI.black())
	t.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(t)
	var kinds := {}
	for s in l.steps:
		kinds[s.type] = true
	var desc := "%d steps  ·  %d XP" % [l.steps.size(), l.get("xp", 30)]
	var what := []
	if kinds.has("editor"):
		what.append("Godot editor practice")
	if kinds.has("code") or kinds.has("fix") or kinds.has("stage"):
		what.append("write real code")
	if kinds.has("quiz") or kinds.has("predict"):
		what.append("quick quizzes")
	if kinds.has("order"):
		what.append("code puzzles")
	v.add_child(UI.label(desc, 17, UI.MUTED))
	if not what.is_empty():
		var wl := UI.label("Includes: " + ", ".join(what), 16, UI.MUTED)
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD
		v.add_child(wl)
	if state == "done":
		var sr := UI.hbox(6)
		for i in 3:
			sr.add_child(Icon.make("star" if i < Game.stars(l.id) else "star_empty", 34))
		v.add_child(sr)
	var row := UI.hbox(12)
	if state == "locked":
		var lk := UI.label("Locked: finish the lessons before this one first.", 16, UI.MUTED)
		lk.autowrap_mode = TextServer.AUTOWRAP_WORD
		lk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(lk)
		var jump := UI.button("Jump ahead anyway", UI.PANEL2, 17)
		jump.pressed.connect(func(): AppMain.I.go("lesson", l))
		row.add_child(jump)
	else:
		var start := UI.button("Replay" if state == "done" else "Start!", w.color, 22)
		start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		start.pressed.connect(func(): AppMain.I.go("lesson", l))
		row.add_child(start)
	var close := UI.button("Close", UI.PANEL2, 17)
	close.pressed.connect(func(): AppMain.I.close_popup(v))
	row.add_child(close)
	v.add_child(row)


func _settings() -> void:
	var v := AppMain.I.popup(460)
	v.add_child(UI.label("Settings", 28, UI.TEXT, UI.black()))
	var snd := CheckButton.new()
	snd.text = "Sound effects"
	snd.button_pressed = Game.data.sound
	snd.toggled.connect(func(on):
		Game.data.sound = on
		Game.save())
	v.add_child(snd)
	var mus := CheckButton.new()
	mus.text = "Music"
	mus.button_pressed = Game.data.music
	mus.toggled.connect(func(on):
		Game.data.music = on
		Sfx.set_music(on)
		Game.save())
	v.add_child(mus)
	var reset := UI.button("Reset all progress", UI.BAD.darkened(0.3), 16)
	var armed := [false]
	reset.pressed.connect(func():
		if not armed[0]:
			armed[0] = true
			reset.text = "Click again to really reset"
			return
		Game.reset_progress()
		AppMain.I.close_popup(v)
		AppMain.I.go("map"))
	v.add_child(reset)
	var close := UI.button("Done", UI.ACCENT, 18)
	close.pressed.connect(func(): AppMain.I.close_popup(v))
	v.add_child(close)
