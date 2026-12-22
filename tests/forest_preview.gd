extends SceneTree
## Render the actual game scene with staged positions for checking all four animation frames.

const STAGE := preload("res://scenes/main.tscn")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	var game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.hud._choose(0)
	await process_frame
	var screens := [
		[1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
		[1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
		[2, 1, 2, 2, 1, 2, 2, 1, 2, 2],
		[9, 10, 8, 10, 9, 10, 10, 9, 10, 9],
	]
	var positions := [
		Vector2(-157, -268), Vector2(45, -280), Vector2(182, -199),
		Vector2(-137, -128), Vector2(148, -64), Vector2(-158, 22),
		Vector2(-120, 132), Vector2(142, 90), Vector2(-147, 302), Vector2(63, 303),
	]
	for stage in range(screens.size()):
		for enemy in game.enemies.get_children():
			enemy.queue_free()
		await process_frame
		var level: int = [10, 1, 2, 10][stage]
		game.hud.update_run((level - 1) * 30 + 16, 0, level)
		if stage == 0:
			game.hud.game_ui.hide()
			game.get_node("CanvasLayer/ForestShade").hide()
		else:
			game.hud.game_ui.show()
			game.get_node("CanvasLayer/ForestShade").show()
		for i in range(positions.size()):
			game._spawn_enemy(screens[stage][i], false)
			var mob = game.enemies.get_child(-1)
			mob.position = positions[i]
			mob.sprite.flip_h = mob.position.x > 0
			mob.process_mode = Node.PROCESS_MODE_DISABLED
		if stage != 1:
			game._spawn_enemy(3 if stage == 2 else 11, true)
			var boss = game.enemies.get_child(-1)
			boss.process_mode = Node.PROCESS_MODE_DISABLED
			boss.position = Vector2(23, 158)
			boss.sprite.flip_h = true
		if stage == 0:
			game._spawn_enemy(3, true)
			var tree = game.enemies.get_child(-1)
			tree.process_mode = Node.PROCESS_MODE_DISABLED
			tree.position = Vector2(-18, -139)
			tree.sprite.flip_h = false
		for frame in range(4 if stage == 0 else 1):
			for mob in game.enemies.get_children():
				mob.sprite.frame = frame if stage == 0 else mob.get_index() % 4
			await RenderingServer.frame_post_draw
			var path := "res://build/screenshots/forest-%d-%d.png" % [stage, frame]
			if root.get_texture().get_image().save_png(path) != OK:
				quit(1)
				return
	quit()
