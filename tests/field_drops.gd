extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/field_drops.gd
## Ground items, boss chests and survivor traits on the live scene.
## Add `-- --screenshots` with a window to save build/screenshots/drops*.png.
const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const Traits = preload("res://scripts/hero_traits.gd")
const Roster = preload("res://scripts/roster.gd")
const Drops = preload("res://scripts/field_drops.gd")
const STAGE = preload("res://scenes/main.tscn")
var passed := 0
var failed := 0
var game
var hero
var shots := false


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, label: String) -> void:
	if value:
		print("PASS: ", label)
		passed += 1
	else:
		push_error("FAIL: " + label)
		failed += 1


func frames(count: int) -> void:
	for i in count:
		await process_frame


func begin(index: int) -> void:
	if game != null:
		game.free()
		paused = false
	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	if index == 3:
		game.profile.owned.warden = true
	game.hud._choose(index)
	hero = game.player
	await frames(2)


func spawn(offset: Vector2, level := 1, boss := false, elite := false):
	game._add_enemy(level, boss, elite, hero.global_position + offset)
	var foe = game.enemies.get_child(-1)
	foe.set_physics_process(false)
	return foe


func snap(label: String) -> void:
	if shots:
		await frames(3)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/%s.png" % label)


func _items() -> void:
	var drops = game.drops
	check(drops.get_parent() == game.world and drops.luck == 1.0, "Drops live in the paused world")
	seed(7)
	var common := 0
	for i in 2000:
		common += int(drops.roll(Vector2(5000, 5000), false, false) != &"")
		for node in drops.get_children():
			node.free()
	await frames(1)
	for node in drops.get_children():
		node.free()
	check(common > 10 and common < 60, "Ordinary enemies rarely leave an item (%d of 2000)" % common)
	check(drops.roll(Vector2(5000, 5000), false, true) in Drops.ITEMS, "An elite always leaves an item")
	await frames(1)
	for i in 30:
		drops.roll(Vector2(5000, 5000 + i), false, true)
	await frames(1)
	check(drops.items() == Drops.MAX_ITEMS, "Items on the ground are capped")
	check(drops.roll(Vector2(5200, 5000), true, false) == &"chest", "A boss leaves a chest even at the cap")
	await frames(1)
	for node in drops.get_children():
		node.free()

	hero.health = 40
	drops.apply(&"heal")
	check(hero.health == 70 and game.sound.last_effect == &"heal", "The potion heals 30")
	hero.health = hero.max_health - 5
	drops.apply(&"heal")
	check(hero.health == hero.max_health, "Healing stops at full health")

	var near = spawn(Vector2(200, 0), 3)
	var far = spawn(Vector2(900, 0), 3)
	var before: int = near.health
	drops.apply(&"bomb")
	check(near.dead or near.health == before - (Drops.BOMB_BASE + Drops.BOMB_PER_LEVEL * 3), "The bomb hits enemies in range by their level")
	check(far.health == far.max_health and game.fx.trauma > 0.0, "The bomb spares distant enemies and shakes the screen")
	for foe in game.enemies.get_children():
		foe.free()

	game._on_enemy_died(hero.global_position + Vector2(1500, 0), 4)
	await frames(2)
	var gem = game.pickups.get_child(0)
	var start: float = gem.global_position.distance_to(hero.global_position)
	await frames(10)
	check(is_equal_approx(gem.global_position.distance_to(hero.global_position), start), "Distant gems stay put")
	drops.apply(&"magnet")
	await frames(10)
	check(gem.global_position.distance_to(hero.global_position) < start - 100.0, "The magnet pulls gems from anywhere")
	gem.free()

	drops.place(&"heal", hero.global_position + Vector2(0, -60))
	await frames(2)
	check(drops.get_child_count() == 1, "An item waits on the ground")
	await snap("drops")
	hero.health = 50
	drops.get_child(0).global_position = hero.global_position
	await physics_frame
	await physics_frame
	await frames(2)
	check(hero.health == 80 and drops.get_child_count() == 0, "Walking over an item uses it")


