extends Node
## Visual check: opens screens and step types, saving PNG screenshots to /tmp/bga_shots/.
## Run windowed: godot --path . res://tools/shots.tscn -- [--only=map,code]

const OUT := "/tmp/bga_shots/"
var main: AppMain
var only: PackedStringArray = []


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	Game.save_path = "user://shots_save.json"
	Game.load_save()
	Game.data = Game.default_data()
	Game.data.sound = false
	Game.data.music = false
	Sfx.set_music(false)
	# pretend some progress so the map looks lived-in
	for i in mini(7, Game.lessons.size()):
		Game.data.done[Game.lessons[i].id] = [3, 2, 3, 1, 3, 2, 3][i]
	Game.data.xp = 420
	Game.data.coins = 135
	Game.data.streak = 3
	Game.data.last_day = Time.get_date_string_from_system()
	Game.data.stats.lessons = 7
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await _wait(1.2)
	await _shot("map")
	if _want("map_scroll"):
		var map := main.screen_holder.get_child(0)
		for c in map.find_children("*", "ScrollContainer", true, false):
			c.scroll_vertical = 2600
		await _wait(0.4)
		await _shot("map_scroll")
	for kind in ["read", "quiz", "predict", "order", "code", "fix", "stage", "editor"]:
		if not _want(kind):
			continue
		var found := _find_step(kind)
		if found.is_empty():
			print("no step of type ", kind)
			continue
		main.go("lesson", found)
		await _wait(1.2)
		if kind in ["code", "fix", "stage"]:
			var screen := main.screen_holder.get_child(main.screen_holder.get_child_count() - 1)
			var steps := screen.find_children("*", "StepBase", true, false)
			if not steps.is_empty():
				steps[0]._run()
				await _wait(2.5 if kind == "stage" else 1.0)
		await _shot(kind)
	for scr in ["shop", "trophies", "arcade", "sandbox"]:
		if not _want(scr):
			continue
		main.go(scr)
		await _wait(1.2)
		await _shot(scr)
	if _want("results"):
		var l: Dictionary = Game.lessons[0].duplicate()
		l.steps = [{"type": "read", "text": "x"}]
		main.go("lesson", l)
		await _wait(0.8)
		var screen: LessonScreen = main.screen_holder.get_child(main.screen_holder.get_child_count() - 1)
		screen._next()
		await _wait(3.5)
		await _shot("results")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--step="):
			# --step=w13_l2:3[:solve]  opens that step; with :solve runs the editor solution and presses Play
			var parts := a.trim_prefix("--step=").split(":")
			var l: Dictionary = Game.lesson_by_id[parts[0]].duplicate()
			l.steps = l.steps.slice(int(parts[1]))
			main.go("lesson", l)
			await _wait(1.5)
			var tag := parts[0] + "_" + parts[1]
			if parts.size() > 2:
				var screen := main.screen_holder.get_child(main.screen_holder.get_child_count() - 1)
				var st: Array = screen.find_children("*", "StepBase", true, false)
				if not st.is_empty() and st[0].has_method("_show_me"):
					st[0]._show_me()
					await _wait(0.6)
					await _shot(tag + "_solved")
					if st[0]._sim and not st[0]._sim.is_playing:
						st[0]._sim.play()
					await _wait(2.5)
				tag += "_play"
			await _shot(tag)
	get_tree().quit()


func _want(n: String) -> bool:
	return only.is_empty() or only.has(n)


func _find_step(kind: String) -> Dictionary:
	for l in Game.lessons:
		for i in l.steps.size():
			if l.steps[i].type == kind:
				var copy: Dictionary = l.duplicate()
				copy.steps = l.steps.slice(i)
				copy.id = "shot_" + l.id
				return copy
	return {}


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT + n + ".png")
	print("SHOT ", OUT + n + ".png")
