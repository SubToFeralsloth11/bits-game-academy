class_name Checker
extends RefCounted
## Runs learner code for code/fix/predict/read steps and evaluates checks.


static func clean_lines(lines: Array) -> Array[String]:
	var out: Array[String] = []
	for l in lines:
		out.append(str(l).rstrip(" \t"))
	while not out.is_empty() and out[-1] == "":
		out.pop_back()
	return out


static func code_text(s: String) -> String:
	return s.strip_edges(true, true).replace("\r", "") + "\n"


static func deep_equal(a: Variant, b: Variant) -> bool:
	var num := [TYPE_INT, TYPE_FLOAT]
	if typeof(a) in num and typeof(b) in num:
		return is_equal_approx(float(a), float(b))
	if a is Array and b is Array:
		if a.size() != b.size():
			return false
		for i in a.size():
			if not deep_equal(a[i], b[i]):
				return false
		return true
	if a is Dictionary and b is Dictionary:
		if a.size() != b.size():
			return false
		for k in a:
			if not b.has(k) or not deep_equal(a[k], b[k]):
				return false
		return true
	if (a is Vector2 and b is Vector2) or (a is Vector3 and b is Vector3) or (a is Color and b is Color):
		return a.is_equal_approx(b)
	if typeof(a) != typeof(b):
		if (a is String or a is StringName) and (b is String or b is StringName):
			return str(a) == str(b)
		return false
	return a == b


static func show(v: Variant) -> String:
	if v is String:
		return "\"%s\"" % v
	return str(v)


## Runs `code` and evaluates `checks`. Returns:
## {pass, stage ("compile"|"runtime"|"check"|"ok"), message (BBCode), output: Array[String], errors: Array, error_line}
static func run(code: String, checks: Array, host: Node, wait := 0.0) -> Dictionary:
	var res := {"pass": false, "stage": "compile", "message": "", "output": [], "errors": [], "error_line": -1}
	var comp := CodeRunner.compile(code)
	if not comp.ok:
		res.errors = comp.errors
		var e: Dictionary = comp.errors[0]
		res.error_line = e.line
		res.message = _error_message(e, code)
		return res
	CodeRunner.start()
	var obj := CodeRunner.instantiate(comp.script)
	if obj == null:
		CodeRunner.stop()
		res.stage = "runtime"
		res.message = "Godot couldn't create your script. Make sure the first line is [code]extends Node[/code]."
		return res
	if obj is Node:
		host.add_child(obj)
	if wait > 0.0:
		await host.get_tree().create_timer(wait).timeout
	var got := CodeRunner.drain()
	res.output = clean_lines(got.lines)
	res.errors = got.errors
	var ctx := {"output": res.output, "code": code, "node": obj, "stage": null, "time": wait}
	if not got.errors.is_empty():
		res.stage = "runtime"
		_fail_runtime(res, got.errors[0], code)
		_cleanup(obj)
		CodeRunner.stop()
		return res
	res.stage = "check"
	for chk in checks:
		var msg := await evaluate(chk, ctx)
		if msg != "":
			res.message = msg
			var after := CodeRunner.drain()
			res.output.append_array(clean_lines(after.lines))
			if not after.errors.is_empty():
				res.errors = after.errors
				_fail_runtime(res, after.errors[0], code)
			_cleanup(obj)
			CodeRunner.stop()
			return res
	var tail := CodeRunner.stop()
	res.output.append_array(clean_lines(tail.lines))
	_cleanup(obj)
	res.pass = true
	res.stage = "ok"
	return res


static func _cleanup(obj: Object) -> void:
	if obj is Node and is_instance_valid(obj):
		var n := obj as Node
		if n.get_parent():
			n.get_parent().remove_child(n)
		n.free()


## Turns an error into advice. With the learner's `code`, an unknown name that is one letter off a
## known one gets a "Close! Typo?" suggestion instead.
static func _error_message(e: Dictionary, code := "") -> String:
	var tip := _name_typo(e.msg, code)
	if tip == "":
		tip = CodeRunner.friendly(e.msg)
	var where := "Line %d: " % e.line if e.line > 0 else ""
	if tip == "":
		return "%s[color=#ff8fa0]%s[/color]" % [where, e.msg]
	return "%s%s" % [where, tip]


static func _fail_runtime(res: Dictionary, e: Dictionary, code := "") -> void:
	res.pass = false
	res.stage = "runtime"
	res.error_line = e.line
	res.message = "Your code crashed! " + _error_message(e, code)


# ---------------------------------------------------------------- typos

