extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/arsenal.gd
## Weapon slots, levels, the four new weapons and every evolution, on the live scene.
## Add `-- --screenshots` with a window to save build/screenshots/arsenal.png.
const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const Book = preload("res://scripts/weapon_book.gd")
const Sound = preload("res://scripts/sound.gd")
const STAGE = preload("res://scenes/main.tscn")
var passed := 0
var failed := 0
var game
var hero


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


func spawn(offset: Vector2):
	game._add_enemy(1, false, false, hero.global_position + offset)
	var foe = game.enemies.get_child(-1)
	foe.set_physics_process(false)
	foe.max_health = 100000
	foe.health = 100000
	return foe


func take(id: String, times := 1) -> void:
	for i in times:
		game.state = "upgrade"
		game._on_upgrade_selected(id)


func clear_field() -> void:
	for node in game.enemies.get_children() + game.spells.get_children() + game.projectiles.get_children():
		node.free()


func _book() -> void:
	var sound_ids := Sound.EFFECTS.keys()
	var complete := true
	var needs := {}
	for id in Book.WEAPONS:
		var data: Dictionary = Book.WEAPONS[id]
		needs[data.needs] = true
		complete = complete and RunUpgrades.SUPPORT.has(data.needs) and data.steps.size() == Book.MAX_LEVEL
		for key in data.evolved:
			if key in ["title", "body"]:
				continue
			complete = complete and data.has(key) and data[key].size() == Book.MAX_LEVEL
			# Evolving must never be a step down from the last level.
			var top = data[key][-1]
			var final = data.evolved[key]
			complete = complete and (final <= top if key in ["cooldown", "gems"] else final >= top)
		complete = complete and RunUpgrades.CARDS[data.evolution].kind == RunUpgrades.EVOLVE
	check(complete, "Every weapon lists five levels and an evolution that is never weaker")
	check(needs.size() == Book.WEAPONS.size(), "Each evolution asks for a different support card")
	var voiced := true
	for id in ["bramble", "meteor", "wisp", "lance", "evolve"]:
		voiced = voiced and StringName(id) in sound_ids
	check(voiced, "New weapons and evolutions have sounds")


func _slots() -> void:
	var draft := RunUpgrades.new()
	check(draft.slots_text() == "무기 슬롯  1 / 4", "A run starts with the survivor's own attack in the first slot")
	for id in ["aura", "chain", "wisp"]:
		draft.acquire(id)
	check(draft.weapon_count() == Book.SLOTS and not draft.available("meteor") and not draft.acquire("lance"), "A fourth extra weapon is refused")
	check(draft.available("aura") and draft.badge("aura").ends_with("Lv. 2") and draft.badge("meteor").ends_with("새 무기"), "Owned weapons keep levelling")
	var clean := true
	for turn in 30:
		draft.draw()
		for id in draft.choices:
			clean = clean and (not Book.is_weapon(id) or draft.rank(id) > 0)
	check(clean, "With full slots only owned weapons are offered")
	for i in 9:
		draft.acquire("aura")
	check(draft.rank("aura") == Book.MAX_LEVEL and not draft.available("aura"), "Weapons stop at level five")
	check(draft.description("chain") == Book.WEAPONS.chain.steps[1], "Cards describe the next level")
	check(not draft.available("aura_x"), "A maxed weapon alone does not evolve")
	draft.acquire("health")
	check(draft.available("aura_x") and not draft.available("chain_x"), "Max level plus its support card unlocks the evolution")
	var always := true
	for turn in 10:
		draft.draw()
		always = always and "aura_x" in draft.choices and draft.choices.size() == 3
	check(always, "A ready evolution is always offered")
	check(draft.badge("aura_x") == "진화   ·   달빛 결계", "The evolution card names its weapon")
	check(draft.acquire("aura_x") and draft.evolved("aura") and not draft.available("aura_x"), "An evolution is taken once")
	check(draft.weapon_stat("aura", "radius") == 215.0 and draft.weapon_count() == Book.SLOTS, "Evolving upgrades the weapon without using a slot")
	check("만월 성역" in draft.summary() and not "달빛 결계" in draft.summary() and "연쇄 번개 Lv.1" in draft.summary(), "The pause summary shows levels and evolved names")


