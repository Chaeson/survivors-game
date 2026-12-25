extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/vows.gd
## Vows: how level-ups behave under each, what they pay, and the lobby button.
## Add `-- --screenshots` with a window to save build/screenshots/vow-*.png.
const Vows = preload("res://scripts/vows.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Chronicle = preload("res://scripts/chronicle.gd")
const Stage = preload("res://scenes/main.tscn")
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


func begin(vow: int) -> void:
	if game != null:
		game.queue_free()
		await process_frame
		paused = false
	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.profile.vow = vow
	game.hud._choose(0)
	await process_frame


func level_up(times: int) -> void:
	for i in times:
		game.player.add_xp(game.player.xp_required - game.player.xp)
		await process_frame


func _save() -> void:
	var file := "user://test-vows-%d.cfg" % Time.get_ticks_usec()
	var save := Profile.new()
	save.load_profile(file)
	check(save.vow == Vows.NONE and save.settle(60, 30, false) == 30, "A new save has no vow and the usual reward")
	check(save.equip("vow", Vows.FATE) and save.settle(60, 30, false) == 39, "The night of fate pays 30% more")
	check(save.equip("vow", Vows.BARE) and save.settle(60, 30, false) == 60, "The bare-handed night pays double")
	check(not save.equip("vow", 9) and not save.equip("vow", -1) and save.vow == Vows.BARE, "An unknown vow is refused")
	save.settle(300, 0, true)
	check(save.chronicle.totals.bare_wins == 1 and save.chronicle.totals.fate_wins == 0 and save.chronicle.done(Chronicle.feat("bare"))
		and not save.chronicle.done(Chronicle.feat("fate")), "A dawn under a vow is recorded as that vow's feat")
	var reopened := Profile.new()
	reopened.load_profile(file)
	check(reopened.vow == Vows.BARE, "The chosen vow survives a restart")
	DirAccess.remove_absolute(file)
	var sound: bool = Vows.VOWS.size() == Vows.LAST + 1 and Vows.of(Vows.NONE).bonus == 0.0
	for i in range(1, Vows.VOWS.size()):
		sound = sound and Vows.VOWS[i].bonus > Vows.VOWS[i - 1].bonus and not Vows.VOWS[i].note.is_empty()
	check(sound, "Harder vows pay more")


func _battle() -> void:
	await begin(Vows.NONE)
	await level_up(1)
	check(game.state == "upgrade" and paused and game.upgrades.ranks.is_empty(), "Without a vow a level-up stops for a choice")
	paused = false

	await begin(Vows.FATE)
	await level_up(4)
	var owned := 0
	for id in game.upgrades.ranks:
		owned += int(game.upgrades.ranks[id])
	check(game.state == "playing" and not paused and owned == 4, "The night of fate grants one card per level without stopping")
	check(game.hud.banner_label.text.ends_with("획득") or game.hud.banner_label.text.ends_with("진화"), "The granted card is announced")
	check(game.pending_levels.is_empty(), "No choice is left waiting")

	await begin(Vows.BARE)
	await level_up(4)
	check(game.state == "playing" and not paused and game.upgrades.ranks.is_empty() and game.player.level == 5, "The bare-handed night levels up without any card")
	game._on_chest_found()
	owned = 0
	for id in game.upgrades.ranks:
		owned += int(game.upgrades.ranks[id])
	check(game.state == "chest" and owned == 2, "Its boss chests always hold two rewards")
	game._close_chest()
	check(game.state == "playing", "The fight resumes after the chest")
	paused = false


func _lobby() -> void:
	game.queue_free()
	await process_frame
	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	var hud = game.hud
	var button: Button = hud.overlay.find_child("Vow", true, false)
	check(button != null and button.text.begins_with("맹세"), "The lobby offers a vow")
	var seen := []
	for i in Vows.VOWS.size():
		hud.overlay.find_child("Vow", true, false).pressed.emit()
		seen.append(game.profile.vow)
		await process_frame
		await process_frame
		var box: Rect2 = hud.overlay_box.get_global_rect()
		check(box.position.y >= 0 and box.end.y <= root.get_visible_rect().end.y + 1 and box.end.x <= root.get_visible_rect().end.x + 1, "The lobby fits with vow %d" % game.profile.vow)
		var texts := ""
		for label in hud.overlay_box.find_children("*", "Label", true, false):
			texts += label.text + "\n"
		check(game.profile.vow == Vows.NONE or Vows.of(game.profile.vow).note in texts, "The lobby explains vow %d" % game.profile.vow)
		if "--screenshots" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://build/screenshots/vow-%d.png" % game.profile.vow)
	check(seen == [Vows.FATE, Vows.BARE, Vows.NONE], "The button cycles through every vow and back")
	game.queue_free()
	await process_frame


func _run() -> void:
	_save()
	await _battle()
	await _lobby()
	print("VOWS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