## Godot names learners type often, on top of the editor's keyword/built-in/type lists.
const COMMON_NAMES := ["velocity", "position", "global_position", "rotation", "scale", "texture", "visible", "text",
	"modulate", "delta", "_ready", "_process", "_physics_process", "_input", "is_action_pressed",
	"is_action_just_pressed", "get_axis", "get_vector", "pop_back", "push_back", "pop_front", "get_child_count",
	"get_children", "body_entered", "timeout", "start", "Vector3", "Node3D", "CharacterBody3D", "MeshInstance3D",
	"CollisionShape3D", "Area3D", "Camera3D", "StaticBody3D", "is_empty", "to_upper", "to_lower", "length"]

const _NAME_ERRORS := "(?:Identifier|Function) \"(\\w+)(?:\\(\\))?\"|Nonexistent function '(\\w+)'|(?:member|property|function) \"(\\w+)\"|property or key '(\\w+)'"


## True when `got` looks like a slip of the keyboard for `want`: one letter added, missing, changed
## or two swapped, or only the capitals differ. Never for numbers or very short words.
static func is_typo(got: String, want: String) -> bool:
	if got == want or maxi(got.length(), want.length()) < 3:
		return false
	var digits := RegEx.create_from_string("\\d")
	if digits.search(got) or digits.search(want):
		return false
	return edit_distance(got.to_lower(), want.to_lower()) <= 1


## Letters to add, remove, change or swap (neighbours) to turn `a` into `b`.
static func edit_distance(a: String, b: String) -> int:
	var prev2 := PackedInt32Array()
	var prev := PackedInt32Array(range(b.length() + 1))
	for i in range(1, a.length() + 1):
		var cur := PackedInt32Array([i])
		cur.resize(b.length() + 1)
		for j in range(1, b.length() + 1):
			var cost := 0 if a[i - 1] == b[j - 1] else 1
			cur[j] = mini(mini(prev[j] + 1, cur[j - 1] + 1), prev[j - 1] + cost)
			if i > 1 and j > 1 and a[i - 1] == b[j - 2] and a[i - 2] == b[j - 1]:
				cur[j] = mini(cur[j], prev2[j - 2] + 1)
		prev2 = prev
		prev = cur
	return prev[b.length()]


## [wrong, right] when `got` is `want` with exactly one misspelled word, else [].
static func typo_in(got: String, want: String) -> Array:
	var re := RegEx.create_from_string("\\w+|[^\\w\\s]")
	var gw := re.search_all(got).map(func(m): return m.get_string())
	var ww := re.search_all(want).map(func(m): return m.get_string())
	if gw.size() != ww.size():
		return []
	var diff := []
	for i in gw.size():
		if gw[i] != ww[i]:
			if not diff.is_empty():
				return []
			diff = [gw[i], ww[i]]
	if diff.is_empty() or not is_typo(diff[0], diff[1]):
		return []
	return diff


## The known name closest to `word` (one slip away), or "".
static func closest_name(word: String, extra: Array = []) -> String:
	var best := ""
	var best_d := 99
	for n in extra + UI.KEYWORDS + UI.LITERALS + UI.BUILTINS + UI.TYPES + COMMON_NAMES:
		if is_typo(word, n):
			var d := edit_distance(word, n)
			if d < best_d:
				best = n
				best_d = d
	return best


## "Close! Typo?" advice when an error names something unknown that is one slip from a real name.
static func _name_typo(msg: String, code: String) -> String:
	var m := RegEx.create_from_string(_NAME_ERRORS).search(msg)
	if m == null:
		return ""
	var word := ""
	for g in range(1, m.get_group_count() + 1):
		if m.get_string(g) != "":
			word = m.get_string(g)
	var names := {}
	for n in RegEx.create_from_string("[A-Za-z_]\\w*").search_all(CodeRunner.code_only(code)):
		names[n.get_string()] = true
	names.erase(word)
	var fix := closest_name(word, names.keys())
	if fix == "":
		return ""
	return "Close! Typo? Godot doesn't know [b]%s[/b]. Did you mean [code]%s[/code]? (Spelling and capitals matter.)" % [word, fix]


