extends Node2D
## Two slow crescents circle the survivor. Damage ticks are independent of frame rate.
const BLADE := preload("res://assets/sprites/fx/orbit_blade.png")
const RADIUS := 86.0
const BLADE_HEIGHT := 62.0
const REACH_SQUARED := 1156.0
const SPIN := 3.2
const TICK := 0.18
const DAMAGE := 9

var cooldown := 0.0
var angle := 0.0


func _ready() -> void:
	for phase in [0.0, PI]:
		var blade := Sprite2D.new()
		blade.texture = BLADE
		blade.scale = Vector2.ONE * BLADE_HEIGHT / BLADE.get_height()
		blade.position = Vector2.RIGHT.rotated(phase) * RADIUS
		# The art bulges to the right, so each blade faces away from the survivor.
		blade.rotation = phase
		add_child(blade)


func _physics_process(delta: float) -> void:
	angle = fmod(angle + delta * SPIN, TAU)
	rotation = angle
	cooldown -= delta
	if cooldown > 0.0:
		return
	cooldown = TICK
	var arm := Vector2.RIGHT.rotated(angle) * RADIUS
	for mob in get_tree().get_nodes_in_group("enemies"):
		var offset: Vector2 = mob.global_position - global_position
		if (offset - arm).length_squared() < REACH_SQUARED or (offset + arm).length_squared() < REACH_SQUARED:
			mob.take_damage(DAMAGE)
