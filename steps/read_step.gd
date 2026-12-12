extends StepBase
## Explanation card with an optional runnable example.

var _out: RichTextLabel
var _out_panel: PanelContainer
var _cont: Button


func _ready() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var outer := UI.vbox(16)
	center.add_child(outer)
	var pad := Control.new()
	pad.custom_minimum_size.y = 10
	outer.add_child(pad)
	var p := card(900)
	outer.add_child(p)
	var v := UI.vbox(18)
	p.add_child(v)
	var head := UI.hbox(16)
	var talk := BitTalk.new(84, 18)
	talk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(talk)
	if step.has("image"):
		var path := Sandbox.ASSET_DIR + str(step.image)
		if ResourceLoader.exists(path):
			var tr := TextureRect.new()
			tr.texture = load(path)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(110, 110)
			head.add_child(tr)
			_wiggle.call_deferred(tr)
	v.add_child(head)
	talk.say(["Check this out!", "Here's the idea:", "Quick lesson!", "Ooh, this one's cool."].pick_random(), "happy")
	var body := UI.rich(step.get("text", ""), 21)
	v.add_child(body)
	if step.has("example"):
		var ex := code_view(step.example)
		v.add_child(ex)
		var row := UI.hbox(12)
		var run := UI.button("Run it  ▶", UI.GOOD, 18)
		run.pressed.connect(_run_example)
		row.add_child(run)
		var explain := UI.button("Explain each line", UI.PANEL2, 16)
		explain.pressed.connect(func(): Explain.open(step.example))
		row.add_child(explain)
		row.add_child(UI.label("Run it to see what it prints!", 15, UI.MUTED))
		v.add_child(row)
		_out_panel = UI.panel(Color("#0d0f18"), 12, 14)
		_out_panel.visible = false
		var ov := UI.vbox(6)
		ov.add_child(UI.label("OUTPUT", 12, UI.MUTED, UI.black()))
		_out = UI.rich("", 17)
		ov.add_child(_out)
		_out_panel.add_child(ov)
		v.add_child(_out_panel)
	var bottom := UI.hbox()
	bottom.add_child(UI.spacer())
	_cont = UI.button("Got it!  ▶", accent, 20, 200)
	_cont.pressed.connect(func(): advance.emit())
	bottom.add_child(_cont)
	v.add_child(bottom)
	UI.pop_in.call_deferred(p)


func _wiggle(c: Control) -> void:
	c.pivot_offset = c.size / 2
	var tw := c.create_tween().set_loops()
	tw.tween_property(c, "rotation", 0.08, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(c, "rotation", -0.08, 0.9).set_trans(Tween.TRANS_SINE)


func _run_example() -> void:
	Sfx.play("run")
	Game.note_run()
	var r := await Checker.run(step.example, [], self, float(step.get("wait", 0.0)))
	_out_panel.visible = true
	var txt := ""
	for l in r.output:
		txt += "[code]%s[/code]\n" % l.replace("[", "[lb]")
	if not r.pass:
		txt += "[color=#ff8fa0]%s[/color]" % r.message
	elif r.output.is_empty():
		txt += "[color=#8f98bf](nothing printed)[/color]"
	_out.text = txt
	UI.pop_in(_out_panel, 0.0, 0.9)


func on_enter_pressed() -> void:
	advance.emit()
