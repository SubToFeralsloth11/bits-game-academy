extends StepBase
## Parsons puzzle: tap code lines into the right order. Offers hints, explains indentation and
## decoys, says why a wrong line is wrong, and can show the answer.

const CODE_RE := "^\\t*(extends |func |var |const |signal |print\\(|if |elif |else:|for |while |match |return\\b|pass$)|:=| = |\\+=|\\(\\)"

var _program: VBoxContainer
var _bank: HFlowContainer
var _check: Button
var _hint_btn: Button
var _answer_btn: Button
var _hints_box: VBoxContainer
var _talk: BitTalk
var _placed: Array[String] = []
var _hints: Array[String] = []
var _hints_shown := 0
var _fails := 0
var _done := false
var _is_code := false
var _has_tabs := false
var _base_tabs := 0 # tabs every correct line starts with (lines that live inside an unseen function)


func _ready() -> void:
	var lines: Array = step.lines
	var all: Array = lines + step.get("distractors", [])
	var re := RegEx.create_from_string(CODE_RE)
	_is_code = all.any(func(l): return re.search(l) != null)
	_has_tabs = all.any(func(l): return str(l).begins_with("\t"))
	_base_tabs = lines.map(func(l): return _tabs(l)).min()
	_hints = _make_hints()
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
	v.add_child(chip("CODE PUZZLE" if _is_code else "PUZZLE", UI.PURPLE))
	_talk = BitTalk.new(64, 17)
	v.add_child(_talk)
	v.add_child(UI.rich("[b]%s[/b]" % step.get("task", "Put the lines in the right order!"), 21))
	_hints_box = UI.vbox(10)
	v.add_child(_hints_box)
	var prog_panel := UI.panel(Color("#151826"), 14, 14)
	prog_panel.add_theme_stylebox_override("panel", UI.box(Color("#151826"), 14, 2, UI.LINE, 14))
	prog_panel.custom_minimum_size.y = 80
	var pv := UI.vbox(6)
	prog_panel.add_child(pv)
	if _is_code and _base_tabs > 0:
		# Every line sits inside a function the puzzle doesn't show: show it, so the first → makes sense.
		var ctx := UI.label("func _ready():      # already written: your lines go inside it", 17, UI.MUTED, UI.mono())
		pv.add_child(ctx)
	_program = UI.vbox(6)
	pv.add_child(_program)
	v.add_child(UI.label("YOUR SCRIPT" if _is_code else "YOUR ORDER", 13, UI.MUTED, UI.black()))
	v.add_child(prog_panel)
	v.add_child(UI.label("PIECES  (tap to add, tap a placed line to remove)", 13, UI.MUTED, UI.black()))
	_bank = HFlowContainer.new()
	_bank.add_theme_constant_override("h_separation", 10)
	_bank.add_theme_constant_override("v_separation", 10)
	v.add_child(_bank)
	var pieces: Array = all.duplicate()
	pieces.shuffle()
	for line in pieces:
		_bank.add_child(_piece(line, false))
	if _has_tabs:
		v.add_child(_legend())
	var row := UI.hbox()
	var reset := UI.button("Reset", UI.PANEL2, 17)
	reset.pressed.connect(_reset)
	row.add_child(reset)
	_hint_btn = UI.button("Hint (%d)" % _hints.size(), Color("#c49a2c"), 17)
	_hint_btn.pressed.connect(_hint)
	row.add_child(_hint_btn)
	_answer_btn = UI.button("Show answer", UI.PANEL2, 17)
	_answer_btn.visible = false
	_answer_btn.pressed.connect(_reveal)
	row.add_child(_answer_btn)
	row.add_child(UI.spacer())
	_check = UI.button("Check  ✓", UI.GOOD, 20, 180)
	_check.disabled = true
	_check.pressed.connect(_on_check)
	row.add_child(_check)
	v.add_child(row)
	var intro := "Tap the pieces in the order they go, top to bottom."
	if _has_tabs:
		intro += " Each [b]→[/b] is one Tab of indentation." if _is_code else " Each [b]→[/b] means one step deeper in the tree."
	if not step.get("distractors", []).is_empty():
		intro += " Careful: some pieces are [b]decoys[/b]!"
	_talk.say(intro, "think")
	UI.pop_in.call_deferred(p)


