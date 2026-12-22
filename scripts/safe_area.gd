extends MarginContainer
## Convert native screen pixels to the stretched Godot viewport coordinates.


func _ready() -> void:
	get_viewport().size_changed.connect(_update_insets)
	_update_insets()


func _update_insets() -> void:
	var top := 20
	var bottom := 24
	var left := 24
	var right := 24
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		var screen := Vector2(DisplayServer.screen_get_size())
		if screen.x > 0 and screen.y > 0 and safe.size.x > 0:
			var ratio := get_viewport_rect().size / screen
			left = maxi(left, ceili(safe.position.x * ratio.x) + 12)
			top = maxi(top, ceili(safe.position.y * ratio.y) + 12)
			right = maxi(right, ceili((screen.x - safe.end.x) * ratio.x) + 12)
			bottom = maxi(bottom, ceili((screen.y - safe.end.y) * ratio.y) + 12)
	add_theme_constant_override("margin_left", left)
	add_theme_constant_override("margin_right", right)
	add_theme_constant_override("margin_top", top)
	add_theme_constant_override("margin_bottom", bottom)
