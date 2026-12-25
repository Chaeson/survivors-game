extends Area2D

const Wardrobe = preload("res://scripts/wardrobe.gd")

@export var speed := 650.0
@export var lifetime := 1.25
@export var spin_speed := 18.0

## Drawn height on screen, in pixels, for each attack.
const ART := {
	&"sword": [preload("res://assets/sprites/fx/slash.png"), 78.0],
	&"magic": [preload("res://assets/sprites/fx/bolt.png"), 38.0],
	&"disc": [preload("res://assets/sprites/fx/disc.png"), 44.0],
}
const PALE_BOLT := preload("res://assets/sprites/fx/bolt_pale.png")
const SWORD_STRETCH := Vector2(1.85, 0.82)
## How far a costume pulls the effect towards its accent colour.
const COSTUME_TINT := 0.8

@onready var art: Sprite2D = $Art

var damage := 8
var direction := Vector2.RIGHT
var pierce := 0
var style: StringName = &"magic"
var costume := 0
var hit_targets: Dictionary = {}
var spent := false
var hunter := false
var returning_to: Node2D
var returning := false


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func setup(start: Vector2, aim_direction: Vector2, hit_damage: int, pierce_count: int, projectile_style: StringName = &"magic", skin := 0) -> void:
	global_position = start
	direction = aim_direction.normalized()
	damage = hit_damage
	pierce = pierce_count
	style = projectile_style
	costume = skin
	_apply_style()
	_dress()


func _process(delta: float) -> void:
	if style == &"disc" and is_instance_valid(returning_to) and lifetime <= 1.6:
		if not returning:
			returning = true
			hit_targets.clear()
		direction = global_position.direction_to(returning_to.global_position)
		if global_position.distance_to(returning_to.global_position) < 21.0:
			queue_free()
			return
	global_position += direction * speed * delta
	rotation += spin_speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		_hit(area)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		_hit(body)


func _hit(target: Node) -> void:
	var id := target.get_instance_id()
	if spent or hit_targets.has(id):
		return
	hit_targets[id] = true
	var marked := hunter and (target.is_in_group("elites") or target.is_in_group("bosses"))
	target.take_damage(ceili(damage * 1.5) if marked else damage)
	if pierce <= 0:
		spent = true
		queue_free()
	else:
		pierce -= 1


func _apply_style() -> void:
	match style:
		&"disc":
			speed = 490.0
			lifetime = 2.1
			pierce += 7
		&"sword":
			speed = 80.0
			lifetime = 0.14
			spin_speed = 0.0
			pierce += 4
			rotation = direction.angle()
			scale = SWORD_STRETCH
		&"magic":
			speed = 650.0
			lifetime = 1.25
			spin_speed = 18.0
			rotation = randf() * TAU
			scale = Vector2.ONE
		_:
			rotation = randf() * TAU



## The hit area keeps its shape; only the picture is sized and tinted here.
func _dress() -> void:
	var look: Array = ART.get(style, ART[&"magic"])
	var texture: Texture2D = look[0]
	if costume > 0 and style != &"sword" and style != &"disc":
		texture = PALE_BOLT
	art.texture = texture
	art.scale = Vector2.ONE * (look[1] / texture.get_height()) / scale
	art.self_modulate = Color.WHITE.lerp(Wardrobe.ACCENTS[costume], COSTUME_TINT) if costume > 0 else Color.WHITE
