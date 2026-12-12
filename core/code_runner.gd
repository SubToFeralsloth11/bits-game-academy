class_name CodeRunner
extends RefCounted
## Compiles and runs learner GDScript for real, capturing print() output and errors.

## Logger that records output/errors only while a capture is active.
class Capture extends Logger:
	var active := false
	var lines: Array[String] = []
	var errors: Array[Dictionary] = []
	var _mutex := Mutex.new()

	func _log_message(message: String, _error: bool) -> void:
		if not active:
			return
		_mutex.lock()
		var text := message
		if text.ends_with("\n"):
			text = text.left(-1)
		for l in text.split("\n"):
			lines.append(l)
		_mutex.unlock()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		if not active or error_type == ERROR_TYPE_WARNING:
			return
		var msg := rationale if rationale != "" else code
		msg = msg.trim_prefix("Parse Error: ")
		var ln := -1
		if file.begins_with("gdscript://"):
			ln = line
		else:
			for bt in script_backtraces:
				for i in bt.get_frame_count():
					if bt.get_frame_file(i).begins_with("gdscript://"):
						ln = bt.get_frame_line(i)
						break
				if ln != -1:
					break
		_mutex.lock()
		errors.append({"line": ln, "msg": msg, "parse": code.begins_with("Parse Error")})
		_mutex.unlock()

	func take() -> Dictionary:
		_mutex.lock()
		var out := {"lines": lines.duplicate(), "errors": errors.duplicate(true)}
		lines.clear()
		errors.clear()
		_mutex.unlock()
		return out

static var capture: Capture


static func install() -> void:
	if capture == null:
		capture = Capture.new()
		OS.add_logger(capture)


## Start recording output. Clears anything recorded before.
static func start() -> void:
	install()
	capture.take()
	Sandbox.reset_ticks()
	capture.active = true


## Returns {"lines": Array[String], "errors": Array[{line,msg,parse}]} recorded since the last start/drain.
static func drain() -> Dictionary:
	install()
	return capture.take()


static func stop() -> Dictionary:
	install()
	capture.active = false
	return capture.take()


## Rewrites learner source so it is safe to run inside the app.
## Line numbers are preserved (every rewrite stays on its own line).
static func prepare(src: String) -> String:
	var out := PackedStringArray()
	var re_while := RegEx.create_from_string("^(\\s*)while\\s+(.*):(\\s*(#.*)?)$")
	var re_load := RegEx.create_from_string("\\b(?:pre)?load\\(\\s*\"res://([^\"]*)\"\\s*\\)")
	var re_const := RegEx.create_from_string("^(\\s*)const\\s+(\\w+)(\\s*(?::\\s*\\w+)?\\s*:?=\\s*)Sandbox\\.res\\(")
	var re_tree_call := RegEx.create_from_string("\\bget_tree\\(\\)\\s*\\.\\s*(reload_current_scene|change_scene_to_file|change_scene_to_packed|quit)\\s*\\(")
	var re_tree_prop := RegEx.create_from_string("\\bget_tree\\(\\)\\s*\\.\\s*(current_scene|paused)\\b")
	for line in src.split("\n"):
		var l: String = line
		var m := re_while.search(l)
		if m:
			l = "%swhile Sandbox.tick() and (%s):%s" % [m.get_string(1), m.get_string(2), m.get_string(3)]
		if l.contains("res://"):
			l = re_load.sub(l, "Sandbox.res(\"$1\")", true)
			l = re_const.sub(l, "$1var $2$3Sandbox.res(")
		if l.contains("get_tree()"):
			# Scene-tree calls must only affect the game window, never the app itself.
			l = re_tree_call.sub(l, "Sandbox.$1(", true)
			l = re_tree_prop.sub(l, "Sandbox.$1", true)
		out.append(l)
	return "\n".join(out)


## Compiles source. Returns {"ok": bool, "script": GDScript, "errors": Array}.
static func compile(src: String) -> Dictionary:
	var script := GDScript.new()
	script.source_code = prepare(src)
	var was_active := capture != null and capture.active
	var keep := {}
	if was_active:
		keep = drain()
	start()
	var err := script.reload()
	var got := drain()
	if was_active:
		capture.lines = keep.lines
		capture.errors = keep.errors
	else:
		capture.active = false
	var errors: Array = got.errors
	if err != OK and errors.is_empty():
		errors.append({"line": -1, "msg": "Your code has an error Godot couldn't explain.", "parse": true})
	if err != OK:
		_point_at_missing_colon(src, errors)
	return {"ok": err == OK, "script": script if err == OK else null, "errors": errors}


## A block line without its colon (`func _ready()`) makes Godot complain about the NEXT line's indent,
## which sends beginners to the wrong line. Report the header line and the fix instead.
static func _point_at_missing_colon(src: String, errors: Array) -> void:
	var first: Dictionary = errors[0]
	var upto: int = first.line if first.line > 0 else 1 << 30
	var lines := code_only(src).split("\n")
	var header := RegEx.create_from_string("^\\s*(func\\s+\\w+\\s*\\([^)]*\\)(\\s*->\\s*\\w+)?|(if|elif|while|for|match)\\b[^:]*|else|class\\s+\\w+(\\s+extends\\s+\\w+)?)\\s*$")
	for i in mini(lines.size(), upto):
		var l := lines[i].strip_edges(false, true)
		if header.search(l):
			errors[0] = {"line": i + 1, "msg": "Expected \":\" at the end of \"%s\"." % l.strip_edges(), "parse": true}
			return


