extends AnimatedSprite2D

const CELL_SIZE := 64
const COLUMNS := 13
const ROWS := 21
const DIRECTIONS := {
	"up": 0,
	"left": 1,
	"down": 2,
	"right": 3,
}
const ACTION_ROWS := {
	"spellcast": 0,
	"thrust": 4,
	"walk": 8,
	"slash": 12,
	"shoot": 16,
	"hurt": 20,
}
const ACTION_FRAMES := {
	"spellcast": 7,
	"thrust": 8,
	"walk": 9,
	"slash": 6,
	"shoot": 13,
	"hurt": 6,
}

@export_file("*.png", "*.svg") var sheet_path := "res://assets/sprites/player/lpc/player_sheet.png"
@export_file("*.svg", "*.png") var fallback_path := "res://assets/sprites/player/human_fallback.svg"

var has_lpc_sheet := false
var facing := "down"


func configure(new_sheet_path := "", new_fallback_path := "") -> void:
	if new_sheet_path != "":
		sheet_path = new_sheet_path
	if new_fallback_path != "":
		fallback_path = new_fallback_path

	_build_sprite_frames()


func play_move(input_vector: Vector2) -> void:
	if input_vector.length_squared() > 0.0:
		_set_facing(input_vector)
		_play_animation("walk_%s" % facing)
	else:
		_play_animation("idle_%s" % facing)


func play_action(action: String, aim_direction: Vector2) -> void:
	_set_facing(aim_direction)
	_play_animation("%s_%s" % [action, facing])


func play_hurt() -> void:
	_play_animation("hurt_%s" % facing)


func play_death_pose() -> void:
	_play_animation("hurt_%s" % facing)


func _ready() -> void:
	_build_sprite_frames()


func _build_sprite_frames() -> void:
	var texture := _load_texture(sheet_path)
	has_lpc_sheet = _is_lpc_sheet(texture)

	if has_lpc_sheet:
		_build_lpc_frames(texture)
		return

	var fallback_texture := _load_texture(fallback_path)
	_build_fallback_frames(fallback_texture)


func _load_texture(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null

	var resource := load(path)
	if resource is Texture2D:
		return resource

	return null


func _is_lpc_sheet(texture: Texture2D) -> bool:
	if texture == null:
		return false

	return texture.get_width() >= COLUMNS * CELL_SIZE and texture.get_height() >= ROWS * CELL_SIZE


func _build_lpc_frames(texture: Texture2D) -> void:
	var frames := SpriteFrames.new()
	for direction in DIRECTIONS.keys():
		_add_lpc_animation(frames, "idle", direction, texture, ACTION_ROWS["walk"] + DIRECTIONS[direction], 1, 4.0)
		_add_lpc_animation(frames, "walk", direction, texture, ACTION_ROWS["walk"] + DIRECTIONS[direction], ACTION_FRAMES["walk"], 10.0)
		_add_lpc_animation(frames, "spellcast", direction, texture, ACTION_ROWS["spellcast"] + DIRECTIONS[direction], ACTION_FRAMES["spellcast"], 10.0, false)
		_add_lpc_animation(frames, "thrust", direction, texture, ACTION_ROWS["thrust"] + DIRECTIONS[direction], ACTION_FRAMES["thrust"], 10.0, false)
		_add_lpc_animation(frames, "slash", direction, texture, ACTION_ROWS["slash"] + DIRECTIONS[direction], ACTION_FRAMES["slash"], 10.0, false)
		_add_lpc_animation(frames, "shoot", direction, texture, ACTION_ROWS["shoot"] + DIRECTIONS[direction], ACTION_FRAMES["shoot"], 12.0, false)
		_add_lpc_animation(frames, "hurt", direction, texture, ACTION_ROWS["hurt"], ACTION_FRAMES["hurt"], 10.0, false)

	sprite_frames = frames
	_play_animation("idle_down")


func _add_lpc_animation(frames: SpriteFrames, action: String, direction: String, texture: Texture2D, row: int, count: int, speed: float, loop := true) -> void:
	var animation := "%s_%s" % [action, direction]
	frames.add_animation(animation)
	frames.set_animation_loop(animation, loop)
	frames.set_animation_speed(animation, speed)

	for index in range(count):
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(index * CELL_SIZE, row * CELL_SIZE, CELL_SIZE, CELL_SIZE)
		frames.add_frame(animation, atlas)


func _build_fallback_frames(texture: Texture2D) -> void:
	var frames := SpriteFrames.new()
	var fallback_actions := ["idle", "walk", "spellcast", "thrust", "slash", "shoot", "hurt"]
	for direction in DIRECTIONS.keys():
		for action in fallback_actions:
			var animation := "%s_%s" % [action, direction]
			frames.add_animation(animation)
			frames.set_animation_loop(animation, action == "idle" or action == "walk")
			frames.set_animation_speed(animation, 6.0)
			if texture != null:
				frames.add_frame(animation, texture)

	sprite_frames = frames
	_play_animation("idle_down")


func _play_animation(animation: String) -> void:
	if sprite_frames == null or not sprite_frames.has_animation(animation):
		return

	if self.animation != animation:
		play(animation)


func _set_facing(direction: Vector2) -> void:
	if direction.length_squared() == 0.0:
		return

	if absf(direction.x) > absf(direction.y):
		facing = "right" if direction.x > 0.0 else "left"
	else:
		facing = "down" if direction.y > 0.0 else "up"