static func _tabs(line: String) -> int:
	var n := 0
	while n < line.length() and line[n] == "\t":
		n += 1
	return n


## Explains the → arrows, with a button into the full help page.
func _legend() -> Control:
	var lp := UI.panel(Color("#1f2540"), 12, 12)
	var h := UI.row(12)
	var arrow := UI.label("→", 26, UI.GOLD, UI.black())
	arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(arrow)
	var txt := "[b]→ = one Tab of indentation.[/b] It shows which line a piece [i]belongs to[/i]: a piece with → sits under the closest line above it that ends in a colon [b]:[/b] and has one → less. That's how Godot knows it's [i]inside[/i] that function, [code]if[/code] or loop."
	if not _is_code:
		txt = "[b]→ = one step deeper in the tree.[/b] A piece with → is a [i]child[/i] of the closest piece above it that has one → less."
	var r := UI.rich(txt, 16)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(r)
	var more := UI.button("What's indentation?" if _is_code else "What's a child node?", UI.PANEL2, 15)
	more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	more.pressed.connect(func(): Help.open(step, "indent" if _is_code else "nodes"))
	h.add_child(more)
	Mobile.adapt(h, func(narrow: bool): h.vertical = narrow)
	lp.add_child(h)
	return lp


## Hints from easiest to most telling: the idea, the lesson's own hints, the first line, the decoys.
func _make_hints() -> Array[String]:
	var out: Array[String] = []
	var lines: Array = step.lines
	if _has_tabs and _is_code:
		out.append("Indentation decides what belongs to what. A line ending in a colon [b]:[/b] (like [code]func _ready():[/code]) starts a block, and the pieces with one more [b]→[/b] right under it are that block. Pieces with no → (like [code]extends[/code] or [code]func[/code]) sit at the left edge.")
	elif _has_tabs:
		out.append("Start with the piece with no → (the root). Pieces with → are its children, and go under it.")
	for h in step.get("hints", []):
		out.append(str(h))
	out.append("The first line is %s." % _shown(lines[0]))
	var decoys: Array = step.get("distractors", [])
	if not decoys.is_empty():
		var why: Array[String] = []
		for d in decoys:
			why.append("%s: %s" % [_shown(d), _decoy_reason(d)])
		out.append("%s:\n• %s" % ["This piece is a decoy" if decoys.size() == 1 else "These %d pieces are decoys" % decoys.size(), "\n• ".join(why)])
	if lines.size() > 2:
		out.append("The first %d lines are:\n%s" % [mini(lines.size() - 1, 3), "\n".join(lines.slice(0, mini(lines.size() - 1, 3)).map(_shown))])
	return out


func _shown(line: String) -> String:
	var t := _tabs(line)
	return "[code]%s%s[/code]" % ["→ ".repeat(t), line.substr(t).replace("[", "[lb]")]


## Why a decoy piece doesn't fit, in plain words.
func _decoy_reason(d: String) -> String:
	var lines: Array = step.lines
	if d + ":" in lines:
		return "it's missing its colon [b]:[/b] at the end"
	var bare := d.strip_edges()
	for l in lines:
		if str(l).strip_edges() == bare:
			var want := _tabs(l)
			return "the right words but the wrong indentation: it has %d → and the real one has %d" % [_tabs(d), want]
	return "it isn't part of the answer"


func _piece(line: String, placed: bool) -> Button:
	var b := Button.new()
	var tabs := _tabs(line)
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
		# Fade only: a position tween captured the not-yet-laid-out (0, 0) spot, so quick taps
		# stacked every placed line on top of each other.
		nb.modulate.a = 0.0
		nb.create_tween().tween_property(nb, "modulate:a", 1.0, 0.2)
	_check.disabled = _placed.size() != step.lines.size()


func _reset() -> void:
	if _done:
		return
	for c in _program.get_children():
		if not c.is_queued_for_deletion():
			_bank.add_child(_piece(c.get_meta("line"), false))
			c.queue_free()
	_placed.clear()
	_check.disabled = true