## Evaluates a single check. Returns "" on success or a BBCode failure message.
static func evaluate(chk: Dictionary, ctx: Dictionary) -> String:
	var out: Array = ctx.output
	if chk.has("output"):
		var want := clean_lines(chk.output)
		if out == want:
			return ""
		if out.is_empty():
			return "Nothing was printed. Use [code]print()[/code] to show text in the Output."
		for i in maxi(want.size(), out.size()):
			var w: String = want[i] if i < want.size() else ""
			var g: String = out[i] if i < out.size() else ""
			if w != g:
				if i >= want.size():
					return "Close! But you printed an extra line: [code]%s[/code]" % g
				if i >= out.size():
					return "Almost! Line %d of the output should be [code]%s[/code], but nothing was printed there." % [i + 1, w]
				if w.to_lower() == g.to_lower():
					return "So close! Capital letters matter. Line %d should be [code]%s[/code], not [code]%s[/code]." % [i + 1, w, g]
				if w.strip_edges() == g.strip_edges() or w.replace(" ", "") == g.replace(" ", ""):
					return "So close! Check the spaces. Line %d should be [code]%s[/code], not [code]%s[/code]." % [i + 1, w, g]
				var typo := typo_in(g, w)
				if not typo.is_empty():
					return "Close! Typo? Line %d should be [code]%s[/code], not [code]%s[/code]. Check the spelling of [b]%s[/b]." % [i + 1, w, g, typo[0]]
				return "Line %d of the output should be [code]%s[/code], but you printed [code]%s[/code]." % [i + 1, w, g]
		return ""
	if chk.has("output_has"):
		var want: String = chk.output_has
		for l in out:
			if want in l:
				return ""
		return chk.get("msg", "The output should contain [code]%s[/code]." % want)
	if chk.has("code_has"):
		var re := RegEx.create_from_string(chk.code_has)
		if re.search(CodeRunner.code_only(ctx.code)) == null:
			return chk.get("msg", "Your code is missing something important.")
		return ""
	if chk.has("code_lacks"):
		var re := RegEx.create_from_string(chk.code_lacks)
		if re.search(CodeRunner.code_only(ctx.code)) != null:
			return chk.get("msg", "Your code uses something it shouldn't here.")
		return ""
	if chk.has("call"):
		var obj: Object = ctx.node
		var fname: String = chk.call
		if obj == null or not obj.has_method(fname):
			var near := _near_member(obj, fname, true)
			if near != "":
				return "Close! Typo? I couldn't find [code]%s()[/code], but you wrote [code]%s()[/code]. Spelling and capitals matter." % [fname, near]
			return "I couldn't find a function called [code]%s()[/code]. Did you write [code]func %s(...):[/code]?" % [fname, fname]
		var args: Array = chk.get("args", [])
		var before := CodeRunner.drain()
		ctx.output.append_array(clean_lines(before.lines))
		var got: Variant = obj.callv(fname, args)
		var errs := CodeRunner.drain()
		ctx.output.append_array(clean_lines(errs.lines))
		if not errs.errors.is_empty():
			var e: Dictionary = errs.errors[0]
			return "Calling [code]%s(%s)[/code] crashed. %s" % [fname, _args_text(args), _error_message(e, ctx.code)]
		if chk.has("expect") and not deep_equal(got, chk.expect):
			if chk.has("msg"):
				return "%s (got %s)" % [chk.msg, show(got)]
			return "[code]%s(%s)[/code] returned [code]%s[/code], but it should return [code]%s[/code]." % [fname, _args_text(args), show(got), show(chk.expect)]
		return ""
	if chk.has("var"):
		var obj: Object = ctx.node
		var vname: String = chk.var
		if obj == null or not (vname in obj):
			var near := _near_member(obj, vname, false)
			if near != "":
				return "Close! Typo? I couldn't find [code]%s[/code], but you made [code]%s[/code]. Spelling and capitals matter." % [vname, near]
			return "I couldn't find a variable called [code]%s[/code]. Create it with [code]var %s[/code]." % [vname, vname]
		var got: Variant = obj.get(vname)
		if chk.has("expect") and not deep_equal(got, chk.expect):
			return chk.get("msg", "[code]%s[/code] is [code]%s[/code], but it should be [code]%s[/code]." % [vname, show(got), show(chk.expect)])
		return ""
	if chk.has("custom"):
		var f: Callable = chk.custom
		var r: Variant = f.call(ctx)
		if r is String:
			return r
		if r == false:
			return chk.get("msg", "Not quite yet!")
		return ""
	if chk.has("reach_goal"):
		var st: Node = ctx.stage
		if st == null or not st.goal_hit:
			return chk.get("msg", "Bit hasn't reached the flag yet.")
		return ""
	if chk.has("all_coins"):
		var st: Node = ctx.stage
		if st == null or st.coins_left > 0:
			return chk.get("msg", "There are still coins left to collect.")
		return ""
	return ""


## A function (or variable) the learner's script declared whose name is one slip from `want`.
static func _near_member(obj: Object, want: String, method: bool) -> String:
	if obj == null or obj.get_script() == null:
		return ""
	var s: Script = obj.get_script()
	var list := s.get_script_method_list() if method else s.get_script_property_list()
	for d in list:
		if is_typo(str(d.name), want):
			return d.name
	return ""


static func _args_text(args: Array) -> String:
	var parts := PackedStringArray()
	for a in args:
		parts.append(show(a))
	return ", ".join(parts)


## Runs a full script and returns its output joined by "\n" (for predict steps / examples).
static func run_output(code: String, host: Node, wait := 0.0) -> Dictionary:
	var r := await run(code, [], host, wait)
	return {"ok": r.pass, "text": "\n".join(r.output), "result": r}
