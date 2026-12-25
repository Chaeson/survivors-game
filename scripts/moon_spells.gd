extends Node2D
## Run-only area spells. The World pauses their cooldowns and animations together.

const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const ICE := Color("87ddff")
const BOLT := Color("b6a0ff")
const THORNS := Color("ff9d80")

signal cast(id: StringName)

@onready var player = %Player
@onready var enemies: Node2D = %Enemies

var chain_time := 0.0
var frost_time := 0.0
var feast_kills := 0
var collected_gems := 0
var xp_remainder := 0
var upgrades: RunUpgrades


func _ready() -> void:
	player.hurt.connect(_on_hurt)


func tick(delta: float) -> void:
	if upgrades.rank("chain"):
		chain_time -= delta
		if chain_time <= 0:
			chain_time = 3.0 if chain_lightning() else 0.25
	if upgrades.rank("frost"):
		frost_time -= delta
		if frost_time <= 0:
			frost_time = 5.0
			pulse(210, 0, ICE)
			cast.emit(&"frost")


func _on_hurt() -> void:
	if upgrades.rank("thorns"):
		pulse(135, 32, THORNS)
		cast.emit(&"thorns")


func on_kill() -> void:
	if not upgrades.rank("feast") or player.dying:
		return
	feast_kills += 1
	if feast_kills == 10:
		feast_kills = 0
		if player.health < player.max_health:
			player.heal(5)
			cast.emit(&"heal")
			ring(45, Color("75f5a4"))


func collect_xp(value: int) -> int:
	if upgrades.rank("burst"):
		collected_gems += 1
	if not upgrades.rank("wisdom"):
		return value
	xp_remainder += value
	var bonus := floori(xp_remainder / 4.0)
	xp_remainder %= 4
	return value + bonus


func pulse(radius: float, power: int, color: Color) -> void:
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		if player.global_position.distance_squared_to(enemy.global_position) <= radius * radius:
			if power > 0:
				enemy.take_damage(power)
			else:
				enemy.chill()
	ring(radius, color)


func ring(radius: float, color: Color) -> void:
	var arc := Line2D.new()
	arc.position = player.position
	arc.width = 3.0
	arc.default_color = color
	for i in 49:
		arc.add_point(Vector2.RIGHT.rotated(i * TAU / 48.0) * radius)
	add_child(arc)
	arc.scale = Vector2.ONE * 0.68
	var animation := arc.create_tween()
	animation.tween_property(arc, "scale", Vector2.ONE, 0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	animation.parallel().tween_property(arc, "modulate:a", 0.0, 0.4)
	animation.tween_callback(arc.queue_free)


func chain_lightning() -> bool:
	var point: Vector2 = player.global_position
	var struck: Array[Node2D] = []
	var targets := enemies.get_children()
	for jump in 3:
		var best := 360.0 if jump == 0 else 185.0
		var nearest: Node2D
		for enemy in targets:
			if enemy.dead or enemy.is_queued_for_deletion() or enemy in struck:
				continue
			var distance := point.distance_to(enemy.global_position)
			if distance <= best:
				best = distance
				nearest = enemy
		if nearest == null:
			break
		struck.append(nearest)
		_bolt(point, nearest.global_position)
		point = nearest.global_position
		nearest.take_damage(24)
	if not struck.is_empty():
		cast.emit(&"chain")
	return not struck.is_empty()


func _bolt(start: Vector2, finish: Vector2) -> void:
	var outer := Line2D.new()
	var side := start.direction_to(finish).orthogonal()
	outer.add_point(to_local(start))
	for i in range(1, 6):
		outer.add_point(to_local(start.lerp(finish, i / 6.0)) + side * (7 if i % 2 else -5))
	outer.add_point(to_local(finish))
	outer.width = 8
	outer.default_color = Color(BOLT, 0.52)
	var core := Line2D.new()
	core.points = outer.points
	core.width = 2.5
	core.default_color = Color("f2edff")
	outer.add_child(core)
	add_child(outer)
	var flash := outer.create_tween()
	flash.tween_property(outer, "modulate:a", 0.0, 0.32)
	flash.tween_callback(outer.queue_free)
