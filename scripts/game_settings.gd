extends RefCounted
## Device preferences. Kept apart from the profile so a damaged save never mutes the game.
signal changed

const Lang = preload("res://scripts/lang.gd")

const PATH := "user://settings.cfg"
const STEP := 0.1

var path := ""
var music := 0.7
var sfx := 0.9
var haptics := true
var shake := true
## "auto" follows the device; otherwise "ko" or "en".
var language := "auto"


func load_settings(file: String = PATH) -> void:
	path = file
	Lang.apply(language)
	if path.is_empty() or not FileAccess.file_exists(path):
		return
	var config := ConfigFile.new()
	if config.load(path) != OK:
		push_warning("Settings unreadable, using defaults: " + path)
		return
	music = _level(config.get_value("audio", "music", music), music)
	sfx = _level(config.get_value("audio", "sfx", sfx), sfx)
	haptics = _flag(config.get_value("feel", "haptics", haptics), haptics)
	shake = _flag(config.get_value("feel", "shake", shake), shake)
	var spoken = config.get_value("feel", "language", language)
	language = spoken if spoken is String and spoken in Lang.CHOICES else Lang.AUTO
	Lang.apply(language)


static func _flag(value, fallback: bool) -> bool:
	return value if value is bool else fallback


static func _level(value, fallback: float) -> float:
	if not (value is float or value is int) or is_nan(value):
		return fallback
	return snappedf(clampf(float(value), 0.0, 1.0), STEP)


func set_music(value: float) -> void:
	music = _level(value, music)
	_store()


func set_sfx(value: float) -> void:
	sfx = _level(value, sfx)
	_store()


func set_haptics(enabled: bool) -> void:
	haptics = enabled
	_store()


func set_shake(enabled: bool) -> void:
	shake = enabled
	_store()


## Moves to the next language choice and switches the game at once.
func next_language() -> void:
	language = Lang.CHOICES[(Lang.CHOICES.find(language) + 1) % Lang.CHOICES.size()]
	Lang.apply(language)
	_store()


func _store() -> void:
	changed.emit()
	if path.is_empty():
		return
	var config := ConfigFile.new()
	config.set_value("audio", "music", music)
	config.set_value("audio", "sfx", sfx)
	config.set_value("feel", "haptics", haptics)
	config.set_value("feel", "shake", shake)
	config.set_value("feel", "language", language)
	var result := config.save(path)
	if result != OK:
		push_warning("Settings not saved (%d): %s" % [result, path])


## Short tap on phones. Does nothing on desktop or when the player turned it off.
func buzz(milliseconds: int) -> void:
	if haptics and OS.has_feature("mobile"):
		Input.vibrate_handheld(milliseconds)
