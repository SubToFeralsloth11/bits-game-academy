class_name LessonScreen
extends Control
## Plays a lesson's steps one by one, tracks mistakes/hints, then shows the results.

const STEP_SCRIPTS := {
	"read": preload("res://steps/read_step.gd"),
	"quiz": preload("res://steps/quiz_step.gd"),
	"predict": preload("res://steps/quiz_step.gd"),
	"order": preload("res://steps/order_step.gd"),
	"code": preload("res://steps/code_step.gd"),
	"fix": preload("res://steps/code_step.gd"),
	"stage": preload("res://steps/code_step.gd"),
	"editor": preload("res://steps/editor_step.gd"),
}

const PRAISE := ["Awesome!", "Great job!", "Nice one!", "You rock!", "Excellent!", "Brilliant!", "Super!", "Wow!", "Perfect!"]

var lesson: Dictionary
var _index := -1
var _step: StepBase
var _holder: Control
var _progress: Array[Panel] = []
var _feedback: PanelContainer
var _fb_title: Label
var _fb_text: RichTextLabel
var _fb_btn: Button
var _combo_box: HBoxContainer
var _combo_label: Label
var _waiting_continue := false
var _fb_tween: Tween
var _fb_space: Control # grows under the step while the feedback bar is up, so the bar never covers it

var mistakes := 0
var hints := 0
var revealed := false
var combo := 0
var best_combo := 0
var _step_clean := true
var _color := UI.ACCENT


func _ready() -> void:
	_color = Game.worlds[lesson.world].color if lesson.has("world") else UI.ACCENT
	var root := UI.vbox(0)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	# top bar
	var top := MarginContainer.new()
	for s in ["left", "right"]:
		top.add_theme_constant_override("margin_" + s, 24)
	top.add_theme_constant_override("margin_top", 12)
	top.add_theme_constant_override("margin_bottom", 8)
	root.add_child(top)
	var th := UI.hbox(16)
	top.add_child(th)
	var close := UI.button("", UI.PANEL2, 16)
	close.custom_minimum_size = Vector2(48, 44)
	var ci := Icon.make("cross", 22, UI.MUTED)
	ci.position = Vector2(13, 9)
	close.add_child(ci)
	close.pressed.connect(_ask_quit)
	th.add_child(close)
	var help := UI.button("?", Color("#6b5520"), 22)
	help.custom_minimum_size = Vector2(48, 44)
	help.tooltip_text = "Help: how this step works and what the code ideas mean"
	help.focus_mode = Control.FOCUS_NONE
	help.pressed.connect(func(): Help.open(_step.step if _step else {}))
	th.add_child(help)
	var tv := UI.vbox(6)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title := UI.label("%s%s" % ["BOSS: " if lesson.get("boss", false) else "", lesson.title], 16, _color.lightened(0.25), UI.black())
	tv.add_child(title)
	var segs := UI.hbox(6)
	for i in lesson.steps.size():
		var seg := Panel.new()
		seg.custom_minimum_size.y = 14
		seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seg.add_theme_stylebox_override("panel", UI.box(UI.PANEL2, 7, 0, Color.TRANSPARENT, 0))
		segs.add_child(seg)
		_progress.append(seg)
	tv.add_child(segs)
	th.add_child(tv)
	_combo_box = UI.hbox(4)
	_combo_box.add_child(Icon.make("flame", 30, Color(0, 0, 0, 0), true))
	_combo_label = UI.label("", 20, UI.GOLD, UI.black())
	_combo_box.add_child(_combo_label)
	_combo_box.modulate.a = 0.0
	_combo_box.custom_minimum_size.x = 110
	th.add_child(_combo_box)
	# step area
	_holder = Control.new()
	_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_holder.clip_contents = true
	root.add_child(_holder)
	_fb_space = Control.new()
	_fb_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_fb_space)
	# feedback bar (overlays bottom)
	_feedback = PanelContainer.new()
	_feedback.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_feedback.visible = false
	add_child(_feedback)
	var fm := MarginContainer.new()
	for s in ["left", "right"]:
		fm.add_theme_constant_override("margin_" + s, 60)
	_feedback.add_child(fm)
	var fh := UI.row(20)
	fm.add_child(fh)
	var fi := Icon.make("check", 54, Color.WHITE)
	fh.add_child(fi)
	var fv := UI.vbox(4)
	fv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fb_title = UI.label("", 28, Color.WHITE, UI.black())
	fv.add_child(_fb_title)
	_fb_text = UI.rich("", 18)
	fv.add_child(_fb_text)
	fh.add_child(fv)
	_fb_btn = UI.button("Continue  ▶", Color.WHITE, 22, 220)
	_fb_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fb_btn.pressed.connect(_next)
	fh.add_child(_fb_btn)
	# Phones in portrait: text above a full-width Continue button.
	Mobile.adapt(self, func(narrow: bool):
		for s in ["left", "right"]:
			fm.add_theme_constant_override("margin_" + s, 16 if narrow else 60)
		fh.vertical = narrow
		fi.visible = not narrow
		_fb_title.add_theme_font_size_override("font_size", 24 if narrow else 28))
	_next()


