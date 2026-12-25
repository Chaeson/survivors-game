extends Node2D
## Bramble weapon: a patch of thorns that keeps hurting whatever stands in it.

const LIFE := 2.4
const TICK := 0.4
const FADE := 0.35
const GROUND := Color("2f6b3f")
const THORN := Color("b9f08a")

var enemies: Node2D
var radius := 60.0
var damage := 9
var chills := false
var age := 0.0
var tick_time := 0.0
var spikes := PackedVector2Array()


func setup(targets: Node2D, at: Vector2, reach: float, power: int, slow: bool) -> void:
	enemies = targets
	global_position = at
	radius = reach
	damage = power
	chills = slow
	for i in 14:
		spikes.append(Vector2.RIGHT.rotated(randf() * TAU) * radius * sqrt(randf()) * 0.86)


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
	draw_circle(Vector2.ZERO, radius * rise, Color(GROUND, 0.30 * alpha))
	draw_arc(Vector2.ZERO, radius * rise, 0, TAU, 40, Color(THORN, 0.55 * alpha), 2.0, true)
	for base in spikes:
		var tip := base + Vector2(0, -17.0 * rise)
		draw_colored_polygon(PackedVector2Array([base + Vector2(-4, 0), tip, base + Vector2(4, 0)]), Color(THORN, 0.9 * alpha))
