extends RefCounted
## Each enemy level has its own movement cycle. All instances share the same frame resources.

const SHEETS := [
	preload("res://assets/sprites/enemies/dusk.png"),
	preload("res://assets/sprites/enemies/midnight.png"),
	preload("res://assets/sprites/enemies/eclipse.png"),
	preload("res://assets/sprites/enemies/abbey.png"),
]
const WAVE_NAMES := [
	"가시나무 정령", "잿빛 늑대", "안개 망령", "독버섯 거인", "그믐 박쥐",
	"해골 약탈자", "비취 거미", "빈 갑옷 기사", "붉은 송곳니", "달의 사제",
]
const BOSS_NAMES := ["가시숲의 군주", "월식의 군주"]
const WOLF := 1
const RED_FANG := 8
const THORN_LORD := 10
const ECLIPSE_LORD := 11
const BELL_KEEPER := 14
const FALLEN_ANGEL := 15
const CHAPEL_WAVES := [12, 5, 13, 7, 4, 12, 8, 13, 7, 9]
const WALK_SPEEDS := [7.0, 10.0, 5.0, 6.0, 9.0, 8.0, 10.0, 6.0, 8.0, 5.0, 5.0, 5.0, 9.0, 5.0, 5.0, 6.0]
const DRAW_SIZES := [68, 72, 65, 67, 69, 70, 68, 73, 76, 75, 71, 74, 57, 60, 62, 66]
const FOOT_HEIGHTS := [27, 21, 28, 29, 24, 29, 20, 30, 32, 32, 31, 33, 18, 26, 28, 28]
static var _cycles: Dictionary = {}


static func elite_chance(seconds: float) -> float:
	if seconds >= 240.0:
		return 0.10
	if seconds >= 180.0:
		return 0.06
	return 0.03 if seconds >= 60.0 else 0.0


static func form_for(level: int, boss: bool, chapel := false) -> int:
	if chapel:
		if boss:
			return FALLEN_ANGEL if level >= 9 else BELL_KEEPER
		return CHAPEL_WAVES[clampi(level - 1, 0, 9)]
	if boss:
		# Bosses spawn one level above the current wave (3, 5, 7, 9, 11).
		return WAVE_NAMES.size() + (1 if level >= 9 else 0)
	return clampi(level - 1, 0, WAVE_NAMES.size() - 1)


static func wave_name(level: int, chapel: bool) -> String:
	var index := form_for(level, false, chapel)
	if index >= 12:
		return "석상 가고일" if index == 12 else "촛불 망령"
	return WAVE_NAMES[index]


static func boss_name(level: int, chapel := false) -> String:
	if chapel:
		return "타락한 대천사" if level >= 9 else "종탑의 파수꾼"
	return BOSS_NAMES[form_for(level, true) - WAVE_NAMES.size()]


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
	var top := row * cell.y
	if form >= 12:
		var bounds := [0, 261, 562, 849, 1254]
		top = bounds[row]
		cell.y = bounds[row + 1] - top
	for column in range(4):
		var part := AtlasTexture.new()
		part.atlas = source
		part.region = Rect2(Vector2(column * cell.x, top), cell)
		part.filter_clip = true
		frames.add_frame(&"walk", part)
	_cycles[form] = frames
	return frames
