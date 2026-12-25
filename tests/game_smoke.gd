extends SceneTree
## Run: godot --headless --path . --script tests/game_smoke.gd

var passed := 0
var failed := 0
var capture := false


func _initialize() -> void:
	capture = "--screenshots" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + description)
	else:
		failed += 1
		push_error("FAIL: " + description)


func _new_game():
	paused = false
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_records = false
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	await process_frame
	await process_frame
	return game


func _snapshot(name: String) -> void:
	if not capture:
		return
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png("res://build/screenshots/" + name + ".png")
	_check(result == OK, "Screenshot saved: " + name)


func _run() -> void:
	var game = await _new_game()
	_check(game.state == "menu" and paused, "Character selection pauses the world")
	_check(game.hud.overlay_box.get_global_rect().end.y < root.get_visible_rect().size.y, "Start menu fits portrait viewport")
	await _snapshot("01-title")
	game.hud.overlay.find_child("Character1", true, false).pressed.emit()
	_check(game.state == "playing" and not paused, "Character button starts a run")
	_check(game.damage == 14 and game.shot_count == 1, "Hunter loadout is applied")
	_check(game.player.visual.uses_action_atlas, "Hunter uses the finished character atlas")
	_check(game.player.visual.sprite_frames.get_frame_count("walk_right") == 4, "Walking uses four actual animation frames")
	_check(game.player.visual.sprite_frames.get_frame_count("slash_right") == 4, "Attacks use four actual animation frames")
	_check_forest(game)

	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.position = Vector2(250, 700)
	touch.pressed = true
	Input.parse_input_event(touch)
	await process_frame
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = Vector2(316, 700)
	Input.parse_input_event(drag)
	await process_frame
	_check(game.joystick.direction.x > 0.9, "Touch dispatch reaches the floating joystick")
	var start: Vector2 = game.player.position
	await create_timer(0.1).timeout
	_check(game.player.position.x > start.x, "Joystick drives actual player physics")
	var other_touch := InputEventScreenTouch.new()
	other_touch.index = 1
	other_touch.pressed = false
	game.joystick._unhandled_input(other_touch)
	_check(game.joystick.direction.x > 0.9, "A second finger cannot release the active stick")
	touch.pressed = false
	Input.parse_input_event(touch)
	await process_frame
	_check(game.joystick.direction == Vector2.ZERO, "Touch release stops movement")

	# No trait here: a hunter crit would kill this enemy in one shot.
	game.hero = -1
	game._spawn_enemy(1, false)
	var enemy = game.enemies.get_child(0)
	enemy.position = game.player.position + Vector2(130, 0)
	game._fire_at_nearest_enemy()
	_check(game.projectiles.get_child_count() == 1, "Auto attack creates a projectile")
	await create_timer(0.35).timeout
	_check(enemy.health < enemy.max_health, "Projectile collision damages the enemy")
	_check(enemy.sprite.is_playing() and enemy.sprite.self_modulate == Color.WHITE, "Monster resumes movement animation after hit flash")
	game.pause_game()
	var enemy_position: Vector2 = enemy.position
	await create_timer(0.08).timeout
	_check(enemy.position == enemy_position, "Enemy physics stops while paused")
	var time_before: float = game.elapsed
	game._process(3.0)
	_check(game.elapsed == time_before, "Survival clock stops while paused")
	_check(game.joystick.direction == Vector2.ZERO and not game.joystick.enabled, "Pause clears held input")
	game.resume_game()
	_check(not paused and game.state == "playing", "Resume restores gameplay")
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(paused and game.state == "paused", "Leaving the app pauses combat")
	game.resume_game()

	game.player.add_xp(100)
	_check(game.player.level == 4 and game.state == "upgrade", "Large XP drop can grant multiple levels")
	_check(game.pending_levels.size() == 2, "Each additional level queues a separate upgrade")
	await process_frame
	await _snapshot("03-upgrade")
	game.upgrade_panel._select("damage")
	_check(paused and game.upgrade_panel.visible, "Selecting one upgrade retains queued choices")
	game.upgrade_panel._select("aura")
	game.upgrade_panel._select("pierce")
	_check(game.state == "playing" and not paused, "Last upgrade resumes combat")
	_check(game.damage == 20 and game.upgrades.rank("aura") == 1 and game.pierce == 1, "Selected upgrades apply to the run")

	game.player.invulnerable_time = 0.0
	game.player.take_damage(10)
	var health: int = game.player.health
	game.player.take_damage(10)
	_check(game.player.health == health, "Contact damage respects shared invulnerability")
	var projectile = game.projectile_scene.instantiate()
	game.projectiles.add_child(projectile)
	projectile.setup(Vector2.ZERO, Vector2.RIGHT, 1, 2, &"sword")
	_check(projectile.pierce == 6, "Sword retains purchased pierce upgrades")
	var victim = game.enemy_scene.instantiate()
	game.enemies.add_child(victim)
	victim.setup(game.player, 1)
	projectile._hit(victim)
	projectile._hit(victim)
	_check(victim.health == victim.max_health - 1, "Piercing projectile hits each target only once")
	projectile.queue_free()

	game.elapsed = 44.9
	game._process(0.2)
	_check(get_nodes_in_group("bosses").size() == 1, "Boss spawns at 45 seconds")
	for i in range(160):
		game._spawn_enemy(1, false)
	_check(game.enemies.get_child_count() == game.MAX_ENEMIES, "Enemy population is capped")
	await process_frame
	game.spells._cast_aura()
	await _snapshot("02-combat")
	game.elapsed = 299.9
	game._process(0.2)
	_check(game.game_over and game.state == "result" and paused, "Five minutes ends the run with a victory screen")
	await _snapshot("04-victory")
	game.queue_free()
	await process_frame

	game = await _new_game()
	game.hud._choose(0)
	_check(game.player.max_health == 140 and game.damage == 30, "Guardian has distinct melee stats")
	_check(game.player.visual.uses_action_atlas, "Guardian uses its own character atlas")
	game.player.take_damage(999)
	await create_timer(0.65).timeout
	_check(game.game_over and paused and game.hud.overlay != null, "Death displays a touch-ready result screen")
	await _snapshot("05-defeat")
	game.restart_game()
	await process_frame
	await process_frame
	game = current_scene
	game.save_records = false
	game.set_process(false)
	_check(game.state == "menu" and game.kills == 0 and game.player.level == 1, "Restart resets the full run")
	game.hud._choose(2)
	_check(game.player.visual.uses_action_atlas, "Mage uses its own character atlas")
	game._spawn_enemy(1, false)
	game._fire_at_nearest_enemy()
	_check(game.shot_count == 3 and game.projectiles.get_child_count() == 3, "Mage fires a three-way spread")
	game.queue_free()
	await process_frame
	paused = false
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _check_forest(game) -> void:
	var cycles := {}
	for wave in range(1, 11):
		game.elapsed = (wave - 1) * 30.0
		game._spawn_enemy(game._enemy_level(), false)
		var mob = game.enemies.get_child(-1)
		var frames: SpriteFrames = mob.sprite.sprite_frames
		var first: AtlasTexture = frames.get_frame_texture(&"walk", 0)
		var key := [first.atlas.resource_path, first.region]
		cycles[key] = frames.get_frame_count(&"walk")
		mob.free()
	game.elapsed = 0.0
	_check(cycles.size() == 10 and cycles.values().all(func(n): return n == 4), "All ten waves use distinct four-frame monster art")
	for level in [3, 11]:
		game._spawn_enemy(level, true)
		var boss = game.enemies.get_child(-1)
		var first: AtlasTexture = boss.sprite.sprite_frames.get_frame_texture(&"walk", 0)
		cycles[[first.atlas.resource_path, first.region]] = 4
		boss.free()
	_check(cycles.size() == 12, "Early and late bosses have unique artwork separate from normal waves")
	var floor_sprite: Sprite2D = game.get_node("World/ForestFloor/Ground")
	_check(floor_sprite.region_rect.has_area() and floor_sprite.texture != null, "Forest is drawn before the player moves")
