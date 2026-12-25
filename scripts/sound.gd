extends Node
## One place for every sound. Callers name an event; files, loudness and spacing live here.
## Sources and licenses: credits/AUDIO_CREDITS.md

const ROOT := "res://assets/audio/"
const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const VOICES := 12
const FADE := 0.6
const SILENT_DB := -60.0

# files: picked at random. db: loudness trim. gap: minimum seconds between two plays,
# so a screen full of enemies does not stack one sound into noise. jitter: pitch spread.
const EFFECTS := {
	&"click": {"files": ["ui_click.ogg"], "db": -8.0},
	&"back": {"files": ["ui_back.ogg"], "db": -6.0},
	&"confirm": {"files": ["ui_confirm.ogg"], "db": -6.0},
	&"error": {"files": ["ui_error.ogg"], "db": -6.0},
	&"pause": {"files": ["ui_pause.ogg"], "db": -8.0},
	&"resume": {"files": ["ui_resume.ogg"], "db": -8.0},
	&"purchase": {"files": ["purchase.ogg"], "db": -4.0},
	&"card": {"files": ["card.ogg"], "db": -4.0},
	&"reroll": {"files": ["reroll.ogg"], "db": -5.0},
	&"level_up": {"files": ["level_up.ogg"], "db": -2.0},
	&"sword": {"files": ["swing_1.wav", "swing_2.wav", "swing_3.wav"], "db": -9.0, "gap": 0.10, "jitter": 0.08},
	&"magic": {"files": ["magic.ogg"], "db": -13.0, "gap": 0.10, "jitter": 0.12},
	&"disc": {"files": ["disc.ogg"], "db": -11.0, "gap": 0.12, "jitter": 0.06},
	&"hit": {"files": ["hit.ogg"], "db": -16.0, "gap": 0.07, "jitter": 0.15},
	&"kill": {"files": ["kill_1.wav", "kill_2.wav", "kill_3.wav"], "db": -13.0, "gap": 0.09, "jitter": 0.12},
	&"slay": {"files": ["slay.ogg"], "db": -4.0, "gap": 0.3},
	&"gem": {"files": ["gem.ogg"], "db": -14.0, "gap": 0.05},
	&"hurt": {"files": ["hurt.ogg"], "db": -3.0, "gap": 0.2, "jitter": 0.06},
	&"ward": {"files": ["ward.wav"], "db": -5.0},
	&"heal": {"files": ["heal.wav"], "db": -8.0},
	&"thorns": {"files": ["thorns.ogg"], "db": -8.0, "gap": 0.2},
	&"chain": {"files": ["chain.mp3"], "db": -12.0},
	&"frost": {"files": ["frost.ogg"], "db": -7.0},
	&"burst": {"files": ["burst.ogg"], "db": -8.0},
	&"bramble": {"files": ["thorns.ogg"], "db": -12.0, "gap": 0.3},
	&"meteor": {"files": ["burst.ogg"], "db": -5.0, "gap": 0.15},
	&"wisp": {"files": ["magic.ogg"], "db": -15.0, "gap": 0.2},
	&"lance": {"files": ["frost.ogg"], "db": -11.0, "gap": 0.2},
	&"magnet": {"files": ["level_up.ogg"], "db": -9.0},
	&"bomb": {"files": ["burst.ogg"], "db": -3.0},
	&"chest": {"files": ["purchase.ogg"], "db": -3.0},
	&"evolve": {"files": ["victory.wav"], "db": -3.0},
	&"boss": {"files": ["boss.ogg"], "db": -1.0},
	&"blood_moon": {"files": ["blood_moon.ogg"], "db": 0.0},
	&"coins": {"files": ["coins.ogg"], "db": -6.0},
	&"victory": {"files": ["victory.wav"], "db": -4.0},
	&"defeat": {"files": ["defeat.wav"], "db": -4.0},
}
const TRACKS := {
	&"lobby": {"file": "lobby.ogg", "db": -7.0, "loop": true},
	&"forest": {"file": "forest.ogg", "db": -11.0, "loop": true},
	&"chapel": {"file": "chapel.ogg", "db": -6.0, "loop": true},
	&"finale": {"file": "finale.wav", "db": -9.0, "loop": false},
}
# Gems picked up in quick succession climb in pitch, then settle back.
const GEM_STEPS := 12
const GEM_RESET := 0.6

var settings
var track: StringName = &""
var last_effect: StringName = &""
var played := {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _music: AudioStreamPlayer
var _fade: Tween
var _clock := 0.0
var _gem_step := 0
var _gem_time := -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in [MUSIC_BUS, SFX_BUS]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = SFX_BUS
		add_child(voice)
		_voices.append(voice)
	_music = AudioStreamPlayer.new()
	_music.bus = MUSIC_BUS
	add_child(_music)
	get_tree().node_added.connect(_on_node_added)


func _process(delta: float) -> void:
	_clock += delta


func attach(game_settings) -> void:
	settings = game_settings
	settings.changed.connect(apply)
	apply()


func apply() -> void:
	_set_level(MUSIC_BUS, settings.music)
	_set_level(SFX_BUS, settings.sfx)


func _set_level(bus: StringName, level: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, level <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(level, 0.001)))


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(_click):
		node.pressed.connect(_click)


func _click() -> void:
	play(&"click")


## Returns false when the event is unknown or was skipped to keep sounds apart.
func play(id: StringName, pitch := 1.0) -> bool:
	var effect: Dictionary = EFFECTS.get(id, {})
	if effect.is_empty():
		push_warning("Unknown sound: %s" % id)
		return false
	if _clock - float(played.get(id, -INF)) < float(effect.get("gap", 0.0)):
		return false
	played[id] = _clock
	last_effect = id
	var files: Array = effect.files
	var stream: AudioStream = load(ROOT + "sfx/" + files[randi() % files.size()])
	if stream == null:
		push_warning("Missing sound file for: %s" % id)
		return false
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	var jitter: float = effect.get("jitter", 0.0)
	voice.stream = stream
	voice.volume_db = effect.get("db", 0.0)
	voice.pitch_scale = pitch * randf_range(1.0 - jitter, 1.0 + jitter)
	voice.play()
	return true


func gem() -> void:
	if _clock - _gem_time > GEM_RESET:
		_gem_step = 0
	if play(&"gem", pow(2.0, _gem_step / 12.0)):
		_gem_time = _clock
		_gem_step = mini(_gem_step + 1, GEM_STEPS)


## Cross-fades to a track. An empty id fades to silence.
func music(id: StringName) -> void:
	if id == track:
		return
	if not id.is_empty() and not TRACKS.has(id):
		push_warning("Unknown music: %s" % id)
		return
	track = id
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_fade = create_tween()
	if _music.playing:
		_fade.tween_property(_music, "volume_db", SILENT_DB, FADE)
	_fade.tween_callback(_start_track.bind(id))


func _start_track(id: StringName) -> void:
	_music.stop()
	if id.is_empty():
		return
	var data: Dictionary = TRACKS[id]
	var stream: AudioStream = load(ROOT + "music/" + data.file)
	if stream == null:
		push_warning("Missing music file for: %s" % id)
		return
	if stream is AudioStreamOggVorbis:
		stream.loop = data.loop
	_music.stream = stream
	_music.volume_db = data.db
	_music.play()
