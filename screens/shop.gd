class_name ShopScreen
extends Control
## Bit's Closet: spend coins on colours and hats for Bit.

var _preview: BitFace
var _coins: Label
var _grid: GridContainer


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
	top.add_child(UI.label("BIT'S CLOSET", 30, UI.PURPLE.lightened(0.3), UI.black()))
	top.add_child(UI.spacer())
	top.add_child(Icon.make("coin", 30))
	_coins = UI.label("", 28, UI.GOLD, UI.black())
	top.add_child(_coins)
	root.add_child(top)
	var body := UI.row(24)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var left := UI.panel(UI.PANEL, 22, 22)
	left.custom_minimum_size.x = 380
	var lv := UI.vbox(12)
	left.add_child(lv)
	_preview = BitFace.new()
	_preview.custom_minimum_size = Vector2(320, 320)
	_preview.mood = "happy"
	lv.add_child(_preview)
	var tip := UI.label("Earn coins by finishing lessons (more stars = more coins) and playing Code Rush.", 16, UI.MUTED)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD
	lv.add_child(tip)
	body.add_child(left)
	if Mobile.touch:
		# Phones: a smaller Bit, above the items in portrait.
		left.custom_minimum_size.x = 0
		Mobile.adapt(body, func(narrow: bool):
			body.vertical = narrow
			_preview.custom_minimum_size = Vector2(130, 130) if narrow else Vector2(200, 200)
			left.custom_minimum_size.x = 0 if narrow else 240)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 3
	if Mobile.touch:
		Mobile.adapt(_grid, func(narrow: bool): _grid.columns = 2 if narrow else 3)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 16)
	scroll.add_child(_grid)
	_build()


func _build() -> void:
	_coins.text = str(Game.data.coins)
	for c in _grid.get_children():
		c.queue_free()
	for item in Game.SHOP:
		var owned: bool = Game.data.owned.has(item.id)
		var equipped: bool = Game.data.skin == item.id or Game.data.hat == item.id
		var p := UI.panel(UI.PANEL, 18, 14)
		if equipped:
			p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 18, 3, UI.GOOD, 14))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v := UI.vbox(8)
		p.add_child(v)
		var face := BitFace.new()
		face.custom_minimum_size = Vector2(120, 120)
		face.bob = false
		if item.kind == "skin":
			face.skin_override = Color(item.color)
		else:
			face.hat_override = item.id
		v.add_child(face)
		var n := UI.label(item.name, 18, UI.TEXT, UI.black())
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(n)
		var b: Button
		if equipped:
			b = UI.button("Wearing", UI.GOOD.darkened(0.3), 16)
			b.disabled = true
		elif owned:
			b = UI.button("Wear", UI.ACCENT, 16)
			b.pressed.connect(_equip.bind(item))
		else:
			b = UI.button("Buy  %d" % item.price, UI.GOLD if Game.data.coins >= item.price else UI.PANEL2, 16)
			b.disabled = Game.data.coins < item.price
			b.pressed.connect(_buy.bind(item, p))
		face.mouse_filter = Control.MOUSE_FILTER_PASS
		var try_on := func():
			_preview.skin_override = Color(item.color) if item.kind == "skin" else Color(0, 0, 0, 0)
			_preview.hat_override = item.id if item.kind == "hat" else ""
		if Mobile.touch:
			# No hover on a phone: tap an item to try it on.
			p.gui_input.connect(func(e: InputEvent):
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					try_on.call())
		else:
			p.mouse_entered.connect(try_on)
			p.mouse_exited.connect(func():
				_preview.skin_override = Color(0, 0, 0, 0)
				_preview.hat_override = "")
		v.add_child(b)
		_grid.add_child(p)


func _buy(item: Dictionary, p: Control) -> void:
	if Game.data.coins < item.price:
		return
	Game.add_coins(-int(item.price))
	Game.data.owned.append(item.id)
	Game.unlock("shopper")
	Sfx.play("levelup")
	AppMain.I.confetti.burst(p.get_global_rect().get_center(), 80)
	_equip(item)


func _equip(item: Dictionary) -> void:
	if item.kind == "skin":
		Game.data.skin = item.id
	else:
		Game.data.hat = item.id
	Game.save()
	_preview.react("love", 1.5)
	Sfx.play("pop")
	_build()
