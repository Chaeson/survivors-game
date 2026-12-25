extends SceneTree
## Run: godot --headless --path . --fixed-fps 60 --script tests/first_night.gd
## The first-night coaching: its order, when each line gives way, and that it shows once.
const FirstNight = preload("res://scripts/first_night.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Stage = preload("res://scenes/main.tscn")
var passed := 0
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, label: String) -> void:
	if value:
		print("PASS: ", label)
		passed += 1
	else:
		push_error("FAIL: " + label)
		failed += 1


func _model() -> void:
	var coach := FirstNight.new()
	check(coach.line() == FirstNight.LINES[0] and not coach.finished(), "Coaching opens with how to move")
	coach.tick(0.1, Vector2.ZERO, 0, 1)
	coach.tick(0.1, Vector2(100, 0), 0, 1)
	check(coach.step == 0, "A short step is not enough")
	coach.tick(0.1, Vector2(200, 0), 9, 5)
	check(coach.step == 1, "Walking far enough moves on, one line at a time")
	coach.tick(0.1, Vector2(200, 0), 2, 1)
	check(coach.step == 1, "The fighting line waits for the first kills")
	coach.tick(0.1, Vector2(200, 0), 3, 1)
	coach.tick(0.1, Vector2(200, 0), 3, 1)
	check(coach.step == 2, "The gem line waits for a level")
	coach.tick(0.1, Vector2(200, 0), 3, 2)
	check(coach.step == 3 and not coach.tick(1.0, Vector2(200, 0), 3, 2), "The last line stays for a while")
	check(coach.tick(FirstNight.LAST_LINE_SECONDS, Vector2(200, 0), 3, 2) and coach.finished() and coach.line().is_empty(), "Then the coaching ends")
	check(not coach.tick(1.0, Vector2.ZERO, 0, 1), "It reports its end once")


func _live() -> void:
	var game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.hud._choose(0)
	await process_frame
	await process_frame
	check(game.coach != null and game.hud.hint.text == FirstNight.LINES[0], "A first night shows the coaching in the hint line")
	game.coach.step = 3
	game.coach.linger = 0.0
	await process_frame
	await process_frame
	check(game.coach == null and game.profile.tutored and game.hud.hint.text != FirstNight.LINES[3], "Finishing it is remembered and the usual hint returns")
	game.queue_free()
	await process_frame
	var file := "user://test-first-night-%d.cfg" % Time.get_ticks_usec()
	var save := Profile.new()
	save.load_profile(file)
	check(not save.tutored, "A new save has not been coached")
	save.tutored = true
	save.settle(10, 0, false)
	var again := Profile.new()
	again.load_profile(file)
	check(again.tutored, "Coaching is not shown again after a restart")
	DirAccess.remove_absolute(file)
	game = Stage.instantiate()
	game.save_records = false
	root.add_child(game)
	game.profile.tutored = true
	game.hud._choose(0)
	await process_frame
	await process_frame
	check(game.coach == null and not game.hud.hint.text in FirstNight.LINES, "A coached player gets no coaching")
	game.queue_free()
	await process_frame


func _run() -> void:
	_model()
	await _live()
	print("FIRST NIGHT: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
