extends RefCounted
## Every playable survivor. `weapon` is how the basic attack behaves (player.gd
## WeaponType), `sheet` the artwork in wardrobe.gd and `fx` the attack picture
## in projectile.gd. Survivors may share a weapon but never a picture.
## A new survivor is one more row here, a trait in hero_traits.gd and its own sheet:
## do not ship one that only recolours an existing survivor.
## `key` is the unlock in the profile ("" = always open).

const SURVIVORS := [
	{"name": "검의 수호자", "attack": "검 휘두르기", "key": "", "weapon": 0, "sheet": 0, "fx": &"slash", "tint": Color.WHITE,
		"damage": 30, "interval": 0.50, "shots": 1, "health": 40},
	{"name": "별빛 사냥꾼", "attack": "빠른 마법탄", "key": "", "weapon": 1, "sheet": 1, "fx": &"star", "tint": Color.WHITE,
		"damage": 14, "interval": 0.55, "shots": 1, "health": 0},
	{"name": "달의 마도사", "attack": "세 갈래 마법", "key": "", "weapon": 2, "sheet": 2, "fx": &"bolt", "tint": Color.WHITE,
		"damage": 9, "interval": 0.85, "shots": 3, "health": 0},
	{"name": "황혼의 추적자", "attack": "돌아오는 칼날", "key": "warden", "weapon": 3, "sheet": 3, "fx": &"disc", "tint": Color.WHITE,
		"damage": 17, "interval": 0.96, "shots": 1, "health": 0},
	{"name": "잿빛 순례자", "attack": "묵직한 철퇴", "key": "pilgrim", "weapon": 0, "sheet": 4, "fx": &"smash", "tint": Color.WHITE,
		"damage": 46, "interval": 0.85, "shots": 1, "health": 20},
	{"name": "그믐 무희", "attack": "쌍둥이 부채", "key": "dancer", "weapon": 3, "sheet": 5, "fx": &"fan", "tint": Color.WHITE,
		"damage": 10, "interval": 0.80, "shots": 2, "health": 0},
]


static func of(index: int) -> Dictionary:
	return SURVIVORS[clampi(index, 0, SURVIVORS.size() - 1)]


static func by_key(key: String) -> int:
	for i in SURVIVORS.size():
		if not key.is_empty() and SURVIVORS[i].key == key:
			return i
	return -1
