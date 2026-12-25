extends RefCounted
## Coaching for a player's very first night: one line at a time, each shown until the
## player has done what it asks. The fight never pauses for it.

const MOVE_DISTANCE := 160.0
const FIRST_KILLS := 3
const LAST_LINE_SECONDS := 9.0
const LINES := [
	"화면 어디든 누른 채 끌어서 이동하세요",
	"공격은 자동입니다  ·  적과 거리를 두고 싸우세요",
	"푸른 결정을 주우면 레벨이 오릅니다",
	"1분마다 보스가 옵니다  ·  잡으면 보물 상자",
]
var step := 0
var walked := 0.0
var last_spot := Vector2.INF
var linger := LAST_LINE_SECONDS


func finished() -> bool:
	return step >= LINES.size()


func line() -> String:
	return "" if finished() else LINES[step]


## Advances when the current line's task is done. Returns true once on the last step.
func tick(delta: float, spot: Vector2, kills: int, level: int) -> bool:
	if finished():
		return false
	if last_spot != Vector2.INF:
		walked += spot.distance_to(last_spot)
	last_spot = spot
	match step:
		0: step += int(walked >= MOVE_DISTANCE)
		1: step += int(kills >= FIRST_KILLS)
		2: step += int(level >= 2)
		3:
			linger -= delta
			step += int(linger <= 0.0)
	return finished()
