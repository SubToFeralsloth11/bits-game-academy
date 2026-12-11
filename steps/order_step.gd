extends StepBase
## Parsons puzzle: tap code lines into the right order.

var _program: VBoxContainer
var _bank: HFlowContainer
var _check: Button
var _talk: BitTalk
var _placed: Array[String] = []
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
	var p := card(960)
	center.add_child(p)
	var v := UI.vbox(16)
	p.add_child(v)
	v.add_child(chip("CODE PUZZLE", UI.PURPLE))
	_talk = BitTalk.new(64, 17)
	v.add_child(_talk)
	v.add_child(UI.rich("[b]%s[/b]" % step.get("task", "Put the lines in the right order!"), 21))
	var prog_panel := UI.panel(Color("#151826"), 14, 14)
	prog_panel.add_theme_stylebox_override("panel", UI.box(Color("#151826"), 14, 2, UI.LINE, 14))
	prog_panel.custom_minimum_size.y = 80
	_program = UI.vbox(6)
	prog_panel.add_child(_program)
	v.add_child(UI.label("YOUR SCRIPT", 13, UI.MUTED, UI.black()))
	v.add_child(prog_panel)
	v.add_child(UI.label("PIECES  (tap to add, tap a placed line to remove)", 13, UI.MUTED, UI.black()))
	_bank = HFlowContainer.new()
	_bank.add_theme_constant_override("h_separation", 10)
	_bank.add_theme_constant_override("v_separation", 10)
	v.add_child(_bank)
	var pieces: Array = step.lines.duplicate() + step.get("distractors", [])
	pieces.shuffle()
	for line in pieces:
		_bank.add_child(_piece(line, false))
	var row := UI.hbox()
	var reset := UI.button("Reset", UI.PANEL2, 17)
	reset.pressed.connect(_reset)
	row.add_child(reset)
	row.add_child(UI.spacer())
	_check = UI.button("Check  ✓", UI.GOOD, 20, 180)
	_check.disabled = true
	_check.pressed.connect(_on_check)
	row.add_child(_check)
	v.add_child(row)
	_talk.say("Build the script from the pieces. Watch the [b]indentation[/b]!", "think")
	UI.pop_in.call_deferred(p)


func _piece(line: String, placed: bool) -> Button:
	var b := Button.new()
	var tabs := 0
	while tabs < line.length() and line[tabs] == "\t":
		tabs += 1
	b.text = line.substr(tabs)
	b.add_theme_font_override("font", UI.mono())
	b.add_theme_font_size_override("font_size", 18)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var col := Color("#2d3558") if not placed else Color("#232a47")
	b.add_theme_stylebox_override("normal", _piece_style(col, tabs if placed else 0))
	b.add_theme_stylebox_override("hover", _piece_style(col.lightened(0.1), tabs if placed else 0))
	b.add_theme_stylebox_override("pressed", _piece_style(col.darkened(0.1), tabs if placed else 0))
	b.add_theme_color_override("font_color", Color("#e6e9f8"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	if tabs > 0 and not placed:
		b.text = "→ ".repeat(tabs) + b.text
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.set_meta("line", line)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if not placed else Control.SIZE_FILL
	b.pressed.connect(_on_piece.bind(b, placed))
	return b


func _piece_style(c: Color, indent: int) -> StyleBoxFlat:
	var s := UI.box(c, 8, 0, Color.TRANSPARENT, 8)
	s.border_width_bottom = 3
	s.border_color = c.darkened(0.4)
	s.content_margin_left = 12 + indent * 36
	s.content_margin_right = 14
	return s


func _on_piece(b: Button, placed: bool) -> void:
	if _done:
		return
	Sfx.play("pop", 0.1)
	var line: String = b.get_meta("line")
	b.queue_free()
	if placed:
		_placed.erase(line)
		_bank.add_child(_piece(line, false))
	else:
		_placed.append(line)
		var nb := _piece(line, true)
		_program.add_child(nb)
		UI.slide_in(nb, Vector2(0, 20))
	_check.disabled = _placed.size() != step.lines.size()


func _reset() -> void:
	for c in _program.get_children():
		_bank.add_child(_piece(c.get_meta("line"), false))
		c.queue_free()
	_placed.clear()
	_check.disabled = true


func _on_check() -> void:
	var want: Array = step.lines
	var ok := _placed.size() == want.size()
	var first_bad := -1
	for i in mini(_placed.size(), want.size()):
		if _placed[i] != want[i]:
			ok = false
			first_bad = i
			break
	if ok:
		_done = true
		for c in _program.get_children():
			c.add_theme_stylebox_override("normal", _piece_style(UI.GOOD.darkened(0.5), str(c.get_meta("line")).count("\t")))
		_talk.say("Perfect script!", "happy", "good")
		solved.emit(step.get("why", ""))
		return
	var kids := _program.get_children()
	if first_bad >= 0 and first_bad < kids.size():
		var bad: Button = kids[first_bad]
		bad.add_theme_stylebox_override("normal", _piece_style(UI.BAD.darkened(0.4), str(bad.get_meta("line")).count("\t")))
		UI.shake(bad, 8)
		_talk.say("Line %d isn't right yet. Tap it to send it back." % (first_bad + 1), "sad", "bad")
	else:
		_talk.say("Not quite! Something's in the wrong spot.", "sad", "bad")
	Sfx.play("wrong")
	mistake.emit("")
