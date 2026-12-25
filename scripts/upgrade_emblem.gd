extends Control
## Small, resolution-independent glyphs for the upgrade cards.

var id: String
var tint: Color


func stroke(points: PackedVector2Array, width := 2.6) -> void:
	draw_polyline(points, tint, width, true)


func ray(a: Vector2, b: Vector2) -> void:
	draw_line(a, b, tint, 2.5, true)


func _draw() -> void:
	draw_set_transform(Vector2(30, 30))
	draw_circle(Vector2.ZERO, 29, Color("071818"), true, -1, true)
	draw_arc(Vector2.ZERO, 29, 0, TAU, 48, Color(tint, 0.45), 1.6, true)
	draw_arc(Vector2.ZERO, 25, 0, TAU, 48, Color(tint, 0.16), 1.0, true)
	# An evolution wears its weapon's glyph inside a crown of rays.
	var glyph := id
	if id.ends_with("_x"):
		glyph = id.trim_suffix("_x")
		for i in 12:
			var axis := Vector2.UP.rotated(i * TAU / 12)
			draw_line(axis * 24, axis * 29, tint, 2.0, true)
	match glyph:
		"damage":
			stroke([Vector2(-7, 4), Vector2(8, -12), Vector2(16, -15), Vector2(13, -7), Vector2(-3, 8)])
			ray(Vector2(-12, 0), Vector2(0, 12))
			ray(Vector2(-5, 5), Vector2(-15, 15))
		"fire_rate", "speed":
			for i in [-1, 0, 1]:
				var x := float(i) * 10
				stroke([Vector2(x - 4, -10), Vector2(x + 4, 0), Vector2(x - 4, 10)] if id == "fire_rate" else
					[Vector2(-10, x + 5), Vector2(0, x - 3), Vector2(10, x + 5)])
		"pierce", "echo":
			ray(Vector2(-17, 0), Vector2(17, 0))
			stroke([Vector2(8, -8), Vector2(17, 0), Vector2(8, 8)])
			if id == "echo":
				stroke([Vector2(-8, -8), Vector2(-17, 0), Vector2(-8, 8)])
			else:
				for x in [-7, 0]:
					ray(Vector2(x, -11), Vector2(x, 11))
		"surge", "burst", "thorns":
			var count := 4 if id == "surge" else 8
			for i in count:
				var axis := Vector2.RIGHT.rotated(i * TAU / count)
				var side := axis.orthogonal() * (5 if count == 4 else 3)
				var base := axis * (10 if id == "thorns" else 4)
				draw_colored_polygon(PackedVector2Array([base - side, axis * 19, base + side]), tint)
			draw_circle(Vector2.ZERO, 9 if id == "thorns" else 3, tint)
		"hunter":
			draw_arc(Vector2.ZERO, 12, 0, TAU, 40, tint, 2.3, true)
			draw_circle(Vector2.ZERO, 3, tint)
			for i in 4:
				var axis := Vector2.RIGHT.rotated(i * PI / 2)
				ray(axis * 9, axis * 18)
		"aura":
			for radius in [6, 11, 17]:
				draw_arc(Vector2.ZERO, radius, 0, TAU, 44, tint, 2, true)
		"chain":
			draw_colored_polygon(PackedVector2Array([Vector2(5, -19), Vector2(-13, 3), Vector2(-2, 3),
				Vector2(-6, 19), Vector2(13, -5), Vector2(2, -5)]), tint)
		"health":
			draw_rect(Rect2(-4, -15, 8, 30), tint)
			draw_rect(Rect2(-15, -4, 30, 8), tint)
		"ward":
			stroke([Vector2(0, -17), Vector2(14, -11), Vector2(12, 6), Vector2(0, 17),
				Vector2(-12, 6), Vector2(-14, -11), Vector2(0, -17)])
			draw_arc(Vector2(2, -2), 7, 0.6, 4.5, 24, tint, 3, true)
		"feast":
			draw_circle(Vector2(0, 5), 10, tint)
			draw_colored_polygon(PackedVector2Array([Vector2(-9, 1), Vector2(0, -17), Vector2(9, 1)]), tint)
			draw_arc(Vector2(0, 5), 6, 0.5, 1.8, 14, Color("143e36"), 2, true)
		"frost":
			for i in 6:
				var axis := Vector2.UP.rotated(i * TAU / 6)
				ray(Vector2.ZERO, axis * 18)
				var side := axis.orthogonal() * 5
				stroke([axis * 13 + side, axis * 8, axis * 13 - side], 2)
		"magnet":
			draw_arc(Vector2(0, 3), 11, 0, PI, 24, tint, 6, true)
			for x in [-11, 11]:
				draw_line(Vector2(x, 3), Vector2(x, -12), tint, 6)
				ray(Vector2(x - 3, -16), Vector2(x + 3, -16))
		"bramble":
			stroke([Vector2(-16, 14), Vector2(-6, 2), Vector2(4, 8), Vector2(15, -10)], 3)
			for point in [Vector2(-10, 7), Vector2(-1, 5), Vector2(9, -1)]:
				draw_colored_polygon(PackedVector2Array([point + Vector2(-4, 0), point + Vector2(1, -12), point + Vector2(4, 1)]), tint)
		"meteor":
			draw_circle(Vector2(-7, 8), 8, tint)
			for offset in [Vector2(0, 0), Vector2(6, 3), Vector2(-3, -6)]:
				ray(Vector2(-1, 2) + offset, Vector2(13, -14) + offset)
		"wisp":
			for point in [Vector2(-9, 6), Vector2(8, -8), Vector2(9, 10)]:
				draw_circle(point, 5, tint)
				draw_arc(point, 9, 0, TAU, 20, Color(tint, 0.5), 1.4, true)
		"lance":
			draw_colored_polygon(PackedVector2Array([Vector2(17, -17), Vector2(3, -9), Vector2(9, -3)]), tint)
			draw_line(Vector2(8, -8), Vector2(-16, 16), tint, 3.4, true)
			ray(Vector2(-9, 2), Vector2(-2, 9))
		"wisdom":
			stroke([Vector2(0, -17), Vector2(13, 0), Vector2(0, 17), Vector2(-13, 0), Vector2(0, -17)])
			ray(Vector2(0, -17), Vector2(0, 17))
			ray(Vector2(-13, 0), Vector2(13, 0))
