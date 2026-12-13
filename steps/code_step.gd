extends StepBase
## Hands-on coding: "code" (write it), "fix" (bug hunt) and "stage" (drive Bit in a live mini world).

var _edit: CodeEdit
var _console: RichTextLabel
var _talk: BitTalk
var _hints_box: VBoxContainer
var _hint_btn: Button
var _answer_btn: Button
var _run_btn: Button
var _hints_shown := 0
var _fails := 0
var _runs := 0
var _done := false
var _busy := false
# stage
var _stage: Stage
var _stage_checks: Array = []
var _stage_ctx: Dictionary = {}
var _stage_timeout := 4.0
var _stage_pass_t := -1.0
# phones
var _panes: Array[Control] = []
var _tabs: Array[Button] = []


func _ready() -> void:
	var is_stage: bool = step.type == "stage"
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	add_child(margin)
	var split := UI.row(18)
	margin.add_child(split)
	# ---- left: task
	var left := UI.panel(UI.PANEL, 20, 20)
	left.custom_minimum_size.x = 380 if is_stage else 420
	split.add_child(left)
	var ls := ScrollContainer.new()
	ls.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(ls)
	var lv := UI.vbox(14)
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ls.add_child(lv)
	match step.type:
		"fix":
			lv.add_child(chip("BUG HUNT", UI.BAD))
		"stage":
			lv.add_child(chip("BIT'S PLAYGROUND", UI.TEAL))
		_:
			lv.add_child(chip("YOUR TURN: CODE IT", UI.GOOD))
	lv.add_child(UI.rich(step.get("task", ""), 19))
	_hints_box = UI.vbox(10)
	lv.add_child(_hints_box)
	lv.add_child(UI.spacer(false))
	_talk = BitTalk.new(72, 16)
	lv.add_child(_talk)
	if not Mobile.touch:
		var keys := UI.label("Run: Ctrl/⌘ + Enter    Indent: Tab", 13, UI.MUTED)
		lv.add_child(keys)
	# ---- center: editor
	var mid := UI.vbox(10)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(mid)
	var bar := UI.hbox(10)
	_run_btn = UI.button("Run  ▶", UI.GOOD, 20, 140)
	_run_btn.pressed.connect(_run)
	bar.add_child(_run_btn)
	var reset := UI.button("Reset", UI.PANEL2, 16)
	reset.tooltip_text = "Put the starting code back"
	reset.pressed.connect(func():
		_edit.text = Checker.code_text(step.starter)
		_clear_marks())
	bar.add_child(reset)
	var explain := UI.button("Explain my code", UI.PANEL2, 16)
	explain.tooltip_text = "Reads your code back to you: what each line and symbol does"
	explain.pressed.connect(func(): Explain.open(_edit.text, "Your code, line by line"))
	bar.add_child(explain)
	bar.add_child(UI.spacer())
	var hints: Array = step.get("hints", [])
	_hint_btn = UI.button("Hint (%d)" % hints.size(), Color("#c49a2c"), 16)
	_hint_btn.disabled = hints.is_empty()
	_hint_btn.pressed.connect(_hint)
	bar.add_child(_hint_btn)
	_answer_btn = UI.button("Show answer", UI.PANEL2, 16)
	_answer_btn.visible = false
	_answer_btn.pressed.connect(_reveal)
	bar.add_child(_answer_btn)
	mid.add_child(bar)
	_edit = UI.code_edit(true)
	_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_edit.text = Game.saved_code(code_key(), Checker.code_text(step.starter))
	_edit.text_changed.connect(func():
		Game.store_code(code_key(), _edit.text)
		_clear_marks())
	_edit.gui_input.connect(_editor_keys)
	mid.add_child(_edit)
	var console_panel := UI.panel(Color("#0d0f18"), 14, 14)
	console_panel.custom_minimum_size.y = 170
	var cv := UI.vbox(4)
	var ch := UI.hbox()
	ch.add_child(UI.label("OUTPUT", 12, UI.MUTED, UI.black()))
	cv.add_child(ch)
	var cs := ScrollContainer.new()
	cs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_console = UI.rich("[color=#5b6385]Press Run to try your code.[/color]", 17)
	_console.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cs.add_child(_console)
	cv.add_child(cs)
	console_panel.add_child(cv)
	var game: Control = null
	if is_stage:
		console_panel.custom_minimum_size.y = 150
		var right := UI.vbox(10)
		right.custom_minimum_size.x = 560
		split.add_child(right)
		var svc := SubViewportContainer.new()
		svc.stretch = true
		svc.custom_minimum_size = Vector2(560, 315)
		var sv := SubViewport.new()
		sv.size = Vector2i(640, 360)
		sv.handle_input_locally = false
		svc.add_child(sv)
		_stage = Stage.new()
		sv.add_child(_stage)
		var frame := UI.panel(Color("#0d0f18"), 14, 6)
		if Mobile.touch:
			# Scale the 640x360 stage to whatever room the phone has, keeping its shape.
			svc.custom_minimum_size = Vector2.ZERO
			svc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			svc.size_flags_vertical = Control.SIZE_EXPAND_FILL
			sv.size_2d_override = Vector2i(640, 360)
			sv.size_2d_override_stretch = true
			var aspect := AspectRatioContainer.new()
			aspect.ratio = 640.0 / 360.0
			aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL
			aspect.add_child(svc)
			frame.add_child(aspect)
			frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
		else:
			frame.add_child(svc)
		right.add_child(frame)
		if step.get("setup", {}).get("input", false):
			right.add_child(UI.label("Use the on-screen arrows while it runs!" if Mobile.touch else "Use the arrow keys while it runs!", 15, UI.GOLD, UI.bold()))
		console_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		right.add_child(console_panel)
		_stage.reset(step.get("setup", {}))
		game = right
	else:
		mid.add_child(console_panel)
	var intro := "Find the bug and squash it!" if step.type == "fix" else ("Write a script for me and I'll do it!" if is_stage else "Your turn! Write the code, then press [b]Run[/b].")
	_talk.say(intro, "happy")
	if Mobile.touch:
		_touch_layout(split, left, mid, console_panel, game, [_run_btn, explain])
	else:
		# (On phones this would pop the keyboard up before the task is even read.)
		_edit.grab_focus.call_deferred()


