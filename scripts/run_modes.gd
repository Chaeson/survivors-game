extends RefCounted
## How long a night lasts and how its pressure is paced.
## Every time-based rule of a run reads from the mode, so a new length is one more row.

const SHORT := 0
const LONG := 1
# wave_step: seconds between enemy levels. swarm_step: seconds between increases in how
# many enemies arrive. toughness: extra enemy health per level, so the longer night keeps
# up with evolved weapons. xp_growth: how much more each player level costs than the last;
# the long night is flatter so a build can reach its evolutions.
const MODES := [
	{"title": "짧은 밤", "duration": 300.0, "wave_step": 30.0, "boss_first": 45.0, "boss_interval": 60.0,
		"blood_moon": 30.0, "win_bonus": 40, "toughness": 0.0, "swarm_step": 30.0, "xp_growth": 1.35},
	{"title": "긴 밤", "duration": 720.0, "wave_step": 60.0, "boss_first": 60.0, "boss_interval": 90.0,
		"blood_moon": 60.0, "win_bonus": 100, "toughness": 0.08, "swarm_step": 30.0, "xp_growth": 1.18},
]
## Elite odds and hints were tuned on the short night; longer nights stretch that timeline.
const REFERENCE_DURATION := 300.0
## Swarm size stops growing here; the enemy cap does the rest.
const MAX_SWARM_LEVEL := 14


static func of(long: bool) -> Dictionary:
	return MODES[LONG if long else SHORT]


static func minutes(mode: Dictionary) -> int:
	return int(mode.duration / 60.0)


static func label(mode: Dictionary) -> String:
	return "%s  ·  %d분" % [mode.title, minutes(mode)]


## Where a moment of this night falls on the short night's timeline.
static func pace(mode: Dictionary, seconds: float) -> float:
	return seconds * REFERENCE_DURATION / mode.duration


static func clock(seconds: float) -> String:
	return "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]
