extends Node2D
## Scenery is decoration only. Rebuild the visible patch when the camera changes cells.

const GROUND := preload("res://assets/backgrounds/moonlit_forest.png")
const GROVE := preload("res://assets/backgrounds/grove.png")
const CATHEDRAL := preload("res://assets/backgrounds/cathedral.png")
const RELICS := preload("res://assets/backgrounds/relics.png")
const FROST_FLOOR := preload("res://assets/backgrounds/frost_floor.png")
const FROST_PROPS := preload("res://assets/backgrounds/frost_props.png")
const EMBER_FLOOR := preload("res://assets/backgrounds/ember_floor.png")
const EMBER_PROPS := preload("res://assets/backgrounds/ember_props.png")
var props: Texture2D = GROVE
var stage_tint := Color.WHITE
## Floor texture and the world width one repeat of it covers.
const GROUNDS := {"forest": [GROUND, 1152.0], "cathedral": [CATHEDRAL, 1000.0],
	"frost": [FROST_FLOOR, 1152.0], "ember": [EMBER_FLOOR, 1000.0]}
const PROPS := {"grove": GROVE, "relics": RELICS, "frost": FROST_PROPS, "ember": EMBER_PROPS}
const CELL := 270.0
const PROP_SIZE := [208, 190, 87, 94, 152, 98, 119, 88, 173]
const ORIGIN_PROPS := {
	Vector2i(-1, -2): 1, Vector2i(0, -2): 4, Vector2i(-1, -1): 0,
	Vector2i(0, -1): 3, Vector2i(-1, 0): 5, Vector2i(0, 0): 1,
	Vector2i(-1, 1): 6, Vector2i(0, 1): 2,
}

var _center := Vector2i.ZERO
var _radius := Vector2i.ZERO
var _lantern_light := GradientTexture2D.new()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_lantern_light.fill = GradientTexture2D.FILL_RADIAL
	_lantern_light.fill_from = Vector2(0.5, 0.5)
	_lantern_light.fill_to = Vector2(1.0, 0.5)
	_lantern_light.gradient = Gradient.new()
	_lantern_light.gradient.colors = PackedColorArray([Color("ffb75854"), Color("ffac4500")])
	$Ground.texture = GROUND
	$Ground.scale = Vector2.ONE * (1152.0 / GROUND.get_width())
	_refresh.call_deferred()
	get_viewport().size_changed.connect(_refresh)


func _process(_delta: float) -> void:
	_refresh()


## Dress the field for a stage from stages.gd.
func enter(stage: Dictionary) -> void:
	var ground: Array = GROUNDS[stage.ground]
	props = PROPS[stage.props]
	stage_tint = stage.tint
	$Ground.texture = ground[0]
	$Ground.scale = Vector2.ONE * (float(ground[1]) / ground[0].get_width())
	$Ground.modulate = stage_tint
	_radius = Vector2i.ZERO
	_refresh()


func _refresh() -> void:
	var camera := get_viewport().get_camera_2d()
	if not camera:
		return
	var center := Vector2i((camera.get_screen_center_position() / CELL).floor())
	var radius := Vector2i((get_viewport_rect().size / camera.zoom / (2.0 * CELL)).ceil()) + Vector2i(2, 2)
	if center == _center and radius == _radius:
		return
	_center = center
	_radius = radius
	var ground: Sprite2D = $Ground
	# Move only the draw bounds. UVs stay anchored to world space across cell boundaries.
	var patch := Vector2(_center) * CELL
	var extent := Vector2(_radius) * CELL
	ground.position = patch
	ground.region_rect = Rect2((patch - extent) / ground.scale + GROUND.get_size() * 0.5, extent * 2.0 / ground.scale)
	queue_redraw()


func _draw() -> void:
	var random := RandomNumberGenerator.new()
	for y in range(_center.y - _radius.y, _center.y + _radius.y + 1):
		for x in range(_center.x - _radius.x, _center.x + _radius.x + 1):
			var cell := Vector2i(x, y)
			random.seed = hash(cell) ^ 0x2612
			var index: int = ORIGIN_PROPS.get(cell, random.randi_range(0, 8))
			var point := (Vector2(cell) + Vector2(0.5, 0.5)) * CELL
			point += Vector2(random.randf_range(-72, 72), random.randf_range(-75, 75))
			if ORIGIN_PROPS.has(cell):
				point.x = signf(point.x) * random.randf_range(181, 259)
			var length: float = PROP_SIZE[index] * random.randf_range(0.87, 1.14)
			var rect := Rect2(point - Vector2.ONE * length * 0.5, Vector2.ONE * length)
			var piece := props.get_size() / 3.0
			var source := Rect2(Vector2(index % 3, floori(index / 3.0)) * piece, piece)
			var tint := Color("ccd9de") if index != 5 else Color("f1f2ec")
			draw_texture_rect_region(props, rect, source, tint * stage_tint)
			if index == 5:
				draw_texture_rect(_lantern_light, rect.grow(-length * 0.12), false)