## Phones: the code editor plus one switchable pane (Task / Output / Game) beside it in
## landscape, under it in portrait (the editor stays on top, clear of the on-screen keyboard).
func _touch_layout(split: BoxContainer, task: Control, mid: Control, console: Control, game: Control, bar_buttons: Array) -> void:
	var side := UI.vbox(8)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var tabs := UI.hbox(8)
	side.add_child(tabs)
	var panes: Array[Control] = [task, console]
	var names := ["Task", "Output"]
	if game:
		# The game pane is the stage with its console under it.
		names = ["Task", "Game"]
		panes = [task, game]
		console.custom_minimum_size.y = 90
	for c in [task, mid, console, game]:
		if c and c.get_parent():
			c.get_parent().remove_child(c)
	if game:
		game.add_child(console)
		game.custom_minimum_size.x = 0
	task.custom_minimum_size.x = 0
	for i in panes.size():
		var pane := panes[i]
		pane.size_flags_vertical = Control.SIZE_EXPAND_FILL
		side.add_child(pane)
		var b := UI.button(names[i], UI.PANEL2, 16)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_show_pane.bind(i))
		tabs.add_child(b)
	_panes = panes
	_tabs.assign(tabs.get_children())
	_show_pane(0)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var run: Button = bar_buttons[0]
	var explain: Button = bar_buttons[1]
	Mobile.adapt(self, func(narrow: bool):
		# Portrait phones: a shorter toolbar so Hint stays on screen.
		run.custom_minimum_size.x = 96 if narrow else 140
		explain.text = "Explain" if narrow else "Explain my code"
		for c in split.get_children():
			split.remove_child(c)
		split.vertical = narrow
		split.add_child(side if not narrow else mid)
		split.add_child(mid if not narrow else side)
		mid.size_flags_stretch_ratio = 1.0 if narrow else 1.25)


func _show_pane(i: int) -> void:
	for k in _panes.size():
		_panes[k].visible = k == i
		_tabs[k].set_pressed_no_signal(k == i)


