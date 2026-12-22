extends SceneTree
## Accelerated full-round simulation. Invulnerability isolates endurance from balance.

var game
var frames := 0
var peak_enemies := 0
var peak_pickups := 0
var seen_forms := {}
var boss_spawns := 0
var chapel := false


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.save_records = false
	root.add_child(game)
	game.enemies.child_entered_tree.connect(_remember_enemy, CONNECT_DEFERRED)
	chapel = "--chapel" in OS.get_cmdline_user_args()
	if chapel:
		game.profile.owned.chapel = true
		game.profile.chapel = true
		game.profile.owned.warden = true
		game.profile.owned.ice = true
		game.profile.skin = 1
		game.profile.owned.orbit = true
		game.profile.orbit = true
	game.hud._choose(3 if chapel else 2)
	Engine.max_fps = 0
	process_frame.connect(_tick)


func _remember_enemy(enemy: Node) -> void:
	# The game assigns the form just after adding the enemy to the scene.
	seen_forms[enemy.form] = true
	if enemy.is_boss:
		boss_spawns += 1


func _tick() -> void:
	frames += 1
	if game.state == "upgrade":
		game.upgrade_panel.button_box.get_child(0).pressed.emit()
	if game.state == "playing":
		game.player.invulnerable_time = 10.0
		game.joystick.direction = Vector2.RIGHT.rotated(game.elapsed * 0.14)
	peak_enemies = maxi(peak_enemies, game.enemies.get_child_count())
	peak_pickups = maxi(peak_pickups, game.pickups.get_child_count())
	if frames % 3600 == 0:
		print("SOAK %.1fs, %d kills, level %d" % [game.elapsed, game.kills, game.player.level])
	if game.game_over:
		print("SOAK COMPLETE: %.1fs, %d kills, level %d, peak enemies %d, peak pickups %d" % [game.elapsed, game.kills, game.player.level, peak_enemies, peak_pickups])
		print("SOAK MONSTERS: %d distinct forms, %d boss spawns" % [seen_forms.size(), boss_spawns])
		var within_limits: bool = peak_enemies <= game.MAX_ENEMIES and peak_pickups <= game.MAX_PICKUPS
		var all_monsters := seen_forms.size() == (9 if chapel else 12) and boss_spawns == 5
		quit(0 if game.elapsed == 300.0 and within_limits and all_monsters else 1)
	elif frames > 20000:
		push_error("Soak run did not finish")
		quit(1)
