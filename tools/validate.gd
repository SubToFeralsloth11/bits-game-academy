extends Node
## Validates every lesson: solutions pass, starters fail, predictions match real output, examples run,
## editor solutions satisfy their goals. Run headless:
##   godot --headless --path . res://tools/validate.tscn -- [--world=w03] [--lesson=w03_l2]

var failures := 0
var warnings := 0
var checked := 0


func _ready() -> void:
	await get_tree().process_frame
	var only_world := ""
	var only_lesson := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--world="):
			only_world = a.trim_prefix("--world=")
		if a.begins_with("--lesson="):
			only_lesson = a.trim_prefix("--lesson=")
	var ids := {}
	print("Worlds loaded: %d, lessons: %d" % [Game.worlds.size(), Game.lessons.size()])
	for w in Game.worlds:
		if only_world != "" and w.id != only_world:
			continue
		if w.lessons.size() != 5:
			_warn(w.id, "has %d lessons (expected 5)" % w.lessons.size())
		if not w.lessons.is_empty() and not w.lessons[-1].get("boss", false):
			_warn(w.id, "last lesson is not flagged boss")
		for l in w.lessons:
			if only_lesson != "" and l.id != only_lesson:
				continue
			if ids.has(l.id):
				_fail(l.id, "duplicate lesson id")
			ids[l.id] = true
			if l.steps.is_empty():
				_fail(l.id, "no steps")
			for i in l.steps.size():
				await _check_step(l, i, l.steps[i])
	if only_world == "" and only_lesson == "":
		await _check_help()
	print("\n==== VALIDATION: %d steps checked, %d failures, %d warnings ====" % [checked, failures, warnings])
	print("RESULT: " + ("PASS" if failures == 0 else "FAIL"))
	get_tree().quit(1 if failures > 0 else 0)


## Every Help topic example must run and print exactly what the topic says it prints.
func _check_help() -> void:
	for id in Help.TOPICS:
		var t: Array = Help.TOPICS[id]
		if t[3] == "":
			continue
		checked += 1
		var r := await Checker.run("extends Node\n\n" + t[3], [], self)
		if not r.pass:
			_fail("help " + id, "example fails: " + _plain(r.message))
		elif "\n".join(r.output) != t[4]:
			_fail("help " + id, "example prints %s but the topic says %s" % [JSON.stringify("\n".join(r.output)), JSON.stringify(t[4])])


func _fail(where: String, msg: String) -> void:
	failures += 1
	print("FAIL  [%s] %s" % [where, msg])


func _warn(where: String, msg: String) -> void:
	warnings += 1
	print("warn  [%s] %s" % [where, msg])


func _check_step(l: Dictionary, i: int, s: Dictionary) -> void:
	checked += 1
	var where := "%s step %d (%s)" % [l.id, i + 1, s.get("type", "?")]
	match s.get("type", ""):
		"read":
			if not s.has("text"):
				_fail(where, "missing text")
			if s.has("example"):
				var r := await Checker.run(s.example, [], self, float(s.get("wait", 0.0)))
				if not r.pass:
					_fail(where, "example does not run: " + _plain(r.message))
		"quiz":
			_check_choices(where, s)
		"predict":
			if not _check_choices(where, s):
				return
			var r := await Checker.run(s.code, [], self, float(s.get("wait", 0.0)))
			if not r.pass:
				_fail(where, "predict code fails: " + _plain(r.message))
				return
			var got := "\n".join(r.output)
			var want: String = s.choices[int(s.answer)]
			if got != want:
				_fail(where, "predict output is %s but answer choice is %s" % [JSON.stringify(got), JSON.stringify(want)])
			for ci in s.choices.size():
				if ci != int(s.answer) and s.choices[ci] == got:
					_fail(where, "another choice equals the real output")
		"order":
			if s.get("lines", []).size() < 2:
				_fail(where, "order needs at least 2 lines")
			for d in s.get("distractors", []):
				if d in s.lines:
					_fail(where, "distractor %s is also a correct line" % JSON.stringify(d))
		"code", "fix":
			for k in ["task", "starter", "solution", "checks"]:
				if not s.has(k):
					_fail(where, "missing " + k)
					return
			if s.get("hints", []).is_empty():
				_warn(where, "no hints")
			var r := await Checker.run(s.solution, s.checks, self, float(s.get("wait", 0.0)))
			if not r.pass:
				_fail(where, "SOLUTION fails: %s | output=%s" % [_plain(r.message), JSON.stringify(r.output)])
			var r2 := await Checker.run(s.starter, s.checks, self, float(s.get("wait", 0.0)))
			if r2.pass:
				_fail(where, "starter already passes all checks")
		"stage":
			var ok := await _run_stage(s, s.solution)
			if ok != "":
				_fail(where, "SOLUTION fails on stage: " + _plain(ok))
			var bad := await _run_stage(s, s.starter)
			if bad == "":
				_fail(where, "stage starter already passes")
		"editor":
			await _check_editor(where, s)
		_:
			_fail(where, "unknown step type")


