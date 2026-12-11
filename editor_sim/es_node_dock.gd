class_name EsNodeDock
extends VBoxContainer
## Node dock: Signals (grouped by class, double-click to connect) and Groups.

var ed: EditorSim
var _tabs: TabBar
var _signals: Tree
var _groups_box: VBoxContainer
var _group_list: ItemList
var _group_edit: LineEdit
var _connect_btn: Button
var _sig := ""


func _init() -> void:
	_tabs = TabBar.new()
	_tabs.add_tab("Signals", EsIcons.get_icon("Signal"))
	_tabs.add_tab("Groups", EsIcons.get_icon("Groups"))
	_tabs.focus_mode = Control.FOCUS_NONE
	_tabs.tab_changed.connect(func(i: int) -> void:
		_signals.get_parent().visible = i == 0
		_groups_box.visible = i == 1)
	add_child(_tabs)

	var sv := VBoxContainer.new()
	sv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(sv)
	_signals = Tree.new()
	_signals.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_signals.hide_root = true
	_signals.item_activated.connect(_activate)
	_signals.item_selected.connect(_update_button)
	sv.add_child(_signals)
	_connect_btn = Button.new()
	_connect_btn.text = "Connect..."
	_connect_btn.icon = EsIcons.get_icon("Slot")
	_connect_btn.disabled = true
	_connect_btn.pressed.connect(_button_pressed)
	sv.add_child(_connect_btn)

	_groups_box = VBoxContainer.new()
	_groups_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_groups_box.visible = false
	add_child(_groups_box)
	var h := HBoxContainer.new()
	_groups_box.add_child(h)
	_group_edit = LineEdit.new()
	_group_edit.placeholder_text = "Group name (e.g. coins)"
	_group_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_group_edit.text_submitted.connect(func(_t: String) -> void: _add_group())
	h.add_child(_group_edit)
	var add := Button.new()
	add.text = "Add"
	add.pressed.connect(_add_group)
	h.add_child(add)
	_group_list = ItemList.new()
	_group_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_group_list.item_activated.connect(func(i: int) -> void:
		var n := ed.selected()
		if n:
			ed._push_undo()
			ed.remove_group(n, _group_list.get_item_text(i))
			ed._after_struct_change())
	_groups_box.add_child(_group_list)
	var tip := Label.new()
	tip.text = "Double-click a group to remove it."
	tip.add_theme_color_override("font_color", EsTheme.FONT_DIS)
	tip.add_theme_font_size_override("font_size", 12)
	_groups_box.add_child(tip)


func _add_group() -> void:
	var n := ed.selected()
	var g := _group_edit.text.strip_edges()
	if n == null or g == "" or not g.is_valid_ascii_identifier():
		return
	ed._push_undo()
	ed.add_group(n, g)
	_group_edit.clear()
	ed._after_struct_change()


func _arg_text(args: Array) -> String:
	var parts := PackedStringArray()
	for a in args:
		var t: String = a.get("class_name", "")
		if t == "" and a.get("type", TYPE_NIL) != TYPE_NIL:
			t = type_string(a.type)
		parts.append(a.name + (": " + t if t != "" else ""))
	return ", ".join(parts)


func refresh() -> void:
	var n := ed.selected()
	var sig := ""
	if n:
		sig = "%d|%s|%s|%s" % [n.get_instance_id(), str(ed.connections_from(n)), ed.script_of(n).hash(), str(ed.groups_of(n))]
	if sig == _sig:
		return
	_sig = sig
	_signals.clear()
	_group_list.clear()
	_connect_btn.disabled = true
	var r := _signals.create_item()
	if n == null:
		var it := _signals.create_item(r)
		it.set_text(0, "Select a node to see its signals.")
		it.set_selectable(0, false)
		it.set_custom_color(0, EsTheme.FONT_DIM)
		return
	var conns := ed.connections_from(n)
	var script_sigs := ed.script_signals(n)
	if not script_sigs.is_empty():
		_section(r, ed.script_path_of(n).get_file(), EsIcons.get_icon("Script"), script_sigs, n, conns)
	var c := n.get_class()
	while c != "" and c != "Object":
		var list := ClassDB.class_get_signal_list(c, true)
		if not list.is_empty():
			_section(r, c, EsIcons.for_class(c), list, n, conns)
		c = ClassDB.get_parent_class(c)
	for g in ed.groups_of(n):
		_group_list.add_item(g, EsIcons.get_icon("Groups"))


func _section(r: TreeItem, title: String, icon: Texture2D, sigs: Array, n: Node, conns: Array) -> void:
	var cat := _signals.create_item(r)
	cat.set_text(0, title)
	cat.set_icon(0, icon)
	cat.set_icon_max_width(0, 16)
	cat.set_selectable(0, false)
	cat.set_custom_bg_color(0, Color("#414a5a"))
	cat.set_custom_color(0, EsTheme.FONT_HL)
	var sorted := sigs.duplicate()
	sorted.sort_custom(func(a, b) -> bool: return String(a.name) < String(b.name))
	for s in sorted:
		var it := _signals.create_item(cat)
		it.set_text(0, "%s(%s)" % [s.name, _arg_text(s.args)])
		it.set_icon(0, EsIcons.get_icon("Signal"))
		it.set_icon_max_width(0, 16)
		it.set_metadata(0, {"signal": s.name})
		it.set_tooltip_text(0, "Signal: %s\nDouble-click to connect it to a method." % s.name)
		for cn in conns:
			if cn[0] == s.name:
				var ci := _signals.create_item(it)
				var to: Node = cn[1]
				ci.set_text(0, "%s :: %s()" % [to.name, cn[2]])
				ci.set_icon(0, EsIcons.get_icon("Slot"))
				ci.set_icon_max_width(0, 16)
				ci.set_metadata(0, {"signal": s.name, "to": to, "method": cn[2], "own": cn[3]})
				ci.set_tooltip_text(0, "Connected to %s() in %s's script.\nDouble-click to jump to it." % [cn[2], to.name])


func _update_button() -> void:
	var it := _signals.get_selected()
	var m = it.get_metadata(0) if it else null
	_connect_btn.disabled = m == null
	if m is Dictionary and m.has("to"):
		_connect_btn.text = "Disconnect"
		_connect_btn.icon = EsIcons.get_icon("Close")
		_connect_btn.disabled = not m.own
	else:
		_connect_btn.text = "Connect..."
		_connect_btn.icon = EsIcons.get_icon("Slot")


func _button_pressed() -> void:
	var it := _signals.get_selected()
	var n := ed.selected()
	if it == null or n == null or not (it.get_metadata(0) is Dictionary):
		return
	var m: Dictionary = it.get_metadata(0)
	if m.has("to"):
		if m.own:
			ed.disconnect_signal(n, m.signal, m.to, m.method)
	else:
		ed.open_connect_dialog(n, m.signal)


func _activate() -> void:
	var it := _signals.get_selected()
	var n := ed.selected()
	if it == null or n == null or not (it.get_metadata(0) is Dictionary):
		return
	var m: Dictionary = it.get_metadata(0)
	if m.has("to"):
		ed.open_script(ed.script_path_of(m.to))
		ed.script_editor.goto_func(m.method)
	else:
		ed.open_connect_dialog(n, m.signal)
