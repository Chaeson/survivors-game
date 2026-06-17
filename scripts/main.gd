extends Node2D

@export var enemy_scene: PackedScene = preload("res://scenes/enemy.tscn")
@export var projectile_scene: PackedScene = preload("res://scenes/projectile.tscn")
@export var xp_gem_scene: PackedScene = preload("res://scenes/xp_gem.tscn")

@onready var player: CharacterBody2D = %Player
@onready var enemies: Node2D = %Enemies
@onready var projectiles: Node2D = %Projectiles
@onready var pickups: Node2D = %Pickups
@onready var health_label: Label = %HealthLabel
@onready var level_label: Label = %LevelLabel
@onready var xp_bar: ProgressBar = %XPBar
@onready var timer_label: Label = %TimerLabel
@onready var kill_label: Label = %KillLabel
@onready var message_label: Label = %MessageLabel
@onready var upgrade_panel: Control = %UpgradePanel

var elapsed := 0.0
var spawn_timer := 0.0
var shoot_timer := 0.0
var damage := 8
var fire_interval := 0.72
var pierce := 0
var kills := 0
var game_over := false
var can_restart := false
var next_boss_time := 45.0
var boss_interval := 60.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = false
	randomize()
	player.health_changed.connect(_on_player_health_changed)
	player.xp_changed.connect(_on_player_xp_changed)
	player.leveled_up.connect(_on_player_leveled_up)
	player.died.connect(_on_player_died)
	upgrade_panel.upgrade_selected.connect(_on_upgrade_selected)
	message_label.hide()


func _process(delta: float) -> void:
	if game_over:
		if can_restart and Input.is_action_just_pressed("ui_accept"):
			get_tree().paused = false
			get_tree().reload_current_scene()
		return

	if get_tree().paused:
		return

	elapsed += delta
	spawn_timer -= delta
	shoot_timer -= delta

	if spawn_timer <= 0.0:
		_spawn_wave()
		var level := _enemy_level()
		spawn_timer = maxf(0.22, 1.18 - float(level - 1) * 0.09)

	if elapsed >= next_boss_time:
		_spawn_boss()
		next_boss_time += boss_interval

	if shoot_timer <= 0.0:
		_fire_at_nearest_enemy()
		shoot_timer = fire_interval

	timer_label.text = _format_time(elapsed)


func _spawn_wave() -> void:
	var level := _enemy_level()
	var count := 1 + int(float(level - 1) * 0.65)
	if randf() < 0.20 + float(level - 1) * 0.05:
		count += 1

	for i in range(count):
		_spawn_enemy(level, false)


func _spawn_boss() -> void:
	_spawn_enemy(_enemy_level() + 1, true)


func _spawn_enemy(level: int, boss: bool) -> void:
	var enemy := enemy_scene.instantiate()
	var angle := randf() * TAU
	var distance := randf_range(620.0, 760.0) if boss else randf_range(430.0, 560.0)
	enemy.global_position = player.global_position + Vector2.RIGHT.rotated(angle) * distance
	enemy.died.connect(_on_enemy_died)
	enemies.add_child(enemy)
	enemy.setup(player, level, boss)


func _fire_at_nearest_enemy() -> void:
	var nearest: Node2D
	var nearest_distance := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		var distance := player.global_position.distance_squared_to(enemy.global_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance

	if nearest == null:
		return

	var projectile := projectile_scene.instantiate()
	var direction := player.global_position.direction_to(nearest.global_position)
	projectile.setup(player.global_position + direction * 26.0, direction, damage, pierce)
	projectiles.add_child(projectile)


func _on_enemy_died(enemy_position: Vector2, xp_value: int) -> void:
	if game_over:
		return

	kills += 1
	kill_label.text = "처치 %d" % kills

	var gem := xp_gem_scene.instantiate()
	gem.global_position = enemy_position
	gem.setup(xp_value, player)
	gem.collected.connect(_on_xp_collected)
	pickups.add_child(gem)


func _on_xp_collected(value: int) -> void:
	if game_over:
		return

	player.add_xp(value)


func _on_player_health_changed(current: int, maximum: int) -> void:
	health_label.text = "체력 %d / %d" % [current, maximum]


func _on_player_xp_changed(current: int, required: int, level: int) -> void:
	level_label.text = "레벨 %d" % level
	xp_bar.max_value = required
	xp_bar.value = current


func _on_player_leveled_up(level: int) -> void:
	upgrade_panel.show_choices(level)


func _on_upgrade_selected(upgrade_id: String) -> void:
	match upgrade_id:
		"damage":
			damage += 4
		"fire_rate":
			fire_interval = maxf(0.18, fire_interval * 0.84)
		"pierce":
			pierce += 1
		_:
			player.apply_upgrade(upgrade_id)


func _on_player_died() -> void:
	if game_over:
		return

	game_over = true
	can_restart = false
	_stop_gameplay_nodes()
	player.play_death()
	await player.death_animation_finished
	get_tree().paused = true
	message_label.text = "게임 오버\n생존 시간 %s  처치 %d\nEnter로 재시작" % [_format_time(elapsed), kills]
	message_label.show()
	can_restart = true


func _stop_gameplay_nodes() -> void:
	enemies.process_mode = Node.PROCESS_MODE_DISABLED
	projectiles.process_mode = Node.PROCESS_MODE_DISABLED
	pickups.process_mode = Node.PROCESS_MODE_DISABLED

	for enemy in enemies.get_children():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED

	for projectile in projectiles.get_children():
		projectile.process_mode = Node.PROCESS_MODE_DISABLED

	for pickup in pickups.get_children():
		pickup.process_mode = Node.PROCESS_MODE_DISABLED


func _enemy_level() -> int:
	return 1 + int(elapsed / 30.0)


func _format_time(seconds: float) -> String:
	var total := int(seconds)
	return "%02d:%02d" % [int(total / 60), total % 60]
