class_name Help
extends RefCounted
## Help guide: how each step type works plus short explainers of the coding ideas the course uses.
## Help.open(step) pops it up with the topics that step touches listed first.

## id -> [title, detection regex (matched against the step's text and code), explanation, example code, what the example prints]
const TOPICS := {
	"symbols": ["Symbols: where ( ) \" , : go", "\\w\\(|\\t",
		"Code is mostly words plus a small set of symbols, and each symbol has one job. Learn the job and you'll know where it goes. Tap [b]Explain each line[/b] under any code to see every symbol labelled.",
		"", ""],
	"indent": ["Indentation (Tabs)", "\\t|indent",
		"Indentation is the empty space at the start of a line. You make it with the [b]Tab[/b] key (in the puzzles, every [b]→[/b] is one Tab).\n\nIt isn't decoration: it tells Godot [b]which lines belong to which[/b]. A line ending in a colon [b]:[/b] starts a [b]block[/b], and the lines under it pushed in by one more Tab [i]are[/i] that block:\n• under [code]func _ready():[/code] they run when [code]_ready[/code] runs\n• under [code]if ...:[/code] they only run when the check is true\n• under [code]for ...:[/code] they run again on every loop\nThe first line that goes back to fewer Tabs ends the block.\n\n[b]Rules of thumb[/b]\n1. A line ends with [b]:[/b]? The next line gets [b]one more[/b] Tab.\n2. Lines doing the same job sit at the [b]same[/b] number of Tabs.\n3. Finished with the block? Go back [b]one Tab less[/b].\n4. [code]extends[/code], [code]func[/code] lines and variables at the top of the script have [b]no[/b] Tab.\n\nIn the example, the first print has 2 Tabs so it belongs to the [code]for[/code] loop and runs 3 times. The last print has only 1 Tab, so it is back in [code]_ready[/code] and runs once, after the loop.",
		"func _ready():\n\tfor i in range(3):\n\t\tprint(\"inside the loop\")\n\tprint(\"after the loop\")",
		"inside the loop\ninside the loop\ninside the loop\nafter the loop"],
	"colon": ["Colons  :", ":[ \\t]*(\\n|$)|colon",
		"A colon [b]:[/b] at the end of a line means \"a block comes next\". Lines starting with [code]func[/code], [code]if[/code], [code]elif[/code], [code]else[/code], [code]for[/code], [code]while[/code] and [code]match[/code] always end with one.\n\nForget it and Godot gets confused about the [i]next[/i] line, so an error on the line below often means a missing colon on the line above.\n\nAfter a colon, the next line must be indented one more Tab.",
		"func _ready():\n\tif 2 > 1:\n\t\tprint(\"maths works\")",
		"maths works"],
	"extends": ["extends", "extends",
		"[code]extends[/code] is the first line of a script. It says what kind of node the script powers: [code]extends Node[/code], [code]extends Sprite2D[/code], [code]extends CharacterBody2D[/code]...\n\nThe script then gets all of that node's powers. It always sits at the left edge, with no Tab.",
		"", ""],
	"func": ["Functions  (func)", "func |_ready|_process|\\w+\\(\\)",
		"A [b]function[/b] is a named list of instructions. [code]func name():[/code] creates one; the indented lines under it are its instructions.\n\nGodot calls some functions for you:\n• [code]_ready()[/code] runs [b]once[/b], when the node appears\n• [code]_process(delta)[/code] runs [b]every frame[/b]\n\nYour own functions run when you [b]call[/b] them by writing their name with brackets: [code]cheer()[/code]. Values inside the brackets are passed in.",
		"func _ready():\n\tcheer(\"Bit\")\n\tcheer(\"you\")\n\nfunc cheer(who):\n\tprint(\"Go \", who, \"!\")",
		"Go Bit!\nGo you!"],
	"print": ["print()", "print\\(",
		"[code]print()[/code] writes text into the [b]Output[/b] panel. It's how your code talks to you.\n\nText goes in quotes. Separate several things with commas and they are glued together. Numbers and variables don't need quotes.",
		"func _ready():\n\tvar coins = 7\n\tprint(\"Coins: \", coins)",
		"Coins: 7"],
	"var": ["Variables  (var)", "var |:=|\\+=|-=|variable",
		"A [b]variable[/b] is a labelled box that holds a value. [code]var hp = 100[/code] makes a box called [code]hp[/code] holding 100. [code]:=[/code] does the same and also locks the type.\n\nChange it later with [code]=[/code] (replace) or [code]+=[/code] / [code]-=[/code] (add or take away).\n\nA variable made at the top of the script (no Tab) is kept for the whole script. One made inside a function only lives inside that function.",
		"var hp = 40\n\nfunc _ready():\n\thp += 25\n\tprint(hp)",
		"65"],
	"string": ["Strings (text)", "\"[^\"\\n]*\"|string",
		"Text in quotes is a [b]string[/b]: [code]\"Hello\"[/code]. Everything inside the quotes is kept exactly, even if it looks like a number: [code]\"5\"[/code] is text, [code]5[/code] is a number.\n\n[code]str()[/code] turns a number into text so you can join them with [code]+[/code].",
		"func _ready():\n\tprint(\"Level \" + str(3))",
		"Level 3"],
	"comment": ["Comments  #", "#|comment",
		"Everything after a [code]#[/code] is a [b]comment[/b]: a note for humans. Godot skips it completely. Programmers also use [code]#[/code] to switch a line off without deleting it.",
		"func _ready():\n\t# print(\"you won't see me\")\n\tprint(\"hi\")  # notes can go here too",
		"hi"],
	"if": ["if / elif / else", "\\bif\\b|\\belif\\b|\\belse\\b|true|false",
		"[code]if[/code] checks something. When it's [b]true[/b], the indented lines under it run; when it's false, they're skipped.\n\n[code]elif[/code] tries another check, [code]else[/code] catches everything left. Compare with [code]==[/code] (equal), [code]!=[/code], [code]<[/code], [code]>[/code], [code]<=[/code], [code]>=[/code].",
		"func _ready():\n\tvar hp = 0\n\tif hp <= 0:\n\t\tprint(\"Game over\")\n\telse:\n\t\tprint(\"Keep going\")",
		"Game over"],
	"loop": ["Loops: for / while", "\\bfor\\b|\\bwhile\\b|range\\(|loop",
		"A [b]loop[/b] repeats its indented lines. [code]for i in range(3):[/code] runs 3 times and [code]i[/code] counts 0, 1, 2. [code]for thing in bag:[/code] runs once for every item in [code]bag[/code].\n\n[code]while check:[/code] keeps repeating as long as the check is true, so make sure it becomes false at some point.\n\nOnly the lines indented under the loop repeat. Put a line one Tab less to run it once, after the loop.",
		"func _ready():\n\tfor i in range(3):\n\t\tprint(i)\n\tprint(\"done\")",
		"0\n1\n2\ndone"],
	"array": ["Arrays  [ ]", "\\[[^\\]]*,|\\[\\]|array|append|pop_back",
		"An [b]array[/b] is a list: [code][\"rope\", \"map\"][/code]. Items are numbered from [b]0[/b]: [code]bag[0][/code] is the first one.\n\n[code]append(x)[/code] adds to the end, [code]pop_back()[/code] takes the last one off, [code]size()[/code] counts the items.",
		"func _ready():\n\tvar bag = [\"rope\", \"map\"]\n\tbag.append(\"torch\")\n\tprint(bag[0], \" + \", bag.size() - 1, \" more\")",
		"rope + 2 more"],
	"match": ["match", "\\bmatch\\b",
		"[code]match value:[/code] compares one value against a list of options. Each option sits one Tab deeper and ends with a colon; the lines under the option that fits run. [code]_:[/code] means \"anything else\".",
		"func _ready():\n\tvar enemy = \"slime\"\n\tmatch enemy:\n\t\t\"slime\":\n\t\t\tprint(\"Boing!\")\n\t\t_:\n\t\t\tprint(\"Who's that?\")",
		"Boing!"],
	"signal": ["Signals", "signal|emit|connect",
		"A [b]signal[/b] is a message a node shouts out, like \"I was pressed!\" or \"I got hit!\". [code]signal name[/code] declares one, [code]name.connect(func_name)[/code] says which function should answer, and [code]name.emit()[/code] shouts it.",
		"signal boss_spawned\n\nfunc _ready():\n\tboss_spawned.connect(_alarm)\n\tboss_spawned.emit()\n\nfunc _alarm():\n\tprint(\"WARNING: BOSS!\")",
		"WARNING: BOSS!"],
	"nodes": ["Nodes & the Scene tree", "scene|child|\\(root\\)|\\(\\w+(2D|3D)\\)|inspector",
		"A [b]node[/b] is one building block with one job ([code]Sprite2D[/code] shows a picture, [code]Label[/code] shows text). Nodes hang in a [b]tree[/b]: the [b]root[/b] at the top, its [b]children[/b] below and pushed in, their children pushed in further.\n\nIn the puzzles, each [b]→[/b] in front of a node means \"one step deeper\": a child of the closest node above it with one less →.",
		"", ""],
	"errors": ["Reading error messages", "error|bug|fix",
		"Errors are clues, not failures. They tell you the [b]line number[/b] where Godot got confused. Look at that line [i]and the one above it[/i]: a missing [b]:[/b] or [b])[/b] often shows up one line later.\n\nCommon ones:\n• [i]Expected indented block[/i]: a line ending in [b]:[/b] has nothing indented under it.\n• [i]Unexpected Indent[/i]: a line has a Tab too many.\n• [i]not declared[/i]: a name is misspelled (capitals matter) or was never made with [code]var[/code].",
		"", ""],
}

