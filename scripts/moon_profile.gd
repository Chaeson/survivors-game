extends RefCounted
## Only local progress lives here. Paid ownership always comes from StoreKit.
const PATH := "user://moon_profile.cfg"
const LEGACY := "user://survival_record.cfg"
const UPGRADES := {
	"power": ["날 선 칼날", "공격력 +1", 25],
	"heart": ["생명의 맹세", "최대 체력 +8", 20],
	"stride": ["바람의 발걸음", "이동 속도 +6", 20],
	"pull": ["별의 인력", "수집 범위 +12", 15],
}
const UNLOCKS := {"warden": 85, "ice": 60, "orbit": 75, "chapel": 110}
const MAX_RANK := 5
const SKINS := ["기본 의상", "서리꽃", "새벽의 망토", "붉은 달"]
var path := ""
var shards := 0
var best := 0.0
var ranks := {"power": 0, "heart": 0, "stride": 0, "pull": 0}
var owned := {"warden": false, "ice": false, "orbit": false, "chapel": false}
var skin := 0
var chapel := false
var orbit := false
var has_pack := false
var serial := 0
var rewarded_run := 0
var last_gain := 0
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
	best = clampf(float(data.get("best", 0)), 0.0, 300.0)
	for key in ranks:
		ranks[key] = clampi(int(data.ranks.get(key, 0)), 0, MAX_RANK)
	for key in owned:
		owned[key] = data.owned.get(key, false) == true
	skin = clampi(int(data.get("skin", 0)), 0, SKINS.size() - 1)
	chapel = owned.chapel and data.get("chapel", false)
	orbit = owned.orbit and data.get("orbit", false)
	serial = maxi(0, int(data.get("serial", 0)))
	rewarded_run = clampi(int(data.get("rewarded_run", 0)), 0, serial)
	last_gain = maxi(0, int(data.get("last_gain", 0)))


func _snapshot() -> Dictionary:
	return {"shards": shards, "best": best, "ranks": ranks.duplicate(), "owned": owned.duplicate(),
		"skin": skin, "chapel": chapel, "orbit": orbit, "serial": serial,
		"rewarded_run": rewarded_run, "last_gain": last_gain}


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
		if key == "chapel":
			chapel = true
		if key == "orbit":
			orbit = true
	return _commit(previous)


func can_wear(index: int) -> bool:
	return index == 0 or (index == 1 and owned.ice) or (index == 2 and best >= 300.0) or (index == 3 and has_pack)


func equipped_skin() -> int:
	return skin if can_wear(skin) else 0


func equip(key: String, index := 0) -> bool:
	var previous := _snapshot()
	if key == "skin" and can_wear(index):
		skin = index
	elif key == "chapel" and owned.chapel:
		chapel = not chapel
	elif key == "orbit" and owned.orbit:
		orbit = not orbit
	else:
		return false
	return _commit(previous)


func settle(seconds: float, kills: int, won: bool) -> int:
	var previous := _snapshot()
	best = maxf(best, minf(seconds, 300.0))
	last_gain = floori(seconds / 3.0) + floori(kills / 3.0) + (40 if won else 0)
	if chapel:
		last_gain += floori(last_gain * 0.25)
	shards += last_gain
	serial += 1
	return last_gain if _commit(previous) else 0


func bonus() -> int:
	return floori(last_gain * 0.5) if rewarded_run != serial else 0


func claim_bonus(run_id: int) -> bool:
	if serial != run_id or bonus() <= 0:
		return false
	var previous := _snapshot()
	shards += bonus()
	rewarded_run = serial
	return _commit(previous)