func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode in [KEY_ENTER, KEY_KP_ENTER] and not e.is_command_or_control_pressed():
		if _waiting_continue:
			_fb_btn.pressed.emit()
			get_viewport().set_input_as_handled()
		elif _step and _step.step.type in ["read"]:
			_step.on_enter_pressed()
			get_viewport().set_input_as_handled()


func _next() -> void:
	_waiting_continue = false
	if _feedback.visible:
		_slide_feedback(size.y, 0.2, false)
	if _index >= 0:
		_mark_progress(_index)
	_index += 1
	if _index >= lesson.steps.size():
		_finish()
		return
	var old := _step
	if old:
		var tw2 := old.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw2.tween_property(old, "position:x", -160.0, 0.22)
		tw2.parallel().tween_property(old, "modulate:a", 0.0, 0.2)
		tw2.tween_callback(old.queue_free)
	var data: Dictionary = lesson.steps[_index]
	var scr: GDScript = STEP_SCRIPTS.get(data.type, STEP_SCRIPTS.read)
	_step = scr.new()
	_step.step = data
	_step.lesson = lesson
	_step.step_index = _index
	_step.accent = _color
	_step.set_anchors_preset(Control.PRESET_FULL_RECT)
	_step_clean = true
	_step.solved.connect(_on_solved)
	_step.advance.connect(func():
		Sfx.play("whoosh")
		_next())
	_step.mistake.connect(func(_m):
		mistakes += 1
		_step_clean = false
		_set_combo(0))
	_step.hint_used.connect(func():
		hints += 1
		_step_clean = false)
	_step.revealed.connect(func():
		revealed = true
		_step_clean = false)
	_holder.add_child(_step)
	_step.modulate.a = 0.0
	var tw3 := _step.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw3.tween_interval(0.12)
	tw3.tween_property(_step, "modulate:a", 1.0, 0.25)
	tw3.parallel().tween_property(_step, "position:x", 0.0, 0.3).from(160.0)


func _mark_progress(i: int) -> void:
	var seg := _progress[i]
	seg.add_theme_stylebox_override("panel", UI.box(_color, 7, 0, Color.TRANSPARENT, 0))
	seg.pivot_offset = seg.size / 2
	var tw := seg.create_tween()
	tw.tween_property(seg, "scale", Vector2(1.0, 1.6), 0.1)
	tw.tween_property(seg, "scale", Vector2.ONE, 0.15)


func _set_combo(c: int) -> void:
	combo = c
	best_combo = maxi(best_combo, combo)
	_combo_label.text = "x%d" % combo
	var tw := _combo_box.create_tween()
	tw.tween_property(_combo_box, "modulate:a", 1.0 if combo >= 2 else 0.0, 0.2)
	if combo >= 2:
		UI.pop_in(_combo_box, 0.0, 0.6)