## id -> [memory trick, fill-in pattern to write it yourself (CAPITALS = your own words)]
const MEMORY := {
	"symbols": ["Things that open must close: ( ) [ ] { } \" \". A colon opens a block, a Tab steps inside it.", ""],
	"indent": ["Colon opens the box, Tab puts lines in the box, one Tab less closes the box.", "LINE THAT ENDS WITH A COLON:\n\tline inside (1 Tab)\n\tanother line inside\nback outside (no Tab)"],
	"colon": ["A colon means \"here comes a block\". It always sits at the very end of the line.", "func NAME():\nif QUESTION:\nelse:\nfor ITEM in LIST:\nwhile QUESTION:"],
	"extends": ["\"extends\" = \"this script IS a ...\". First line, no Tab, a type with a capital letter.", "extends Node2D"],
	"func": ["func NAME(): makes it. NAME() does it. Brackets on both, colon only when making it.", "func NAME():\n\tSTEP\n\tSTEP\n\n# and to run it:\nNAME()"],
	"print": ["print + ( + what to show + ). Text gets \"quotes\", numbers and variables don't. Commas between pieces.", "print(\"TEXT\")\nprint(\"TEXT \", VARIABLE)"],
	"var": ["var NAME = VALUE: the box, its name, an =, what goes in. Afterwards just NAME, no more var.", "var NAME = VALUE\nNAME = NEW_VALUE\nNAME += AMOUNT"],
	"string": ["Quotes = \"take this text exactly\". No quotes = \"Godot, look this name up\".", "\"TEXT\"\n\"TEXT \" + str(NUMBER)"],
	"comment": ["# = \"Godot, ignore the rest of this line\".", "# A NOTE FOR HUMANS"],
	"if": ["if QUESTION: then the yes-lines one Tab in. else: lines up with its if.", "if QUESTION:\n\tDO THIS\nelif OTHER_QUESTION:\n\tDO THAT\nelse:\n\tDO SOMETHING ELSE"],
	"loop": ["for ITEM in LIST: \"for each ITEM in the LIST, do the lines under me\".", "for i in range(TIMES):\n\tREPEAT THIS\nfor ITEM in LIST:\n\tUSE ITEM"],
	"array": ["Square brackets hold a list, commas between items, counting starts at 0.", "var LIST = [ITEM, ITEM, ITEM]\nLIST[0]\nLIST.append(ITEM)"],
	"match": ["match VALUE: then each option one Tab in with a colon, and its lines one Tab deeper.", "match VALUE:\n\tOPTION:\n\t\tDO THIS\n\t_:\n\t\tANYTHING ELSE"],
	"signal": ["Declare it, connect it, emit it: signal → .connect(func_name) → .emit().", "signal NAME\nNAME.connect(FUNCTION_NAME)\nNAME.emit()"],
	"nodes": ["One parent, many children. Deeper → means child of the node above.", ""],
	"errors": ["Read the line number, then look at that line AND the one above it.", ""],
}

