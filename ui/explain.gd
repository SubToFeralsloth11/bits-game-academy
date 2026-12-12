class_name Explain
extends RefCounted
## Plain-English reading of code: what each line does, which block it sits inside, and what every
## symbol in it is for (brackets, quotes, commas, colons...). Explain.open(code) pops it up.

const KEYWORD_MEANING := {
	"extends": "says what kind of node this script powers",
	"func": "makes a new function (a named list of steps)",
	"var": "makes a new variable (a labelled box)",
	"const": "makes a constant (a box that never changes)",
	"signal": "declares a signal (a message this node can shout)",
	"if": "asks a yes/no question",
	"elif": "\"else if\": asks another question when the one above was no",
	"else": "\"otherwise\": runs when every question above was no",
	"for": "starts a loop that repeats",
	"in": "\"inside\": goes through each item of what follows",
	"while": "repeats as long as the question stays yes",
	"match": "compares one value with a list of options",
	"return": "ends the function and hands back a value",
	"pass": "does nothing: a placeholder so the block isn't empty",
	"and": "both sides must be true",
	"or": "at least one side must be true",
	"not": "flips true and false",
	"true": "yes / on",
	"false": "no / off",
	"null": "nothing at all",
	"self": "this node itself",
	"break": "jumps out of the loop right now",
	"continue": "skips to the next round of the loop",
	"await": "waits for something to finish",
}

const BUILTIN_MEANING := {
	"print": "shows things in the Output panel",
	"str": "turns a value into text",
	"int": "turns a value into a whole number",
	"float": "turns a value into a decimal number",
	"range": "counts: range(3) gives 0, 1, 2",
	"len": "counts how long something is",
	"randi_range": "picks a random whole number between two numbers",
	"randf_range": "picks a random decimal between two numbers",
	"add_child": "puts a node into the game, under this node",
	"queue_free": "removes the node from the game",
	"move_and_slide": "moves the body by its velocity, sliding along walls",
	"is_on_floor": "is the body standing on the ground?",
	"preload": "loads a file (a scene, picture...) when the script starts",
	"load": "loads a file (a scene, picture...)",
	"instantiate": "makes a new copy of a saved scene",
	"append": "adds an item to the end of a list",
	"pop_back": "takes the last item off a list",
	"size": "counts the items",
	"connect": "links a signal to a function that answers it",
	"emit": "shouts the signal",
	"get_node": "finds a node in the scene tree",
	"is_action_pressed": "is that key held down?",
	"is_action_just_pressed": "was that key pressed this very frame?",
	"get_axis": "gives -1, 0 or 1 from two keys",
}


