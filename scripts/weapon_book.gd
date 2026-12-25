extends RefCounted
## Every extra weapon: its five levels, its evolved form and what the evolution needs.
## The survivor's own attack is the first slot and is not listed here.

const MAX_LEVEL := 5
## Extra weapons a run can hold next to the survivor's own attack.
const SLOTS := 3

# Each stat lists levels 1 to 5. "evolved" replaces them once the weapon has evolved.
# "needs" is the support card that must be owned before the evolution is offered.
const WEAPONS := {
	"aura": {
		"title": "달빛 결계", "intro": "주변의 적에게 주기적으로 피해",
		"radius": [110.0, 125.0, 140.0, 155.0, 170.0], "damage": [13, 18, 23, 28, 33],
		"cooldown": [1.3, 1.3, 1.3, 1.3, 1.3],
		"steps": ["", "반경과 피해 증가", "반경과 피해 증가", "반경과 피해 증가", "반경과 피해 증가"],
		"evolution": "aura_x", "needs": "health",
		"evolved": {"title": "만월 성역", "body": "결계가 훨씬 넓어지고 더 자주, 더 강하게 울립니다",
			"radius": 215.0, "damage": 50, "cooldown": 0.9},
	},
	"chain": {
		"title": "연쇄 번개", "intro": "가까운 적들 사이를 튀는 번개",
		"jumps": [3, 3, 4, 4, 5], "damage": [24, 32, 32, 42, 52], "cooldown": [3.0, 3.0, 2.6, 2.6, 2.2],
		"steps": ["", "피해 증가", "한 번 더 튀고 더 자주 발동", "피해 증가", "한 번 더 튀고 더 자주 발동"],
		"evolution": "chain_x", "needs": "fire_rate",
		"evolved": {"title": "폭풍의 왕관", "body": "번개가 9명까지 튀고 훨씬 자주 내리칩니다",
			"jumps": 9, "damage": 72, "cooldown": 1.5},
	},
	"burst": {
		"title": "별의 파편", "intro": "보석을 모으면 사방으로 별을 발사",
		"count": [8, 8, 10, 10, 12], "damage": [16, 22, 22, 30, 30], "gems": [8, 8, 7, 7, 6],
		"pierce": [0, 0, 0, 0, 0],
		"steps": ["", "피해 증가", "별 2개 추가, 더 적은 보석으로 발동", "피해 증가", "별 2개 추가, 더 적은 보석으로 발동"],
		"evolution": "burst_x", "needs": "magnet",
		"evolved": {"title": "은하수", "body": "16방향으로 관통하는 별을 훨씬 자주 발사합니다",
			"count": 16, "damage": 44, "gems": 4, "pierce": 2},
	},
	"bramble": {
		"title": "가시 덩굴", "intro": "적의 발밑에서 가시밭이 솟아 계속 피해",
		"radius": [62.0, 62.0, 74.0, 74.0, 86.0], "damage": [9, 12, 12, 16, 20],
		"cooldown": [4.0, 4.0, 3.6, 3.6, 3.2], "count": [1, 1, 1, 1, 1], "chill": [0, 0, 0, 0, 0],
		"steps": ["", "피해 증가", "가시밭이 넓어지고 더 자주 발동", "피해 증가", "가시밭이 넓어지고 피해 증가"],
		"evolution": "bramble_x", "needs": "thorns",
		"evolved": {"title": "가시 군락", "body": "넓은 가시밭이 두 곳에 솟고 밟은 적을 느리게 합니다",
			"radius": 104.0, "damage": 30, "cooldown": 2.8, "count": 2, "chill": 1},
	},
	"meteor": {
		"title": "낙성", "intro": "잠시 뒤 떨어지는 별이 넓은 범위를 강타",
		"radius": [72.0, 72.0, 86.0, 86.0, 100.0], "damage": [40, 55, 55, 75, 95],
		"cooldown": [3.5, 3.5, 3.0, 3.0, 2.6], "count": [1, 1, 1, 2, 2],
		"steps": ["", "피해 증가", "범위가 넓어지고 더 자주 발동", "피해 증가, 별 2개", "범위와 피해 증가"],
		"evolution": "meteor_x", "needs": "damage",
		"evolved": {"title": "월식 낙하", "body": "거대한 별 4개가 한꺼번에 떨어집니다",
			"radius": 118.0, "damage": 150, "cooldown": 2.4, "count": 4},
	},
	"wisp": {
		"title": "반딧불", "intro": "적을 쫓아가 부딪히는 작은 빛",
		"count": [1, 2, 2, 3, 3], "damage": [14, 14, 20, 20, 28], "cooldown": [1.8, 1.8, 1.8, 1.8, 1.8],
		"steps": ["", "빛 1개 추가", "피해 증가", "빛 1개 추가", "피해 증가"],
		"evolution": "wisp_x", "needs": "speed",
		"evolved": {"title": "도깨비불", "body": "빛 6개가 더 자주 날아가 훨씬 큰 피해를 줍니다",
			"count": 6, "damage": 42, "cooldown": 1.2},
	},
	"lance": {
		"title": "서리 창", "intro": "가장 가까운 적 쪽으로 모든 적을 꿰뚫는 창을 던져 느리게 함",
		"damage": [22, 30, 30, 40, 50], "cooldown": [2.4, 2.4, 2.0, 2.0, 1.6], "count": [1, 1, 1, 1, 1],
		"width": [26.0, 26.0, 26.0, 26.0, 26.0],
		"steps": ["", "피해 증가", "더 자주 발동", "피해 증가", "피해 증가, 더 자주 발동"],
		"evolution": "lance_x", "needs": "frost",
		"evolved": {"title": "빙하 창", "body": "앞뒤로 굵은 창을 던져 훨씬 큰 피해를 줍니다",
			"damage": 92, "cooldown": 1.5, "count": 2, "width": 44.0},
	},
}


static func is_weapon(id: String) -> bool:
	return WEAPONS.has(id)


## The weapon an evolution card belongs to, or "" for any other card.
static func base_of(evolution: String) -> String:
	for id in WEAPONS:
		if WEAPONS[id].evolution == evolution:
			return id
	return ""


## One number for a weapon at a level from 1 to MAX_LEVEL, or for its evolved form.
static func stat(id: String, key: String, level: int, evolved := false):
	var data: Dictionary = WEAPONS[id]
	if evolved:
		return data.evolved[key]
	return data[key][clampi(level, 1, MAX_LEVEL) - 1]


## Card text for the level the player would reach by taking the card.
static func step_text(id: String, next_level: int) -> String:
	var data: Dictionary = WEAPONS[id]
	return data.intro if next_level <= 1 else data.steps[clampi(next_level, 2, MAX_LEVEL) - 1]
