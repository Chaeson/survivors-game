extends RefCounted
## One built-in trait per survivor, on top of their own attack. Index = survivor.

const GUARDIAN := 0
const HUNTER := 1
const MAGE := 2
const STALKER := 3
const PILGRIM := 4
const DANCER := 5
## Guardian: share of incoming damage that still gets through.
const GUARD_SCALE := 0.8
## Hunter: chance for a basic shot to deal double damage.
const CRIT_CHANCE := 0.2
const CRIT_SCALE := 2
## Mage: share of each weapon cooldown that remains.
const HASTE := 0.88
## Stalker: multiplier on ground item drops.
const LUCK := 2.0
## Pilgrim: extra basic-attack damage at zero health; scales with health lost.
const ZEAL := 0.6
## Dancer: multiplier on movement speed.
const SWIFT := 1.15

const TRAITS := [
	{"title": "굳건한 방패", "body": "받는 피해 20% 감소"},
	{"title": "별의 조준", "body": "20% 확률로 2배 피해"},
	{"title": "비전 가속", "body": "무기 대기 12% 감소"},
	{"title": "약탈자의 눈", "body": "아이템 2배 등장"},
	{"title": "고행", "body": "잃은 체력만큼 피해 최대 +60%"},
	{"title": "질풍", "body": "이동 속도 15% 증가"},
]


## Pilgrim damage multiplier for the health that is left.
static func zeal(health: float, max_health: float) -> float:
	if max_health <= 0.0:
		return 1.0
	return 1.0 + ZEAL * clampf(1.0 - health / max_health, 0.0, 1.0)


static func body(hero: int) -> String:
	return TRAITS[hero].body


static func summary(hero: int) -> String:
	return "%s  ·  %s" % [TRAITS[hero].title, TRAITS[hero].body]