## One sentence about what a whole line does ("" for blank lines).
static func line(src: String) -> String:
	var s := src.strip_edges()
	if s == "":
		return ""
	if s.begins_with("#"):
		return "A comment: a note for humans. Godot skips it."
	var m: RegExMatch
	m = _m("^extends (\\w+)", s)
	if m:
		return "This script powers a [b]%s[/b] node and gets all of its abilities." % m.get_string(1)
	m = _m("^func (\\w+)\\((.*)\\)\\s*(->\\s*\\w+\\s*)?:", s)
	if m:
		var n := m.get_string(1)
		var args := m.get_string(2).strip_edges()
		match n:
			"_ready":
				return "Starts [b]_ready[/b]. Godot runs the lines indented under it [b]once[/b], when the node appears."
			"_process":
				return "Starts [b]_process[/b]. Godot runs the lines indented under it [b]every frame[/b]. [code]delta[/code] is the time since the last frame."
			"_physics_process":
				return "Starts [b]_physics_process[/b]. Godot runs the lines under it [b]60 times a second[/b], for movement and physics."
			"_input", "_unhandled_input":
				return "Starts [b]%s[/b]. Godot runs it whenever a key, click or touch happens." % n
		if args == "":
			return "Makes your own function called [b]%s[/b]. The lines indented under it run each time you call [code]%s()[/code]." % [n, n]
		return "Makes your own function called [b]%s[/b] that takes [b]%s[/b]. The lines under it run each time you call it with values in the brackets." % [n, args]
	m = _m("^(var|const) (\\w+)\\s*(:\\s*(\\w+))?\\s*(:?=)\\s*(.+)$", s)
	if m:
		var kind := "constant (it never changes)" if m.get_string(1) == "const" else "variable (a labelled box)"
		var typed := " Its type is locked, so it can only ever hold that kind of value." if m.get_string(5) == ":=" or m.get_string(4) != "" else ""
		return "Makes a %s called [b]%s[/b] and puts [code]%s[/code] in it.%s" % [kind, m.get_string(2), _bb(m.get_string(6)), typed]
	m = _m("^var (\\w+)", s)
	if m:
		return "Makes an empty variable (a labelled box) called [b]%s[/b]." % m.get_string(1)
	m = _m("^signal (\\w+)", s)
	if m:
		return "Declares a signal called [b]%s[/b]: a message this node can shout." % m.get_string(1)
	m = _m("^if (.+):$", s)
	if m:
		return "Asks: is [code]%s[/code] true? Only if yes, the lines indented under it run." % _bb(m.get_string(1))
	m = _m("^elif (.+):$", s)
	if m:
		return "Otherwise asks: is [code]%s[/code] true? If yes, the lines under it run." % _bb(m.get_string(1))
	if s == "else:":
		return "Otherwise (every question above was no): run the lines under it."
	m = _m("^for (\\w+) in range\\((.+)\\):$", s)
	if m:
		return "Repeats the lines under it [b]%s[/b] times. [code]%s[/code] counts 0, 1, 2... each time round." % [_bb(m.get_string(2)), m.get_string(1)]
	m = _m("^for (\\w+) in (.+):$", s)
	if m:
		return "Repeats the lines under it once for every item in [code]%s[/code], calling the current one [code]%s[/code]." % [_bb(m.get_string(2)), m.get_string(1)]
	m = _m("^while (.+):$", s)
	if m:
		return "Keeps repeating the lines under it as long as [code]%s[/code] is true." % _bb(m.get_string(1))
	m = _m("^match (.+):$", s)
	if m:
		return "Looks at [code]%s[/code] and runs the option below that fits it." % _bb(m.get_string(1))
	if s == "_:":
		return "The \"anything else\" option: runs when no option above fit."
	m = _m("^(\"[^\"]*\"|-?\\d+(\\.\\d+)?|\\w+):$", s)
	if m:
		return "An option: if the value is [code]%s[/code], the lines under it run." % _bb(m.get_string(1))
	m = _m("^return\\s*(.*)$", s)
	if m:
		return "Ends the function and hands back [code]%s[/code]." % _bb(m.get_string(1)) if m.get_string(1) != "" else "Ends the function right here."
	if s == "pass":
		return "Does nothing. It's a placeholder so the block isn't empty."
	m = _m("^print\\((.*)\\)$", s)
	if m:
		return "Shows [code]%s[/code] in the Output panel (commas glue the pieces together)." % _bb(m.get_string(1)) if "," in m.get_string(1) else "Shows [code]%s[/code] in the Output panel." % _bb(m.get_string(1))
	m = _m("^([\\w.\\[\\]\"]+)\\s*(\\+=|-=|\\*=|/=)\\s*(.+)$", s)
	if m:
		var how: String = {"+=": "Adds %s to %s.", "-=": "Takes %s away from %s.", "*=": "Multiplies %s into %s.", "/=": "Divides %s into %s."}[m.get_string(2)]
		return how % ["[code]%s[/code]" % _bb(m.get_string(3)), "[code]%s[/code]" % _bb(m.get_string(1))]
	m = _m("^([\\w.\\[\\]\"]+)\\s*=\\s*(.+)$", s)
	if m:
		return "Puts [code]%s[/code] into [code]%s[/code] (replacing what was there)." % [_bb(m.get_string(2)), _bb(m.get_string(1))]
	m = _m("^(\\w+)\\.connect\\((\\w+)\\)$", s)
	if m:
		return "When the [b]%s[/b] signal is shouted, call [code]%s()[/code]." % [m.get_string(1), m.get_string(2)]
	m = _m("^(\\w+)\\.emit\\(", s)
	if m:
		return "Shouts the [b]%s[/b] signal, so every connected function runs now." % m.get_string(1)
	m = _m("^(\\w+\\.)?(\\w+)\\((.*)\\)$", s)
	if m:
		var n := m.get_string(2)
		var what: String = BUILTIN_MEANING.get(n, "")
		var who := (" on [code]%s[/code]" % m.get_string(1).trim_suffix(".")) if m.get_string(1) != "" else ""
		if what != "":
			return "Runs [code]%s()[/code]%s: it %s." % [n, who, what]
		return "Calls the function [code]%s()[/code]%s (runs its steps now)." % [n, who]
	return ""