func _run() -> void:
	_book()
	_slots()

	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.hud._choose(1)
	hero = game.player
	var spells = game.spells
	await frames(2)

	# Aura and chain follow their levels
	var near = spawn(Vector2(105, 0))
	var mid = spawn(Vector2(150, 0))
	take("aura")
	spells._cast_aura()
	check(near.health == 100000 - 13 and mid.health == 100000, "Aura level one reaches only close enemies")
	take("aura", 3)
	spells._cast_aura()
	check(mid.health == 100000 - 28, "Aura grows and hits harder as it levels")
	clear_field()

	take("chain")
	var row = []
	for i in 6:
		row.append(spawn(Vector2(80 + i * 90, 0)))
	spells.chain_lightning()
	var struck := 0
	for foe in row:
		struck += int(foe.health < 100000)
	check(struck == 3 and row[0].health == 100000 - 24, "Chain lightning starts with three jumps")
	take("chain", 4)
	take("fire_rate")
	take("chain_x")
	for foe in row:
		foe.health = 100000
	spells.chain_lightning()
	struck = 0
	for foe in row:
		struck += int(foe.health == 100000 - 72)
	check(struck == 6 and game.upgrades.weapon_stat("chain", "cooldown") == 1.5, "The evolved storm strikes every enemy in reach")
	check(game.sound.last_effect == &"chain" and "폭풍의 왕관" in game.hud.banner_label.text, "Evolving is announced")
	clear_field()

	# Star shards: counted in gems, fired by the game
	take("burst")
	spells.collected_gems = 7
	check(not spells.take_burst(), "Stars wait for enough gems")
	spells.collect_xp(1)
	check(spells.take_burst() and spells.collected_gems == 0, "Eight gems release a volley")
	game._fire_burst()
	check(game.projectiles.get_child_count() == 8 and game.projectiles.get_child(0).damage == 16, "Level one fires eight stars")
	clear_field()

	# The slots are now full (aura, chain, burst), so the new weapons use a fresh run
	check(not game.upgrades.available("bramble"), "A full run cannot pick up a fourth weapon")
	game.free()
	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.hud._choose(1)
	hero = game.player
	spells = game.spells
	await frames(2)

	take("bramble")
	check(not spells._cast_bramble(), "Brambles wait for a target")
	var prey = spawn(Vector2(200, 0))
	var far = spawn(Vector2(900, 0))
	check(spells._cast_bramble() and spells.get_child_count() == 1, "Brambles sprout under an enemy in range")
	await frames(60)
	check(prey.health == 100000 - 9 * 3 and far.health == 100000, "A thorn patch bites every 0.4 seconds")
	await frames(100)
	check(spells.get_child_count() == 0, "The patch withers after its lifetime")
	clear_field()

	take("meteor")
	prey = spawn(Vector2(0, -220))
	var beside = spawn(Vector2(60, -220))
	far = spawn(Vector2(0, -420))
	far.dead = true
	beside.dead = true
	check(spells._cast_meteor(), "A star is called down on an enemy")
	beside.dead = false
	far.dead = false
	await frames(20)
	check(prey.health == 100000, "The star warns before it lands")
	await frames(20)
	check(prey.health == 100000 - 40 and beside.health == 100000 - 40 and far.health == 100000, "The impact hits everything in its circle")
	check(game.sound.last_effect == &"meteor", "The impact is audible")
	clear_field()

	take("wisp", 2)
	prey = spawn(Vector2(260, 40))
	check(spells._cast_wisp() and spells.get_child_count() == 2, "Level two releases two fireflies")
	await frames(120)
	check(prey.health == 100000 - 14 * 2 and spells.get_child_count() == 0, "Fireflies home in and burst on the enemy")
	clear_field()

	# Slots are full again (bramble, meteor, wisp); the lance gets its own check below
	check(game.upgrades.weapon_count() == Book.SLOTS, "Three extra weapons fill the slots")
	if "--screenshots" in OS.get_cmdline_user_args():
		for i in 7:
			spawn(Vector2.RIGHT.rotated(i * TAU / 7.0) * 190.0)
		spells._cast_bramble()
		spells._cast_meteor()
		spells._cast_wisp()
		await frames(26)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/arsenal.png")
		game.pending_levels.append(5)
		game._show_next_upgrade()
		await frames(3)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/arsenal-cards.png")
		game.upgrade_panel.hide()
		paused = false
		game.state = "playing"
	clear_field()

	game.free()
	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	game.hud._choose(1)
	hero = game.player
	spells = game.spells
	await frames(2)
	take("lance")
	var line = [spawn(Vector2(120, 0)), spawn(Vector2(300, 6)), spawn(Vector2(440, -8))]
	var behind = spawn(Vector2(-260, 0))
	var aside = spawn(Vector2(260, 140))
	check(spells._cast_lance(), "The lance is thrown at the nearest enemy")
	await frames(50)
	check(line[0].health == 100000 - 22 and line[1].health == 100000 - 22 and line[2].health == 100000 - 22, "One lance pierces the whole line once")
	check(line[1].chill_time > 0.0 and aside.health == 100000 and behind.health == 100000, "It chills what it hits and misses the rest")
	take("lance", 4)
	take("frost")
	take("lance_x")
	for foe in line + [behind]:
		foe.health = 100000
	spells._cast_lance()
	await frames(50)
	check(line[0].health == 100000 - 92 and behind.health == 100000 - 92, "The evolved lance flies both ways")

	# Timers drive everything during play
	clear_field()
	spawn(Vector2(180, 0))
	spells.timers.clear()
	spells.tick(0.016)
	var lances := 0
	for node in spells.get_children():
		lances += int(node.get_script() == preload("res://scripts/weapons/lance.gd"))
	check(lances == 2 and is_equal_approx(spells.timers.lance, 1.5), "Weapons fire on their own cooldowns")

	print("ARSENAL: %d passed, %d failed" % [passed, failed])
	game.free()
	quit(1 if failed else 0)
