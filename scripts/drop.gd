extends Area2D
## Something on the ground the survivor has to walk over: a potion, a magnet,
## a bomb or a boss chest. Unlike gems it is never pulled in.
signal collected(kind: StringName)

const LAYER_PICKUP := 8
const MASK_PLAYER := 1
const RADIUS := 20.0
const TINTS := {&"heal": Color("ff7d8c"), &"magnet": Color("7fd6ff"), &"bomb": Color("ffb35c"), &"chest": Color("ffd36b")}

var kind: StringName = &"heal"
var age := 0.0
var taken := false


func setup(what: StringName, at: Vector2) -> void:
	kind = what
	position = at
	collision_layer = LAYER_PICKUP
	collision_mask = MASK_PLAYER
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = RADIUS
	add_child(shape)
	body_entered.connect(_touch)
	area_entered.connect(_touch)


func _touch(other: Node) -> void:
	if taken or not other.is_in_group("player"):
		return
	taken = true
	collected.emit(kind)
	queue_free()


func _process(delta: float) -> void:
	age += delta
	queue_redraw()


func _draw() -> void:
	var tint: Color = TINTS[kind]
	var bob := Vector2(0, sin(age * 3.2) * 3.0)
	draw_circle(Vector2(0, 14), 13.0, Color(0, 0, 0, 0.28))
	draw_arc(bob, 19.0 + sin(age * 4.0) * 1.5, 0, TAU, 32, Color(tint, 0.45), 2.0, true)
	draw_set_transform(bob)
	match kind:
		&"heal":
			draw_circle(Vector2(0, 3), 10.0, tint)
			draw_rect(Rect2(-4, -13, 8, 9), tint.lightened(0.35))
			draw_rect(Rect2(-2, -1, 4, 9), Color.WHITE)
			draw_rect(Rect2(-5, 2, 10, 3), Color.WHITE)
		&"magnet":
			draw_arc(Vector2(0, 0), 9.0, 0, PI, 20, tint, 6.0, true)
			for x in [-9.0, 9.0]:
				draw_line(Vector2(x, 0), Vector2(x, -10), tint, 6.0)
				draw_line(Vector2(x - 3, -12), Vector2(x + 3, -12), Color.WHITE, 3.0)
		&"bomb":
			draw_circle(Vector2(0, 3), 10.5, Color("2a2f3a"))
			draw_arc(Vector2(0, 3), 10.5, 0, TAU, 28, tint, 2.0, true)
			draw_line(Vector2(4, -6), Vector2(9, -13), tint, 2.5, true)
			draw_circle(Vector2(9, -13), 3.0 + sin(age * 14.0), Color("fff2b0"))
		&"chest":
			draw_rect(Rect2(-14, -4, 28, 15), Color("7a4a24"))
			draw_rect(Rect2(-14, -12, 28, 9), Color("9a6230"))
			draw_rect(Rect2(-14, -5, 28, 2.5), tint)
			draw_rect(Rect2(-3, -7, 6, 8), tint)
			draw_rect(Rect2(-14, -12, 28, 23), tint, false, 2.0)
