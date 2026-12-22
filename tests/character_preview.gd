extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for character in range(3):
		paused = false
		var game = load("res://scenes/main.tscn").instantiate()
		game.save_records = false
		root.add_child(game)
		game.set_process(false)
		game.hud._choose(character)
		game.player.health = game.player.max_health
		for i in range(6):
			game._spawn_enemy(1, false)
			var enemy = game.enemies.get_child(i)
			enemy.position = Vector2.RIGHT.rotated(i * TAU / 6) * 220
			enemy.process_mode = Node.PROCESS_MODE_DISABLED
		await create_timer(0.2).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/character-%d.png" % character)
		game.queue_free()
		await process_frame
	quit()
