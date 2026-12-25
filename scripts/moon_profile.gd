extends RefCounted
## All progress is local and earned by playing. Nothing here is sold.
const Modes = preload("res://scripts/run_modes.gd")
const Stages = preload("res://scripts/stages.gd")
const Phases = preload("res://scripts/moon_phases.gd")
const Chronicle = preload("res://scripts/chronicle.gd")
const Vows = preload("res://scripts/vows.gd")
const PATH := "user://moon_profile.cfg"
const LEGACY := "user://survival_record.cfg"
const UPGRADES := {
	"power": ["날 선 칼날", "공격력 +1", 25],
	"heart": ["생명의 맹세", "최대 체력 +8", 20],
	"stride": ["바람의 발걸음", "이동 속도 +6", 20],
	"pull": ["별의 인력", "수집 범위 +12", 15],
	"haste": ["달빛 호흡", "공격 속도 +2%", 30],
	"wisdom": ["옛 달의 지혜", "경험치 +3%", 25],
	"greed": ["달 조각 수집가", "달 조각 +4%", 30],
	"luck": ["길잡이 별", "아이템 등장 +10%", 20],
}
## What one rank of the percentage upgrades is worth.
const HASTE := 0.02
const WISDOM := 0.03
const GREED := 0.04
const LUCK := 0.10
const UNLOCKS := {"warden": 85, "pilgrim": 120, "dancer": 150, "ice": 60, "orbit": 75, "chapel": 110, "frost": 140, "ember": 170}
const MAX_RANK := 5
const SKINS := ["기본 의상", "서리꽃", "새벽의 망토", "붉은 달"]
var path := ""
var shards := 0
var best := 0.0
## Best time on the long night; `best` stays the short night's record.
var long_best := 0.0
## The long night is selected.
var long := false
var ranks := {"power": 0, "heart": 0, "stride": 0, "pull": 0, "haste": 0, "wisdom": 0, "greed": 0, "luck": 0}
## Totals, monsters met and feats.
var chronicle := Chronicle.new()
## Feats the last settled run finished, for the result screen.
var fresh: Array = []
var owned := {"warden": false, "pilgrim": false, "dancer": false, "ice": false, "orbit": false, "chapel": false, "frost": false, "ember": false}
var skin := 0
## Selected battlefield, an index into Stages.STAGES.
var stage := 0
## Kept for the many places that only ask "is this the chapel".
var chapel: bool:
	get:
		return stage == Stages.CHAPEL
	set(value):
		stage = Stages.CHAPEL if value else Stages.FOREST
## Selected difficulty and the hardest one opened so far (indexes into Phases.PHASES).
var tier := 0
var tiers_open := 0
## Selected vow, an index into Vows.VOWS. Every vow is open from the start.
var vow := 0
## True once the first-night coaching has been seen to the end.
var tutored := false
var orbit := false
var chapel_won := false
var serial := 0
var error := ""


func load_profile(file: String = PATH) -> void:
	path = file
	if path.is_empty():
		return
	var config := ConfigFile.new()
	if not FileAccess.file_exists(path):
		if file == PATH and config.load(LEGACY) == OK:
			best = clampf(float(config.get_value("record", "seconds", 0)), 0.0, 300.0)
		return
	if config.load(path) != OK or config.get_value("save", "version", 0) != 1:
		error = "저장 파일을 읽을 수 없어 변경을 중단했습니다."
		return
	var data = config.get_value("save", "profile", {})
	if not data is Dictionary or not data.get("ranks") is Dictionary or not data.get("owned") is Dictionary:
		error = "저장 파일을 확인할 수 없습니다."
		return
	_apply(data)


func _apply(data: Dictionary) -> void:
	shards = maxi(0, int(data.get("shards", 0)))
	best = clampf(float(data.get("best", 0)), 0.0, Modes.MODES[Modes.SHORT].duration)
	long_best = clampf(float(data.get("long_best", 0)), 0.0, Modes.MODES[Modes.LONG].duration)
	long = data.get("long", false) == true
	for key in ranks:
		ranks[key] = clampi(int(data.ranks.get(key, 0)), 0, MAX_RANK)
	for key in owned:
		owned[key] = data.owned.get(key, false) == true
	skin = clampi(int(data.get("skin", 0)), 0, SKINS.size() - 1)
	# Saves from before stages were numbered only stored the chapel flag.
	stage = clampi(int(data.get("stage", Stages.CHAPEL if data.get("chapel", false) == true else Stages.FOREST)), 0, Stages.STAGES.size() - 1)
	if not stage_open(stage):
		stage = Stages.FOREST
	tiers_open = clampi(int(data.get("tiers_open", 0)), 0, Phases.LAST)
	tier = clampi(int(data.get("tier", 0)), 0, tiers_open)
	vow = clampi(int(data.get("vow", 0)), 0, Vows.LAST)
	tutored = data.get("tutored", false) == true
	orbit = owned.orbit and data.get("orbit", false)
	chapel_won = owned.chapel and data.get("chapel_won", false) == true
	serial = maxi(0, int(data.get("serial", 0)))
	chronicle.from_dict(data.get("chronicle"))


