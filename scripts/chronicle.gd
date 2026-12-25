extends RefCounted
## What the player has done across every night: totals, monsters met and feats.
## Lives inside the profile save. Feats pay moon shards once, when claimed.
const Bestiary = preload("res://scripts/forest_bestiary.gd")
const Stages = preload("res://scripts/stages.gd")
const Phases = preload("res://scripts/moon_phases.gd")
const Roster = preload("res://scripts/roster.gd")
const Vows = preload("res://scripts/vows.gd")

## Sums grow with every run; peaks keep the best single run.
const SUMS := ["runs", "wins", "kills", "bosses", "chests", "seconds", "long_wins", "fate_wins", "bare_wins"]
const PEAKS := ["top_level", "top_kills", "top_tier"]
const LIMIT := 2000000000
## `stat` is a total above or one of the derived values in value().
const FEATS := [
	{"key": "kills_1", "title": "첫 사냥", "body": "적 500마리 처치", "stat": "kills", "goal": 500, "reward": 15},
	{"key": "kills_2", "title": "숲의 사냥꾼", "body": "적 5,000마리 처치", "stat": "kills", "goal": 5000, "reward": 40},
	{"key": "kills_3", "title": "밤을 베는 자", "body": "적 25,000마리 처치", "stat": "kills", "goal": 25000, "reward": 100},
	{"key": "boss_1", "title": "군주 사냥", "body": "보스 5마리 처치", "stat": "bosses", "goal": 5, "reward": 20},
	{"key": "boss_2", "title": "왕좌를 비우는 자", "body": "보스 30마리 처치", "stat": "bosses", "goal": 30, "reward": 50},
	{"key": "boss_3", "title": "군주들의 악몽", "body": "보스 100마리 처치", "stat": "bosses", "goal": 100, "reward": 120},
	{"key": "runs_1", "title": "밤의 단골", "body": "10번의 밤에 도전", "stat": "runs", "goal": 10, "reward": 15},
	{"key": "runs_2", "title": "잠들지 않는 자", "body": "50번의 밤에 도전", "stat": "runs", "goal": 50, "reward": 60},
	{"key": "wins_1", "title": "첫 새벽", "body": "새벽까지 생존", "stat": "wins", "goal": 1, "reward": 20},
	{"key": "wins_2", "title": "새벽의 벗", "body": "새벽을 10번 맞이", "stat": "wins", "goal": 10, "reward": 80},
	{"key": "long_1", "title": "긴 밤의 끝", "body": "긴 밤에서 새벽까지 생존", "stat": "long_wins", "goal": 1, "reward": 50},
	{"key": "level_1", "title": "달의 제자", "body": "한 판에서 레벨 20 달성", "stat": "top_level", "goal": 20, "reward": 20},
	{"key": "level_2", "title": "달의 현자", "body": "한 판에서 레벨 35 달성", "stat": "top_level", "goal": 35, "reward": 50},
	{"key": "sweep_1", "title": "휩쓸기", "body": "한 판에서 400마리 처치", "stat": "top_kills", "goal": 400, "reward": 20},
	{"key": "sweep_2", "title": "학살의 밤", "body": "한 판에서 1,000마리 처치", "stat": "top_kills", "goal": 1000, "reward": 60},
	{"key": "chest_1", "title": "보물 사냥꾼", "body": "보물 상자 10개 열기", "stat": "chests", "goal": 10, "reward": 25},
	{"key": "stages", "title": "네 개의 밤", "body": "모든 전장에서 새벽 맞이", "stat": "stages_won", "goal": 4, "reward": 100},
	{"key": "tier_1", "title": "반달을 넘어", "body": "반달 난이도에서 새벽 맞이", "stat": "top_tier", "goal": 2, "reward": 40},
	{"key": "tier_3", "title": "월식의 정복자", "body": "월식 난이도에서 새벽 맞이", "stat": "top_tier", "goal": 4, "reward": 150},
	{"key": "fate", "title": "운명을 받아들인 자", "body": "운명의 밤으로 새벽 맞이", "stat": "fate_wins", "goal": 1, "reward": 60},
	{"key": "bare", "title": "맨손의 생존자", "body": "맨손의 밤으로 새벽 맞이", "stat": "bare_wins", "goal": 1, "reward": 150},
	{"key": "heroes", "title": "여섯 개의 발자국", "body": "모든 생존자로 새벽 맞이", "stat": "heroes_won", "goal": 6, "reward": 120},
	{"key": "codex", "title": "숲의 기록자", "body": "모든 몬스터와 조우", "stat": "seen", "goal": 24, "reward": 80},
]

