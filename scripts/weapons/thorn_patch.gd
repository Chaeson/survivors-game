extends Node2D
## Bramble weapon: a patch of thorns that keeps hurting whatever stands in it.
const Art = preload("res://scripts/fx_art.gd")

const LIFE := 2.4
const TICK := 0.4
const FADE := 0.35
## Frost brambles are the same picture, cooled.
const FROST := Color("a8e4ff")

var enemies: Node2D
var radius := 60.0
var damage := 9
var chills := false
var age := 0.0
var tick_time := 0.0


func setup(targets: Node2D, at: Vector2, reach: float, power: int, slow: bool) -> void:
	enemies = targets
	global_position = at
	radius = reach
	damage = power
	chills = slow


func _process(delta: float) -> void:
	age += delta
	tick_time -= delta
	if tick_time <= 0.0:
		tick_time = TICK
		_bite()
	if age >= LIFE:
		queue_free()
	queue_redraw()


func _bite() -> void:
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		if global_position.distance_squared_to(enemy.global_position) <= radius * radius:
			enemy.take_damage(damage)
			if chills and not enemy.dead:
				enemy.chill()


func _draw() -> void:
	var rise := minf(1.0, age / 0.16)
	var alpha := clampf((LIFE - age) / FADE, 0.0, 1.0)
	Art.stamp(self, Art.THORNS, Vector2.ZERO, radius * 2.2 * rise, Color(FROST if chills else Color.WHITE, alpha))
