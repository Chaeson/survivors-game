extends Node2D
## Feedback that makes hits land: damage numbers, kill bursts, camera shake and a hurt flash.
## Lives in the World so everything here freezes with the battle. Nothing changes gameplay.
## Numbers and the flash are drawn on the interface layer, above the forest shade that
## darkens the world, so they stay readable at night.

const FONT := preload("res://assets/fonts/NotoSansKR.ttf")
const MAX_NUMBERS := 48
const NUMBER_LIFE := 0.62
const NUMBER_RISE := 38.0
const NUMBER_SPREAD := 12.0
const NUMBER_SIZE := 22
const STRONG_NUMBER_SIZE := 30
const MAX_BURSTS := 20
const BURST_LIFE := 0.45
const SHAKE_PIXELS := 13.0
const SHAKE_DECAY := 2.6
const FLASH_ALPHA := 0.24
const FLASH_FADE := 0.32
const NUMBER_COLOR := Color("f4f1dc")
const STRONG_COLOR := Color("ffd166")
const OUTLINE := Color("07130f")
const BURST_COLOR := Color("bff5dc")
const BIG_BURST_COLOR := Color("ffcf7a")
const FLASH_COLOR := Color("ff3b3b")

var settings
var camera: Camera2D
var numbers: Array[Dictionary] = []
var bursts := 0
var trauma := 0.0
var _flash: ColorRect
var _surface: Control
var _flash_fade: Tween


func _ready() -> void:
	z_index = 50
	_surface = Control.new()
	_surface.name = "BattleFx"
	_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.draw.connect(_draw_numbers)
	_flash = ColorRect.new()
	_flash.color = Color(FLASH_COLOR, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.add_child(_flash)


## `layer` is the interface layer. The surface goes right above `over`, the forest shade.
func attach(game_settings, view: Camera2D, layer: CanvasLayer, over: Node) -> void:
	settings = game_settings
	camera = view
	layer.add_child(_surface)
	layer.move_child(_surface, over.get_index() + 1)
	_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _exit_tree() -> void:
	if is_instance_valid(_surface) and not _surface.is_inside_tree():
		_surface.free()


func _process(delta: float) -> void:
	if not numbers.is_empty():
		var alive: Array[Dictionary] = []
		for entry in numbers:
			var age: float = entry.age + delta
			if age < NUMBER_LIFE:
				alive.append({"at": entry.at, "text": entry.text, "strong": entry.strong, "age": age})
		numbers = alive
		_surface.queue_redraw()
	if trauma > 0.0:
		trauma = maxf(0.0, trauma - SHAKE_DECAY * delta)
		_move_camera()


func _move_camera() -> void:
	if camera == null:
		return
	# Squared so small knocks stay subtle and only big moments really move the view.
	var reach := SHAKE_PIXELS * trauma * trauma
	camera.offset = Vector2(randf_range(-reach, reach), randf_range(-reach, reach))


## Floating figure at a world position. `strong` marks empowered hits.
func number(at: Vector2, amount: int, strong := false) -> void:
	if amount <= 0:
		return
	if numbers.size() >= MAX_NUMBERS:
		numbers.pop_front()
	var drift := Vector2(randf_range(-NUMBER_SPREAD, NUMBER_SPREAD), randf_range(-6.0, 6.0))
	numbers.append({"at": at + drift, "text": str(amount), "strong": strong, "age": 0.0})
	_surface.queue_redraw()


func _draw_numbers() -> void:
	# World positions, drawn in screen space so the camera and its shake carry them along.
	var to_screen := get_viewport().get_canvas_transform()
	for entry in numbers:
		var progress: float = entry.age / NUMBER_LIFE
		var size := STRONG_NUMBER_SIZE if entry.strong else NUMBER_SIZE
		# Pop in large, settle, then fade over the last third.
		var pop := 1.0 + 0.35 * maxf(0.0, 1.0 - progress * 5.0)
		var alpha := 1.0 - smoothstep(0.66, 1.0, progress)
		var tint: Color = STRONG_COLOR if entry.strong else NUMBER_COLOR
		var point: Vector2 = to_screen * entry.at + Vector2.UP * NUMBER_RISE * ease(progress, 0.45)
		var points := roundi(size * pop)
		var width := FONT.get_string_size(entry.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
		point.x -= width * 0.5
		_surface.draw_string_outline(FONT, point, entry.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points, 5, Color(OUTLINE, alpha))
		_surface.draw_string(FONT, point, entry.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points, Color(tint, alpha))


## One-shot spray where an enemy fell. Skipped past the cap so a wiped screen stays cheap.
func burst(at: Vector2, big := false) -> bool:
	if bursts >= MAX_BURSTS and not big:
		return false
	var spray := CPUParticles2D.new()
	spray.position = to_local(at)
	spray.one_shot = true
	spray.explosiveness = 1.0
	spray.amount = 26 if big else 9
	spray.lifetime = BURST_LIFE * (1.5 if big else 1.0)
	spray.spread = 180.0
	spray.gravity = Vector2(0, 160)
	spray.initial_velocity_min = 70.0
	spray.initial_velocity_max = 260.0 if big else 170.0
	spray.damping_min = 180.0
	spray.damping_max = 260.0
	spray.scale_amount_min = 2.5
	spray.scale_amount_max = 7.0 if big else 4.5
	var fade := Gradient.new()
	var tint := BIG_BURST_COLOR if big else BURST_COLOR
	fade.set_color(0, tint)
	fade.set_color(1, Color(tint, 0.0))
	spray.color_ramp = fade
	add_child(spray)
	bursts += 1
	spray.finished.connect(_end_burst.bind(spray))
	spray.emitting = true
	return true


func _end_burst(spray: CPUParticles2D) -> void:
	bursts -= 1
	spray.queue_free()


## Adds camera trauma from 0 to 1. Ignored when the player turned shaking off.
func shake(strength: float) -> void:
	if settings != null and not settings.shake:
		return
	trauma = clampf(maxf(trauma, strength), 0.0, 1.0)


## Brief red wash over the screen when the player is hurt.
func flash() -> void:
	if _flash_fade != null and _flash_fade.is_valid():
		_flash_fade.kill()
	_flash.color.a = FLASH_ALPHA
	_flash_fade = create_tween()
	_flash_fade.tween_property(_flash, "color:a", 0.0, FLASH_FADE)


func flash_strength() -> float:
	return _flash.color.a


func stop() -> void:
	trauma = 0.0
	if camera != null:
		camera.offset = Vector2.ZERO
