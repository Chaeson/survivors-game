extends SceneTree
## Capture the real game UI with disposable local progress and no in-app purchases.
const STAGE := preload("res://scenes/main.tscn")
const Lang = preload("res://scripts/lang.gd")
## `-- --en` captures the English set into the en/ folder.
var output := "res://build/appstore/screenshots/"
var english := false
const SIZE := Vector2i(1290, 2796)
var game
var screen: SubViewport
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _capture(label: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := screen.get_texture().get_image()
	frame.convert(Image.FORMAT_RGB8)
	if frame.get_size() != SIZE or frame.save_png(output + label + ".png") != OK:
		push_error("Screenshot failed " + label)
		failed = true
	print("STORE ", label, " ", frame.get_size())


func _start() -> void:
	game = STAGE.instantiate()
	game.save_records = false
	screen.add_child(game)
	Lang.apply("en" if english else "ko")
	# A store picture shows the usual hint, not the first-night coaching.
	game.profile.tutored = true
	Engine.max_fps = 0


func _play(chapel: bool) -> void:
	game.hud._choose(3 if chapel else 2)
	var upgrade_shown := false
	var best_score := 0
	var best_frame: Image
	for step in 3200:
		await process_frame
		if game.state == "upgrade":
			if not chapel and not upgrade_shown:
				upgrade_shown = true
				await _capture("03-upgrade")
			game.upgrade_panel.button_box.get_child(0).pressed.emit()
		if game.state != "playing":
			break
		game.joystick.direction = Vector2.RIGHT.rotated(game.elapsed * 0.34)
		if game.elapsed < 46 or step % 4 or game.player.invulnerable_time > 0:
			continue
		var score := mini(game.projectiles.get_child_count(), 4)
		for enemy in game.enemies.get_children():
			var offset: Vector2 = (enemy.global_position - game.player.global_position).abs()
			if offset.x < 220 and offset.y < 390 and not enemy.dead:
				score += 6 if enemy.is_boss else 1
		if score > best_score:
			await RenderingServer.frame_post_draw
			best_score = score
			best_frame = screen.get_texture().get_image()
		if best_score >= 23 and (chapel or upgrade_shown):
			break
	if best_frame != null:
		var name := "05-chapel" if chapel else "01-forest"
		best_frame.convert(Image.FORMAT_RGB8)
		if best_frame.save_png(output + name + ".png") != OK:
			failed = true
		print("STORE ", name, " ", best_frame.get_size(), " score ", best_score)
	if best_frame == null or (not chapel and not upgrade_shown):
		push_error("Run finished before all screenshots were captured")
		failed = true
	game.queue_free()
	paused = false
	await process_frame


func _run() -> void:
	seed(2201226)
	english = "--en" in OS.get_cmdline_user_args()
	if english:
		output += "en/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	screen = SubViewport.new()
	screen.size = SIZE
	screen.size_2d_override = Vector2i(540, 1170)
	screen.size_2d_override_stretch = true
	screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(screen)
	_start()
	await _capture("02-survivors")
	await _play(false)
	_start()
	game.profile.settle(300, 90, true)
	game.profile.settle(300, 120, true)
	for item in ["warden", "ice", "orbit", "chapel"]:
		if not game.profile.purchase(item):
			failed = true
	game.hud.lodge.open(2)
	game.hud.lodge.preview_hero = 3
	game.hud.lodge._show_skin(1)
	await _capture("04-wardrobe")
	game.profile.settle(300, 5200, true, {"hero": 2, "level": 36, "bosses": 6, "chests": 3, "forms": range(19)})
	game.hud.lodge.open(4)
	await _capture("06-feats")
	game.hud.lodge.records.view = 1
	game.hud.lodge._render()
	await _capture("07-codex")
	game.hud.lodge.lobby()
	await _play(true)
	quit(1 if failed else 0)