var totals := {}
## Monster forms met, as a set of form numbers.
var seen := {}
var hero_runs: Array[int] = []
var hero_wins: Array[int] = []
var stage_wins: Array[bool] = []
var claimed := {}


func _init() -> void:
	_reset()


func _reset() -> void:
	totals = {}
	for key in SUMS + PEAKS:
		totals[key] = 0
	seen = {}
	claimed = {}
	hero_runs.resize(Roster.SURVIVORS.size())
	hero_runs.fill(0)
	hero_wins.resize(Roster.SURVIVORS.size())
	hero_wins.fill(0)
	stage_wins.resize(Stages.STAGES.size())
	stage_wins.fill(false)


## Adds one finished run. Missing fields count as nothing.
func record(run: Dictionary) -> void:
	var won: bool = run.get("won", false) == true
	_add("runs", 1)
	_add("wins", int(won))
	_add("long_wins", int(won and run.get("long", false) == true))
	_add("fate_wins", int(won and int(run.get("vow", 0)) == Vows.FATE))
	_add("bare_wins", int(won and int(run.get("vow", 0)) == Vows.BARE))
	_add("kills", int(run.get("kills", 0)))
	_add("bosses", int(run.get("bosses", 0)))
	_add("chests", int(run.get("chests", 0)))
	_add("seconds", int(run.get("seconds", 0)))
	totals.top_level = maxi(totals.top_level, int(run.get("level", 0)))
	totals.top_kills = maxi(totals.top_kills, int(run.get("kills", 0)))
	for form in run.get("forms", []):
		if int(form) >= 0 and int(form) < Bestiary.NAMES.size():
			seen[int(form)] = true
	var hero := int(run.get("hero", -1))
	if hero >= 0 and hero < hero_runs.size():
		hero_runs[hero] += 1
		hero_wins[hero] += int(won)
	var stage := int(run.get("stage", -1))
	if won and stage >= 0 and stage < stage_wins.size():
		stage_wins[stage] = true
	if won:
		totals.top_tier = maxi(totals.top_tier, clampi(int(run.get("tier", 0)), 0, Phases.LAST) + 1)


func _add(key: String, amount: int) -> void:
	totals[key] = clampi(int(totals[key]) + maxi(0, amount), 0, LIMIT)


func value(stat: String) -> int:
	match stat:
		"seen":
			return seen.size()
		"stages_won":
			return stage_wins.count(true)
		"heroes_won":
			var count := 0
			for wins in hero_wins:
				count += int(wins > 0)
			return count
	return int(totals.get(stat, 0))


static func feat(key: String) -> Dictionary:
	for entry in FEATS:
		if entry.key == key:
			return entry
	return {}


func done(entry: Dictionary) -> bool:
	return not entry.is_empty() and value(entry.stat) >= entry.goal


## Feats that are finished and still hold their reward.
func ready() -> Array:
	return FEATS.filter(func(entry): return done(entry) and not claimed.has(entry.key))


## Marks a finished feat as paid and returns its reward; 0 if there is nothing to pay.
func claim(key: String) -> int:
	var entry := feat(key)
	if not done(entry) or claimed.has(key):
		return 0
	claimed[key] = true
	return entry.reward


func to_dict() -> Dictionary:
	return {"totals": totals.duplicate(), "seen": seen.keys(), "hero_runs": hero_runs.duplicate(),
		"hero_wins": hero_wins.duplicate(), "stage_wins": stage_wins.duplicate(), "claimed": claimed.keys()}


## Reads a saved record. Anything missing or malformed counts as nothing.
func from_dict(data) -> void:
	_reset()
	if not data is Dictionary:
		return
	var saved = data.get("totals", {})
	if saved is Dictionary:
		for key in totals:
			totals[key] = clampi(int(saved.get(key, 0)), 0, LIMIT)
	for form in _list(data.get("seen")):
		if int(form) >= 0 and int(form) < Bestiary.NAMES.size():
			seen[int(form)] = true
	for key in _list(data.get("claimed")):
		if not feat(str(key)).is_empty():
			claimed[str(key)] = true
	_fill(hero_runs, _list(data.get("hero_runs")))
	_fill(hero_wins, _list(data.get("hero_wins")))
	var fields := _list(data.get("stage_wins"))
	for i in mini(fields.size(), stage_wins.size()):
		stage_wins[i] = fields[i] is bool and fields[i]


static func _list(value) -> Array:
	return value if value is Array else []


static func _fill(target: Array[int], source: Array) -> void:
	for i in mini(target.size(), source.size()):
		target[i] = clampi(int(source[i]), 0, LIMIT)
