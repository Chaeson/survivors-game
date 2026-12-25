extends RefCounted
## A vow changes how a night's level-ups work in exchange for more moon shards.
## It stacks with the difficulty tiers, which only make the monsters tougher.
## `chest_cards` is how many rewards every boss chest holds (0 = the usual rhythm).

const NONE := 0
const FATE := 1
const BARE := 2
const VOWS := [
	{"title": "맹세 없음", "short": "맹세", "note": "레벨업마다 세 장 중 하나를 고릅니다", "bonus": 0.0, "chest_cards": 0},
	{"title": "운명의 밤", "short": "운명", "note": "레벨업 강화를 무작위로 받습니다  ·  달 조각 +30%", "bonus": 0.3, "chest_cards": 0},
	{"title": "맨손의 밤", "short": "맨손", "note": "레벨업 강화 없음, 보스 상자에 강화 2개  ·  달 조각 +100%", "bonus": 1.0, "chest_cards": 2},
]
const LAST := 2


static func of(index: int) -> Dictionary:
	return VOWS[clampi(index, 0, LAST)]