## Creates an object of the script's native base type with the script attached.
static func instantiate(script: GDScript) -> Object:
	var base := script.get_instance_base_type()
	if not ClassDB.can_instantiate(base):
		return null
	var obj: Object = ClassDB.instantiate(base)
	obj.set_script(script)
	return obj


## Strips comments (keeps strings) for "does the code use X" checks.
static func code_only(src: String) -> String:
	var out := PackedStringArray()
	for line in src.split("\n"):
		var s := ""
		var in_str := ""
		var i := 0
		while i < line.length():
			var c := line[i]
			if in_str != "":
				s += c
				if c == "\\" and i + 1 < line.length():
					s += line[i + 1]
					i += 2
					continue
				if c == in_str:
					in_str = ""
			elif c == "\"" or c == "'":
				in_str = c
				s += c
			elif c == "#":
				break
			else:
				s += c
			i += 1
		out.append(s)
	return "\n".join(out)


const _FRIENDLY := [
	["Expected closing \"\\)\"", "You opened a [b]([/b] but never closed it. Every [b]([/b] needs a matching [b])[/b]."],
	["Expected closing \"\\]\"", "A [b][[/b] is missing its closing [b]][/b]."],
	["Expected closing \"}\"", "A [b]{[/b] is missing its closing [b]}[/b]."],
	["Unterminated string", "A piece of text is missing its closing quote [b]\"[/b]."],
	["Identifier \"(\\w+)\" not declared", "Godot doesn't know what [b]$1[/b] is. Check the spelling (capitals matter!) or create it first with [b]var[/b]."],
	["Function \"(\\w+)\\(\\)\" not found", "There's no function called [b]$1()[/b]. Check the spelling, or define it with [b]func $1():[/b]."],
	["Expected indented block", "A line ending in [b]:[/b] must be followed by at least one line indented one more Tab (press Tab at its start). Those indented lines are what belongs to it."],
	["Unexpected \"Indent\"", "This line has a Tab too many. Indentation only goes one Tab deeper, right after a line ending in [b]:[/b]. Remove a Tab."],
	["Unindent doesn't match", "The Tabs here don't line up. Lines in the same block need the [b]same[/b] number of Tabs as each other."],
	["in class body", "This line is outside every function, so Godot never runs it. Code that [i]does[/i] something must be indented with Tab under a line like [code]func _ready():[/code]."],
	["[Mm]ixed use of tabs and spaces", "You mixed Tabs and spaces for indentation. Use Tab only."],
	["Expected \":\" at the end of \"(.*)\"\\.$", "[code]$1[/code] needs a colon [b]:[/b] at the end. Write [code]$1:[/code]"],
	["Expected \":\"", "Lines that start with [b]if[/b], [b]for[/b], [b]while[/b], [b]func[/b]... must end with a colon [b]:[/b]."],
	["Expected end of statement", "Something extra is stuck at the end of this line. Is a symbol missing or misplaced?"],
	["Expected statement", "This line doesn't make sense to Godot. Is something missing at the start?"],
	["Invalid operands '(\\w+)' and '(\\w+)'", "You can't combine a [b]$1[/b] and a [b]$2[/b] like that. Tip: turn numbers into text with [b]str()[/b]."],
	["Invalid operands \"(\\w+)\" and \"(\\w+)\"", "You can't combine a [b]$1[/b] and a [b]$2[/b] like that. Tip: turn numbers into text with [b]str()[/b]."],
	["Nonexistent function '(\\w+)' in base 'Nil'", "You called [b]$1()[/b] on something that is [b]null[/b] (nothing). Does the node or variable really exist?"],
	["Nonexistent function '(\\w+)'", "That object has no function called [b]$1()[/b]."],
	["Cannot assign a value of type \"(\\w+)\".* type \"(\\w+)\"", "Type mismatch: you're putting a [b]$1[/b] into something that must hold a [b]$2[/b]."],
	["Division by zero", "You divided by zero. Even computers can't do that!"],
	["Out of bounds get index '(-?\\d+)'", "Index [b]$1[/b] doesn't exist in that array. Remember: the first item is index 0."],
	["Invalid access to property or key '(\\w+)'", "Nothing called [b]$1[/b] exists on that value."],
	["INFINITE_LOOP", "Your loop never stops! Make sure the [b]while[/b] condition eventually becomes false."],
	["Stack overflow", "A function keeps calling itself forever. Add a stopping case!"],
	["Too many arguments", "You passed too many values into that function."],
	["Too few arguments", "That function needs more values inside its ( )."],
	["has no member|not found in base", "That property or function doesn't exist. Check the spelling."],
	["already been declared|already declared", "That name is already used. Pick a different name, or drop the extra [b]var[/b]."],
	["Node not found", "No node exists at that path. Check the name in the Scene tree (it's case sensitive)."],
]


## Turns a raw Godot error message into beginner-friendly BBCode advice.
static func friendly(msg: String) -> String:
	for pair in _FRIENDLY:
		var re := RegEx.create_from_string(pair[0])
		var m := re.search(msg)
		if m:
			var tip: String = pair[1]
			for g in range(1, m.get_group_count() + 1):
				tip = tip.replace("$%d" % g, m.get_string(g))
			return tip
	return ""