func _on_solved(why: String) -> void:
	Sfx.play("correct")
	if _step_clean and _step.step.type != "read":
		_set_combo(combo + 1)
		if combo >= 2:
			AppMain.I.confetti.float_text(_combo_box.get_global_rect().get_center() + Vector2(0, 30), "COMBO x%d!" % combo, UI.GOLD, 24)
	_feedback.add_theme_stylebox_override("panel", UI.box(Color("#1d5c3c"), 0, 0, Color.TRANSPARENT, 22))
	var t: String = PRAISE.pick_random()
	if combo >= 3:
		t = ["On fire!", "Unstoppable!", "Combo master!"].pick_random()
	_fb_title.text = t
	_fb_text.text = UI.style_bb(why)
	_fb_text.visible = why != ""
	_fb_btn.add_theme_color_override("font_color", Color("#1d5c3c"))
	if _fb_tween:
		_fb_tween.kill()
	# Start below the screen, then size the bar to its content once the text has wrapped at full width.
	# (A PanelContainer outside a container never shrinks by itself, so a bar that once grew tall, e.g.
	# while the text wrapped at a tiny width, would otherwise cover the whole screen.)
	_feedback.position = Vector2(0, size.y)
	_feedback.size = Vector2(size.x, 0)
	_feedback.visible = true
	await get_tree().process_frame
	_feedback.size = Vector2(size.x, 0)
	_slide_feedback(size.y - minf(_feedback.size.y, size.y * 0.6), 0.35, true)
	_waiting_continue = true
	_fb_btn.grab_focus.call_deferred()


func _slide_feedback(to_y: float, time: float, show: bool) -> void:
	if _fb_tween:
		_fb_tween.kill()
	_fb_tween = _feedback.create_tween()
	if show:
		_fb_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_fb_tween.tween_property(_feedback, "position:y", to_y, time)
	# Shrink the step area by the bar's height so the output (and the rest of the step) stays visible.
	_fb_tween.parallel().tween_property(_fb_space, "custom_minimum_size:y", maxf(size.y - to_y, 0.0) if show else 0.0, time)
	if not show:
		_fb_tween.tween_callback(_feedback.hide)


func _stars() -> int:
	if revealed:
		return 1
	if mistakes <= 1 and hints == 0:
		return 3
	if mistakes <= 4 and hints <= 2:
		return 2
	return 1


func _ask_quit() -> void:
	var v := AppMain.I.popup(460)
	var face := BitFace.new()
	face.custom_minimum_size = Vector2(90, 90)
	face.mood = "sad"
	v.add_child(face)
	var l := UI.label("Leave this lesson?", 26, UI.TEXT, UI.black())
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var m := UI.label("You'll lose your progress in this lesson.", 17, UI.MUTED)
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(m)
	var stay := UI.button("Keep learning!", UI.GOOD, 20)
	stay.pressed.connect(func(): AppMain.I.close_popup(v))
	v.add_child(stay)
	var leave := UI.button("Quit", UI.PANEL2, 16)
	leave.pressed.connect(func():
		AppMain.I.close_popup(v)
		AppMain.I.go("map"))
	v.add_child(leave)


# ---------------------------------------------------------------- results

