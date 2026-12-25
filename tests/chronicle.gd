extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/chronicle.gd
## Lifetime totals, feats, the codex and the new permanent upgrades, on a disposable profile.
## Add `-- --screenshots` with a window to save build/screenshots/records-*.png.
const Chronicle = preload("res://scripts/chronicle.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Bestiary = preload("res://scripts/forest_bestiary.gd")
const Roster = preload("res://scripts/roster.gd")
const Stages = preload("res://scripts/stages.gd")
const Stage = preload("res://scenes/main.tscn")
var passed := 0
var failed := 0
var game
var hud
var screenshots := false


func _initialize() -> void:
	screenshots = "--screenshots" in OS.get_cmdline_user_args()
	_run.call_deferred()


func check(value: bool, label: String) -> void:
	if value:
		print("PASS: ", label)
		passed += 1
	else:
		push_error("FAIL: " + label)
		failed += 1


func press(id: String) -> void:
	var action = hud.overlay.find_child(id, true, false)
	check(action is Button and not action.disabled, "Button is available: " + id)
	if action is Button:
		action.pressed.emit()


func capture(label: String) -> void:
	await process_frame
	await process_frame
	var box: Rect2 = hud.overlay_box.get_global_rect()
	var screen := root.get_visible_rect()
	check(box.position.y >= 0 and box.end.x <= screen.end.x + 1 and box.end.y <= screen.end.y + 1, "Fits the screen: " + label)
	if screenshots:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/records-" + label + ".png")


func _model() -> void:
	var book := Chronicle.new()
	check(book.ready().is_empty() and book.value("kills") == 0 and book.value("seen") == 0, "A new record is empty")
	book.record({"won": false, "kills": 499, "seconds": 61, "hero": 0, "stage": 0, "level": 7, "bosses": 1, "chests": 1, "forms": [0, 1, 99, -3]})
	check(book.totals.runs == 1 and book.totals.wins == 0 and book.totals.kills == 499 and book.totals.top_level == 7, "A defeat still counts")
	check(book.seen.size() == 2 and book.hero_runs[0] == 1 and book.hero_wins[0] == 0, "Monsters met and the survivor are noted; unknown forms are ignored")
	check(book.ready().map(func(entry): return entry.key) == ["sweep_1"] and book.claim("kills_1") == 0, "An unfinished feat pays nothing")
	book.record({"won": true, "kills": 1, "hero": 4, "stage": 2, "tier": 1, "long": true, "level": 3})
	check(book.totals.top_level == 7 and book.totals.top_kills == 499 and book.totals.top_tier == 2, "Peaks keep the best run and the highest tier won")
	check(book.value("stages_won") == 1 and book.value("heroes_won") == 1 and book.totals.long_wins == 1, "Wins are noted per stage, survivor and night length")
	var keys := book.ready().map(func(entry): return entry.key)
	check(keys == ["kills_1", "wins_1", "long_1", "sweep_1", "tier_1"], "Finished feats wait for their reward " + str(keys))
	check(book.claim("kills_1") == 15 and book.claim("kills_1") == 0 and book.ready().size() == 4, "A feat pays once")
	var copy := Chronicle.new()
	copy.from_dict(book.to_dict())
	check(copy.to_dict() == book.to_dict(), "A record survives saving")
	copy.from_dict({"totals": {"kills": -5, "runs": "x"}, "seen": [1, 400], "claimed": ["nope", "wins_1"], "hero_runs": "bad", "stage_wins": [1, true]})
	check(copy.totals.kills == 0 and copy.seen.size() == 1 and copy.claimed.keys() == ["wins_1"] and copy.value("stages_won") == 1, "A damaged record is cleaned, not trusted")
	copy.from_dict(null)
	check(copy.totals.runs == 0 and copy.claimed.is_empty(), "A save without a record starts empty")
	var unique := {}
	var sound := true
	for entry in Chronicle.FEATS:
		unique[entry.key] = true
		sound = sound and entry.goal > 0 and entry.reward > 0 and not entry.title.is_empty() and entry.stat is String
		sound = sound and (entry.stat in ["seen", "stages_won", "heroes_won"] or book.totals.has(entry.stat))
	check(sound and unique.size() == Chronicle.FEATS.size(), "Every feat has a unique key, a goal, a reward and a known stat")
	check(Chronicle.feat("codex").goal == Bestiary.NAMES.size() and Chronicle.feat("heroes").goal == Roster.SURVIVORS.size()
		and Chronicle.feat("stages").goal == Stages.STAGES.size(), "Collection feats match the game's content")


func _profile() -> void:
	var file := "user://test-chronicle-%d.cfg" % Time.get_ticks_usec()
	var save := Profile.new()
	save.load_profile(file)
	check(save.settle(60, 30, false, {"hero": 1, "level": 4, "bosses": 2, "chests": 1, "forms": [0, 1, 2]}) == 30, "The run's reward is unchanged by the record")
	check(save.chronicle.totals.kills == 30 and save.chronicle.totals.bosses == 2 and save.chronicle.seen.size() == 3 and save.fresh.is_empty(), "A settled run is written to the record")
	var won: int = save.settle(300, 600, true, {"hero": 1, "level": 21})
	check(won == 340 and save.shards == 370, "Feats do not pay until claimed %d %d" % [won, save.shards])
	var fresh := save.fresh.map(func(entry): return entry.key)
	check(fresh == ["kills_1", "wins_1", "level_1", "sweep_1"], "The result knows which feats the run finished " + str(fresh))
	check(save.claim("wins_1") == 20 and save.shards == 390 and save.claim("wins_1") == 0 and save.claim("kills_3") == 0, "Claiming pays once, and only finished feats")
	var reopened := Profile.new()
	reopened.load_profile(file)
	check(reopened.shards == 390 and reopened.chronicle.claimed.has("wins_1") and reopened.chronicle.ready().size() == 3
		and reopened.chronicle.hero_wins[1] == 1, "The record and paid feats survive a restart")
	reopened.shards = 1000
	for key in ["haste", "wisdom", "greed", "luck"]:
		check(reopened.purchase(key) and reopened.ranks[key] == 1, "Permanent upgrade can be bought: " + key)
	check(reopened.settle(60, 30, false) == 31, "Each rank of the collector adds 4% moon shards")
	var old := ConfigFile.new()
	old.set_value("save", "version", 1)
	old.set_value("save", "profile", {"shards": 7, "best": 100.0, "ranks": {"power": 2}, "owned": {}})
	old.save(file)
	var legacy := Profile.new()
	legacy.load_profile(file)
	check(legacy.error.is_empty() and legacy.shards == 7 and legacy.ranks.power == 2 and legacy.ranks.haste == 0
		and legacy.chronicle.totals.runs == 0, "An older save opens with an empty record and no new ranks")
	DirAccess.remove_absolute(file)


func _live() -> void:
	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	hud = game.hud
	var profile = game.profile
	profile.ranks.haste = 5
	profile.ranks.luck = 5
	profile.ranks.wisdom = 5
	hud._choose(0)
	await process_frame
	check(is_equal_approx(game.fire_interval, 0.50 * 0.9), "Five ranks of haste shorten the attack interval by 10%")
	check(is_equal_approx(game.drops.luck, 1.5), "Five ranks of the guiding star raise item drops by 50%")
	var before: int = game.player.xp
	for i in 20:
		game._on_xp_collected(1)
	check(game.player.xp - before == 23 or game.player.level > 1, "Five ranks of wisdom turn 20 experience into 23")
	game._add_enemy(1, true, false, game.player.global_position + Vector2(300, 0))
	var boss = game.enemies.get_child(-1)
	var form: int = boss.form
	boss.take_damage(999999)
	await process_frame
	await process_frame
	check(game.boss_kills == 1 and game.forms_met.has(form), "The battle counts bosses and the monsters that appeared")
	game.kills = 500
	game.elapsed = 300.0
	game._finish_run(true)
	check(profile.chronicle.totals.bosses == 1 and profile.chronicle.seen.has(form) and profile.chronicle.hero_wins[0] == 1, "Finishing a run writes the record")
	var lines: Array = hud.overlay_box.get_children().filter(func(node): return node is Label and node.text.begins_with("업적 달성"))
	check(lines.size() == profile.fresh.size() and lines.size() >= 2, "The result screen names the feats just finished")
	await capture("result")
	game.queue_free()
	await process_frame
	paused = false

	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	hud = game.hud
	profile = game.profile
	profile.settle(300, 5200, true, {"hero": 2, "level": 36, "bosses": 6, "chests": 3, "forms": [0, 1, 2, 3, 4, 10, 11, 14, 17, 19, 22]})
	hud.lodge.lobby()
	var waiting: int = profile.chronicle.ready().size()
	check(waiting >= 5 and ("%d" % waiting) in hud.overlay.find_child("Tab4", true, false).text, "The lobby tab counts the rewards waiting")
	await capture("lobby")
	press("Tab0")
	check(hud.overlay.find_child("luck", true, false) != null and hud.overlay.find_child("power", true, false) != null, "All eight permanent upgrades are offered")
	await capture("growth")
	press("Tab4")
	var shards: int = profile.shards
	await capture("feats")
	press("Claim_kills_2")
	check(profile.shards == shards + 40 and hud.overlay.find_child("Claim_kills_2", true, false) == null, "Claiming a feat pays its moon shards once")
	check(profile.chronicle.ready().size() == waiting - 1, "The waiting count drops after a claim")
	press("View1")
	var met: Label = hud.overlay.find_child("Monster19", true, false).get_child(1)
	var unmet: Label = hud.overlay.find_child("Monster23", true, false).get_child(1)
	check(met.text == "겨울 사슴왕" and unmet.text == "？？？", "The codex names the monsters met and hides the rest")
	check(hud.overlay.find_child("Monster%d" % (Bestiary.NAMES.size() - 1), true, false) != null, "The codex lists every monster")
	await capture("codex")
	press("View2")
	var totals := ""
	for label in hud.overlay.find_child("Records", true, false).find_children("*", "Label", true, false):
		totals += label.text + "\n"
	check("5200마리" in totals and "달의 마도사" in totals and "1번 도전  ·  새벽 1번" in totals, "The totals show kills and each survivor's nights")
	await capture("totals")
	press("Lobby")
	game.queue_free()
	await process_frame


func _run() -> void:
	if screenshots:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	_model()
	_profile()
	await _live()
	print("CHRONICLE: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
