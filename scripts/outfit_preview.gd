extends Control
## The fitting room plays the same idle, running and attack frames as combat.

const Wardrobe = preload("res://scripts/wardrobe.gd")
var actor := AnimatedSprite2D.new()
var tint := Color.WHITE


func setup(hero: int, skin: int, side: int) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(side, side)
	tint = Wardrobe.ACCENTS[skin]
	var sheet: Texture2D = load(Wardrobe.sheet_path(hero, skin))
	var frames := SpriteFrames.new()
	frames.add_animation(&"idle")
	frames.set_animation_speed(&"idle", 4.0)
	frames.add_animation(&"demo")
	frames.set_animation_speed(&"demo", 10.0)
	frames.set_animation_loop(&"demo", false)
	for index in 4:
		frames.add_frame(&"idle", Wardrobe.frame(sheet, 0, index))
	for index in 8:
		frames.add_frame(&"demo", Wardrobe.frame(sheet, 1, index % 4))
	for index in 4:
		frames.add_frame(&"demo", Wardrobe.frame(sheet, 2, index), 1.35)
	actor.sprite_frames = frames
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actor.scale = Vector2.ONE * (side / float(frames.get_frame_texture(&"idle", 0).get_height()))
	actor.position = Vector2.ONE * side * 0.5
	add_child(actor)
	actor.animation_finished.connect(_idle)
	_idle()


func _idle() -> void:
	actor.play(&"idle")


func demonstrate() -> void:
	actor.stop()
	actor.play(&"demo")


func _draw() -> void:
	var center := Vector2(size.x * 0.5, size.y * 0.89)
	draw_set_transform(center, 0, Vector2(1.0, 0.18))
	draw_circle(Vector2.ZERO, size.x * 0.42, Color(tint, 0.09))
	draw_arc(Vector2.ZERO, size.x * 0.42, 0, TAU, 48, Color(tint, 0.48), 2.0, true)
	draw_set_transform(Vector2.ZERO)