func _finish() -> void:
	if _step:
		_step.queue_free()
		_step = null
	var stars := _stars()
	var reward := Game.complete_lesson(lesson, stars)
	var combo_bonus := 5 * best_combo if best_combo >= 2 else 0
	var leveled: bool = reward.level_up
	if combo_bonus > 0:
		leveled = Game.add_xp(combo_bonus) or leveled
		Game.save()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	if Mobile.touch:
		# Short phone screens: let the results card scroll.
		var sc := ScrollContainer.new()
		sc.set_anchors_preset(Control.PRESET_FULL_RECT)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.add_child(center)
		_holder.add_child(sc)
	else:
		_holder.add_child(center)
	var p := UI.panel(UI.PANEL, 26, 32)
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 26, 3, _color, 32))
	UI.fit(p, 620)
	center.add_child(p)
	var v := UI.vbox(14)
	p.add_child(v)
	var face := BitFace.new()
	face.custom_minimum_size = Vector2(140, 140)
	face.mood = "love" if stars == 3 else "happy"
	v.add_child(face)
	var head := "BOSS DEFEATED!" if lesson.get("boss", false) else "LESSON COMPLETE!"
	var t := UI.label(head, 38, UI.GOLD, UI.black())
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var sub := UI.label(lesson.title, 20, UI.MUTED, UI.bold())
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var star_row := UI.hbox(18)
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var star_icons: Array[Icon] = []
	for i in 3:
		var s := Icon.make("star_empty", 74)
		star_row.add_child(s)
		star_icons.append(s)
	v.add_child(star_row)
	var star_msg: String = ["Practice makes perfect!", "Great work!", "FLAWLESS!"][stars - 1]
	var sm := UI.label(star_msg, 20, UI.TEXT, UI.black())
	sm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sm)
	var stats := UI.hbox(26)
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	var xp_l := _stat(stats, "bolt", "+0 XP", UI.GOLD)
	var coin_l := _stat(stats, "coin", "+0", UI.GOLD)
	if Game.live_streak() > 0:
		_stat(stats, "flame", "%d day%s" % [Game.live_streak(), "" if Game.live_streak() == 1 else "s"], Color("#ff9f1c"))
	v.add_child(stats)
	var extra := ""
	if combo_bonus > 0:
		extra += "Combo x%d bonus: +%d XP\n" % [best_combo, combo_bonus]
	if reward.streak_up and reward.streak > 1:
		extra += "Streak bonus: +10 XP  (%d days in a row!)\n" % reward.streak
	if mistakes == 0 and hints == 0 and not revealed:
		extra += "No mistakes at all. Wow.\n"
	if extra != "":
		var el := UI.label(extra.strip_edges(), 16, UI.MUTED)
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(el)
	var lvl_banner := UI.panel(Color("#3d3520"), 14, 12)
	lvl_banner.visible = false
	var lb := UI.label("LEVEL UP!  You're now Level %d: %s" % [Game.level(), Game.level_title()], 20, UI.GOLD, UI.black())
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lvl_banner.add_child(lb)
	v.add_child(lvl_banner)
	var world_banner := UI.panel(Color("#1d5c3c"), 14, 12)
	world_banner.visible = false
	var wb := UI.label("WORLD %d COMPLETE!" % (lesson.world + 1), 20, Color.WHITE, UI.black())
	wb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	world_banner.add_child(wb)
	v.add_child(world_banner)
	var row := UI.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var map_btn := UI.button("Map", UI.PANEL2, 20, 140)
	map_btn.pressed.connect(func(): AppMain.I.go("map"))
	row.add_child(map_btn)
	var nxt := _next_lesson()
	if not nxt.is_empty():
		var nb := UI.button("Next lesson  ▶", _color, 20, 240)
		nb.pressed.connect(func(): AppMain.I.go("lesson", nxt))
		row.add_child(nb)
		_fb_btn = nb
	else:
		_fb_btn = map_btn
	v.add_child(row)
	_waiting_continue = false
	UI.pop_in.call_deferred(p)
	# animate rewards
	await get_tree().create_timer(0.5).timeout
	for i in stars:
		var s := star_icons[i]
		s.kind = "star"
		s.queue_redraw()
		UI.pop_in(s, 0.0, 0.2)
		Sfx.play("star")
		AppMain.I.confetti.sparkle(s.get_global_rect().get_center(), 22)
		await get_tree().create_timer(0.32).timeout
	var total_xp: int = reward.xp + combo_bonus
	var tw := create_tween()
	tw.tween_method(func(x): xp_l.text = "+%d XP" % int(x), 0.0, float(total_xp), 0.8)
	tw.parallel().tween_method(func(x): coin_l.text = "+%d" % int(x), 0.0, float(reward.coins), 0.8)
	Sfx.play("coin")
	AppMain.I.confetti.rain(160 if stars == 3 or lesson.get("boss", false) else 90)
	await tw.finished
	if leveled:
		lvl_banner.visible = true
		await get_tree().process_frame # let the card lay the banner out before scaling and aiming at it
		UI.pop_in(lvl_banner)
		Sfx.play("levelup")
		AppMain.I.confetti.burst(lvl_banner.get_global_rect().get_center(), 120, 800)
	if reward.world_complete:
		await get_tree().create_timer(0.4).timeout
		world_banner.visible = true
		await get_tree().process_frame
		UI.pop_in(world_banner)
		Sfx.play("unlock")
	_waiting_continue = true


func _stat(parent: Control, icon: String, text: String, col: Color) -> Label:
	var h := UI.hbox(8)
	h.add_child(Icon.make(icon, 30, Color(0, 0, 0, 0), icon == "flame"))
	var l := UI.label(text, 24, col, UI.black())
	h.add_child(l)
	parent.add_child(h)
	return l


func _next_lesson() -> Dictionary:
	var o: int = lesson.order
	if o + 1 < Game.lessons.size():
		return Game.lessons[o + 1]
	return {}
