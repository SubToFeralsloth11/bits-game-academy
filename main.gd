class_name AppMain
extends Control
## App root: animated background, screen switching, global overlays (confetti, toasts, popups).

static var I: AppMain

var screen_holder: Control
var confetti: Confetti
var overlay: Control
var _toasts: VBoxContainer
var _current: Control
var _glyphs: Array = []

const GLYPHS := ["{ }", "( )", "func", "var", ":=", "if", "for", "Node2D", "print()", "->", "[ ]", "0", "1",
	"Vector3", "signal", "_ready", "#", "extends", "Area3D", "true", "+=", "%", "Sprite2D", "move_and_slide()"]


func _ready() -> void:
	I = self
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in 34:
		_glyphs.append([Vector2(randf() * 1600, randf() * 1000), GLYPHS.pick_random(), randf_range(8, 26), randf_range(14, 30), randf_range(0.03, 0.08)])
	screen_holder = Control.new()
	screen_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(screen_holder)
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	confetti = Confetti.new()
	add_child(confetti)
	_toasts = UI.vbox(10)
	_toasts.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toasts.position = Vector2(-380, 90)
	_toasts.custom_minimum_size.x = 360
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toasts)
	Game.achievement_unlocked.connect(_on_achievement)
	go("map")
	# In the browser the background holds still, so the GPU idles while nothing else moves.
	set_process(not Mobile.web)


func _process(delta: float) -> void:
	for g in _glyphs:
		g[0].y -= g[2] * delta
		if g[0].y < -40:
			g[0] = Vector2(randf() * size.x, size.y + 40)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and not is_processing():
		for g in _glyphs:
			g[0] = Vector2(randf() * size.x, randf() * size.y)
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UI.BG)
	# soft colour blobs
	var t := Time.get_ticks_msec() / 1000.0
	draw_circle(Vector2(size.x * 0.15 + sin(t * 0.2) * 60, size.y * 0.2), 380, Color(0.42, 0.55, 1.0, 0.045))
	draw_circle(Vector2(size.x * 0.85, size.y * 0.75 + cos(t * 0.17) * 50), 460, Color(0.3, 0.8, 0.77, 0.04))
	var f := UI.mono()
	for g in _glyphs:
		draw_string(f, g[0], g[1], HORIZONTAL_ALIGNMENT_LEFT, -1, int(g[3]), Color(0.6, 0.7, 1.0, g[4]))


## Switches to a screen: "map", "lesson" (args: lesson dict), "arcade", "shop", "trophies", "sandbox".
func go(screen: String, args: Variant = null) -> void:
	var next: Control
	match screen:
		"map":
			next = MapScreen.new()
		"lesson":
			next = LessonScreen.new()
			next.lesson = args
		"arcade":
			next = ArcadeScreen.new()
		"shop":
			next = ShopScreen.new()
		"trophies":
			next = TrophyScreen.new()
		"sandbox":
			next = SandboxScreen.new()
	next.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Leaving a screen dismisses any popup it opened (e.g. the lesson card's Start button).
	for c in overlay.get_children():
		if c.has_meta("is_popup"):
			c.queue_free()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _current:
		var old := _current
		var tw := old.create_tween()
		tw.tween_property(old, "modulate:a", 0.0, 0.15)
		tw.tween_callback(old.queue_free)
	_current = next
	screen_holder.add_child(next)
	next.modulate.a = 0.0
	var tw2 := next.create_tween()
	tw2.tween_interval(0.1)
	tw2.tween_property(next, "modulate:a", 1.0, 0.25)
	Sfx.play("whoosh")


func _on_achievement(a: Dictionary) -> void:
	var p := UI.panel(UI.PANEL2, 14, 14)
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL2, 14, 3, UI.GOLD, 14))
	var h := UI.hbox(12)
	p.add_child(h)
	var trophy := Icon.make("trophy", 48)
	h.add_child(trophy)
	var v := UI.vbox(2)
	v.add_child(UI.label("ACHIEVEMENT UNLOCKED", 13, UI.GOLD, UI.bold()))
	v.add_child(UI.label(a.title, 20, UI.TEXT, UI.black()))
	var d := UI.label(a.desc, 14, UI.MUTED)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD
	d.custom_minimum_size.x = 250
	v.add_child(d)
	h.add_child(v)
	_toasts.add_child(p)
	Sfx.play("unlock")
	p.modulate.a = 0
	var tw := p.create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.25)
	tw.tween_interval(3.5)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


## Modal popup with a dimmed backdrop. Returns the content VBox; call close_popup(root) to dismiss.
func popup(width := 520, dismiss_on_backdrop := true) -> VBoxContainer:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.07, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var p := UI.panel(UI.PANEL, 22, 26)
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 22, 2, UI.LINE, 26))
	UI.fit(p, width)
	center.add_child(p)
	var v := UI.vbox(14)
	p.add_child(v)
	overlay.add_child(root)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.set_meta("is_popup", true)
	v.set_meta("popup_root", root)
	if dismiss_on_backdrop:
		dim.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed:
				close_popup(v)
		)
	dim.modulate.a = 0
	dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.15)
	p.ready.connect(func(): UI.pop_in(p), CONNECT_ONE_SHOT)
	return v


func close_popup(content: Control) -> void:
	var root: Control = content.get_meta("popup_root")
	if is_instance_valid(root):
		root.queue_free()
	await get_tree().process_frame
	if overlay.get_children().all(func(c): return c.is_queued_for_deletion() or not c.has_meta("is_popup")):
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE


func burst_at(c: Control, count := 70) -> void:
	confetti.burst(c.get_global_rect().get_center(), count)
