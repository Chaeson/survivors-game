extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/battle_fx.gd
## Kill bursts, camera shake and the hurt flash, on the live scene.
## Add `-- --screenshots` with a window to save build/screenshots/impact.png.
const Settings = preload("res://scripts/game_settings.gd")
const Fx = preload("res://scripts/battle_fx.gd")
const STAGE = preload("res://scenes/main.tscn")
const BATTLE_SCRIPTS := ["projectile.gd", "orbit_blades.gd", "moon_spells.gd", "player.gd", "enemy.gd", "drop.gd",
	"forest_threats.gd", "foot_trail.gd", "battle_fx.gd", "xp_gem.gd", "weapons/lance.gd", "weapons/meteor.gd",
	"weapons/thorn_patch.gd", "weapons/wisp.gd"]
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


func spawn(offset: Vector2, boss := false):
	game._add_enemy(1, boss, false, game.player.global_position + offset)
	var foe = game.enemies.get_child(-1)
	foe.set_physics_process(false)
	return foe


func frames(count: int) -> void:
	for i in count:
		await process_frame


func _run() -> void:
	var temp := "user://test-shake-%d.cfg" % Time.get_ticks_usec()
	var saved := Settings.new()
	saved.load_settings(temp)
	check(saved.shake, "Screen shake is on by default")
	saved.set_shake(false)
	var reopened := Settings.new()
	reopened.load_settings(temp)
	check(not reopened.shake and reopened.haptics, "The shake preference survives a restart")
	DirAccess.remove_absolute(temp)

	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.hud._choose(1)
	var fx = game.fx
	var hero = game.player
	var camera: Camera2D = hero.get_node("Camera2D")
	await frames(2)

	var foe = spawn(Vector2(140, 0))
	foe.health = 500
	foe.take_damage(7)
	await frames(2)
	check(foe.health == 493 and not fx.has_method("number") and fx._surface.get_child_count() == 1, "A hit lands without a floating number")
	var shapes := PackedStringArray()
	for path in BATTLE_SCRIPTS:
		var source := FileAccess.get_file_as_string("res://scripts/" + path)
		# The charge lane is a deliberate exception: a plain warning strip.
		var lane := source.find("func _draw_lane(")
		if lane >= 0:
			source = source.substr(0, lane) + source.substr(source.find("\nfunc ", lane + 1))
		for call in ["draw_arc(", "draw_circle(", "draw_line(", "draw_colored_polygon(", "Line2D", "Polygon2D.new"]:
			if source.is_empty() or call in source:
				shapes.append(path + " " + call)
	check(shapes.is_empty(), "Battle effects are pictures, not shapes drawn in code " + str(shapes))
	if "--screenshots" in OS.get_cmdline_user_args():
		fx.burst(hero.global_position + Vector2(0, 110))
		fx.burst(hero.global_position + Vector2(-90, -160), true)
		fx.flash()
		await frames(7)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/impact.png")

	# Kill bursts
	var before: int = fx.bursts
	var doomed = spawn(Vector2(0, 160))
	doomed.take_damage(9999)
	await frames(2)
	check(fx.bursts == before + 1, "A kill sprays particles")
	for i in Fx.MAX_BURSTS + 5:
		fx.burst(hero.global_position)
	check(fx.bursts == Fx.MAX_BURSTS and not fx.burst(hero.global_position), "Ordinary bursts are capped")
	check(fx.burst(hero.global_position, true), "A boss burst always plays")
	await frames(roundi(Fx.BURST_LIFE * 1.5 * 60.0) + 20)
	check(fx.bursts == 0, "Finished bursts are cleaned up")

	# Camera shake
	fx.stop()
	hero.invulnerable_time = 0.0
	hero.take_damage(3)
	check(fx.trauma > 0.0 and fx.flash_strength() > 0.0, "Being hurt shakes and flashes the screen")
	await frames(2)
	check(camera.offset != Vector2.ZERO and camera.offset.length() <= Fx.SHAKE_PIXELS * 1.5, "The camera moves within a small range")
	await frames(60)
	check(fx.trauma == 0.0 and camera.offset == Vector2.ZERO and fx.flash_strength() == 0.0, "Shake and flash settle back to rest")
	fx.shake(5.0)
	check(fx.trauma == 1.0, "Shake strength is clamped")
	fx.stop()

	var ordinary = spawn(Vector2(0, -160))
	ordinary.take_damage(9999)
	await frames(2)
	check(fx.trauma == 0.0, "Ordinary kills do not shake the camera")
	var boss = spawn(Vector2(0, -260), true)
	boss.take_damage(99999)
	await frames(2)
	check(fx.trauma > 0.0, "Felling a boss shakes the camera")
	fx.stop()

	# Player preference
	game.pause_game()
	game.hud.overlay.find_child("Settings", true, false).pressed.emit()
	game.hud.overlay.find_child("Shake", true, false).pressed.emit()
	check(not game.settings.shake and "꺼짐" in game.hud.overlay.find_child("Shake", true, false).text, "Shake can be turned off in settings")
	game.hud.overlay.find_child("SettingsBack", true, false).pressed.emit()
	game.resume_game()
	hero.invulnerable_time = 0.0
	hero.take_damage(3)
	await frames(2)
	check(fx.trauma == 0.0 and camera.offset == Vector2.ZERO and fx.flash_strength() > 0.0, "With shake off the camera stays still but the flash remains")

	print("IMPACT: %d passed, %d failed" % [passed, failed])
	game.free()
	quit(1 if failed else 0)
