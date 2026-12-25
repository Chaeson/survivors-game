extends Area2D
## Something on the ground the survivor has to walk over: a potion, a magnet,
## a bomb or a boss chest. Unlike gems it is never pulled in.
const Art = preload("res://scripts/fx_art.gd")
signal collected(kind: StringName)

const LAYER_PICKUP := 8
const MASK_PLAYER := 1
const RADIUS := 20.0
const PICTURE_HEIGHT := 36.0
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
	Art.stamp(self, Art.RING, Vector2(0, 14), 30.0, Color(0, 0, 0, 0.45), 0.0, 0.4)
	Art.stamp(self, Art.RING, bob, 46.0 + sin(age * 4.0) * 3.0, Color(tint, 0.55))
	Art.stamp(self, Art.DROPS[kind], bob, PICTURE_HEIGHT)
