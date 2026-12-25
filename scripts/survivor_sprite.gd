extends "res://scripts/lpc_animated_sprite.gd"
## Generated 4x4 action atlases, with the existing LPC format kept as a fallback.

const Wardrobe = preload("res://scripts/wardrobe.gd")
## On-screen height of one sheet cell, and where the feet sit below the node.
const CELL_HEIGHT := 136.0
const FEET_Y := 48.0
var uses_action_atlas := false


func configure_survivor(sheet: int, custom_lpc_path: String, skin := 0) -> void:
	var path := Wardrobe.sheet_path(sheet, skin)
	configure(path if ResourceLoader.exists(path) else custom_lpc_path)


func _build_sprite_frames() -> void:
	uses_action_atlas = sheet_path.begins_with(Wardrobe.ROOT) and ResourceLoader.exists(sheet_path)
	if not uses_action_atlas:
		scale = Vector2.ONE * 1.3
		position.y = 0.0
		super._build_sprite_frames()
		return
	var texture: Texture2D = load(sheet_path)
	var poses: Array[AtlasTexture] = []
	for row in 4:
		for column in 4:
			poses.append(Wardrobe.frame(texture, row, column))
	var cell := poses[0].get_height()
	scale = Vector2.ONE * (CELL_HEIGHT / cell)
	position.y = FEET_Y - (cell * 0.5 - Wardrobe.FOOT_MARGIN) * scale.y
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames := SpriteFrames.new()
	for direction in DIRECTIONS.keys():
		_add_action(frames, poses, "idle_" + direction, 0, 4, 4.0, true)
		_add_action(frames, poses, "walk_" + direction, 1, 4, 9.0, true)
		for action in ["slash", "spellcast", "thrust", "shoot"]:
			_add_action(frames, poses, action + "_" + direction, 2, 4, 14.0, false)
		_add_action(frames, poses, "hurt_" + direction, 3, 1, 8.0, false)
		_add_action(frames, poses, "death_" + direction, 3, 4, 7.0, false)
	sprite_frames = frames
	_play_animation("idle_down")


func _add_action(frames: SpriteFrames, poses: Array[AtlasTexture], action: String, row: int, count: int, fps: float, loop: bool) -> void:
	frames.add_animation(action)
	frames.set_animation_speed(action, fps)
	frames.set_animation_loop(action, loop)
	for column in range(count):
		frames.add_frame(action, poses[row * 4 + column])


func _set_facing(direction: Vector2) -> void:
	super._set_facing(direction)
	if uses_action_atlas and absf(direction.x) > 0.1:
		flip_h = direction.x < 0.0


func play_death_pose() -> void:
	if uses_action_atlas:
		_play_animation("death_" + facing)
	else:
		super.play_death_pose()


func _play_animation(action: String) -> void:
	if sprite_frames == null or not sprite_frames.has_animation(action):
		return
	if animation != action:
		play(action)
	elif not is_playing() and not sprite_frames.get_animation_loop(action):
		frame = 0
		play(action)