## [symbol, name, what it's for, example, memory trick, how to type it (US-style keyboard)]
const SYMBOLS := [
	["( )", "round brackets", "Wrap the values you give a function. Every function call has them, even when empty.", "print(\"hi\")   jump()", "A function's hands: they hold what you give it.", "Shift + 9 and Shift + 0"],
	["\" \"", "quotes", "Wrap text (a string). Open and close with the same mark.", "\"Hello\"", "Quotes are a sandwich: bread on both sides.", "Shift + the ' key (left of Enter)"],
	[",", "comma", "Separates values: inside ( ) and inside [ ].", "print(\"HP: \", hp)", "A comma is a pause between two things.", "the , key (right of M)"],
	[":", "colon", "End of a line that starts a block (func, if, else, for, while, match). Also before a type.", "func _ready():", "Colon = \"here comes a block\".", "Shift + the ; key (right of L)"],
	["Tab", "indent", "Puts a line inside the block above it.", "\tprint(\"inside\")", "Tab steps into the box.", "the Tab key (left of Q). Shift + Tab takes one away"],
	["_", "underscore", "Joins words in a name, because names can't have spaces.", "move_and_slide()   _ready", "A low line holding words together.", "Shift + the - key (right of 0)"],
	["=", "equals", "Puts a value into a variable.", "hp = 10", "One = gives.", "the = key (left of Backspace)"],
	["==", "double equals", "Asks if two things are the same (inside if).", "if hp == 0:", "Two = asks.", "press = twice"],
	["!=", "not equal", "Asks if two things are different.", "if name != \"Bit\":", "! means not.", "Shift + 1, then ="],
	[":=", "colon equals", "Makes a variable and locks its type.", "var speed := 200", "Make and lock.", "Shift + ; then ="],
	["+", "plus", "Adds numbers. Between two pieces of text, it glues them together.", "hp + 5   \"Hi \" + name", "Same as in maths.", "Shift + the = key"],
	["-", "minus", "Takes one number away from another. In front of a number it makes it negative.", "hp - 5   -200", "Same as in maths.", "the - key (right of 0)"],
	["*", "star (times)", "Multiplies. Code uses * instead of ×.", "speed * 2", "The star is a tipped-over ×.", "Shift + 8"],
	["/", "slash (divided by)", "Divides. Code uses / instead of ÷. Careful: 7 / 2 is 3 with whole numbers; write 7.0 / 2 to get 3.5.", "score / 2", "A fraction line: top divided by bottom.", "the / key (left of right Shift)"],
	["%", "percent (remainder)", "What's left over after dividing. 7 % 3 is 1, because 3 fits twice into 7 with 1 left. Not percent!", "if n % 2 == 0:   # n is even", "Leftovers.", "Shift + 5"],
	["+= -= *=", "change by", "Changes what's already in a variable: add to it, take away, multiply.", "coins += 1   hp -= 10", "Plus-equals = \"plus this much more\".", "the maths sign, then ="],
	[".", "dot", "Reaches inside something: its settings or its functions.", "player.position   bag.append(\"map\")", "Dot = 's (the player's position).", "the . key (right of ,)"],
	["[ ]", "square brackets", "Make a list, or pick an item by its number (starting at 0).", "[\"rope\", \"map\"]   bag[0]", "Square brackets = a box of items.", "the [ and ] keys (right of P)"],
	["{ }", "curly brackets", "Make a dictionary: name: value pairs.", "{\"hp\": 10, \"name\": \"Bit\"}", "Curly = labels on things.", "Shift + [ and Shift + ]"],
	["#", "hash", "Starts a comment. Godot ignores the rest of the line.", "# TODO: add jumping", "Hash = hush.", "Shift + 3 (Mac with a UK keyboard: Option + 3)"],
	["< > <= >=", "compare", "Smaller than, bigger than, smaller-or-equal, bigger-or-equal.", "if hp <= 0:", "The open mouth eats the bigger number.", "Shift + , for <  and  Shift + . for >, then = if needed"],
	["->", "arrow", "After a function's ( ), says what type it hands back.", "func double(n) -> int:", "Points at what comes out.", "- then Shift + ."],
	["$", "dollar", "Finds a child node by its name.", "$Sprite2D.visible = false", "$ = fetch that node.", "Shift + 4"],
]