func _hint() -> void:
	if _hints_shown >= _hints.size():
		return
	var p := UI.panel(Color("#3d3520"), 14, 12)
	var h := UI.hbox(10)
	h.add_child(Icon.make("bulb", 26))
	var r := UI.rich(_hints[_hints_shown], 17)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(r)
	p.add_child(h)
	_hints_box.add_child(p)
	UI.pop_in(p)
	_hints_shown += 1
	_hint_btn.text = "Hint (%d)" % (_hints.size() - _hints_shown)
	_hint_btn.disabled = _hints_shown >= _hints.size()
	if _hint_btn.disabled:
		_answer_btn.visible = true
	Sfx.play("pop")
	hint_used.emit()


## Lays out the right answer; the learner still reads it and presses Check.
func _reveal() -> void:
	if _done:
		return
	_reset()
	for line in step.lines:
		for c in _bank.get_children():
			if not c.is_queued_for_deletion() and c.get_meta("line") == line:
				c.queue_free()
				break
		_placed.append(line)
		_program.add_child(_piece(line, true))
	_check.disabled = false
	_answer_btn.visible = false
	_talk.say("Here's the answer. Read it top to bottom and see how each → piece sits under the line it belongs to, then press [b]Check[/b].", "love", "tip")
	revealed.emit()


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
			c.add_theme_stylebox_override("normal", _piece_style(UI.GOOD.darkened(0.5), _tabs(c.get_meta("line"))))
		_talk.say("Perfect script!" if _is_code else "Perfect!", "happy", "good")
		if _is_code:
			_answer_btn.text = "Explain each line"
			_answer_btn.visible = true
			_answer_btn.pressed.disconnect(_reveal)
			_answer_btn.pressed.connect(func(): Explain.open("\n".join(step.lines), "Your script, line by line"))
		solved.emit(step.get("why", ""))
		return
	_fails += 1
	var kids := _program.get_children()
	var msg := "Not quite! Something's in the wrong spot."
	if first_bad >= 0 and first_bad < kids.size():
		var bad: Button = kids[first_bad]
		bad.add_theme_stylebox_override("normal", _piece_style(UI.BAD.darkened(0.4), _tabs(bad.get_meta("line"))))
		UI.shake(bad, 8)
		msg = "Line %d: %s Tap it to send it back." % [first_bad + 1, _why_wrong(first_bad)]
	if _fails >= 2 and not _hint_btn.disabled:
		msg += "\nStuck? Press [b]Hint[/b] for a clue."
		UI.pop_in(_hint_btn, 0.0, 0.8)
	if _fails >= 3:
		_answer_btn.visible = true
		if _hint_btn.disabled:
			msg += "\nStill stuck? [b]Show answer[/b] lays it out for you."
	_talk.say(msg, "sad", "bad")
	Sfx.play("wrong")
	mistake.emit("")


## Explains what's wrong with the placed line at `i` (the first one that differs from the answer).
func _why_wrong(i: int) -> String:
	var line := _placed[i]
	if line not in step.lines:
		return "this piece is a decoy: %s." % _decoy_reason(line)
	var tabs := _tabs(line)
	var prev_tabs := _base_tabs if i == 0 else _tabs(_placed[i - 1])
	var prev := "" if i == 0 else _placed[i - 1].strip_edges()
	if i == 0 and tabs > _base_tabs:
		return "the first line can't have → because there's nothing above it for it to belong to." if _is_code else "the top piece is the root, and the root has no →."
	if _is_code and tabs > prev_tabs and not prev.ends_with(":"):
		return "this line has more → than the line above, but that line doesn't end in a colon [b]:[/b], so there's nothing for it to be inside."
	if tabs > prev_tabs + 1:
		return "this line is two steps deeper than the line above. Indentation only goes one → deeper at a time."
	if _is_code and prev.ends_with(":") and tabs <= prev_tabs:
		return "the line above ends in a colon [b]:[/b], so the next line must have one more → (it's the first line inside that block)."
	return "it doesn't go here yet. Think about what has to come before it."
