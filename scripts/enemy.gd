extends CharacterBody2D

signal died(position: Vector2, value: int)

@export var speed := 92.0
@export var max_health := 18
@export var contact_damage := 1
@export var contact_self_damage := 1
@export var contact_interval := 0.28
@export var xp_value := 1

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var health := max_health
var target: Node2D
var dead := false
var enemy_level := 1
var is_boss := false
var contact_timer := 0.0
var hit_flash_time := 0.0


func _ready() -> void:
	add_to_group("enemies")
	animation_player.play("walk")


func setup(player: Node2D, level: int, boss := false) -> void:
	target = player
	enemy_level = level
	is_boss = boss

	var level_bonus := float(level - 1)
	speed += level_bonus * 8.0
	max_health = int(max_health + level_bonus * 10.0)
	contact_damage = 1 + int(level_bonus / 2.0)
	contact_self_damage = 1
	xp_value = 1 + int(level_bonus)

	if is_boss:
		speed *= 0.72
		max_health *= 8
		contact_damage += 5
		contact_self_damage = 0
		xp_value *= 10
		scale = Vector2.ONE * 2.1
		add_to_group("bosses")

	health = max_health
	_apply_level_color()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return

	contact_timer = maxf(0.0, contact_timer - delta)
	hit_flash_time = maxf(0.0, hit_flash_time - delta)
	var direction := global_position.direction_to(target.global_position)
	velocity = direction * speed
	move_and_slide()
	_update_animation(direction)

	if _is_touching_player() and contact_timer <= 0.0:
		_apply_contact_damage()


func take_damage(amount: int) -> void:
	if dead:
		return

	health -= amount
	if health <= 0:
		dead = true
		died.emit(global_position, xp_value)
		queue_free()
	else:
		hit_flash_time = 0.12
		animation_player.play("hit")


func _apply_contact_damage() -> void:
	if target.has_method("take_damage"):
		target.take_damage(contact_damage, false)

	if contact_self_damage > 0:
		take_damage(contact_self_damage)

	contact_timer = contact_interval


func _contact_range() -> float:
	return 76.0 if is_boss else 42.0


func _is_touching_player() -> bool:
	if global_position.distance_to(target.global_position) <= _contact_range():
		return true

	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		if collision.get_collider() == target:
			return true

	return false


func _apply_level_color() -> void:
	var color := Color(0.72, 0.78, 0.74, 1.0)
	match mini(enemy_level, 6):
		1:
			color = Color(0.72, 0.78, 0.74, 1.0)
		2:
			color = Color(0.56, 0.67, 0.88, 1.0)
		3:
			color = Color(0.68, 0.74, 0.44, 1.0)
		4:
			color = Color(0.68, 0.52, 0.82, 1.0)
		5:
			color = Color(0.82, 0.46, 0.46, 1.0)
		_:
			color = Color(0.88, 0.78, 0.48, 1.0)

	if is_boss:
		color = Color(0.62, 0.42, 0.86, 1.0)

	sprite.modulate = color


func _update_animation(direction: Vector2) -> void:
	if hit_flash_time > 0.0:
		return

	if direction.x != 0.0:
		sprite.flip_h = direction.x < 0.0

	if animation_player.current_animation != "walk":
		animation_player.play("walk")
