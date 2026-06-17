extends CharacterBody2D

signal died
signal health_changed(current: int, maximum: int)
signal xp_changed(current: int, required: int, level: int)
signal leveled_up(level: int)
signal death_animation_finished

@export var max_health := 100
@export var move_speed := 240.0
@export var magnet_radius := 96.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var health := max_health
var level := 1
var xp := 0
var xp_required := 10
var invulnerable_time := 0.0
var hit_flash_time := 0.0
var dying := false


func _ready() -> void:
	add_to_group("player")
	animation_player.animation_finished.connect(_on_animation_finished)
	animation_player.play("idle")
	health_changed.emit(health, max_health)
	xp_changed.emit(xp, xp_required, level)


func _physics_process(delta: float) -> void:
	if dying:
		velocity = Vector2.ZERO
		return

	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_vector * move_speed
	move_and_slide()
	invulnerable_time = maxf(0.0, invulnerable_time - delta)
	hit_flash_time = maxf(0.0, hit_flash_time - delta)
	_update_animation(input_vector)


func take_damage(amount: int, use_invulnerability := true) -> void:
	if dying:
		return

	if use_invulnerability and invulnerable_time > 0.0:
		return

	health = maxi(0, health - amount)
	if use_invulnerability:
		invulnerable_time = 0.45
	hit_flash_time = 0.16
	animation_player.play("hit")
	health_changed.emit(health, max_health)

	if health <= 0:
		died.emit()


func play_death() -> void:
	if dying:
		return

	dying = true
	velocity = Vector2.ZERO
	hit_flash_time = 0.0
	animation_player.play("death")


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_required:
		xp -= xp_required
		level += 1
		xp_required = int(round(xp_required * 1.35 + 6.0))
		health = max_health
		health_changed.emit(health, max_health)
		leveled_up.emit(level)

	xp_changed.emit(xp, xp_required, level)


func heal(amount: int) -> void:
	health = mini(max_health, health + amount)
	health_changed.emit(health, max_health)


func apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"speed":
			move_speed += 28.0
		"magnet":
			magnet_radius += 42.0
		"health":
			max_health += 20
			heal(20)


func _update_animation(input_vector: Vector2) -> void:
	if dying:
		return

	if hit_flash_time > 0.0:
		return

	if input_vector.length_squared() > 0.0:
		if input_vector.x != 0.0:
			sprite.flip_h = input_vector.x < 0.0
		if animation_player.current_animation != "walk":
			animation_player.play("walk")
	elif animation_player.current_animation != "idle":
		animation_player.play("idle")


func _on_animation_finished(animation_name: StringName) -> void:
	if dying and animation_name == "death":
		death_animation_finished.emit()