func _editor_keys(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode in [KEY_ENTER, KEY_KP_ENTER] and e.is_command_or_control_pressed():
		accept_event()
		_edit.get_viewport().set_input_as_handled()
		_run()


func on_enter_pressed() -> void:
	pass


func _clear_marks() -> void:
	for i in _edit.get_line_count():
		_edit.set_line_background_color(i, Color(0, 0, 0, 0))


func _mark_line(line: int, col: Color) -> void:
	if line > 0 and line <= _edit.get_line_count():
		_edit.set_line_background_color(line - 1, col)
		_edit.set_caret_line(line - 1)
		_edit.center_viewport_to_caret()


func _hint() -> void:
	var hints: Array = step.get("hints", [])
	if _hints_shown >= hints.size():
		return
	var p := UI.panel(Color("#3d3520"), 14, 12)
	var h := UI.hbox(10)
	h.add_child(Icon.make("bulb", 26))
	var r := UI.rich(hints[_hints_shown], 17)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(r)
	p.add_child(h)
	_hints_box.add_child(p)
	if _panes.size() > 1:
		_show_pane(0)
	UI.pop_in(p)
	_hints_shown += 1
	_hint_btn.text = "Hint (%d)" % (hints.size() - _hints_shown)
	_hint_btn.disabled = _hints_shown >= hints.size()
	Sfx.play("pop")
	hint_used.emit()


func _reveal() -> void:
	_edit.text = Checker.code_text(step.solution)
	_talk.say("Here's one way to do it. Read it carefully, then press [b]Run[/b]!", "love", "tip")
	revealed.emit()


func _set_console(lines: Array, extra := "") -> void:
	var txt := ""
	for l in lines:
		txt += "[code]%s[/code]\n" % str(l).replace("[", "[lb]")
	if lines.is_empty() and extra == "":
		txt = "[color=#5b6385](nothing printed)[/color]"
	_console.text = txt + extra


func _run() -> void:
	if _done or _busy:
		return
	_busy = true
	_runs += 1
	Game.note_run()
	Sfx.play("run")
	_clear_marks()
	UI.pop_in(_run_btn, 0.0, 0.85)
	if _panes.size() > 1:
		_show_pane(1)
		get_viewport().gui_release_focus()
		DisplayServer.virtual_keyboard_hide()
	if step.type == "stage":
		await _run_stage()
	else:
		var r := await Checker.run(_edit.text, step.get("checks", []), self, float(step.get("wait", 0.0)))
		_handle_result(r)
	_busy = false


func _handle_result(r: Dictionary) -> void:
	if r.pass:
		_set_console(r.output, "\n[color=#4ade80][b]✓ All checks passed![/b][/color]")
		_win()
		return
	_fails += 1
	if _fails >= 3 and step.has("solution"):
		_answer_btn.visible = true
	# Stuck a second time: point at the next unused hint (or the answer once hints run out).
	var nudge := ""
	if _fails >= 2 and not _hint_btn.disabled:
		nudge = "\nStuck? Press [b]Hint[/b] for a clue."
		UI.pop_in(_hint_btn, 0.0, 0.8)
	elif _answer_btn.visible:
		nudge = "\nStill stuck? [b]Show answer[/b] shows one way to do it."
	match r.stage:
		"compile", "runtime":
			for e in r.errors:
				Game.note_error(e.msg)
			_mark_line(r.error_line, Color(1, 0.3, 0.4, 0.22))
			_set_console(r.output, "\n[color=#ff8fa0][b]✗ Error[/b][/color]  " + r.message)
			_talk.say(r.message + nudge, "sad", "bad")
			Sfx.play("wrong")
			UI.shake(_edit, 6)
		_:
			_set_console(r.output, "\n[color=#ffd166][b]✗ Not quite[/b][/color]  " + r.message)
			_talk.say(r.message + nudge, "think", "tip")
			Sfx.play("fail_soft")
	mistake.emit(r.message)


func _win() -> void:
	_done = true
	_run_btn.disabled = true
	Game.note_first_try(_runs == 1)
	if step.type == "fix":
		Game.note_fix()
	var praise: String = ["It works!", "Beautiful code!", "You're a natural!", "Ship it!", "Woohoo!", "That's how it's done!"].pick_random()
	_talk.say(praise, "happy", "good")
	AppMain.I.burst_at(_run_btn, 50)
	solved.emit(step.get("why", ""))


# ---------------------------------------------------------------- stage

func _run_stage() -> void:
	_stage.stop()
	_stage.reset(step.get("setup", {}))
	var comp := CodeRunner.compile(_edit.text)
	if not comp.ok:
		var e: Dictionary = comp.errors[0]
		_handle_result({"pass": false, "stage": "compile", "errors": comp.errors, "error_line": e.line,
			"message": Checker._error_message(e, _edit.text), "output": []})
		return
	var obj := CodeRunner.instantiate(comp.script)
	if not (obj is Node2D):
		if obj is Node:
			obj.free()
		_handle_result({"pass": false, "stage": "runtime", "errors": [], "error_line": 1,
			"message": "Bit's script must start with [code]extends Node2D[/code].", "output": []})
		return
	get_viewport().gui_release_focus()
	_talk.say("Running... (watch me go!)", "wow")
	CodeRunner.start()
	_stage_ctx = {"output": [], "code": _edit.text, "node": obj, "stage": _stage, "time": 0.0}
	_stage_checks = step.get("checks", [])
	_stage_timeout = float(step.get("seconds", 4.0))
	_stage_pass_t = -1.0
	_stage.start(obj)
	_set_console([])
	while true:
		await get_tree().process_frame
		if not is_inside_tree():
			CodeRunner.stop()
			return
		var got := CodeRunner.drain()
		_stage_ctx.output.append_array(Checker.clean_lines(got.lines))
		_stage_ctx.time = _stage.elapsed
		if not got.errors.is_empty():
			CodeRunner.stop()
			_stage.stop()
			var e: Dictionary = got.errors[0]
			_handle_result({"pass": false, "stage": "runtime", "errors": got.errors, "error_line": e.line,
				"message": "Your code crashed! " + Checker._error_message(e, _edit.text), "output": _stage_ctx.output})
			return
		if got.lines.size() > 0:
			_set_console(_stage_ctx.output.slice(-60))
		var fail_msg := ""
		for chk in _stage_checks:
			fail_msg = Checker.evaluate(chk, _stage_ctx)
			if fail_msg != "":
				break
		if fail_msg == "":
			if _stage_pass_t < 0:
				_stage_pass_t = _stage.elapsed
			if _stage.elapsed - _stage_pass_t > 0.4:
				CodeRunner.stop()
				_set_console(_stage_ctx.output.slice(-60), "\n[color=#4ade80][b]✓ All checks passed![/b][/color]")
				_win()
				return
		elif _stage.elapsed > _stage_timeout:
			CodeRunner.stop()
			_stage.stop()
			_handle_result({"pass": false, "stage": "check", "errors": [], "error_line": -1, "message": fail_msg, "output": _stage_ctx.output})
			return
