extends RefCounted
## One draft per run. Nothing in this class is written to the player's profile.

const WEAPON := "무기"
const MAGIC := "마법"
const GUARD := "생존"
const GROWTH := "성장"
const COLORS := {WEAPON: Color("ffc47d"), MAGIC: Color("c1b5ff"), GUARD: Color("87e8c1"), GROWTH: Color("88d9ff")}

# A missing limit denotes a unique power. Zero denotes a stacking bonus.
const CARDS := {
	"damage": {"kind": WEAPON, "title": "날카로운 힘", "body": "기본 공격 피해 +6", "limit": 0},
	"fire_rate": {"kind": WEAPON, "title": "빠른 주문", "body": "기본 공격 간격 16% 감소", "limit": 5},
	"pierce": {"kind": WEAPON, "title": "관통 사격", "body": "기본 공격이 적 1명 더 관통", "limit": 0},
	"echo": {"kind": WEAPON, "title": "달의 뒷면", "body": "반대편에도 기본 공격의 75% 피해"},
	"surge": {"kind": WEAPON, "title": "네 번째 새벽", "body": "기본 공격 4회마다 피해 2배"},
	"hunter": {"kind": WEAPON, "title": "거인 사냥꾼", "body": "정예와 보스에게 기본 공격 피해 +50%"},
	"aura": {"kind": MAGIC, "title": "달빛 결계", "body": "1.3초마다 주변에 피해 13", "limit": 0},
	"chain": {"kind": MAGIC, "title": "연쇄 번개", "body": "3초마다 최대 3명에게 번개 피해 24"},
	"burst": {"kind": MAGIC, "title": "별의 파편", "body": "보석 8개를 주울 때마다 8방향 발사"},
	"health": {"kind": GUARD, "title": "붉은 심장", "body": "최대 체력 +20, 체력 20 회복", "limit": 0},
	"ward": {"kind": GUARD, "title": "초승달 방패", "body": "피해 1회 차단 후 14초 만에 재충전"},
	"thorns": {"kind": GUARD, "title": "가시 갑옷", "body": "피해를 받으면 주변 적에게 32 반격"},
	"feast": {"kind": GUARD, "title": "생명의 수확", "body": "적 10명 처치마다 체력 5 회복"},
	"frost": {"kind": GUARD, "title": "서리 안개", "body": "5초마다 주변 적의 추적 속도 2초간 절반"},
	"speed": {"kind": GROWTH, "title": "민첩한 발걸음", "body": "이동 속도 +28", "limit": 4},
	"magnet": {"kind": GROWTH, "title": "흡혈 자석", "body": "경험치 보석 수집 반경 +42", "limit": 0},
	"wisdom": {"kind": GROWTH, "title": "달의 지혜", "body": "경험치 4를 모을 때마다 1 추가 획득"},
}

var ranks := {}
var offered := {}
var choices: Array[String] = []
var rerolls := 1


func rank(id: String) -> int:
	return ranks.get(id, 0)


func available(id: String) -> bool:
	if not CARDS.has(id):
		return false
	var limit: int = CARDS[id].get("limit", 1)
	return limit == 0 or rank(id) < limit


func acquire(id: String) -> bool:
	if not available(id):
		return false
	ranks[id] = rank(id) + 1
	return true


func draw() -> void:
	var fresh: Array[String] = []
	var repeats: Array[String] = []
	for id in CARDS:
		if available(id):
			if id in choices:
				repeats.append(id)
			else:
				fresh.append(id)
	# Prefer new cards, but still fill all slots late in very long runs.
	fresh.shuffle()
	repeats.shuffle()
	choices.clear()
	for attack in [true, false]:
		var pool: Array[String] = []
		for id in fresh + repeats:
			if (CARDS[id].kind in [WEAPON, MAGIC]) == attack:
				pool.append(id)
		_pick(pool, fresh, repeats)
	_pick(fresh + repeats, fresh, repeats)
	choices.shuffle()


func _pick(pool: Array[String], fresh: Array[String], repeats: Array[String]) -> void:
	# Random order breaks ties. A repeat is only used if its category has run out.
	var pick := pool[0]
	for id in pool:
		if id in repeats and pick in fresh:
			break
		if offered.get(id, 0) < offered.get(pick, 0):
			pick = id
	choices.append(pick)
	offered[pick] = offered.get(pick, 0) + 1
	fresh.erase(pick)
	repeats.erase(pick)


func can_reroll() -> bool:
	if rerolls == 0:
		return false
	var count := 0
	var attacks := 0
	for id in CARDS:
		if available(id) and id not in choices:
			count += 1
			if CARDS[id].kind in [WEAPON, MAGIC]:
				attacks += 1
	return count >= 3 and attacks > 0 and attacks < count


func reroll() -> bool:
	if not can_reroll():
		return false
	rerolls -= 1
	draw()
	return true


func description(id: String) -> String:
	if id == "aura" and rank(id) > 0:
		return "결계 반경 +15, 피해 %d → %d" % [8 + rank(id) * 5, 13 + rank(id) * 5]
	return CARDS[id].body


func summary() -> String:
	var titles := PackedStringArray()
	for id in ranks:
		var count := rank(id)
		titles.append(CARDS[id].title + (" ×%d" % count if count > 1 else ""))
	return "  ·  ".join(titles)
