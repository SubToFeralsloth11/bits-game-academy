class_name TrophyScreen
extends Control
## Achievements and stats.


func _ready() -> void:
	var root := UI.vbox(16)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 12 if Mobile.touch else 30
	root.offset_right = -root.offset_left
	root.offset_top = 16
	root.offset_bottom = -16
	add_child(root)
	var top := UI.hbox(16)
	var back := UI.button("Back", UI.PANEL2, 16)
	back.pressed.connect(func(): AppMain.I.go("map"))
	top.add_child(back)
	top.add_child(UI.label("TROPHIES", 30, UI.GOLD, UI.black()))
	top.add_child(UI.spacer())
	var have: Array = Game.data.achievements
	top.add_child(UI.label("%d / %d unlocked" % [have.size(), Game.ACHIEVEMENTS.size()], 20, UI.MUTED, UI.bold()))
	root.add_child(top)
	var stats: Container = UI.hbox(14)
	if Mobile.touch:
		# Phones: two rows of three in portrait.
		var sg := GridContainer.new()
		sg.add_theme_constant_override("h_separation", 10)
		sg.add_theme_constant_override("v_separation", 10)
		Mobile.adapt(sg, func(narrow: bool): sg.columns = 3 if narrow else 6)
		stats = sg
	var st: Dictionary = Game.data.stats
	for pair in [["Lessons", st.lessons], ["Code runs", st.runs], ["Bugs fixed", st.fixes], ["Error types met", st.errors_seen.size()],
			["Best Code Rush", Game.data.best_arcade], ["Level", Game.level()]]:
		var p := UI.panel(UI.PANEL, 16, 14)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v := UI.vbox(2)
		v.add_child(UI.label(str(int(pair[1])), 30, UI.TEXT, UI.black()))
		v.add_child(UI.label(pair[0], 14, UI.MUTED, UI.bold()))
		p.add_child(v)
		stats.add_child(p)
	root.add_child(stats)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	if Mobile.touch:
		Mobile.adapt(grid, func(narrow: bool): grid.columns = 1 if narrow else 2)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(grid)
	var i := 0
	for a in Game.ACHIEVEMENTS:
		var got := have.has(a.id)
		var p := UI.panel(UI.PANEL if got else Color(UI.PANEL, 0.5), 16, 16)
		if got:
			p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 16, 2, Color(UI.GOLD, 0.6), 16))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var h := UI.hbox(14)
		p.add_child(h)
		h.add_child(Icon.make("trophy" if got else "lock", 48))
		var v := UI.vbox(2)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(UI.label(a.title if got else "???", 19, UI.TEXT if got else UI.MUTED, UI.black()))
		var d := UI.label(a.desc, 15, UI.MUTED)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD
		v.add_child(d)
		h.add_child(v)
		grid.add_child(p)
		UI.pop_in.call_deferred(p, i * 0.03, 0.8)
		i += 1
