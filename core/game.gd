extends Node
## Progress, XP/levels, coins, streaks, achievements, save file, and lesson catalogue.

signal xp_changed
signal coins_changed
signal achievement_unlocked(def: Dictionary)

var save_path := "user://save.json"
const WORLD_COUNT := 16

const LEVEL_TITLES := ["Curious Newbie", "Node Novice", "Script Kiddo", "Variable Wrangler", "Loop Looper",
	"Function Fan", "Signal Sorcerer", "Scene Builder", "Physics Wizard", "Game Maker", "Indie Legend", "Godot Grandmaster"]

const ACHIEVEMENTS := [
	{"id": "first_run", "title": "Hello, Computer!", "desc": "Run your very first piece of code."},
	{"id": "first_lesson", "title": "Day One", "desc": "Finish your first lesson."},
	{"id": "perfect", "title": "Flawless", "desc": "Get 3 stars on a lesson."},
	{"id": "boss", "title": "Boss Slayer", "desc": "Beat your first boss lesson."},
	{"id": "boss_perfect", "title": "Untouchable", "desc": "3 stars on a boss lesson."},
	{"id": "bug5", "title": "Bug Squasher", "desc": "Fix 5 bugs."},
	{"id": "errors10", "title": "Errors Are Teachers", "desc": "Meet 10 different kinds of error."},
	{"id": "combo5", "title": "On Fire", "desc": "Pass 5 coding tasks in a row on the first try."},
	{"id": "lessons10", "title": "Committed", "desc": "Finish 10 lessons."},
	{"id": "lessons30", "title": "Halfway Hero", "desc": "Finish 30 lessons."},
	{"id": "streak3", "title": "Warming Up", "desc": "Learn 3 days in a row."},
	{"id": "streak7", "title": "Unstoppable", "desc": "Learn 7 days in a row."},
	{"id": "arcade1000", "title": "Arcade Ace", "desc": "Score 1000 in Code Rush."},
	{"id": "sandbox", "title": "Free Spirit", "desc": "Press Play in the Sandbox."},
	{"id": "shopper", "title": "Fashion Bot", "desc": "Buy something for Bit."},
	{"id": "night_owl", "title": "Night Owl", "desc": "Finish a lesson after 10 PM."},
	{"id": "w04", "title": "Decision Maker", "desc": "Complete World 4."},
	{"id": "w08", "title": "On the Move", "desc": "Complete World 8."},
	{"id": "w12", "title": "2D Game Dev", "desc": "Finish your 2D platformer (World 12)."},
	{"id": "w16", "title": "Puzzle Architect", "desc": "Finish your 3D puzzle game (World 16)."},
	{"id": "graduate", "title": "Game Dev Graduate", "desc": "Complete all 16 worlds!"},
]

const SHOP := [
	{"id": "teal", "kind": "skin", "name": "Classic Teal", "price": 0, "color": "#4ecdc4"},
	{"id": "sunny", "kind": "skin", "name": "Sunny", "price": 60, "color": "#ffd166"},
	{"id": "berry", "kind": "skin", "name": "Berry", "price": 60, "color": "#ef476f"},
	{"id": "grape", "kind": "skin", "name": "Grape", "price": 90, "color": "#9b5de5"},
	{"id": "mint", "kind": "skin", "name": "Mint", "price": 90, "color": "#80ed99"},
	{"id": "godot", "kind": "skin", "name": "Godot Blue", "price": 150, "color": "#478cbf"},
	{"id": "gold", "kind": "skin", "name": "Solid Gold", "price": 600, "color": "#f4b400"},
	{"id": "none", "kind": "hat", "name": "No Hat", "price": 0},
	{"id": "cap", "kind": "hat", "name": "Coder Cap", "price": 50},
	{"id": "party", "kind": "hat", "name": "Party Hat", "price": 80},
	{"id": "crown", "kind": "hat", "name": "Crown", "price": 300},
	{"id": "wizard", "kind": "hat", "name": "Wizard Hat", "price": 200},
	{"id": "headphones", "kind": "hat", "name": "Headphones", "price": 120},
	{"id": "propeller", "kind": "hat", "name": "Propeller Beanie", "price": 160},
]