## Index of the line whose block line `i` belongs to: the closest line above with fewer Tabs that
## ends in a colon. -1 when it sits at the left edge (or nothing above owns it).
static func owner(lines: PackedStringArray, i: int) -> int:
	var tabs := _tabs(lines[i])
	if tabs == 0 or lines[i].strip_edges() == "":
		return -1
	for k in range(i - 1, -1, -1):
		var l := lines[k]
		if l.strip_edges() == "" or l.strip_edges().begins_with("#"):
			continue
		if _tabs(l) < tabs and l.strip_edges().ends_with(":"):
			return k
	return -1


## Splits a line into [piece, what it's for] pairs: every word, value and symbol explained.
static func parts(src: String) -> Array:
	var s := src.strip_edges()
	var out := []
	if s == "" or s.begins_with("#"):
		return out
	var re := RegEx.create_from_string("\"(?:[^\"\\\\]|\\\\.)*\"?|#.*$|-?\\d+(?:\\.\\d+)?|\\w+|:=|==|!=|<=|>=|\\+=|-=|\\*=|/=|->|\\S")
	var toks := re.search_all(s).map(func(x): return x.get_string())
	var opens: Array[String] = [] # names of the calls whose brackets are open
	for i in toks.size():
		var t: String = toks[i]
		var prev: String = toks[i - 1] if i > 0 else ""
		var next: String = toks[i + 1] if i + 1 < toks.size() else ""
		var meaning := ""
		if t.begins_with("#"):
			meaning = "comment: Godot ignores everything after #"
		elif t.begins_with("\""):
			meaning = "text (a string): quotes on [b]both[/b] ends" if t.length() > 1 and t.ends_with("\"") else "text that is missing its closing quote \"!"
		elif t.is_valid_float():
			meaning = "a number: no quotes"
		elif KEYWORD_MEANING.has(t):
			meaning = KEYWORD_MEANING[t]
		elif t.is_valid_identifier():
			if next == "(":
				meaning = BUILTIN_MEANING.get(t, "the name of a function to run")
				if prev == "func":
					meaning = "the new function's name"
			elif prev == "func":
				meaning = "the new function's name"
			elif prev in ["var", "const"]:
				meaning = "the box's name (you choose it)"
			elif prev == "signal":
				meaning = "the signal's name"
			elif prev == "extends" or t[0] == t[0].to_upper() and t[0] != "_":
				meaning = "a type of thing Godot knows (types start with a capital)"
			elif prev == ".":
				meaning = "something that belongs to what's before the dot"
			elif prev == "for":
				meaning = "the name for the current item each time round"
			else:
				meaning = "a name (a variable or setting)"
		else:
			match t:
				"(":
					if prev.is_valid_identifier() and not KEYWORD_MEANING.has(prev):
						opens.append(prev)
						meaning = "opens the inputs for [b]%s[/b]: values go between ( and )" % prev
					else:
						opens.append("")
						meaning = "groups this part so it's worked out first"
				")":
					var who: String = opens.pop_back() if not opens.is_empty() else ""
					meaning = "closes the brackets of [b]%s[/b]: every ( needs its )" % who if who != "" else "closes the brackets: every ( needs its )"
				",":
					meaning = "separates one value from the next"
				":":
					meaning = "starts a block: the next line gets one more Tab" if i == toks.size() - 1 else "a type comes next"
				":=":
					meaning = "puts the value in the new box and locks its type"
				"=":
					meaning = "puts the right side into the left side"
				"==":
					meaning = "asks \"are these equal?\" (two = signs to compare)"
				"!=":
					meaning = "asks \"are these different?\""
				"<", ">", "<=", ">=":
					meaning = "compares two values (smaller / bigger)"
				"+=":
					meaning = "adds the right side onto the left side"
				"-=":
					meaning = "takes the right side away from the left side"
				"*=", "/=":
					meaning = "multiplies / divides the left side by the right side"
				"+":
					meaning = "adds numbers (or joins text)"
				"-":
					meaning = "subtracts"
				"*":
					meaning = "times (×): multiplies"
				"/":
					meaning = "divided by (÷)"
				"%":
					meaning = "remainder: what's left after dividing (7 % 3 is 1)"
				"!":
					meaning = "not: flips true and false"
				".":
					meaning = "\"'s\": reaches inside the thing on its left (player.position = the player's position)"
				"[":
					meaning = "starts a list, or picks an item by its number" if prev == "" or not prev.is_valid_identifier() else "picks an item by its number (the first is 0)"
				"]":
					meaning = "closes the [ ]"
				"{":
					meaning = "starts a dictionary (name: value pairs)"
				"}":
					meaning = "closes the { }"
				"->":
					meaning = "says what type the function hands back"
				"$":
					meaning = "finds a child node by its name"
		out.append([t, meaning])
	return out


