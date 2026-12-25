extends RefCounted
## Every battle effect picture, and one way to put a picture on a canvas.
## Nothing in a fight is drawn with lines or shapes any more: add the picture
## here and stamp it. Pale pictures are greyscale so the caller can tint them.

const LANCE := preload("res://assets/sprites/fx/lance.png")
const METEOR := preload("res://assets/sprites/fx/meteor.png")
const BLAST := preload("res://assets/sprites/fx/blast.png")
const THORNS := preload("res://assets/sprites/fx/thorns.png")
const WISP := preload("res://assets/sprites/fx/wisp.png")
const RING := preload("res://assets/sprites/fx/ring.png")
const WARD := preload("res://assets/sprites/fx/ward.png")
const LIGHTNING := preload("res://assets/sprites/fx/lightning.png")
const ORB := preload("res://assets/sprites/fx/orb.png")
const RUNE := preload("res://assets/sprites/fx/rune.png")
const SPIKES := preload("res://assets/sprites/fx/spikes.png")
const SPARK := preload("res://assets/sprites/fx/spark.png")
const DROPS := {
	&"heal": preload("res://assets/sprites/fx/potion.png"),
	&"magnet": preload("res://assets/sprites/fx/magnet.png"),
	&"bomb": preload("res://assets/sprites/fx/bomb.png"),
	&"chest": preload("res://assets/sprites/fx/chest.png"),
}


## Draws `picture` centred on `at`, `height` pixels tall, during the canvas' _draw.
static func stamp(canvas: CanvasItem, picture: Texture2D, at: Vector2, height: float,
		tint := Color.WHITE, turn := 0.0, squash := 1.0) -> void:
	if height <= 0.0 or tint.a <= 0.0:
		return
	var size := Vector2(height * picture.get_width() / picture.get_height(), height)
	canvas.draw_set_transform(at, turn, Vector2(1.0, squash))
	canvas.draw_texture_rect(picture, Rect2(-size * 0.5, size), false, tint)
	canvas.draw_set_transform(Vector2.ZERO)


## A sprite of `picture` stretched to `size`, for effects that tween on their own.
static func sprite(picture: Texture2D, size: Vector2, tint := Color.WHITE) -> Sprite2D:
	var node := Sprite2D.new()
	node.texture = picture
	node.scale = size / picture.get_size()
	node.modulate = tint
	return node