var data: Dictionary = {}
var worlds: Array = [] # world dicts from lessons/wNN.gd
var lessons: Array = [] # flat ordered list of lessons (each has "world" index added)
var lesson_by_id: Dictionary = {}
var session_combo := 0 # first-try code passes in a row


func _init() -> void:
	CodeRunner.install()


func _ready() -> void:
	load_save()
	load_lessons()


func default_data() -> Dictionary:
	return {
		"xp": 0, "coins": 0, "done": {}, "streak": 0, "last_day": "", "best_arcade": 0,
		"achievements": [], "code": {}, "skin": "teal", "hat": "none", "owned": ["teal", "none"],
		"stats": {"runs": 0, "fixes": 0, "errors_seen": [], "lessons": 0},
		"sound": true, "music": true, "sandbox_code": "",
	}


func load_save() -> void:
	data = default_data()
	if FileAccess.file_exists(save_path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(save_path))
		if parsed is Dictionary:
			for k in parsed:
				data[k] = parsed[k]
	# JSON numbers are floats; normalise the counters we compare as ints.
	for k in ["xp", "coins", "streak", "best_arcade"]:
		data[k] = int(data[k])


func save() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


func reset_progress() -> void:
	var keep_sound: bool = data.sound
	var keep_music: bool = data.music
	data = default_data()
	data.sound = keep_sound
	data.music = keep_music
	save()
	xp_changed.emit()
	coins_changed.emit()


func load_lessons() -> void:
	worlds.clear()
	lessons.clear()
	lesson_by_id.clear()
	for i in range(1, WORLD_COUNT + 1):
		var path := "res://lessons/w%02d.gd" % i
		if not ResourceLoader.exists(path):
			continue
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			push_error("Lesson file failed to load: " + path)
			continue
		var w: Dictionary = script.world()
		w["index"] = worlds.size()
		worlds.append(w)
		for li in w.lessons.size():
			var l: Dictionary = w.lessons[li]
			l["world"] = w.index
			l["index_in_world"] = li
			l["order"] = lessons.size()
			lessons.append(l)
			lesson_by_id[l.id] = l


# ---------------------------------------------------------------- progression

func is_done(lesson_id: String) -> bool:
	return data.done.has(lesson_id)


func stars(lesson_id: String) -> int:
	return int(data.done.get(lesson_id, 0))


func is_unlocked(lesson: Dictionary) -> bool:
	var o: int = lesson.order
	return o == 0 or is_done(lessons[o - 1].id) or is_done(lesson.id)


func next_lesson() -> Dictionary:
	for l in lessons:
		if not is_done(l.id):
			return l
	return {}


func world_done(wi: int) -> bool:
	for l in worlds[wi].lessons:
		if not is_done(l.id):
			return false
	return true


func world_stars(wi: int) -> Vector2i:
	var got := 0
	for l in worlds[wi].lessons:
		got += stars(l.id)
	return Vector2i(got, worlds[wi].lessons.size() * 3)


static func xp_for_level(level: int) -> int:
	# Total XP needed to reach `level` (level 1 = 0 XP).
	return 50 * (level - 1) * level


func level() -> int:
	var l := 1
	while data.xp >= xp_for_level(l + 1):
		l += 1
	return l


func level_title(l := -1) -> String:
	if l < 0:
		l = level()
	return LEVEL_TITLES[mini(l - 1, LEVEL_TITLES.size() - 1)]


func level_progress() -> float:
	var l := level()
	var a := xp_for_level(l)
	var b := xp_for_level(l + 1)
	return float(data.xp - a) / float(b - a)


func add_xp(amount: int) -> bool:
	var before := level()
	data.xp += amount
	xp_changed.emit()
	return level() > before