const STEP_GUIDES := {
	"read": "Read what Bit says. If there's code, press [b]Run it[/b] to see what it really does, then press [b]Got it![/b]",
	"quiz": "Pick the answer you think is right. A wrong pick just costs a little: Bit tells you why, and you can try again.",
	"predict": "Read the code [b]top to bottom[/b], the way Godot does, and work out what it prints. Remember: indented lines only run when the block they belong to runs, and a loop runs its block again and again.",
	"order": "Tap the pieces in the order they should go, top to bottom. The [b]→[/b] arrows (the indentation) are already on each piece, so you only choose the order. A piece with → goes under a line that ends in a colon [b]:[/b]. Some puzzles hide [b]decoy[/b] pieces that don't belong. Tap a placed line to send it back. Stuck? Press [b]Hint[/b].",
	"code": "Type your code in the editor and press [b]Run[/b] (Ctrl/⌘ + Enter). The Output shows what it printed, and Bit tells you what's still missing. [b]Explain my code[/b] reads your code back to you line by line, symbol by symbol. [b]Hint[/b] gives clues one at a time; after 3 tries [b]Show answer[/b] appears.",
	"fix": "This code has a bug. Press [b]Run[/b] first and read the error or the output: it points at the problem line. Fix it and run again. [b]Hint[/b] gives clues one at a time.",
	"stage": "Write a script for Bit and press [b]Run[/b]: Bit acts it out in the little game on the right. The checks tell you what Bit still has to do. [b]Hint[/b] gives clues one at a time.",
	"editor": "This is a mini Godot editor. Do the goals on the left one by one; each ticks off by itself when it's done. [b]Hint[/b] gives clues, and [b]Show me[/b] does it for you.",
}

