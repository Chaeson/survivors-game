extends SceneTree
## Deterministic boundary and combat checks using the live scene and its actual attack controller.
const Bestiary = preload("res://scripts/forest_bestiary.gd")
const Threats = preload("res://scripts/forest_threats.gd")
const STAGE = preload("res://scenes/main.tscn")
var passed := 0
var failed := 0
var game
var attacks
var hero


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, label: String) -> void:
	if value:
		print("PASS: ", label)
		passed += 1
	else:
		push_error(label)
		failed += 1


func spawn(level: int, boss: bool, point: Vector2, elite := false):
	game._add_enemy(level, boss, elite, point)
	return game.enemies.get_child(-1)


func _run() -> void:
	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.hud._choose(0)
	# These checks measure raw attack damage, without the guardian's damage reduction.
	game.player.damage_scale = 1.0
	attacks = game.threats
	hero = game.player
	await process_frame
	await process_frame
	for pair in [[0, 0.0], [59.99, 0.0], [60, 0.03], [179.99, 0.03], [180, 0.06], [240, 0.10]]:
		check(is_equal_approx(Bestiary.elite_chance(pair[0]), pair[1]), "Elite rate at %s s" % pair[0])
	var regular = spawn(3, false, Vector2(240, 170))
	var elite = spawn(3, false, Vector2(-240, 170), true)
	check(regular.max_health * 2 == elite.health and regular.xp_value * 3 == elite.xp_value, "Double health and triple XP")
	check(elite.scale.is_equal_approx(Vector2.ONE * 1.3), "Elite size")
	elite.take_damage(elite.health)
	await process_frame
	check(game.pickups.get_child_count() == 1 and game.pickups.get_child(0).value == 9, "Triple XP reaches the gem")
	regular.free()
	var wolf = spawn(2, false, Vector2(-180, 0))
	wolf.special_cooldown = 0.0
	attacks._find_attacker()
	check(attacks.attack == Threats.Attack.POUNCE and wolf.casting, "Wolves telegraph before moving")
	var remaining: float = attacks.remaining
	game.pause_game()
	await physics_frame
	await physics_frame
	check(remaining == attacks.remaining, "Paused warning stays frozen")
	game.resume_game()
	hero.position = Vector2(0, 145)
	attacks._physics_process(remaining + 0.01)
	check(wolf.dash_velocity.x > 0 and is_zero_approx(wolf.dash_velocity.y), "Dash locks original heading")
	for i in range(26):
		await physics_frame
	check(hero.health == hero.max_health and wolf.position.x > 0, "Sidestep evades the complete dash")
	wolf.free()
	hero.position = Vector2.ZERO
	var tree = spawn(3, true, Vector2(180, 0), true)
	check(not tree.is_elite, "Boss cannot also be elite")
	attacks._begin(tree)
	hero.position = Vector2(0, 95)
	attacks._physics_process(1.1)
	check(hero.health == hero.max_health, "Leaving the thorn radius avoids damage")
	attacks._begin(tree)
	attacks._physics_process(1.1)
	check(game.enemies.get_child_count() == 3, "Thorn lord alternates with a two-spirit summon")
	attacks._begin(tree)
	attacks._physics_process(1.1)
	check(hero.health == hero.max_health - 11, "Thorns deal one hit at the marked position")
	attacks._begin(tree)
	tree.take_damage(tree.health)
	attacks._physics_process(1.1)
	check(attacks.attack == Threats.Attack.NONE and game.enemies.get_child_count() == 3, "Killing caster cancels pending summon")
	await process_frame
	for mob in game.enemies.get_children():
		mob.free()
	hero.position = Vector2.ZERO
	hero.invulnerable_time = 0.0
	var lord = spawn(11, true, Vector2(-207, 0))
	attacks._begin(lord)
	attacks._physics_process(1.1)
	check(attacks.orb_directions.size() == 8, "Eight radial projectiles")
	var hp: int = hero.health
	attacks._move_orbs(1.0)
	check(hero.health == hp - 10 and attacks.orb_directions.size() == 7, "Magic orb damage and consumption")
	attacks._move_orbs(2.0)
	check(attacks.orb_directions.is_empty(), "Bounded orb lifetime")
	lord.take_damage(ceili(lord.max_health * 0.7))
	check(lord.enraged, "Enrage at thirty percent")
	attacks._begin(lord)
	attacks._physics_process(1.0)
	check(lord.dash_left > 0 and lord.dash_velocity.x > 0, "Eclipse lord alternates with charge")
	lord.dash_left = 0.0
	attacks._begin(lord)
	attacks._physics_process(1.0)
	check(attacks.orb_directions.size() == 12, "Enraged volley has twelve projectiles")
	game.elapsed = 269.9
	game.next_boss_time = 285.0
	game.spawn_timer = 5.0
	game.shoot_timer = 5.0
	game._process(0.05)
	check(not game.blood_moon and lord.moon_speed == 1.0, "Moon inactive before 04:30")
	game._process(0.1)
	check(game.blood_moon and game.hud.moon_icon.visible and game.hud.banner_label.text.contains("붉은 달"), "Moon and visible announcement at 04:30")
	game._process(3.0)
	game._spawn_wave()
	var first = game.enemies.get_child(1)
	var second = game.enemies.get_child(2)
	check(lord.moon_speed == 1.1 and first.moon_speed == 1.1, "Moon buff applies once to existing and new enemies")
	check(is_equal_approx(first.position.angle_to(second.position), TAU / 6), "Surround wave is evenly spaced")
	game.elapsed = 284.95
	game._process(0.1)
	var final_boss = game.enemies.get_child(-1)
	check(final_boss.is_boss and final_boss.form == Bestiary.ECLIPSE_LORD, "Final eclipse lord at 04:45")
	game.queue_free()
	await process_frame
	var fresh = STAGE.instantiate()
	root.add_child(fresh)
	check(not fresh.blood_moon and not fresh.hud.moon_icon.visible and not fresh.threats.orb_time, "New run resets the final phase")
	fresh.queue_free()
	await process_frame
	paused = false
	print("PATTERNS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