func add_coins(amount: int) -> void:
	data.coins += amount
	coins_changed.emit()


func _today() -> String:
	return Time.get_date_string_from_system()


func _touch_streak() -> bool:
	var today := _today()
	if data.last_day == today:
		return false
	var yesterday := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	data.streak = data.streak + 1 if data.last_day == yesterday else 1
	data.last_day = today
	return true


## Streak to display (0 if it has lapsed).
func live_streak() -> int:
	var yesterday := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	return data.streak if data.last_day in [_today(), yesterday] else 0


## Records a finished lesson. Returns a reward summary for the results screen.
func complete_lesson(lesson: Dictionary, star_count: int) -> Dictionary:
	var first_time := not is_done(lesson.id)
	var prev := stars(lesson.id)
	var base: int = lesson.get("xp", 30)
	var xp := 0
	var coins := 0
	if first_time:
		xp = base + 10 * star_count
		coins = 5 + 5 * star_count + (20 if lesson.get("boss", false) else 0)
	else:
		xp = maxi(5, base / 4) + 10 * maxi(0, star_count - prev)
		coins = 2 + 5 * maxi(0, star_count - prev)
	data.done[lesson.id] = maxi(prev, star_count)
	var streak_up := _touch_streak()
	if streak_up and data.streak > 1:
		xp += 10
	var leveled := add_xp(xp)
	add_coins(coins)
	if first_time:
		data.stats.lessons = int(data.stats.lessons) + 1
	unlock("first_lesson")
	if star_count == 3:
		unlock("perfect")
	if lesson.get("boss", false):
		unlock("boss")
		if star_count == 3:
			unlock("boss_perfect")
	if data.stats.lessons >= 10:
		unlock("lessons10")
	if data.stats.lessons >= 30:
		unlock("lessons30")
	if data.streak >= 3:
		unlock("streak3")
	if data.streak >= 7:
		unlock("streak7")
	if Time.get_time_dict_from_system().hour >= 22:
		unlock("night_owl")
	var wi: int = lesson.world
	var world_complete := world_done(wi) and first_time
	if world_complete:
		if wi == 3:
			unlock("w04")
		if wi == 7:
			unlock("w08")
		if wi == 11:
			unlock("w12")
		if wi == 15:
			unlock("w16")
		if wi == worlds.size() - 1 and worlds.size() == WORLD_COUNT:
			unlock("graduate")
	save()
	return {"xp": xp, "coins": coins, "level_up": leveled, "streak_up": streak_up, "streak": data.streak,
		"first_time": first_time, "world_complete": world_complete}


func note_run() -> void:
	data.stats.runs = int(data.stats.runs) + 1
	unlock("first_run")


func note_error(msg: String) -> void:
	# Group errors by their wording without names/numbers so "kinds" are counted.
	var kind := RegEx.create_from_string("[\"'].*?[\"']|\\d+").sub(msg, "_", true).left(60)
	var seen: Array = data.stats.errors_seen
	if not seen.has(kind):
		seen.append(kind)
		if seen.size() >= 10:
			unlock("errors10")


func note_fix() -> void:
	data.stats.fixes = int(data.stats.fixes) + 1
	if data.stats.fixes >= 5:
		unlock("bug5")


func note_first_try(ok: bool) -> void:
	session_combo = session_combo + 1 if ok else 0
	if session_combo >= 5:
		unlock("combo5")


func unlock(id: String) -> void:
	if data.achievements.has(id):
		return
	data.achievements.append(id)
	save()
	for a in ACHIEVEMENTS:
		if a.id == id:
			achievement_unlocked.emit(a)


func skin_color() -> Color:
	for s in SHOP:
		if s.id == data.skin:
			return Color(s.color)
	return Color("#4ecdc4")


func saved_code(key: String, fallback: String) -> String:
	return data.code.get(key, fallback)


func store_code(key: String, code: String) -> void:
	data.code[key] = code