const ORDER := ["symbols", "indent", "colon", "extends", "func", "print", "var", "string", "comment", "if", "loop", "array", "match", "signal", "nodes", "errors"]


## All the words of a step (task, text, code, pieces...) in one string, for topic detection.
static func step_text(step: Dictionary) -> String:
	var parts: Array[String] = []
	for k in ["task", "text", "q", "code", "example", "starter", "solution", "why"]:
		if step.get(k) is String:
			parts.append(step[k])
	for k in ["lines", "distractors", "choices", "hints"]:
		for x in step.get(k, []):
			parts.append(str(x))
	return "\n".join(parts)


## Topic ids the step touches, in course order.
static func relevant(step: Dictionary) -> Array[String]:
	var text := step_text(step)
	var out: Array[String] = []
	if text == "":
		return out
	for id in ORDER:
		var re := RegEx.create_from_string("(?i)" + TOPICS[id][1])
		if re.search(text) or (id == "errors" and step.get("type", "") == "fix"):
			out.append(id)
	return out


## Opens the help popup. `focus` picks the topic shown first (default: the step's first topic).
static func open(step: Dictionary = {}, focus := "", title := "Help", close_text := "Back to the lesson") -> void:
	var v := AppMain.I.popup(780)
	var head := UI.hbox(12)
	head.add_child(Icon.make("bulb", 40))
	head.add_child(UI.label(title, 30, UI.TEXT, UI.black()))
	head.add_child(UI.spacer())
	var close := UI.button(close_text, UI.ACCENT, 17)
	close.pressed.connect(func(): AppMain.I.close_popup(v))
	head.add_child(close)
	v.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = clampf(AppMain.I.get_viewport_rect().size.y - 200.0, 260.0, 660.0)
	v.add_child(scroll)
	var body := UI.vbox(14)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	var guide: String = STEP_GUIDES.get(step.get("type", ""), "")
	if guide != "":
		var gp := UI.panel(Color("#3d3520"), 14, 14)
		var gv := UI.vbox(6)
		gv.add_child(UI.label("HOW THIS STEP WORKS", 13, UI.GOLD, UI.black()))
		gv.add_child(UI.rich(guide, 17))
		gp.add_child(gv)
		body.add_child(gp)
	var rel := relevant(step)
	body.add_child(UI.label("IDEAS IN THIS STEP  (gold)  ·  TAP ANY TOPIC" if not rel.is_empty() else "TAP ANY TOPIC", 13, UI.MUTED, UI.black()))
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 8)
	chips.add_theme_constant_override("v_separation", 8)
	body.add_child(chips)
	var content := UI.vbox(12)
	body.add_child(content)
	var buttons := {}
	var ids: Array[String] = rel.duplicate()
	for id in ORDER:
		if id not in ids:
			ids.append(id)
	for id in ids:
		var b := UI.button(TOPICS[id][0], Color("#6b5520") if id in rel else UI.PANEL2, 15)
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		chips.add_child(b)
		buttons[id] = b
		b.pressed.connect(func():
			_show_topic(content, id)
			for k in buttons:
				buttons[k].set_pressed_no_signal(k == id))
	if focus == "" or not TOPICS.has(focus):
		# "symbols" matches nearly any code, so lead with the step's own idea when there is one.
		var own := rel.filter(func(x): return x != "symbols")
		focus = own[0] if not own.is_empty() else (rel[0] if not rel.is_empty() else "symbols")
	buttons[focus].set_pressed_no_signal(true)
	_show_topic(content, focus)


