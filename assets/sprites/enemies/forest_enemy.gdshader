shader_type canvas_item;

void fragment() {
	// Keep the painted edges but suppress low-alpha haze around atlas cells.
	COLOR.a *= smoothstep(0.14, 0.52, COLOR.a);
}
