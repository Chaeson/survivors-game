extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/expansion.gd
## Battlefields and difficulty tiers, plus the data-driven survivor roster: data, saves and the live scene.
## Add `-- --screenshots` with a window to save build/screenshots/stage-*.png.
const Stages = preload("res://scripts/stages.gd")
const Phases = preload("res://scripts/moon_phases.gd")
const Roster = preload("res://scripts/roster.gd")
const Traits = preload("res://scripts/hero_traits.gd")
const Bestiary = preload("res://scripts/forest_bestiary.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const STAGE = preload("res://scenes/main.tscn")
const Wardrobe = preload("res://scripts/wardrobe.gd")
const BOSS_FORMS := Bestiary.BOSS_FORMS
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


func begin(hero: int, prepare := Callable()) -> void:
	if game != null:
		game.free()
		paused = false
	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	if prepare.is_valid():
		prepare.call(game.profile)
	if hero >= 0:
		game.hud._choose(hero)
	await process_frame
	await process_frame


func foe(level := 1, boss := false):
	game._add_enemy(level, boss, false, game.player.global_position + Vector2(400, 0))
	var enemy = game.enemies.get_child(-1)
	enemy.set_physics_process(false)
	return enemy


func _data() -> void:
	var sound := true
	var blank := Profile.new()
	for field in Stages.STAGES:
		sound = sound and field.waves.size() == 10 and field.bosses.size() == 2
		for form in field.waves:
			sound = sound and form >= 0 and form < Bestiary.NAMES.size() and not form in BOSS_FORMS
		for form in field.bosses:
			sound = sound and form in BOSS_FORMS
		sound = sound and (field.key.is_empty() or (blank.owned.has(field.key) and Profile.UNLOCKS.has(field.key)))
	check(sound and Stages.STAGES.size() == 4, "Four stages list ten waves, two bosses and a purchasable key")
	check(Bestiary.wave_name(1, Stages.FROST) == "서리뿔 토끼" and Bestiary.wave_name(1, Stages.EMBER) == "불씨 임프" and Bestiary.wave_name(1, Stages.CHAPEL) == "석상 가고일", "Each stage orders its monsters")
	check(Bestiary.boss_name(4, Stages.EMBER) == "종탑의 파수꾼" and Bestiary.boss_name(10, Stages.EMBER) == "잿불 군주" and Bestiary.boss_name(10, Stages.FROST) == "겨울 사슴왕", "The newer stages end with their own boss")
	check(Bestiary.DRAW_SIZES.size() == Bestiary.NAMES.size() and Bestiary.WALK_SPEEDS.size() == Bestiary.NAMES.size() and Bestiary.SHEETS.size() * 4 == Bestiary.NAMES.size(), "Every monster has a name, a size, a pace and a sheet row")
	check(Bestiary.wave_name(3, Stages.FOREST) == "안개 망령" and Bestiary.boss_name(3) == "가시숲의 군주" and Bestiary.boss_name(10, Stages.CHAPEL) == "타락한 대천사", "Forest and chapel are unchanged")
	var rising := true
	for i in range(1, Phases.PHASES.size()):
		for key in ["health", "speed", "damage", "bonus"]:
			rising = rising and Phases.PHASES[i][key] > Phases.PHASES[i - 1][key]
	check(rising and Phases.PHASES.size() == 4, "Each difficulty is harder and pays more than the last")
	var cast := true
	for i in Roster.SURVIVORS.size():
		var survivor: Dictionary = Roster.SURVIVORS[i]
		cast = cast and survivor.sheet >= 0 and survivor.sheet < Wardrobe.HEROES.size() and survivor.weapon >= 0 and survivor.weapon <= 3 and not Traits.body(i).is_empty()
		cast = cast and (survivor.key.is_empty() or (blank.owned.has(survivor.key) and Profile.UNLOCKS.has(survivor.key)))
	var sheets := {}
	for survivor in Roster.SURVIVORS:
		sheets[survivor.sheet] = survivor.tint == Color.WHITE
	check(cast and Roster.SURVIVORS.size() == Traits.TRAITS.size(), "Every survivor has a sheet, a trait and an unlock")
	check(sheets.size() == Roster.SURVIVORS.size() and not false in sheets.values(), "No survivor is a recolour of another one's sheet")


func _saves() -> void:
	var file := "user://expansion_test.cfg"
	DirAccess.remove_absolute(file)
	var save := Profile.new()
	save.load_profile(file)
	check(save.stage == Stages.FOREST and not save.equip("stage", Stages.FROST) and save.stage == Stages.FOREST, "A locked stage cannot be selected")
	save.shards = 1000
	check(save.purchase("frost") and save.stage == Stages.FROST and not save.chapel, "Buying a stage selects it")
	check(save.settle(60, 0, false) == 27, "The frost forest pays 35% more")
	check(save.purchase("chapel") and save.chapel and save.equip("stage", Stages.FROST) and save.stage == Stages.FROST, "Owned stages can be switched")
	check(not save.equip("tier", 1) and save.tier == 0 and save.tiers_open == 0, "Harder difficulties start locked")
	save.settle(300, 0, true)
	check(save.tiers_open == 1 and save.equip("tier", 1) and not save.equip("tier", 2), "Surviving to dawn opens the next difficulty")
	check(save.settle(60, 0, false) == 31 and save.tiers_open == 1, "Stage and difficulty bonuses add up, and a defeat opens nothing")
	save.settle(300, 0, true)
	save.equip("tier", 2)
	save.settle(300, 0, true)
	save.equip("tier", 3)
	save.settle(300, 0, true)
	check(save.tiers_open == Phases.LAST and save.tier == Phases.LAST, "The eclipse is the last difficulty")
	var reopened := Profile.new()
	reopened.load_profile(file)
	check(reopened.stage == Stages.FROST and reopened.tier == 3 and reopened.tiers_open == 3 and reopened.owned.frost, "Stage and difficulty survive a restart")
	DirAccess.remove_absolute(file)

	# A save written before stages were numbered
	var old := ConfigFile.new()
	old.set_value("save", "version", 1)
	old.set_value("save", "profile", {"shards": 5, "best": 120.0, "ranks": {}, "owned": {"chapel": true}, "skin": 0,
		"chapel": true, "orbit": false, "serial": 2})
	old.save(file)
	var legacy := Profile.new()
	legacy.load_profile(file)
	check(legacy.error.is_empty() and legacy.stage == Stages.CHAPEL and legacy.chapel and legacy.tier == 0 and not legacy.owned.frost, "Older saves keep their chapel selection")
	DirAccess.remove_absolute(file)


func _stages_live() -> void:
	await begin(1)
	var plain = foe(3)
	check(plain.max_health == 38 and plain.contact_damage == 7 and game.rules.health == 1.0, "The forest on the first difficulty is unchanged")
	var base_speed: float = plain.speed

	await begin(1, func(profile): profile.owned.frost = true; profile.stage = Stages.FROST)
	var ground: Sprite2D = game.get_node("World/ForestFloor/Ground")
	check(game.stage.title == "서리 내린 숲" and ground.texture.resource_path.ends_with("frost_floor.png") and game.get_node("World/ForestFloor").props.resource_path.ends_with("frost_props.png"), "The frost forest has its own ground and scenery")
	var cold = foe(3)
	check(cold.form == 1 and cold.max_health == ceili(38 * 1.35) and is_equal_approx(cold.speed, base_speed * 0.94), "Its monsters are tougher and slower")
	game.hud.update_run(0.0, 0, 1)
	check("서리뿔 토끼" in game.hud.wave_label.text and game.sound.track == &"forest", "The HUD names the stage's first wave")
	await _snap("stage-frost")

	await begin(1, func(profile): profile.owned.ember = true; profile.stage = Stages.EMBER; profile.tiers_open = 2; profile.tier = 2)
	var hot = foe(3)
	check(hot.form == 21 and hot.max_health == ceili(38 * 1.2 * 1.7) and hot.contact_damage == ceili(7 * 1.3), "Difficulty multiplies health and damage on top of the stage")
	check(is_equal_approx(hot.speed, base_speed * 1.1 * 1.1) and game.stage.elite == 2.0 and game.sound.track == &"chapel", "The red ruins are fast and full of elites")
	var boss = foe(4, true)
	check(boss.form == 14 and boss.is_boss, "Its first boss comes from the chapel")
	await _snap("stage-ember")
	game.kills = 0
	game.elapsed = 300.0
	game._finish_run(true)
	check(game.profile.tiers_open == 3 and game.profile.shards == 140 + floori(140 * 0.95), "Winning pays both bonuses and opens the eclipse")


func _roster_live() -> void:
	await begin(3)
	check(game.state == "menu" and is_instance_valid(game.hud.overlay), "A locked survivor opens the shop instead of a run")
	var expected := [[30, 0.50, 1, 140], [14, 0.55, 1, 100], [9, 0.85, 3, 100], [17, 0.96, 1, 100], [46, 0.85, 1, 120], [10, 0.80, 2, 100]]
	var weapons := [0, 1, 2, 3, 0, 3]
	var same := true
	var pictures := {}
	for index in expected.size():
		await begin(index, func(profile): profile.owned.warden = true; profile.owned.pilgrim = true; profile.owned.dancer = true)
		var stats: Array = expected[index]
		same = same and game.state == "playing" and game.hero == index and game.damage == stats[0]
		same = same and game.fire_interval == stats[1] and game.shot_count == stats[2] and game.player.max_health == stats[3]
		same = same and game.player.weapon_type == weapons[index] and game.player.visual.modulate == Color.WHITE
		same = same and game.player.visual.sheet_path.ends_with(Wardrobe.HEROES[index] + ".png")
		game._basic_shot(Vector2.RIGHT, game.player.weapon_projectile_style(), 1, false)
		pictures[game.projectiles.get_child(-1).art.texture] = true
	check(same, "Each survivor starts with its own numbers, attack and sheet")
	check(pictures.size() == Roster.SURVIVORS.size(), "No two survivors share an attack picture")
	await begin(Traits.PILGRIM, func(profile): profile.owned.pilgrim = true)
	check(is_equal_approx(Traits.zeal(100, 100), 1.0) and is_equal_approx(Traits.zeal(50, 100), 1.3) and is_equal_approx(Traits.zeal(0, 100), 1.6) and is_equal_approx(Traits.zeal(5, 0), 1.0), "The pilgrim hits harder the more health is lost")
	var walk: float = game.player.move_speed
	await begin(Traits.DANCER, func(profile): profile.owned.dancer = true)
	check(is_equal_approx(game.player.move_speed, walk * Traits.SWIFT), "The dancer moves faster")


func _lobby() -> void:
	await begin(-1)
	var hud = game.hud
	check(hud.overlay.find_child("Character5", true, false) != null and hud.overlay.find_child("Character6", true, false) == null and hud.overlay.find_child("Tier", true, false).text.begins_with("초승달"), "The lobby lists the survivors and the difficulty")
	hud.overlay.find_child("Tier", true, false).pressed.emit()
	check(game.profile.tier == 0 and "반달" in hud.lodge.note, "A locked difficulty explains how to open it")
	game.profile.tiers_open = 2
	hud.overlay.find_child("Tier", true, false).pressed.emit()
	check(game.profile.tier == 1 and hud.overlay.find_child("Tier", true, false).text.begins_with("반달"), "The button steps to the next opened difficulty")
	hud.overlay.find_child("Tier", true, false).pressed.emit()
	hud.overlay.find_child("Tier", true, false).pressed.emit()
	check(game.profile.tier == 0, "After the hardest opened one it wraps around")
	game.profile.shards = 500
	hud.lodge.open(3)
	hud.overlay.find_child("Stage2", true, false).pressed.emit()
	hud.overlay.find_child("Confirm", true, false).pressed.emit()
	check(game.profile.stage == Stages.FROST and hud.overlay.find_child("Stage2", true, false).disabled, "A stage can be bought and is selected")
	hud.overlay.find_child("Stage0", true, false).pressed.emit()
	check(game.profile.stage == Stages.FOREST, "Stages switch from the stage page")
	hud.lodge.open(1)
	hud.overlay.find_child("warden", true, false).pressed.emit()
	hud.overlay.find_child("Confirm", true, false).pressed.emit()
	check(game.profile.owned.warden and hud.overlay.find_child("SelectWarden", true, false) != null, "A survivor can be bought in the shop")
	hud.overlay.find_child("SelectWarden", true, false).pressed.emit()
	check(game.state == "playing" and game.hero == Traits.STALKER, "And starts a run from there")


func _snap(label: String) -> void:
	if "--screenshots" in OS.get_cmdline_user_args():
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/%s.png" % label)


func _run() -> void:
	_data()
	_saves()
	await _stages_live()
	await _roster_live()
	await _lobby()
	print("EXPANSION: %d passed, %d failed" % [passed, failed])
	game.free()
	quit(1 if failed else 0)
