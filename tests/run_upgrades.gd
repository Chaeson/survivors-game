extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/run_upgrades.gd
## Draft rules and the run-only powers, checked against the live scene.
const RunUpgrades = preload("res://scripts/run_upgrades.gd")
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


func spawn(point: Vector2, elite := false):
	game._add_enemy(1, false, elite, point)
	return game.enemies.get_child(-1)


func take(id: String) -> void:
	game.state = "upgrade"
	game._on_upgrade_selected(id)


func _draft_rules() -> void:
	var draft := RunUpgrades.new()
	var seen := {}
	var mixed := true
	for turn in 40:
		draft.draw()
		var attacks := 0
		for id in draft.choices:
			seen[id] = true
			if RunUpgrades.CARDS[id].kind in RunUpgrades.ATTACK_KINDS:
				attacks += 1
		mixed = mixed and draft.choices.size() == 3 and attacks >= 1 and attacks <= 2
		mixed = mixed and draft.choices[0] != draft.choices[1] and draft.choices[1] != draft.choices[2] and draft.choices[0] != draft.choices[2]
	check(mixed, "Every draft offers three different cards with attack and support mixed")
	var evolutions := 0
	for id in RunUpgrades.CARDS:
		if RunUpgrades.CARDS[id].kind == RunUpgrades.EVOLVE:
			evolutions += 1
	check(seen.size() == RunUpgrades.CARDS.size() - evolutions, "Forty drafts surface every card except unearned evolutions")

	check(draft.acquire("ward") and not draft.available("ward") and not draft.acquire("ward"), "Unique powers are taken once")
	for i in 5:
		draft.acquire("fire_rate")
	check(draft.rank("fire_rate") == 5 and not draft.available("fire_rate"), "Limited cards stop at their cap")
	for i in 9:
		draft.acquire("damage")
	check(draft.available("damage") and not draft.available("missing"), "Stacking cards stay available and unknown ids are rejected")
	var held := true
	for turn in 20:
		draft.draw()
		held = held and "ward" not in draft.choices and "fire_rate" not in draft.choices
	check(held, "Exhausted cards leave the pool")

	draft.draw()
	var before := draft.choices.duplicate()
	check(draft.reroll() and not draft.reroll() and draft.rerolls == 0, "One reroll per run")
	var changed := false
	for id in draft.choices:
		changed = changed or id not in before
	check(changed, "A reroll brings in different cards")
	check("날카로운 힘 ×9" in draft.summary() and "초승달 방패" in draft.summary(), "Pause summary lists owned powers with ranks")


func _run() -> void:
	_draft_rules()

	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.hud._choose(1)
	# Exact damage is checked below, so the hunter's random double damage is switched off.
	game.hero = -1
	var hero = game.player
	var spells = game.spells
	await process_frame
	await process_frame

	# Guard powers
	take("ward")
	var health: int = hero.health
	hero.invulnerable_time = 0.0
	hero.take_damage(10)
	check(hero.health == health and not hero.ward_ready and hero.ward_cooldown == 14.0, "Crescent ward absorbs one hit")
	hero.invulnerable_time = 0.0
	hero.take_damage(10)
	check(hero.health == health - 10, "The next hit lands while the ward recharges")
	hero.ward_cooldown = 0.01
	await physics_frame
	await physics_frame
	check(hero.ward_ready, "Ward returns after its cooldown")
	hero.ward_ready = false

	take("thorns")
	var near = spawn(hero.global_position + Vector2(90, 0))
	var far = spawn(hero.global_position + Vector2(400, 0))
	near.set_physics_process(false)
	far.set_physics_process(false)
	near.max_health = 500
	near.health = 500
	far.health = 500
	hero.invulnerable_time = 0.0
	hero.take_damage(5)
	check(near.health == 468 and far.health == 500, "Thorn armor strikes back at nearby enemies only")

	take("frost")
	spells.frost_time = 0.0
	spells.tick(0.016)
	check(near.chill_time == 2.0 and far.chill_time == 0.0, "Frost mist chills enemies within reach")

	take("feast")
	hero.health = hero.max_health - 20
	for i in 9:
		spells.on_kill()
	var hungry: int = hero.health
	spells.on_kill()
	check(hero.health == hungry + 5, "Every tenth kill restores five health")

	# Magic and growth
	take("chain")
	var second = spawn(near.global_position + Vector2(100, 0))
	second.set_physics_process(false)
	second.health = 500
	near.health = 500
	check(spells.chain_lightning() and near.health == 476 and second.health == 476 and far.health == 500, "Chain lightning jumps between close enemies")

	take("wisdom")
	check(spells.collect_xp(3) == 3 and spells.collect_xp(3) == 4 and spells.collect_xp(8) == 10, "Wisdom adds one experience per four collected")
	take("burst")
	var gems: int = spells.collected_gems
	spells.collect_xp(1)
	check(spells.collected_gems == gems + 1, "Star shards count collected gems")

	# Weapon powers
	take("echo")
	take("surge")
	take("hunter")
	for shot in game.projectiles.get_children():
		shot.free()
	game.surge_count = 0
	var base: int = game.damage
	game._fire_at_nearest_enemy()
	var shots = game.projectiles.get_children()
	check(shots.size() == 2 and shots[0].damage == base and shots[1].damage == roundi(base * 0.75), "Echo fires a weaker shot behind")
	check(shots[0].direction.dot(shots[1].direction) < -0.99 and shots[0].hunter, "Echo flies the opposite way and carries the hunter mark")
	for i in 3:
		game._fire_at_nearest_enemy()
	check(game.projectiles.get_child(-2).damage == base * 2, "Every fourth attack is doubled")

	var elite = spawn(hero.global_position + Vector2(0, 300), true)
	elite.set_physics_process(false)
	elite.health = 500
	var full: int = elite.health
	var mark = game.projectiles.get_child(-2)
	mark.damage = 10
	mark._hit(elite)
	check(full - elite.health == 15, "Hunter adds half again against elites")

	take("damage")
	check(game.damage == base + 6 and game.state == "playing" and not paused, "Selecting a card resumes the run")
	game.pause_game()
	check(game.state == "paused" and paused, "Pause opens with the power summary")

	print("UPGRADES: %d passed, %d failed" % [passed, failed])
	game.free()
	quit(1 if failed else 0)
