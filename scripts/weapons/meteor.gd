extends Node2D
## Falling star weapon: a marked circle, then one heavy blow to everything inside it.
signal landed

const DELAY := 0.55
const GLOW := 0.3
const MARK := Color("ffd98a")
const CORE := Color("fff6d8")

var enemies: Node2D
var radius := 72.0
var damage := 40
var age := 0.0
var struck := false


func setup(targets: Node2D, at: Vector2, reach: float, power: int) -> void:
	enemies = targets
	global_position = at
	radius = reach
	damage = power


func _process(delta: float) -> void:
	age += delta
	if not struck and age >= DELAY:
		struck = true
		_strike()
	if age >= DELAY + GLOW:
		queue_free()
	queue_redraw()


func _strike() -> void:
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		if global_position.distance_squared_to(enemy.global_position) <= radius * radius:
			enemy.take_damage(damage)
	landed.emit()


func _draw() -> void:
	if not struck:
		var closing := age / DELAY
		draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(MARK, 0.35 + 0.4 * closing), 2.0, true)
		draw_circle(Vector2.ZERO, radius * closing, Color(MARK, 0.10))
		# The star itself, dropping in from the upper right.
		var star := Vector2(170, -430) * (1.0 - closing)
		draw_line(star + Vector2(46, -116), star, Color(MARK, 0.55), 5.0, true)
		draw_circle(star, 9.0, CORE)
		return
	var fade := 1.0 - (age - DELAY) / GLOW
	draw_circle(Vector2.ZERO, radius, Color(MARK, 0.45 * fade))
	draw_circle(Vector2.ZERO, radius * 0.55, Color(CORE, 0.6 * fade))
	draw_arc(Vector2.ZERO, radius * (1.25 - 0.25 * fade), 0, TAU, 48, Color(CORE, fade), 3.0, true)