func _snapshot() -> Dictionary:
	return {"shards": shards, "best": best, "long_best": long_best, "long": long, "ranks": ranks.duplicate(), "owned": owned.duplicate(),
		"skin": skin, "stage": stage, "chapel": chapel, "tier": tier, "tiers_open": tiers_open, "vow": vow, "tutored": tutored, "orbit": orbit, "chapel_won": chapel_won, "serial": serial,
		"chronicle": chronicle.to_dict()}


func _commit(previous: Dictionary) -> bool:
	if path.is_empty():
		return true
	if not error.is_empty():
		_apply(previous)
		return false
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", 1)
	cfg.set_value("save", "profile", _snapshot())
	var temp := path + ".tmp"
	if cfg.save(temp) == OK and DirAccess.rename_absolute(temp, path) == OK:
		return true
	_apply(previous)
	error = "저장에 실패했습니다. 저장 공간을 확인해 주세요."
	return false


func price(key: String) -> int:
	if key in ranks and ranks[key] < MAX_RANK:
		return UPGRADES[key][2] * (int(ranks[key]) + 1)
	if key in owned and not owned[key]:
		return UNLOCKS[key]
	return 0


func purchase(key: String) -> bool:
	var amount := price(key)
	if amount <= 0 or shards < amount:
		return false
	var previous := _snapshot()
	shards -= amount
	if key in ranks:
		ranks[key] += 1
	else:
		owned[key] = true
		if key == "ice":
			skin = 1
		if Stages.by_key(key) >= 0:
			stage = Stages.by_key(key)
		if key == "orbit":
			orbit = true
	return _commit(previous)


func can_wear(index: int) -> bool:
	return index == 0 or (index == 1 and owned.ice) or (index == 2 and dawn_seen()) or (index == 3 and chapel_won)


## True once any night has been survived to dawn.
func dawn_seen() -> bool:
	return best >= Modes.MODES[Modes.SHORT].duration or long_best >= Modes.MODES[Modes.LONG].duration


func stage_open(index: int) -> bool:
	var key: String = Stages.of(index).key
	return key.is_empty() or owned[key]


func mode() -> Dictionary:
	return Modes.of(long)


## Best survival time on the selected night length.
func record() -> float:
	return long_best if long else best


func equipped_skin() -> int:
	return skin if can_wear(skin) else 0


func equip(key: String, index := 0) -> bool:
	var previous := _snapshot()
	if key == "skin" and can_wear(index):
		skin = index
	elif key == "chapel" and owned.chapel:
		chapel = not chapel
	elif key == "stage" and stage_open(index):
		stage = index
	elif key == "tier" and index >= 0 and index <= tiers_open:
		tier = index
	elif key == "vow" and index >= 0 and index <= Vows.LAST:
		vow = index
	elif key == "long":
		long = not long
	elif key == "orbit" and owned.orbit:
		orbit = not orbit
	else:
		return false
	return _commit(previous)


## Outfits a finished run would newly award. Ask before settle() records the run.
func prizes(won: bool) -> PackedStringArray:
	var earned := PackedStringArray()
	if won and not dawn_seen():
		earned.append(SKINS[2])
	if won and chapel and not chapel_won:
		earned.append(SKINS[3])
	return earned


## Pays a finished feat. Returns the moon shards received.
func claim(key: String) -> int:
	var previous := _snapshot()
	var reward := chronicle.claim(key)
	if reward <= 0:
		return 0
	shards += reward
	return reward if _commit(previous) else 0


## `run` carries what only the battle knows: hero, level, bosses, chests and forms met.
func settle(seconds: float, kills: int, won: bool, run := {}) -> int:
	var previous := _snapshot()
	var night := mode()
	var reached := minf(seconds, night.duration)
	if long:
		long_best = maxf(long_best, reached)
	else:
		best = maxf(best, reached)
	var gain := floori(seconds / 3.0) + floori(kills / 3.0) + (int(night.win_bonus) if won else 0)
	gain += floori(gain * (float(Stages.of(stage).bonus) + float(Phases.of(tier).bonus) + float(Vows.of(vow).bonus)
		+ GREED * ranks.greed))
	if chapel:
		chapel_won = chapel_won or won
	if won:
		tiers_open = maxi(tiers_open, mini(tier + 1, Phases.LAST))
	var waiting := chronicle.ready().size()
	var entry: Dictionary = run.duplicate()
	entry.merge({"seconds": seconds, "kills": kills, "won": won, "stage": stage, "tier": tier, "long": long, "vow": vow}, true)
	chronicle.record(entry)
	shards += gain
	serial += 1
	if not _commit(previous):
		fresh = []
		return 0
	fresh = chronicle.ready().slice(waiting)
	return gain
