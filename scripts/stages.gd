extends RefCounted
## Battlefields. Each one sets the scenery, which monsters arrive in which order,
## how strong they are and how many moon shards the run pays.
## `key` is the unlock in the profile ("" = always open). Monster numbers are
## forms from forest_bestiary.gd. The two newer fields recombine existing art.

const FOREST := 0
const CHAPEL := 1
const FROST := 2
const EMBER := 3
const STAGES := [
	{"title": "밤의 숲", "key": "", "ground": "forest", "props": "grove", "tint": Color.WHITE,
		"waves": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], "bosses": [10, 11],
		"health": 1.0, "speed": 1.0, "elite": 1.0, "bonus": 0.0, "music": &"forest",
		"note": "기본 전장"},
	{"title": "폐허의 성당", "key": "chapel", "ground": "cathedral", "props": "relics", "tint": Color.WHITE,
		"waves": [12, 5, 13, 7, 4, 12, 8, 13, 7, 9], "bosses": [14, 15],
		"health": 1.15, "speed": 1.06, "elite": 1.0, "bonus": 0.25, "music": &"chapel",
		"note": "강화된 적  ·  달 조각 +25%"},
	{"title": "서리 내린 숲", "key": "frost", "ground": "forest", "props": "grove", "tint": Color(0.70, 0.92, 1.28),
		"waves": [2, 1, 4, 0, 6, 3, 8, 5, 9, 7], "bosses": [10, 11],
		"health": 1.35, "speed": 0.94, "elite": 1.0, "bonus": 0.35, "music": &"forest",
		"note": "느리지만 단단한 적  ·  달 조각 +35%"},
	{"title": "붉은 폐허", "key": "ember", "ground": "cathedral", "props": "grove", "tint": Color(1.30, 0.74, 0.66),
		"waves": [12, 1, 13, 5, 8, 12, 7, 13, 9, 4], "bosses": [14, 11],
		"health": 1.2, "speed": 1.1, "elite": 2.0, "bonus": 0.5, "music": &"chapel",
		"note": "빠른 적, 정예 2배  ·  달 조각 +50%"},
]


static func of(index: int) -> Dictionary:
	return STAGES[clampi(index, 0, STAGES.size() - 1)]


## Stage index unlocked by a profile key, or -1.
static func by_key(key: String) -> int:
	for i in STAGES.size():
		if not key.is_empty() and STAGES[i].key == key:
			return i
	return -1