static func _show_topic(content: VBoxContainer, id: String) -> void:
	for c in content.get_children():
		c.queue_free()
	var t: Array = TOPICS[id]
	var p := UI.panel(UI.PANEL2, 14, 16)
	var v := UI.vbox(12)
	p.add_child(v)
	v.add_child(UI.label(t[0], 22, UI.TEXT, UI.black()))
	v.add_child(UI.rich(t[2], 17))
	var mem: Array = MEMORY.get(id, ["", ""])
	if mem[0] != "":
		var rp := UI.panel(Color("#3d3520"), 12, 12)
		var rh := UI.hbox(10)
		rh.add_child(Icon.make("bulb", 26))
		var rv := UI.vbox(2)
		rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rv.add_child(UI.label("REMEMBER IT", 12, UI.GOLD, UI.black()))
		var rt := UI.rich(mem[0].replace("[", "[lb]"), 17)
		rv.add_child(rt)
		rh.add_child(rv)
		rp.add_child(rh)
		v.add_child(rp)
	if id == "symbols":
		v.add_child(UI.rich("[color=#4ecdc4]Typing symbols:[/color] most live on the number row or next to Enter. Hold [b]Shift[/b] to get the top symbol printed on a key. Keyboards differ by country, so if a key gives something else, look for the symbol printed on your keys. On a phone, use the symbol bar above the keyboard.", 15))
		v.add_child(_symbol_table())
	if mem[1] != "":
		v.add_child(UI.label("PATTERN TO WRITE IT YOURSELF  (CAPITALS = your own words)", 12, UI.MUTED, UI.black()))
		var pat := StepBase.code_view(mem[1])
		pat.draw_tabs = true
		v.add_child(pat)
	if t[3] != "":
		v.add_child(UI.label("EXAMPLE", 12, UI.MUTED, UI.black()))
		var ex := StepBase.code_view(t[3])
		ex.draw_tabs = true
		v.add_child(ex)
		if t[4] != "":
			v.add_child(UI.label("PRINTS", 12, UI.MUTED, UI.black()))
			var out := UI.panel(Color("#0d0f18"), 10, 12)
			out.add_child(UI.rich("[code]%s[/code]" % t[4].replace("[", "[lb]"), 16))
			v.add_child(out)
		var row := UI.hbox(10)
		var explain := UI.button("Explain each line", UI.PANEL, 15)
		explain.pressed.connect(func(): Explain.open(t[3]))
		row.add_child(explain)
		if t[4] != "":
			var test := UI.button("Test yourself: write it from memory", UI.GOOD.darkened(0.35), 15)
			test.pressed.connect(func(): _self_test(content, id))
			row.add_child(test)
		v.add_child(row)
	content.add_child(p)
	UI.pop_in(p, 0.0, 0.95)


