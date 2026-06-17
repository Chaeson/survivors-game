extends Area2D

@export var speed := 650.0
@export var lifetime := 1.25
@export var spin_speed := 18.0

var damage := 8
var direction := Vector2.RIGHT
var pierce := 0


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func setup(start: Vector2, aim_direction: Vector2, hit_damage: int, pierce_count: int) -> void:
	global_position = start
	direction = aim_direction.normalized()
	damage = hit_damage
	pierce = pierce_count
	rotation = randf() * TAU


func _process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation += spin_speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		_hit(area)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		_hit(body)


func _hit(target: Node) -> void:
	target.take_damage(damage)
	if pierce <= 0:
		queue_free()
	else:
		pierce -= 1
