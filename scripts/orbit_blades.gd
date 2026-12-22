extends Node2D
## Two slow crescents circle the survivor. Damage ticks are independent of frame rate.
var cooldown := 0.0
var angle := 0.0


func _physics_process(delta: float) -> void:
	angle = fmod(angle + delta * 3.2, TAU)
	rotation = angle
	cooldown -= delta
	if cooldown > 0.0:
		return
	cooldown = 0.18
	var arm := Vector2.RIGHT.rotated(angle) * 86.0
	for mob in get_tree().get_nodes_in_group("enemies"):
		var offset: Vector2 = mob.global_position - global_position
		if (offset - arm).length_squared() < 1156 or (offset + arm).length_squared() < 1156:
			mob.take_damage(9)


func _draw() -> void:
	for phase in [0.0, PI]:
		var center := Vector2.RIGHT.rotated(phase) * 86.0
		draw_arc(Vector2.ZERO, 86, phase - 0.67, phase, 18, Color("76eee07a"), 3)
		draw_arc(center, 12, phase - 1.6, phase + 1.7, 16, Color("6ccfcd"), 6)
		draw_arc(center, 14, phase - 1.7, phase + 1.9, 16, Color("ffedb5"), 2)
