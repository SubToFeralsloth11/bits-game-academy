extends StepBase
## Practice in the Godot editor simulator with a live goal checklist.

const SIM_PATH := "res://editor_sim/editor_sim.gd"

var _sim: Control
var _goal_rows: Array = [] # [Icon, Label, bool done]
var _talk: BitTalk
var _hints_shown := 0
var _hint_btn: Button
var _done := false
var _poll := 0.0
var _body: VBoxContainer
var _collapsed := false
var _mission: PanelContainer
var _details: Control
var _was_playing := false
var _name_tip_given := false


func _ready() -> void:
	Mobile.want_dense(self)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	add_child(margin)
	_body = UI.vbox(8)
	margin.add_child(_body)
	_mission = UI.panel(UI.PANEL, 16, 14)
	_mission.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 16, 2, Color(accent, 0.6), 14))
	_body.add_child(_mission)
	var mh := UI.hbox(16)
	_mission.add_child(mh)
	var left := UI.vbox(8)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.3
	mh.add_child(left)
	var top := UI.hbox(10)
	top.add_child(chip("GODOT EDITOR PRACTICE", Color("#478cbf")))
	var toggle := UI.button("Hide mission", UI.PANEL2, 13)
	toggle.pressed.connect(func():
		_collapsed = not _collapsed
		_details.visible = not _collapsed
		toggle.text = "Show mission" if _collapsed else "Hide mission")
	top.add_child(toggle)
	left.add_child(top)
	_details = UI.vbox(8)
	left.add_child(_details)
	var task := UI.rich(step.get("task", ""), 17)
	_details.add_child(task)
	_talk = BitTalk.new(52, 15)
	_details.add_child(_talk)
	var right := UI.vbox(6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mh.add_child(right)
	right.add_child(UI.label("GOALS", 12, UI.MUTED, UI.black()))
	var goals: Array = step.get("goals", [])
	var gscroll := ScrollContainer.new()
	gscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gscroll.custom_minimum_size.y = mini(goals.size() * 30, 124)
	right.add_child(gscroll)
	var glist := UI.vbox(4)
	glist.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gscroll.add_child(glist)
	for g in goals:
		var row := UI.hbox(8)
		var ic := Icon.make("star_empty", 22)
		ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(ic)
		var l := UI.rich(g.text, 16)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		glist.add_child(row)
		_goal_rows.append([ic, l, false])
	var btns := UI.hbox(8)
	var hints: Array = step.get("hints", [])
	_hint_btn = UI.button("Hint (%d)" % hints.size(), Color("#c49a2c"), 14)
	_hint_btn.disabled = hints.is_empty()
	_hint_btn.pressed.connect(_hint)
	btns.add_child(_hint_btn)
	if step.has("solution"):
		var show := UI.button("Show me", UI.PANEL2, 14)
		show.tooltip_text = "Bit does it for you (fewer stars)"
		show.pressed.connect(_show_me)
		btns.add_child(show)
	var restart := UI.button("Restart", UI.PANEL2, 14)
	restart.pressed.connect(func(): _load_project())
	btns.add_child(restart)
	right.add_child(btns)
	if not ResourceLoader.exists(SIM_PATH):
		_body.add_child(UI.rich("[center]The editor simulator is still being built. Press Skip for now.[/center]"))
		var skip := UI.button("Skip", UI.PANEL2, 16)
		skip.pressed.connect(func(): advance.emit())
		_body.add_child(skip)
		return
	_sim = load(SIM_PATH).new()
	_sim.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_sim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_child(_sim)
	_load_project()
	if _sim.has_signal("changed"):
		_sim.changed.connect(_check_goals)
	_talk.say(["Time to use the real editor! Follow the goals on the right.", "Your Godot workshop awaits!", "Let's build it in the editor!"].pick_random(), "happy")


func _load_project() -> void:
	if _sim == null:
		return
	_sim.load_project(step.get("project", {}).duplicate(true))
	for r in _goal_rows:
		r[2] = false
		r[0].kind = "star_empty"
		r[0].queue_redraw()


func _process(delta: float) -> void:
	if _done or _sim == null:
		return
	# Give the game window room while the game runs.
	var playing: bool = _sim.get("is_playing") == true
	if playing != _was_playing:
		_was_playing = playing
		_details.visible = not playing and not _collapsed
	_poll += delta
	if _poll > 0.25:
		_poll = 0.0
		_check_goals()


func _check_goals() -> void:
	if _done or _sim == null:
		return
	var all := true
	var goals: Array = step.get("goals", [])
	for i in goals.size():
		var g: Dictionary = goals[i]
		var row: Array = _goal_rows[i]
		# Run-time goals ("play"/"manual") look at a moving game (jump height, speed, on floor) and
		# stop being true when it moves on or stops; once seen, they stay done.
		var latched: bool = row[2] and (g.get("play", false) or g.get("manual", false))
		var ok: bool = latched or g.check.call(_sim) == true
		if ok and not row[2]:
			row[2] = true
			row[0].kind = "star"
			row[0].queue_redraw()
			UI.pop_in(row[0], 0.0, 0.3)
			AppMain.I.confetti.sparkle(row[0].get_global_rect().get_center(), 16)
			Sfx.play("star")
			row[1].modulate = Color("#9ff5bd")
		elif not ok and row[2]:
			row[2] = false
			row[0].kind = "star_empty"
			row[0].queue_redraw()
			row[1].modulate = Color.WHITE
		all = all and ok
	if all and not goals.is_empty():
		_done = true
		_talk.say("You did it like a real Godot dev!", "happy", "good")
		Game.note_first_try(_hints_shown == 0)
		solved.emit(step.get("why", ""))
	# A goal only matched by forgiving capitals/spaces ("hero" for "Hero"): say how real Godot sees it.
	var ln: Array = _sim.get("loose_name")
	if not _name_tip_given and not ln.is_empty():
		_name_tip_given = true
		_talk.say("I counted [b]%s[/b] as [b]%s[/b], but real Godot is picky: code looking for \"%s\" needs that exact name, capitals included." % [ln[0], ln[1], ln[1]], "think", "tip")


func _hint() -> void:
	var hints: Array = step.get("hints", [])
	if _hints_shown >= hints.size():
		return
	_talk.say(hints[_hints_shown], "think", "tip")
	_hints_shown += 1
	_hint_btn.text = "Hint (%d)" % (hints.size() - _hints_shown)
	_hint_btn.disabled = _hints_shown >= hints.size()
	if _collapsed:
		_details.visible = true
		_collapsed = false
	hint_used.emit()


func _show_me() -> void:
	_load_project()
	var f: Callable = step.solution
	f.call(_sim)
	if step.get("goals", []).any(func(g): return g.get("play", false)):
		_sim.play()
	revealed.emit()
	_talk.say("Like this! Look at the Scene dock and Inspector to see what changed.", "love", "tip")
	_check_goals()


func _exit_tree() -> void:
	if _sim and _sim.has_method("stop") and _sim.get("is_playing"):
		_sim.stop()
