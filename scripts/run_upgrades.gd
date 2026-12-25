extends RefCounted
## One draft per run. Nothing in this class is written to the player's profile.

const Book = preload("res://scripts/weapon_book.gd")
## WEAPON cards sharpen the survivor's own attack. MAGIC cards are the extra weapons
## that fill slots and level up. EVOLVE cards are their final forms.
const WEAPON := "기본 공격"
const MAGIC := "무기"
const EVOLVE := "진화"
const GUARD := "생존"
const GROWTH := "성장"
const ATTACK_KINDS := [WEAPON, MAGIC, EVOLVE]
const COLORS := {WEAPON: Color("ffc47d"), MAGIC: Color("c1b5ff"), EVOLVE: Color("ffe08a"),
	GUARD: Color("87e8c1"), GROWTH: Color("88d9ff")}

# A missing limit denotes a unique power. Zero denotes a stacking bonus.
const SUPPORT := {
	"damage": {"kind": WEAPON, "title": "날카로운 힘", "body": "기본 공격 피해 +6", "limit": 0},
	"fire_rate": {"kind": WEAPON, "title": "빠른 주문", "body": "기본 공격 간격 16% 감소", "limit": 5},
	"pierce": {"kind": WEAPON, "title": "관통 사격", "body": "기본 공격이 적 1명 더 관통", "limit": 0},
	"echo": {"kind": WEAPON, "title": "달의 뒷면", "body": "반대편에도 기본 공격의 75% 피해"},
	"surge": {"kind": WEAPON, "title": "네 번째 새벽", "body": "기본 공격 4회마다 피해 2배"},
	"hunter": {"kind": WEAPON, "title": "거인 사냥꾼", "body": "정예와 보스에게 기본 공격 피해 +50%"},
	"health": {"kind": GUARD, "title": "붉은 심장", "body": "최대 체력 +20, 체력 20 회복", "limit": 0},
	"ward": {"kind": GUARD, "title": "초승달 방패", "body": "피해 1회 차단 후 14초 만에 재충전"},
	"thorns": {"kind": GUARD, "title": "가시 갑옷", "body": "피해를 받으면 주변 적에게 32 반격"},
	"feast": {"kind": GUARD, "title": "생명의 수확", "body": "적 10명 처치마다 체력 5 회복"},
	"frost": {"kind": GUARD, "title": "서리 안개", "body": "5초마다 주변 적의 추적 속도 2초간 절반"},
	"speed": {"kind": GROWTH, "title": "민첩한 발걸음", "body": "이동 속도 +28", "limit": 4},
	"magnet": {"kind": GROWTH, "title": "흡혈 자석", "body": "경험치 보석 수집 반경 +42", "limit": 0},
	"wisdom": {"kind": GROWTH, "title": "달의 지혜", "body": "경험치 4를 모을 때마다 1 추가 획득"},
}
## Support cards plus one card per weapon and one per evolution, built from the weapon book.
static var CARDS := _build_cards()

var ranks := {}
var offered := {}
var choices: Array[String] = []
var rerolls := 1


static func _build_cards() -> Dictionary:
	var cards := SUPPORT.duplicate(true)
	for id in Book.WEAPONS:
		var data: Dictionary = Book.WEAPONS[id]
		cards[id] = {"kind": MAGIC, "title": data.title, "body": data.intro, "limit": Book.MAX_LEVEL}
		cards[data.evolution] = {"kind": EVOLVE, "title": data.evolved.title, "body": data.evolved.body}
	return cards


func rank(id: String) -> int:
	return ranks.get(id, 0)


func available(id: String) -> bool:
	if not CARDS.has(id):
		return false
	var base := Book.base_of(id)
	if not base.is_empty():
		return rank(id) == 0 and rank(base) == Book.MAX_LEVEL and rank(Book.WEAPONS[base].needs) > 0
	if Book.is_weapon(id) and rank(id) == 0 and weapon_count() >= Book.SLOTS:
		return false
	var limit: int = CARDS[id].get("limit", 1)
	return limit == 0 or rank(id) < limit


func weapon_count() -> int:
	var count := 0
	for id in ranks:
		if Book.is_weapon(id):
			count += 1
	return count


func evolved(weapon: String) -> bool:
	return rank(Book.WEAPONS[weapon].evolution) > 0


## Current number for an owned weapon, following its level or its evolved form.
func weapon_stat(weapon: String, key: String):
	return Book.stat(weapon, key, rank(weapon), evolved(weapon))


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
			if (CARDS[id].kind in ATTACK_KINDS) == attack:
				pool.append(id)
		_pick(pool, fresh, repeats)
	_pick(fresh + repeats, fresh, repeats)
	choices.shuffle()
	_offer_evolutions()


## An evolution that is ready is always on the table, in place of another attack card.
func _offer_evolutions() -> void:
	for id in CARDS:
		if CARDS[id].kind != EVOLVE or not available(id) or id in choices:
			continue
		for slot in choices.size():
			if CARDS[choices[slot]].kind in [WEAPON, MAGIC]:
				choices[slot] = id
				offered[id] = offered.get(id, 0) + 1
				break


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
			if CARDS[id].kind in ATTACK_KINDS:
				attacks += 1
	return count >= 3 and attacks > 0 and attacks < count


func reroll() -> bool:
	if not can_reroll():
		return false
	rerolls -= 1
	draw()
	return true


func description(id: String) -> String:
	if Book.is_weapon(id):
		return Book.step_text(id, rank(id) + 1)
	return CARDS[id].body


## Short tag above the card title: what taking it would do.
func badge(id: String) -> String:
	var kind: String = CARDS[id].kind
	if Book.is_weapon(id):
		return "%s   ·   %s" % [kind, "새 무기" if rank(id) == 0 else "Lv. %d" % (rank(id) + 1)]
	if kind == EVOLVE:
		return "%s   ·   %s" % [kind, Book.WEAPONS[Book.base_of(id)].title]
	if CARDS[id].get("limit", 1) == 1:
		return kind + "   ·   고유"
	return "%s   ·   Lv. %d" % [kind, rank(id) + 1]


## What a boss chest hands out: ready evolutions first, then levels for owned
## weapons, then anything else still available. Each is acquired as it is picked.
func open_chest(count: int) -> Array[String]:
	var rewards: Array[String] = []
	for i in count:
		var tiers: Array = [[], [], []]
		for id in CARDS:
			if not available(id):
				continue
			if CARDS[id].kind == EVOLVE:
				tiers[0].append(id)
			elif Book.is_weapon(id) and rank(id) > 0:
				tiers[1].append(id)
			else:
				tiers[2].append(id)
		for tier in tiers:
			if not tier.is_empty():
				var id: String = tier.pick_random()
				acquire(id)
				rewards.append(id)
				break
	return rewards


func slots_text() -> String:
	return "무기 슬롯  %d / %d" % [weapon_count() + 1, Book.SLOTS + 1]


func summary() -> String:
	var titles := PackedStringArray()
	for id in ranks:
		var count := rank(id)
		if Book.is_weapon(id):
			if not evolved(id):
				titles.append("%s Lv.%d" % [CARDS[id].title, count])
		else:
			titles.append(CARDS[id].title + (" ×%d" % count if count > 1 else ""))
	return "  ·  ".join(titles)
