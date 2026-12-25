extends SceneTree
## Runs against a disposable profile. No network, real ad request or store purchase.
const Roster = preload("res://scripts/roster.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Stage = preload("res://scenes/main.tscn")
var passed := 0
var failures := 0
var game
var hud
var screenshots := false


func _initialize() -> void:
	screenshots = "--screenshots" in OS.get_cmdline_user_args()
	_run.call_deferred()


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: ", label)
	else:
		failures += 1
		push_error(label)


func _long_night() -> void:
	var file := "user://long_night_test.cfg"
	DirAccess.remove_absolute(file)
	var save := Profile.new()
	save.load_profile(file)
	check(not save.long and save.mode().duration == 300.0 and save.record() == 0.0, "A new save starts on the short night")
	check(save.equip("long") and save.long and save.mode().duration == 720.0, "The long night can be selected")
	check(save.settle(300, 0, false) == 100 and save.long_best == 300.0 and save.best == 0.0 and not save.can_wear(2), "Five minutes of a long night is not a victory")
	check(save.prizes(true) == PackedStringArray(["새벽의 망토"]) and save.settle(720, 90, true) == 370, "A long victory pays the larger bonus")
	check(save.can_wear(2) and save.prizes(true).is_empty() and save.record() == 720.0, "Surviving the long night also earns the dawn outfit")
	var reopened := Profile.new()
	reopened.load_profile(file)
	check(reopened.long and reopened.long_best == 720.0 and reopened.best == 0.0, "Night length and its record survive a restart")
	reopened.equip("long")
	check(reopened.record() == 0.0, "Each night length keeps its own record")
	DirAccess.remove_absolute(file)


func capture(label: String) -> void:
	await process_frame
	await process_frame
	if is_instance_valid(hud.overlay):
		var box: Rect2 = hud.overlay_box.get_global_rect()
		check(box.position.x >= 0 and box.position.y >= 0 and box.end.x <= root.get_visible_rect().end.x + 1 and box.end.y <= root.get_visible_rect().end.y + 1, "Fits viewport " + label)
	if screenshots:
		await RenderingServer.frame_post_draw
		var file := "res://build/screenshots/lodge-" + label + ".png"
		check(root.get_texture().get_image().save_png(file) == OK, "Capture " + label)


func press(id: String) -> void:
	var action = hud.overlay.find_child(id, true, false)
	assert(action != null and not action.disabled, "Missing active button " + id)
	action.pressed.emit()


func _run() -> void:
	if screenshots:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var temp := "user://test-lodge-%d.cfg" % Time.get_ticks_usec()
	var save := Profile.new()
	save.load_profile(temp)
	check(not save.purchase("warden") and not save.purchase("missing"), "Reject unaffordable or invalid item")
	check(not save.equip("chapel") and not save.equip("skin", 3), "Locked selections rejected")
	check(save.settle(60, 30, false) == 30, "Death still grants time and kill rewards")
	check(save.prizes(false).is_empty() and save.prizes(true) == PackedStringArray(["새벽의 망토"]), "First victory announces the dawn outfit")
	check(save.settle(300, 90, true) == 170 and save.can_wear(2) and save.prizes(true).is_empty(), "First victory unlocks the dawn outfit once")
	check(save.shards == 200 and not save.can_wear(3), "Rewards come from play alone and forest wins leave the blood moon locked")
	check(save.purchase("warden") and not save.purchase("warden") and save.shards == 115, "One-time unlock")
	var reopened := Profile.new()
	reopened.load_profile(temp)
	check(reopened.best == 300.0 and reopened.shards == 115 and reopened.owned.warden, "Reopen persistent save")
	check(reopened.purchase("chapel") and reopened.settle(60, 0, false) == 25, "Chapel bonus and automatic selection")
	check(not reopened.can_wear(3) and not reopened.equip("skin", 3), "A chapel defeat keeps the blood moon locked")
	check(reopened.prizes(true) == PackedStringArray(["붉은 달"]) and reopened.settle(300, 0, true) == 175, "Chapel victory announces the blood moon")
	check(reopened.can_wear(3) and reopened.equip("skin", 3) and reopened.prizes(true).is_empty(), "Chapel victory unlocks the blood moon once")
	var again := Profile.new()
	again.load_profile(temp)
	check(again.chapel_won and again.equipped_skin() == 3, "Blood moon survives a restart")
	_long_night()
	DirAccess.remove_absolute(temp)
	var maxed := Profile.new()
	maxed.shards = 500
	for i in range(5):
		maxed.purchase("power")
	check(maxed.shards == 125 and maxed.price("power") == 0 and not maxed.purchase("power"), "Cost curve and upgrade cap")

	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	hud = game.hud
	await capture("lobby")
	press("Mode1")
	check(game.profile.long and hud.overlay.find_child("Mode1", true, false) != null, "Lobby switches to the long night")
	await capture("lobby-long")
	press("Mode0")
	check(not game.profile.long, "Lobby switches back to the short night")
	press("Settings")
	press("Privacy")
	await capture("privacy")
	check("기기에 저장" in hud.overlay.find_child("Information", true, false).text, "Privacy policy opens offline")
	press("Licenses")
	var licenses: String = hud.overlay.find_child("Information", true, false).text
	check("Godot" in licenses and "SIL OPEN FONT LICENSE" in licenses, "Engine and font licenses")
	press("Policy")
	press("Lobby")
	press("Character3")
	check(game.state == "menu" and hud.lodge.page == 1, "Locked hero opens shop")
	press("warden")
	check(hud.lodge.pending.is_empty() and game.profile.shards == 0, "Insufficient funds stay intact")
	game.profile.shards = 500
	press("Tab0")
	press("power")
	await capture("growth")
	press("Cancel")
	check(game.profile.shards == 500, "Confirmation cancellation")
	for key in ["power", "heart", "stride", "pull"]:
		press(key)
		press("Confirm")
	press("Tab1")
	await capture("gear")
	for key in ["warden", "orbit"]:
		press(key)
		press("Confirm")
	press("ToggleOrbit")
	check(not game.profile.orbit, "Blade unequip")
	press("ToggleOrbit")
	press("Tab2")
	press("Skin1")
	press("ice")
	press("Confirm")
	await capture("outfits")
	var portraits_fit := true
	for index in Roster.SURVIVORS.size():
		var choice := hud.overlay.find_child("PreviewHero%d" % index, true, false) as Button
		var portrait := choice.get_child(0) as TextureRect
		portraits_fit = portraits_fit and choice.get_global_rect().encloses(portrait.get_global_rect())
	check(portraits_fit, "Every portrait fits its own selection button")
	press("PreviewHero3")
	press("Demo")
	var display = hud.overlay.find_child("OutfitPreview", true, false)
	check(display.actor.animation == &"demo" and display.actor.sprite_frames.get_frame_count(&"demo") == 12, "Run and attack preview")
	check(display.actor.sprite_frames.get_frame_texture(&"demo", 0).atlas.resource_path.ends_with("frost_warden.png"), "Preview uses selected hero and skin")
	press("Skin3")
	check(game.profile.equipped_skin() == 1, "Preview does not equip an unowned skin")
	check(hud.overlay.find_child("Wear", true, false) == null and hud.overlay.find_child("Buy", true, false) == null, "Locked blood moon shows how to earn it and nothing to buy")
	if screenshots:
		press("Skin3")
		press("PreviewHero2")
		await capture("blood")
		press("Skin2")
		await capture("dawn")
	press("Tab3")
	press("Stage1")
	await capture("chapel")
	press("Confirm")
	press("Stage0")
	check(not game.profile.chapel, "Can revisit the forest")
	press("Stage1")
	press("Lobby")
	await capture("loaded")
	press("Character3")
	check(game.state == "playing" and game.player.weapon_type == 3, "Purchased survivor starts run")
	check(game.damage == 18 and game.player.max_health == 108 and game.player.move_speed == 246 and game.player.magnet_radius == 108, "Permanent upgrades stack with chosen survivor")
	check(game.player.visual.sheet_path.ends_with("/costumes/frost_warden.png") and game.player.get_child(-1).get_script() == preload("res://scripts/orbit_blades.gd"), "Outfit and orbit equipped")
	game.elapsed = 242.0
	game.next_boss_time = 345.0
	game.spawn_timer = 2.0
	game.shoot_timer = 2.0
	game._process(0.01)
	for i in range(8):
		var pos := Vector2.RIGHT.rotated(i * TAU / 8) * (178.0 + (i % 3) * 41)
		game._add_enemy(1 if i % 2 else 3, false, false, pos)
	game._add_enemy(9, true, false, Vector2(35, -270))
	check(game.enemies.get_child(-1).form == 15 and game.enemies.get_child(0).form == 13, "Chapel forms and boss")
	game._fire_at_nearest_enemy()
	var disc = game.projectiles.get_child(0)
	check(disc.style == &"disc" and disc.returning_to == game.player, "Warden disc configured")
	disc.position = Vector2(117, 0)
	disc.lifetime = 1.58
	disc._process(0.01)
	check(disc.returning and disc.direction.x < 0.0, "Blade flies back to hero")
	await capture("battle")
	var balance: int = game.profile.shards
	game.kills = 33
	game.elapsed = 300.0
	game._finish_run(true)
	game._finish_run(true)
	check(game.profile.shards == balance + 188 and game.profile.serial == 1, "Repeated result awards once")
	await capture("victory")
	game.queue_free()
	await process_frame
	paused = false
	print("PROGRESSION: %d passed, %d failed" % [passed, failures])
	quit(0 if failures == 0 else 1)
