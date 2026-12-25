extends SceneTree
## Accelerated full-round simulation. Invulnerability isolates endurance from balance.

var game
var frames := 0
var peak_enemies := 0
var peak_pickups := 0
var seen_forms := {}
var boss_spawns := 0
var chapel := false
var long := false


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.save_records = false
	root.add_child(game)
	game.enemies.child_entered_tree.connect(_remember_enemy, CONNECT_DEFERRED)
	chapel = "--chapel" in OS.get_cmdline_user_args()
	long = "--long" in OS.get_cmdline_user_args()
	game.profile.long = long
	if chapel:
		game.profile.owned.chapel = true
		game.profile.chapel = true
		game.profile.owned.warden = true
		game.profile.owned.ice = true
		game.profile.skin = 1
		game.profile.owned.orbit = true
		game.profile.orbit = true
	# `--frost` / `--ember` play the newer stages; `--eclipse` uses the hardest difficulty.
	for key in ["frost", "ember"]:
		if "--" + key in OS.get_cmdline_user_args():
			game.profile.owned[key] = true
			game.profile.stage = game.Stages.by_key(key)
	if "--eclipse" in OS.get_cmdline_user_args():
		game.profile.tiers_open = 3
		game.profile.tier = 3
	# `--fate` / `--bare` play under a vow.
	for index in [1, 2]:
		if ["", "--fate", "--bare"][index] in OS.get_cmdline_user_args():
			game.profile.vow = index
	game.hud._choose(3 if chapel else 2)
	Engine.max_fps = 0
	process_frame.connect(_tick)


## Default: always the first card. With `--focus`: play like someone chasing an evolution,
## which measures whether a night is long enough to reach one.
func _pick_card() -> void:
	var cards: Array[String] = game.upgrades.choices
	var best := 0
	if "--focus" in OS.get_cmdline_user_args():
		var top := -1
		for i in cards.size():
			var value := _card_value(cards[i])
			if value > top:
				top = value
				best = i
	game._on_upgrade_selected(cards[best])


func _card_value(id: String) -> int:
	var draft = game.upgrades
	if draft.CARDS[id].kind == draft.EVOLVE:
		return 100
	if draft.Book.is_weapon(id):
		return 50 + draft.rank(id) * 5
	for weapon in draft.Book.WEAPONS:
		if draft.Book.WEAPONS[weapon].needs == id and draft.rank(weapon) > 0 and draft.rank(id) == 0:
			return 40
	return 0


func _expected_forms() -> int:
	var forms := {}
	for form in game.stage.waves + game.stage.bosses:
		forms[form] = true
	return forms.size()


func _remember_enemy(enemy: Node) -> void:
	# The game assigns the form just after adding the enemy to the scene.
	seen_forms[enemy.form] = true
	if enemy.is_boss:
		boss_spawns += 1


func _tick() -> void:
	frames += 1
	if game.state == "upgrade":
		_pick_card()
	if game.state == "chest":
		game._close_chest()
	if game.state == "playing":
		# `--mortal`: take damage, to see how long a simple player lasts.
		if not "--mortal" in OS.get_cmdline_user_args():
			game.player.invulnerable_time = 10.0
		# Default: run in a wide circle, which outruns most enemies (a floor for kills).
		# `--hold`: stand and fight with enemies converging (a ceiling for kills).
		var holding := "--hold" in OS.get_cmdline_user_args()
		game.joystick.direction = Vector2.ZERO if holding else Vector2.RIGHT.rotated(game.elapsed * 0.14)
		# `--loot`: walk to a boss chest as soon as one lies on the ground.
		if "--loot" in OS.get_cmdline_user_args():
			for drop in game.drops.get_children():
				if drop.kind == &"chest":
					game.joystick.direction = game.player.global_position.direction_to(drop.global_position)
	peak_enemies = maxi(peak_enemies, game.enemies.get_child_count())
	peak_pickups = maxi(peak_pickups, game.pickups.get_child_count())
	if frames % 3600 == 0:
		print("SOAK %.1fs, %d kills, level %d, health %d/%d" % [game.elapsed, game.kills, game.player.level, game.player.health, game.player.max_health])
	if game.game_over:
		print("SOAK COMPLETE: %.1fs, %d kills, level %d, peak enemies %d, peak pickups %d" % [game.elapsed, game.kills, game.player.level, peak_enemies, peak_pickups])
		print("SOAK CHESTS: %d opened, %d bosses killed" % [game.chests_opened, game.boss_kills])
		print("SOAK BUILD: ", game.upgrades.summary())
		print("SOAK MONSTERS: %d distinct forms, %d boss spawns" % [seen_forms.size(), boss_spawns])
		var within_limits: bool = peak_enemies <= game.MAX_ENEMIES and peak_pickups <= game.MAX_PICKUPS
		var all_monsters := seen_forms.size() == _expected_forms() and boss_spawns == (8 if long else 5)
		quit(0 if game.elapsed == (720.0 if long else 300.0) and within_limits and all_monsters else 1)
	elif frames > (46000 if long else 20000):
		push_error("Soak run did not finish")
		quit(1)
