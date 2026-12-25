extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/long_night.gd
## The long night's pacing on the live scene: length, waves, bosses, blood moon and rewards.
const Modes = preload("res://scripts/run_modes.gd")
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


func begin(long: bool):
	if game != null:
		game.free()
	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.profile.long = long
	game.hud._choose(1)
	game.player.invulnerable_time = 9999.0
	return game


func step_to(seconds: float) -> void:
	game.elapsed = seconds - 0.05
	game._process(0.1)


func _run() -> void:
	var short: Dictionary = Modes.MODES[Modes.SHORT]
	var long: Dictionary = Modes.MODES[Modes.LONG]
	check(Modes.label(long) == "긴 밤  ·  12분" and Modes.minutes(short) == 5, "Modes name their length")
	check(is_equal_approx(Modes.pace(long, 144.0), 60.0) and Modes.pace(short, 60.0) == 60.0, "Long nights stretch the elite timeline")
	check(Modes.clock(725.0) == "12:05", "Clock text handles double-digit minutes")

	begin(false)
	check(game.mode == short and game.next_boss_time == 45.0 and game._blood_moon_start() == 270.0, "The short night keeps its original pacing")
	game.elapsed = 95.0
	check(game._enemy_level() == 4, "Short waves still change every 30 seconds")
	game._add_enemy(5, false, false, game.player.global_position + Vector2(400, 0))
	check(game.enemies.get_child(-1).max_health == 58 and game.player.xp_growth == 1.35 and game._swarm_level() == 4, "Short-night enemies, swarms and levels are unchanged")

	begin(true)
	check(game.mode == long and game.next_boss_time == 60.0, "The long night starts with its own pacing")
	game.elapsed = 119.0
	check(game._enemy_level() == 2, "Long waves change every 60 seconds")
	game._add_enemy(5, false, false, game.player.global_position + Vector2(400, 0))
	check(game.enemies.get_child(-1).max_health == 76, "Long-night enemies are tougher at the same level")
	game.elapsed = 200.0
	check(game._swarm_level() == 7 and game._enemy_level() == 4, "Swarms thicken as fast as on the short night")
	game.elapsed = 700.0
	check(game._swarm_level() == Modes.MAX_SWARM_LEVEL, "Swarm growth is capped")
	var hero = game.player
	var first: int = hero.xp_required
	hero.add_xp(first)
	check(hero.level == 2 and hero.xp_required == int(round(first * 1.18 + 6.0)), "Levels cost less on the long night")
	game._on_upgrade_selected(game.upgrades.choices[0])
	step_to(60.0)
	check(get_nodes_in_group("bosses").size() == 1 and game.next_boss_time == 150.0, "Bosses arrive every 90 seconds from the first minute")
	step_to(300.0)
	check(game.state == "playing" and not game.blood_moon, "Five minutes is no longer the end")
	game.elapsed = 719.0
	check(game._enemy_level() == 12 and game._wave_limit() <= game.MAX_ENEMIES, "Late waves stay inside the enemy cap")
	game.hud.update_run(game.elapsed, 0, game._enemy_level())
	check("달의 사제" in game.hud.wave_label.text and game.hud.timer_label.text == "11:59", "The HUD shows late waves and minutes past ten")
	step_to(660.0)
	check(game.blood_moon, "The blood moon rises for the last minute")
	game.kills = 300
	step_to(720.0)
	check(game.state == "result" and game.elapsed == 720.0, "Dawn breaks at twelve minutes")
	check(game.profile.long_best == 720.0 and game.profile.best == 0.0 and game.profile.shards == 440, "The long record and its reward are saved")
	var shown := ""
	for label in game.hud.overlay.find_children("", "Label", true, false):
		shown += label.text + "\n"
	check("12:00" in shown and "긴 밤" in shown and "새벽의 망토" in shown, "The result names the night and its prize")

	print("LONG NIGHT: %d passed, %d failed" % [passed, failed])
	game.free()
	quit(1 if failed else 0)
