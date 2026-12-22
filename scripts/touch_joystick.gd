extends Control
## Floating stick uses only unhandled touches, so menus and buttons own their taps.

const RADIUS := 66.0
var direction := Vector2.ZERO
var enabled := false
var pointer := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or get_tree().paused:
		return
	if event is InputEventScreenTouch:
		if event.pressed and pointer == -1 and event.position.y > size.y * 0.30:
			pointer = event.index
			origin = event.position
			knob = origin
		elif not event.pressed and event.index == pointer:
			reset()
	elif event is InputEventScreenDrag and event.index == pointer:
		_update_direction(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# Touch already has an owner; don't handle its emulated mouse event twice.
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if event.pressed and pointer == -1 and event.position.y > size.y * 0.30:
			pointer = -2
			origin = event.position
			knob = origin
		elif not event.pressed and pointer == -2:
			reset()
	elif event is InputEventMouseMotion and pointer == -2:
		_update_direction(event.position)
	queue_redraw()


func _update_direction(point: Vector2) -> void:
	var offset := (point - origin).limit_length(RADIUS)
	knob = origin + offset
	direction = offset / RADIUS if offset.length() > 7.0 else Vector2.ZERO


func reset() -> void:
	pointer = -1
	direction = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if pointer == -1 or not enabled:
		return
	draw_circle(origin, RADIUS, Color(0.04, 0.10, 0.09, 0.6))
	draw_arc(origin, RADIUS, 0.0, TAU, 48, Color(0.78, 0.86, 0.69, 0.5), 2.0, true)
	draw_circle(knob, 24.0, Color(0.83, 0.88, 0.69, 0.75))