## Pops up a line-by-line explanation of `code`.
static func open(code: String, title := "What each line does") -> void:
	var v := AppMain.I.popup(840)
	var head := UI.hbox(12)
	head.add_child(Icon.make("bulb", 36))
	head.add_child(UI.label(title, 26, UI.TEXT, UI.black()))
	head.add_child(UI.spacer())
	var close := UI.button("Close", UI.ACCENT, 17)
	close.pressed.connect(func(): AppMain.I.close_popup(v))
	head.add_child(close)
	v.add_child(head)
	v.add_child(UI.rich("Tap a line to see what [b]every piece and symbol[/b] in it is for.", 16))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = clampf(AppMain.I.get_viewport_rect().size.y - 240.0, 240.0, 640.0)
	v.add_child(scroll)
	scroll.add_child(view(code))


## The explanation as a control: one tappable row per line.
static func view(code: String) -> VBoxContainer:
	var box := UI.vbox(8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lines := Checker.code_text(code).trim_suffix("\n").split("\n")
	var opened := false
	for i in lines.size():
		var l := lines[i]
		if l.strip_edges() == "":
			continue
		var row := _row(lines, i)
		box.add_child(row)
		if not opened and parts(l).size() > 2:
			opened = true
			row.get_meta("toggle").call()
	return box


static func _row(lines: PackedStringArray, i: int) -> PanelContainer:
	var l := lines[i]
	var p := UI.panel(UI.PANEL2, 12, 12)
	var v := UI.vbox(6)
	p.add_child(v)
	var code := UI.label("→ ".repeat(_tabs(l)) + l.strip_edges(), 17, UI.GOLD, UI.mono())
	code.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(code)
	var what := line(l)
	var own := owner(lines, i)
	if own >= 0:
		var more := _tabs(l) - _tabs(lines[own])
		what += ("  " if what != "" else "") + "[color=#8f98bf](inside [code]%s[/code] because it has %d → more)[/color]" % [_bb(lines[own].strip_edges()), more]
	elif _tabs(l) == 0 and not l.strip_edges().begins_with("#"):
		what += "  [color=#8f98bf](no →: at the left edge, not inside anything)[/color]"
	if what != "":
		var r := UI.rich(what, 16)
		r.mouse_filter = Control.MOUSE_FILTER_PASS
		v.add_child(r)
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 8)
	chips.add_theme_constant_override("v_separation", 8)
	chips.visible = false
	for pr in parts(l):
		if pr[1] == "":
			continue
		var c := UI.panel(Color("#151826"), 8, 8)
		var cv := UI.vbox(2)
		cv.add_child(UI.label(pr[0], 17, UI.TEXT, UI.mono()))
		var cap := UI.rich(pr[1], 13)
		cap.mouse_filter = Control.MOUSE_FILTER_PASS
		cap.custom_minimum_size.x = clampf(pr[1].length() * 4.0, 90.0, 220.0)
		cv.add_child(cap)
		c.add_child(cv)
		chips.add_child(c)
	v.add_child(chips)
	var toggle := func():
		chips.visible = not chips.visible
		p.add_theme_stylebox_override("panel", UI.box(UI.PANEL2.lightened(0.06) if chips.visible else UI.PANEL2, 12, 0, Color.TRANSPARENT, 12))
	p.set_meta("toggle", toggle)
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	p.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			toggle.call())
	return p


static func _m(pattern: String, s: String) -> RegExMatch:
	return RegEx.create_from_string(pattern).search(s)


static func _tabs(l: String) -> int:
	var n := 0
	while n < l.length() and l[n] == "\t":
		n += 1
	return n


static func _bb(s: String) -> String:
	return s.replace("[", "[lb]")
