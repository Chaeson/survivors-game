extends CharacterBody2D

signal died
signal health_changed(current: int, maximum: int)
signal xp_changed(current: int, required: int, level: int)
signal leveled_up(level: int)
signal death_animation_finished

enum WeaponType { SWORD, STAFF, MAGIC, DISC }

@export var max_health := 100
@export var move_speed := 240.0
@export var magnet_radius := 96.0
@export var weapon_type := WeaponType.SWORD
@export_file("*.png") var lpc_sheet_path := "res://assets/sprites/player/lpc/player_sheet.png"

@onready var visual: AnimatedSprite2D = $Visual

const WEAPON_ACTIONS := {
	WeaponType.SWORD: "slash",
	WeaponType.STAFF: "spellcast",
	WeaponType.MAGIC: "spellcast",
	WeaponType.DISC: "shoot",
}

var health := max_health
var level := 1
var xp := 0
var xp_required := 10
var invulnerable_time := 0.0
var hit_flash_time := 0.0
var dying := false
var mobile_input: Control
var attack_time := 0.0


func _ready() -> void:
	add_to_group("player")
	if visual.has_method("configure"):
		visual.configure(lpc_sheet_path)
	health_changed.emit(health, max_health)
	xp_changed.emit(xp, xp_required, level)


func _physics_process(delta: float) -> void:
	if dying:
		velocity = Vector2.ZERO
		return

	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if is_instance_valid(mobile_input) and mobile_input.direction.length_squared() > 0.0:
		input_vector = mobile_input.direction
	velocity = input_vector * move_speed
	move_and_slide()
	invulnerable_time = maxf(0.0, invulnerable_time - delta)
	hit_flash_time = maxf(0.0, hit_flash_time - delta)
	attack_time = maxf(0.0, attack_time - delta)
	visual.modulate.a = 0.55 if invulnerable_time > 0.0 else 1.0
	visual.self_modulate = Color(1.8, 0.75, 0.75) if hit_flash_time > 0.0 else Color.WHITE

	if hit_flash_time <= 0.0 and attack_time <= 0.0 and visual.has_method("play_move"):
		visual.play_move(input_vector)


func take_damage(amount: int, use_invulnerability := true) -> void:
	if dying:
		return

	if use_invulnerability and invulnerable_time > 0.0:
		return

	health = maxi(0, health - amount)
	if use_invulnerability:
		invulnerable_time = 0.45
	hit_flash_time = 0.16
	if visual.has_method("play_hurt"):
		visual.play_hurt()
	health_changed.emit(health, max_health)

	if health <= 0:
		died.emit()


func play_death() -> void:
	if dying:
		return

	dying = true
	velocity = Vector2.ZERO
	hit_flash_time = 0.0
	if visual.has_method("play_death_pose"):
		visual.play_death_pose()
	await get_tree().create_timer(0.55).timeout
	death_animation_finished.emit()


func play_attack(aim_direction: Vector2) -> void:
	if dying:
		return

	var action: String = WEAPON_ACTIONS.get(weapon_type, "slash")
	attack_time = 0.29
	if visual.has_method("play_action"):
		visual.play_action(action, aim_direction)


func weapon_projectile_style() -> StringName:
	match weapon_type:
		WeaponType.SWORD:
			return &"sword"
		WeaponType.STAFF:
			return &"magic"
		WeaponType.DISC:
			return &"disc"
		WeaponType.MAGIC:
			return &"magic"
		_:
			return &"magic"


func configure_loadout(selected_weapon_type: int, selected_sheet_path := "", skin := 0) -> void:
	weapon_type = selected_weapon_type
	var colors := [Color("e7c692"), Color("96c9de"), Color("bea5e0")]
	visual.modulate = colors[clampi(selected_weapon_type, 0, 2)]
	if selected_sheet_path != "":
		lpc_sheet_path = selected_sheet_path
	if visual.has_method("configure_survivor"):
		visual.configure_survivor(selected_weapon_type, lpc_sheet_path, skin)
		visual.modulate = Color.WHITE
	elif visual.has_method("configure"):
		visual.configure(lpc_sheet_path)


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
