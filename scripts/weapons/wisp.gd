extends Node2D
## Firefly weapon: a small light that curves toward the nearest enemy and bursts on it.
const Art = preload("res://scripts/fx_art.gd")

const SPEED := 340.0
const TURN := 7.0
const LIFE := 2.2
const REACH := 22.0
const TRAIL := 7

var enemies: Node2D
var damage := 14
var heading := Vector2.RIGHT
var age := 0.0
var trail: Array[Vector2] = []


func setup(targets: Node2D, at: Vector2, power: int, direction: Vector2) -> void:
	enemies = targets
	global_position = at
	damage = power
	heading = direction.normalized()


func _process(delta: float) -> void:
	age += delta
	if age >= LIFE:
		queue_free()
		return
	var prey := _nearest()
	if prey != null:
		var wanted := global_position.direction_to(prey.global_position)
		heading = heading.slerp(wanted, minf(1.0, TURN * delta)).normalized()
		if global_position.distance_to(prey.global_position) <= REACH + SPEED * delta:
			prey.take_damage(damage)
			queue_free()
			return
	trail.push_front(global_position)
	if trail.size() > TRAIL:
		trail.pop_back()
	global_position += heading * SPEED * delta
	queue_redraw()


func _nearest() -> Node2D:
	var best: Node2D
	var best_distance := INF
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		var distance := global_position.distance_squared_to(enemy.global_position)
		if distance < best_distance:
			best = enemy
			best_distance = distance
	return best


func _draw() -> void:
	for i in trail.size():
		var fade := 1.0 - float(i + 1) / (TRAIL + 1)
		Art.stamp(self, Art.WISP, to_local(trail[i]), 16.0 * fade, Color(1, 1, 1, 0.5 * fade))
	Art.stamp(self, Art.WISP, Vector2(0, -4), 40.0)