static func _symbol_table() -> Control:
	var box := UI.vbox(8)
	for s in SYMBOLS:
		var p := UI.panel(Color("#151826"), 10, 10)
		var h := UI.row(14)
		var sym := UI.label(s[0], 24, UI.GOLD, UI.mono())
		sym.custom_minimum_size.x = 120
		h.add_child(sym)
		var r := UI.rich("[b]%s[/b]: %s\n[code]%s[/code]\n[color=#ffd166]Remember:[/color] %s\n[color=#4ecdc4]Type it:[/color] %s" % [s[1], s[2], s[3].replace("[", "[lb]"), s[4], s[5]], 15)
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(r)
		Mobile.adapt(h, func(narrow: bool): h.vertical = narrow)
		p.add_child(h)
		box.add_child(p)
	return box


## Recall practice: the topic's example is hidden; the learner writes code that prints the same thing.
static func _self_test(content: VBoxContainer, id: String) -> void:
	for c in content.get_children():
		c.queue_free()
	var t: Array = TOPICS[id]
	var p := UI.panel(UI.PANEL2, 14, 16)
	var v := UI.vbox(10)
	p.add_child(v)
	v.add_child(UI.label("Test yourself: " + t[0], 22, UI.TEXT, UI.black()))
	v.add_child(UI.rich("Without looking, write code that prints exactly this. Start with [code]func _ready():[/code] and indent the lines inside it. Getting stuck is fine: that's how memory grows. Peek, then try again.", 16))
	var want := UI.panel(Color("#0d0f18"), 10, 12)
	want.add_child(UI.rich("[code]%s[/code]" % t[4].replace("[", "[lb]"), 16))
	v.add_child(want)
	var ed := UI.code_edit(true)
	ed.custom_minimum_size.y = 200
	ed.text = "func _ready():\n\t"
	v.add_child(ed)
	var result := UI.rich("", 16)
	var row := UI.hbox(10)
	var run := UI.button("Check  ▶", UI.GOOD, 16)
	var peek := UI.button("Peek at the example", UI.PANEL, 15)
	var back := UI.button("Back to the topic", UI.PANEL, 15)
	row.add_child(run)
	row.add_child(peek)
	row.add_child(back)
	v.add_child(row)
	v.add_child(result)
	run.pressed.connect(func():
		var r := await Checker.run("extends Node\n\n" + ed.text, [{"output": Array(t[4].split("\n"))}], p)
		if r.pass:
			result.text = UI.style_bb("[color=#4ade80][b]✓ You wrote it from memory![/b][/color] That's exactly how it sticks. Try another topic!")
			Sfx.play("correct")
		else:
			result.text = UI.style_bb("[color=#ffd166][b]Not yet:[/b][/color] " + r.message)
			Sfx.play("fail_soft"))
	peek.pressed.connect(func():
		peek.disabled = true
		var ex := StepBase.code_view(t[3])
		ex.draw_tabs = true
		v.add_child(ex)
		v.move_child(ex, v.get_child_count() - 2))
	back.pressed.connect(func(): _show_topic(content, id))
	content.add_child(p)
	UI.pop_in(p, 0.0, 0.95)
