extends RefCounted
## Each enemy level has its own movement cycle. All instances share the same frame resources.

const SHEETS := [
	preload("res://assets/sprites/enemies/dusk.png"),
	preload("res://assets/sprites/enemies/midnight.png"),
	preload("res://assets/sprites/enemies/eclipse.png"),
	preload("res://assets/sprites/enemies/abbey.png"),
	preload("res://assets/sprites/enemies/frost.png"),
	preload("res://assets/sprites/enemies/ember.png"),
]
const WAVE_NAMES := [
	"가시나무 정령", "잿빛 늑대", "안개 망령", "독버섯 거인", "그믐 박쥐",
	"해골 약탈자", "비취 거미", "빈 갑옷 기사", "붉은 송곳니", "달의 사제",
]
const BOSS_NAMES := ["가시숲의 군주", "월식의 군주"]
const ABBEY_NAMES := ["석상 가고일", "촛불 망령", "종탑의 파수꾼", "타락한 대천사"]
const FROST_NAMES := ["서리뿔 토끼", "서리 트롤", "얼음 망령", "겨울 사슴왕"]
const EMBER_NAMES := ["불씨 임프", "그을린 해골병", "잿불 사냥개", "잿불 군주"]
## Indexed by form: a sheet is `form >> 2`, its row `form % 4`.
const NAMES := WAVE_NAMES + BOSS_NAMES + ABBEY_NAMES + FROST_NAMES + EMBER_NAMES
const Stages = preload("res://scripts/stages.gd")
## Bosses from this level on are the stage's second boss.
const LATE_BOSS_LEVEL := 9
const WOLF := 1
const RED_FANG := 8
const THORN_LORD := 10
const ECLIPSE_LORD := 11
const BELL_KEEPER := 14
const FALLEN_ANGEL := 15
const STAG_KING := 19
const CINDER_LORD := 23
const BOSS_FORMS := [THORN_LORD, ECLIPSE_LORD, BELL_KEEPER, FALLEN_ANGEL, STAG_KING, CINDER_LORD]
const WALK_SPEEDS := [7.0, 10.0, 5.0, 6.0, 9.0, 8.0, 10.0, 6.0, 8.0, 5.0, 5.0, 5.0, 9.0, 5.0, 5.0, 6.0,
	10.0, 6.0, 5.0, 6.0, 10.0, 7.0, 10.0, 5.0]
## On-screen height of one sheet cell. Sheets come out of tools/pack_sheet.gd,
## so the creature stands FOOT_MARGIN source pixels above the cell's bottom edge.
const DRAW_SIZES := [100, 110, 102, 103, 99, 113, 108, 109, 114, 103, 110, 107, 105, 90, 109, 94, 105, 130, 112, 108, 99, 112, 114, 94]
const FOOT_MARGIN := 10.0
static var _cycles: Dictionary = {}


static func elite_chance(seconds: float) -> float:
	if seconds >= 240.0:
		return 0.10
	if seconds >= 180.0:
		return 0.06
	return 0.03 if seconds >= 60.0 else 0.0


static func form_for(level: int, boss: bool, stage := 0) -> int:
	var field: Dictionary = Stages.of(stage)
	if boss:
		# Bosses spawn one level above the current wave.
		return field.bosses[1 if level >= LATE_BOSS_LEVEL else 0]
	return field.waves[clampi(level - 1, 0, field.waves.size() - 1)]


static func form_name(form: int) -> String:
	return NAMES[clampi(form, 0, NAMES.size() - 1)]


## Where the ground shadow sits below the sprite's centre.
static func foot_height(form: int) -> float:
	var cell := float(SHEETS[form >> 2].get_height()) / 4.0
	return DRAW_SIZES[form] * (0.5 - FOOT_MARGIN / cell)


static func wave_name(level: int, stage := 0) -> String:
	return form_name(form_for(level, false, stage))


static func boss_name(level: int, stage := 0) -> String:
	return form_name(form_for(level, true, stage))


## The first frame of a monster's walk, for the codex.
static func portrait(form: int) -> Texture2D:
	return frames_for(clampi(form, 0, NAMES.size() - 1)).get_frame_texture(&"walk", 0)


static func frames_for(form: int) -> SpriteFrames:
	if _cycles.has(form):
		return _cycles[form]
	var frames := SpriteFrames.new()
	frames.add_animation(&"walk")
	frames.set_animation_speed(&"walk", WALK_SPEEDS[form])
	frames.set_animation_loop(&"walk", true)
	var source: Texture2D = SHEETS[form >> 2]
	var cell := source.get_size() / 4.0
	var row := form % 4
	for column in range(4):
		var part := AtlasTexture.new()
		part.atlas = source
		part.region = Rect2(Vector2(column, row) * cell, cell)
		part.filter_clip = true
		frames.add_frame(&"walk", part)
	_cycles[form] = frames
	return frames