func _check_choices(where: String, s: Dictionary) -> bool:
	var ch: Array = s.get("choices", [])
	if ch.size() < 2 or not s.has("answer") or int(s.answer) < 0 or int(s.answer) >= ch.size():
		_fail(where, "bad choices/answer")
		return false
	var seen := {}
	for c in ch:
		if seen.has(c):
			_fail(where, "duplicate choice " + str(c))
		seen[c] = true
	return true


func _run_stage(s: Dictionary, code: String) -> String:
	var stage := Stage.new()
	add_child(stage)
	stage.reset(s.get("setup", {}))
	var comp := CodeRunner.compile(code)
	if not comp.ok:
		stage.queue_free()
		return "compile error: " + comp.errors[0].msg
	var obj := CodeRunner.instantiate(comp.script)
	if not (obj is Node2D):
		stage.queue_free()
		return "not Node2D"
	CodeRunner.start()
	var ctx := {"output": [], "code": code, "node": obj, "stage": stage, "time": 0.0}
	stage.start(obj)
	var limit := float(s.get("seconds", 4.0))
	var msg := ""
	while true:
		await get_tree().process_frame
		var got := CodeRunner.drain()
		ctx.output.append_array(Checker.clean_lines(got.lines))
		ctx.time = stage.elapsed
		if not got.errors.is_empty():
			msg = "runtime error: " + got.errors[0].msg
			break
		msg = ""
		for chk in s.get("checks", []):
			msg = Checker.evaluate(chk, ctx)
			if msg != "":
				break
		if msg == "" or stage.elapsed > limit:
			break
	CodeRunner.stop()
	stage.queue_free()
	return msg


func _check_editor(where: String, s: Dictionary) -> void:
	for k in ["task", "goals", "solution"]:
		if not s.has(k):
			_fail(where, "missing " + k)
			return
	if not ResourceLoader.exists("res://editor_sim/editor_sim.gd"):
		_warn(where, "editor_sim missing, skipped")
		return
	var sim: Control = load("res://editor_sim/editor_sim.gd").new()
	sim.size = Vector2(1400, 800)
	add_child(sim)
	sim.load_project(s.get("project", {}).duplicate(true))
	await get_tree().process_frame
	var goals: Array = s.goals
	var all_true_before := true
	for g in goals:
		if g.get("manual", false):
			continue
		if not (g.check.call(sim) == true):
			all_true_before = false
	if all_true_before:
		_fail(where, "all goals already true before doing anything")
	var f: Callable = s.solution
	f.call(sim)
	await get_tree().process_frame
	var needs_play := goals.any(func(g): return g.get("play", false))
	if needs_play:
		sim.play()
		var t := 0.0
		while t < 2.5:
			await get_tree().process_frame
			t += get_process_delta_time()
			if _goals_ok(sim, goals) == "":
				break
	var bad := _goals_ok(sim, goals)
	if bad != "":
		_fail(where, "SOLUTION leaves goal unmet: " + bad)
	if sim.get("is_playing"):
		sim.stop()
	sim.queue_free()
	await get_tree().process_frame


func _goals_ok(sim: Control, goals: Array) -> String:
	for g in goals:
		if g.get("manual", false):
			continue
		if not (g.check.call(sim) == true):
			return g.text
	return ""


func _plain(bb: String) -> String:
	return RegEx.create_from_string("\\[/?[a-z_]+(=[^\\]]*)?\\]").sub(bb, "", true)
