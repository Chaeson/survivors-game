extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/audio.gd
## Settings persistence, every sound file, the event hooks and the settings screen.
## Add `-- --screenshots` with a window to save build/screenshots/settings.png.
const Settings = preload("res://scripts/game_settings.gd")
const Sound = preload("res://scripts/sound.gd")
const STAGE = preload("res://scenes/main.tscn")
var passed := 0
var failed := 0
var game


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, label: String) -> void:
	if value:
		print("PASS: ", label)
		passed += 1
	else:
		push_error("FAIL: " + label)
		failed += 1


func press(id: String) -> void:
	var action = game.hud.overlay.find_child(id, true, false)
	if action == null or action.disabled:
		check(false, "Active button " + id)
		return
	action.pressed.emit()


func take(id: String) -> void:
	game.state = "upgrade"
	game._on_upgrade_selected(id)


func _settings_file() -> void:
	var temp := "user://test-settings-%d.cfg" % Time.get_ticks_usec()
	var fresh := Settings.new()
	fresh.load_settings(temp)
	check(fresh.music == 0.7 and fresh.sfx == 0.9 and fresh.haptics, "First launch uses audible defaults")
	fresh.set_music(0.26)
	fresh.set_sfx(7.0)
	fresh.set_haptics(false)
	check(is_equal_approx(fresh.music, 0.3) and fresh.sfx == 1.0, "Levels snap to steps and stay in range")
	fresh.set_music(-3.0)
	var reopened := Settings.new()
	reopened.load_settings(temp)
	check(reopened.music == 0.0 and reopened.sfx == 1.0 and not reopened.haptics, "Settings survive a restart")

	var file := ConfigFile.new()
	file.set_value("audio", "music", "loud")
	file.set_value("audio", "sfx", NAN)
	file.set_value("feel", "haptics", "yes")
	file.save(temp)
	var odd := Settings.new()
	odd.load_settings(temp)
	check(odd.music == 0.7 and odd.sfx == 0.9 and odd.haptics, "Invalid stored values fall back safely")
	FileAccess.open(temp, FileAccess.WRITE).store_string("[[not a config")
	var broken := Settings.new()
	broken.load_settings(temp)
	check(broken.music == 0.7 and broken.haptics, "A damaged file keeps the defaults")
	DirAccess.remove_absolute(temp)

	var memory := Settings.new()
	memory.load_settings("")
	memory.set_sfx(0.2)
	check(not FileAccess.file_exists(Settings.PATH) or memory.path.is_empty(), "Tests never write the player's settings")


func _files() -> void:
	var missing := PackedStringArray()
	var used := {}
	for id in Sound.EFFECTS:
		for file in Sound.EFFECTS[id].files:
			used[file] = true
			if not load(Sound.ROOT + "sfx/" + file) is AudioStream:
				missing.append(file)
	for id in Sound.TRACKS:
		if not load(Sound.ROOT + "music/" + Sound.TRACKS[id].file) is AudioStream:
			missing.append(Sound.TRACKS[id].file)
	check(missing.is_empty(), "Every sound and track loads: " + ", ".join(missing))
	var stray := PackedStringArray()
	for file in DirAccess.get_files_at(Sound.ROOT + "sfx"):
		if not file.ends_with(".import") and not used.has(file):
			stray.append(file)
	check(stray.is_empty(), "No unused sound files ship: " + ", ".join(stray))
	var credits := FileAccess.get_file_as_string("res://credits/AUDIO_CREDITS.md")
	var uncredited := PackedStringArray()
	for file in used.keys() + ["lobby.ogg", "forest.ogg", "chapel.ogg", "finale.wav"]:
		if not ("`%s`" % file) in credits:
			uncredited.append(file)
	check(uncredited.is_empty(), "Every file is listed in the audio credits: " + ", ".join(uncredited))


func _run() -> void:
	_settings_file()
	_files()

	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	var sound = game.sound
	var hud = game.hud
	await process_frame
	check(sound.track == &"lobby" and game.settings.path.is_empty(), "Lobby music starts and test settings stay in memory")
	check(AudioServer.get_bus_index(&"Music") > 0 and AudioServer.get_bus_index(&"SFX") > 0, "Music and effects have separate buses")
	check(not sound.play(&"nonsense"), "Unknown events are refused")

	# Settings screen from the lobby
	press("Settings")
	check(hud.overlay.find_child("MusicLevel", true, false).value == 0.7, "Settings open from the lobby")
	press("MusicDown")
	press("MusicDown")
	var music_bus := AudioServer.get_bus_index(&"Music")
	check(is_equal_approx(game.settings.music, 0.5) and is_equal_approx(AudioServer.get_bus_volume_db(music_bus), linear_to_db(0.5)), "Music volume follows the buttons")
	for i in 5:
		press("MusicDown")
	check(game.settings.music == 0.0 and AudioServer.is_bus_mute(music_bus) and hud.overlay.find_child("MusicDown", true, false).disabled, "Zero mutes the music and stops at the floor")
	press("SfxUp")
	check(game.settings.sfx == 1.0 and hud.overlay.find_child("SfxUp", true, false).disabled, "Effects stop at full volume")
	press("Haptics")
	check(not game.settings.haptics and "꺼짐" in hud.overlay.find_child("Haptics", true, false).text, "Vibration can be turned off")
	check(sound.last_effect == &"click", "Buttons click")
	press("MusicUp")
	if "--screenshots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/settings.png")
	press("SettingsBack")
	check(hud.overlay.find_child("Character0", true, false) != null, "Back returns to the lobby")

	# Combat hooks
	hud._choose(1)
	check(sound.track == &"forest", "Battle music replaces the lobby track")
	var hero = game.player
	game._add_enemy(1, false, false, hero.global_position + Vector2(120, 0))
	var foe = game.enemies.get_child(-1)
	foe.set_physics_process(false)
	foe.health = 500
	game._fire_at_nearest_enemy()
	check(sound.last_effect == &"magic", "Attacks sound by weapon")
	foe.take_damage(5)
	check(sound.last_effect == &"hit", "Enemies sound when struck")
	check(not sound.play(&"hit"), "Rapid repeats of one sound are spaced out")
	hero.invulnerable_time = 0.0
	hero.take_damage(5)
	check(sound.last_effect == &"hurt", "Taking damage is audible")
	take("ward")
	check(sound.last_effect == &"card", "Choosing a card is audible")
	hero.invulnerable_time = 0.0
	hero.take_damage(5)
	check(sound.last_effect == &"ward", "The ward rings when it blocks")
	take("chain")
	game.spells.chain_lightning()
	check(sound.last_effect == &"chain", "Spells announce themselves")
	game._on_xp_collected(1)
	check(sound.last_effect == &"gem" and sound._gem_step == 1, "Gems chime and start a rising run")
	foe.take_damage(999)
	await process_frame
	check(sound.last_effect == &"kill", "Kills are audible")

	# Pause, settings from pause, finale and result
	game.pause_game()
	check(sound.last_effect == &"pause", "Pausing is audible")
	press("Settings")
	press("SettingsBack")
	check(game.state == "paused" and hud.overlay.find_child("Settings", true, false) != null, "Settings return to the pause screen")
	game.resume_game()
	game.elapsed = 271.0
	game._update_blood_moon()
	check(sound.track == &"finale" and sound.last_effect == &"blood_moon", "The blood moon changes the music")
	game.elapsed = 300.0
	game._finish_run(true)
	check(sound.track == &"" and sound.last_effect == &"victory", "Victory ends the music with a fanfare")

	print("AUDIO: %d passed, %d failed" % [passed, failed])
	game.free()
	quit(1 if failed else 0)
