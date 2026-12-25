extends Node2D
## Short-lived costume particles follow the footsteps in world space.
const Art = preload("res://scripts/fx_art.gd")
const Wardrobe = preload("res://scripts/wardrobe.gd")
const LIFETIME := 0.28
const SPACING := 17.0

var skin := 0
var last := Vector2.ZERO
var age := 0.0
var steps: Array[Vector2] = []
var times: Array[float] = []


func _ready() -> void:
	show_behind_parent = true
	last = global_position


func _physics_process(delta: float) -> void:
	if steps.is_empty() and last.distance_squared_to(global_position) < SPACING * SPACING:
		return
	age += delta
	while not times.is_empty() and age - times[0] >= LIFETIME:
		steps.pop_front()
		times.pop_front()
	if last.distance_squared_to(global_position) >= SPACING * SPACING:
		last = global_position
		steps.append(global_position + Vector2(0, 39))
		times.append(age)
	queue_redraw()


func _draw() -> void:
	for index in steps.size():
		var fraction := (age - times[index]) / LIFETIME
		var tint := Color(Wardrobe.ACCENTS[skin], (1.0 - fraction) * 0.78)
		var point := to_local(steps[index]) + Vector2(5.0 * sin(times[index] * 40.0), -19.0 * fraction)
		Art.stamp(self, Art.SPARK, point, 15.0 * (1.0 - fraction), tint)
