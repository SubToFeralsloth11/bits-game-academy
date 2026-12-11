class_name ArcadeScreen
extends Control
## "Code Rush": 60-second rapid-fire quiz using questions from lessons you've finished.

const DURATION := 60.0

var _pool: Array = []
var _time := DURATION
var _score := 0
var _combo := 0
var _answered := 0
var _right := 0
var _running := false
var _card_holder: CenterContainer
var _time_bar: ProgressBar
var _score_l: Label
var _mult_l: Label
var _talk: BitTalk
var _buttons: Array[Button] = []
var _correct := ""


func _ready() -> void:
	for l in Game.lessons:
		if Game.is_done(l.id):
			for s in l.steps:
				if s.type in ["quiz", "predict"]:
					_pool.append(s)
	if _pool.size() < 6:
		for l in Game.lessons:
			if l.world <= 1:
				for s in l.steps:
					if s.type in ["quiz", "predict"] and not _pool.has(s):
						_pool.append(s)
	var root := UI.vbox(14)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 12 if Mobile.touch else 30
	root.offset_right = -root.offset_left
	root.offset_top = 16
	root.offset_bottom = -16
	add_child(root)
	var top := UI.hbox(18)
	var back := UI.button("Back", UI.PANEL2, 16)
	back.pressed.connect(func(): AppMain.I.go("map"))
	top.add_child(back)
	top.add_child(UI.label("CODE RUSH", 30, Color("#ff9f1c"), UI.black()))
	top.add_child(UI.spacer())
	_mult_l = UI.label("", 24, UI.GOLD, UI.black())
	top.add_child(_mult_l)
	_score_l = UI.label("0", 34, UI.TEXT, UI.black())
	top.add_child(_score_l)
	root.add_child(top)
	_time_bar = ProgressBar.new()
	_time_bar.max_value = DURATION
	_time_bar.value = DURATION
	_time_bar.show_percentage = false
	_time_bar.custom_minimum_size.y = 18
	_time_bar.add_theme_stylebox_override("fill", UI.box(Color("#ff9f1c"), 10, 0, Color.TRANSPARENT, 0))
	root.add_child(_time_bar)
	_card_holder = CenterContainer.new()
	_card_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if Mobile.touch:
		# Short phone screens: the question card scrolls.
		var sc := ScrollContainer.new()
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_card_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(_card_holder)
		root.add_child(sc)
	else:
		root.add_child(_card_holder)
	_intro()


func _intro() -> void:
	var p := StepBase.card(700)
	_card_holder.add_child(p)
	var v := UI.vbox(16)
	p.add_child(v)
	_talk = BitTalk.new(110, 20)
	v.add_child(_talk)
	_talk.say("[b]60 seconds.[/b] Answer as many as you can! Right answers build a combo multiplier and add time. Wrong ones cost 5 seconds." + ("" if Mobile.touch else " Keys [b]1-4[/b] work too!"), "wow")
	v.add_child(UI.label("Best score: %d   ·   %d questions unlocked" % [Game.data.best_arcade, _pool.size()], 18, UI.MUTED))
	var go := UI.button("GO!", Color("#ff9f1c"), 28)
	go.pressed.connect(func():
		p.queue_free()
		_running = true
		_ask())
	v.add_child(go)
	UI.pulse.call_deferred(go)
	if _pool.is_empty():
		go.disabled = true
		_talk.say("Finish some lessons first to unlock questions!", "sad")


func _process(delta: float) -> void:
	if not _running:
		return
	_time -= delta
	_time_bar.value = _time
	if _time <= 0:
		_end()


func _ask() -> void:
	for c in _card_holder.get_children():
		c.queue_free()
	var s: Dictionary = _pool.pick_random()
	var p := StepBase.card(820)
	_card_holder.add_child(p)
	var v := UI.vbox(14)
	p.add_child(v)
	var predict: bool = s.type == "predict"
	v.add_child(UI.rich("[b]%s[/b]" % s.get("q", "What does this print?"), 21))
	if s.has("code"):
		v.add_child(StepBase.code_view(s.code, 12))
	_correct = s.choices[int(s.answer)]
	var order := range(s.choices.size())
	order.shuffle()
	_buttons.clear()
	var grid := GridContainer.new()
	grid.columns = 2
	if Mobile.touch:
		Mobile.adapt(grid, func(narrow: bool): grid.columns = 1 if narrow else 2)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)
	for i in order.size():
		var txt: String = s.choices[order[i]]
		var b := UI.button("%d.  %s" % [i + 1, txt], UI.PANEL2, 18)
		if predict:
			b.add_theme_font_override("font", UI.mono())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("t", txt)
		b.pressed.connect(_answer.bind(b))
		grid.add_child(b)
		_buttons.append(b)
	UI.pop_in(p, 0.0, 0.85)


func _unhandled_key_input(e: InputEvent) -> void:
	if not _running or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var n: int = e.keycode - KEY_1
	if n >= 0 and n < _buttons.size():
		_buttons[n].pressed.emit()


func _answer(b: Button) -> void:
	if not _running:
		return
	_answered += 1
	var c := b.get_global_rect().get_center()
	if b.get_meta("t") == _correct:
		_right += 1
		_combo += 1
		var mult := mini(1 + _combo / 3, 5)
		var pts := 100 * mult
		_score += pts
		_time = minf(DURATION, _time + 2.0)
		Sfx.play("correct", 0.05)
		AppMain.I.confetti.float_text(c, "+%d" % pts, UI.GOLD, 30)
		AppMain.I.confetti.sparkle(c, 18)
		_mult_l.text = "x%d" % mult if mult > 1 else ""
	else:
		_combo = 0
		_time -= 5.0
		_mult_l.text = ""
		Sfx.play("wrong")
		AppMain.I.confetti.float_text(c, "-5s", UI.BAD, 30)
		UI.shake(_card_holder.get_child(0), 12)
	_score_l.text = str(_score)
	UI.pop_in(_score_l, 0.0, 0.8)
	await get_tree().create_timer(0.15).timeout
	if _running:
		_ask()


func _end() -> void:
	_running = false
	for c in _card_holder.get_children():
		c.queue_free()
	var best: bool = _score > Game.data.best_arcade
	if best:
		Game.data.best_arcade = _score
	var coins := _score / 100
	Game.add_coins(coins)
	if _score >= 1000:
		Game.unlock("arcade1000")
	Game.save()
	var p := StepBase.card(620)
	_card_holder.add_child(p)
	var v := UI.vbox(14)
	p.add_child(v)
	var face := BitFace.new()
	face.custom_minimum_size = Vector2(120, 120)
	face.mood = "love" if best else "happy"
	v.add_child(face)
	var t := UI.label("NEW HIGH SCORE!" if best else "TIME'S UP!", 34, UI.GOLD, UI.black())
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := UI.label("%d points" % _score, 44, UI.TEXT, UI.black())
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var d := UI.label("%d / %d correct   ·   +%d coins   ·   best %d" % [_right, _answered, coins, Game.data.best_arcade], 18, UI.MUTED)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(d)
	var row := UI.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var again := UI.button("Play again", Color("#ff9f1c"), 20)
	again.pressed.connect(func(): AppMain.I.go("arcade"))
	row.add_child(again)
	var map := UI.button("Map", UI.PANEL2, 20)
	map.pressed.connect(func(): AppMain.I.go("map"))
	row.add_child(map)
	v.add_child(row)
	UI.pop_in(p)
	Sfx.play("levelup" if best else "unlock")
	if best:
		AppMain.I.confetti.rain(150)