func _chests() -> void:
	var draft := RunUpgrades.new()
	check(draft.open_chest(1).size() == 1 and draft.ranks.size() == 1, "A chest grants one card to a fresh run")
	draft = RunUpgrades.new()
	draft.acquire("wisp")
	var levels := true
	for i in 4:
		levels = levels and draft.open_chest(1) == ["wisp"]
	check(levels and draft.rank("wisp") == 5, "A chest levels an owned weapon first")
	draft.acquire("speed")
	check(draft.open_chest(1) == ["wisp_x"] and draft.evolved("wisp"), "A ready evolution comes before anything else")

	var boss = spawn(Vector2(0, -90), 3, true)
	boss.take_damage(999999)
	await frames(3)
	check(game.drops.get_child_count() == 1 and game.drops.get_child(0).kind == &"chest", "A slain boss drops a chest")
	game.drops.get_child(0).global_position = hero.global_position
	await physics_frame
	await physics_frame
	await frames(2)
	var shown = game.hud.overlay.find_children("Reward*", "Label", true, false) if is_instance_valid(game.hud.overlay) else []
	check(game.state == "chest" and paused and shown.size() == 1 and game.upgrades.ranks.size() == 1, "Opening it pauses and shows one reward already applied")
	check(game.sound.last_effect in [&"card", &"chest"], "The chest is audible")
	await snap("drops-chest")
	game.hud.overlay.find_child("TakeChest", true, false).pressed.emit()
	check(game.state == "playing" and not paused and not is_instance_valid(game.hud.overlay), "Taking the reward resumes the fight")

	game._on_chest_found()
	game._close_chest()
	game._on_chest_found()
	shown = game.hud.overlay.find_children("Reward*", "Label", true, false)
	check(game.chests_opened == 3 and shown.size() == 3, "Every third chest holds three rewards")
	game._close_chest()

	# A chest picked up while a level-up is open waits its turn
	hero.add_xp(hero.xp_required)
	check(game.state == "upgrade", "A level-up opens first")
	game._on_chest_found()
	check(game.state == "upgrade" and game.pending_chests == 1, "A chest found meanwhile is queued")
	game._on_upgrade_selected(game.upgrades.choices[0])
	check(game.state == "chest" and game.pending_chests == 0, "The queued chest opens after the card")
	game._close_chest()
	check(game.state == "playing", "Then the fight resumes")


func _traits() -> void:
	check(Traits.TRAITS.size() == Roster.SURVIVORS.size() and "20%" in Traits.summary(0), "Each survivor has a trait")
	await begin(0)
	check(hero.damage_scale == Traits.GUARD_SCALE and game.spells.haste == 1.0, "The guardian takes less damage")
	hero.invulnerable_time = 0.0
	var before: int = hero.health
	hero.take_damage(10)
	check(hero.health == before - 8, "Ten damage becomes eight")
	hero.invulnerable_time = 0.0
	hero.take_damage(1)
	check(hero.health == before - 9, "A hit never drops below one damage")

	await begin(1)
	check(hero.damage_scale == 1.0 and game.drops.luck == 1.0, "The hunter has no defensive trait")
	seed(11)
	var crits := 0
	for i in 400:
		game._basic_shot(Vector2.RIGHT, &"magic", 10, false)
		crits += int(game.projectiles.get_child(-1).damage == 20)
		game.projectiles.get_child(-1).free()
	check(crits > 50 and crits < 115, "About one hunter shot in five is doubled (%d of 400)" % crits)

	await begin(2)
	check(game.spells.haste == Traits.HASTE, "The mage's weapons recharge faster")
	game.state = "upgrade"
	game._on_upgrade_selected("aura")
	game.spells.timers.clear()
	game.spells.tick(0.01)
	check(is_equal_approx(game.spells.timers.aura, 1.3 * Traits.HASTE), "Cooldowns are 12% shorter")
	var plain := 0
	for i in 200:
		game._basic_shot(Vector2.RIGHT, &"magic", 10, false)
		plain += int(game.projectiles.get_child(-1).damage == 10)
		game.projectiles.get_child(-1).free()
	check(plain == 200, "Other survivors never crit")

	await begin(3)
	check(game.drops.luck == Traits.LUCK, "The stalker finds twice as many items")
	seed(7)
	var found := 0
	for i in 2000:
		found += int(game.drops.roll(Vector2(5000, 5000), false, false) != &"")
		await_free()
	check(found > 35 and found < 95, "Doubled drop rate (%d of 2000)" % found)


func await_free() -> void:
	for node in game.drops.get_children():
		node.free()


func _run() -> void:
	shots = "--screenshots" in OS.get_cmdline_user_args()
	await begin(1)
	await _items()
	await _chests()
	await _traits()
	print("FIELD DROPS: %d passed, %d failed" % [passed, failed])
	game.free()
	quit(1 if failed else 0)
