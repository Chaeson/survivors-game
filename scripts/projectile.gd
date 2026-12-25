extends Area2D

const Wardrobe = preload("res://scripts/wardrobe.gd")

@export var speed := 650.0
@export var lifetime := 1.25
@export var spin_speed := 18.0

@onready var body: Polygon2D = $Body
@onready var core: Polygon2D = $Core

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
	if costume > 0:
		body.hide()
		core.hide()
		queue_redraw()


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
			body.hide()
			core.hide()
			queue_redraw()
		&"sword":
			speed = 80.0
			lifetime = 0.14
			spin_speed = 0.0
			pierce += 4
			rotation = direction.angle()
			scale = Vector2(1.85, 0.82)
			body.color = Color(0.92, 0.94, 1.0, 0.88)
			core.color = Color(0.35, 0.4, 0.62, 0.96)
		&"magic":
			speed = 650.0
			lifetime = 1.25
			spin_speed = 18.0
			rotation = randf() * TAU
			scale = Vector2.ONE
			body.color = Color(0.58, 0.78, 1.0, 1.0)
			core.color = Color(0.18, 0.24, 0.74, 1.0)
		_:
			rotation = randf() * TAU

func _draw() -> void:
	if costume > 0:
		_draw_costume_attack()
	elif style == &"disc":
		draw_arc(Vector2.ZERO, 14, 0, TAU, 24, Color("542c20"), 8)
		draw_arc(Vector2.ZERO, 14, 0, TAU, 24, Color("edbf68"), 4)
		for i in range(3):
			draw_arc(Vector2.ZERO, 17, i * TAU / 3, i * TAU / 3 + 1.5, 9, Color("66fbff"), 3)


func _draw_costume_attack() -> void:
	var tint: Color = Wardrobe.ACCENTS[costume]
	var edge := tint.lerp(Color.WHITE, 0.68)
	var shade := tint.darkened(0.64)
	if style == &"sword":
		# The collision area stays fixed while the slash follows the equipped blade.
		draw_arc(Vector2(-13, 0), 22, -1.36, 1.36, 18, shade, 8)
		draw_arc(Vector2(-13, 0), 23, -1.36, 1.36, 18, tint, 5)
		draw_arc(Vector2(-13, 0), 25, -1.24, 1.24, 18, edge, 2)
		return
	var ring := style == &"disc"
	var radius := 13.0 if ring else 7.0
	if not ring:
		draw_circle(Vector2.ZERO, radius, shade if costume == 3 else edge)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 24, shade, 6)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 24, tint, 3)
	# Ice facets, a sunburst or three swept hooks, all on the same trajectory.
	var points: int = [0, 6, 10, 3][costume]
	for i in points:
		var axis := Vector2.RIGHT.rotated(i * TAU / points)
		var side := axis.orthogonal()
		var root := axis * radius
		var tip := axis * (radius + (5 if costume == 2 else 8))
		if costume == 3:
			tip += side * 8
		draw_colored_polygon(PackedVector2Array([root - side * 3, tip, root + side * 3]), tint)
		draw_line(root, tip, edge, 1.4)
