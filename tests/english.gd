extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/english.gd
## Walks the screens in English and fails on any Korean line left without a translation,
## and on any screen that no longer fits. `-- --screenshots` saves build/screenshots/en-*.png.
const Lang = preload("res://scripts/lang.gd")
const English = preload("res://scripts/lang_english.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const Chronicle = preload("res://scripts/chronicle.gd")
const Bestiary = preload("res://scripts/forest_bestiary.gd")
const Stage = preload("res://scenes/main.tscn")
## A screen whose content reaches the edge has been pushed wider than it should be.
const SIDE_MARGIN := 12
var passed := 0
var failed := 0
var game
var hud
var hangul := RegEx.create_from_string("[가-힣]")
var leftovers := {}


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, label: String) -> void:
	if value:
		print("PASS: ", label)
		passed += 1
	else:
		push_error("FAIL: " + label)
		failed += 1


## Every Label and Button on screen must read without Korean once translated.
func scan(label: String) -> void:
	await process_frame
	await process_frame
	for node in root.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree() or not (node is Label or node is Button):
			continue
		var shown: String = node.atr(node.text)
		if hangul.search(shown) != null and shown != "한국어" and not shown.ends_with("한국어"):
			leftovers[shown] = label
	if is_instance_valid(hud.overlay) and hud.overlay.is_visible_in_tree():
		var box: Rect2 = hud.overlay_box.get_global_rect()
		var screen := root.get_visible_rect()
		check(box.position.y >= 0 and box.end.x <= screen.end.x - SIDE_MARGIN and box.end.y <= screen.end.y + 1, "Fits in English: " + label)
	if "--screenshots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://build/screenshots/en-%s.png" % label)


func press(id: String) -> void:
	var action = hud.overlay.find_child(id, true, false)
	if action is Button and not action.disabled:
		action.pressed.emit()
	else:
		check(false, "Button is available: " + id)


func _tables() -> void:
	var words: Array = []
	for id in RunUpgrades.CARDS:
		words.append(RunUpgrades.CARDS[id].title)
		words.append(game.upgrades.description(id))
		words.append(game.upgrades.badge(id))
	for entry in Chronicle.FEATS:
		words.append(entry.title)
		words.append(entry.body)
	for form in Bestiary.NAMES.size():
		words.append(Bestiary.form_name(form))
	for stage in game.Stages.STAGES.size():
		for wave in range(1, 14):
			words.append(Bestiary.wave_name(wave, stage))
			words.append(Bestiary.boss_name(wave, stage))
	words.append_array(game.FirstNight.LINES)
	for text in words:
		var english := String(Lang.active._get_message(text, &""))
		if hangul.search(english) != null:
			leftovers[english] = "tables"


func _lobby() -> void:
	game.profile.shards = 5000
	game.profile.settle(300, 5200, true, {"hero": 2, "level": 36, "bosses": 6, "chests": 3, "forms": [0, 1, 2, 3, 19]})
	hud.lodge.lobby()
	await scan("lobby")
	for vow in 3:
		press("Vow")
		await scan("lobby-vow%d" % vow)
	press("Mode1")
	await scan("lobby-long")
	press("Mode0")
	for page in 5:
		press("Tab%d" % page)
		await scan("page%d" % page)
		if page == 4:
			press("Claim_kills_1")
			await scan("records-claimed")
			press("View1")
			await scan("records-codex")
			press("View2")
			await scan("records-totals")
		press("Lobby")
	press("Settings")
	await scan("settings")
	press("Privacy")
	await scan("privacy")


func _battle() -> void:
	game.queue_free()
	await process_frame
	paused = false
	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	Lang.apply("en")
	game.set_process(false)
	hud = game.hud
	hud._choose(0)
	await scan("battle")
	game.set_process(true)
	for i in 5:
		await process_frame
	await scan("battle-coach")
	game.set_process(false)
	hud.show_blood_moon()
	hud.update_hint(100.0, "")
	hud.update_run(100.0, 42, 4)
	hud.banner_label.text = "%s 출현" % Bestiary.boss_name(3, 0)
	await scan("battle-blood")
	for warning in ["늑대 돌진  ·  옆으로 피하세요", "방사형 마법탄  ·  빛줄기 사이로 이동하세요", "가시가 솟기 전에 원을 벗어나세요"]:
		hud.update_hint(100.0, warning)
		await scan("battle-warning")
	game.player.add_xp(game.player.xp_required)
	await scan("levelup")
	game._on_upgrade_selected(game.upgrades.choices[0])
	game.upgrade_panel.hide()
	game._on_chest_found()
	await scan("chest")
	game._close_chest()
	game.pause_game()
	await scan("pause")
	game.resume_game()
	game.kills = 600
	game.elapsed = 300.0
	game._finish_run(true)
	await scan("victory")
	game.queue_free()
	await process_frame
	paused = false
	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	Lang.apply("en")
	game.set_process(false)
	hud = game.hud
	hud._choose(1)
	game._finish_run(false)
	await scan("defeat")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.set_process(false)
	hud = game.hud
	Lang.apply("ko")
	check(Lang.active == null and hud.atr("설정") == "설정", "Korean shows the text as written")
	Lang.apply("en")
	check(Lang.active != null and hud.atr("설정") == "Settings", "English translates a plain line")
	check(hud.atr("달 조각 12개를 받았습니다.") == "Received 12 moon shards.", "A line with a number is translated")
	check(hud.atr("%s 출현" % "겨울 사슴왕") == "Winter Stag King appears", "A name inside a line is translated too")
	check(hud.atr("체력 80 / 100") == "Health 80 / 100" and hud.atr("진동     /     켜짐") == "Haptics     /     On", "Separators keep their spacing")
	check(hud.atr("첫 줄 없음\n설정") == "첫 줄 없음\nSettings" and Lang.misses.has("첫 줄 없음"), "An unknown line stays and is reported")
	Lang.misses.clear()
	var broken := 0
	for source in English.LINES:
		var a: Array = Lang.active.specifier.search_all(source).map(func(m): return m.get_string())
		var b: Array = Lang.active.specifier.search_all(English.LINES[source]).map(func(m): return m.get_string())
		broken += int(a != b)
	check(broken == 0, "Every English line keeps its numbers and names in the same order")
	_tables()
	await _lobby()
	await _battle()
	for text in Lang.misses:
		leftovers[text] = leftovers.get(text, "pieces")
	for text in leftovers:
		print("UNTRANSLATED [%s] %s" % [leftovers[text], text.replace("\n", "\\n")])
	check(leftovers.is_empty(), "No Korean is left on any English screen (%d left)" % leftovers.size())
	game.settings.next_language()
	check(game.settings.language == "ko" and Lang.active == null, "The settings button cycles the language")
	Lang.apply("ko")
	print("ENGLISH: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
