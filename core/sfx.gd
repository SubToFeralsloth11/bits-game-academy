extends Node
## Procedural chiptune sound effects + a gentle background music loop. No audio files needed.

const RATE := 22050

var _sounds: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0

var _music: AudioStreamPlayer
var _music_on := true
var _music_task := -1

# Music: a looping 4-chord progression with arpeggio + bass. Notes are semitone offsets from A3.
const _CHORDS := [[0, 4, 7, 12], [-3, 0, 4, 9], [-7, -3, 0, 5], [-5, -1, 2, 7]]
const _MELODY := [12, -1, 16, 14, 12, -1, 11, 12, 9, -1, 12, 16, 14, -1, 12, 11,
	7, -1, 12, 11, 9, -1, 7, 5, 7, -1, 11, 14, 12, -1, -1, -1]
const _STEP := 0.2 # seconds per 16th-ish step


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	_sounds = {
		"click": _tone([[880, 0.03]], "sq", 0.18),
		"hover": _tone([[1320, 0.015]], "sin", 0.08),
		"correct": _tone([[784, 0.07], [988, 0.07], [1319, 0.16]], "sq", 0.22),
		"wrong": _sweep(260, 120, 0.25, "sq", 0.25),
		"run": _sweep(500, 1000, 0.09, "sq", 0.16),
		"star": _tone([[1047, 0.06], [1568, 0.14]], "sin", 0.35),
		"coin": _tone([[988, 0.06], [1319, 0.18]], "sq", 0.2),
		"levelup": _tone([[523, 0.1], [659, 0.1], [784, 0.1], [1047, 0.1], [784, 0.08], [1047, 0.3]], "sq", 0.22),
		"whoosh": _noise(0.18, 0.12),
		"pop": _sweep(900, 300, 0.07, "sin", 0.4),
		"type": _noise(0.012, 0.05),
		"unlock": _tone([[659, 0.08], [880, 0.08], [1175, 0.25]], "tri", 0.3),
		"fail_soft": _tone([[392, 0.09], [330, 0.16]], "tri", 0.3),
	}
	_music = AudioStreamPlayer.new()
	_music.volume_db = -17.0
	add_child(_music)
	set_music(Game.data.get("music", true))


func play(name: String, pitch_jitter := 0.0) -> void:
	if not Game.data.get("sound", true):
		return
	var s: AudioStreamWAV = _sounds.get(name)
	if s == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = s
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()


func set_music(on: bool) -> void:
	_music_on = on
	if not on:
		_music.stop()
	elif _music.stream and not _music.playing:
		_music.play()
	elif _music.stream == null and _music_task == -1:
		# The loop is rendered once, off the main thread where possible, then played as a looping sample.
		if OS.has_feature("threads"):
			_music_task = WorkerThreadPool.add_task(_render_music)
		else:
			_music_task = -2
			_render_music()


## Renders one full loop of the music (4 chords x 16 steps; the melody repeats every 64 steps).
func _render_music() -> void:
	var step_len := int(_STEP * RATE)
	var total := step_len * 64
	var out := PackedFloat32Array()
	out.resize(total)
	for t in total:
		var step := t / step_len
		var in_step := float(t % step_len) / step_len
		var bar := (step / 16) % 4
		var chord: Array = _CHORDS[bar]
		# arpeggio
		var arp_note: int = chord[step % 4] + 12
		var f_arp := 220.0 * pow(2.0, arp_note / 12.0)
		var env_arp := pow(1.0 - in_step, 3.0)
		var s := _wave("tri", t * f_arp / RATE) * env_arp * 0.18
		# bass on every 4th step
		var bstep := step % 4
		var bass_pos := (float(bstep) + in_step) / 4.0
		var f_bass := 110.0 * pow(2.0, chord[0] / 12.0) / 2.0
		s += _wave("sq", t * f_bass / RATE) * pow(1.0 - bass_pos, 2.0) * 0.07
		# melody (every other bar pair)
		var mel: int = _MELODY[step % 32]
		if mel >= 0 and (step / 32) % 2 == 1:
			var f_mel := 220.0 * pow(2.0, mel / 12.0) * 2.0
			s += _wave("sq", t * f_mel / RATE) * pow(1.0 - in_step, 1.5) * 0.06
		out[t] = s
	var w := _make(out)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = total
	_music_ready.call_deferred(w)


func _music_ready(w: AudioStreamWAV) -> void:
	_join_music_task()
	_music.stream = w
	if _music_on:
		_music.play()


func _exit_tree() -> void:
	_join_music_task() # quitting while the loop renders must not free this node under the worker


func _join_music_task() -> void:
	if _music_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_music_task)
		_music_task = -2


static func _wave(kind: String, phase: float) -> float:
	var p := fmod(phase, 1.0)
	match kind:
		"sq":
			return 1.0 if p < 0.5 else -1.0
		"tri":
			return 4.0 * absf(p - 0.5) - 1.0
		_:
			return sin(TAU * p)


func _make(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = bytes
	return w


func _tone(notes: Array, kind: String, vol: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	for n in notes:
		var count := int(RATE * n[1])
		for i in count:
			var env := pow(1.0 - float(i) / count, 1.4) * minf(1.0, i / 60.0)
			out.append(_wave(kind, i * float(n[0]) / RATE) * env * vol)
	return _make(out)


func _sweep(f0: float, f1: float, dur: float, kind: String, vol: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var count := int(RATE * dur)
	var ph := 0.0
	for i in count:
		var t := float(i) / count
		ph += lerpf(f0, f1, t) / RATE
		out.append(_wave(kind, ph) * pow(1.0 - t, 1.5) * minf(1.0, i / 60.0) * vol)
	return _make(out)


func _noise(dur: float, vol: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var count := int(RATE * dur)
	for i in count:
		var t := float(i) / count
		out.append(randf_range(-1, 1) * sin(PI * t) * vol)
	return _make(out)
