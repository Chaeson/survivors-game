extends Area2D

signal collected(value: int)

@export var value := 1
@export var pull_speed := 360.0

var player: Node2D
var taken := false
## Set by the magnet item: fly to the survivor from anywhere.
var summoned := false
const SUMMON_SPEED := 900.0


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func setup(amount: int, target: Node2D) -> void:
	value = amount
	player = target


func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return

	var magnet_radius := float(player.get("magnet_radius"))
	var distance := global_position.distance_to(player.global_position)
	if summoned:
		global_position = global_position.move_toward(player.global_position, SUMMON_SPEED * delta)
	elif distance <= magnet_radius:
		global_position = global_position.move_toward(player.global_position, pull_speed * delta)


func _on_area_entered(area: Area2D) -> void:
	_try_collect(area)


func _on_body_entered(body: Node2D) -> void:
	_try_collect(body)


func _try_collect(body: Node) -> void:
	if not taken and body.is_in_group("player"):
		taken = true
		collected.emit(value)
		queue_free()
