extends RefCounted

const INK := Color("eceddb")
const MUTED := Color("a4b6a8")
const GOLD := Color("d4b774")
const GREEN := Color("70bc9a")
const PANEL := Color("142923")


static func panel(color: Color = PANEL, border: Color = Color("355145")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style


static func make_theme() -> Theme:
	var result := Theme.new()
	var font := FontVariation.new()
	font.base_font = preload("res://assets/fonts/NotoSansKR.ttf")
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 500.0}
	result.default_font = font
	result.set_font("font", "Label", font)
	result.set_font("font", "Button", font)
	result.default_font_size = 20
	result.set_color("font_color", "Label", INK)
	result.set_color("font_color", "Button", INK)
	result.set_color("font_hover_color", "Button", INK)
	result.set_stylebox("normal", "Button", panel())
	result.set_stylebox("hover", "Button", panel(Color("213e31"), GOLD))
	result.set_stylebox("pressed", "Button", panel(Color("395941"), GOLD))
	result.set_stylebox("focus", "Button", panel(Color(0, 0, 0, 0), GOLD))
	result.set_stylebox("panel", "PanelContainer", panel())
	var track := panel(Color("263c33"), Color("263c33"))
	track.set_content_margin_all(0)
	var fill := panel(GREEN, GREEN)
	fill.set_content_margin_all(0)
	result.set_stylebox("background", "ProgressBar", track)
	result.set_stylebox("fill", "ProgressBar", fill)
	return result


static func label(text: String, font_size: int = 20, color: Color = INK) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func button(text: String, callback: Callable, height: float = 78.0) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size.y = height
	node.pressed.connect(callback)
	return node
