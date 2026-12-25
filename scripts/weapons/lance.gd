extends Node2D
## Frost lance weapon: flies straight, passes through everything and chills what it touches.

const SPEED := 780.0
const LIFE := 0.75
const LENGTH := 74.0
const ICE := Color("9be6ff")
const EDGE := Color("f0fbff")

var enemies: Node2D
var damage := 22
var width := 26.0
var direction := Vector2.RIGHT
var age := 0.0
var touched := {}


func setup(targets: Node2D, at: Vector2, aim: Vector2, power: int, thickness: float) -> void:
	enemies = targets
	global_position = at
	direction = aim.normalized()
	rotation = direction.angle()
	damage = power
	width = thickness


func _process(delta: float) -> void:
	age += delta
	if age >= LIFE:
		queue_free()
		return
	var from := global_position
	global_position += direction * SPEED * delta
	_pierce(from, global_position + direction * LENGTH * 0.5)
	queue_redraw()


func _pierce(from: Vector2, to: Vector2) -> void:
	for enemy in enemies.get_children():
		var id := enemy.get_instance_id()
		if touched.has(id) or enemy.dead or enemy.is_queued_for_deletion():
			continue
		var closest := Geometry2D.get_closest_point_to_segment(enemy.global_position, from, to)
		if closest.distance_to(enemy.global_position) <= width:
			touched[id] = true
			enemy.take_damage(damage)
			if not enemy.dead:
				enemy.chill()


func _draw() -> void:
	var alpha := clampf((LIFE - age) / 0.2, 0.0, 1.0)
	var half := width * 0.38
	var shape := PackedVector2Array([Vector2(LENGTH * 0.5, 0), Vector2(-LENGTH * 0.2, -half),
		Vector2(-LENGTH * 0.5, 0), Vector2(-LENGTH * 0.2, half)])
	draw_colored_polygon(shape, Color(ICE, 0.85 * alpha))
	draw_line(Vector2(-LENGTH * 0.5, 0), Vector2(LENGTH * 0.5, 0), Color(EDGE, alpha), 2.5, true)
	draw_line(Vector2(-LENGTH * 1.3, 0), Vector2(-LENGTH * 0.5, 0), Color(ICE, 0.35 * alpha), half, true)
