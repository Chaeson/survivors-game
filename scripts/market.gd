extends RefCounted
## Single-flight bridge. Only callbacks for the offered run can grant its bonus.
signal completed(action: String, outcome: String)
var profile
var action := ""
var token := ""
var offer_run := 0
var price := ""
var queried := false
var seconds := 0.0
var poll_interval := 0.0


func available() -> bool:
	return OS.has_feature("ios") and not OS.get_environment("NIGHTFALL_NATIVE").is_empty()


func has_ads() -> bool:
	return available() and OS.get_environment("NIGHTFALL_NATIVE") == "store+ads"


func request(command: String) -> bool:
	if not action.is_empty() or not available():
		return false
	if command == "reward":
		if not has_ads() or profile.bonus() <= 0:
			return false
		offer_run = profile.serial
	if command == "buy" and (price.is_empty() or profile.has_pack):
		return false
	if command == "catalog":
		queried = true
	action = command
	seconds = 0.0
	token = str(Time.get_ticks_usec())
	OS.set_environment("NIGHTFALL_REQUEST", token + ":" + action)
	return true


func cancel() -> void:
	if action.is_empty():
		return
	OS.set_environment("NIGHTFALL_CANCEL", token)
	OS.unset_environment("NIGHTFALL_REQUEST")
	action = ""


func tick(delta: float) -> void:
	if not OS.has_feature("ios"):
		return
	poll_interval -= delta
	seconds += delta
	if poll_interval > 0.0:
		return
	poll_interval = 0.2
	var owned := OS.get_environment("NIGHTFALL_BLOOD") == "1"
	if owned != profile.has_pack:
		profile.has_pack = owned
		if action.is_empty():
			completed.emit("ownership", "updated")
	if action.is_empty():
		return
	var response := OS.get_environment("NIGHTFALL_RESPONSE")
	if response.begins_with(token + ":"):
		OS.unset_environment("NIGHTFALL_RESPONSE")
		price = OS.get_environment("NIGHTFALL_PRICE")
		resolve(token, response.get_slice(":", 1))
	elif seconds > (120.0 if action == "reward" else 75.0):
		var failed := action
		cancel()
		completed.emit(failed, "failed")


func resolve(request_token: String, outcome: String) -> void:
	if action.is_empty() or request_token != token:
		return
	var command := action
	action = ""
	if command == "reward" and outcome == "rewarded":
		if not profile.claim_bonus(offer_run):
			outcome = "failed"
	completed.emit(command, outcome)
