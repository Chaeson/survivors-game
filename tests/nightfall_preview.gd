extends SceneTree
## Short directed encounters, using live enemy physics and the game's warning and damage code.
const STAGE = preload("res://scenes/main.tscn")
const STARTS := [1, 76, 151, 219, 300, 377]
const OFFSETS := [Vector2(-185, -297), Vector2(170, -248), Vector2(215, 118), Vector2(-188, 264), Vector2(43, 326)]
var game
var caster
var tick := 0
var shot := -1
var record := false


func _initialize() -> void:
	seed(2204)
	record = "--record" in OS.get_cmdline_user_args()
	if record:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/nightfall-frames"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	process_frame.connect(_tick)


func _stage() -> void:
	if game != null:
		root.remove_child(game)
		game.queue_free()
	game = STAGE.instantiate()
	game.save_records = false
	root.add_child(game)
	game.hud._choose([1, 0, 2, 0, 1, 0][shot])
	game.shoot_timer = 1.7
	game.spawn_timer = 4.0
	game.elapsed = [36.0, 66.0, 124.0, 269.8, 277.0, 286.0][shot]
	game.next_boss_time = [45.0, 105.0, 165.0, 285.0, 285.0, 345.0][shot]
	game.threats.rest = 10.0
	if shot >= 4:
		game._update_blood_moon()
		game.banner_time = 0.0
	var level: int = [2, 3, 5, 9, 10, 10][shot]
	for i in range(OFFSETS.size()):
		game._add_enemy(maxi(1, level - i % 3), false, i == 3 and shot > 0, OFFSETS[i])
		var extra = game.enemies.get_child(-1)
		extra.speed *= 0.31
	if shot == 3:
		return
	var pos: Vector2 = [Vector2(-171, -60), Vector2(-60, -214), Vector2(28, -233), Vector2.ZERO, Vector2(-58, -220), Vector2(125, -190)][shot]
	game._add_enemy([2, 3, 5, 0, 9, 11][shot], shot > 0, false, pos)
	caster = game.enemies.get_child(-1)
	if shot == 2 or shot == 5:
		caster.special_count = 1
	if shot == 4:
		caster.take_damage(ceili(caster.max_health * 0.73))


func _tick() -> void:
	tick += 1
	if tick in STARTS:
		shot += 1
		_stage()
	var frame: int = tick - STARTS[shot]
	if frame == 8 and shot != 3:
		game.threats._begin(caster)
	if frame >= 17 and frame < 33 and shot != 2:
		game.joystick.direction = [Vector2.UP, Vector2.RIGHT, Vector2.ZERO, Vector2.LEFT, Vector2.LEFT, Vector2.LEFT][shot]
	else:
		game.joystick.direction = Vector2.ZERO
	await RenderingServer.frame_post_draw
	if record:
		var error := root.get_texture().get_image().save_jpg("res://build/nightfall-frames/%03d.jpg" % tick, 0.97)
		if error != OK:
			quit(1)
			return
	if tick in [23, 101, 120, 176, 200, 288, 323, 349, 399]:
		if root.get_texture().get_image().save_png("res://build/screenshots/night-%d.png" % tick) != OK:
			quit(1)
			return
	if tick >= 441:
		quit()
