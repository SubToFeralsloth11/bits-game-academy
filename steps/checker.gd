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
		res.message = _error_message(e)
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
		_fail_runtime(res, got.errors[0])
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
				_fail_runtime(res, after.errors[0])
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


static func _error_message(e: Dictionary) -> String:
	var tip := CodeRunner.friendly(e.msg)
	var where := "Line %d: " % e.line if e.line > 0 else ""
	if tip == "":
		return "%s[color=#ff8fa0]%s[/color]" % [where, e.msg]
	return "%s%s" % [where, tip]


static func _fail_runtime(res: Dictionary, e: Dictionary) -> void:
	res.pass = false
	res.stage = "runtime"
	res.error_line = e.line
	res.message = "Your code crashed! " + _error_message(e)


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
			return "I couldn't find a function called [code]%s()[/code]. Did you write [code]func %s(...):[/code]?" % [fname, fname]
		var args: Array = chk.get("args", [])
		var before := CodeRunner.drain()
		ctx.output.append_array(clean_lines(before.lines))
		var got: Variant = obj.callv(fname, args)
		var errs := CodeRunner.drain()
		ctx.output.append_array(clean_lines(errs.lines))
		if not errs.errors.is_empty():
			var e: Dictionary = errs.errors[0]
			return "Calling [code]%s(%s)[/code] crashed. %s" % [fname, _args_text(args), _error_message(e)]
		if chk.has("expect") and not deep_equal(got, chk.expect):
			if chk.has("msg"):
				return "%s (got %s)" % [chk.msg, show(got)]
			return "[code]%s(%s)[/code] returned [code]%s[/code], but it should return [code]%s[/code]." % [fname, _args_text(args), show(got), show(chk.expect)]
		return ""
	if chk.has("var"):
		var obj: Object = ctx.node
		var vname: String = chk.var
		if obj == null or not (vname in obj):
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


static func _args_text(args: Array) -> String:
	var parts := PackedStringArray()
	for a in args:
		parts.append(show(a))
	return ", ".join(parts)


## Runs a full script and returns its output joined by "\n" (for predict steps / examples).
static func run_output(code: String, host: Node, wait := 0.0) -> Dictionary:
	var r := await run(code, [], host, wait)
	return {"ok": r.pass, "text": "\n".join(r.output), "result": r}
