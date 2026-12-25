extends RefCounted
## Difficulty tiers. Surviving to dawn on one opens the next.
## Multipliers apply to every enemy; `bonus` adds moon shards.

const PHASES := [
	{"title": "초승달", "health": 1.0, "speed": 1.0, "damage": 1.0, "bonus": 0.0, "note": "기본 난이도"},
	{"title": "반달", "health": 1.3, "speed": 1.05, "damage": 1.15, "bonus": 0.2, "note": "적 체력 +30%  ·  달 조각 +20%"},
	{"title": "보름달", "health": 1.7, "speed": 1.1, "damage": 1.3, "bonus": 0.45, "note": "적 체력 +70%  ·  달 조각 +45%"},
	{"title": "월식", "health": 2.2, "speed": 1.15, "damage": 1.5, "bonus": 0.8, "note": "적 체력 +120%  ·  달 조각 +80%"},
]
const LAST := 3


static func of(index: int) -> Dictionary:
	return PHASES[clampi(index, 0, LAST)]
