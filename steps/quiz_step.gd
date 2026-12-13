extends StepBase
## Multiple choice ("quiz") and "what does this print?" ("predict") steps.

var _buttons: Array[Button] = []
var _correct_text := ""
var _talk: BitTalk
var _done := false


func _ready() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var p := card(900)
	center.add_child(p)
	var v := UI.vbox(18)
	p.add_child(v)
	var predict: bool = step.type == "predict"
	v.add_child(chip("PREDICT THE OUTPUT" if predict else "QUICK QUIZ", UI.GOLD if predict else UI.TEAL))
	_talk = BitTalk.new(70, 18)
	v.add_child(_talk)
	var q: String = step.get("q", "What will this code print?" if predict else "")
	v.add_child(UI.rich("[b]%s[/b]" % q, 23))
	if step.has("code"):
		v.add_child(code_view(step.code))
		var explain := UI.button("Explain each line", UI.PANEL2, 16)
		explain.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		explain.pressed.connect(func(): Explain.open(step.code))
		v.add_child(explain)
	var choices: Array = step.choices
	_correct_text = choices[int(step.answer)]
	var order := range(choices.size())
	order.shuffle()
	var long := false
	for c in choices:
		if str(c).length() > 28 or "\n" in str(c):
			long = true
	var grid := GridContainer.new()
	grid.columns = 1 if long else 2
	if Mobile.touch and not long:
		Mobile.adapt(grid, func(narrow: bool): grid.columns = 1 if narrow else 2)
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(grid)
	for i in order.size():
		var text: String = choices[order[i]]
		var f: Font = UI.mono() if predict or step.get("mono", false) else UI.bold()
		var b := UI.button(text, UI.PANEL2, 19)
		b.add_theme_font_override("font", f)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Long answers wrap instead of pushing the card off a narrow (phone) screen.
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if not Mobile.touch:
			b.tooltip_text = "Key %d" % (i + 1)
		var lines := text.count("\n") + 1
		b.custom_minimum_size.y = maxf(64, lines * 26 + 30)
		b.set_meta("text", text)
		b.pressed.connect(_pick.bind(b))
		grid.add_child(b)
		_buttons.append(b)
	_talk.say(["Think it through...", "Take your time!", "Read the code line by line.", "Hmm, which one?"].pick_random() if predict else ["You know this one!", "Quick question!", "Pick one!"].pick_random(), "think")
	UI.pop_in.call_deferred(p)


func _unhandled_key_input(e: InputEvent) -> void:
	if _done or not (e is InputEventKey) or not e.pressed:
		return
	var n: int = e.keycode - KEY_1
	if n >= 0 and n < _buttons.size() and not _buttons[n].disabled:
		_buttons[n].pressed.emit()
		Sfx.play("click")


func _pick(b: Button) -> void:
	if _done:
		return
	if b.get_meta("text") == _correct_text:
		_done = true
		b.add_theme_stylebox_override("normal", UI.chunky(UI.GOOD.darkened(0.25)))
		b.add_theme_stylebox_override("hover", UI.chunky(UI.GOOD.darkened(0.25)))
		b.add_theme_stylebox_override("disabled", UI.chunky(UI.GOOD.darkened(0.25)))
		for o in _buttons:
			if o != b:
				o.disabled = true
				o.modulate.a = 0.45
		UI.pop_in(b, 0.0, 0.9)
		AppMain.I.confetti.sparkle(b.get_global_rect().get_center(), 24)
		_talk.say(["Yes!", "Correct!", "Nailed it!", "Big brain!"].pick_random(), "happy", "good")
		solved.emit(step.get("why", ""))
	else:
		b.disabled = true
		b.add_theme_stylebox_override("disabled", UI.chunky(UI.BAD.darkened(0.45)))
		UI.shake(b)
		Sfx.play("wrong")
		_talk.say(["Not that one! Try again.", "Nope! Look closer.", "Close... but no!"].pick_random(), "sad", "bad")
		mistake.emit("")
