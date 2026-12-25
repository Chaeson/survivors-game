extends CharacterBody2D

const Bestiary = preload("res://scripts/forest_bestiary.gd")

signal died(position: Vector2, value: int)
signal struck(amount: int)

@export var speed := 92.0
@export var max_health := 18
@export var contact_damage := 1
@export var contact_self_damage := 1
@export var contact_interval := 0.28
@export var xp_value := 1

@onready var sprite: AnimatedSprite2D = $Visual
@onready var shadow: Polygon2D = $Shadow

var health := max_health
var target: Node2D
var dead := false
var enemy_level := 1
var is_boss := false
var is_elite := false
var enraged := false
var moon_speed := 1.0
var chill_time := 0.0
var casting := false
var special_cooldown := 0.0
var special_count := 0
var dash_velocity := Vector2.ZERO
var dash_left := 0.0
var recovery := 0.0
var contact_timer := 0.0
var hit_flash_time := 0.0
var form := 0


func _ready() -> void:
	add_to_group("enemies")


## `rules` carries the run's multipliers: health, speed, damage and toughness per level.
func setup(player: Node2D, level: int, boss := false, elite := false, stage := 0, rules := {}) -> void:
	target = player
	enemy_level = level
	is_boss = boss
	is_elite = elite and not boss

	var level_bonus := float(level - 1)
	speed += level_bonus * 8.0
	max_health = int((max_health + level_bonus * 10.0) * (1.0 + float(rules.get("toughness", 0.0)) * level_bonus))
	var health_scale: float = rules.get("health", 1.0)
	if health_scale != 1.0:
		max_health = ceili(max_health * health_scale)
	speed *= float(rules.get("speed", 1.0))
	contact_damage = ceili((5 + int(level_bonus)) * float(rules.get("damage", 1.0)))
	contact_self_damage = 0
	xp_value = 1 + int(level_bonus)

	if is_boss:
		speed *= 0.72
		max_health *= 8
		contact_damage += 5
		contact_self_damage = 0
		xp_value *= 10
		scale = Vector2.ONE * 2.1
		add_to_group("bosses")
	elif is_elite:
		add_to_group("elites")
		max_health *= 2
		xp_value *= 3
		scale = Vector2.ONE * 1.3

	health = max_health
	form = Bestiary.form_for(level, boss, stage)
	if is_boss or form == Bestiary.WOLF or form == Bestiary.RED_FANG:
		special_cooldown = 1.25
		add_to_group("special_attackers")
	sprite.sprite_frames = Bestiary.frames_for(form)
	var frame_size := sprite.sprite_frames.get_frame_texture(&"walk", 0).get_size()
	sprite.scale = Vector2.ONE * (float(Bestiary.DRAW_SIZES[form]) / frame_size.y)
	sprite.play(&"walk")
	sprite.frame = get_instance_id() % 4
	sprite.flip_h = target.global_position.x < global_position.x
	shadow.position.y = Bestiary.FOOT_HEIGHTS[form]
	if is_boss or is_elite:
		queue_redraw()


func _physics_process(delta: float) -> void:
	if dead or not is_instance_valid(target):
		return
	if not is_boss and global_position.distance_squared_to(target.global_position) > 4000000.0:
		queue_free()
		return

	contact_timer = maxf(0.0, contact_timer - delta)
	if chill_time > 0.0:
		chill_time = maxf(0.0, chill_time - delta)
		if chill_time == 0.0:
			sprite.modulate = Color(1.5, 0.78, 0.74) if enraged else Color.WHITE
	special_cooldown = maxf(0.0, special_cooldown - delta)
	if hit_flash_time > 0.0:
		hit_flash_time = maxf(0.0, hit_flash_time - delta)
		if hit_flash_time == 0.0:
			sprite.self_modulate = Color.WHITE
			sprite.play()
	if casting or recovery > 0.0:
		recovery = maxf(0.0, recovery - delta)
		velocity = Vector2.ZERO
		return
	if dash_left > 0.0:
		velocity = dash_velocity * minf(1.0, dash_left / delta)
		dash_left = maxf(0.0, dash_left - delta)
		if dash_left == 0.0:
			recovery = 0.4
	else:
		var direction := global_position.direction_to(target.global_position)
		velocity = direction * speed * moon_speed * (1.15 if enraged else 1.0)
		if chill_time > 0.0:
			velocity *= 0.5
	move_and_slide()
	if absf(velocity.x) > 3.0:
		sprite.flip_h = velocity.x < 0.0

	if _is_touching_player() and contact_timer <= 0.0:
		_apply_contact_damage()
		if dash_left > 0.0:
			contact_timer = dash_left + 0.2


func chill() -> void:
	chill_time = 2.0
	sprite.modulate = Color("76caff")


func start_dash(offset: Vector2, duration: float) -> void:
	dash_velocity = offset / duration
	dash_left = duration


func take_damage(amount: int) -> void:
	if dead:
		return

	health -= amount
	if health <= 0:
		dead = true
		struck.emit(amount)
		died.emit(global_position, xp_value)
		queue_free()
	else:
		if form in [Bestiary.ECLIPSE_LORD, Bestiary.FALLEN_ANGEL] and not enraged and health * 10 <= max_health * 3:
			enraged = true
			if chill_time <= 0:
				sprite.modulate = Color(1.5, 0.78, 0.74)
			special_cooldown = minf(special_cooldown, 1.0)
		struck.emit(amount)
		hit_flash_time = 0.09
		sprite.self_modulate = Color(2.1, 0.85, 0.72)
		sprite.pause()
		if is_boss:
			queue_redraw()


func _apply_contact_damage() -> void:
	if target.has_method("take_damage"):
		target.take_damage(contact_damage)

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


func _draw() -> void:
	if is_elite or enraged:
		var aura := Color("ff6742") if enraged else Color("bf79ff")
		var foot := Vector2(0, shadow.position.y)
		draw_set_transform(foot, 0, Vector2(1, 0.39))
		draw_circle(Vector2.ZERO, 24, Color(aura, 0.24))
		draw_arc(Vector2.ZERO, 23, 0, TAU, 36, aura, 2.5)
		draw_arc(Vector2.ZERO, 27, 0, TAU, 36, Color(aura, 0.46), 1.8)
		draw_set_transform(Vector2.ZERO)
		for side in [-1, 1]:
			var tip := Vector2(side * 20, -12)
			draw_colored_polygon(PackedVector2Array([
				tip + Vector2(0, -6), tip + Vector2(2, 0),
				tip + Vector2(0, 6), tip + Vector2(-2, 0),
			]), aura.lightened(0.28))
	if not is_boss:
		return
	if enraged:
		draw_rect(Rect2(-25, -43, 50, 8), Color("cd271f99"))
	draw_rect(Rect2(-22, -41, 44, 4), Color("100e19"))
	draw_rect(Rect2(-21, -40, 42.0 * health / max_health, 2), Color("ee785e"))
	for x in [-24, 24]:
		var point := Vector2(x, -39)
		draw_colored_polygon(PackedVector2Array([
			point + Vector2(-2, 0), point + Vector2(0, -2),
			point + Vector2(2, 0), point + Vector2(0, 2),
		]), Color("e8bf75"))
